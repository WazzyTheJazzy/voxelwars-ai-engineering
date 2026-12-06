<!-- Drop 2 blueprint (2026-10-12). roblox-architect, TYPE B; filed verbatim by the Game Master (subagents in this run cannot
     write report files). 81 tool uses, about 41 minutes. GM verification: header, HOOK, ORIGINALITY CHECK: PASS, CONTENT LABEL
     TARGET: Minimal, KITS USED, PART BUDGET 520 (< 1200), remotes table with validation on every row (B11, no new remote),
     PLAY-TEST WALKTHROUGH with TutorialStep 6 and ContestEntered >= 1, drills D10/D11, ARCHITECTURE COMPLETE; the pick
     (1A, 2A, 3B, 4A and the kept defaults) applied in A1-A10 and C1-C4. DECISION: accepted; saved as architecture-v2-drop2.md
     with the Game Master decisions appended there. -->
# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode; one blueprint delta) | Studio: not provided | Report path: T-Interactive/games/giant-pumpkin/reports/v2/42-roblox-architect-drop2.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md (Drop 1 as built, read in full: F, A5 with every Game Master decision, A7, the B sections and the module list) on T-Interactive/games/giant-pumpkin/architecture.md (v1 economy and data) | Task: TYPE B blueprint delta for the live game Giant Pumpkin Weigh-Off (Public; universe 10770294697, place 94361761899405; Drop 1 live as place version 99 since 2026-10-12): Drop 2 "The Weigh-Off" of the v2 brief. Add the recurring server-wide weigh-off contest with its ceremony, the kept contest rosettes and the schema v2 change, plus the small fixes the board folds in. Keep the economy, receipts, product and pass ids, and everything Drop 1 built that the pick does not change.
Task type: B | Genre: Giant Pumpkin, a cosy autumn-fair idle-growth game (one never-stopping giant per patch slot; harvest any time to weigh and sell, or keep it growing)
HOOK: Your giant pumpkin keeps growing while you're away, so come back and thud it onto the fair scale: every ten minutes the fair's three heaviest weigh-ins win a numbered rosette.
ORIGINALITY CHECK: PASS
Originality source: online (web search 2026-10-12: Grow a Garden Summer Harvest guides; a search for a Roblox weigh-off contest found no such game; rblxdb.com returned HTTP 429), on top of Drop 1's check (carried from cycle 1, re-checked 2026-10-11)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 520 (hard limit 1200; actual before this cycle 450)

## How to read this delta

- **Source of truth.**
  - This document becomes `architecture-v2-drop2.md`.
  - It is a delta on `architecture-v2.md` (Drop 1 as built), which is itself a delta on `architecture.md` (v1).
  - Where they disagree, this document wins.
- **Aiden's pick (2026-10-12), applied everywhere:**
  - 1A: the weigh-off plays at the stage, and entrants who are elsewhere get a small result card.
  - 2A: rosettes hang on your patch gate.
  - 3B: a round marker sits beside the goal chip.
  - 4A: the fair's three growers weigh in too.
  - Defaults kept:
    - contest rosettes in pumpkin orange, teal and rose for 1st, 2nd and 3rd;
    - the growers Fern (Sugar Pie, 120 lbs), Theo (Cinderella, 350 lbs) and Mabel (Jarrahdale, 900 lbs);
    - the board's free-patch sign copy.
- **Not built (the B side of the board):** the weigh-off card on every screen, the Prize Wall, players-only rounds, and the HostWinners2/HostWinners1 lines.
- **Unchanged:**
  - the economy: Crops, Mutations, GiftTiles, SlotPrices, the growth formula, and the ribbon ladder with its bonus;
  - purchases: ProcessReceipt, the ledger, pass effects, product and pass ids and prices (MonetizationService and ShopService are not edited);
  - the 8 remotes and their validation;
  - the goal chip's candidates and every A5 Game Master decision;
  - the first-session timeline (Drop 1 A4) up to the first weigh-off;
  - every Drop 1 sound, motion token and FX template;
  - every v1 and Drop 1 coordinate (`world/*.luau`, `world/v2-*.luau`).
- **No coordinates and no literal UI strings in this document:**
  - World pieces are placed relative to named instances, with clearances in studs.
  - UI is specified by job, data, motion, sound and stable Name.
  - Player copy lives only in Content rows by key. B12 lists the words.

| Input | Resolution here |
|---|---|
| Board #1: the podium in F's strip would block the weigh-in shot | C1: the podium stands beside the stage on the Records Board side (screen-left in the shot) and never crosses the camera's lines to the platform or the display. Proof by capture and rays. |
| Board #2: players-only solo 1st | Closed by the pick (4A) |
| Board #3: B's card has no safe gap | Closed by the pick (1A). A's card takes the ribbon banner's slot. |
| Board #4: the satchel needs a fifth tab | C4: the tab row is re-laid at 14 px labels, 24 px icons and 44 px targets. Test 5 checks 844x390 and 667x375. |
| Board #5: long DisplayNames | C4: fixed-size text with an ellipsis on plates and the mini podium. The host's line carries full names. |
| Board #6: Water "+N lbs" needs a server number | B5: slot attribute `WaterGainLbs`, replicated and never saved |
| Board #7: two top-three displays | C1: distinct boards and colours, with open floor between them |
| Spec Q5: coin amounts | B3.5 |
| Spec Q6: podium place | C1 |
| Spec Q8: standings rules | B3.3 |
| Spec Q9: StageService split first | B2, and step 1 of D |
| Spec 16: funnel step 7 "FirstWeighOff" | Not taken. An onboarding step logged early auto-completes every step before it, so a weigh-off before the replant would count a replant that never happened. B6 uses custom events instead. |
| 3B: "the marker appears after the first weigh-in" | The marker first appears with the first weigh-off result, when the card leaves into it (A2 says why). Listed for the release review. |
| Drop 1 deferrals: the WeighQueue and PlotSigns splits | B9: both split now, because Drop 2 grows WeighIn and PatchView |
| Buglist #19, #20, #22 | A12 |
| Buglist #7 and #8 (banner width), #14 (NPC idle phase), #15 (bubble under the HUD row) | Folded in. Each waited for "the next touch" of a module Drop 2 edits (A12). |
| Buglist #12: pony name | Decided: no pony name tag in Drop 2. `Content.Names.Pony` stays, unread. |

## Core Concept

Every ten minutes the fair holds a weigh-off:
- Each player's heaviest pumpkin weighed during the round enters by itself.
- The podium beside the stage shows the live top three. In a quiet server the fair's three growers hold it.
- A short ceremony gives 1st, 2nd and 3rd a numbered rosette to keep and coins, and gives thank-you coins to everyone else who entered.

The genre lens is still one giant per plot and "sell now or keep growing?". Drop 2 gives that choice a second, shared answer: weigh now for a place this round, or grow on for a better place later. Neither choice loses anything. The game finally holds the weigh-off its title promises, with no lobby, no timer and no forced camera: the contest runs on top of the idle loop.

## Originality Check

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Grow a Garden, Summer Harvest event (2025; every hour, for 10 minutes) | hand summer crops to an NPC for a server-shared points pool; tiered rewards, some of them crates | entry is automatic from your normal harvest and the pumpkin still sells; one heaviest pumpkin per player; places by weight alone; kept numbered rosettes; named fair growers as fixed rivals; no crates, no random rewards, no countdown clock | title, icon and description unchanged (Weigh-Off was already the title); no "harvest event" wording | a podium beside our existing scale stage and a rail on your own gate, not a central event machine |
| Dress to Impress (round-based runway contest with a top-three podium) | timed dress-up rounds, player voting, podium | no voting, no round lobby, no forced camera; the contest rides on the idle loop; the server measures the weight that decides each place | unchanged | one prop beside the stage, no runway or waiting area |
| Grow a Garden (35B+ visits) | many crops, multi-harvest, weather, pets, paid stealing | as in Drop 1, plus a server contest GAG lacks | unchanged | unchanged |
| Real giant-pumpkin weigh-offs (Half Moon Bay; the B.C. weigh-off, 2026-10-03) | not games | the theme the title already names | — | — |

Verdict: **PASS.** No listed hit matches our loop plus another column. GAG's nearest event is a shared points drive with crates, and DTI's podium crowns a voted round. The 2026-10-12 search found no Roblox weigh-off game.

## Content Label

Minimal, unchanged. What the contest will not put in:
- **No gambling look:**
  - no entry fee, bet or stake;
  - no reveal or suspense: places stand on the podium all round, and the ceremony celebrates them in 1.4 s;
  - no drum roll, wheel, reel, spinner or slot sound;
  - prizes come from weight alone; nothing is random.
- **No countdown numbers:**
  - the round shows as lanterns (progress without numbers), and nothing ticks;
  - the marker hides while the satchel shows Treats, so nothing contest-related sits near a Robux price.
- **No pressure copy:** the host's call offers both choices.
- **No free text:**
  - DisplayNames appear only inside fixed templates (plates, the host's winners line, the mini podium);
  - each client resolves them from the Player object by UserId, and the server sends no name string;
  - the gate rail shows pictures and counts only.
- **None of the rest:** no fear, violence, romance, crude humour or rewarded media feed.

PolicyService descriptors Aiden declares: **none** (unchanged). No questionnaire answer changes: no paid element touches the contest, and its rewards are deterministic.

## Kit Composition

Base: none (`T-Interactive/kits/README.md` does not apply). Hazards still honoured:
- exactly one ProcessReceipt, untouched;
- no custom chat;
- audio only from Roblox's licensed library, verified in `content/assets.json` (gate C3);
- the store name `GiantPumpkinPlayer_v1` is never renamed (the version lives on the profile);
- clients only prompt purchases.

## Retention Design

- **First 60 s (bounce):** unchanged (Drop 1 A4). Nothing about the contest shows before the first weigh-in, and that weigh-in enters quietly.
- **Visible progress every 30 s:**
  - Drop 1's ticks;
  - something shared every two or three minutes: a podium lantern (0:07, 2:15, 4:30, 6:45, 9:00 of each round), the cart (2:30, 7:30), the bell (9:00) and the weigh-off (10:00);
  - a ripe pumpkin's place medal moves as other players weigh.
- **D1 return reason:**
  - Drop 1's: offline growth, welcome-back floats, ribbons, the gift and the Index;
  - named targets: beat Fern's 120 lbs in the first session, Theo's 350 overnight, Mabel's 900 within a week;
  - rosettes count up on your gate and in the Ribbons tab.
- **Weekly live-ops slot:** Saturday 16:00 UTC, unchanged. One new row type: a `Content.FairGrowers` change, such as a visiting champion with a bigger pumpkin for the weekend, is a config row, not a system.

---

## A. EXPERIENCE FIRST

Conventions:
- Times are seconds from the trigger.
- Sound keys are `Balance.Audio.<Key>`; motion tokens are Drop 1 A3's (pop, settle, leave, count, float, ease-cam); VFX keys are `ReplicatedStorage.Assets.Fx.<Name>`.
- Copy keys are `Content.Copy`/`Lines`/`Text` rows (B12).

### A1. The round as the player meets it

| Round time | What the fair does | Sound | On your HUD (from your first weigh-off on) |
|---|---|---|---|
| 0:00 | The round opens. If a weigh-off just ran, the podium is still clearing (A5). | — | pips dark |
| 0:07 | Lantern 1 lights on the podium's beam (settle). | LanternLight, heard only near the podium | pip 1 |
| 2:15 | Lantern 2 | LanternLight | pip 2 |
| 2:30 | The seed cart arrives (Drop 1) | Restock | — |
| 4:30 | Lantern 3 | LanternLight | pip 3 |
| 6:45 | Lantern 4 | LanternLight | pip 4 |
| 7:30 | The seed cart again | Restock | — |
| 9:00 | **The call.** Lantern 5 lights. The bell on the beam swings three times over 1.2 s. The host fades from her stage home, appears at `Podium.PodiumMark` and says HostCall. | WeighOffBell, 3D, heard softly across the fair | pip 5 and one glow |
| 10:00 | **The weigh-off** (A5), only when at least one player entered. Otherwise the lanterns go dark quietly and the host goes home. | WeighOffFanfare | pips pulse once, then go dark |

- Server time sets the round, the same on every server. ContestService publishes each round's start and end (B3.1).
- The weigh-off always lands halfway between two cart arrivals (asserted at boot). The cart's busy window (arrival −60 s to +38 s) never meets the bell or the ceremony.
- No numbers anywhere and nothing ticks. A lantern is progress, like the cart road.

### A2. The round marker on the HUD (3B)

- **Shows:**
  - a small painted pill in the HUD's top row, beside the goal chip: the bell picture and five lantern pips;
  - once you have an entry this round, the bell gives way to your place medal (1st to 3rd, in the place colour) or the entry ribbon (entered, outside the top three).
- **First appears with your first weigh-off result:** the result card leaves into it (A6). After that it shows at every join.
  - Why not right after the first weigh-in: that minute belongs to the first goal ("Next ribbon: 100 lbs", the trail to the stall), and fresh eyes run 1 failed on a busy chip.
  - An unexplained bell beside the chip would be a second, unexplained thing at the worst moment.
  - The first result card explains the marker as it creates it.
- **Lanterns:**
  - The pips follow the podium's lanterns by the same server-time rule (ContestRound).
  - At the call, pip 5 lights and the marker glows once (pop, Glow for 1.2 s). It has no sound of its own; the bell is heard from the world.
  - At the weigh-off the pips pulse once at 0.0, go dark at 6.0 (at once with no ceremony), and pip 1 lights 7 s into the next round.
- **Tap:** UiTap and a trail to `Hub.Podium.ViewMark`.
- **Hiding:**
  - During a full weigh-in it steps aside with the chip and comes back with it.
  - It hides while the satchel shows the Treats tab.
- **It is a status, never a goal:** no words, no bar, no done line.

### A3. Your weigh-in: the contest additions (Drop 1 A2 stays; additions only)

| t (s) | Addition | Sound | Motion / VFX |
|---|---|---|---|
| 1.4 | The host's weigh-in line starts here, moved from 2.0, so it has settled by the ribbon (#22). | — | bubble |
| 2.0 | A place tag drops from the scale display's bottom edge, beside the weight: the place medal with PlaceSoFar, or the entry ribbon with PlaceEntered outside the top three. | PlaceTag | settle, then one float swing |
| 2.4–3.0 | Top three only: your pumpkin hops from the scale onto its podium step (an arc, shrinking to the podium's display size). The pumpkin it beats hops off. | PodiumHop on landing | pop and arc |
| 3.4 | The camera returns, 0.4 s later than Drop 1, only when the pumpkin hopped. Otherwise it returns at 3.0. | — | ease-cam |

- **When the tag and hop show:** only when this harvest set or raised your entry (a ContestEntry fact came with it). A lighter harvest leaves your entry alone and shows nothing about the contest.
- **The first weigh-in stays quiet:** it enters, but shows no tag and no hop. The host's first-pumpkin line carries that moment.
- **"1st" is never shown before the weigh-off without "so far".**
- **Skip:** the tag pops at once, the pumpkin lands on its step, and the return follows as in Drop 1.
- **During the ceremony window (the weigh-off's 0.0–6.0 s):**
  - A harvest belongs to the next round.
  - Its tag shows the new round's place.
  - Its hop waits for the podium's re-fill at 6.0 (A5).
- **Quick weigh-in:** the 1-second stamp over the plot gains the place medal when the harvest took a top-three place (never on the first weigh-in). Otherwise the entry counts silently.

### A4. Your ripe pumpkin's tag

Your own ripe pumpkins only, from your first weigh-off on (the marker's rule):
- **What:** the tag's Ripe row adds the medal of the place this pumpkin would take if weighed now.
- **When it shows:** only when that place is in the top three and the pumpkin is heavier than your current entry.
- **Updates:** when the podium or the weight changes. Hidden during the ceremony window.
- **Who decides:** it is a per-viewer client estimate from the replicated standings; the server decides the real place at the weigh-in.
- **Why:** this is the "harvest now?" answer, on the button that decides it.

### A5. The weigh-off at the podium (1A): nobody's camera moves

| T (s) | What happens | Sound | Motion / VFX |
|---|---|---|---|
| −60 | The call (A1) | WeighOffBell | bell swing; lantern settle |
| 0.0 | The round closes. All five lanterns pulse once (0.6 s). The scale display reads DisplayWeighOff until 6.0 (server). | WeighOffFanfare, 3D at the podium, wide rolloff | pulse |
| 0.4 | 3rd: its pumpkin hops in place, and the 3rd medal on its plate pops. | PodiumHop | pop; Confetti 10 |
| 0.9 | 2nd, the same | PodiumHop | pop; Confetti 12 |
| 1.4 | 1st, the same, a little bigger. Fairgoers and the growers cheer. A warm light pulses under the 1st step. | PodiumHop + Claps | pop ×1.15; Confetti 18 (40 in all); 0.6 s light |
| 1.6 | The host reads all three names in one fixed line, HostWinners (players' DisplayNames, growers' names). | — | bubble |
| 2.4 | Personal results go out (A6). | Prize or Thanks, then Coins (entrants only) | card |
| 6.0 | The podium clears: pumpkins hop off and fade 0.15 s apart, plates reset, lanterns go dark, the host goes home. | — | leave |
| 6.6 / 7.0 / 7.4 | The new round's standings hop on: the growers from their trolleys, plus any player who weighed in during the ceremony, in place order. | PodiumHop | pop |
| 7.0 | Lantern 1 lights. | LanternLight | settle |

- **No suspense:** the places stood on the podium all round.
- **A round with no player entry has no ceremony.** At the boundary the lanterns go dark, the growers stay, and lantern 1 lights at 0:07.
- **The host:**
  - At −60 she fades from her stage home and appears at `PodiumMark`, using the greet beat's local move.
  - On a client where she is greeting or strolling at that player's gate, she stays there and skips HostCall and HostWinners. The bell, the lanterns and the podium still play.
  - HostCall and HostWinners are priority lines: they wait out the 6-second line gap instead of being dropped.
- **Who sees and hears what:** players near the stage see and hear everything. Everyone else hears the bell and the fanfare softly; nothing appears on screen.

### A6. Results: the card, non-placers, non-entrants

- **Who gets a card:** entrants anywhere, including at the stage, in the ribbon banner's slot (top-left).
- **When:** at the ceremony's 2.4 s, or once the moment lock frees. It settles in, holds 4 s, then leaves toward the marker, which pops (and appears for the first time, A2).
- **The card's three forms:**
  - **Placed:** the place rosette, CardPlaced over CardPlacedDetail. Prize then Coins. Coins fly to the purse, the rosette flies into the bag, and the Ribbons tab gets its dot.
  - **Didn't place:** the entry ribbon, CardThanks over CardThanksDetail. Thanks then Coins. The ribbon flies into the bag.
  - **First weigh-off ever, not placed:** CardFirst over CardFirstDetail. Thanks then Coins. (First and placed shows the Placed card.)
- **Mini podium:** more than 60 studs from the podium, the card adds three crop portraits with medal, name and weight, frozen at the weigh-off. At the stage it doesn't, because the world shows it.
- **Waiting:**
  - The card waits for the moment lock.
  - With the stall or satchel open, it waits up to 20 s for the panel to close.
  - After that it is dropped: the coins have already counted, the bag still wiggles, and the tab dot still appears for a place.
- **The purse:** held from the result's arrival until the card's coins land, never longer than 3.5 s. If the card can't show by then, the coins count in at once with the Coins sound.
- **Non-placers:** thank-you coins, and one more "Entered" on the Ribbons tab.
- **Non-entrants:** nothing on screen.

### A7. The fair's growers (4A)

- **Who:** Fern (Sugar Pie, 120 lbs), Theo (Cinderella, 350 lbs) and Mabel (Jarrahdale, 900 lbs). They are three of the four fairgoers, with names on their tags like Hattie's. Each stands beside a hay trolley holding their show pumpkin.
- **How they enter:** every round, at the moment it opens, with the same weights forever. Plates show their weight on a straw-yellow face with a sun hat, so it is always clear who is a player.
- **On and off the podium:** while a grower's pumpkin stands on the podium, their trolley is empty. When it is beaten, it hops off the podium and reappears on the trolley.
- **Can they take places from players? Yes.**
  - Places are by weight alone. A player must beat a grower's weight, not tie it (the grower weighed first).
  - In a busy server, a player below a grower's weight is pushed down the podium and, below Fern's 120 lbs, off it.
  - A grower's place pays nothing to anyone. They never receive coins or rosettes, and the place is not handed down.
- **Targets this gives:** 3rd in the first session (beat 120), 2nd on day two (350), 1st within a week (900). A big grower takes 1st whenever they enter.

### A8. Quiet servers, joiners, brand-new players, restarts

- **Quiet server (most today):**
  - The growers fill the podium.
  - A lone player takes 3rd, 2nd or 1st by beating them.
  - A 49-lb first pumpkin enters outside the top three and earns thank-you coins.
- **Brand-new player:**
  - Nothing about the contest shows before the first weigh-in, and that weigh-in enters quietly.
  - The next weigh-off, 1–10 minutes later depending on the clock, brings the "Your first weigh-off!" card, and the marker appears.
  - Drop 1's A4 timeline is otherwise unchanged.
- **Returning player mid-round:**
  - They arrive at their patch as today.
  - The podium's lanterns are partly lit and the podium shows the top three so far; the marker shows the same lanterns.
  - Anything weighed from now on counts in full.
- **Joining during a ceremony:** the podium holds its final standings with every lantern lit and no hops. No card. The next round is theirs.
- **Leaving before the weigh-off:**
  - The player drops off the podium and the places re-sort.
  - They keep the sale and get nothing for the round.
  - Rejoining the same server before the weigh-off starts with no entry; the next harvest enters.
- **Server shutdown before the weigh-off:** the round is gone and nothing is lost (entries cost nothing).

### A9. The goal chip stays yours (Drop 1 A5 stands)

- **Not a goal:** the weigh-off is never a goal candidate and never writes a done line. The one-goal rule, the 60 s hold and the 0.23 switch margin are unchanged.
- **Where the contest lives instead:** the podium and its lanterns, the bell, your weigh-in, your ripe tag, and the marker (a status beside the chip).
- **Best-so-far ghost (#20):**
  - The Ribbon goal's bar still draws the growing pumpkin.
  - It gains a pale ghost fill up to its standing, max(Heaviest, growing) / rung, plus a small ink flag at that point.
  - A replant leaves the ghost and flag in place, so the drop reads as "a new pumpkin", not lost progress.
  - No new data is needed (Heaviest is published).

### A10. Kept rosettes: the gate rail (2A) and the Ribbons tab

- **Gate rail:**
  - **Where:** a rope rail under your OwnerSign, on both faces (the fair path side and the patch side).
  - **What it holds:** up to four pictures:
    - the highest ladder ribbon you hold (from your first weigh-in);
    - then the 1st, 2nd and 3rd rosettes, each with a "×N" count, omitted at 0.
  - **Who writes it:** the server writes the world text on change. Free patches show no rail.
  - **New rosette:** it pops on with a few sparkles (PlotSparkle, GateSparkle), only on the owner's client, when the rail is on screen within 60 studs. If you aren't looking, the pop waits until you are, within the session.
- **Ribbons tab:**
  - **Where:** a fifth satchel tab after Gift, with the 1st rosette as its icon.
  - **Its page has three parts:**
    - **Personal best:** the six ladder ribbons. Earned ones are bright; the next one is outlined in fair red with its weight; later ones are faded; Gold shows "×k" once repeated.
    - **Weigh-off rosettes:** 1st, 2nd and 3rd with "×N", and the entry ribbon with "Entered ×N".
    - **Your heaviest:** its weight and kind, with its portrait.
  - **Read only:** tapping does nothing new.
  - **Dot:** a red dot when a rosette arrived this session and the tab hasn't been opened since. It is per session and never saved.

### A11. Feedback for every new action

| Action | Sound | Motion | Number | VFX |
|---|---|---|---|---|
| A lantern lights | LanternLight (3D, within 30 studs) | settle | — | — |
| The call | WeighOffBell | bell swing ×3 (1.2 s); marker glow | — | — |
| The weigh-off starts | WeighOffFanfare | lantern pulse (0.6 s) | — | — |
| A place hops (ceremony) | PodiumHop (+ Claps at 1st) | pop (1st ×1.15) | — | Confetti 10/12/18; light under 1st |
| Your place tag (weigh-in) | PlaceTag | settle + float swing | medal | — |
| Your pumpkin takes a step | PodiumHop | arc + pop | — | — |
| Quick weigh-in places | (Drop 1 Harvest, Coins) | pop | stamp medal | — |
| Your placed result | Prize, then Coins | settle in, leave to the marker | purse counts | coin and rosette flights |
| Thanks for entering | Thanks, then Coins | settle in, leave to the marker | purse counts | coin and ribbon flights |
| A rosette joins your rail | GateSparkle | pop | ×N | PlotSparkle (12) |
| Marker tap | UiTap | pop | — | trail |
| Ripe tag medal appears or changes | — | pop | medal | — |
| Water button (#19) | (Drop 1) | — | "+N lbs" | — |

### A12. Small fixes, in players' words

| # | Where | Today | Drop 2 |
|---|---|---|---|
| 19 | Stall road | "Next cart" unexplained | StallNextCart reads "Fresh seeds coming"; the cart still rolls toward the stall; never a number |
| 19 | Stall stock | little squares unexplained | the six dots become small seed packets, plus StallLeft ("{n} left"), real stock |
| 19 | Water button | nothing says what watering does | GainLabel under the label: WaterGain from `WaterGainLbs` (B5); hidden while the can refills |
| 19 | Free-patch sign | read as an offer | OwnerSignEmpty / OwnerSignEmptySub: "Waiting for a grower" / "the next player to join gets it" |
| 19 | Index | looks and "+100 coins" unexplained | IndexLooksNote under the headings; each row's bonus reads IndexBonus "Fill row: +{coins} coins" |
| 19 | Empty plot button | "Find seeds" leads to a shop unsaid | ButtonFindSeeds reads "Seed stall" |
| 20 | Goal chip | the bar falls at a replant | best-so-far ghost and flag (A9) |
| 22 | Host at the weigh-in | the line reads faint (still fading in at 2.2 s) | the line starts at 1.4 s; `TextChatService.BubbleChatConfiguration` TextSize 18 and BackgroundTransparency 0 (Game Master); her head against the sky in the weigh-in shot (world-builder, C1) |
| 22 | Plaza NPC bubbles | a bubble hid behind the purse | an NPC starts a line only when its head is off screen or below the HUD row's bottom edge; it re-checks each second for up to 4 s, then speaks anyway |
| 7, 8 | Ribbon and card banners on 16:9 phones | a 5-digit ribbon line drops "coins" | RibbonBanner and CardBanner Size X 0.35545 → 0.45, `WeighIn` banner slide-in −0.4 → −0.5; the ContestCard takes the same slot and width |
| 14 | NPC idle loops | all six move in step | FairLife applies each Idle's random phase once its Length is above 0 |
| 15 | Bubble beside a giant | rises into the HUD row | ActionBubble clamps its top below the HUD row's bottom edge (purse, chip, marker) |

### A13. First session, progression arc, core loop, signature moments

**First-session timeline (Drop 1 A4, changes only):**
- **45–60 s, the first weigh-in:** unchanged on screen; it enters the round quietly.
- **The first round boundary after it, 1–10 minutes later:** the "Your first weigh-off!" card, thank-you coins, and the marker appears.
- **The second weigh-in on:** the place tag at 2.0 s.
- **After the first weigh-off:** ripe tags show place medals when a pumpkin would place.

**Progression arc:**

| Stage | What carries the player |
|---|---|
| Minutes 0–10 | Drop 1's onboarding; the first weigh-off with thank-you coins; "In the weigh-off" |
| Session 1 | beat Fern (120) for 3rd and the first rosette on the gate |
| Days 1–3 | beat Theo (350) for 2nd; rosette counts climb; ripe tags start showing 2 and 3 |
| Week 1 and later | beat Mabel (900) for 1st; in busy servers, players against players; Gold ribbons and 1st ×N on the gate |

The arc escalates (named rivals, then other players) and does not repeat.

**Core loop:** the Drop 1 loop (A8), with the weigh step growing a second answer.
- **Weigh:** `Garden_Harvest` is unchanged and the entry is the committed weight. Feel: a place now, a rosette at the weigh-off.
- **Or keep growing:** a bigger entry, and so a better place and bigger coins, later.
- **Each round:** lanterns, the bell, then the ceremony and the rosette on your gate.
- The server checks every step exactly as before; the contest adds no client input.

**Signature moments:**
1. **The weigh-off (every 10 minutes, at the podium).**
   - Trigger: the round boundary with at least one player entry (ContestCeremony).
   - What happens: A5, about 7 s.
   - Aftermath: rosettes on gates, counts in the Ribbons tab, and lantern 1 of the next round.
   - Builders: world-builder (podium, trolleys), experience-designer (plates, title, card, rail GUIs), luau-scripter (ContestService, Podium, ContestCard, FairLife), Game Master (bell, fanfare, rosette art).
2. **Taking a place at your weigh-in.**
   - Trigger: a ContestEntry fact with rank ≤ 3 in a full weigh-in.
   - What happens: the place tag at 2.0, the hop at 2.4–3.0, the return at 3.4.
   - Aftermath: your pumpkin stands on the podium for everyone, and your ripe tags re-rank.
   - Builders: luau-scripter (WeighIn, Podium), experience-designer (PlaceTag).
3. **Your first weigh-off.**
   - Trigger: ContestFirstEntry and ContestResult.
   - What happens: the card says CardFirst, coins fly to the purse, the ribbon flies into the bag, and the card leaves into the marker, which appears for the first time.
   - Aftermath: the marker stays; the contest is now part of your screen.
   - Builders: luau-scripter (ContestCard, Hud), experience-designer (ContestCard, RoundMarker).

---

## B. SYSTEMS

### B1. Authority map (additions to Drop 1 B1)

| Server decides | Client presents (never decides) |
|---|---|
| round bounds; entries (from committed harvests only); standings and ranks; the podium's published standings; the ceremony at the boundary; grants (coins, rosette counts, entered, lastRound); the display's weigh-off line; the gate rail text; the water gain; the static podium title | lanterns, the bell swing, the podium's display pumpkins and plates (from replicated standings), hops, confetti, the light pulse, the host's walk and lines, the place tag, the stamp and tag medals, the result card, the marker, the Ribbons tab, the rail pop |

- **No new remote.** Every new server→client message is an appended `Content.Messages` row (25–28) on `Ui_Notify`, or an attribute.
- No server script writes the CFrame of a podium display pumpkin, the bell, a lantern, an NPC, the cart, the pony or bunting (a reviewer check).

### B2. The StageService split (first, before any contest code)

**Moves from GardenService to `ServerScriptService.Services.StageService`, with behaviour byte-for-byte unchanged:**
- **The scale show:** `startScaleShow`, `fly`, `endShow`, `landingCFrame`, `addMutationEffects`, `enableEmitters`, `addFallbackParticles`, `fxTemplate`; state `_show`, `_showToken`, `_scaleShowFolder`, `_platform`.
- **The display:** `writeDisplay`, `writeIdleDisplay`, `scheduleIdleDisplay`, `kindName`; state `_display`, `_displayName`, `_displayKind`, `_displayWeight`, `_displayToken`.
- **The Records Board:** `refreshBoard`, `considerBoard`; state `_board`, `_boardTitle`, `_boardRows`, `_serverRecordLbs`.
- **Shouts:** `pickShout`, `queueShout`, `runShouts`; state `_shoutQueue`, `_shoutRunning`, `_lastShoutAt`; the Shout* and FairRecord MESSAGE ids it needs.
- **Static hub signs:** `writeStaticSigns` (stall label, board title), `_stallLabel`, and `resolveHub`.

**The StageService API:**

| Function | Does |
|---|---|
| `init()` | resolve the hub (platform, display, board, stall sign, podium title), write the static signs (+ PodiumTitle on `Hub.Podium.TitleBoard.TitleGui.TitleLabel`), `refreshBoard`, `writeIdleDisplay` |
| `startShow(player, model, tag, crop, mutation, lbs, scale)` | v1/Drop 1 `startScaleShow` |
| `pickShout(crop, mutation, guaranteed, lbs): string?` | pure against the current server record (v1 rule) |
| `recordWeigh(player, crop, mutation, lbs, shoutId)` | `considerBoard`, raise the server record, queue the shout (v1 order) |
| `showWeighOff(seconds)` | **new:** display NameLabel = Text.DisplayWeighOff, Kind and Weight empty; then idle after `seconds` through the existing token rule (a weigh during it replaces it, as any weigh does) |
| `clear(player)` | destroy that player's show (moved from GardenService.clear) |

- **Dependencies:** StageService requires only Balance, Content, PumpkinLook and `Remotes.Ui_Notify`. GardenService requires StageService statically; there is no cycle.
- **Acceptance for the split step:**
  - GardenService has at most 150 top-level locals (about 130 expected; the reviewer counts).
  - The mirror-gate passes.
  - A focused review compares outputs.
  - D7 (ribbons), one full weigh-in, a FairRecord shout and the idle display behave exactly as v99.

### B3. ContestService (`ServerScriptService.Services.ContestService`) and ContestRound (`ReplicatedStorage.Shared.ContestRound`)

#### B3.1 Round maths (deterministic, the same on every server)

`ContestRound` (pure, shared by server and client, requires Balance only):

| Function | Returns |
|---|---|
| `bounds(t, length, offset)` | `startsAt = ((t − offset) // length) * length + offset`, `endsAt = startsAt + length` |
| `lanternsLit(now, startsAt, endsAt, ceremonyUntil)` | 5 while `now < ceremonyUntil`; else the count of k = 1..5 with `now − startsAt ≥ max(LanternAtShare[k] × (endsAt − startsAt), k == 1 and LanternOneDelaySeconds or 0)` |
| `prizeFor(place, lbs)` | place 1..3: `max(PlaceMinCoins[place], lbs // PrizeDivisors[place])`; place 0: `max(ThanksMinCoins, lbs // ThanksDivisor)`; always whole |
| `rankFor(lbs, podium, selfUserId)` | 1 + the number of podium entries that aren't the viewer's own with `lbs ≥` the candidate (client estimate for A4) |

- **Server:** `os.time()` with `length = Contest.RoundSeconds` (600) and `offset = Contest.OffsetSeconds` (150).
  - In Studio only, the ServerStorage attribute `DevContestRoundSeconds` (whole, 30–3600) replaces the length for drills. A live server never reads it (`RunService:IsStudio()` guard, PlayerData's rule).
- **Clients** never recompute the bounds. They read `ContestStartsAt` and `ContestEndsAt` (B4) against `workspace:GetServerTimeNow()`, as the cart reads `NextRestockAt`.
- **checkConfig (boot asserts):**
  - `RoundSeconds % Shop.WindowSeconds == 0` and `OffsetSeconds % Shop.WindowSeconds == Shop.WindowSeconds / 2`, so the weigh-off lands halfway between carts (skipped under the Studio dev length);
  - LanternAtShare ascending in [0, 1);
  - three PrizeDivisors and PlaceMinCoins rows, whole and positive, mins descending, ThanksMinCoins below the 3rd minimum;
  - `#Content.FairGrowers ≥ 3`, each with a real crop id and distinct whole lbs > 0;
  - ContestRibbons holds places 1–3 and the entry row;
  - `CeremonySeconds + RehopAtSeconds + 2 × RehopGapSeconds < LanternOneDelaySeconds + 1`.

#### B3.2 Entries

- **The only source:** `GardenService.onHarvest`, after its update commits, calls the harvest hook that ContestService registers at init (`GardenService.setHarvestHook`, the `setNeverStuckCheck` pattern, no require cycle):
  - call: `ContestService.enter(player, lbs, cropIndex, mutationIndex) → rank?`
  - `lbs` is the server's `weightOf(settled)` from server-time growth.
- **`enter` steps:**
  1. `advance(os.time())`, which closes a finished round first, so an entry never lands in a closed round.
  2. If the player has an entry this round and `lbs ≤` its lbs, return nil: a lighter or equal later weigh changes nothing.
  3. Otherwise create or raise the entry (lbs, crop, mutation, a new `seq`), publish the standings (B4) and return the entry's rank.
- **What GardenService sends:** a rank means the `ContestEntry(a = rank, b = lbs)` fact goes into the harvest group before Harvest (B4). Nil means no fact.
- **Nothing is lost by entering:** the sale, the ribbons and the Index are unchanged and come first.

#### B3.3 Standings

- **Entries:**
  - growers: seeded at each round's open from `Content.FairGrowers` in order, `seq` 1..3, `userId` 0;
  - players: `seq` from a server counter bumped by every entry or raise, holding the Player.
- **Sort:** lbs descending, then `seq` ascending. The earlier weigh keeps the higher place, so a player must beat a grower's weight, not tie it.
- **Ranks:** rank is the position in the sort; places are ranks 1–3. Every present player's `ContestPlace` is their rank (0 = no entry).
- **Leaving:** `ContestService.clear(player)` (Main, before GardenService frees the patch) removes the entry, and everyone re-ranks.
- **One entry per player, per round, per server.**

#### B3.4 The ceremony at the boundary

`advance(now)` runs from a Heartbeat accumulator every `Contest.CheckSeconds` (1) and from `enter`. While `now ≥ _endsAt`, it calls `closeRound`, then `openRound(now)`. After a long stall it closes once and opens the round that holds `now`; skipped rounds had no entries.

```lua
-- ContestService.closeRound (sketch: the names are the contract, the shape is the scripter's)
local final = standings()                         -- lbs desc, seq asc
local entrants = players in `final` still in Players, each with its rank
local endsAt = _endsAt
openRound(now)                                    -- next round open at once, growers seeded, session attrs reset
if #entrants == 0 then publishPodium(top3(standings()), _endsAt) return end   -- a quiet reset
_ceremonyUntil = now + Contest.CeremonySeconds
publishPodium(top3(final), endsAt)                -- frozen: PodiumRoundEndsAt = endsAt
Ui_Notify:FireAllClients(ContestCeremony, endsAt, #entrants)
StageService.showWeighOff(Contest.CeremonySeconds)
for _, e in entrants do grant(e.player, endsAt, e.rank, e.entry) end
task.delay(Contest.CeremonySeconds, endCeremony, _ceremonyUntil)   -- then publishPodium(top3 of the open round)
```

- **Frozen podium:** during `_ceremonyUntil`, the open round's entries accumulate in memory, but the Podium attributes keep the final standings. At the end they switch to the open round's top three.
- **No yields:** `closeRound`, `grant`, `enter` and `advance` never yield. PlayerData.update and GardenService.publish don't yield, and analytics runs in `task.spawn`.

#### B3.5 Rewards (real numbers) and the grant

| Who | Coins (players see coins only) | Saved |
|---|---|---|
| 1st | `max(40, lbs // 2)` | `contest.firsts` +1, `entered` +1, `lastRound` = the weigh-off's end time |
| 2nd | `max(25, lbs // 3)` | `seconds` +1, `entered` +1, `lastRound` |
| 3rd | `max(15, lbs // 5)` | `thirds` +1, `entered` +1, `lastRound` |
| Every other player who entered | `max(10, lbs // 10)` | `entered` +1, `lastRound` |
| Fair growers | nothing | nothing |

| Example entry | Sale (v1 economy) | Contest coins | Share of the sale |
|---|---|---|---|
| 49 lb first Patch Pumpkin, outside the top three | 49 | 10 | 20% (half a Patch seed) |
| 126 lb Patch Pumpkin, 3rd (beats Fern) | 126 | 25 | 20% |
| 412 lb Lumina, 2nd (beats Theo) | 4,120 | 137 | 3.3% |
| 949 lb Jarrahdale, 1st (beats Mabel) | 18,980 | 474 | 2.5% |
| 2,310 lb Atlantic Giant, 1st | 138,600 | 1,155 | 0.8% |

Why these are defensible:
- **"A place pays a share of its weight":** the same family as the ladder's "a ribbon pays its weight". It is meaningful for newcomers (it shortens the walk to plot 2 at 300 coins) and a small thank-you for big growers, whose reward is the rosette.
- **It can't be farmed:**
  - One entry counts per player per round, at most 6 rounds an hour.
  - The prize never exceeds half the entry's sale for the cheapest crop (Patch, 1 coin per lb), and 1/12 for every other crop (6+ coins per lb).
  - Farming thank-you coins with ripe Patch pumpkins earns 10 coins a round, 60 an hour.
- **It rewards growing on:** a heavier entry pays more and places higher, which is the second answer to "harvest now or keep growing?".
- **Prizes are ordered:** for equal-or-descending weights, 1st ≥ 2nd ≥ 3rd ≥ thanks, because the divisors and minimums are ordered.
- **Every amount is whole**, so the draft is reconcile-clean.
- **Rounding:** floor (integer division). There is no cap; none is needed at ≤ 50% of the cheapest sale.

```lua
-- ContestService.grant (sketch). One update: counts, coins and lastRound land together.
local place = if rank <= 3 then rank else 0
local coins = ContestRound.prizeFor(place, entry.lbs)
local applied, firstEver, ending = false, false, 0
local ok = PlayerData.update(player, function(draft: Profile)
	applied, firstEver, ending = false, false, 0          -- reset at the top (transform contract)
	local contest = draft.contest
	if contest.lastRound >= endsAt then return end     -- this weigh-off was granted already: idempotent
	firstEver = contest.entered == 0
	contest.lastRound = endsAt
	contest.entered += 1
	if place == 1 then contest.firsts += 1 elseif place == 2 then contest.seconds += 1
	elseif place == 3 then contest.thirds += 1 end
	draft.coins += coins
	ending = draft.coins
	applied = true
end)
if not (ok and applied) then return end                -- Unsaved session or already granted: nothing sent
GardenService.publish(player)                          -- Coins, Contest* attributes, the gate rail
if firstEver then GardenService.notify(player, "ContestFirstEntry") end
GardenService.notify(player, "ContestResult", place, coins, entry.lbs, entry.cropIndex)
-- analytics (B6): economy Source + custom events
```

- **Why `lastRound` holds the weigh-off's end time, not a round index:**
  - If live-ops ever changes `RoundSeconds`, round indexes would jump backward and block every grant until they caught up. End times only rise.
  - The Studio dev length can't poison a profile.
- **Grant failure:** a session that can't write (Unsaved) gets nothing for that round. Its place is not handed down; this is rare, and the NotSaved notice already showed.

#### B3.6 Leaving, rejoining, restarts, clocks

- **Leaving before the weigh-off:** the entry is removed and places re-sort. Nothing granted.
- **Leaving after the grant:** already saved in the profile; the release writes it.
- **Rejoining the same server mid-round:** no entry until the next harvest.
- **A different server mid-round:** that server holds no entry for the player until they harvest there.
- **The same round on two servers:** at most one grant per profile. `contest.lastRound` blocks a second, and the session lock serializes the profile between servers.
- **Server shutdown:** no grant at close. In-flight updates during `BindToClose` follow PlayerData's release rules.
- **Clocks:**
  - Server rounds use `os.time()`.
  - Servers whose clocks differ by a second or two may close the same round a second apart; `lastRound` still makes the grant once.
  - If a clock steps backward, `_endsAt` never moves backward, and entries count in the open round.

#### B3.7 Exploit review

1. Entries come only from a committed `Garden_Harvest`, whose validation is unchanged: rate, type, range, PatchIndex, canWrite, state, reach, ripe. No remote carries a weight, a place, a round or a name.
2. No new remote. `Ui_Notify` is server→client; nothing listens to it on the server.
3. Grants are server-side, inside one PlayerData.update, once per weigh-off per profile, in whole numbers.
4. Rejoin, server hops and duplicate harvests cannot double a grant (entries drop on leave; `lastRound`).
5. Fair growers are config rows and are never granted.
6. Dev paths (`DevContestRoundSeconds`, DevHooks `Contest`) exist only under `RunService:IsStudio()`. Preflight checks that no Dev* attribute remains.
7. Nothing in Drop 1 or Drop 2 suggests the live game is exploitable now.

### B4. How contest state reaches clients

**Attributes (one writer each):**

| Instance | Attribute | Type | Writer | Meaning |
|---|---|---|---|---|
| ReplicatedStorage | ContestStartsAt / ContestEndsAt | number | ContestService | the open round (server time, whole seconds) |
| ReplicatedStorage | ContestEntrants | number | ContestService | player entries in the open round |
| ReplicatedStorage | ContestCeremonyUntil | number | ContestService | end of the running ceremony (0 = none) |
| ReplicatedStorage | PodiumRoundEndsAt | number | ContestService | the round the podium shows (= ContestEndsAt, or the closed round's end during a ceremony) |
| ReplicatedStorage | Podium{1,2,3}Lbs, …CropIndex, …MutationIndex, …UserId, …Grower | number | ContestService | the shown top three; UserId 0 for a grower; Grower 0 for a player; Lbs 0 = an empty place |
| Player | ContestEntryLbs, ContestPlace | number | ContestService | session: this round's entry (0 = none) and its rank |
| Player | ContestFirsts, ContestSeconds, ContestThirds, ContestEntered | number | GardenService.publish | from the profile |
| Player | HeaviestCrop, HeaviestMutation | string | GardenService.publish | from `records` (Ribbons tab) |
| Slot model | WaterGainLbs | number | GardenService.refreshSlots | B5 |
| FairNpc model (3) | GrowerIndex | number | world-builder | 1..3 into `Content.FairGrowers` |
| GrowerPumpkin model (3) | GrowerIndex | number | world-builder | the grower's trolley |

**`Ui_Notify` rows appended (25–28; layouts are numbers only; no string; shipped rows are never reordered):**

| # | id | Layout | Sent | Client presenter |
|---|---|---|---|---|
| 25 | ContestEntry | a = rank, b = entry lbs | to the harvester, in the harvest group, when the harvest set or raised the entry | WeighQueue fact → place tag, hop, stamp medal |
| 26 | ContestCeremony | a = the closed round's end time, b = player entrants | FireAllClients at the boundary, only with ≥ 1 entrant | Podium (ceremony timeline); ContestCard (start time) |
| 27 | ContestFirstEntry | — | to the entrant, just before 28, on the profile's first weigh-off | ContestCard (first form) |
| 28 | ContestResult | a = place (1–3; 0 = thanks), b = coins, c = entry lbs, d = entry crop index | to each entrant after the grant commits | ContestCard; Satchel tab dot when a ≥ 1 |

- **Harvest group order (one server call, no yield):** WeighSlot, RibbonEarned ×n, PersonalBest, FairRecord, IndexNew, FirstWeighIn, RowComplete, **ContestEntry**, Harvest.
- **Result group order at the boundary:** ContestCeremony (all), then per entrant [ContestFirstEntry], ContestResult.
- **Timing:** clients run the ceremony timeline from the ContestCeremony notify's arrival. A ContestResult with no ceremony noted in the last 3 s starts its own 2.4 s.

**Client test hooks** (local attributes, never read by gameplay; principle 9):

| Instance | Attributes |
|---|---|
| `HudGui.RoundMarker` | LanternsLit (0–5), MarkerPlace (0 bell, 1–3 medal, 4 entry ribbon) |
| `MomentGui.ContestCard` | CardKind ("Placed", "Thanks", "First" or ""), CardCount |
| `MomentGui.WeighIn` | LastPlaceTag (0 none, 1–3, 4 "in the weigh-off"), LastHop (0 or 1–3) |
| `Workspace.Map.Hub.Podium` | ShownRound (the PodiumRoundEndsAt drawn), CeremonyPhase ("", "Call", "Ceremony", "Clear") |
| `Workspace.ClientFx.Podium.PodiumPumpkin1..3` | Lbs, UserId, Grower |

### B5. The water gain (designer #6)

- **What:** in `refreshSlots`, for each planted unlocked slot, GardenService writes `WaterGainLbs = weightOf(settled + watering seconds) − weightOf(settled)`.
  - Watering seconds are `Garden.PassWaterSeconds` with BrassCan, else `Garden.WaterSeconds`.
  - Empty slots get 0.
- **When:** written on change only (setAttr) on the 5 s tick and at every publish, so a BrassCan bought mid-session updates it.
- **Storage:** replicated and never saved.
- **Example:** a fresh Patch sprout shows +40 lbs (+56 with the Brass Can).

### B6. Analytics (server only, through `Services.Analytics`)

| Event | Kind | Detail | Where |
|---|---|---|---|
| Contest coins | Economy Source, Coins, Gameplay | itemSku `WeighOff_1st`, `WeighOff_2nd`, `WeighOff_3rd`, `WeighOff_Thanks`; endingBalance from the mutator | ContestService.grant |
| WeighOffEntered | custom, counter | one per granted weigh-off | grant |
| WeighOffPlace | custom, value 1–3 | placers only | grant |
| FirstWeighOff | custom, counter | once per profile (entered 0 → 1) | grant |

- **New function:** `Analytics.custom(player, eventName, value?)` calls `AnalyticsService:LogCustomEvent` in `task.spawn` + `pcall`. In Studio it writes a ring-buffer line `custom <name> <value> <player>`.
- **Names:** fixed in `Analytics.Custom` (3 of the 100 custom names).
- **SKUs:** 45 of 100.
- **Funnel:** the onboarding funnel keeps steps 1–6 forever. B4 above explains why there is no step 7.

### B7. Data: schema v2 (additive)

```lua
-- PlayerSchema (v2). Requires nothing.
local SCHEMA_VERSION = 2
export type Contest = {
	firsts: number, seconds: number, thirds: number, -- weigh-off places kept
	entered: number,                                 -- granted weigh-offs entered (placers too)
	lastRound: number,                               -- os.time end of the last weigh-off granted; 0 = never
}
-- Profile gains:  contest: Contest
-- DEFAULTS gains: contest = { firsts = 0, seconds = 0, thirds = 0, entered = 0, lastRound = 0 }
local MIGRATIONS: { [number]: (any) -> any } = {
	[1] = function(old: any): any                    -- v1 -> v2: adds the contest block, changes nothing else
		if type(old.contest) ~= "table" then
			old.contest = { firsts = 0, seconds = 0, thirds = 0, entered = 0, lastRound = 0 } -- fresh, never the frozen DEFAULTS
		end
		old.SCHEMA_VERSION = 2
		return old
	end,
}
```

- **The migration path in PlayerData:**
  - It already deep-copies the stored value, runs `MIGRATIONS[at]` while `at < SCHEMA_VERSION`, reconciles, and writes the result with this session's lock in the same UpdateAsync.
  - A migration that returns a non-table is Failed and never written.
  - `reconcile` treats `contest` as a nested table of whole numbers (floored, ≥ 0), so no new reconcile rule is needed.
  - The store name stays `GiantPumpkinPlayer_v1`.
- **PlayerData changes, Studio dev paths only:**
  - `SEED_NESTED_FIELDS` gains `"contest"`, so drills can seed `contest.lastRound`;
  - `devSession` adds the `contest` table;
  - the header's writer list adds ContestService.
- **Every field read and written:**

  | Field | Read by | Written by |
  |---|---|---|
  | contest.firsts / seconds / thirds | GardenService.publish (ContestFirsts/Seconds/Thirds; the gate rail) | ContestService.grant (+1 for the place) |
  | contest.entered | publish (ContestEntered); grant (first weigh-off when 0) | grant (+1) |
  | contest.lastRound | grant (skip when ≥ this weigh-off's end) | grant (= that end time) |
  | coins | grant (ending balance) | grant (+prize) |
  | records.heaviestLbs / heaviestCrop / heaviestMutation / harvests | publish (Heaviest; new HeaviestCrop, HeaviestMutation; the rail's ladder ribbon, shown from harvests ≥ 1) | onHarvest (unchanged) |

  Never saved: entries, standings, ContestEntryLbs, ContestPlace, WaterGainLbs, the tab dot.

- **Schema-guard:**
  - The schema file's hash changes and `SCHEMA_VERSION` moves 1 → 2, so S2 passes.
  - `[1] = function` inside the `MIGRATIONS = {` literal satisfies `hasMigrationFrom(1)`, so S3 passes.
  - The snapshot stays v1 (`89926e7981727ccb`) until the release. After it, run `node T-Interactive/pipeline/foreman.mjs schema-snapshot T-Interactive/games/giant-pumpkin --stage-version <n> --staged-commit <sha>`.
- **The migration drill:** D10 (E), on `GiantPumpkinPlayer_v1_Studio_d10`, with a real v1 profile written by the v1 code path. Studio never opens the live store (PlayerData refuses it).
- **The rollback consequence (stated plainly for Aiden's release review):**
  - Every profile that loads on a Drop 2 server is written back as version 2 at that load.
  - The Drop 1 build (v99) reads a version-2 profile as "from a newer build" (`OUTCOME_NEWER`). The player sees their patch, but DataState is Unsaved, the NotSaved notice shows, nothing they do saves, and developer-product receipts wait unprocessed (not lost, never doubled) until a build that can write the profile is live.
  - So after the Drop 2 release, restoring v99 from Version History is **not** an undo for anyone who played Drop 2. The undo is the Audience switch (Private) plus a roll-forward fix.
  - Right after Alt+P, restarting servers for updates (Creator Hub) keeps any still-running Drop 1 server from meeting a migrated profile.
- **Unsure about the schema: no.** The change is additive with one migration, a drill and both gates.

### B8. Purchases: unchanged

ProcessReceipt, the receipt ledger, pass effects, `PromptGamePassPurchaseFinished` confirmation, the Price attributes, and the product and pass ids and prices are all unchanged. MonetizationService and Products are not edited. Clients only prompt. D4 and D5 re-run because every profile is now v2. The contest's coins are game economy, not pricing; no product, price or pass changes.

### B9. Service architecture and the module splits

40 scripts, up from 32: Script 1, LocalScript 1, ModuleScript 38.

```
ServerScriptService
  Main (Script)                                         MODIFIED
  Services (Folder)
    PlayerSchema                                        MODIFIED (v2)
    PlayerData                                          MODIFIED (dev seed/session only)
    GardenService                                       MODIFIED (stage split out; hook; publish; rail; water gain)
    StageService                                        NEW (split from GardenService)
    ContestService                                      NEW
    Analytics                                           MODIFIED (custom events)
    ShopService, MonetizationService, RateLimiter, ShopSecrets   UNCHANGED
ReplicatedStorage
  Shared (Folder)
    Config: Balance MODIFIED, Content MODIFIED, Portraits MODIFIED (Game Master), Products UNCHANGED
    DayMath, PumpkinLook, RibbonLadder UNCHANGED; ContestRound NEW (pure)
  Remotes (Folder): the same 8 RemoteEvents
  Assets: Fx (14, unchanged), Ui (+PlaceTag; WeighStamp gains Medal), Props, PumpkinPreview (unchanged)
ServerStorage: Templates.Pumpkin (WeightTag gains Paper.Details.PlaceMedal), FreePatchDecor
StarterGui: HudGui, ActionGui, MomentGui, SatchelGui, StallGui (additions in C4; no scripts)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)                              MODIFIED
  Client (Folder)
    ClientState, Hud, GoalPicker, PatchView, ActionBubble, WeighIn, Stall, Satchel, FairLife, Notify   MODIFIED
    Sfx, Fx, Trail, SeedCart, ButtonFeel                UNCHANGED
    WeighQueue, PlotSigns, Podium, ContestCard, RibbonsPage   NEW
Workspace: Map (+Hub.Podium, +Hub.GrowerTrolleys, +PatchN.Gate.RibbonRail x6), Runtime, ClientFx (+Podium)
```

**StageService (ModuleScript): `ServerScriptService.Services.StageService`**
- Purpose: the stage's world output (B2).
- Key functions: `init`, `startShow`, `pickShout`, `recordWeigh`, `showWeighOff`, `clear`.
- Depends on: Balance, Content, PumpkinLook, `Remotes.Ui_Notify`.
- Interacts with: GardenService (onHarvest, clear), ContestService (`showWeighOff`). Expected at about 600 lines or fewer.

**ContestService (ModuleScript): `ServerScriptService.Services.ContestService`**
- Purpose: rounds, entries, standings, the ceremony, grants, contest attributes and contest analytics (B3, B4, B6).
- Key functions:
  - `init()`: checkConfig, `GardenService.setHarvestHook(ContestService.enter)`, `openRound(os.time())`, Heartbeat check;
  - `enter(player, lbs, cropIndex, mutationIndex): number?`;
  - `onJoin(player)`: ContestEntryLbs 0, ContestPlace 0;
  - `clear(player)`;
  - `dev("State")`: Studio only, a JSON of bounds, entries, ceremony and frozen podium for DevHooks `Contest`.
- Depends on: PlayerData, GardenService (publish, notify, setHarvestHook), StageService, Analytics, ContestRound, Balance, Content. It has no remote handler, so it needs no RateLimiter.
- Interacts with: Main (init, onJoin, clear, DevHooks).

**ContestRound (ModuleScript, pure): `ReplicatedStorage.Shared.ContestRound`**
- B3.1. Read by ContestService, Podium, Hud, PatchView and ContestCard.

**WeighQueue (ModuleScript): `Client.WeighQueue`** (split from WeighIn)
- Purpose: the harvest fact buffer (rows 18–23, RowComplete, ContestEntry); the group close on Harvest; the full-or-quick decision; the queue (`QueueMax`) and `afterFull`; the quick moment (stamp with the new Medal, quick copies, coin flight); quick copies' per-frame flight.
- Key functions: `fact`, `harvest`, `afterFull` (registered with `WeighIn.setAfterFull`), `onRender`, `init(gui)`.
- Depends on: ClientState, WeighIn (`startFull`, `running`, type `Weigh`), PatchView (`claimProxy`), Hud, Fx, Sfx, RibbonLadder.

**PlotSigns (ModuleScript): `Client.PlotSigns`** (split from PatchView)
- Purpose:
  - empty-plot invitations (PlotInvite and ring);
  - the next plot's sign glow and sparkles;
  - the unlock beat (sign lift, rake-in, sparkle);
  - `placeRing`, exported for PatchView's ripe ring;
  - the gate-rail pop (A10).
- Key functions: `init(folder)`, `render`, `slotUnlocked(slot)`, `placeRing(soil, diameter, rake)`, `onSecond` (pending rail pops).
- Depends on: ClientState, Fx, Sfx.

**Podium (ModuleScript): `Client.Podium`**
- Purpose: the world podium, for every client.
  - **Display pumpkins:** three pooled clones of `Assets.PumpkinPreview` in `ClientFx.Podium`, inert, dressed by PumpkinLook. Their diameter is `min(PodiumMaxDiameterStuds, max(PodiumMinDiameterStuds, PumpkinLook.diameterOf(lbs) × PodiumDisplayShare))`, seated on each step's top.
  - **Plates:** client-written text (medal, name, PlateLbs; grower face with sun hat; PlateEmpty).
  - **Lanterns:** Material/Colour on state change, with LanternLight within `Sfx.LanternHearStuds`.
  - **The call:** detected as a 4 → 5 transition of `lanternsLit`; the bell swings (×3, ±16°, 1.2 s) and FairLife moves the host and says HostCall.
  - **The ceremony timeline (A5):** names snapshotted at the notify, confetti, a client-local `PulseLight` part in `ClientFx.Podium`, the clear and the re-hop.
  - **Standings diff on attribute change** (ignored while frozen):
    - same entry, same place: refresh the plate;
    - other place: slide (settle);
    - new entry: hop on, from the scale at the show's `LandAt + PodiumHopAfterLandSeconds` and hide that show locally from then; a grower from its trolley (the trolley pumpkin hides locally); otherwise a pop on the step;
    - gone: hop off; a grower's pumpkin reappears on its trolley.
- Key functions: `init(folder)`, `onSecond`, `onRender`, `ceremony(endsAt, entrants)`, `hopFrom(userId, cframe)` (WeighIn hands over at 2.4 s), `inCeremony()`, `ownsShow(show)` (WeighIn's cleanup keeps such shows hidden), `snapshot()` (frozen names and entries for the card), `viewMark()`.
- Depends on: ClientState, ContestRound, PumpkinLook, FairLife, Fx, Sfx.

**ContestCard (ModuleScript): `Client.ContestCard`**
- Purpose:
  - the result card (A6): forms, timing, waits and drop, purse hold, coin and rosette flights, mini podium, leave toward the marker, hooks;
  - the weigh-in place tag: clones `Assets.Ui.PlaceTag` adorned under the ScaleDisplay, destroyed with the moment.
- Key functions: `init(momentGui)`, `noteCeremony(endsAt)`, `firstEntry()`, `result(place, coins, lbs, cropIndex)`, `placeTag(rank): BillboardGui?`, `onSecond`.
- Depends on: ClientState, Hud (purse holders, marker, bag), Podium (snapshot, viewMark), Satchel (`noteRosette`), Fx, Sfx.

**RibbonsPage (ModuleScript): `Client.RibbonsPage`**
- Purpose: render the Ribbons tab (A10) from Heaviest, PumpkinsSold, HeaviestCrop/Mutation and Contest* attributes, with RibbonLadder.
- Key functions: `init(page)`, `render()`.
- Depends on: ClientState, RibbonLadder.

### B10. Script Modifications

**GardenService**
- **CURRENTLY:** v99, 2,307 lines and about 167 top-level locals (Luau allows 200).
- **CHANGE:**
  1. The B2 split: onHarvest calls `StageService.startShow`, `pickShout` and `recordWeigh` in the existing order; `clear` calls `StageService.clear`; init no longer resolves the hub.
  2. `setHarvestHook(fn)` (default: returns nil). onHarvest calls the hook after its update commits and before the group, then sends ContestEntry before Harvest (B4).
  3. publishPlayer writes ContestFirsts/Seconds/Thirds/Entered, HeaviestCrop and HeaviestMutation.
  4. refreshSlots writes WaterGainLbs (B5).
  5. `writeRail(patch, profile)`, called from publish for the owner's patch and from releasePatch (disable):
     - RailFront and RailBack enabled when the patch has an owner and (harvests ≥ 1 or any count > 0);
     - Ribbon item = the Portraits image of `RibbonLadder.tierFor(heaviestLbs)`;
     - First, Second and Third visible at counts > 0, with `string.format(Text.RailCount, formatWhole(n))`;
     - written on change only.
  6. The free-patch sign texts are data (Text rows).
- **READS:** StageService, Content (ContestRibbons, Text.RailCount), Portraits (Contest_*), RibbonLadder, Balance.Garden.
- **EDGE CASES:**
  - a waiting player (no patch) gets no rail;
  - a freed patch's rail is disabled before the decor returns;
  - an Unsaved session's rail comes from its loaded profile;
  - the hook returning nil sends no fact;
  - Showcase is unchanged and never enters.
- **INTERACTION:** ContestService registers the hook and calls publish and notify after grants. Every handler still starts with `RateLimiter.allow`. At most 150 top-level locals.

**StageService, ContestService, ContestRound:** NEW (B2, B3, B9).

**PlayerSchema**
- **CURRENTLY:** v1, 113 lines, djb2 387829165, `MIGRATIONS = {}`.
- **CHANGE:** B7: version 2, type Contest, Profile.contest, DEFAULTS.contest, `MIGRATIONS[1]`.
- **READS:** nothing.
- **EDGE CASES:**
  - a v1 profile never carries `contest`; a stray non-table `contest` is replaced with defaults;
  - the migration never aliases the frozen DEFAULTS;
  - the result is reconciled before it is written.
- **INTERACTION:** the PlayerData acquire loop; schema-guard S2/S3.

**PlayerData**
- **CHANGE:** `SEED_NESTED_FIELDS` + `"contest"`; `devSession` + `contest`; header comment.
- No change to load, save, locks, reconcile, migrations or `OUTCOME_NEWER`.
- **EDGE CASES:** none new.

**Main**
- **CHANGE:**
  - require StageService and ContestService;
  - init order PlayerData → StageService → GardenService → ShopService → MonetizationService → ContestService;
  - join: after `ShopService.onJoin`, `ContestService.onJoin`;
  - leave: RateLimiter.clear → ContestService.clear → ShopService.clear → GardenService.clear → MonetizationService.clear → PlayerData.release;
  - DevHooks op `Contest` → `ContestService.dev("State")`.
- Remotes, boot asserts and the store-name assert are unchanged.

**Analytics**
- **CHANGE:** `Analytics.custom` and `Analytics.Custom` (B6). No change to the existing functions.

**Balance, Content, Portraits:** data rows only (B12). Portraits is written by the Game Master.

**FairClient**
- **CHANGE:**
  - `CLIENT_FX_FOLDERS` + `"Podium"`;
  - init order: ClientState, Sfx, Fx, Hud, GoalPicker, Trail, PlotSigns, PatchView, ActionBubble, WeighIn, WeighQueue, Stall, RibbonsPage, Satchel, FairLife, Podium, ContestCard, SeedCart, ButtonFeel, Notify (last);
  - render steps add WeighQueue and Podium;
  - second steps add PlotSigns, Podium and ContestCard;
  - `SHARED_NAMES` + `"ContestRound"`.

**ClientState**
- **CHANGE:**
  - a new section `Contest` routing the player's ContestEntryLbs and ContestPlace, the shared Contest*, PodiumRoundEndsAt and the `Podium` prefix;
  - a new section `Ribbons` for ContestFirsts/Seconds/Thirds/Entered;
  - HeaviestCrop and HeaviestMutation go to the existing `Heaviest` section;
  - `SlotState.waterGain` from WaterGainLbs;
  - `ClientState.contest()` returns a typed snapshot.
- Nothing else.

**Notify**
- **CHANGE:**
  - FACTS + ContestEntry (→ WeighQueue);
  - ContestCeremony → `Podium.ceremony` and `ContestCard.noteCeremony`;
  - ContestFirstEntry → `ContestCard.firstEntry`;
  - ContestResult → `ContestCard.result`, plus `Satchel.noteRosette()` when a ≥ 1;
  - SlotUnlocked and the ExtraSlot PassActive → `PlotSigns.slotUnlocked`;
  - facts and Harvest → WeighQueue.
- Validation unchanged (rows 25–28 carry no string).

**WeighIn**
- **CURRENTLY:** 960 lines.
- **CHANGE:**
  - the fact buffer, group close, queue and quick path move to WeighQueue;
  - `setAfterFull`;
  - the host line at `WeighIn.HostLineAtSeconds` (#22);
  - at `PlaceTagAtSeconds`, `ContestCard.placeTag(rank)` unless the weigh is the first or has no contest rank; sets LastPlaceTag;
  - at `PodiumHopAtSeconds`, for rank ≤ 3 and not first and not `Podium.inCeremony()`, `Podium.hopFrom(localUserId, copy pivot)`; the copy is destroyed and the return moves to `ReturnAtPlacedSeconds`; sets LastHop;
  - skip pops the tag and hands the copy to Podium at once;
  - the watchdog uses the run's own return time;
  - cleanup leaves `Podium.ownsShow` shows hidden;
  - banner slide-in −0.5 (#7).
- **EDGE CASES:**
  - a hop during a ceremony window is deferred (Podium re-fills at 6.0);
  - a respawn mid-hop ends the moment; Podium still places its copy;
  - a missing PlaceTag template skips the tag.
- About 800 lines after the split: accepted, because the full moment is one sequence.

**PatchView**
- **CHANGE:**
  - minus the PlotSigns pieces;
  - a per-viewer `Paper.Details.PlaceMedal` on own ripe pumpkins (A4), using `ContestRound.rankFor` on `ClientState.contest()`;
  - shown only when ContestEntered ≥ 1, the pumpkin is ripe and heavier than ContestEntryLbs, its rank ≤ 3, and no ceremony is running;
  - re-evaluated on Contest and slot changes and each server second.
- **EDGE CASES:** the viewer's own podium entry is excluded from the count; compact far tags hide Details anyway.

**Hud**
- **CHANGE:**
  - **The marker (A2):**
    - visible when ContestEntered ≥ 1 (or `revealMarker()` from the first card), not while the satchel shows Treats;
    - pips from `ContestRound.lanternsLit`; MarkerPlace from ContestPlace; glow on the 4 → 5 pip transition;
    - tap → `Trail.show(Podium.viewMark(), "Podium")`;
    - steps aside and back with the chip;
    - `layoutTop` centres purse, chip and marker together;
    - exports `markerIcon()` and `revealMarker()`.
  - **The purse hold becomes named holders** (`holdPurse(holder)`, `releasePurse(holder)`): Weigh, Quick, Contest. It counts when none is left; a holder is cleared after `Contest.PurseHoldMaxSeconds`.
  - **The chip draws** `Progress.Ghost` and `Progress.Flag` at `goal.ghost` when it is above progress by more than 0.01.
- **EDGE CASES:** the marker never shows on a fresh profile before the first result; a hold left by a dropped card self-clears.

**GoalPicker**
- **CHANGE:** the Ribbon goal gains `ghost = standing`. Nothing else: candidates, pick, hold, margins and done lines are unchanged.

**ActionBubble**
- **CHANGE:**
  - `WaterButton.GainLabel` = WaterGain from `state.waterGain`, visible when watering is ready and the gain is above 0;
  - the placement clamp keeps the bubble's top below the HUD row's bottom edge (#15).

**Stall**
- **CHANGE:** `Card_<cropId>.StockLeft` = StallLeft with the remaining count, hidden when sold out. Dots stay named Dot1..Dot6 (drawn as packets).

**Satchel**
- **CHANGE:**
  - TABS + `"Ribbons"`, rendering through RibbonsPage;
  - `noteRosette()` sets the tab dot; opening the tab clears it;
  - `currentTab()`;
  - `IndexPage.LooksNote` text at init.
- About 700 lines (the Drop 1 acceptance holds).

**FairLife**
- **CHANGE:**
  - rigs with GrowerIndex take `Content.FairGrowers[i].name` as DisplayName (Viewer, NameDisplayStuds);
  - `toPodium()` and `homeFromPodium()` (fade, then pose on `Podium.PodiumMark`), refused while greeting or strolling;
  - priority lines (HostCall, HostWinners) wait up to `Npc.PriorityWaitSeconds` for the line gap;
  - the head-on-screen rule (#22, `Npc.LineDeferMaxSeconds`);
  - the Idle phase once Length > 0 (#14).

**ShopService, MonetizationService, RateLimiter, ShopSecrets, Products, Sfx, Fx, Trail, SeedCart, ButtonFeel:** UNCHANGED.

### B11. Data Flow

The remotes are unchanged. Every handler keeps v1's order: RateLimiter, types, range, PatchIndex > 0, canWrite, state, reach, one update, publish. Handlers fail silently.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect (Drop 2 in bold) |
|---|---|---|---|---|---|
| Garden_Plant | RemoteEvent | C→S | slotIndex 1..5, seedIndex 1..#Crops | v1 order; unlocked; crop active; slot empty; seeds ≥ 1; reach | v1 plant |
| Garden_Water | RemoteEvent | C→S | slotIndex 1..5 | v1 order; unlocked; crop; now ≥ waterReadyAt; reach | v1 water; **WaterGainLbs refreshed** |
| Garden_Harvest | RemoteEvent | C→S | slotIndex 1..5 | v1 order; crop; reach; settled ripe | v1 sale, ribbons, Index, row, records; **the contest entry (hook) and the ContestEntry fact** |
| Garden_Boost | RemoteEvent | C→S | slotIndex 1..5 | v1 order; crop; tokens ≥ 1; instantGrows < 3; reach | v1 boost |
| Shop_BuySeed | RemoteEvent | C→S | stockIndex 1..#Crops | Rate; type and range; PatchIndex; canWrite; listed; coins; per-window limit | v1 buy |
| Shop_BuySlot | RemoteEvent | C→S | none | Rate; PatchIndex; canWrite; slotsBought < 3; coins; reach | v1 unlock |
| Gift_Claim | RemoteEvent | C→S | none | Rate; canWrite; today > lastDay | v1 gift |
| Ui_Notify | RemoteEvent | S→C | (index, a?, b?, c?, d?, displayName?) | client: index in range; numbers finite; a string only on Shout* | routing; **rows 25–28** |

**Server → client pushes:**
- Drop 1's pushes;
- B4's attributes;
- FireAllClients ContestCeremony at each boundary with entrants;
- ContestFirstEntry and ContestResult to entrants;
- ContestEntry in harvest groups.

### B12. Config

**Balance: new keys** (every one is read; the Test 6 rule):

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Contest.RoundSeconds | number | 600 | ContestService | a weigh-off every ten minutes (brief) |
| Contest.OffsetSeconds | number | 150 | ContestService | halfway between two cart arrivals (asserted against Shop.WindowSeconds) |
| Contest.CheckSeconds | number | 1 | ContestService | boundary check |
| Contest.CeremonySeconds | number | 6 | ContestService, Podium | the frozen podium and the display line |
| Contest.PrizeDivisors | {number} | {2, 3, 5} | ContestRound | 1st half the lbs in coins, 2nd a third, 3rd a fifth |
| Contest.PlaceMinCoins | {number} | {40, 25, 15} | ContestRound | a place always beats a thank-you |
| Contest.ThanksDivisor / ThanksMinCoins | number | 10 / 10 | ContestRound | everyone else; half a Patch seed at least |
| Contest.LanternAtShare | {number} | {0, 0.225, 0.45, 0.675, 0.9} | ContestRound | 0:07, 2:15, 4:30, 6:45, 9:00 of 10 minutes; the fifth is the call |
| Contest.LanternOneDelaySeconds | number | 7 | ContestRound | lantern 1 after the clear |
| Contest.HopAtSeconds | {number} | {1.4, 0.9, 0.4} | Podium | ceremony hop by place (1st last) |
| Contest.FirstHopScale | number | 1.15 | Podium | 1st a little bigger |
| Contest.NamesAtSeconds / ResultAtSeconds | number | 1.6 / 2.4 | Podium / ContestCard | A5 |
| Contest.ClearGapSeconds / RehopAtSeconds / RehopGapSeconds | number | 0.15 / 0.6 / 0.4 | Podium | clear at 6.0, re-fill at 6.6, 7.0, 7.4 |
| Contest.ConfettiByPlace | {number} | {18, 12, 10} | Podium | 40 per ceremony |
| Contest.PulseSeconds | number | 0.6 | Podium | lantern pulse and light |
| Contest.PulseLightHex / PulseLightRange / PulseLightBrightness | string / number | "#ffc46b" / 12 / 2 | Podium | the lantern colour |
| Contest.HopSeconds / HopArcStuds | number | 0.6 / 6 | Podium, WeighIn | scale to step |
| Contest.PodiumHopAfterLandSeconds | number | 1.8 | Podium | others see the hop with the owner (harvest + 2.4) |
| Contest.PodiumDisplayShare / PodiumMaxDiameterStuds / PodiumMinDiameterStuds | number | 0.6 / 5 / 1.5 | Podium (world-builder sizes the trolley pumpkins with it) | fits a 6-stud step |
| Contest.BellSwings / BellSwingSeconds / BellSwingDegrees | number | 3 / 1.2 / 16 | Podium | the call |
| Contest.CardHoldSeconds / CardPanelWaitSeconds / CardMiniPodiumBeyondStuds | number | 4 / 20 / 60 | ContestCard | A6 |
| Contest.PurseHoldMaxSeconds | number | 3.5 | ContestCard, Hud | bounded hold |
| Contest.MarkerGlowSeconds | number | 1.2 | Hud | the call |
| Contest.RailInViewStuds / RailSparkles | number | 60 / 12 | PlotSigns | the rail pop |
| WeighIn.HostLineAtSeconds | number | 1.4 | WeighIn | #22 |
| WeighIn.PlaceTagAtSeconds / PodiumHopAtSeconds / ReturnAtPlacedSeconds | number | 2.0 / 2.4 / 3.4 | WeighIn | A3 |
| Npc.PriorityWaitSeconds / LineDeferMaxSeconds | number | 6 / 4 | FairLife | priority lines; #22 |
| Sfx.LanternHearStuds | number | 30 | Podium | the pluck stays local |
| Audio.WeighOffBell | AudioRow | id: Game Master pick; vol 0.5, speed 1, regionEnd 1.5 | Podium | two warm strokes, ≤ 1.5 s, rolloff `Sfx.BellRollOffMaxStuds` |
| Audio.WeighOffFanfare | AudioRow | id: Game Master pick; vol 0.5, speed 1, regionEnd 1.5 | Podium | short warm bells or glockenspiel; no brass blare or drum roll; wide rolloff |
| Audio.PodiumHop | AudioRow | 9126267420, 0.3, 1.25, 0 | Podium, WeighIn | WeighThud, lighter |
| Audio.LanternLight | AudioRow | 9120917813, 0.2, 0.8, 0 | Podium | UiTap take, a soft pluck |
| Audio.Prize | AudioRow | 9126073318, 0.45, 0.9, 1.0 | ContestCard | Ribbon take, a step lower |
| Audio.Thanks | AudioRow | 9116394545, 0.3, 1, 0.5 | ContestCard | GoalDone take |
| Audio.PlaceTag | AudioRow | 9119195254, 0.25, 1, 0.3 | ContestCard | UiOpen take, trimmed |
| Audio.GateSparkle | AudioRow | 9116394545, 0.4, 1, 0.5 | PlotSigns | Sparkle take, trimmed |

Studio-only, not Balance: ServerStorage `DevContestRoundSeconds`.

**Content (rows, not systems):**
- **`Messages`:** append 25 ContestEntry, 26 ContestCeremony, 27 ContestFirstEntry, 28 ContestResult, each with text "" (28 rows total).
- **`FairGrowers`** (new; order = GrowerIndex; `{id, name, cropId, lbs}`):
  1. fern, "Fern", sugarpie, 120;
  2. theo, "Theo", cinderella, 350;
  3. mabel, "Mabel", jarrahdale, 900.

  Plus `FairGrowerById`.
- **`ContestRibbons`** (new; `{id, place, colorHex, portrait}`):
  - first, 1, #ef7d22, Contest_1st;
  - second, 2, #2aa89c, Contest_2nd;
  - third, 3, #e3699b, Contest_3rd;
  - entry, 0, #e8cf8a, Contest_Entry.
- **`Text`:**
  - changed: OwnerSignEmpty "Waiting for a grower"; OwnerSignEmptySub "the next player to join gets it";
  - new: PodiumTitle "The Weigh-Off"; DisplayWeighOff "The Weigh-Off!"; RailCount "×%s".
- **`Lines`:**
  - HostCall "Weigh-off soon! Weigh your best, or grow it for the next one."
  - HostWinners "1st {name1}! 2nd {name2}! 3rd {name3}! Well grown, everyone!"
- **`Copy`, changed:**
  - ButtonFindSeeds "Seed stall"
  - StallNextCart "Fresh seeds coming"
  - IndexBonus "Fill row: +{coins} coins"
- **`Copy`, new (23):**
  - WaterGain "+{lbs} lbs"
  - StallLeft "{n} left"
  - IndexLooksNote "Any pumpkin can come out Frosted, Golden or Moonlit at the weigh-in."
  - Place1 "1st"; Place2 "2nd"; Place3 "3rd"
  - PlaceSoFar "{place} so far"
  - PlaceEntered "In the weigh-off"
  - CardPlaced "{place} place!"
  - CardPlacedDetail "+{coins} coins · {lbs} lbs {crop}"
  - CardThanks "Thanks for entering!"
  - CardThanksDetail "+{coins} coins · {lbs} lbs {crop}"
  - CardFirst "Your first weigh-off!"
  - CardFirstDetail "Thanks for entering · +{coins} coins"
  - PlateLbs "{lbs} lbs"
  - PlateEmpty "Your giant could be here"
  - TabRibbons "Ribbons"
  - RibbonsBest "Personal best"
  - RibbonsContest "Weigh-off rosettes"
  - RibbonsCount "×{n}"
  - RibbonsEntered "Entered ×{n}"
  - RibbonsNext "{lbs} lbs"
  - RibbonsHeaviest "Your heaviest: {lbs} lbs {crop}"
- **Glyphs:** U+00B7 and U+00D7 only (both already in use); Emoji 12 or older.
- **`Attributes`** (constants added): ContestStartsAt, ContestEndsAt, ContestEntrants, ContestCeremonyUntil, PodiumRoundEndsAt, PodiumPrefix "Podium" with suffixes Lbs, CropIndex, MutationIndex, UserId, Grower; ContestEntryLbs, ContestPlace, ContestFirsts, ContestSeconds, ContestThirds, ContestEntered, HeaviestCrop, HeaviestMutation, WaterGainLbs, GrowerIndex; client hooks LanternsLit, MarkerPlace, CardKind, CardCount, LastPlaceTag, LastHop, ShownRound, CeremonyPhase.
- **`Tags`:** + GrowerPumpkin.

**Portraits (Game Master):** `Items` gains Contest_1st, Contest_2nd, Contest_3rd, Contest_Entry and Bell (59 ids in all).

### B13. Performance (a phone, 6 players × 5 pumpkins)

**Server:**
- one accumulator per second;
- a sort of 9 or fewer entries per harvest;
- 6 or fewer grants at a boundary (one update each);
- attributes written on change only;
- no per-frame work;
- the rail written through publish's guards.

**Client:**

| Item | Budget |
|---|---|
| Podium | 3 pooled display pumpkins (18 parts), re-dressed only on standings change; lanterns change about 7 times a round; the bell swings 1.2 s twice a round; hops are short tweens |
| Ceremony | confetti 40 per ceremony (pooled Fx), one 0.6 s light, at most every 600 s |
| Marker and tag medals | once per server second, written on change |
| Client-local parts | 90 or fewer: Drop 1's 70 + podium copies 18 + PulseLight 1 + 1 spare |
| Emitters | unchanged caps (bursts ≤ 40; continuous ≤ 60/s) |

Test 7 runs Showcase(1500), NPCs idling, the cart moving, a full weigh-in with a hop and a ceremony (`DevContestRoundSeconds`) and must stay green.

---

## C. LAYOUT INTENT (points at the approved board: A1-A2, the ceremony frames, "Same in both", the new-art grid and the small-fixes rows; B1's marker strip for 3B)

### C1. The podium (`Workspace.Map.Hub.Podium`)

- **Place:**
  - on the plaza beside WeighStage, on the Records Board's side of the stage (screen-left in the weigh-in shot);
  - its front faces the plaza the same way as the stage front.
- **Clearances:**
  - at least 3 studs from the stage deck's side;
  - at least 6 studs of open floor between its nearest part and the Records Board's face and front walk line;
  - at least 4 studs from every walk line (pathfinding routes: spawn to the east path mouth, spawn to the board front, the stage steps);
  - `ViewMark` stands on walkable floor 8 studs in front of its centre;
  - v1 decor in the way may move within the Hub by up to 6 studs (report each move).
- **Never in the weigh-in shot's way:**
  - from the D-12 weigh-in pose (WeighCameraMark pulled back 6 studs along its look) and from the mark itself (D-4 pose), no podium part (steps, plates, beam, title, lanterns, bell) intersects the segments to ScalePlatform's top centre, to ScaleDisplay's centre, or to the display's four corners, with a 2-stud margin;
  - the steps and plates sit inside the 844x390 frame on its left side.
- **Proof the world-builder gives:**
  - an 844x390 capture from the D-12 pose with a 12-stud Showcase pumpkin on the platform: platform, pumpkin and the whole display unobstructed, podium at the left;
  - `screen_capture`, or Drop 1's one-ray-per-pixel render when the viewport draws white;
  - plus the ray report.
  - In the same shot, the Host's head is against the sky, not over the ScaleTower or the display (#22). Her stage home may move up to 2 studs along the deck.
- **Pieces (to author; voxel; colours from the fair palette):**

  | Piece | Size (studs) | Grid | Notes |
  |---|---|---|---|
  | `Step1` (centre), `Step2` (left as seen from the plaza), `Step3` (right) | 6 × 4 × 5, 6 × 3 × 5, 6 × 2 × 5 | 1-stud | multi-colour unions: wood #8a5a35 body, cream #f3e3c3 cap, a 1-stud band in the place colour; CanCollide true (solid like the deck) |
  | `Plate1..3` | 5 × 1.5 × 0.2 | — | cream #f3e3c3, on each step's front face; carries `PlateGui` (Face toward the plaza); inert |
  | `Beam` | posts and crossbeam spanning the three steps | 1-stud | dark wood #6e4527, one union; its underside clears Step1's top + 5 studs by at least 1.5; inert |
  | `TitleBoard` | 10 × 2 × 0.5 | — | cream, on the beam's front; carries `TitleGui` (server writes PodiumTitle once) |
  | `Lantern1..5` | 1 × 1.5 × 1 each | 0.5-stud | single-colour parts hanging under the beam evenly; **no PointLight** (the client switches Neon #ffc46b when lit, SmoothPlastic paper colour when dark); inert |
  | `Bell` | 1.5 × 2 × 1.5 | 0.5-stud | brass #c9a13b union at the beam's centre, pivot at its top (the client swings it); inert |
  | `PodiumMark` | 2 × 0.2 × 2 | — | inert; on the plaza at the podium's stage-side end, facing the plaza (the host stands here) |
  | `ViewMark` | 3 × 0.2 × 3 | — | inert; the marker's trail target |

- **Two top-three displays kept distinct (#7):**
  - the podium's beam board (the weigh-off title, place colours, sun-hat plates) versus the Records Board's red "Fair Records" header;
  - the 6-stud open floor between them stays clear.
- **Character | Life:**
  - the fair's competition corner;
  - its lanterns light on their own through the round;
  - entries hop on as players weigh.

### C2. The growers and their trolleys

- **Growers:** three of `Hub.People.Fairgoer1..4` (the three nearest the podium) get the attribute `GrowerIndex` 1..3 (Fern, Theo, Mabel). Role stays "Fairgoer". They may move up to 6 studs.
- **Trolleys:** `Hub.GrowerTrolleys` (Folder) holds `Trolley1..3` (Model, tag GrowerPumpkin, attribute GrowerIndex), each with:
  - `Cart`: a 0.5-stud union, 4 × 1.5 × 3, hay #e2c25a on wood #8a5a35;
  - `ShowPumpkin`: a multi-colour single union from `voxel/models/giant-pumpkin/Pumpkin.json` in the grower's crop palette, scaled to the podium display rule (Fern about 3.0, Theo 4.2, Mabel 5.0 studs across), seated on the cart.
- **Placement:**
  - each trolley within 3 studs of its grower;
  - every NPC and trolley at least 4 studs from walk lines and off the C1 camera lines;
  - all trolley parts anchored and inert.

### C3. Gate rails (each of the 6 patches)

- **`PatchN.Gate.RibbonRail` (Model):**
  - `Rope`: a 0.5-stud union, rope #c9a46a, the OwnerSign's width, hanging under the sign;
  - `RailBoard`: Part, Transparency 1, the sign's width × 2 × 0.2, inert, carrying `RailFront` (Face toward the fair path) and `RailBack` (Face into the patch).
- **Clearance:** the rail's lowest point stays at least 6.5 studs above the aisle floor. If the arch leaves no room under the sign, the rail hangs on the gate posts' faces beside the opening, still reading as part of the sign.

### C4. Screens and world UI by job

- **Rules:**
  - Every element a script or test touches has the stable Name below; visible text is never a hook.
  - Scale sizing, 44 px minimum targets, text 14 px or larger, no TextBox.
  - Desktop uses the same layout at a fixed, slightly larger size.
- **Edit-time text:** labels written at runtime ship empty in Edit. No sample or invented names on plates or cards.

| Job | Shows | Data | Motion | Sound | Stable Names |
|---|---|---|---|---|---|
| Round marker (HudGui top row, beside the chip; board B1 strip) | bell or medal or entry ribbon, five pips, glow | ContestStartsAt/EndsAt, ContestCeremonyUntil, ContestPlace, ContestEntered | pop, settle, glow | UiTap | `HudGui.RoundMarker` (ImageButton; attrs LanternsLit, MarkerPlace) with `Bell`, `Medal.{Disc, PlaceLabel}`, `EntryIcon`, `Lanterns.Lantern1..Lantern5`, `Glow`, `PopScale` |
| Chip ghost (#20) | pale fill and ink flag at the best so far | GoalPicker `ghost` | count | — | `HudGui.GoalChip.Progress.{Ghost, Flag}` |
| Result card (MomentGui, the ribbon banner's slot and width) | rosette or ribbon, title, detail, optional mini podium | rows 26–28, Podium snapshot | settle, leave to the marker | Prize / Thanks, Coins | `MomentGui.ContestCard` (attrs CardKind, CardCount) with `Rosette`, `TitleLabel`, `DetailLabel`, `MiniPodium.Place1..Place3.{Portrait, Medal.{Disc, PlaceLabel}, NameLabel, LbsLabel}`, `PopScale` |
| Place tag (world, client) | medal and PlaceSoFar, or entry ribbon and PlaceEntered, under the display | ContestEntry fact | settle, float swing | PlaceTag | `Assets.Ui.PlaceTag` (BillboardGui) with `Medal.{Disc, PlaceLabel}`, `EntryIcon`, `TagLabel`, `PopScale` |
| Quick stamp medal | the place medal on the stamp | ContestEntry fact | pop | — | `Assets.Ui.WeighStamp.Medal.{Disc, PlaceLabel}` |
| Ripe tag medal | the would-be place | B4, own slots | pop | — | `Templates.Pumpkin.Body.WeightTag.Paper.Details.PlaceMedal.{Disc, PlaceLabel}` (client-owned Visible, text, colour) |
| Podium plates (world, client-written) | medal, name (fixed size, ellipsis at the end, never scaled below 14 px equivalent), PlateLbs; grower: straw-yellow face and sun hat; PlateEmpty | Podium* attributes, FairGrowers | settle on re-sort, pop at the ceremony | — | `Hub.Podium.Plate1..3.PlateGui.{Face, Medal.{Disc, PlaceLabel}, SunHat, NameLabel, LbsLabel}` |
| Podium title (world, server, static) | PodiumTitle | Text | — | — | `Hub.Podium.TitleBoard.TitleGui.TitleLabel` |
| Gate rail (world, server-written) | ladder ribbon; 1st, 2nd, 3rd with RailCount | profile | pop (client-owned PopScale) | GateSparkle | `PatchN.Gate.RibbonRail.RailBoard.{RailFront, RailBack}.Items.{Ribbon, First, Second, Third}.{Picture, CountLabel, PopScale}` |
| Ribbons tab (satchel, fifth tab) | ladder, rosettes with counts, entered, heaviest | Heaviest, PumpkinsSold, HeaviestCrop/Mutation, Contest* | settle | UiOpen, UiTap | `SatchelGui.Satchel.Tabs.RibbonsTab(.Dot)`; `Pages.RibbonsPage.{BestTitle, Ladder.Ribbon_<id>.{Picture, LbsLabel, CountLabel, NextOutline}, ContestTitle, Rosettes.{First, Second, Third, Entry}.{Picture, CountLabel}, Heaviest.{Portrait, HeaviestLabel}}` |
| Five tabs (#4) | Seeds, Index, Treats, Gift, Ribbons | — | — | — | tab row re-laid: 14 px labels, 24 px icons, each tab at least 44 px at 844x390 and 667x375, clear of the close button |
| Water gain (#19) | WaterGain under the label | WaterGainLbs | — | — | `ActionGui.Bubble.Buttons.WaterButton.GainLabel` |
| Stall stock (#19) | packets and StallLeft | Stock_*, ShopBought_* | — | — | `Card_<cropId>.StockDots.Dot1..Dot6` (drawn as packets), `Card_<cropId>.StockLeft` |
| Index note (#19) | IndexLooksNote under the headings | Copy | — | — | `SatchelGui.Satchel.Pages.IndexPage.LooksNote` |

- **Copy:** lives in Content by key (B12). C names keys, never words.

### C5. Templates

- **Experience-designer** (build mode, after C1 exists):
  - HudGui.RoundMarker; GoalChip.Progress.Ghost and Flag;
  - MomentGui.ContestCard; Assets.Ui.PlaceTag; WeighStamp.Medal; WeightTag `PlaceMedal`;
  - the Ribbons tab and page and the 5-tab re-layout; IndexPage.LooksNote; Stall packets and StockLeft; WaterButton.GainLabel;
  - PlateGui ×3 and TitleGui; RailFront/RailBack ×6;
  - banner width (#7/#8);
  - the handoff file (Names → drivers → motion, sound and FX keys).
  - No new FX template: Confetti and PlotSparkle are reused.
- **World-builder:** C1–C3. Report `TOTAL PART COUNT` against 520.

### C6. Tags

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| FairNpc | Model | Hub | 6 (unchanged) | Role, Home (Drop 1); **GrowerIndex: number = 1..3 on three Fairgoer rigs** | FairLife names the growers | world-builder |
| GrowerPumpkin | Model | Hub | 3 | GrowerIndex: number = 1..3 | Podium hides or shows a grower's trolley pumpkin | world-builder |
| Patch, PatchSlot, SeasonalDecor, CameraPoint, FreePatchDecor | as Drop 1 C5 | | unchanged | | | |

Marks are found by path: `Hub.Podium.{PodiumMark, ViewMark}`.

### C7. Connection Point

None. Drop 2 adds no area: the podium and trolleys stand in the Hub, and the rails hang on existing gates. Lighting is unchanged; the podium lanterns carry no PointLight, so FairLife's 18-lantern breathing loop is unchanged.

---

## D. BUILD ORDER and owners

Every Studio write chunk by anyone asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`. Never publish work in progress; Alt+P is Aiden's.

1. **Game Master (now, parallel with step 2):**
   - Render and upload the new voxel art with `shared-assets/voxel/tools/render_iso.py` and MCP `upload_image`:
     - Contest_1st, Contest_2nd and Contest_3rd: `Rosette.json` variants, R/r/q #ef7d22/#d4660f/#ff9a45, #2aa89c/#1a8a80/#45c2b5, #e3699b/#c9507f/#f285b0, with the numeral in ink voxels on the cream centre;
     - Contest_Entry: a new small flat ribbon, hay #e8cf8a with a fair-red #c8473a stripe, notched tail and pumpkin stamp;
     - Bell.
   - Write the Portraits rows.
   - Pick WeighOffBell and WeighOffFanfare with `search_asset` from Roblox's licensed library: PreloadAsync Success in this experience, added to `content/assets.json` verified. If a pick fails, fall back to the Restock and Record takes.
   - Set `TextChatService.BubbleChatConfiguration` TextSize 18 and BackgroundTransparency 0.
   - Capture the v1 profile for D10 (read-only, E).
2. **luau-scripter, server step 1 (alone):** the B2 StageService split, with no behaviour change. Then mirror and gate, a focused review, and D7 plus a weigh-in and shout sanity check. **No contest code before this passes.**
3. **In parallel after step 2:**
   - **3a. luau-scripter, server step 2:** PlayerSchema v2 and PlayerData dev fields; ContestRound; ContestService; GardenService (hook, ContestEntry, publish attributes, rail writer, WaterGainLbs); Main; Analytics.custom; Balance and Content rows. Leave the tree gate-clean (S2/S3 PASS). Run D10 and the server half of D11 before any UI exists.
   - **3b. world-builder:** C1 (podium, proof capture, rays, host head), C2 (growers and trolleys), C3 (rails). Report `TOTAL PART COUNT` against 520.
4. **experience-designer (build mode, after 3b):** C5's GUI and template list, plus the handoff.
5. **luau-scripter, client:**
   - the WeighQueue and PlotSigns splits first;
   - then Podium, ContestCard and RibbonsPage;
   - then the changes to WeighIn, PatchView, Hud, GoalPicker, ActionBubble, Stall, Satchel, FairLife, Notify, ClientState and FairClient;
   - cross-check that the 8 `Remotes.<Name>:FireServer` call sites are unchanged.
6. **Game Master:**
   - mirror and mirror-gate (S2/S3 must PASS);
   - luau-reviewer (server lens: split parity, grant idempotency, migration; client lens) until PASS;
   - ui-designer finisher (no per-ScreenGui UIAnimations);
   - roblox-playtester 8/8;
   - drills D1–D11;
   - computer-player walkthrough; blind play; fresh eyes;
   - the before/after board with a ceremony sequence;
   - the PART BUDGET check;
   - Aiden's release review and Alt+P, restart servers for updates, the live checks, then the schema snapshot v2.

### Part Budget

| Zone or agent | Parts | Notes |
|---|---|---|
| Ground (actual 2) | 2 | unchanged |
| FairPaths (actual 22) | 22 | unchanged |
| Hub (actual 148) | +22 → 170 | Podium 16 (steps 3, plates 3, beam 1, title 1, lanterns 5, bell 1, PodiumMark 1, ViewMark 1); trolleys 6 (3 carts + 3 show pumpkins) |
| Patches (actual 223) | +12 → 235 | RibbonRail: Rope + RailBoard × 6 |
| Perimeter (actual 55) | 55 | unchanged |
| Reserve | 36 | |
| **Total** | **520** | 484 planned against a 520 budget; hard limit 1,200; actual before this cycle 450 |
| Runtime, server (not static) | 186 or fewer | unchanged |
| Client-local (not replicated) | 90 or fewer | B13 |

Templates and Assets are not counted.

---

## E. VERIFICATION

## PLAY-TEST WALKTHROUGH

Goal: as a new player, plant, water and weigh, buy a seed at the stall and replant (onboarding, unchanged), then see that first weigh-in enter the round and be granted at the weigh-off.

Proof:
- **Onboarding:** `Players.<name>` attribute `TutorialStep` expected `6` within 6 seconds of the replant (step 7), unchanged from Drop 1. Backup: `PumpkinsSold` >= 1.
- **Contest:** `Players.<name>` attribute `ContestEntered` expected `>= 1` within 15 seconds of the `ReplicatedStorage.ContestEndsAt` value read at step 5.
- Both read with `execute_luau`, `datamodel_type: "Server"`, or `GameStateBridge.attributes()`.

Prep (Game Master, Edit, before Play):
- ServerStorage attribute `DevContestRoundSeconds` = 120 (Studio only; removed at cleanup); Memory mode (no DevDataMode).
- The Studio account owns all 3 passes, so weights run high. The proofs are unaffected.

Controls:
- **Keys:** E = ActionPrompt; R = WaterPrompt; F = BoostPrompt. `prompt:InputHoldBegin()` / `InputHoldEnd()` on the Client is the fallback transport.
- **Buttons:**
  - `PlayerGui.ActionGui.Bubble.Buttons.<PlantButton | WaterButton | WeighButton | StallButton | FindSeedsButton>`;
  - `PlayerGui.StallGui.Stall.Cards.Card_<cropId>.BuyButton`, `PlayerGui.StallGui.Stall.CloseButton`;
  - `PlayerGui.HudGui.BagButton`, `PlayerGui.SatchelGui.Satchel.Tabs.<SeedsTab | IndexTab | TreatsTab | GiftTab | RibbonsTab>`, `PlayerGui.SatchelGui.Satchel.CloseButton`;
  - `PlayerGui.MomentGui.WeighIn.SkipButton`;
  - `PlayerGui.HudGui.RoundMarker` (tap: trail to the podium).

Hazards per zone: Workspace.Map.Hub: none (the podium steps are solid props) | Workspace.Map.Patches: none | Workspace.Map.FairPaths: none.

Steps (solo; expect PatchIndex 1, Patch1):
1. Spawn at `Workspace.Map.Hub.SpawnLocation`. Within 10 s expect:
   - everything in Drop 1's step 1;
   - Server: `ContestEndsAt − ContestStartsAt` = 120; `ContestEntrants` 0; unless `ContestCeremonyUntil` > now, `Podium1Grower` 3, `Podium2Grower` 2, `Podium3Grower` 1 and `Podium*UserId` 0; Player `ContestEntered` 0, `ContestEntryLbs` 0;
   - Client: `HudGui.RoundMarker.Visible == false`.
2. Navigate to `Workspace.Map.Patches.Patch1.Slot1.PromptAnchor`. Expect `ActionGui.Bubble` Mode "EmptyPlot" (Drop 1).
3. Click `ActionGui.Bubble.Buttons.PlantButton` or press E. Expect:
   - Drop 1's step 3;
   - Server: `Patch1.Slot1` attribute `WaterGainLbs` > 0;
   - Client: `Buttons.WaterButton.GainLabel.Visible == true`.
4. Press R or click WaterButton. Expect Drop 1's step 4.
5. When `Slot1.Ripe == true`, press E or click WeighButton. Expect:
   - Drop 1's step 5;
   - within 2 s, Server: `ContestEntryLbs` == `Heaviest` (the first weigh-in's lbs), `ContestPlace` >= 1, ReplicatedStorage `ContestEntrants` >= 1;
   - Client: `MomentGui.WeighIn` LastPlaceTag 0 and LastHop 0 (the first weigh-in stays quiet).
   - **Record T = `ContestEndsAt` now.**
6. Navigate to `Workspace.Map.Hub.SeedStall.CustomerMark`; buy at `Card_patch.BuyButton`; close the stall. Expect:
   - Drop 1's step 6;
   - Client: `Card_patch.StockLeft.Visible == true`.
7. Navigate to `Patch1.Slot1.PromptAnchor`; plant. Expect `TutorialStep` 5, then **6 within 6 s** (onboarding proof).
8. Wait until server time ≥ T (at most 120 s after step 5; it may have passed already). Within 15 s after T expect:
   - Server: **`ContestEntered` >= 1** (contest proof); Coins up by the result's coins (at least 10);
   - Client: `MomentGui.ContestCard` CardKind "First" within 10 s of T (a moment or open panel may delay it), then `HudGui.RoundMarker.Visible == true` and LanternsLit between 0 and 1 within 10 s of the card leaving.

Abort if:
- Drop 1's abort list;
- `ContestEndsAt` is missing 20 s after spawn;
- `ContestEntryLbs` is still 0 5 s after the first weigh-in completes;
- `ContestEntered` is still 0 15 s after T;
- `Workspace.CurrentCamera.CameraType` is still Scriptable 5 s after a moment;
- any error from Main, a Service, FairClient or a Client module.

**BLIND PLAY goal.**
- computer-player gets only "Play this game as a new player", the Studio id and its transport tools. Real 600 s rounds (no Dev attribute). Time box 10 minutes or 30 rounds.
- **Pass (unchanged from Drop 1):** afterwards the Game Master reads server-side `TutorialStep` ≥ 5 and `PumpkinsSold` ≥ 1, and the report shows the agent found plant, water, weigh, the stall and the replant through the world.
- **Drop 2 additions (fail conditions):**
  - any contest UI before the first weigh-in;
  - a place tag on the first weigh-in;
  - the marker before a first weigh-off result.
- **Informational:** whether the agent noticed the podium, the bell or a result card.

**Drills (Game Master, Studio play; drills.md and drills-v2.md preludes).** Re-run D1–D9: every profile is v2 now, and onHarvest changed.
- D1 also seeds and reads back `contest` values.
- D4 and D5 prove receipts and passes on v2 profiles.
- D7 (ribbons) must still pass exactly.
- D9's sign visibility is unchanged (the free-patch copy is new).

New drills:

**D10, the migration on `GiantPumpkinPlayer_v1_Studio_d10`:**
- **Capture** (Memory-mode session, so the join touches no store): a Server chunk reads the creator's profile read-only from `GiantPumpkinPlayer_v1_Studio_v2a` (written by the Drop 1 build in its drills): `GetAsync("u_<UserId>")` with `DataStoreGetOptions.UseCache = false`.
  - It must show `SCHEMA_VERSION` 1 and no `contest`.
  - Remove `_lock` if present and save the JSON as `drills/d10-v1-profile.json`.
  - If that store is empty, hand-build the seed from PlayerSchema v1's sixteen fields with D1's values.
- **Session A** (Edit: DevDataMode "Store", DevStoreTag "d10"): `H:Invoke("Rejoin", P.Name, <that JSON>, "raw")`, then waitReady. Expect:
  - `H:Invoke("Session", P.Name)`: outcome "Loaded", writable true;
  - attributes Coins, Heaviest, Seeds_*, PumpkinsSold equal to the v1 values; ContestEntered 0;
  - `PeekStore`: `SCHEMA_VERSION` 2; `contest` = {firsts 0, seconds 0, thirds 0, entered 0, lastRound 0}; every v1 field equal to the seed, except the join's settle (slots' growthSec/accruedAt and lastSeen);
  - SaveNow "saved".
- **Session B** (Stop, then Play, same tag): loads v2 with no migration; attributes and PeekStore unchanged.
- **Newer** (what the v99 build does with a v2 profile): Rejoin raw with `SCHEMA_VERSION` 3. Expect:
  - DataState "Unsaved"; a NotSaved row (index 1) in the client notes;
  - Session outcome "Newer", writable false;
  - SaveNow "refused";
  - PeekStore still shows `SCHEMA_VERSION` 3 (never written).
- **Gate:** `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/giant-pumpkin` passes S2 and S3.
- **Cleanup:** remove the Dev* attributes.

**D11, a contest round** (Memory mode; Edit: `DevContestRoundSeconds` 90):
- **Setup:** Rejoin with seed `{ coins = 0, tutorialStep = 6, goldenDone = true, slotsBought = 2, records = { heaviestLbs = 1000, heaviestCrop = "patch", heaviestMutation = "", harvests = 10, coinsEarned = 0 }, slots = { s1 = patch growthSec 600 (about 126 lbs), s2 = patch growthSec 120 (about 56 lbs), s3 = jarrahdale growthSec 17900 (about 949 lbs), each plantedAt = now − growthSec, accruedAt = now } }`.
  - heaviestLbs 1000 keeps ribbons out of the way.
  - Read WeightLbs before each harvest; the passes drift weights slightly; expected coins = the B3.5 formula on the read weight.

| Case | Action | Expected |
|---|---|---|
| a | harvest s1 (about 126) | client note `25,3,126` (ContestEntry rank 3); ContestEntryLbs 126, ContestPlace 3; Podium3UserId = UserId; Podium1Grower 3, Podium2Grower 2; Fern off the podium |
| b | harvest s2 (about 56) | no row 25; the entry stays 126 |
| c | wait for ContestEndsAt (T1) | rows 26 (T1, 1), 27, then 28 (3, max(15, lbs // 5), lbs, 1); ContestThirds 1, ContestEntered 1, Coins up by that amount; Session `contest.lastRound` = T1; Analytics log: `WeighOff_3rd` Source with the ending balance; custom WeighOffEntered, WeighOffPlace 3, FirstWeighOff |
| d | in the next round harvest s3 (about 949) | rank 1; Podium2Grower 3 (Mabel), Podium3Grower 2 (Theo): the growers placing below a player; at T2: 28 (1, lbs // 2, lbs, 4); ContestFirsts 1, ContestEntered 2; no row 27 |
| e | read T3 = ContestEndsAt; Rejoin seed `{ contest = { lastRound = T3 } }` plus a ripe patch in s1; harvest | row 25; at T3: row 26 arrives, but **no** row 28; counts and coins unchanged (idempotent) |
| f | harvest, then Rejoin with no seed in the same round | ContestEntryLbs 0, ContestEntrants 0; at that round's end no row 26 and no grant |
| g | a lone entry under 120 lbs | rank 4; at the end 28 (0, max(10, lbs // 10), …) |
| h | harvest within T..T+6 of any boundary | row 25 for the new round; `PodiumRoundEndsAt` stays T until T+6, then equals ContestEndsAt |
| i | DevHooks `Contest` | JSON shows the bounds, entries (growers seq 1–3, player seq above), and the frozen podium during a ceremony |

**Playtester manifest deltas (what Tests 1–8 must now find):**

| Test | Must now find |
|---|---|
| Test 1, structure | 40 scripts at the B9 paths (Script 1, LocalScript 1, ModuleScript 38); `Hub.Podium` with its 16 named parts; `Hub.GrowerTrolleys.Trolley1..3` (Cart, ShowPumpkin); `RibbonRail` (Rope, RailBoard with RailFront/RailBack) on all 6 gates; Assets.Ui = Drop 1's 8 + PlaceTag; WeighStamp.Medal; WeightTag `Paper.Details.PlaceMedal`; `BubbleChatConfiguration` TextSize 18 and BackgroundTransparency 0; still 1 SpawnLocation and 8 RemoteEvents |
| Test 2, substance | `--!strict` on every script; MonetizationService, ShopService, RateLimiter, ShopSecrets and Products byte-identical to the v99 mirror (3758dd8); PlayerSchema = the reviewed v2 file with `MIGRATIONS[1]`; GardenService ≤ 150 top-level locals; accepted sizes: GardenService, PlayerData, Content, WeighIn (about 800), Satchel, ClientState, ActionBubble; one ProcessReceipt; AnalyticsService only in Services.Analytics; no server CFrame write on NPCs, cart, pony, bunting, bell, lanterns or podium copies |
| Test 3, remotes | 8 RemoteEvents, 7 handlers, 8 literal FireServer call sites (unchanged); Ui_Notify rows 1–28 with the B4 layouts both sides; ContestEntry before Harvest in the group; ContestCeremony FireAllClients; 27 and 28 FireClient; no new remote |
| Test 4, world | C1 rays clear with 2-stud margins from both camera poses; the capture shows the scale and display unobstructed with the podium at the left; podium clearances (3 / 6 / 4 studs); pathfinding Success from the spawn and from Arrival1 to `Podium.ViewMark`; NPCs and trolleys ≥ 4 studs from walk lines; rail lowest point ≥ 6.5 above the aisle; all new parts anchored; inert except the steps |
| Test 5, UI | C4 Names; 5 satchel tabs ≥ 44 px at 844x390 and 667x375, none under the close button; RoundMarker ≥ 44 px; ContestCard inside the banner slot and clear of the move and jump zones at 844x390 and 667x375; plate names truncate, not scale below 14; no TextBox; glyph rules; no Offset sizing on major elements; no invented text in Edit |
| Test 6, tags and config | GrowerPumpkin 3; FairNpc with GrowerIndex on 3; B12 keys present and each read; Content Messages 28, FairGrowers 3, ContestRibbons 4, Lines 10, Text 18, Copy 92; Audio 35 rows all PreloadAsync Success (two new ids in assets.json); Portraits 59 ids all Success |
| Test 7, performance | Showcase(1500), NPCs idling, the cart moving, a full weigh-in with a hop, and one ceremony (`DevContestRoundSeconds` 60): server Heartbeat ≤ 20 ms; client-local parts ≤ 90; continuous emitters ≤ 60/s; confetti bursts ≤ 40 |
| Test 8, boot | no errors or warnings from game scripts; within 2 s ContestStartsAt/EndsAt set and the podium filled by the growers; within 10 s Podium's ShownRound equals PodiumRoundEndsAt and the lanterns' state matches LanternsLit |

**Fresh eyes:** the first 3 minutes must show no contest UI before the first weigh-in. A "Your first weigh-off!" card in the window must read as clear.

---

## Risk Areas

- **Rollback after release:** v99 reads v2 profiles read-only (B7). Mitigation: the D10 drill; the Audience switch and a roll-forward as the undo; restart servers for updates right after Alt+P; stated in Aiden's release ask.
- **The StageService split changes behaviour:** Mitigation: it is step 2 alone, with a parity review, D7, and a weigh-in, shout and idle-display check before any contest code.
- **GardenService register limit:** Mitigation: at most 150 top-level locals after the split; no new top-level local without a reason.
- **The podium blocks the title moment:** Mitigation: the C1 rays and the capture are world-builder acceptance criteria.
- **Growers crowd players off the podium in busy servers:** accepted with 4A. Weights are fixed and published; prizes are small; one Content row can lower them.
- **Paid passes speed growth, so payers reach the growers sooner:** No new monetization, prizes stay small, and every target is reachable without passes (Mabel's 900 lbs: a Jarrahdale in about 4.5 h of growth).
- **The marker crowds the HUD (a fourth element):** it appears only after the first weigh-off, steps aside in moments, and hides on Treats; the bubble clamp (#15).
- **Audio picked by search, not by ear:** the release review is the first ear; Restock and Record takes are the fallbacks.
- **Purse holds collide (moment plus card):** named holders, at most 3.5 s each.
- **A player leaves mid-ceremony:** names are snapshotted at the notify; the grant has already committed.
- **Clock skew or a live-ops round-length change:** `lastRound` stores the end time, so a grant happens once and no change can block grants.
- **The Studio dev attribute reaches live:** an IsStudio guard; preflight checks that no Dev* attribute remains.
- **Module sizes:** WeighIn about 800 after the split, plus the Drop 1 accepted list; the reviewer reads the moment end to end.
- **The Index note names three looks while Jack-o'-Lantern runs to 2026-11-01:** honest; Jack is its own labelled festival column.

## Mobile Checklist

- [x] Every action has a touch path: the marker tap, the card (no input needed), the satchel's fifth tab, and the podium in the world. Nothing new needs a key.
- [x] UI is Scale-based with 44 px targets and text 14 px or larger. The card uses the banner slot, clear of the move and jump zones (Test 5 at 844x390 and 667x375).
- [x] Parts are under budget: 484 planned of 520 (hard limit 1,200); client-local parts 90 or fewer.

## Proposals for Aiden's release review (not gates; no build waits on them)

- Contest coins:
  - 1st half the entry's weight in coins (at least 40);
  - 2nd a third (at least 25);
  - 3rd a fifth (at least 15);
  - everyone else who entered a tenth (at least 10).
  - Examples are in B3.5.
- The marker first appears with the first weigh-off result, not right after the first weigh-in.
- The growers' hay trolleys with their show pumpkins, and the "pumpkin goes to the podium" swap.
- Contest analytics as three custom events instead of onboarding step 7.
- Buglist #12 closed: no pony name tag.
- The two new audio picks, by ear.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 2 release: once every gate passes (reviewer, mirror-gate with schema-guard S2/S3, playtester 8/8, drills D1-D11, computer-player, blind play, fresh eyes), review the before/after board, a ceremony sequence and the contest coin amounts, then press Alt+P in the Giant Pumpkin Weigh-Off Studio session, restart servers for updates in Creator Hub if any server is running, and join and rejoin once (coins, plants and ribbons unchanged). Know before you press: from this release, profiles save as version 2 and the Drop 1 build (v99) can only show them read-only (nothing saves, purchases wait), so the undo after the release is the Audience switch to Private plus a roll-forward fix, not a Version History restore of v99.", "since": "2026-10-12" }

Sources (originality re-check and B6):
- [Grow a Garden Summer Harvest event guide (rblxguide.com)](https://rblxguide.com/games/grow-a-garden/events/summer-harvest-event)
- [Grow A Garden Summer Harvest Event Guide (progameguides.com)](https://progameguides.com/roblox/grow-a-garden-summer-harvest-event-guide/)
- [How to get more points in the Summer Harvest event (esports.gg)](https://esports.gg/news/roblox/how-to-get-more-points-in-grow-a-gardens-summer-harvest-event/)
- [B.C. giant pumpkin weigh-off, 2026-10-03 (CP24)](https://www.cp24.com/news/canada/2026/10/03/oh-my-gourd-bc-giant-pumpkin-weigh-off-comes-down-to-1-pound-difference/)
- [Half Moon Bay weigh-off (CBS News)](https://www.cbsnews.com/sanfrancisco/news/giant-pumpkins-arriving-in-half-moon-bay-hoping-to-take-title-of-worlds-heaviest/)
- [Custom events (LogCustomEvent)](https://create.roblox.com/docs/en-us/production/analytics/custom-events.md)
- [Funnel events (skipped steps auto-complete)](https://create.roblox.com/docs/production/analytics/funnel-events)
- [Analytics event types and limits](https://create.roblox.com/docs/en-us/production/analytics/event-types.md)
- [AnalyticsService reference](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService)

ARCHITECTURE COMPLETE