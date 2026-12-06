# Giant Pumpkin Weigh-Off v2: experience spec (Drop 1, with Drop 2 notes)

Run: giant-pumpkin v2 drop 1 (one-shot folder mode) · experience-designer, Mode board · 2026-10-11
Inputs: `prompts/v2-player-first.md` (the bar), `reports/v2/00-first-session-diary.md` (live v39, phone and desktop),
`art/board/img/before/` (18 phone captures), `architecture.md` (v1: economy and data kept, UI Brief dropped),
`art/portraits/` (renders), `reports/v2/04-audio-candidates.md` (verified audio ids).
Board: `art/board/index.html` (two directions, A "Painted Fair" and B "Picnic"; Aiden picks).

This is the input the architect turns into `architecture-v2.md`. It says what the player sees, hears and feels, with
timings in seconds. It names no coordinates, no element paths and no literal UI strings as a wiring list; the copy
quoted here is the player-facing wording to use. Where the two directions differ it says **A:** / **B:**; everything
else is the same in both. Nothing visual is built before Aiden picks.

---

## 1. What hurts the player today (diary, one line each)

1. The first view is a gate post and the backs of two signs; a text pill gives the instruction (diary 0 s).
2. On a phone the Store button sits under the jump button, and the thumbstick zone covers the near patch and panel rows.
3. Planting opens a full-screen menu for a single choice, with "slot 1" and no picture.
4. Planting and watering answer only with a number in a corner: no sound, no pop, and the sprout is behind the avatar.
5. Guide arrows cover the pumpkin and the stall they point at.
6. The weigh-in plays 75 studs away; the pumpkin vanishes and a text card shows "81 lbs!".
7. The place has 0 Sound instances; even the planned harvest chime is id 0.
8. The stall has no keeper and an empty counter; the list swaps under the finger at restock; "x6 left" and "0:03".
9. After about 70 s nothing on screen is a goal, and the price in view (3,000) is not the next goal (300).
10. The Index's Frosted, Golden and Moonlit columns look the same for every crop, so it isn't a collection.
11. The gift hides behind a pulsing button.
12. No NPCs; five of six patches look abandoned in a quiet server; the scale display is stale.
13. The game's one hook ("it grows while you're away") passes as a 4 s toast; the come-back cue waits 10 minutes.

## 2. The choices on the board

| # | Choice | A · Painted Fair | B · Picnic |
|---|---|---|---|
| 1 | Look of the screen UI | Painted wood boards, cream paper, ribbon-red titles, chunky outlined lettering (Luckiest Guy for titles and numbers, Nunito for body). The UI looks like the world's signs. | Soft white and cream rounded cards, gingham headers, pastel rarity tints, clean round lettering (Fredoka, Nunito). A light layer over the painted world. |
| 2 | Where a pumpkin's actions appear | A bubble beside the pumpkin, following it on screen. | A tray at the bottom centre between the thumbs, with the pumpkin's portrait, name, weight and status. |
| 3 | Where the Index, the store and the gift live | Places at the fair: the Index is a book on the Records Board, the Robux store is a treat tent by the stage, the gift box waits at your patch gate. | One satchel behind the seed-bag button, with tabs Seeds, Index, Treats, Gift. |
| 4 | Mutation look | "Pure": one colour per mutation (v1). Instantly readable; every Golden is the same gold. | "Blend": the crop shows through. Every Index card differs; mutations need their particles and the tag's name to read in the world. |

Same in both (decided, not a choice): the HUD, the goal chip and its logic, the weigh-in (full or quick), the ribbon
ladder, the host and keeper and fairgoers, the seed cart, the sound and motion kit, the panel contents, the prices.
The world's own signs (stall sign, plot signs, scale display, Records Board) are painted in both directions.

Designer's lean, for Aiden's convenience only: 1A, 2A, 3B, 4B.

## 3. On screen at all times (the HUD)

- **Coins.** Coin picture and the number, top centre, under Roblox's bar (ScreenInsets CoreUISafeInsets). A brand-new
  player has no coins pill until their first coins: it pops in with the first sale. On every gain the coin pops
  (pop), the number counts up (count 0.6 s) and "+N" floats up and fades (settle). Sound: Coins.
- **One goal chip** beside the coins (section 7). During a full weigh-in it steps aside (keeps its space, fades), then
  slides back with the next goal at the end of the moment.
- **Seed bag button.** Right edge, mid-height, above the jump zone. The seed-bag picture with a count badge. It wiggles
  (pop) when a seed arrives and glows when the player stands at an empty plot holding seeds, or holds their first free
  seed. **A:** opens the seed bag. **B:** opens the satchel on Seeds.
- Nothing else is ever always on screen: no menu buttons, no instruction text, no event log toasts.
- Desktop: the same layout at a fixed, slightly larger size (not stretched by Scale), clear of Roblox's chat (top
  left) and the player list (top right). Keys: E weigh or plant, R water, F boost.

## 4. The world as the interface

### 4.1 Weight tags (on every pumpkin, seen by every player)
- Weight in whole lbs with thousands commas ("1,980 lbs").
- Under it, until ripe: a growth bar (hay yellow). When ripe: a "Ripe" badge, plus the mini rosette of the ribbon
  colour the current weight has reached (so "harvest now or keep growing" is visible on the tag).
- Your own thirsty pumpkin (water ready) shows a small water drop.
- Far away (other patches beyond roughly 60 studs) the tag shrinks to the weight only.
- Updated on change only (each growth tick), never per frame. **A:** a paper tag with a wood border. **B:** a white pill.

### 4.2 Ripe pumpkins (yours)
- A warm glow ring on the soil and a soft halo, plus a slow sway (float, under 6% size). A warm two-note chime once,
  when it turns ripe (Ripe).
- No Highlight per pumpkin: Roblox renders at most 31 Highlights at once. Use a soil glow ring and the sway.

### 4.3 The action offer
- Opens when the player walks up to one of their pumpkins (the nearest in reach) or taps it. Tapping a far pumpkin walks
  the avatar to it first. Taps in Roblox's move zone (bottom-left 40% of the screen, lower two-thirds) go to the
  thumbstick, so proximity must always work on its own.
- Contents, only what applies: **Water** (shows a refill ring while the can refills; never seconds), **Boost** (only
  while the player holds Instant Grow tokens; shows how many), **Weigh** (only when ripe; the main, glowing button).
  On an empty plot: **Plant**; with exactly one kind of seed in the bag, the plot plants straight away.
- **A:** a bubble beside the pumpkin, kept on screen, on whichever side is clear of Roblox's bar, the move zone and the
  jump zone; a tail points at the pumpkin. **B:** a tray at the bottom centre; its buttons sit on its right half, outside
  the move zone; the selected pumpkin gets a ring on the soil.
- Opens with a soft pop (UiTap), slides away (leave) when the player walks off. Never a centred menu.

### 4.4 Plots
- **Empty plot you own:** a soft glow on the soil (pulse, 2.2 s loop) and a floating seed bag (float). Approach or tap:
  the seed bag opens (or the seed plants, see 4.3).
- **The next plot to buy:** only this one shows a price, on a sign facing the gate: "New plot" and "300 coins" /
  "3,000 coins" / "50,000 coins". It glows with a few sparkles once affordable. Other locked plots stay tidy (raked soil,
  a little straw) with no price.
- **The pass plot (fifth):** a small brass sign with the plot picture; tapping it opens the store card for +1 Patch
  Slot. Proposal: hidden until the player's first weigh-in, so the first minute is calm (Aiden's pricing gate, see 12).
- **Unclaimed patches:** raked soil with straw, a scarecrow, a row of small show pumpkins, hay, and a sign "Free patch"
  / "for the next grower". The decor clears when a player claims the patch.

### 4.5 The spawn view
The camera starts behind the player at their own gate, looking into the patch, with plot 1 in the middle-right of the
screen (not under the jump button). Signs face the gate, so the player reads their fronts. The seed-bag trail and the
host are in view (section 6).

## 5. Moments, with timings

### 5.1 The weigh-in, full version (about 3 s)
| t (s) | What happens | Sound |
|---|---|---|
| 0.0 | Tap Weigh. The pumpkin pops out of the soil (lift about 0.3 s), dirt and leaves burst. | Harvest |
| 0.0-0.6 | The camera eases to the stage (ease-cam). The goal chip steps aside. | |
| 0.6 | The pumpkin drops onto the brass scale: a bounce and a squash (about 0.25 s), dust at the base. The crowd turns to look. | WeighThud |
| 0.9-1.9 | The display counts up from 0 to the weight (count 1.0 s, Quad Out). | WeighTick, up to 12 ticks, rising gently in pitch |
| 2.0 | The ribbon pops, pinned on the pumpkin (pop), in the colour of the weight's tier; up to 40 bits of confetti. A new rung adds a banner: "New ribbon!" / "250 lbs · +250 coins" (settle), and the host cheers with a fixed line. | Ribbon |
| 2.4 | Coins fly from the scale to the purse (about 0.5 s); the purse pops and counts up (count 0.6 s). | Coins |
| 3.0 | The camera eases back (ease-cam). The chip slides in with the next goal (settle). | |

- **When it plays in full:** the harvest does something new: the first weigh-in ever, the first of a crop, a new ribbon
  rung, a personal best, a fair record (Records Board top 3), a new Index card, or any mutation. Everything else gets
  the quick version (5.2). Several harvests in a row: full only for the new one.
- **Skip:** a tap anywhere jumps to the coins and the return. "Tap to skip" shows on the player's 2nd to 4th weigh-ins
  only, never the first (from `records.harvests`).
- **Personal best:** a "Personal best!" plaque (settle) and a small cheer and claps from the stage (Record).
- **Fair record:** the host announces it to the server with a fixed line and the DisplayName; the Records Board row
  updates.
- **Several rungs at once** (common on return visits): each ribbon pops in order, 0.33 s apart, each with its bonus.
- **Mutation:** the pumpkin is already in its mutation look when it lifts. No reveal, no delay, no suspense. Its own
  sparkle and sound (Sparkle for Golden and Moonlit, Frost for Frosted, a warm low bell for Jack-o'-Lantern) and the
  banner "Golden Lumina!" / "3× coins · new in your Index" when it fills an Index card.
- **The number is never a reveal:** the tag already showed the weight. The count-up celebrates a known number and must
  not slow down to tease.
- **The display** must sit above a 12-stud pumpkin (or beside it) so the number is never hidden; the camera frames the
  pumpkin and the display together and pulls back for bigger pumpkins.
- **Other players** see the pumpkin land on the stage scale with the owner's DisplayName (the server's scale show). The
  owner's camera moment uses its own client copy if the scale is busy.

### 5.2 The weigh-in, quick version (about 1 s)
The camera stays with the player. The pumpkin pops (0.3 s) and arcs off toward the stage. A stamp over the plot shows
the weight and the mini ribbon of its tier (pop, about 1 s on screen). Coins fly to the purse, which counts up.
Sounds: Harvest (short), Coins.

### 5.3 Every other moment
| Moment | Trigger | What the player sees | Sound | About |
|---|---|---|---|---|
| Plant | Plant pressed, or a tap on an empty plot with one seed kind | The seed hops from the bag to the soil, a dirt puff, a sprout pops up (pop). The offer reopens with Water glowing. | Plant | 0.5 s |
| Water | Water pressed | A water arc from the can, droplets, the pumpkin swells one step (pop), "+24 lbs" floats from the tag, the bar jumps. The Water button shows its refill ring. | Water | 0.6 s |
| Grow step | Size step on your own visible pumpkin | One small swell with a slight overshoot. | GrowStep, quiet | 0.3 s |
| Ripe | Turns ripe | Glow ring fades in, the sway starts, the tag shows Ripe and the tier rosette, Weigh lights up. | Ripe | 0.4 s, then a loop |
| Buy a seed | Price tapped at the stall | The packet hops from the card into the bag button; the bag wiggles; the card's dots drop by one. | Buy | 0.4 s |
| Unlock a plot | "New plot" bought | The sign lifts away, the soil rakes in from the edges, the plot glows (settle). The chip says "New plot open!" and moves on. | Unlock | 0.8 s |
| Claim the gift | Collect | The lid hops off; coins fly to the purse or seed packets to the bag. | Claim | 0.8 s |
| Goal done | Any chip goal completes | The chip pops with its done line ("Red ribbon earned!"), then the next goal slides in. | Sparkle, short | 0.5 s |
| Open / close a panel | Any panel | Slides in (settle 0.35 s) / out (leave 0.2 s). | UiOpen / UiClose | 0.2-0.35 s |
| Seed delivery | Restock window | See 9.4. Rare arrivals: the host names the seed with its picture. | Restock (bell), cart wheels near the cart | bell under 1 s |
| Come-back beat | Section 7.4 | The host strolls by with a fixed line; the chip turns to tomorrow. | none | 4-6 s |
| Welcome back | Join with offline growth | Each of your pumpkins floats "+805 lbs while you were away" once; then the gift card pops if one is ready. | Coins-like soft chime (GrowStep layered) | 1.5 s |

## 6. The first session

| When | What happens | What the player knows without reading |
|---|---|---|
| 0 s | Spawn view (4.5). The host stands at the gate and waves: "Welcome to the fair! This patch is yours." A sparkle trail runs from the avatar's feet to plot 1, which glows under a floating seed bag. The goal chip: "Your first ribbon" (white rosette). No coins pill. The bag button glows with "1". | That plot is mine, and it wants a seed. |
| about 10 s | The player walks to the plot and taps it (or the bag): with one seed kind it plants at once (5.3 Plant). The offer opens with Water glowing. | Water next. |
| about 15-30 s | Water: splash, swell, "+24 lbs". The bar fills toward ripe. | It's growing because of me. |
| about 40 s | Ripe: chime, glow, sway; Weigh glows. | Weigh it. |
| about 45-60 s | The first weigh-in, in full: about 49 lbs, a White ribbon ("every weigh-in earns one"), the host's cheer "Your first pumpkin! 49 pounds!", the coins pill appears with +49. Back home the chip says "Next ribbon: 100 lbs" and a trail leads to the stall, where the keeper waves. | I can grow a bigger one; seeds are at the stall. |
| about 60-90 s | At the stall: picture cards; buy; the packet hops into the bag. Back to the patch, replant. | |
| about 2 min | The Day 1 gift card pops up once the player is idle at the patch (never during the first minute or a moment). | |
| about 4 min | The fourth harvest is always Golden (v1 rule, once): the full mutation moment and a new Index card. | Mutations exist and they're special. |
| about 5-7 min | Coins reach 300: the next plot's sign glows and the chip says "New plot: 300 coins" at full. Tap the chip: a trail leads to the sign. | A goal I can reach now. |
| about 8-10 min | Everything planted and nothing close: the come-back beat (7.4). | It grows while I'm away; tomorrow there's a gift. |
| next visit | Welcome back (5.3): big gains float from the tags; the chip is full ("Next ribbon: 100 lbs"); one weigh-in pops several ribbons in a row; the Day 2 gift pops. | Coming back pays. |

The bar: within 10 s the player knows what to do without reading; within 60 s they have weighed once and felt it;
within 5 minutes they have a goal worth coming back for.

## 7. Goal logic (the chip)

### 7.1 Candidates, all from data already saved
- **Next ribbon:** the lowest rung above `records.heaviestLbs`. Progress = the heaviest of your growing pumpkins (or
  your record if none grows) divided by the rung. Copy: "Next ribbon: 250 lbs", with that rung's rosette and a bar in
  the rung's colour.
- **Next plot:** the next plot to buy (from `slotsBought`; never the pass plot). Progress = coins / price. Copy:
  "New plot: 3,000 coins", with the plot picture and a coin-gold bar. Never "Slot 3": plots are not numbered for
  players.
- **Index:** the unfinished row closest to full (most cards found, at least one), naming one missing card. Progress =
  found / 4. Copy: "Golden Lumina for your Index", with that card's picture (in the chosen mutation look) and four pips.
- **Come back:** see 7.4.
- **Onboarding override:** before the first weigh-in the chip says "Your first ribbon".

### 7.2 Which one shows
The candidate with the highest progress; ties go ribbon, then plot, then Index. A shown goal stays at least 60 s
unless it completes or another reaches 100%. No flip-flopping on every tick.

### 7.3 Done and tap
- Done lines: "Red ribbon earned!", "New plot open!", "Lumina row complete! +3,750 coins". Pop, then the next goal
  slides in.
- Tap the chip: a sparkle trail on the ground to where the goal lives (the pumpkin closest to the rung; the plot's
  sign). For an Index goal: **A:** the trail leads to the Records Board. **B:** the satchel opens on the Index with the
  row highlighted.

### 7.4 The come-back beat
- When: every unlocked plot is growing, nothing will be ripe-worth-weighing soon, and the session has run about
  8 minutes. Once per session.
- The host strolls past with a fixed line: "They keep growing while you're away. See you tomorrow!"
- The chip turns to tomorrow: "Back tomorrow: 2 Lumina seeds" (tomorrow's gift tile, from `daily`) or, with an
  overnight crop planted, "Your Atlantic Giant will be huge by tomorrow". Name the crop, never a mutation: mutations
  are rolled at harvest.

## 8. The ribbon ladder

| Rosette | Earned at | First-time bonus (placeholder) |
|---|---|---|
| White | every weigh-in (not a rung) | none |
| Green | 100 lbs | +100 coins |
| Red | 250 lbs | +250 coins |
| Blue | 500 lbs | +500 coins |
| Purple | 1,000 lbs | +1,000 coins |
| Gold | 2,000 lbs, then again at 3,000, 4,000 and so on (proposal) | +2,000 coins, then +1,000 each |

- Earned once, on the harvest that first crosses the rung, in the same profile update as the record. Rungs passed
  before Drop 1 show as earned with no payout (no new saved field).
- The bonus amounts are placeholders (one coin per pound of the rung); the architect sets the real numbers.
- Yellow is left out: `Rosette_Yellow` and `Rosette_Gold` are almost the same colour (measured #d4ad32 and #dab438).
- Every weigh-in pins the ribbon its weight reaches (White below 100 lbs), so the colours become familiar.
- Rarity colours on crop cards use the same family: Common tan, Uncommon green, Rare blue, Epic purple, Legendary gold.

## 9. The life of the fair

### 9.1 People (R15 NPCs, friendly faces, no teeth)
- **The host** (boater hat, red waistcoat). Home: the stage. Greets each newcomer at their gate on first join, cheers
  first weigh-ins and records from the stage, names rare seed arrivals, strolls past with the come-back line, and says
  "Welcome back!" on a return. All lines are fixed text shown through Roblox's own bubble chat
  (TextChatService:DisplayBubble); DisplayNames appear only inside fixed templates.
- **The stall keeper** (straw hat, green apron) behind the counter. Idles, waves when a player comes near, calls the
  cart in ("Cart's here! Fresh seeds!").
- **Fairgoers:** four or five, idling and chatting near the stage front, the square and the Records Board; they turn
  to watch a weigh-in and cheer at records. Idle and emote animations only, no pathfinding; one may stroll a fixed loop.

### 9.2 Sound
- One ambient bed everywhere: birds with a light breeze (AmbientBirds), low.
- Spot ambience 1: a gentle crowd near the stage and the square (AmbientCrowd), fading with distance; claps after
  each weigh-in.
- Spot ambience 2: the stall (crates, the keeper humming) if a suitable library asset exists; otherwise the cart's
  wheels serve near the cart. Never more than one bed and two spots.

### 9.3 Motion
Bunting sways gently; a few leaves drift (one cheap emitter per area); lanterns breathe slowly. Nothing flashes faster
than three times a second.

### 9.4 The seed cart (the restock you can see)
- About a minute before each restock the cart appears at the far end of the fair road, rolls past the patches and
  reaches the stall at the moment of the restock. A hand bell rings at the stall; the keeper unloads; crates with the
  new crops' pictures appear on the counter. Then the cart leaves.
- Its position comes from server time, so every player sees the same cart.
- The stall panel shows "Next cart" with a little cart on a dotted road: how close it is, without numbers.
- The list never changes under a finger: with the stall open, the cards refresh only after the keeper calls the cart in.

### 9.5 Unclaimed patches
Decorated as in 4.4, so a quiet server still looks cared for.

### 9.6 Performance
Six players × five pumpkins with tags and effects stay smooth on a phone: at most six NPCs on idle animations, pooled
emitters fired with `:Emit`, bursts of 40 particles at most, tags updated on change, no per-frame tweens on more than
30 objects.

## 10. Panels that stay (picture-led cards, same content in both looks)

Rules for all: real renders, 44 px targets, text 14 px or larger, the close button as visible as any buy button, no
TextBox, panels sit in the safe middle of the screen (clear of the thumbstick ring and the jump zone).

- **Seed bag:** the seeds you hold as cards: portrait, name, count badge, a moon badge for overnight crops (Jarrahdale,
  Cinderella, Peanut, Atlantic: "grows big overnight"), Plant.
- **Seed stall:** cards: portrait, rarity pill and colour band, name, dots for the seeds left (no "x6 left"), the price
  on the buy button, a dimmed button when unaffordable, a "Sold out" card until the next cart, and the "Next cart" line.
- **Index:** a row per crop; columns Plain, Frosted, Golden, Moonlit, plus Festival (Jack-o'-Lantern, until 1 Nov).
  Found cards show the heaviest weight; missing ones show the real art faded with "Not yet" (never a silhouette or
  "???"); each row shows its fill bonus; the header says "9 of 28 found" (no percentage).
- **Store (treats):** seven cards with picture, name, one plain-words line and the live price: 2x Growth R$ 299,
  +1 Patch Slot R$ 249, Brass Watering Can R$ 149, Instant Grow R$ 39, Coins S/M/L R$ 49/149/399 (3,000 / 15,000 /
  60,000 coins). Owned passes say "Owned". No timers, no "best value", no badges. Proposed lines (Aiden's OK needed):
  "Grows twice as fast, even while you're away", "One more plot in your patch", "Every watering counts double",
  "An hour of growing for one pumpkin".
- **Gift:** seven day tiles with pictures and amounts, today's lit, Collect, and "Miss a day and it waits for you."
  Pops up on join when ready (for a brand-new player: after the first weigh-in, never in the first minute).
- **A:** the Index opens from a book on the Records Board, the store from a treat tent by the stage (new structure:
  world-builder), the gift from a gift box that waits at the patch gate. **B:** the satchel, opened by the bag button,
  with tabs Seeds, Index, Treats, Gift and a red dot on Gift when one is ready.

## 11. Kits

### 11.1 Sound keys (`Balance.Audio`, ids from `04-audio-candidates.md`, Roblox library only)
UiTap, UiOpen, UiClose, Plant, Water, GrowStep, Ripe, Harvest, WeighThud, WeighTick, Ribbon, Record, Coins, Buy,
Unlock, Claim, Restock, Sparkle (Golden, Moonlit, goal done), Frost (Frosted), Jack (Jack-o'-Lantern: a warm low bell;
reuse Ripe at about 0.8 speed if nothing better), AmbientBirds (bed), AmbientCrowd (spot), CartWheels (spot, the
Restock cart take faded).
Rules: one soft, warm family (wood, bells, plucks, soft pops); UI sounds under 0.6 s (trim long takes with a playback
region or a fade); no slot-machine or register sounds; nothing ticking under a purchase.

### 11.2 Effects (templates under `ReplicatedStorage.Assets.Fx`, pooled, `:Emit`)
DirtPuff, WaterSplash, LeafBurst, ScaleDust, Confetti (paper bits in the palette), CoinFly (screen-space coins to the
purse), GoldSparkle, FrostFlecks, MoonMotes, JackGlow, RipeGlow (soil ring), PlotInvite (soil glow), PathTrail
(sparkle dots for trails), CartDust, DriftLeaves (ambient).

### 11.3 Motion tokens
pop 0.18 s Back Out (gains, badges, ribbons) · settle 0.35 s Quad Out (panels and banners in) · leave 0.2 s Quad In
(out) · count 0.6-1.2 s Quad Out (numbers) · float 2-3 s Sine InOut loop (idle sway, under 6% scale) · ease-cam
0.6 s Sine InOut (the weigh-in camera).

## 12. Calm, kind and honest (kid safety)
- No reveal delay on mutations; the count-up celebrates a number already shown; no wheels, reels or needles;
  confetti and ribbons are fine.
- No pressure copy, timers or "best value" near Robux; prices read live and unchanged.
- NPC lines are fixed text in Roblox bubble chat; player names only in fixed templates; no TextBox anywhere.
- Friendly faces, warm light, a friendly Jack-o'-Lantern.
- Nothing here changes a maturity questionnaire answer.

## 13. Test hooks (principle 9)
Agents read attributes, `GameStateBridge` and stable Names, never visible text. The v1 walkthrough clicks Names that
v2 removes (the menu buttons, the seed picker rows); the architect rewrites the walkthrough around the new Names that
build mode will give, and keeps `TutorialStep` (or an equivalent attribute) as the onboarding signal with no visible
text behind it.

## 14. Drop 2 notes (sketched on the board, not built in Drop 1)
A weigh-off round about every 10 minutes, called by the host; each player's heaviest harvest in the round counts; a
podium with numbered 1st, 2nd and 3rd contest rosettes (a new set, distinct from the ladder colours); the host reads
the winners' DisplayNames in a fixed line; everyone who entered gets a small bonus; nothing is lost by entering; the
contest ribbons join the ladder in a collection (schema v2).

## 15. Open questions
For Aiden:
1. The pick: A, B, or a mix by number (board "What you're choosing").
2. Store copy in plain words (section 10), with names, items and prices unchanged. OK? (pricing gate)
3. The pass plot's sign hidden until a new player's first weigh-in. OK? (pricing gate)
4. Past 2,000 lbs: a gold ribbon every further 1,000 lbs (proposal), or does the ladder stop at 2,000?
5. Names for the host and the keeper (the board leaves them unnamed).

For the architect:
6. Ribbon bonus amounts (placeholder: one coin per pound of the rung).
7. The stem rosette past the size cap: v1 shows blue at 2,000 and gold at 3,000 lbs; follow the ladder colours (gold
   from 2,000) for one consistent language?
8. The welcome-back float needs the offline gain at join sent to the client (a notify, no saved field). In or out?
9. With 4B, mutated pumpkins need their particles on while they grow (or at least at ripe) to stay readable in the
   world; check the cost against the performance budget.
