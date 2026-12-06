# Giant Pumpkin Weigh-Off: Drop 5 rebase onto 4.1.1 — Architecture Document
Cycle: giant-pumpkin v2 drop 5 "The fair's games", rebase onto the live build (report 185) | Studio: not provided (no Studio call made; the session last read c434c83a-6f50-40f8-93a5-aefc0a7f4dea, drop 4.1 decision 51) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/185-roblox-architect-drop5-rebase.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (report 126 + GM decisions 1-8, read whole), rebased onto architecture-v2-drop4-1.md (GM decisions 1-60) and src-mirror/ at 5c17de9 (= live v586) | Task: TYPE C (a delta to an accepted blueprint): rebase the accepted Drop 5 blueprint onto what is live now, and say exactly what in it changes
Task type: C-HYBRID | Genre: the existing game, Giant Pumpkin Weigh-Off (a cozy pumpkin-growing fair); Aiden chose it, and this is its next content drop
Feature: The fair's games (Drop 5), rebased onto Drop 4.1 "The fair comes alive" (v570) and Drop 4.1.1 "The top row yields" (v586)
Kits: T-Interactive/kits/README.md (Drop 5 uses none) | Content label target: Minimal
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle giant-pumpkin v2 drop 5 (report 126, online 2026-10-15); the rebase changes neither the loop, the metadata nor the place structure
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 870 (hard limit 1200; actual before this cycle 827)

## How to read this rebase

- **Format.** This is a delta to `architecture-v2-drop5.md` (call it "the blueprint"). It wins wherever the two differ. Anything not named here stands as the blueprint and its GM decisions 1-8 wrote it.
- **References.** Every `file:line` is today's mirror (src-mirror/ at 5c17de9, which equals live v586). The server is byte-identical to 913f539, saves are schema v3 (63511b45536c0867), and the Map is 827 parts with 83 FolkMark Attachments.
- **What moved under Drop 5 since 913f539:**

| Module | At 913f539 (the blueprint's CURRENTLY) | Today | Changed by |
|---|---|---|---|
| FairClient | 273 lines | 384 | 4.1: the folk modules and the Loading moment. 4.1.1: the yield sources, and Hud.onRender as the last render step |
| ActionBubble | 871 | 1,069 | 4.1 S2: addProvider, mode Talk, providers rank after the stall, #63. 4.1.1: focusedOffer |
| ClientState | 1,097 | 1,129 | 4.1.1: guiRect (531-534) and FootprintSink (168-175) |
| Hud | Drop 4 | 1,458 | 4.1.1: four yield units, the sources, the beats that win |
| FairLife | 840 | 1,250 | 4.1: release, onCheer/onWatch, headClearAt, lastLineAt, badges, S3. 4.1.1: footprints |
| Season, PatchView, WeighIn | Drop 4 | 823 / 767 / 946 | 4.1 fix rounds 5-6 (splashPoint, introDue), the busy check, cheer(kind) |
| Balance / Content | Drop 4 | 692 / 2,295 | 4.1: Loading, Folk, FolkTalk, 48 lines, LoadingCards, FairFolk, FolkRoutes, FolkLineWhen. 4.1.1: RowYield and four hook names |
| New in 4.1 | — | LoadingScreen 1,335, FairShowcase 499, FolkRules 966, GrowerBeds 646, FairFolk 1,918, FolkTalk 696 | 4.1 |
| Unchanged since 913f539 | GoalPicker 696, CountrysideLife 909, Notify, Sfx, RibbonsPage, PlotSigns, Trail, Fx, all 13 server scripts (Main 401, PlayerData 1,500, PlayerSchema 199 / djb2 2905333482) | same | — |

**The rebase in twelve lines:**
1. **Saves first.** Schema v4 ships alone as **Drop 4.2, "the save update"** (target Sat 24 Oct). Drop 5 is then built behind a live switch, `Balance.Fair.LiveEnabled`. This is the cheapest robust guard against Aiden publishing a build in progress (see Protection).
2. **Offers.** 4.1 S2 already built `addProvider`. Drop 5 adds modes, buttons, a rank by mode (Game and Kite 1, Cheer 2, Prop 3, Talk 4), a richer view, the pressed button, and #95's clearance.
3. **The Fair Card is the goal chip,** which is already a yield unit, so it yields like any goal. Its full-card line and its punch count are beats that win. Its punch card runs as a short "Punch" moment.
4. **No require cycle.** GoalPicker receives the card through a registered source. The blueprint's FairCard → Hud dependency would have closed the cycle Hud → GoalPicker → FairCard → Hud.
5. **The card's introduction and HostFeatured wait out the host's greet and line gap** (4.1 fix round 6's lesson). FairLife needs no change, and #14 is already fixed in it.
6. **The Guess cart stands on Fern's and Theo's S1 trip crossing (z −85).** The crossing moves between the two race boards, and the marks keep their ids.
7. **W4's grower moves stand.** H_FERN and H_MABEL move with the growers and are re-proved. W4 does not fix #94.
8. **No new walker routes.** Instead the people talk about the games: nine lines and two new line conditions.
9. **The regatta's racers stay the named growers.** S8, "one person, one place", is cut first.
10. **The programme gains eleven LoadingCards rows,** two FairShowcase rules and one wait-list entry in LoadingScreen.
11. **#64 becomes a runtime fix in Main** (collision groups). #95 and #96 fold in. #94's code half is S7. #92 must not get worse.
12. **Unchanged:** the v4 shape, the 15 remotes (plus the switch check), Map 870 of 880, and the MUST/SHOULD cut (with additions). Scripts 69, client-local 290, per-frame movers ≤ 86.

**4.1's "Drop 5 under 4.1" amendments, decided:**

| # | Amendment | Decision |
|---|---|---|
| 1 | Client-local 290, Map 870, Hub 205, scripts 69 | Adopted |
| 2 | Drop 5's FairLife items apply to the host; FairRacers reads name and shirtHex from FairFolk; people at the games are FolkRoutes rows | Adopted for the first two. No FolkRoutes for the games (B3) |
| 3 | addProvider and #63 exist if S2 shipped | S2 shipped: both are done. Drop 5 adds only modes and ranks |
| 4 | W4 drops #64 (done); the H_ marks move; Test 4 re-proves; W1/W3/W8 touch no mark | #64 is **not** done (decision 51): it becomes a runtime fix in Main. The rest is adopted |
| 5 | The programme rows | Adopted, in a different shape (B6) |
| 6 | The finale pause gathers through 4.1's spots | Moved to build 2, which owns the finale ceremony. Drop 5's pause only stops games |
| 7 | Test 7 adds 4.1's people; fresh eyes keeps the people questions | Adopted |
| 8 | Start after 4.1's Alt+P, on 4.1's code | Superseded: Studio work starts after the season opens (Fri 23 Oct), on v586's code, schema first |

## Overview

Drop 5 is still five free games and a daily Fair Card in the fair's quiet corners. Since its blueprint, the fair has gained people with routines on proven walk legs, growers' giants in the free beds, a loading programme, and a HUD top row that fades under the people's lines. Drop 5 now has to share three things with them:
- **The bubble.** Drop 5's game, prop and cheer offers compete with "Say hello".
- **The ground.** The Guess cart stands on a walker leg, and every new seat, spot and prompt must keep clear of the legs.
- **The words.** The people should mention the games; the growers' racers must not contradict the growers' routines; the Guess must not contradict the growers' stated pumpkins.

Saves move to v4 while Aiden is known to publish builds in progress, so the schema goes live first and alone, and Drop 5 stays dark on live servers until its last preflight write.

## Feature Scope (delta)

- **Flavour:** C-HYBRID, unchanged.
- **Actuals today:**
  - Map 827 (Hub 199, FairPaths 34, FestivalField 55); 53 scripts; 10 RemoteEvents; schema v3.
  - FolkMark 83; FairNpc 6.
  - Client-local measured 112 (4.1 scene a) and 91 (scene b) of the 205 line.
- **Agents (changed):**
  - The experience-designer builds the four bubble buttons, GameGui and CardGui **before** the scripter's client hunks land, because ActionBubble's `need` and FairClient's waits depend on them.
  - The world-builder moves and re-proves FolkMarks.
  - The luau-scripter and luau-reviewer run a small extra release, Drop 4.2.

## Content Label

Minimal, unchanged. The nine new folk lines carry no name and no placeholder, and each is 50 characters or fewer (4.1 B5). The eleven programme rows carry no price, Robux, pass, "hurry" or seconds (4.1 A1's content rules). "Counts double" describes a deterministic punch, not a chance multiplier. PolicyService descriptors: none.

## Kit Composition

None (`kits/README.md` lists petsim only, whose `hardened` tree is still unbuilt; it does not fit).

## A. Experience (changed rows only)

### A1. The Fair Card

- **The introduction's due check.** It is the blueprint's conditions plus:
  - `FairOpen` is true;
  - `FairLife.greeting()` is false;
  - `os.clock() − FairLife.lastLineAt() ≥ Balance.Npc.LineGapSeconds`;
  - the player stands within 40 studs of the own ArrivalPoint at that moment.

  Only then does FairCard call `FairLife.greetAt(HostMark, "HostFairGames")` and mark the intro done.
  - **Why:** greetAt returns at once while another greet runs (FairLife.luau:699-703), and FairLife.say drops a non-priority line inside the 6-s gap (tryLine, FairLife.luau:566-570). Both would silently spend the intro.
  - This is Season.introDue's rule (Season.luau:686-705). Unlike Season.checkIntro (707-717), the 40-stud test sits inside the due check, so the intro is never spent away from the gate.
- **HostFeatured follows the same waits,** said through `FairLife.stageLine` (738-742). It plays once per visit on the featured game's first day, when the player is within `Npc.WatchRadiusStuds` (45) of `Hub.Podium.PodiumMark`.
- **The spotlight and the yield.** During the card's 60-s spotlight, the host's greet bubble makes the chip faint for up to its 15.5 s. This is accepted, as decision 55 Q1 ruled for the arrival: the line is read first, then the chip.
- **Where it shows, against the yield.** Every new HUD piece was checked against Hud's four units:
  - **The chip.** The FairCard goal **is** the GoalChip unit (Hud.luau:118), so it yields like any goal. Two of its beats win, by Hud's rule (339-348; handoff 179 4.4):
    - the full card's done line, which uses reason "done" and is already a beat (Hud.luau:824-827);
    - the punch's count, a new reason "punch" (Script Modifications, Hud). This matters because a Guess reveal lands at a round's end, while the host speaks at the stage.
  - **CardGui is not a unit.** Its panel is a ClientState panel ("Card"), and an open panel keeps the row full (Hud.luau:1317).
- **The punch moment** runs as `ClientState.beginMoment("Punch")` for its 1.6 s, as Season runs its PrizeBanner as moment "Banner" (Season.luau:453, 483).
  - **Why:** the punch card slides in at the top left, which is exactly where HudGui.EventChip stands under the row on a phone (Hud.luau:571-577). FairEvents hides the chip while any moment runs (FairEvents.luau:116), and FolkTalk holds lines in moments (FolkTalk.luau:265).
  - **Cost, accepted:** the action bubble closes for the punch plus `WeighIn.ShowWaitSeconds` (0.5 s).

### A3. Game mode and the bubble's offers

- **`Hud.stepAside` / `stepBack`** (Hud.luau:850-885) gain FairPlay as a second caller. The state is one boolean, so there must be one owner at a time:
  - FairPlay calls stepAside only after its own `beginMoment("FairRound")`, and stepBack before its `endMoment`.
  - WeighIn's full weigh-in (WeighIn.luau:676-680) cannot start during a round, because `chooseFocus` returns −1 while busy (ActionBubble.luau:281-283).
  - No Hud change is needed.
- **Offers, against "Say hello":**

| Mode (provider) | Rank (`Balance.Bubble.OfferRank`) | Offered when | E (prompt) | Buttons |
|---|---|---|---|---|
| Game (FairPlay: regatta, pull, guess) | 1 | Within `Ui.PromptDistanceStuds` (12) of the game's GameStart; the game enabled; `FairOpen`; it can start now. Otherwise no offer, and the sign or dock board says why | the GameStart's StartPrompt | GameButton |
| Kite (FairPlay) | 1 | At the KiteStand's StartPromptAnchor, as Game | StartPrompt | GameButton (Fly), LookButton |
| Cheer (FairPlay, S4) | 2 | A race is Racing, the player is not in it, and the player is within `Regatta.CheerStuds` (40) of PondCentre | none (button only) | CheerButton |
| Prop (PropLife) | 3 | Within 12 studs of a PropReaction, SitSpot or RideSpot anchor whose cooldown is ready | its ReactPrompt or SitPrompt | PropButton |
| Talk (FolkTalk, 4.1 S2) | 4 | As today (FolkTalk.luau:420-445) | TalkPrompt | TalkButton |

- **How the ranks apply:**
  - Providers still rank after the own slots, the Prize bed and the stall (ActionBubble.luau:307-339, unchanged).
  - Within a rank, the nearer offer wins.
  - The talk target's badge footprint (FolkTalk.luau:573-587) already follows the focus, so it drops whenever a higher rank wins.
- **Why ranks rather than distance alone.** `bestOffer` picks the nearest offer today (ActionBubble.luau:184-203). Rosie's and Bert's field lanes (x 89 and 91.5) pass 8.5 and 6 studs from the GuessAnchor (97.5, 1, −82). A walker inside 12 studs would take the bubble from "Guess" for as long as it was the nearer.
- **The world rule that stops ranks from hiding a person** (World Layout): no GameStart, PropReaction, SitSpot or RideSpot within 14 studs (12 + 2) of a FolkMark where a person stands still.

### A4. The Pumpkin Regatta

- **One source for the racers' names and colours** (4.1 amendment 2):
  - FairRacers keeps `id`, `paceSeconds` and `cropId`.
  - The name comes from `Content.FairGrowers` (Fern, Theo, Mabel, through their FairFolk growerIndex) or from `FairFolk.name` (Rosie, Bert).
  - `shirtHex` comes from FairFolk (Content.luau:1670, 1686, 1702, 1731, 1756):

    | Racer | Shirt |
    |---|---|
    | fern | #c8653a |
    | theo | #6f8f3a |
    | mabel | #d9b84a |
    | rosie | #e3699b |
    | bert | #c9a46a |

  - The blueprint's Mabel #3d7bd9, Theo #d0453a and Fern #4fa84a were guesses. The baked paddlers and the standings dots use the real colours.
- **The racers against the people:** B4.
- **The DockBoard.** At (93, 9, 76), a BillboardGui projects into the HUD row from the StartPromptAnchor (93, 2.5, 72) on a phone: 6.5 studs up and 4 ahead.
  - Anchor it low enough to stay under the row from the StartPromptAnchor at 844x390 and 667x375, for example (93, 5, 79). Test 5 measures this.
  - Only if a frame still shows it under the row does Regatta register a yield source (`Hud.addYieldSource`, kind "Card", speaker "Dock"), as FairClient registers FolkTalk's.

### A7. Guess the Weight

- **The stand's place is unchanged.** The walkers' crossing moves (B1, World Layout).
- **The question names the crop, not a grower.**
  - `GuessQuestion` becomes "How heavy is this {crop}?". The stake card shows only the "?".
  - The `GuessGrower` attribute and the row's grower rotation are dropped.
  - **Why:** 4.1's growers state their own pumpkins: "My Jarrahdale's 900 lbs.", "My Cinderella's 350 lbs." and "My Sugar Pie is 120 lbs." (Content.luau:973, 982, 990). Each also grows a named Prize giant in the field. "How heavy is Theo's pumpkin?" over a 400-lb Lumina invites the wrong recall.
- **The yardsticks are corrected.** The blueprint's "six Prize giants of known weight" no longer holds:
  - In a solo server, five of the six beds hold growers' giants whose weight shows nowhere, by 4.1's design.
  - Every Prize giant follows the Prize curve (0.6 × cbrt(lbs), 3-20 studs), not the mystery pumpkin's D = cbrt(lbs).
  - The fair yardsticks are the player's own weighed pumpkins (the same curve, with weight tags) and the avatar.
  - The Guess panel therefore adds `GameGui.Panel.Guess.HintLabel`, "Your heaviest: {lbs} lbs {crop}", using the existing Copy row `RibbonsHeaviest` with Heaviest and HeaviestCrop.
  - The "not a lottery" argument otherwise stands.

### A10. Props

PropLife is a provider through 4.1's `addProvider` (mode Prop). Its bubble stands **beside** the cow, nest box or seat, never over it (#95's clearance): the cow's head turn is the reaction the player asked to see.

### A12. The goal chip

GoalPicker gets the card through `GoalPicker.setCardSource(...)`, which FairCard.init calls (Script Modifications). The standing, the tie order and the done line are as the blueprint wrote them.

## B. The fair's people and the games (new: 4.1 did not exist when the blueprint was written)

### B1. The places against the walkers (83 FolkMarks, 132 proved legs)

| Drop 5 place | Nearest FolkMark or leg today | Verdict | Action |
|---|---|---|---|
| Mill Pond (dock x 90..96, z 70..134) | C8 (62, 35), the family's linger, 47 studs from the dock's north end. No leg enters GlasshouseGarden | clear | none |
| **Guess stand** (cart (105, 0, −82); footprint x 99..111, z −88..−76 with an 11.4-stud pumpkin; GuessAnchor (97.5, 1, −82)) | trip_fern and trip_theo walk X_V2at (95.02, −85) → X_V2b (101, −85) → X_V2c (127, −85) and back (Content.luau:1997-2011, 2049-2065; marks in report 141 table 1 and report 159). The leg runs 3 studs inside the footprint's edge. X_V2b itself stands inside the footprint. The leg passes 3 studs from the GuessAnchor | **CONFLICT:** a grower walks through the cart and the mystery pumpkin, and the leg's BODY proof fails once the cart stands | move the crossing (World Layout 1) |
| Duck pond and nest (−3, 0, −143); 16 DuckSpots | No leg in the countryside. Three spots are at risk: spot 4 (the Records Board's foot) is beside H_BOARD (−12.5, −45.5), where the board regular lingers most of each round. Spots 1-2 (the green's picnics) may sit near the family's green crossing (X_N6C7 (−9, −10), X_N6C7b (−10.5, 9), X_N6C7c (−12, 29)) and its P4-P5 leg at x −10. Spot 6 (the field's hay bench, (100, −126)) is 8.5 studs from the R6-R5 lane | check | the interaction-point rule (World Layout 4) |
| Pull lanes and the access track (x 73, z −48..−122) | X_E1 > X_E2 crosses the track's mouth on the North Walk at z −41.5 | clear (walkers cross; nobody stands there) | none |
| Kite Hill, the stubble gate (97, 0, 0), the track | The way from the StageYard to the fence opening (67.75, z −6..6) passes 6 studs from Fern's new home (58, 12) | clear | none |
| Orchard (x −190..−124), Plots 7-8 (x −107..−69), the road west | The westmost marks are X_N1W and X_S1W (−44, ±41.5) | clear | none |
| Signpost (Hub, behind the WeighCameraMark, x 15) | The family's green crossing at x −9..−12 | clear (proved at stage A) | none |
| W1-W15 | W1, W3 and W8 touch no mark. W4 moves two marks (B2). W7 makes bales solid, W11 raises the hedge strips, W13 moves CornStalks_02 and PumpkinRow_02 | re-prove | d41-36 over all 132 legs after stage A and after stage B: 0 failures |

### B2. W4 and the growers' row (the gathering marks and the trolleys)

- **W4 stands** (GM decision 3): Fern to (58, 1, 12), Theo stays at (58, 1, 20), Mabel to (58, 1, 28), with the trolleys 3 studs behind at x 61.
- **The marks move with them, keeping their MarkIds** (4.1 decision 7):
  - H_FERN (58, 14) → (58, 12);
  - H_MABEL (58, 26) → (58, 28);
  - H_THEO is unchanged.
- **Re-prove in both directions** (open dressing, plus Halloween while it lasts): H_FERN > X_Y1 (50, 30.5), 20.2 studs; X_Y1 > H_FERN; H_MABEL > X_Y1, 8.4 studs; X_Y1 > H_MABEL.
- **The subject rule at H_FERN (58, 12)** is re-run with d41-42 at D 4, 8, 14 and 20. She must stand behind the pumpkin, never in front.
  - From the camera at x ≈ 19 she moves from about 19.7° to 17° off the axis. That hides her behind a D 20 pumpkin's edge (about 20°) and leaves her beside a D 14 one (about 15°).
  - If any D puts her in front, Fern stays at (58, 14) and only Mabel moves (spacing 6, then 8).
- **The gathering.** C2, C5, C6, C9 and C10 are untouched, and Gathered 5 stands.
  - C7 (59, 32), the family's linger, ends 4.1 studs from Mabel's new home. The rule is "4+ apart", so it holds by 0.1; the stage A proof reports it.
  - The family's S5 > C7 leg passes 3.9 studs from Mabel (walkers are exempt), and Mabel's trolley (61, 28) is 4.5 studs from C7.
- **The S1 TrolleyCard** rides on the moved trolleys. The 12 tap-trail routes to the Podium ViewMark re-run against the trolleys (buglist #28's check).
- **W4 is not #94's fix.** Badges are pixel-sized billboards about 90 px wide or more ("Fair grower" at 14 px). From the ViewMark (39-50 studs), 6 studs of spacing is about 37 px on an 844x390 phone, and 8 studs about 50 px, so neighbouring badges still overlap. The code half is S7.

### B3. Do walkers visit the new places? No: it is not cheap

- A route to a game place needs new FolkMarks and legs proved in two dressings.
- It needs the people subject rule, because the pond's north bank and the stubble track lie inside the weigh-in cone.
- It needs a per-round choice of route that FolkRules and FairFolk do not have: a row has one route, one away route and one rota trip (FairFolk.luau:1053-1068).
- The cheap life at the games: the people talk about them (B5), and the racers are people the player has met (B4).

### B4. The regatta's racers against the walkers and growers

- **In place: never.**
  - No FolkRoute enters the Glasshouse Garden, and the nearest stand-still mark is C8, 47 studs from the dock.
  - The race camera at (80, 14, 102) looks +X over the lanes, and the north-bank benches at (112 and 140, 0, 64) look +Z over the pond. The growers' row (x 58), the stage yard and the field are behind every race view.
- **In time: yes.**
  - A race runs whenever a player starts one. Its racers (Mabel, Theo, Rosie, Fern, Bert, in Content order) are the same people FolkRules places at the row, the stage or the field by the round clock: Rosie tends Bed 4 about 7 minutes a round, and the gathering (τ 520-534) holds C9 and C10.
  - A player who walks from the pond to the stage (about 10 s) can find Rosie there while her boat still paddles.
- **S8, "one person, one place"** (cut first). While `MillPond.RaceState` is Gathering, Racing or Done, a person whose FairFolk id fills a lane (`Lane<k>Racer` → the FairRacers id) is away racing:
  - FairFolk takes it out of view the first moment it is off screen or beyond `Folk.FarStuds`. A clone parks (FairFolk.luau:547); an adopted grower fades to LocalTransparencyModifier 1, as switchRoutes already does (1093-1100).
  - While it is away, its trolley shows the "Back for the bell" TrolleyCard (extending 1363-1367).
  - It returns at RaceState Idle, again only while off screen.
  - Nobody vanishes on screen. A person the player watches through a whole race stays: accepted.
  - Cut: the double presence is accepted, because the race views never hold the people's places.

### B5. The people talk about the games (Content rows; FolkRules conditions)

| Key | Speaker, pool position (after the greeting) | Words (characters) | FolkLineWhen |
|---|---|---|---|
| RosieGames | rosie, 2nd | "Paddle when the ring turns green. Steady wins!" (46) | game:regatta |
| MabelGames | mabel, 2nd | "Race me on the Mill Pond. I'm hard to beat!" (43) | game:regatta |
| TheoGames | theo, 2nd | "Guess the Weight at the field gate. I'm close!" (46) | game:guess |
| TheoPull | theo, 3rd | "Tractor Pull: keep the needle in the green!" (43) | game:pull |
| FernGames | fern, 2nd | "The ducklings wander off every day. Help them!" (46) | game:ducks |
| BertGames | bert, 2nd | "Kite Hill's a long walk. Worth it for the view." (47) | game:kite |
| FamilyCard | parent, 2nd | "Every fair game punches your Fair Card!" (39) | fair |
| KidDucks | child, 2nd | "I found a duckling! It followed me home!" (40) | game:ducks |
| BoardGuess | board, 2nd | "I guessed a pumpkin's weight at the field gate." (47) | game:guess |

- **Pools.** Each key goes into its FairFolk row's `lines` at the position shown (Content.luau:1671, 1687, 1703, 1716, 1732-1740, 1757-1765, 1777-1785, 1797). Placing them second is deliberate: a person speaks at most once per 90 s, so the games come up early in a visit. The folk lines go from 48 to 57.
- **New conditions:**
  - "fair": FairOpen is true and FairPaused is false.
  - "game:<FairGames id>": "fair" holds and that row is enabled.

  A cut game's lines never play, and nothing is said during the finale pause or while the live switch is off. The experience-designer may change the words, never the keys; the reviewer reads every line.

### B6. The loading programme (Content.LoadingCards; FairShowcase)

| id | rule | priority | icon | picture (Portraits.Loading) | name / when / lead (Copy keys) |
|---|---|---|---|---|---|
| fairgames | dates, from 1793577600 (Mon 2 Nov 00:00 UTC) to 1794585600 (Fri 13 Nov 16:00 UTC) | 96 | Items.FairCard | Regatta | LoadGamesName / LoadGamesWhen / LoadGamesLead |
| featured_guess, featured_ducks, featured_regatta, featured_pull, featured_kite | featuredGame (`game` = the id) | 88 | Items.Game_<id> | Guess, Ducks, Regatta, Pull, Kite | LoadGameName / LoadFeaturedWhen / Load<Id>Lead |
| day_guess, day_ducks, day_regatta, day_pull, day_kite | dayGame (`game` = the id) | 60 | Items.Game_<id> | as above | LoadGameName / LoadDayGameWhen / Load<Id>Lead |

- **The rules:**
  - **featuredGame:** `FairRules.featuredAt(t)` is the row's game, the game is enabled, and `FairRules.pausedAt(t)` is false.
  - **dayGame:** the new pure `FairRules.dayGameAt(t)` is the row's game. That function takes the enabled games other than the featured one, in Content order, and picks index `utcDay(t) % count + 1`; it returns nil while paused.
  - Both return the values { game = displayName }.
- **The fairgames row avoids the 98-priority Halloween weekend row** (which ends Mon 2 Nov) and leads the page through the Regatta's featured week. Rows ship only with Drop 5, so no row can spoil the games before the release.
- **The programme it gives (UTC, at a clock with no evening running):**

| Clock | Rows |
|---|---|
| Thu 5 Nov 12:00 and Sat 7 Nov 12:00 | fairgames, season, featured_regatta, week (or encore), evenings |
| Fri 13 Nov 17:00 | season, featured_pull, week (or encore), evenings, day_<id> |
| Sat 28 Nov, 17:50-18:20 (the finale pause) | the game rows hide; finaleday leads until 18:00 |
| From Mon 30 Nov | over, featured_<id>, day_<id>, weighoff, grow |

- **Copy:**

| Key | Words | Length (limit) |
|---|---|---|
| LoadGamesName | "New: the fair's games" | 21 (24) |
| LoadGamesWhen | "A new Fair Card every day" | 25 (30) |
| LoadGamesLead | "Race a pumpkin boat on the Mill Pond!" | 37 (60) |
| LoadGameName | "{game}" | at most 16 filled (24) |
| LoadFeaturedWhen | "Counts double this week" | 23 (30) |
| LoadDayGameWhen | "Punches your Fair Card" | 22 (30) |
| LoadRegattaLead | "Paddle on the beat and race the fair's growers." | 47 (60) |
| LoadGuessLead | "One guess a day at the mystery pumpkin." | 39 (60) |
| LoadDucksLead | "Ducklings hide every day. Lead them home." | 41 (60) |
| LoadPullLead | "Pull a sled of your pumpkins down the lane." | 43 (60) |
| LoadKiteLead | "Fly a kite on the windmill's gusts." | 36 (60) |

- **Pictures:** five new `Portraits.Loading` keys (Regatta, Guess, Ducks, Pull, Kite), 960 x 540 real frames taken by the GM at stage B. Kite may start from report 140's capture 04.
  - `configProblems` needs all five even if S1 or S2 is cut: a cut game's rows stay but never show (its `enabled` is false).
- **The page's code does not change.** `LoadingScreen.client.luau:82` (SHARED_MODULES) gains "FairRules", because FairShowcase now requires it, and every module there is waited for within the cap (948-968).

## Service Architecture (delta)

- **69 scripts** (65 with S1 and S2 cut): 53 today plus the blueprint's 16. 15 RemoteEvents (14 without S4).
- **Modified by Drop 5:**
  - Server: Main, Analytics. PlayerSchema and PlayerData ship earlier, in Drop 4.2.
  - Shared: Balance, Content, Portraits, FairShowcase, FolkRules.
  - ReplicatedFirst: LoadingScreen (one line).
  - Client: FairClient, ClientState, GoalPicker, Hud, ActionBubble, Notify, FolkTalk, FairFolk (S8 only), CountrysideLife, Sfx, RibbonsPage, PlotSigns (S5).
- **Moved to unchanged:**
  - FairLife: its API carries the new host lines, and #14 is already fixed.
  - GrowerBeds, Season, PatchView, WeighIn, and the whole of 4.1.1's yield in Hud (only renderChip changes).
- **The require graph, no cycle:**
  - FairCard requires GoalPicker and never Hud. GoalPicker requires no Drop 5 module (FairCard registers itself).
  - FairShowcase requires FairRules, which requires only Balance, Content, SeasonCalendar and DayMath.
  - FairPlay requires Hud and ActionBubble. FolkTalk requires nothing new.
- **Assets.** The game props (PumpkinBoat, RacerBoat_<racer> x5, Paddle, PedalTractor, PullSled, SledPumpkin, Kite, Duckling) go to a new folder, `ReplicatedStorage.Assets.Games`, not Assets.Props. Why: `Loading.FirstMinuteAssets` preloads Props at every join (Balance.luau:604), and the arrival never needs them. GustStreaks, DuckHop and CheerPuff stay in Assets.Fx, which keeps its place in the preload.

## Script Modifications (against today's mirror)

**FairClient (LocalScript)**
- **CURRENTLY:** 384 lines (273 at 913f539); 4.1 and 4.1.1 changed it.
- **CHANGE:**
  - REMOTE_NAMES (35-46): add the five Fair_* remotes.
  - SHARED_NAMES (48-49): add "FairRules".
  - CLIENT_FX_FOLDERS (51-52): add "Games".
  - guis (83-90): GameGui and CardGui are waited for at most `Balance.Ui.OptionalGuiWaitSeconds` (10), and are optional.
    - **Why:** screenGui() waits forever (78-82), so one missing new gui would stop the whole client before the HUD started. The six existing guis keep their hard wait.
  - requires (92-119): add PropLife, FairCard, FairPlay, Regatta, TractorPull (S1), KiteHill (S2), GuessStand and Ducklings.
  - Starts:
    - after FolkTalk (212-216) and before the yield registration (217-223), in this order: PropLife, FairCard, FairPlay, Regatta, TractorPull, KiteHill, GuessStand, Ducklings;
    - FairCard starts only with CardGui; FairPlay, the three game modules and GuessStand start only with GameGui;
    - ButtonFeel (224-233) takes each new gui that was found;
    - Notify stays last.
  - renderSteps (318-334): insert FairPlay, Regatta, TractorPull, KiteHill, Ducklings and PropLife **before** `{ "Hud", Hud.onRender }` (333). Hud must stay the last step so the footprints are this frame's.
  - secondSteps (335-353): add FairCard, FairPlay, GuessStand, Ducklings and PropLife before Notify (352).
- **EDGE CASES:** without CardGui there is no card source, so GoalPicker shows no FairCard goal. The Loading moment (238-302) is untouched.

**ClientState**
- **CURRENTLY:** 1,129 lines. 4.1.1's guiRect and FootprintSink are not touched.
- **CHANGE** (the blueprint's hunks, re-anchored):
  - RemoteSet (140-151): add the five Fair_* remotes.
  - Guis (153-160): add GameGui and CardGui, both optional.
  - SECTION_ORDER (202-209): add "Fair" and "FairShared".
  - PLAYER_EXACT (216-248): add Card*, FairRound*, Guess*, Ducks*, Kite* and Pull*.
  - PLAYER_PREFIXES (249-254): add Pennant_ and Best_.
  - SHARED_EXACT (255-277): add FairDay, FairFeatured, FairPrize, FairPaused, **FairOpen**, DuckDay, GuessCrop, GuessOpen and GuessDayShown (no GuessGrower).
  - SHARED_PREFIXES (278-284): add DuckSpot.
  - Getters: card(), fairShared(), guess(), ducks(), round(), and fairNow() = seasonNow().
  - New: `fairLines(): { fair: boolean, games: { [string]: boolean } }` for FolkTalk.
  - New (S8): `raceRacers(): { [string]: boolean }`, read from `Map.GlasshouseGarden.MillPond`'s RaceState and `Lane<k>Racer`.
- **EDGE CASES:** a missing FairOpen reads false (the fair is closed).

**Hud**
- **CURRENTLY:** 1,458 lines; 4.1.1 rewrote the top row.
- **CHANGE:**
  1. The bar kinds at Hud.luau:792-793 (the blueprint's "line 439") gain "FairCard".
  2. In renderChip (781-846), reason "punch" draws as "update" and sets `_chipBeatUntil = os.clock() + Balance.Motion.CountMinSeconds`, so a punch's count is never faint. The header's list of beats (34-36) names it.
- **No change:** no new unit (118), no new yield kind (119), no new source in MUST.
- **EDGE CASES:** a punch while the chip steps aside (in a round) does nothing visible, because a hidden unit is not tested (387-394).
- **INTERACTION:** stepAside and stepBack have one owner at a time, held by the moment lock (A3).

**GoalPicker**
- **CURRENTLY:** 696 lines, unchanged since Drop 4.
- **CHANGE** (the blueprint's hunks, plus):
  - `GoalPicker.setCardSource(source: { introduced: () -> boolean, spotlightUntil: () -> number, openPanel: () -> () })`, called by FairCard.init. GoalPicker never requires FairCard.
    - **Why:** Hud requires GoalPicker (Hud.luau:49), and the blueprint has FairCard depend on Hud. GoalPicker → FairCard → Hud → GoalPicker would be a require cycle.
  - TIE_ORDER (70): Ribbon 1, Prize 2, Plot 3, FairCard 4, Index 5.
  - Goal.kind (44): add "FairCard".
  - candidates (253-264): add the card goal from the source.
  - isDone and doneView (312-364): add FairCard.
  - tap (610-651): a FairCard goal calls source.openPanel().
  - `noteFairCardFull(prizeText)`: shows a FairCard done view with reason "done" for `Goals.DoneShowSeconds` once no moment runs (evaluate's busy rule at 395), then re-picks. It waits through a round's result rather than dropping.
  - onChanged (595): its reasons gain "punch", emitted instead of "update" when the shown FairCard goal's holes rise and no moment runs.
- **EDGE CASES:** with no source registered, there is no FairCard candidate.

**ActionBubble**
- **CURRENTLY:** 1,069 lines. The blueprint's addProvider, provider ranking after the stall, PromptTriggered delegation and #63 are **already built** (4.1 S2; header 22-30). What remains:
  - Offer (51-57): add `clearStuds: number?`. The view becomes `{ label: string?, status: string?, picture: string?, gameId: string? }`.
  - Provider (62-67): `activate(offer, button: string)`.
  - MODE (73-81): add Game, Kite, Prop and Cheer.
  - MODE_BUTTONS (85): add Game {GameButton}, Kite {GameButton, LookButton}, Prop {PropButton}, Cheer {CheerButton}.
  - WIDTH (90-102): add the four buttons' design widths, from the experience-designer's handoff.
  - LABEL_COPY (104-115): add GameButton "ButtonPlay", LookButton "ButtonLook", PropButton "ButtonPat" and CheerButton "ButtonCheer". These are fallback words only; providers word every offer.
  - bestOffer (184-203): compares `Balance.Bubble.OfferRank[offer.mode]` first (a missing mode ranks last), then the nearer.
  - render (478-491): on a provider button that has them, it writes StatusLabel from view.status and Portrait from view.picture, and the bubble's GameId hook from view.gameId (or "").
  - activateOffer (205-213) takes the pressed button. bindButtons (658-667) passes each button's name. PromptTriggered (1003-1004) passes `MODE_BUTTONS[_mode][1]`.
  - place (786-851) and onRender (902-904): pass the offer's clearStuds. The bubble's near edge then stands past the target's projected half-width (`camera.CFrame.RightVector * clearStuds`), plus SIDE_GAP_PX (122). This is **#95's fix**. Slots, the Prize bed and the stall pass 0.
- **EDGE CASES:** init's loop (940-949) calls `ClientState.need` on every LABEL_COPY button, which errors on a missing child (ClientState.luau:514-520). So the four buttons must exist in `ActionGui.Bubble.Buttons` before this hunk lands (Build Order).
- **INTERACTION:** FolkTalk's activate signature (below).

**FolkTalk**
- **CURRENTLY:** 696 lines, new in 4.1.
- **CHANGE:**
  - activate (447-452) becomes `(_taken: Offer, _button: string)`, a signature change only.
  - offer (420-445): `_offer.clearStuds` is half the speaker's model width, from GetExtentsSize at init (#95). The point stays the head.
  - nextKey (276-280): `FolkRules.lineContext(t, gathering, ClientState.fairLines())`.
  - **S7 (#94's code half):** while the card shows, or while the Talk offer has the focus, every other drawn FolkBadge whose rect meets the speaker's or the target's steps aside (Enabled false). It comes back `RowYield.HoldSeconds` after. The host's and keeper's badges go through FairLife's existing badge-aside path. The rects come from footprints' own billboardRect (512-521).
- **EDGE CASES:** with the fair closed, every "game:" and "fair" line is unavailable, and nextLine skips it (FolkRules.luau:750-761).

**FolkRules**
- **CURRENTLY:** 966 lines, new in 4.1.
- **CHANGE:**
  - LineContext (127-133): add `fair: boolean` and `games: { [string]: boolean }`.
  - lineContext (708-726): a third argument (nil means nothing is open).
  - conditionHolds (728-740): add "fair" and "game:<id>".
  - knownCondition (770-786): accepts both; the id must be a `Content.FairGames` row.
  - The header (32-35) names them.

**FairFolk**
- **CURRENTLY:** 1,918 lines, new in 4.1.
- **CHANGE:** none in MUST; W4's and B1's marks move in the world and keep their MarkIds. S8 only: the racing rule (B4), in onSecond (from 1312).

**FairLife**
- **CURRENTLY:** 1,250 lines.
- **CHANGE: none.**
  - HostFairGames and HostFeatured are Content.Lines rows that FairCard calls through greetAt (699-719) and stageLine (738-742).
  - FairLife.footprints already measures any host line (4.1.1).
  - **#14 is already fixed:** phaseIdle (207-217) starts each Idle at a random point once its Length is above 0, and onSecond retries it (1090-1097). The playtester confirms it and the GM closes #14.

**Season, GrowerBeds, PatchView, WeighIn: no change.** Season.introDue (686-705) is FairCard's pattern.

**LoadingScreen**
- **CHANGE:** SHARED_MODULES (82) gains "FairRules". Nothing else changes. `HARD_CAP_SECONDS` and `SKIP_AFTER_SECONDS` stay its only literals.

**FairShowcase**
- **CHANGE:**
  - It requires FairRules.
  - Rules (241-361) gains featuredGame and dayGame (B6).
  - configProblems (443-496): a featuredGame or dayGame row must name a FairGames id in `game`.
  - The header (16-26) names the new rules.

**CountrysideLife**
- **CURRENTLY:** 909 lines, unchanged since Drop 3.
- **CHANGE:** the blueprint's hunks stand (react, setSailBoost, moverPose for S3, #47). Its movers count against B7's per-frame line (Part Budget).

**Main**
- **CURRENTLY:** 401 lines, unchanged.
- **CHANGE:** the blueprint's hunks stand, plus **#64's runtime fix** at boot, after RUNTIME_SUBFOLDERS (41, 101):
  - register `Content.CollisionGroups.FolkRigs` and `.Characters` with PhysicsService, each only if not already registered, and set the two groups not collidable with each other;
  - put every BasePart under `Workspace.Map.Hub.People` in FolkRigs, including any added later (SeasonService's costume hats);
  - put every character's BaseParts in Characters, on CharacterAdded and through the character's DescendantAdded.
- **Why at runtime:** the engine re-enables an R15 Humanoid rig's torso collision on load (decision 51), so 4.1's Edit-time rows never held. The Humanoid does not manage CollisionGroup.
- **What still works:** raycasts in the Default group still hit FolkRigs (Default collides with both groups), so the keeper's tap (ActionBubble.luau:685-688), FolkTalk's taps and the Trail's planner behave as today.
- **EDGE CASES:** 4.1's client clones already have CanCollide false.

**PlayerSchema, PlayerData:** the code is unchanged; the blueprint's v4 hunks ship as Drop 4.2.

**Analytics, Notify, Sfx, RibbonsPage, PlotSigns:** unchanged since Drop 4; the blueprint's hunks stand.

**New modules: changes to the blueprint's Scripts Detail**
- **FairRules:** adds `dayGameAt(t)`.
- **FairCardService:** adds `isOpen()`. Any server is open unless it counts as live; a live server is open only once `Balance.Fair.LiveEnabled` is true. A server counts as live when it is not Studio, or when it is Studio with the ServerStorage attribute `DevSimulateLive` set.
  - Its 1-s pass publishes ReplicatedStorage `FairOpen`.
  - recordResult refuses while closed.
- **FairRoundService, GuessService, DucklingService:** `isOpen()` joins every state check and DucklingService's 4-Hz pass.
- **GuessService:** picks only the day's crop; there is no grower.
- **FairCard:** requires GoalPicker and never Hud; registers its card source; owns the introduction (A1), the "Punch" moment and HostFeatured's once-per-visit bookkeeping.
- **FairPlay:** is the provider for the Game, Kite and Cheer offers. In `activate(offer, button)`, GameButton starts and LookButton opens the kite's look list (a pick-from-list panel). It calls stepAside and stepBack inside its own moment.
- **PropLife:** is the Prop provider; each prop's clearStuds comes from its model's extents at init.
- **Regatta:** takes the racers' names and shirts from FairFolk and FairGrowers, and owns the DockBoard's placement check.

## Existing System Interactions (4.1 and 4.1.1 only; the blueprint's table stands)

| System | How Drop 5 touches it | Edge cases |
|---|---|---|
| Hud's top-row yield | The FairCard goal is the chip unit; "punch" and "done" win; no new unit or kind | A punch during a round is moot (the chip is hidden) |
| FolkTalk's Talk offer | Ranks 4th; its badge footprint follows the focus | A person within 14 studs of a seat or prompt is masked, which the world rule prevents |
| FairFolk routines and tiers | The marks move (B1, B2); S8 takes racers out of view | A rota grower who is also racing: away racing wins |
| FairLife's greet and line gap | The card intro and HostFeatured wait for both | The host already greeting: the intro waits up to Npc.GreetHoldSeconds (20) |
| GrowerBeds | The giants are not yardsticks (A7) | none |
| LoadingScreen / FairShowcase | New rows and rules; one wait-list entry | A cut game's rows never show |
| The Loading moment | The card intro waits for `busy()` like every beat | none |
| #64 collision groups | The six Map rigs never collide with characters | The camera's occlusion still reads the torsos' CanCollide (#66 stays open) |

## Data Flow (changed rows only)

| Remote | Kind | Direction | Client payload | Server validation (change) | Effect |
|---|---|---|---|---|---|
| Fair_Start | RemoteEvent | C→S | gameIndex, option (unchanged) | `FairCardService.isOpen()` added as the first state check, after RateLimiter, types, range, PatchIndex and canWrite | unchanged |
| Fair_Input | RemoteEvent | C→S | kind, value (unchanged) | + isOpen() | unchanged |
| Fair_Guess | RemoteEvent | C→S | notch (unchanged) | + isOpen(); the update stores no grower | unchanged; no GuessGrower |
| Fair_Cheer (S4) | RemoteEvent | C→S | none | + isOpen() | unchanged |
| Fair_Leave | RemoteEvent | C→S | none | unchanged (leaving is always allowed) | unchanged |

- **Server → client:**
  - Added: ReplicatedStorage `FairOpen` (FairCardService). It is true in Studio, and on live servers once `Fair.LiveEnabled` is true.
  - Removed: `GuessGrower`.
- **Client test hooks:** the ActionGui.Bubble `Mode` hook gains the value "Kite"; `GameId` comes from the offer's view.

## Config (new or changed rows only)

**Balance**

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Fair.LiveEnabled | boolean | false; the GM sets true as the release's last preflight write | FairCardService | A build in progress, published by mistake, keeps every Drop 5 remote refusing and grants nothing on live servers |
| Bubble.OfferRank | { [string]: number } | { Game = 1, Kite = 1, Cheer = 2, Prop = 3, Talk = 4 } | ActionBubble | A3 |
| Ui.OptionalGuiWaitSeconds | number | 10 | FairClient | A missing GameGui or CardGui never stops the client |

Unchanged: Loading (FirstMinuteAssets is not extended), Folk (GrowerRota stays { "mabel", "theo", "fern" }; { "mabel" } is B1's fallback), FolkTalk and RowYield.

**Content**
- **Lines:** add the nine in B5. **FolkLineWhen:** add their nine conditions. **FairFolk:** the pools as in B5.
- **FolkRoutes:**
  - trip_fern (1997-2011) and trip_theo (2049-2065) insert R2 between R1 and X_V2a going out, and R7 between X_V2a and R8 coming back (World Layout 1).
  - The FolkRoutes row type is unchanged.
- **LoadingCard type** (217-234): add `game: string?`. **LoadingCards:** add the eleven rows in B6.
- **Copy:**
  - add ButtonPlay "Play" and ButtonLook "Look";
  - add the eleven Load* keys in B6;
  - GuessQuestion becomes "How heavy is this {crop}?";
  - the Guess hint reuses RibbonsHeaviest.
- **Attributes:** add FairOpen and DevSimulateLive. Content's uniqueness assert (2239-2250) holds.
- **CollisionGroups (new table):** FolkRigs = "FolkRigs", Characters = "Characters".
- **FairRacers:** rows are { id, paceSeconds, cropId }; the name and shirt come from FairFolk and FairGrowers.
- **Portraits.Loading:** add Regatta, Guess, Ducks, Pull and Kite.

## Player Data

**Store:** `GiantPumpkinPlayer_v1`, unchanged.

**Schema:** v4, additive, exactly as the blueprint wrote it (its types, DEFAULTS and `MIGRATIONS[3]`). Only *when* it ships changes: **first, alone, as Drop 4.2.**

**Drop 4.2:**
- PlayerSchema v4 plus PlayerData's field lists:
  - SET_FIELDS gains pennants;
  - WHOLE_MAP_FIELDS gains bests;
  - SEED_NESTED_FIELDS gains fair;
  - devSession shows the fair block.
- Every other script stays byte-identical to 5c17de9. Nothing reads or writes the new fields yet.

**What an old save becomes:**
- **On 4.2:**
  - a v3 save migrates once, with every v3 field equal, `fair` all zeros, `pennants` {} and `bests` {};
  - v2 and v1 saves reach v4 in one load;
  - v586 and older builds read a v4 save as OUTCOME_NEWER: DataState is "Unsaved" and receipts wait.

  4.2's undo is therefore the Audience switch to Private plus a roll-forward.
- **On Drop 5:** no schema change. Restoring the Drop 4.2 version is a **clean** undo, because its v4 lists keep Drop 5's values. The blueprint's "not an undo for anyone who played Drop 5" no longer applies.

**Drills:**
- D17 part 1 runs on Studio's v586 code (its server is 913f539) before the 4.2 edit.
- D17 part 2 runs on 4.2.
- After 4.2 is verified live, run `foreman.mjs schema-snapshot --stage-version <4.2's version> --staged-commit <4.2's mirror commit>`.
- Drop 5's mirror-gate then checks S2 against v4 and finds no change.

**Unsure:** no.

## World Layout (changed rows only)

**1. The S1 trips' lawn crossing moves** out of the Guess cart, to the band between the two race boards. The WeekRaceBoard ends at z −101; the PrizeRaceBoard's post guard (TrailFence_PrizeBoardPost) starts at about z −109.5; PumpkinPile_1 (104, 0, −110) starts at z −108. The marks keep their MarkIds (4.1 decision 7). The positions below are intended; the world-builder proves them at stage A:

| MarkId | Today | New (intended) | On |
|---|---|---|---|
| X_V2a | (92.5, 1.00, −85) | (92.5, 1.00, −104.5) | FestivalField.FieldPath |
| X_V2ae | (93.99, 1.00, −85) | (93.99, 1.00, −104.5) | FieldPath (the slab's edge) |
| X_V2at | (95.02, 0.02, −85) | (95.02, 0.02, −104.5) | Terrain, 1.02 beyond the face (decision 29) |
| X_V2b | (101, 0.02, −85) | (110, 0.02, −104.5) | Terrain |
| X_V2c | (127, 0.02, −85) | (128, 0.02, −102.5) | Terrain |

- **Chains:** going out, R1 → **R2** → X_V2a → X_V2ae → X_V2at → X_V2b → X_V2c → X_V2 (146, −100) → T2R or X_V3. Coming back, … X_V2a → **R7** → R8. Without the inserted marks, R1 → X_V2a would be 43 studs, past the 30-stud leg limit.
- **Prove, in both directions,** in the open dressing (plus Halloween while it lasts), by the d41-36 method: R2 > X_V2a, X_V2a > R7, every leg of the moved chain, and X_V2c > X_V2. The curb step is exempt from the soles clause, as before.
- **The cone:** at z −104.5 the band lies outside the weigh-in cone along its whole length (x 95..146; |z| ≥ 100 against a half-width of at most 89).
- **Fallback:** if the band does not prove, set `Folk.GrowerRota = { "mabel" }` (a config row). Fern and Theo then stay on the row, and Mabel keeps her trip, which never used the crossing.
- The cart's footprint must stand ≥ 4 studs from every FolkRoute leg after the move.

**2. W4's marks (B2).** H_FERN and H_MABEL move with the growers; the re-proofs and the subject re-run are as listed there.

**3. #64.** W4's #64 clause is retired from the world. The d41-90 install's #64 property rows are dropped at its finalize (Fri 23 Oct). The preflight line "torsos collide as live" becomes "torsos read CanCollide true in Edit; FolkRigs is assigned in play (Test 8, D26)".

**4. The interaction-point rule** (new; Test 4):
- Every DuckSpot, SitSpot, PropReaction anchor, RideSpot, GameStart, GuessAnchor, FlyerSpot and lane exit stands ≥ 3 studs from the centre line of every FolkRoute leg, and from every FolkMark where a person stands still (pause, linger, tend, gather, home).
- GameStarts, PropReactions, SitSpots and RideSpots also stand ≥ 14 studs from those stand-still marks.
- **Why:** people never collide. Their yield only steps aside from the local character (`Folk.YieldStuds`), so a walker would walk through a hidden duckling, another player sitting down, or a player at a prompt.
- A spot that fails moves along its prop. A proved leg is never moved for a spot.

**5. Re-proofs.** After stage A (W7's solid bales, W11's taller strips, W13's moves) and after stage B (stands, signs, prompts): d41-36 over all 132 legs, 0 failures; d41-42 for the moved homes.

**6. #92: no heavier arrival.**
- W11's hedge strips stay simple (each strip one Part, or one union no heavier than today), because they stand in every arrival frame.
- No new union goes into an arrival frame.
- W1 and W3 delete 13 belt and copse trees, likely among the far right's late fill-in.

**7. `ReplicatedStorage.Assets.Games`** holds the game props (Service Architecture).

The Tags table is unchanged from the blueprint.

## UI Brief (changed rows only)

| Job | Stable Names | Notes |
|---|---|---|
| Bubble buttons | `ActionGui.Bubble.Buttons.GameButton.{Portrait, Label, StatusLabel, KeyHint}`, `.LookButton.{Portrait, KeyHint}`, `.CheerButton.{Label, KeyHint}` (S4), `.PropButton.{Label, KeyHint}` | Built **before** the ActionBubble hunk lands; 44 px or more; the handoff gives each one's design width for ActionBubble's WIDTH |
| GameGui, CardGui | the blueprint's names | Built before the FairClient hunk; FairClient waits 10 s and goes on without them |
| Guess hint | `GameGui.Panel.Guess.HintLabel` | "Your heaviest: {lbs} lbs {crop}"; 14 px or more at 844x390 and 667x375 |
| Punch card | `CardGui.Punch` (top left) | Runs as the moment "Punch"; the event chip steps aside meanwhile |
| Dock board | `GlasshouseGarden.MillPond.Dock.DockBoardAnchor.DockBoard` | Stays under the HUD row from the StartPromptAnchor at 844x390 and 667x375 (A4) |
| Talk and Prop bubble | `ActionGui.Bubble` | Beside the person or prop, past its half-width, never over it (#95) |

## Buglist items

| # | Severity | What Drop 5 does |
|---|---|---|
| #64 | MEDIUM | **Folded, at runtime** (Main's collision groups). Live today, the rota growers' colliding torsos walk the fair client-locally, and the walkers' yield is all that keeps them off players. Proof is D26 in play |
| #92 | LOW | **Must not get worse.** Run 178's frame series (Leaving to Done + 6 s, Patch 1 and Patch 6, 844x390) before stage A and after stage B; the fill-in at Done + 3 s is no worse than 178's. Aiden's lever (`Loading.FadeSeconds`) is untouched |
| #94 | MEDIUM | **S7, code half** (FolkTalk). W4's spacing does not clear it (B2). Drop 5 adds no badged person |
| #95 | LOW | **Folded** (ActionBubble's clearStuds), because Drop 5's Prop offers on cows and benches would repeat it |
| #96 | LOW | **Folded into Test 5:** one desktop frame (1920x1080) each of HostCall and HostFairGames against RowYieldRects; raise `BubbleMaxWidthPx` only if a drawn bubble pokes out |
| #14 | LOW | Already fixed in FairLife (phaseIdle); the playtester confirms, then the GM closes it |
| #63 | LOW | Already folded by 4.1 S2; struck from Drop 5's list |
| #66 | LOW | Stays open: the camera's occlusion reads CanCollide, which the collision groups do not change |
| #75 | LOW | Not folded. Drop 5's prompt-backed modes inherit it; their buttons work regardless |

## Unchanged, confirmed

- **Schema v4 on the same v3.** PlayerSchema is still 199 lines (djb2 2905333482), and saves are v3 (63511b45536c0867). `MIGRATIONS[3]` satisfies S3. Only the shipping order changes.
- **The remotes:** 10 live (FairClient.client.luau:35-46) plus the blueprint's 5, so 15 (14 without S4). Only Fair_Start, Fair_Input, Fair_Guess and Fair_Cheer gain the isOpen() check. Ui_Notify rows 31-38 are unchanged, appended after today's 30 (Content.luau:846-877).
- **The part budget:** Map 870 of 880. 4.1 and 4.1.1 added no Map BasePart, and the moved marks and #64 cost 0.
- **The MUST/SHOULD cut:** unchanged, with these additions:
  - **MUST:** the live switch; Drop 4.2; #64 at runtime; the offer modes, ranks and #95; the moved trips' crossing; W4's re-proofs; the nine lines and eleven rows; the card intro's wait rule; the card-source registration; FairClient's bounded waits.
  - **SHOULD:** S1-S6 unchanged, then **S7** (#94's code half) and **S8** (one person, one place). "Cut last listed first" makes S8 the first to go, then S7, then S6.

## Protection against a publish of a build in progress

Aiden has published Studio builds in progress four times: v294, v543 (mid-preflight), v565 (after a crash) and v578 (mid-playtest). Three of the four came late in a build.

| Option | Saves protected? | Players protected from WIP games and grants? | Cost with the MCP's single-place workflow | Failure mode |
|---|---|---|---|---|
| A. Build v4's schema and migration last | Only until they land, which is the late window when 3 of the 4 past publishes happened | No | Low; but the services cannot be tested on real v4 profiles until the end, and D17 lands in release week | A late press still migrates saves |
| B. A Balance flag that keeps the migration off until the preflight | Yes, if it makes PlayerData's target version dynamic | Needs more gates | Medium: it touches the save path (v4 DEFAULTS reconciled into v3 saves) and schema-guard's static `SCHEMA_VERSION` | A press before the flip ships Drop 5 with a v3 target, or saving off |
| C. A separate build copy of the place | Yes | Yes | High: two Studio sessions, and at the end the GUIs, Assets and world must be moved. The MCP cannot save or copy a place, and "Publish As" from Team Create never reached the chosen place (cycle 4) | The transfer, at release time |
| **D. Proposed: v4 first and alone (Drop 4.2); Drop 5 then behind `Fair.LiveEnabled`** | **Yes.** Live saves are v4 before any Drop 5 code lands; no WIP publish changes the schema | **Yes.** On a live server every Fair_* handler refuses, nothing is granted, and the card and offers hide | **Low.** The v4 code is the blueprint's step 1 anyway (about 150 lines, reviewed on paper before Studio); one small release; one `isOpen()` line per service | A press before the flip shows the new places with the games off. That is benign: flip, and press again. Bonus: Drop 5's rollback becomes clean |

Process stays as before: the board first, then the clean-up and preflight, never "gates passed" before them. The GM reads published-versions daily during the build.

## REVISED BUILD ORDER

**Rules for every Studio call (unchanged from 4.1):**
- Every write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`, and the studio_id comes from `list_roblox_studios`.
- Play sessions run one at a time under the `ServerStorage.DevPlayLock` attribute, at most 5 minutes each, and each session's Dev* attributes are cleared in the next Edit call.
- No window scripts while Aiden is at the machine, and screen_capture is called one at a time.
- Never publish; Alt+P is Aiden's.

0. **Sun 18 to Thu 22 Oct, repo only** (Studio stays exactly v586, hotfix-ready):
   - **Blueprint work:** the voxel models; the 18 portraits (GM); the `world/d5-90-install.luau` and `d5-12-terrain.luau` drafts, now with the W4 and B1 mark rows, d41-90's finalize and the retirement of its #64 rows.
   - **Drop 4.2:** its code is drafted as a repo file and **reviewed on paper by luau-reviewer by Thu 22**.
   - **Content:** the nine lines, the eleven LoadingCards rows and their Copy, the GuessQuestion change.
   - **The Event:** drafted with a Fri 6 Nov start, if Aiden says yes.
1. **Fri 23 Oct.**
   - The season opens at 16:00 UTC; the GM confirms it read-only.
   - From about 17:00 UTC, GM step 0 in Studio: d41-90 finalize (dropping its #64 rows); D17 part 1 on the v586 code; the fresh `world/d5-01-baseline.json`; the nine audio picks (licensed, preload Success, `content/assets.json`).
2. **Fri 23 to Sat 24 Oct, Drop 4.2:**
   - luau-scripter writes the reviewed v4 draft (PlayerSchema and PlayerData lists only);
   - D17 part 2, mirror-gate (S2/S3), the reviewer's re-check of the code as written;
   - preflight (scripts EQUAL to the mirror; the world EQUAL to d5-01), a short board line, the ready message;
   - **Aiden's Alt+P (target Sat 24 Oct)** and a server restart, then published-versions verified and the v4 schema-snapshot.
   - No other Drop 5 write lands in Studio until 4.2 is published.
3. **Sat 24 to Mon 26 Oct.**
   - **luau-scripter step 1:** FairRules (with dayGameAt); Balance rows (Fair.LiveEnabled **false**, Bubble.OfferRank, Ui.OptionalGuiWaitSeconds); Content rows (the blueprint's and this rebase's); FolkRules' conditions; FairShowcase's rules; LoadingScreen line 82; mirror-gate.
   - **world-builder stage A:** W1-W15 with W4's marks and re-proofs; the trips' crossing moved and proved; Plots 7-8; the Orchard; the stubble gate, tracks and gaps; the road gate and edge hedges; the signpost; d41-36 over 132 legs; the d5-90 round trip; #92's "before" frames.
   - **experience-designer, build mode, moved earlier:** the four bubble buttons, GameGui, CardGui, Assets.Games, Assets.Fx.
4. **Mon 26 to Wed 28 Oct.**
   - **luau-scripter step 2, the server:** FairCardService (isOpen, FairOpen), FairRoundService, RegattaService, GuessService (no grower), DucklingService, then TractorPullService and KiteService; Main (with #64); Analytics. Then D18-D24's server parts, **D25** (the closed fair) and **D26** (#64 in play).
   - **world-builder stage B:** the Mill Pond, the Guess stand, the duck pond and spots, the pull lanes, Kite Hill, prompts and sit spots; the interaction-point rule; the DockBoard's height; then d41-36 again. The GM takes the five Loading pictures and the regatta frames.
5. **Wed 28 to Fri 30 Oct:** luau-reviewer's server lens (adding isOpen in every handler, and #64's effect on taps and raycasts); the experience-designer's handoff. **Fri 30 Oct:** the featuring request is due.
6. **Fri 30 Oct to Mon 2 Nov, luau-scripter step 3, the client:** the eight modules and the modified list with this rebase's hunks (ActionBubble, FolkTalk, FolkRules, Hud, GoalPicker's registration, FairClient's bounded waits; S7 and S8 if kept); a cross-check of the 15 literal FireServer sites. **Sat 31 Oct:** the cut (S1, S2, S7, S8).
7. **Mon 2 to Wed 4 Nov, Game Master:**
   - mirror and gate; reviewer's client lens until PASS; ui-designer; playtester 8/8; drills D18-D26 plus the re-runs; walkthrough, blind play and fresh eyes; #92's "after" frames; the board;
   - the clean-up and preflight;
   - **the last write: `Fair.LiveEnabled = true`**, one line, read by the reviewer, then mirror and gate;
   - then the ready message.
8. **Thu 5 Nov:** Aiden's Alt+P and a server restart; published-versions verified; d5-90 finalize once verified live. **Fri 6 Nov 16:00 UTC:** the featured rotation's anchor, and the Event's proposed start.

**The release date.** Thu 5 Nov **holds**, with thinner slack:
- it needs Drop 4.2 published by Sat 24 Oct;
- each day 4.2 slips moves Drop 5 a day (fallback Fri 6 or Sat 7 Nov);
- the latest useful date stays Fri 13 Nov, so build 2 keeps its Fri 20 Nov deadline.

With ads pushed back, nothing outside the game depends on Thursday except the Event, which this rebase moves to Fri 6 Nov.

## Part Budget

| Line | Blueprint (after GM decision 2) | Rebase | Why |
|---|---|---|---|
| Map | 870 / 880 | **870 / 880** | 4.1 and 4.1.1 added no Map BasePart (FolkMarks are Attachments); the marks and #64 cost 0 |
| Hub / FestivalField | 203 / 205; 59 / 75 | unchanged | the Halloween set does not return in 2026 |
| Client-local | 185 | **290** | 4.1's 205 + Drop 5's 85 (4.1 amendment 1). 4.1 measured 112 and 91 |
| Animated rigs on screen | — | **12** | 4.1's cap; Drop 5 adds no rig (the paddlers are baked into the boats) |
| Per-frame movers | — | **≤ 86** | 4.1's 32 + boats 6 + pull tractors and sleds 6 + kites 6 + ducklings 36 (30 following, 6 keepsakes), one BulkMoveTo per module per frame |
| Scripts | 63 (59) | **69 (65)** | 4.1's six |
| Map + client-local | — | 1,160 | under B8's 1,200 even counted together |

Reserve: 10 on the Map line.

## PLAY-TEST WALKTHROUGH

**Goal:** as a returning player in the Regatta's featured week, guess the mystery pumpkin, win a regatta, see the guess revealed at the weigh-off, and pull a full load on the tractor field, so the day's Fair Card fills and pays its prize.

**Proof:** `Players.<name>` attributes `CardHoles` = 4 and `CardPrizeDay` = 20764 within 5 s of the pull's result, both written by FairCardService. Backup: `Pennant_regatta` ≥ 1 and `Seeds_lumina` up by 3 (prize row 5). Read with `execute_luau`, `datamodel_type "Server"`. If S1 is cut, Holes is 3, the proof is `CardHoles` 3 after step 8, and steps 9-10 are skipped.

**Prep** (Game Master, Edit; everything removed at clean-up):
- DevSeasonClock 1794052800 (Sat 7 Nov 2026 12:00 UTC: UTC day 20764, week 3, featured Regatta, prize row 5, no evening running);
- DevContestRoundSeconds 60; Memory mode;
- DevSeedJson `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}`;
- **no** DevSimulateLive;
- helpers installed; RenderStepped > 0 checked before play.

**Controls:**
- E is the focused offer's prompt.
- The in-round transport is the Studio-only `Workspace.ClientFx.Games.FairTest` BindableEvent (`execute_luau`, Client: Fire("tap" | "down" | "up")); report each use.
- Buttons by path: `PlayerGui.ActionGui.Bubble.Buttons.GameButton`; `PlayerGui.GameGui.Panel.Guess.{MinusButton, PlusButton, GuessButton}`; `PlayerGui.GameGui.Result.{AgainButton, DoneButton}`; `PlayerGui.GameGui.LeaveButton`; `PlayerGui.HudGui.GoalChip`; `PlayerGui.CardGui.Panel.Games.Tile_<id>.ShowMe`; `PlayerGui.CardGui.Panel.CloseButton`.
- character_navigation at speed 1. Patch 1 is reached from the east via (−3, 1, −40).

**Hazards per zone:** `Workspace.Map.GlasshouseGarden` has Terrain water at the Mill Pond: a player who walks in swims, and nothing hurts; walk on the dock. All other zones: none. People never collide.

**Steps** (solo; PatchIndex 1):
1. Start play. Within 18 s, `ReplicatedFirst.LoadingScreen` LoadingPhase is "Done". Expect `FirstRow` "fairgames", `Rows` 5, and a featured_regatta row. Claim the gift and close the Satchel (4.1's amendment).
2. Within 10 s (Server): ReplicatedStorage `FairFeatured` 3, `FairPrize` 5, `FairDay` 20764, `FairPaused` false, **`FairOpen` true**, `GuessOpen` true, `DuckSpot1..5` set; Player `CardHoles` 0; `Workspace.Runtime.Guess.Mystery` present; no `GuessGrower` attribute.
3. Navigate to `Workspace.Map.FestivalField.GuessStand.GuessSign` through the field's gate. Expect `ActionGui.Bubble` Mode "Game" and GameId "guess". The Mode stays "Game" even while a person passes within 12 studs.
4. GM: DevHooks `Fair Guess 400`. Press E (or click GameButton). Expect `GameGui.Panel.Guess.Question` to read "How heavy is this …?" and HintLabel to read "Your heaviest: 320 lbs Lumina". Click `MinusButton` ten times (500 → 400), then `GuessButton`. Expect `GuessDay` 20764, `GuessLbs` 400, `GuessRevealAt` > 0, `CardHoles` 0. Click `DoneButton`.
5. Navigate to `Workspace.Map.GlasshouseGarden.MillPond.RegattaSign` and press E. Expect `FairRound` "regatta" within 2 s and `MillPond.RaceState` "Racing" within 5 s.
6. Transport: Fire("tap") every 0.8 s until the result (60 s at most). Expect the player's lane `Lane<k>FinishDs` in 1..499, `GameGui.Result.Visible`, `CardHoles` 2 (featured), `Pennant_regatta` ≥ 1, `Best_regatta` ≤ 499, and `PlayerGui.CardGui.Punch` PunchKind "Punch" during the punch.
7. Click `GameGui.Result.DoneButton`. Within 2 s, expect CameraType Custom and `FairRound` "".
8. Wait for the round's end (60 s at most). Expect `GuessRevealAt` 0, `GuessTrueLbs` 400, `GuessBand` 4, `CardHoles` 3, `Pennant_guess` 3.
9. Navigate to `Workspace.Map.Countryside.Near.PullLanes.PullSign` and press E. Expect `FairRound` "pull", and a `PullLanes.Lane<k>UserId` equal to the player's.
10. Transport: Fire("down"), wait 1.4 s, then repeat Fire("up"), 0.3 s, Fire("down"), 0.4 s until pull 1 ends (14 s at most); then Fire("up") and let pulls 2 and 3 run out. Within 5 s of the result, expect **`CardHoles` 4 and `CardPrizeDay` 20764**, and `Seeds_lumina` up by 3.

**Abort if:**
- `FairFeatured` is not 3, or `FairOpen` is not true, within 20 s of spawn;
- a GameSign is missing, or its Trail route returns NoPath;
- `FairRound` stays "" 3 s after E;
- a round ends with no FairResult;
- `CardHoles` rises by more than a step allows;
- the camera stays Scriptable 5 s after Done;
- any error from Main, a Service, FairClient, a Client module, FairFolk, FolkTalk, GrowerBeds or LoadingScreen.

**BLIND PLAY:** as the blueprint wrote it. **Fresh eyes:** the blueprint's 10 frames, plus 4.1's people questions (amendment 7) and two frames: a grower's game line, and the bubble beside a person or cow, not over it.

## Playtester manifest deltas (changed rows only)

| Test | Must now find |
|---|---|
| Test 1, structure | 69 scripts (65 with S1 and S2 cut); 15 RemoteEvents; `ActionGui.Bubble.Buttons` has the four new buttons; `ReplicatedStorage.Assets.Games`; FolkMark 83, with H_FERN, H_MABEL and X_V2a..X_V2c at their new places; in play, the groups FolkRigs and Characters registered and not collidable |
| Test 2, substance | Byte-identical to Drop 4.2's mirror except the modified list; FairLife, GrowerBeds and Season unchanged; isOpen() in every Fair_* handler except Fair_Leave; no require of FairCard in GoalPicker; LoadingScreen's literals unchanged |
| Test 4, world | d41-36: 0 failures over the 132 legs after stage A and after stage B; the moved chains' legs in both directions; the cart ≥ 4 studs from every leg; the interaction-point rule; d41-42 at H_FERN; D26 (#64): walking into each of the six rigs at start, after 60 s and after a costume swap never yields Climbing, while the keeper's tap and a tap on Fern still work |
| Test 5, UI | #95: the Talk and Pat bubbles stand beside their target at 844x390; #96: desktop frames of HostCall and HostFairGames against RowYieldRects; the GoalChip's RowYield reads "" through a punch's count and a full card's line; the punch card and the event chip never show together; the DockBoard stays under the row from the start prompt |
| Test 6, tags and config | 57 folk lines ≤ 50 characters; every FolkLineWhen condition is known ("fair", "game:<id>"); LoadingCards 24 rows, every rule in FairShowcase.Rules, every `game` a FairGames id, 13 Portraits.Loading keys; FairRacers resolve names and shirts; `Fair.LiveEnabled` false during the build |
| Test 7, performance | Client-local ≤ 290; per-frame movers ≤ 86; animated rigs ≤ 12; the busiest scene adds 4.1's gathering |
| Test 8, boot | Programme first rows at three clocks with no evening running: Thu 5 Nov 12:00 (fairgames), Fri 13 Nov 17:00 (season, with featured_pull), Mon 30 Nov 12:00 (over). **D25:** with DevSimulateLive, `FairOpen` is false within 2 s, Fair_Start, Fair_Guess and Fair_Cheer are refused, no FairCard goal shows, no Game, Kite or Cheer offer shows, and nothing is granted |

## RISK list

- **HIGH: a build in progress gets published** (four times so far).
  - Mitigation: Drop 4.2 first; the `Fair.LiveEnabled` switch; the flip as the last write; the GM reads published-versions daily.
- **HIGH: the schedule.** The drop's size, this rebase's hunks and an extra small release all fit in about 11 build days.
  - Mitigation: Drop 4.2's code reviewed on paper before Studio; the experience-designer moved earlier; the Sat 31 Oct cut; S8 and S7 cut first; the fallback dates.
- **MEDIUM: the trips' crossing between the race boards does not prove.**
  - Mitigation: `Folk.GrowerRota = { "mabel" }`, a config row.
- **MEDIUM: #64's collision groups do not stop the climb in play.**
  - Mitigation: D26 at stage 4. Fallback: FairFolk and FairLife set the six rigs' torso CanCollide false on each client every second (a client simulates its own character's contacts).
- **MEDIUM: a rank masks a person a player walked up to.**
  - Mitigation: the 14-stud rule; Test 4.
- **MEDIUM: a hunk lands before its GUI** (ActionBubble's `need`, FairClient's waits).
  - Mitigation: the build order; FairClient's bounded waits.
- **MEDIUM: a hotfix is needed during Halloween week** (26 Oct to 2 Nov).
  - Mitigation: `d5-90 undo`; modules reset to **Drop 4.2's** mirror, not 913f539; the switch keeps any leftover Drop 5 code dark anyway.
- **LOW: Fern's home at (58, 12) fails the subject rule.** Fern stays at (58, 14).
- **LOW: the racers appear in two places** if S8 is cut. Accepted: the race views exclude the people's places.
- **LOW: the card intro or HostFeatured goes silent.** Mitigation: the wait rule; Test 8 reads the host's LastLineKey "HostFairGames".
- **LOW: the arrival fills in later.** Mitigation: #92's frames; W1 and W3 remove trees.
- **LOW: the punch moment closes the bubble for about 2.1 s.** Accepted.
- **LOW: Aiden presses before the flip.** Benign: the games stay off; flip, and ask again.

## Mobile Checklist

- [x] **Every action has a touch path:** the GameButton, LookButton, PropButton and CheerButton, each 44 px or more.
- [x] **UI is Scale-based:** the Guess hint is 14 px or more, and bubbles stand beside their targets (#95).
- [x] **Parts are under budget:** Map 870 of 880; client-local 290; per-frame movers ≤ 86.

## Proposals for Aiden's review (not gates)

1. **Changed:** release Thu 5 Nov, after Drop 4.2 on Sat 24 Oct. The Regatta is featured from release to Fri 13 Nov, then Pull, Kite, Ducks and Guess in turn each Friday.
2. **New:** the fair's people mention the games, in nine new lines (B5).
3. **New:** Guess the Weight asks about the crop ("How heavy is this Lumina?"), not a grower, because the growers now tell you their own pumpkins' weights. Its panel shows your heaviest pumpkin as a yardstick.
4. **New:** the racers stay the five growers you meet. With S8, each steps out of its routine, out of sight, while it races.
5. Proposals 2-8 of the blueprint stand.

## WAITING ON AIDEN

The entries that change. The others stand as recorded.

- { "gate": "live_publish", "ask": "NEW. Drop 4.2, the save update. Nothing on screen changes: it moves saves to version 4 so that no build in progress of Drop 5 can ever touch your players' saves. Once it is reviewed, drilled (D17) and preflighted, press Alt+P by Sat 24 Oct, use Restart servers for updates, then say 'published'. Know before you press: after it, v586 and older builds can show version-4 saves only read-only, so its undo is the Audience switch to Private plus a roll-forward fix, not a Version History restore.", "since": "2026-10-18" }
- { "gate": "live_publish", "ask": "CHANGED. Drop 5 release: once every gate passes (reviewer, mirror-gate, playtester 8/8, drills D18-D26 plus the re-runs, walkthrough, blind play, fresh eyes) and the ready message has come, review the board, press Alt+P by Thu 5 Nov, then Restart servers for updates. The games stay off on live servers until the Game Master's last preflight write turns them on, so a press before the ready message shows the new places with the games still off; that is harmless, and the Game Master then asks for a second press. Saves are already version 4 from Drop 4.2, so restoring the Drop 4.2 version in Version History is a clean undo for Drop 5.", "since": "2026-10-16" }
- { "gate": "spending", "ask": "CHANGED. PUSHED BACK 2026-10-18 by Aiden ('Let's pushback ads. I want to continue through content updates.'): there is no Regatta ad wave on Fri 6 Nov and no paid ads for now. When you want ads again, the Game Master brings a costed plan with real regatta frames captured during the Drop 5 build; you set the budget and dates.", "since": "2026-10-16" }
- { "gate": "studio_ui", "ask": "CHANGED. In Creator Hub, in your Chrome with your OK: create the free Roblox Event 'The Pumpkin Regatta' starting Fri 6 Nov 16:00 UTC, with Notify Me. That is when the Regatta's featured week begins, one day after the target release, so a one-day slip still lands before it. Submit the free Off-Platform Featuring request by Fri 30 Oct (7 days ahead). At release, post the update announcement and swap in a regatta thumbnail. If the release slips past Fri 6 Nov, the Game Master asks you to move the Event's start.", "since": "2026-10-16" }

Files this rebase was built from (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\ unless noted):
- architecture-v2-drop5.md (whole), architecture-v2-drop4-1.md (whole, decisions 1-60), architecture-v2-drop4.md (the field's layout), buglist.md, state.json (v2.drop5, drop4_1, drop4_1_1)
- reports\v2\141-world-builder-drop4-1-build.md (the marks and legs), reports\v2\159-world-builder-drop4-1-edge-marks.md (the curb pairs and chains)
- src-mirror\ at 5c17de9: .mirror-manifest.json; FairClient.client.luau; Client\Hud, ActionBubble, ClientState, GoalPicker, FairLife, FolkTalk, FairFolk (route choice and tiers), Season (introDue), FairEvents (moments); ReplicatedFirst\LoadingScreen.client.luau (wait list); Shared\FairShowcase, FolkRules; Config\Balance, Content; ServerScriptService\Main.server.luau
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\.claude\agents\luau-notes.md; T-Interactive\kits\README.md; T-Interactive\docs\policies\audience-gate.md

ARCHITECTURE COMPLETE
