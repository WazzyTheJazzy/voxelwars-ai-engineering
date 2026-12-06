# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 drop 1 (one-shot folder mode; one blueprint delta) | Studio: not provided | Report path: T-Interactive/games/giant-pumpkin/reports/v2/05-roblox-architect.md
Architecture: T-Interactive/games/giant-pumpkin/architecture.md (v1, read in full; its UI Brief at line 373 is retired) | Task: TYPE B blueprint delta for the live game Giant Pumpkin Weigh-Off (Public since 2026-10-11, universe 10770294697, place 94361761899405, published v39): Drop 1 "Feel, goals and life" of the v2 brief. Keep the v1 economy, data and receipts; rebuild what the player sees, hears and feels; add goals from data already saved; bring the fair to life. Schema stays v1 (no saved field changes). The document is the build contract for experience-designer (build mode), luau-scripter and world-builder.
Task type: B | Genre: Giant Pumpkin, a cosy autumn-fair idle-growth game (one never-stopping giant per patch slot; harvest any time to weigh and sell, or keep it for the record)
HOOK: Your giant pumpkin keeps growing while you're away, so come back and thud it onto the fair scale for a new record.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle 1 (v1, online), re-checked online 2026-10-11 (web search; rblxdb.com returned HTTP 429)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 520 (hard limit 1200; actual before this cycle 276)

## How to read this delta

- **Source of truth:** `architecture-v2.md` is `architecture.md` (v1) plus this document. Where they disagree, this document wins.
- **v1 stays the source for:**
  - the economy: Content.Crops, Mutations shares and multipliers, GiftTiles, SlotPrices and the growth formula;
  - the data: PlayerSchema v1 and PlayerData;
  - receipts and passes;
  - the eight remotes and their validation;
  - the world's coordinates and the v1 build chunks in `world/*.luau`.
- **Retired from v1:**
  - the UI Brief (line 373) as a whole;
  - Signature Moments 1-3;
  - the PLAY-TEST WALKTHROUGH;
  - the Retention lines "First 60 s" and "Visible progress";
  - GardenController and UIAnimations, with the guide cue, toasts, harvest card, shout banner and the four menu buttons;
  - `Balance.Ui` ToastSeconds, HarvestCardSeconds, ShoutSeconds and ComeBackCueSeconds;
  - `Balance.Audio.HarvestChimeId`;
  - the blue and gold stem-rosette rule.
- **No coordinates in this document.**
  - World items are placed relative to named v1 instances, with clearances in studs.
  - UI is specified by job, data source, motion, sound and stable Name.
  - Copy lives in Content rows by key, written in players' words (section B12). Content rows are the only place literal text appears.
- **Aiden's picks (2026-10-11), applied everywhere:**
  - 1A painted fair look;
  - 2A action bubble beside the pumpkin;
  - 3B one satchel with tabs Seeds, Index, Treats and Gift;
  - 4B blend mutations (the crop shows through);
  - the four new store lines;
  - the pass-plot sign hidden until the first weigh-in.

| Input issue | Resolution here |
|---|---|
| Board #1: Yellow and Gold rosettes look the same | Yellow is not used. The ladder is White, Green, Red, Blue, Purple, Gold (A5). |
| Board #2: blend mutations read weakly in the world | A growing pumpkin never carries a mutation. Mutations are rolled at harvest from real age (a v1 kid-safety rule: no pre-harvest reveal or promise), so there is no growing mutated pumpkin to keep particles on. Mutated pumpkins exist in the world only during the scale show (about 7 s). There they keep their mutation FX the whole time, a light where the row has one, and the raised display names the mutation (B5). The owner's weigh-in copy carries the same FX and a banner naming the mutation. |
| Board #3: big pumpkins hide the scale display | The display is raised above a 12-stud show model, and the show model's weight tag is switched off (C3, B5). |
| Board #4: "Slot 3" | The goal reads "New plot: {coins} coins". No plot number is ever shown. |
| Board #5: come-back line promised a Moonlit | The come-back beat names a crop the player has growing, or tomorrow's gift. Never a mutation (A5). |
| Board #6: v1 walkthrough uses Names v2 removes | The walkthrough is rewritten on v2 Names and attributes (E). |
| Spec Q6: ribbon bonus amounts | One coin per pound of the rung: 100, 250, 500, 1,000, 2,000, then 3,000, 4,000 and so on (A5). Aiden may change this at release review. |
| Spec Q7: stem rosette colours | The stem rosette follows the ladder: Gold from 2,000 lbs. The template rosette is rebuilt as a flat pin on the face, which fixes buglist #3. |
| Spec Q8: welcome-back float | In. Ui_Notify `WelcomeBack` (slot, lbs) is sent at join; no saved field. |
| Spec Q9: particles while growing | See board #2: mutations do not exist before harvest. |
| Buglist #2: documentation | Grass is 2048, SeasonalDecor is 75, and a CameraPoint row is added (C5). |
| Buglist #1: latent limited-crop seeds | Unchanged and still latent; no limited crop ships in Drop 1. |

## Core Concept

A cosy autumn fair where each patch plot grows one giant that never stops growing, and every harvest is a public weigh-in on the fair scale. Drop 1 keeps that loop and economy and makes it felt:
- the patch, the stall and the stage become the interface;
- every action answers back with sound and motion;
- a personal-best ribbon ladder and one goal chip give the player something to aim for;
- a host, a stall keeper, fairgoers and a seed cart make the fair alive.

## Originality Check

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Grow a Garden (35B+ visits) | many crops, multi-harvest, weather, pets, paid stealing; seed shop with a restock countdown | One giant per plot, sell-or-keep, weigh-in. Drop 1 adds a personal-best ribbon ladder, and the restock is a cart you can see arriving, not a countdown. | Title, icon and description unchanged from v1 (weigh-off, fair, record) | Fair hub with a scale stage, Records Board and stall keeper; gated patches. Unchanged. |
| Grow a Garden 2 | GAG plus raids, traps and crates | No theft, combat or crates | Unchanged | Unchanged |
| GAG2 Fall Harvest Atlantic event | a forever-growing event crop | One of 7 crops, single harvest | Crop names stay out of title and icon | A whole game of giants |
| Pumpkin Carving Simulator | carving for candy | Growth and weight, no carving | Unchanged | No carving stations |

Verdict: **PASS.** Drop 1 changes no loop, metadata or place structure. A 2026-10-11 web search found no Roblox weigh-off game. The additions (ribbon ladder, visible seed cart, fair host) move further from Grow a Garden's countdown shop.

## Content Label

Minimal. What we will not put in:
- blood or damage (no Health changes anywhere);
- fear (friendly faces with no teeth, warm daylight, a friendly Jack-o'-Lantern);
- a gambling look:
  - no wheels, reels, needles or slot sounds;
  - a mutation shows from the lift, never as a reveal;
  - the count-up runs at a fixed speed to a weight the tag already showed;
  - odds are never shown;
  - no timer or badge near a Robux price;
- romance and crude humour;
- free-form text or drawing:
  - no TextBox anywhere;
  - NPC lines are fixed Content rows shown with Roblox's own `TextChatService:DisplayBubble`;
  - DisplayNames appear only inside fixed templates, as in v1;
- a media feed with rewards.

PolicyService descriptors Aiden declares: **none** (unchanged). Nothing in Drop 1 changes a questionnaire answer.

## Kit Composition

Base: none. Kits do not apply (`T-Interactive/kits/README.md`). Hazards still honoured:
- exactly one ProcessReceipt (MonetizationService.init, untouched);
- no custom chat channel;
- no unauthorized audio (all 26 ids below are ProSoundEffects library assets, 66 of 66 preloaded in this experience on 2026-10-11);
- the store-key trap (`GiantPumpkinPlayer_v1` never renamed);
- the client-grant trap (clients only prompt).

## Retention Design

- **First 60 s (bounce):**
  - The camera starts behind the player inside their own patch with plot 1 middle-right.
  - The host waves at the gate with a bubble line, and a sparkle trail runs to the glowing plot under a floating seed bag.
  - One tap plants; water; ripe at about 40 s; the full weigh-in at about 45-60 s, with a White ribbon, the host's cheer and coins flying into a purse that appears for the first time.
- **Visible progress every 30 s:**
  - tags tick every 5 s;
  - the goal chip's bar moves with growth or coins;
  - grow-step swells;
  - the purse counts up;
  - the seed cart rolls in every 5 minutes;
  - ribbons pop at 100, 250, 500, 1,000 and 2,000 lbs and every 1,000 lbs after that.
- **D1 return reason:**
  - offline growth (8 h cap per absence), shown as "+N lbs while you were away" floats on every pumpkin at join;
  - the come-back beat names the crop that will be huge tomorrow, or tomorrow's gift;
  - a weigh-in after an absence often pops several ribbons;
  - the gift calendar and the Index.
- **Weekly live-ops slot:** unchanged. Saturday 16:00 UTC, one Content.Crops row or a Content.Mutations share change, as a config row.

---

## A. EXPERIENCE FIRST

### A1. Moments with timings

Times are seconds from the trigger. Sound keys are `Balance.Audio.<Key>`, motion tokens are in A3, and VFX keys are `ReplicatedStorage.Assets.Fx.<Name>`.

| Moment | Trigger (data) | What the player gets (s) | Sound | Motion | Number that moves | VFX |
|---|---|---|---|---|---|---|
| Plant | Own slot `Crop` "" → crop within 2 s of the local Plant tap | 0.0: a seed sprite hops from the bag button or bubble to the plot (0.25). 0.25: dirt puff; the proxy pumpkin pops up at its smallest size. 0.5: the bubble switches to Pumpkin mode with Water glowing. | Plant | pop | bag badge −1 | DirtPuff (12) |
| Water | Local Water tap or R; the slot's `WaterReadyAt` rises; `WeightLbs` step within 1.5 s | 0.0: a watering can (tin, or brass with `Pass_BrassCan`) appears beside the pumpkin and tilts (0.4). 0.3: the proxy swells; "+N lbs" floats up from the tag (1.2). The Water button starts its refill ring. | Water | pop, settle | tag weight; FloatLbs | WaterSplash (16) |
| Grow step | Own `WeightLbs` change whose scale step ≥ `Motion.SwellMinStepFraction` | One swell with overshoot (0.3). Smaller steps ease without overshoot. | GrowStep (throttled) | pop | tag weight (server) | none |
| Ripe | Own slot `Ripe` false → true | A glow ring settles into the soil with a halo; a slow sway loop starts; the tag shows the Ripe badge and the tier rosette (server); Weigh glows in the bubble. | Ripe, once | settle, float | — | RipeHalo + Props.GlowRing |
| Weigh-in | `Harvest` notify (A2) | Full about 3.0 s, quick about 1.0 s | A2 | A2 | A2 | A2 |
| Coins | `Coins` rises outside a held moment | The purse pops and counts up (0.6); "+N" floats up and fades. A spend counts down with no sound. | Coins (gains only) | pop, count, settle | purse | none |
| Buy a seed | `Seeds_<id>` +1 within 2 s of a local Buy tap | A packet sprite (the crop portrait) hops from the card to the bag (0.4); the bag wiggles; the card's dots drop by one. The keeper's KeeperThanks line plays once per visit. | Buy | pop, count | dots, bag badge | none |
| Unlock a plot | `SlotUnlocked` (a = slot) | A local copy of the sign lifts and fades (0.4); the glow ring rakes in from the soil edges (0.35); sparkles. The chip shows its done line. | Unlock, then Sparkle at 0.2 | leave, settle | purse count-down | PlotSparkle (20) |
| Claim the gift | `GiftClaimed` (a = tile) | The tile's gift lid hops; coin sprites fly to the purse or seed sprites to the bag (0.5); the tile's check pops. | Claim (+ Coins) | pop | purse or bag | none |
| Goal done | GoalPicker sees the shown goal complete | The chip pops with its done line and a glow for 2 s, then the next goal slides in. | GoalDone | pop, settle | chip bar | none |
| Personal best | `PersonalBest` fact | Inside the full weigh-in at 2.0: the PlaqueBest plaque; the host's HostBest line; fairgoers cheer. | Record + Claps | settle | — | Confetti |
| Fair record | `FairRecord` fact (owner) and `ShoutRecord` (everyone) | The PlaqueRecord plaque in the owner's moment. On every client the stage host says the ShoutRecord line with the DisplayName. The Records Board row updates (server). | Record + Claps (stage) | settle | board row | Confetti |
| Restock (seed cart) | Server time against `NextRestockAt`, plus the `Restock` notify | −60: the cart fades in at the road end and rolls along the fair road. 0: it reaches the stall; the bell rings across the fair; the keeper's KeeperCart line and wave; the counter crates hop and change pictures. An open stall dims for 1.0, then its cards hop in. A rare arrival adds the host's RareRestock line. +8: the cart rolls back and fades out by +38. | CartWheels (spot), Restock (bell) | pop (crates) | stall dots | CartDust |
| Welcome back | `WelcomeBack` (a = slot, b = lbs), played after the arrival | Each of the player's pumpkins floats "+N lbs while you were away" in slot order, 0.4 apart (1.5 each). The host's HostWelcomeBack line plays once. Then the gift pop-up if one is ready. | GoalDone (once) | settle | tags | none |
| Come-back beat | A5 rule | The host appears at the player's gate side, strolls a few studs (6) with the HostComeBack line, then fades. The chip turns to tomorrow. | none | leave, settle | — | none |
| Panel open / close / tap | Any panel or button | Slides in or out | UiOpen, UiClose, UiTap | settle, leave, pop | — | none |

### A2. The weigh-in (the title moment)

**Full version, about 3.0 s.** It is the owner's camera moment. The authoritative state is the server's (B4).

| t (s) | Beat | Sound | Motion / VFX |
|---|---|---|---|
| 0.0 | The owner's proxy lifts out of the soil (`WeighIn.LiftSeconds` 0.3). A mutated pumpkin is already in its blend look with its mutation FX attached: no reveal. The bubble hides and the chip steps aside but keeps its space. | Harvest, plus the mutation's `soundKey` | pop; DirtPuff + LeafBurst |
| 0.0-0.6 | The camera eases to the scale and frames the platform and the raised display, pulled back for bigger pumpkins. The proxy arcs to the platform on the server flight's arc and timing. | — | ease-cam |
| 0.6 | It lands: a bounce and squash (0.25). Dust. Every fairgoer within `Npc.WatchRadiusStuds` turns to the scale. | WeighThud | pop; ScaleDust (20) |
| 0.9-1.9 | The owner's ScaleCount overlay on the display counts from 0 to the weight at a fixed speed, with no pause before the last digit. | WeighTick: up to 12 ticks, speed rising 0.9 → 1.15 | count |
| 2.0 | The tier ribbon is pinned on the pumpkin (White below 100). Confetti, 40 bits at most. For each new rung, a ribbon banner; further rungs follow 0.33 apart, at most 5 shown, then a "+N more ribbons" line. The plaque (personal best or fair record), the card banner (mutation, row complete or new card) and the host's line (first pumpkin, ribbon or best) play here. | Ribbon (+ Record + Claps for a best or record) | pop, settle; Confetti |
| 2.4 | Coin sprites fly from the scale to the purse (0.5, 8 sprites). The purse is released and counts up to `Coins`. | Coins | count |
| 3.0 | The camera eases back to the player and the chip slides in with the next goal. The proxy copy is removed and the server's show model reappears locally. | — | ease-cam, settle |

Rules:
- **Full or quick.** Full when the harvest's fact group (B3) holds any of RibbonEarned, PersonalBest, FairRecord, IndexNew, FirstWeighIn or RowComplete, or the mutation index d > 0. Otherwise quick.
  - These facts cover every v1 spec trigger: first weigh-in, first of a crop (a new plain card), a new rung, a personal best, a fair record, a new Index card and any mutation.
  - FairRecord is narrowed to a new server record of at least `Shouts.RecordMinLbs` (500), the same rule as the server-wide host announcement. In a solo server, every board-improving harvest would otherwise be full.
- **Quick version, about 1.0 s.** The camera stays with the player. The proxy pops (0.3) and arcs toward the stage, fading at 0.7. A stamp over the plot shows the weight and the mini tier rosette (pop, 1.0). Coins fly to the purse. Sounds: Harvest, then Coins.
- **Skip.** During a full moment a tap anywhere (SkipButton) pops the remaining ribbons at once, flies the coins and returns. The skip hint shows only when `PumpkinsSold` is 2 to 4, never on the first.
- **Several harvests in a row.**
  - A full moment is never interrupted. A queue holds at most `WeighIn.QueueMax` (2).
  - Quick moments waiting behind a full one play as stamps after the return, 0.2 apart; their coins join the purse count.
  - A second notable harvest plays full after the first. Past the queue, harvests play quick.
- **Card banner priority.** Mutation, then row complete, then new card. On the first weigh-in the plain card banner is suppressed and the host's first-pumpkin line carries the moment.
- **Other players** see the server's show model fly (0.6) and land, the display name the owner, the crop and mutation, and the weight, plus the dust and claps (every client plays them at the model's `LandAt`). Their fairgoers turn too. Only the owner's camera moves.
- **Moment lock.** While a full moment runs, and for 0.5 s after it, nothing else starts: no gift pop-up, come-back beat, notice card, host greeting or bubble.

### A3. The feedback kit

**Sound.** One `Balance.Audio` row per key, all ProSoundEffects (Roblox licensed library), picked from the 66 verified ids.

| Key | id | Use | Volume | Speed | Trim (regionEnd s; 0 = whole) | Note |
|---|---|---|---|---|---|---|
| UiTap | 9120917813 | every button press | 0.35 | 1 | 0 (0.6 s take) | pitch jitter ±4% so taps never machine-gun |
| UiOpen | 9119195254 | panel in | 0.35 | 1 | 0.5 | book slide |
| UiClose | 9119196006 | panel out | 0.25 | 0.85 | 0.45 | softer than UiOpen |
| Plant | 9114083746 | plant | 0.5 | 1 | 0.6 | soil throw |
| Water | 9120566187 | water | 0.5 | 1 | 0 | can slosh |
| GrowStep | 9120548220 | grow-step swell | 0.15 | 1 | 0 | one drip; jitter; throttled |
| Ripe | 9117042092 | turns ripe | 0.45 | 1 | 1.4 | music box. If it holds more than two notes, trim further or use 9116224467. |
| Harvest | 9119669074 | the lift | 0.55 | 1 | 0.6 | hollow pop |
| WeighThud | 9126267420 | the landing | 0.6 | 0.8 | 0 | heavier at 0.8 |
| WeighTick | 9119717523 | count-up tick | 0.25 | 0.9 → 1.15 | 0 | 12 ticks at most |
| Ribbon | 9126073318 | ribbon pop | 0.45 | 1 | 1.0 | bell ding |
| Record | 9119447936 | personal best or record | 0.45 | 1 | 3.0 | bell-tree flourish |
| Claps | 9113137529 | claps at the stage after each landing (min gap 4 s) and with Record | 0.25 | 1 | 2.0 | plain applause, 3D at the stage |
| Coins | 9113849492 | coins land in the purse | 0.4 | 1 | 0.8 | jingle, no register sound |
| Buy | 9125724242 | seed bought | 0.45 | 1 | 0.5 | paper bag; the trim cuts the hard tail |
| Unlock | 9113283950 | plot opened | 0.45 | 1 | 1.0 | gate latch |
| Claim | 9125723704 | gift unwrapped | 0.45 | 1 | 0 | paper unfold |
| Restock | 9125485591 | cart arrives | 0.5 | 1 | 1.5 | desk bell, 3D at the stall, heard across the fair |
| Sparkle | 9116394545 | Golden; unlock layer | 0.4 | 1 | 1.2 | soft chimes |
| GoalDone | 9116394545 | goal done; welcome back | 0.3 | 1 | 0.5 | same take, short |
| Moon | 9116394876 | Moonlit | 0.35 | 0.85 | 1.2 | airy shimmer |
| Frost | 9120296573 | Frosted | 0.4 | 1 | 1.2 | twinkles |
| Jack | 9116224467 | Jack-o'-Lantern | 0.4 | 0.7 | 1.6 | warm low ring |
| AmbientBirds | 9112831708 | bed, everywhere, 2D | 0.25 | 1 | 0, looped | includes a light breeze, so no separate wind bed |
| AmbientCrowd | 9112766543 | spot 1, 3D at the stage | 0.3 | 1 | 0, looped | baseball crowd: drop it if an announcer is heard (Risk Areas) |
| CartWheels | 9120872067 | spot 2, 3D on the cart while it moves | 0.35 | 1 | 0, looped | wooden cart |

**Motion tokens** (`Balance.Motion`):

| Token | Duration | Easing | Notes |
|---|---|---|---|
| pop | 0.18 s | Back Out | |
| settle | 0.35 s | Quad Out | |
| leave | 0.2 s | Quad In | |
| count | 0.6-1.2 s | Quad Out | |
| float | 2.5 s | Sine InOut, loop | under 6% scale, sway ±2° |
| ease-cam | 0.6 s | Sine InOut | |

Nothing flashes faster than 3 times a second.

**VFX templates.** Each is an Attachment holding emitters with `Enabled = false`, pooled and fired with `:Emit`, at most 40 per burst. Each template also carries a continuous Rate of 10 or less for its "on" use.

| Key | Use |
|---|---|
| DirtPuff | plant, lift |
| WaterSplash | water |
| LeafBurst | lift |
| ScaleDust | landing |
| Confetti | weigh-in (palette paper bits) |
| GoldSparkle | Golden |
| FrostFlecks | Frosted |
| MoonMotes | Moonlit |
| JackGlow | Jack-o'-Lantern |
| RipeHalo | ripe |
| PlotSparkle | affordable sign; unlock |
| TrailSparkle | on trail dots |
| CartDust | cart wheels |
| DriftLeaves | ambient, on LeafSource parts |

**Feedback per action:**

| Action | Sound | Motion | Number | VFX |
|---|---|---|---|---|
| Tap any button | UiTap | pop (press scale) | — | — |
| Plant | Plant | pop | bag badge | DirtPuff |
| Water | Water | pop, settle | tag weight, FloatLbs | WaterSplash |
| Grow step (own, visible) | GrowStep | pop (swell) | tag | — |
| Ripe | Ripe | settle, float | — | RipeHalo, GlowRing |
| Weigh (full) | Harvest, WeighThud, WeighTick, Ribbon, Coins | ease-cam, pop, count | display count, purse | DirtPuff, LeafBurst, ScaleDust, Confetti |
| Weigh (quick) | Harvest, Coins | pop | stamp, purse | DirtPuff |
| Mutation | Sparkle / Frost / Moon / Jack | — | banner multiplier | GoldSparkle / FrostFlecks / MoonMotes / JackGlow |
| Coins gained | Coins | pop, count | purse | — |
| Buy seed | Buy | pop | dots, bag | — |
| Unlock plot | Unlock + Sparkle | leave, settle | purse | PlotSparkle |
| Claim gift | Claim (+ Coins) | pop | purse or bag | — |
| Goal done | GoalDone | pop, settle | chip | — |
| Open / close panel | UiOpen / UiClose | settle / leave | — | — |
| Restock | Restock, CartWheels | pop (crates) | dots | CartDust |
| Welcome back | GoalDone | settle | floats | — |

### A4. The first session (no instruction text anywhere)

| When | What the world shows | What the player knows without reading |
|---|---|---|
| 0 s | **Spawn view:** the camera is behind the player inside their patch, with plot 1 middle-right. The host stands at the gate side and waves, with the HostWelcome bubble. A sparkle trail runs from the player's feet to plot 1, which glows under a floating seed bag. The chip shows the first-ribbon goal with the White rosette. There is no purse yet. The bag button glows with a badge of 1. | That plot is mine and it wants a seed. |
| about 10 s | Walking up opens the bubble with Plant (the seed's portrait). One tap, or E, plants at once because there is one seed kind. The Plant moment plays. The bubble shows Water glowing. | Water next. |
| about 15-30 s | The Water moment: "+N lbs" floats and the tag bar jumps. The host's greeting has ended and she is back on the stage. | It grows because of me. |
| about 40 s | The Ripe moment. Weigh glows. | Weigh it. |
| about 45-60 s | The first weigh-in, full: about 49 lbs (no passes), a White ribbon, the host's first-pumpkin line on the stage, and the purse appearing with +49. Back home the chip reads "Next ribbon: 100 lbs" and a trail leads to the stall. | I can grow a bigger one; seeds are at the stall. |
| about 60-90 s | The keeper waves as the player nears. The stall opens by itself once, on arrival, for onboarding step 3. The player taps the Patch Pumpkin card's price and the packet hops into the bag. A trail leads back to the glowing plot; replant. TutorialStep goes 5 → 6. | |
| about 2 min | Once the session is past 60 s, the first weigh-in is done and the player has been idle for 3 s with no moment running, the satchel opens itself on the Gift tab (Day 1). | A gift every day. |
| about 4 min | The 4th harvest is always Golden (v1): the full weigh-in with the Golden Lumina-style banner and a new Index card. | Mutations are special. |
| about 5-7 min | Coins reach 300. The next plot's sign glows and sparkles; the chip reads "New plot: 300 coins" at 100%. Tapping the chip draws a trail to the sign. The bubble at the sign offers New plot. | A goal I can reach now. |
| about 8-10 min | The come-back beat (A5). | It grows while I'm away; tomorrow pays. |
| End of session | Leaving needs nothing; offline growth is credited at the next join. | |
| Next visit | Welcome back: "+N lbs while you were away" on every pumpkin, the host's welcome-back line, the chip near full, one weigh-in popping several ribbons, and the next gift's pop-up. | Coming back pays. |

### A5. Goal logic (the goal chip)

**The ribbon ladder.** Rows are in `Content.Ribbons`; the maths is in `ReplicatedStorage.Shared.RibbonLadder`.

| Ribbon | Earned at | First-time bonus |
|---|---|---|
| White | every weigh-in (not a rung) | none |
| Green | 100 lbs | +100 coins |
| Red | 250 lbs | +250 coins |
| Blue | 500 lbs | +500 coins |
| Purple | 1,000 lbs | +1,000 coins |
| Gold | 2,000 lbs, then every +1,000 (3,000, 4,000 and so on) | +rung lbs (2,000, then 3,000, 4,000 and so on) |

- **Bonus rule.** The bonus is the rung's lbs × `Ribbons.CoinsPerRungLb` (1). One rule a player can say: "a ribbon pays its weight in coins."
- **Why the amounts are defensible.** Green's +100 roughly doubles a 100-lb Patch harvest and shortens the walk to plot 2 (300 coins). From Blue up, the bonus is 2-5% of the sale it rides on (a 500-lb Jarrahdale sells for 10,000). The economy moves less than 3,850 coins for the five base rungs. The ribbon is the reward; the coins are a thank-you.
- **Gold repeats every 1,000 lbs past 2,000**, so the chip always has a next ribbon. Pumpkins grow without limit (an Atlantic past 14,000 lbs after a month of daily visits).
- **Grant.** Each rung pays once, on the harvest that first crosses it, inside the same profile update as the record (B2). Because `records.heaviestLbs` only rises, nothing pays twice.
- **Rungs passed before Drop 1** show as earned on the client (every rung at or below `Heaviest`) and never pay; a catch-up would need a saved flag.

**Goal candidates.** All come from attributes the server already publishes.

| Kind | Exists when | Progress (0..1) | Words (Copy key) | Picture |
|---|---|---|---|---|
| FirstRibbon | `PumpkinsSold` = 0. It is then the only candidate. | none (no bar) | GoalFirstRibbon | Rosette_White |
| Ribbon | always after the first weigh-in. The target is `RibbonLadder.nextAbove(Heaviest)`. | the heaviest own growing pumpkin's `WeightLbs`, or `Heaviest` if none is growing, divided by the rung lbs | GoalRibbon | the target rung's rosette |
| Plot | a locked bought plot remains: the first own slot 2..4 whose `Unlocked` is false, in order. Never the pass plot. | `Coins` / SlotPrices[slot] | GoalPlot | Pass_ExtraSlot (the plot render) |
| Index | some row (7 crops × the 4 Index columns; the festival column is excluded) has 1 to 3 cards found | found / 4 for the best row: most found, then the higher-rarity crop, then the lower Crops index. The missing card named is the first empty column in `Balance.Index.Columns` order. | GoalIndexLook or GoalIndexPlain | the missing card's blend portrait |
| ComeBack | set by the come-back beat | none | GoalBackCrop, GoalBackCoins, GoalBackSeeds, GoalBackSeed or GoalGiftWaiting | crop portrait or GiftBox |

**Which goal shows.**
- The highest progress wins; ties go Ribbon, then Plot, then Index.
- A shown goal holds at least `Goals.HoldSeconds` (60) unless it completes or another candidate reaches 100%.
- No flip-flopping on every tick: the picker re-evaluates once per server second and when an attribute it reads changes.

> **Game Master decision, 2026-10-12 (fresh eyes FAIL, reports/v2/25).** A context-free reviewer of a new player's first
> three minutes lost the next goal at the replant: the Ribbon bar dropped to the new sprout's weight (7 of 100 lbs), the
> Index row's 1 of 4 won, and the chip asked for a "Frosted Patch Pumpkin", a look rolled at random at the weigh-in that a
> player cannot aim for. The chip then changed four times in three minutes. Two rules, both in GoalPicker, both tunable:
> - **An Index row counts from `Goals.IndexMinFound` (2) cards found**, not 1. A new player (only the Plain card) never
>   sees a look goal; once a special look has dropped (the guaranteed Golden comes on an early harvest), the row is a real
>   collection goal.
> - **A challenger replaces the shown, unfinished goal only when its progress is ahead by `Goals.SwitchMargin` (0.2)**,
>   after the hold, and still at once when the shown goal is done or the challenger reaches 100%. The Ribbon goal stays
>   up while its new pumpkin grows; the Plot goal takes over only when clearly closer.
> - **Ruling on re-review 27 #1 (Game Master, 2026-10-12): the sentence stands.** A Ribbon goal competes with its
>   standing, max(growing, Heaviest) / rung, the best the player has reached toward the rung; its bar still draws the
>   growing pumpkin. So the guaranteed Golden (the 4th harvest, which gives a row its second card) cannot hand the chip
>   to a look goal at the next replant, and Plot needs a 0.2 lead over the Ribbon's standing (in practice it shows at
>   100%, "New plot: 300 coins" as A3 has it). Accepted: after a done line the re-pick takes the highest standing with no
>   margin, so a player who has seen a special look may get "<look> <crop> for your Index" after a ribbon; that row is a
>   real collection by then.
> - **SwitchMargin 0.23 (Game Master, 2026-10-12, re-review 29 q3).** At 0.2 a player with no Growth pass who never waters
>   and weighs at minimum ripeness (Heaviest 28-30 lbs, standing 0.28-0.30) would see the Golden's 2-card row (0.50) take
>   the chip at the Golden harvest. Harvest 1 is always the free Patch seed, so Heaviest is at least 28 and such a row
>   leads by at most 0.22; 0.23 keeps Ribbon for that player. Side effects: Plot shows against a 0.70 Ribbon from 279/300
>   (was 270/300), and after Green, Ribbon:250 takes the chip back at 183 lbs (was 176).

> **Game Master decision, 2026-10-12 (fresh eyes run 2 FAIL on B, reports/v2/30; fix round 6).** The chip no longer
> churns: run 1's finding is gone. But the first goal broke its promise. "Your first ribbon" said nothing about what earns
> it and drew no bar, and the White ribbon that the first weigh-in earns was never announced: the moment pinned a White
> rosette at the scale with no banner, and FirstRibbon had no done line. So "Next ribbon: 100 lbs" read as if the player
> had missed a ribbon. A plot the player could afford gave no cue where it was, and its pale bar read as empty. Four
> changes, all client-side (no remote, no saved field, no server change):
> - **FirstRibbon says what earns it.** GoalFirstRibbon reads "Weigh your first pumpkin" (picture Rosette_White as
>   before). It draws a bar: the ripeness of the own planted pumpkin closest to ripe (the slot's `RipePct` / 100; empty
>   with nothing planted, full when ripe), so a full bar and a lit Weigh button say the same thing.
> - **The first weigh-in announces the White ribbon.** When the moment's weigh is the player's first and crosses no rung,
>   the RibbonBanner shows at `WeighIn.RibbonAtSeconds` with the White rosette, RibbonFirst ("First ribbon!") and
>   RibbonFirstDetail ("White · first weigh-in"), and the Ribbon sound. A first weigh-in that crosses a rung
>   shows the rung banners as before. The host's FirstWeighIn line is unchanged.
> - **FirstRibbon has a done line.** Done when `PumpkinsSold` ≥ 1, with DoneRibbon and the tier of `Heaviest`
>   (`RibbonLadder.tierFor`; White below 100 lbs, so "White ribbon earned!"). Like every done line it waits for the
>   moment to end, shows for `Goals.DoneShowSeconds`, then the picker re-picks. "Next ribbon: 100 lbs" is then true.
> - **An affordable plot shows the way, once.** When the shown goal is Plot and its progress reaches 1, the chip's own tap
>   trail (to that plot's PriceSign, as the tap table says) is drawn by itself once per plot per session, when no moment
>   or panel is open. The Plot bar takes a deeper gold that reads as full against the chip's track (at least 3:1 contrast
>   with the track colour).
>
> The candidate row for FirstRibbon is then: exists when `PumpkinsSold` = 0; progress = ripeness as above; GoalFirstRibbon;
> Rosette_White. The done-line table gains: FirstRibbon, done when `PumpkinsSold` ≥ 1, DoneRibbon (tier of Heaviest).
>
> Built (fix round 6, reports/v2/31) and settled by the Game Master the same day (round 6b):
> - **Contrast is measured against the track as drawn**: `GoalChip.Progress` is #4a2e1a at 0.78 transparency over the
>   Face #f3e3c3, which composites to #cebb9e. The old Plot gold #e2c25a was 1.08:1 there (why it read as empty).
>   PLOT_BAR is #7a5a10 (3.41:1). The FirstRibbon ripeness bar does not take the weight tag's pale gold (also 1.08:1); it
>   is a burnt pumpkin orange, #a8480c (3.1:1).
> - **Hud draws a bar for FirstRibbon too** (it drew bars only for Ribbon and Plot), and a running fill tween is cancelled
>   before a new size is set, so a goal that replaces another within the count tween shows its own bar length (the Plot
>   goal at 100% had drawn 74%).
> - Accepted from the scripter: a skip on the first weigh-in still shows "First ribbon!" if it is not up yet; the
>   automatic plot trail never replaces a trail already drawn (a Find seeds or onboarding trail) and waits for it to end;
>   Trail lays dots out from the template's size, so a dot mid-pop keeps its height.
> - **Re-review 6 (reports/v2/33), fix round 7.** The picker waits until `PumpkinsSold` is published, not only for
>   DataState Ready: on a live server markReady comes before GardenService.onJoin publishes the profile (the pass checks
>   yield between them), and in that gap a returning player would get FirstRibbon and then a false "<tier> ribbon
>   earned!". And the Gold rungs' bar takes PLOT_BAR #7a5a10 (Gold's own #f2c230 is 1.12:1 on the drawn track); Green,
>   Red, Blue and Purple keep the rung colour, which reads by hue (fresh eyes read the green bar).

**Done lines.**

| Goal | Done when | Copy key |
|---|---|---|
| Ribbon | `Heaviest` ≥ the rung | DoneRibbon |
| Plot | the slot's `Unlocked` turns true | DonePlot |
| Index | the named `Idx_<crop>_<column>` > 0 | DoneCard or DoneCardPlain; when the RowComplete notify arrives, DoneRow with its coins |

The done line shows for `Goals.DoneShowSeconds` (2) with a pop and GoalDone, then the picker re-picks with no hold.

**Tapping the chip.**

| Goal | Tap does |
|---|---|
| Ribbon | Trail to the own pumpkin closest to the rung (its PromptAnchor). With none growing: to an empty plot, or to the stall if the bag is empty. |
| Plot | Trail to that plot's PriceSign. |
| Index | Opens the satchel on Index with the row highlighted (3B). |
| FirstRibbon | Trail to the current onboarding target (plot 1, the ripe pumpkin or the stall). |
| ComeBack | Opens the satchel on Gift. |

**The come-back beat.**
- **When.** Once per session, when all of these hold:
  - the session is at least `Goals.ComeBackSessionSeconds` (480 s) old;
  - every unlocked own plot has a crop;
  - no own pumpkin is ripe;
  - no moment or panel is open;
  - the player is in their own patch (within 40 studs of their ArrivalPoint).
- **What.** The host's local stroll with the HostComeBack line. The chip turns to:
  - GoalBackCrop naming the rarest moon crop the player has growing ("Your {crop} will be huge by tomorrow");
  - otherwise tomorrow's gift: tile `GiftTile % 7 + 1` from `Content.GiftTiles` (coins or seeds wording), when `GiftReady` is false;
  - otherwise GoalGiftWaiting.
- **Never a mutation.** Mutations are rolled at harvest.
- **Lifetime.** The come-back chip holds until the next plant or harvest.

### A6. Progression arc

| Stage | What carries the player |
|---|---|
| Minute 0-1 | Plot 1, Patch Pumpkin, the first weigh-in and the White ribbon (v1 loop, v2 feel) |
| Minutes 1-10 | The stall and its cart, Sugar Pie and Lumina, Green at 100 lbs, plot 2 at 300, the Golden 4th harvest, the first Index cards, the Day 1 gift |
| Days 1-3 | Welcome-back floats, Red (250) and Blue (500), plot 3 at 3,000, moon seeds overnight, gift days 2-4 |
| Week 1 and later | Purple (1,000) and Gold (2,000), plot 4 at 50,000, Index rows complete (5× seed bonus), Gold every +1,000 lbs |
| Drop 2 | The weigh-off contest rounds and contest ribbons as a collection (F) |

The arc escalates (bigger rungs, rarer crops, bigger plots); it does not repeat.

### A7. World life

**People: 6 R15 NPCs**, a server static build that clients animate locally.

| Who | Home (relational) | Behaviour |
|---|---|---|
| Host (boater hat, red waistcoat via torso colour, friendly default face) | On the WeighStage deck, beside the ScalePlatform at its plaza-side corner away from the RecordsBoard, facing the plaza. Never on the platform. | Idle. Greets newcomers at their gate (a local beat). Speaks the first-pumpkin, ribbon and best lines in the owner's moment. Speaks every Shout* and RareRestock line on every client. Strolls for the come-back beat and greets on return. |
| Stall keeper (straw hat, green apron) | Behind the SeedStall counter, centred, facing the plaza | Idle. Waves when the local player comes within `Npc.WaveStuds` (minimum gap 20 s). KeeperHello once per visit, KeeperCart at each arrival, KeeperThanks after a buy (once per visit). |
| Fairgoers 1-4 (autumn hats or scarves) | Two in front of the stage on either side of the steps; one in front of the RecordsBoard; one in the square near the scarecrow. Each at least 4 studs from every walk line (spawn to path mouths, stall front, stage steps). | Idle with offset phases. Turn to watch every landing within 45 studs for 4 s. Cheer (emote) on a best or record. No pathfinding. |

- Lines come from Content rows, shown on the NPC's Head via `TextChatService:DisplayBubble`. That call is client-only, needs `BubbleChatConfiguration.Enabled` (default true), and works on NPCs by passing a part such as the Head.
- Each NPC speaks at most once per `Npc.LineGapSeconds` (6). DisplayNames appear only inside the Shout* templates.
- Names (Aiden may change them at release): host **Hattie Marrow**, keeper **Pip Furrow**, the cart pony **Turnip**. They are shown on the NPC's own name tag within 40 studs. (Drop 1 as built: the host and the keeper show their names; the pony has no name tag yet, so Turnip is not shown: buglist #12, playtester 20 #4.)

**Sound.** One bed (AmbientBirds) and two spots (AmbientCrowd at the stage; CartWheels on the moving cart). Claps play at the stage after each landing.

**Motion.**
- Both bunting lines sway ±1° on a float loop (2 objects).
- DriftLeaves runs on 3 LeafSource parts.
- The 18 lantern PointLights breathe (Brightness ±0.15 over 3 s, phases offset).

**Unclaimed patches.**
- Each shows its FreeDecor: three show pumpkins on plots 1-3, a scarecrow, a hay bale, and the owner sign reading "Free patch" over "for the next grower".
- No price signs are shown.
- The decor leaves the moment the patch is claimed and returns when it is freed.

**Owned patches.**
- Only the next plot to buy shows a sign ("New plot" and its coin price), facing the gate. It glows and sparkles for the owner once affordable.
- Other locked bought plots show tidy raked soil with no sign and no stakes.
- The pass plot (plot 5) shows its brass sign with the plot picture only after the owner's first weigh-in, and only while the pass is not owned. Tapping it opens the Treats card.

**Seed cart.** A voxel cart pulled by Turnip the pony.
- The position is a pure function of `workspace:GetServerTimeNow()` and the replicated `NextRestockAt`, so every player sees the same cart.
- Phases: approach 60 s along the route, unload 8 s at the stall, leave 30 s back down the route. It is hidden otherwise.

**Spawn view.** The camera is set once, on arrival, from the patch's SpawnCameraMark (C4).

**Sparkle trail.**
- Pooled dots lie on a client-computed path to a target instance.
- It is used for onboarding steps 0, 3 and 4, for chip taps, and by the bag's Find seeds action.
- It hides on arrival within 8 studs or when the target changes.

### A8. Core loop

The v1 loop, with the feel and the server check at each step.

| Step | Server check (v1, unchanged) | Feel (v2) |
|---|---|---|
| Buy a seed | `Shop_BuySeed`: stock, per-window limit, coins | The cart brought it; the packet hops into the bag |
| Plant | `Garden_Plant`: own unlocked empty slot, seed held, reach | The seed hops, a puff, a sprout pops up |
| Grow | 5 s server tick and offline credit at join (8 h cap per absence) | Swells, the chip bar moves, welcome-back floats |
| Water / Boost | 60 s cooldown / a token, at most 3 per planting | A splash, "+N lbs", the refill ring |
| Weigh | `Garden_Harvest`: ripe | The camera eases to the scale, the count-up, the ribbon, coins into the purse |
| Spend | — | On seeds, plots, Index rows and the record |

Feelings: anticipation, the thud and the number, pride, and the sell-or-keep choice ("Next ribbon: 250 lbs").

### Signature Moments

1. **The first weigh-in (about 45-60 s).**
   - Trigger: `Garden_Harvest` with the FirstWeighIn fact.
   - What happens: the full A2 sequence; the White ribbon pinned on the pumpkin; the host's first-pumpkin line; the purse appears with +N. Lasts 3 s.
   - Aftermath: the chip reads "Next ribbon: 100 lbs" and a trail leads to the stall.
   - Builders: world-builder (raised display, WeighCameraMark), experience-designer (MomentGui.WeighIn, ScaleCount, RibbonPin, FX), luau-scripter (WeighIn, server facts).
2. **The cart arrives.**
   - Trigger: server time and NextRestockAt (every 5 min, the same on every server).
   - What happens: the cart rolls past the west patches, the bell rings across the fair, the keeper calls it in and the crates hop with new pictures. A rare arrival gets the host's line.
   - Aftermath: the cart leaves; the stall cards refresh.
   - Builders: world-builder (cart, pony, route, crates), luau-scripter (SeedCart, Stall, FairLife).
3. **The next day.**
   - Trigger: join after an absence of 300 s or more.
   - What happens: every pumpkin floats its overnight gain; the host welcomes the player back; a weigh-in pops several ribbons in a row; the gift pops.
   - Builders: luau-scripter (GardenService welcome-back, PatchView, WeighIn).

---

## B. SYSTEMS

### B1. Authority map

| Server decides (authoritative) | Client presents (never decides) |
|---|---|
| growth, ripeness, weight, mutation (at harvest, from real age), sale coins, ribbon rungs and bonuses, Index, row rewards, records, board, shouts, stock, prices, gift, slots, passes, receipts, tutorial step, sign visibility and text, free-patch decor, the show model and display text, analytics | camera, proxies (own pumpkins), sway and swell, the bubble, trails, the count-up overlay, ribbon pins, banners, confetti, coin flights, NPC animation, lines and local strolls, cart motion (from server time), crate pictures (from replicated stock), tag per-viewer bits, sounds |

- The client sends only the v1 intents and indexes.
- No new remote. Every new server→client message is an appended `Content.Messages` row on `Ui_Notify`, or an attribute.
- No server script writes the CFrame of an NPC, the cart, the pony or a bunting line. Clients move them locally (reviewer check).

### B2. The ribbon ladder grant (GardenService.onHarvest)

Inside the **same** `PlayerData.update` mutator as the sale and the record. The outcome upvalues reset at the mutator's top, as v1 does.

```lua
-- reset at mutator top: earnedRungs = {}; ribbonCoins = 0; previousHeaviest = 0; newCard = false; firstWeighIn = false
local records = draft.records
previousHeaviest = records.heaviestLbs
draft.coins += coins                       -- v1 sale
records.harvests += 1; records.coinsEarned += coins   -- v1; ribbon and row coins never count as coinsEarned
if lbs > previousHeaviest then
	records.heaviestLbs = lbs; records.heaviestCrop = crop.id; records.heaviestMutation = mutationId  -- v1
	for _, rung in RibbonLadder.crossed(previousHeaviest, lbs) do -- ascending; previous < rung.lbs <= lbs
		table.insert(earnedRungs, rung) -- { ordinal, lbs, ribbonId, bonus }
		ribbonCoins += rung.bonus       -- whole: rung.lbs * Balance.Ribbons.CoinsPerRungLb
	end
	draft.coins += ribbonCoins
end
newCard = (draft.index[cellKey] or 0) <= 0
draft.index[cellKey] = math.max(draft.index[cellKey] or 0, lbs)   -- v1
firstWeighIn = records.harvests == 1
-- v1 continues unchanged: goldenDone, row reward, slot clear, tutorial step 1|2 -> 3
```

RibbonLadder (pure; requires Balance and Content):

| Function | Returns |
|---|---|
| `rungAt(ordinal)` | ordinals 1..5 are the base rungs (Green..Gold); ordinal 5 + k is Gold at 2,000 + k × `Ribbons.GoldRepeatLbs` |
| `tierFor(lbs)` | the highest rung reached, White below 100 |
| `nextAbove(lbs)` | the lowest rung above lbs |
| `crossed(old, new)` | all rungs with old < lbs ≤ new, at most `Ribbons.MaxRungsPerHarvest` (40). The repeat loop starts at the first repeat above `old`, so it never iterates past rungs already passed. |
| `bonusFor(lbs)` | whole coins |

- Properties: paid exactly once per rung per profile, with no new saved field. Rungs at or below a pre-Drop-1 record are never paid. A reconcile-clean draft holds only whole numbers.
- Edge cases:
  - a first harvest above 100 pays Green;
  - a jump across several rungs pays each in one update;
  - an Unsaved session cannot harvest;
  - beyond 40 rungs in one harvest, the rest are passed unpaid (about 37,000 lbs from 0 in one harvest, impossible in practice).

### B3. How events reach the client

**Ui_Notify layout is unchanged:** `(messageIndex, a?, b?, c?, d?, displayName?)`. Numbers only, plus a string only for Shout*. The client validates exactly as v1's onNotify did.

**Seven rows are appended** (indexes 18-24; shipped rows are never reordered or removed).

| # | id | Layout | Sent by | Presenter (client) |
|---|---|---|---|---|
| 18 | WeighSlot | a = slot index | GardenService, first in every harvest group | WeighIn: which proxy lifts |
| 19 | RibbonEarned | a = rung ordinal, b = rung lbs, c = bonus coins | one per crossed rung, ascending | WeighIn ribbon pops and banner; chip done |
| 20 | PersonalBest | b = lbs (only when the previous record was above 0) | harvest | WeighIn plaque; HostBest |
| 21 | FairRecord | a = 1, b = lbs (when the shout rule picks ShoutRecord) | harvest | WeighIn plaque |
| 22 | IndexNew | a = crop index, d = mutation index (0 = plain) | when the cell was 0 | WeighIn card banner; Satchel Index highlight; chip done |
| 23 | FirstWeighIn | b = lbs | when `records.harvests` = 1 | WeighIn; host line (this row's text) |
| 24 | WelcomeBack | a = slot index, b = gained lbs | GardenService.onJoin | PatchView floats; HostWelcomeBack |

**Harvest group order.** All sent in one server call with no yield, in this order:
1. WeighSlot
2. RibbonEarned (×n)
3. PersonalBest
4. FairRecord
5. IndexNew
6. FirstWeighIn
7. RowComplete
8. **Harvest** (a = crop, b = lbs, c = sale coins, d = mutation), always last

The client buffers the facts and the Harvest message closes the group. Facts older than `WeighIn.FactMaxAgeSeconds` (1) are dropped. RowComplete moves from after Harvest (v1) to before it.

**Every existing row** and its v2 presenter (texts change in B12; layouts unchanged):

| # | id | v2 presenter |
|---|---|---|
| 1 | NotSaved | NoticeCard |
| 2 | Restock | cart arrival beat |
| 3 | RareRestock | host line |
| 4 | Harvest | closes the group; starts the moment |
| 5 | FreeSeed | bag pop |
| 6 | GiftClaimed | claim animation |
| 7 | RowComplete | fact |
| 8 | SlotUnlocked | unlock animation and chip |
| 9 | PurchaseThanks | NoticeCard with the product portrait; purse or bag beat |
| 10 | PassActive | NoticeCard; plot-5 unlock for ExtraSlot |
| 11 | TutorialDone | none (analytics and tests) |
| 12 | ComeBack | never sent; row kept |
| 13-16 | Shout* | stage host bubble on every client |
| 17 | PatchWaiting | WaitingCard |

**Attributes.** All v1 player, slot, patch and ReplicatedStorage attributes are unchanged. New, written by the server on `Workspace.Runtime.ScaleShow.Show_<UserId>`:

| Attribute | Type | Meaning |
|---|---|---|
| OwnerUserId | number | |
| CropIndex | number | |
| MutationIndex | number | 0 = none |
| Lbs | number | |
| LandAt | number | `workspace:GetServerTimeNow()` + `Visual.FlightSeconds` |

Every client plays dust, claps and fairgoer watching from these, so other players see the same landing.

**Client-written test hooks.** These are local attributes, never read by gameplay, used only for tests (principle 9).

| Instance | Attributes |
|---|---|
| `HudGui.GoalChip` | GoalKind, GoalProgress (0-100), GoalTarget |
| `ActionGui.Bubble` | SlotIndex, Mode |
| `MomentGui.WeighIn` | MomentKind ("Full", "Quick" or ""), MomentCount, LastRibbons |
| `StallGui.Stall` | Restocking |
| `SatchelGui.Satchel` | OpenTab, PlantSlot |
| `Workspace.ClientFx.Trail` | Target |
| each NPC model | LastLineKey |
| `Workspace.Map.FairPaths.SeedCart` | Phase ("Parked", "Approach", "Unload", "Leave") |
| each own proxy | AwayGainLbs |

### B4. The weigh-in: server authority and client presentation

- **Server (`startScaleShow`, v1 semantics kept):**
  - One show at a time; the newest replaces the last. The model flies along the arc over `Visual.FlightSeconds` (**1 → 0.6**) with `Visual.FlightArcStuds` (**14 → 10**), then sits `ScaleShowSeconds` (6) and is destroyed.
  - It applies PumpkinLook (blend) and clones the mutation's FX template (`Assets.Fx[mutation.fxKey]`, emitters Enabled at the template's continuous Rate, at most 10). The v1 light stays for Moonlit and Jack.
  - It disables the show model's WeightTag and writes the display's NameLabel, KindLabel and WeightLabel.
  - It sets the show attributes (B3).
  - **New:** after `Visual.DisplayIdleAfterSeconds` (30) with no weigh, it writes the idle state: the server's top board row (DisplayIdleTitle, its name and kind, its lbs), or DisplayIdleEmpty. The display is never stale.
- **Owner client, full moment:**
  - The owner's proxy (B5) is claimed by WeighIn and flown locally on the same arc.
  - Every model in `Workspace.Runtime.ScaleShow` is hidden locally (`LocalTransparencyModifier = 1` on its BaseParts) for the moment, so a busy scale never breaks the owner's view.
  - The count-up is a client-only SurfaceGui (`Assets.Ui.ScaleCount`, Adornee = ScaleDisplay, Face Front, ZOffset 1) laid over the server display, removed at 3.0 s. The client never writes the server's labels.
  - Camera: `CameraType = Scriptable` for the moment.
    - The pose is `WeighStage.WeighCameraMark` pulled back along its LookVector by `WeighIn.CameraBaseStuds` (16) + D × `WeighIn.CameraPerDiameterStuds` (1.5).
    - It looks at the midpoint between the pumpkin's centre and the display.
    - It is restored to Custom on every exit path, including errors, skips and respawn.
- **Owner client, quick moment:** the proxy arcs and fades by 0.7 s and the server show stays hidden locally until then. Then the server show is visible as for everyone.

### B5. Look rules

- **Blend mutation colours.** The world must match the portraits exactly, so the rule is `tools/portraits.py`'s `mix`, implemented once in `ReplicatedStorage.Shared.PumpkinLook`.
  - Work in sRGB integers 0-255 per channel; no gamma.
  - `out = crop + (mutation − crop) × t`, evaluated in exactly that order in double precision.
  - Round half to even (Python 3 `round`), then clamp 0..255, then `Color3.fromRGB`.
  - Body mixes `crop.palette.body` toward `mutation.body`; ribs mix `crop.palette.ribs` toward `mutation.ribs`.
  - The weight t is the Mutations row's new `blend` field: **frosted 0.55, golden 0.6, moonlit 0.5**.
  - Face = body colour in SmoothPlastic. Moonlit ribs are Neon.
  - **Jack-o'-Lantern** (`blend` 0, no body or ribs) keeps the crop colours with the face Neon `#ffd35c`.
  - Plain = the crop palette.
  - `PumpkinLook.apply(model, crop, mutation?)` paints Body, Ribs and Face (union `UsePartColor = true`; a fallback Model loops its parts). Both GardenService.applyLook and the client proxy and copy call it. One rule, three places.
- **Mutation FX.** Every mutation row gets `fxKey` and `soundKey`:

  | Mutation | fxKey | soundKey | ParticleStyles fallback |
  |---|---|---|---|
  | frosted | FrostFlecks | Frost | Frost |
  | golden | GoldSparkle | Sparkle | Sparkle |
  | moonlit | MoonMotes | Moon | new Moon row |
  | jack | JackGlow | Jack | new Glow row |

  The ParticleStyles rows are used only if a template is missing.
- **Stem rosette.** It shows when lbs ≥ `Visual.StemRosetteFromLbs` (2,000), in the Gold ribbon colour (`#f2c230`); it is hidden below that. `PumpkinLook.setRosette` serves the server and the proxy. The template piece is rebuilt as a flat pin on the face (C3), and `Visual.RosetteTopStuds` takes its new measured top.
- **Weight tag v2.** Lives at `ServerStorage.Templates.Pumpkin.Body.WeightTag`; the BillboardGui is kept and its contents rebuilt by experience-designer.

  | Element | Written by | What |
  |---|---|---|
  | `Paper.WeightLabel` | server | "N lbs" with commas (Text.WeightLbs) |
  | `Paper.Details.GrowBar` (Visible) and `.Fill` (size, colour) | server | until ripe |
  | `Paper.Details.RipeBadge` (Visible; text Text.TagRipe set at init) | server | ripe |
  | `Paper.Details.TierRosette` (Image from Portraits by `RibbonLadder.tierFor(lbs)`; Visible when ripe) | server | the ribbon tier the weight has reached |
  | `Paper.Details.Visible` and `Paper.CompactScale` (UIScale) | client | compact beyond `Tags.CompactBeyondStuds` (60), checked every `Tags.CheckSeconds` (1) for all pumpkins |
  | `Paper.WaterDrop` (Visible) | client | the viewer's own thirsty pumpkins only |
  | Size, MaxDistance, offsets | server | v1 rules |

  The server writes only on a value change (v1 `setAttr` and text guards); the client never writes a server-owned property.
- **Scale display.** Raised (C3) so its bottom edge sits at least 1 stud above the top of a 12-stud show model. The DisplayGui gains `KindLabel` (`kindName` = "Golden Lumina").

### B6. Analytics (AnalyticsService, server only)

**Current API.** Verified 2026-10-11. The brief's "LogOnboardingStepEvent" does not exist; the method is `LogOnboardingFunnelStepEvent`.

| Call | Signature |
|---|---|
| Onboarding step | `AnalyticsService:LogOnboardingFunnelStepEvent(player: Player, step: number, stepName: string, customFields: Dictionary?)` |
| Economy event | `AnalyticsService:LogEconomyEvent(player: Player, flowType: Enum.AnalyticsEconomyFlowType, currencyType: string, amount: number, endingBalance: number, transactionType: string, itemSku: string?, customFields: Dictionary?)` |
| Flow types | `Enum.AnalyticsEconomyFlowType.Source` and `.Sink` |
| Transaction types | `Enum.AnalyticsEconomyTransactionType` IAP 0, Shop 1, Gameplay 2, ContextualPurchase 3, TimedReward 4, Onboarding 5, passed as `.Name` |

Rules from the docs:
- events are sent only from the server, and only in published games (never from the client or Studio);
- amount is always positive;
- endingBalance is the balance after the transaction;
- a repeated funnel step counts once, but repeats still use the global rate limit of 120 + 20 × CCU requests per minute;
- limits: 100 steps per funnel, 10 economy resource types, itemSku values beyond 100 grouped as "Other", 3 custom fields.

**New module `ServerScriptService.Services.Analytics`.**
- Every call is `task.spawn` + `pcall`, so it never yields or throws into a handler or ProcessReceipt.
- In Studio it never calls AnalyticsService; it appends to a ring buffer (`Analytics.StudioLogSize` 50) readable with the DevHooks op `Analytics`.
- Zero amounts are skipped.

**Onboarding funnel.** Step numbers are fixed forever. Each step is logged once per player, at the server-side transition after the update commits; never from the client.

| Step | Name | Logged at |
|---|---|---|
| 1 | Spawn | Main.joinData after GardenService.onJoin, when the load outcome is "New" (a profile created this session: once per player per store) |
| 2 | FirstPlant | onPlant, tutorialStep 0 → 1 |
| 3 | FirstWater | onWater, 1 → 2. It can be skipped, since a harvest without water is legal; the docs auto-complete skipped steps. |
| 4 | FirstHarvest | onHarvest, 1 or 2 → 3 |
| 5 | FirstSeedBought | onBuySeed, 3 → 4 |
| 6 | Replant | onPlant, 4 → 5 |

**Economy events.** The ending balance is captured in the mutator. When a harvest pays several sources, they are logged in order (sale, each rung, row) with a running balance.

| Event | Flow | Currency | Type | itemSku | Where |
|---|---|---|---|---|---|
| Sale | Source | Coins | Gameplay | `Sale_<cropId>` | GardenService.onHarvest |
| Ribbon bonus (one per rung) | Source | Coins | Gameplay | `Ribbon_<ribbonId>` | onHarvest |
| Index row reward | Source | Coins | Gameplay | `IndexRow_<cropId>` | onHarvest |
| Gift coins | Source | Coins | TimedReward | `Gift_Day<tile>` | ShopService.onGiftClaim (coin tiles only) |
| Seed bought | Sink | Coins | Shop | `Seed_<cropId>` | ShopService.onBuySeed |
| Plot bought | Sink | Coins | Shop | `Plot_<slotIndex>` (internal; never shown) | ShopService.onBuySlot |
| IAP coins | Source | Coins | IAP | product key (CoinsS, CoinsM, CoinsL) | MonetizationService.grantReceipt, only when the update applied, `saveNow` returned true and `paid` is true; after the publish, before the return |
| IAP token | Source | GrowTokens | IAP | InstantGrow | same |
| Boost used | Sink | GrowTokens | Gameplay | Boost | GardenService.onBoost |

There are 41 SKUs, under the 100 limit. **ProcessReceipt's decision logic is unchanged:** the analytics line reads two upvalues set inside the existing mutator (`endingCoins`, `endingTokens`) and runs after the grant decision is final. Drills D4 and D5 re-run.

### B7. Data (PlayerSchema v1 is not touched)

`PlayerSchema.luau` is not edited or reformatted. Schema-guard S2 compares it with `releases/.schema-snapshot.json` (hash `89926e7981727ccb`). There are no new fields, no migration, and nothing unsure. Store `GiantPumpkinPlayer_v1`.

| New system | Reads (saved fields) | Writes |
|---|---|---|
| Ribbon grant | `records.heaviestLbs` (old value, inside the mutator) | `coins` (+bonus), with the v1 record fields in the same update |
| Facts | `index[cell]` (old), `records.harvests` | nothing extra |
| Welcome back | `slots.sN` (before and after settle), `lastSeen` | nothing (v1 settle writes as before) |
| Sign rules | `slotsBought`, `records.harvests`, pass ownership (session cache) | nothing |
| Free-patch decor | none (patch ownership is session state) | nothing |
| Analytics | `coins`, `growTokens` (ending balances), `tutorialStep` transitions, load outcome | nothing |
| Goals, chip, come-back, gift pop | replicated attributes only (Heaviest, Coins, SlotsUnlocked, slot attrs, Idx_*, GiftReady, GiftTile, PumpkinsSold, TutorialStep) | nothing |

### B8. Purchases

- ProcessReceipt, the receipt ledger, pass effects, `PromptGamePassPurchaseFinished` confirmation and the price attributes are **unchanged**.
- Product and pass ids are fixed (state.json):

  | Item | Kind | id |
  |---|---|---|
  | Growth2x | pass | 2025308713 |
  | ExtraSlot | pass | 2026244730 |
  | BrassCan | pass | 2025770727 |
  | CoinsS | product | 3717939730 |
  | CoinsM | product | 3717939825 |
  | CoinsL | product | 3717939934 |
  | InstantGrow | product | 3717940063 |

- The store moves into the satchel's **Treats** tab. Clients only call `PromptGamePassPurchase` / `PromptProductPurchase`; nothing runs on purchase-finished.
- `Products` changes blurbs only, with Aiden's approved lines:
  - Growth2x "Grows twice as fast, even while you're away";
  - ExtraSlot "One more plot in your patch";
  - BrassCan "Every watering counts double";
  - InstantGrow "An hour of growing for one pumpkin".
- Coins S/M/L blurbs: "+3,000 coins" / "+15,000 coins" / "+60,000 coins". That is the same amount with the glyph replaced by a word; it is raised as a pricing confirmation under WAITING ON AIDEN.
- Treats order is `Content.TreatsOrder`. Owned passes say Owned. There are no timers and no "best value".

### B9. Service architecture and the module split

**32 scripts**, up from 14.
- v1's 14-script cap is lifted for v2, since the Task asks for the split. GardenController's 2,022 lines become 16 focused client scripts, each at most about 600 lines.
- Removed: `StarterGui.GardenGui` with GardenController and UIAnimations. The v1 source stays in git (db7a338) and `ui/01-build-gardengui.luau`. Nothing is parked in ServerStorage: an archived client file would mask gate R1.

```
ServerScriptService
  Main (Script)                                   MODIFIED
  Services (Folder)
    PlayerData, PlayerSchema, RateLimiter, ShopSecrets      UNCHANGED (PlayerSchema not touched)
    GardenService                                 MODIFIED
    ShopService                                   MODIFIED
    MonetizationService                           MODIFIED (analytics line only)
    Analytics (ModuleScript)                      NEW
ReplicatedStorage
  Shared (Folder)
    Config (Folder): Balance MODIFIED, Content MODIFIED, Products MODIFIED (blurbs),
                     Portraits NEW (data; the Game Master writes it)
    DayMath UNCHANGED, PumpkinLook NEW, RibbonLadder NEW
  Remotes (Folder): the same 8 RemoteEvents
  Assets (Folder): PumpkinPreview (+Rosette), Fx (14 templates), Ui (7 templates), Props (4)
ServerStorage: Templates.Pumpkin (Rosette rebuilt, WeightTag v2), FreePatchDecor (Folder, made by GardenService)
StarterGui: HudGui, ActionGui, MomentGui, SatchelGui, StallGui (ScreenGuis, ResetOnSpawn false, no scripts)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)                        NEW
  Client (Folder): ClientState, Sfx, Fx, Hud, GoalPicker, Trail, PatchView, ActionBubble,
                   WeighIn, Stall, Satchel, FairLife, SeedCart, Notify, ButtonFeel (ModuleScripts) NEW
Workspace: Map (v1 plus C3), Runtime (v1), ClientFx (client-local Folder made by FairClient)
```

**Scripts Detail.** New scripts below; modified ones are in B10.

**FairClient (LocalScript) — StarterPlayer.StarterPlayerScripts.FairClient**
- Purpose: boot only.
  1. Waits for `game.Loaded`, the config, the 8 remotes and the five ScreenGuis in PlayerGui.
  2. Makes `Workspace.ClientFx` (Proxies, Trail, Weigh, Pool).
  3. Inits the 15 modules in this order: ClientState, Sfx, Fx, Hud, GoalPicker, Trail, PatchView, ActionBubble, WeighIn, Stall, Satchel, FairLife, SeedCart, ButtonFeel, then Notify last.
  4. Owns one RenderStepped dispatcher (bubble placement, camera, sway) and one Heartbeat dispatcher (once per server second: rings, cart, goals).
- Depends on: all Client modules.

**ClientState — Client.ClientState**
- Purpose: the read model and shared helpers. Typed getters for player, own-slot and ReplicatedStorage attributes; `on(section, fn)` with v1's deferred `markDirty` flush; the moment lock (`beginMoment`, `endMoment`, `busy`); session clock; `serverNow`.
- Words helpers: `formatWhole`, `fill(template, values)`, which fills `{crop} {look} {ribbon} {lbs} {coins} {n} {name} {mult} {found} {total} {robux} {product}` and Messages' `{a} {b} {c} {mutation}` and returns nil if a placeholder cannot be filled; `cropName`; `lookName`.
- Depends on: Balance, Content, Products, Portraits.

**Sfx — Client.Sfx**
- Purpose: one pooled Sound per `Balance.Audio` key under SoundService (2D), plus pooled spatial emitters.
- `PlaybackRegionsEnabled` with `PlaybackRegion` = 0..regionEnd; pitch jitter; SoundGroups Ui, Moments, World and Ambience at `Sfx.GroupVolumes`; `startAmbience()`.
- Key functions: `play(key, opts?)`, `playAt(key, partOrPosition, opts?)`, `loop(key, part)`, `stop(handle)`.
- Depends on: Balance.

**Fx — Client.Fx**
- Purpose: motion tokens to TweenInfo; pooled emitter templates; screen-space flyers (coins, seed packets); pooled world FloatText.
- Key functions: `burst(key, cframe, n)`, `attach(key, part)`, `release(handle)`, `tween(obj, token, goals)`, `fly(fromViewport, toGui, imageId, count, seconds)`, `float(part, text, token)`.
- Depends on: Balance, ReplicatedStorage.Assets.

**Hud — Client.Hud**
- Purpose: the purse (hidden until `PumpkinsSold` ≥ 1 or `Coins` > 0; displayed value with hold and release during moments; pop, count and float), the goal chip (render, step aside and back, done pop, test attrs) and the bag button (badge, wiggle on gain, glow rules).
- Depends on: ClientState, Sfx, Fx, GoalPicker.

**GoalPicker — Client.GoalPicker**
- Purpose: the A5 candidates, selection, hold, done detection, come-back trigger and view, and the tap action.
- Depends on: ClientState, RibbonLadder, Trail, Satchel, FairLife.

**Trail — Client.Trail**
- Purpose: pooled `Props.TrailDot` dots with TrailSparkle every `Trail.DotSpacingStuds` along a PathfindingService path computed on the client, with a straight-line fallback. Recomputes when the player moves more than 6 studs (at most every 2 s); hides on arrival.
- Key functions: `show(targetInstance, reason)`, `hide(reason)`.

> **Game Master decision, 2026-10-12 (blind play, reports/v2/24 #1; fix round 6).** A blind player pressed Find seeds three
> times (the bubble, E, the satchel's button) and saw nothing happen: the trail was already drawn, from its feet toward the
> gate, behind the camera that the weigh-in had just handed back facing the plot. It lost five rounds before turning the
> camera by hand. The trail itself was right (pathfinding to `SeedStall.CustomerMark`, 4 studs in front of the ShopPrompt).
> So a player's own Find seeds press always answers: every press with reason "FindSeeds" turns the camera's yaw, over
> `Trail.FaceSeconds` (0.4), to look along the trail's first stretch when that stretch is more than `Trail.FaceMinDegrees`
> (60) from where the camera looks (pitch and zoom unchanged; never during a moment; never for the automatic onboarding,
> goal or plot trails), and the dots pop once so the press is seen even when the camera already faces them.

**PatchView — Client.PatchView**
- Purpose: everything about the player's own patch:
  - binding by PatchIndex and tags (v1 bindPatch);
  - prompts: Enabled only on the slot ActionBubble focuses (Custom style, set by world-builder);
  - proxies: clones of `Assets.PumpkinPreview` per planted own slot, dressed by PumpkinLook, scaled by `PumpkinLook.scaleFor(WeightLbs)`, pivoted at `PumpkinLook.slotPivot`, with the server model hidden locally; swell, sway, ripe ring and halo;
  - PlotInvite on empty own plots;
  - next-plot sign glow and sparkles when affordable; the pass-sign tap;
  - tag per-viewer bits;
  - the plant, water and unlock beats; welcome-back floats (buffered until bound and arrived; dropped after 30 s);
  - the spawn view (camera on arrival, C4);
  - tap-in-world: `UserInputService.TouchTapInWorld` and mouse clicks, raycast against own proxies, soils, signs and stall parts.
- Depends on: ClientState, PumpkinLook, Fx, Sfx, Trail, ActionBubble, FairLife.

**ActionBubble — Client.ActionBubble**
- Purpose: the 2A bubble.
  - Focus: the nearest own slot within `Ui.PromptDistanceStuds` (12) that has an action, or a tapped slot. A tap on a far slot walks the avatar there (`Humanoid:MoveTo`, cancelled by thumbstick input, `Bubble.WalkToTimeoutSeconds`).
  - Modes and buttons follow C1.
  - Placement every RenderStepped (C1).
  - Handlers fire by exact path: `Remotes.Garden_Plant:FireServer(slot, seedIndex)` (one seed kind; several kinds open the satchel in plant mode), `Remotes.Garden_Water:FireServer(slot)`, `Remotes.Garden_Harvest:FireServer(slot)`, `Remotes.Garden_Boost:FireServer(slot)`, `Remotes.Shop_BuySlot:FireServer()`. TreatButton opens Satchel Treats; StallButton opens the Stall.
  - Each mirrors the server's rule before firing (as in v1) and never assumes success.
- Depends on: ClientState, PatchView, Satchel, Stall, Sfx, Fx.

**WeighIn — Client.WeighIn**
- Purpose: the fact buffer, full or quick decision, queue, camera, proxy flight, ScaleCount overlay, RibbonPin, banners and plaque, confetti, coin flight, skip, server-show hiding, the landing FX for every player's show (dust, claps, fairgoers watching from `LandAt`), and test attrs.
- Depends on: ClientState, PatchView, Hud, Fx, Sfx, FairLife, RibbonLadder, PumpkinLook.

**Stall — Client.Stall**
- Purpose: StallGui cards (one clone of RowTemplate per crop): stock dots, buy (`Remotes.Shop_BuySeed:FireServer(stockIndex)`), sold out, the Next cart road (progress, no numbers), the restock refresh (Restocking for `Stall.RefreshDelaySeconds`), counter crate pictures (from Stock_* in Crops order, rarest first, at most 4).
- Opens via ShopPrompt E, the stall bubble, a tap on the keeper or crates, or once automatically at TutorialStep 3 on reaching CustomerMark.
- Depends on: ClientState, Sfx, Fx, FairLife.

**Satchel — Client.Satchel**
- Purpose: the 3B satchel.
  - Tabs.
  - Seeds page: view mode plants into the nearest empty own plot in reach, otherwise draws the trail; plant mode is for a given plot. Both fire `Remotes.Garden_Plant:FireServer`.
  - Index page: 28 cards plus the festival column; NotYet faded; the row bonus; the found count; highlight.
  - Treats page: prompts only, as v1's buyStoreRow.
  - Gift page: tiles; `Remotes.Gift_Claim:FireServer()`; the red dot.
  - The gift pop rule (A4: `Gift.PopMinSessionSeconds`, `PopIdleSeconds`, `PopAfterJoinSeconds`; once per session).
- Depends on: ClientState, Sfx, Fx, Trail, Portraits.

**FairLife — Client.FairLife**
- Purpose:
  - NPC setup: Humanoid DisplayName from `Content.Names`, `NameDisplayDistance`, idle animations from `Balance.NpcAnimations`;
  - `say(role, text)` via `TextChatService:DisplayBubble(npc.Head, text)`, with `LastLineKey`;
  - the greet beat (TutorialStep 0 and PumpkinsSold 0 on arrival): the host is moved locally to `Gate.HostMark`, waves and speaks HostWelcome, then fades and returns home after `Npc.GreetHoldSeconds` or the first plant;
  - the come-back stroll;
  - keeper wave and lines; fairgoers watch and cheer;
  - shout and RareRestock lines;
  - bunting sway, lantern breathe, DriftLeaves on LeafSource;
  - the ambience start (via Sfx).
- Depends on: ClientState, Sfx, Fx.

**SeedCart — Client.SeedCart**
- Purpose:
  - the phase from server time: `lastArrival = NextRestockAt` if now ≥ `NextRestockAt`, else `NextRestockAt − Shop.WindowSeconds`; `nextArrival = lastArrival + WindowSeconds`;
  - interpolation by arc length along `CartRoute` (forward on approach, reverse on leave); wheel spin; pony bob; fades;
  - CartWheels and CartDust while moving;
  - the arrival beat on the `Restock` notify: the bell at the stall, the keeper line, crates hop via Stall, `Phase`.
- Depends on: ClientState, Sfx, Fx, FairLife, Stall.

**Notify — Client.Notify**
- Purpose: `Ui_Notify.OnClientEvent` validation (v1 onNotify rules) and the routing table in B3.
- Depends on: every presenter.

**ButtonFeel — Client.ButtonFeel**
- Purpose: v1 UIAnimations as one module over all five ScreenGuis and their clones: hover colour lift, press UIScale (`Ui.Button*`), UiTap. Skips `RowTemplate` and the `UiSkipAnim` attribute. A button with `UiSkipHover = true` (its presenter owns the face colour, e.g. the satchel tabs) keeps the press and UiTap and skips only the hover colour. (Game Master, 2026-10-12, re-review 15 #2.)
- Note: ui-designer must not add per-ScreenGui UIAnimations copies.
- Accepted for Drop 1 (Game Master, 2026-10-12, client review 13 #5): WeighIn, PatchView, ActionBubble, Satchel and ClientState run past "about 600 lines"; Drop 2 splits WeighQueue (WeighIn's fact buffer and quick path) and PlotSigns (PatchView's invites, glow and unlock lift).
- Also accepted for Drop 1 (Game Master, 2026-10-12, playtester 20 #5): GardenService (2,307 lines), PlayerData (1,489, the v1 port, unchanged) and Content (701, data). GardenService holds about 167 top-level locals against Luau's 200-register limit (a work copy hit "Out of local registers" once, reports/v2/07 #3): add no top-level local to it before the Drop 2 StageService split.
- Weigh-in ribbons (Game Master, 2026-10-12, re-review 15 #3, option a): the return stays at `WeighIn.ReturnAtSeconds`; as many ribbon pops as fit before it (3 with today's numbers), and when more rungs came the last pop that fits shows the top ribbon with "+N more ribbons".

**Analytics — ServerScriptService.Services.Analytics.** See B6. Functions: `onboarding(player, stepKey)`, `coins(player, flow, amount, ending, typeName, sku)`, `tokens(...)`, `dev("Log", n)`.

**PumpkinLook — ReplicatedStorage.Shared.PumpkinLook (pure).** `mix`, `colors`, `apply`, `setRosette`, `diameterOf`, `scaleFor`, `slotPivot`. The diameter, scale and pivot rules move here from GardenService unchanged, so server and client agree.

**RibbonLadder — ReplicatedStorage.Shared.RibbonLadder (pure).** See B2.

**Portraits — ReplicatedStorage.Shared.Config.Portraits (data, frozen).**
- The Game Master writes it from `art/portraits/uploaded.json` (54 ids uploaded 2026-10-11).
- Shape:
  - `Crops[cropId][look]`, where look is "plain" or a Content.Mutations id (the blend set, 4B);
  - `Items[name]`: SeedBag, Coin, GiftBox, IndexBook, Basket, WateringCan_Tin, Pass_Growth2x, Pass_ExtraSlot, Pass_BrassCan, Product_InstantGrow, Product_CoinsS, Product_CoinsM, Product_CoinsL, Rosette_White, Rosette_Green, Rosette_Red, Rosette_Blue, Rosette_Purple, Rosette_Gold, and optional Leaf and ConfettiBit textures;
  - `image(id) -> string` (`"rbxassetid://" .. id`, or "" for a missing id).
- Ids are stored as numbers.
- Readers: Hud, GoalPicker, ActionBubble, WeighIn, Stall, Satchel, PatchView, and GardenService for the tag's TierRosette.
- Pass and product portraits are named `"Pass_" .. key` / `"Product_" .. key`; ribbons use `Content.Ribbons[].portrait`.
- A missing id shows the name text without a broken frame.

### B10. Script Modifications

**GardenService**
- **CURRENTLY:** v1 as mirrored: 1,733 lines; applyLook pure-colour; blue and gold rosettes; all locked signs shown; Harvest notify then RowComplete; no analytics.
- **CHANGE:**
  1. applyLook calls `PumpkinLook.apply`. addMutationEffects clones `Assets.Fx[fxKey]` (falling back to ParticleStyles) and keeps the lights. diameterOf and scaleFor come from PumpkinLook.
  2. setRosette calls `PumpkinLook.setRosette`. updateTag v2 follows the B5 ownership table, reading tagParts by the v2 Names: WeightLabel, GrowBar, Fill, RipeBadge, TierRosette.
  3. Signs in refreshSlots:
     - a bought slot's sign shows only when it is the next to buy (`index == 2 + slotsBought`);
     - the pass slot's sign shows only when locked, `records.harvests ≥ Slots.PassSignAfterHarvests` and the ExtraSlot row has a real id;
     - `setSignShown` also toggles `PriceSignStakes`;
     - texts are written once at init (Title, PriceLabel);
     - unowned patches hide every sign.
  4. take and release patch: FreeDecor is reparented between `ServerStorage.FreePatchDecor` and its patch; the owner sign's SubLabel is written.
  5. onHarvest: the B2 grant; a pure `pickShout(...)` before the notifies (FairRecord when it returns ShoutRecord); the B3 group order; `considerBoard` and the shout queue after; analytics (sale, rungs, row, FirstHarvest).
  6. startScaleShow (B4): show attrs, tag off, KindLabel, idle-display timer.
  7. onJoin: welcome back. Snapshot the slot weights and `lastSeen` before settle. After the v1 settle and publish, if `lastSeen > 0` and the absence is at least `WelcomeBack.MinAwaySeconds`, send `WelcomeBack(i, gain)` for each slot with an unchanged crop and gain of at least `WelcomeBack.MinGainLbs`.
  8. onPlant, onWater and onBoost: analytics on committed transitions.
  9. init: resolve FreeDecor (tag FreePatchDecor), stakes, KindLabel and SubLabel; write the static signs (Text.StallSign on `SeedStall.StallSign.SignGui.StallLabel`, Text.BoardTitle on `BoardGui.Title`); checkConfig asserts ribbon rows (ascending, whole lbs) and a `blend` on every non-festival mutation.
- **READS:** Balance (Visual, Ribbons, WelcomeBack, Slots), Content (Ribbons, Text, Messages, Mutations), Portraits, PumpkinLook, RibbonLadder, Analytics.
- **EDGE CASES:**
  - the welcome-back snapshot taken before a failed settle (Unsaved) gives no gain;
  - a patch claimed while its decor is reparenting is idempotent (parent checks);
  - pass ownership flips mid-session go through the v1 publish, so the sign re-evaluates;
  - the show replaced mid-flight follows v1 token rules;
  - the Showcase dev op is unchanged and uses no mutation.
- **INTERACTION:** ShopService and MonetizationService still call publish and notify. Every handler still starts with `RateLimiter.allow`.

**ShopService**
- **CURRENTLY:** v1.
- **CHANGE:** analytics only. Seed buy sink plus FirstSeedBought on 3 → 4; plot buy sink; gift-coin TimedReward source. No logic change; Restock and RareRestock are unchanged.
- **READS:** Analytics.
- **EDGE CASES:** a gift tile of seeds logs nothing.
- **INTERACTION:** none new.

**MonetizationService**
- **CURRENTLY:** v1.
- **CHANGE:** inside grantReceipt's existing mutator, set `endingCoins = draft.coins; endingTokens = draft.growTokens` after the grant lines. After `GardenService.publish` and the PurchaseThanks notify, `if paid then Analytics.purchase(...) end`.
- **READS:** Analytics.
- **EDGE CASES:** a ledger hit (`paid` false) logs nothing; a failed save returns NotProcessedYet before any log, as today.
- **INTERACTION:** ProcessReceipt and its returns are byte-identical in logic; re-run D4 and D5.

**Main**
- **CURRENTLY:** v1.
- **CHANGE:**
  - require Analytics;
  - in joinData, after `GardenService.onJoin`, `if outcome == "New" then Analytics.onboarding(player, "Spawn") end`;
  - a DevHooks op `Analytics` that returns `Analytics.dev("Log", first)`.
  - Remotes, boot asserts and leave order are unchanged.
- **EDGE CASES:** in Studio Memory mode every session is New, which is fine for drill D8.

**Balance, Content, Products.** See B12; they are data-only changes.

**PlayerData, PlayerSchema, RateLimiter, ShopSecrets, DayMath.** Unchanged.

**GardenGui (GardenController, UIAnimations).** Removed in the wiring step, the same build that adds the five ScreenGuis.

### B11. Data Flow

The remotes are unchanged. Every handler order is v1's:
1. `RateLimiter.allow(player, "<Remote>")` first;
2. types (whole, finite);
3. range;
4. PatchIndex > 0;
5. `PlayerData.canWrite`;
6. state;
7. reach (`Garden.ReachStuds` to the own PromptAnchor);
8. one update;
9. publish.

Handlers fail silently.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect (v2 additions in bold) |
|---|---|---|---|---|---|
| Garden_Plant | RemoteEvent | C→S | slotIndex 1..5, seedIndex 1..#Crops | the order above; slot unlocked; crop active; slot empty; seeds ≥ 1; reach | v1 plant; **analytics FirstPlant (0→1) and Replant (4→5)** |
| Garden_Water | RemoteEvent | C→S | slotIndex 1..5 | the order; unlocked; crop ≠ ""; now ≥ waterReadyAt; reach | v1 water; **analytics FirstWater (1→2)** |
| Garden_Harvest | RemoteEvent | C→S | slotIndex 1..5 | the order; crop; reach; settled ripe | v1 sale, records, Index, row, slot clear, step; **ribbon rungs in the same update; the fact group then Harvest; show attrs; analytics** |
| Garden_Boost | RemoteEvent | C→S | slotIndex 1..5 | the order; crop; growTokens ≥ 1; instantGrows < 3; reach | v1 boost; **analytics Boost sink** |
| Shop_BuySeed | RemoteEvent | C→S | stockIndex 1..#Crops | Rate; type and range; PatchIndex > 0; canWrite; listed > 0; coins ≥ price; per-window bought < listed (same update) | v1 buy; **analytics Seed sink and FirstSeedBought (3→4)** |
| Shop_BuySlot | RemoteEvent | C→S | none | Rate; PatchIndex > 0; canWrite; slotsBought < 3; coins ≥ price; reach to the target slot | v1 unlock; SlotUnlocked(target) (text now "New plot open!"); **analytics Plot sink** |
| Gift_Claim | RemoteEvent | C→S | none | Rate; canWrite; today > daily.lastDay | v1 tile grant; GiftClaimed(tile); **analytics TimedReward (coin tiles)** |
| Ui_Notify | RemoteEvent | S→C | (index, a?, b?, c?, d?, displayName?) | client: index in range; numbers finite; a string only for Shout*; otherwise ignored | the B3 routing; **7 appended rows** |

**Server → client pushes:**
- v1 attributes, unchanged;
- show model attributes (B3);
- FireAllClients Restock and RareRestock at each window (v1), and the Shout* rows (v1, now host lines);
- WelcomeBack at join.

### B12. Config

> Built values (Game Master, 2026-10-12, playtester 20 #3): `WeighIn.CameraBaseStuds` 0 and `CameraPerDiameterStuds` 0.5 (the WeighCameraMark is itself the framing pose, 27 studs out; reports/v2/07 #1); `Motion.FloatScaleMax` and `Motion.MaxFlashHz` were not built (the idle float and every pulse are tuned in PatchView/Fx, all pulses 2.2 s, under 3 Hz); `Audio.Boost` is a 27th Audio row (9116394876 at 1.15, volume 0.4; GM decision at build 3a). The table below is the design as written.

**Balance: new and changed keys.** The retired keys are listed after this table.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Visual.FlightSeconds | number | 0.6 (was 1) | GardenService, WeighIn | the landing at 0.6 s in the moment |
| Visual.FlightArcStuds | number | 10 (was 14) | GardenService, WeighIn | shorter flight |
| Visual.RosetteTopStuds | number | the measured top of the rebuilt pin (world-builder reports; expected under 7) | GardenService | tag offset |
| Visual.StemRosetteFromLbs | number | 2000 | PumpkinLook | Gold stem pin from 2,000 |
| Visual.DisplayIdleAfterSeconds | number | 30 | GardenService | no stale display |
| Slots.PassSignAfterHarvests | number | 1 | GardenService | Aiden: hidden until the first weigh-in |
| Ribbons.CoinsPerRungLb | number | 1 | RibbonLadder | bonus = rung lbs |
| Ribbons.GoldRepeatLbs | number | 1000 | RibbonLadder | Gold every +1,000 past 2,000 |
| Ribbons.MaxRungsPerHarvest | number | 40 | RibbonLadder | loop bound |
| WelcomeBack.MinAwaySeconds | number | 300 | GardenService | no float after a quick rejoin |
| WelcomeBack.MinGainLbs | number | 1 | GardenService | skip zero gains |
| WelcomeBack.FloatGapSeconds | number | 0.4 | PatchView | staggered floats |
| WelcomeBack.BufferSeconds | number | 30 | PatchView | drop if never bound |
| Goals.HoldSeconds | number | 60 | GoalPicker | no flip-flop |
| Goals.DoneShowSeconds | number | 2 | GoalPicker, Hud | done line |
| Goals.ComeBackSessionSeconds | number | 480 | GoalPicker | near the 9.8 min median session |
| Goals.IndexMinFound | number | 2 | GoalPicker | an Index row is a goal from 2 cards (GM, fresh eyes 25) |
| Goals.SwitchMargin | number | 0.23 | GoalPicker | a challenger needs this standing lead (GM, fresh eyes 25; 0.23 per re-review 29) |
| Gift.PopMinSessionSeconds | number | 60 | Satchel | never in the first minute |
| Gift.PopIdleSeconds | number | 3 | Satchel | only when idle |
| Gift.PopAfterJoinSeconds | number | 4 | Satchel | after the welcome back |
| WeighIn.LiftSeconds / LandAtSeconds / CountStartSeconds / CountSeconds | number | 0.3 / 0.6 / 0.9 / 1.0 | WeighIn | A2 timeline |
| WeighIn.RibbonAtSeconds / RibbonGapSeconds / CoinsAtSeconds / CoinFlySeconds / ReturnAtSeconds | number | 2.0 / 0.33 / 2.4 / 0.5 / 3.0 | WeighIn | A2 timeline |
| WeighIn.QuickSeconds / StampSeconds | number | 1.0 / 1.0 | WeighIn | quick version |
| WeighIn.MaxTicks / TickSpeedFrom / TickSpeedTo | number | 12 / 0.9 / 1.15 | WeighIn | count-up ticks |
| WeighIn.ConfettiMax / MaxRibbonPops / CoinFlyCount | number | 40 / 5 / 8 | WeighIn | caps |
| WeighIn.SkipHintFromHarvest / SkipHintToHarvest | number | 2 / 4 | WeighIn | hint on weigh-ins 2-4 |
| WeighIn.CameraBaseStuds / CameraPerDiameterStuds | number | 16 / 1.5 | WeighIn | framing pulls back for big pumpkins |
| WeighIn.ShowWaitSeconds / QueueMax / FactMaxAgeSeconds | number | 0.5 / 2 / 1 | WeighIn | robustness |
| Motion.PopSeconds / SettleSeconds / LeaveSeconds | number | 0.18 / 0.35 / 0.2 | Fx | tokens |
| Motion.CountMinSeconds / CountMaxSeconds / FloatSeconds / EaseCamSeconds | number | 0.6 / 1.2 / 2.5 / 0.6 | Fx, WeighIn | tokens |
| Motion.FloatScaleMax / SwayDegrees / SwellOvershoot / SwellMinStepFraction | number | 0.06 / 2 / 0.06 / 0.03 | PatchView | idle under 6% |
| Motion.PlotInvitePulseSeconds / MaxFlashHz | number | 2.2 / 3 | PatchView, Fx | calm motion |
| Bubble.MoveZoneWidthFraction / MoveZoneHeightFraction | number | 0.4 / 0.67 | ActionBubble | avoid the thumbstick |
| Bubble.JumpZonePxAt390 / EdgeMarginPx / WalkToTimeoutSeconds | number | 180 / 8 / 8 | ActionBubble | avoid the jump button |
| Trail.DotSpacingStuds / MaxDots / RecomputeStuds / RecomputeSeconds / ArriveStuds / HoverStuds | number | 4 / 16 / 6 / 2 / 8 / 0.5 | Trail | pooled trail |
| Tags.CompactBeyondStuds / CheckSeconds | number | 60 / 1 | PatchView | far tags show weight only |
| Npc.GreetHoldSeconds / WaveStuds / WaveGapSeconds | number | 20 / 20 / 20 | FairLife | people |
| Npc.WatchRadiusStuds / WatchSeconds / NameDisplayStuds | number | 45 / 4 / 40 | FairLife | people |
| Npc.LineGapSeconds / StrollSeconds / FadeSeconds | number | 6 / 6 / 0.3 | FairLife | people |
| NpcAnimations.Idle / Wave / Cheer / Point | number | 507766388 / 507770239 / 507770677 / 507770453 | FairLife | Roblox's default R15 Animate ids; verify against a fresh character's Animate script and with PreloadAsync |
| Stall.OpenStuds / RefreshDelaySeconds | number | 10 / 1 | Stall | stall bubble; no swap under the finger |
| Cart.ApproachSeconds / UnloadSeconds / LeaveSeconds / FadeSeconds | number | 60 / 8 / 30 / 0.5 | SeedCart | cart phases |
| Cart.PonyBobStuds / WheelDegreesPerStud | number | 0.15 / 57 | SeedCart | cart motion |
| Sfx.GrowStepMinGapSeconds / GrowStepHearStuds / RipeHearStuds / ClapsMinGapSeconds | number | 4 / 30 / 60 / 4 | Sfx users | no sound spam |
| Sfx.PitchJitter / SpotRollOffMaxStuds / BellRollOffMaxStuds | number | 0.04 / 90 / 250 | Sfx | mix |
| Sfx.GroupVolumes | {[string]: number} | Ui 0.8, Moments 1, World 0.9, Ambience 0.6 | Sfx | mix |
| Audio.<26 keys> | {id, volume, speed, regionEnd, looped} | A3 table | Sfx | the sound kit |
| Camera.ArrivalMatchStuds / SpawnSetWithinSeconds | number | 4 / 3 | PatchView | spawn view |
| Analytics.StudioLogSize | number | 50 | Analytics | drill D8 |
| Ui.NoticeSeconds | number | 6 | Hud / MomentGui | calm notices |

Retired keys:
- Visual.RosetteBlueLbs, RosetteGoldLbs, RosetteBlueHex, RosetteGoldHex;
- Ui.ToastSeconds, HarvestCardSeconds, ShoutSeconds, ComeBackCueSeconds;
- Audio.HarvestChimeId.

Kept: Ui.Button* (ButtonFeel) and Ui.PromptDistanceStuds (PatchView, ActionBubble). Every other group is unchanged.

**Content: rows, not systems.**

- `Ribbons` (new; order is the ladder):

  | id | displayName | lbs | rung | colorHex | portrait |
  |---|---|---|---|---|---|
  | white | White | 0 | false | #e6dfd2 | Rosette_White |
  | green | Green | 100 | true | #4fa84a | Rosette_Green |
  | red | Red | 250 | true | #d0453a | Rosette_Red |
  | blue | Blue | 500 | true | #3d7bd9 | Rosette_Blue |
  | purple | Purple | 1000 | true | #8a5cc8 | Rosette_Purple |
  | gold | Gold | 2000 | true | #f2c230 | Rosette_Gold |

- `Mutations` (field additions; shares and multipliers unchanged):

  | id | blend | particles | fxKey | soundKey |
  |---|---|---|---|---|
  | frosted | 0.55 | Frost | FrostFlecks | Frost |
  | golden | 0.6 | Sparkle | GoldSparkle | Sparkle |
  | moonlit | 0.5 | Moon | MoonMotes | Moon |
  | jack | 0 | Glow | JackGlow | Jack |

- `ParticleStyles` (fallback rows added):
  - Moon {#ece4ff, rate 6, lifetime 2.5, speed 0.4, size 0.3, light 0.6, spread 180};
  - Glow {#ffc46b, rate 5, lifetime 1.5, speed 0.5, size 0.25, light 0.8, spread 60}.
- `RarityColors` (new, by rarity): #c9a46a, #4fa84a, #3d7bd9, #8a5cc8, #f2c230.
- `TreatsOrder` (new): Growth2x, ExtraSlot, BrassCan, InstantGrow, CoinsS, CoinsM, CoinsL.
- `Names` (new): Host "Hattie Marrow", Keeper "Pip Furrow", Pony "Turnip".
- `Messages`. Text changes keep each row's layout, and 7 rows are appended:
  - 3 RareRestock "{crop} seeds just came in on the cart!"
  - 7 RowComplete "{crop} row complete! +{b} coins"
  - 8 SlotUnlocked "New plot open!"
  - 13 ShoutRecord "{name} set a fair record: {b} lbs!"
  - 14 ShoutMoonlit "{name} grew a Moonlit {crop}!"
  - 15 ShoutMutation "{name} grew a {mutation} {crop}!"
  - 16 ShoutHeavy "{name} weighed a {b} lb {crop}!"
  - 18 WeighSlot ""
  - 19 RibbonEarned "{b} lbs · +{c} coins"
  - 20 PersonalBest "Personal best!"
  - 21 FairRecord "A fair record!"
  - 22 IndexNew "New in your Index"
  - 23 FirstWeighIn "Your first pumpkin! {b} pounds!"
  - 24 WelcomeBack "+{b} lbs while you were away"
  - Rows 1, 2, 4-6, 9-12 and 17 are unchanged.
- `Text` (server world text):
  - changed: OwnerSignEmpty "Free patch"; PassSlotSign "%s";
  - new: OwnerSignEmptySub "for the next grower"; PlotSignTitle "New plot"; PlotSignPrice "%s coins"; TagRipe "Ripe"; StallSign "Seed Stall"; BoardTitle "Fair Records"; DisplayIdleTitle "Fair record"; DisplayIdleEmpty "Your giant could be here 🎃";
  - retired: SlotPriceSign;
  - kept: OwnerSign, BoardRow, BoardEmptyRow, WeightLbs.
- `Lines` (new; NPC bubbles triggered by the client):
  - HostWelcome "Welcome to the fair! This patch is yours."
  - HostWelcomeBack "Welcome back! Look how they've grown."
  - HostRibbon "A {ribbon} ribbon! Well grown!"
  - HostBest "Your best one yet!"
  - HostComeBack "They keep growing while you're away. See you tomorrow!"
  - KeeperHello "Fresh seeds, straight off the cart!"
  - KeeperCart "Cart's here! Fresh seeds!"
  - KeeperThanks "Happy growing!"
- `Copy` (new; client UI by key):
  - Goals: GoalFirstRibbon "Your first ribbon"; GoalRibbon "Next ribbon: {lbs} lbs"; GoalPlot "New plot: {coins} coins"; GoalIndexPlain "{crop} for your Index"; GoalIndexLook "{look} {crop} for your Index"; GoalBackCoins "Back tomorrow: {coins} coins"; GoalBackSeeds "Back tomorrow: {n} {crop} seeds"; GoalBackSeed "Back tomorrow: 1 {crop} seed"; GoalBackCrop "Your {crop} will be huge by tomorrow"; GoalGiftWaiting "A gift is waiting for you".
  - Done lines: DoneRibbon "{ribbon} ribbon earned!"; DonePlot "New plot open!"; DoneCard "{look} {crop} found!"; DoneCardPlain "{crop} found!"; DoneRow "{crop} row complete! +{coins} coins".
  - Purse: PurseGain "+{coins}".
  - Bubble: ButtonPlant "Plant"; ButtonWater "Water"; ButtonBoost "Boost"; ButtonWeigh "Weigh"; ButtonNewPlot "New plot"; ButtonStall "Seeds"; ButtonFindSeeds "Find seeds".
  - Floats: FloatLbs "+{lbs} lbs"; FloatAway "+{lbs} lbs while you were away".
  - Weigh-in: WeighSkip "Tap to skip"; RibbonNew "New ribbon!"; RibbonDetail "{lbs} lbs · +{coins} coins"; RibbonMore "+{n} more ribbons"; PlaqueBest "Personal best!"; PlaqueRecord "A fair record!"; CardMutation "{look} {crop}!"; CardMutationDetail "{mult}× coins"; CardNewDetail "New in your Index"; CardMutationNewDetail "{mult}× coins · new in your Index"; CardRow "{crop} row complete!"; CardRowDetail "+{coins} coins"; StampLbs "{lbs} lbs".
  - Stall: StallTitle "Seed Stall"; StallNextCart "Next cart"; StallSoldOut "Sold out"; StallMoonHint "Grows big overnight"; PriceCoins "{coins}".
  - Satchel tabs: TabSeeds "Seeds"; TabIndex "Index"; TabTreats "Treats"; TabGift "Gift".
  - Seeds page: SeedsEmpty "Your bag is empty. Fresh seeds wait at the stall."; SeedCount "×{n}".
  - Index page: IndexFound "{found} of {total} found"; IndexNotYet "Not yet"; IndexBonus "+{coins} coins"; IndexComplete "Complete"; IndexPlain "Plain"; IndexFestival "Harvest Festival"; IndexFestivalOver "Back next autumn".
  - Treats page: TreatPrice "R$ {robux}"; TreatOwned "Owned".
  - Gift page: GiftDay "Day {n}"; GiftCoins "{coins} coins"; GiftSeeds "{n} {crop} seeds"; GiftSeed "1 {crop} seed"; GiftCollect "Collect"; GiftTomorrow "Next gift tomorrow"; GiftWaits "Miss a day and it waits for you."
  - Glyphs must be Emoji 12 or older. Close buttons are drawn shapes, never U+2715.
- `Attributes` (constants added): CropIndex, MutationIndex, Lbs, LandAt, plus the client hook names in B3.
- `Tags` (added): FairNpc, FreePatchDecor.

**Products:** blurbs only (B8).

### B13. Performance budget (a phone with 6 players × 5 pumpkins)

**Server:**
- one 5 s tick (v1), tag writes only on change, one show at a time with at most 10 particles per second;
- welcome back once per join; FreeDecor reparent on claim;
- no NPC or cart work (static parts);
- analytics through task.spawn.

**Client:**

| Item | Budget |
|---|---|
| Per-frame work | the bubble (1 object), the camera (moments), own proxies' sway (at most 5), 2 bunting lines, the cart and pony while visible (about 100 of each 300 s) |
| Per-second work | tags compact check (30 or fewer), water rings, goals, cart phase |
| NPCs | 6 rigs, anchored root, `EvaluateStateMachine = false`, idle animation only |
| Emitters | pooled 4 per key; bursts of 40 or fewer; continuous total of 60 per second or fewer (leaves 3 × 2, halos 5 × 4, show 10, cart 6) |
| Lights | 18 lantern PointLights breathing on one loop |
| Sounds | 1 bed, 2 spots, pooled one-shots |
| Client-local parts | 70 or fewer: proxies 30, weigh copy 6, trail 16, props 4, glow rings 10 or fewer |

Test 7 runs Showcase(1500) (24 pumpkins) with NPCs idling, the cart moving and a full weigh-in, and must stay green.

---

## C. LAYOUT INTENT (points at the approved board: A1, A2, A7, B3-B6, the weigh-in frames and the first-session frames, in A's painted look with B's satchel)

### C1. Screens and world UI by job

Every element a script or test touches has the stable Name below; visible text is never a hook. Sizes are Scale-based with 44 px minimum targets, text 14 px or larger, and no TextBox. Desktop uses the same layout at a fixed, slightly larger size.

| Job | Shows | Data source | Motion | Sound | Stable Names |
|---|---|---|---|---|---|
| HUD (ScreenGui `HudGui`, CoreUISafeInsets, DisplayOrder 10; board A1 top) | Purse (coin picture and number, top centre, hidden until the first coins); goal chip beside it; seed bag at the right edge mid-height, above the jump zone. Nothing else. | Coins, PumpkinsSold, Seeds_*, GoalPicker | pop, count, settle, leave | Coins, GoalDone, UiTap | `HudGui.Purse.CoinIcon`, `.Purse.CoinsLabel`; `HudGui.GoalChip` (attrs) with `Icon`, `GoalLabel`, `Progress.Fill`, `Pips.Pip1..Pip4`, `DoneGlow`; `HudGui.BagButton` with `BagIcon`, `CountBadge.CountLabel`, `Glow` |
| Patch tags (world; board A1) | Weight; grow bar, or the Ripe badge and tier rosette; own water drop; compact when far | B5 | pop (Ripe badge, own only) | — | `Templates.Pumpkin.Body.WeightTag.Paper.{WeightLabel, Details.{GrowBar.Fill, RipeBadge, TierRosette}, WaterDrop, CompactScale}` |
| Action bubble (ScreenGui `ActionGui`, CoreUISafeInsets, DisplayOrder 20; board A1) | A painted bubble beside the focused pumpkin, plot or stall, with a tail pointing at it, and only the buttons that apply (below) | slot attrs, Coins, GrowTokens, Seeds_*, Pass_ExtraSlot, Price_ExtraSlot | pop (open), leave (close), float (Weigh glow) | UiTap plus each action's sound | `ActionGui.Bubble` (attrs SlotIndex, Mode) with `Tail` and `Buttons.{PlantButton(.SeedPortrait), WaterButton(.RefillRing), BoostButton(.CountBadge.CountLabel), WeighButton(.Glow), NewPlotButton(.PriceLabel, .CoinIcon), TreatButton(.Portrait), StallButton, FindSeedsButton}`, each with `KeyHint` |
| Plot invitations and signs (world; board A1, first-session 0 s and 5 min) | Empty own plot: soil glow ring and a floating seed bag. Next plot: painted sign ("New plot", the price, coin and plot picture) facing the gate; it glows and sparkles for the owner when affordable. Pass plot: a brass sign with the plot picture. | server sign visibility and text; client glow | float, pulse 2.2 s | — | `Assets.Ui.PlotInvite`; `PatchN.SlotK.PriceSign.SignGui.{Title, PriceLabel, CoinIcon, Picture, Glow}` |
| Stall cards (ScreenGui `StallGui`, DisplayOrder 30; board A2) | Painted board of cards: portrait, rarity band and pill, name, moon badge, stock dots, price on the buy button (dimmed when unaffordable), Sold out; the Next cart road; close button as large as a buy button | Stock_*, ShopBought_*, ShopWindow(Seen), Coins, NextRestockAt, RarityColors | settle, leave, pop (card hop, packet hop) | UiOpen, UiClose, Buy | `StallGui.Stall` (attr Restocking) with `Title`, `Cards.RowTemplate` → `Card_<cropId>.{Portrait, RarityBand, RarityPill.RarityLabel, NameLabel, MoonBadge, StockDots.Dot1..Dot6, BuyButton(.PriceLabel, .CoinIcon), SoldOut}`, `CartRoad.{Road, CartIcon}`, `CloseButton`; world `SeedStall.Crates.CrateN.CrateGui.Picture` |
| Weigh-in overlay (ScreenGui `MomentGui`, IgnoreGuiInset, DisplayOrder 40; weigh-in frames 0.0-3.0) | Skip area and hint; ribbon banner; plaque; card banner; coin layer. World templates: ScaleCount, RibbonPin, WeighStamp, FloatText | B3 facts and Harvest | A2 | A2 | `MomentGui.WeighIn` (attrs) with `SkipButton`, `SkipHint`, `RibbonBanner.{RibbonIcon, TitleLabel, DetailLabel}`, `Plaque.PlaqueLabel`, `CardBanner.{CardPortrait, TitleLabel, DetailLabel}`, `CoinLayer`; `Assets.Ui.{ScaleCount.{NameLabel, KindLabel, WeightLabel}, RibbonPin.Image, WeighStamp.{WeightLabel, TierRosette}, FloatText.FloatLabel, CoinSprite, SeedSprite}` |
| Satchel (ScreenGui `SatchelGui`, DisplayOrder 30; board B3-B6 repainted in A's look) | Seeds (held seeds as cards; Plant; empty card with Find seeds); Index (rows per crop; Plain, Frosted, Golden and Moonlit plus the Festival column; found weight or faded NotYet; row bonus or Complete; found count; highlight); Treats (7 cards in TreatsOrder: portrait, name, blurb, live price or Owned); Gift (7 tiles, today lit, Collect, the waits line); red dot on Gift | Seeds_*, Idx_*, Price_*, Pass_*, GiftReady, GiftTile, Portraits | settle, leave, pop | UiOpen, UiClose, Claim, Coins | `SatchelGui.Satchel` (attrs OpenTab, PlantSlot) with `CloseButton`, `Tabs.{SeedsTab, IndexTab, TreatsTab, GiftTab(.Dot)}`, `Pages.SeedsPage.{List.RowTemplate → Seed_<cropId>.{Portrait, NameLabel, CountBadge.CountLabel, MoonBadge, PlantButton}, EmptyCard.{EmptyLabel, FindSeedsButton}}`, `Pages.IndexPage.{FoundLabel, Rows.RowTemplate → Row_<cropId>.{NameLabel, BonusLabel, Highlight, Card_<column>.{Portrait, LbsLabel, NotYet}}}`, `Pages.TreatsPage.List.RowTemplate → Treat_<Key>.{Portrait, NameLabel, BlurbLabel, BuyButton.PriceLabel, OwnedBadge}`, `Pages.GiftPage.{Tiles.Tile1..Tile7.{Portrait, DayLabel, AmountLabel, Check, TodayGlow}, ClaimButton, WaitsLabel}` |
| Gift pop-up (board B6) | The satchel opened on the Gift tab by the A4 rule | GiftReady, the session clock, the moment lock | settle | UiOpen | as Satchel |
| Notices | A calm card for NotSaved, PurchaseThanks and PassActive (with portrait); the WaitingCard for a 7th player | Ui_Notify | settle, leave | UiOpen | `MomentGui.NoticeCard.{Portrait, NoticeLabel, CloseButton}`, `MomentGui.WaitingCard.WaitingLabel` |

**Bubble placement rule (ActionBubble, every frame while shown).**
1. Project the focused target's top to the viewport.
2. Place the bubble on whichever side has room.
3. Clamp it inside the ActionGui area minus `Bubble.EdgeMarginPx`.
4. Never overlap these on touch devices:
   - the move zone (bottom-left `MoveZoneWidthFraction` × lower `MoveZoneHeightFraction`);
   - the jump zone (bottom-right square of `JumpZonePxAt390` × viewport height ÷ 390).
5. If the target is off-screen or behind the camera, pin the bubble to the nearest safe edge with the tail pointing toward it.

**Modes:**

| Mode | Buttons |
|---|---|
| EmptyPlot | PlantButton (the seed portrait if one kind, otherwise the bag), or FindSeedsButton when the bag is empty |
| Pumpkin | WaterButton (ready or refill ring, never seconds); BoostButton (only with a token and fewer than 3 used); WeighButton (only when ripe; the main, glowing button) |
| NextPlot | NewPlotButton (the price, dimmed until affordable) |
| PassPlot | TreatButton (after the first weigh-in, pass not owned) |
| Stall | StallButton, within `Stall.OpenStuds` of CustomerMark |

### C2. Templates

**Built by experience-designer:**
- the five ScreenGuis above;
- `ReplicatedStorage.Assets.Fx`: the 14 keys in A3;
- `ReplicatedStorage.Assets.Ui`: ScaleCount (SurfaceGui), RibbonPin, WeighStamp, FloatText, PlotInvite (BillboardGuis), CoinSprite, SeedSprite;
- the contents of `Templates.Pumpkin.Body.WeightTag`;
- repaints, with SignGui Names kept and the B5/C1 children added: the 24 PriceSign SignGuis (the slot 5 sign in brass), the 6 OwnerSign SignGuis (+SubLabel), `ScaleDisplay.DisplayGui` (+KindLabel), `RecordsBoard.BoardFace.BoardGui`, `SeedStall.StallSign.SignGui`, and the CrateGui on the 4 counter crates and 3 cart crates.

Textures come only from Portraits ids or the engine default.

**Built by world-builder:** `ReplicatedStorage.Assets.Props`:
- WateringCan_Tin and WateringCan_Brass, from `voxel/models/giant-pumpkin/WateringCan.json` variants, union mode, 4 unions or fewer;
- GlowRing (to author: a Neon #ffd27a voxel square ring on the 0.5-stud grid, 8 × 0.5 × 8 at template size);
- TrailDot (to author: a 0.5-stud Neon cube).

All inert (no collide, query or touch).

### C3. World changes (relational; v1 coordinates stay in architecture.md)

> Accepted for Drop 1 (Game Master, 2026-10-12, playtester 20 #6 and #7): from each SpawnCameraMark the v1 lantern posts cover the two gate-side corners of Slot1's soil (the pumpkin and the bubble anchor are clear); the CartRoute starts 3.5 studs inside WestPath's end and passes Gates 3 and 2 (passing Gate 1 would overshoot the stall). Both cosmetic; buglist #13.

- **Templates:**
  - `ServerStorage.Templates.Pumpkin.Rosette` is rebuilt as a flat rosette pin. To author: a single-colour union on the 0.5-stud grid, about 3 × 3.5 × 0.5 studs, pinned flat on the front (−Z) face just below the stem. Transparency 1, `UsePartColor` true.
  - The same piece is added to `ReplicatedStorage.Assets.PumpkinPreview` as `Rosette`.
  - Report its top in template studs (for `Visual.RosetteTopStuds`).
  - The template stays at 6 parts.
- **Hub:**
  - Raise `WeighStage.ScaleDisplay`. Its bottom edge must sit at least 1 stud above ScalePlatform's top + 12 studs (a 12-stud show model's stem). Keep it centred behind the platform facing the plaza. It may widen to 14 × 6 for three lines.
  - Hold the display on `WeighStage.ScaleTower` (1-stud union posts and frame on the scale house). The dial stays.
  - Add `WeighStage.WeighCameraMark`: an inert part in front of the stage, about 1.5 stage-depths out, looking at the platform. A capture must show a 12-stud showcase pumpkin and the display both in frame.
  - Add `SeedStall.CustomerMark` (inert, in front of the counter where a customer stands) and `SeedStall.Crates.Crate1..4` (to author: 0.5-stud voxel crates, 2 × 1.5 × 2, along the counter top facing the plaza).
  - Add `Hub.People`: Host, Keeper and Fairgoer1-4.
    - R15 rigs from `Players:CreateHumanoidModelFromDescription` (body colours; the default friendly face; no catalog clothing). If that call fails in Edit, report it to the Game Master; do not substitute assets.
    - Anchored HumanoidRootPart.
    - Humanoid: `EvaluateStateMachine = false`, `HealthDisplayType = AlwaysOff`, `BreakJointsOnDeath = false`; an Animator.
    - Accessories to author as voxel unions on the 0.5-stud grid: BoaterHat 3 × 1 × 3; a red waistcoat via the torso colour plus a voxel bow; StrawHat 3.5 × 1.5 × 3.5; Apron 2 × 2.5 × 0.5 (green); and one KnitHat, FlatCap, Beret or Scarf for each fairgoer in the autumn palette.
    - Homes as in A7. Tag `FairNpc` (C5).
    - Exception to the voxel rule: the R15 body MeshParts. The Task asks for R15 people, and the voxel accessories carry the art direction.
  - Add `Hub.LeafSource`: an inert part high above the plaza.
- **FairPaths:**
  - Add `SeedCart` (Model): `CartBody`, `WheelLeft`, `WheelRight`, `Canopy`, `CartCrate1..3` (each with a CrateGui face) and `Pony` (`PonyBody`, `PonyMane`, `PonyLegs`).
    - To author: the cart on the 1-stud grid (about 7 × 5 × 4) with 0.5-stud wheels; the pony on the 0.5-stud grid (about 2 × 3.5 × 5).
    - Every part anchored with no collide or query; parked at the route start.
  - Add `CartRoute` (Folder) with `Waypoint01..`, at most 12, inert.
    - The route starts beyond WestPath's end farthest from the stall and runs down WestPath's centre past the three west gates.
    - It turns onto the plaza at the path mouth nearest the stall and ends at the last waypoint, `CartStop`, beside the stall's west side.
    - It must not block the counter front, the CustomerMark or the path mouth. Waypoints sit only at turns.
  - Add `LeafSourceWest` and `LeafSourceEast`: inert parts above each path.
- **Patches (each of 6):**
  - Move `Gate.ArrivalPoint` onto the aisle opposite Slot1's centre, facing Slot1's soil and yawed 20° toward the patch interior. This puts the spawn camera inside the fence (v1's point left the camera behind the gate posts).
  - Add `Gate.SpawnCameraMark`: an inert part at the default camera distance (12.5) behind the new arrival, above the plot-2 side, inside the fence, looking between Slot1 and Slot3. A 844×390 capture must show Slot1 middle-right with no post or sign blocking it.
  - Add `Gate.HostMark`: an inert part on the aisle beside Slot1 toward the gate, facing the arrival, in view of the spawn camera.
  - Rotate the PriceSign and PriceSignStakes of slots 2-5 so their faces look at the gate, beside each plot's gate-side edge, clear of the aisle and the PromptAnchor. Update the SignGui Face to match.
  - Add `FreeDecor` (Model, tag FreePatchDecor, attribute PatchIndex):
    - `ShowPumpkin1..3`: multi-colour single unions from Pumpkin.json at the native 7 studs (Patch, Sugar Pie and Atlantic palettes), seated on Slot1-3 soil centres;
    - `Scarecrow`: a clone of the hub Scarecrow on Slot4's soil;
    - `HayBale`: a clone of HayBaleStack inside the fence by the gate;
    - nothing in the aisle or gate; no collide or query.
  - Set ProximityPrompt `Style = Custom` on the 90 slot prompts and on `SeedStall.Counter.ShopPrompt`. Keys stay E, R and F.
- **TextChatService:** `BubbleChatConfiguration.Enabled = true` (assert; default true).
- **Lighting:** unchanged.

### C4. SpawnLocation and arrival

- `Workspace.Map.Hub.SpawnLocation` is unchanged (v1).
- The server still pivots each owner to their `Gate.ArrivalPoint` (now moved).
- PatchView sets `Workspace.CurrentCamera.CFrame = Gate.SpawnCameraMark.CFrame` once, when the character's root is within `Camera.ArrivalMatchStuds` of the ArrivalPoint inside `Camera.SpawnSetWithinSeconds` of CharacterAdded. CameraType stays Custom.
- The first view is the player's own patch, with plot 1 middle-right, the host at HostMark and the trail.

### C5. Tags

One row per tag (corrected v1 rows plus the new ones):

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Patch | Model | Patches | 6 | PatchIndex: number = 1..6; OwnerUserId: number = 0 (server) | patch lookup | world-builder (v1) |
| PatchSlot | Model | Patches | 30 | PatchIndex: number = 1..6; SlotIndex: number = 1..5 | slot lookup | world-builder (v1) |
| SeasonalDecor | Model or UnionOperation | Hub 15, Patches 30, Perimeter 30 | 75 | none | decor inventory (count corrected) | world-builder (v1) |
| CameraPoint | Part | one per zone | 5 | ZoneName: string; FieldOfView: number; LookAt: Vector3 | builder views (row added) | world-builder (v1) |
| FairNpc | Model | Hub | 6 | Role: string = "Host", "Keeper" or "Fairgoer"; Home: string = "Stage", "Stall", "StageFront", "Board" or "Square" | FairLife finds people | world-builder |
| FreePatchDecor | Model | Patches | 6 | PatchIndex: number = 1..6 | GardenService shows it while unowned | world-builder |

Marks are found by path, not tag: `PatchN.Gate.{HostMark, SpawnCameraMark}`, `Hub.WeighStage.WeighCameraMark`, `Hub.SeedStall.CustomerMark`, `FairPaths.CartRoute.Waypoint*`, `Hub.LeafSource`, `FairPaths.LeafSourceWest` and `LeafSourceEast`.

### C6. Connection Point

None. Drop 1 adds no area. The cart route reuses WestPath and the plaza.

---

## D. BUILD ORDER and owners

1. **Game Master (now, parallel with 2a):**
   - write `ReplicatedStorage.Shared.Config.Portraits` from `art/portraits/uploaded.json` (optionally render and upload Leaf and ConfettiBit textures);
   - confirm `BubbleChatConfiguration.Enabled`;
   - preload the 4 NpcAnimations ids;
   - every write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.
2. **In parallel:**
   - **2a. luau-scripter, server half** (needs only this document):
     1. Content, Balance and Products rows;
     2. PumpkinLook and RibbonLadder;
     3. Analytics;
     4. GardenService, ShopService, MonetizationService (analytics line) and Main.
     - Leave the tree gate-clean. Then run drills D4, D5 and D7-D9 (server parts) before any UI exists.
   - **2b. world-builder, part A** (the UI depends on these): template Rosette and Preview Rosette; display raise and ScaleTower; WeighCameraMark; ArrivalPoint, SpawnCameraMark and HostMark; PriceSign rotation with the SignGui Face; prompts set to Custom. Report the Rosette top.
3. **In parallel, after 2b:**
   - **3a. experience-designer, build mode:** the five ScreenGuis, WeightTag v2, the sign, display, board, stall and crate GUIs, Assets.Fx and Assets.Ui templates, and the handoff file (Names to drivers to motion, sound and FX keys) using exactly the Names in C1.
   - **3b. world-builder, part B:** Props; People with accessories; SeedCart, Pony and CartRoute; crates and CustomerMark; FreeDecor ×6; LeafSources. Report `TOTAL PART COUNT` against 520.
4. **luau-scripter, client half** (after the 3a handoff): FairClient and the 15 modules; remove `StarterGui.GardenGui`; cross-check each `Remotes.<Name>:FireServer` call site against its handler.
5. **Game Master:** mirror and mirror-gate; luau-reviewer (server and client lenses) until PASS; ui-designer finisher pass (no new UIAnimations copies); roblox-playtester 8/8; drills D1-D9; computer-player walkthrough; blind play; fresh eyes; the before/after board; the PART BUDGET check; then Aiden's release review and Alt+P. Never publish work in progress.

### Part Budget

| Zone or agent | Parts | Notes |
|---|---|---|
| Ground (actual) | 2 | unchanged |
| FairPaths (actual 3) | +24 → 27 | cart and pony 10, route 12 or fewer, leaf sources 2 |
| Hub (actual 35) | +117 → 152 | 6 R15 NPCs at about 18 each = 108 (16 BaseParts plus 1-2 accessory handles), crates 4, CustomerMark 1, WeighCameraMark 1, ScaleTower 2, LeafSource 1 |
| Patches (actual 181) | +42 → 223 | FreeDecor 6 × 5 = 30, HostMark and SpawnCameraMark 12 |
| Perimeter (actual 55) | 55 | unchanged |
| Runtime, server (not static) | 186 or fewer | v1: 30 pumpkins × 6 + 1 show × 6; Showcase is Studio only |
| Client-local (not replicated) | 70 or fewer | B13 |

Total static: about 459 of 520, a reserve of about 61, against a hard limit of 1,200 (actual before this cycle: 276). Templates and Assets are not counted.

---

## PLAY-TEST WALKTHROUGH

Goal: as a new player, plant, water and weigh, buy a seed at the stall and replant, so onboarding completes; along the way, confirm the v2 hooks fired.

Proof: `Players.<name>` attribute `TutorialStep` expected `6` within 6 seconds of the replant (backup: `PumpkinsSold` >= 1), read with `execute_luau`, `datamodel_type: "Server"`.

Controls:
- **Keys:** E = ActionPrompt (plant, weigh, new plot, pass plot); R = WaterPrompt; F = BoostPrompt. Only the plot the bubble focuses has enabled prompts. `prompt:InputHoldBegin()` / `InputHoldEnd()` on the Client is the fallback transport.
- **Bubble buttons:** `Players.<name>.PlayerGui.ActionGui.Bubble.Buttons.<PlantButton | WaterButton | BoostButton | WeighButton | NewPlotButton | TreatButton | StallButton | FindSeedsButton>`.
- **Stall:** `PlayerGui.StallGui.Stall.Cards.Card_<cropId>.BuyButton`, `PlayerGui.StallGui.Stall.CloseButton`.
- **Satchel:** `PlayerGui.HudGui.BagButton`, `PlayerGui.SatchelGui.Satchel.Tabs.<SeedsTab | IndexTab | TreatsTab | GiftTab>`, `...Pages.SeedsPage.List.Seed_<cropId>.PlantButton`, `...Pages.GiftPage.ClaimButton`, `PlayerGui.SatchelGui.Satchel.CloseButton`.
- **Skip:** `PlayerGui.MomentGui.WeighIn.SkipButton`.

Hazards per zone: Workspace.Map.Hub: none | Workspace.Map.Patches: none | Workspace.Map.FairPaths: none (no damage exists; the cart has no collision).

The Studio account owns all 3 passes, so weights and timings run faster than the no-pass figures. The proof is unaffected.

Steps (solo; expect PatchIndex 1, Patch1):
1. Spawn at `Workspace.Map.Hub.SpawnLocation`. Within 10 s expect:
   - Server: the character within 4 studs of `Workspace.Map.Patches.Patch1.Gate.ArrivalPoint`; DataState "Ready", PatchIndex 1, TutorialStep 0, Seeds_patch 1, PumpkinsSold 0; `Patch1.OwnerUserId` = UserId; `Patch1.FreeDecor` absent from Workspace (it is under `ServerStorage.FreePatchDecor`).
   - Client: `HudGui.Purse.Visible == false`; `HudGui.GoalChip` GoalKind "FirstRibbon"; `Workspace.ClientFx.Trail` Target naming `Patch1.Slot1`; `Workspace.Map.Hub.People.Host` LastLineKey "HostWelcome".
2. Navigate to `Workspace.Map.Patches.Patch1.Slot1.PromptAnchor`. Expect (Client) `ActionGui.Bubble.Visible`, SlotIndex 1, Mode "EmptyPlot", `Buttons.PlantButton.Visible`.
3. Click `ActionGui.Bubble.Buttons.PlantButton` or press E (one seed kind plants directly). Expect:
   - Server: `Patch1.Slot1` Crop "patch"; TutorialStep 1; model `Workspace.Runtime.Pumpkins.P1_S1`.
   - Client: a proxy under `Workspace.ClientFx.Proxies`; Mode "Pumpkin"; `Buttons.WaterButton.Visible`.
4. Press R or click WaterButton. Expect TutorialStep 2, `Slot1.WaterReadyAt` > server now, and WeightLbs higher at the next tick.
5. Wait for `Slot1.Ripe == true` (40 s or less after step 3). Expect `Buttons.WeighButton.Visible`. Press E or click WeighButton. Expect:
   - Server: TutorialStep 3; PumpkinsSold 1; Coins ≥ 20; `Workspace.Runtime.ScaleShow.Show_<UserId>` with attribute Lbs = Heaviest and CropIndex 1.
   - Client: `MomentGui.WeighIn` MomentKind "Full" within 1 s, then "" within 4 s; `HudGui.Purse.Visible == true`; GoalChip GoalKind "Ribbon"; Trail Target `Workspace.Map.Hub.SeedStall.CustomerMark`.
6. Navigate to `Workspace.Map.Hub.SeedStall.CustomerMark`. Expect `StallGui.Stall.Visible` (opens once by itself at TutorialStep 3; otherwise press E or click `ActionGui.Bubble.Buttons.StallButton`). Click `StallGui.Stall.Cards.Card_patch.BuyButton`. Expect Seeds_patch 1, TutorialStep 4, Coins −20. Click `StallGui.Stall.CloseButton`.
7. Navigate to `Patch1.Slot1.PromptAnchor`. Click `ActionGui.Bubble.Buttons.PlantButton` or press E. Expect TutorialStep 5, then 6 within 6 s.

Abort if:
- PatchIndex is not set within 15 s;
- DataState is not "Ready" within 20 s;
- `Slot1.Ripe` is not true 60 s after planting;
- the bubble never shows at Slot1 while the ActionPrompt is enabled;
- `Workspace.CurrentCamera.CameraType` is still Scriptable 5 s after a moment;
- any error from Main, a Service, FairClient or a Client module appears in the console.

**BLIND PLAY goal.**
- computer-player gets only "Play this game as a new player", the Studio id and its transport tools. No walkthrough, no Names, no instruction text.
- Time box: 10 minutes or 30 rounds.
- Pass: the Game Master reads server-side afterwards that TutorialStep ≥ 5 (a replant) and PumpkinsSold ≥ 1, and the agent's report shows it found plant, water, weigh, the stall and the replant through the world: the trail, glow, bubble and host.
- Fail: it needed text or the agent used AgentControl fallbacks.

**Drills (Game Master, Studio play).** D1-D6 are unchanged; re-run D4 and D5 because of the MonetizationService analytics line. New:

**D7, ribbons.** Each case below is a Rejoin seed with `goldenDone = true` followed by a harvest of slot 1 through the client:

| Seeded record | Harvest | Expected |
|---|---|---|
| heaviestLbs 90 | Patch at about 126 lbs (`growthSec` 600) | coins = sale + 100; one RibbonEarned (ordinal 1) notify; Heaviest 126 |
| heaviestLbs 300 | 260 lbs | no bonus (no catch-up) |
| heaviestLbs 2,500 | Atlantic at 3,100 lbs (`growthSec` about 40,040) | +3,000 only (ordinal 6) |
| (any) | a second harvest below the record | no bonus |

**D8, analytics.** After the walkthrough, `DevHooks:Invoke("Analytics", 50)` shows:
- onboarding 1-6, each once and in order (3 can be absent if water was skipped);
- Sale_patch (Source Gameplay); Seed_patch (Sink Shop); Gift_Day1 (TimedReward) after a claim;
- after `Receipt` CoinsS: CoinsS (IAP) with endingBalance equal to Coins;
- no AnalyticsService call in Studio.

**D9, welcome back and signs.**
- Seed `lastSeen = now − 3600` with s1 planted and `accruedAt = now − 3600`, then Rejoin. Expect the client proxy `AwayGainLbs` > 0 and the host LastLineKey "HostWelcomeBack".
- With harvests 0: Slot5's PriceSign hidden. After one harvest it is shown (pass not owned, `DevOwnedPasses` cleared).
- Only the next bought slot's sign is visible.
- An unowned patch shows FreeDecor and no signs.

**Playtester manifest deltas (what Tests 1-8 must now find):**

| Test | Must now find |
|---|---|
| Test 1, structure | the 32 scripts at the B9 paths; no `StarterGui.GardenGui`; the five ScreenGuis; `Assets.{Fx (14), Ui (7), Props (4), PumpkinPreview (with Rosette)}`; `ServerStorage.Templates.Pumpkin` 6 parts with WeightTag v2 Names; `Hub.People` (6), `FairPaths.SeedCart` and `CartRoute`, crates, marks, FreeDecor ×6; `BubbleChatConfiguration.Enabled` true; still 1 SpawnLocation; StreamingEnabled false |
| Test 2, substance | `--!strict` everywhere; no module over about 600 lines; no TODO; PlayerSchema byte-identical to the v39 mirror; one ProcessReceipt; no `PromptPurchaseFinished` on the client; AnalyticsService referenced only in `Services.Analytics` |
| Test 3, remotes | still 8 RemoteEvents, 7 handlers and 7 caller remotes (Garden_Plant has 2 call sites); every call site a literal `Remotes.<Name>:FireServer`; Ui_Notify rows 1-24 with the B3 layouts on both sides; no new remote |
| Test 4, world | ArrivalPoints moved, with `dot(SpawnCameraMark look, Slot1 − camera) > 0` and no part between the mark and Slot1 (a ray); the display's bottom at least 13 studs above ScalePlatform's top; PriceSign faces toward the gate (dot > 0); pathfinding Success still from spawn to the 6 gates, the CustomerMark, the stage steps and the board front with NPCs, crates and decor in place; NPCs at least 4 studs from walk lines; cart parts and FreeDecor non-colliding |
| Test 5, UI | Names per C1; ScreenInsets and DisplayOrder per C1; 44 px buttons; no Offset sizing on major elements; no TextBox; no U+2715 or Emoji 13+ glyph; in play the bubble never intersects the move or jump zones at 844x390 (device-view) |
| Test 6, tags and config | the C5 tags and counts; Balance keys per B12 with retired keys gone and none unused; Content Ribbons 6, Messages 24, Copy, Lines and Names present; every Audio id and NpcAnimations id loads (PreloadAsync Success); every Portraits id non-zero and Success |
| Test 7, performance | B13 caps; Showcase(1500) with NPCs idling, the cart moving and one full weigh-in: server Heartbeat ≤ 20 ms max; client within v1's band; Sounds pooled; continuous emitter rate ≤ 60/s |
| Test 8, boot | no errors or warnings from game scripts (Analytics silent in Studio); within 10 s Portraits load, NPCs idle, the cart Phase is set and the camera is set at arrival |

---

## F. Drop 2 note: the Weigh-Off (nothing built now)

- **Data: schema v2, additive.** Planned fields:

  | Field | Default | Purpose |
  |---|---|---|
  | `contest.firsts`, `contest.seconds`, `contest.thirds` | 0 each | contest rosettes kept |
  | `contest.entered` | 0 | |
  | `contest.lastRound` | 0 | the round window last entered |

  - `MIGRATIONS[1]` adds `contest` with these defaults and returns the table. `SCHEMA_VERSION` becomes 2.
  - Proven on a `_Studio_<tag>` store with a real v1-shaped profile, then schema-guard S2 and S3.
  - The schema snapshot is re-recorded after the Drop 2 release; after Drop 1 it stays v1 (89926e7981727ccb).
  - Drop 1 adds no field, so the migration starts from the exact v39 shape.
- **Rounds.**
  - A server-time window, `round = os.time() // Contest.RoundSeconds` (about 600), the same deterministic pattern as the restock.
  - Offset the ceremony by half a restock window so the cart and the ceremony never land together.
  - Each player's heaviest harvest within the round counts (GardenService.onHarvest already holds the weighed lbs).
- **Room left by Drop 1:**
  - **Notify:** Ui_Notify rows keep appending (25 and up for round start, standings and podium).
  - **Presenters:** WeighIn's moment queue and lock let a ceremony overlay join MomentGui.
  - **Host and ribbons:** the host already speaks fixed templates with DisplayNames. Content.Ribbons is the personal ladder; Drop 2 adds Content.ContestRibbons (a new numbered 1st/2nd/3rd set, distinct colours).
  - **Stage:** the plaza strip between the stage steps and the spawn pad stays clear of fairgoers for the podium.
  - **Server code:** the scale show, board, shouts and display move then into a new `StageService` (kept inside GardenService in Drop 1 to limit live-economy risk).
- **Design limits:** no entry fee, no betting, nothing lost by entering; everyone who entered gets a small bonus.

## Risk Areas

- **The proxy hides the server model locally.** If `LocalTransparencyModifier` is missed, two pumpkins z-fight. Mitigation: proxies exist only for own pumpkins; Test 8 checks one visible model per own slot; ScaleTo replication never resets the modifier.
- **Clients move server-owned NPCs, the cart and bunting locally.** A server CFrame write would snap them. Mitigation: no server script touches them (reviewer check), and they are anchored.
- **Camera left Scriptable.** Mitigation: WeighIn restores Custom on every exit path; the walkthrough aborts on it.
- **Bubble chat off means silent NPCs.** Mitigation: the Game Master asserts `BubbleChatConfiguration.Enabled`; FairLife warns once.
- **Audio was picked by metadata, not by ear.**
  - AmbientCrowd is a baseball crowd: drop it if an announcer is audible.
  - The Ripe music box may carry more than two notes.
  - Aiden's release review is the first ear; each row is a one-line swap to the listed fallback ids.
- **Default animation ids can change.** Mitigation: they are read from the Animate script and preloaded (Test 6).
- **`CreateHumanoidModelFromDescription` may refuse in Edit.** world-builder reports it; no third-party rig is inserted without the Game Master.
- **Analytics are invisible in Studio.** Mitigation: D8 checks the Studio log; live funnels appear in Creator Hub after release with delay.
- **Script count rises from 14 to 32.** Mitigation: focused modules, the literal FireServer rule (R1), and both reviewer lenses.
- **Ribbon economy.** The bonuses are small, monotonic and once each. economy-designer (Phase 3) can retune `Ribbons.CoinsPerRungLb`.
- **The Jack-o'-Lantern season ends 2026-11-01.** Drop 1 should be live within days; Drop 2 work must not delay it.
- **Live game.**
  - Never publish work in progress; Team Create autosaves do not go live.
  - Every Studio write chunk asserts the GameId and PlaceId.
  - Rollback: the Audience switch, or a Version History restore to v39.
- **Moving ArrivalPoint changes the v1 spatial facts.** Mitigation: the playtester manifest is updated (Test 4).

## Mobile Checklist

- [x] Every action has a touch path: the bubble buttons, tap-in-world on the pumpkin, plot, sign, keeper and crates, the chip, the bag, the satchel and the stall. Proximity opens the bubble without a tap.
- [x] UI is Scale-based with 44 px targets and text 14 px or larger. Nothing sits under the top bar, the thumbstick zone or the jump button (bubble clamp rule, Test 5).
- [x] Parts are under budget: about 459 of 520, hard limit 1,200; client-local parts 70 or fewer.

## Proposals for Aiden's release review (not gates; no build waits on them)

- Ribbon bonuses: one coin per pound of the rung (100, 250, 500, 1,000, 2,000, then 3,000, 4,000 and so on).
- Gold repeats every +1,000 lbs past 2,000.
- Names: host Hattie Marrow, keeper Pip Furrow, pony Turnip.
- The FairRecord moment fires only for a new server record of 500 lbs or more (the same rule as the host's fair-wide line).
- The 26 audio picks, by ear.

## WAITING ON AIDEN

- { "gate": "pricing", "ask": "Store copy for the three coin bags: show '+3,000 coins' / '+15,000 coins' / '+60,000 coins' instead of '+3,000 🟡' etc. (same items, amounts, ids and Robux prices; the coin glyph becomes the word, matching the painted Treats tab). Built with the word form; a one-line revert in Products if you say no. OK?", "since": "2026-10-11" }
- { "gate": "live_publish", "ask": "Drop 1 release: once every gate passes (reviewer, mirror-gate, playtester 8/8, drills D1-D9, computer-player, blind play, fresh eyes), review the before/after board and the weigh-in sequence, then press Alt+P in the Giant Pumpkin Weigh-Off Studio session.", "since": "2026-10-11" }

Sources (B6, A7 and the originality re-check):
- [AnalyticsService reference](https://create.roblox.com/docs/reference/engine/classes/AnalyticsService)
- [Funnel events](https://create.roblox.com/docs/production/analytics/funnel-events)
- [Economy events](https://create.roblox.com/docs/production/analytics/economy-events)
- [AnalyticsEconomyTransactionType](https://create.roblox.com/docs/reference/engine/enums/AnalyticsEconomyTransactionType)
- [Analytics event types and limits](https://create.roblox.com/docs/en-us/production/analytics/event-types.md)
- [Bubble chat (DisplayBubble on NPCs, client-only)](https://create.roblox.com/docs/en-us/chat/bubble-chat.md)
- [TextChatService reference](https://create.roblox.com/docs/reference/engine/classes/TextChatService)
- [DevForum: default R15 animation ids](https://devforum.roblox.com/t/roblox-emote-ids/1161079)
- Weigh-off search (real-world events only, no Roblox game found): [CP24, 2026-10-03](https://www.cp24.com/news/canada/2026/10/03/oh-my-gourd-bc-giant-pumpkin-weigh-off-comes-down-to-1-pound-difference/)
- Restock-countdown trackers for Grow a Garden: [addons.mozilla.org](https://addons.mozilla.org/firefox/addon/grow-a-garden/)

ARCHITECTURE COMPLETE