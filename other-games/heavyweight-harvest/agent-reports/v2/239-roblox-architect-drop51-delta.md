# DROP 5.1 — Architecture Document
Cycle: giant-pumpkin v2, Drop 5.1 (fast build: Aiden 2026-10-26 "Let's get Drop 5.1 published asap") | Studio: not provided (no Studio call made; the as-built state is src-mirror at 654c4ce = live v796) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/239-roblox-architect-drop51-delta.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop5.md (GM decisions 1-86) with reports/v2/185 (the rebase), read against src-mirror 654c4ce (67 scripts) and report 241's world drafts (world/d5-25-pieces-drop51.luau, d5-26-polish-drop51.luau) | Task: TYPE C feature delta. Drop 5.1 = the SHOULD set of Drop 5 plus the carried polish, designed against the AS-BUILT Drop 5 that went live tonight.
Task type: C-HYBRID | Genre: the live game's (Heavyweight Harvest, a cosy autumn pumpkin-growing fair; giant-pumpkin v2)
Feature: Drop 5.1 "The Tractor Pull and Kite Hill" (S1-S6, the gate-rail pennants, the props' react hook, the carried polish)
Kits: T-Interactive/kits/README.md (petsim only, no hardened tree; does not fit) | Content label target: Minimal
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle giant-pumpkin v2 drop 5 (report 126, online 2026-10-15); refreshed online for the pull and the kite (apis.roblox.com omni-search, 2026-10-25)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 886 (hard limit 1200, Map line 900; actual before this cycle 868)

## How to read this delta

- **It is a delta.** It changes `architecture-v2-drop5.md` ("the blueprint") and rebase 185, and it wins where they differ. Every section it does not name still stands, including:
  - A3's game mode;
  - A5's and A6's rules, now with Balance values;
  - the Economy table, with Holes 4 restored;
  - the UI Brief's global rules, Kid Safety, and Monetization (none).
- **Sources.**
  - Every code name comes from the mirror at 654c4ce.
  - Every world name comes from report 241's drafts, which this document adopts. That world-builder run is in progress; the piece ids B04, B07 and B09-B12 are its own.
- **Drill numbers.** D20 and D21 move here from Drop 5. D25b and D36-D41 are new. D27-D34 belong to Drop 5.2 and Drop 6 (report 215b), and D35 is 217 P1's.
- **Originality refresh, 2026-10-25 (Roblox omni-search).**
  - "tractor pull" finds Pull a Truck (0 online), DragTrucks (13) and Build a Tractor (20). None has a rev dial and a sled.
  - "kite flying" finds Kite Combat (601, PvP cutting), Layangan (55, kite fighting), Kite Arena (21) and +1 Kite Flying (29, a clicker). None is an altitude game on a published wind.
  - The verdict stands.

## 1. Scope and cut order

### 1.1 What 5.1 ships

| Id | Item | Server | Client | World / UI | Level |
|---|---|---|---|---|---|
| M1 | S1 the Tractor Pull (A5) | TractorPullService (new); FairRules pull rules | Client.TractorPull (new); FairPlay's Hold control | B04 (+ Board_Pull); Panel.Pull, Tile_pull, SignGui_pull; Assets.Games PedalTractor, PullSled, SledPumpkin | **MUST** |
| M2 | S2 Kite Hill's game (A6) | KiteService (new); FairRules kite rules | Client.KiteHill (new); FairPlay's Slider control and option; LookButton | B07; Panel.Kite, Slider, Tile_kite, SignGui_kite; Assets.Games.Kite; Assets.Fx.GustStreaks | **MUST** |
| M3 | The card at 4 holes and the full rule (section 3) | FairCardService | FairCard; FairRules.cardFull | Hole4 in three frames | **MUST** |
| M4 | The switch and the shared plumbing (section 2) | Balance, Content, FairRules, Main, Analytics, FairCardService (signs, marks, Board_Pull) | ClientState, FairClient, ActionBubble (mode Kite), Sfx | — | **MUST** |
| M5 | Words and pictures | Content Text and Copy | — | the real Portraits.Loading.Pull frame (GM); the three audio picks (GM; a key without a take plays silent) | **MUST** |
| S3 | The trailer ride (A10 prop 6) | — | PropLife Ride; CountrysideLife isAnimating, lapSeconds | B13 RideSpot; PropButton.Glyphs.Ride | SHOULD |
| S4 | The cheer (A4 "Together") | RegattaService handles Fair_Cheer; Main; Analytics | Client.Regatta provider and literal site; Notify row 38 | CheerButton; Assets.Fx.CheerPuff | SHOULD |
| S5 | The rail pennant pop | — | PlotSigns | the rail row's PopScales | SHOULD |
| S6 | The duckling keepsake | DucklingService | Ducklings | Assets.Games.Duckling reused | SHOULD |
| R | The gate rail's Pennants row (A2; decision 82) | FairCardService writeRail | — | the rail re-layout on 12 faces | SHOULD |
| H | The props' react hook: cows, pond ducks, scarecrows (A10 props 1, 2, 5; 231c #1, 234b #2 (c), 235 #1) | — | CountrysideLife.react; PropLife's gate | — | SHOULD |
| J | The regatta's top-tier jitter (decision 84) | FairRules (a graded rushed share) | the same FairRules | — | SHOULD |
| P1 | 217 P1: the growers' bows at every weigh-off | ContestService (about 6 lines) | — | — | SHOULD |
| Polish | Section 4.9, per item | per owner | per owner | per owner | SHOULD |

### 1.2 Cut order (first cut first)

A cut means the item's hunk is not installed, or is put back to its reviewed previous bytes in one chunk. It then moves to `state.json` `v2.drop5_1.cut`. The GM makes the cuts at the end of wave W3's review, or as soon as an item would hold the release. The MUST items are never cut.

1. The experience-designer's optional calls (231b #3, #4, #5, #8; 231c #3) and 238's Board #4 capture. These are matters of taste, and nothing depends on them.
2. S5, the pop. The rail row still shows its pennants, without the motion.
3. S3, the ride. B13 is not applied, PropLife's Ride hunk stays out, and RideSpot stays 0.
4. The LOW cosmetic polish (section 4.9, tier L).
5. S4, the cheer. Fair_Cheer, row 38, CheerButton's LABEL_COPY row, the Fair_Cheer cooldown and Regatta.CheerStuds are not added, so there are 14 remotes.
6. P1, the bows. ContestService stays untouched and D35 does not run.
7. S6, the keepsake. fullDays still counts, and a later grant catches up, because the rule is "fullDays ≥ 7", not "= 7".
8. The medium polish (section 4.9, tier M).
9. J, the jitter tune. The judge stays flat, so decision 84's 13 % top-tier miss stays for one more drop.
10. R, the rail row (S5 is already gone by then). Pennants still show on the result card, the tiles and the signs, as they do today.
11. H, the react hook. Pat stays hidden, Splash stays FX-only and the hats stay still, as live today.

**Never cut:** M1-M5 and every check: the reviews to PASS, mirror-gate, the ui-designer finisher, the playtester's 8/8, the drills of every shipped item, the walkthrough, blind play and fresh eyes (decision 85 moved the last two here).

### 1.3 Not in 5.1

- **S8, "one person, one place" (rebase 185), stays cut.** The double presence was accepted there.
- **S7 is #94's verification only.** 4.1.3's H8 step-aside already does the code half.
- **Later drops are unchanged:** Drop 5.2 (v5 saves, D27), Drop 6 Pumpkin Play and Drop 4's build 2. 5.1 changes no saved shape.
- **The ducklings' lantern week** stays "Later", as the blueprint says.

### 1.4 Totals

- **Scripts:** 71, which is 67 plus TractorPullService, KiteService, Client.TractorPull and Client.KiteHill.
- **RemoteEvents:** 15 (14 if S4 is cut).
- **Parts:** Map 886 of the 900 line (hard limit 1,200), at most 890 with planner guards. Client-local stays at or under 290, and per-frame movers at or under 86.
- **Saves:** schema v4. PlayerSchema.luau stays byte-identical (frozen, decision 16).
- **Analytics:** 20 custom events of 100. Economy SKUs are unchanged at 72 (Pennant_pull and Pennant_kite were already counted).

### 1.5 Label

Minimal is unchanged, and no PolicyService descriptor applies:
- The pull's meter is a rev dial with a needle: no reel, no odds and no chase bar.
- The wind is one published, periodic pattern with no randomness.
- Kite looks come from a fixed list.
- The cheer carries no words.
- The ride grants nothing.
- Nothing is sold, random or traded.

## 2. Release protection

### 2.1 One switch, computed once per VM, in Balance

```lua
local RunService = game:GetService("RunService")
local DROP51_ENABLED = false -- Drop 5.1's release switch: the release's LAST write sets it true
-- Studio opens 5.1 unless this ModuleScript carries the attribute DevD51Dark = true (drill D25b);
-- a live server opens it only once DROP51_ENABLED is true. Read once, at load, on every VM.
local DROP51_OPEN = DROP51_ENABLED or (RunService:IsStudio() and script:GetAttribute("DevD51Dark") ~= true)
-- Fair = { LiveEnabled = true, Drop51Enabled = DROP51_ENABLED, Drop51Open = DROP51_OPEN, ... }
-- FairCard = { Holes = if DROP51_OPEN then 4 else 3, ... }
-- Regatta = { ..., RushedGapSeconds = if DROP51_OPEN then 1 else nil, ... }
```

- **Content reads it.** Content now requires Balance (`local Balance = require(script.Parent.Balance)`). Balance requires nothing. Both loaders already wait for both modules before requiring: LoadingScreen's CONFIG_MODULES and FairClient's CONFIG_NAMES. The pull and kite rows become `enabled = Balance.Fair.Drop51Open`.
- **Every as-built gate then works unchanged.** About 30 reads in 9 modules use a row's `enabled` or `Balance.FairCard.Holes` directly:
  - FairRules: isEnabled, enabledGames, featuredOrder, dayGameAt, configProblems;
  - FairRoundService.onStart;
  - FairCardService: publishMarks, checkConfig, recordResult;
  - FairCard: the tiles, renderHoles, showing, notePunch;
  - GoalPicker.cardGoal;
  - FairPlay's punch line;
  - FolkRules' game lines;
  - FairShowcase's rows;
  - ClientState.fairLines.

  One load-time constant replaces about 30 edits in live modules.
- **The attribute replicates with Balance.** DevD51Dark sits on the Balance ModuleScript itself, so a client has it the moment it has Balance, and client and server always agree.
- **It cannot darken or open a live server by mistake.** A live server never reads the attribute (IsStudio is false there), and once DROP51_ENABLED is true it no longer matters anywhere.

### 2.2 What a live server shows before the last write (dark) and after it (open)

| Piece | Dark: live, DROP51_ENABLED false | Open: Studio, and live after the last write |
|---|---|---|
| FairGames pull and kite | enabled false: no offer, FairRoundService refuses the start, no tile, no sign GUI, no featured turn, no loading row, no folk line | enabled true |
| The card | Holes 3 (Drop 5's card) | Holes 4 with the full rule (section 3) |
| TractorPullService, KiteService | load, find their row disabled, stay idle: no Heartbeat and no warning | run |
| Fair_Cheer (S4) | refused (Drop51Open false) | as section 4.4 |
| The regatta's judge | flat RushedShare 0.45 | graded (J) |
| The rail's Pennants frames | Visible false, never written | written for each patch owner |
| Ride offer, Pat, the pond's scatter, hat tips | none: PropLife checks Drop51Open | offered |
| The keepsake | never granted; DuckKeepsake absent | granted at fullDays ≥ 7 |
| P1 ceremony | the quiet reset, as live | the growers bow at every boundary |
| New GUIs: Panel.Pull and Panel.Kite, Slider, Hole4, Tile_pull and Tile_kite, LookButton, CheerButton, Glyphs.Ride | built Visible false; never shown | shown by their code |
| The holes' layout | the shipped 3-hole Size and Position | the code applies Size4 and Position4 (section 6.3) |
| Signs | PullSign and KiteSign are plain boards (no SignGui is cloned for a disabled row); Board_Pull's two faces are Enabled false | SignGui_pull and SignGui_kite are cloned; Board_Pull's faces are turned on |
| World pieces | in the Map, inert, every prompt Enabled false (FairPlay and PropLife enable only the focused offer's prompt, and only for an open feature) | the same pieces, live |
| Polish fixes | live as installed: reviewed bytes, and they are fixes, not features | the same |

### 2.3 World: straight into the Map, nothing stays parked

- **How the pieces go in.** B04 (which unparks Board_Pull from Drop5Stage.New), B07, B09-B12, B13 (S3) and B14 apply through the d5-90 switch, as Drop 5's pieces did, with every prompt Enabled false.
- **Board_Pull is the one piece that would speak on a dark server**: "Tractor Pull" would point at a game that is off. B04's pull-board row therefore also records two PROP rows, `FrontGui.Enabled` and `BackGui.Enabled` false. FairCardService turns them on only for an enabled pull, so the board need not stay parked. On a dark server it is a plain plank.
- **Everything else is inert decor while dark:**
  - idle tractors and sleds on chalk, the bunting, distance chalk;
  - the kite stand and rack, and two plain sign boards;
  - the trailer's attachment;
  - the re-laid rail, with a hidden, empty Pennants row.

  B04 also moves the big tractor's lap to the north headland at once. That is life, not a feature.

### 2.4 Install rules (why "any moment" is safe)

1. **The switch hunk lands first.** No other 5.1 byte enters Studio before wave W1a: Balance (DROP51_ENABLED false), Content and FairRules, in one non-yielding chunk. On a dark server that hunk changes nothing visible.
2. **New modules may be written in Studio directly.** TractorPullService, KiteService, Client.TractorPull and Client.KiteHill run only once Main's and FairClient's reviewed hunks require them. A publish catches inert code.
3. **A live module changes only as reviewed bytes.** That covers any of the 67. Each change is:
   - drafted in `drafts/d51/`;
   - reviewed by luau-reviewer;
   - installed in one non-yielding chunk per wave;
   - verified by bytes and djb2 against the reviewer's prediction (237's method).

   So whatever a publish catches is reviewed code, with every 5.1 path dark.
4. **The UI a hunk needs exists before the hunk.**
   - LookButton and CheerButton come before ActionBubble's LABEL_COPY rows, because `init` calls `ClientState.need` on each and stops the client on a missing one (228b section 1).
   - GameGui.Slider, Panel.Pull and Panel.Kite come before FairPlay's finds.
   - Hole4 and the Size3/Size4 attributes come before FairCard's hunk.
5. **A remote exists before the line that asserts it.**
   - Fair_Cheer is created in the same chunk that adds it to Main's REQUIRED_REMOTES.
   - ClientState.Remotes never lists a Fair_* remote (230 #1: its wait has no timeout).
6. **The board says "Not yet: building"** from W0 until the ready message (memory note aiden-publishes-on-gates-passed).

### 2.5 Build order

| Wave | Who | What | Why first |
|---|---|---|---|
| W0 (now) | GM | File this report; board line "Not yet"; licensed audio picks for PedalCreak, WheelSpin and KiteFlutter (preload Success, content/assets.json verified); brief report 241 against section 5 | — |
| W1a | luau-scripter, then luau-reviewer on paper | **The switch hunk, one chunk:** Balance (section 4.7), Content (section 4.7; S4's rows held for S4's hunk), FairRules (section 4.3) | Nothing else may land before it |
| W1b (parallel) | experience-designer, build mode | Every GUI, template and Asset in section 6, all hidden. LookButton, CheerButton and Glyphs.Ride first. Handoff report with WIDTHs, colours and the dial's tick layout | ActionBubble, FairPlay and FairCard read them |
| W1c (parallel) | world-builder (report 241) | B04, B07, B09-B12, then B13 and B14; the keepsake-loop proof; the proofs in section 5.10 | Server init needs the marks |
| W2 | luau-scripter, then reviewer (server lens) | TractorPullService and KiteService written directly. Then **one install** of FairCardService, Main (+ the Fair_Cheer RemoteEvent if S4), Analytics, RegattaService, DucklingService, GuessService, ContestService (P1) | — |
| W3 | luau-scripter, then reviewer (client lens) | Client.TractorPull and Client.KiteHill written directly. Then **one install** of every live client module in section 4.3 plus the code polish | — |
| W4 | GM and agents | Mirror and mirror-gate; the ui-designer finisher (Drop 5's deferred pass plus 5.1, including the phone sweep); playtester 8/8 with section 8's manifest; drills (section 7); the real Loading.Pull capture, uploaded; the computer-player walkthrough; blind play; fresh eyes; the full d5-91 round trip while the board says "Not yet"; the board | — |
| W5 | GM | Board line first. Then **one Edit chunk**: helpers out; every Dev* attribute cleared, DevD51Dark on Balance included; the parked hats non-colliding; LayoutProof handled as at Drop 5; and last, `DROP51_ENABLED = true`. Then the mirror, mirror-gate, the read-only preflight and census, and the ready message | — |

**Target:** the ready message about Wed 28 Oct. 5.1 must go live before Fri 13 Nov 16:00 UTC. Later than that, the week's featured game flips from the ducks to the pull at the release (risk list).

### 2.6 The release's last write

- **The edit:** in `ReplicatedStorage.Shared.Config.Balance`, `local DROP51_ENABLED = false` becomes `local DROP51_ENABLED = true`.
- **How it is applied:** a plain find on a string that occurs once. The reviewer computes the resulting bytes and djb2 in advance.
- **What it changes:** after it, Studio behaves exactly as it did while it was tested, because Studio was already open. Live servers that boot from the published file are open.

### 2.7 Undo

- **The undo is a Version History restore of v796.** The saves are the same v4.
- **v796 reads a 5.1-written profile cleanly:**
  - it ignores the disabled games' pennants (`pull_*`, `kite_*`), bests and card bits 3-4;
  - it ignores `keepsakes.fair_duckling`;
  - a 4-hole card reads full there (4 ≥ 3) and never pays again (prizeDay);
  - an unpaid 3-of-4 card pays once at its next result there (v796's rule), and never twice.

## 3. The card: four holes

### 3.1 Decision

Holes go to 4 from the moment a server opens 5.1. The reasons:
- 4 is the blueprint's design. It supports the Economy table's "a full card takes about 10-15 minutes", priced at or below growing for both a first-hour and a day-3 player.
- A featured game always exists, so 4 holes means three games fill a card: the featured game (2) plus two others.
- With 3 holes and five games, two games would fill it: about 5 minutes for about 2,250 coins, above a first-hour player's rate of about 200 coins a minute.
- 3 was Drop 5's temporary cut row: "With S1 also cut, 3 games and Holes 3".

### 3.2 The full rule (shared, pure)

```lua
-- FairRules: a card is full when its prize was paid today, or when it holds FairCard.Holes holes.
function FairRules.cardFull(holes: number, prizeDay: number, day: number): boolean
	return (day ~= 0 and prizeDay == day) or holes >= Card.Holes
end
```

On a server with one Holes value the two halves are the same thing, because the prize is paid in the very update that fills the card. They differ only on the release day, for a card filled at 3 before its server opened 5.1.

### 3.3 The release-day transition (the same UTC day as the switch)

| Card when the player first meets a 5.1 server | What CardHoles, CardPunched and CardPrizeDay read | What happens next | The prize |
|---|---|---|---|
| Full at 3 (CardPrizeDay = today) | 3, the mask unchanged, today | The card reads **full** ("Full! New card in …"); no FairCard chip goal; Hole4 is hidden on that full card. A further first clear (the pull, say) adds 1 hole, 4 of 4: row 31 with d = 0, no row 32, PunchKind "Punch", never "Full" | Paid once already. Step 3 pays only while `prizeDay ~= today`, so never again |
| 2 of 3 | 2, mask kept | 2 of 4; two more holes needed. Every punch is kept, and two more games can now punch | Paid once, at the 4th hole |
| 1 or 0 of 3 | kept | 1 or 0 of 4 | At 4, once |
| From the next 00:00 UTC | a fresh card | four holes for everyone | once a day |

Nobody loses a punch: holes and CardPunched are never lowered, and only the target changes. The prize cannot pay twice: prizeDay is set in the paying update, and step 3 checks it on every server and every build.

### 3.4 FairCardService (the whole card change)

- **applyResult: unchanged.** Step 2 already caps holes at `Card.Holes`. Step 3 already pays only when `card.prizeDay ~= today`.
- **announce:** row 31's d becomes `if done.prizePaid then 1 else 0`. It was `done.card.holes >= Card.Holes`; the two agree except on the release day, where the old form would announce a prize that was not paid.
- **recordResult:** `outcome.full = FairRules.cardFull(done.card.holes, done.card.prizeDay, today)`.

### 3.5 The client

- **FairCard, the full test.** Use `cardFull` wherever it reads `_shownHoles >= Card.Holes`: in `showing()`, `renderPanel` and `renderCompact`. Evaluate it as `_shownHoles >= Card.Holes or (card.prizeDay == shared.day and #_queue == 0 and _playing == nil)`, so a punch that fills the card still plays its done line first.
- **FairCard, the punch.** `notePunch` sets `full = full == 1` and trusts the server's flag, never `after >= Card.Holes`.
- **FairCard, the holes.** `renderHoles` shows Hole<n> only for n ≤ Card.Holes, and on a full card with fewer holes (the release day only) it hides the unpunched ones. `init` applies each hole's `Size<Holes>` and `Position<Holes>` (section 6.3).
- **GoalPicker, FairPlay and RibbonsPage need no card change.** GoalPicker asks `source.showing()`. "Punched! 4 of 4" on a paid card is true. renderCompact is FairCard's.

### 3.6 Servers on different builds

- **v796 servers still running after Alt+P keep Holes 3.** A 3-of-4 card from a 5.1 server pays there at its next result, once. A card paid there reads full on 5.1. Aiden's "Restart servers for updates" removes the case.
- **The reverse needs no handling.** A v796 card can never hold more than 3 holes.

## 4. Contract deltas against the as-built code

### 4.1 The blueprint against what was built (each mismatch, with the as-built name)

| Blueprint / rebase says | As built (654c4ce) | 5.1 does |
|---|---|---|
| FairRoundService `register(gameId, { kinds, canStart, begin, input, abandon })` | Same API. `kinds` are **Content.FairInputs ids** ("Stroke"); `input(player, kind, value, t)` gets the **id string**; `canStart` returns `(boolean, reason?)`; `begin(player, option, mark)` gets the **nearest mark within reach**, not "the nearest free lane" | TractorPullService.begin takes the mark's Lane if free, else the nearest free lane; canStart only asks "a lane is free". FairRoundService: **no code change** |
| Fair_Input "kind 1..3: Stroke, Pedal, Slider" | `Content.FairInputs = { { id = "Stroke", maxValue = 0 } }` | Append `Pedal` (maxValue 1) and `Slider` (maxValue `Balance.Kite.Notches`) |
| Fair_Cheer in FairRoundService ("Fair_Start/Input/Leave/Cheer") | No Fair_Cheer; 14 remotes; FairRoundService binds 3 | **RegattaService** binds Fair_Cheer, because it owns RaceState and PondCentre. The literal site is in Client.Regatta, as the blueprint's site list said |
| Rebase: FairPlay is the provider of the Cheer offer | FairPlay is the Game provider only | Client.Regatta registers its own provider (mode Cheer) |
| Fair_Start option "a KiteLooks index" | Option 0..31 (`OPTION_MAX`); FairPlay always sends `START_OPTION` 0; no Content.KiteLooks | Content.KiteLooks (5 rows); FairPlay's `option()` handler |
| Attributes `KiteStartedAt`, `PullFt`, `PullLoad`, `PullLane` | None built | `KiteStartsAt` (like RaceStartsAt), `PullFt`, `PullLoad`, `PullLane`, plus `PullStartsAt` and `PullStallUntil` |
| FairRules `needleStep, greenBand, pullStep, windAt, inBand, kiteStep` | None (header: "their rules come with their follow-up") | `needleAfter, greenBand, pullStep, pullMarks, windAt, inBand, kiteStep` |
| FairRules.markText "MarkFeet" | Handles bestUnit `ds` and `lbsOff` only; `Text.MarkFeet` absent. A pull or kite best would print "" and never reach "Today's best here" | Add the `ft` branch and Text.MarkFeet |
| FairCardService writes "the pennant marks" on signs | `markWords` handles units `ds` and `band` only | Add `loads` and `ft` |
| FairCardService writes "the three new signpost boards" | SIGNPOST_BOARDS = Board_Regatta, Board_Kite | Add Board_Pull with its faces gated |
| FairCardService writes "the gate rail's Pennants row" | Not written (decision 82) | writeRail (R) |
| Ui_Notify row 34 b: "the round's mark (the game's unit)" | `b = result.tier`; for the pull that is loads 0-3, not feet | `Result.shown`: b = shown or tier, so the pull's card counts feet |
| Row 31 d: "1 if the card is now full" | `holes >= Holes` | d = prizePaid (section 3.4) |
| FairCard.Holes 4 | `Balance.FairCard.Holes = 3` | 4 when Drop51Open |
| GameGui.Slider, Panel.Pull, Panel.Kite, Hole4, Tile_pull, Tile_kite, LookButton, CheerButton | Not built (228b section 12; 235 Test 5: the 19 unresolved paths are these) | Build them (section 6) |
| ActionBubble modes Game, Kite, Prop, Cheer; ranks 1, 1, 2, 3 | MODE has Game and Prop (and Talk); `OfferRank = { Game = 1, Prop = 3, Talk = 4 }` | Add Kite = 1 and Cheer = 2 |
| FairPlay "FairTest Fire('tap' \| 'down' \| 'up' \| 'slider', n)" | tap only; down, up and slider warn "has no game this release" | Implement them |
| PropLife "Pat, Splash, Sit and Ride (S3)" | Pat (hidden without the hook), Splash, Sit; no Ride | Ride (S3); the react gate (H) |
| CountrysideLife `react`, `setSailBoost`, `moverPose` | None of them | `react`, `setSailBoost`, `isAnimating`, `lapSeconds`. **No moverPose:** the RideSpot attachment rides the posed Trailer part |
| DucklingService `DuckKeepsake`, the keepsake at 7 | Header: "S6 is cut" | Add (S6) |
| Balance `Pull.*`, `Kite.*`, `Regatta.CheerStuds` | Absent | Add (section 4.7) |
| Main init "Regatta → TractorPull → Kite → Guess" | Regatta → Guess → Ducks | Insert the two |
| Pull lanes' StartPrompt marks at (70, 1, laneZ); kite StartPromptAnchor at (337, 25.5, 146) | Report 241 (after #120): **4 studs above the ground**, about y 4 and about y 28 | The server's reach (16 and 20) is unaffected. A lane's ground y comes from `Lane<k>Exit` (y 1) |
| PullSign at (74, 0, −134) facing +X | Layout plan G4: **(78.8, 2, −134), facing −X** | As built (d5-25) |
| KiteSign at (333, 24, 150), on the summit | Layout plan G5: **(272, 2, 141)**, at the hill's foot | Show me leads to the foot; the stand's bubble greets at the top |
| The big tractor laps along z −116 | Layout plan G4: the **north headland**, TractorRoute W01 (26, 0, −153), W02 (68, 0, −153) | B04's route rows; the ride runs there |
| RideSpot on "the HayTrailer" | d5-23: child of `Countryside/Near/Animals/Tractor/Trailer`, at +2.4 studs, with a `RidePrompt`; off while RIDE_SPOT is false | Its own piece, B13 |
| GuessOpen false during the pause (A9) | True in the pause (232 #2) | False while paused |
| Content.Attributes GuessLbs, GuessTrueLbs, GuessBand | Names with no writer (230b #1; 229c #6) | Dropped (LOW) |
| Regatta.RushedShare 0.6 | 0.45 (decision 83) | A graded rushed share while open (J) |
| FairRacers carry name and shirtHex | `{ id, paceSeconds, cropId }` (names and shirts from FairFolk) | Unchanged |

### 4.2 New modules

**TractorPullService (ModuleScript) — ServerScriptService.Services.TractorPullService** (about 600 lines)

- **Purpose:** the Tractor Pull (A5): three lanes, the pedal-state simulation, three pulls a round, and one result.
- **Registration:** `FairRoundService.register("pull", { kinds = { "Pedal" }, canStart, begin, input, abandon })`.
- **canStart(player, option)** returns false, with a reason for the drills, unless:
  - the service is ready and `FairCardService.isOpen()`;
  - the fair is not paused;
  - option is 0;
  - a lane is free.
- **begin(player, option, mark):**
  - the lane is the mark's `Lane` attribute (`Attr.LanePrefix`) if that lane is free, else the free lane whose `Lane<k>Start` is nearest the root;
  - pull 1 (load 1) gets its GO at `now + Pull.CountdownSeconds`;
  - it writes the folder's `Lane<k>UserId` and the player's `PullLane`, `PullLoad` 1, `PullFt` 0, `PullStartsAt` and `PullStallUntil` 0;
  - with no lane it calls `task.defer(endRound)`. That cannot happen, because handlers never yield between canStart and begin.
- **input(player, "Pedal", value, t):** 1 means held, 0 released. A value equal to the current state is ignored. A change is queued at its server stamp t (FairRoundService's `GetServerTimeNow`).
- **The tick** runs every `Fair.TickSeconds` on a Heartbeat accumulator, inside pcall, never two steps at once, as RegattaService's does.
  - **The simulation:** for each round in a pull, `FairRules.pullStep` runs over each sub-interval between queued stamps, with `Pull.GraceShare`.
  - **Publishing:** PullFt (one decimal) every `Fair.PublishSeconds`, and PullStallUntil on a change.
  - **A pull ends** at `Pull.FullPullFt` (a full pull) or at `PullStartsAt + PullSeconds`. After `ResetSeconds` the next pull's GO comes (PullLoad + 1, a new PullStartsAt).
  - **The result, after pull 3:** `FairCardService.recordResult(player, "pull", { tier = heaviest load fully pulled (0-3), best = whole total feet (0-150), shown = the same feet })`.
  - **Then:** `FairRoundService.endRound`; the lane frees; the Pull* attributes go to nil.
  - **The backup release:** a rider more than `Fair.ExitPivotBeyondStuds` from `Lane<k>Exit`, and inside the lane's swept box, is pivoted onto the exit, lifted by HipHeight plus half the root, facing +X.
- **abandon(player):** the lane frees, the attributes clear, and nothing is recorded. FairPlay ends a left round itself, and a respawn sends Fair_Leave.
- **Edge cases:**
  - a player gone from Players: the lane frees with no result;
  - the fair closing: through FairRoundService.abandonAll;
  - the finale pause: refuses starts only, so a running round finishes.
- **init:**
  - it resolves `Workspace.Map.Countryside.Near.PullLanes.ChalkLines` with `Lane1Start..Lane3Start` (GameStart, GameId "pull", Lane k) and `Lane1Exit..Lane3Exit`, by exact path;
  - a disabled row (a dark server) makes it return quietly;
  - a missing piece gives one warning and the game stays shut.
- **dev (Studio only):** `dev("Pull")` returns the state; `dev("Pull", "Hold", k)` marks lane k taken by a ghost; `dev("Pull", "Free")` releases it.
- **Depends on:** Balance, Content, FairRules, FairCardService, FairRoundService.
- **Writes (it is the one writer of each):** the Player's PullLane, PullLoad, PullFt, PullStartsAt and PullStallUntil; and `Lane1UserId..Lane3UserId` on the PullLanes folder (0 = free).

**KiteService (ModuleScript) — ServerScriptService.Services.KiteService** (about 500 lines)

- **Registration:** `register("kite", { kinds = { "Slider" }, ... })`.
- **canStart(player, option):**
  - ready, open, not paused;
  - option is a whole `1..#Content.KiteLooks`;
  - the look is owned: either `look.column == "plain"`, or some `PlayerData.get(player).index["<cropId>:<column>"] > 0`;
  - a FlyerSpot is free (`Kite.Flyers`).
- **begin:** the free FlyerSpot nearest the root; `KiteSpot`, `KiteLook` = option, `KiteFt` 0, `KiteStartsAt = now + Kite.CountdownSeconds`; Analytics `KiteLook` (option).
- **input(player, "Slider", notch, t):** the latest notch and its stamp replace the previous one.
- **The tick** runs every `Fair.TickSeconds` from GO to `GO + Kite.RoundSeconds`:
  - `height = FairRules.kiteStep(height, FairRules.inBand(notch, t, Kite.LagWindowSeconds), gust share at t, dt)`;
  - `KiteFt` (whole) every PublishSeconds;
  - **at the end:** `recordResult(player, "kite", { tier = whole ft, best = whole ft })`; endRound; the spot frees; the Kite* attributes go to nil.
- **abandon:** the spot frees, and nothing is recorded.
- **init:** `Workspace.Map.Countryside.Middle.KiteHill.KiteStand`, with `StartPromptAnchor` (GameStart "kite") and `FlyerSpot1..FlyerSpot6`. A disabled row returns quietly.
- **dev (Studio only):** `dev("Kite")` returns the state; `dev("Kite", "Hold", k)` holds spot k.
- **Writes:** the Player's KiteSpot, KiteLook, KiteFt and KiteStartsAt.

**Client.TractorPull (ModuleScript)** (about 650 lines)

- **Registration with FairPlay:**
  - `kind "Round"`, `button "ButtonPull"`, `control "Hold"`;
  - `words { ready = "BigReady", go = "PullGo", play = "BigHold" }`, `layout "Pull"`;
  - `offerable` and `canStart`: some `PullLanes.Lane<k>UserId == 0`;
  - `line`: FairPlay's default, or LineToday;
  - `begin`, `finish`, `held` (the PedalCreak loop);
  - `pose`: the rider on the moving copy's `RiderSeat` while the own lane runs;
  - `exit`: `Lane<k>Exit`;
  - `camera`: none, so FairPlay uses ChalkLines' `GameCamera`, which frames x 13-67 at 16:9;
  - `result`.
- **Drawing,** for each busy lane:
  - the idle `Tractor<k>` and `Sled<k>` are hidden locally (LocalTransparencyModifier 1);
  - a copy of `Assets.Games.PedalTractor` and `PullSled`, plus `SledPumpkin` × PullLoad (the owner's HeaviestCrop look), moves −X by `ft × Pull.StudsPerFt`. The own copy uses the predicted ft; others use PullFt, smoothed;
  - CartDust behind a moving sled; WheelSpin and a small sway on a stall; Ribbon and a little confetti at the bunting on a full pull.
- **The panel:**
  - `Panel.Pull.Dial`: the ticks are coloured from `FairRules.greenBand(load, ft, 0)` and `Pull.RedFrom`, and the needle shows the client's own prediction. On a server stall (a PullStallUntil change) the needle snaps to `SpinDropTo`;
  - `FeetLabel`: MarkFeet;
  - `PullLabel`: PullCount.
- **Prediction:** `FairRules.pullStep` with the local pedal from PullStartsAt, eased toward PullFt.
- **Hook:** `Workspace.ClientFx.Games` `Pulls`.

**Client.KiteHill (ModuleScript)** (about 600 lines)

- **Registration with FairPlay:**
  - `kind "Round"`, `button "ButtonFly"`, `control "Slider"`, `mode "Kite"`, `layout "Kite"`;
  - `option`: the chosen look, by default plain = 1;
  - `extra`: a LookButton press cycles to the next owned look (UiTap, the portrait pops);
  - `lookPicture`: `Items.Kite_<id>`;
  - `offerable` and `canStart`: fewer than `Kite.Flyers` players have a KiteSpot;
  - `begin`: the client pivots its own character onto its FlyerSpot, facing +X, once, with controls off;
  - `pose` and `exit`: none;
  - `camera`: from `KiteStand.GameCamera`, looking at the point `Kite.CameraLookShare` of the way from the flyer to the own kite, so a 500-ft kite stays in frame;
  - `notch`: sounds;
  - `result`.
- **The LookButton** shows only when 2 or more looks are owned (`ClientState.ownedLooks()`).
- **Drawing,** for every flyer within `Kite.RenderWithinStuds` of the camera:
  - an `Assets.Games.Kite` with its Sail painted `KiteLooks[KiteLook].sailHex`;
  - placed at `FlyerSpot + up (VisualBaseStuds + ft × VisualStudsPerFt) + (+X) × (DownwindStuds + ft × DownwindPerFt)`;
  - a Beam from the flyer's RightHand to the kite's `Bridle`.
- **The wind's life:** GustStreaks near the own kite during a gust (at most 6 per second); `CountrysideLife.setSailBoost(Kite.SailBoost)` while any kite flies and a gust is within `GustWarnSeconds`; KiteFlutter as a loop; CountryGust at each own gust.
- **The panel:** `Panel.Kite.HeightLabel` (MarkFeet), `TimeLabel` (KiteLeft from KiteStartsAt + RoundSeconds), and `GustCue` (GustComing, `GustWarnSeconds` ahead).
- **The Slider:** the Band comes from `FairRules.windAt(serverNow)` ± BandHalfWidth; the Thumb sits at the notch.
- **Prediction:** `FairRules.kiteStep` with lag 0, eased toward KiteFt.
- **Hook:** `Workspace.ClientFx.Games` `Kites`.

### 4.3 Changed modules (only what changes)

Each entry gives the module's CURRENTLY, then its CHANGE, READS and EDGE.

**FairRules** (775 lines, pure)
- **CHANGE:**
  - **The pull:** `needleAfter(needle, held, seconds)`; `greenBand(load, ft, grace) -> (low, high)`, linear from GreenStart to GreenEnd, widened by grace on each side; `pullStep(state: PullState, held, seconds, grace) -> PullState`, with `PullState = { needle, ft, redFor, stallLeft, load, full }`.
    - Speed is `SpeedFtPerSecond[load]` in the graced green, `CrawlShare` of it outside, and 0 while stalled or at needle 0.
    - `RedHoldSeconds` at or above `RedFrom` stalls `SpinStallSeconds` and drops the needle to `SpinDropTo`.
    - ft is capped at FullPullFt.
  - `pullMarks(full: {boolean}, feet: {number}) -> (tier, totalFt)`.
  - **The kite:**
    - `windAt(t) -> (centre, gust, warn)`, with `centre = BandBase + BandSwing·sin(2πt/P) + GustRise·g(t)`;
    - `inBand(notch, t, lag)`: inside BandHalfWidth at t, t − lag/3, t − 2lag/3 or t − lag;
    - `kiteStep(height, inBand, gust, seconds)`: GustClimb while gust ≥ GustFrom, else Climb in band, else −Sink; floored at 0.
  - `cardFull` (section 3.2).
  - `markText`: bestUnit `ft` → `Text.MarkFeet` with formatWhole.
  - **strokeQuality's rushed branch:**

    ```lua
    local gap = Regatta.RushedGapSeconds
    return if gap then dt / gap else Regatta.RushedShare, STROKE.Rushed
    ```

  - **configProblems** gains:
    - Pull: the bands lie inside 0..1, narrow with the load and sit below RedFrom; three speeds;
    - Kite: `RoundSeconds == 4 × WindPeriodSeconds`; the band stays inside 0..1 at its extremes; the gust fits inside a period;
    - KiteLooks' columns are `Balance.Index.Columns` or `FestivalColumn`;
    - FairInputs: Pedal's maxValue is 1 and Slider's is `Kite.Notches`;
    - `RushedGapSeconds ≥ GoodUpToSeconds` when it is set.
  - The header names the one fact it inherits: enabled and Holes come from Balance's switch.
- **READS:** Balance.Pull, Kite, Regatta, FairCard and Index; Content.KiteLooks and FairInputs; Text.MarkFeet.
- **EDGE:** a load is clamped to 1..3. A non-finite t gives the base band and no gust.

**FairRoundService** (485 lines): **no code change.** The header may say that the pull and the kite register through the existing API.

**FairCardService** (1,117 lines)
- **CHANGE:**
  - (1) The full rule (section 3.4).
  - (2) **`Result.shown: number?`.** Row 34's b is `shown or mark`, on the unrecorded path too, and shown is validated like `best`.
  - (3) **markWords:** unit `loads` gives `Text.SignMarkLoad` for tier 1, else `SignMarkLoads` (%s); unit `ft` gives `Text.MarkFeet`.
  - (4) **SIGNPOST_BOARDS** gains `{ board = "Board_Pull", text = Text.SignpostPull, gameId = "pull" }`. For a row with a gameId, `writeSignposts` sets each face's `Enabled = FairRules.isEnabled(index)` and writes the words only then.
  - (5) **R, the rail row:**
    - **Resolve, at init:** each Patch's `Gate.RibbonRail.RailBoard.<RailFront|RailBack>.Pennants` (each `Pennant_<gameId>` with Flag and Star1..Star3). A rail not re-laid yet is skipped silently.
    - **Write:** `writeRail(patchIndex, profile?)` sets `Pennants.Visible = Balance.Fair.Drop51Open`, and for each enabled game `Flag.Visible = tier ≥ 1` and `Star<i>.Visible = i ≤ tier`.
    - **When it writes:**
      - at onJoin, if PatchIndex > 0;
      - on the player's PatchIndex change, for a waiting player;
      - after each committed result with a new pennant, **after** its row 33 notifies, so PlotSigns hides the flag before it shows;
      - at clear: blank, while PatchIndex still names the patch (leaveFair runs before GardenService.clear).
  - (6) **checkConfig:** Text.SignpostPull, SignMarkLoad and SignMarkLoads must exist.
- **EDGE:** a waiting player (PatchIndex 0) has no rail. On a dark server the Pennants frames stay hidden.

**Main** (661 lines)
- **CHANGE:**
  - `loadFair` and `startFair` for TractorPullService and KiteService after RegattaService. The init order becomes FairCard → FairRound → Regatta → TractorPull → Kite → Guess → Duckling → setPublisher;
  - `leaveFair` adds `TractorPullService.clear` and `KiteService.clear` after `FairRoundService.clear`;
  - `REQUIRED_REMOTES` gains "Fair_Cheer" (S4 only, in the same chunk as the RemoteEvent);
  - `DEV_FAIR` gains Pull and Kite, both passing `first` and `second`, and Race now passes `first` for "Ghost";
  - the header.
- **EDGE:** both new services are fenced in pcall, as the five are.

**Analytics:** `Custom` gains `KiteLook` (the look index, 1-5), `FairCheer` (a counter, S4) and `DuckKeepsake` (a counter, S6). That makes 20.

**RegattaService** (S4)
- **The Fair_Cheer handler** (the section 4.4 row) is bound in init. It resolves Ui_Notify and sends `FireAllClients(38, userId, 3)`.
- **The ghost race, for D37:** `dev("Race", "Ghost")` (Studio only) starts a gathering with racers only.

**DucklingService** (S6)
- The homecoming's `extra` also sets `draft.keepsakes[Content.KeepsakeIds.Duckling] = true` when `Balance.Fair.Drop51Open` and `ducks.fullDays >= Ducks.KeepsakeDays`.
- **onJoin catches up:** one update when the server is open, fullDays ≥ 7, the profile has no keepsake and can be written.
- It publishes `DuckKeepsake` (true or nil) at join and at the grant.
- Analytics `DuckKeepsake` at the grant.

**GuessService** (232 #2): `showStand`'s open becomes "the window holds and not `FairCardService.isPaused()`".

**ContestService** (P1, report 217): `closeRound` runs the ceremony whenever the closed round's standings hold any entry. While Drop51Open, the seeded growers always count. The grant loop stays player-entrants-only, and ContestCeremony's b = 0 when no player entered.

**FairPlay** (1,750 lines)
- **CHANGE:**
  - **Handlers gain** `control` ("Tap" by default, "Hold" or "Slider"), `option: (() -> number)?`, `mode: string?` ("Game" by default), `held: ((down) -> ())?`, `notch: ((n) -> ())?`, `extra: ((button) -> ())?` and `lookPicture: (() -> string?)?`.
  - **Offers** use `handlers.mode`. `activate` sends a non-GameButton press to `extra`.
  - **Hold input:** BigButton InputBegan and InputEnded; UserInputService.InputEnded for that touch or mouse; Space and ButtonA through ContextActionService, Begin and End; the world click.
  - **Slider input:** `Slider.Thumb` drag; a Track tap; W/S and Up/Down every `Kite.SliderStepSeconds`; Thumbstick2 Y past `Kite.StickDeadzone`.
  - **`sendInput(kind, value)`** is the one literal `Fair_Input:FireServer` site. Sends are at least `Fair.InputGapSeconds` apart, the current state is repeated every `Fair.InputRepeatSeconds` while Playing, and the latest state wins.
  - **The BigButton** hides for Slider games, and the Ring shows only for Tap games.
  - **FairTest:** `down`, `up` and `slider` (n).
  - **`sendStart(game)`** sends `option()`.
  - **The result card holds** until Done, Again or `Fair.ResultTimeoutSeconds`, whatever the game's pose does (238's card closed about 4 s after the finish).
- **EDGE:** a release lost by the rate limiter is corrected by the next repeat within 0.25 s (D20.7).

**FairCard:**
- section 3.5;
- 234 #4: `featuredFirstDay` returns **true** before the anchor, so the Regatta's line plays once a visit until Fri 6 Nov;
- 234 #5: the fillHoles fix as written;
- 234b #11: a guess's punch waits until `GuessStand.revealShownAt() + FairCard.GuessPunchAfterSeconds`, at most `GuessPunchWaitSeconds`.

**ClientState:**
- PLAYER_EXACT gains PullLane, PullLoad, PullFt, PullStartsAt, PullStallUntil, KiteSpot, KiteLook, KiteFt, KiteStartsAt and DuckKeepsake (section Fair);
- getters `pull()`, `kite(player?)` and `ownedLooks()` (plain plus any column with `ClientState.idx(crop, column) > 0`);
- **no** Fair_* remote in `Remotes`.

**ActionBubble:**
- MODE gains Kite and Cheer;
- MODE_BUTTONS: `Kite = { "GameButton", "LookButton" }` and `Cheer = { "CheerButton" }`;
- WIDTH: LookButton 84 and CheerButton (the handoff's value);
- LABEL_COPY: LookButton "ButtonLook", and CheerButton "ButtonCheer" in S4's hunk only;
- render writes `view.lookPicture` to `LookButton.Portrait`;
- F while the LookButton shows calls `activate(offer, "LookButton")`, as FACE_KEY does;
- #75's E fallback (tier M).

**PropLife:**
- `answers()`, and the Pond and Scarecrow reactions, also need `Balance.Fair.Drop51Open`;
- **S3 Ride:**
  - KIND Ride, on RideSpot marks (tag RideSpot);
  - offered while open, while `CountrysideLife.isAnimating(tractor)`, within `Ui.PromptDistanceStuds`; glyph "Ride", label ButtonRide, prompt RidePrompt;
  - use: a `Prop.RideHopSeconds` hop onto the RideSpot's pose, then a seated pin every frame;
  - it ends after `CountrysideLife.lapSeconds(tractor)` (36 s), on a jump, on a move after `SitGraceSeconds`, on a respawn, when the tractor stops animating, or when the fair closes;
  - the release stands the rider `Prop.RideOffStuds` beside the trailer, on the ground (by a ray);
  - hook: PropSeated "Ride".

**CountrysideLife:**
- `react(model, kind, towards)`:
  - **Cow:** 234b's C1 and C2 as written;
  - **Pond:** the three Duck movers take a client-local outward offset of `Prop.ScatterStuds` over ScatterSeconds, then regroup over RegroupSeconds;
  - **Scarecrow:** the Hat joint tips `Prop.HatTipDegrees` and back over `Motion.FloatSeconds`;
- `setSailBoost(multiplier)`: the extra turn accumulates while boosted;
- `isAnimating(model)`;
- `lapSeconds(model)`: 2 × (route length / TractorStudsPerSecond + TractorPauseSeconds);
- **EDGE:** a reaction on a mover that is not animating starts it for its duration.

**Ducklings:**
- #116: a follower's feet lift to the water surface where the ground under it is below the water. One downward ray per follower every `Ducks.SurfaceCheckSeconds`, with IgnoreWater false. The scripter first confirms what the Mill Pond's surface is: B01's Terrain water, or the part 238 #3 reads;
- 234b #7: followers also wait while the leader `Humanoid.Sit`;
- **S6:** for each player with `DuckKeepsake` and a PatchIndex, within `Fair.ParadeWithinStuds`, one Duckling (or `Assets.Games.DucklingKeepsake` if present) waddles the `Ducks.KeepsakeLoop` round `Patch<N>.Gate.ArrivalPoint` at `KeepsakeStudsPerSecond`;
- a grant during the session shows `Notify.notice(KeepsakeDuckling, Items.Duckling)` once.

**PlotSigns (S5):**
- on row 33 for the own player, the rail's `Pennant_<id>.PopScale` goes to 0 locally;
- when the rail is on screen within `Contest.RailInViewStuds`, it pops (0 → 1) with its stars, PennantFlap, then PennantBell and GateSparkle, as rosettes do.

**Regatta (client):**
- **S4:** a provider (mode Cheer, rank 2), offered while RaceState is Racing, the player has no lane, the root is within `Regatta.CheerStuds` of PondCentre, and the server is open;
  - its press is the literal `Fair_Cheer:FireServer()`, with the remote found without waiting and a local 2-s dim;
  - row 38 puts CheerPuff (12) over the cheerer's head and soft Claps (3D);
- 234b #10 and 238: the own boat stays drawn, and the race camera keeps its last frame, while the result card shows.

**GuessStand:** 234b #12 (ring the pennant sounds only when `Pennant_guess` rose since the guess was accepted); `revealShownAt()`.

**Notify:** `REGISTRABLE.FairCheer` (row 38, for Regatta).

**Sfx:** GROUP_OF gains PedalCreak, WheelSpin and KiteFlutter (World).

**FairClient:**
- `optionalModule("TractorPull")` and `optionalModule("KiteHill")`, started after Regatta, only with FairPlay running;
- render steps: TractorPull and KiteHill before FairPlay, and after PropLife and CountrysideLife;
- second steps;
- 234 #6: one shared optional-GUI deadline.

**GoalPicker:**
- #31 and #118: `tap()` answers every kind. A Prize goal with no own bed draws the Trail to the Prize Field's gate (`Map.FestivalField.Entrance`). A goal with no target bumps the chip with UiTap;
- #91: from 7 days before the finale, the Prize plant goal reads GoalPrizePlantLate.

**Balance and Content:** section 4.7.

### 4.4 Data flow (new and changed rows only)

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Fair_Start | RemoteEvent | C→S | gameIndex (whole 1..#FairGames); option (whole 0..31: 0 for the regatta and the pull; a KiteLooks index 1..5 for the kite) | As built: RateLimiter (1 s), types, PatchIndex, canWrite, isOpen, not paused, not in a round, reach to the game's nearest GameStart within its row's reachStuds (pull 16, kite 20). **The row must be enabled** (false while dark). Then the game's canStart (section 4.2) | The round begins: pull or kite attributes, analytics FairRoundStarted (+ KiteLook) |
| Fair_Input | RemoteEvent | C→S | kind (whole 1..3: Stroke, Pedal, Slider); value (Stroke 0; Pedal 0 or 1; Slider 0..20) | RateLimiter (0.08 s); kind and value in range by Content.FairInputs; isOpen; in a round whose game takes that kind; stamped with `GetServerTimeNow()`. The pull ignores a repeated state; the kite keeps the latest notch | The simulation takes it; nothing is granted |
| Fair_Leave | RemoteEvent | C→S | none | As built (always allowed) | Pull or kite: the lane or spot frees, its attributes clear, no result |
| **Fair_Cheer (S4)** | RemoteEvent | C→S | none (intent: cheer the race) | RateLimiter "Fair_Cheer" (2 s); `Balance.Fair.Drop51Open`; `FairCardService.isOpen()`; PatchIndex > 0; RegattaService ready; a race Racing with GO passed; the player has no lane in it and `FairRoundService.inRound(player) == nil`; a live HumanoidRootPart within `Regatta.CheerStuds` (40) of the Mill Pond's PondCentre | `Ui_Notify:FireAllClients(38, player.UserId, 3)`; Analytics FairCheer; nothing granted or saved |
| Ui_Notify | RemoteEvent | S→C | (index, a, b, c, d) | Client: index 1..38, numbers finite | Section 4.5 |

**Literal FireServer sites:** 15, one per C→S remote. They are the existing 10, plus FairPlay's 3 (Fair_Start, Fair_Input, Fair_Leave), GuessStand's 1 and Client.Regatta's 1 (Fair_Cheer). Pedal and Slider share FairPlay's single Fair_Input site.

### 4.5 Ui_Notify

| # | Id | Change |
|---|---|---|
| 31 | FairPunch | d = 1 only when this punch filled the card **and paid** its prize (section 3.4) |
| 34 | FairResult | b = `Result.shown or tier`, so the pull's card counts its total feet; the kite's tier is already feet |
| 38 | **FairCheer** (S4; text "") | New. a = the cheerer's UserId, b = the game index (3). To all clients. The client resolves `Players:GetPlayerByUserId(a)` and ignores a player who has left. No words, no name |

### 4.6 Attributes (one writer each)

- **Player, written by TractorPullService:**
  - `PullLane` (1-3);
  - `PullLoad` (1-3);
  - `PullFt` (one decimal, 5 Hz);
  - `PullStartsAt` (server time of the current pull's GO);
  - `PullStallUntil` (server time; 0 = none).
- **Player, written by KiteService:** `KiteSpot` (1-6), `KiteLook` (a KiteLooks index), `KiteFt` (whole, 5 Hz) and `KiteStartsAt` (server time of GO).
- **Player, written by DucklingService:** `DuckKeepsake` (true, or absent).
- **Folder `Workspace.Map.Countryside.Near.PullLanes`, written by TractorPullService:** `Lane1UserId..Lane3UserId` (0 = free).
- **Studio only:** `DevD51Dark` on `ReplicatedStorage.Shared.Config.Balance`. It is set in Edit before a play session, and the preflight removes it.
- **Client test hooks:** `Workspace.ClientFx.Games` gains `Pulls` and `Kites` (counts drawn); PropSeated reads "Ride" while riding; `ActionGui.Bubble` Mode can read "Kite" and "Cheer".
- **Server-written GUI properties:** each rail's `Pennants` frame and its flags and stars; Board_Pull's faces.

### 4.7 Config

**Balance (new and changed rows):**

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Fair.Drop51Enabled | boolean | false; **the last write sets true** | Balance, the preflight | the release switch |
| Fair.Drop51Open | boolean | Drop51Enabled, or Studio without DevD51Dark | Content, FairRules, FairCardService, RegattaService, DucklingService, ContestService, PropLife, Regatta, ActionBubble | one load-time truth on every VM |
| Fair.InputGapSeconds / InputRepeatSeconds | number | 0.1 / 0.25 | FairPlay | at most 10 sends a second, above Fair_Input's 0.08-s limiter; a dropped state is corrected within 0.25 s |
| FairCard.Holes | number | 4 open, 3 dark | as built | section 3 |
| FairCard.GuessPunchAfterSeconds / GuessPunchWaitSeconds | number | 1.2 / 6 | FairCard | 234b #11: the reveal's words first |
| RemoteCooldowns.Fair_Cheer | number | 2 | RateLimiter | S4 |
| Bubble.OfferRank Kite / Cheer | number | 1 / 2 | ActionBubble | rebase 185 A3 |
| Regatta.RushedGapSeconds | number? | 1 when open, absent when dark | FairRules | J: a rushed stroke carries dt / 1 of a good one, so rushing moves at 1.28 studs/s at any gap, below every good rhythm (1.347 and up). The ±80 ms miss drops from about 13 % to under 1 % by the same count as 232 #1's model |
| Regatta.CheerStuds | number | 40 | RegattaService, Regatta | S4: the whole bank |
| Pull.Lanes / Pulls / CountdownSeconds / PullSeconds / FullPullFt / ResetSeconds / StudsPerFt | number | 3 / 3 / 3 / 14 / 50 / 1.5 / 1 | TractorPullService, FairRules, TractorPull | A5 |
| Pull.NeedleKnee / NeedleRiseFast / NeedleRiseSlow / NeedleFall | number | 0.40 / 0.8 / 0.22 / 0.30 | FairRules | no rapid tapping (A5) |
| Pull.RedFrom / RedHoldSeconds / SpinStallSeconds / SpinDropTo | number | 0.85 / 0.5 / 1.0 / 0.50 | FairRules | the stall |
| Pull.GreenStart / GreenEnd | {{number}} | {{0.40, 0.78}, {0.45, 0.76}, {0.50, 0.74}} / {{0.48, 0.75}, {0.53, 0.72}, {0.57, 0.72}} | FairRules, TractorPull | the band narrows with the load |
| Pull.GraceShare / SpeedFtPerSecond / CrawlShare / DialTicks | number / {number} | 0.04 / {6, 5.5, 5} / 0.25 / 40 | FairRules, TractorPull | lag tolerance (board #2); the slowest full pull takes about 11 s; the dial's resolution is 0.025 |
| Kite.Flyers / CountdownSeconds / RoundSeconds / Notches | number | 6 / 3 / 45 / 20 | KiteService, KiteHill, Content | A6 |
| Kite.WindPeriodSeconds / GustAtShare / GustSeconds / GustRampInSeconds / GustRampOutSeconds / GustWarnSeconds / GustFrom | number | 11.25 / 0.55 / 3 / 0.5 / 0.8 / 2 / 0.5 | FairRules, KiteHill | four periods a round, the same for everyone |
| Kite.BandBase / BandSwing / GustRise / BandHalfWidth / LagWindowSeconds | number | 0.35 / 0.12 / 0.35 / 0.12 / 0.3 | FairRules | A6 |
| Kite.ClimbFtPerSecond / GustClimbFtPerSecond / SinkFtPerSecond | number | 8 / 20 / 6 | FairRules | a perfect round is about 535 ft; 400 ft needs about 83 % in the band |
| Kite.SliderStepSeconds / StickDeadzone / CameraLookShare / GustStreaksPerSecond | number | 0.08 / 0.5 / 0.6 / 6 | FairPlay, KiteHill | input, camera, the phone emitter budget |
| Kite.VisualBaseStuds / VisualStudsPerFt / DownwindStuds / DownwindPerFt / RenderWithinStuds / SailBoost | number | 20 / 0.2 / 20 / 0.05 / 600 / 3 | KiteHill, CountrysideLife | kites as backdrop (board #7) |
| Ducks.KeepsakeDays / KeepsakeStudsPerSecond / SurfaceCheckSeconds | number | 7 / 1.5 / 0.25 | DucklingService, Ducklings | S6; #116 |
| Ducks.KeepsakeLoop | {{number}} | {{−3, 3}, {3, 3}, {3, 7}, {−3, 7}} (studs: x to the right, z into the patch, from Gate.ArrivalPoint; proposals the world proof fixes) | Ducklings | S6 |
| Prop.CowLookDegrees / CowLookSeconds / HatTipDegrees | number | 60 / 6 / 20 | CountrysideLife | H (234b C3) |
| Prop.RideHopSeconds / RideOffStuds | number | 0.3 / 3 | PropLife | S3 |
| Stall.OpenStuds | number | 15 → **20** | ActionBubble | #85, with B12's prompt reach of 20 |
| Guess.RevealFloatStuds | — | **removed** | — | #117 |
| Audio.PedalCreak / WheelSpin / KiteFlutter | AudioRow | the GM's licensed picks; PedalCreak and KiteFlutter looped; a key with no take is absent | Sfx | A13 |

**Content (append only):**
- `local Balance = require(script.Parent.Balance)`.
- **FairGames:** the pull and kite rows get `enabled = Balance.Fair.Drop51Open`. Their order is unchanged.
- **FairInputs:** add `{ id = "Pedal", maxValue = 1 }` and `{ id = "Slider", maxValue = Balance.Kite.Notches }`.
- **KiteLooks (new type and table):** `{ id, displayName, column, portrait, sailHex }`. The rows are plain, frosted, golden, moonlit and jack; their columns are `plain`, `frosted`, `golden`, `moonlit` and `jack`; their portraits are `Kite_<id>`; sailHex is the KiteRack model's five colours.
- **KeepsakeIds:** `{ Duckling = "fair_duckling" }`. It is a set entry in the v3 `keepsakes` field, so the shape does not change.
- **Messages:** row 38 `FairCheer` (S4's hunk).
- **Text:**
  - SignClear_pull "A full pull for a punch", SignClear_kite "100 ft for a punch";
  - SignpostPull "Tractor Pull";
  - MarkFeet "%s ft";
  - SignMarkLoad "1 pumpkin", SignMarkLoads "%s pumpkins".
- **Copy:**
  - buttons: ButtonPull "Pull", ButtonFly "Fly", ButtonLook "Look", ButtonCheer "Cheer" (S4), ButtonRide "Ride" (S3);
  - the big button: PullGo "Pull!", BigHold "Hold";
  - the pull's panel: PullCount "Pull {n} of {total} · {load} pumpkins", PullGoalPunch "A full pull for a punch", PullGoalPennant "Pennant: pull {n} pumpkins";
  - the kite's panel: KiteGoalPunch "100 ft for a punch", KiteGoalPennant "Pennant: {mark}", GustComing "Gust coming!", KiteLeft "{time} left", LineKites "{n} kites up";
  - the keepsake: KeepsakeDuckling "A duckling moved in at your patch!";
  - GoalPrizePlantLate "Plant a Prize Pumpkin · weigh-off {date}" (#91).
- **Attributes:** add the section 4.6 names, DevD51Dark, Pulls and Kites. Drop GuessLbs, GuessTrueLbs and GuessBand (LOW).
- **Tags:** add RideSpot (S3).
- **Portraits:** `Loading.Pull` gets the GM's real capture of the pull lanes, replacing the provisional Field picture (Portraits.luau line 174). Items Game_pull, Game_kite and Kite_* already exist.

### 4.8 Existing system interactions

| System | How 5.1 touches it | Edge cases |
|---|---|---|
| FairCardService.recordResult | two more games; `Result.shown` | an unwritable profile: the card still shows the mark (shown), and nothing is recorded |
| The card (FairCard, GoalPicker, RibbonsPage, FairPlay) | Holes 4; the full rule | the release day (section 3.3) |
| FairRoundService | two registrations; kinds Pedal and Slider | a begin that throws ends through abandon (as built) |
| RegattaService | Fair_Cheer; the ghost race (Studio) | a cheer while Gathering or Idle is refused |
| ActionBubble | modes Kite and Cheer; the LookButton's F; #75 | the LABEL_COPY buttons must exist before the hunk |
| GardenService (the rail's Items) | **unedited.** FairCardService writes only the Pennants subtree, and the re-layout only moves the Items' frames | GardenService writes Items' Visible, Picture and CountLabel, so the new positions stand |
| CountrysideLife's movers | reactions, the sail boost, the ride's lap | a ride ends if its tractor leaves the animated set |
| Ducklings, PlotSigns | keepsakes; the water; seated leaders; the pennant pop | a keepsake owner still waiting for a patch draws nothing; a pennant won with the rail out of view waits |
| ContestService (P1) | the ceremony at every boundary | it grants to player entrants only; the contest round's reveal is unchanged (GuessService reads ContestEndsAt) |
| LoadingScreen, FairShowcase, FolkRules | the pull and kite rows and TheoPull and BertGames play once enabled | none, once Loading.Pull is real |
| PlayerSchema, PlayerData | untouched | the keepsake is a set entry; pennants and bests take new keys only |
| MonetizationService | untouched; still the one ProcessReceipt | nothing is sold |

### 4.9 The polish, by owner

Tier L is cut at step 4 of section 1.2, tier M at step 8. Each code item installs in its wave's reviewed chunk, and each world item is a recorded piece with an undo.

| Item | Owner | Fix | Where | Tier |
|---|---|---|---|---|
| #86 the notch at Patch 1's north-east corner | world-builder | B09: RecordsBoardRearFill grows to x −35..−14 (0 parts) | d5-26 | M |
| #98 the stall crates by the path | world-builder | B10: Crate1-4 solid | d5-26 | M |
| #111 Pip's arm in the counter | world-builder, then luau-scripter | B11: the lane marks at x −42.6; re-run 210's arm sampler | d5-26 | M |
| #85 the stall's west and south approaches | world-builder and luau-scripter | B12 (ShopPrompt reach 20) plus Balance.Stall.OpenStuds 20 | d5-26, Balance | M |
| #97 the flower beds every route crosses | world-builder | B14 (proposed id): 8-wide gaps where R01-R19 leave the green; re-run d5-76 with the beds counted | new piece | L |
| #103 the "New Plot" sign behind a show pumpkin | world-builder | a new player's arrival captured in play first; move the sign only if confirmed (B15) | — | L |
| #108 the KiteSign beside the dirt | world-builder | judge it in B07's capture; move it up to 1 stud if it crowds the dirt | B07 | L |
| #64, #102 | GM | close: #64 is FIXED by Drop 5 (236 D26: walked through, no climb); #102 is obsolete since B01 is built | buglist | — |
| #75 E only works while the prompt is on screen | luau-scripter | ActionBubble binds E and ButtonX for the focused offer while its prompt is not shown (ProximityPromptService PromptShown/Hidden), and unbinds when it is shown | ActionBubble | M |
| #73 the gift page opens over the second planting | luau-scripter | Satchel's gift pop waits for a calm second after a plot's Plant or Water bubble changes | Satchel | M |
| #65 the seed-stall bubble gives no answer | luau-scripter | a pulse along the Trail's first dots on each press | ActionBubble, Trail | M |
| #31 and #118 the chip tap does nothing | luau-scripter (experience-designer picks the targets) | section 4.3, GoalPicker | GoalPicker | M |
| #91 the late-season chip | luau-scripter | GoalPrizePlantLate from 7 days before the finale | GoalPicker, Content | M |
| #72 no bubble on a Prize bed's far half | luau-scripter | the Prize bubble's range measured to the bed's soil footprint | ActionBubble, Season | M |
| 234b #10 and 238: the result card leaves early, over an empty pond | luau-scripter | section 4.3 (FairPlay, Regatta) | FairPlay, Regatta | M |
| #114 the heart's last frame | luau-scripter | the fade finishes before Enabled false | StallCat | L |
| #116 a duckling under the pond's water | luau-scripter | section 4.3, Ducklings | Ducklings | L |
| #117 Guess.RevealFloatStuds is read by nothing | luau-scripter | drop the row | Balance | L |
| #60 the stall card's time wraps | luau-scripter | the day-only fallback when TextFits is false | Stall | L |
| #61 the finale date clips | luau-scripter | FINALE_DATE_FORMAT "D MMM" | Season | L |
| #33 Pip's line clipped; the first Plant bubble has no key cap | luau-scripter | the key cap starts from UserInputService.KeyboardEnabled; the keeper's line anchored clear of the awning | ActionBubble, FairLife | L |
| #115 a blank bubble at the bottom-left | luau-scripter and ui-designer | name its owner in a play capture; an empty or off-screen ActionBubble hides | — | L |
| 232 #2 GuessOpen true in the pause | luau-scripter | section 4.3, GuessService | GuessService | L |
| 234 #4, #5, #6 | luau-scripter | as section 4.3 | FairCard, FairClient | L |
| 234b #7, #11, #12 | luau-scripter | as section 4.3 | Ducklings, FairCard, GuessStand | L |
| 229c #6 orphan attribute names | luau-scripter | drop GuessLbs, GuessTrueLbs, GuessBand | Content | L |
| #94 overlapping name tags | ui-designer | verify 4.1.3's H8 in a rendered frame, then mark FIXED | — | M |
| #87 the restock chip has no label | ui-designer | one word on the seed-sack chip | HudGui | L |
| #88 the evening chip | ui-designer and luau-scripter | a short reason line from the FairEvents row | HudGui, Hud | L |
| The phone sweep: #44, #48, #7 and #8 (plus WeighIn BANNER_FROM_X −0.5), #9, #10, #26, #62 | ui-designer (experience-designer) | the fixes as the buglist states them | — | L |
| 234 #3 Leave and the punch line never pop | ui-designer | a UIScale `PopScale` under GameGui.LeaveButton and Result.PunchLine | GameGui | L |

## 5. World

### 5.1 B04, the pull lanes (report 241's d5-25): Workspace.Map.Countryside.Near.PullLanes

| Name | Shape | Position | Notes |
|---|---|---|---|
| ChalkLines | union, inert (CanCollide, CanQuery and CanTouch false) | pivot (41, 0, −134) | `Lane1Start..Lane3Start` at (70, ground + 4, −126 / −134 / −142), each GameStart with GameId "pull", Lane k and a StartPrompt; `Lane1Exit..Lane3Exit` at (74, 1, laneZ); `GameCamera` at (40, 12, −112), looking −Z |
| Tractor1..3 | PedalTractor: Body (Trim merged) and Wheels | (62, 0, laneZ), turned 90° (nose −X); x 59.75..64.25 | collide |
| Sled1..3 | PullSled (the Sled part only; the client draws the pumpkins) | (67.5, 0, laneZ) | collide |
| DistanceBoards | chalk union, inert | pivot (36, 0, −121.5); x 15.75..57.75, z −146..−119 | 10 to 40 ft (the 0 line is at x 66) |
| FullPullBunting | Posts (Precise, collide) and Pennants | pivot (16, 0, −134); posts at z −121 and −147, 10 tall; cord y 9..9.5 | the 50-ft line |
| PullSign | Part 6 × 4 × 0.4, #f3e3c3 | (78.8, 2, −134), facing −X | GameSign, GameId "pull" |
| Routes.TractorRoute W01 / W02 | ATTPOS rows | (26, 0, −153) / (68, 0, −153) | the big tractor posed at W01 |
| Hub.Signpost.Board_Pull | unparked from Drop5Stage.New (Hub +1) | as A16 placed it | **new rows:** FrontGui and BackGui Enabled false; Picture = Items.Game_pull |

- **Parts:** Near +14, Hub +1.
- **Connection:** the North Walk's east end → PullTrack (stage A's Ground, 8 wide, 15 clear) → the 10-wide fence gap at x 68..78 → Lane2Start. 174 studs, about 10.9 s from the spawn.
- **The swept path, a new proof.** A moving copy's nose reaches x 9.75 at 50 ft, since 1 ft = 1 stud and 0 ft is the sled's front at x 66. Each lane's box, x 9..70, y 0..6, z laneZ ± 2.5, must be free of collidable or visible parts. The bunting's posts stand 3 studs outside it.
- **Character:** a chalked pulling ground with pedal tractors lined up.
- **Life:** ambient, the big tractor works the north headland; reactive, your sled crawls west in CartDust.

### 5.2 B07, Kite Hill's game (d5-25): Workspace.Map.Countryside.Middle.KiteHill

| Name | Shape | Position | Notes |
|---|---|---|---|
| KiteStand | union, Box, collides | (338, 24, 144) | `StartPromptAnchor` at (337, summit + 4, 146), GameStart "kite" with a StartPrompt; `FlyerSpot1..FlyerSpot6` at (338, 24.5, 156 / 160 / 164 / 168 / 172 / 176), facing +X; `GameCamera` at (326, 30, 166), looking (1, 0.3, 0) |
| KiteRack | union, Precise, collides | pivot (341.75, 24, 144); x 336..347.5 | the five looks as a picture; the corridor x 330..336 stays open |
| KiteSign | Part 6 × 4 × 0.4 | (272, 2, 141), facing −X, at the hill's foot | GameSign, GameId "kite" |

- **Parts:** Middle +3.
- **Connection:** the KiteTrack (236 studs, 8 wide) → the foot → three flights (x 276..292, 296..312 and 316..332; z 147..155; with landings) → the summit corridor → the stand. About 25.4 s from the spawn.

### 5.3 S3, the RideSpot (proposed piece B13)

- **The piece:** an Attachment `Countryside.Near.Animals.Tractor.Trailer.RideSpot` at the Trailer's centre + (0, 2.4, 0), tag RideSpot, with a `RidePrompt` (Style Custom, E, ButtonX, 12 studs, RequiresLineOfSight false, HoldDuration 0, Enabled false). 0 parts.
- **Why its own piece:** d5-23's RIDE_SPOT row moves into it, so B06's 21 seats are never re-applied.
- **The ride's view:** the lap runs W01 to W02 along z −153 (36 s out and back). The trailer passes 3.5 studs from the bunting's north post.

### 5.4 R, the gate rail (experience-designer, Map GUIs only; replay `ui/v2-d51-01-rail.luau` with apply and undo)

- **Where:** on `Workspace.Map.Patches.Patch1..Patch6.Gate.RibbonRail.RailBoard.{RailFront, RailBack}` (12 SurfaceGuis), identically on each.
- **Items:** the four slots (Ribbon, First, Second, Third) are re-laid in the left two-thirds, each about 0.17 wide with pictures 0.6 tall. A slot `Items.Keepsake` is reserved for build 2 (Visible false, no writer yet).
- **Pennants:** a new `Pennants` Frame (Visible false) in the right third holds `Pennant_guess, Pennant_ducks, Pennant_regatta, Pennant_pull, Pennant_kite`, in Content order. Each has `Flag` (the white Pennant portrait, ImageColor3 = its colorHex), `Star1..Star3` (Visible false) and `PopScale` (UIScale 1).
- **Parts:** 0.

### 5.5 Polish pieces

B09 (#86), B10 (#98), B11 (#111) and B12 (#85) are report 241's d5-26. B14 (#97) and B15 (#103) are proposed ids; the world-builder assigns the final ones.

### 5.6 The keepsake loop (S6)

A read-only proof by the world-builder:
- in all six patches, the four `Ducks.KeepsakeLoop` points, taken in `Gate.ArrivalPoint`'s frame, stand on the patch's floor (a ray within 0.5 stud of the ArrivalPoint's floor);
- each point is 1.5 studs or more from any collidable part, soil, fence or the gate's swing, and inside the patch, not on the walk;
- the proof sets the final offsets in Balance.

### 5.7 Tags

| Tag | Count | Change |
|---|---|---|
| GameStart | 6 | regatta 1, guess 1, pull 3, kite 1 |
| GameSign | 5 | + PullSign, KiteSign |
| RideSpot | 1 | S3 |
| DuckSpot, DuckHome, PropReaction, SitSpot | 16, 1, 5, 21 | unchanged |
| under ServerStorage | 0 | — |

### 5.8 Part budget

| Line | Before | 5.1 | Cap |
|---|---|---|---|
| Hub | 199 | 200 | 205 |
| Countryside.Near | 135 | 149 | 230 |
| Countryside.Middle | 45 | 48 | 70 |
| PlannerGuards | 2 | 2 (+ up to 4 if d5-76 needs them) | 6 |
| **Map** | **868** | **886** (at most 890) | **900** |
| Client-local | measured 112 | ≤ 290 (estimate ≤ 210: boats 24, pulls 18, kites 12, ducklings 30, keepsakes 6) | 290 |
| Per-frame movers | — | ≤ 86 | 86 |

- **B09-B15, the RideSpot and the rail:** 0 parts.
- **Reserve:** 14 on the Map line, 10 if all the guards are used.
- **Map plus client-local:** at most 1,180, under the 1,200 hard limit.

### 5.9 Proofs that re-run

1. d5-74 census: Map 886, and per folder as section 5.8.
2. d5-73 interaction points: GameStart 6, FlyerSpot 6, RideSpot 1, lane exits 9.
3. d5-75, reach and edge ("all").
4. **d5-76 in its final form** (decision 30 P6):
   - RoutesOk 19, crossings 0, squeezes 0, walk-through 0;
   - **KiteTopTested true** and **FramesClear 5**, now that the Pull and Kite subjects exist;
   - with #97, the beds counted.
5. d5-77, the track walk.
6. d5-71, the walkers' legs: the Hub's signpost gains Board_Pull.
7. The 0-crossing test (decision 4) on the new Show me routes to PullSign and KiteSign, from the green and every gate front.
8. The swept-path box (section 5.1) and the keepsake loop (section 5.6).
9. The weigh-in capture with a kite 100 studs over the summit (Test 4 g): the kite must read as backdrop.
10. Frames:
    - the pull camera: lane 1's tractor is not hidden; the "10" figure is not clipped (decision 25's open item);
    - the kite camera at 0, 200 and 500 ft;
    - #108's KiteSign.
11. Per-piece round trips: apply, undo, apply, EQUAL, for B04, B07 and B09-B15 at their install. The full d5-91 runs in W4 while the board says "Not yet".
12. Prompts: every new prompt is Enabled false in Edit.

## 6. UI for the experience-designer (build mode, all hidden; then the handoff)

### 6.1 Rules

- Scale sizing, targets of 44 px or more, text of 14 px or more at 844x390 and 667x375, CoreUISafeInsets.
- No TextBox, and nothing that looks like gambling: the dial is a tractor's rev gauge, not a reel or a slot.
- **Never change a shipped GUI's size or position;** the code applies 5.1's layouts at runtime (section 6.3).

### 6.2 GameGui (StarterGui.GameGui)

| Path | What | The code reads |
|---|---|---|
| `Panel.Pull` | the pull's layout subframe | attributes `PanelAnchor` (Vector2), `PanelPosition`, `PanelSize` (UDim2), `PanelAspect` (number), `PanelMinSize`, `PanelMaxSize` (Vector2), `ShowsHeader` (bool) |
| `Panel.Pull.Dial` | the rev gauge | attributes `GreenColor`, `RedColor`, `OffColor` (Color3); children `Arc` (ImageLabel); `Ticks.Tick01..Tick40` (40 ImageLabels laid around the arc from the left, needle 0, to the right, needle 1, each 0.025 of the travel); `Needle` (ImageLabel, AnchorPoint at the hub; the code sets Rotation −90 → +90); `Stall` (ImageLabel, the wheel-spin swirl) |
| `Panel.Pull.FeetLabel`, `Panel.Pull.PullLabel` | "38 ft"; "Pull 2 of 3 · 2 pumpkins" | Text |
| `Panel.Kite` | the kite's layout subframe | the same Panel* attributes |
| `Panel.Kite.HeightLabel`, `TimeLabel`, `GustCue` (+ `GustCue.Label`, `GustCue.PopScale`) | "312 ft", "0:31 left", "Gust coming!" | Text, Visible |
| `Slider` (top-level, Visible false) | right side, inset 40 px or more, 60 % of the height, clear of Leave and the HUD row | `Track` (Frame); `Band` (Frame: the code sets Position.Y.Scale and Size.Y.Scale); `Thumb` (GuiButton, 44 px or more: Position.Y.Scale = 1 − notch/20; `Thumb.PopScale`) |
| `BigButton` (as built) | the pull: Hold | Label words BigReady, PullGo and BigHold; Ring hidden for the pull; the whole button hidden for the kite |
| `LeaveButton.PopScale`, `Result.PunchLine.PopScale` | 234 #3 | UIScale |
| `Result` (as built) | MarkLabel MarkFeet; PlaceLabel hidden for the pull and the kite | — |

### 6.3 CardGui and the Ribbons compact card

- **Hole4:** add `Hole4` (Picture, Empty, PopScale; Visible false) under `CardGui.Panel.Holes`, `CardGui.Punch.Holes` and `SatchelGui.Satchel.Pages.RibbonsPage.FairCard.Holes`.
- **The two layouts:** give every `Hole1..Hole4` in those three frames the attributes `Size3`, `Position3`, `Size4` and `Position4` (UDim2). The 3s are today's values; the 4s fit four, about 0.23 wide. FairCard applies the pair for Card.Holes at init.
- **The tiles:** `CardGui.Panel.Games.Tile_pull` and `Tile_kite` (Visible false) are copies of Tile_guess: Picture, Tick, Featured (+ Label), NameLabel, StatusLabel, Pennants.P1..P3 tinted #d0453a and #6fb7e6, and ShowMe (+ Label).
- **The scroll:** re-measure the Games ScrollingFrame with five tiles after 238 #2's CanvasSize fix (#119). All five must be reachable by a sideways scroll, with every Show me whole, at both phone sizes.

### 6.4 The bubble (ActionGui.Bubble.Buttons; build these first)

- **`LookButton`:** an ImageButton with `Portrait` (ImageLabel), `Label` (needed by ActionBubble's `need`; small "Look" text), `KeyHint` "F" and `PopScale`. WIDTH 84; LayoutOrder after GameButton.
- **`CheerButton` (S4):** an ImageButton with `Glyph` (a drawn clap), `Label` "Cheer" and `KeyHint` "E". WIDTH the designer's (about 58).
- **`PropButton.Glyphs.Ride` (S3):** a drawn hay trailer.

### 6.5 Assets

- **`ReplicatedStorage.Assets.Ui`:** `SignGui_pull` and `SignGui_kite`. Each is a SurfaceGui (Front, 100 px a stud on the 6 × 4 board, Enabled false), a copy of SignGui_guess's layout: TitleLabel, Picture, ClearLabel, Marks.Mark1..3 + Star1..3, TodayLabel, Featured (+ Label).
- **`ReplicatedStorage.Assets.Games`:**
  - `PedalTractor`: Body and Wheels, with attachments `RiderSeat` at (0, 2.5, 1.0) facing −Z (190 #1) and `Hitch`;
  - `PullSled`: Sled, with attachments `Slot1..Slot3`;
  - `SledPumpkin`: Body and Ribs, UsePartColor, for PumpkinLook;
  - `Kite`: Sail (UsePartColor) and Frame, with attachment `Bridle` and a Beam template `Line`;
  - optionally `DucklingKeepsake` (one union).
- **`ReplicatedStorage.Assets.Fx`:** `GustStreaks` (at most 6 per second, emitters Enabled false) and `CheerPuff` (a burst of 12 or fewer).

### 6.6 Moments (motion tokens and sounds as shipped)

| Moment | What the player sees | Motion | Sound |
|---|---|---|---|
| Pedal held | the needle climbs; ticks green inside the band | the needle eases each frame | PedalCreak loop (3D) |
| In the red for 0.5 s | the swirl, the sled stops 1 s, the needle drops | a small sway, never a flash | WheelSpin |
| A full pull | the sled under the bunting | `pop` | Ribbon, little confetti |
| Gust coming | GustCue 2 s ahead, the sails speed up | `pop` | CountryGust |
| Riding the gust | the band rises; GustStreaks past your kite | — | KiteFlutter loop |
| Result | "312 ft" counts up; a pennant drops; the punch line | `count`, `settle`, `pop` | WeighTick, PennantFlap + PennantBell, PunchClack |
| The 4th hole | the punch card with four holes, then the glow and the prize | as Drop 5 | as Drop 5 |
| A cheer (S4) | a puff over the spectator | `pop` | soft Claps (3D) |
| The rail pop (S5) | your new pennant pops on your gate | `pop`, stars 0.12 s apart | PennantFlap, PennantBell |
| Keepsake (S6) | a calm notice, then a duckling waddling at your gate | `float` | DuckJoin |

### 6.7 Mobile checklist

- [ ] Every action has a touch path: Hold on the BigButton, the Slider Thumb, LookButton, CheerButton, Ride.
- [ ] Every target is 44 px or more at 844x390 and 667x375. The Slider sits away from the move zone and the screen edge, and the BigButton sits over the hidden jump button.
- [ ] The part budget is met (section 5.8).

## 7. Drills

Each drill runs in solo Studio play under DevPlayLock, sessions of 5 minutes or less, with Dev* attributes cleared in the next Edit call.

- **D20, the pull** (Memory mode; open). PASS when:
  - **.1** the paper `FairRules.pullStep` timeline equals the server: PullFt at each pull's end within 0.5 ft, and the tier and total feet equal;
  - **.2** a needle held at 0.37 counts green on the server (0.03 below the drawn 0.40), and one at 0.35 crawls;
  - **.3** a 3-s hold from 0 reaches 0.85 at about 2.55 s; 0.5 s later PullStallUntil = t + 1, the needle reads 0.50 and ft stops for 1 s;
  - **.4** full pulls with 1, 2 and 3 pumpkins give Pennant_pull 3 and +850 coins once, and a second round pays no pennant;
  - **.5** the mark is whole feet, 0-150; Best_pull keeps the higher; the PullSign reads "Today's best here: … · <n> ft";
  - **.6** a constant 200 ms delay and ±80 ms jitter change no tier;
  - **.7** a release sent 0.05 s after its press (inside the limiter's gap) is corrected by the repeat within 0.35 s;
  - **.8** `dev("Pull","Hold",2)` makes a start at Lane2's prompt take the nearest free lane; with all three held, canStart refuses "full";
  - **.9** Fair_Leave mid-pull frees the lane (Lane<k>UserId 0) and sends no row 34 and no punch;
  - **.10** after Done the rider stands within 3 studs of Lane<k>Exit.
- **D21, the kite.** PASS when:
  - **.1** the perfect script (each 0.1 s: the band centre's notch from `FairRules.windAt`), started at wind phases 0, 0.25, 0.5 and 0.75 of the period, ends within 4 ft and in the same tier, at about 535 ft;
  - **.2** the same script delayed 250 ms loses no tier;
  - **.3** looks: option 2 without a frosted Index cell is refused; seeded `"lumina:frosted"` > 0 is accepted with KiteLook 2; option 1 is always accepted; options 0 and 6 are refused;
  - **.4** the result comes at KiteStartsAt + 45 ± 0.1 s, in whole feet, with tiers at 100, 200, 300 and 400;
  - **.5** with six spots held (`dev`), the seventh is refused "full";
  - **.6** a leave frees the spot and sends no row 34;
  - **.7** on the client, GustCue shows 2 s before each gust, and the sails speed up while a kite flies.
- **D25b, 5.1 dark** (DevD51Dark on Balance, set in Edit; Fair.LiveEnabled stays true). PASS when, in both the Server and the Client VM:
  - `Content.FairGames[4].enabled` and `[5].enabled` are false, and FairCard.Holes is 3;
  - Fair_Start(4, 0) and Fair_Start(5, 1) leave FairRound "";
  - Fair_Cheer sends no row 38;
  - there is no Pull, Kite, Cheer, Ride or Pat offer; Tile_pull and Tile_kite are hidden; Hole4 is hidden and the holes keep their shipped Size and Position;
  - PullSign and KiteSign have no SignGui, and Board_Pull's faces are Enabled false;
  - the rail's Pennants frames are hidden;
  - a seeded fullDays-7 profile gets no keepsake;
  - a rushed stroke at a 0.64-s gap has quality 0.45;
  - the weigh-off with no entrant keeps the quiet reset (P1).

  Then clear the attribute.
- **D36, the release-day card** (DevDataMode "Store", DevStoreTag d36; two sessions across the switch). PASS when:
  - **.1** filled at 3 in a dark session and SaveNow, then rejoined open: CardHoles 3, CardPrizeDay today, CardPunched unchanged; the panel reads "Full!"; there is no FairCard chip goal and Hole4 is hidden;
  - **.2** a pull clear then makes CardHoles 4 with row 31 d = 0, no row 32, PunchKind "Punch", and coins and seeds unchanged (PeekStore);
  - **.3** at 2 of 3 dark, then open: 2 of 4; two clears make 4 and pay the prize exactly once; a further clear adds nothing;
  - **.4** open at 3 of 4, unpaid, then a dark session: the next result pays once, and the open session after that pays nothing.

  In every path the prize is paid exactly once, holes never fall, and no bit is lost.
- **D37, the cheer** (`dev("Race","Ghost")`). PASS when:
  - within 40 studs of PondCentre while Racing, row 38 reaches the client, a CheerPuff shows over the cheerer and FairCheer is logged;
  - a second cheer within 2 s, one beyond 40 studs, one while Gathering or Idle, one while in the race, and one while dark are all refused.
- **D38, the ride.** PASS when:
  - the Ride offer shows within 12 studs of the moving RideSpot;
  - the pin holds the full 36-s lap, then releases beside the trailer on the ground;
  - a jump releases at once, and a stopped tractor ends the ride;
  - no FireServer runs during the ride.
- **D39, the keepsake.** PASS when:
  - fullDays 6 plus all five home gives fullDays 7 and `keepsakes.fair_duckling` in the same update (PeekStore), with DuckKeepsake true and one notice;
  - a second homecoming changes nothing;
  - a seeded fullDays 8 with no keepsake is granted once at join;
  - the keepsake duckling waddles at the gate (the Ducklings hook rises by 1).
- **D40, the rail.** PASS when:
  - both faces of the owner's patch show each game's flag at its tier, with stars equal to the tier;
  - a new pennant pops only once the rail is in view;
  - a leave blanks the row, and the next owner's row shows theirs.
- **D41, the react hook.** PASS when:
  - Pat turns the cow toward the player within 60° and it nods;
  - Splash scatters the three pond ducks 3 studs over 0.6 s and regroups them over 3 s;
  - a scarecrow within 10 studs tips its hat at most once per 20 s;
  - there is no remote, and no "no row CountryMoo" warning.
- **Re-runs:**
  - D18 with Holes 4: the fourth hole pays once; the featured game punches 2; three games fill a featured day's card;
  - D19 with J and 238:
    - a Node model of 10,000 runs at 0.80 s ± 80 ms misses the top tier in 1 % of runs or fewer;
    - steady rushed rhythms at 0.45, 0.55, 0.65 and 0.69 s move at 1.28 studs/s or less;
    - R1 still reads 372 ds;
    - the result card holds until Done, Again or 10 s;
    - Again from lane 6 right at Idle is taken five times out of five (234b);
  - D24: the featured game with five enabled is the Regatta until 13 Nov, then the pull, the kite, the ducks and the guess; GuessOpen reads false in the finale pause;
  - D25, the closed fair (DevSimulateLive), unchanged;
  - D35 if P1 ships.

## 8. PLAY-TEST WALKTHROUGH

Goal: as a returning player on a 5.1-open server in the Regatta's featured week, pull a full load, fly a kite above 100 ft and win a regatta, so the day's four-hole Fair Card fills and pays its prize once.
Proof: `Players.<name>` attributes `CardHoles` expected `4` and `CardPrizeDay` expected `20764`, within 5 seconds of the regatta's result (both written by FairCardService). Backup: `Pennant_pull` ≥ 1, `Pennant_kite` ≥ 1, `Best_pull` ≥ 50, `Best_kite` ≥ 100, `Seeds_lumina` up by 3 (prize row 5). Read with `execute_luau`, `datamodel_type: "Server"`.

**Prep** (GM, Edit; all removed at clean-up):
- `DevSeasonClock` 1794052800 (Sat 7 Nov 2026 12:00 UTC: day 20764, the Regatta featured, prize row 5, no evening);
- Memory mode;
- `DevSeedJson` `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000},"index":{"lumina:frosted":100}}`;
- **no** DevD51Dark on Balance;
- the helpers installed; RenderStepped above 0 checked just before play.

**Controls:**
- E: the focused offer's StartPrompt. F: the LookButton.
- In-round transport: the Studio-only `Workspace.ClientFx.Games.FairTest` BindableEvent (`execute_luau`, Client): `Fire("start")`, `Fire("tap")`, `Fire("down")`, `Fire("up")`, `Fire("slider", n)`, `Fire("done")`, `Fire("leave")`. These call the same functions as the BigButton and the Slider. Report each use.
- Buttons by path:
  - `PlayerGui.ActionGui.Bubble.Buttons.GameButton` and `.LookButton`;
  - `PlayerGui.GameGui.Result.DoneButton` and `.AgainButton`, `PlayerGui.GameGui.LeaveButton`;
  - `PlayerGui.HudGui.GoalChip`;
  - `PlayerGui.CardGui.Panel.Games.Tile_pull.ShowMe` and `.Tile_kite.ShowMe`, `PlayerGui.CardGui.Panel.CloseButton`.
- `character_navigation` at speed 1.

**Hazards per zone** (dying is not expected anywhere):
- `Workspace.Map.GlasshouseGarden`: the Mill Pond's water; wading is harmless; walk on the dock.
- `Workspace.Map.Countryside.Near`: none.
- `Workspace.Map.Countryside.Middle`: the summit falls away past the flyer line, and a slip slides down the hill unharmed.
- Every other zone: none.

**Steps** (solo, PatchIndex 1):
1. **Start play.** Within 18 s, LoadingPhase reads "Done".
2. **The server state.** Within 10 s (Server):
   - ReplicatedStorage `FairFeatured` 3, `FairPrize` 5, `FairDay` 20764, `FairOpen` true;
   - `require(ReplicatedStorage.Shared.Config.Content).FairGames[4].enabled` and `[5].enabled` true, and `Balance.FairCard.Holes` 4;
   - `CardHoles` 0;
   - `Map.Countryside.Near.PullLanes.PullSign.SignGui` and `Map.Countryside.Middle.KiteHill.KiteSign.SignGui` Enabled true;
   - `Map.Hub.Signpost.Board_Pull.FrontGui` Enabled, with its WordLabel "Tractor Pull".
3. **The card.** Open it (GoalChip, or Satchel → Ribbons → Open card). Expect `CardGui.Panel.Holes.Hole4` visible, and `Tile_pull` and `Tile_kite` visible with "Today: a punch". Close it.
4. **To the pull.** Navigate to `Workspace.Map.Countryside.Near.PullLanes.PullSign`. Expect Bubble Mode "Game", GameId "pull", GameButton Label "Pull".
5. **Start the pull.** Press E (or click the GameButton). Within 2 s expect:
   - `FairRound` "pull", `PullLane` k > 0, `PullLanes.Lane<k>UserId` = the player's UserId;
   - GameGui RoundPhase "Countdown", then "Playing", and `GameGui.Panel.Pull` visible.
6. **Pull.** Transport: `Fire("down")`, wait 1.6 s; then repeat {`Fire("up")`, 0.3 s, `Fire("down")`, 0.4 s} until `PullLoad` turns 2; `Fire("up")`; do the same for pulls 2 and 3. Within 5 s of the third pull's end expect:
   - `GameGui.Result` visible, with MarkLabel "<n> ft";
   - `CardHoles` 1, `Pennant_pull` ≥ 1, `Best_pull` ≥ 50.
7. **Done.** Click `GameGui.Result.DoneButton`. Within 2 s expect `FairRound` "", CameraType Custom, and the root within 3 studs of `Lane<k>Exit`.
8. **To the kite.** Navigate to `Workspace.Map.Countryside.Middle.KiteHill.KiteSign`, then up the steps to `KiteStand.StartPromptAnchor`. Expect Mode "Kite" and GameId "kite", and LookButton Portrait Kite_plain. Click the LookButton once; expect Portrait Kite_frosted.
9. **Start the kite.** Press E. Expect `FairRound` "kite", `KiteSpot` > 0, `KiteLook` 2, `GameGui.Slider` visible, and RoundPhase "Countdown", then "Playing".
10. **Fly.** Transport, one Client loop for 50 s: every 0.1 s, `Fire("slider", math.round(FairRules.windAt(workspace:GetServerTimeNow()) * Kite.Notches))`, using windAt's first return, the band's centre. Within 5 s of `KiteStartsAt + 45` expect:
    - `GameGui.Result` with MarkLabel at least "100 ft";
    - `CardHoles` 2, `Pennant_kite` ≥ 1, `Best_kite` ≥ 100.
11. **Done.** Expect `FairRound` "".
12. **The regatta.** Navigate to `Workspace.Map.GlasshouseGarden.MillPond.RegattaSign`, press E, then transport `Fire("tap")` every 0.8 s until the result. Within 5 s expect:
    - **`CardHoles` 4 and `CardPrizeDay` 20764**, and `Seeds_lumina` up by 3;
    - `PlayerGui.CardGui.Punch` PunchKind "Full" during the full-card moment;
    - the result card staying until Done.

**Abort if:**
- `FairGames[4].enabled` is not true, or `FairOpen` is not true, within 20 s (DevD51Dark was left on);
- a GameSign is missing, or its Trail route returns NoPath;
- `FairRound` stays "" 3 s after E;
- a round ends with no row 34;
- `CardHoles` rises by more than one step allows;
- the camera stays Scriptable 5 s after Done;
- there is any error from Main, a Service, FairClient or a Client module.

**BLIND PLAY** (moved from Drop 5): 10 minutes or 30 rounds on the walkthrough's clock, real input, no transport. It passes on Drop 3's gates, plus one of these:
- the pull, the kite or the regatta started from the world, with its round ended by a result;
- or a duckling found.

Informational: whether it noticed the 4-hole card or the LookButton.

**Fresh eyes:** Drop 5's 10 frames plus:
- the pull mid-pull (the dial and the sled);
- a full pull under the bunting;
- the kite riding a gust (the Slider and the band);
- a "312 ft" result card;
- the full 4-hole card;
- a gate rail with pennants;
- the cheer puff;
- the trailer ride;
- the keepsake duckling.

Questions: "What is the Fair Card and how do you fill it?", "Is the dial readable on a phone?", "Does any game look like gambling or betting?", "Would an older teen or adult keep playing this, and why?" (decision 8).

**Playtester manifest deltas:**

| Test | Must now find |
|---|---|
| 1 | 71 scripts; 15 RemoteEvents (14 without S4); the section 6 paths; PullLanes, KiteStand, KiteRack, KiteSign; a 7-board Signpost; RideSpot (S3) |
| 2 | `--!strict`; byte-identical to 654c4ce except the modified list; PlayerSchema byte-identical; one ProcessReceipt; DROP51_ENABLED false until the last write; no pass or product read in the new modules |
| 3 | Fair_Cheer handled by RegattaService, with one literal site in Client.Regatta; one Fair_Input site carrying 3 kinds; Ui_Notify rows 1-38 |
| 4 | section 5.9 |
| 5 | section 6; 44 px and 14 px; no TextBox; nothing reads as gambling |
| 6 | the tags in section 5.7; the Pull and Kite blocks read; KiteLooks 5; FairInputs 3; Messages 38; Analytics.Custom 20; audio rows verified or absent |
| 7 | 3 pulls, 6 kites, a 6-boat race and 3 parades at once: server Heartbeat 20 ms or less, client-local 290 or less, movers 86 or less, emitters 60/s or less |
| 8 | clean boots open at week 3, across Fri 13 Nov 16:00 and inside the finale pause; and dark (D25b) |

## 9. Risks and WAITING ON AIDEN

### Risks

- **HIGH: the schedule versus "asap".**
  - Mitigation: the cut order, one-chunk reviewed installs, and new modules that stay inert until required.
- **HIGH: a mid-build publish.**
  - Mitigation: the one switch, plus install rules 1-6 (section 2.4), so whatever a publish catches is reviewed and dark.
- **MEDIUM: the switch could disagree between client and server.**
  - Mitigation: the attribute sits on the Balance module itself, and D25b checks both VMs.
- **MEDIUM: a pedal state lost to the rate limiter under jitter.**
  - Mitigation: a 0.1-s gap, a 0.25-s repeat and server idempotence (D20.7).
- **MEDIUM: the release-day card confuses a player.**
  - Mitigation: the full rule (D36). Asking Aiden to restart servers removes mixed builds.
- **MEDIUM: Content now requires Balance.**
  - Mitigation: every loader already waits for both, and Balance requires nothing. Test 8's boots prove it.
- **MEDIUM: the needle reads as Fisch's reel bar.**
  - Mitigation: a rev dial with ticks, not a bar; the reward is a sled crawling down a real lane. Fresh eyes asks.
- **MEDIUM: the kite camera at 500 ft.**
  - Mitigation: CameraLookShare, and frames checked at 0, 200 and 500 ft.
- **LOW: a release after Fri 13 Nov 16:00 UTC** flips that week's featured game from the ducks to the pull at the release.
  - Mitigation: release before then. It is config either way.
- **LOW: a moving copy clips past the chalk's end** (the nose at x 9.75).
  - Mitigation: the swept-path proof.
- **LOW: v796 servers pay a 3-of-4 card early, once.**
  - Mitigation: restart servers. It never pays twice.
- **LOW: the rail re-layout shows mid-build.**
  - Mitigation: none needed. It is harmless: the rosettes stay intact and the Pennants frame stays hidden.
- **LOW: dead code after the release** (the flat judge, Holes 3, the switch).
  - Mitigation: the cleanup rides with Drop 5.2's next touch of those modules.

### WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 5.1 (the Tractor Pull, Kite Hill's game, the four-hole Fair Card and the carried polish): once every gate passes and the ready message has come, review the board, press Alt+P, then use Restart servers for updates so no v796 server keeps the three-hole card, and say 'published'. A press before the Game Master's last write is harmless: the new lanes, kite stand and boards show with the games still off. In your playtest, listen for the three new sounds (pedal creak, wheel spin, kite flutter). Undo: a Version History restore of v796 (the same v4 saves).", "since": "2026-10-26" }

No pricing, spending, questionnaire, universe or new studio_ui gate is raised. The Regatta Event's studio_ui entry stays as recorded.

ARCHITECTURE COMPLETE
