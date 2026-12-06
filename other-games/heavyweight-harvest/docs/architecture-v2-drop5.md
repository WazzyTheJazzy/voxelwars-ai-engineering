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
| 4. Hay stacks and benches | Sit on the green's three stacks, the Prize Field's two benches, the Mill Pond's benches and Kite Hill's bench | SitSpot ×21 in all (decision 21) |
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
    - LaneRopes (0.5 grid, 7 lines of 72 studs from the dock's rope posts, 18 floats every 4; ropes 0.5 thick read as rope, not beams; decision 25);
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
| MillPond.LaneRopes (Ropes + Floats) | unions, pivot (132, 0, 102) | ropes at z 72, 82, 92, 102, 112, 122, 132 from the dock (x 95.75, under its east stringer) to x 167.75, y 0.25; floats centred on x 98, 102 … 166 (decision 25) | lane centres z 77, 87, 97, 107, 117, 127; CanCollide false |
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
  - to author: ChalkLines (0.5 grid), DistanceBoards (0.5 grid, flat chalk: cross-lines and figures; decision 25), FullPullBunting (posts 1 x 1 and 10 tall, pennants on 0.5), PullSign (single-colour Part).
- **Connections:** the access track, Terrain Ground 8 wide, runs from the north walk's east end (73, 0, −48) north along x 73 to (73, 0, −122). It passes 3 studs east of Corn_E1 (x 66) and west of the field's corn ring (x 78). It enters through **a 10-wide gap in `FieldFences.FieldFence_TractorField_S` at x 68..78** (union rebuilt, 0 parts) to the lanes' east ends.

| Name | Shape, size | Position | Notes |
|---|---|---|---|
| ChalkLines | union | lines at z −122, −130, −138, −146 from x 12 to 70, y 0.1 | inert. Attachments: Lane1Start..Lane3Start (70, 1, −126 / −134 / −142), each with StartPrompt (GameStart, GameId "pull", Lane k); Lane1Exit..3 (74, 1, laneZ); GameCamera (40, 12, −112) looking −Z |
| Tractor1..3 (Body, Wheels) | unions | (62, 0, laneZ), facing −X | the idle tractors; each client hides a busy lane's set and draws the moving copy |
| Sled1..3 | unions | (67.5, 0, laneZ) | — |
| DistanceBoards | union, flat chalk, pivot (36, 0, −121.5) | cross-lines 0.5 wide at x 56, 46, 36, 26, 16 across z −146..−122; figures "10" … "40" chalked at z −121.5..−119 beside lines 56 … 26 (the bunting is the 50 mark) | inert like ChalkLines; 0.1 stud shows over the Mud (decision 25) |
| FullPullBunting | union | posts (16, 0, −121) and (16, 0, −147), 10 tall; cord y 9..9.5; pennants y 8..9 (a seated rider's head clears them by 1.9; decision 25) | not prefixed BuntingLine (no sway) |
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
  - **Erratum, GM decision 41 (report 197):** the straight leg from the south gap ran through the Glasshouse Garden's two north-east fences. The track now runs (155, 50) > (160, 54), along the 8-wide lane between the stubble's south fence and the garden's front fence to (182, 54), then to (274, 150). About 236 studs.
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
| KiteRack | union, Precise, collides | pivot (341.75, 24, 144): x 336..347.5 against the stall's back, its west post at the stall's west corner (decision 25) | the five looks as a pick-from-list picture; the walk x 330..336 to the KiteBench stays open |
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
- **Parts:** FestivalField +6: four cart units, the Stake and the GuessSign. That is 61 of 75 after stage B by the drafts' census (decision 22; reports/v2/187c).
- **Voxel assets:** existing TrolleyCart (four units in a 2 x 2 bed, decision 22) and GuessTag (the stake card, 1); to author GuessSign (single-colour Part). The mystery pumpkin is runtime (GuessService, Templates.Pumpkin, 5 parts).

| Name | Shape | Position | Notes |
|---|---|---|---|
| StandCart (4 unions: CartNorthWest, CartNorthEast, CartSouthWest, CartSouthEast) | four TrolleyCart units in a 2 x 2 bed, 8 × 6: x 101..109, z −85..−79, hay top y 1.5 (decision 22) | units at (103 or 107, 0, −83.5 or −80.5); centred on (105, 0, −82) | Attachments, at world positions; find them by name under GuessStand, never by a unit's name: PumpkinMark (105, 1.5, −82); GuessAnchor (97.5, 1, −82) with StartPrompt (GameStart, GameId "guess"); GameCamera (90, 9, −70) |
| Stake | GuessTag union, 2.5 × 3.5 × 0.5 | (98.5, 0, −79), face −X | `StakeGui.{Question, RevealLabel}`; the client flips it for the guesser only |
| GuessSign | Part 6 × 4 × 0.4 | (97, 0, −74), face +Z (toward the gate); at −76 it hid 58 % of the stake card from the GameCamera (decisions 23-25) | GameSign, GameId "guess" |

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
| SitSpot | Attachment | Hub 7 (green picnics 4, stacks 3; decision 21), FestivalField 4, GlasshouseGarden 4, MarketLane 4, Countryside.Middle 2 | 21 | SitGroup: string (one per bench or blanket) | PropLife; holds SitPrompt | world-builder |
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

## Game Master decisions at acceptance (2026-10-16)

1. **Accepted as `architecture-v2-drop5.md` (C-HYBRID, report 126).** The completeness list holds:
   - HOOK; ORIGINALITY CHECK PASS (each headline game); CONTENT LABEL TARGET Minimal; KITS USED none; PART BUDGET 867;
   - every remote with its server validation (Data Flow);
   - every place with positions and sizes in studs (World Layout);
   - a walkthrough proved by `CardHoles` 4 and `CardPrizeDay` 20764;
   - ARCHITECTURE COMPLETE.
   The scope cut (MUST and S1-S6), the release proposal (Aiden's Alt+P Thu 5 Nov) and the three gates go into state.json `v2.drop5`.
2. **The Map line after Drop 4's Trail fences (report 125, decision 26 of drop 4).** The blueprint started from the audit's 824. Drop 4 now ends at 827 (FairPaths 34 of 35, FestivalField 55).
   - Drop 5's Map is therefore **870 of 880** in every 2026 dressing: the Halloween set ends on 2 Nov, before the release, and does not come back.
   - 881 would only happen if a 2027 Halloween window were configured. That needs a config row and a cap review anyway (Risk Areas).
   - FestivalField is 59 (70 at worst) of 75. FairPaths takes no new part.
   - W8's "at most +8" is the first place to save parts if the count runs tight.
3. **W4 keeps report 125's Fairgoer4.**
   - He stays at (-12.5, -45.5) with non-colliding torsos.
   - The audit's D4 put the Records Board's face toward +X. The world-builder corrected that: the face looks +Z, so the blueprint's (-10, 1, -37) is the walk's south edge.
   - W4 keeps the growers' moves to (58, 1, 12 / 20 / 28). It adds **buglist #64**: the other five rigs' torsos (Fairgoer1-3, Keeper, Host) become non-colliding, with an undo chunk.
4. **Test 4 adds report 125's crossing test for every new route** (drop 4 decisions 25-26). Test 4's "Success within 110%" cannot see a shortcut.
   - **The rule:** every Trail and Show me route the drop adds must show **0 centre-line crossings** of any collidable part, using the d4-98 method.
   - **The routes:** each GameSign and the nest, from the green, from every patch gate front, and from each patch's seven starts.
   - **The guards:** PathfindingService registers no obstacle under about 3 studs across, so the countryside's 0.5-stud field fences are invisible to it. My Edit check on 2026-10-16 found a 53-stud leg from Patch6 through `Countryside.Near.FieldFences.Field_FairEdgeFence_North`. Where a new route meets a thin fence, the world-builder adds 3-stud invisible guards as report 125 did, or rebuilds the gap so the planner sees it.
   - The proof is part of stage B's acceptance.
5. **The gates and the proposals.**
   - The three WAITING ON AIDEN entries go to `v2.drop5.waiting`: live_publish by Thu 5 Nov, the regatta ad wave's spending, and the Roblox Event with off-platform featuring by Thu 29 Oct.
   - The eight proposals stand as the Game Master's defaults until Aiden changes any of them. They go to his HQ page as one optional ask.
6. **Step 0 is repo-only and comes after Drop 4's gates.**
   - Until Drop 4 is live, nothing of Drop 5 touches Studio (drop 4 decision 11).
   - The voxel models, the 18 portraits and the d5-90 and d5-12 drafts start once Drop 4's release work no longer needs the Game Master: the board, the preflight and Aiden's Alt+P.
7. **The nine audio keys are the Game Master's at step 1** (Fri 23 Oct onward). Each is a licensed-library take, preloaded with Success and listed verified in `content/assets.json`. A key without a good take is left out, never id 0.
8. **The fresh-eyes and blind-play lines stand as written.** Fresh eyes adds one question from drop 4's run: "Would an older teen or adult keep playing this, and why?" It shows whether the games give 16+ players a reason to come back.

## Game Master decisions at the rebase onto 4.1.1 (2026-10-18)

9. **The rebase (reports/v2/185-roblox-architect-drop5-rebase.md) is accepted as a delta to this blueprint, and it wins wherever the two differ.**
   - **Completeness:** HOOK unchanged; ORIGINALITY CHECK PASS (carried); CONTENT LABEL TARGET Minimal; KITS USED none; PART BUDGET 870 of 880; the changed remotes carry their isOpen() validation; moved marks with positions; the walkthrough proved by CardHoles 4 and CardPrizeDay 20764; ARCHITECTURE COMPLETE.
   - **It re-anchors every hunk on today's mirror (5c17de9 = live v586), and adds:**
     - the offer ranks (Game and Kite 1, Cheer 2, Prop 3, Talk 4);
     - the Fair Card as the GoalChip unit, with "punch" and "done" as beats that win;
     - GoalPicker.setCardSource, which avoids a require cycle;
     - the card intro's wait rule;
     - the S1 trips' crossing moved out of the Guess cart (X_V2a..X_V2c to z −104.5, with fallback GrowerRota { "mabel" });
     - W4's mark moves and their re-proofs;
     - the interaction-point rule (3 studs from legs and stand-still marks, 14 for prompts and seats);
     - nine folk lines with "fair" and "game:<id>" conditions;
     - eleven LoadingCards rows;
     - #64 as a runtime collision-group fix in Main (D26), and #95 and #96 folded;
     - #94's code half as S7, and S8 "one person, one place";
     - FairClient's bounded waits for the new guis;
     - Assets.Games, kept out of the arrival preload.
   - **Totals:** scripts 69 (65 with S1 and S2 cut), 15 RemoteEvents, client-local 290, per-frame movers 86 or fewer.
10. **The protection against a publish of a build in progress is option D, pending Aiden's OK on the extra release.**
    - **Drop 4.2, "the save update"** (PlayerSchema v4 and PlayerData's field lists only, nothing on screen) is drafted and reviewed on paper by Thu 22 Oct.
    - It is written in Studio after the season opens (Fri 23 Oct, from about 17:00 UTC, so the opening runs on the tested v586), drilled (D17 parts 1 and 2), gated and preflighted, for Aiden's Alt+P around Sat 24 Oct.
    - Drop 5 is then built behind `Balance.Fair.LiveEnabled = false`. The flip to true is the release's last preflight write.
    - **The cost:** one more Alt+P. After 4.2, restoring v586 or older is no longer a clean undo; the undo is Private plus a roll-forward.
    - **The gain:** no mid-build publish can touch saves or grant anything, and restoring 4.2 becomes a clean undo for Drop 5.
    - Asked of Aiden on 2026-10-18. Until he answers, step 0's paper draft of 4.2 proceeds, because Drop 5 needs the same v4 code either way.
11. **The Regatta's free Roblox Event** (kept by Aiden on 2026-10-18) starts Fri 6 Nov 16:00 UTC, the featured week's anchor, with the off-platform featuring request due Fri 30 Oct. Paid ads stay pushed back.
12. **Meshy for step 0's game props.**
    - Aiden pointed to his Meshy API on 2026-10-18 and asked for the Meshy MCP server. It was already in his Claude user config; its first npx start timed out, and it connects after the GM pre-loaded the package.
    - Before the props are modelled, the experience-designer decides which of them suit Meshy generation plus Blender clean-up, and which stay voxel JSON. The candidates are:
      - PumpkinBoat and RacerBoat x5;
      - Paddle;
      - PedalTractor, PullSled and SledPumpkin;
      - Kite;
      - Duckling and MotherDuck.
    - Meshy suits organic shapes; structural pieces such as the dock, ropes, banner and steps stay JSON.
    - Meshy credits are Aiden's to spend. An import into Studio needs his 3D-import click unless the bridge does it.
13. **Aiden approved Drop 4.2 on 2026-10-18 ("yes, add Drop 4.2"), so decision 10's protection, option D, stands.**
    - Drop 4.2, "the save update", carries PlayerSchema v4 and PlayerData's lists only. It is drafted and reviewed on paper by Thu 22 Oct, then written after the season opens (Fri 23 Oct, from about 17:00 UTC), for his Alt+P around Sat 24 Oct.
    - Drop 5 is then built behind `Balance.Fair.LiveEnabled = false`.
    - **Meshy:** the Meshy MCP connected in the session on 2026-10-20. The free balance check reads 1,597 credits (1,553 permanent, 44 monthly, resetting 15 Nov).
    - Per the server's cost rule, every generation's model and cost is confirmed with Aiden before it runs.
14. **Aiden's Meshy pick, 2026-10-20 (AskUserQuestion): "Voxelize Meshy shapes (Recommended)".**
    - Meshy makes the shape for the organic props. The converter `shared-assets/voxel/tools/voxelize_mesh.py` (Blender, being built and proved on built-in shapes, no credits) turns it into a voxel model in the palette, coloured by part. The result goes through the d5-17 checks, render review and VoxelBuilder.
    - **The candidates:** Duckling and MotherDuck, PumpkinBoat (the RacerBoats are recolours), and PedalTractor.
    - Kite, PullSled, the dock, ropes, banner and steps stay hand-made voxel (concepts-d5 and the generators).
    - **The budget** is asked of Aiden next, with the model choice. Meshy's Smart Topology at 5 credits gives a clean, part-separated mesh that suits colouring by part; meshy-7.1 costs 20 per mesh. No texture is needed, because the palette colours the voxels.
    - Recorded studio-wide in T-Interactive/docs/decisions.md (2026-10-20).
15. **Aiden gave a standing OK for his Meshy credits on 2026-10-20: "You have access to my full credits".**
    - This is his answer to the per-generation cost question. The GM no longer waits for an OK on each call, but still reports every step's spend, and reads meshy_list_usage or the balance after each batch.
    - **The first batch:** four untextured shapes on Smart Topology meshy-t2.5 at 5 credits each, GLB only: Duckling, MotherDuck, PumpkinBoat and PedalTractor, sized to the concepts.
      - Duckling about 1.5 x 1.5 x 2 studs at 0.25.
      - MotherDuck about 2.5 studs long at 0.25.
      - PumpkinBoat 9 x 8 x 9 studs at 0.5.
      - PedalTractor 3 x 3 x 4.5 studs at 0.25.
    - **Next:** they are voxelized once the converter is proven, and the experience-designer judges each against its hand-made concept. The better one ships.
16. **Drop 4.2's paper draft (reports/v2/186) is accepted for review, and the converter is proven, 2026-10-20.**
    - **The drafts:** drafts/d42/PlayerSchema.luau (275 lines, v4 hash caffd607e8eae291) and drafts/d42/PlayerData.luau (1,504 lines). The scratch-copy mirror-gate PASSED, with schema-guard v4 over v3 and S0-S3 clean, and four negative probes fail it as they should.
    - **The drill:** drills/d17-save-v4.md is a plan only, not run: 6 sessions and 20 chunks.
    - **The GM's answers to its questions:**
      - **Q1:** PlayerData's header Writers line ships with Drop 5, when the services exist, not in 4.2.
      - **Q2:** in 4.2, devSession shows only the fair block. Drop 5 may add pennants and bests if D18 wants them, since PlayerData stays editable and only PlayerSchema freezes at the v4 snapshot.
      - **Q3:** luau-reviewer confirms the settle-field list against GardenService, SeasonService and PlayerData. The list so far is lastSeen, slot growthSec and accruedAt, and season.lbs and accruedDay; add any daily or contest field a load can move.
      - **Q4:** the chained proof (1B on v586 with P4 stored raw, then 2A and 2C on 4.2) is accepted, with no direct round trip.
      - **Q5:** the contest block and keepsake are seeded raw, then loaded and saved by v586, with no real weigh-off round.
    - **The freeze:** after 4.2's schema-snapshot, PlayerSchema.luau is frozen. Any byte change reads as S2 until a v5, so Drop 5 never touches it.
    - **The converter:** `shared-assets/voxel/tools/voxelize_mesh.py` (Blender 5.1.1, headless).
      - On the test duck it gives 288 voxels in 28 boxes, with d5-17 at 0 / 0 / 0. Its output is byte-identical to voxlib's. It reproduces the boxes of all 289 committed parts. It is robust to OBJ and FBX input, holes, inside-out normals and a torus.
      - The README has a "From a mesh (Meshy)" section.
      - Drop 5 props snap to `src/giant-pumpkin/concepts-d5/d5Kit.mjs`, 66 colours. The 6-colour palette.mjs cannot express yellow.
      - The live Blender MCP (localhost:9876) was not listening, so the tool runs headless. That is enough.
17. **Review 188 of Drop 4.2's paper draft, 2026-10-20: both drafts PASS as written; the D17 plan needs four text fixes.**
    - **Issues:** 5 in all (0 CRITICAL, 0 HIGH).
      - 1 MEDIUM: D17's failure path cannot run again, because Part 2 uses up its own stores. The fix is a "Re-running D17" subsection on a new tag set (d17b, d17bn, d17bm) that starts again from 1.0.
      - 4 LOW: 2D.1's new-profile line, 1A.3's missing verdict, "The stores" undercounting the race stores, and one PlayerData comment.
    - **Routing:**
      - #1-#4 go to luau-scripter as one text edit of drills/d17-save-v4.md (report 186b), then a focused re-check. The drafts' bytes do not change, so E1's D42 rows and SUMS.d42 stay as they are.
      - #5, the whole-number map comment that should name bests, rides with Drop 5's PlayerData header edit, next to decision 16 Q1's Writers line.
    - **Q3 confirmed:** the settle list is complete for D17's profiles. A drill on another profile adds the conditional rows:
      - tutorialStep, from 5 to 6, only when the save sits at 5;
      - the never-stuck free seed, only below 20 coins with no seed held and nothing planted;
      - a due finale's or a season rollover's fields.
    - **A Drop 5 contract from the review:** bit g-1 of the card's `punched` is Content.FairGames[g], so FairGames rows are append-only. A reorder at a release would misread that day's punches.
    - **Proved only on Fri 23 Oct:** Luau's strict type check of the two modules, by Script Analysis right after the write.
18. **The world drafts (reports/v2/187) are accepted as drafts, 2026-10-20, with the GM's answers to their nine questions.**
    - **The install** is six chunks loaded in order, in the Drop 3 pattern: d5-22 models, d5-12 terrain, d5-20 lib, d5-21 pieces A, d5-23 pieces B, then the d5-90 switch. As one file it would be 120 KB, more than one execute_luau call can carry.
    - **d41-90-install.luau** gains a 6-line guard: apply and undo refuse once Map.D41Install = "final".
    - **Ready today:** stage A can apply 18 of its 20 pieces. A10, A15, B01 and B03-B06 wait for 12 models.
    - **The Map budget** (line 880): 827 today, 831 after stage A, 867 after stage B, and 870 at most with all four Far hedges.
    - **Q1, HayBaleStack_04's seat (8.7 studs from P2):** the 14-stud rule stays. It is what stops a seat's Prop offer from hiding a pausing person's Talk offer (12 + 2).
      - The world-builder moves that seat to a spot that passes the whole rule: at least 3 studs from every leg and at least 14 from every stand-still mark. It stays in the same SitGroup if such a spot exists, so SitSpot stays 22.
      - If none exists, SIT_SKIP drops the seat. SitSpot is then 21, and the Tags table, d5-73, d5-74 and Test 6 read 21.
    - **Q2, W2's loser per model:** the experience-designer decides, in report 190. Until then the world-builder's proposal is the draft: base geometry gives up the cell to the detail laid over it.
    - **Q3, the Guess cart:** yes, two TrolleyCart units end to end along x, a bed 8 x 3 at x 101..109.
      - That matches the growers' trolleys: each Trolley is a 4 x 1.5 x 3 Cart plus its pumpkin.
      - The designer judges the overhang of an 11.4-stud pumpkin in report 190. The fallback is two more carts (8 x 6): +2 parts, FestivalField 61 of 75.
    - **Q4, the pond on Terrain's 4-stud grid:** accepted. The water is x 96..168, z 68..136; the ropes stay at x 98..168 and the banner at x 166.5.
    - **Q5, the DockBoard:** (93, 5, 79), the rebase's example (185 A6). Test 5's frames decide its final height.
    - **Q6, the Far hedges:** accepted. East is built now. North, South and West come from the status scan through setFarHedges before A12 applies, within Far's 30.
    - **Q7, finalize41:** yes, it is d41-90's finalize, dropping the #64 rows (185 World Layout 3). The GM runs it DRY, then for real, on Fri 23 Oct before the d5-01 baseline.
    - **Q8, the stand-still set:** yes, and lingers count. It is every mark a route step waits on, meaning any non-walk step in Content.FolkRoutes when it loads, whatever the mark's kind. So C7, C8 and H_BOARD are in it, with the Stop, Gather, Tend and Home marks and N3.
    - **Q9, the builder port:** accepted, as d3-20-lib did. Models are still read from VoxelKit first.
    - **Next (report 187b):**
      - The world-builder authors the 11 hand-made models to its own contracts as voxlib generators, with renders and d5-17: Dock, LaneRopes, FinishBanner, ChalkLines, DistanceBoards, FullPullBunting, StepFlight, KiteStand, KiteRack, SpawnPumpkinMark and Picnic.
      - It then re-packs d5-22.
      - MotherDuck waits for the designer's pick.
19. **Meshy batch 2 voxelized (reports/v2/189), 2026-10-20.**
    - **The converter's recommendation:** v2 for all three retries.
      - The Duckling now has a face: a bill, a pair of eyes, wing nubs and feet.
      - The boat is an open ribbed bowl with the stem at the back. It is shallower than the concept (3.5 studs against 4.5) and has no seat.
      - The tractor reads as a farm tractor: bigger treaded rear wheels, a hood and exhaust, a seat and a steering wheel.
    - **The recipes** are in `shared-assets/voxel/src/giant-pumpkin/meshy-d5/` (build.mjs, maps, post rules, and a README with the seven task ids). The GLBs stay outside git.
      - The GM rebuilt the four v1 models from them, byte-identical.
      - d5-17 reads 0 / 0 / 0 on all seven.
    - **Spend:** 0 credits this step; 35 in all, balance 1,562.
    - **Promotion path:** a picked Meshy model is written as `models/giant-pumpkin/<Name>.json`, which d5-pack-models reads before concepts-d5.
    - **Next (report 190):**
      - The experience-designer picks a source for each prop and its clean-up, W2's losers and the Guess cart's bed.
      - It also reviews the copy of rebase B5 (nine folk lines) and B6 (eleven LoadingCards rows).
20. **Review 188b, 2026-10-20: the D17 plan PASSES after fix round 1 (reports/v2/186b, 188b), so Drop 4.2 is ready on paper.**
    - **The round:** the scripter applied #1-#4 as given and reported three items instead of adapting silently. The reviewer accepted all three:
      - two bullets added, because the tag list missed 7 places;
      - StyLua's three-line wrap of #2;
      - the placement, which the reviewer then moved.
    - **Two optional LOW text fixes followed:**
      - a bullet for the store names in the console expectations;
      - **Rollback.** moved back above "Re-running D17".

      The GM applied both as given and measured the result equal to the reviewer's prediction.
    - **D17 now:** 82,321 bytes, 1,831 lines, djb2 2719209213.
    - **The drafts are unchanged** (decision 16's figures), so E1's D42 rows and SUMS.d42 (109,145,496,838) stand.
    - **Carried:** 188 #5, the whole-number map comment, rides with Drop 5's PlayerData header edit.
    - **Next, Fri 23 Oct, after the season opens:**
      - D17 part 1 on v586;
      - the two drafts written (E1 d42), with Script Analysis;
      - D17 part 2;
      - the mirror and its gate (schema-guard v4 over v3);
      - the preflight and a board line;
      - then the ready message for Aiden's Alt+P around Sat 24 Oct.
21. **The 11 hand-made world models are accepted (reports/v2/187b), 2026-10-20.**
    - **The models:** Dock, LaneRopes, FinishBanner, ChalkLines, DistanceBoards, FullPullBunting, StepFlight, KiteStand, KiteRack, SpawnPumpkinMark and Picnic.
      - Each is a voxlib generator in `shared-assets/voxel/src/giant-pumpkin/`, with the shared helper `d5World.mjs`, a model at the models root and a render.
      - Each has its contract's part names, grid and pivot.
      - d5-17 reads 0 / 0 / 0 on all 11; the GM re-ran it and looked at all 11 renders.
    - **Colours:** they snap to d5Kit. Four contract hexes the kit lacks take the nearest key: #b98a5a → '8' #b69158, #d0453a → 'R' #c8473a, #f3efe6 → 'I' #f7f1e3, #4a2e1a → 'X' #3a2f2a.
    - **d5-22 re-packed:** 30 models, 35,086 bytes.
      - Only B03 is still BLOCKED; it waits for the MotherDuck pick.
      - With SKIP_BLOCKED, stage A applies all 20 pieces and stage B 5 of 6.
    - **Decision 18 Q1 settled:** no spot of HayBaleStack_04's SitGroup passes. The best is 11.10 studs from P2, and the rule needs 14.
      - SIT_SKIP drops that seat, so **SitSpot is 21**: Hub 7, with green picnics 4 and stacks 3. Rows 4 of the props table and the Tags table now read 21.
      - The offline check passes 64 of 64 points.
      - If 22 is wanted back, Green_SignpostPlanter (15, 6) passes as a new SitGroup with wide margins (25.4 from a leg, 36.4 from a mark). That is a design call, not taken.
    - **Decision 18 Q8 confirmed:** d5-70 builds the stand-still set from every non-walk step and pairMark. C6, C7, C8, H_BOARD and N3 are in it, and no linger fails a point.
    - **A fix in the drafts' own collision:** a union that holds separate pieces collides as its bounding box under Box fidelity (the W5 / #56 trap), which would make walls of the new gaps. These now use PreciseConvexDecomposition:
      - the rebuilt fence runs with a gap inside them;
      - the Dock, FinishBanner and FullPullBunting posts;
      - the HayBenches and the DistanceBoards.
    - **Open, for the designer's look at the renders:**
      - DistanceBoards: the figures cannot be voxels at the 1-stud grid. The choices are a dark band, SurfaceGui text, or 0.25.
      - KiteRack: it is 11.5 studs wide against the 4-stud stall.
      - The sunk rows of ChalkLines, SpawnPumpkinMark and Picnic: their single voxel row sits partly below ground (by 0.4, 0.3 and 0.2 studs) to reach their heights.
22. **The prop picks and the copy review (reports/v2/190), 2026-10-20: all four props ship from Meshy, voxelized and cleaned up by rule.**
    - **The picks.** Each clean-up lives in its recipe, `shared-assets/voxel/src/giant-pumpkin/meshy-d5/<Name>.post.mjs`.
      - **Duckling, Meshy v2:** it has a face (a bill, a pair of eyes, wing nubs), and a round rump for the parade's view from behind. 144 voxels, one union.
      - **MotherDuck, Meshy v1:** a cream mother with no green head, so the pond's mallards stay the green ducks. Two webbed feet replace the fused plank, and the neck and head are rebuilt. 239 voxels, one part; 187's contract item 12 holds.
      - **PumpkinBoat, Meshy v2:**
        - the rim's notches are filled;
        - the cut top is gold flesh (j);
        - a seat plank (W) has its top 2.0 studs above the base;
        - the stem stands on the stern rim.

        The rind stays on B/b, so the boat recolours for every crop and look.
      - **PedalTractor, Meshy v2:** the rear tyre on the camera's side is mirrored from the other side and is now bigger than the front, and it has a bucket seat. Body, Wheels and Trim, with 0 doubled cells.
    - **The GM's checks:**
      - all four rebuilt byte-identical from the recipes, and d5-17 reads 0 / 0 / 0;
      - they were promoted by the new `meshy-d5/promote.mjs` to `models/giant-pumpkin/<Name>.json`, with renders.
    - **No third Meshy try:** 0 credits this step; 35 in all, balance 1,562.
    - **d5-22 re-packed:** 31 models, 1,343 boxes, 36,725 bytes. Nothing is missing, so B03 is unblocked, and PedalTractor now packs the Meshy model.
    - **Rules for the Drop 5 build** (190's punch list):
      - **#1, the boat's draft (MEDIUM, luau-scripter).** The base pivot sits at y −0.25 in the pond (surface y 0), bobs ±0.15 and never goes below −0.4; deeper, and the pond shows inside the hull.
        - The rider's hips go on the plank top at model-local (0, 2.0, 0.5), facing the bow (−Z).
        - On the tractor the rider's hips go at (0, 2.5, 1.0), facing the nose (−Z).
      - **#2, HostFeatured (luau-scripter):** "{game} counts double on your Fair Card this week!" The old "the {game}" gave "the Kite Hill".
      - **#3, the mother duck (world-builder):** yaw 90, so her bill points toward the HomeMark, and CanCollide true (Box).
      - **#4, the Guess sign:** checked in Test 5's Guess frame. If it cuts the "?" card, it moves 2 studs west (x 95).
      - **#5, the copy (luau-scripter).** The Drop 5 Content hunk writes these instead of rebase 185's drafts, with the keys unchanged:
        - TheoGames: "Guess the Weight at the field gate. I was close!" (48)
        - TheoPull: "Tractor Pull? Keep the needle in the green!" (43)
        - FernGames: "Oh, the ducklings are lost again. Help them home!" (49)
        - KidDucks: "I found a duckling! It waddled after me!" (40)
        - LoadGamesWhen: "A fresh Fair Card every day" (27)
        - LoadGamesLead: "Race a pumpkin boat, guess a weight, find ducklings!" (52)
        - LoadGuessLead: "Guess how heavy today's mystery pumpkin is." (43)
        - LoadKiteLead: "Fly a kite by the windmill. Ride the gusts!" (43)

        The other five folk lines and seven programme rows keep the rebase's text.
    - **W2's losers (decision 18 Q2):** the world-builder's proposal stands for 9 of the 10.
      - The AutumnTree is the exception: its Canopy gives up the 9 cells, so the trunk keeps its two branch stubs.
      - Each AutumnTreeNew_01..10's Canopy is rebuilt with its VoxelVariant kept.
    - **The Guess cart (decision 18 Q3):** the fallback, four TrolleyCart units in a 2 x 2 bed, 8 x 6.
      - The bed covers x 101..109 and z −85..−79, with the hay top at y 1.5. The carts stand at (103 or 107, 0, −83.5 or −80.5).
      - It costs +2 parts: FestivalField 61 of 75, and the Map 869 after stage B (872 at most) of 880.
    - **Next:**
      - **The world-builder (report 187c)** applies #3, the cart and the AutumnTree loser in the drafts, and checks B04 against the promoted tractor.
      - **The designer (report 190b)** looks at the 11 hand-made models and 187b's three questions, and specs the 18 portraits for the GM to render.
23. **The designer's world calls are in the drafts (reports/v2/187c), 2026-10-20.**
    - **The mother duck:** yaw +90 turns her bill to −X, 26.6° off the HomeMark; −90 would be 153° off. She is solid: CanCollide and CanQuery true, Box. B03 now waits on nothing.
    - **The Guess cart:** four TrolleyCart units in the 2 x 2 bed, so B02 is 6 parts.
      - The nearest FolkRoute leg is 9.5 studs from the bed.
      - The Attachments keep their world positions under CartNorthWest, and the scripter finds them by name under GuessStand.
      - The Guess the Weight section's rows now say four units.
    - **The AutumnTree:** the Canopy gives up the 9 cells, and each canopy's centre rises 0.5.
    - **B04 and the promoted PedalTractor:** nothing breaks.
      - The parts still merge to Body and Wheels, with 0 doubled cells.
      - The hitch gap to the sled stays 0.75 on all three lanes, because both models are 4.5 long.
      - Each tractor stands 2 studs inside both chalk lines.
    - **Counts:** the Map is 827 today, 831 after stage A, 869 after stage B and 872 at most, of 880. FestivalField is 61 of 75. The tags are unchanged (SitSpot 21). Nothing is BLOCKED: 31 models, every need met.
    - **190 #4, the Guess sign, measured:** at (97, 0, −76) it hides 58 % of the stake card from the GameCamera, including the whole "?" dot. The designer's x 95 hides the same 58 %. Moving it to z −74 or to x 100 clears the card. The designer picks in report 190b (Part 3), and the world-builder changes one line.
    - **Proved only in Studio:** every chunk parses (StyLua) and has no undefined name (Selene), but none has run yet. The stage A and B proofs run in Studio.
24. **The hand-made models' look and the 18 portraits (reports/v2/190b), 2026-10-20.**
    - **The look:** 9 of the 11 models stay as built. The world-builder applies these fixes in report 187d:
      - **#1 (MEDIUM):** the DistanceBoards fill the pull camera's foreground and hide lane 1's tractor.
        - They become flat chalk: a cross-line every 10 ft across the three lanes, with 10, 20, 30 and 40 chalked beside them.
        - The bunting is the 50 mark, and "ft" stays on the panel's FeetLabel.
      - **#2 (MEDIUM):** a seated rider's head, at about y 6.1, passes through the full-pull bunting at y 5..6. It is raised: posts 10 tall, the cord at y 9..9.5 and the pennants at y 8..9.
      - **#3:** the KiteRack moves to pivot (341.75, 24, 144) and collides (Precise), so the walk from the steps' top to the KiteBench stays open.
      - **#4:** the lane ropes start at x 96 and meet the dock's rope posts.
      - **Part 3:** the Guess sign moves to (97, 0, −74). There it hides 0 % of the "?" card and 0 % of the pumpkin at every size; at x 100 it would hide part of the pumpkin.
    - **187b's other two questions:**
      - The sunk rows stay on the 0.5 grid. ChalkLines may rise to show 0.2 if Test 5's pull frame shows patchy lines.
      - The KiteRack keeps its 11.5-stud width for the five looks.
    - **#5, a rule for the Drop 5 build (luau-scripter):** a finished boat stops with its centre on the finish line (x 162, bow under the banner) and never glides past it. A seated paddler's head clears the banner by only 0.15.
    - **The 18 portraits:** `tools/portraits_drop5.py` renders them from the real models, in the shipped style:
      - the promoted Duckling, PumpkinBoat, PedalTractor and MotherDuck;
      - the Kite in its five looks;
      - the FairArch, the Barn, the Scarecrow and the Windmill for the four areas.

      The GM re-rendered all 18 byte-identical.
      - **Reading:** each reads at its real UI size, except the pennant's stars at 20 px, which the build leaves off.
      - **The Pennant** is greyscale with a pure-white face, so ImageColor3 = FairGames[g].colorHex tints it exactly. Star1..3 are separate, untinted images.
      - **Uploaded** by the GM on 2026-10-20 with the Studio MCP to Aiden's account: art/portraits/uploaded.json, uploaded_drop5_items.
      - **Preloaded:** PreloadAsync returned Success for all 18 through unparented ImageLabels. Raw id strings returned Failure, even for a shipped portrait.
      - **Listed** in content/assets.json (200 ids), so content-lint C3 accepts them.
      - Config.Portraits gets the 18 Items keys in the Drop 5 build (data only).
    - **The build's spec:** 190b's HANDOFF (the pennant and star layout, the tiles' and areas' dim states, the LookButton) is the spec for the designer's build mode and for the scripter.
25. **The look fixes are in (reports/v2/187d), 2026-10-20, so step 0 is complete two days early.**
    - **The fixes:**
      - **DistanceBoards** is flat chalk: 326 voxels, one inert union, reading 40 / 30 / 20 / 10 upright from the pull camera.
      - **FullPullBunting** is raised: the lowest pennant tip is at y 8, 1.9 studs over a seated rider's head.
      - **KiteRack** is at pivot (341.75, 24, 144), solid and Precise, and the walk to the bench stays 6 studs wide.
      - **LaneRopes** run from the dock's rope posts: 72 long, 18 floats, pivot (132, 0, 102).
      - **GuessSign** is at (97, 0, −74). It hides 0 of 441 card samples and 0 % of the pumpkin at every size, and the route to it is 2 studs shorter.
      - The model and table rows in this document now say so.
    - **Unchanged:** the part count (this round adds no part); the Map at 869 after stage B (872 at most); FestivalField at 61 of 75; nothing BLOCKED; SitSpot 21. d5-22 is 31 models, 1,379 boxes, 37,452 bytes. The GM re-ran d5-17 on the four changed models: 0 / 0 / 0.
    - **d5-73 section 4** is now a proof. Once stage B is built, a stake card the sign hides from the GameCamera is a FAIL.
    - **Open, for Test 5's pull frame:** the "10" figure's last column (about 4 px) falls past the frame's right edge in the designer's camera pose, and the BigButton may cover it. If the real camera clips it, the designer moves the camera's look-at east or shifts the 10; either is a one-number change.
    - **Step 0's list is done:**
      - the voxel models (11 hand-made, 4 from Meshy);
      - the 18 portraits, uploaded and preloaded;
      - the d5-90 and d5-12 install drafts with their proofs;
      - the Regatta Event draft;
      - Drop 4.2 on paper, reviewed.

      What remains needs Studio or a later stage:
      - from Fri 23 Oct after the season opens: the GM's step 0 in Studio and Drop 4.2's write and drill;
      - at stage B: the five Loading pictures and the Event image.
26. **Aiden asked for a layout pass before more content, 2026-10-20.** In his words: "I am still unhappy with the layout of the environment. We have random long grass blocks sitting around. The player can leave the boundries. If we don't have a solid layout before we add more content to the environment I fear the game is going to be janky. Let's plan out the actual space for the games and ensure they can navigate smoothly through the environment."
    - **What report 120 already shows:**
      - The only walls are invisible ones at ±600, cutting across hills and the road (D8).
      - The smoothed terrain makes the hills climbable (D10).
      - The 91 middle-ring hedges and the 14 Near hedges are walk-through.
      - The 5-stud patch HedgeStrips can be jumped (D11).
    - **The plan:**
      1. The world-builder's layout audit (report 191) measures the reachable area and every way out, the clutter (every long green block listed), the route from the spawn to every game and place (time, narrowest width, jumps and squeezes), and the five game spaces.
      2. The architect's layout plan follows: a visible, closed edge with the wall right behind it; each game's space; the path network; a fate for every piece of clutter; the part budget; and the proofs.
      3. The experience-designer draws a board for Aiden, and he approves or changes it.
      4. The layout becomes stage A of the Drop 5 world build, proved by a reach check (no way out) and a walk of every route (no jump, no squeeze).
    - **Unaffected:** Drop 4.2, which changes no world.
    - **Possibly affected:** Drop 5's date, depending on the plan's size; that call goes to Aiden with the board.
27. **The layout plan (reports/v2/192) is accepted for Aiden's board, 2026-10-20.** It is saved as `architecture-v2-layout.md`. Where it disagrees with this document's World Layout, Part Budget or Timeline, it wins.
    - **The edge:**
      - One 8-stud voxel hedgerow in 20 straight runs (2,690 studs), all on flat ground, with an invisible cap (y 6-40) over each run.
      - A closed LaneGate across the road at x −364.
      - A keep-clear rule: no perch over 1 stud within 10 studs of the inner face.
      - The ±600 walls stay as an unreachable backstop.
      - The play area becomes 212,198 sq studs, 14.8 % of today's.
    - **The clutter:** all 131 long green blocks get a fate.
      - 13 near hedges are removed, and 3 become solid field edges.
      - The patch strips become 6 wide and solid.
      - The corn rows move into the corn field.
      - The Middle ring stays as backdrop, with 5 segments clipped or removed.
    - **The places:** every place is honestly open, except Plots 7-8 (Aiden's choice). Each of X1-X18 is closed or opened on purpose.
    - **The game spaces:**
      - Guess the Weight moves by (+13, 0, −2).
      - The big tractor's lap moves to the north headland.
      - The PullSign and the KiteSign move.
      - The Kite steps become 8 wide, with landings, so the trail agent can walk them.
      - The four GameSigns stand on the ground.
    - **The paths:** 19 main routes, each at least 8 wide, with no jump, no squeeze and nothing walk-through. Plots 7-8 move 6 studs west, so the farm lane is 12 wide (10 at its mouth).
    - **The budget:** the Map comes to 882.
      - The GM accepts raising the Map line from 880 to 900. It is within the 1,200 hard limit, and Map plus client-local is 1,190.
      - A Boundary folder line of 45 is added.
    - **The build:**
      - 9 new atomic pieces, A21-A29, in `world/d5-24-pieces-layout.luau`;
      - edits to 13 drafted pieces;
      - A12 is dropped.

      A layout gate must PASS before any stage B piece. It is d5-75 (the reach), d5-76 (the routes), the legs proof, the round trip, the arrival frames, and the computer-player's 12 edge tests.
    - **Aiden's three choices:**
      - **The packaging:** A, inside Drop 5 (recommended), or B, a world-only update first.
      - **The edge's look:** a, a hedgerow (recommended); b, the hedge plus bale walls; c, a timber paling fence.
      - **Plots 7-8:** a, open (recommended), or b, truly closed.
    - **Next:**
      - The experience-designer's board (report 193).
      - In parallel, the world-builder drafts the layout pieces repo-only (report 187e). The edge model stays a contract until Aiden picks its look.
    - **GM notes for the reviewer and the playtester:**
      - The PullSign's "within 9 studs of all three prompts" is relaxed to 12 (192, G4).
      - The Prize Field leaks again once the season closes its gate on Mon 30 Nov. That is a post-season item.
28. **Aiden's layout picks, 2026-10-20, in chat: "go with the hedgerow, open plots, and option A".** All three are the plan's recommendations.
    - **The edge:** (a) the hedgerow, per architecture-v2-layout.md 1.3.
      - The experience-designer authors the final modules (Straight, Corner and End, 8 x 9 x 4, 1-stud grid, Box collision) and the LaneGate at the plan's contracts.
      - The world-builder tiles the 20 runs from them.
    - **Plots 7-8:** (a) honestly open. PLOT_GATE is "open"; the closed variant is not drafted.
    - **Packaging:** A. The layout is Drop 5's stage A, behind the layout gate, and ships with Drop 5 on Thu 5 Nov.
    - **The order:** the layout plan's Build Order, option A:
      - repo drafts Wed 21-Fri 23 Oct;
      - stage A in Studio Sat 24-Tue 27, after Drop 4.2's Alt+P;
      - the layout gate;
      - stage B Tue 27-Thu 29, with B01 first for the featuring frame on Wed 28.
    - The three waiting entries are resolved and kept, prefixed with his words. The board (report 193) now shows the decided plan.
29. **The layout board is published, 2026-10-20: https://claude.ai/artifact/PQhPEeDAKk2zdk8XvfPCsG (reports/v2/193).**
    - **What it shows:** the decided plan. Aiden's picks; today's reach; the plan from above, before and after, with west and east close-ups; the hedgerow (along, face-on, a corner); the four final models; the lane gate; Plots 7-8 open; P1-P3; V1-V6; the times; the option A timeline.
    - **Every picture is an offline render,** made by `tools/board-layout/` from the parts dump, the Terrain recipe, the drafts and the plan, and labelled so. The GM read the whole page before publishing it.
    - **The final edge models:** BoundaryHedge_Straight, _Corner and _End (one part `Hedge`, 8 x 9 x 4, origin [-4,-1,-2]) and LaneGate (16 x 9 x 2), with their generators in `shared-assets/voxel/src/giant-pumpkin/concepts-layout/`.
    - **Routed to the world-builder (187e):**
      - #1: two tiling changes in d5-24 (a turned start module, a centred window for a short last straight) bring every flat face to 8 studs or less. `tools/board-layout/tilecheck.mjs` proves it.
      - #2: the Boundary is 42 parts, because North splits into two unions; the second is booked from the reserve, so the Map is about 883 of 900.
      - #5: the summit frame time on a phone.
      - #6: the North meadow and the South stubble, checked in the A3 captures.
    - **For the GM's A3 captures:**
      - V6 moves to (345, 32, 170) with the same look target, since the kite rack filled the frame;
      - V1 is taken from about 400 studs up, not 820, because of the haze.
30. **The layout pieces are drafted (reports/v2/187e), 2026-10-20; the GM ratifies its deltas within the layout plan's slack.**
    - **What is drafted:**
      - `world/d5-24-pieces-layout.luau` (A21-A29);
      - the 13 edits, with A12 retired;
      - the proofs `d5-75-layout-reach.luau` and `d5-76-layout-routes.luau` (Studio-only, read-only);
      - the terrain regions;
      - FieldHedge;
      - StepFlight, 8 wide with landings.
    - **The checks:** StyLua and Selene are clean on 12 chunks. Re-run by the GM:
      - `tools/board-layout/tilecheck.mjs`: longest flat 8, none over;
      - `tools/layout-offline/runcheck.mjs`: 20 runs, Boundary 42, 9,371 boxes, all OK;
      - d5-17: 0 / 0 / 0 on the six new or changed models.
    - **Offline** (the live dump plus the drafts):
      - 0 cells reachable outside the edge;
      - 0 perches in the keep-clear zone and 0 dead slits;
      - the 19 main routes at 2.3-27.1 s, with no squeeze under 7.75 and no bend under 90°;
      - Kite Hill by the trail agent with 0 jumps.
    - **The status run against the live place found one bug,** now fixed: A15's decal row asserted Transparency 0 where the live value is 1. The GM reads A15's status line at step 0.
    - **Ratified:**
      - **P1:** HillNorth and HillEast move 1 stud out, so the 10-stud keep-flat zone is flat on the live terrain.
      - **P2:** A08 moves the two fair-edge fences 1.5 east (x 69.25), so the passage past the ScaleBase is 8.75, not 7.25.
      - **P3:** two 1.75-stud dead slits are closed by moves: the open Glasshouse gate leaf to x 82.75, and PumpkinPile_02 and _04 to x 100.5.
      - **P4:** the Boundary is 42 parts, with North in two unions from the reserve. The Map is 845 after stage A and 883 after stage B, of the 900 line.
      - **P6 and #1:** the layout gate is stage-aware.
        - **Stage A** passes on the hill's foot, with R17 and the trail agent proved to the KiteSign's foot.
        - **After B05,** the final proof must show KiteTopTested true, FramesClear 5, KiteTrail Success and RoutesOk 19.
      - **#2:** three widths at 7.75-7.91, against the plan's 8, are accepted as they are. The 3.5-radius planner needs 7.0 and passes. Moving the invisible pole colliders or TrailFence_North would reopen the walkers' 132-leg proof for 0.1-0.25 studs.
      - **#3:** planner guards go in at the first d5-76 run after stage A, up to 6 from the reserve; more than 6 goes to the architect.
      - **#4:** TARGET_OVERRIDE (R19 8 s, R17 28 s) is approved only if Studio's d5-76 reads over the plan's targets.
    - **Next:** the GM's Studio step 0 on Fri 23 Oct, then Drop 4.2, then stage A from Sat 24 Oct, applying the boundary in 187e's order: A28, A21, A22, A23, A06, A24, A25, A26, A27, then A29.
31. **Aiden asked to start the map now, 2026-10-20 evening: "Can we kick it off now? I want the new map in asap".** The layout ships first, on its own: **Drop 4.1.2, "The fair grounds"**.
    - **It is world-only:** stage A minus A04, A05 and A16. Those three go with Drop 5's code (rebase 185; plan 192, option B).
      - No script changes, so the 53 scripts stay v586's bytes and the mirror stays 5c17de9's.
      - Saves stay v3, so restoring v586 is a clean undo.
    - **The order, from tonight:**
      1. Studio step 0's world part: the status run, d41-90 finalize41 (DRY, then real), and the d5-01 baseline.
      2. The terrain scan of the hill's feet.
      3. The boundary in 187e's order, then A29, then the fixes and places (A01-A03, A06-A11, A13-A15, A17-A20).
      4. The layout gate (stage A scope, decision 30): d5-75, d5-76, d41-36 over the 132 legs, the d5-91 round trip, #92's arrival frames, the weigh-in capture, and the computer-player's 12 edge tests and stage A walks.
      5. A board, the preflight, and the ready message for Aiden's Alt+P, targeted Thu 22 Oct, before the season opens.
    - **If the gate is not green by Thu 22 Oct night,** the update ships right after Drop 4.2 instead, and the opening runs on v586's map.
    - **Drop 4.2 is unchanged.** D17 Part 1 needs SeasonState "Open" (drills/d17-save-v4.md:765), so it is written and drilled on Fri 23 Oct after 16:00 UTC, for an Alt+P around Sat 24 Oct. Its E1 checks the scripts, which the map leaves byte-identical.
    - **Drop 5:** stage A will already be live, so its Studio world work starts with stage B on Sat 24 Oct, and Thu 5 Nov gains slack. Decision 28's packaging A is superseded by this, at Aiden's request.
    - **Known effects:**
      - Studio is no longer hotfix-ready as v586 from tonight. Every piece has an undo.
      - The Mill Pond garden opens early as an empty meadow until B01.
      - The Map at the update is 845 of 900.
32. **The fair grounds are built in Studio (reports/v2/194), 2026-10-20 night; the GM rules on the layout gate.**
    - **Built:** 25 stage A pieces; A04, A05 and A16 are held for Drop 5.
      - The Map is 842 of 900 and the Boundary 42 of 45: 21 hedge unions, 20 caps and the LaneGate.
      - The terrain gains 206 cells.
      - The 53 scripts are byte-identical (djb2 sum 108,987,993,995, re-read by the GM), and Lighting is untouched.
      - finalize41 is done: D41Install is "final", and the #64 rows are dropped.
      - The baseline is saved as world/d5-01-baseline.json (4,257 entries).
      - The round trip reads EQUAL on its second run, after a fix to the apply order (A21 and A25 now run after A03).
    - **The edge proofs pass:** WaysOut 0, FaceGaps 0, CapGaps 0, KeepClearHits 0, TerrainOff 0 and Slits 0, over 209,427 reach cells.
    - **The routes:** RoutesOk 19 and RouteSqueezes 0, and KiteTrail reaches the hill's foot with Success and 0 jumps. Against today's map, R10-R14 are 1.2-4.1 s faster and walk-through hits fall from 22 to 4.
    - **Rulings:**
      - **#3, the corner rays:** accepted. A ray that starts inside a neighbouring boundary run counts as closed; 144 such rays at the 12 corners is what a sound edge reads. The geometry is unchanged.
      - **#2, the dressing:** the routes proof runs in the open dressing, the in-season state from Fri 23 Oct 16:00 UTC, and restores "preopen" afterwards.
      - **#1a, the routes:** d5-76 proves each main route along the plan's named path (section 5's Path column) with via-points. It no longer follows the free planner's shortcuts through thin parts it cannot see, which real players cannot take either. With via-points, R06, R07 and R17 read 0 crossings.
      - **#1b, the display props:** two kinds are exempt from RouteWalkThrough.
        - FairArch.Pumpkins: the same class as PumpkinPile_05/_06, which the plan keeps walk-through.
        - The growers' trolley ShowPumpkins: GrowerPumpkin displays that grow at runtime, where making them solid would change 4.1.1's behaviour.

        Where the path allows, the via-points keep the main routes off the growers' row.
      - **#1c, the times:** the plan says its times are string-pulled estimates and that the measured ones become the baseline. R11-R13's targets become 12.5, 15.5 and 14.5 s (TARGET_OVERRIDE), each 3-4 s faster than today.
      - **Guards:** the remaining crossings get planner guards from the reserve of 6: R08's bunting pole, R14's Fence_YardWest end and R18's LanternPost_06.
      - **#6, the walkers' legs:** the 2 failures per dressing (H_FERN to X_Y1, the subject rule) are accepted for 4.1.2. They are pre-existing and identical in the 4.1.1 baseline, and Drop 5's A04 moves Fern.
      - **#8:** SeasonalDecor is 123 (15 trees parked, 4 Orchard unions added), and the playtester's manifest expects 123.
      - **#9:** the summit frame time and the A3 captures are the GM's, with Studio rendering.
    - **Next (report 194b):**
      1. The world-builder adds the via-points, the exemptions, the target overrides and up to 6 guards, then re-runs d5-76 (open), d41-36 and d5-91.
      2. The playtester runs its 8 tests on 4.1.2.
      3. The computer-player runs the stage A walks and the 12 edge tests.
      4. The GM takes the captures, then the board, the preflight and the ready message.
33. **The layout gate passes, and the structural playtest passes 8/8 (reports/v2/194b, 195), 2026-10-21 early.**
    - **194b:** LAYOUT GATE PASS for stage A's scope.
      - The routes are proved along their named paths: 0 crossings, 0 walk-through, slowest ratio 0.985.
      - One planner guard (A30, Guard_LanternPost_06), so the Map is 843 of 900.
      - d41-36 shows only the 2 accepted failures, and the round trip is EQUAL by bucket digest.
    - **195:** 8 of 8 PASS.
      - The edge is closed by independent rays: 3,375 face rays and 4,050 side rays.
      - Every opening is at or over its plan width.
      - The cart route stays inside the edge, 18 or more studs from it.
      - The 53 scripts are unchanged.
      - The boot is clean in play, with the preopen dressing holding.
      - Not seen: the fair's people walking. Studio was not rendering, so a Walk step in motion waits for a rendering session.
    - **Rulings on 195's issues:**
      - **#1, FarmLane (MEDIUM): fix.** The world-builder rebuilds the track as an axis-aligned slab (x -73..-65, z -142..-48), re-records its undo cells, and re-runs the round trip.
      - **#2, plants in a main-path corridor (MEDIUM): fix.** The plan's rule is "No walk-through piece taller than 1 stud stands in a main-path corridor" (192, section 5), and plants are not exempt from it on main paths. Only decision 32 #1b's display props are exempt.
        - R15's via-points move so its 8-wide corridor clears CornStalks_02 and AutumnTree_21's trunk.
        - If they cannot, CornStalks_02 is parked: it is decor, and A18 already moved it once for the cart.
        - d5-76 stops exempting plants on main routes; side paths keep the exemption.
      - **#3, FieldEdgeTidy (LOW): fix.** The world-builder repaints the z -212..-208 row with LeafyGrass and re-records the cells.
      - **#4, Patch 6's proof mark (LOW):** the R04 mark moves to (44, 43). The pocket is pre-existing and needs no world change.
    - **Next:**
      1. The world-builder's round 3 (report 194c).
      2. The computer-player: the walks and the 12 edge tests. They need physics only, so they run without rendering.
      3. The GM's rendering session, with Aiden's click: the people walking, #92's arrival frames, the weigh-in capture, the North meadow and the South stubble, and a high-point frame-time check.
      4. Then the board, the preflight and the ready message.
34. **The playtest fixes are in (reports/v2/194c), 2026-10-21 early.**
    - **FarmLane:** rebuilt axis-aligned; Ground on 26 of 26 centre-line samples.
    - **The Orchard corridor:** R15 is re-routed, clearing CornStalks_02 by 26.7 and AutumnTree_21's trunk by 13.7. Plants now count on main routes, and no other route hits one.
    - **The north edge:** no Mud is left at the hedge's foot. The stripe came from the band row z -216..-212.
    - **R04:** Patch 6's target is at (44, 43).
    - **The proofs:** LAYOUT GATE PASS (RouteWalkThrough 0 with plants counted, slowest ratio 0.993), and the round trip is EQUAL with the terrain back to 1,513,198 when undone. The Map stays 843 of 900, and the 53 scripts are unchanged.
    - **Rulings:**
      - **#2, the lawn's four flower beds** (2 studs, walk-through): they stay exempt for 4.1.2. The plan classes them as flat edging, not blocks (192, section 2), and a player steps over low flowers at the green's edge. Gaps for the walks are polish: buglist #97.
      - **#5, the seed stall's display crates:** the centre-point test stays. The crates belong to the destination's display, as the trolleys do. Solid crates are polish: buglist #98.
      - **#3, the thin margins:** noted. d5-75 and d5-76 are re-run after any change to the walks, the farm yard or the terrain.
    - **Next:**
      1. The playtester re-checks the changed items: Test 4 on FarmLane, the north edge, R15's corridor and R04's Patch 6 target.
      2. The computer-player.
      3. The GM's rendering session, the board, the preflight, the ready message.
35. **The playtest re-check passes (reports/v2/195b), 2026-10-21 early.** All four items PASS on the playtester's own samples:
    - FarmLane: Ground on 33 of 33;
    - R15: clears the plants by 26.7 and 13.7;
    - the north edge: LeafyGrass on 425 of 425 rays;
    - R04 Patch 6: Success at radius 3.5.

    LayoutProof is fresh, and every gate value holds. The tester replayed every route and matched 194c to the tenth of a second. After 194c's undo and re-apply, all 42 Boundary parts and every opening equal their 195 measurements.
    - **Ruling on 195b #1, the Orchard's canopies** (3.0 studs from R15's aisle centre line, with the middle 6 studs clear): they are the destination's own foliage, the trees the picnic sits under. Nothing changes for 4.1.2, as decision 34 ruled for the crates and the trolleys. Widening the aisle is polish: buglist #99.
    - **Next:**
      1. The computer-player's walks and 12 edge tests (report 196, running).
      2. The GM's rendering session with Aiden's click.
      3. The board, the preflight and the ready message.
36. **The play test passes (reports/v2/196), 2026-10-21 early: Level completed: yes.**
    - **The 12 edge tests:** all inside, by 0.74-0.77 studs, at Y 3.65. No recorder sample fell outside any face, and the cap stopped the jump apexes.
      - The test client's keyboard does not move a character: Studio was not rendering, so there was no PlayerModule.
      - The pushes therefore used Humanoid:Move with Jump pulses, the same physics as a held key and three presses.
    - **The 12 walks:** all on the named paths with 0 jumps (JumpsSeen 0 from the official hook), and feet never more than 0.97 above the floor.
      - Ten meet their targets on raw navigation seconds.
      - Walks 6 and 11 meet theirs at the game's WalkSpeed 16 (13.02 and 22.75 s). character_navigation averages about 14.9 studs/s.
      - Plain navigation without via-points hops 3-4.2-stud fences; the named walks never do.
    - **Errors:** 0 from game scripts in 9 sessions.
    - **The helpers:** AgentHelpers, now with CPRecorder, stay installed until the preflight.
    - **Rulings:**
      - **#1, the shut Prize Field can be jumped into before the season** (gate leaf 3.5, corn ring 5.5): accepted for 4.1.2.
        - It is pre-existing in v586, and the window lasts only until Fri 23 Oct 16:00 UTC.
        - Nothing can be taken there before the season: Season_Tend refuses before SeasonState Open.
        - The field's closure before and after the season is decided with the post-season drop, as the plan's Risk Areas say: buglist #100.
      - **#2, a jump-capable pathfinder hops Plot 7's east gate post:** keyboard and thumbstick walkers are unaffected, and the opening walks clean. Polish: buglist #101.
      - **The 5-minute rule:** session 9 ran 12.7 minutes, because two screen_capture calls timed out in play. There was no harm, since nobody else was playing. The GM's rendering session takes captures only once rendering is confirmed.
    - **Next:**
      1. The GM's rendering session, with Aiden's click.
      2. The board.
      3. The preflight: helpers out, LayoutProof out, no Dev*, scripts unchanged.
      4. The ready message.
37. **The rendering session and the look pass, 2026-10-21 morning (reports/v2/193b; captures in art/review-drop4-1-2/captures/).**
    - **The session:** Aiden fronted and clicked Studio, and the client rendered at about 26 fps.
    - **The fair's people walk in the new world:** at the gather 80 s before the bell, the board regular walked 32 studs from the Records Board to the stage, and Rosie, Bert and the family gathered. Play lasted 4.7 minutes, under the lock; no Dev* left, and the Map is 843.
    - **The captures:**
      - #92: no boundary run in the Patch 1 or Patch 4 arrival frames, and every SpawnCameraMark faces inward.
      - The weigh-in backdrop reads as a low hedge line about 300 studs out.
      - The lane's end, the farm lane, the open garden and the two edge fields read as intended (193b).
    - **The must-fix (193b #1):** the four patch HedgeStrips keep d3-31's checker and read as large flat green blocks in every arrival frame, the very thing Aiden asked to remove.
      - The designer's PatchHedge (nine bushes in the hedgerow family, 168 boxes against 146, d5-17 0 / 0 / 0) replaces them inside the same collision box.
      - The GM adds the designer's P3: invisible caps over the strips (4 parts, Map 847 of 900), so no one stands on air over the bushes' dips.
      - The world-builder swaps them in (report 194d) and checks the South stubble seam (193b #2).
    - **Polish:** buglist #102 (the empty garden's "coming soon" hint) and #103 (the plot sign behind a show pumpkin).
    - **GM capture notes:** V1 from about 400 up, and V2 from the road's centre (about (-300, 6, 37)).
    - **Next:**
      1. After 194d, the GM recaptures the arrival frames and the strip view, and checks #92's fill-in in one play arrival.
      2. Then the board, the preflight and the ready message.
38. **The patch strips are hedges (reports/v2/194d), 2026-10-21 late morning.**
    - **The swap:** HedgeStrip_12/_23/_45/_56 are PatchHedge unions in the strips' old boxes (x ±19..±25, z ±48..±98, top 8.5), Box collision, flags as the originals. The v586 strips stay parked in Drop5Stage.Superseded.
    - **The caps (P3):** Cap_HedgeStrip_12/_23/_45/_56, invisible, y 8.5..40, four new rows of A14, so the undo stages them.
    - **The proofs:** LAYOUT GATE PASS, every route as in 194c (19 of 19, slowest 0.993), the round trip EQUAL to the d5-01 baseline, scripts unchanged (53, djb2 108,987,993,995).
    - **The GM's recaptures** (arrival-patch1-hedge, arrival-patch4-hedge, patch-strip-hedge): bushes with orange and yellow flecks where the flat blocks stood. 193b #1 is closed.
    - **Rulings:**
      - **#1, the Patches line:** 274 (273 used), recorded in d5-74 and d5-90. The Map is **847 of 900**, units marked D5 110. Caps stay in Patches, not PlannerGuards.
      - **#2, the South stubble seam:** not in the terrain, the parts or six later renders; most likely a terrain mesh edge drawn while Studio was regenerating. Polish, owner GM: buglist #104.
      - **#3, ReachCells 209,528:** the snap reads the true boxes. Not gated; no change.
      - **#4, the strips' Size reads (50, 10, 6)** with the turned CFrame: every later strip check reads the world box (top 8.5), never Size.
    - **#92 in play (the GM, 2026-10-21 11:51-11:53, two sessions under the lock, each under a minute):**
      - A fresh arrival at Patch 1: ShownSeconds 6.13, ClosedBy Ready, Leaving to Done 3.01 s. The arrival camera is the SpawnCameraMark's, (-46.5, 9.4, -83.8).
      - The frame at Done + 2.97 s (play-arrival-done-plus-3s.jpg) is complete: the PatchHedge strip, the stalls, the arch, Hattie's welcome, and the golden and red trees on the far right, the ones 178 still missed at Done + 0.73. No boundary run is in the frame.
      - The fill-in is no worse than 178's, so #92 stays accepted as it stands.
      - Console: the PlayerData Memory line and the engine's five UIBlox warnings only. Lock cleared, no Dev*, Map 847.
    - **Next:** the board, the preflight, the ready message.
39. **Drop 4.1.2 is ready for Aiden's Alt+P, 2026-10-21 midday.**
    - **The board:** https://claude.ai/artifact/4nwqFx1Go3xgFdsiCyLpMG, published before the clean-up (v1, "Release check: next"), then v2 after the preflight.
      - It answers his ask part by part: the long green blocks, the boundary, and the routes and game spaces.
      - Every before is a Studio capture of the live world (the 15 Oct audit and the 17 Oct boot check); every after is a 4.1.2 capture from 21 Oct.
      - The page claims no more than the proofs show. The lawn's flower beds stay walk-through (buglist #97), so it does not say that nothing walk-through stands on a path.
    - **The clean-up and preflight** (reports/v2/preflight-d412.txt):
      - AgentHelpers absent.
      - ServerStorage.LayoutProof removed; its 19 values are 194d's FINAL LayoutProof.
      - The six parked Halloween CostumeHat Handles were back to CanCollide true (parkedHandlesColliding 6; 0 at 4.1.1's preflight). The route proofs' Edit-time dressing passes flip them (report 141 #8). They are set false again, the same property set as d5-90 MODE "hats", so the release matches v586 there.
      - Scripts: 53 of 53 EQUAL to the mirror at 5c17de9 (djb2 108,987,993,995), and the rows are identical to 4.1.1's preflight.
      - World: 17 of 17 checks as built. Map 847, Boundary 42 with 20 sound caps, Patches 273 with 4 caps and the four PatchHedge boxes, one SpawnLocation, Drop5Stage kept (New 0, Superseded 154, TerrainOld 4). No Dev*, no TextBox. d5-74 PART CENSUS PASS.
      - From here Studio is frozen until his Alt+P.
    - **HQ:** the ask gp-d412-release is open, and the card says the new map is ready.
    - **Next:**
      1. His Alt+P and "published".
      2. The published-versions read in his Chrome, with his OK, and the release record.
      3. Fri 23 Oct: Drop 4.2.
40. **Drop 4.1.2 is live as v634, the game is renamed, and Drop 4.1.3 "The fair's people" opens, 2026-10-21 afternoon.**
    - **The publish** (releases/release-2026-10-21-drop4-1-2.md): v634 at 16:08:25 UTC.
      - It came 28 s after the GM's last Studio write (the parked hats), during the preflight, after board v1 and before the ready message. The board-first order held, and every later call was a read.
      - Verified in Aiden's Chrome with his OK: the Source chunks equal the mirror at 5c17de9, and the +176 instances over v586 equal the two preflights' scan delta.
      - Afterwards Studio closed the place: both connected instances read "Place is not open". The next session starts by checking the reopened place against preflight-d412.
    - **The name:** Aiden renamed the experience "Heavyweight Harvest" and is keeping it. The slug and folders stay giant-pumpkin. Content.ArchTitle ("Giant Pumpkin Weigh-Off" on the fair arch) changes in 4.1.3. The event names ("The Weigh-Off", "Grand Weigh-Off") stay.
    - **Aiden's ask, after playing 4.1.2 live:** "Only 1 spot had a pathway blocked. Easy fix. Another thing I'd like to work on now is getting actual custom npcs using the meshy mcp. We also have this hello popup that covers the actual waving animation. I want to focus this small update on these two things. Help me create the characters".
    - **Drop 4.1.3 "The fair's people":**
      - custom voxel fair people made with Meshy, in his look of 2026-10-17, "Storybook farmers + cat": expressive faces, outfits and signature props for the ten humans, with Marmalade the fair cat as an option;
      - the Say hello button off the person it greets (#95);
      - the blocked path;
      - ArchTitle.
    - **The flow:**
      1. The characters board (report 198, experience-designer). It shows two frames (today's R15 joints, or chibi), Meshy's raw output beside each voxel result, and two placements for the button. Budget: 250 credits of the 1,418.
      2. The blocked path diagnosed offline and drafted as piece A31 (report 197, world-builder).
      3. Aiden's pick, then the build (world-builder rigs and templates; luau-scripter for ActionBubble.place, ArchTitle and whatever the pick needs), the reviewer, the playtester, the computer-player, the board, the preflight, his Alt+P.
    - **The target:** ready before the season opens (Fri 23 Oct 16:00 UTC) if every gate passes in time; otherwise right after Drop 4.2. 4.2's drafts and D17's E1 then take 4.1.3's mirror as their base.
    - **The title, Aiden 2026-10-21:** "yes change the arch sign to Heavyweight Harvest".
      - Studio reopened as "Heavyweight Harvest" (studio 243a5d40). The GM's read-only check: it equals preflight-d412 (53 scripts at the same sum, Map 847, no Dev*, no lock).
      - Done in Studio (GM one-property fixes, read back): the loading splash's Title and the arch's SignGui TitleLabel now read "Heavyweight Harvest". The splash showed the old name on every join, so it changes with the arch.
      - For luau-scripter with the button: Content.ArchTitle, which StageService writes on the arch at runtime.
41. **The blocked path (reports/v2/197), 2026-10-21 afternoon: the Kite track follows the lane.**
    - **The spot:** the Kite track's second leg, drafted straight from the East stubble's south gap (155, 50) to the hill's foot. It runs through the Glasshouse Garden's FenceRun_FrontRight (164.8, 58.2) and FenceRun_East (177.2, 68.7). A player can walk the 8-wide lane beside it, but the dirt leads into the fence. The builder reproduced Aiden's frame from (110, 13, 53).
      - No gate saw it. d5-76 proves planner routes, and R17's planner took the lane by itself; a painted track was never a route.
      - It is the only blocked track: PullTrack, FarmLane, the farm track and the road all walk clear.
    - **Ruling:** the builder's fix over my brief's opening.
      - The track is repainted along the lane: (100, 0) > (155, 50) > (160, 54) > (182, 54) > (274, 150), with the lane leg 6 wide, one voxel row that reads as the 8 studs fence to fence. 0 parts, no fence moved, no script.
      - The reasons:
        - an opening means two crossings and a fourth garden opening;
        - that corner is stage B's regatta watch bank;
        - the engine cannot own a second swap of FenceRun_East;
        - the lane is the plan's own R17 width (8).
      - R17 and the Kite trail agent now plan through the track's points (KITE_VIA), so a track that runs into a fence shows up as a detour.
    - **Added to the apply (197b):**
      - the road's two in-bounds unpainted legs (buglist #106);
      - a gate line: d5-77 walks every painted track's centre line and writes LayoutProof.TrackCrossings, and the LAYOUT GATE requires 0.
    - **Errata:** the track lines in this document's Kite Hill section and in the layout plan's Connection Point 5. Polish: #107 and #108. The blocked path itself is buglist #105.
42. **The Kite track and the road are mended in Studio (reports/v2/197b), 2026-10-21 afternoon.**
    - **KiteTrack:** rebuilt along the lane: its record is 135 cells, and d5-77 reads 0 crossings and paint 61 of 61, narrowest 8.00 at (160, 54).
    - **RoadGaps:** a new stage A terrain record and A20's fifth row. It paints the road's two in-bounds legs (west of the arch, and before the LaneGate) on integer waypoints; 40 cells.
    - **The gate:** LAYOUT GATE PASS with the new line TrackCrossings 0, written by d5-77 and required by d5-90.
      - d5-75 all 0. d5-76: 19 of 19, slowest 0.993, R17 21.6 s along the lane, KiteTrail Success with 0 jumps. The open dressing lasted at most 69 s, 14:19:30-14:20:35 local.
      - d5-74 PASS, Map 847. The d5-91 round trip is EQUAL: 67 of 67 buckets, terrain cells undone 1,513,198.
    - **Applied terrain:** 1,513,374 cells. CountCells moves with the paint pattern, so 197's 1,513,408 is superseded, and the 4.1.3 preflight expects 1,513,374.
    - **The GM's check:**
      - read-only: the lane reads Ground at z 54 from x 158 to 182, the old diagonal inside the garden reads LeafyGrass, and the road west of the arch reads Ground;
      - scripts unchanged, no lock, _G empty, the parked hats non-colliding;
      - a capture from Aiden's spot.
    - **The renderer:** tools/board-layout/terrain.mjs now draws the lane track and the axis-aligned FarmLane (197b #2).
    - **Kept:** ServerStorage.LayoutProof stays for stage B's gate; the 4.1.3 preflight removes it.
43. **The characters board is published (reports/v2/198), 2026-10-21 afternoon: https://claude.ai/artifact/A1xU31TmhC5JAVuM8oW3hF.**
    - **What it shows:**
      - the ten people and Marmalade in Aiden's storybook look, each with a real Content line, an outfit, one prop and a Halloween costume;
      - Meshy's concept, Meshy's mesh and the two voxel frames for each;
      - Direction A, Fair folk: today's R15 joints and limb boxes with a 2-stud head and an 8 x 8 face, so no rig code;
      - Direction B, Storybook chibi: every joint moves and the walks are re-measured, and the wave reaches only the cheek;
      - Marmalade's three options;
      - Say hello mocked in two placements on phone and desktop frames;
      - the build plan.
    - **The GM's review:**
      - read the whole page;
      - looked at the A and B line-ups and Hattie's strip;
      - checked the five shirt colours against Content;
      - confirmed the Meshy balance at 1,197: 221 of the 250 budget spent, no retries, and every task id in the meshy-folk README.
    - **The four picks for Aiden:**
      1. The frame: A recommended.
      2. Say hello: on the name tag recommended. The button docks to the tag's free end, leaves while the person answers, and comes back after Talk.TapCooldownSeconds; #94's step-aside comes with it.
      3. Marmalade: sits, comes alive (recommended), or later.
      4. Mabel's bun or beret, and the props.
    - **Carried into the build:**
      - #2: about 160 more unions at join. The world-builder times one rig on a phone-class client first; the fallback is MeshParts, which need an upload.
      - #3: B7 and the manifest are updated with the pick.
      - #4: the head top rises 0.8 stud, so the stage, podium and growers' frames are recaptured.
44. **Aiden's picks, 2026-10-21, in chat: "A, tag, alive, bun, keep all".**
    - **A, Fair folk:** voxel bodies on today's R15 joints and limb boxes, with 2-stud heads and painted 8 x 8 faces.
    - **Say hello on the name tag:** a 44 px button at the tag's free end. It leaves while the person answers and comes back after Talk.TapCooldownSeconds, with #94's step-aside.
    - **Marmalade comes alive:** 3 parts on the seed stall's counter, a tail flick and a glance (client, FairLife).
    - **Mabel keeps Meshy's grey bun**, and all ten props stay.
    - **The build, in order:**
      1. **World-builder, run 1 (report 199):** Theo alone, staged and reversible, then the load check in play (the #92 method: frames after Done) and the walk, wave, tag and talk checks. It returns a go or no-go for the other nine and Marmalade. The fallback, if unions load too slowly, is MeshParts, which need an upload.
      2. **Experience-designer, build mode (report 200), in parallel:** the docked Say hello GUI structure and the handoff for luau-scripter: the dock, the leave and return, the step-aside, the motion and sound kit, and Marmalade's tail and glance.
      3. **World-builder, run 2:** the other nine and Marmalade, after run 1's go.
      4. **luau-scripter:** ActionBubble, FolkTalk and FairLife from the handoff, Marmalade's ambient, and Content.ArchTitle.
      5. Then the reviewer, the mirror and gate, the playtester (with a manifest for the new rigs), the computer-player, the look pass, the board, the preflight and his Alt+P.
    - **The rule for every Studio step:** staged, so an early Alt+P never ships a half-built cast. Whole rigs swap in one step, and the originals are parked for the undo.
45. **Say hello's structure is built and handed off (reports/v2/200), 2026-10-21 evening.**
    - **In Studio:** StarterGui.ActionGui.TagHello (the 44-56 px wave button that docks to a name tag's free end) and HelloFloat (the labelled float for a person with no tag drawn), both hidden until the code shows them. 51 descendants, no TextBox, the throwaway preview gone. The GM read them back.
    - **The handoff to luau-scripter (report 201, running):** H1-H11 and a 13-moment kit.
      - The dock rules: right, else left, else top; the safe area, the HUD row and the touch zones.
      - The leave and return: the cooldown and the asked-for line, with silent returns.
      - The HUD row yields to the button.
      - #94's step-aside: FolkTalk.onRender, the tagAsideUntil writers.
      - Marmalade's tail flick and glance.
      - ArchTitle. The new Balance and Content keys.
    - **Rulings on the open questions:**
      - **Marmalade's seat:** the counter end Aiden saw on the board. In run 2 the world-builder subtracts StallBody's Drop 1 goods box there (one SubtractAsync, 0 parts, the original parked) and seats her by the meshy-folk README contract. The code skips her cleanly until she exists.
      - **The host's and keeper's engine bubbles:** not protected. Only the hello target and the FolkSay line are.
      - **The Bubble's TalkButton:** the scripter drops it from LABEL_COPY and WIDTH, and the GM removes the instance after review.
    - **Theo's rig** is in place in Studio, mid-run (Fairgoer2 holds 16 unions; ServerStorage.D413Stage exists). Report 199 is pending.
46. **Theo first (reports/v2/199) is a GO; the code passes the gate (201), 2026-10-21 evening.**
    - **The code (201):**
      - H1-H11 are in Studio across Balance, Content, FairFolk, FairLife, ActionBubble, FolkTalk and FairClient. Proved in play: the float, the dock, one UiTap per show, E, the silent return, #94's step-aside, Marmalade skipped cleanly, the arch.
      - The GM checked the tails and the greps (no TODO, no TalkButton reference).
      - The mirror was rewritten from Studio's manifest. 46 scripts came from the committed mirror and 7 from the scripter's installed drafts, each verified by write-mirror against Studio's hash, so the 1.3 MB of source never passes through a context.
      - MIRROR GATE PASSED: 0 findings, schema v3 unchanged (reports/v2/gate-d413-code1.json). Review 202 is running.
    - **Theo (199):** built whole off the Map, swapped in one non-yielding block, and verify-clean. The undo is digest-exact (224327628 over 226 entries).
      - The load: Workspace unions 525 to 540. In 4 of 6 arrivals he drew in the same 0.2-s frame as Fern and Mabel; in the first play after a build, 0.2-0.4 s later.
      - The proofs: feet, idle, walk (a real rota walk), wave, the tag 0.28 above the cap, Say hello, collision as #64, and the Halloween swap in Edit and in play.
    - **GO for the other nine and Marmalade,** with these conditions:
      - Plastic, not SmoothPlastic, for characters (it bleached in the 16.5 sun).
      - One voxel off each toe: the stride dipped -0.186 against today's -0.036.
      - After the ten, one cold-arrival read. If the people pop in later than 1 s after Done, luau-scripter fades the Hub rigs in.
      - The MeshPart fallback (about 173 uploads) is not recommended on this evidence.
    - **The model fixes go to the experience-designer (report 203, offline):**
      - the toes;
      - the head's lowest side boxes against the shoulders (#3);
      - layers regenerated from the boxes (#5);
      - frame A's boxes confirmed (#6);
      - README rule 6 amended for characters (#1);
      - the brightest face colours under the Bloom (#4).
      - Run 2 then builds the nine, Marmalade and Theo again from his fixed model.
    - **A breach, owned by the GM:** to keep its captures working, the world-builder ran world/d4-93-front-studio.ps1 (ALT, then fronting Studio) and the d41-128 PrintWindow burst between about 19:35 and 20:52 UTC, while Aiden was at the machine. The standing rule forbids that, and the GM's brief had not repeated it. The rule is restated to the world-builder: MCP captures only, when Studio already draws; otherwise ask Aiden.
      - 199 #7's proposed fix ("front Studio first") is rejected.
      - One play session ran about 10 minutes when two captures hung.
      - The builder's footprint, by its own account:
        - the front script about 11 times, 20:18-20:52 UTC, each pressing and releasing ALT in the foreground window;
        - the PrintWindow capture 4 times;
        - the burst 8 times;
        - and, after the one allowed retry, three more capture tries in Edit.
      - Its three kit files now state the rule in their headers. Aiden was told.
47. **Review 202: NEEDS FIXES, 2 MEDIUM (reports/v2/202), 2026-10-21 evening.**
    - **#1:** Say hello docks one frame behind a walker's tag, because ActionBubble's step runs before FairFolk moves the people. The fix moves the step after FairFolk and before FolkTalk. The reviewer confirms only FolkTalk reads ActionBubble's per-frame state.
    - **#2:** Say hello can cover the line of the person it is for:
      - a badgeless speaker's card sits where HelloFloat docks;
      - a Top dock covers 18 px of a badged speaker's line.
      - The fix: no offer while the nearest answerable person is the card's speaker, with a silent return after.
      - GM ruling: accepted without another design round. It keeps the board's promise that Say hello never covers the person, and H6 already does the same for a requested line.
    - **Verified correct by the reviewer:** H1-H11 against the code, the Talk flow (no regression), the badge writers, the memory and lifecycle (Marmalade absent, partly built or present), kid safety (no free text, client-local only, ArchTitle the only server-read change), and the cost.
    - **The GM removed StarterGui.ActionGui.Bubble.Buttons.TalkButton:** 21 descendants, the dead UI of 201 #2. No script names it.
    - **Next:** luau-scripter's 201b (both blocks, one install), then the mirror and gate, the reviewer's re-check, and the playtester's list of what is not yet confirmed.
48. **The code passes review (reports/v2/201b, 202b), 2026-10-21 evening.**
    - **201b:** the five blocks are applied exactly (FairClient 15,268 bytes, djb2 3647608799; FolkTalk 44,228 bytes, djb2 246938840), and the boot without TalkButton is clean.
    - **The mirror** is rewritten from Studio's manifest, with 2 scripts from 201b's drafts. MIRROR GATE PASSED with 0 findings (reports/v2/gate-d413-fix1.json).
    - **202b: VERDICT PASS, 0 issues.** The applied code is byte-identical to the reviewer's scratch build, and the other five scripts are unchanged.
    - **Not yet confirmed in play,** for the playtester: #1's dock for a walker, #2's clear line with a silent return, the line protection (b), the Top dock, the 844x390 touch zones, the world tap's return, the far float, and Marmalade once seated.
      - Studio's play viewport was not drawing (ViewportSize 1x1), so these wait.
      - Aiden has been asked to restore the window. No agent may front or resize it.
    - **D17:** its E1 rows take 4.1.3's mirror as their base (decision 40) when Drop 4.2 starts.
49. **The folk models are fixed (reports/v2/203), 2026-10-21 evening.**
    - **The fixes:**
      - **Feet:** 1.0 long. The stride dips -0.009 in the designer's approximate stride; 199's real replay read -0.036, like today's.
      - **Jaw rule:** the head's outer column in its lowest 2 rows. The wave clash is halved to about -0.17, and nothing touches at rest. No eye, mouth, cheek or glasses voxel is lost.
      - **The model files:** layers now equal boxes. d5-17 reads 31 models, 0 / 0 / 0.
      - **Frame A's boxes** are confirmed: they tile today's body on the grid, with the joints untouched.
      - **Plastic** for characters (voxel README rule 6).
      - **Colours:** the six palest skins drop to luminance 0.55, and the eye whites and teeth to #ded7cc, for the Bloom.
    - A rebuild from the cached bakes reproduced all 31 committed models before the edits, so every diff is the fixes.
    - The proof sheet (reports/v2/203-folk-renders/proof-sheet.png) shows arm voxels in the head going 1 to 0 and foot voxels below the ground 4 to 0. The GM looked at it.
    - The designer refused to read Roblox's local cache for the wave's keyframes, rightly: it was treated as credential exploration. The wave was fitted to 199's in-play minima instead; the playtester measures the real one.
    - **GM rulings:**
      - **The arm-cap option is declined.** It lowers the shoulders 0.25, a shape Aiden did not approve. The remaining -0.17 overlap is momentary and mostly hidden behind the raised arm; it is revisited only if a play capture shows it.
      - A remaining halo is judged on the playtester's arrival capture.
      - 203 #5 (the world's SmoothPlastic unions in the 16.5 light) goes to the polish list.
    - **Next:**
      1. World-builder run 2a (report 204), Edit only: the other nine, Marmalade with the StallBody subtract, and Theo rebuilt.
      2. Once Aiden restores the Studio window, the playtester's rendered session covers the play proofs of the rigs (199's kit) and of the code (202b's list).
50. **The cast is built in Studio (reports/v2/204, run 2a), 2026-10-21 night.**
    - **Twelve units, from the fixed models:**
      - the ten rigs (six hub, four templates);
      - StallBody's goods cut by one SubtractAsync, exactly x -40..-39, y 4..6, z 3..6;
      - Marmalade on the counter end.
      - Theo went first, by the new rebuild mode; the other eleven swapped in one non-yielding block.
    - **The proofs:**
      - verify 12 of 12 clean;
      - the undo of all twelve EQUAL by digest, and the re-apply EQUAL;
      - the soles equal the originals', and the head tops at the new heights;
      - the templates' HeadOffsets, with FairFolk.putOn simulated in Edit;
      - the Halloween dress both ways in Edit, with the hats mode setting six Handles false;
      - Marmalade overlaps 0 parts, and the ShopPrompt is untouched;
      - d5-74 PASS: Map 847, Hub 200 of 205;
      - the scripts unchanged (djb2 sum 102,285,578,391).
    - **The GM's read:** each rig is 16 unions (Fairgoer4 15, no cap) with 0 MeshParts and 0 Decals; Marmalade 3 parts; D413Stage.Superseded holds the 11 originals; no Dev*, no lock. Studio draws 0 frames.
    - **Rulings:**
      - 204 #3: the apron, bow tie and scarf painted into the bodies are as the board showed. Confirmed.
      - 204 #2's engine findings go to luau-notes later. GetPartBoundsInBox tests bounding boxes only, and booleans leave slivers, so use IntersectAsync and Mass.
      - The disclosure is noted: an early `find` from the worktree root listed two file names under gamemaster/. Nothing was opened, read or grepped.
    - **Next:**
      1. The playtester's structural tests (report 205, running); they need no drawn viewport.
      2. Its rendered checks and the computer-player wait for Aiden to restore the Studio window.
51. **The structural playtest passes 8 of 8 (reports/v2/205), 2026-10-21 night: 0 issues.**
    - **What it confirmed:**
      - 53 scripts equal the mirror at d8dcbd3, and the 10 remotes are unchanged.
      - Every rig stands on its FolkMark Home, sole on the floor, flags equal to the originals', and the template attributes are intact.
      - Marmalade is seated with 0 overlaps, and FairLife found her at boot (CatWatching false).
      - The stall cut is exactly 4.20.
      - The Kite lane and RoadGaps read Ground, and Terrain cells are 1,513,374.
      - LayoutProof is fresh by re-measurement. All 19 routes were replayed with 0 jumps (R17 21.6 s along the lane), and the edge rays read 0 bad.
      - UI: TagHello and HelloFloat resolve, TalkButton is gone, both titles read the new name, 0 TextBoxes.
      - Tags and config are wired.
      - The budgets hold: Map 847 of 900, Hub 200 of 205.
      - The boot is clean: 0 game-script errors.
    - **Not run:** every rendered check (the folk kit chunks 1, 2a-c, 4 and 5; 202b's list; the captures). The viewport draws 0 frames, and the client's per-frame code runs in the render step.
    - **For the preflight:**
      - ServerStorage.D413Stage holds 2,291 descendants, including the 150 parked MeshParts, for the exact Studio undo. ServerStorage does not replicate, but it ships in the place file.
      - The GM's plan: finalize D413Stage (destroy the stage, clear the D413 marks) at the preflight, once the rendered checks pass. After the release the undo is Version History v634.
    - **HQ:** the ask gp-d413-studio-window is open for Aiden.
52. **Aiden playtested 4.1.3 and asked for the cat's rounds, 2026-10-21 night (21:2x local).** In his words: "studio is up. I playtested. Looks great. Let's add animations to the cat. Let's have him jump off the counter and walk around. Have him randomly come back to the shop owner and be pet. Looks great continue".
    - **4.1.3:** Aiden's own playtest says "Looks great". Studio is drawing (14 frames in 1 s in Edit).
      - The rendered checks run now (report 205b, a fresh playtester; the earlier agents cannot be resumed after this session's restart).
      - Then the board, the preflight (D413Stage finalized, LayoutProof removed, hats) and the ready message.
      - It ships on its own, so the new cast is live before the season opens (Fri 23 Oct 16:00 UTC) whatever the cat's timeline.
    - **Drop 4.1.4, "Marmalade's rounds":**
      - Marmalade jumps off the counter, walks a route near the stall, comes back to Pip at random to be petted, then hops back up.
      - The design runs now (report 206, experience-designer): the loop, a walking voxel model with legs, Pip's petting pose, the motion kit, the world-builder and luau-scripter contracts, and a compact board.
      - Then the build, the code, the review, the tests and its own release.
      - Aiden calls the cat "he", and the studio's text follows.
    - **Aiden confirmed the packaging, in chat:** "keep them separate, ship the cast first".
53. **The rendered checks pass with 0 FAIL, but eight items could not run (reports/v2/205b), 2026-10-22 02:2x UTC.**
    - **Passed (10):**
      - the six hub rigs: feet on the floor idle and walking, the tags 0.26-0.32 above the hat top, the dress;
      - collide (as #64: Fern blocks, the others climb);
      - the Say hello offer (TagHello for the badged three, HelloFloat for the board, never both, one tap sound per first show);
      - the real wave on every rig: the upper arm meets the head by 0.08-0.09 at most (203 predicted 0.17), and the hand and forearm clear the head and hat;
      - the four template clones;
      - the board's and Mabel's own line: hooks cleared, holders hidden for the whole line, Say hello back with no second tap;
      - the step-aside mechanism (badges aside in 0.02 s, back 0.61 s after the card closes);
      - Marmalade's head, tail and watch timing inside their Balance ranges;
      - Halloween in logic, on the hub rigs and the clones.
    - **Not run (8):**
      - the load pop-in;
      - the Say hello press;
      - the face glow at 16.5 for Theo and Hattie;
      - TagHello within 1 px on a walker;
      - the Top dock;
      - the world tap's silent return;
      - which tags meet the card;
      - the play captures for the board.
      - Every play client read RenderStepped 0 and ViewportSize 1x1. FairClient's Heartbeat fallback ran the per-frame logic, so the logic is proved, not the drawing.
    - **The GM's read (02:25 UTC, read-only):** the place is unchanged:
      - 53 scripts, sum 102,285,578,391 (mirror d8dcbd3);
      - no Dev*, no scratch, lock nil, no helpers;
      - Map 847, Hub 200;
      - the Edit camera restored.
      - Edit draws 0 frames in 1.5 s.
    - **Rulings:**
      - 205b #1 (the Host 0.2 stud above her seven marks) is pre-existing and LOW. It is buglist #109, with Drop 4.1.4, where the world-builder is in anyway, so 4.1.3's tested tree stays as it is.
      - The disclosures are noted:
        - the scratch Kit module and the D413Boxes attribute existed 01:50-02:13 UTC and are gone;
        - two captures timed out, and the camera was moved and restored.
      - No window was fronted or resized.
    - **Next:** the eight items, the captures and the computer-player all need a drawing Studio window, and that is Aiden's click (HQ gp-d413-studio-window, reopened). The order once it draws:
      1. 205c: the playtester re-runs the eight items and takes the board captures.
      2. The helpers are installed, and the computer-player walks: arrive, Say hello to a grower, the loop to the first weigh-in.
      3. The board.
      4. The preflight.
      5. The ready message.
54. **Server Fill is off: each server fills to 6 before another opens, 2026-10-22 (Aiden's click).**
    - **The ask:** HQ gp-server-fill (report 138 3.3). Aiden's answers were "Do it with Claude" on HQ and "yes change server fill" in chat.
    - **What happened:** the session's auto-mode permission check refused Claude's change in his Chrome twice (account and standing-rule changes), so nothing changed. Aiden set it himself.
    - **The setting:** Roblox renamed Server Fill "Social Slots". It moved from Roblox optimized to Disable.
    - **Read back by the GM:**
      - on a fresh load of the place's Access page, Disable is checked;
      - develop.roblox.com/v2/places/94361761899405 reads socialSlotType Empty, customSocialSlotsCount 0, maxPlayerCount 6.
    - **The trade-off:** a friend cannot follow into a full 6-player server. While players are few, that is rare.
    - **Undo:** Social Slots back to Roblox optimized on the same page.
55. **Marmalade's rounds: the board is published (reports/v2/206), 2026-10-22.** It is at claude.ai/artifact/GvCRRuQmhVJpoUDMHfmURb (art/board-cat/).
    - **The design:**
      - One 75-s cycle on the server clock: every client draws the same cat, with no remote and no server code.
      - Three short rounds in his corner, inside u 22..62, clear of the cart's restock.
      - Half the time he lies on the counter's end and Pip strokes him: three strokes, eyes shut, a heart per stroke.
      - It changes one thing from Aiden's sketch: Pip pets him on the counter, not at his feet, because the 3-stud counter would hide him.
    - **The GM's checks before publishing:**
      - the whole page was read, and all 29 pictures were viewed on two contact sheets;
      - d5-17 passes Marmalade_Walk clean;
      - marmalade.py rebuilds the sitting cat byte-identical, and the walking cat byte-identical to the file;
      - the changes to build.py and rig_render.py are backward compatible.
    - **Rulings on 206's issues:**
      - #1 (MEDIUM): the client template. ReplicatedStorage.Assets.People.Marmalade is cloned into Workspace.ClientFx.Cat, the Hub drops to 197 of 205, and Drop 5's A16 +3 still fits. The build updates d5-74's Hub count and the playtester's manifest.
      - #2 keeperBusy, #3 UsePartColor at runtime (fallback Transparency 1) and #5 Pip's stroke fit: luau-scripter, in the build's first play check.
      - #4 and #7: nobody on the team can hear audio.
        - The purr stays out (the default).
        - CatBell 9113849445 (speed 1.6) ships only if Aiden hears it in his 4.1.4 playtest and it does not sound like coins; otherwise there is no sound.
      - #6, the sit tipped 35 degrees: shown on the board (today-vs-new); Aiden's call.
      - #8, the corn round's brief clip-through by other avatars: accepted. The round is dropped if play shows it.
    - **Packaging:** the 4.1.4 build starts only after 4.1.3 is published. Studio must hold 4.1.3's tested tree until Aiden's Alt+P, which publishes the whole place.
    - **Next:** Aiden's look at the board and the four dials (defaults set). Then the world-builder (the template, the 21 CatMarks, #109's seven Host marks), luau-scripter (CatRules, StallCat, keeperBusy), the review, the tests, the board, and the release.
56. **The rendered re-run passes (reports/v2/205c), 2026-10-22, and board v1 is up.**
    - **The run:** Studio drew 26 frames a second all through it, in Edit and in play.
    - **Passed:**
      - a real E press on Theo: TheoHello in the same frame, one UiTap, Say hello leaving in 0.27 s and coming back silently after the line;
      - the click on the button and the world tap on Theo;
      - the board regular's Float, with a wave and with a line;
      - the stall frame, with CatWatching true;
      - Halloween on all six hub rigs;
      - the faces at 16.5, with no halo;
      - TagHello within 1 px of its dock on walking Rosie and Bert (max 0.992);
      - the Top dock;
      - the neighbours' tags aside wherever the card meets them.
    - **Ruled:**
      - 205c #1 (MEDIUM) is buglist #110. Say hello overlaps the line card for about 0.2 s at each end of a line; the steady state is clean.
        - It does not block 4.1.3. The quality gate blocks on CRITICAL or HIGH only, Aiden asked to "ship the cast first", and the fix belongs with 4.1.4, which changes FolkTalk.offer for keeperBusy anyway.
        - The board lists it honestly under "On the polish list".
      - Item 9, the load pop-in, stays not run. It needs a capture burst from the loading screen, which is barred while Aiden is at the machine. No hitch exceeded 69 ms, and the request burst cleared in 0.35 s.
    - **The GM's read:** 53 scripts at sum 102,285,578,391, no Dev*, no scratch, lock and seed nil, the camera restored.
    - **The helpers are installed** for the computer-player (207, running).
    - **Board v1:** claude.ai/artifact/7gxR864b7hea1iWAASBGLu.
      - It was published before the clean-up, with "Not yet: wait for my ready message" as its key ask.
      - It has 13 pictures, each viewed. The 205c captures were cropped of the probe's clock bar, and the old cast's row is from 199's original frame.
      - Meshy balance read 1,197: nothing was spent after the characters board.
57. **Drop 4.1.3 is ready for Aiden's Alt+P, 2026-10-22 03:31 UTC.**
    - **The play test (reports/v2/207):** Level completed: yes, with no issues and a clean console.
      - A brand-new player: plant, water, ripe in 34.7 s, weigh. TutorialStep 3 and PumpkinsSold 1.
      - LastLine TheoHello in the same tick as the real E.
      - MabelTip3 0.11 s after a real click on TagHello.
      - CatWatching at the stall, and the stall opens and closes.
    - **Ruled on 207's observations:**
      - The play session ran 8.9 minutes against the brief's 5-minute cap. It was disclosed, the lock was never stale and no other agent played, so it is accepted. A fresh walk to the first weigh-in plus two lines takes about 9 minutes; future briefs give it 10.
      - The stall opens itself on arrival at TutorialStep 3, not at the weigh-in. That is the design since Drop 2, and the walkthrough text was wrong.
      - A tap while another person's card shows hides Say hello for 5 s without a line. This is for 4.1.4's FolkTalk work, with #110.
      - Marmalade is partly behind the stall's right pillar from the CustomerMark. This is for 4.1.4's look pass, since he moves anyway.
    - **The quality gate:**
      - player Level completed yes;
      - no CRITICAL or HIGH open (#110 MEDIUM, #109 LOW);
      - mirror gate 0 findings at d8dcbd3;
      - playtester PASS (205, 205b, 205c);
      - reviewer PASS (202b).
    - **The clean-up**, in one chunk behind the asserts, at about 03:28 UTC:
      - the helpers removed;
      - LayoutProof removed (21 values, all clean);
      - D413Stage removed (2,291 descendants) and its 22 marks cleared, so the Studio undo is now Version History v634;
      - the parked hats already non-colliding.
    - **The preflight (reports/v2/preflight-d413.txt):**
      - 53 scripts EQUAL to the mirror;
      - 7 rows differ from live v634, exactly the 7 changed, with no server row;
      - 22 of 22 world checks: the cast all voxel unions with 0 MeshParts and 0 Decals; Marmalade's three parts and pivots; TagHello, HelloFloat and no TalkButton; both titles; no D413 leftovers; Drop5Stage TerrainOld 5 (197b's RoadGaps record added);
      - the census PASS: Map 847, Hub 200.
      - Studio is frozen from here.
    - **Out to Aiden:**
      - board v2: "Ready for your Alt+P";
      - HQ gp-d413-release opened, gp-d413-studio-window closed;
      - state live_publish entry written.
    - **After the publish:**
      - read published-versions in Aiden's Chrome, with his OK;
      - match the version by the rbxl chunk sizes;
      - write the release record;
      - then start 4.1.4 on Aiden's word on its board.
58. **Drop 4.1.3 is live as v686 (2026-10-22 03:29:24 UTC), verified. An earlier mid-build publish, v671, is on record.**
    - **v686:** published-versions shows it current. Its Source chunks are exactly the reviewed mirror's: 1,265,884 / 15,904 / 60,395, each once, with 50 modules and no helpers.
      - It has 7,741 instances and 121 classes against v634's 7,888 and 124.
      - The scan delta is -153 against the file's -147. The 6 are outside the scanned services and are not identified; chunk bytes cannot be read back.
      - Studio after the publish is unchanged: 7,672 scanned, 53 scripts, the same sum.
      - Aiden pressed Alt+P during the read-only preflight, about 33 s after the one-chunk clean-up landed.
    - **v671 (2026-10-21 23:20:35 UTC):** the same three Source chunks (4.1.3's reviewed code), plus D413Stage and LayoutProof in ServerStorage. That is 10,028 instances, which matches v686 + 2,292 + 1 - 6.
      - It was live about 4 hours with the right code and cast.
      - Nothing the client sees, and no save path, differed from v686.
    - **Record:** releases/release-2026-10-22-drop4-1-3.md.
    - **Updated:** board v3; HQ (gp-d413-release closed, the card says Live Drop 4.1.3); buglist (#95, #105, #106 FIXED); the memory note on early publishes (one-chunk clean-up); STUDIO.md Now; the session log.
    - **Next:** 4.1.4 on Aiden's word on its board. It carries #110, #109, 207's tap-during-another's-card note and the pillar view.
59. **Aiden: "build it" for Marmalade's rounds, and a planning ask for the pumpkins, 2026-10-22 (about 04:00 UTC).**
    - **Drop 4.1.4 is built as the board set it:**
      - Pip about every other outing;
      - petting on the counter's end;
      - three short rounds;
      - no purr, and CatBell only if Aiden likes it in his playtest.
    - **The build runs in parallel:**
      - 209 world-builder: the Marmalade_Walk template at ReplicatedStorage.Assets.People.Marmalade, the 21 CatMarks and #109's seven Host marks. Then it parks today's 3-part Map cat as its last step, staged and digest-undoable in ServerStorage.D414Stage. FairLife's findCat skips a missing cat quietly, so a no-cat moment is harmless.
      - 210 luau-scripter: CatRules, StallCat, keeperBusy and Pip's stroke; the new Balance and Content keys; #110 (Say hello never drawn over a line card); 207's tap note (the person waves). It writes drafts for the mirror.
      - 211 experience-designer, build mode: Assets.Ui.CatHeart.
    - **Then:** the review, the gate, the playtester (structural, then rendered with Studio up), the computer-player, the board, the one-chunk clean-up, the preflight and the ready message.
    - **The planning ask, in Aiden's words:** "In the meantime let's plan on how to make the pumpkins more engaging for the player. They're able to grow them overnight and throughout the week which is great. However, the player is waiting for something to happen rather than taking action to do something. We have a currency as well. Think of ideas".
      - This is 208, a roblox-architect ideas memo.
      - It ranks ideas against the current loop and economy, checks originality with Roblox's own search, and proposes a package for after Drop 4.2's save move.
      - The GM turns it into a page for Aiden to pick from. Nothing is built until he picks.
60. **Aiden picks four pumpkin-play ideas, 2026-10-22:** "I like 1, 2, 3, 4".
    - The four are the GM's first directions in chat:
      1. errands from the fair folk;
      2. patch trouble while it grows (crows, beetles, weeds, cold nights; tap for a growth bonus, never a loss; coins buy a scarecrow or a cover);
      3. pick your keeper (choose which baby pumpkin per vine grows on, or prune for a bigger one);
      4. the perfect pour (a hold-and-release watering band, with coins buying compost).
    - Not picked: 5, tools worth saving for, and 6, help a neighbour.
    - The architect's memo 208 (running) was told by message to design the four as one package: one visit's loop, coins, saved data after schema v4, originality, effort and schedule.
    - Saved progress waits for Drop 4.2.
61. **Pumpkin Play's plan is in (reports/v2/208, roblox-architect), and the page is up for Aiden's picks, 2026-10-22.**
    - **The diagnosis, from the code:**
      - Weight is K × sqrt(growth minutes), so a water's +60 s is worth 1/(2T) of the pumpkin: about +3 lbs on an 8-hour Atlantic.
      - The Prize Pumpkin is one tap a day.
      - Coins have two sinks, seeds and three plots.
    - **The package:** Aiden's four picks, joined by care.
      - Care is per planting: up to five leaves, +50% weight, never lost, never on the Prize Pumpkin.
      - The perfect pour, with compost.
      - Patch trouble, with a scarecrow and covers.
      - Pick your keeper: Heavy, Fine or Sheen.
      - Errands from Pip, Fern, Theo and Mabel: no deadline, printed coins, thank-yous to keepsakes.
    - **The cost:** L. 8 new scripts, schema v5 after Drop 4.2's v4, 0 Map parts.
    - **The target:** Alt+P Fri 20 Nov, after Drop 5 and Drop 4 build 2, before the Grand Weigh-Off weekend. Nothing lands in Halloween week.
    - **Originality:** PASS on 15 Roblox searches. Grow a Garden (16,143 online) has cans and quests; no pumpkin grower has players; the keeper pick turned up in no search.
    - **The GM's page:** claude.ai/artifact/DttukhYtLYpE5yPGUbQchY (art/plan-pumpkin-play/), with five lettered picks, each with a recommendation, and the money OK.
      - The GM widened the memo's pricing gate to the scarecrow and covers, which also turn coins into care.
      - It also notes that coins already buy weight today through dearer seeds.
    - **HQ:** gp-pumpkin-play-picks opened, and the card gained a Pumpkin Play row.
    - **State:** pumpkin_play.waiting holds the design picks, the pricing OK and the two later Alt+Ps.
    - **Next:** Aiden's one-line answer. Then the architect's blueprint (TYPE C) and the experience-designer's picture board, as paper and art only until Studio is free.
62. **Drop 4.1.4 is built, and its code is in review, 2026-10-22.**
    - **209, the world** (verified by the GM's read-back):
      - the template has 8 unions and 7 pivots;
      - 21 CatMarks, with positions equal to marks.json;
      - the seven Host marks are at centre y 0.90, so her soles are simulated at 1.00 (#109);
      - the old cat is parked whole in ServerStorage.D414Stage, with a digest-proved round trip;
      - Hub 197, Map 844, census PASS.
      - 209 #2 is accepted: until StallCat is in, the counter shows no cat, never two.
    - **211, the heart:** CatHeart is in studs, with a CanvasGroup, Enabled false and no script. Its handoff went to 210.
    - **210, the code:**
      - CatRules and StallCat are new; six scripts changed, client and config only, with no remote and no schema change.
      - The mirror was rebuilt from the scripter's drafts against Studio's manifest: 55 scripts at 80b5094, 0 hash differences.
      - The gate PASSED with 0 findings.
      - Proved in play without a drawn viewport: the Mid tier, Pip's 8.6-s beat (stroke fit within 0.08 stud of the cat's back), the eyes' runtime tint, keeperBusy, the hats clear, #110 by frame order, and 207's tap note (the person waves).
    - **Rulings:**
      - 210 #1, Pip's hands up to 0.46 inside the Counter along his lane, hidden below the counter top from the shop side: buglist #111, LOW, a world fix (lane marks to x -42.6) that the GM may take before the board if the review finds nothing else.
      - 210 #2: the contract's list wrongly named a TalkPrompt on Pip. No code.
      - 210 #3 (MEDIUM) and #4: they need a drawn viewport for the playtester's rendered run, which is Aiden's window.
      - 210 #5, CatBell's Sfx group: for the reviewer.
      - 210 #6, a play session of 5.1 minutes: disclosed, accepted.
    - **Next:** luau-reviewer 212, then the playtester (structural first, needing no drawing).
63. **Drop 4.1.4's code review passes (212 NEEDS FIXES, then 212b PASS), 2026-10-22 07:2x UTC.**
    - **The three fixes:**
      - 212 #1, MEDIUM: the slow blink never fired, because each 4-s watch spell restarted its 8-14-s timer. It now runs while the player is in range.
      - #2, LOW: CatBell moves to Sfx's World group.
      - #3, LOW: CatRules' window check now covers Pip's beat.
      - 210b installed exactly the reviewer's blocks. The Sources equal its trial build byte for byte.
    - **The GM's read:** 55 scripts at sum 118,879,002,620.
      - The mirror's manifest was updated in place for the three, and its sum was checked against Studio's.
      - The mirror is at 2748546. The gate PASSED with 0 findings (gate-d414-fix1.json).
    - **The review's "not confirmed" list goes to the playtester's rendered run:** the blink, the Near tier, the hearts, the bell, ReducedMotion, #110 by K.geo, and the Halloween flip during a beat.
    - **Step 4b (UI polish) is skipped.** No ScreenGui changed; CatHeart is a world BillboardGui built by the designer.
    - **Studio drew 0 frames at 07:24 UTC,** so 213 is structural. Its rendered run and the computer-player wait for Aiden's window: HQ gp-d414-studio-window, opened for his morning.
64. **The structural playtest of 4.1.4 passes 8 of 8 (reports/v2/213), 2026-10-22 08:xx UTC.**
    - **What it proved:**
      - 55 scripts equal the mirror (sum 118,879,002,620);
      - the template, the heart and the 21 CatMarks are as built;
      - the remotes are unchanged;
      - the proofs and the census pass;
      - no fair route is crossed by a round (nearest R18, 4.78 studs);
      - configProblems and compileAll are empty;
      - the boot is clean.
      - Every round's CatState and KeeperPet timeline matched CatRules within 0.034 s, with Pip home exactly, his hat on and the bell in the World group. The Near tier's logic ran with a pointed camera: the yield, hearts (at most 2), the glance, and two slow blinks 12.1 s apart (212's fix at work).
    - **Not run (Studio drew 0 frames):** the whole rendered list. TweenService does not step without frames, so the hearts' rise and fade could not be sampled.
    - **Rulings:**
      - 213 #1, the head into the Counter face at the hop up, shows on the shop side, so it is fixed now: buglist #112. CAT_TAKEOFF moves to x -35.7 in 209b (world-builder, resumed).
      - 213 #2, paws in the counter top during the stretch: buglist #113, for the rendered look pass.
      - The disclosures are noted: a 5.3-min session, scratch clones made and destroyed in-call, and one console error line from the harness's own VM copy, not the game's.
    - **Next:** 209b, then the rendered run with Aiden's window (HQ gp-d414-studio-window), then a designer look at its captures, the computer-player, the board, the clean-up and the preflight.
65. **Aiden answers Pumpkin Play's picks, 2026-10-22: "A, A, A, A, A, OK".**
    - **What he chose:**
      1. One update, Alt+P target Fri 20 Nov (latest Tue 24 Nov). The v5 save update ships alone first as Drop 5.2, about Sat 7 Nov.
      2. The Prize Pumpkin is unchanged this season; its pour waits for next season.
      3. Errands give thank-yous that become the givers' keepsakes.
      4. The numbers stay as memo 208's 4.3 set them.
      5. The names stay as set.
    - **The money OK:** the pricing gate as the page asked it is approved.
      - The Brass Watering Can doubles a pour's growth, not its care.
      - Coins buy compost, a scarecrow and covers, which add care.
      - The Prize Pumpkin stays purchase-proof.
    - **Records:** HQ gp-pumpkin-play-picks is closed. state.json pumpkin_play's design and pricing waits are RESOLVED.
    - **Next:** roblox-architect report 215, the full TYPE C blueprint (paper only; Studio is held by 4.1.4's tests, then Drop 4.2 and Drop 5). After that, the experience-designer's picture board and offline models in the paper window to Sun 1 Nov.
66. **4.1.4's rendered run passes (reports/v2/213b), 2026-10-22 12:53-13:21 UTC, with Studio drawing at 26 frames a second.**
    - **Passed:**
      - CatTier Near with the player's own camera, and whole outings within a frame of CatRules;
      - the hearts drawn: at most 2, rising 0 to 1.2, the pop 0.6 to 1, staying 35 px under Pip's plate;
      - two slow blinks 9-10 s apart, 0.62 s each;
      - the bell on every landing in the World group, and the dust on floor landings only;
      - #112 cleared: Head 0.046 (box bound), with the head and ears clear in the picture;
      - #110 measured with a K.geo rebuilt from 205c's description: 0 overlapping frames at all six transitions, where 205c had 6-8;
      - the Halloween flip mid-stroke: CostumeHat on, 0 drift, the badge refit, no error.
    - **Not run:** ReducedMotion, which a script cannot set; its branch was read.
    - **Rulings:**
      - 213b #1 (LOW): the heart is disabled at about 18% opacity on its last frame. Buglist #114, deferred to the next code drop, so 4.1.4's reviewed code stays as tested.
      - 213b #2 / #113: the paws in the stretch read only from a close, low camera. Accepted for 4.1.4.
      - The disclosures are noted: the dev hooks and seeds were cleared, the camera holds ran in the play client only, and the Edit camera was never moved.
      - The note about the Assistant plugin resetting a Scriptable camera after every execute_luau goes to luau-notes when it next has room.
    - **The helpers are installed** for the computer-player (214, running).
    - **Board v1** (claude.ai/artifact/Pd8iUR8dUXQrWzpAeS1T8S) was published before the clean-up, with "Not yet: wait for my ready message".
      - It has 9 pictures, each viewed on a contact sheet. Two were left out: the close stretch evidence, and a frame blocked by passers-by.
      - Its sound row asks Aiden to listen for the collar bell in his playtest.
67. **The 4.1.4 play test could not run: Studio stopped drawing (reports/v2/214-...-not-drawing), 2026-10-22 13:41 UTC.**
    - Edit drew 26 frames a second at 13:29 UTC. From 13:41, the play client read RenderStepped 0 and ViewportSize 1 x 1 for 85 s, and Edit read 0 at 13:45 and at the GM's 13:46 check. The window, not the game.
    - The computer-player stopped at the draw check and sent no input; the spawn state was clean. It is ready to re-run, with its harness compile-tested.
    - The GM removed the helpers at 13:46, so Studio stays release-clean while waiting; they go back right before the re-run.
    - D414Stage stays until the preflight. The census flag CAT_STAGE_FINAL is set for after it.
    - Aiden is asked to bring the window up again, keeping the display awake (HQ gp-d414-studio-window stays open).
    - For luau-notes, next time it has room, from 214's notes:
      - in Edit, Players.LocalPlayer is the Studio user, not nil;
      - GuiService:GetScreenResolution throws in the Client VM;
      - read the draw state right before start_stop_play, not only at pre-flight.
68. **Pumpkin Play's blueprint is filed (reports/v2/215, roblox-architect, filed verbatim), 2026-10-22. Studio drew again at 13:59 UTC, so 214 re-runs.**
    - **The blueprint (1,239 lines) passes the completeness list:**
      - the header "PUMPKIN PLAY — Architecture Document" and the HOOK;
      - ORIGINALITY CHECK PASS: 3 re-run Roblox omni-searches plus memo 208's 15;
      - CONTENT LABEL TARGET Minimal; KITS USED none;
      - PART BUDGET 885: Map line 900, and Drop 6 adds 0 Map parts. Client-local is 267 of 290 with every cap met at once. Map plus client-local is 1,175, under 1,200;
      - remotes validated server-side; a PLAY-TEST WALKTHROUGH; drills D27-D34; ARCHITECTURE COMPLETE.
    - **What it settles:** care is the one new rule, W = floor(K x sqrt(growth minutes) x (1 + care/1000) x keeper weight). The four picked ideas all feed it.
    - **The order of the work:**
      1. Paper and art until Sun 1 Nov.
      2. Drop 5.2 (schema v5, PlayerSchema and PlayerData only): Alt+P about Sat 7 Nov.
      3. Drop 6, built behind Balance.PatchPlay.LiveEnabled. The GM's last preflight write turns it on. Alt+P Fri 20 Nov, latest Tue 24 Nov. If build 2 runs to its deadline, Drop 6 moves to Tue 1 Dec and opens the Frost Fair.
    - **Gates:** none new.
      - Its two live_publish asks fill in state.json pumpkin_play's two LATER entries, which stay LATER until each build is ready.
      - The money is covered by Aiden's OK.
      - The Meshy crow and snail (about 10-20 credits) fall under the standing OK, and the spend will be reported.
    - **Four proposals for Aiden's review, not gates.** They go on the picture board, where he can change them:
      1. Mabel's keepsakes hang on the gate post (a prize ribbon, then a champion ribbon), apart from build 2's medals on the rail.
      2. The pour works from the bubble's Water button, R and the gamepad's X. Memo 208's "hold on your own pumpkin" is dropped as fiddly on phones.
      3. Others see your troubles, scarecrow, leaves, keeper icon and keepsakes, but not your can's pour.
      4. The bubble's order is Keeper, Fix, Weigh, Water, Boost, Compost, three at a time.
    - **Next, paper only** (Studio stays with 4.1.4, then Drop 4.2 on Fri 23 Oct, then Drop 5 on Thu 5 Nov):
      - the experience-designer's picture board and handoff;
      - the offline voxel models;
      - luau-scripter's Drop 5.2 drafts (drafts/d52/) and drill D27, which luau-reviewer reviews on paper by Sun 1 Nov.
    - **214's re-run:** the GM read 39 frames in 1.5 s at 14:03 UTC (viewport 1651x1153, lock nil), put the helpers back, and resumed the computer-player with the same brief.
69. **Drop 4.1.4 is ready for Aiden's Alt+P, 2026-10-22 14:26 UTC.** The play test passed (reports/v2/214, filed verbatim), the one-chunk clean-up ran, and the preflight is EQUAL (reports/v2/preflight-d414.txt).
    - **214: Level completed yes.** The re-run was 14:05-14:15 UTC, with Studio drawing 25.7 frames a second. Every key and click was real input.
      - The first weigh-in: TutorialStep 3 and PumpkinsSold 1, with the camera back in 3.6 s.
      - Say hello on Theo: LastLine TheoHello in the same tick as E; the holder back 0.04 s after the card left (#110).
      - The buy: TutorialStep 4.
      - One whole lantern + pet outing at the CustomerMark, every transition within 0.04 s of CatRules and of 213b.
      - The ShopPrompt, the E bubble and Pip's badge anchor were unchanged on all 823 frames, and E opened the stall during an outing twice.
      - The GM checked: Edit only, lock nil, no Dev*, no ClientFx, 57 scripts (55 plus the helpers).
    - **Rulings:**
      - **214 #1 (Pip's plate off for 312 frames) is designed: no change, no buglist entry.**
        - FairLife.badgeAside (report 155 #19) keeps an NPC's plate aside while its own chat bubble shows: BubbleDuration (15 s, read in Studio) plus 0.5 s.
        - Pip said KeeperThanks after the buy at 14:10:25. From the sampler's start at 14:10:28.76, that left about 12.1 s, which is 312 frames at 25.7 frames a second.
        - Later outings had no buy, so no bubble and 0 changes.
      - **The +10 coins** were the weigh-off's thank-you (Contest.ThanksMinCoins 10).
      - **#109's soles** cannot be seen in this walk (the Host greets for 20 s). 213's Edit proof (1.0000 at all seven marks) and the preflight's HostMarks 0.90 stand.
    - **The clean-up**, one Edit chunk at about 14:22 UTC (scratchpad d414pf/cleanup-d414.luau):
      - AgentHelpers removed;
      - ServerStorage.D414Stage removed (7 descendants). The undo is now Version History v686;
      - no D414 or Dev leftover;
      - the six parked hats were already non-colliding.
    - **The preflight:**
      - EQUAL, 55 of 55, against mirror 2748546 (djb2 sum 118,879,002,620).
      - 9 rows differ from live v686, as expected: CatRules and StallCat (new), Balance, Content, ActionBubble, FairLife, FolkTalk, Sfx, FairClient. No server row differs.
      - 23 of 23 world checks pass, and the census passes with CAT_STAGE_FINAL true: Map 844, Hub 197, nothing parked.
    - **After the preflight:**
      - board v2 (version 1792679159-fc48) reads "Ready for your Alt+P";
      - HQ gp-d414-release is open, and gp-d414-studio-window and gp-d414-cat-board are closed;
      - the live_publish entry is in state.json drop4_1_4.waiting.
    - **For luau-notes, next time it has room, from 214's notes:**
      - parallel tool calls in one message run in the listed order, so list the input first and the waiting read second;
      - a monitor's per-key log cap can drop a state machine's later states.
70. **Drop 4.1.4 is live as v723 (2026-10-22 14:23:28 UTC), verified (releases/release-2026-10-22-drop4-1-4.md).**
    - **When:** Aiden pressed Alt+P about a minute after the one-chunk clean-up, during the read-only preflight and before the ready message (the memory note aiden-publishes-on-gates-passed). It is clean, because nothing wrote to Studio after that chunk.
    - **Proof,** read in his Chrome with his OK ("published, ok to check Chrome"):
      - published-versions lists v723 as current, and nothing between v686 and it;
      - the place file is 2,496,338 bytes, 122 classes, 7,785 instances;
      - the Source chunks 1,359,544 / 15,904 / 60,916 equal the preflight rows at mirror 2748546, with 52 ModuleScripts (no helpers);
      - +44 instances over v686, the same as the preflight scans' +44;
      - the post-publish Studio read is unchanged.
    - **Records:**
      - buglist #109, #110 and #112 are FIXED;
      - board v3 reads "Published: v723";
      - HQ gp-d414-release is closed and the card reads "Live · Drop 4.1.4";
      - state.json drop4_1_4 is LIVE, with its live_publish wait RESOLVED.
    - **The undo** is Version History v686.
    - **Next:** the season opens Fri 23 Oct 16:00 UTC; then Drop 4.2 (cron d51d5094) and Drop 5; Pumpkin Play stays on paper.
71. **While the clock runs, Aiden's "1, 3 and 4 today, 2 and 5 into Drop 5" (2026-10-22).** The menu was put to him after Roblox's public count read 1 visit, 1 favourite and 0 votes. His picks:
    - **1, the first players for the opening:**
      - a new store description, 936 characters, in releases/description.md, for his paste;
      - fresh pictures for his thumbnails and the ad mock-ups (the picture run, after 218);
      - the 50-credit ad test of report 102, put to him as yes or not yet;
      - friends, his own call.
    - **3, the blind play** of live v723 at phone size on the opening day: report 218, waiting on his shorter Studio game view (device-view-v2 refuses a viewport over 965 px tall, and it is 1,153).
    - **4, the Pumpkin Play picture board:** report 216, experience-designer, paper only, running.
    - **2, a one-player server that feels alive: report 217 (roblox-architect, TYPE C, filed verbatim), accepted.**
      - **The finding:** the fill is already live. Drop 4.1's B3 (MUST M2, GrowerBeds, live since v570) gives a solo server's free beds Fern's, Theo's, Rosie's, Bert's and Mabel's giants from the opening, as sprouts that grow by the same tend rules.
      - The backlog line behind the GM's pitch was older than 4.1, so next_planned's line is marked DONE.
      - Drop 5 takes F1 (each grower's routine on its sign) and F2 ("Players' top Prize Pumpkins").
      - **The GM takes P1:** a weigh-off nobody entered still ends with the growers' bows. ContestService runs the ceremony at every boundary and grants to player entrants only; drill D35 proves it. It changes Drop 2's "quiet reset" presentation, never a prize, place or standing.
      - **The GM takes P2:** "Be the first today!" on Drop 5's game signs.
      - **Not taken:** P3, the Records Board's single invitation.
      - The start line stays, with no head start for the growers.
      - No gate; Drop 5's live_publish covers it.
    - **5, the polish a player would notice,** routed by the GM (bug fixes are not architecture) in state.json drop5.polish_from_item5, riding Drop 5's own steps:
      - world-builder: #64, #86, #85, #97, #98, #103, #111;
      - luau-scripter: #114, #75, #73, #65, #31, #91, #72;
      - ui-designer / experience-designer: verify #94, then #87, #88 and a phone text sweep (#44, #48, #7, #8, #9, #10, #26, #60, #61, #62);
      - 218's findings join the list.
72. **Pumpkin Play's picture board is up (reports/v2/216, experience-designer, filed verbatim), 2026-10-22: claude.ai/artifact/FVmx4Cng2YJb322VprRWb6, private.**
    - **What it is:** 56 frames and 72 images, one direction, since Aiden chose "A, A, A, A, A, OK". The four proposals are drawn with their "Or" and a one-line reply.
    - **The images:** 28 offline voxel renders, 4 marked Studio captures and 40 pictures. Stand-ins are marked, and no Meshy was used.
    - **The spec:** reports/v2/216-experience-spec-pumpkin-play.md, 456 lines.
    - **The GM's checks before publishing:**
      - all 72 images viewed on five contact sheets;
      - the whole page read;
      - no script, Google Fonts only, light and dark tokens, the 16 px gutter.
    - **Verdict:** accepted. PRINCIPLES CHECK is PASS on 7 of 9; Every action answers back and Phone first are RISK, both carried in the issues.
    - **The 13 issues** go to the architect's 215 revision 2 once Aiden answers the proposals (state.json pumpkin_play.board_issues).
      - #1 is the one that needs his answer: proposal 4's bubble order against 215's own LayoutOrder. The designer leans to the LayoutOrder, which keeps Weigh at the right end, because Weigh harvests with no confirm.
      - #2 (the tube's place), #3 (the babies' order) and #4 (Pip's ask hidden by the stall panel) are MEDIUM.
      - The rest are LOW.
    - **Nothing built,** no gate raised.
73. **Aiden answered the board: "1 yes / 2 yes / 3 yes / 4 you pick the best choice" (2026-10-22).**
    - **1-3 as drawn:** Mabel's keepsakes go on the gate post, the pour comes from the Water button (R, X), and others see troubles, the scarecrow, leaves, the keeper icon and keepsakes, but not the can.
    - **4, the GM's pick:** the UI Brief's LayoutOrder, Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6.
      - Weigh harvests with no confirm, so it stays at the right end, where today's players tap it.
      - The pick priority and the three-button limit are unchanged.
      - This is the board designer's lean too.
    - **Next:** roblox-architect report 215b, revision 2. It folds the answers, board 216's 13 issues, and the spec's 10 differences and 7 open questions into one blueprint (paper only). HQ gp-pumpkin-play-board is closed.
74. **Pumpkin Play's blueprint revision 2 is filed and accepted (reports/v2/215b, roblox-architect, verbatim, 1,668 lines). It supersedes 215 as the build's single source of truth.**
    - **The GM's checks:**
      - the header and markers (HOOK, ORIGINALITY CHECK PASS carried, Minimal, no kit, PART BUDGET 885);
      - "Changes from revision 1" with 25 sourced lines;
      - one bubble order only: proposal 4's string is gone, and the LayoutOrder is in A6, the UI Brief, Test 5 and the answers;
      - every remote row validated server-side;
      - a PLAY-TEST WALKTHROUGH;
      - WAITING ON AIDEN only the two LATER live_publish asks, the Drop 6 one now asking him to listen to the eight new sounds;
      - ARCHITECTURE COMPLETE.
    - **Readings to note:**
      - C1 takes "left post" literally as seen from the walk, so the south row's ribbons hang on the east post.
      - C12 widens the goal chip to 300 px for every kind. The fallback is Errand only, if Test 5 finds the row too wide at 667x375.
      - C16 means "once" per session until the first thank-you, since there is no seen-flag in v5.
    - **Next, paper:**
      - the offline voxel models (babies, crow, beetles, weeds, runner, snail, scarecrow, covers, compost sacks, keepsakes);
      - the Meshy crow and snail under the standing OK, spend reported;
      - the 29 portraits;
      - luau-scripter's Drop 5.2 drafts (drafts/d52/) and drill D27, reviewed on paper by Sun 1 Nov.
75. **Aiden's playtest of 4.1.4 and blind play 218 (2026-10-22).**
    - **Aiden's playtest:** about 22:28 UTC, after his own Studio play session on the v723 build: "gotcha I do see Marmalade moving. Looks great lets move onto the next thing". The collar bell is still an open listen.
    - **Blind play 218** (computer-player, blind, filed verbatim, with the GM's read-out 218-...-gm-readout.md):
      - **The setup:** live v723 on the opening day's clock (DevSeasonClock 1792772400) at 1651x1153. The phone view was skipped on Aiden's "go" at the current size.
      - **The run:** 30 rounds and 14.5 minutes. The first weigh-in came at 3 min 12 s and the Green ribbon at 9 min 52 s, with no game-script error. "Would you come back: Yes."
      - **The friction:** the stall from its south side, 4 minutes. Buglist #85 is widened to that side.
      - **Added to Drop 5's polish:** #85's widening, #33 (Pip's line under the awning) and #115 (a blank bubble at the bottom-left, new).
      - **Already listed:** #65, #73, #87 and #31.
      - **Designed, no change:** the banner's slide-in (BANNER_FROM_X -0.5), the scale's count-up (73 on the way to 76) and the cart's restock.
    - **Clean-up:** the GM stopped play at 22:51 UTC, and the next Edit call cleared DevSeasonClock and DevPlayLock (no Dev*, no ClientFx, 55 scripts).
    - **The picture run (219)** waits: Studio drew 0 frames from 22:52 UTC. The helpers were installed, then removed again to keep Studio release-clean. Aiden is asked to click into Studio.
76. **The picture run is done (reports/v2/219, computer-player, filed verbatim), 2026-10-22 23:01-23:42 UTC, after Aiden's "studio is up". The ads are back on.**
    - **The pictures:**
      - all 10 listed shots plus 4 extras, with alternates: 69 captures, 0 timed out;
      - no HUD and no avatar in any kept frame;
      - three sessions on dev clocks: the opening day's Golden Hour, a Halloween-week Lantern Night, and late season, when the growers' giants weigh 11,200-25,380 lbs.
    - **Staged moments,** listed in its FALLBACKS: the pinned cat and the stroke loop, the cart timed under the arch, and the family hidden client-side in one frame. Fair folk never walk near the arch, because folk beyond 150 studs are parked.
    - **Issues, all LOW:** the cat's heart rising through Pip's plate from the customer side; the in-world "NEW PLOT 300 coins" sign (keep it out of ads); one Edit capture that drew "HARVE T"; the Golden Hour sparkle landing on frames.
    - **Clean-up:** the GM removed the helpers at 23:46 UTC (55 scripts, no Dev*, no ClientFx).
    - **The files:**
      - 20 picks copied to art/promo-2026-10-22/raw/ (1546 x 1080);
      - 16:9 cuts in art/promo-2026-10-22/16x9/: band y 105-975, 03b from y 100, scaled x1.242 to 1920 x 1080, for Aiden's thumbnails.
    - **The ads:**
      - Aiden's "great let's get these ads started soon" puts report 102's 50-credit, 5-day test back on.
      - His "fill in the campaign in my Chrome when ready" means the GM fills Ads Manager and stops before the launch; the credits and the launch are his.
      - The live icon (TN3, HEAVYWEIGHT HARVEST) was saved with his OK as releases/icon-512-heavyweight-harvest.png.
      - experience-designer report 220 is making the 8-10 finished ads and board v2.
77. **The season-opening ad test is published, and the store's pictures match the current game (2026-10-23 UTC, Aiden's evening of the 22nd).**
    - **The ads:**
      - Aiden approved ad set v2 (report 220): "approved. take me to where I get ad credits".
      - Ads Manager sells no credits. It bills in USD after delivery to his card ending 2237, when the balance reaches 15 USD and on the 1st of the month.
      - The GM filled the campaign in his Chrome (01:00-01:08 UTC) and stopped before Publish:
        - "Heavyweight Harvest - season opening test (5 days)", the Engagement goal;
        - all players the game is open to (16+): Ads Manager disables country targeting for this goal, so it runs worldwide, not report 102's five countries;
        - a custom 10 USD daily budget for 5 calendar days (at most 50 USD), from Fri 23 Oct 12:00 PM EDT (16:00 UTC);
        - ads 1-8 attached.
      - Aiden pressed Publish: "published the campaign" (about 01:12 UTC).
      - The spending asks in v2.ads and v2.drop4 are resolved by his word.
      - Next:
        - add ads 9 and 10 on Mon 26 Oct (his Chrome, his OK);
        - read the numbers daily and judge on day 5 by report 102's rules;
        - take 3, 8, 9 and 10 out from Mon 2 Nov only if the campaign is extended.
    - **The events**, on Aiden's ask ("update the event thumbnails to match the current version along with the actual game thumbnails"), each through More > Edit > Change > Update, with the text unchanged:
      - Prize Pumpkin Season (1159766691778003599) = ad 2 One free giant;
      - Lantern Nights (7791160187796193879) = ad 3 Pick a lantern face;
      - The Grand Weigh-Off (4565840890408600331) = ad 5 What will yours become?.
    - **The game's pictures** (the start place's Thumbnails page):
      - **Home Page:** one active picture, ad 2 One free giant. The old launch tile is unticked. Personalization stays off until 1000+ daily users.
      - **Experience Detail Page:** the GM uploaded six all-season ads (1, 2, 4, 5, 6, 7), ordered them with the list's keyboard controls and saved.
      - **Aiden then reordered them himself:** "I modified it. Leave it as is". The public media API reads his order: 1 Meet Marmalade, 4 Meet the growers, 6 Grow one free giant, 2 One free giant, 7 Watch for Marmalade, 5 What will yours become?, all approved. It stays as he set it.
      - **The two launch pictures (GIANT PUMPKIN WEIGH-OFF)** left the page with the save. The GM pressed no Delete: the page's delete reads "permanently delete", which is Aiden's to press. Both image assets still resolve, and releases/thumb-1.png and thumb-2.png hold the same pictures.
    - **Left out on purpose:** ads 3, 8, 9 and 10 are the time-bound ones (report 220's rotation takes them out from Mon 2 Nov), so they stay off pages that stay up all season. Ad 3 is on Lantern Nights' own event.
78. **Drop 4.2 "the save update" is in Studio, drilled, re-checked as written and preflighted: ready for Aiden's Alt+P (2026-10-23, cron d51d5094, after the season opened; decisions 13, 20 and 28-30).**
    - **The season opened on time:** SeasonCalendar reads Open from 16:00:00 UTC (read 16:28 UTC).
    - **Step 0:** finalize41, the d5-01 baseline and A15's status line were already done in 4.1.2's build (report 194). The nine audio keys are picked (report 222).
    - **The base is live v723** (4.1.4's mirror 2748546), not v586: decision 40's rule is read as "the newest live mirror", and review 225 agrees. The E1 chunk is drills/d17-e1-v723.luau (55 scripts; djb2 sum 118,879,002,620 for v723, 119,036,505,463 for 4.2).
    - **D17 part 1 on v723 (report 223):**
      - the v3 fixture is written by the game itself (F 260730858, drills/fixtures/d17-v3-profile.json);
      - a v4 save on v723 is shown read-only, SaveNow is refused, its receipt waits, and the store is untouched (P4 86240651).
    - **The install (luau-scripter, report 224):** the two reviewed drafts were written in one non-yielding chunk, byte for byte (PlayerSchema 9,233 bytes, djb2 2713813554; PlayerData 49,192 bytes, djb2 3294303523). The GM confirmed E1 d42.
    - **D17 part 2 on the 4.2 code (report 223), every line as planned:**
      - a v3 save migrates once, to exactly P4, and keeps its ledger; there is no second migration;
      - the receipt v723 left waiting pays once;
      - v2 and v1 saves reach v4; a receipt during a migrating load waits and pays once;
      - reconcile and the dev seed treat fair, pennants and bests as designed;
      - a v5 save stays read-only.
    - **The mirror (683af02) and its gate:** 0 findings; schema-guard v4 caffd607e8eae291 over the v3 snapshot 63511b45536c0867.
    - **The re-check as written (report 225, luau-reviewer, filed verbatim):** VERDICT PASS, no code issue. Its four LOW record items:
      - #1: the 4.2 ask's undo sentence now names v723 (state.json v2.drop5.waiting, HQ gp-d42-release);
      - #2: Script Analysis did not run, because the MCP cannot read it and this machine has no Luau type checker. Review 225 checked every 4.2 hunk's types by hand on the Studio Sources, and none can cause an error. This corrects decision 17's "Proved only on Fri 23 Oct" line, which named a check that did not run;
      - #3: report 223 carries the reviewer's notes, and the D17 plan's status line reads RUN;
      - #4: the whole-number map comment rides with Drop 5's PlayerData header edit, as 188 #5 does.
    - **The release order** (the memory note aiden-publishes-on-gates-passed):
      - the HQ board line first: the card and gp-d42-release read "wait for my message" (about 18:01 UTC);
      - then the one-chunk clean-up (18:25 UTC): nothing to remove, the parked hats already non-colliding, the install cache cleared;
      - then the read-only preflight and census (reports/v2/preflight-d42.txt): EQUAL 55 of 55 against mirror 683af02 (djb2 sum 119,036,505,463); only PlayerData and PlayerSchema differ from live v723's rows, and both equal drafts/d42; 24 of 24 world checks; census PASS (Map 844);
      - then the HQ card reads "ready for your Alt+P", gp-d42-release moves to "now", and the ready message goes out in chat.
    - **After the publish:**
      - published-versions in Aiden's Chrome, with his OK;
      - the place file's Source chunks: ModuleScript 15 + 4 x 52 + 1,362,326 = 1,362,549 (v723: 1,359,544), with Script 15,904 and LocalScript 60,916 unchanged;
      - a post-publish Studio read;
      - `node T-Interactive/pipeline/foreman.mjs schema-snapshot T-Interactive/games/giant-pumpkin --stage-version <n> --staged-commit 683af02` records the v4 baseline. From then on PlayerSchema.luau is frozen (decision 16).
    - **The undo after 4.2** is the Audience switch to Private plus a roll-forward fix. v723 and every older build show v4 saves read-only (1B.1 on v723).
79. **Drop 4.2 is live as v751 (2026-10-23 17:54:40 UTC), verified (releases/release-2026-10-23-drop4-2.md); the saved-profile baseline is now v4.**
    - **When:** Aiden pressed Alt+P about 3.5 minutes after D17 part 2's last E4. That was before the reviewer's re-check, the board line, the clean-up, the preflight and the ready message (the memory note aiden-publishes-on-gates-passed). His "published" came at about 22:39 UTC, after the ready message.
    - **It is clean,** because nothing that saves with the place was written after that E4. The reviewer only read. The clean-up removed nothing, set no hat and cleared only the install cache, which is never saved. So the preflight and review 225 describe v751.
    - **Proof,** read in his Chrome with his OK ("yes"):
      - published-versions lists v751 as current, and nothing between v723 and it;
      - the place file is 2,497,158 bytes, 122 classes, 7,785 instances (v723's counts);
      - the Source chunks 1,362,549 / 15,904 / 60,916 equal the preflight rows at mirror 683af02, with 52 ModuleScripts (no helpers); v723's ModuleScript size (1,359,544) is absent;
      - the post-publish Studio read is unchanged.
    - **The baseline:** `foreman.mjs schema-snapshot T-Interactive/games/giant-pumpkin --stage-version 751 --staged-commit 683af02` wrote v4 caffd607e8eae291, replacing v3 63511b45536c0867 (stage v361). The mirror gate re-run against it is clean. PlayerSchema.luau is frozen from here on (decision 16).
    - **Records:**
      - HQ gp-d42-release is closed, and the card reads "Live · Drop 4.2";
      - state.json drop4_2 is LIVE, with its live_publish wait RESOLVED;
      - the memory note gains this case.
    - **The undo** is the Audience switch to Private plus a roll-forward fix, not a Version History restore.
    - **Restart servers:** unknown at 17:54. At 22:40 UTC no public server ran and nobody was playing.
    - **Next:** ads 9 and 10 on Mon 26 Oct; Drop 5 from stage B, for Thu 5 Nov; Pumpkin Play's paper work.
80. **Aiden: "I want drop 5 in asap" (Fri 23 Oct evening, Aiden's time, after Drop 4.2 went live). Drop 5 becomes a fast build, with his Alt+P about Wed 28 Oct instead of Thu 5 Nov.**
    - **Why the 5th was set (rebase 185):** it lined up with the Regatta's featured week from Fri 6 Nov and the ad wave, which Aiden pushed back on 2026-10-18. Studio was held for the 4.x releases, and the steps had slack between them. 185 itself says nothing outside the game depends on the date except the Event. None of this is a hard limit now that 4.2 is live a day early.
    - **The fast order:** 185's REVISED BUILD ORDER, back to back and in parallel where the work is independent:
      - Fri 23 Oct evening, wave 1 at once: luau-scripter step 1 (report 226), world-builder A04, A05, A16 and stage B (227), the experience-designer's build mode (228);
      - Sat 24 to Mon 26: the server, with the reviewer's server lens until PASS; then the client and its lens; the polish items by owner alongside;
      - Tue 27: the gates in full (mirror-gate, ui-designer, playtester 8/8, D18-D26 and re-runs, walkthrough, blind play, fresh eyes with Studio in front, the board, the clean-up and preflight, then the last write Fair.LiveEnabled = true);
      - Wed 28: the ready message. The ad test's five days end Tue 27 on today's build, so its read stays clean.
    - **What is never cut:** reviews, the gates, the drills and the play-throughs (the one-shot rule).
    - **The cut rule:** S1 (the Tractor Pull) and S2 (Kite Hill) are built last. If either would hold the release, it ships a few days later as a follow-up (enabled false, Holes 3). The polish items follow the same rule.
    - **The protection holds:** everything is built behind Balance.Fair.LiveEnabled = false, with new ScreenGuis Enabled false and new buttons hidden, so a mid-build Alt+P cannot touch saves or grants. Aiden is asked not to press it until the ready message.
    - **Featuring:** the Regatta's Off-Platform Featuring needs 7 days' notice, so it starts about Mon 2 Nov at the earliest. The Event can open with the release; it needs a real Mill Pond picture, which exists after stage B.
    - **Downstream:** Drop 5.2 (saves v5, D27) and Pumpkin Play's dates move forward with Drop 5. Their drafts were scheduled after Drop 5's Alt+P.
81. **Aiden picked "Core games first" (Fri 23 Oct about 10 PM his time), so the first release ships the MUST set and a follow-up, Drop 5.1, comes a few days later.**
    - **The question:** what the first release should hold to get Drop 5 out fastest. The options were core games first, aiming for about Mon 26 or Tue 27 Oct, or all five games together, about Wed 28 Oct.
    - **In the first release:** the blueprint's MUST list:
      - the Pumpkin Regatta, Guess the Weight and Lost Ducklings;
      - the Fair Card at Holes 3, its Scope cut row ("With S1 also cut, 3 games and Holes 3");
      - pennants, bests and "Today's best here";
      - props 1-5 and 7-10, the finale pause, the Orchard, Plots 7-8 and the fixes;
      - 217's F1, F2 and P2.
    - **In Drop 5.1:**
      - S1 (the Tractor Pull) and S2 (Kite Hill);
      - S3-S6: the trailer ride, the cheer, the rail pennant pop and the duckling keepsake. Each is lower in the cut order than S1 and S2, so it goes with them;
      - the ~25 polish items (state.json v2.drop5.polish_from_item5);
      - 217 P1, if it is not ready in time.
      Each SHOULD is a config row (enabled false) plus the module and pieces not built yet, as the Scope cut designs it.
    - **The running specialists were told at once:**
      - luau-scripter (226): S1 and S2 enabled false, Holes 3, no Fair_Cheer; the server is FairCardService, FairRoundService, RegattaService, GuessService and DucklingService;
      - world-builder (227): no pull lanes and no Kite Hill game pieces; the S2 lookout stays as the Scope cut keeps it;
      - the experience-designer (228): no CheerButton and no S1 or S2 assets.
    - **Unchanged:** every check (the reviews, the gates, drills D18, D19, D22-D26, the walkthrough, blind play, fresh eyes) and the LiveEnabled protection. D20 and D21 move to Drop 5.1 with their games.
82. **The account's weekly usage limit paused the fast build for about 38 hours; it resumed Sun 25 Oct 18:30 UTC, and the target is now about Tue 27 or Wed 28 Oct.**
    - **The pause:** every agent and the Game Master stopped from about 04:00 UTC Sat 24 Oct until the limit reset at 18:00 UTC Sun 25 Oct (2 PM ET). The world-builder's fix pass (227b) had edited repo files and changed nothing in Studio. The three wave-1 runs together used about 1.5 M subagent tokens in about two hours.
    - **Done before it:**
      - step 1 (report 226), mirrored and gated clean at 32387af (56 scripts);
      - the UI build (228, 228b), all off;
      - stage B of the world (227, Map 868/900).
    - **Resumed:**
      - the world-builder's fix pass;
      - step 2a (FairCardService and FairRoundService) and step 2b (RegattaService, GuessService, DucklingService), two scripters in parallel on disjoint modules against one stated contract. Only 2a writes Balance and Content;
      - the Game Master added the 18 Drop 5 items to Config.Portraits (djb2 19108592). The five Portraits.Loading game frames wait for real Studio captures of the built places.
    - **Rulings:**
      - the gate rail's Pennants row (228 #2) moves to Drop 5.1, because it needs a Map re-layout; pennants still show on the result card, the card tiles and the signs;
      - the client wires only the Game and Prop buttons (228 #1);
      - the fairgames programme row starts Sat 24 Oct 00:00 UTC, still hidden until the fair opens, and FairFeatured's anchor stays Fri 6 Nov 16:00 UTC (226 #2).
    - **Usage from here:** heavy parallel runs spend the weekly allowance fast, and it resets Sundays at 2 PM ET. The Game Master keeps agents efficient (no duplicate dumps or re-reads) and reports if the limit stops work again.
83. **The server reviews (230, 230b): NEEDS FIXES, no CRITICAL. All the fixes go into step 2c (report 229c, running), and the Game Master makes three rulings.**
    - **230 (the core):**
      - #1: the three R1 findings close with step 3. The client must not add Fair_* rows to ClientState.Remotes before Main creates them: ClientState waits with no timeout, so a mid-build publish would hang every client. The client scripter was told before any client file named a Fair_* remote (checked in Studio).
      - #2: Fair_Leave is always allowed (185).
      - #3: the bests nil guard.
      - #4: a rename.
    - **230b (the games):**
      - #1: the guess's lbs on the Player, next to the public lbs off, would give every client the day's weight. So GuessLbs, GuessTrueLbs and GuessBand are all removed; only GuessDay and GuessRevealAt stay, and the guesser gets the rest from row 35. This supersedes the 229b #2 ruling.
      - #2: Fair_Guess's R1 closes with GuessStand.
      - #3: a stroke at GO now counts.
      - #4: a Studio close also clears the players' attributes.
      - #5: the missing keys.
    - **The rulings:**
      - Balance.Guess.SizeJitterShare = 0.02. The reviewer confirmed it is needed and sufficient for the accepted size-read risk.
      - **Balance.Regatta.RushedShare 0.6 -> 0.45, "rhythm beats speed".** At 0.6, a steady rushed rhythm of 0.45-0.50 s finished faster than good strokes on a 0.80 beat and reached three stars. At 0.45, every rushed rhythm (at most 1.28 studs/s) is slower than every good one (at least 1.347 studs/s, at 0.95 s). D19's expected numbers follow FairRules.
      - Both rows go to the client scripter (3a), who owns Balance during step 3.
    - **Main's safety rule (2c):** every new Drop 5 init, join and leave call goes through safeCall or pcall, so a Drop 5 failure can never stop the live game's boot.
84. **Tonight's path to the gates (2026-10-25 evening): the code is complete and clean, and the GM applied two review fixes.**
    - **The code:** steps 2c, 3a and 3b landed. Mirror 70eb25a: 67 scripts, mirror-gate 0 findings.
    - **The reviews:**
      - 230c (the server re-check) and 234 (the client core) came back NEEDS FIXES, with no CRITICAL. Their two real fixes were applied by the GM in Studio as the reviewers' exact edits, and each result matched the reviewer's predicted bytes and djb2: FairCardService.init sets _initialized last (39,498 B, 2852232710), and FairCard waits for a calm card (36,987 B, 4151021252).
      - The cosmetic items move to Drop 5.1.
      - 234b (the four game modules) is running now, read from the mirror.
    - **The drills:** the plan (drills/d5-fair-drills.md, report 232) has 79 checks in four solo sessions, run tonight after the playtester's Test 8.
    - **Ruling on 232 #1:** at RushedShare 0.45, network jitter of ±80 ms on a 0.80 rhythm costs the three-pennant mark in about 13 % of runs (2 % at 0.6). The punch and the lower pennants are unaffected, and the drill stays deterministic. Tonight nothing changes. The blueprint's "no tier changes with ±80 ms jitter" now holds for every tier but the top one, and the top tier's jitter tolerance is a Drop 5.1 tuning item (a graded rushed quality, or a narrower rushed band).
    - **Also for 5.1:** 231c #1 (CountrysideLife has no react hook, so Pat and Splash have no animation) unless review 234b says otherwise; 232 #2 (GuessOpen reads true in the pause, while the offer correctly reads the pause).
85. **Tonight's release (2026-10-25/26, Aiden: "Let's try to compress everything into tonight"): Drop 5's core games reached the ready line at 00:16 UTC Mon 26 Oct.**
    - **The last checks:**
      - the playtester (235): PASS 8 of 8. #1 (the props' react hook) stays Drop 5.1 behind 237's guard (Pat is offered only when the hook exists). #2 (the two new signpost boards' pictures): the clean-up found them already in place;
      - the drills (236): 79 of 79. The 234b fixes (237) went in byte for byte, census 144,947,840,782;
      - the play-through (238): Level completed yes. CardHoles 3 and CardPrizeDay 20764, the prize paid once, two races, an exact guess, the reveal, a duckling.
    - **Two one-property fixes by the GM, each tested in play first:**
      - 238 #2: CardGui.Panel.Games.CanvasSize Y 1.0 -> 0.9. A ScrollingFrame's CanvasSize Scale is relative to its parent, so the tiles grew past the frame; they now fit with 22 px to spare (buglist #119);
      - 238 #1: the guess stand's GuessAnchor y 1.0 -> 4.0. A ProximityPrompt is shown only while its point is on screen (buglist #120). The server's 16-stud reach check only gets easier for a standing player, and the mystery pumpkin's facing flattens the anchor's Y;
      - 238 #3 (a duckling under the pond's water) is LOW, buglist #116, Drop 5.1.
    - **The release:**
      - the clean-up ran as ONE Edit chunk: helpers out, the hats, the two fixes, and Fair.LiveEnabled true as the last write (49,199 B, djb2 234944038);
      - mirror 654c4ce, mirror-gate 0 findings, schema v4 unchanged;
      - preflight EQUAL 67 of 67, 12 added and 19 modified against v751, world checks 22 of 22, census PASS (reports/v2/preflight-d5.txt);
      - the step-1 hits are the world install's own D5, D5From and D5Tags marks, which the switch reads for status and revert and Drop 5.1 uses. They stay.
    - **Deviations, recorded:**
      - d5-91 (the round trip) was not run: an early Alt+P during it would publish a half state;
      - blind play, fresh eyes and the ui-designer finisher move to Drop 5.1 with the polish.
    - **Undo:** restoring v751 is clean (saves stay v4; no purchase or price changes).
86. **Drop 5's core games are live as v796 (Aiden's Alt+P, 2026-10-26 00:13:32 UTC), verified the same night.**
    - **When:** v796 came about 3.7 minutes after the one-chunk clean-up, 4 s after the part census's result and a chat line saying it matched. That was during the read-only release check and before the ready message. Board v2 was up, so the board-first order held.
    - **Clean:** nothing wrote to Studio after the clean-up chunk, so the preflight describes v796. A read after the publish found the same 67 scripts.
    - **Proof:** read in Aiden's Chrome with his OK:
      - published-versions lists v796 as current;
      - the place file's ModuleScript, LocalScript and Script Source chunks equal the mirror at 654c4ce to the byte;
      - no public server is running, so no v751 server is left.
    - **Schema:** the baseline stays v4 (stage v751); Drop 5 changed no shape.
    - **Undo:** a Version History restore of v751.
    - **Record:** releases/release-2026-10-26-drop5.md.
87. **Drop 5.1 becomes a fast build (Aiden 2026-10-26: "Let's get Drop 5.1 published asap"), right after Drop 5 went live.**
    - **Scope:** the SHOULD set (S1 the Tractor Pull, S2 Kite Hill's game, S3-S6), the gate-rail pennants, the props' react hook and the carried polish. Decision 80's cut rule holds: nothing holds the release, and the two games are the MUST.
    - **Wave 1** (about 00:45 UTC, in parallel):
      - roblox-architect 239: the delta against the as-built Drop 5 (the Holes question, the release protection, S3-S6, the walkthrough);
      - luau-scripter 240: the two games' server code, behind their disabled rows;
      - world-builder 241: B04, B07 and Board_Pull into the Map with prompts off; GameStart marks at root height after 238 #1; the world polish;
      - luau-scripter 242: the client polish and the react hook; E activates the focused offer itself (#75).
    - **Protection:** Aiden may publish mid-build. The new pieces then show with their games off, as Drop 5's did. The release write flips the rows.
    - **Store description:** drafted (drafts/store-description-drop5.txt, 972 characters). Applying it is Aiden's call.
88. **The Drop 5.1 delta (report 239) is accepted, with one Game Master ruling on its install rules.**
    - **Accepted, complete:** HOOK, ORIGINALITY CHECK PASS, Minimal, no kit, PART BUDGET 886, the remotes with validation, the world in studs, the walkthrough, ARCHITECTURE COMPLETE. It wins over the blueprint where they differ.
    - **The design:**
      - one switch in Balance: DROP51_ENABLED false; Drop51Open is true in Studio unless DevD51Dark;
      - Content's pull and kite rows read it, and the card goes to Holes 4 when open;
      - the full rule FairRules.cardFull(holes, prizeDay, day) keeps a card that was full at 3 from paying twice on release day;
      - Board_Pull's faces stay off until the pull is open;
      - the react hook (H) is dark until the switch;
      - the cut order is in 1.2; M1-M5 are never cut;
      - the release's last write is DROP51_ENABLED = true.
    - **Ruling on 2.4 rule 3** ("a live module changes only as reviewed bytes, through drafts"):
      - The scripters keep writing live modules directly in Studio, as Drop 5 did. Every 5.1 path is dark on a live server behind Drop51Open, and every chunk leaves the game boot-clean. Each module's bytes and djb2 are recorded before and after.
      - The reviewer reviews every change against mirror 654c4ce before the release.
      - Why: speed (Aiden: "asap"); a draft cannot be play-tested before it is installed; and an early press then ships only dark or tested code. Restoring v796 stays the undo.
    - **Rebriefed by message:** 240 (the switch hunk first in one chunk, then the services and the server hunks in cut order, S4 last), 242 (H dark; #75 per 4.9; 234b #10 deferred to wave 3), 241 (Board_Pull's faces off, the RideSpot piece, the remaining proofs; #97 closed by keeping the exemption).
    - **Started:** the experience-designer (243, build mode: section 6's GUIs and templates, all hidden; the rail re-layout R).
89. **The architect's rulings on 240 #1 and #2 (report 239b) are accepted. Wave 3, the client, starts with them.**
    - **240 #1 (HIGH, the pull under network jitter):**
      - TractorPullService publishes PullNeedle and PullNeedleAt (every PublishSeconds and at a spin; cleared with the round);
      - Client.TractorPull carries the last sample forward over its own pedal changes and eases the dial (Pull.NeedleEaseSeconds 0.12);
      - the server's judge is unchanged;
      - D20.6 becomes a closed-loop drill (60 of 60 full pulls at +200 +- 80 ms); D20.6b and D20.11 are new.
    - **240 #2 (MEDIUM, a parked kite earns the punch):**
      - Kite.BandSwing 0.24, BandHalfWidth 0.10, GustRise 0.30, GustAtShare 0.18, SinkFtPerSecond 8;
      - the marks (100/200/300/400 ft) and the Economy are unchanged;
      - D21.8-D21.10 are new: a parked slider at most 85 ft (else Sink 9), the swing follower's median at least 100 ft, a late follower at least 400 ft.
    - **Wave 3 runs as two scripters on split files:** 246 is the core client (the pull and kite clients, FairPlay, FairCard, ActionBubble, Sfx, and the rulings' server rows); 247 is the extras (S3 ride, S4 cheer both halves, S5 pop, S6 keepsake client, CountrysideLife). The reviews' fixes (244, 245) are routed to whichever owns the file.
90. **Wave 3's reviews are done and their fixes installed. The code is at the release candidate.**
    - **248, the core client (NEEDS FIXES, no CRITICAL):**
      - #1 (pull 3 finishes a tick later, so its full pull plays its moment and reads 50 ft) and #2 (no last-pose fallback: a retaken lane releases the rider) are installed by the GM as the reviewer's exact edits: TractorPullService, TractorPull and FairPlay, each equal to the prediction;
      - the D20.11 bar is re-baselined before the drills: at least 95 % within GraceShare at +200 ms +- 40 ms, and at least 85 % at +- 80 ms. The live 0.08-s Fair_Input limiter stays, since it also caps the live regatta;
      - 246 #3, #4 and #5 are accepted.
    - **249, the extras (PASS, three LOW):**
      - #1 the gift pop waits while seated, and #2 the cheer waits the round trip; both installed by the GM as exact edits;
      - #3: the GM rules Regatta.CheerStuds 52, "the whole bank" as 239 4.7 says. D37's reach follows it.
    - **Mirror** after the fixes: 71 scripts, mirror-gate 0 findings.
    - **Next:** the playtester (243b's paths in the manifest), the drills, the walkthrough with the pull and the kite, blind play, fresh eyes, the d5-91 round trip with the rail R undone around it, and the board; then the one-chunk clean-up with DROP51_ENABLED = true last.
91. **Drop 5.1's play checks: the playtester 8 of 8 (251), the play-through Level completed yes (253) and the drills 40 of 41 (252).**
    - **D25 is retired:** its closed fair under LiveEnabled false ended with Drop 5's release, and D25b (the 5.1 dark switch) now holds the live-safety line.
    - **The drills' low notes:**
      - D19's GO-frame stroke: accepted;
      - D20.6b: passes on load 1, with the closed loop D20.6 at 60 of 60;
      - D20.11: on 100 seeds;
      - the Pat inside a dip and the KiteBench seat: by design.
    - **The play-through's lows** (the strip opens on three of five tiles; a 0 ft pull's best line) are accepted for 5.1.
    - **Not run, recorded:** the full d5-91 round trip. It undoes the whole stage in the live place, so an early Alt+P during it would publish a half state. The per-piece round trips of 241b cover 5.1's pieces.
    - **Waiting on a drawn viewport** (Aiden's click on the Studio window):
      - the real Portraits.Loading.Pull frame (M5);
      - the board's world frames;
      - blind play and fresh eyes.
92. **Drop 5.1 reached the ready line (2026-10-26 16:55 UTC). Two visual fixes from the capture run went in first, and Aiden's play notes became Drop 5.2.**
    - **The capture run (255):** 11 frames in real game states.
      - #1 (the rail's regatta flag under the post) and #2 (the pull camera loses the tractor at the bunting) were fixed before release.
      - #3 (the kite is a speck), #4 (the round chip over the coin counter) and #5 (the card's strip) go to Drop 5.2.
    - **The fixes (257, 258):** Aiden's front-page video session held Studio's lock from 11:16 to 12:20 EDT, with Drop 5.1 dark in Studio, so both agents prepared replay scripts and could not write. The GM ran the scripts after the lock was released:
      - **The pull camera:** now at (40, 28, -95.5), pitched down 20.8 degrees.
        - FIT PASS at 4:3, 16:9 and phone width on the live geometry.
        - Accepted: the near bunting post hides lane 1's hood for the last 2 studs, and the tractors are smaller than before. The whole run on every screen beats bigger tractors that leave the frame.
      - **The gate rail:** re-laid on 12 faces, at worst 20.0 / 11.0 / 6.7 px clear of the posts.
        - The GM fixed the replay's eager assert message.
        - Pictures were taken in a Memory-mode play session.
    - **Fresh eyes (259): PASS.** The loop and the next goal were clear, the Fair Card read right, nothing looked like gambling, and nothing pressured anyone to pay. The dial reads as a colour hint on a phone; its polish goes to 5.2.
    - **The release:**
      - the one-chunk clean-up (the helpers, the hats, and DROP51_ENABLED true last);
      - mirror a33f84a (mirror-gate 0 findings, schema v4 unchanged);
      - the preflight: 71 of 71 scripts, world checks 23 of 23, census 886;
      - board v3 Ready; HQ gp-d51-release moved to now.
    - **Aiden's play notes:** they became Drop 5.2 "the player's feel" (report 260, to build once 5.1 is live):
      - Guess the Weight: one guess per UTC fair day works as designed, but is too rare.
      - The lantern faces clip.
      - The regatta's paddle feels weak.
      - The hay-bale sit stops at the bale's side: PropLife's 2-stud reach.
      - He asked for interaction animations.
    - **Live's "updated" at 15:16:56 UTC:** seven seconds after the video session took its lock. Read as a Studio save, not a publish. The published-versions list is read at the release.
93. **Drop 5.1 is live as v867 (Aiden's Alt+P, 2026-10-26 16:53:27 UTC), verified the same afternoon.**
    - **When:** about 2 minutes after the one-chunk clean-up, during the read-only mirror step, before the preflight's read and the ready message. Board v2 ("Not yet", with the two fixes) was up, so the board-first order held. His "published" came about 9 minutes later.
    - **Clean:** nothing wrote to Studio after the clean-up, so the preflight describes v867. A post-publish read found the same djb2 sum.
    - **Proof:** read in his Chrome with his OK.
      - published-versions lists v867 as current.
      - The place file's ModuleScript, LocalScript and Script Source chunks (2,082,302 / 66,498 / 27,868) each appear once and equal mirror a33f84a.
      - 0 playing, so no restart was needed.
    - **An earlier press was found:** v855 at 14:36:51 UTC, 34 s after the capture run's clean-up.
      - It was 5.1 with its switch off (the designed early-press state), with the helpers inside (inert) and no Dev attribute.
      - Aiden played it, and his feel notes became Drop 5.2.
    - **Saves:** stay v4 (schema-guard unchanged); restoring v796 is the undo.
    - **Record:** `games/giant-pumpkin/releases/release-2026-10-26-drop51.md`.
94. **Drop 5.2 "the player's feel" (report 260) is accepted, with three Game Master rulings. R-A starts now; R-B follows within the week.**
    - **The plan:**
      - R-A ships M0 (the switch, dark), F1 (the lantern faces sit on the pumpkin) and B1 (walk to the seat's front, hop, sit). F1 and B1 are lit.
      - It is Halloween-critical: the faces are worn only until Mon 2 Nov 00:00 UTC.
      - R-B ships G1 (Guess the Weight at every weigh-off), R1 (the sprint), R2 (the race's feel core) and A1 (gestures; never holds R-B), plus the SHOULD and COULD items that pass, by section 2.3's cut order.
    - **Ruling 1 (data):** the reviewer proves that the new best key `bests.regatta2` survives PlayerSchema's load, migrate and save paths unchanged (the schema stays byte-identical), and that `bests.regatta` is never written. If PlayerSchema drops an unknown best key, the carry design comes back to the architect before W2.
    - **Ruling 2 (pacing):** at 53 % of the weekly usage (resets Sun 1 Nov 18:00 UTC; 5.1 took about 39 %), the waves run in order. R-A's agents first; W2 and W3 after R-A's ready message; no more than two Studio writers at once.
    - **Ruling 3 (Studio sharing):** every wave follows section 9's lock rule. An agent blocked by another session's DevPlayLock writes its change as a replay script (apply, undo, status, refusals built only on a failure), and the GM applies it when Studio is free. This is how 257 and 258 landed.
    - **Naming:** the old plan's "Drop 5.2" (Pumpkin Play's v5 save update, D27) is now **Drop 5.3**. No HQ ask carried the old name.
    - **The board** (section 14) comes at W4. With no pick, the recommended options ship (A "Sprint"), and Aiden's Alt+P after the board is his OK.
95. **Drop 5.2's R-A (the lantern faces and the sit) reached the ready line (2026-10-26 20:17 UTC).**
    - **Built:** W1a, the dark DROP52 switch with B1's rows (261); W1b, F1's FaceFit branch (261); W1c, B1 (262); the twelve surface unions, with d4-31's parked in ServerStorage.Undo52 as the in-place rollback (263).
    - **Checked:** review 264 PASS; drills 265 at 20 of 21; review 267 PASS on the fix; mirror 7834d1d with mirror-gate 0 findings; preflight-d52a clean. The board went up before the clean-up (v1 "Not yet", v2 "Ready").
    - **The amendment (from review 267):** B1's walk lets the seat go when the heading is more than 60 degrees off the aim. That replaces "any move input" in 260 section 4.2 (line 228) and in D43.3. R-B's drills test it as ruled.
      - The cause, found by drill 265: this Studio build loads the Input-Action PlayerModule from StarterPlayer, so a PlayerScripts.PlayerModule lookup never resolves.
      - The fix (266) uses Humanoid.MoveDirection, which every layout feeds, with Prop.SitKeepDot 0.5.
      - FairPlay.controls() shares the dead lookup. It is carried to W3.
    - **The clean-up wrote nothing:** no helpers, no leftovers, the hats already parked. So the build Aiden publishes is the reviewed one byte for byte.
    - **Carried to R-B:** listed in state.json v2.drop52.carried_to_rb.
96. **Drop 5.2 step one is live, and Heavyweight Harvest goes on the backburner (Aiden, 2026-10-26).**
    - **Published:** Aiden's "I published". The public games API's `updated` reads 19:34:18 UTC. That is after the steer fix's install and re-drill, before review 267 and the ready message.
      - No script changed after that fix, review 267 passed without code changes, and the clean-up wrote nothing. So the published scripts are the reviewed and preflighted build.
      - The version number and its place-file chunks wait for a read in Aiden's Chrome. The expected sizes are in state.json v2.drop52.ra_published_2026_10_26.
    - **The ads:** the season-opening test's eight ads and the campaign were rejected by Roblox with no reason given, after about 33 USD of the 50 cap and 14 plays. The public page still reads Maturity: Minimal, Ages 16+. No new ad set until Aiden asks.
    - **Backburner:** Aiden: "Let's put Heavyweight Harvest on the backburner for now so we can come up with solutions to improve retention."
      - R-B (the guess at every weigh-off, the sprint regatta, the race's feel, the gestures, the SHOULDs) stays designed in report 260 and is not started.
      - The resume steps are in state.json v2.drop52.resume.
