# Giant Pumpkin Weigh-Off v2, Drop 2 "The Weigh-Off": experience spec

Run: giant-pumpkin v2 drop 2 (one-shot folder mode) · experience-designer, Mode board · 2026-10-12
Inputs: `prompts/v2-player-first.md` (Drop 2 scope, the bar 1-9, hard constraints), `reports/v2/39-drop2-baseline.md`,
`reports/v2/36-fresh-eyes-3.md`, `reports/v2/review3/01-21` (live v99, one new player's first ten minutes),
`architecture-v2.md` (A1-A7, B3-B5, C1, F) on `architecture.md` (v1 economy and data), `buglist.md` (#19, #20, #22),
`art/portraits/` (Rosette renders and `Rosette.json` variants), `tools/board/gp_common.py` (palette).
Board: `art/board-drop2/index.html` (directions A "Under the Lanterns" and B "Front Row"; Aiden picks; generator
`tools/board-drop2/d2_page.py`).

This is the input the architect turns into the Drop 2 blueprint delta. It says what the player sees, hears and feels,
with timings in seconds. Drop 1's look is fixed and applies everywhere: the painted fair (1A), the bubble beside the
pumpkin (2A), one satchel (3B), crops that show through a mutation (4B). Where the two directions differ it says **A:** /
**B:**; everything else is the same in both. No coordinates and no element wiring here: build mode names elements after
the pick. Player copy is quoted in players' words and becomes Content rows by key. Coin amounts are placeholders.

---

## 1. What the contest has to fix (one line each)

1. Nothing is shared: other players never matter to you, and nobody gathers anywhere (baseline).
2. "Harvest now or keep growing?" has only a personal answer; nothing makes timing interesting (baseline).
3. Ribbons are only personal; nothing shows them off on your patch or at the fair (baseline).
4. A quiet server is the common case today (0 visits at the baseline): a contest must still mean something alone.
5. Fresh eyes, twice: "Next cart" and the stock squares, special looks, the free patch sign, what watering does and
   "Find seeds" go unexplained (#19); the ribbon bar falls at a replant and reads as lost progress (#20); the host's
   line at the weigh-in reads faint (#22).

## 2. The choices on the board

| # | Choice | A · Under the Lanterns | B · Front Row |
|---|---|---|---|
| 1 | How the weigh-off is shown | At the stage: the ceremony plays on the podium, in the world; nobody's camera moves. Entrants who are elsewhere get a small result card. | To everyone: a short weigh-off card drops in on every screen (after the first weigh-in), with the podium, names and your own row. The podium plays too. |
| 2 | Where rosettes are shown off | On your patch gate: a rope rail under your owner sign, both faces. | A Prize Wall beside the Records Board, a row per grower in the server. |
| 3 | Presence between ceremonies | Quiet: the podium's lanterns and the bell; nothing new on screen. | A round marker beside the goal chip: the same five lanterns and your place; tap for a trail to the podium. |
| 4 | Who weighs in besides you | The fair's three growers enter every round with fixed pumpkins (about 120, 350, 900 lbs). | Players only; a solo round crowns its only grower, and the host says so. |

Designer's lean, for Aiden's convenience only: all four A. Aiden may answer "A, but 3B" and so on.

Same in both (decided): automatic entry of your heaviest weigh-in of the round; numbered contest rosettes for 1st,
2nd and 3rd plus coins; thank-you coins for everyone else who entered; a live podium beside the stage; your place in
your weigh-in and on your ripe pumpkin's tag; the contest never takes the goal chip; a Ribbons tab in the satchel; the
sound and motion kit below; the small fixes in section 15.

## 3. The contest in players' words

- A round runs about ten minutes, the same on every server. Five lanterns over the podium light one by one through it.
- Every pumpkin you weigh during the round enters. Only your heaviest counts. Nobody pays to enter.
- About a minute before the end, the host rings the bell: "Weigh-off soon! Weigh your best, or grow it for the next one."
- The weigh-off takes about eight seconds at the podium. 3rd, 2nd and 1st are celebrated, the host reads the names, and
  rosettes and coins go out. The next round opens at once.
- 1st, 2nd and 3rd keep a numbered rosette and get coins. Everyone else who entered gets thank-you coins.
- Miss a round and nothing happens: no streak, no penalty, nothing to pay back.

Why it serves "harvest now or keep growing?": your ripe pumpkin's tag shows the place it would take now. Weighing
gives a place and a rosette on top of the sale (unchanged). Growing on aims at the ladder's next ribbon and a higher
place later. Both answers pay; neither loses anything.

## 4. The round and its rhythm

- **Length.** 600 s, from server time, the same on every server (the restock's deterministic pattern). The ceremony
  sits halfway between two cart arrivals (cart every 300 s; ceremony offset 150 s), so the bell and the cart never
  land together: carts arrive about 2:30 and 7:30 into each round, the bell at 9:00, the ceremony at 10:00.
- **Lanterns** (both directions, on the podium's beam; B also mirrors them on the HUD marker). Lantern 1 lights when the
  round opens, then 2, 3 and 4 every 135 s (2:15, 4:30, 6:45); lantern 5 lights at 9:00 with the bell. Each lights with
  `settle` and a soft pluck heard only near the podium. Never a number, never a ticking sound.
- **The call** (T-60, T = the round's end). Lantern 5 lights; the podium bell swings three times over 1.2 s with the
  WeighOffBell sound (3D at the podium, rolloff like the cart's Restock bell, so the whole fair hears it softly). The
  host fades from the stage and appears beside the podium (the greet beat's local move), then says HostCall. She
  returns to the stage at T+6.
- **The ceremony** (T+0 to T+6, section 6). The next round's lantern 1 lights at T+7.

## 5. Entering, and how your best this round shows

### 5.1 What enters
- Every harvest whose server time falls inside the round. Only the heaviest per player counts; a lighter later harvest
  changes nothing. Ties: the earlier weigh keeps the higher place.
- A harvest during the ceremony (T+0 to T+6) belongs to the next round.
- A player who leaves before T drops out of the standings and the places re-sort. They keep everything they earned
  from the sale; they simply aren't in this weigh-off.

### 5.2 The podium is the live standings (both)
- The podium beside the stage always holds the round's current top three as display copies of the pumpkins (crop and
  look as weighed, scaled to fit their step) with a plate on each step: the place medal, the grower's name, "{lbs} lbs".
- When a new entry takes a place: after its scale show it hops onto its step (`pop` + 0.3 s arc, PodiumHop), the
  pumpkin it beats hops off (`leave`), and the plates re-sort (`settle`). Clients animate the hop; the server owns the
  standings.
- Empty steps (B, or a server with fewer entries) show the plate "Your giant / could be here".
- A: the fair's growers' plates are straw-yellow with a small sun hat, so it is always clear who is a player.

### 5.3 Your full weigh-in (A2 timeline, additions only)
| t (s) | Addition | Sound | Motion |
|---|---|---|---|
| 2.0 | A place tag drops from the scale display, beside the weight: the place medal and "2nd so far", or the entry ribbon and "In the weigh-off" outside the top three. | PlaceTag (a light paper flutter) | `settle`, one small swing |
| 2.4-3.0 | Top three only: your pumpkin hops from the scale onto its podium step (the podium is in the weigh-in shot); the beaten pumpkin hops off. | PodiumHop at landing | `pop` + arc |
| 3.4 | The camera returns (0.4 s later than Drop 1, only when it placed). | - | `ease-cam` |

- **The first weigh-in stays quiet about the contest**: it enters, but shows no place tag and no hop, so the host's
  first-pumpkin line carries that moment.
- **Skip** pops the place tag at once and lands the pumpkin on its step; the return follows as in Drop 1.
- The place tag never says "1st" before the ceremony without "so far".

### 5.4 Your quick weigh-in
The 1-second stamp over the plot gains the place medal when the harvest takes a top-three place. Otherwise the entry
counts quietly.

### 5.5 Your ripe pumpkin's tag (both)
On your own ripe pumpkins only (a per-viewer client bit, like the water drop), the tag's Ripe row adds the place medal
of the place this pumpkin would take right now, but only when it would place in the top three and would improve your
current entry. It updates on standings changes. This is the "harvest now?" answer, at the button that decides it.

## 6. The weigh-off ceremony

### 6.1 In the world (same in both; everyone near the stage sees it; the camera never moves)
| T (s) | What happens | Sound | Motion / VFX |
|---|---|---|---|
| -60 | The call (section 4). | WeighOffBell | bell swing, lantern `settle` |
| 0.0 | The round closes. All five lanterns pulse once; the scale display reads "THE WEIGH-OFF!" until 6.0. | WeighOffFanfare (3D at the podium, wide rolloff) | lanterns pulse once (0.6 s) |
| 0.4 | 3rd: its pumpkin hops in place; the 3rd rosette pins onto its plate. | PodiumHop | `pop`; Confetti 10 |
| 0.9 | 2nd, the same. | PodiumHop | `pop`; Confetti 12 |
| 1.4 | 1st, the same, a little bigger. Fairgoers cheer (emote); a warm light pulses under the 1st step. | PodiumHop + Claps | `pop`; Confetti 18 (40 in all) |
| 1.6 | The host reads the names in one fixed line (6.4). | - | bubble |
| 2.4 | Personal results go out (6.2 / 6.3). | Prize or Thanks, then Coins | card or row; coin flight; the rosette flies into the bag |
| 6.0 | The podium clears: pumpkins hop off and fade (`leave`, 0.15 s apart), plates reset, lanterns go dark; A: the fair's growers' pumpkins hop back on (6.6 / 7.0 / 7.4). The host returns to the stage. | - | `leave`, `pop` |
| 7.0 | Lantern 1 lights: the next round is open. | LanternLight | `settle` |

- No suspense: the places stood on the podium all round, so nothing is revealed. No drum roll, no slowing down.
- A round with no player entries has no ceremony: the lanterns reset quietly.

### 6.2 A: what entrants see wherever they are
- A **result card** in the ribbon banner's slot (top-left), at T+2.4 or when the moment lock frees: `settle` in, holds
  4.0 s, `leave` out. Never a camera move.
  - Placed: red card, the place rosette, "3rd place!" over "+82 coins · 412 lbs Lumina".
  - Didn't place: paper card, the entry ribbon, "Thanks for entering!" over "+12 coins · 118 lbs Patch Pumpkin".
  - First weigh-off ever: "Your first weigh-off!" over "Thanks for entering · +8 coins".
  - When the player is more than about 60 studs from the podium, the card adds a mini podium: three crop portraits
    with medal, name and weight. At the stage it doesn't (the world shows it).
- Waits for the moment lock. With the stall or satchel open it waits up to 20 s for the panel to close; after that it
  is dropped, and the coins still count up in the purse, the bag still wiggles and the Ribbons tab gets its dot.
- Players who didn't enter see nothing; they hear the bell and the fanfare far off.

### 6.3 B: the card for everyone
- At T+0.0 a **weigh-off card** settles in on every screen of players past their first weigh-in (TutorialStep 3 or
  more): title "The Weigh-Off!", the five lanterns, three podium columns (2, 1, 3) that fill at 0.4 / 0.9 / 1.4 s
  (crop portrait, step with the place medal, name, weight), the host's line written in it at 1.6 s, and at 2.4 s your
  row: "2nd place! +137 coins" or "Thanks for entering! +12 coins" (no row if you didn't enter).
- At 4.5 s (or a tap on the card) it tucks into the round marker (`leave` + a 0.4 s flight); the marker starts the next
  round.
- Within about 60 studs of the podium the card is skipped and only your row shows, as A's small card.
- Waits for the moment lock; with a panel open, waits up to 20 s, then shows only your row (as A's card), or nothing.
- Placement on a phone: between the move zone and the jump zone at 844x390 (about 336 px wide). On 16:9 phones
  (667x375) that gap is too narrow, so the card overlaps a touch zone there: it is non-interactive except the tuck tap,
  which ignores taps inside the move and jump zones (board issue #5).

### 6.4 The host's lines (Content.Lines; DisplayNames only inside these fixed templates)
- HostCall "Weigh-off soon! Weigh your best, or grow it for the next one."
- HostWinners3 "1st {name1}! 2nd {name2}! 3rd {name3}! Well grown, everyone!"
- HostWinners2 "1st {name1}! 2nd {name2}! Well grown, both of you!" (B only)
- HostWinners1 "Just one grower this round: {name1}, 1st place!" (B only)
- The call and the winners line take priority over the host's other lines; the NPC line gap (6 s) still applies.

### 6.5 Edge cases
- Your full weigh-in runs through T: your camera is at the scale, the ceremony plays behind it, your result shows after
  the moment lock.
- Joining during a ceremony: the podium is mid-ceremony; no card (you haven't entered); the next round is yours.
- Server shutdown before T: the round is simply gone; nothing is lost (entries cost nothing).

## 7. Results and rewards (placeholders for the architect)

| Who | Gets | Kept |
|---|---|---|
| 1st | 1st place rosette + coins = half the entry's lbs | `contest.firsts` +1 |
| 2nd | 2nd place rosette + a third of the lbs | `contest.seconds` +1 |
| 3rd | 3rd place rosette + a fifth of the lbs | `contest.thirds` +1 |
| Everyone else who entered | thank-you coins = a tenth of the lbs (rounded, at least 5) | `contest.entered` +1 |

- Every entrant's `contest.entered` rises once per round, placers too. Players only ever see coins, never shares.
- Granted at T, server side, in one profile update per entrant; idempotent by the round index (`contest.lastRound`).
- Fair growers (4A) take places but receive nothing.
- Coin amounts, rounding and caps are the architect's (economy); Aiden reviews them at release like the ribbon bonuses.

## 8. Quiet servers (choice 4)

- **4A, the fair's growers enter too.** Three named fairgoers enter every round with fixed pumpkins, written on their
  plates: Fern, Sugar Pie, about 120 lbs; Theo, Cinderella, about 350 lbs; Mabel, Jarrahdale, about 900 lbs. Their
  weights never change and never follow yours. A new player can take 3rd in the first session, 2nd on day two, 1st
  within a week; a big grower takes 1st whenever they enter. Those fairgoers show their names (like Hattie) and cheer
  when they place. Names and weights are placeholders; names are Aiden's call at release.
- **4B, players only.** Alone, your entry is 1st every round; steps 2 and 3 show "Your giant could be here", and the
  host says HostWinners1. Honest, but a 1st is then worth less and the contest gives no reason to grow bigger alone.

## 9. New players and players who join mid-round

- **Brand-new player.** Nothing about the contest shows before the first weigh-in. That weigh-in enters quietly (5.3).
  The next ceremony brings "Your first weigh-off!" (A's card, or B's row), with the mini podium when away. B's card and
  marker appear only after the first weigh-in. The A4 first-session timeline is otherwise unchanged; a newcomer's
  first weigh-off comes 1-10 minutes in, depending on the clock.
- **Returning player mid-round.** Arrives at their patch as today (welcome-back floats, gift pop). The podium and its
  lanterns show the round so far (B: the marker too). Anything weighed from now on counts in full.

## 10. The goal chip (A5) and the contest

- The weigh-off is **never a goal candidate** and never writes a done line. The one-goal rule stays: one goal, held at
  least 60 s, chosen from ribbon, plot, Index and come-back. A contest every ten minutes would make the chip churn,
  and fresh eyes run 1 failed on exactly that.
- The contest lives in its own places: the podium and its lanterns, the bell, your ripe pumpkin's tag, your weigh-in
  (and B's marker, which is a status, not a goal).
- **Best-so-far tick (#20).** The Ribbon goal's bar keeps drawing the growing pumpkin (A5), and gains a pale ghost fill
  up to max(Heaviest, growing) / rung plus a small ink flag at that point. A replant leaves the ghost and flag in place,
  so the drop reads as "a new pumpkin", not lost progress. No new data (Heaviest is published).
- The come-back beat and welcome back are unchanged.

## 11. The collection

- **Satchel, Ribbons tab (both).** A fifth tab after Gift, its icon the 1st place rosette. Tab labels drop to 14 px
  with 24 px icons so five fit the satchel as built. The page: "Personal best" (the six ladder ribbons; earned ones
  bright, the next one outlined in red with its weight, later ones faded), "Weigh-off rosettes" (1st, 2nd, 3rd with
  "×N", and the entry ribbon with "Entered ×N"), and "Your heaviest: {lbs} lbs {crop}" with its portrait. A red dot on
  the tab when a rosette arrived this session and the tab wasn't opened since (no saved field). Read only.
- **A: your gate.** Under the owner sign, on both faces, a rope rail with up to four hanging pictures: the highest
  ladder ribbon you hold, then 1st, 2nd and 3rd rosettes with "×N" tags (omitted at 0). Server-written world text on
  change. A new rosette pops on with a few sparkles if the owner can see it. Free patches show no rail.
- **B: the Prize Wall.** A painted board beside the Records Board titled "Prize Wall", a row per patch owner present:
  name, highest ladder ribbon, rosettes with counts; your own row outlined (client-side highlight). Rows appear and
  leave with players. Server-written on change.

## 12. World life added

- The podium, its beam (a painted "THE WEIGH-OFF" board), five lanterns and a brass bell (section 14).
- The host steps to the podium for the call and the ceremony (a local move with her fade, like the greet beat).
- Fairgoers turn to watch and cheer at 1st (and, 4A, the placing fair grower cheers).
- Claps at the stage; the scale display reads "THE WEIGH-OFF!" during the ceremony, then returns to its idle state.
- Lantern states, the bell swing, hops and confetti are client-side from server time and replicated standings; no
  server CFrame writes on NPCs or props.

## 13. Kits

### 13.1 Sound (`Balance.Audio` keys; one warm family; Roblox library only; nothing ticks)
| Key | New or reuse | Use | Note |
|---|---|---|---|
| WeighOffBell | new | the call | two warm strokes of a hand bell, ≤1.5 s, 3D at the podium bell, rolloff like Restock |
| WeighOffFanfare | new | T+0.0 | a short warm flourish on bells or glockenspiel, ≤1.5 s; no brass blare, no drum roll |
| PodiumHop | reuse WeighThud | a place hops | speed about 1.25, volume about 0.3 |
| LanternLight | reuse UiTap | each lantern | speed about 0.8, volume 0.2, 3D, heard within about 30 studs |
| Prize | reuse Ribbon | your place | speed about 0.9, then Coins |
| Thanks | reuse GoalDone | thank-you | then Coins |
| PlaceTag | reuse UiOpen | the place tag drops | trimmed to about 0.3 s, volume 0.25 |
| (B) card in / out | reuse UiOpen / UiClose | the card | as panels |
| (A) GateSparkle | reuse Sparkle | a rosette joins the rail | trimmed to 0.5 s, only in view |
| Claps | reuse | 1st place | stage, 3D |

The Game Master picks the two new ids with `search_asset` and verifies they load; the rest are Drop 1 rows.

### 13.2 Effects
Confetti (pooled) at the podium: 10 / 12 / 18 (40 per ceremony); PlotSparkle reused for the gate rail; the lanterns
are Neon parts whose colour and transparency change on state change only; a brief warm PointLight pulse under the 1st
step (0.6 s). No new emitter templates.

### 13.3 Motion tokens used
`pop` (hops, rosette pins, medals, the marker glow), `settle` (lantern light, place tag, cards in, plates re-sort),
`leave` (cards out, podium clear), `count` (purse), `float` (bell swing: three swings over 1.2 s; the place tag's single
swing), `ease-cam` (only the owner's weigh-in, 3.4 s return when placing). Nothing flashes faster than 3 times a
second; the lantern pulse happens once.

## 14. New art

| Piece | Who | What | Board |
|---|---|---|---|
| 1st place rosette | Game Master render | `Rosette.json` variant, R #ef7d22, r #d4660f, q #ff9a45 (pumpkin orange), the numeral 1 drawn in ink voxels on the 6x6 cream centre; optional third tail | stand-in: recoloured Rosette_Red render + drawn medallion |
| 2nd place rosette | Game Master render | variant R #2aa89c, r #1a8a80, q #45c2b5 (teal), numeral 2 | stand-in |
| 3rd place rosette | Game Master render | variant R #e3699b, r #c9507f, q #f285b0 (rose), numeral 3 | stand-in |
| Entry ribbon | Game Master render | a new small voxel model: a flat hay strip #e8cf8a with a fair-red stripe #c8473a, a notched tail and an orange pumpkin stamp; not a rosette, so it never competes with a place | stand-in drawing |
| Place medal | experience-designer (UI) | a disc in the place colour, cream centre, ink number; Frame + UICorner + UIStroke + TextLabel; used on tags, plates, stamps, the marker, cards | drawn |
| Podium | world-builder | three painted steps (2, 1, 3) with cream caps and a band of each place colour; a beam with a painted "THE WEIGH-OFF" board; five lanterns (Neon, client-lit); a brass bell; three plate SurfaceGuis; a PodiumMark for the host | stand-in drawing |
| Gate rail (A) | world-builder + experience-designer | a rope under each OwnerSign, both faces, and its SurfaceGui | drawn |
| Prize Wall (B) | world-builder + experience-designer | a painted board about 14 x 8 studs beside the Records Board, six rows of world text | drawn |
| Marker bell (B) | Game Master render | a small voxel bell portrait for the HUD marker | uses the board's bell icon |

Contest colours were chosen to differ from every ladder colour (White, Green, Red, Blue, Purple, Gold) and from each
other; the numeral carries the rank at small sizes, and the cream medallion keeps a rosette readable on an orange
pumpkin.

## 15. Small fixes folded in (#19, #20, #22)

| # | Where | Today | Drop 2 |
|---|---|---|---|
| 19 | Stall road | "Next cart" unexplained | "Fresh seeds coming" beside the road; the cart still rolls toward the stall, never a number |
| 19 | Stall stock | little squares unexplained | small seed packets, plus "{n} left" in words |
| 19 | Water button | nothing says what watering does | the gain under the label: "+{lbs} lbs" (needs a per-slot projected water gain from the server, not a saved field) |
| 19 | Free patch sign | "Free patch / for the next grower" read as an offer | "Waiting for a grower" / "the next player to join gets it" |
| 19 | Index | looks and "+100 coins" unexplained | one line under the headings: "Any pumpkin can come out Frosted, Golden or Moonlit at the weigh-in."; each row "Fill row: +{coins} coins" (honest about luck; no odds, no promise) |
| 19 | Empty plot button | "Find seeds" leads to a shop unsaid | "Seed stall" (names where the trail leads) |
| 20 | Goal chip | the bar falls at a replant | the best-so-far ghost and flag (section 10) |
| 22 | Host at the weigh-in | the line reads faint (still fading in at 2.2 s) | start the line at 1.4 s so it has settled by 2.0 s; BubbleChatConfiguration text larger (about 18 on phones) and fully opaque; keep the host's head against the sky in the weigh-in shot |
| 22 | Plaza NPC bubbles | a bubble hid behind the purse | an NPC starts a line only when its head is on screen below the HUD row (or off screen) |

## 16. What the experience needs from data and systems (player terms; the architect designs it)

- **Saved (schema v2, additive, F):** `contest.firsts`, `contest.seconds`, `contest.thirds`, `contest.entered`,
  `contest.lastRound`. Nothing else is saved; the Ribbons tab's dot is per session.
- **Published to clients:** the round clock (derivable from server time, as the cart), the current top three (name,
  crop, look, lbs, and whether it is a fair grower), your own entry (lbs, place), your counts (for the tab, A's rail,
  B's wall), and per slot the projected water gain.
- **Messages:** your standing after a weigh-in (for the place tag), your result at T (place or thanks, coins), and the
  ceremony start (for B's card and the world beats). Append rows to Ui_Notify; never a new remote.
- **Analytics (proposal):** economy sources WeighOff_1st, WeighOff_2nd, WeighOff_3rd, WeighOff_Thanks (Gameplay); a
  funnel step 7 "FirstWeighOff" (the first ceremony with an entry), additive to the fixed steps 1-6.

## 17. Performance (6 players x 5 pumpkins on a phone)

- Podium: three display pumpkins (up to 18 parts), three plates, five Neon lanterns and a bell; lanterns change on state
  change only (about six times a round); the bell swings 1.2 s twice a round.
- Ceremony: confetti 40 per ceremony, one PointLight pulse, three hops; at most every 600 s.
- A: six gate rails (two faces each) written on change only. B: one wall SurfaceGui; one card at a time.
- Server: standings update on harvest; one awards pass at T (at most six profile updates); no per-frame work.
- Playtester Test 7 stays green with Showcase(1500), NPCs idling, the cart moving, a full weigh-in and a ceremony.

## 18. Calm, kind and honest

- No entry fee, no bets, nothing staked; entering is automatic and costs nothing; missing a round costs nothing.
- No countdown numbers anywhere; the lanterns are progress without numbers, like the cart road; nothing ticks.
- Nothing contest-related sits near a Robux price: the marker and lanterns never appear in the Treats tab or near it.
- No reveal and no suspense: places stand on the podium all round; the ceremony celebrates them in 1.4 s.
- No wheels, reels or spinning; places come from weight alone; no randomness in prizes.
- DisplayNames appear only in fixed templates (plates, the host's line, cards, the wall); fair growers' names are rows.
- Nothing here changes a maturity questionnaire answer: no paid element, no gambling mechanic, no free text.

## 19. Open questions

For Aiden:
1. The four picks (section 2), whole or mixed.
2. 4A only: the fair growers' names and the three weights (placeholders: Fern 120, Theo 350, Mabel 900).
3. The contest colours: pumpkin orange, teal and rose for 1st, 2nd and 3rd. OK?
4. The new free-patch sign words: "Waiting for a grower" / "the next player to join gets it". OK?

For the architect:
5. Place and thank-you coin amounts, rounding and any cap (placeholders in section 7).
6. Where the podium stands: beside the stage on the Records Board side, inside the weigh-in camera's view and never
   between that camera and the scale. F's suggested strip between the stage steps and the spawn pad would block the
   weigh-in shot (board issue #1).
7. The per-slot projected water gain for the Water button (#19).
8. Standings rules: ties (earlier weigh keeps the place), leaving players dropping out, the round boundary at T.
9. The StageService split before any contest code (baseline: GardenService about 167 of 200 locals).
10. B only: the card's behaviour on 16:9 phones, where no gap between the touch zones fits it.
