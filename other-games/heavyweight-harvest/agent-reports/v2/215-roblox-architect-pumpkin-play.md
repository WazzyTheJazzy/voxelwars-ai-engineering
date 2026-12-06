# PUMPKIN PLAY — Architecture Document
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v686 = Drop 4.1.3; Drop 4.1.4 "Marmalade's rounds" in its last tests), "Drop 6, Pumpkin Play", step 2: the architecture (report 215) | Studio: not provided (no Studio call made) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/215-roblox-architect-pumpkin-play.md (no Write tool: the GM files this verbatim)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2.md, -drop3, -drop4, -drop4-1, -drop5 (GM decisions 1-65), rebase reports/v2/185, layout architecture-v2-layout.md; memo reports/v2/208; mirror src-mirror/ at 2748546 (55 scripts, schema v3 live; v4 drafts in drafts/d42) | Task: TYPE C feature blueprint for Pumpkin Play from memo 208 with Aiden's answers "A, A, A, A, A, OK" (2026-10-22)
Task type: C-HYBRID | Genre: a growing game at a country fair (grow the heaviest pumpkin and win the weigh-off), voxel art, 6-player servers, the Prize Pumpkin Season (opens Fri 23 Oct 16:00 UTC; Halloween week from Mon 26 Oct; the Pumpkin Regatta Fri 6-13 Nov; the Grand Weigh-Off Sat 28 Nov)
Feature: Pumpkin Play (Drop 6), with Drop 5.2 "the save update" (schema v5) shipped alone first
Kits: T-Interactive/kits/README.md | Content label target: Minimal
HOOK: Your giant needs you while it grows: pick its keeper on the vine, pour it just right, shoo the crows, and grow what the fair folk ask for.
ORIGINALITY CHECK: PASS
Originality source: carried from report 208 (online, Roblox omni-search API, 15 queries, 2026-10-22) plus 3 re-runs today ("grow giant pumpkin watering", "crop care errands", "pick one fruit per vine")
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 885 (hard limit 1200; actual before this cycle 844)

## How to read this document

- **It is a feature document on the running game.** It wins wherever it disagrees with memo 208. Anything not named here is unchanged. Nothing already built is re-specified.
- **Aiden's answers (2026-10-22, "A, A, A, A, A, OK"), applied everywhere:**
  1. One update, Alt+P target Fri 20 Nov (latest Tue 24 Nov). Schema v5 ships alone first as **Drop 5.2**, about Sat 7 Nov.
  2. The Prize Pumpkin is unchanged until the Grand Weigh-Off. Its pour (memo S1) is out of this drop.
  3. Errands give thank-yous that become the givers' keepsakes in your patch.
  4. Every number is memo 208's 4.3 default (Config).
  5. The names: care leaves; Heavy, Fine and Sheen; Garden, Worm and Prize compost; Pip for crops, Fern for care, Theo for keepers, Mabel for weight.
  6. The money OK: the Brass Watering Can doubles a pour's growth, not its care; coins (which Coins S/M/L sell for Robux) buy compost, a scarecrow and covers, which add care and so weight; the weekly race already counts passes and boosts; the Prize Pumpkin stays purchase-proof.
- **What lands first.** Drop 4.2 (v4, ~Sat 24 Oct), Drop 5 (Thu 5 Nov), Drop 5.2 (v5, ~Sat 7 Nov) and Drop 4 build 2 (Hall of Fame and ceremony, target Fri 13 Nov) all land before Drop 6's Studio work. Every CURRENTLY below is today's mirror (2748546). luau-scripter re-anchors each hunk on build 2's mirror when the Studio window opens, as rebase 185 did, and reports any hunk that no longer applies.
- **Changes to the memo, with reasons:** Shop_BuyTool lives in PatchCare (ShopService stays byte-identical); the pour is two remotes (Garden_PourStart, Garden_PourEnd), not one with a phase; a small server module PatchPlay holds the live switch (it breaks a require cycle); babies are 1 union each (client-local 62, not 65); the world-hold pour path is dropped (button, R and ButtonX only); keepsake tier 1 moves to MUST (Aiden's pick 3), so S6 is now only the second tier.

## Overview

Pumpkin Play gives a growing pumpkin things to do. Memo 208 found that a water is worth only 1/(2T) of a pumpkin at T growth-minutes, so after about 20 minutes nothing the player does changes a pumpkin.

**One new rule ties four picked ideas together: care.**
- Care is a saved number per planting, 0 to 500 per mille (0-50%), drawn as five **care leaves** on the weight tag.
- It multiplies the weight: W = floor(K x sqrt(growth minutes) x (1 + care/1000) x keeper weight). A share of the weight does not fade on a square-root curve, so care matters as much on an overnight giant as on a sprout.
- Care only rises, never on the Prize Pumpkin, and a harvest starts the next planting at 0.

**The four ideas:**
1. **The perfect pour.** Hold Water and let go in the gold band: Perfect +240 s and +1% care, Good +180 s and +0.4%, a tap or an overflow is a Splash (+120 s). Compost (bought with coins, per planting) multiplies a pour's care by 1.5, 2 or 3.
2. **Patch trouble.** While you are in your patch, a crow, beetles, weeds or a runner turn up every 45-90 s. A fix is +120 s and +2% care. Ignored, they leave after 75 s and take nothing. A scarecrow and covers (coins) add +2% care each overnight.
3. **Pick your keeper.** 8 s after planting the vine sets three babies: Heavy (+15% weight), Fine (+30% sale), Sheen (three times one look's share). No pick is Steady, as today.
4. **Errands from the fair folk.** Pip (crops), Fern (care), Theo (keepers) and Mabel (weight) each keep one errand with a printed coin reward and no deadline. Each thank-you counts toward their keepsake in your patch (5 and 20 thank-yous).

**Retention, as mechanics:**
- **First 60 s:** unchanged (Drop 3). Nothing new appears before TutorialStep 6.
- **Visible progress about every 25 s** once the errands open: a pour per plot every 2 min (one every 25-30 s across 4-5 plots), a trouble every 45-90 s, leaves filling, an errand bar.
- **D1 return:** a fresh errand per giver at 00:00 UTC, the helpers' overnight care, the leaves on giants kept overnight, thank-yous toward keepsakes.
- **Weekly:** Pip asks for the week's race variety (Fridays 16:00 UTC).

**A 12-minute evening visit** (memo 2.2, condensed):

| Time | What happens |
|---|---|
| 0:00 | Welcome back; the scarecrow kept watch (+2% care on every kept pumpkin) |
| 0:15 | The chip: "Mabel: a 1,040-lb pumpkin" |
| 0:30 | Weigh a Heavy Jarrahdale at 1,550 lbs: Mabel's errand done, +4,160 coins |
| 0:50 | Replant; 8 s later three babies; pick Fine for Theo's errand |
| 1:10-3:10 | Pour round (Perfect, +50 lbs on a sprout); a crow: Shoo (+2%); dig Worm compost into a keeper; pull weeds (Fern 1 of 3) |
| 3:00 | The cart: buy a Kabocha seed for Pip |
| 5:00-8:00 | Beetles, a runner, more pour rounds; the weigh-off bell |
| 10:30-11:00 | Fern's errand done (+240); the Kabocha weighed for Pip (+2,400) |

## Originality Check

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| [🎃] Grow a Garden (20,873 online today, 9.44M upvotes) | Plant, wait, harvest, sell; a gear shop of timed sprinklers and limited-use cans; daily gear quests paying seed packs | Every water is a server-judged 1.3-s hold; care multiplies weight per planting; a keeper pick per vine; errands from four named people pay printed coins, never packs | Title, icon and description unchanged ("Heavyweight Harvest"); no "gear", "quest" or "sprinkler" words | One fenced patch per player at a fair with a stage weigh-off; no shop of gears |
| Grow a Garden 2 (2,018 online) | The same as above | As above | As above | As above |
| [🌱] Grow a Plant (8,673 online) | Grow one plant bigger by clicks and upgrades | No click-to-grow; one hold per 2 minutes per plot; troubles to react to; nothing bought speeds the pour | — | — |
| [🎃] Grow a Giant Pumpkin (8 online) | Grow one pumpkin bigger | Keepers, care and errands; five plots; weighed at a fair | Different title; ours exists since 10 Oct | A fair with patches, a stage, a field and games |
| 🌾 Farmer vs Crows (3 online, 348 upvotes) | Defend crops from crows | Troubles are reward-only: nothing is lost, ignoring costs nothing, no combat, cheerful animals | "Shoo", never "defend" or "vs" | Troubles only on your own patch |

Verdict: PASS. No found game combines a server-judged pour, care leaves, a keeper pick and people's errands. The keeper pick turned up in no search (18 queries in all). The loop stays "one giant per plot, weighed at the fair", and the metadata and place are unchanged.

## Content Label

Minimal, unchanged. What we will not put in (questionnaire-tied):
- **Gambling look:** no spinner, reel, swinging needle, odds or near-miss words ("so close"); the gold band is fixed and the level rises steadily; a miss still waters; keepers are the same three every time; errands pay printed coins.
- **Fear:** a round cartoon crow with bright eyes (no dark sockets, no flocks, no night), ladybird beetles, a cute snail, a friendly scarecrow (memo 208: these words lean horror in Roblox search, so the art must not).
- **Violence:** nothing eats, wilts, shrinks or is hit; a crow is shooed and flies off.
- **Loss or time pressure:** no streaks; troubles leave without taking anything; errands have no deadline ("New errand tomorrow", never a countdown); care never drops.
- **Romance, crude humour:** none.
- **Free-form text:** no TextBox; every line is a Content row with only {crop}, {lbs}, {n}, {keeper} and {look} placeholders; no player names in any line.
- **Rewarded media feed:** none.

PolicyService descriptors Aiden declares: **none** (unchanged). Nothing paid or random is sold. A Sheen shifts a look's share exactly as a fair evening does, on a free harvest roll, so the standing questionnaire answer (looks rolled free on coin-bought seeds) is not widened. Troubles are free and reward-only.

## Kit Composition

Base: none. The petsim kit is the only kit in kits/README.md (its hardened tree is unbuilt) and this live game is kitless. Hazards still honoured: one ProcessReceipt, untouched; no custom chat; audio only from verified licensed takes in content/assets.json; the store `GiantPumpkinPlayer_v1` is never renamed; clients only prompt purchases; no new purchase path.

## Feature Scope

- **Flavour:** C-HYBRID. World changes yes: 30 Attachments in the patches (0 parts), a server template, two client asset folders and Runtime scarecrows.
- **Agents:**
  - luau-scripter: Drop 5.2; the server and client code.
  - luau-reviewer: paper reviews, then the code.
  - world-builder: the marks, the scarecrow template, the asset folders and the install.
  - experience-designer: the picture board and its handoff, the offline models and the GUIs in build mode.
  - ui-designer: the finisher pass.
  - roblox-playtester, computer-player.
  - The GM: portraits, Meshy (crow, snail), audio picks, mirror, gates, drills, board.
- **Current actuals (2748546 / 209b):** 55 scripts; 10 RemoteEvents; Map 844 BaseParts (Patches 273 of 274, Hub 197 of 205); Ui_Notify rows 30; schema v3 live (v4 drafted).
- **Expected at Drop 6's start:** about 71 scripts (67 with Drop 5's S1/S2 cut) plus build 2's; 15 RemoteEvents; Map about 885 of 900; Ui_Notify rows 38; schema v5.
- **Drop 6 adds:** 9 scripts (2 shared, 3 server, 4 client); 6 RemoteEvents (+1 with S5); Ui_Notify rows 39-46; 0 Map parts.

## Feature Design

### A1. Care

| Rule | Value (Balance.PatchPlay) |
|---|---|
| Unit | per mille, whole, 0..CareCap (500); a leaf is LeafPerMille (100) |
| Weight | W = floor(K x sqrt(growthSec/60) x (1000 + care)/1000 x keeperWeight). With care 0 and no Heavy keeper, CareRules returns today's exact expression `floor(K * sqrt(max(0, g)/60))`, so a closed or untouched save weighs bit for bit as v686 (drill D29) |
| Sale | coins = floor(W x valuePerLb x keeperValue x lookMultiplier) |
| Ripe | age ≥ 30 s and W x valuePerLb x keeperValue ≥ seedPrice |
| Earned while there | Perfect pour +10, Good +4 (x compost multiplier, rounded half up); a fixed trouble +20 |
| Earned while away | scarecrow +20 and covers +20 per kept pumpkin, once per UTC day (A3) |
| Reset | planting and harvest set keeper, care and compost to 0 inside GardenService's existing update |
| Never | on the Prize Pumpkin; downward |

What it feels like: a 10-minute visit gives each kept pumpkin about one leaf; a giant kept 3-4 days with one visit a day fills all five.

### A2. The perfect pour, with compost

- **Who can pour:** from TutorialStep 6 (Balance.Tutorial.DoneStep), on an open server. Before that, and on a closed server, Water is today's: +60 s (Brass Can +120 s), cooldown 60 s, a tap.
- **The gesture.** Press and hold the WaterButton (touch or mouse), R (the slot's WaterPrompt) or ButtonX. The can tips and the level rises linearly over Pour.FullSeconds (1.6 s). Let go.

| Release after | Drawn band | Server band (± GraceSeconds 0.064) | Tier | Growth | Care |
|---|---|---|---|---|---|
| under 0.72 s | — | under 0.656 | Splash | +120 s | 0 |
| 0.72-1.52 s | green (Good) | 0.656-1.584 | Good | +180 s | +4 |
| 1.04-1.30 s | gold (Perfect) | 0.976-1.364 | Perfect | +240 s | +10 |
| past full | the level overflows; the client releases at full + 0.2 s | over 1.584 | Splash | +120 s | 0 |

- **Cooldown** is Pour.CooldownSeconds (120) for every tier. A tap every 2 minutes grows exactly as fast as today's tap every minute, so a player who never learns the pour loses nothing.
- **The Brass Can pass** multiplies the seconds by Pour.BrassSecondsMultiplier (2) and never the care. That is Aiden's OK: Splash 240, Good 360, Perfect 480.
- **The server judges.** Garden_PourStart and Garden_PourEnd are stamped with os.clock() on arrival, so a constant delay cancels. The hold start lives only in server memory. A stale start (over MaxHoldSeconds 3) or an end with no start does nothing.
- **Compost** (per planting, once, coins, at the plot):

| Grade (Content.Composts) | Care multiplier | Price | Unlocks |
|---|---|---|---|
| Garden | x1.5 | max(50, floor(0.10 x seedPrice)) | from the errands' intro |
| Worm (S2) | x2 | max(100, floor(0.20 x seedPrice)) | Red ribbon (250 lbs best) |
| Prize (S2) | x3 | max(200, floor(0.40 x seedPrice)) | Purple ribbon (1,000 lbs best) |

  Care per pour with compost: Good 6 / 8 / 12, Perfect 15 / 20 / 30.
- **Feel:** a gold flash and PourPerfect on Perfect (only you see the gauge), the pumpkin's swell, a leaf growing on the tag (LeafPop), "+N lbs" on the gauge.
- **Reduced motion** drops the can's tilt.

### A3. Patch trouble, with the scarecrow and covers

**The spawner** (PatchCare's 1-s pass, server):
- Per player: only at PlayStage 3 (from the first thank-you).
- Only while the character's HumanoidRootPart is inside the own patch Model's bounding box in x and z.
- Not idle: the root moved IdleMoveStuds (2), or a PatchCare remote arrived, within IdleStopSeconds (180).
- No scale show for this player (`Workspace.Runtime.ScaleShow.Show_<UserId>` absent), and AfterWeighSeconds (8) since the last harvest.
- Timing: the first one comes FirstDelaySeconds (90) after the player becomes eligible this session, then every 45-90 s. At most 2 at once.
- Each lasts LifeSeconds (75), then leaves by itself. Nothing is saved.

| # | Trouble (Content.Troubles) | Fix (button word) | Taps / hold | When | Weight |
|---|---|---|---|---|---|
| 1 | crow | Shoo | 1 tap | always | 3 |
| 2 | beetles | Pick | 3 taps (one beetle each) | always | 2 |
| 3 | weeds | Pull | hold 0.5 s (client UX; the server takes one Garden_Fix) | always | 3 |
| 4 | runner | Snip | 1 tap | always | 2 |
| 5 | snail (S4) | Lift | 1 tap | Harvest Moon evenings only | 3 |
| 6 | chill (S3) | Cover | 1 tap | First Frost evenings, covers owned | 3 |

- **A fix** is +120 s and +20 per mille on that pumpkin, in one update on the last tap.
- **Ignoring** costs nothing.
- **Others** see your troubles (slot attributes), but only you can fix them.

**The helpers** (Content.Tools, bought once in the stall):

| Tool | Price (coins) | Away effect | In the world |
|---|---|---|---|
| Scarecrow | 6,000 | +20 per mille on each kept pumpkin at the first join of a UTC day | a 3-union Runtime scarecrow at your patch's ScarecrowMark while you are in the server, seen by everyone |
| Covers (S3) | 4,000 | +20 per mille, the same rule; brings the chill trouble on First Frost evenings | client-local covers on your credited pumpkins at join; tap to lift (or auto-lift after 30 s); the welcome-back float plays at the lift |

- **The join credit** (PatchCare.onJoin, after GardenService.onJoin) runs once per UTC day of the season clock, when `careNightDay` < today.
- It credits each planted, unlocked slot with plantedAt < today's 00:00 UTC (it was there overnight), capped at 500. One update sets careNightDay = today.
- The day after three days away is one credit, like the 8-h growth cap.

### A4. Pick your keeper

- **When.** From PlayStage 2, on any planted slot whose keeper is 0, once os.time() ≥ plantedAt + Keepers.SetSeconds (8). That includes plantings from before Drop 6, so a returning player finds babies on every pumpkin at release.

| # | Keeper (Content.Keepers) | Baby look | Effect |
|---|---|---|---|
| 1 | Heavy | deep green, squat | weight x1.15 (so its sale too) |
| 2 | Fine | smooth pale cream, shiny | sale x1.30 per lb |
| 3 | Sheen | tinted by its look | that look's share x3 in the weigh-in's look pick; the chance of any look is unchanged |

- **Sheen's look rule (published, derived, no field):** `Content.SheenLooks[((dayOf(plantedAt) + slotIndex) % 3) + 1]` over { frosted, golden, moonlit }. The card says "More likely Frosted", never a number. A frosty Sheen weighed in a First Frost comes up Frosted about 9 times in 10 when it takes a look (50 x 9 against 30 + 20).
- **No pick, no loss.** Steady weighs as today; every keeper is a bonus, so the choice is "which", never "whether".
- **The pick.** The KeeperButton opens the Picker (three cards). A tap on a baby in the world opens it with that card lit, and a card tap commits. The other two babies are pruned (a leaf puff); the chosen one hops into the pumpkin; the tag shows the keeper icon.

### A5. Errands from the fair folk

| Giver (Content.Givers) | Theme | Asks (Content.ErrandKinds) | Reward (printed at open) |
|---|---|---|---|
| 1 Pip (the keeper at the stall) | crops | "Could you grow me a {crop}?": weigh that crop | max(100, floor(0.6 x seedPrice)) |
| 2 Fern | care | intro: 1 perfect pour; then by day: 3 perfect pours / shoo 2 crows / pull 3 weeds / fix 4 troubles | max(200, 80 x count) |
| 3 Theo | keepers | intro: pick a keeper (100); then "Grow a {keeper} {crop}, please!": weigh that crop with that keeper | max(100, floor(0.5 x seedPrice)) |
| 4 Mabel | weight | "Grow a {lbs}-lb pumpkin, dear!": weigh one at or over the target | 4 x target lbs; target = max(60, floor(0.9 x best / 10) x 10) |

**Rules:**
- **The intro** opens all four seats with their intro rows (fern_perfect1, theo_pick, mabel_lbs, pip_crop). The server does it when:
  - the server is open and TutorialStep ≥ 6;
  - and one of: (season Open and season.tendDays ≥ 1); (season not Open and harvests ≥ IntroMinHarvests 3); or harvests ≥ IntroFallbackHarvests 6 in any case, so a player who skips the Prize Pumpkin still gets errands.
  - It is checked at join, after each harvest and in the 1-s pass.
- **One open errand per giver.** No deadline.
- **Completion** comes only from committed server events: a harvest (Pip, Theo, Mabel), a pour (Fern), a fix (Fern), a pick (Theo's intro). It is one PlayerData.update guarded by the seat's state, so a repeated event pays nothing.
- **Refill.** A finished seat refills at once while that giver's thank-yous ≤ QuickRefills (1), so the intro gives two errands per giver. After that it refills at the next 00:00 UTC (season clock).
- **Crop choice** (Pip, Theo) uses Content.ErrandCropTiers by records.heaviestLbs. A crop qualifies when released and on sale now.
  - Pip asks for the week's race crop when it qualifies and its seed price ≤ the tier's maxSeedPrice. In the encore week ("*fall") he asks for any fall variety under the cap. Otherwise he picks a random qualifying tier crop.
  - Theo picks another tier crop when he can. His keeper is (day % 3) + 1.
- **Thank-yous:** `favours[giver]` + 1 per errand. At 5 and 20 (KeepsakeAt), the giver's keepsake (`keepsakes["folk_<giver>_<tier>"]`) is granted in the same update.
- **The swap (S5):** Errand_Swap once per giver per UTC day re-picks an open seat (Pip, Theo, Fern; Mabel's target cannot change).
- **Words:**
  - Say hello to Fern, Theo or Mabel with an open errand: their ask replaces the next pool line (at most every AskRepeatSeconds, 90).
  - Pip says his ask through the keeper's bubble when you open the stall (once per errand per session).
  - At completion, a giver within ThanksSayStuds (60) says a fixed thanks line. The chip shows the done line "{giver}: thank you! +{coins}".

**Coins per day (estimates, memo 4.4):**

| Stage | Errand coins a day |
|---|---|
| New player, first hour | about 1,000-1,700 (memo 900; QuickRefills 1 lets each giver give two on day 1) |
| Day 3 | about 6,500 |
| Day 10 | about 29,000 |

Every number is a Balance row.

### A6. The bubble: at most three buttons

Pumpkin mode picks the **first three applicable** in `Balance.Bubble.PumpkinButtonOrder`. Every other mode is unchanged.

| Priority | Button | Applies when | Keys |
|---|---|---|---|
| 1 | KeeperButton (three babies' strip, "Keeper") | PlayStage ≥ 2, keeper 0, BabiesAt ≤ now | click or tap; 1/2/3 in the Picker |
| 2 | FixButton (the trouble's word; HoldRing for weeds; TapsLabel for beetles) | a live trouble on this slot | Q / ButtonY (ContextActionService while shown) |
| 3 | WeighButton | ripe (today's rule) | E (ActionPrompt, unchanged) |
| 4 | WaterButton (the pour; ring counts 120 s; GainLabel shows PerfectGainLbs in gold once pouring is on) | always in Pumpkin mode (today's rule) | hold; R / ButtonX (WaterPrompt) |
| 5 | BoostButton | today's canBoost | F (BoostPrompt, unchanged) |
| 6 | CompostButton ("Compost · {price}" for Garden) | PlayStage ≥ 2, compost 0, not ripe, a grade unlocked | click or tap |

- **Visual order** (LayoutOrder, left to right): Keeper, Fix, Compost, Water, Boost, Weigh. Today's Water, Boost, Weigh row keeps its order.
- **The trade-off.** Boost waits behind Keeper and Fix only while a pick and a trouble are both pending on that pumpkin, or a pick and a ripe weigh. F still works on a keyboard. This is recorded in Risk Areas.
- **The focus** stays on the held slot while a pour is held.

### A7. Onboarding order (one intro at a time)

| Order | When | What shows | Server stage |
|---|---|---|---|
| 0 | TutorialStep 0-5 | Drop 3's onboarding exactly; today's water; nothing new on screen, in the bubble or on the chip | 0 |
| 1 | TutorialStep 6 (4 s after the replant) | The WaterButton pours when held; a tap still waters (Splash). The gauge shows itself on the first hold with PourHint "Hold, then let go in the gold" for the first 3 holds of the session (until a Perfect) | 1 |
| 2 | Drop 4's season intro (unchanged) | Plant the Prize Pumpkin | 1 |
| 3 | The errands' intro (server opens the seats; the client presents when idle 3 s, no moment, no panel, not greeting, outside the line gap, within 40 studs of the own ArrivalPoint) | The host at the gate's HostMark: HostErrands "The fair folk could use a hand!"; the chip spotlights the best errand for 60 s (standing 1.0), usually "Fern: try a perfect pour"; babies on unpicked plantings; the KeeperButton; Garden compost; the stall's tool cards | 2 |
| 4 | The first thank-you | Troubles start after FirstDelaySeconds (90); the first trouble's FixButton glows once | 3 |
| 5 | Drop 5's Fair Card intro | waits until the first thank-you (Thanks total ≥ 1), or runs as Drop 5 wrote it while PlayStage is 0 | 3 |

Fresh eyes judges the spacing.

### A8. The season ties

- **Snails** come under the Harvest Moon and **chill** in First Frost (with covers). The evenings run to Mon 30 Nov. Winter rows come in December as config.
- **Pip** follows the week's race variety. In the encore week (Fri 20 Nov 16:00 to Sat 28 Nov 18:00) he asks for any fall variety.
- **Care counts** in the weekly race and the weigh-off, as passes and boosts already do. The Prize race is untouched.
- **No pause** at the Grand Weigh-Off: troubles need you in your own patch, and the ceremony is at the stage.

### A9. The feedback kit

| Kind | New keys | Notes |
|---|---|---|
| Sound (Balance.Audio, licensed takes, GM picks by description; no take means silent, never id 0) | PourFill (quiet loop while held), PourPerfect (a bright chime, 0.4 s), TroubleShoo (a soft flutter), TroubleFix (a leaf pop), KeeperPick (a soft snip), CompostDig (a soft scoop) | Reused: Water, UiTap, UiOpen, UiClose, GoalDone, Coins, Claim, Buy, Ribbon, Sparkle. Nobody on the team can hear takes (decision 55); Aiden listens in his playtest, and a take he dislikes goes to volume 0 |
| VFX (Assets.Fx, pooled, :Emit) | LeafPop (≤ 8, care gain at the tag), FeatherPuff (≤ 8, cream, a shoo) | Reused: WaterSplash (Drop 5), Sparkle, CartDust (compost dig). Continuous rates stay in the 60/s budget |
| Motion | shipped tokens only (pop, settle, leave, count, float) | Nothing flashes faster than 3 Hz; reduced motion drops the can's tilt and the babies' hop |

### A10. Signature Moments

1. **The first Perfect pour.**
   - Trigger: a release in the gold.
   - What happens: the gold band flashes, PourPerfect, the pumpkin swells, "+50 lbs", a leaf fills on the tag (LeafPop), and Fern's errand ticks.
   - About 1.5 s.
   - Builders: experience-designer (PourGauge GUI, LeafPop); luau-scripter (PatchCare, PourGauge).
2. **The keeper pick.**
   - Trigger: a card tap.
   - What happens: two babies puff away in leaves, the keeper hops into the pumpkin (0.35 s settle), the tag's keeper icon pops, Theo's thanks if near.
   - About 1.2 s.
   - Builders: experience-designer (babies, Picker); world-builder (asset folder); luau-scripter (Keepers, PatchCare).
3. **A keepsake arrives.**
   - Trigger: the 5th or 20th thank-you.
   - What happens: the chip's done line, then a notice card "{giver} gave you {keepsake}!", and the keepsake pops onto its mark in your patch (Ribbon). Every player passing sees it.
   - About 3 s.
   - Builders: experience-designer (8 models, notice); world-builder (marks); luau-scripter (ErrandService, Errands).

## Service Architecture

```
ServerScriptService
  Main (Script)                       MODIFIED  remotes +6 (+1 S5), Runtime "Helpers", init/join/leave order, DevHooks Play and Errands
  Services
    PlayerSchema                      MODIFIED in Drop 5.2 only (v5, MIGRATIONS[4]); frozen afterwards
    PlayerData                        MODIFIED in Drop 5.2 (field lists, devSession); Drop 6: header Writers line only
    GardenService                     MODIFIED  CareRules weight/sale/ripe, Sheen in the look pick, the tap rule, slot resets,
                                                slot attributes, tag leaves/icons, harvest listeners, ownsPass
    Analytics                         MODIFIED  13 custom names (30 of 100)
    PatchPlay                         NEW  the live switch and PlayStage (no service required)
    PatchCare                         NEW  pour judge, keepers, compost, troubles, helpers, tools (Shop_BuyTool), scarecrows
    ErrandService                     NEW  seats, intro, completion, refill, thank-yous, folk keepsakes, Errand_Swap (S5)
    ShopService, MonetizationService, ContestService, StageService, SeasonService, StandingsService,
    RateLimiter, ShopSecrets, and Drop 5's services                                   UNCHANGED
ReplicatedStorage
  Shared: CareRules NEW (pure), ErrandRules NEW (pure);
          Config.Balance MODIFIED, Config.Content MODIFIED, Config.Portraits MODIFIED (GM), Config.Products UNCHANGED
  Remotes: Drop 5's 15 + Garden_PourStart, Garden_PourEnd, Garden_Keep, Garden_Fix, Garden_Compost, Shop_BuyTool
           (+ Errand_Swap with S5) = 21 (22)
  Assets: PatchPlay NEW (Baby_heavy, Baby_fine, Baby_sheen_frosted, Baby_sheen_golden, Baby_sheen_moonlit, Crow,
          Beetle, Weeds, Runner, Snail (S4), FrostCap (S3), Cover (S3)); Keepsakes NEW (Fern_1, Fern_2, Theo_1, Theo_2,
          Mabel_1, Mabel_2, Pip_1, Pip_2); Fx (+LeafPop, FeatherPuff)
ServerStorage: Templates.Scarecrow NEW (3 unions); Templates.Pumpkin.Body.WeightTag (+Care, KeeperIcon, CompostIcon);
               Drop6Stage (build only)
StarterGui: ActionGui (+KeeperButton, FixButton, CompostButton, PourGauge, Picker); CardGui.Panel (+Errands, CardHeader; Drop 5's);
            StallGui.Stall.Cards (+ToolTemplate); SatchelGui ... RibbonsPage.FairCard (+ErrandsLabel)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)            MODIFIED
  Client: PourGauge, Troubles, Keepers, Errands                        NEW
          ActionBubble, ClientState, GoalPicker, Hud, FolkTalk, PatchView, Stall, Satchel, Notify, Sfx,
          RibbonsPage, FairCard (Drop 5's)                             MODIFIED
          everything else                                              UNCHANGED
Workspace: Map.Patches.Patch<k>.Gate.ArrivalPoint (+5 Attachments each); Runtime.Helpers (scarecrows);
           ClientFx.PatchPlay (Babies, Troubles, Covers, Keepsakes; Studio-only PourTest)
```

**Require graph (no cycle):**
- CareRules → Balance, Content, DayMath, PumpkinLook.
- ErrandRules → Balance, Content, CareRules, SeasonCalendar, DayMath.
- PatchPlay → Balance, CareRules (and RunService, ServerStorage).
- GardenService → + CareRules, PatchPlay (it requires no Drop 6 service).
- ErrandService → PlayerData, Analytics, GardenService, SeasonService, PatchPlay, ErrandRules, CareRules.
- PatchCare → PlayerData, RateLimiter, Analytics, GardenService, SeasonService, PatchPlay, ErrandService, CareRules.
- No module requires PatchCare; ErrandService never requires PatchCare.
- Client: ActionBubble requires PourGauge, Troubles and Keepers (none of them requires ActionBubble, PatchView or GoalPicker).
- Errands requires GoalPicker and FolkTalk only to register sources (`setErrandSource`, `setAskSource`); neither requires Errands.

**Init (Main), after Drop 5's services:** ErrandService.init → PatchCare.init (it calls `GardenService.setCareRules` and `GardenService.addHarvestListener`).

**Join** (joinData, after SeasonService.onJoin and Drop 5's joins): ErrandService.onJoin → PatchCare.onJoin.

**Leave:** RateLimiter → Drop 5's clears → PatchCare.clear → ErrandService.clear → ContestService → SeasonService → ShopService → GardenService → MonetizationService → PlayerData.release.

### Scripts Detail

**CareRules (ModuleScript, pure) — ReplicatedStorage.Shared.CareRules**
- **Purpose:** every care, pour, keeper, compost and stage rule as pure functions, shared by server and client. It reads no clock and touches no Instance.
- **Key functions:**
  - `weightOf(slot, crop)`; `saleCoins(lbs, crop, keeper, multiplier)`; `ripeValue(lbs, crop, keeper)`;
  - `pourTier(heldSeconds) -> 1|2|3`; `pourSeconds(tier, brass)`; `pourCare(tier, compost)`;
  - `compostPrice(grade, crop)`; `compostUnlocked(grade, heaviestLbs)`;
  - `keeperWeight(keeper)`, `keeperValue(keeper)`; `sheenLook(plantedAt, slotIndex)`;
  - `playStage(profile, open) -> 0..3`; `introduced(profile)`; `thanksTotal(profile)`;
  - `troubleCandidates(eventId, tools)`; `babyRing(D)`; `spotOffset(spot, D, k)`.
- **Depends on:** Balance, Content, DayMath, PumpkinLook. About 250 lines.

**ErrandRules (ModuleScript, pure) — ReplicatedStorage.Shared.ErrandRules**
- **Purpose:** seats as data.
- **Key functions:**
  - `introRows()`; `pickRow(giver, profile, day, stage, rng, avoid?) -> (row, target, need, reward)`;
  - `mabelTarget(best)`; `tierFor(best)`; `cropChoice(giver, tier, raceCrop, onSale, rng, avoid?)`;
  - `matches(seat, event)` (harvest {cropIndex, lbs, keeper}, pour tier, fix kind, pick);
  - `share(seat, slotsView)` (the chip's progress); `askText(seat)` (Copy keys and values);
  - `theoTarget(keeper, cropIndex)` = keeper x 100 + cropIndex, with its decode.
- **Depends on:** Balance, Content, CareRules, SeasonCalendar, DayMath. About 300 lines.

**PatchPlay (ModuleScript) — ServerScriptService.Services.PatchPlay**
- **Purpose:** the switch.
  - `isOpen()`: any server is open unless it counts as live, and a live server is open only once `Balance.PatchPlay.LiveEnabled` is true. A server counts as live when it is not Studio, or Studio with ServerStorage `DevSimulateLive` (Drop 5's rule).
  - `stage(profile)` = CareRules.playStage(profile, isOpen()).
- **Depends on:** Balance, CareRules. About 80 lines.

**PatchCare (ModuleScript) — ServerScriptService.Services.PatchCare**
- **Purpose:**
  - the Garden_PourStart / Garden_PourEnd, Garden_Keep, Garden_Fix, Garden_Compost and Shop_BuyTool handlers;
  - the tap rule GardenService uses for Garden_Water;
  - the trouble spawner and the slot Trouble* attributes;
  - the helpers' join credit; the Runtime scarecrows;
  - ReplicatedStorage `PatchPlayOpen`; player `PlayStage`, `Tool_scarecrow`, `Tool_covers`;
  - the pour, keeper, compost, trouble, tool and care analytics.
- **Key functions:** `init()` (checkConfig; resolve the 30 PatchPlayMarks by tag; setCareRules; addHarvestListener; the remotes; the 1-s pass); `tapWater(player, profile, brass) -> (seconds, cooldown)`; `onJoin`, `clear`, `onHarvest(player, info)`; `publishPlayer(player)`; `dev(op, ...)` (Studio: State, Trouble, Credit).
- **Server memory:** `_holds[player] = { slot, at, plantedAt }`; `_troubles[player][slot] = { kind, id, untilAt, taps }`; `_nextSpawnAt`, `_lastActiveAt`, `_lastRootPos`; never saved.
- **Depends on:** PlayerData, RateLimiter, Analytics, GardenService, SeasonService (`now`, `fairEventIndex`), PatchPlay, ErrandService, CareRules.
- **Interacts with:** GardenService (publish, notify, isWithinReach, ownsPass), ErrandService (`note`). About 650 lines.

**ErrandService (ModuleScript) — ServerScriptService.Services.ErrandService**
- **Purpose:** the `errands`, `favours` and folk `keepsakes`.
  - the intro, the fills and refills (join, the 1-s pass, 00:00 UTC on the season clock);
  - completion from `onHarvest` (GardenService listener) and `note(player, "pour"|"fix"|"keep", value)` from PatchCare;
  - rewards (coins), thank-yous and keepsakes in one update;
  - Errand_Swap (S5);
  - the player Errand* / Thanks_* / FolkKeepsake_* attributes; Ui_Notify ErrandDone and ErrandsOpen; analytics.
- **Key functions:** `init`, `onJoin`, `clear`, `onHarvest`, `note`, `introduced(player)`, `dev(op)` (Studio: State, Refill).
- **Depends on:** PlayerData, Analytics, GardenService (publish, notify, addHarvestListener), SeasonService (`now`, `isOnSaleAt`, `isReleased`), PatchPlay, ErrandRules, CareRules. About 600 lines.

**Client.PourGauge (ModuleScript)**
- **Purpose:**
  - `active()` (PlayStage ≥ 1 and PatchPlayOpen); `begin(slot, source)` and `release(slot)`, the two literal FireServer sites (Garden_PourStart, Garden_PourEnd);
  - the auto-release at full + 0.2 s; the gauge GUI (fill, bands, can, result, gain, hint); PourFill and PourPerfect;
  - row 39 PourResult (the tier word and "+N lbs"); `holding()`;
  - in Studio only, `Workspace.ClientFx.PatchPlay.PourTest` (BindableEvent: Fire("hold", seconds, slot)) calling the same begin and release.
- **Depends on:** ClientState, CareRules, Sfx, Fx. About 350 lines.

**Client.Troubles (ModuleScript)**
- **Purpose:**
  - draws the troubles of the own patch and of the nearest others (OthersDrawnMax 4 within OthersWithinStuds 80) from the slot attributes, at CareRules' spots;
  - `slotTrouble(slot)` for the FixButton; `fix(slot)` (the literal Garden_Fix site; beetles one per press; weeds after the 0.5-s hold);
  - registers an ActionBubble provider with no offer whose tapTargets are the own drawn troubles (a world tap fixes);
  - the covers (own only; lift by tap or after 30 s; holds PatchView's welcome-back float for that slot until the lift); the own scarecrow's hat tip on HelperCare (row 43) and on a shoo;
  - row 40 TroubleFixed (LeafPop, FeatherPuff).
- **Depends on:** ClientState, CareRules, PumpkinLook, Fx, Sfx. About 450 lines.

**Client.Keepers (ModuleScript)**
- **Purpose:**
  - the babies on unpicked own plantings (from BabiesAt; Baby variants by keeper and Sheen look);
  - `babiesSet(slot)`; the Picker for keepers and compost grades (`openPicker(slot, kind)`, ClientState panel "Picker", keys 1/2/3, Backspace closes; never Escape);
  - Garden_Keep and Garden_Compost (literal sites); rows 41 KeeperPicked and 42 CompostDug (prune, hop, icon pop, dig puff);
  - a tap-only ActionBubble provider for the babies.
- **Depends on:** ClientState, CareRules, PumpkinLook, Fx, Sfx. About 450 lines.

**Client.Errands (ModuleScript)**
- **Purpose:**
  - the Today panel's errand section (CardGui.Panel.Errands), with Pip's Show me (the existing FindSeeds trail to Hub.SeedStall.CustomerMark);
  - the errand chip source (`GoalPicker.setErrandSource`); the intro beat (A7) with its 60-s spotlight;
  - the asks (`FolkTalk.setAskSource`; Pip through `FairLife.say("Keeper", ...)`) and the thanks;
  - rows 44 ErrandDone and 45 ErrandsOpen (done line, notice card, keepsake pop);
  - the folk keepsakes of every present owner at their patches' marks (within 200 studs);
  - Errand_Swap's literal site (S5); RibbonsPage's ErrandsLabel.
- **Depends on:** ClientState, ErrandRules, GoalPicker, FolkTalk, FairLife, Trail, Fx, Sfx. About 600 lines.

New code is about 3,700 lines and changed code about 700, so the effort is L, as the memo said.

## Data Flow

Every handler keeps v1's order and fails silently. The order is RateLimiter; types; range; PatchIndex > 0; canWrite; `PatchPlay.isOpen()` and the PlayStage gate; state; reach (HumanoidRootPart within Garden.ReachStuds 16 of the slot's PromptAnchor, `GardenService.isWithinReach`); one PlayerData.update; publish. No client payload carries a position, an outcome, an amount, a price or a reward name.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Garden_PourStart | RemoteEvent | C→S | slotIndex (whole 1..Garden.SlotCount) | RateLimiter "Garden_PourStart" (0.3 s); typeof number, finite, whole, in range; PatchIndex > 0; canWrite; isOpen; stage ≥ 1; slot unlocked and planted; os.time() ≥ waterReadyAt; within reach | server memory only: `_holds[player] = { slot, at = os.clock(), plantedAt }`, replacing an earlier hold; nothing written or granted |
| Garden_PourEnd | RemoteEvent | C→S | slotIndex (whole 1..5) | RateLimiter "Garden_PourEnd" (0.3 s); types, range; a hold for this player on this slot with the same plantedAt and os.clock() − at ≤ Pour.MaxHoldSeconds (3); canWrite; isOpen; stage ≥ 1; still planted, water ready, within reach; tier = CareRules.pourTier(os.clock() − at) on the server bands | one update: growthSec += pourSeconds(tier, Brass Can owned), waterReadyAt = now + Pour.CooldownSeconds, care = min(CareCap, care + pourCare(tier, compost)); hold cleared; publish; Ui_Notify 39; analytics; ErrandService.note "pour" |
| Garden_Water (changed rule only) | RemoteEvent | C→S | slotIndex (unchanged) | unchanged order and checks (GardenService); seconds and cooldown from PatchCare.tapWater | closed or TutorialStep < 6: today's (+60 s, Brass +120 s, cooldown 60 s); open and step ≥ 6: a Splash (+120 s, Brass +240 s, cooldown 120 s, no care). The client fires it only while the pour is off |
| Garden_Keep | RemoteEvent | C→S | slotIndex (whole 1..5); keeperIndex (whole 1..#Content.Keepers) | RateLimiter (0.5 s); types, ranges; PatchIndex > 0; canWrite; isOpen; stage ≥ 2; planted; slot.keeper == 0; os.time() ≥ plantedAt + Keepers.SetSeconds (8); within reach | one update: slot.keeper = keeperIndex; publish; Ui_Notify 41; analytics; ErrandService.note "keep" |
| Garden_Fix | RemoteEvent | C→S | slotIndex (whole 1..5) | RateLimiter (0.2 s); type, range; PatchIndex > 0; canWrite; isOpen; stage ≥ 3; a live trouble of this player on that slot (server memory, os.time() < untilAt); within reach | taps − 1 (attribute); at 0: one update: growthSec += Trouble.FixSeconds (120), care = min(CareCap, care + Trouble.FixCare 20); trouble cleared; publish; Ui_Notify 40; analytics; ErrandService.note "fix" (kind index) |
| Garden_Compost | RemoteEvent | C→S | slotIndex (whole 1..5); gradeIndex (whole 1..#Content.Composts) | RateLimiter (0.5 s); types, ranges; PatchIndex > 0; canWrite; isOpen; stage ≥ 2; planted; slot.compost == 0; grade enabled (S2) and unlocked by records.heaviestLbs; coins ≥ CareRules.compostPrice(grade, crop) (server price from the slot's crop); within reach | one update: coins −= price, slot.compost = grade; publish; Ui_Notify 42; analytics Sink Compost_<id> |
| Shop_BuyTool | RemoteEvent | C→S | toolIndex (whole 1..#Content.Tools) | RateLimiter (1 s); type, range; PatchIndex > 0; canWrite; isOpen; stage ≥ 2; the row enabled (covers: S3); profile.tools[id] not set; coins ≥ Helpers.<id>.Price (server price) | one update: coins −= price, tools[id] = true; publish; Tool_<id>; the scarecrow appears; Ui_Notify 46; analytics Sink Tool_<id> (Shop) |
| Errand_Swap (S5) | RemoteEvent | C→S | giverIndex (whole 1..#Content.Givers) | RateLimiter (1 s); type, range; canWrite; isOpen; stage ≥ 2; the giver swappable (not Mabel); seat open (row > 0, progress < need); swapDay ≠ today (season clock) | one update: ErrandRules.pickRow(..., avoid = the current row and target), progress 0, reward re-printed, swapDay = today; Errand* attributes |
| Ui_Notify | RemoteEvent | S→C | (index, a?, b?, c?, d?, displayName?) | client: index 1..46, numbers finite; no string on rows 39-46 | rows below |

**Literal FireServer sites added (7 with S5):** PourGauge 2, Keepers 2, Troubles 1, Stall 1, Errands 1 (S5). Garden_Water keeps its ActionBubble site.

**Ui_Notify rows appended** (text "", numbers only; shipped rows never reordered):

| # | id | Layout | Sent by, when |
|---|---|---|---|
| 39 | PourResult | a slot, b tier 1-3, c lbs gained, d care gained | PatchCare after the pour's update |
| 40 | TroubleFixed | a slot, b trouble index, c lbs gained, d care gained | PatchCare after the fix's update |
| 41 | KeeperPicked | a slot, b keeper index, c lbs after | PatchCare |
| 42 | CompostDug | a slot, b grade, c coins spent | PatchCare |
| 43 | HelperCare | a tool index, b care added per pumpkin, c pumpkins credited | PatchCare at join, one per helper |
| 44 | ErrandDone | a giver index, b coins, c thank-yous now, d keepsake tier reached now (0 none) | ErrandService after the completion's update |
| 45 | ErrandsOpen | a seats opened (4 at the intro) | ErrandService |
| 46 | ToolBought | a tool index | PatchCare |

**Server → client pushes (attributes, one writer each, written on change):**
- **ReplicatedStorage:** `PatchPlayOpen` (PatchCare's pass through PatchPlay.isOpen).
- **Player (PatchCare):** `PlayStage` (0-3), `Tool_scarecrow`, `Tool_covers`.
- **Player (ErrandService)**, for each giver id pip, fern, theo, mabel:
  - `ErrandRow_<id>` (an ErrandKinds index, 0 none), `ErrandTarget_<id>`, `ErrandNeed_<id>`, `ErrandProgress_<id>`, `ErrandReward_<id>`, `ErrandRefillDay_<id>`, `ErrandSwapDay_<id>` (S5);
  - `Thanks_<id>`, `FolkKeepsake_<id>` (0-2).
- **Slot models `Map.Patches.Patch<k>.Slot<i>` (GardenService.refreshSlots):** `Keeper`, `Care`, `Compost`, `BabiesAt` (plantedAt + SetSeconds while stage ≥ 2 and keeper 0, else 0), `PerfectGainLbs` (the Perfect pour's gain now, care included, while stage ≥ 1, else 0). WaterGainLbs keeps its meaning: one tap's gain under the tap rule.
- **Slot models (PatchCare):** `TroubleKind` (Troubles index, 0 none), `TroubleId` (a counter), `TroubleUntil` (os.time()), `TroubleTaps`.
- **`Workspace.Runtime.Helpers.Scarecrow_P<k>` (PatchCare):** `OwnerUserId`.

**Client test hooks** (local, never read by gameplay):
- `ActionGui.Bubble` `Buttons` (the shown buttons in priority order, "Keeper,Fix,Water").
- `ActionGui.PourGauge` `PourPhase` ("Holding", "Result", ""), `PourTier` (0-3), `HeldSeconds`.
- `ActionGui.Picker` `PickerKind` ("Keeper", "Compost", ""), `PickerSlot`.
- `Workspace.ClientFx.PatchPlay` `Babies`, `Troubles`, `Covers`, `Keepsakes` (counts drawn).
- `CardGui.Panel.Errands` `SeatsShown`; `HudGui.GoalChip` GoalKind "Errand" (existing hook).

## Config (Balance)

New or changed rows only.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Garden_PourStart / Garden_PourEnd / Garden_Keep / Garden_Fix / Garden_Compost / Shop_BuyTool / Errand_Swap | number | 0.3 / 0.3 / 0.5 / 0.2 / 0.5 / 1 / 1 | RateLimiter | a tap's start and end each pass; three beetle taps in 0.6 s |
| PatchPlay.LiveEnabled | boolean | false; the GM sets true as the release's last preflight write | PatchPlay | a build in progress published by mistake grants nothing and shows nothing new on live servers |
| PatchPlay.CheckSeconds | number | 1 | PatchCare, ErrandService | the passes |
| PatchPlay.CareCap / LeafPerMille | number | 500 / 100 | CareRules, GardenService | memo 4.3: 50%, five leaves |
| PatchPlay.Pour.FullSeconds / GoodFrom / GoodTo / PerfectFrom / PerfectTo | number | 1.6 / 0.72 / 1.52 / 1.04 / 1.30 | CareRules, PourGauge | the drawn bands |
| PatchPlay.Pour.GraceSeconds / MaxHoldSeconds / AutoReleaseSeconds | number | 0.064 / 3 / 0.2 | CareRules, PatchCare, PourGauge | phone jitter never costs a tier |
| PatchPlay.Pour.SplashSeconds / GoodSeconds / PerfectSeconds / CooldownSeconds | number | 120 / 180 / 240 / 120 | CareRules, PatchCare | memo 4.3; growth per minute of a tap is today's |
| PatchPlay.Pour.GoodCare / PerfectCare | number | 4 / 10 | CareRules | 0.4% / 1% |
| PatchPlay.Pour.BrassSecondsMultiplier | number | 2 (checkConfig asserts = Garden.PassWaterSeconds / Garden.WaterSeconds) | CareRules | the Brass Can doubles seconds, never care |
| PatchPlay.Pour.HintHolds | number | 3 | PourGauge | the first holds' hint |
| PatchPlay.Keepers.SetSeconds / HeavyWeight / FineValue / SheenShare | number | 8 / 1.15 / 1.30 / 3 | CareRules, GardenService, Keepers | memo 4.3 |
| PatchPlay.Keepers.BabyRingMinStuds / BabyRingMaxStuds / BabyAnglesDegrees | number / {number} | 2.5 / 6.5 / {−40, 0, 40} | CareRules, Keepers | babies beside any size of pumpkin, on the soil |
| PatchPlay.Compost.garden / worm / prize = { CareMultiplier, SeedShare, MinCoins } | table | {1.5, 0.10, 50} / {2, 0.20, 100} / {3, 0.40, 200} | CareRules | memo 3.1, 4.3 |
| PatchPlay.Trouble.FirstDelaySeconds / EverySeconds / LifeSeconds / MaxAtOnce | number / {number} | 90 / {45, 90} / 75 / 2 | PatchCare | memo 3.2 |
| PatchPlay.Trouble.FixSeconds / FixCare / HoldSeconds | number | 120 / 20 / 0.5 | PatchCare, Troubles | memo 4.3 |
| PatchPlay.Trouble.IdleStopSeconds / IdleMoveStuds / AfterWeighSeconds | number | 180 / 2 / 8 | PatchCare | none for an idle or weighing player |
| PatchPlay.Trouble.Weights | {[string]: number} | crow 3, beetles 2, weeds 3, runner 2, snail 3, chill 3 | PatchPlay pick (CareRules) | evenings add their kinds |
| PatchPlay.Trouble.OthersWithinStuds / OthersDrawnMax | number | 80 / 4 | Troubles | the client-local line |
| PatchPlay.Helpers.scarecrow / covers = { Price, Care } | table | {6000, 20} / {4000, 20} | PatchCare, Stall | memo 4.3 |
| PatchPlay.Helpers.CoverAutoLiftSeconds | number | 30 | Troubles | covers never hide a pumpkin for long |
| PatchPlay.Errands.MabelCoinsPerLb / MabelBestShare / MabelMinLbs / MabelStepLbs | number | 4 / 0.9 / 60 / 10 | ErrandRules | memo 3.4 |
| PatchPlay.Errands.PipSeedShare / TheoSeedShare / FernCoinsPerCount / FernMinCoins / PickCoins / MinCoins | number | 0.6 / 0.5 / 80 / 200 / 100 / 100 | ErrandRules | memo 4.3 |
| PatchPlay.Errands.QuickRefills / KeepsakeAt | number / {number} | 1 / {5, 20} | ErrandService | two errands per giver on day 1; keepsakes over days 2-28 |
| PatchPlay.Errands.IntroMinHarvests / IntroFallbackHarvests | number | 3 / 6 | ErrandService | out of season, and for a player who skips the Prize |
| PatchPlay.Errands.IntroIdleSeconds / IntroSpotlightSeconds / IntroRadiusStuds | number | 3 / 60 / 40 | Errands, GoalPicker | the Fair Card's pattern |
| PatchPlay.Errands.GoalBase / GoalPerShare / ProgressCap | number | 0.42 / 0.4 / 0.99 | GoalPicker (through the source) | a fresh errand never takes a Ribbon goal's chip |
| PatchPlay.Errands.AskRepeatSeconds / ThanksSayStuds | number | 90 / 60 | Errands, FolkTalk | — |
| PatchPlay.Draw.KeepsakeWithinStuds | number | 200 | Errands | every patch's keepsakes from anywhere in the core |
| Bubble.MaxButtons / PumpkinButtonOrder | number / {string} | 3 / {"KeeperButton","FixButton","WeighButton","WaterButton","BoostButton","CompostButton"} | ActionBubble | A6 |
| Audio.PourFill / PourPerfect / TroubleShoo / TroubleFix / KeeperPick / CompostDig | AudioRow | the GM's verified picks; volume 0.12-0.4; PourFill looped | Sfx | a row with no take is absent |

**Content: rows, not systems** (append-only; order is the index every remote and row carries):
- **`Keepers`**: { id, displayName, portrait "Keeper_<id>", babyModel, lineKey }: heavy "Heavy", fine "Fine", sheen "Sheen".
- **`SheenLooks`**: { "frosted", "golden", "moonlit" }.
- **`Composts`**: { id, displayName, portrait "Compost_<id>", unlockRibbon, enabled }: garden ("white"), worm ("red", S2), prize ("purple", S2).
- **`Troubles`**: { id, buttonKey, taps, hold, model, spot, evening?, tool?, enabled, sound, fx }:
  1. crow (ButtonShoo, 1, top)
  2. beetles (ButtonPickBugs, 3, base3)
  3. weeds (ButtonPull, 1, hold, corner)
  4. runner (ButtonSnip, 1, side)
  5. snail (ButtonLift, 1, edge, "harvestmoon", S4)
  6. chill (ButtonCover, 1, cap, "firstfrost", tool "covers", S3)
- **`Tools`**: { id, displayName, portrait "Tool_<id>", lineKey, enabled }: scarecrow, covers (S3).
- **`Givers`**: { id, name, speaker ("Keeper" or a FairFolk id), portrait "Giver_<id>" }: pip "Pip" (Keeper), fern "Fern", theo "Theo", mabel "Mabel".
- **`ErrandKinds`**: { id, giver, kind, need?, fix?, intro?, troubles?, askKey, chipKey }:
  1. pip_crop
  2. fern_perfect1 (perfect, 1, intro)
  3. fern_perfect (perfect, 3)
  4. fern_shoo (fix crow, 2, troubles)
  5. fern_pull (fix weeds, 3, troubles)
  6. fern_fixany (fix, 4, troubles)
  7. theo_pick (pick, 1, intro)
  8. theo_keeper (keeper)
  9. mabel_lbs (lbs, intro and regular)
  
  Fern's daily row is { 3, 4, 5, 6 }[(day % 4) + 1], or 3 while stage < 3. A seat's `row` is this index, so the table is append-only.
- **`ErrandCropTiers`**: { fromLbs, maxSeedPrice, crops }:
  - 0, 750: sugarpie, lumina
  - 100, 1,500: lumina, porcelain, sugarpie, blackfutsu
  - 250, 4,000: lumina, porcelain, blackfutsu, jarrahdale, fairytale, kabocha
  - 500, 10,000: jarrahdale, fairytale, kabocha, blackfutsu, cinderella
  - 1,000, 30,000: jarrahdale, cinderella, kabocha, fairytale, peanut
  - 2,000, 80,000: cinderella, peanut, atlantic, kabocha
- **`FolkKeepsakes`**: { giver, tier, id "folk_<giver>_<tier>", model "Keepsakes.<Name>", nameKey }: eight rows; tier 2 replaces tier 1 on the same mark.
- **`Messages`**: + rows 39-46 (text ""), 46 rows in all.
- **`Lines`** (fixed, ≤ 50 characters): HostErrands "The fair folk could use a hand!"; KeeperAskCrop "Could you grow me a {crop}?" (keeper lines take values, as KeeperNewVariety does); KeeperErrandThanks "Just what I wanted! Thank you!"; FernThanks "Oh, thank you! How lovely."; TheoThanks "Thanks! I'll measure it later!"; MabelThanks "Well grown! Thank you, dear.".
- **`Copy`** (keys fixed; the designer may change words; each filled line ≤ 50 characters at the longest crop name and 99,999 lbs):
  - **Asks:** AskFernPerfect1 "Try one perfect pour for me!", AskFernPerfect "Could you give {n} perfect pours?", AskFernShoo "Would you shoo {n} crows for me?", AskFernPull "Could you pull {n} weeds for me?", AskFernFix "Help me with {n} patch troubles?", AskTheoPick "Pick a keeper on your vine!", AskTheoKeeper "Grow a {keeper} {crop}, please!", AskMabelLbs "Grow a {lbs}-lb pumpkin, dear!".
  - **Chip:** ChipPipCrop "Pip: a {crop}", ChipFernPerfect1 "Fern: try a perfect pour", ChipFernCount "Fern: {progress} of {need} {thing}", ChipTheoPick "Theo: pick a keeper", ChipTheoKeeper "Theo: a {keeper} {crop}", ChipMabelLbs "Mabel: a {lbs}-lb pumpkin", DoneErrand "{giver}: thank you! +{coins}", ThingPerfect "perfect pours", ThingCrows "crows", ThingWeeds "weeds", ThingTroubles "troubles".
  - **Today panel:** CardTitle becomes "Today" (Drop 5's key), CardHeader "Fair Card", ErrandsTitle "Errands", SeatReward "+{coins}", SeatThanks "{n} thank-yous", SeatKeepsakeNext "{n} more for a keepsake", SeatRefill "New errand tomorrow", SeatSwap "Another" (S5), RibbonsErrands "Errands: {n} of 4 done today".
  - **Bubble:** ButtonKeeper "Keeper", ButtonShoo "Shoo", ButtonPickBugs "Pick", ButtonPull "Pull", ButtonSnip "Snip", ButtonLift "Lift", ButtonCover "Cover", ButtonCompost "Compost", CompostPrice "{coins}".
  - **Gauge:** PourPerfect "Perfect!", PourGood "Good!", PourSplash "Splash", PourGain "+{lbs} lbs", PourHint "Hold, then let go in the gold".
  - **Picker:** PickerKeeperTitle "Pick a keeper", KeeperHeavyLine "Weighs more", KeeperFineLine "Sells for more", KeeperSheenLine "More likely {look}", PickerCompostTitle "Dig in compost", CompostLine "Pours give more care", CompostLocked "From the {ribbon} ribbon".
  - **Stall:** ToolScarecrowLine "Keeps watch while you're away", ToolCoversLine "Tucks your pumpkins in at night", ToolOwned "Owned".
  - **Notices:** HelperScarecrow "Your scarecrow kept watch", HelperCovers "Snug under the covers", KeepsakeNew "{giver} gave you {keepsake}!", CareFirst "Care leaves make it heavier", plus the eight keepsake names ("a sunflower pot", "a tub of sunflowers", "a garden lantern", "a pair of lanterns", "a prize ribbon", "a champion ribbon", "a seed sack", "a crate of seed sacks").
- **`Attributes`:** every name in Data Flow, plus DevTroubleAuto (Studio only). Content's uniqueness assert holds.
- **`Tags`:** + PatchPlayMark.

**Portraits** (the GM renders from the real models, uploads to Aiden's account, preload Success, content/assets.json verified): Items Keeper_heavy, Keeper_fine, Keeper_sheen, Compost_garden, Compost_worm, Compost_prize, Trouble_crow, Trouble_beetles, Trouble_weeds, Trouble_runner, Trouble_snail, Trouble_chill, Tool_scarecrow, Tool_covers, Giver_pip, Giver_fern, Giver_theo, Giver_mabel (from the 4.1.3 rigs), Leaf, LeafEmpty, and 8 Keepsake_<giver>_<tier>. That is 28.

## Player Data

Store: `GiantPumpkinPlayer_v1` (unchanged). Schema **v5, additive**, on Drop 4.2's v4 (drafts/d42/PlayerSchema.luau, 275 lines).

```lua
local SCHEMA_VERSION = 5
export type Slot = {
	crop: string, plantedAt: number, growthSec: number, accruedAt: number,
	waterReadyAt: number, instantGrows: number,
	keeper: number, -- v5: a Content.Keepers index; 0 = Steady (none picked)
	care: number, -- v5: per mille, 0..Balance.PatchPlay.CareCap
	compost: number, -- v5: a Content.Composts index dug into this planting; 0 = none
}
export type ErrandSeat = {
	row: number, -- a Content.ErrandKinds index; 0 = empty
	target: number, -- crop index (Pip), keeper * 100 + crop index (Theo), lbs (Mabel), 0 (Fern)
	need: number, -- how many (Fern's count; 1 otherwise)
	progress: number, -- 0..need
	reward: number, -- the coins printed when it opened
	refillDay: number, -- the UTC day an empty seat refills; 0 = at the next check
	swapDay: number, -- the UTC day of the last swap (S5); 0 = never
}
export type Errands = { pip: ErrandSeat, fern: ErrandSeat, theo: ErrandSeat, mabel: ErrandSeat }
-- Profile gains: errands: Errands; favours: { [string]: number } (whole map: giver id -> thank-yous);
-- tools: { [string]: boolean } (set: "scarecrow", "covers"); careNightDay: number (the UTC day of the
-- last helper credit; 0 = never). emptySlot() gains keeper = 0, care = 0, compost = 0.
-- DEFAULTS gains errands = emptyErrands() (all zeros), favours = {}, tools = {}, careNightDay = 0.
MIGRATIONS[4] = function(old: any): any -- v4 -> v5: adds the fields, changes nothing else
	if type(old.slots) == "table" then
		for _, slot in old.slots do
			if type(slot) == "table" then
				if type(slot.keeper) ~= "number" then slot.keeper = 0 end
				if type(slot.care) ~= "number" then slot.care = 0 end
				if type(slot.compost) ~= "number" then slot.compost = 0 end
			end
		end
	end
	if type(old.errands) ~= "table" then old.errands = emptyErrands() end -- fresh tables, never DEFAULTS
	if type(old.favours) ~= "table" then old.favours = {} end
	if type(old.tools) ~= "table" then old.tools = {} end
	if type(old.careNightDay) ~= "number" then old.careNightDay = 0 end
	old.SCHEMA_VERSION = 5
	return old
end
-- MIGRATIONS[1..3] unchanged.
```

**PlayerData (Drop 5.2):**
- SET_FIELDS + tools; WHOLE_MAP_FIELDS + favours (a 0 count is kept);
- SEED_NESTED_FIELDS + errands (one level deep, as fair: a seat given replaces that seat and reconcile zero-fills it);
- SEED_TOP_FIELDS + careNightDay;
- devSession shows errands, favours, tools, careNightDay and each slot's keeper, care and compost.
- The save path is untouched; reconcile already handles nested whole numbers, sets and whole maps.

**PlayerData (Drop 6):** the header's Writers line only:
- PatchCare: the slots' keeper, care and compost; tools; careNightDay; compost and tool coins.
- ErrandService: errands, favours, the folk keepsakes, the errand coins.
- GardenService: the slot resets at plant and harvest.

| Field | Written by | Read by |
|---|---|---|
| slots.sN.keeper | PatchCare (Garden_Keep); GardenService (0 at plant and harvest) | GardenService (weight, sale, ripe, Sheen), refreshSlots |
| slots.sN.care | PatchCare (pour, fix, helper credit); GardenService (0 at plant and harvest) | GardenService.weightOf (CareRules) |
| slots.sN.compost | PatchCare (Garden_Compost); GardenService (0 at plant and harvest) | PatchCare (pour care), refreshSlots |
| tools | PatchCare (Shop_BuyTool) | PatchCare (credit, scarecrow, chill), publishPlayer |
| careNightDay | PatchCare (the join credit) | PatchCare |
| errands, favours | ErrandService | ErrandService, CareRules.playStage |
| keepsakes ("folk_<giver>_<tier>", the existing v3 set) | ErrandService | ErrandService (FolkKeepsake_*) |

**Never saved:** troubles, the pour's hold, the babies' and Sheen's looks (derived), the covers' lift.

**What an old save becomes:**
- On 5.2 and later, a v4 profile migrates once with every v4 field equal and the new fields at their defaults. v3, v2 and v1 reach v5 in one load (3 → 4 → 5).
- **Drop 5 and older builds read a v5 save as `OUTCOME_NEWER`:** DataState "Unsaved", nothing saves, and developer-product receipts wait until a v5 server serves them, never lost or doubled.
- After Drop 5.2, restoring Drop 5 is therefore not an undo for anyone who joined. The undo is the Audience switch (Private) plus a roll-forward; restart servers after Alt+P.
- Drop 6 changes no schema, so restoring Drop 5.2's version is a **clean** undo for Drop 6.

**Packaging, protection option D again: Drop 5.2 "the save update".**
- It contains PlayerSchema v5 and PlayerData's lists only. Every other script is byte-identical to Drop 5's live mirror, and nothing on screen changes.
- It is drafted and reviewed on paper by Sun 1 Nov (drafts/d52/), written Fri 6 Nov on Drop 5's verified live code, drilled (D27), gated, preflighted, and published by Aiden's Alt+P around Sat 7 Nov.
- After it is verified live: `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version <5.2's version> --staged-commit <5.2's mirror commit>`.
- PlayerSchema.luau is frozen from that snapshot. Drop 6 never touches it, and any byte change reads S2 until a v6.

**Schema-guard:** 5.2's mirror-gate shows v5 over the v4 snapshot. S2 stays clean because the version moved; S3 is satisfied by `MIGRATIONS[4]` (hasMigrationFrom(4)). Drop 6's gate finds the v5 hash unchanged.

**Unsure about the schema:** no. It is one additive migration with a drill and S2/S3.

## Monetization and Policy

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| none new | — | ProcessReceipt, the ledger, pass effects and the 7 ids unchanged | unchanged | none |

- **Aiden's OK of 2026-10-22 covers what money now reaches:**
  - the Brass Can doubles a pour's growth seconds, never its care, and its blurb "Every watering counts double" stays true;
  - coins buy compost, a scarecrow and covers, which add care and so weight;
  - the weekly race already counts passes and boosts, and care too;
  - the Prize Pumpkin stays purchase-proof (no care, keeper, pour or trouble reaches it).
- Instant Grow and 2x Growth still add growth time, and care multiplies the weight of all growth, bought or not, as a crop's K does. No product, price, blurb or grant changes.
- No Robux compost or tool exists. Tool and compost prices are coins (memo 4.3, approved).
- No countdown sits beside a Robux price. Errands say "tomorrow", never a time.

## World Layout

- **Ground, lighting, streaming:** unchanged (ClockTime 16.5, Brightness 2.2, 18 PointLights). StreamingEnabled stays off: Map about 885 + client-local line 290 = 1,175, under B8's 1,200 even counted together.
- **Nothing new glows.** Theo's lantern glass is warm yellow SmoothPlastic, not Neon.
- **The build method is the house one:** `world/d6-90-install.luau` (status, apply, undo, finalize), staged in `ServerStorage.Drop6Stage` with no live tag, and a round trip against a fresh `world/d6-01-baseline.json`. Every write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.

**The patch frame** (architecture-v2-drop3 B3): gates at Patch1 (−44, 0, −48), Patch2 (0, 0, −48), Patch3 (44, 0, −48) looking out +Z, and Patch4 (−44, 0, 48), Patch5 (0, 0, 48), Patch6 (44, 0, 48) looking out −Z. Slots 1, 3 and 5 lie east of the aisle (x = gate x + 11). The free **yard** is the 14 x 14 square opposite Slot 5: x gate−18..gate−4, z ∓81..∓95 (north row negative). Every mark is an **Attachment under `Patch<k>.Gate.ArrivalPoint`** (0 parts), tag PatchPlayMark, WorldCFrame as below:

| Mark (MarkKind) | World position (north row k=1-3 / south row k=4-6) | Facing | Holds |
|---|---|---|---|
| ScarecrowMark ("Scarecrow") | (gx − 11, 0, −88) / (gx − 11, 0, 88) | out through the gate (north +Z, yaw 180°; south −Z, yaw 0°) | the Runtime scarecrow, 4.5 x 8 x 2.5 |
| KeepsakeMark_fern ("Keepsake_fern") | (gx − 7, 0, −83) / (gx − 7, 0, 83) | toward the aisle (+X) | Fern_1 (1 x 3 x 1) or Fern_2 (2 x 4.5 x 2) |
| KeepsakeMark_pip ("Keepsake_pip") | (gx − 15, 0, −83) / (gx − 15, 0, 83) | +X | Pip_1 (1.5 x 1.5 x 1) or Pip_2 (3 x 2 x 2) |
| KeepsakeMark_theo ("Keepsake_theo") | (gx − 15, 0, −91) / (gx − 15, 0, 91) | +X | Theo_1 (1 x 4 x 1) or Theo_2 (2.5 x 4.5 x 1) |
| KeepsakeMark_mabel ("Keepsake_mabel") | (gx − 6.5, 9, −47.9) / (gx − 6.5, 9, 47.9): the west gate post's outer face | out of the patch (north +Z, south −Z) | Mabel_1 (1.5 x 2.5 x 0.5) or Mabel_2 (2.5 x 4 x 0.5), back flat on the post |

gx is the patch's gate x (−44, 0, 44). Example, Patch1:
- ScarecrowMark (−55, 0, −88);
- Fern (−51, 0, −83); Pip (−59, 0, −83); Theo (−59, 0, −91);
- Mabel (−50.5, 9, −47.9).

**Rules the world-builder proves on today's dump before applying:**
- each mark's tier-2 footprint stands ≥ 1 stud from every other part's box except the floor and Terrain;
- it stands ≥ 2 studs from the aisle (x gx−4..gx+4) and ≥ 1 stud from the fences, the HayBaleStack (gx, ∓95) and the corn (gx ∓ 16, ∓96);
- it stands on the floor (y 0 Terrain in the yard);
- a mark that fails moves within the yard (Mabel's within the post's face), and the builder reports its final position.

The marks are out of every arrival frame: the SpawnCameraMark looks out of the gate from z_b 35.75, and the yard pieces sit 80°+ off its axis or behind it. The ribbon hangs on the post's outer face, which the arrival camera cannot see. The scarecrow is 8.0 studs tall, inside the 8-stud cone rule; Test 4 checks Patches 3 and 6 in the weigh-in capture.

**On each slot, in the frame `PumpkinLook.slotPivot(Soil, PromptAnchor)`** (the soil's top centre, −Z toward the PromptAnchor and the aisle, +X its right). D = PumpkinLook.diameterOf(WeightLbs) and R = D/2. All positions are client-local:

| Piece | Position (studs, slot frame) | Size | Shown to |
|---|---|---|---|
| Babies 1-3 (Heavy, Fine, Sheen) | (r·sin θ, 0, −r·cos θ), θ = −40°, 0°, +40°, r = clamp(R + 1, 2.5, 6.5); facing −Z | about 1.25-1.5 across | the owner |
| crow (spot "top") | (0.2·D, (5/7)·D, 0), on the body's top beside the stem; faces −Z | 1.5 x 1.25 x 2 | everyone (others' within 80) |
| beetles x3 ("base3") | (−1.2, 0, −(R + 0.9)), (0, 0, −(R + 1.3)), (1.2, 0, −(R + 0.9)); z ≥ −6.5 | 0.75 x 0.5 x 0.75 each | everyone |
| weeds ("corner") | (−4.5, 0, −4.5) | 1.5 x 1.25 x 1.5 | everyone |
| runner ("side") | from (R + 0.2, 0, −1) along +X, 2.5 long, x ≤ 6.8 | 3 x 0.5 x 0.75 | everyone |
| snail ("edge", S4) | (3.5, 0, −5.2) | 1 x 0.75 x 1.25 | everyone |
| chill FrostCap ("cap", S3) | (0, (5/7)·D, 0), ScaleTo(D/7) | 7 x 1.5 x 7 at template size | everyone |
| Cover (S3) | (0, 0, 0), ScaleTo(D/7) | 7.5 x 5.5 x 7.5 at template size | the owner |

The PromptAnchor sits at slot frame (0, 1.5, −6). The weeds, snail and beetles stand 3.6 studs or more from it, so the player standing there never covers them.

**Templates and models (voxel; colours from the game palette and d5Kit; SmoothPlastic; no Neon):**

| Asset | Path | Grid | Size (studs) | Parts | Status |
|---|---|---|---|---|---|
| Scarecrow | ServerStorage.Templates.Scarecrow from `shared-assets/voxel/models/giant-pumpkin/concepts/Scarecrow.json` | 0.5 | 4.5 x 8 x 2.5, faces −Z | 3 unions (Post, Body, Hat) | exists (concept: friendly face, no teeth); promote to the models root |
| Baby_heavy / Baby_fine / Baby_sheen_frosted / _golden / _moonlit | ReplicatedStorage.Assets.PatchPlay | 0.25 | 1.5 x 1.0 x 1.5 (squat) / 1.25 x 1.25 x 1.25 | 1 union each | to author (one generator, five recolours) |
| Crow | Assets.PatchPlay.Crow | 0.25 | 1.5 x 1.25 x 2.0; round, cream beak, bright eyes with highlights | 1 | Meshy shape (smart topology, about 5-10 credits within Aiden's standing OK, reported), voxelized |
| Beetle | Assets.PatchPlay.Beetle | 0.25 | 0.75 x 0.5 x 0.75, ladybird red with dots | 1 (x3 clones) | to author |
| Weeds | Assets.PatchPlay.Weeds | 0.25 | 1.5 x 1.25 x 1.5 | 1 | to author |
| Runner | Assets.PatchPlay.Runner | 0.25 | 3 x 0.5 x 0.75, a shoot with a curl | 1 | to author |
| Snail (S4) | Assets.PatchPlay.Snail | 0.25 | 1 x 0.75 x 1.25 | 1 | Meshy shape, voxelized |
| FrostCap (S3) | Assets.PatchPlay.FrostCap | 0.5 | 7 x 1.5 x 7 | 1 | to author |
| Cover (S3) | Assets.PatchPlay.Cover | 0.5 | 7.5 x 5.5 x 7.5, a patchwork quilt | 1 | to author |
| Fern_1 / Fern_2 | Assets.Keepsakes | 0.5 | 1 x 3 x 1 sunflower pot / 2 x 4.5 x 2 tub of sunflowers | 1 each | to author |
| Theo_1 / Theo_2 | Assets.Keepsakes | 0.5 | 1 x 4 x 1 garden lantern / 2.5 x 4.5 x 1 pair | 1 each | to author |
| Mabel_1 / Mabel_2 | Assets.Keepsakes | 0.5 | 1.5 x 2.5 x 0.5 prize ribbon / 2.5 x 4 x 0.5 champion ribbon, Mabel's mustard #d9b84a with a pumpkin charm | 1 each | to author |
| Pip_1 / Pip_2 | Assets.Keepsakes | 0.5 | 1.5 x 1.5 x 1 seed sack / 3 x 2 x 2 crate of sacks | 1 each | to author |
| WeightTag additions | ServerStorage.Templates.Pumpkin.Body.WeightTag.Paper.Details.{Care.Leaf1..Leaf5.Fill, KeeperIcon, CompostIcon} | GUI | — | 0 | experience-designer |

The 0.25 grid is the Drop 5 exception (board #9: faces and features on props under 2 studs). The critters and babies are 1.25-2 studs, so a 0.5 grid gives them 2-4 voxels across and no readable face. Every client asset is preloaded in the background by its module at init, never in `Loading.FirstMinuteAssets` (#92 must not get worse).

**Character and life per piece:**
- **The yard:** the owner's little corner of thanks.
  - Ambient: the scarecrow's hat sways (CountryMover-style client tween).
  - Reactive: it tips its hat at a shoo and at HelperCare; a keepsake pops in at 5 and 20.
- **The slots:**
  - Ambient: the crow hops and bobs, beetles crawl a stud and back, the snail inches.
  - Reactive: each fix answers with FeatherPuff or LeafPop and "+N lbs".

### SpawnLocation

`Workspace.Map.Hub.SpawnLocation` at Vector3(0, 1.5, 0) is unchanged; owners are still placed at their patch's ArrivalPoint, facing plot 1. The arrival frame changes only by babies and covers on the owner's own pumpkins, which are small client-local pieces.

### Tags

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| PatchPlayMark | Attachment | Patches (under each Patch<k>.Gate.ArrivalPoint) | 30 | PatchIndex: number = 1..6; MarkKind: string = "Scarecrow", "Keepsake_pip", "Keepsake_fern", "Keepsake_theo" or "Keepsake_mabel" | PatchCare (scarecrows), Errands (keepsakes), Test 4 | world-builder |
| Patch, PatchSlot, SeasonalDecor, FairNpc, FreePatchDecor, GrowerPumpkin, CountryMover, PrizeBed, FolkMark, CatMark and Drop 5's tags | as built | unchanged | unchanged | unchanged | unchanged | unchanged |

No tag under ServerStorage (the staged marks carry `SwapTags`). The Runtime scarecrows and the client pieces carry no tag.

## UI Brief

- **Global rules:** Scale sizing, targets of 44 px or more, text of 14 px or more at 844x390 and 667x375, no TextBox, no Offset on major elements, CoreUISafeInsets.
- **Ownership:** the experience-designer builds every Name below in build mode before the client hunks land (ActionBubble's `need` errors on a missing button); the luau-scripter wires them; the ui-designer polishes after review. ButtonFeel takes the new buttons.

| Job (priority for the phone) | Stable Names | Notes |
|---|---|---|
| Bubble buttons (A6's order) | `ActionGui.Bubble.Buttons.KeeperButton.{Portrait, Label, KeyHint, Glow}`, `.FixButton.{Icon, Label, TapsLabel, HoldRing, KeyHint, Glow}`, `.CompostButton.{Icon, Label, PriceLabel, KeyHint}` | 44 px or more; design widths in the handoff for ActionBubble's WIDTH; LayoutOrder Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6 |
| The pour gauge | `ActionGui.PourGauge.{Tube.{Fill, GoodBand, PerfectBand, FullMark}, Can, ResultLabel, GainLabel, Hint, PopScale}` | Visible false until a hold; a vertical tube about 0.07 x 0.30 of the view height (44 px wide at least), placed above the WaterButton every frame while holding so the thumb never covers it, kept under the HUD row and off the jump zone; bands fixed at 0.45-0.95 (Good) and 0.65-0.8125 (Perfect) of the tube; the fill rises linearly |
| Care leaves on the weight tag | `Templates.Pumpkin.Body.WeightTag.Paper.Details.Care.Leaf1..Leaf5.Fill` (ImageLabels, Fill's Size X = share), `.KeeperIcon`, `.CompostIcon` | Server-written (GardenService.updateTag); inside Details, so far tags stay weight-only; leaves are images (Leaf, LeafEmpty), no glyphs |
| The keeper pick and compost grades | `ActionGui.Picker.{Title, Cards.Card1..Card3.{Portrait, Title, Line, Price.{CoinIcon, Label}, Locked, KeyHint, Glow, PopScale}, CloseButton}` | A ClientState panel "Picker"; cards 64 px or more; bottom centre above the move zone; Card order = Content order (Heavy, Fine, Sheen / Garden, Worm, Prize); a locked grade shows Locked with CompostLocked |
| Trouble taps | the FixButton plus world taps on the drawn trouble | TapsLabel counts beetles down; HoldRing fills over 0.5 s for weeds; the first trouble's Glow once |
| The Today panel | `CardGui.Panel` (Drop 5's) gains `.Errands.{Title, Seat_pip, Seat_fern, Seat_theo, Seat_mabel}`, each seat `{Portrait, Giver, Ask, Progress.{Bar.Fill, Label}, Reward.{CoinIcon, Label}, Thanks.{Leaf, Label}, Refill, ShowMe (pip only), SwapButton (S5)}`, and `.CardHeader` over Drop 5's card | Errands first, the Fair Card below; the panel scrolls at 667x375 (inset None, as decision 16's flicker fix); CardTitle reads "Today"; seats 56 px or more tall; no countdowns |
| The errand chip | `HudGui.GoalChip` (unchanged GUI) | Kind "Errand": the giver's portrait, ChipText, a bar (Hud's bar kinds + "Errand"); a tap opens the Today panel at the errands |
| The satchel line | `SatchelGui.Satchel.Pages.RibbonsPage.FairCard.ErrandsLabel` | "Errands: 2 of 4 done today"; OpenButton opens Today |
| The stall's tool cards | `StallGui.Stall.Cards.ToolTemplate.{Portrait, NameLabel, EffectLabel, BuyButton.{Face, Price, Coin}, OwnedBadge, PopScale}` (Visible false); clones `Tool_scarecrow`, `Tool_covers` | After the crop cards in the sideways list (LayoutOrder 100+); hidden until PlayStage 2; dims when unaffordable (the seed cards' rule); OwnedBadge replaces the button |

## Script Modifications

CURRENTLY is today's mirror (2748546). Drop 5, 5.2 and build 2 move several of these first; see "How to read".

**GardenService**
- CURRENTLY: 2,091 lines; unchanged by Drop 5's blueprint.
- CHANGE:
  1. require CareRules and PatchPlay;
  2. `weightOf` → `CareRules.weightOf` (bit-identical for care 0, no Heavy);
  3. `isRipe` and `ripePct` use `CareRules.ripeValue` (Fine's value);
  4. the sale uses `CareRules.saleCoins`;
  5. `rollMutation(profile, ageSeconds, sheenLook?)` and `pickLook(festival, sheenLook?)` multiply the Sheen look's share by Keepers.SheenShare after SeasonService.lookMultiplier;
  6. onHarvest passes `CareRules.sheenLook(slot.plantedAt, index)` when slot.keeper is Sheen;
  7. onPlant and onHarvest set keeper, care and compost to 0 inside their existing updates;
  8. onWater takes seconds and cooldown from `_careRules.tapWater(player, profile, brass)` (default: today's);
  9. refreshSlots writes Keeper, Care, Compost, BabiesAt and PerfectGainLbs, and WaterGainLbs from the tap rule's seconds;
  10. updateTag writes the five leaves' shares, KeeperIcon and CompostIcon on change;
  11. `GardenService.setCareRules(rules)`, `GardenService.addHarvestListener(fn)` (called after the harvest group and publish, each in pcall, with { slot, cropId, cropIndex, lbs, keeper, care, compost, mutationId, plantedAt }) and `GardenService.ownsPass(player, key)`;
  12. checkConfig asserts the new Messages rows.
- READS: Balance.PatchPlay, Content.Keepers, SheenLooks.
- EDGE CASES:
  - with PatchCare absent or failed, the defaults keep today's water and stage 0;
  - a v5 profile with all zeros weighs and sells as today;
  - the guaranteed Golden ignores Sheen;
  - a listener error costs only that listener.
- INTERACTION: the weigh-off, the race, the records and the Index all receive lbs with care. Locals stay far under the 200 limit (+3).

**Main**
- CHANGE:
  - REQUIRED_REMOTES + 6 (+ Errand_Swap with S5);
  - RUNTIME_SUBFOLDERS + "Helpers";
  - requires and init ErrandService then PatchCare after Drop 5's services;
  - join and leave as in Service Architecture;
  - DevHooks ops `Play` (State <player>, Trouble <player> <slot> <troubleIndex>, Credit <player>) and `Errands` (State <player>, Refill <player>).
- EDGE CASES: a cut S5 removes Errand_Swap from the list and its Content row's `enabled`.

**Analytics**
- CHANGE: Custom + PourSplash, PourGood, PourPerfect, KeeperHeavy, KeeperFine, KeeperSheen, WeighSteady (counters), CareAtWeighIn (per mille), TroubleFixed (trouble index), ErrandDone (giver index), ErrandsOpened (counter), CompostDug (grade), ToolBought (tool index): 30 of 100.
- Economy SKUs Errand_<giver> (Gameplay Source x4), Compost_<id> (Gameplay Sink x3), Tool_<id> (Shop Sink x2): 81 of 100.

**PlayerSchema, PlayerData:** Player Data above (Drop 5.2); Drop 6 touches only PlayerData's header.

**Balance, Content, Portraits:** the rows in Config. Content's header names the Drop 6 rows.

**ClientState**
- CHANGE:
  - RemoteSet + 6;
  - Guis unchanged (ActionGui, CardGui exist);
  - sections "Play" (PlayStage, Tool_*, Errand*, Thanks_*, FolkKeepsake_*) and SHARED_EXACT + PatchPlayOpen;
  - SlotState + keeper, care, compost, babiesAt, perfectGain, troubleKind, troubleId, troubleUntil, troubleTaps;
  - getters `play()`, `errands()`, `canPour(slot)`, `canKeep(slot)`, `canFix(slot)`, `canCompost(slot, grade)`, `waterCooldown()` (120 while the pour is on, else Garden.WaterCooldownSeconds).
- EDGE CASES: a missing attribute reads 0 or false (closed).

**ActionBubble**
- CHANGE:
  - WIDTH and LABEL_COPY + the three buttons;
  - render's Pumpkin branch builds the applicable set and shows the first Bubble.MaxButtons of Bubble.PumpkinButtonOrder;
  - the `Buttons` hook;
  - renderRing uses `ClientState.waterCooldown()` and, with the pour on, the GainLabel shows PerfectGainLbs;
  - the WaterButton's InputBegan/InputEnded and the WaterPrompt's PromptTriggered / PromptTriggerEnded call `PourGauge.begin/release` while `PourGauge.active()` (else today's `water`);
  - the FixButton calls `Troubles.fix`, and Q/ButtonY bind while it shows;
  - Keeper and Compost call `Keepers.openPicker`;
  - the focus is held during a hold.
- EDGE CASES:
  - `need` errors on a missing button, so the GUI lands first (Build Order);
  - TriggerEnded's behaviour on a HoldDuration-0 prompt is proved in play, with a fallback of UserInputService.InputEnded for R/ButtonX while holding;
  - #75 (E only while the prompt's part is on screen) is inherited by R; the button always works.

**GoalPicker**
- CHANGE:
  - `GoalPicker.setErrandSource({ introduced, spotlightUntil, best, openPanel })` (FairCard's pattern; GoalPicker never requires Errands);
  - Goal.kind + "Errand"; candidates + the source's best (standing = GoalBase + GoalPerShare x share, 1.0 in the spotlight);
  - TIE_ORDER Ribbon 1, Prize 2, Plot 3, Errand 4, FairCard 5, Index 6;
  - isDone / doneView for Errand; `noteErrandDone(text)` (a "done" view after the moment, then re-pick); a tap opens the panel.
- EDGE CASES: no source means no Errand goal; sold 0 still shows FirstRibbon only.

**Hud**
- CHANGE: the bar kinds gain "Errand" (Drop 5 added "FairCard"). Nothing else.

**FolkTalk**
- CHANGE:
  - `FolkTalk.setAskSource(fn(folkId) -> string?)`: on a request (Say hello, E, a tap) whose speaker has an ask, the ask replaces the next pool line if not said in AskRepeatSeconds;
  - `FolkTalk.thank(folkId, key)`: a priority reaction line (the existing reaction path) within ThanksSayStuds.
- EDGE CASES: the 50-character card and every gap rule hold; a closed fair or Pumpkin Play gives no ask.

**PatchView**
- CHANGE: a WelcomeBack float for a covered slot waits for `Troubles.coverLifted(slot)` (or its auto-lift).
- EDGE CASES: no covers means the floats play as today.

**Stall**
- CHANGE:
  - clones ToolTemplate per Content.Tools row;
  - fires Shop_BuyTool(index) after the server's own rule (stage ≥ 2, not owned, coins);
  - Tool_<id> confirms; hidden below stage 2;
  - on open, Pip's ask through FairLife.say("Keeper", "KeeperAskCrop", { crop }) once per errand per session.

**Satchel**
- CHANGE: the gift pop also waits while `ClientState.openPanelName()` is "Picker" and while `PourGauge.holding()` (#73's spirit).

**RibbonsPage**
- CHANGE: the compact card's ErrandsLabel.

**Notify**
- CHANGE: rows 39-46 are routed to PourGauge (39), Troubles (40, 43), Keepers (41, 42), Errands (44, 45) and Stall (46). The KeepsakeNew notice uses the calm notice card.

**Sfx**
- CHANGE: GROUP_OF + the six keys (Ui: PourFill, PourPerfect, KeeperPick; World: TroubleShoo, TroubleFix, CompostDig).

**FairClient**
- CHANGE:
  - REMOTE_NAMES + 6; SHARED_NAMES + CareRules, ErrandRules; CLIENT_FX_FOLDERS + "PatchPlay";
  - requires and starts PourGauge, Troubles, Keepers, Errands after Drop 5's modules and before the yield registration (Notify last);
  - render steps + PourGauge, Troubles, Keepers before Hud;
  - second steps + Errands, Troubles, Keepers.

**FairCard (Drop 5's)**
- CHANGE: introDue adds "PlayStage == 0 or Thanks total ≥ 1" (A7).

**Unchanged:** ShopService, MonetizationService, ContestService, StageService, SeasonService, StandingsService, RateLimiter, ShopSecrets, Products, PumpkinLook, RibbonLadder, SeasonCalendar, FairLife, FairFolk, WeighIn, WeighQueue, Podium, ContestCard, CountrysideLife, GrowerBeds, Season, SeasonPage, Trail, Fx, LoadingScreen, CatRules, StallCat, and Drop 5's and build 2's modules except FairCard.

## Existing System Interactions

| System | How Pumpkin Play touches it | Edge cases |
|---|---|---|
| Growth, sale, ripeness (GardenService) | CareRules multipliers | care 0 and no Heavy equal v686 bit for bit (D29); a closed server never writes care |
| Water | the tap rule | before step 6 and when closed exactly today's; the ring counts the real cooldown |
| The weigh-in show (StageService, WeighIn) | the tag on the flying model shows leaves and the keeper icon | no code change |
| The weigh-off (ContestService) | entries in lbs with care | the growers' fixed weights are beaten sooner |
| The weekly race (SeasonService.onHarvest, StandingsService) | counts care, with passes and boosts (Aiden's OK) | WeekRaceNote unchanged and still true |
| The Prize Pumpkin (SeasonService, Season) | untouched | D13 re-run |
| Ribbons, Records, Index | in lbs with care | rungs reached sooner (small inflation) |
| Welcome back | growth floats as today; HelperCare after them | covers hold a slot's float until the lift |
| Drop 5's Fair Card | one Today panel; errands never punch; the card's intro waits for the first thank-you | PlayStage 0 keeps Drop 5's behaviour |
| Drop 5's rounds | troubles only in your patch | a round elsewhere spawns none |
| The moment lock | trouble arrivals, the Picker and the done line wait for busy() | a weigh-in's 6 s is inside a trouble's 75 s |
| ActionBubble offers | slots outrank providers (unchanged); ≤ 3 buttons in Pumpkin mode | Boost may wait behind Keeper and Fix |
| FolkTalk, FairLife | asks, thanks, the host's intro | the line gaps hold |
| Satchel gift pop | waits for the Picker and a hold | — |
| Analytics | 30 of 100 custom names; 81 of 100 SKUs | — |
| Build 2 | rebased on its mirror; keepsakes set shared ("folk_" ids); Mabel's ribbon on the post, build 2's medals on the rail; the HUD clarity drop lands first | no schema change in build 2 |

## The live switch: Balance.PatchPlay.LiveEnabled

- **Built behind it, false until release.** `PatchPlay.isOpen()` is true in Studio (unless DevSimulateLive) and on a live server only once LiveEnabled is true.
- **When closed:**
  - `PatchPlayOpen` false and PlayStage 0;
  - Garden_Water is today's;
  - every new remote refuses;
  - no seats open, no troubles spawn, no helper credit;
  - BabiesAt and PerfectGainLbs are 0;
  - no tool cards, no new buttons, no Errand goal;
  - weights use the saved care and keeper, all 0 before the release.
- **The flip to true is the release's last preflight write.** The reviewer reads it, then mirror and gate run, then the ready message goes out.
- **A press before the flip** ships the GUIs and marks with everything off. That is harmless: flip, and press again.
- **D34** proves the closed state.

## Scope cut

**MUST:**
- Drop 5.2 (schema v5, D27);
- PatchPlay (the switch); CareRules; PatchCare; ErrandService; ErrandRules;
- the GardenService, Main and Analytics changes;
- the pour with care leaves and Garden compost;
- keepers (all three, the Picker, babies);
- crow, beetle, weed and runner troubles, with the scarecrow (the stall's card, the Runtime model, the join credit);
- errands: 4 givers, the 9 rows, the intro, refills, asks and thanks, the Today panel and the chip;
- thank-yous and the **first** keepsake tier (Aiden's pick 3);
- the client modules and the modified list above.

**SHOULD** (cut last listed first; S1, the Prize pour, is out, waiting for next season):
- **S2** Worm and Prize compost. Garden stays; the rows go `enabled = false`.
- **S3** covers and the chill trouble.
- **S4** snails and the evening ties.
- **S5** the errand swap: Errand_Swap and the SwapButton are not built.
- **S6** the second keepsake tier at 20 thank-yous. Tier 1 is MUST.
- **S7** a loading-programme row "Your patch needs you" (one LoadingCards row with the "dates" rule, one picture).

Cut first: S7, then S6. The cut decision is Mon 16 Nov.

## Timeline and Build Order

Every Studio write chunk asserts GameId 10770294697 and PlaceId 94361761899405. Play sessions run one at a time under `ServerStorage.DevPlayLock`, at most 5 minutes each. No window scripts while Aiden is at the machine. Alt+P is Aiden's.

0. **Thu 22 Oct to Sun 1 Nov: paper and art only.** Studio holds 4.1.4, then Drop 4.2, then Drop 5.
   - this blueprint;
   - the experience-designer's picture board (gauge, leaves, babies, Picker, troubles, Today panel, stall cards, keepsakes) and its handoff;
   - the offline voxel models above (voxlib generators, d5-17 0/0/0, renders);
   - Meshy crow and snail (standing OK, spend reported);
   - the 28 portraits (GM);
   - luau-scripter's Drop 5.2 drafts (drafts/d52/PlayerSchema.luau, PlayerData.luau) and `drills/d27-save-v5.md`, reviewed on paper by luau-reviewer by Sun 1 Nov.
1. **Sun 1 to Fri 13 Nov: repo drafts, Studio untouched.**
   - luau-scripter drafts CareRules, ErrandRules, PatchPlay, PatchCare, ErrandService and the GardenService, Main and Analytics hunks (drafts/d6/), StyLua- and Selene-clean;
   - luau-reviewer reviews the server on paper by Fri 13 Nov;
   - the client modules are drafted against the handoff.
2. **Thu 5 Nov:** Drop 5's Alt+P.
3. **Fri 6 Nov, Drop 5.2 in Studio:**
   - D27 part 1 on Drop 5's verified live code;
   - the reviewed drafts written; D27 part 2;
   - mirror-gate (schema-guard v5 over v4); the reviewer's re-check;
   - preflight (scripts EQUAL except PlayerSchema and PlayerData); board line; ready message.
   - **Sat 7 Nov:** Aiden's Alt+P, restart, published-versions verified, schema-snapshot v5.
4. **Mon 9 to Fri 13 Nov:** Drop 4 build 2 owns Studio (deadline Fri 20 Nov).
5. **Sat 14 Nov (Studio free):**
   - world-builder: d6-01 baseline, then d6-90 stage (30 marks, Templates.Scarecrow, Assets.PatchPlay, Assets.Keepsakes, the WeightTag's slots), proofs, round trip;
   - experience-designer, build mode: every UI Brief Name and the WeightTag pieces;
   - luau-scripter: the reviewed server drafts written behind LiveEnabled false; mirror + gate.
6. **Sun 15 Nov:**
   - drills D28-D33's server parts;
   - luau-scripter: the client modules and the modified list; cross-check of the 7 literal FireServer sites.
7. **Mon 16 Nov:**
   - the cut decision (S2-S7 by readiness);
   - luau-reviewer's client lens until PASS;
   - ui-designer finisher.
8. **Tue 17 Nov:** roblox-playtester 8/8; drills client parts and re-runs; the walkthrough; blind play.
9. **Wed 18 Nov:** fresh eyes; the look pass; the board from real captures.
10. **Thu 19 Nov:**
    - clean-up and preflight: no Dev* (DevSeasonClock, DevTroubleAuto, DevSimulateLive), helpers removed, d6-90 state recorded, no PourTest in the place file;
    - **the last write `PatchPlay.LiveEnabled = true`**, read by the reviewer, then mirror and gate;
    - the ready message.
11. **Fri 20 Nov:** Aiden's Alt+P (latest Tue 24 Nov); restart; live checks; d6-90 finalize after it is verified live.
- **Fallback:** if build 2 runs to its deadline, Drop 6 moves to Tue 1 Dec and opens the Frost Fair. Drop 5.2 is not moved.

## Part Budget

| Line | Today (209b) | After Drop 5's stage B (plan) | Drop 6 | Line (cap) | Notes |
|---|---|---|---|---|---|
| Map | 844 | about 885: 883 planned + 4 PatchHedge caps − 3 parked cat + 1 guard; ≤ 890 with Drop 5's guard reserve | +0 | 900 | the 30 marks are Attachments; build 2's own pieces are budgeted by build 2 inside the same line |
| Patches folder | 273 | 273 | +0 | 274 | — |
| Runtime, server | ≤ 222 | ≤ 227 (Drop 5's mystery pumpkin) | +18 at most (6 scarecrows x 3 unions) | — | only for present owners with a scarecrow |
| Client-local | measured about 120 (4.1's 112 + Marmalade's 8 unions) | + 85 at Drop 5's caps | + 62 at caps: babies 15 (5 slots x 3), troubles 18 (own 2 x 3 + others 4 x 3), covers 5, keepsakes 24 (6 patches x 4) | 290 (unchanged) | 120 + 85 + 62 = 267 at every cap at once; Test 7 measures the busiest real scene ≤ 290 |
| Per-frame movers | 4.1's 32 | ≤ 86 | + 6 (drawn troubles) | ≤ 92 | one BulkMoveTo per module per frame |
| Templates, Assets, Drop6Stage | not counted | — | — | — | as before |

Total 885 of the 900 Map line, with a reserve of 15. Map plus client-local line is 1,175, under 1,200.

## Analytics: measuring memo 11's targets

| Target (memo 11) | Measured by | Line (target or watch) | Read where |
|---|---|---|---|
| Perfect-pour share | PourSplash, PourGood, PourPerfect counters (PatchCare) | watch 25-60%: over 80% means the band is too easy, under 15% too hard; one Balance row moves it | Creator Hub custom events, 7 days from release |
| Care at the weigh-in | CareAtWeighIn (per mille, every weigh from stage 2) | watch: median 100-250 on kept pumpkins | same |
| The keeper split | KeeperHeavy, KeeperFine, KeeperSheen counters; WeighSteady | **none above 70%** (memo 11); WeighSteady under 10% of weighs from stage 2 | same |
| Errands per player-day | ErrandDone (count / DAU); ErrandsOpened (intro reach) | watch: ≥ 2 a player-day; intro reach ≥ 60% of new players | same |
| D1 retention | Creator Hub Retention (D1 cohort of the release day and the week after) | **≥ 15%** (memo 11; median D1 10.3%) | Creator Hub, read-only in Aiden's Chrome as the Drop 4 baseline was |
| Median session | Creator Hub Engagement (session time) | **≥ 12 min** (median 9.8) | same |
| Coins (inflation x1.4-1.9) | Economy SKUs Errand_*, Compost_*, Tool_* with the existing Sale_ and Seed_ | watch: errand sources ≤ 15% of all coin sources; compost and tools ≥ 5% of sinks | Creator Hub Economy |

The GM records the 7-day read in the release record; every lever is a Balance row.

## PLAY-TEST WALKTHROUGH

Goal: as a returning player on the day Pumpkin Play opens, see the errands arrive, plant a Jarrahdale, pick a Heavy keeper, pour it Perfect, shoo a crow, boost it ripe and weigh it, so that Theo's, Fern's and Mabel's first errands are done and thanked.

Proof: `Players.<name>` attributes `Thanks_theo` = 1, `Thanks_fern` = 1 and `Thanks_mabel` = 1 (all written by ErrandService)
       expected within 5 seconds of the weigh's result. Before the weigh, `Workspace.Map.Patches.Patch1.Slot1` reads `Keeper` = 1 and `Care` = 30 (GardenService). Backup: leaderstats Coins up by at least 1,420 (100 + 200 + 1,120) plus the sale. Read with execute_luau, datamodel_type "Server".

Day 20777's Theo row asks for a Sheen ((20777 % 3) + 1 = 3), and Fern's refill is fern_shoo (need 2). So the Heavy weigh and the single shoo cannot finish a second errand, and the three counts stay exactly 1.

Prep (Game Master, Edit; everything removed at clean-up):
- ServerStorage `DevSeasonClock` = 1795199400 (Fri 20 Nov 2026 18:30 UTC: the encore week, UTC day 20777, no fair evening until 19:07:30);
- ServerStorage `DevTroubleAuto` = false (no natural troubles; DevHooks spawns one);
- Memory mode; **no** DevSimulateLive;
- `DevSeedJson` = `{"tutorialStep":6,"coins":5000,"growTokens":3,"goldenDone":true,"seeds":{"jarrahdale":1},"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":6000}}`. Six harvests meet IntroFallbackHarvests, so the seats open at join. goldenDone keeps the guaranteed Golden out. Mabel's target is max(60, 0.9 x 320) = 280, reward 1,120;
- helpers installed; RenderStepped > 0 checked before play.

Controls:
- E: ActionPrompt (plant, weigh).
- R: WaterPrompt (pour; held).
- F: BoostPrompt (Instant Grow).
- Q: the FixButton's key.
- 1/2/3: Picker cards.
- Buttons by path:
  - `PlayerGui.ActionGui.Bubble.Buttons.KeeperButton`, `.FixButton`, `.WaterButton`;
  - `PlayerGui.ActionGui.Picker.Cards.Card1`, `PlayerGui.ActionGui.Picker.CloseButton`;
  - `PlayerGui.HudGui.GoalChip` (opens Today), `PlayerGui.CardGui.Panel.CloseButton`.
- Pour transport (Studio only, Client): `Workspace.ClientFx.PatchPlay.PourTest:Fire("hold", 1.17, 1)` calls the same begin and release as the WaterButton. The MCP cannot hold a key for a timed 1.17 s, so this is the documented transport; report each use.
- character_navigation at speed 1; Patch 1 is reached from the east via (−3, 1, −40) (decision 51).

Hazards per zone: Workspace.Map.Patches: none. All other zones: none. People never collide.

Steps:
1. Start play; spawn at `Workspace.Map.Hub.SpawnLocation`, placed at `Workspace.Map.Patches.Patch1.Gate.ArrivalPoint`. Within 10 s expect (Server):
   - ReplicatedStorage `PatchPlayOpen` true;
   - Player `PlayStage` 2;
   - `ErrandRow_fern` 2, `ErrandRow_theo` 7, `ErrandRow_mabel` 9, `ErrandRow_pip` 1;
   - `ErrandTarget_mabel` 280, `ErrandReward_mabel` 1120;
   - every `Thanks_*` 0.
2. Stand idle 4 s within 40 studs of the ArrivalPoint. Within 20 s expect `Workspace.Map.Hub.People.Host` LastLineKey "HostErrands" and `PlayerGui.HudGui.GoalChip` GoalKind "Errand".
3. Navigate to `Workspace.Map.Patches.Patch1.Slot1.PromptAnchor`; expect `ActionGui.Bubble` Mode "EmptyPlot". Press E. Expect Slot1 `Crop` "jarrahdale", `Keeper` 0, `BabiesAt` > 0.
4. Wait 9 s. Expect `Workspace.ClientFx.PatchPlay` Babies ≥ 3 and the Bubble `Buttons` hook starting "Keeper". Click `PlayerGui.ActionGui.Bubble.Buttons.KeeperButton`; expect `ActionGui.Picker` Visible, PickerKind "Keeper". Click `PlayerGui.ActionGui.Picker.Cards.Card1`. Within 2 s expect:
   - Slot1 `Keeper` 1;
   - `Thanks_theo` 1;
   - `ErrandRow_theo` 8 (refilled at once);
   - `PlayStage` 3.
5. Transport: `PourTest:Fire("hold", 1.17, 1)`. Within 2 s expect:
   - `ActionGui.PourGauge` PourTier 3;
   - Slot1 `Care` 10 and `WaterReadyAt` about now + 120;
   - `Thanks_fern` 1;
   - `ErrandRow_fern` 4.
6. GM (Server): DevHooks `Play Trouble <name> 1 1`. Expect Slot1 `TroubleKind` 1, `TroubleTaps` 1, and `Buttons` containing "Fix". Click `PlayerGui.ActionGui.Bubble.Buttons.FixButton`. Within 2 s expect:
   - Slot1 `TroubleKind` 0, `Care` 30;
   - `ErrandProgress_fern` 1.
7. Press F three times, at least 0.5 s apart. Expect:
   - Slot1 `InstantGrows` 3;
   - `WeightLbs` ≥ 280 (about 890: 55 x sqrt(187) x 1.03 x 1.15);
   - `Ripe` true.
8. Press E (Weigh). After the weigh-in, within 5 s of the Harvest row expect **`Thanks_mabel` 1, `Thanks_theo` 1, `Thanks_fern` 1**, and leaderstats Coins up by ≥ 1,420 plus the sale (about 17,800).

Abort if:
- `PatchPlayOpen` is false or `PlayStage` is not 2 within 20 s of spawn (the switch or the seed is wrong);
- `BabiesAt` stays 0 or no babies are drawn 10 s after planting;
- the transport gives no PourResult within 3 s;
- `Care` is not 30 after step 6;
- any `Thanks_*` rises by more than 1 for one errand (a double pay);
- any error from Main, a Service, FairClient or a Client module.

**BLIND PLAY goal** (no instructions, real input only, 10 minutes or 30 rounds, a fresh profile, DevSeasonClock in the encore week):
- Pass:
  - Drop 3's gates (TutorialStep ≥ 5, PumpkinsSold ≥ 1, found through the world);
  - and one of: a Good or Perfect pour (`ActionGui.PourGauge` PourTier ≥ 2), a keeper picked (`Keeper` > 0 on an own slot), or an errand done (`Thanks_*` ≥ 1), with no transport.
- Informational: whether it noticed the gauge, the leaves, the Today panel or a trouble.

**Fresh eyes.** The 18-frame first 5 minutes, plus 10 Pumpkin Play frames:
1. the errands' intro (host and chip);
2. babies with the KeeperButton;
3. the Picker;
4. the gauge mid-hold over the gold;
5. a Perfect result with a leaf filling;
6. a crow with the FixButton;
7. the Today panel;
8. an errand's thank-you (done line and line card);
9. the stall's tool cards;
10. lifted covers with the welcome-back float.

Added questions: "What do the leaves on the tag mean?", "What would you do next?", "Does anything look like gambling or betting?", "Does the crow or the scarecrow look scary?". Pass: the loop and the next goal are never unclear, the chip does not churn, and no frame reads as gambling or fear.

## Playtester manifest deltas

| Test | Must now find |
|---|---|
| Test 1, structure | Drop 5's and build 2's scripts + 9 at the paths above (ServerScriptService.Services.PatchPlay, PatchCare, ErrandService; ReplicatedStorage.Shared.CareRules, ErrandRules; Client.PourGauge, Troubles, Keepers, Errands); 21 RemoteEvents (22 with S5); ActionGui.Bubble.Buttons + KeeperButton, FixButton, CompostButton; ActionGui.PourGauge and Picker; CardGui.Panel.Errands with four seats; StallGui.Stall.Cards.ToolTemplate; ServerStorage.Templates.Scarecrow (3 unions); WeightTag Care.Leaf1..5, KeeperIcon, CompostIcon; ReplicatedStorage.Assets.PatchPlay and Keepsakes; Workspace.Runtime.Helpers; 1 SpawnLocation |
| Test 2, substance | `--!strict`; byte-identical to the base mirror except the modified list; PlayerSchema = Drop 5.2's v5 bytes (MIGRATIONS[1..4]); one ProcessReceipt; every DataStore write pcall'd; CareRules and ErrandRules touch no Instance and read no clock; every new handler starts RateLimiter → types → range → PatchIndex/canWrite → isOpen and stage → state → reach; no price, amount, position or reward name read from a client payload; no pass, product or token read in PatchCare except `ownsPass(player, "BrassCan")` for seconds; nothing writes care on the Prize |
| Test 3, remotes | 21 (22); a handler for every C→S remote; 7 new literal FireServer sites; Garden_Water still fired by ActionBubble; Ui_Notify rows 1-46 with the layouts on both sides; no string on rows 39-46 |
| Test 4, world | 30 PatchPlayMarks with PatchIndex and MarkKind (5 per patch) at the World Layout positions ± 1 stud, each footprint clear by the rules; the scarecrow at its mark facing out, 8 tall, in the weigh-in capture for Patches 3 and 6; #92: the arrival frames of Patch 1 and Patch 4 with babies and covers drawn before LoadingPhase "Done" or absent for 3 s after; the d6-90 round trip EQUAL; per-folder counts against the Part Budget (Map ≤ 900, Patches ≤ 274) |
| Test 5, UI | the UI Brief Names; every new button and card ≥ 44 px (Picker cards ≥ 64) at 844x390 and 667x375; text ≥ 14 px; the gauge above the thumb, under the HUD row, clear of the jump zone; the Picker clear of the move zone; the Today panel scrolls at 667x375 with no flicker; no TextBox; no gambling look (no wheel, reel, needle or odds); the Bubble's `Buttons` never longer than 3; Boost shown whenever today's rule holds and fewer than three higher buttons apply |
| Test 6, tags and config | PatchPlayMark 30; every new Balance key present and read; Keepers 3, SheenLooks 3, Composts 3, Troubles 6, Tools 2, Givers 4, ErrandKinds 9, ErrandCropTiers 6, FolkKeepsakes 8, Messages 46; every filled ask and chip line ≤ 50 / 29 characters at the longest crop and 99,999 lbs; the 28 portraits preload Success; every new Audio id verified in content/assets.json; `PatchPlay.LiveEnabled` false during the build |
| Test 7, performance | the busiest real scene (Patch 6 owner with 5 unpicked plantings, 2 troubles, 4 drawn others, covers and six patches' keepsakes, during a 6-boat regatta with kites and parades) measures client-local ≤ 290 and per-frame movers ≤ 92; server Heartbeat ≤ 20 ms with six players in their patches and the spawner on; continuous emitters ≤ 60/s; PointLights 18; Map ≤ 900 |
| Test 8, boot | clean boots at the walkthrough's clock and at Mon 30 Nov 12:00 (season closed; intro by harvests ≥ 3); within 2 s PatchPlayOpen and PlayStage; **D34** with DevSimulateLive: PatchPlayOpen false, PlayStage 0, Garden_Water today's, every new remote refused, no seats, troubles or babies, nothing granted |

## Drills (drills-d6.md; Studio play; the GM and luau-scripter)

- **D27, the v5 save** (drills/d27-save-v5.md, D17's shape).
  - *Part 1, on Drop 5's live code:*
    - capture a v4 profile written by Drop 5's code path (Store mode, tag d27: a planted Prize, a punched card, a pennant, a best, keepsakes) as `drills/fixtures/d27-v4-profile.json`;
    - store P5 (exactly what 5.2 will write for this player) raw and rejoin: "Unsaved", Newer, SaveNow refused, a receipt waits, the store untouched.
  - *Part 2, on 5.2:*
    - the fixture migrates once with every v4 field equal and the v5 defaults (each slot's keeper, care and compost 0; errands zeros; favours {}; tools {}; careNightDay 0); SaveNow saved;
    - the next load does not migrate;
    - P5 loads and the waiting receipt pays once;
    - the d17, d12 and d10 fixtures reach v5 in one load;
    - a raw v6 is Newer and never written;
    - the hunk probes (tools as a set, favours as a whole map, errands nested, slots' new fields, the dev seed's errands one level deep);
    - mirror-gate S2/S3 clean.
  - A "Re-running D27" subsection uses fresh tags (d27b, d27bn, d27bm).
- **D28, the pour:**
  - CareRules.pourTier at 0.655 / 0.657 / 0.975 / 0.977 / 1.363 / 1.365 / 1.583 / 1.585 / 1.8;
  - 20 transport holds at 1.17 s with a constant 200-ms delay and with ±80-ms jitter on each event: all Perfect;
  - a tap is a Splash; an end without a start does nothing; a start older than 3 s does nothing;
  - the cooldown is 120; the Brass Can doubles seconds and never care;
  - the care cap holds at 500;
  - TutorialStep 5 and a closed server give today's water exactly (+60/60, Brass +120).
- **D29, care and keepers:**
  - 200 random slots with care 0 and keeper 0 or 2 weigh exactly the v686 formula;
  - Heavy x1.15 weight, Fine x1.30 sale; ripeness by value;
  - Sheen: `Season Roll 100000` with a Sheen look shows that look's share x3 ± 1% and the any-look chance unchanged;
  - keeper, care and compost are 0 after a plant and a harvest; the pick is refused before 8 s and on a picked slot.
- **D30, troubles:**
  - spawns only in-patch, not idle, no show, stage 3, ≤ 2 at once, first after 90 s, then 45-90 s;
  - expiry at 75 s with nothing lost;
  - fixes: reach 16, beetles 3 taps, +120 s and +20;
  - the snail only under the Harvest Moon, the chill only in First Frost with covers;
  - none when closed.
- **D31, helpers and tools:**
  - Shop_BuyTool price, once, stage 2; refused when owned, poor or closed;
  - the scarecrow at the mark, gone at leave;
  - the join credit once per UTC day, only on plantings before today's 00:00, +20 per helper, cap 500;
  - HelperCare rows.
- **D32, errands:**
  - the intro in and out of season and the fallback; the four intro rows;
  - each kind's completion (Perfect only for Fern's pours; a kind match for fixes; keeper and crop for Theo; crop for Pip; lbs ≥ target for Mabel);
  - repeat events and a rejoin pay nothing more;
  - the quick refill, then the next-day refill across 23:59:59 / 00:00:01 on the season clock;
  - keepsakes at 5 and 20 in the same update as the coins;
  - the swap once a day (S5);
  - an unwritable profile records nothing; coins, seat, favours and keepsake in one update (PeekStore after one SaveNow).
- **D33, compost:** unlocks by best (250, 1,000); price max(min, floor(seed x share)); once per planting; coins checked; Good 6/8/12 and Perfect 15/20/30; reset at harvest.
- **D34, the closed switch:** Test 8's list.
- **Re-runs:** D1, D4 and D5 (receipts on v5), D7 (ribbons with care), D9 (signs and welcome back), D11 (a contest round with care lbs), D13 (the Prize unchanged), D18 (card rules), D25 (fair closed).

## Risk Areas

- **[HIGH] Schedule.** An L package gets six Studio days (Sat 14-Thu 19 Nov). Mitigation: every server module drafted and reviewed on paper during build 2's window; the GUI built first; the Mon 16 Nov cut; S2-S7 as rows; the Tue 24 Nov latest date; the Tue 1 Dec fallback.
- **[HIGH] A build in progress gets published.** Aiden has pressed early four times. Mitigation: Drop 5.2 ships the schema first; `PatchPlay.LiveEnabled` false until the last write; the GM reads published-versions daily.
- **[MEDIUM] Another irreversible save step (5.2).** Mitigation: D27 on both builds; the ask says it plainly; restart servers after Alt+P; the undo is Private plus a roll-forward.
- **[MEDIUM] Inflation, x1.4-1.9 for engaged players.** Mitigation: the 50% cap; new sinks; every number a row; the Analytics watch lines; economy-designer review when Phase 3 brings it.
- **[MEDIUM] Phone timing.** Mitigation: the 0.26-s gold plus 0.064 grace each side, measured by arrival gaps; D28's jitter script; GraceSeconds is one row.
- **[MEDIUM] A crowded bubble and chip.** Mitigation: at most three buttons; one intro at a time; Errand standing below a typical Ribbon; fresh eyes. Boost can wait behind Keeper and Fix, which Test 5 checks.
- **[MEDIUM] Troubles read as horror** (crow and scarecrow lean horror in Roblox search). Mitigation: cheerful art reviewed on the board; no night, no flocks, no dark eyes; fresh eyes asks.
- **[MEDIUM] Weight formula drift.** Mitigation: CareRules returns today's exact expression for care 0 and no Heavy; D29 compares 200 slots.
- **[MEDIUM] Hunks moved by Drop 5 and build 2.** Mitigation: re-anchor on build 2's mirror at the start; drafts are diffs against named functions, not line numbers.
- **[LOW] A one-time windfall at release.** A Heavy pick on pre-release giants adds 15% at once, in the encore race too; everyone gets the same offer. Accepted.
- **[LOW] TriggerEnded on a HoldDuration-0 prompt.** Mitigation: proved in play, with the InputEnded fallback.
- **[LOW] Unheard audio.** Mitigation: silent without a take, never id 0; Aiden's ear in his playtest.
- **[LOW] #92 (late fill-in).** Mitigation: background preloads, client pieces only, Test 4's frames.
- **[LOW] Pip asks for a crop not stocked this window.** No deadline; Pip's seat shows the stall trail; tiers cap the price.
- **[LOW] Exploits.** A scripted Perfect pour equals a skilled player; care is capped; troubles and errands are server-made; a scripted fixer gets at most about one trouble a minute in the patch. Every remote is rate-limited and index-only.
- **[LOW] Mabel's ribbon is confused with build 2's medals or the rosettes (#41).** Mitigation: on the post, not the rail, in Mabel's colour with a pumpkin charm; a one-row swap to a brass scale weight if fresh eyes confuses it.

## Mobile Checklist

- [x] **Every action has a touch path:** hold the WaterButton; KeeperButton → Picker cards; FixButton (tap, or hold for weeds) or a tap on the trouble; CompostButton → Picker; the chip → Today; stall tool cards; covers lift by tap. Nothing needs a key.
- [x] **UI is Scale-based, with 44 px targets** (Picker cards 64) and 14 px text at 844x390 and 667x375. The gauge rides above the thumb, never under the move or jump zone.
- [x] **Parts are under budget:** Map 885 of 900 (+0); client-local 267 at every cap against the 290 line; Runtime +18.

## Proposals for Aiden's review (not gates)

1. Mabel's keepsakes hang on your gate post (prize ribbon, then champion ribbon), apart from build 2's medals on the rail.
2. The pour works from the bubble's Water button, R and the gamepad's X. The memo's "hold on your own pumpkin" is dropped as too fiddly on phones.
3. Others see your troubles, scarecrow, leaves, keeper icon and keepsakes, but not your can's pour.
4. The bubble's order: Keeper, Fix, Weigh, Water, Boost, Compost, three at a time.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 5.2, the save update (schema v5: PlayerSchema and PlayerData's field lists only; nothing on screen changes). Once it is reviewed, drilled (D27) and preflighted, press Alt+P in the Heavyweight Harvest Studio session around Sat 7 Nov, use Restart servers for updates, then say 'published'. Know before you press: saves become version 5, so Drop 5 and older builds can only show them read-only (nothing saves, purchases wait); the undo is the Audience switch to Private plus a roll-forward fix, not a Version History restore.", "since": "2026-10-22" }
- { "gate": "live_publish", "ask": "Drop 6, Pumpkin Play: once every gate passes (reviewer, mirror-gate, playtester 8/8, drills D28-D34 plus the re-runs, walkthrough, blind play, fresh eyes) and the ready message has come, review its board and press Alt+P (target Fri 20 Nov, latest Tue 24 Nov), then Restart servers for updates. Pumpkin Play stays off on live servers until the Game Master's last preflight write turns it on, so an early press is harmless; Drop 6 changes no saved shape, so restoring Drop 5.2's version is a clean undo.", "since": "2026-10-22" }

The design raises no new gate:
- the money change is covered by Aiden's OK of 2026-10-22;
- every price is a memo 4.3 coin default he approved;
- there is no new descriptor;
- Meshy (crow, snail, about 10-20 credits) stays within his standing OK, with every spend reported;
- no Studio UI action is needed.

Sources (originality re-runs, 2026-10-22):
- [Roblox omni-search: "grow giant pumpkin watering"](https://apis.roblox.com/search-api/omni-search?searchQuery=grow%20giant%20pumpkin%20watering&sessionId=1&pageType=all)
- [Roblox omni-search: "crop care errands"](https://apis.roblox.com/search-api/omni-search?searchQuery=crop%20care%20errands&sessionId=1&pageType=all)
- [Roblox omni-search: "pick one fruit per vine"](https://apis.roblox.com/search-api/omni-search?searchQuery=pick%20one%20fruit%20per%20vine&sessionId=1&pageType=all)
- memo 208's 15 queries and Grow a Garden gear sources (reports/v2/208, Sources)

Files this document was built from (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\):
- T-Interactive\games\giant-pumpkin\reports\v2\208-roblox-architect-pumpkin-play-ideas.md, 185-roblox-architect-drop5-rebase.md
- T-Interactive\games\giant-pumpkin\architecture.md, architecture-v2.md, architecture-v2-drop3.md (B3 patch frame), architecture-v2-drop4.md (build 2), architecture-v2-drop5.md (decisions 1-65), architecture-v2-layout.md (Part Budget)
- T-Interactive\games\giant-pumpkin\state.json (v2.pumpkin_play, drop4_1_4, drop5), buglist.md, foreman.json, releases\.schema-snapshot.json, drills\d17-save-v4.md
- T-Interactive\games\giant-pumpkin\drafts\d42\PlayerSchema.luau, PlayerData.luau
- T-Interactive\games\giant-pumpkin\src-mirror\ (GardenService, PlayerData, ShopService, Main, Analytics, RateLimiter, Balance, Content, PumpkinLook, ActionBubble, ClientState, GoalPicker, PatchView, Stall, FolkTalk, FairLife, Season, Hud; .mirror-manifest.json)
- T-Interactive\pipeline\lib\gates\schema-guard.mjs; T-Interactive\shared-assets\voxel\README.md and models\giant-pumpkin\concepts\Scarecrow.json
- .claude\agents\luau-notes.md; T-Interactive\kits\README.md; T-Interactive\docs\policies\kit-hazards.md, audience-gate.md

ARCHITECTURE COMPLETE

