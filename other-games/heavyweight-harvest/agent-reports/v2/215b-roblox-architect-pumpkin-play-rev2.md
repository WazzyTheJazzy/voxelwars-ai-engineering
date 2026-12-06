# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v723 = Drop 4.1.4), Drop 6 "Pumpkin Play", step 2: the architecture, revision 2 (report 215b) | Studio: not provided (no Studio call made) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/215b-roblox-architect-pumpkin-play-rev2.md (I have no Write tool, so the GM files this verbatim)
Architecture: reports/v2/215 (revision 1); board report 216 (13 issues); spec 216-experience-spec-pumpkin-play.md (10 differences, 7 open questions); art/board-pumpkin-play/index.html ("Notes for the builders"); memo reports/v2/208; architecture-v2-drop5.md GM decisions 59-73; src-mirror/ at 2748546 (live v723); drafts/d42/ | Task: TYPE C revision 2. One complete blueprint that folds into revision 1 Aiden's answers to the board ("1 yes / 2 yes / 3 yes / 4 you pick the best choice", 2026-10-22; for 4, the GM picked the LayoutOrder), board 216's 13 issues, and the spec's 7 open questions and 10 differences. Everything else is carried.
Kits: none | Content label target: Minimal
Task type: C-HYBRID | Genre: a growing game at a country fair (grow the heaviest pumpkin and win the weigh-off), voxel art, 6-player servers, the Prize Pumpkin Season (as in revision 1; this prompt has no Genre line, and TYPE C does not need one)
Feature: Pumpkin Play (Drop 6), revision 2. Drop 5.2, "the save update" (schema v5), ships alone first.
HOOK: Your giant needs you while it grows: pick its keeper on the vine, pour it just right, shoo the crows, and grow what the fair folk ask for.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle 215 (revision 1: memo 208's 15 Roblox omni-search queries plus 3 re-runs, online, 2026-10-22). Revision 2 changes no loop, metadata or place structure.
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 885 (hard limit 1200; actual before this cycle 844)

## Changes from revision 1

- **C1 (answer 1, final).** Mabel's keepsakes hang on the outer face of the gate's left post, as you face the gate from the walk. In the patch frame that is (+6.5, 10, −0.1) for every patch.
  - The north row keeps revision 1's west post. The south row moves from the west post to the east post (gx + 6.5).
  - The centre rises from y 9 to y 10, so the tier-2 ribbon keeps 1 stud clear of the LanternPost beside the post.
  - The brass-weight fallback is struck.
- **C2 (answer 2, final).** The pour uses only the Water button, R and ButtonX. There is no hold on the pumpkin and no pour from a world tap. Revision 1 already had this; it is now final.
- **C3 (answer 3, final).** Others see your troubles, scarecrow, leaves, keeper icon, compost sack and keepsakes. They never see your can, tube, babies, covers or Picker. Revision 1 already had this; it is now final.
- **C4 (answer 4, the GM's pick; board #1; spec D3).** There is one left-to-right order, the LayoutOrder: Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6. Weigh stays at the right end. Proposal 4's order is struck from A6, the UI Brief, the answers section, the walkthrough and the drills.
- **C5 (board #1).** Three clarifications so the bubble reads one way:
  - `Balance.Bubble.PumpkinButtonOrder` is renamed `PumpkinButtonPriority`. It picks which three buttons show, never where they stand.
  - The Bubble's `Buttons` hook lists the shown buttons left to right.
  - A6 now states exactly when Boost and Water wait. Revision 1 missed the case of a trouble on a ripe pumpkin.
- **C6 (board #2; spec D1).** The tube stands beside the held pumpkin, on the side away from the bubble. When that side meets the thumbstick zone, it stands between the pumpkin and the bubble.
  - It stays under the HUD row, off the jump zone, and never over the bubble.
  - One change from the board: its top is level with the pumpkin's top instead of centred on it, so it never covers the tag's leaves.
  - ActionBubble places it, because ActionBubble owns the zone model. New hook `TubeSide`; new row `PatchPlay.Gauge.GapPx`.
  - UserInputService.InputEnded, for the input that began the hold, also ends the hold.
- **C7 (board #3; spec D2).** `Keepers.BabyAnglesDegrees` = {40, 0, −40}. Heavy now stands on the player's left, matching card 1 and key 1.
- **C8 (board #4; spec Q5, D7).** Pip asks on the walk-up, through FairLife's existing new-visit beat within Npc.WaveStuds (20).
  - He asks once per errand per session, instead of his hello.
  - A PipBadge with his face sits on the asked seed's stall card.
  - Revision 1's ask at stall open is struck.
- **C9 (board #5; spec Q3).** A thank-you that cannot be said at completion waits. Fern, Theo or Mabel say it at their next notice of you; Pip says it at your next walk-up. Each says it once, and it lives in session memory only.
- **C10 (board #6; spec D4).** The weight tag becomes 180 x 84 with three rows: the weight; the keeper, leaves and compost; and the ripe badge or grow bar.
  - The paper is 150 wide, and the tag grows upward.
  - With the care row hidden, it looks exactly like today's tag.
- **C11 (board #7; spec Q7, D4).** PatchView draws the care row per viewer:
  - your planted pumpkins show leaves from PlayStage 1;
  - another player's pumpkin shows leaves only once it has care;
  - the keeper and compost icons show for everyone;
  - no care row shows on a closed server;
  - a covered pumpkin's tag waits under its quilt until the lift, and a quilt also lifts at any action on its slot.

  The names become `Details.CareRow.{KeeperIcon, Leaves.Leaf1..Leaf5.Fill, CompostIcon}`.
- **C12 (board #8; spec D5).** The goal chip is 300 px wide at 844x390 for every kind, not only Errand.
  - Taken with this one change: a width per kind would re-centre the HUD row every time the chip changes kind.
  - Alternative, if Test 5 finds the row too wide at 667x375: 300 px for the Errand kind only, written by Hud.
- **C13 (board #9; spec D6).** Today's thank-you mark is a heart: `Seat_<id>.Thanks.Heart`, with a new Heart portrait (29 portraits).
- **C14 (board #10; spec Q6, D8).** Theo's and Pip's keepsake marks swap: Theo to (gx − 15, ∓83), Pip to (gx − 15.5, ∓91).
  - Pip's mark sits half a stud west so his crate keeps 1 stud from the scarecrow.
  - The builder also proves the yard's sightlines from the walk.
- **C15 (board #11; spec Q2).** Your own troubles get a quiet arrival cue:
  - TroubleArriveCrow, the shoo's flutter at about a third of its volume;
  - TroubleArrive, a soft leaf rustle.

  Aiden's ear decides in his playtest; this is folded into the Drop 6 ask.
- **C16 (board #12; spec Q4).** CareFirst shows at the first care gain of a session (a Good or Perfect pour, or a helper credit) while you have no thank-you yet, and never during a moment.
  - Taken with this one change: "once" means once per session until your first thank-you, because v5 has no seen-flag and Drop 6 adds none.
- **C17 (board #13; spec D9).** The evening visit uses a best of 1,160 lbs, so Mabel asks for 1,040 and pays 4,160.
  - The visit digs Worm compost into the fresh Fine Jarrahdale right after the pick, while it still grows.
  - Garden_Compost's server check gains "not ripe", matching the button.
- **C18 (board #13).** The walkthrough's best is also 1,160, so it plants a Peanut Pumpkin and digs Garden compost before the pour.
  - A Jarrahdale tops out near 897 lbs on three boosts (MaxInstantGrowsPerPlanting 3), short of Mabel's 1,040.
  - The proof is unchanged: Thanks_theo, Thanks_fern and Thanks_mabel each reach 1.
- **C19 (revision 2 check, for board #13's proof).** The event that finishes a seat never counts toward the errand that refills that seat. In the walkthrough, Mabel's refill asks for 1,090 lbs, under the 1,220-lb weigh, and stays open.
- **C20 (spec 3.3, 3.4).** The KeeperButton glows until your first pick ever, that is while Thanks_theo is 0.
  - Intro rows now refuse Errand_Swap, so the first pick always completes Theo's intro.
  - The FixButton glows on the first trouble of each session.
- **C21 (spec 3.6).** Today's seats add:
  - the giver's theme (Crops, Care, Keepers, Weight);
  - a finished seat's "Thank you!";
  - "{n} thank-yous · {n} more for a keepsake" on one line.
- **C22 (spec 8).** The new sounds take the spec's descriptions and volumes. With C15's two cues there are eight new keys.
- **C23 (spec D10).** The board's framing of "what another player sees" is a picture choice. No change.
- **C24 (revision 2 check, board #7).** Revision 1 said the weigh-in's flying model shows leaves. In fact StageService switches the tag off on the scale, so that line is corrected; nothing changes in the game.
- **C25 (agent file).** The header names the game, Giant Pumpkin, as a TYPE C document must. The feature is on the Feature line.
- **C26 (revision 2 check).** New risk: with the follow camera straight behind a player at the PromptAnchor, the avatar can hide the middle baby.
  - The KeeperButton's strip and the Picker still carry the pick.
  - Test 4 captures the standing view.

**Where each board item landed:**

- **Board issues:**
  - #1: C4, C5
  - #2: C6
  - #3: C7
  - #4: C8
  - #5: C9
  - #6: C10
  - #7: C11, C24
  - #8: C12
  - #9: C13
  - #10: C14
  - #11: C15
  - #12: C16
  - #13: C17, C18, C19

  Every fix is taken, three of them with one change each (C6, C12, C16).
- **Spec open questions:**
  - Q1: answers 1-4 (C1-C4)
  - Q2: C15
  - Q3: C9
  - Q4: C16
  - Q5: C8
  - Q6: C14
  - Q7: C11
- **Spec differences:**
  - D1: C6
  - D2: C7
  - D3: C4
  - D4: C10, C11
  - D5: C12
  - D6: C13
  - D7: C8
  - D8: C14
  - D9: C17
  - D10: C23

## How to read this document

- **It is revision 2 of report 215, and it replaces 215.** It is the single source of truth for Drop 5.2 and Drop 6, and it wins wherever it disagrees with 215, memo 208, board 216 or its spec. Anything not named here is unchanged in the live game. Nothing already built is re-specified.
- **Aiden's picks (2026-10-22, "A, A, A, A, A, OK"), applied everywhere:**
  1. One update, Alt+P target Fri 20 Nov (latest Tue 24 Nov). Schema v5 ships alone first as **Drop 5.2**, about Sat 7 Nov.
  2. The Prize Pumpkin is unchanged until the Grand Weigh-Off. Its pour (memo S1) is out of this drop.
  3. Errands give thank-yous, which become the givers' keepsakes in your patch.
  4. Every number is memo 208's 4.3 default (Config).
  5. The names: care leaves; Heavy, Fine and Sheen; Garden, Worm and Prize compost; Pip for crops, Fern for care, Theo for keepers, Mabel for weight.
  6. The money OK:
     - the Brass Watering Can doubles a pour's growth, not its care;
     - coins (which Coins S/M/L sell for Robux) buy compost, a scarecrow and covers, which add care and so weight;
     - the weekly race already counts passes and boosts;
     - the Prize Pumpkin stays purchase-proof.
- **Aiden's answers to the board (2026-10-22, "1 yes / 2 yes / 3 yes / 4 you pick the best choice"), each final:**
  - the Mabel post (C1);
  - the pour inputs (C2);
  - who sees what (C3);
  - the one LayoutOrder, which the GM picked (C4).
- **What lands first.** Four releases land before Drop 6's Studio work:
  - Drop 4.2 (v4, about Sat 24 Oct);
  - Drop 5 (Thu 5 Nov);
  - Drop 5.2 (v5, about Sat 7 Nov);
  - Drop 4 build 2, the Hall of Fame and ceremony (target Fri 13 Nov).

  Every CURRENTLY below is today's mirror (2748546 = live v723). When the Studio window opens, luau-scripter re-anchors each hunk on build 2's mirror, as rebase 185 did, and reports any hunk that no longer applies.
- **Changes to memo 208, with reasons:**
  - Shop_BuyTool lives in PatchCare, so ShopService stays byte-identical.
  - The pour is two remotes (Garden_PourStart, Garden_PourEnd), not one with a phase.
  - A small server module, PatchPlay, holds the live switch; it breaks a require cycle.
  - Each baby is 1 union, so client-local is 62, not 65.
  - The world-hold pour path is dropped (final, answer 2).
  - Keepsake tier 1 moves to MUST (Aiden's pick 3), so S6 is now only the second tier.

## Overview

Pumpkin Play gives a growing pumpkin things to do. Memo 208 found that a water is worth only 1/(2T) of a pumpkin at T growth-minutes, so after about 20 minutes nothing the player does changes a pumpkin.

**One new rule ties the four picked ideas together: care.**
- Care is a saved number per planting, 0 to 500 per mille (0-50%). It is drawn as five **care leaves** on the weight tag.
- It multiplies the weight: W = floor(K x sqrt(growth minutes) x (1 + care/1000) x keeper weight). A share of the weight does not fade on a square-root curve, so care matters as much on an overnight giant as on a sprout.
- Care only rises, never applies to the Prize Pumpkin, and a harvest starts the next planting at 0.

**The four ideas:**
1. **The perfect pour.** Hold Water and let go in the gold band.
   - Perfect gives +240 s and +1% care; Good gives +180 s and +0.4%; a tap or an overflow is a Splash (+120 s).
   - Compost, bought with coins once per planting while it still grows, multiplies a pour's care by 1.5, 2 or 3.
2. **Patch trouble.** While you are in your patch, a crow, beetles, weeds or a runner turn up every 45-90 s.
   - A fix gives +120 s and +2% care. Ignored, a trouble leaves after 75 s and takes nothing.
   - A scarecrow and covers (coins) each add +2% care overnight.
3. **Pick your keeper.** 8 s after planting, the vine sets three babies: Heavy (+15% weight), Fine (+30% sale) and Sheen (three times one look's share). No pick means Steady, as today.
4. **Errands from the fair folk.** Pip (crops), Fern (care), Theo (keepers) and Mabel (weight) each keep one errand, with a printed coin reward and no deadline. Each thank-you counts toward that giver's keepsake in your patch, at 5 and 20 thank-yous.

**Retention, as mechanics:**
- **First 60 s:** unchanged (Drop 3). Nothing new appears before TutorialStep 6.
- **Visible progress about every 25 s** once the errands open: a pour per plot every 2 min (one every 25-30 s across 4-5 plots), a trouble every 45-90 s, leaves filling, an errand bar.
- **D1 return:** a fresh errand per giver at 00:00 UTC, the helpers' overnight care, the leaves on giants kept overnight, and thank-yous toward keepsakes.
- **Weekly:** Pip asks for the week's race variety (Fridays 16:00 UTC).

**A 12-minute evening visit** (memo 2.2 with board 216's numbers): a day-3 player with a best of 1,160 lbs, 18,000 coins and a scarecrow.

| Time | What happens |
|---|---|
| 0:00 | Welcome back; the scarecrow kept watch (+2% care on every kept pumpkin) |
| 0:15 | The chip: "Mabel: a 1,040-lb pumpkin" (90% of the best, in tens) |
| 0:30 | Weigh the Heavy Jarrahdale at 1,550 lbs: Mabel's errand done, +4,160 coins |
| 0:50 | Replant a Jarrahdale; 8 s later three babies; pick Fine for Theo's errand; dig Worm compost (600) while it still grows |
| 1:10 | A Perfect on the new Fine Jarrahdale: +85 lbs (care 20 with the Worm compost), the tube between the pumpkin and the bubble |
| 1:40-2:30 | A crow on the 1,150-lb Cinderella: Shoo (+24 lbs); pull weeds (Fern 1 of 3) |
| 3:00 | The cart: buy a Kabocha seed for Pip (his face on its card) |
| 5:00-8:00 | Beetles on the Kabocha, a runner, more pour rounds; the weigh-off bell |
| 10:30-11:00 | Fern's errand done (+240); the Kabocha weighed for Pip (+2,400) |

## Originality Check

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| [🎃] Grow a Garden (20,873 online today, 9.44M upvotes) | Plant, wait, harvest, sell; a gear shop of timed sprinklers and limited-use cans; daily gear quests paying seed packs | Every water is a server-judged 1.3-s hold; care multiplies weight per planting; a keeper pick per vine; errands from four named people pay printed coins, never packs | Title, icon and description unchanged ("Heavyweight Harvest"); no "gear", "quest" or "sprinkler" words | One fenced patch per player at a fair with a stage weigh-off; no shop of gears |
| Grow a Garden 2 (2,018 online) | The same as above | As above | As above | As above |
| [🌱] Grow a Plant (8,673 online) | Grow one plant bigger by clicks and upgrades | No click-to-grow; one hold per 2 minutes per plot; troubles to react to; nothing bought speeds the pour | — | — |
| [🎃] Grow a Giant Pumpkin (8 online) | Grow one pumpkin bigger | Keepers, care and errands; five plots; weighed at a fair | Different title; ours exists since 10 Oct | A fair with patches, a stage, a field and games |
| 🌾 Farmer vs Crows (3 online, 348 upvotes) | Defend crops from crows | Troubles are reward-only: nothing is lost, ignoring costs nothing, no combat, cheerful animals | "Shoo", never "defend" or "vs" | Troubles only on your own patch |

Verdict: PASS, carried from revision 1. No found game combines a server-judged pour, care leaves, a keeper pick and people's errands, and revision 2 changes no loop, metadata or place structure.

## Content Label

Minimal, unchanged. What we will not put in (questionnaire-tied):
- **Gambling look:**
  - no spinner, reel, swinging needle, odds or near-miss words ("so close");
  - the gold band is fixed and the level rises steadily;
  - a miss still waters;
  - the keepers are the same three every time, shown face up;
  - errands pay printed coins.
- **Fear:** a round cartoon crow with bright eyes (no dark sockets, no flocks, no night), ladybird beetles, a cute snail, a friendly scarecrow. Memo 208 found these words lean horror in Roblox search, so the art must not.
- **Violence:** nothing eats, wilts, shrinks or is hit; a crow is shooed and flies off.
- **Loss or time pressure:**
  - no streaks;
  - troubles leave without taking anything;
  - errands have no deadline ("New errand tomorrow", never a countdown);
  - care never drops.
- **Romance, crude humour:** none. The thank-you heart on Today is the fair's kindness mark, as Marmalade's hearts are.
- **Free-form text:**
  - no TextBox;
  - every line is a Content row with only {crop}, {lbs}, {n}, {keeper} and {look} placeholders;
  - no player names in any line.
- **Rewarded media feed:** none.

PolicyService descriptors Aiden declares: **none** (unchanged).
- Nothing paid or random is sold.
- A Sheen shifts a look's share exactly as a fair evening does, on a free harvest roll. So the standing questionnaire answer (looks rolled free on coin-bought seeds) is not widened.
- Troubles are free and reward-only.

## Kit Composition

Base: none. The petsim kit is the only kit in kits/README.md (its hardened tree is unbuilt), and this live game is kitless.

Hazards still honoured:
- one ProcessReceipt, untouched;
- no custom chat;
- audio only from verified takes in content/assets.json;
- the store `GiantPumpkinPlayer_v1` is never renamed;
- clients only prompt purchases;
- no new purchase path.

## Feature Scope

- **Flavour:** C-HYBRID. World changes: yes. They are 30 Attachments in the patches (0 parts), a server template, two client asset folders and Runtime scarecrows.
- **Agents:**
  - luau-scripter: Drop 5.2; the server and client code.
  - luau-reviewer: paper reviews, then the code.
  - world-builder: the marks (Theo and Pip swapped, Mabel on the left post), the sightline proof, the scarecrow template, the asset folders and the install.
  - experience-designer: the handoff from this revision (every UI Brief Name, the tag's three rows, the 300-px chip, the PipBadge, the heart), the offline models and the GUIs in build mode.
  - ui-designer: the finisher pass.
  - roblox-playtester, computer-player.
  - The GM: the 29 portraits, Meshy (crow, snail), audio picks, mirror, gates, drills and board.
- **Current actuals (2748546 / 209b):**
  - 55 scripts; 10 RemoteEvents;
  - Map 844 BaseParts (Patches 273 of 274, Hub 197 of 205);
  - Ui_Notify rows 30;
  - schema v3 live (v4 drafted).
- **Expected at Drop 6's start:**
  - about 71 scripts (67 with Drop 5's S1/S2 cut), plus build 2's;
  - 15 RemoteEvents;
  - Map about 885 of 900;
  - Ui_Notify rows 38;
  - schema v5.
- **Drop 6 adds:**
  - 9 scripts (2 shared, 3 server, 4 client);
  - 6 RemoteEvents (+1 with S5);
  - Ui_Notify rows 39-46;
  - 0 Map parts.

## Feature Design

### A1. Care

| Rule | Value (Balance.PatchPlay) |
|---|---|
| Unit | Per mille, whole, 0..CareCap (500). A leaf is LeafPerMille (100). |
| Weight | W = floor(K x sqrt(growthSec/60) x (1000 + care)/1000 x keeperWeight). With care 0 and no Heavy keeper, CareRules returns today's exact expression `floor(K * sqrt(max(0, g)/60))`, so a closed or untouched save weighs bit for bit as live v723 does (drill D29). |
| Sale | coins = floor(W x valuePerLb x keeperValue x lookMultiplier) |
| Ripe | Age ≥ 30 s and W x valuePerLb x keeperValue ≥ seedPrice. In this document "growing" means planted and not yet ripe. |
| Earned while there | Perfect pour +10, Good +4 (x the compost multiplier, rounded half up); a fixed trouble +20 |
| Earned while away | Scarecrow +20 and covers +20 per kept pumpkin, once per UTC day (A3) |
| Reset | Planting and harvest set keeper, care and compost to 0 inside GardenService's existing update |
| Never | On the Prize Pumpkin; downward |

- **What it feels like:** a 10-minute visit gives each kept pumpkin about one leaf. A giant kept 3-4 days with one visit a day fills all five.
- **How it shows:** five leaves on the weight tag's middle row (UI Brief: CareRow), drawn per viewer.
  - Your planted pumpkins show them from PlayStage 1, because empty leaves invite care.
  - Another player's pumpkin shows them only once it has care.
  - CareFirst explains them once (A7).

### A2. The perfect pour, with compost

- **Who can pour:** from TutorialStep 6 (Balance.Tutorial.DoneStep), on an open server. Before that, and on a closed server, Water is today's: +60 s (Brass Can +120 s), cooldown 60 s, a tap.
- **The gesture (final: answer 2).** Press and hold the WaterButton (touch or mouse), R (the slot's WaterPrompt) or ButtonX.
  - Nothing else pours: no hold on the pumpkin, no world tap.
  - The tube pops in beside the pumpkin (UI Brief: the tube rule).
  - The can tips, and the level rises linearly over Pour.FullSeconds (1.6 s). Let go.
- **The release** is the first of:
  - the WaterButton's InputEnded;
  - the WaterPrompt's PromptTriggerEnded;
  - UserInputService.InputEnded for the input that began the hold (the touch, the mouse button, R or ButtonX);
  - the auto-release at full + 0.2 s.

| Release after | Drawn band | Server band (± GraceSeconds 0.064) | Tier | Growth | Care |
|---|---|---|---|---|---|
| under 0.72 s | — | under 0.656 | Splash | +120 s | 0 |
| 0.72-1.52 s | green (Good) | 0.656-1.584 | Good | +180 s | +4 |
| 1.04-1.30 s | gold (Perfect) | 0.976-1.364 | Perfect | +240 s | +10 |
| past full | the level overflows; the client releases at full + 0.2 s | over 1.584 | Splash | +120 s | 0 |

- **Cooldown** is Pour.CooldownSeconds (120) for every tier. A tap every 2 minutes grows exactly as fast as today's tap every minute, so a player who never learns the pour loses nothing.
- **The Brass Can pass** multiplies the seconds by Pour.BrassSecondsMultiplier (2), never the care. That is Aiden's OK: Splash 240, Good 360, Perfect 480.
- **The server judges.**
  - Garden_PourStart and Garden_PourEnd are stamped with os.clock() on arrival, so a constant delay cancels.
  - The hold's start lives only in server memory.
  - A stale start (over MaxHoldSeconds, 3) or an end with no start does nothing.
- **Compost:** once per planting, paid in coins, at the plot, and only into a **growing** pumpkin. The button shows, and the server accepts it, only before the pumpkin ripens. So compost is dug right after the pick: a Jarrahdale ripens after about 7 growth-minutes, an Atlantic after about two growth-hours.

| Grade (Content.Composts) | Care multiplier | Price | Unlocks |
|---|---|---|---|
| Garden | x1.5 | max(50, floor(0.10 x seedPrice)) | from the errands' intro |
| Worm (S2) | x2 | max(100, floor(0.20 x seedPrice)) | Red ribbon (250 lbs best) |
| Prize (S2) | x3 | max(200, floor(0.40 x seedPrice)) | Purple ribbon (1,000 lbs best) |

  Care per pour with compost: Good 6 / 8 / 12, Perfect 15 / 20 / 30.
- **Feel:**
  - a gold flash and PourPerfect on a Perfect;
  - the pumpkin's swell;
  - a leaf growing on the tag (LeafPop);
  - "+N lbs" on the gauge.
- **Who sees it (final: answer 3):** only the pourer sees the tube and the can. Others see the leaf fill on the tag once that pumpkin has care.
- **Reduced motion** drops the can's tilt.

### A3. Patch trouble, with the scarecrow and covers

**The spawner** (PatchCare's 1-s pass, server):
- Per player: only at PlayStage 3, which starts at the first thank-you.
- Only while the character's HumanoidRootPart is inside the own patch Model's bounding box in x and z.
- Not idle: the root moved IdleMoveStuds (2), or a PatchCare remote arrived, within IdleStopSeconds (180).
- No scale show for this player (`Workspace.Runtime.ScaleShow.Show_<UserId>` absent), and AfterWeighSeconds (8) since the last harvest.
- Timing: the first comes FirstDelaySeconds (90) after the player becomes eligible this session, then one every 45-90 s, at most 2 at once.
- Each lasts LifeSeconds (75), then leaves by itself. Nothing is saved.

| # | Trouble (Content.Troubles) | Fix (button word) | Taps / hold | When | Weight | Arrival cue (own client only) |
|---|---|---|---|---|---|---|
| 1 | crow | Shoo | 1 tap | always | 3 | TroubleArriveCrow |
| 2 | beetles | Pick | 3 taps (one beetle each) | always | 2 | TroubleArrive |
| 3 | weeds | Pull | hold 0.5 s (client UX; the server takes one Garden_Fix) | always | 3 | TroubleArrive |
| 4 | runner | Snip | 1 tap | always | 2 | TroubleArrive |
| 5 | snail (S4) | Lift | 1 tap | Harvest Moon evenings only | 3 | TroubleArrive |
| 6 | chill (S3) | Cover | 1 tap | First Frost evenings, covers owned | 3 | TroubleArrive |

- **A fix** gives +120 s and +20 per mille on that pumpkin, in one update on the last tap.
- **Ignoring** costs nothing.
- **Others** see your troubles (slot attributes), but only you can fix them (final: answer 3).
- **The arrival cue (board #11).**
  - A new own trouble plays its row's `arriveSound` once on the owner's client, never while ClientState.busy().
  - Other players' troubles are silent.
  - Aiden's ear decides in his playtest whether it stays; if not, the take goes to volume 0.

**The helpers** (Content.Tools, bought once at the stall):

| Tool | Price (coins) | Away effect | In the world |
|---|---|---|---|
| Scarecrow | 6,000 | +20 per mille on each kept pumpkin at the first join of a UTC day | A 3-union Runtime scarecrow at your patch's ScarecrowMark while you are in the server, seen by everyone |
| Covers (S3) | 4,000 | +20 per mille, by the same rule; covers also bring the chill trouble on First Frost evenings | Client-local quilts on your credited pumpkins at join. A quilt lifts at a tap on it, at any action on its slot (a bubble button or its key), or after 30 s. Its tag waits under it until then, and the welcome-back float plays at the lift |

- **The join credit** (PatchCare.onJoin, after GardenService.onJoin) runs once per UTC day of the season clock, when `careNightDay` < today.
- It credits each planted, unlocked slot with plantedAt < today's 00:00 UTC (it was there overnight), capped at 500. One update sets careNightDay = today.
- The day after three days away gets one credit, like the 8-h growth cap.

### A4. Pick your keeper

- **When.** From PlayStage 2, on any planted slot whose keeper is 0, once os.time() ≥ plantedAt + Keepers.SetSeconds (8). That includes plantings from before Drop 6, so a returning player finds babies on every pumpkin at release.

| # | Keeper (Content.Keepers) | Baby look | Effect |
|---|---|---|---|
| 1 | Heavy | deep green, squat | weight x1.15 (so its sale too) |
| 2 | Fine | smooth pale cream, shiny | sale x1.30 per lb |
| 3 | Sheen | tinted by its look | that look's share x3 in the weigh-in's look pick; the chance of any look is unchanged |

- **Where the babies stand:** on the soil in front of the pumpkin. From the player's left they are Heavy, Fine, Sheen, the same order as the cards and keys 1-3 (BabyAnglesDegrees {40, 0, −40}; World Layout).
- **Sheen's look rule (published, derived, no saved field):** `Content.SheenLooks[((dayOf(plantedAt) + slotIndex) % 3) + 1]` over { frosted, golden, moonlit }.
  - The card says "More likely Frosted", never a number.
  - A frosty Sheen weighed in a First Frost comes up Frosted about 9 times in 10 when it takes a look (50 x 9 against 30 + 20).
- **No pick, no loss.** Steady weighs as today. Every keeper is a bonus, so the choice is "which", never "whether".
- **The pick.**
  - The KeeperButton opens the Picker (three cards). A tap on a baby in the world opens it with that card lit, and a card tap commits.
  - The other two babies are pruned (a leaf puff), the chosen one hops into the pumpkin, and the tag shows the keeper icon.
  - The KeeperButton glows until your first pick ever (A7).

### A5. Errands from the fair folk

| Giver (Content.Givers) | Theme | Asks (Content.ErrandKinds) | Reward (printed at open) |
|---|---|---|---|
| 1 Pip (the keeper at the stall) | Crops | "Could you grow me a {crop}?": weigh that crop | max(100, floor(0.6 x seedPrice)) |
| 2 Fern | Care | intro: 1 perfect pour; then by day: 3 perfect pours / shoo 2 crows / pull 3 weeds / fix 4 troubles | max(200, 80 x count) |
| 3 Theo | Keepers | intro: pick a keeper (100); then "Grow a {keeper} {crop}, please!": weigh that crop with that keeper | max(100, floor(0.5 x seedPrice)) |
| 4 Mabel | Weight | "Grow a {lbs}-lb pumpkin, dear!": weigh one at or over the target | 4 x target lbs; target = max(60, floor(0.9 x best / 10) x 10) |

**Rules:**
- **The intro** opens all four seats with their intro rows (fern_perfect1, theo_pick, mabel_lbs, pip_crop).
  - The server opens them when the server is open, TutorialStep ≥ 6, and one of these holds:
    - season Open and season.tendDays ≥ 1;
    - season not Open and harvests ≥ IntroMinHarvests (3);
    - harvests ≥ IntroFallbackHarvests (6) in any case, so a player who skips the Prize Pumpkin still gets errands.
  - It is checked at join, after each harvest, and in the 1-s pass.
- **One open errand per giver.** No deadline.
- **Completion** comes only from committed server events:
  - a harvest (Pip, Theo, Mabel);
  - a pour (Fern);
  - a fix (Fern);
  - a pick (Theo's intro).

  Each is one PlayerData.update guarded by the seat's state, so a repeated event pays nothing. An event is matched against the seats as they stood before it, and a seat that refills in the same update is never matched against the event that emptied it. So the 1,220-lb weigh that finishes Mabel's 1,040-lb errand cannot also finish her refilled 1,090-lb one.
- **Refill.** A finished seat refills at once while that giver's thank-yous ≤ QuickRefills (1), so the intro gives two errands per giver. After that it refills at the next 00:00 UTC (season clock). A refill reads the profile after the event (Mabel's new target comes from the new best).
- **Crop choice** (Pip, Theo) uses Content.ErrandCropTiers by records.heaviestLbs. A crop qualifies when it is released and on sale now.
  - Pip asks for the week's race crop when it qualifies and its seed price ≤ the tier's maxSeedPrice. In the encore week ("*fall") he asks for any fall variety under the cap. Otherwise he picks a random qualifying tier crop.
  - Theo picks another tier crop when he can. His keeper is (day % 3) + 1.
- **Thank-yous:** `favours[giver]` + 1 per errand. At 5 and 20 (KeepsakeAt), the giver's keepsake (`keepsakes["folk_<giver>_<tier>"]`) is granted in the same update.
- **The swap (S5).** Errand_Swap re-picks an open seat once per giver per UTC day, for Pip, Theo or Fern (Mabel's target cannot change). It never applies to an intro row (fern_perfect1, theo_pick); the SwapButton hides there.
- **Words:**
  - **Fern, Theo, Mabel:** say hello to one with an open errand, and their ask replaces the next pool line (at most every AskRepeatSeconds, 90).
  - **Pip asks on the walk-up.**
    - The keeper's existing new-visit beat (the player comes within Npc.WaveStuds, 20, of his home) says KeeperAskCrop "Could you grow me a {crop}?" in place of KeeperHello and KeeperNewVariety.
    - He asks once per errand per session.
    - While Pip's seat asks for a crop, a PipBadge with his face sits on that seed's stall card.
  - **Thanks.**
    - At completion, a giver within ThanksSayStuds (60) says their fixed thanks line at once.
    - Otherwise the thanks waits, one per giver, and a newer one replaces it. Fern, Theo or Mabel say it at their next notice of you (FairFolk's glance); Pip says it at your next walk-up. Each says it once, and it clears.
    - Pending thanks live in session memory only; nothing is saved.
    - Either way, the chip shows the done line "{giver}: thank you! +{coins}".

**Coins per day (estimates, memo 4.4):**

| Stage | Errand coins a day |
|---|---|
| New player, first hour | about 1,000-1,700 (memo 900; QuickRefills 1 lets each giver give two on day 1) |
| Day 3 | about 6,500 |
| Day 10 | about 29,000 |

Every number is a Balance row.

### A6. The bubble: at most three buttons, one order

- Pumpkin mode shows at most `Balance.Bubble.MaxButtons` (3) of the six buttons below.
- **Which** three show is the pick priority, `Balance.Bubble.PumpkinButtonPriority`: the first three that apply.
- **Where** each shown button stands is only its LayoutOrder, left to right (final: answer 4, the GM's pick).
- Every other mode is unchanged.

| Left to right (LayoutOrder) | Button | Applies when | Pick priority | Keys |
|---|---|---|---|---|
| 1 | KeeperButton (the three babies' strip, "Keeper") | PlayStage ≥ 2, keeper 0, BabiesAt ≤ now | 1 | click or tap; 1/2/3 in the Picker |
| 2 | FixButton (the trouble's word; HoldRing for weeds; TapsLabel for beetles) | a live trouble on this slot | 2 | Q / ButtonY (ContextActionService while shown) |
| 3 | CompostButton ("Compost · {price}" for Garden) | PlayStage ≥ 2, compost 0, growing (not ripe), a grade unlocked | 6 | click or tap |
| 4 | WaterButton (the pour; the ring counts 120 s; GainLabel shows PerfectGainLbs in gold once pouring is on) | always in Pumpkin mode (today's rule) | 4 | hold; R / ButtonX (WaterPrompt) |
| 5 | BoostButton | today's canBoost | 5 | F (BoostPrompt, unchanged) |
| 6 | WeighButton | ripe (today's rule) | 3 | E (ActionPrompt, unchanged) |

- **Weigh stays at the right end,** where today's players tap it, because it harvests at once with no confirm. Water, Boost and Weigh keep today's places relative to each other.
- **What shows, left to right:**
  - a fresh planting after 8 s: Keeper, Water, Boost;
  - after the pick: Compost, Water, Boost;
  - a trouble on a growing pumpkin: Fix, Water, Boost;
  - a ripe pumpkin: Water, Boost, Weigh;
  - a ripe pumpkin with a pick waiting: Keeper, Water, Weigh.
- **The trade-off:**
  - Boost waits while two of Keeper, Fix and Weigh apply: a pick and a trouble, a pick on a ripe pumpkin, or a trouble on a ripe pumpkin. F still boosts, because the BoostPrompt stays on by canBoost, not by the shown set.
  - Water waits only when all three apply. R and ButtonX still pour.
  - Compost shows when at most one of Keeper, Fix and Boost applies.

  This is recorded in Risk Areas.
- **The focus** stays on the held slot while the gauge shows.

### A7. Onboarding order (one intro at a time)

| Order | When | What shows | Server stage |
|---|---|---|---|
| 0 | TutorialStep 0-5 | Drop 3's onboarding exactly; today's water; nothing new on screen, in the bubble, on the chip or on any tag | 0 |
| 1 | TutorialStep 6 (4 s after the replant) | The WaterButton pours when held, and a tap still waters (Splash). The tube shows itself on the first hold, with PourHint "Hold, then let go in the gold" for the first 3 holds of the session (until a Perfect). Your planted pumpkins' tags show five empty leaves | 1 |
| 2 | Drop 4's season intro (unchanged) | Plant the Prize Pumpkin | 1 |
| 3 | The errands' intro. The server opens the seats; the client presents when you are idle 3 s, in no moment, with no panel open, not greeting, outside the line gap, and within 40 studs of your own ArrivalPoint | The host at the gate's HostMark says HostErrands "The fair folk could use a hand!". The chip spotlights the best errand for 60 s (standing 1.0), usually "Fern: try a perfect pour". Babies appear on unpicked plantings, with the KeeperButton, which glows until your first pick ever (while Thanks_theo is 0). Garden compost and the stall's tool cards appear | 2 |
| 4 | The first thank-you | Troubles start after FirstDelaySeconds (90). The FixButton glows on the first trouble of each session | 3 |
| 5 | Drop 5's Fair Card intro | Waits until the first thank-you (Thanks total ≥ 1), or runs as Drop 5 wrote it while PlayStage is 0 | 3 |

- **CareFirst** ("Care leaves make it heavier", on Notify's calm notice card):
  - It shows once per session, at the first care gain the session sees: row 39 with care gained > 0 (a Good or Perfect pour), or row 43 (a helper credit).
  - It shows only while your thank-you total is 0, read when that row arrives.
  - It waits until the pour's result and any done line have left, and never shows while ClientState.busy().
  - A player who has finished any errand never sees it again. v5 keeps no seen-flag, and Drop 6 adds none.
- Fresh eyes judges the spacing.

### A8. The season ties

- **Snails** come under the Harvest Moon and **chill** in First Frost (with covers). The evenings run to Mon 30 Nov. Winter rows come in December as config.
- **Pip** follows the week's race variety. In the encore week (Fri 20 Nov 16:00 to Sat 28 Nov 18:00) he asks for any fall variety.
- **Care counts** in the weekly race and the weigh-off, as passes and boosts already do. The Prize race is untouched.
- **No pause** at the Grand Weigh-Off: troubles need you in your own patch, and the ceremony is at the stage.

### A9. The feedback kit

| Kind | New keys | Notes |
|---|---|---|
| Sound (Balance.Audio). Roblox-authored library takes that the GM verifies in content/assets.json and picks by the descriptions here. No take means silence, never id 0 | PourFill: a quiet water trickle into a tin can, seamless loop, volume 0.12-0.2, only while held.<br>PourPerfect: a bright soft chime (one bell or glockenspiel note), 0.4 s, 0.3-0.4, Perfect only.<br>TroubleShoo: a soft wing flutter, no caw, under 0.6 s, 0.25-0.35.<br>TroubleFix: a small leaf or pluck pop, under 0.4 s, 0.25-0.35, on a fix's last tap.<br>KeeperPick: a soft garden-shears snip, under 0.4 s, 0.25-0.35.<br>CompostDig: a soft trowel scoop, under 0.6 s, 0.25-0.35.<br>TroubleArriveCrow: TroubleShoo's take at about a third of its volume, 0.08-0.12.<br>TroubleArrive: a soft leaf rustle, under 0.5 s, 0.08-0.12 | Reused: Water, UiTap, UiOpen, UiClose, GoalDone, Coins, Claim, Buy, Ribbon, Sparkle. Nothing harsh: no reel or slot sounds, no ticking, no caw. Nobody on the team can hear takes (decision 55). Aiden listens in his playtest, and a take he dislikes goes to volume 0; that includes the arrival cue |
| VFX (Assets.Fx, pooled, :Emit) | LeafPop (8 or fewer, care gain at the tag), FeatherPuff (8 or fewer, cream, on a shoo) | Reused: WaterSplash (Drop 5), Sparkle, CartDust (the compost dig). Continuous rates stay in the 60/s budget |
| Motion | Shipped tokens only (pop, settle, leave, count, float) | A crow bobs gently, beetles walk small circles, weeds and sunflowers sway (float, under 6%), a runner grows once, lanterns stay warm and still. Nothing loops faster than once in 2 s or flashes faster than 3 Hz. Reduced motion drops the can's tilt and the babies' hop |

### A10. Signature Moments

1. **The first Perfect pour.**
   - Trigger: a release in the gold.
   - What happens: the gold band flashes, PourPerfect plays, the pumpkin swells, "+50 lbs" shows, a leaf fills on the tag (LeafPop), and Fern's errand ticks. On a fresh profile, CareFirst follows once the done line has left.
   - About 1.5 s.
   - Builders: experience-designer (the PourGauge GUI, LeafPop); luau-scripter (PatchCare, PourGauge, ActionBubble's tube placement).
2. **The keeper pick.**
   - Trigger: a card tap.
   - What happens: two babies puff away in leaves, the keeper hops into the pumpkin (0.35 s settle), and the tag's keeper icon pops. Theo says thanks if he is near, else when you next pass him.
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
                                                slot attributes, the tag's CareRow writes, harvest listeners, ownsPass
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
ServerStorage: Templates.Scarecrow NEW (3 unions);
               Templates.Pumpkin.Body.WeightTag (180 x 84; + Paper.Details.CareRow.{KeeperIcon, Leaves.Leaf1..Leaf5.Fill, CompostIcon});
               Drop6Stage (build only)
StarterGui: ActionGui (+KeeperButton, FixButton, CompostButton, PourGauge, Picker); CardGui.Panel (+Errands, CardHeader; Drop 5's);
            StallGui.Stall.Cards (+ToolTemplate; RowTemplate + PipBadge); SatchelGui ... RibbonsPage.FairCard (+ErrandsLabel);
            HudGui.GoalChip (300 px design width)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)            MODIFIED
  Client: PourGauge, Troubles, Keepers, Errands                        NEW
          ActionBubble, ClientState, GoalPicker, Hud, FolkTalk, FairLife, PatchView, Stall, Satchel, Notify, Sfx,
          RibbonsPage, FairCard (Drop 5's)                             MODIFIED
          everything else                                              UNCHANGED
Workspace: Map.Patches.Patch<k>.Gate.ArrivalPoint (+5 Attachments each); Runtime.Helpers (scarecrows);
           ClientFx.PatchPlay (Babies, Troubles, Covers, Keepsakes; Studio-only PourTest)
```

**Require graph (no cycle):**
- CareRules → Balance, Content, DayMath, PumpkinLook.
- ErrandRules → Balance, Content, CareRules, SeasonCalendar, DayMath.
- PatchPlay → Balance, CareRules (and RunService, ServerStorage).
- GardenService → + CareRules, PatchPlay. It requires no Drop 6 service.
- ErrandService → PlayerData, Analytics, GardenService, SeasonService, PatchPlay, ErrandRules, CareRules.
- PatchCare → PlayerData, RateLimiter, Analytics, GardenService, SeasonService, PatchPlay, ErrandService, CareRules.
- No module requires PatchCare, and ErrandService never requires PatchCare.
- Client:
  - ActionBubble requires PourGauge, Troubles and Keepers. None of them requires ActionBubble, PatchView or GoalPicker.
  - PatchView requires Troubles (`covered`, `coverLifted`).
  - Errands requires GoalPicker, FolkTalk and FairLife only to register sources (`setErrandSource`, `setAskSource`, `thank`, `setKeeperLineSource`). None of them requires Errands.

**Init (Main), after Drop 5's services:** ErrandService.init → PatchCare.init (which calls `GardenService.setCareRules` and `GardenService.addHarvestListener`).

**Join** (joinData, after SeasonService.onJoin and Drop 5's joins): ErrandService.onJoin → PatchCare.onJoin.

**Leave:** RateLimiter → Drop 5's clears → PatchCare.clear → ErrandService.clear → ContestService → SeasonService → ShopService → GardenService → MonetizationService → PlayerData.release.

### Scripts Detail

**CareRules (ModuleScript, pure) — ReplicatedStorage.Shared.CareRules**
- **Purpose:** every care, pour, keeper, compost and stage rule, as pure functions shared by server and client. It reads no clock and touches no Instance.
- **Key functions:**
  - `weightOf(slot, crop)`; `saleCoins(lbs, crop, keeper, multiplier)`; `ripeValue(lbs, crop, keeper)`;
  - `pourTier(heldSeconds) -> 1|2|3`; `pourSeconds(tier, brass)`; `pourCare(tier, compost)`;
  - `compostPrice(grade, crop)`; `compostUnlocked(grade, heaviestLbs)`;
  - `keeperWeight(keeper)`, `keeperValue(keeper)`; `sheenLook(plantedAt, slotIndex)`;
  - `playStage(profile, open) -> 0..3`; `introduced(profile)`; `thanksTotal(profile)`;
  - `troubleCandidates(eventId, tools)`; `babyRing(D)`; `spotOffset(spot, D, k)`.
- **Depends on:** Balance, Content, DayMath, PumpkinLook. About 250 lines.

**ErrandRules (ModuleScript, pure) — ReplicatedStorage.Shared.ErrandRules**
- **Purpose:** the seats as data.
- **Key functions:**
  - `introRows()`; `pickRow(giver, profile, day, stage, rng, avoid?) -> (row, target, need, reward)`;
  - `mabelTarget(best)`; `tierFor(best)`; `cropChoice(giver, tier, raceCrop, onSale, rng, avoid?)`;
  - `matches(seat, event)` for a harvest {cropIndex, lbs, keeper}, a pour tier, a fix kind or a pick, judged on the seat as it stood before the event;
  - `swappable(seat)` (open and not an intro row);
  - `share(seat, slotsView)` (the chip's progress); `askText(seat)` (Copy keys and values);
  - `theoTarget(keeper, cropIndex)` = keeper x 100 + cropIndex, with its decode.
- **Depends on:** Balance, Content, CareRules, SeasonCalendar, DayMath. About 300 lines.

**PatchPlay (ModuleScript) — ServerScriptService.Services.PatchPlay**
- **Purpose:** the switch.
  - `isOpen()`: any server is open unless it counts as live, and a live server is open only once `Balance.PatchPlay.LiveEnabled` is true. A server counts as live when it is not Studio, or when it is Studio with ServerStorage `DevSimulateLive` (Drop 5's rule).
  - `stage(profile)` = CareRules.playStage(profile, isOpen()).
- **Depends on:** Balance, CareRules. About 80 lines.

**PatchCare (ModuleScript) — ServerScriptService.Services.PatchCare**
- **Purpose:**
  - the Garden_PourStart / Garden_PourEnd, Garden_Keep, Garden_Fix, Garden_Compost and Shop_BuyTool handlers;
  - the tap rule GardenService uses for Garden_Water;
  - the trouble spawner and the slot Trouble* attributes;
  - the helpers' join credit and the Runtime scarecrows;
  - ReplicatedStorage `PatchPlayOpen`; player `PlayStage`, `Tool_scarecrow`, `Tool_covers`;
  - the pour, keeper, compost, trouble, tool and care analytics.
- **Key functions:**
  - `init()`: checkConfig; resolve the 30 PatchPlayMarks by tag; setCareRules; addHarvestListener; the remotes; the 1-s pass;
  - `tapWater(player, profile, brass) -> (seconds, cooldown)`;
  - `onJoin`, `clear`, `onHarvest(player, info)`; `publishPlayer(player)`;
  - `dev(op, ...)` (Studio: State, Trouble, Credit).
- **Server memory (never saved):** `_holds[player] = { slot, at, plantedAt }`; `_troubles[player][slot] = { kind, id, untilAt, taps }`; `_nextSpawnAt`, `_lastActiveAt`, `_lastRootPos`.
- **Depends on:** PlayerData, RateLimiter, Analytics, GardenService, SeasonService (`now`, `fairEventIndex`), PatchPlay, ErrandService, CareRules.
- **Interacts with:** GardenService (publish, notify, isWithinReach, ownsPass, isRipe), ErrandService (`note`). About 660 lines.

**ErrandService (ModuleScript) — ServerScriptService.Services.ErrandService**
- **Purpose:** the `errands`, `favours` and folk `keepsakes`:
  - the intro, the fills and the refills (at join, in the 1-s pass, and at 00:00 UTC on the season clock);
  - completion from `onHarvest` (a GardenService listener) and from `note(player, "pour"|"fix"|"keep", value)` from PatchCare, matched before any refill;
  - rewards (coins), thank-yous and keepsakes in one update;
  - Errand_Swap (S5; intro rows refused);
  - the player Errand* / Thanks_* / FolkKeepsake_* attributes; Ui_Notify ErrandDone and ErrandsOpen; analytics.
- **Key functions:** `init`, `onJoin`, `clear`, `onHarvest`, `note`, `introduced(player)`, `dev(op)` (Studio: State, Refill).
- **Depends on:** PlayerData, Analytics, GardenService (publish, notify, addHarvestListener), SeasonService (`now`, `isOnSaleAt`, `isReleased`), PatchPlay, ErrandRules, CareRules. About 610 lines.

**Client.PourGauge (ModuleScript)**
- **Purpose:**
  - `active()` (PlayStage ≥ 1 and PatchPlayOpen);
  - `begin(slot, input)` and `release(slot)`, the two literal FireServer sites (Garden_PourStart, Garden_PourEnd);
  - the release on the first of: the WaterButton's InputEnded, the WaterPrompt's PromptTriggerEnded, UserInputService.InputEnded for that input, or the auto-release at full + 0.2 s;
  - the gauge GUI (fill, bands, can, result, gain, hint); PourFill and PourPerfect;
  - row 39 PourResult (the tier word and "+N lbs");
  - `holding()`; `shownSlot()` (the slot whose tube is on screen, while holding or showing its result, else nil). It never positions the tube; ActionBubble does (UI Brief);
  - in Studio only, `Workspace.ClientFx.PatchPlay.PourTest` (a BindableEvent: Fire("hold", seconds, slot)) calling the same begin and release.
- **Depends on:** ClientState, CareRules, Sfx, Fx. About 360 lines.

**Client.Troubles (ModuleScript)**
- **Purpose:**
  - draws the troubles of the own patch and of the nearest others (OthersDrawnMax 4 within OthersWithinStuds 80) from the slot attributes, at CareRules' spots;
  - `slotTrouble(slot)` for the FixButton;
  - `fix(slot)`, the literal Garden_Fix site (beetles one per press; weeds after the 0.5-s hold);
  - registers an ActionBubble provider with no offer, whose tapTargets are the own drawn troubles, so a world tap fixes;
  - the arrival cue: the row's `arriveSound` on a new own trouble, never while busy(); hook ArriveCues;
  - the covers, own only: `covered(slot)`, `coverLifted(slot)` (a signal), `liftCover(slot)`. A quilt lifts at a tap, at an action on its slot (ActionBubble calls liftCover), or after CoverAutoLiftSeconds;
  - the own scarecrow's hat tip on HelperCare (row 43) and on a shoo;
  - row 40 TroubleFixed (LeafPop, FeatherPuff).
- **Depends on:** ClientState, CareRules, PumpkinLook, Fx, Sfx. About 480 lines.

**Client.Keepers (ModuleScript)**
- **Purpose:**
  - draws the babies on unpicked own plantings, from BabiesAt, as `Workspace.ClientFx.PatchPlay.Babies.S<i>_<keeperId>` (Baby variants by keeper and Sheen look) at BabyAnglesDegrees (Heavy on the player's left);
  - `babiesSet(slot)`;
  - the Picker for keepers and compost grades: `openPicker(slot, kind)`, ClientState panel "Picker", keys 1/2/3, Backspace closes (never Escape); cut rows are not drawn;
  - Garden_Keep and Garden_Compost (literal sites); rows 41 KeeperPicked and 42 CompostDug (prune, hop, icon pop, dig puff);
  - a tap-only ActionBubble provider for the babies.
- **Depends on:** ClientState, CareRules, PumpkinLook, Fx, Sfx. About 450 lines.

**Client.Errands (ModuleScript)**
- **Purpose:**
  - the Today panel's errand section (CardGui.Panel.Errands): Theme, Thanks.Heart, SeatDone on a finished seat, the SwapButton hidden on intro rows, and Pip's Show me (the existing FindSeeds trail to Hub.SeedStall.CustomerMark);
  - the errand chip source (`GoalPicker.setErrandSource`); the intro beat (A7) with its 60-s spotlight;
  - the asks: `FolkTalk.setAskSource` for Fern, Theo and Mabel on a request; `FairLife.setKeeperLineSource` for Pip on the walk-up, once per errand per session (keyed by row and target);
  - the thanks: `FolkTalk.thank`, said now or pending to the next notice; Pip's pending thanks through the keeper source; hook PendingThanks;
  - rows 44 ErrandDone and 45 ErrandsOpen (done line, notice card, keepsake pop);
  - the folk keepsakes of every present owner at their patches' marks (within 200 studs);
  - Errand_Swap's literal site (S5); RibbonsPage's ErrandsLabel.
- **Depends on:** ClientState, ErrandRules, GoalPicker, FolkTalk, FairLife, Trail, Fx, Sfx. About 640 lines.

New code is about 3,830 lines and changed code about 800, so the effort is L, as the memo said.

## Data Flow

Every handler keeps v1's order and fails silently:
1. RateLimiter;
2. types;
3. range;
4. PatchIndex > 0;
5. canWrite;
6. `PatchPlay.isOpen()` and the PlayStage gate;
7. state;
8. reach (HumanoidRootPart within Garden.ReachStuds, 16, of the slot's PromptAnchor: `GardenService.isWithinReach`);
9. one PlayerData.update;
10. publish.

No client payload carries a position, an outcome, an amount, a price or a reward name.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Garden_PourStart | RemoteEvent | C→S | slotIndex (whole 1..Garden.SlotCount) | RateLimiter "Garden_PourStart" (0.3 s); typeof number, finite, whole, in range; PatchIndex > 0; canWrite; isOpen; stage ≥ 1; slot unlocked and planted; os.time() ≥ waterReadyAt; within reach | Server memory only: `_holds[player] = { slot, at = os.clock(), plantedAt }`, replacing an earlier hold. Nothing is written or granted |
| Garden_PourEnd | RemoteEvent | C→S | slotIndex (whole 1..5) | RateLimiter "Garden_PourEnd" (0.3 s); types, range; a hold for this player on this slot with the same plantedAt and os.clock() − at ≤ Pour.MaxHoldSeconds (3); canWrite; isOpen; stage ≥ 1; still planted, water ready, within reach; tier = CareRules.pourTier(os.clock() − at) on the server bands | One update: growthSec += pourSeconds(tier, Brass Can owned), waterReadyAt = now + Pour.CooldownSeconds, care = min(CareCap, care + pourCare(tier, compost)). Then: hold cleared; publish; Ui_Notify 39; analytics; ErrandService.note "pour" |
| Garden_Water (changed rule only) | RemoteEvent | C→S | slotIndex (unchanged) | Unchanged order and checks (GardenService); seconds and cooldown come from PatchCare.tapWater | Closed, or TutorialStep < 6: today's (+60 s, Brass +120 s, cooldown 60 s). Open and step ≥ 6: a Splash (+120 s, Brass +240 s, cooldown 120 s, no care). The client fires it only while the pour is off |
| Garden_Keep | RemoteEvent | C→S | slotIndex (whole 1..5); keeperIndex (whole 1..#Content.Keepers) | RateLimiter (0.5 s); types, ranges; PatchIndex > 0; canWrite; isOpen; stage ≥ 2; planted; slot.keeper == 0; os.time() ≥ plantedAt + Keepers.SetSeconds (8); within reach | One update: slot.keeper = keeperIndex. Then publish; Ui_Notify 41; analytics; ErrandService.note "keep" |
| Garden_Fix | RemoteEvent | C→S | slotIndex (whole 1..5) | RateLimiter (0.2 s); type, range; PatchIndex > 0; canWrite; isOpen; stage ≥ 3; a live trouble of this player on that slot (server memory, os.time() < untilAt); within reach | taps − 1 (attribute). At 0: one update: growthSec += Trouble.FixSeconds (120), care = min(CareCap, care + Trouble.FixCare 20). Then the trouble is cleared; publish; Ui_Notify 40; analytics; ErrandService.note "fix" (kind index) |
| Garden_Compost | RemoteEvent | C→S | slotIndex (whole 1..5); gradeIndex (whole 1..#Content.Composts) | RateLimiter (0.5 s); types, ranges; PatchIndex > 0; canWrite; isOpen; stage ≥ 2; planted and growing (not ripe by GardenService's rule with CareRules.ripeValue, at the update's settled growth); slot.compost == 0; grade enabled (S2) and unlocked by records.heaviestLbs; coins ≥ CareRules.compostPrice(grade, crop) (the server price, from the slot's crop); within reach | One update: coins −= price, slot.compost = grade. Then publish; Ui_Notify 42; analytics Sink Compost_<id> |
| Shop_BuyTool | RemoteEvent | C→S | toolIndex (whole 1..#Content.Tools) | RateLimiter (1 s); type, range; PatchIndex > 0; canWrite; isOpen; stage ≥ 2; the row enabled (covers: S3); profile.tools[id] not set; coins ≥ Helpers.<id>.Price (the server price) | One update: coins −= price, tools[id] = true. Then publish; Tool_<id>; the scarecrow appears; Ui_Notify 46; analytics Sink Tool_<id> (Shop) |
| Errand_Swap (S5) | RemoteEvent | C→S | giverIndex (whole 1..#Content.Givers) | RateLimiter (1 s); type, range; canWrite; isOpen; stage ≥ 2; the giver swappable (not Mabel); seat open (row > 0, progress < need) and not an intro row (Content.ErrandKinds[row].intro ~= true); swapDay ≠ today (season clock) | One update: ErrandRules.pickRow(..., avoid = the current row and target), progress 0, reward re-printed, swapDay = today. Then the Errand* attributes |
| Ui_Notify | RemoteEvent | S→C | (index, a?, b?, c?, d?, displayName?) | Client: index 1..46, numbers finite; no string on rows 39-46 | The rows below |

**Literal FireServer sites added (7 with S5):** PourGauge 2, Keepers 2, Troubles 1, Stall 1, Errands 1 (S5). Garden_Water keeps its ActionBubble site.

**Ui_Notify rows appended** (text "", numbers only; shipped rows are never reordered):

| # | id | Layout | Sent by, when |
|---|---|---|---|
| 39 | PourResult | a slot, b tier 1-3, c lbs gained, d care gained | PatchCare, after the pour's update |
| 40 | TroubleFixed | a slot, b trouble index, c lbs gained, d care gained | PatchCare, after the fix's update |
| 41 | KeeperPicked | a slot, b keeper index, c lbs after | PatchCare |
| 42 | CompostDug | a slot, b grade, c coins spent | PatchCare |
| 43 | HelperCare | a tool index, b care added per pumpkin, c pumpkins credited | PatchCare at join, one per helper |
| 44 | ErrandDone | a giver index, b coins, c thank-yous now, d keepsake tier reached now (0 none) | ErrandService, after the completion's update |
| 45 | ErrandsOpen | a seats opened (4 at the intro) | ErrandService |
| 46 | ToolBought | a tool index | PatchCare |

**Server → client pushes** (attributes, one writer each, written on change):
- **ReplicatedStorage:** `PatchPlayOpen` (PatchCare's pass through PatchPlay.isOpen).
- **Player (PatchCare):** `PlayStage` (0-3), `Tool_scarecrow`, `Tool_covers`.
- **Player (ErrandService),** for each giver id (pip, fern, theo, mabel):
  - `ErrandRow_<id>` (an ErrandKinds index, 0 none), `ErrandTarget_<id>`, `ErrandNeed_<id>`, `ErrandProgress_<id>`, `ErrandReward_<id>`, `ErrandRefillDay_<id>`, `ErrandSwapDay_<id>` (S5);
  - `Thanks_<id>`, `FolkKeepsake_<id>` (0-2).
- **Slot models `Map.Patches.Patch<k>.Slot<i>` (GardenService.refreshSlots):**
  - `Keeper`, `Care`, `Compost`;
  - `BabiesAt` (plantedAt + SetSeconds while stage ≥ 2 and keeper is 0, else 0);
  - `PerfectGainLbs` (the Perfect pour's gain now, care included, while stage ≥ 1, else 0).

  WaterGainLbs keeps its meaning: one tap's gain under the tap rule.
- **Slot models (PatchCare):** `TroubleKind` (a Troubles index, 0 none), `TroubleId` (a counter), `TroubleUntil` (os.time()), `TroubleTaps`.
- **`Workspace.Runtime.Helpers.Scarecrow_P<k>` (PatchCare):** `OwnerUserId`.

**Client test hooks** (local; gameplay never reads them):
- `ActionGui.Bubble` `Buttons`: the shown buttons left to right, for example "Keeper,Water,Boost".
- `ActionGui.PourGauge` `PourPhase` ("Holding", "Result", ""), `PourTier` (0-3), `HeldSeconds`, `TubeSide` ("Away", "Between", "").
- `ActionGui.Picker` `PickerKind` ("Keeper", "Compost", ""), `PickerSlot`.
- `Workspace.ClientFx.PatchPlay`:
  - `Babies`, `Troubles`, `Covers`, `Keepsakes` (counts drawn);
  - `ArriveCues` (arrival cues played this session);
  - `PendingThanks` (givers with a thanks waiting, for example "theo,mabel", or "").
- `CardGui.Panel.Errands` `SeatsShown`; `HudGui.GoalChip` GoalKind "Errand" (existing hook).
- The existing `Workspace.Map.Hub.People.Keeper` LastLineKey and `Workspace.ClientFx.People` LastLine, for Pip's ask and the thanks.

## Config (Balance)

New or changed rows only.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Garden_PourStart / Garden_PourEnd / Garden_Keep / Garden_Fix / Garden_Compost / Shop_BuyTool / Errand_Swap | number | 0.3 / 0.3 / 0.5 / 0.2 / 0.5 / 1 / 1 | RateLimiter | A tap's start and end each pass; three beetle taps fit in 0.6 s |
| PatchPlay.LiveEnabled | boolean | false; the GM sets true as the release's last preflight write | PatchPlay | A build in progress, published by mistake, grants nothing and shows nothing new on live servers |
| PatchPlay.CheckSeconds | number | 1 | PatchCare, ErrandService | The passes |
| PatchPlay.CareCap / LeafPerMille | number | 500 / 100 | CareRules, GardenService | Memo 4.3: 50%, five leaves |
| PatchPlay.Pour.FullSeconds / GoodFrom / GoodTo / PerfectFrom / PerfectTo | number | 1.6 / 0.72 / 1.52 / 1.04 / 1.30 | CareRules, PourGauge | The drawn bands |
| PatchPlay.Pour.GraceSeconds / MaxHoldSeconds / AutoReleaseSeconds | number | 0.064 / 3 / 0.2 | CareRules, PatchCare, PourGauge | Phone jitter never costs a tier |
| PatchPlay.Pour.SplashSeconds / GoodSeconds / PerfectSeconds / CooldownSeconds | number | 120 / 180 / 240 / 120 | CareRules, PatchCare | Memo 4.3; a tap's growth per minute stays today's |
| PatchPlay.Pour.GoodCare / PerfectCare | number | 4 / 10 | CareRules | 0.4% / 1% |
| PatchPlay.Pour.BrassSecondsMultiplier | number | 2 (checkConfig asserts it equals Garden.PassWaterSeconds / Garden.WaterSeconds) | CareRules | The Brass Can doubles seconds, never care |
| PatchPlay.Pour.HintHolds | number | 3 | PourGauge | The first holds' hint |
| PatchPlay.Gauge.GapPx | number | 8 | ActionBubble | The gap between the tube and the pumpkin's edge or the bubble (board #2) |
| PatchPlay.Keepers.SetSeconds / HeavyWeight / FineValue / SheenShare | number | 8 / 1.15 / 1.30 / 3 | CareRules, GardenService, Keepers | Memo 4.3 |
| PatchPlay.Keepers.BabyRingMinStuds / BabyRingMaxStuds / BabyAnglesDegrees | number / {number} | 2.5 / 6.5 / {40, 0, −40} | CareRules, Keepers | Babies beside any size of pumpkin, on the soil; Heavy on the player's left (board #3) |
| PatchPlay.Compost.garden / worm / prize = { CareMultiplier, SeedShare, MinCoins } | table | {1.5, 0.10, 50} / {2, 0.20, 100} / {3, 0.40, 200} | CareRules | Memo 3.1, 4.3 |
| PatchPlay.Trouble.FirstDelaySeconds / EverySeconds / LifeSeconds / MaxAtOnce | number / {number} | 90 / {45, 90} / 75 / 2 | PatchCare | Memo 3.2 |
| PatchPlay.Trouble.FixSeconds / FixCare / HoldSeconds | number | 120 / 20 / 0.5 | PatchCare, Troubles | Memo 4.3 |
| PatchPlay.Trouble.IdleStopSeconds / IdleMoveStuds / AfterWeighSeconds | number | 180 / 2 / 8 | PatchCare | No troubles for an idle or weighing player |
| PatchPlay.Trouble.Weights | {[string]: number} | crow 3, beetles 2, weeds 3, runner 2, snail 3, chill 3 | PatchPlay pick (CareRules) | The evenings add their kinds |
| PatchPlay.Trouble.OthersWithinStuds / OthersDrawnMax | number | 80 / 4 | Troubles | The client-local line |
| PatchPlay.Helpers.scarecrow / covers = { Price, Care } | table | {6000, 20} / {4000, 20} | PatchCare, Stall | Memo 4.3 |
| PatchPlay.Helpers.CoverAutoLiftSeconds | number | 30 | Troubles | Covers never hide a pumpkin for long |
| PatchPlay.Errands.MabelCoinsPerLb / MabelBestShare / MabelMinLbs / MabelStepLbs | number | 4 / 0.9 / 60 / 10 | ErrandRules | Memo 3.4 |
| PatchPlay.Errands.PipSeedShare / TheoSeedShare / FernCoinsPerCount / FernMinCoins / PickCoins / MinCoins | number | 0.6 / 0.5 / 80 / 200 / 100 / 100 | ErrandRules | Memo 4.3 |
| PatchPlay.Errands.QuickRefills / KeepsakeAt | number / {number} | 1 / {5, 20} | ErrandService | Two errands per giver on day 1; keepsakes over days 2-28 |
| PatchPlay.Errands.IntroMinHarvests / IntroFallbackHarvests | number | 3 / 6 | ErrandService | Out of season, and for a player who skips the Prize |
| PatchPlay.Errands.IntroIdleSeconds / IntroSpotlightSeconds / IntroRadiusStuds | number | 3 / 60 / 40 | Errands, GoalPicker | The Fair Card's pattern |
| PatchPlay.Errands.GoalBase / GoalPerShare / ProgressCap | number | 0.42 / 0.4 / 0.99 | GoalPicker (through the source) | A fresh errand never takes a Ribbon goal's chip |
| PatchPlay.Errands.AskRepeatSeconds / ThanksSayStuds | number | 90 / 60 | Errands, FolkTalk | — |
| PatchPlay.Draw.KeepsakeWithinStuds | number | 200 | Errands | Every patch's keepsakes, from anywhere in the core |
| Bubble.MaxButtons / PumpkinButtonPriority | number / {string} | 3 / {"KeeperButton","FixButton","WeighButton","WaterButton","BoostButton","CompostButton"} | ActionBubble | Which three show (A6). Where they stand is the GUI's LayoutOrder, never this list |
| Audio.PourFill / PourPerfect / TroubleShoo / TroubleFix / KeeperPick / CompostDig / TroubleArriveCrow / TroubleArrive | AudioRow | The GM's verified picks at A9's volumes; PourFill looped | Sfx | A row with no take is absent |

**Content: rows, not systems** (append-only; the order is the index every remote and row carries):
- **`Keepers`:** { id, displayName, portrait "Keeper_<id>", babyModel, lineKey }: heavy "Heavy", fine "Fine", sheen "Sheen".
- **`SheenLooks`:** { "frosted", "golden", "moonlit" }.
- **`Composts`:** { id, displayName, portrait "Compost_<id>", unlockRibbon, enabled }: garden ("white"), worm ("red", S2), prize ("purple", S2).
- **`Troubles`:** { id, buttonKey, taps, hold, model, spot, evening?, tool?, enabled, sound, fx, arriveSound }:
  1. crow (ButtonShoo, 1, top, TroubleArriveCrow)
  2. beetles (ButtonPickBugs, 3, base3, TroubleArrive)
  3. weeds (ButtonPull, 1, hold, corner, TroubleArrive)
  4. runner (ButtonSnip, 1, side, TroubleArrive)
  5. snail (ButtonLift, 1, edge, "harvestmoon", S4, TroubleArrive)
  6. chill (ButtonCover, 1, cap, "firstfrost", tool "covers", S3, TroubleArrive)
- **`Tools`:** { id, displayName, portrait "Tool_<id>", lineKey, enabled }: scarecrow, covers (S3).
- **`Givers`:** { id, name, speaker ("Keeper" or a FairFolk id), portrait "Giver_<id>", themeKey }: pip "Pip" (Keeper, ThemePip), fern "Fern" (ThemeFern), theo "Theo" (ThemeTheo), mabel "Mabel" (ThemeMabel).
- **`ErrandKinds`:** { id, giver, kind, need?, fix?, intro?, troubles?, askKey, chipKey }:
  1. pip_crop
  2. fern_perfect1 (perfect, 1, intro)
  3. fern_perfect (perfect, 3)
  4. fern_shoo (fix crow, 2, troubles)
  5. fern_pull (fix weeds, 3, troubles)
  6. fern_fixany (fix, 4, troubles)
  7. theo_pick (pick, 1, intro)
  8. theo_keeper (keeper)
  9. mabel_lbs (lbs, intro and regular)

  Fern's daily row is { 3, 4, 5, 6 }[(day % 4) + 1], or 3 while stage < 3. A seat's `row` is this index, so the table is append-only. An `intro` row is never swappable.
- **`ErrandCropTiers`:** { fromLbs, maxSeedPrice, crops }:
  - 0, 750: sugarpie, lumina
  - 100, 1,500: lumina, porcelain, sugarpie, blackfutsu
  - 250, 4,000: lumina, porcelain, blackfutsu, jarrahdale, fairytale, kabocha
  - 500, 10,000: jarrahdale, fairytale, kabocha, blackfutsu, cinderella
  - 1,000, 30,000: jarrahdale, cinderella, kabocha, fairytale, peanut
  - 2,000, 80,000: cinderella, peanut, atlantic, kabocha
- **`FolkKeepsakes`:** { giver, tier, id "folk_<giver>_<tier>", model "Keepsakes.<Name>", nameKey }. Eight rows; tier 2 replaces tier 1 on the same mark.
- **`Messages`:** + rows 39-46 (text ""), 46 rows in all.
- **`Lines`** (fixed, ≤ 50 characters):
  - HostErrands "The fair folk could use a hand!";
  - KeeperAskCrop "Could you grow me a {crop}?" (keeper lines take values, as KeeperNewVariety does);
  - KeeperErrandThanks "Just what I wanted! Thank you!";
  - FernThanks "Oh, thank you! How lovely.";
  - TheoThanks "Thanks! I'll measure it later!";
  - MabelThanks "Well grown! Thank you, dear.".
- **`Copy`** (keys fixed; the designer may change words; each filled line ≤ 50 characters at the longest crop name and 99,999 lbs):
  - **Asks:** AskFernPerfect1 "Try one perfect pour for me!", AskFernPerfect "Could you give {n} perfect pours?", AskFernShoo "Would you shoo {n} crows for me?", AskFernPull "Could you pull {n} weeds for me?", AskFernFix "Help me with {n} patch troubles?", AskTheoPick "Pick a keeper on your vine!", AskTheoKeeper "Grow a {keeper} {crop}, please!", AskMabelLbs "Grow a {lbs}-lb pumpkin, dear!".
  - **Chip:** ChipPipCrop "Pip: a {crop}", ChipFernPerfect1 "Fern: try a perfect pour", ChipFernCount "Fern: {progress} of {need} {thing}", ChipTheoPick "Theo: pick a keeper", ChipTheoKeeper "Theo: a {keeper} {crop}", ChipMabelLbs "Mabel: a {lbs}-lb pumpkin", DoneErrand "{giver}: thank you! +{coins}", ThingPerfect "perfect pours", ThingCrows "crows", ThingWeeds "weeds", ThingTroubles "troubles".
  - **Today panel:**
    - CardTitle becomes "Today" (Drop 5's key); CardHeader "Fair Card"; ErrandsTitle "Errands";
    - ThemePip "Crops", ThemeFern "Care", ThemeTheo "Keepers", ThemeMabel "Weight";
    - SeatReward "+{coins}"; SeatThanks "{n} thank-yous"; SeatKeepsakeNext "{n} more for a keepsake" (joined to SeatThanks with " · ");
    - SeatDone "Thank you!"; SeatRefill "New errand tomorrow"; SeatSwap "Another" (S5);
    - RibbonsErrands "Errands: {n} of 4 done today".
  - **Bubble:** ButtonKeeper "Keeper", ButtonShoo "Shoo", ButtonPickBugs "Pick", ButtonPull "Pull", ButtonSnip "Snip", ButtonLift "Lift", ButtonCover "Cover", ButtonCompost "Compost", CompostPrice "{coins}".
  - **Gauge:** PourPerfect "Perfect!", PourGood "Good!", PourSplash "Splash", PourGain "+{lbs} lbs", PourHint "Hold, then let go in the gold".
  - **Picker:** PickerKeeperTitle "Pick a keeper", KeeperHeavyLine "Weighs more", KeeperFineLine "Sells for more", KeeperSheenLine "More likely {look}", PickerCompostTitle "Dig in compost", CompostLine "Pours give more care", CompostLocked "From the {ribbon} ribbon".
  - **Stall:** ToolScarecrowLine "Keeps watch while you're away", ToolCoversLine "Tucks your pumpkins in at night", ToolOwned "Owned".
  - **Notices:** HelperScarecrow "Your scarecrow kept watch", HelperCovers "Snug under the covers", KeepsakeNew "{giver} gave you {keepsake}!", CareFirst "Care leaves make it heavier". Plus the eight keepsake names: "a sunflower pot", "a tub of sunflowers", "a garden lantern", "a pair of lanterns", "a prize ribbon", "a champion ribbon", "a seed sack", "a crate of seed sacks".
- **`Attributes`:** every name in Data Flow, plus DevTroubleAuto (Studio only). Content's uniqueness assert holds.
- **`Tags`:** + PatchPlayMark.

**Portraits.** The GM renders them from the real models, uploads them to Aiden's account, checks preload Success, and records them as verified in content/assets.json. That is 29:
- Keeper_heavy, Keeper_fine, Keeper_sheen;
- Compost_garden, Compost_worm, Compost_prize;
- Trouble_crow, Trouble_beetles, Trouble_weeds, Trouble_runner, Trouble_snail, Trouble_chill;
- Tool_scarecrow, Tool_covers;
- Giver_pip, Giver_fern, Giver_theo, Giver_mabel (from the 4.1.3 rigs);
- Leaf, LeafEmpty;
- Heart (to author: a 0.25-grid voxel heart, 8 x 7 voxels, in Marmalade's CatHeart red);
- 8 Keepsake_<giver>_<tier>.

## Player Data

Store: `GiantPumpkinPlayer_v1` (unchanged). Schema **v5, additive**, on Drop 4.2's v4 (drafts/d42/PlayerSchema.luau, 275 lines). Revision 2 changes nothing here.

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
- SEED_NESTED_FIELDS + errands (one level deep, as fair: a seat given replaces that seat, and reconcile zero-fills it);
- SEED_TOP_FIELDS + careNightDay;
- devSession shows errands, favours, tools, careNightDay, and each slot's keeper, care and compost;
- the save path is untouched; reconcile already handles nested whole numbers, sets and whole maps.

**PlayerData (Drop 6):** only the header's Writers line:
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

**Never saved:** troubles, the pour's hold, the babies' and Sheen's looks (derived), the covers' lift, the pending thanks, Pip's asked-this-session keys, and CareFirst's once-per-session flag.

**What an old save becomes:**
- On 5.2 and later, a v4 profile migrates once, with every v4 field equal and the new fields at their defaults. v3, v2 and v1 reach v5 in one load (3 → 4 → 5).
- **Drop 5 and older builds read a v5 save as `OUTCOME_NEWER`:** DataState "Unsaved", nothing saves, and developer-product receipts wait until a v5 server serves them, so none are lost or doubled.
- After Drop 5.2, restoring Drop 5 is therefore not an undo for anyone who joined. The undo is the Audience switch (Private) plus a roll-forward; restart servers after Alt+P.
- Drop 6 changes no schema, so restoring Drop 5.2's version is a **clean** undo for Drop 6.

**Packaging, protection option D again: Drop 5.2 "the save update".**
- It contains PlayerSchema v5 and PlayerData's lists only. Every other script is byte-identical to Drop 5's live mirror, and nothing on screen changes.
- Its path:
  - drafted and reviewed on paper by Sun 1 Nov (drafts/d52/);
  - written Fri 6 Nov on Drop 5's verified live code;
  - drilled (D27), gated and preflighted;
  - published by Aiden's Alt+P around Sat 7 Nov.
- After it is verified live: `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version <5.2's version> --staged-commit <5.2's mirror commit>`.
- PlayerSchema.luau is frozen from that snapshot. Drop 6 never touches it, and any byte change reads S2 until a v6.

**Schema-guard:** 5.2's mirror-gate shows v5 over the v4 snapshot. S2 stays clean because the version moved, and S3 is satisfied by `MIGRATIONS[4]` (hasMigrationFrom(4)). Drop 6's gate finds the v5 hash unchanged.

**Unsure about the schema:** no. It is one additive migration, with a drill and S2/S3.

## Monetization and Policy

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| none new | — | ProcessReceipt, the ledger, the pass effects and the 7 ids are unchanged | unchanged | none |

- **Aiden's OK of 2026-10-22 covers what money now reaches:**
  - the Brass Can doubles a pour's growth seconds, never its care, and its blurb "Every watering counts double" stays true;
  - coins buy compost, a scarecrow and covers, which add care and so weight;
  - the weekly race already counts passes and boosts, and now care too;
  - the Prize Pumpkin stays purchase-proof (no care, keeper, pour or trouble reaches it).
- Instant Grow and 2x Growth still add growth time. Care multiplies the weight of all growth, bought or not, as a crop's K does. No product, price, blurb or grant changes.
- No Robux compost or tool exists. Tool and compost prices are in coins (memo 4.3, approved).
- No countdown sits beside a Robux price. Errands say "tomorrow", never a time.

## World Layout

- **Ground, lighting, streaming:** unchanged (ClockTime 16.5, Brightness 2.2, 18 PointLights). StreamingEnabled stays off: Map about 885 + the client-local line 290 = 1,175, under B8's 1,200 even counted together.
- **Nothing new glows.** Theo's lantern glass is warm yellow SmoothPlastic, not Neon.
- **The build method is the house one:** `world/d6-90-install.luau` (status, apply, undo, finalize), staged in `ServerStorage.Drop6Stage` with no live tag, with a round trip against a fresh `world/d6-01-baseline.json`. Every write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.

**The patch frame** (architecture-v2-drop3 B3):
- Gates at Patch1 (−44, 0, −48), Patch2 (0, 0, −48), Patch3 (44, 0, −48), looking out +Z; and at Patch4 (−44, 0, 48), Patch5 (0, 0, 48), Patch6 (44, 0, 48), looking out −Z.
- +X_local is right when looking out, so from the walk outside, the left post is local x +6.5 on every patch.
- Slots 1, 3 and 5 lie east of the aisle (x = gate x + 11).
- The free **yard** is the 14 x 14 square opposite Slot 5: x gate−18..gate−4, z ∓81..∓95 (the north row negative).
- Every mark is an **Attachment under `Patch<k>.Gate.ArrivalPoint`** (0 parts), tagged PatchPlayMark, with the WorldCFrame below.

| Mark (MarkKind) | World position (north row k=1-3 / south row k=4-6) | Facing | Holds |
|---|---|---|---|
| ScarecrowMark ("Scarecrow") | (gx − 11, 0, −88) / (gx − 11, 0, 88) | out through the gate (north +Z, yaw 180°; south −Z, yaw 0°) | the Runtime scarecrow, 4.5 x 8 x 2.5 |
| KeepsakeMark_fern ("Keepsake_fern") | (gx − 7, 0, −83) / (gx − 7, 0, 83) | toward the aisle (+X) | Fern_1 (1 x 3 x 1) or Fern_2 (2 x 4.5 x 2) |
| KeepsakeMark_theo ("Keepsake_theo") | (gx − 15, 0, −83) / (gx − 15, 0, 83) | +X | Theo_1 (1 x 4 x 1) or Theo_2 (2.5 x 4.5 x 1) |
| KeepsakeMark_pip ("Keepsake_pip") | (gx − 15.5, 0, −91) / (gx − 15.5, 0, 91) | +X | Pip_1 (1.5 x 1.5 x 1) or Pip_2 (3 x 2 x 2) |
| KeepsakeMark_mabel ("Keepsake_mabel") | (gx − 6.5, 10, −47.9) / (gx + 6.5, 10, 47.9). This is the outer face of the gate's left post as you face the gate from the walk, patch frame (+6.5, 10, −0.1): the west post on the north row, the east post on the south row | out of the patch (north +Z, south −Z) | Mabel_1 (1.5 x 2.5 x 0.5) or Mabel_2 (2.5 x 4 x 0.5), centred on the mark, back flat on the post |

gx is the patch's gate x (−44, 0, 44).
- Example, Patch1: ScarecrowMark (−55, 0, −88); Fern (−51, 0, −83); Theo (−59, 0, −83); Pip (−59.5, 0, −91); Mabel (−50.5, 10, −47.9).
- Example, Patch4: ScarecrowMark (−55, 0, 88); Fern (−51, 0, 83); Theo (−59, 0, 83); Pip (−59.5, 0, 91); Mabel (−37.5, 10, 47.9).

**Rules the world-builder proves on today's dump before applying:**
- Each mark's tier-2 footprint, at its facing, stands ≥ 1 stud from:
  - every other part's box except the floor and Terrain (and, for Mabel's, its own post);
  - the other marks' tier-2 footprints;
  - the scarecrow's box.

  Facing +X puts a keepsake's width along z: Pip_2 is 2 x 3 in x by z, and it keeps 1.25 studs in x from the scarecrow.
- It stands ≥ 2 studs from the aisle (x gx−4..gx+4) and ≥ 1 stud from the fences, the HayBaleStack (gx, ∓95) and the corn (gx ∓ 16, ∓96).
- It stands on the floor (y 0 Terrain in the yard). Mabel's ribbon (tier 2, y 8-12) clears the LanternPost beside the post (1 x 6 x 1, top at most y 7).
- **Sightlines (board #10):**
  - From the walk point (gx, 5.5, ∓42), 6 studs outside the gate's centre, a ray to each tier-2 keepsake's top centre, and to the scarecrow's hat, crosses no other yard piece's box.
  - From the ArrivalPoint's eye (gx, 5.7, ∓72), the same holds for Theo's and Fern's tier-2 tops.
- A mark that fails moves within the yard (Mabel's along its post's face), and the builder reports its final position.

The marks are out of every arrival frame. The SpawnCameraMark looks out of the gate from z_b 35.75, and the yard pieces sit 80°+ off its axis or behind it. The ribbon hangs on the post's outer face, which the arrival camera cannot see. The scarecrow is 8.0 studs tall, inside the 8-stud cone rule; Test 4 checks Patches 3 and 6 in the weigh-in capture.

**On each slot,** positions are in the frame `PumpkinLook.slotPivot(Soil, PromptAnchor)`: the soil's top centre, −Z toward the PromptAnchor and the aisle, +X the frame's right, which is the player's left as they face the pumpkin from the PromptAnchor. D = PumpkinLook.diameterOf(WeightLbs) and R = D/2. All pieces are client-local:

| Piece | Position (studs, slot frame) | Size | Shown to |
|---|---|---|---|
| Babies 1-3 (Heavy, Fine, Sheen) | (r·sin θ, 0, −r·cos θ), θ = +40°, 0°, −40° (BabyAnglesDegrees), r = clamp(R + 1, 2.5, 6.5); facing −Z. Heavy on the player's left | about 1.25-1.5 across | the owner |
| crow (spot "top") | (0.2·D, (5/7)·D, 0), on the body's top beside the stem; faces −Z | 1.5 x 1.25 x 2 | everyone (others' within 80) |
| beetles x3 ("base3") | (−1.2, 0, −(R + 0.9)), (0, 0, −(R + 1.3)), (1.2, 0, −(R + 0.9)); z ≥ −6.5 | 0.75 x 0.5 x 0.75 each | everyone |
| weeds ("corner") | (−4.5, 0, −4.5) | 1.5 x 1.25 x 1.5 | everyone |
| runner ("side") | from (R + 0.2, 0, −1) along +X, 2.5 long, x ≤ 6.8 | 3 x 0.5 x 0.75 | everyone |
| snail ("edge", S4) | (3.5, 0, −5.2) | 1 x 0.75 x 1.25 | everyone |
| chill FrostCap ("cap", S3) | (0, (5/7)·D, 0), ScaleTo(D/7) | 7 x 1.5 x 7 at template size | everyone |
| Cover (S3) | (0, 0, 0), ScaleTo(D/7) | 7.5 x 5.5 x 7.5 at template size | the owner |

The PromptAnchor sits at slot frame (0, 1.5, −6). The weeds, snail and beetles stand 3.6 studs or more from it, so a player standing there never covers them. The middle baby can stand in the avatar's camera shadow (Risk Areas).

**Templates and models** (voxel; colours from the game palette and d5Kit; SmoothPlastic; no Neon):

| Asset | Path | Grid | Size (studs) | Parts | Status |
|---|---|---|---|---|---|
| Scarecrow | ServerStorage.Templates.Scarecrow, from `shared-assets/voxel/models/giant-pumpkin/concepts/Scarecrow.json` | 0.5 | 4.5 x 8 x 2.5, faces −Z | 3 unions (Post, Body, Hat) | Exists (concept: friendly face, no teeth); promote to the models root |
| Baby_heavy / Baby_fine / Baby_sheen_frosted / _golden / _moonlit | ReplicatedStorage.Assets.PatchPlay | 0.25 | 1.5 x 1.0 x 1.5 (squat) / 1.25 x 1.25 x 1.25 | 1 union each | To author (one generator, five recolours) |
| Crow | Assets.PatchPlay.Crow | 0.25 | 1.5 x 1.25 x 2.0; round, cream beak, bright eyes with highlights | 1 | Meshy shape (smart topology, about 5-10 credits within Aiden's standing OK, reported), voxelized |
| Beetle | Assets.PatchPlay.Beetle | 0.25 | 0.75 x 0.5 x 0.75, ladybird red with dots | 1 (x3 clones) | To author |
| Weeds | Assets.PatchPlay.Weeds | 0.25 | 1.5 x 1.25 x 1.5 | 1 | To author |
| Runner | Assets.PatchPlay.Runner | 0.25 | 3 x 0.5 x 0.75, a shoot with a curl | 1 | To author |
| Snail (S4) | Assets.PatchPlay.Snail | 0.25 | 1 x 0.75 x 1.25 | 1 | Meshy shape, voxelized |
| FrostCap (S3) | Assets.PatchPlay.FrostCap | 0.5 | 7 x 1.5 x 7 | 1 | To author |
| Cover (S3) | Assets.PatchPlay.Cover | 0.5 | 7.5 x 5.5 x 7.5, a patchwork quilt | 1 | To author |
| Fern_1 / Fern_2 | Assets.Keepsakes | 0.5 | 1 x 3 x 1 sunflower pot / 2 x 4.5 x 2 tub of sunflowers | 1 each | To author |
| Theo_1 / Theo_2 | Assets.Keepsakes | 0.5 | 1 x 4 x 1 garden lantern / 2.5 x 4.5 x 1 pair | 1 each | To author |
| Mabel_1 / Mabel_2 | Assets.Keepsakes | 0.5 | 1.5 x 2.5 x 0.5 prize ribbon / 2.5 x 4 x 0.5 champion ribbon, in Mabel's mustard #d9b84a with a pumpkin charm | 1 each | To author |
| Pip_1 / Pip_2 | Assets.Keepsakes | 0.5 | 1.5 x 1.5 x 1 seed sack / 3 x 2 x 2 crate of sacks | 1 each | To author |
| WeightTag changes | ServerStorage.Templates.Pumpkin.Body.WeightTag: 180 x 84 (from 180 x 64), paper 150 wide, three rows; `Paper.Details.CareRow.{KeeperIcon, Leaves.Leaf1..Leaf5.Fill, CompostIcon}` | GUI | — | 0 | experience-designer |

The 0.25 grid is the Drop 5 exception (board #9: faces and features on props under 2 studs). The critters and babies are 1.25-2 studs, so a 0.5 grid would give them 2-4 voxels across and no readable face. Each client module preloads its assets in the background at init, never in `Loading.FirstMinuteAssets`, so #92 does not get worse.

**Character and life per piece:**
- **The yard:** the owner's little corner of thanks.
  - Ambient: the scarecrow's hat sways (a CountryMover-style client tween); the sunflowers sway.
  - Reactive: it tips its hat at a shoo and at HelperCare; a keepsake pops in at 5 and 20.
- **The slots:**
  - Ambient: the crow bobs, beetles walk small circles, weeds sway, the snail inches.
  - Reactive: each fix answers with FeatherPuff or LeafPop and "+N lbs"; your own new trouble plays its quiet arrival cue.

### SpawnLocation

`Workspace.Map.Hub.SpawnLocation` at Vector3(0, 1.5, 0) is unchanged. Owners are still placed at their patch's ArrivalPoint, facing plot 1. The arrival frame changes only by babies and covers on the owner's own pumpkins, which are small client-local pieces.

### Tags

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| PatchPlayMark | Attachment | Patches (under each Patch<k>.Gate.ArrivalPoint) | 30 | PatchIndex: number = 1..6; MarkKind: string = "Scarecrow", "Keepsake_pip", "Keepsake_fern", "Keepsake_theo" or "Keepsake_mabel" | PatchCare (scarecrows), Errands (keepsakes), Test 4 | world-builder |
| Patch, PatchSlot, SeasonalDecor, FairNpc, FreePatchDecor, GrowerPumpkin, CountryMover, PrizeBed, FolkMark, CatMark and Drop 5's tags | as built | unchanged | unchanged | unchanged | unchanged | unchanged |

No tag sits under ServerStorage (the staged marks carry `SwapTags`). The Runtime scarecrows and the client pieces carry no tag.

## UI Brief

- **Global rules:** Scale sizing; targets of 44 px or more; text of 14 px or more at 844x390 and 667x375; no TextBox; no Offset on major elements; CoreUISafeInsets.
- **Ownership:**
  - The experience-designer builds every Name below in build mode before the client hunks land, because ActionBubble's `need` errors on a missing button. The designer also sets the LayoutOrder values, the tag's rows and the chip's width.
  - The luau-scripter wires them.
  - The ui-designer polishes after review.
  - ButtonFeel takes the new buttons.

| Job (priority for the phone) | Stable Names | Notes |
|---|---|---|
| Bubble buttons (A6) | `ActionGui.Bubble.Buttons.KeeperButton.{Portrait, Label, KeyHint, Glow}`, `.FixButton.{Icon, Label, TapsLabel, HoldRing, KeyHint, Glow}`, `.CompostButton.{Icon, Label, PriceLabel, KeyHint}` | 44 px or more; design widths in the handoff, for ActionBubble's WIDTH. LayoutOrder Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6 is the only left-to-right order; every other mode's buttons keep theirs. Glow on the KeeperButton until the first pick ever; on the FixButton once, at the session's first trouble |
| The pour gauge | `ActionGui.PourGauge.{Tube.{Fill, GoodBand, PerfectBand, FullMark}, Can, ResultLabel, GainLabel, Hint, PopScale}` | Visible false until a hold. A vertical tube 44 px wide or more and 0.30 of the view height, with bands fixed at 0.45-0.95 (Good) and 0.65-0.8125 (Perfect) of the tube; the fill rises linearly. For where it stands, see "The tube rule" below |
| Care row on the weight tag | `Templates.Pumpkin.Body.WeightTag`: BillboardGui 180 x 84 (from 180 x 64), growing upward; the paper 150 wide; three rows: the weight; `Paper.Details.CareRow.{KeeperIcon, Leaves.Leaf1..Leaf5.Fill, CompostIcon}`; the ripe badge or grow bar | **Server** (GardenService.updateTag) writes each Fill's Size X (the leaf's share) and KeeperIcon and CompostIcon (Image, Visible), on change. **Client** (PatchView, per viewer, A1, A3) owns CareRow.Visible, Leaves.Visible and Paper.Visible. With CareRow hidden, the tag is today's tag with today's bottom edge (Test 5, within 1 px). Far tags beyond 60 studs stay weight-only. Leaves are images (Leaf, LeafEmpty), not glyphs |
| The keeper pick and compost grades | `ActionGui.Picker.{Title, Cards.Card1..Card3.{Portrait, Title, Line, Price.{CoinIcon, Label}, Locked, KeyHint, Glow, PopScale}, CloseButton}` | A ClientState panel "Picker". Cards 64 px or more, at the bottom centre above the move zone. Card order = Content order (Heavy, Fine, Sheen / Garden, Worm, Prize). A locked grade shows Locked with CompostLocked; a cut row is not drawn. The close button is as visible as the cards |
| Trouble taps | The FixButton, plus world taps on the drawn trouble | TapsLabel counts beetles down; HoldRing fills over 0.5 s for weeds |
| The Today panel | `CardGui.Panel` (Drop 5's) gains `.Errands.{Title, Seat_pip, Seat_fern, Seat_theo, Seat_mabel}` and `.CardHeader` over Drop 5's card. Each seat: `{Portrait, Giver, Theme, Ask, Progress.{Bar.Fill, Label}, Reward.{CoinIcon, Label}, Thanks.{Heart, Label}, Refill, ShowMe (pip only), SwapButton (S5: pip, fern, theo; hidden on intro rows)}` | Errands first, the Fair Card below. The panel scrolls at 667x375 (inset None, as decision 16's flicker fix); CardTitle reads "Today"; seats 56 px or more tall. A finished seat's Ask reads SeatDone "Thank you!", with Refill "New errand tomorrow". Thanks.Label reads "{n} thank-yous · {n} more for a keepsake" (only "{n} thank-yous" after the last tier); the heart is the Heart portrait. No countdowns |
| The errand chip | `HudGui.GoalChip` | 300 px design width at 844x390 for every kind (from 274), so 29-character errand lines fit at 15 px. The Errand kind shows the giver's portrait, ChipText and a bar (Hud's bar kinds + "Errand"); a tap opens the Today panel at the errands |
| The satchel line | `SatchelGui.Satchel.Pages.RibbonsPage.FairCard.ErrandsLabel` | "Errands: 2 of 4 done today"; OpenButton opens Today |
| The stall | `StallGui.Stall.Cards.ToolTemplate.{Portrait, NameLabel, EffectLabel, BuyButton.{Face, Price, Coin}, OwnedBadge, PopScale}` (Visible false), cloned as `Tool_scarecrow`, `Tool_covers`; `StallGui.Stall.Cards.RowTemplate.PipBadge` (ImageLabel, the Giver_pip portrait, Visible false, 20 px or more, a corner clear of the price, not a button) | Tool cards come after the crop cards in the sideways list (LayoutOrder 100+), hidden until PlayStage 2, dimmed when unaffordable (the seed cards' rule); OwnedBadge replaces the button. PipBadge shows on `Card_<cropId>` while Pip's seat asks for that crop |

**The tube rule** (board #2):
- **Who places it.** ActionBubble.place() places the tube every frame while `PourGauge.shownSlot()` is the focused slot, in the bubble's own pixel space. The side is chosen at the hold's begin and kept until the tube leaves.
- **Away.** The tube stands beside the held pumpkin, on the side away from the bubble. Its near edge is Gauge.GapPx outside the pumpkin's projected edge, and its top is level with the pumpkin's top, so it never covers the tag.
- **Between.** When Away meets the thumbstick zone on touch or leaves the screen, the tube stands between the pumpkin and the bubble, its edge Gauge.GapPx from the bubble's near edge.
- **Then, as for the bubble itself:**
  - its top stays under every HUD row piece that shows;
  - its bottom stays inside Bubble.EdgeMarginPx;
  - it is lifted off the jump zone on touch;
  - it never covers the bubble.
- **Hook:** TubeSide.
- **References:** the board's gold-moment frame (Away) and the visit's 1:10 (Between).

## Script Modifications

CURRENTLY is today's mirror (2748546). Drop 5, 5.2 and build 2 move several of these first; see "How to read".

**GardenService**
- CURRENTLY: 2,091 lines; unchanged by Drop 5's blueprint.
- CHANGE:
  1. require CareRules and PatchPlay;
  2. `weightOf` → `CareRules.weightOf` (bit-identical for care 0 and no Heavy);
  3. `isRipe` and `ripePct` use `CareRules.ripeValue` (Fine's value);
  4. the sale uses `CareRules.saleCoins`;
  5. `rollMutation(profile, ageSeconds, sheenLook?)` and `pickLook(festival, sheenLook?)` multiply the Sheen look's share by Keepers.SheenShare after SeasonService.lookMultiplier;
  6. onHarvest passes `CareRules.sheenLook(slot.plantedAt, index)` when slot.keeper is Sheen;
  7. onPlant and onHarvest set keeper, care and compost to 0 inside their existing updates;
  8. onWater takes seconds and cooldown from `_careRules.tapWater(player, profile, brass)` (default: today's);
  9. refreshSlots writes Keeper, Care, Compost, BabiesAt and PerfectGainLbs, and WaterGainLbs from the tap rule's seconds;
  10. updateTag writes CareRow.Leaves.Leaf1..5.Fill (Size X = the leaf's share of LeafPerMille), KeeperIcon and CompostIcon (Image, Visible), on change. It never writes CareRow.Visible, Leaves.Visible or Paper.Visible; those are the client's, as Details.Visible is today;
  11. `GardenService.setCareRules(rules)`; `GardenService.addHarvestListener(fn)`, called after the harvest group and publish, each in pcall, with { slot, cropId, cropIndex, lbs, keeper, care, compost, mutationId, plantedAt }; `GardenService.ownsPass(player, key)`; `GardenService.isRipe` stays public for PatchCare's compost check;
  12. checkConfig asserts the new Messages rows and notes a missing CareRow piece as optional (noteMissing), like WeightTag v2's pieces.
- READS: Balance.PatchPlay, Content.Keepers, SheenLooks.
- EDGE CASES:
  - with PatchCare absent or failed, the defaults keep today's water and stage 0;
  - a v5 profile with all zeros weighs and sells as today;
  - the guaranteed Golden ignores Sheen;
  - a listener error costs only that listener.
- INTERACTION: the weigh-off, the race, the records and the Index all receive lbs with care. Locals stay far under the 200 limit (+3).

**PatchCare and ErrandService (new):** as in Scripts Detail.
- Garden_Compost's "growing" check reads `GardenService.isRipe` on the settled copy in the same update.
- ErrandService matches every event before any refill. An intro row refuses Errand_Swap.

**Main**
- CHANGE:
  - REQUIRED_REMOTES + 6 (+ Errand_Swap with S5);
  - RUNTIME_SUBFOLDERS + "Helpers";
  - requires and inits ErrandService then PatchCare, after Drop 5's services;
  - join and leave as in Service Architecture;
  - DevHooks ops `Play` (State <player>, Trouble <player> <slot> <troubleIndex>, Credit <player>) and `Errands` (State <player>, Refill <player>).
- EDGE CASES: a cut S5 removes Errand_Swap from the list and sets its Content row's `enabled` false.

**Analytics**
- CHANGE: Custom + PourSplash, PourGood, PourPerfect, KeeperHeavy, KeeperFine, KeeperSheen, WeighSteady (counters), CareAtWeighIn (per mille), TroubleFixed (trouble index), ErrandDone (giver index), ErrandsOpened (counter), CompostDug (grade), ToolBought (tool index): 30 of 100.
- Economy SKUs: Errand_<giver> (Gameplay Source x4), Compost_<id> (Gameplay Sink x3), Tool_<id> (Shop Sink x2): 81 of 100.

**PlayerSchema, PlayerData:** see Player Data (Drop 5.2). Drop 6 touches only PlayerData's header.

**Balance, Content, Portraits:** the rows in Config. Content's header names the Drop 6 rows.

**ClientState**
- CHANGE:
  - RemoteSet + 6;
  - Guis unchanged (ActionGui and CardGui exist);
  - a "Play" section (PlayStage, Tool_*, Errand*, Thanks_*, FolkKeepsake_*), and SHARED_EXACT + PatchPlayOpen;
  - SlotState + keeper, care, compost, babiesAt, perfectGain, troubleKind, troubleId, troubleUntil, troubleTaps;
  - getters:
    - `play()`, `errands()`, `thanksTotal()`;
    - `canPour(slot)`, `canKeep(slot)`, `canFix(slot)`;
    - `canCompost(slot, grade)` (growing included);
    - `waterCooldown()` (120 while the pour is on, else Garden.WaterCooldownSeconds).
- EDGE CASES: a missing attribute reads 0 or false (closed).

**ActionBubble**
- CHANGE:
  - WIDTH and LABEL_COPY + the three buttons;
  - render's Pumpkin branch builds the applicable set and shows the first Bubble.MaxButtons of Bubble.PumpkinButtonPriority. The shown buttons stand by their GUI LayoutOrder (A6), which render never writes;
  - the `Buttons` hook (the shown buttons, left to right);
  - renderRing uses `ClientState.waterCooldown()`; with the pour on, GainLabel shows PerfectGainLbs in gold;
  - the WaterButton's InputBegan and the WaterPrompt's PromptTriggered call `PourGauge.begin(slot, input)` while `PourGauge.active()`, else today's `water`. The release is PourGauge's (A2);
  - setPrompts keeps the BoostPrompt on by canBoost, not by the shown set (today's rule, kept), so F boosts while Boost waits;
  - the FixButton calls `Troubles.fix`, and Q/ButtonY bind while it shows;
  - Keeper and Compost call `Keepers.openPicker`;
  - every action on a covered slot first calls `Troubles.liftCover(slot)`;
  - glows (setGlow): the KeeperButton while Thanks_theo is 0; the FixButton once, on the session's first trouble;
  - place() also places ActionGui.PourGauge by the tube rule while `PourGauge.shownSlot()` is the focused slot, with its own HUD-row, move-zone and jump-zone tests, and writes TubeSide;
  - the focus is held on the held slot while the gauge shows.
- EDGE CASES:
  - `need` errors on a missing button, so the GUI lands first (Build Order);
  - TriggerEnded's behaviour on a HoldDuration-0 prompt is proved in play; UserInputService.InputEnded for the input that began the hold is the release's fallback for every input;
  - #75 (E works only while the prompt's part is on screen) is inherited by R; the button always works;
  - a bubble that flips sides during a hold keeps the tube's side from the begin.

**GoalPicker**
- CHANGE:
  - `GoalPicker.setErrandSource({ introduced, spotlightUntil, best, openPanel })` (FairCard's pattern; GoalPicker never requires Errands);
  - Goal.kind + "Errand"; candidates + the source's best (standing = GoalBase + GoalPerShare x share, or 1.0 in the spotlight);
  - TIE_ORDER: Ribbon 1, Prize 2, Plot 3, Errand 4, FairCard 5, Index 6;
  - isDone / doneView for Errand; `noteErrandDone(text)` (a "done" view after the moment, then a re-pick); a tap opens the panel.
- EDGE CASES: no source means no Errand goal; sold 0 still shows FirstRibbon only.

**Hud**
- CHANGE: the bar kinds gain "Errand" (Drop 5 added "FairCard"). Nothing else. The chip's 300-px width is the GUI's, and relayout handles the size.

**FolkTalk**
- CHANGE:
  - `FolkTalk.setAskSource(fn(folkId) -> string?)`: on a request (Say hello, E, a tap) to a speaker with an ask, the ask replaces the next pool line, if it was not said in the last AskRepeatSeconds;
  - `FolkTalk.thank(folkId, key)`:
    - plays a priority reaction line now, within ThanksSayStuds;
    - if the giver is out of reach, or the line drops after Npc.PriorityWaitSeconds, it becomes that giver's pending thanks (one per giver, replaced by a newer one);
    - the pending thanks plays as a priority line at the giver's next Notice (FairFolk), then clears; it lives in session memory only.
- EDGE CASES:
  - the 50-character card and every gap rule hold;
  - a closed fair or a closed Pumpkin Play gives no ask;
  - a pending thanks is dropped at leave, and one asked for by Say hello plays as the answer.

**FairLife**
- CHANGE: `FairLife.setKeeperLineSource(fn: () -> (string?, ClientState.Values?))`. In onSecond's new-visit beat (within Npc.WaveStuds of the keeper's home), a key the source returns (KeeperErrandThanks, or KeeperAskCrop with { crop }) is said in place of KeeperHello and KeeperNewVariety; nil says today's line. FairLife never requires Errands.
- EDGE CASES:
  - keeperBusy (Marmalade's beat) holds the wave as today, not the line;
  - a source that errors falls back to today's line for the session;
  - a pending Pip thanks takes the walk-up first, and his ask waits for the next walk-up.

**PatchView**
- CHANGE:
  - **The care row per viewer,** once a second in renderTags, for every tag in Runtime.Pumpkins:
    - Leaves.Visible = (an own slot and PlayStage ≥ 1) or (another player's slot whose PatchSlot model has Care > 0);
    - CareRow.Visible = Leaves.Visible or KeeperIcon.Visible or CompostIcon.Visible;
    - all false while PatchPlayOpen is false;
    - Showcase tags never show the row.
  - **A covered own slot** (Troubles.covered) keeps its tag's Paper.Visible false until Troubles.coverLifted. Its welcome-back float waits for the lift.
  - requires Troubles.
- EDGE CASES:
  - with no covers, the floats play as today;
  - a tag cloned after the pass picks up the rule within a second;
  - far tags hide Details as today.

**Stall**
- CHANGE:
  - clones ToolTemplate per Content.Tools row;
  - fires Shop_BuyTool(index) after the server's own rule (stage ≥ 2, not owned, enough coins);
  - Tool_<id> confirms; the cards are hidden below stage 2;
  - `Card_<cropId>.PipBadge` is Visible while ErrandRow_pip is pip_crop, the seat is open, and ErrandTarget_pip is that crop's index;
  - revision 1's ask at stall open is struck; Pip asks on the walk-up (FairLife).

**Satchel**
- CHANGE: the gift pop also waits while `ClientState.openPanelName()` is "Picker" and while `PourGauge.holding()` (#73's spirit).

**RibbonsPage**
- CHANGE: the compact card's ErrandsLabel.

**Notify**
- CHANGE:
  - rows 39-46 are routed to PourGauge (39), Troubles (40, 43), Keepers (41, 42), Errands (44, 45) and Stall (46);
  - the KeepsakeNew notice uses the calm notice card;
  - CareFirst (A7), from rows 39 and 43.

**Sfx**
- CHANGE: GROUP_OF + the eight keys:
  - Ui: PourFill, PourPerfect, KeeperPick;
  - World: TroubleShoo, TroubleFix, CompostDig, TroubleArriveCrow, TroubleArrive.

**FairClient**
- CHANGE:
  - REMOTE_NAMES + 6; SHARED_NAMES + CareRules, ErrandRules; CLIENT_FX_FOLDERS + "PatchPlay";
  - requires and starts PourGauge, Troubles, Keepers and Errands after Drop 5's modules and before the yield registration (Notify last);
  - render steps + PourGauge, Troubles, Keepers, before Hud;
  - second steps + Errands, Troubles, Keepers.

**FairCard (Drop 5's)**
- CHANGE: introDue adds "PlayStage == 0 or Thanks total ≥ 1" (A7).

**Unchanged:**
- ShopService, MonetizationService, ContestService, StageService, SeasonService, StandingsService, RateLimiter, ShopSecrets;
- Products, PumpkinLook, RibbonLadder, SeasonCalendar;
- FairFolk, WeighIn, WeighQueue, Podium, ContestCard, CountrysideLife, GrowerBeds;
- Season, SeasonPage, Trail, Fx, LoadingScreen, CatRules, StallCat;
- Drop 5's and build 2's modules, except FairCard.

## Existing System Interactions

| System | How Pumpkin Play touches it | Edge cases |
|---|---|---|
| Growth, sale, ripeness (GardenService) | CareRules multipliers | Care 0 and no Heavy equal v723 bit for bit (D29); a closed server never writes care |
| Water | The tap rule | Before step 6 and when closed, exactly today's; the ring counts the real cooldown |
| The weigh-in show (StageService, WeighIn) | None: StageService switches the tag off on the scale, as today | No code change, and no care row on the scale |
| The weigh-off (ContestService) | Entries in lbs with care | The growers' fixed weights are beaten sooner |
| The weekly race (SeasonService.onHarvest, StandingsService) | Counts care, with passes and boosts (Aiden's OK) | WeekRaceNote is unchanged and still true |
| The Prize Pumpkin (SeasonService, Season) | Untouched; its tag never shows a care row | D13 re-run |
| Ribbons, Records, Index | In lbs with care | Rungs are reached sooner (small inflation) |
| Welcome back | Growth floats as today; HelperCare after them | A quilt holds its slot's float and tag until the lift |
| Drop 5's Fair Card | One Today panel; errands never punch the card; the card's intro waits for the first thank-you | PlayStage 0 keeps Drop 5's behaviour |
| Drop 5's rounds | Troubles only in your own patch | A round elsewhere spawns none |
| The moment lock | Trouble arrivals and their cue, the Picker, the done line and CareFirst wait for busy() | A weigh-in's 6 s sits inside a trouble's 75 s |
| ActionBubble offers | Slots outrank providers (unchanged); at most 3 buttons in Pumpkin mode, in one LayoutOrder | Boost waits while two of Keeper, Fix and Weigh apply |
| FolkTalk, FairLife | Asks (Fern, Theo, Mabel on a request; Pip on the walk-up); thanks (now, or at the next pass); the host's intro | The line gaps hold; one pending thanks per giver |
| The stall | Tool cards; Pip's badge on the asked seed | The ask no longer plays at open |
| Satchel gift pop | Waits for the Picker and a hold | — |
| Analytics | 30 of 100 custom names; 81 of 100 SKUs | — |
| Build 2 | Rebased on its mirror; the keepsakes set is shared ("folk_" ids); Mabel's ribbon on the left post, build 2's medals on the rail; the HUD clarity drop lands first | No schema change in build 2 |

## The live switch: Balance.PatchPlay.LiveEnabled

- **Built behind it, false until release.** `PatchPlay.isOpen()` is true in Studio (unless DevSimulateLive) and on a live server only once LiveEnabled is true.
- **When closed:**
  - `PatchPlayOpen` is false and PlayStage is 0;
  - Garden_Water is today's;
  - every new remote refuses;
  - no seats open, no troubles spawn, no helper credit runs;
  - BabiesAt and PerfectGainLbs are 0;
  - no tool cards, no new buttons, no Errand goal, no Pip badge or ask;
  - no care row on any tag;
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
- the board's rules: the tube placement, the babies' order, Pip's walk-up ask and badge, the pending thanks, the tag's three rows and per-viewer rule, the 300-px chip, the heart, the marks' swap, the arrival cue, and CareFirst;
- the client modules and the modified list above.

**SHOULD.** S1, the Prize pour, is out, waiting for next season. The rest are cut from the last listed up (S7, then S6):
- **S2** Worm and Prize compost. Garden stays; the rows go `enabled = false`.
- **S3** covers and the chill trouble.
- **S4** snails and the evening ties.
- **S5** the errand swap: Errand_Swap and the SwapButton are not built.
- **S6** the second keepsake tier at 20 thank-yous. Tier 1 is MUST.
- **S7** a loading-programme row, "Your patch needs you" (one LoadingCards row with the "dates" rule, one picture).

The cut decision is Mon 16 Nov.

## Timeline and Build Order

Every Studio write chunk asserts GameId 10770294697 and PlaceId 94361761899405. Play sessions run one at a time under `ServerStorage.DevPlayLock`, at most 5 minutes each. No window scripts run while Aiden is at the machine. Alt+P is Aiden's.

0. **Thu 22 Oct to Sun 1 Nov: paper and art only.** Studio holds 4.1.4, then Drop 4.2, then Drop 5.
   - this blueprint (revision 2);
   - the board is done (216, answered 2026-10-22). The experience-designer's handoff comes from this revision: every UI Brief Name, the tag's rows, the chip's width, the PipBadge and the heart;
   - the offline voxel models above (voxlib generators, d5-17 0/0/0, renders);
   - the Meshy crow and snail (standing OK, spend reported);
   - the 29 portraits (GM);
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
   - world-builder: the d6-01 baseline, then the d6-90 stage (30 marks, Templates.Scarecrow, Assets.PatchPlay, Assets.Keepsakes, the WeightTag's rows), the proofs (sightlines included) and the round trip;
   - experience-designer, build mode: every UI Brief Name, the WeightTag pieces, the chip's width and the LayoutOrder values;
   - luau-scripter: the reviewed server drafts written behind LiveEnabled false; mirror + gate.
6. **Sun 15 Nov:**
   - the server parts of drills D28-D33;
   - luau-scripter: the client modules and the modified list; a cross-check of the 7 literal FireServer sites.
7. **Mon 16 Nov:**
   - the cut decision (S2-S7 by readiness);
   - luau-reviewer's client lens until PASS;
   - the ui-designer's finisher pass.
8. **Tue 17 Nov:** roblox-playtester 8/8; the drills' client parts and re-runs; the walkthrough; blind play.
9. **Wed 18 Nov:** fresh eyes; the look pass; the board from real captures.
10. **Thu 19 Nov:**
    - clean-up and preflight: no Dev* (DevSeasonClock, DevTroubleAuto, DevSimulateLive), helpers removed, the d6-90 state recorded, no PourTest in the place file;
    - **the last write: `PatchPlay.LiveEnabled = true`**, read by the reviewer, then mirror and gate;
    - the ready message.
11. **Fri 20 Nov:** Aiden's Alt+P (latest Tue 24 Nov); restart; live checks; d6-90 finalize after it is verified live.
- **Fallback:** if build 2 runs to its deadline, Drop 6 moves to Tue 1 Dec and opens the Frost Fair. Drop 5.2 does not move.

## Part Budget

| Line | Today (209b) | After Drop 5's stage B (plan) | Drop 6 | Line (cap) | Notes |
|---|---|---|---|---|---|
| Map | 844 | about 885: 883 planned + 4 PatchHedge caps − 3 parked cat + 1 guard; ≤ 890 with Drop 5's guard reserve | +0 | 900 | The 30 marks are Attachments; build 2's own pieces are budgeted by build 2 inside the same line |
| Patches folder | 273 | 273 | +0 | 274 | — |
| Runtime, server | ≤ 222 | ≤ 227 (Drop 5's mystery pumpkin) | +18 at most (6 scarecrows x 3 unions) | — | Only for present owners with a scarecrow |
| Client-local | measured about 120 (4.1's 112 + Marmalade's 8 unions) | + 85 at Drop 5's caps | + 62 at caps: babies 15 (5 slots x 3), troubles 18 (own 2 x 3 + others 4 x 3), covers 5, keepsakes 24 (6 patches x 4) | 290 (unchanged) | 120 + 85 + 62 = 267 with every cap reached at once; Test 7 measures the busiest real scene ≤ 290 |
| Per-frame movers | 4.1's 32 | ≤ 86 | + 6 (drawn troubles) | ≤ 92 | One BulkMoveTo per module per frame |
| Templates, Assets, Drop6Stage | not counted | — | — | — | As before; the tag's rows, the chip, the badge and the heart are GUI, 0 parts |

Total: 885 of the 900 Map line, with a reserve of 15. The Map plus the client-local line is 1,175, under 1,200.

## Analytics: measuring memo 11's targets

| Target (memo 11) | Measured by | Line (target or watch) | Read where |
|---|---|---|---|
| Perfect-pour share | PourSplash, PourGood, PourPerfect counters (PatchCare) | Watch 25-60%: over 80% means the band is too easy, under 15% too hard; one Balance row moves it | Creator Hub custom events, 7 days from release |
| Care at the weigh-in | CareAtWeighIn (per mille, every weigh from stage 2) | Watch: median 100-250 on kept pumpkins | Same |
| The keeper split | KeeperHeavy, KeeperFine, KeeperSheen counters; WeighSteady | **No keeper above 70%** (memo 11); WeighSteady under 10% of weighs from stage 2 | Same |
| Errands per player-day | ErrandDone (count / DAU); ErrandsOpened (intro reach) | Watch: ≥ 2 a player-day; intro reach ≥ 60% of new players | Same |
| D1 retention | Creator Hub Retention (the D1 cohort of the release day and the week after) | **≥ 15%** (memo 11; median D1 is 10.3%) | Creator Hub, read-only in Aiden's Chrome, as the Drop 4 baseline was |
| Median session | Creator Hub Engagement (session time) | **≥ 12 min** (median 9.8) | Same |
| Coins (inflation x1.4-1.9) | Economy SKUs Errand_*, Compost_*, Tool_*, with the existing Sale_ and Seed_ | Watch: errand sources ≤ 15% of all coin sources; compost and tools ≥ 5% of sinks | Creator Hub Economy |

The GM records the 7-day read in the release record. Every lever is a Balance row.

## PLAY-TEST WALKTHROUGH

Goal: As a returning player with a best of 1,160 lbs, on the day Pumpkin Play opens: see the errands arrive, plant a Peanut Pumpkin, pick a Heavy keeper, dig Garden compost while it grows, pour it Perfect, shoo a crow, boost it ripe and weigh it, so that Theo's, Fern's and Mabel's first errands are done and thanked.

Proof: `Players.<name>` attributes `Thanks_theo` = 1, `Thanks_fern` = 1 and `Thanks_mabel` = 1 (all written by ErrandService)
       expected within 5 seconds of the weigh's result.
- Before the weigh, `Workspace.Map.Patches.Patch1.Slot1` reads `Keeper` = 1, `Compost` = 1 and `Care` = 35 (GardenService).
- Backup: leaderstats Coins ≥ 6,460 (5,000 + 100 + 200 + 4,160 − 3,000 for the compost), plus the sale (about 61,000 at 1,220 lbs).
- Read with execute_luau, datamodel_type "Server".

Why the counts stay exactly 1:
- Day 20777's Theo row asks for a Sheen ((20777 % 3) + 1 = 3).
- Fern's refill is fern_shoo (need 2).
- Mabel's refill asks for 1,090 lbs (90% of the new 1,220-lb best), and the weigh that finished her first errand never counts toward it (A5).
- Pip asks for a fall variety, and the Peanut is not one.

So no second errand can finish.

Why a Peanut: a best of 1,160 makes Mabel ask for 1,040 lbs. A Jarrahdale reaches at most about 897 lbs on three boosts (MaxInstantGrowsPerPlanting 3). A Peanut (K 75) reaches about 1,220 lbs with the Heavy keeper and 35 care: 75 x sqrt(187.5) x 1.035 x 1.15.

Prep (Game Master, Edit; everything is removed at clean-up):
- ServerStorage `DevSeasonClock` = 1795199400: Fri 20 Nov 2026 18:30 UTC, the encore week, UTC day 20777, with no fair evening until 19:07:30;
- ServerStorage `DevTroubleAuto` = false (no natural troubles; DevHooks spawns one);
- Memory mode; **no** DevSimulateLive;
- `DevSeedJson` = `{"tutorialStep":6,"coins":5000,"growTokens":3,"goldenDone":true,"seeds":{"peanut":1},"records":{"harvests":6,"heaviestLbs":1160,"heaviestCrop":"jarrahdale","heaviestMutation":"","coinsEarned":6000}}`
  - Six harvests meet IntroFallbackHarvests, so the seats open at join.
  - goldenDone keeps the guaranteed Golden out.
  - Mabel's target is max(60, floor(0.9 x 1160 / 10) x 10) = 1,040, reward 4,160.
  - The Garden compost on a Peanut costs max(50, floor(0.10 x 30,000)) = 3,000;
- helpers installed; RenderStepped > 0 checked before play.

Controls:
- E: ActionPrompt (plant, weigh).
- R: WaterPrompt (pour; held).
- F: BoostPrompt (Instant Grow).
- Q: the FixButton's key.
- 1/2/3: Picker cards; Backspace closes the Picker.
- Buttons by path:
  - `PlayerGui.ActionGui.Bubble.Buttons.KeeperButton`, `.CompostButton`, `.FixButton`, `.WaterButton`;
  - `PlayerGui.ActionGui.Picker.Cards.Card1`, `PlayerGui.ActionGui.Picker.CloseButton`;
  - `PlayerGui.HudGui.GoalChip` (opens Today), `PlayerGui.CardGui.Panel.CloseButton`.
- Pour transport (Studio only, Client): `Workspace.ClientFx.PatchPlay.PourTest:Fire("hold", 1.17, 1)` calls the same begin and release as the WaterButton. The MCP cannot hold a key for a timed 1.17 s, so this is the documented transport; report each use.
- character_navigation at speed 1. Patch 1 is reached from the east via (−3, 1, −40) (decision 51).

Hazards per zone: Workspace.Map.Patches: none. All other zones: none. People never collide.

Steps:
1. Start play; spawn at `Workspace.Map.Hub.SpawnLocation`, placed at `Workspace.Map.Patches.Patch1.Gate.ArrivalPoint`. Within 10 s expect (Server):
   - ReplicatedStorage `PatchPlayOpen` true;
   - Player `PlayStage` 2;
   - `ErrandRow_fern` 2, `ErrandRow_theo` 7, `ErrandRow_mabel` 9, `ErrandRow_pip` 1;
   - `ErrandTarget_mabel` 1040, `ErrandReward_mabel` 4160;
   - every `Thanks_*` 0.
2. Stand idle 4 s within 40 studs of the ArrivalPoint. Within 20 s expect `Workspace.Map.Hub.People.Host` LastLineKey "HostErrands" and `PlayerGui.HudGui.GoalChip` GoalKind "Errand".
3. Navigate to `Workspace.Map.Patches.Patch1.Slot1.PromptAnchor`; expect `ActionGui.Bubble` Mode "EmptyPlot". Press E. Expect Slot1 `Crop` "peanut", `Keeper` 0, `BabiesAt` > 0.
4. Wait 9 s. Expect `Workspace.ClientFx.PatchPlay` Babies ≥ 3 and the Bubble `Buttons` hook "Keeper,Water,Boost". Click `PlayerGui.ActionGui.Bubble.Buttons.KeeperButton`; expect `ActionGui.Picker` Visible, PickerKind "Keeper". Click `PlayerGui.ActionGui.Picker.Cards.Card1`. Within 2 s expect:
   - Slot1 `Keeper` 1;
   - `Thanks_theo` 1;
   - `ErrandRow_theo` 8 (refilled at once);
   - `PlayStage` 3.
5. Expect the Bubble `Buttons` hook "Compost,Water,Boost", with CompostButton, WaterButton and BoostButton standing in that order left to right (AbsolutePosition.X rising). Click `PlayerGui.ActionGui.Bubble.Buttons.CompostButton`; expect `ActionGui.Picker` PickerKind "Compost". Click `PlayerGui.ActionGui.Picker.Cards.Card1` (Garden). Within 2 s expect Slot1 `Compost` 1 and leaderstats Coins 2,100 (5,000 + Theo's 100 − 3,000).
6. Transport: `PourTest:Fire("hold", 1.17, 1)`. Within 2 s expect:
   - `ActionGui.PourGauge` PourTier 3, and TubeSide "Away" or "Between";
   - Slot1 `Care` 15, and `WaterReadyAt` about now + 120;
   - `Thanks_fern` 1;
   - `ErrandRow_fern` 4.
7. GM (Server): DevHooks `Play Trouble <name> 1 1`. Expect Slot1 `TroubleKind` 1, `TroubleTaps` 1, and the Bubble `Buttons` hook "Fix,Water,Boost". Click `PlayerGui.ActionGui.Bubble.Buttons.FixButton`. Within 2 s expect:
   - Slot1 `TroubleKind` 0, `Care` 35;
   - `ErrandProgress_fern` 1.
8. Press F three times, at least 0.5 s apart. Expect:
   - Slot1 `InstantGrows` 3;
   - `WeightLbs` ≥ 1,040 (about 1,220);
   - `Ripe` true;
   - the Bubble `Buttons` hook "Water,Weigh": Weigh at the right end, and Compost never returns on a ripe pumpkin.
9. Press E (Weigh). After the weigh-in, within 5 s of the Harvest row, expect **`Thanks_mabel` 1, `Thanks_theo` 1, `Thanks_fern` 1**, and leaderstats Coins ≥ 6,460 plus the sale.

Abort if:
- `PatchPlayOpen` is false, or `PlayStage` is not 2, within 20 s of spawn (the switch or the seed is wrong);
- `BabiesAt` stays 0, or no babies are drawn 10 s after planting;
- the CompostButton is not shown in step 5, or the Garden dig leaves Coins other than 2,100;
- the transport gives no PourResult within 3 s;
- `Care` is not 35 after step 7;
- any `Thanks_*` rises by more than 1 for one errand (a double pay);
- any error comes from Main, a Service, FairClient or a Client module.

**BLIND PLAY goal** (no instructions, real input only, 10 minutes or 30 rounds, a fresh profile, DevSeasonClock in the encore week):
- Pass:
  - Drop 3's gates (TutorialStep ≥ 5, PumpkinsSold ≥ 1, found through the world);
  - and one of: a Good or Perfect pour (`ActionGui.PourGauge` PourTier ≥ 2), a keeper picked (`Keeper` > 0 on an own slot), or an errand done (`Thanks_*` ≥ 1), with no transport.
- Informational: whether the player noticed the gauge, the leaves, CareFirst, the Today panel or a trouble.

**Fresh eyes.** The 18-frame first 5 minutes, plus 10 Pumpkin Play frames:
1. the errands' intro (host and chip);
2. babies with the KeeperButton (Heavy on the left);
3. the Picker;
4. the tube mid-hold over the gold, beside the pumpkin (Away), plus one Between frame;
5. a Perfect result with a leaf filling, and CareFirst after it on a fresh profile;
6. a crow with the FixButton;
7. the Today panel (hearts and themes);
8. an errand's thank-you (the done line, then the giver's pending thanks as you pass);
9. the stall's tool cards and Pip's badge on the asked seed;
10. lifted covers with the welcome-back float.

Added questions: "What do the leaves on the tag mean?", "What would you do next?", "How many babies do you see?", "Does anything look like gambling or betting?", "Does the crow or the scarecrow look scary?".

Pass: the loop and the next goal are never unclear, the chip does not churn, and no frame reads as gambling or fear.

## Playtester manifest deltas

| Test | Must now find |
|---|---|
| Test 1, structure | Drop 5's and build 2's scripts + 9 at the paths above: ServerScriptService.Services.PatchPlay, PatchCare, ErrandService; ReplicatedStorage.Shared.CareRules, ErrandRules; Client.PourGauge, Troubles, Keepers, Errands. Also: 21 RemoteEvents (22 with S5); ActionGui.Bubble.Buttons + KeeperButton, FixButton, CompostButton; ActionGui.PourGauge and Picker; CardGui.Panel.Errands with four seats, each with Theme and Thanks.Heart; StallGui.Stall.Cards.ToolTemplate and RowTemplate.PipBadge; ServerStorage.Templates.Scarecrow (3 unions); WeightTag CareRow.{KeeperIcon, Leaves.Leaf1..5, CompostIcon}; ReplicatedStorage.Assets.PatchPlay and Keepsakes; Workspace.Runtime.Helpers; 1 SpawnLocation |
| Test 2, substance | `--!strict`. Byte-identical to the base mirror except the modified list; PlayerSchema = Drop 5.2's v5 bytes (MIGRATIONS[1..4]); one ProcessReceipt; every DataStore write pcall'd. CareRules and ErrandRules touch no Instance and read no clock. Every new handler starts RateLimiter → types → range → PatchIndex/canWrite → isOpen and stage → state → reach. No price, amount, position or reward name is read from a client payload. PatchCare reads no pass, product or token except `ownsPass(player, "BrassCan")`, for seconds. Nothing writes care on the Prize. GardenService never writes CareRow.Visible, Leaves.Visible or Paper.Visible. FairLife and FolkTalk never require Errands |
| Test 3, remotes | 21 (22); a handler for every C→S remote; 7 new literal FireServer sites; Garden_Water still fired by ActionBubble; Ui_Notify rows 1-46 with the same layouts on both sides; no string on rows 39-46 |
| Test 4, world | 30 PatchPlayMarks with PatchIndex and MarkKind (5 per patch) at the World Layout positions ± 1 stud: Theo's and Pip's swapped, and Mabel's on the left post seen from the walk (west on the north row, east on the south row). Each footprint clear by the rules; the yard's sightlines from the walk, and Theo's and Fern's from the ArrivalPoint, clear of the other yard pieces. The scarecrow at its mark, facing out, 8 tall, in the weigh-in capture for Patches 3 and 6. #92: the arrival frames of Patch 1 and Patch 4, with babies and covers drawn before LoadingPhase "Done" or absent for 3 s after. The standing view at Patch 1's and Patch 4's Slot1 PromptAnchor, with the avatar and the default follow camera: a fresh planting's three babies at least half visible, Heavy left of Fine left of Sheen. The d6-90 round trip EQUAL; per-folder counts against the Part Budget (Map ≤ 900, Patches ≤ 274) |
| Test 5, UI | The UI Brief Names. Every new button and card ≥ 44 px (Picker cards ≥ 64) at 844x390 and 667x375; text ≥ 14 px. LayoutOrder exactly Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6, with Weigh always the rightmost shown button. The tube rule in both reference situations (TubeSide Away and Between) at both sizes: under the HUD row, off the move and jump zones on touch, never over the bubble or the held pumpkin's tag. The GoalChip 300 px at 844x390, with the row inside the safe area at 667x375 and 29-character lines at ≥ 14 px (if not, C12's alternative). The tag 180 x 84, and a care-less tag identical to today's (bottom edge within 1 px). The Today panel scrolls at 667x375 with no flicker, with hearts, themes and SeatDone. PipBadge on the asked crop's card only. No TextBox; no gambling look (no wheel, reel, needle or odds); the Bubble's `Buttons` never longer than 3 |
| Test 6, tags and config | PatchPlayMark 30. Every new Balance key present and read: BabyAnglesDegrees {40, 0, −40}, Gauge.GapPx 8, Bubble.PumpkinButtonPriority (no PumpkinButtonOrder anywhere). Keepers 3, SheenLooks 3, Composts 3, Troubles 6 (each with arriveSound), Tools 2, Givers 4 (each with themeKey), ErrandKinds 9 (intro flags on fern_perfect1, theo_pick, mabel_lbs), ErrandCropTiers 6, FolkKeepsakes 8, Messages 46. Every filled ask and chip line ≤ 50 / 29 characters at the longest crop and 99,999 lbs. The 29 portraits preload Success; all 8 new Audio ids verified in content/assets.json. `PatchPlay.LiveEnabled` false during the build |
| Test 7, performance | The busiest real scene: a Patch 6 owner with 5 unpicked plantings, 2 troubles, 4 drawn others, covers and six patches' keepsakes, during a 6-boat regatta with kites and parades. Client-local ≤ 290 and per-frame movers ≤ 92; server Heartbeat ≤ 20 ms with six players in their patches and the spawner on; continuous emitters ≤ 60/s; PointLights 18; Map ≤ 900 |
| Test 8, boot | Clean boots at the walkthrough's clock and at Mon 30 Nov 12:00 (season closed; intro by harvests ≥ 3); within 2 s, PatchPlayOpen and PlayStage. **D34** with DevSimulateLive: PatchPlayOpen false, PlayStage 0, Garden_Water today's, every new remote refused, no seats, troubles, babies, care rows, Pip badge or ask, nothing granted |

## Drills (drills-d6.md; Studio play; the GM and luau-scripter)

- **D27, the v5 save** (drills/d27-save-v5.md, D17's shape).
  - *Part 1, on Drop 5's live code:*
    - capture a v4 profile written by Drop 5's code path (Store mode, tag d27: a planted Prize, a punched card, a pennant, a best, keepsakes) as `drills/fixtures/d27-v4-profile.json`;
    - store P5 (exactly what 5.2 will write for this player) raw and rejoin: "Unsaved", Newer, SaveNow refused, a receipt waits, the store untouched.
  - *Part 2, on 5.2:*
    - the fixture migrates once, with every v4 field equal and the v5 defaults (each slot's keeper, care and compost 0; errands zeros; favours {}; tools {}; careNightDay 0); SaveNow saved;
    - the next load does not migrate;
    - P5 loads, and the waiting receipt pays once;
    - the d17, d12 and d10 fixtures reach v5 in one load;
    - a raw v6 is Newer and never written;
    - the hunk probes (tools as a set, favours as a whole map, errands nested, slots' new fields, the dev seed's errands one level deep);
    - mirror-gate S2/S3 clean.
  - A "Re-running D27" subsection uses fresh tags (d27b, d27bn, d27bm).
- **D28, the pour:**
  - CareRules.pourTier at 0.655 / 0.657 / 0.975 / 0.977 / 1.363 / 1.365 / 1.583 / 1.585 / 1.8;
  - 20 transport holds at 1.17 s, with a constant 200-ms delay and with ±80-ms jitter on each event: all Perfect;
  - a tap is a Splash; an end without a start does nothing; a start older than 3 s does nothing;
  - the cooldown is 120; the Brass Can doubles seconds and never care;
  - the care cap holds at 500;
  - TutorialStep 5 and a closed server give today's water exactly (+60/60, Brass +120);
  - the release lands from each of the WaterButton's InputEnded, the WaterPrompt's TriggerEnded and UserInputService.InputEnded;
  - the tube: TubeSide Away in the board's gold-moment situation, and Between with the pumpkin on the left third of the view (touch emulation at 844x390 and 667x375), its side kept through a bubble flip;
  - CareFirst: once per session at the first Good or Perfect while the Thanks total is 0; never with Thanks ≥ 1; never during busy().
- **D29, care and keepers:**
  - 200 random slots with care 0 and keeper 0 or 2 weigh exactly the v723 formula;
  - Heavy x1.15 weight, Fine x1.30 sale; ripeness by value;
  - Sheen: `Season Roll 100000` with a Sheen look shows that look's share x3 ± 1%, with the any-look chance unchanged;
  - keeper, care and compost are 0 after a plant and after a harvest; the pick is refused before 8 s and on a picked slot;
  - the babies' order: from the standing view at each row's Slot1 PromptAnchor, Babies.S1_heavy, S1_fine and S1_sheen stand left to right (WorldToViewportPoint X rising) on Patch 1 and Patch 4;
  - the KeeperButton glows while Thanks_theo is 0, and never after.
- **D30, troubles:**
  - spawns only in-patch, not idle, with no show, at stage 3, ≤ 2 at once, the first after 90 s, then every 45-90 s;
  - expiry at 75 s, with nothing lost;
  - fixes: reach 16, beetles 3 taps, +120 s and +20;
  - the snail only under the Harvest Moon, the chill only in First Frost with covers;
  - none when closed;
  - the arrival cue: one per own arrival on the owner's client (ArriveCues +1), none for others' troubles, none while busy();
  - the FixButton glows on the session's first trouble only.
- **D31, helpers and tools:**
  - Shop_BuyTool takes the price once, at stage 2; refused when owned, poor or closed;
  - the scarecrow at the mark, gone at leave;
  - the join credit once per UTC day, only on plantings from before today's 00:00, +20 per helper, cap 500;
  - HelperCare rows;
  - covers: the covered slot's WeightTag.Paper hidden until the lift; the lift by a tap, by any action on the slot (a button or its key), or at 30 s; the welcome-back float and the LeafPop at the lift.
- **D32, errands:**
  - the intro in and out of season, and the fallback; the four intro rows;
  - each kind's completion: Perfect only for Fern's pours; a kind match for fixes; keeper and crop for Theo; crop for Pip; lbs ≥ target for Mabel;
  - repeat events and a rejoin pay nothing more;
  - the event that finished a seat never counts toward its refill (the walkthrough's Mabel case: weigh 1,220 against the refilled 1,090);
  - the quick refill, then the next-day refill across 23:59:59 / 00:00:01 on the season clock;
  - keepsakes at 5 and 20, in the same update as the coins;
  - the swap once a day (S5), refused on fern_perfect1 and theo_pick;
  - an unwritable profile records nothing; coins, seat, favours and keepsake land in one update (PeekStore after one SaveNow);
  - Pip's walk-up: on the first new visit within Npc.WaveStuds with Pip's seat open, `Hub.People.Keeper` LastLineKey "KeeperAskCrop" instead of KeeperHello, once per errand per session; `Card_<crop>.PipBadge` Visible on the asked crop only;
  - the pending thanks: an errand finished beyond ThanksSayStuds sets PendingThanks. The giver's next notice (Fern, Theo, Mabel) or Pip's next walk-up says it once (LastLine / LastLineKey), then it clears; a newer errand replaces it; a rejoin drops it.
- **D33, compost:**
  - unlocks by best (250, 1,000); price max(min, floor(seed x share));
  - once per planting; coins checked;
  - refused on a ripe pumpkin (the button hides too);
  - Good 6/8/12 and Perfect 15/20/30; reset at harvest.
- **D34, the closed switch:** Test 8's list.
- **Re-runs:** D1, D4 and D5 (receipts on v5), D7 (ribbons with care), D9 (signs and welcome back), D11 (a contest round with care lbs), D13 (the Prize unchanged), D18 (card rules), D25 (fair closed).

## Risk Areas

- **[HIGH] Schedule.** An L package gets six Studio days (Sat 14-Thu 19 Nov). The board's rules add about 300 lines.
  - Mitigation: every server module drafted and reviewed on paper during build 2's window; the GUI built first; the Mon 16 Nov cut; S2-S7 as rows; the Tue 24 Nov latest date; the Tue 1 Dec fallback.
- **[HIGH] A build in progress gets published.** Aiden has pressed early four times.
  - Mitigation: Drop 5.2 ships the schema first; `PatchPlay.LiveEnabled` stays false until the last write; the GM reads published-versions daily.
- **[MEDIUM] Another irreversible save step (5.2).**
  - Mitigation: D27 on both builds; the ask says it plainly; restart servers after Alt+P; the undo is Private plus a roll-forward.
- **[MEDIUM] Inflation, x1.4-1.9 for engaged players.**
  - Mitigation: the 50% cap; new sinks; every number a row; the Analytics watch lines; an economy-designer review when Phase 3 brings one.
- **[MEDIUM] Phone timing.**
  - Mitigation: the 0.26-s gold plus 0.064 s of grace on each side, measured by arrival gaps; D28's jitter script; GraceSeconds is one row.
- **[MEDIUM] A crowded bubble and chip.**
  - Boost waits while two of Keeper, Fix and Weigh apply; Water waits only when all three do. F, R and ButtonX still work, and Weigh is always at the right end.
  - Mitigation: one intro at a time; Errand standing below a typical Ribbon; fresh eyes; Test 5.
- **[MEDIUM] Troubles read as horror** (crow and scarecrow lean horror in Roblox search).
  - Mitigation: cheerful art reviewed on the board; no night, no flocks, no dark eyes; a quiet cue, never a caw; fresh eyes asks.
- **[MEDIUM] Weight formula drift.**
  - Mitigation: CareRules returns today's exact expression for care 0 and no Heavy; D29 compares 200 slots.
- **[MEDIUM] Hunks moved by Drop 5 and build 2.**
  - Mitigation: re-anchor on build 2's mirror at the start; drafts are diffs against named functions, not line numbers.
- **[MEDIUM] The avatar can hide the middle baby.** From the follow camera straight behind a player at the PromptAnchor, the ground about 1.3 studs either side of the centre line, from the avatar to the pumpkin, is hidden, so Fine (θ 0) can stand in the avatar's shadow.
  - Mitigation: the KeeperButton's strip shows all three babies and opens the Picker, so a pick never needs the world tap; Test 4's standing-view capture; fresh eyes asks "How many babies do you see?". A failure goes back to the architect.
- **[LOW] A one-time windfall at release.** A Heavy pick on pre-release giants adds 15% at once, in the encore race too. Everyone gets the same offer. Accepted.
- **[LOW] TriggerEnded on a HoldDuration-0 prompt.**
  - Mitigation: proved in play; UserInputService.InputEnded for the starting input is the release's fallback.
- **[LOW] Unheard audio.**
  - Mitigation: silent without a take, never id 0; Aiden's ear in his playtest decides each take and the arrival cue.
- **[LOW] #92 (late fill-in).**
  - Mitigation: background preloads, client pieces only, Test 4's frames.
- **[LOW] Pip asks for a crop not stocked this window.** There is no deadline; Pip's seat shows the stall trail, his badge marks the card when it is stocked, and the tiers cap the price.
- **[LOW] Exploits.** A scripted Perfect pour equals a skilled player; care is capped; troubles and errands are server-made; a scripted fixer gets at most about one trouble a minute in the patch. Every remote is rate-limited and index-only.
- **[LOW] Mabel's ribbon is confused with build 2's medals or the rosettes (#41).** It hangs on the post, not the rail, in Mabel's colour with a pumpkin charm. Aiden made the place final, so a fresh-eyes confusion goes to him, not to a swap.
- **[LOW] The tube's Between case can overlap a big pumpkin's side.** Accepted: it never covers the bubble, the HUD row, the tag or the touch zones; Test 5 checks the two reference frames.
- **[LOW] CareFirst can show again in a later session** for a player who has finished no errand yet. Accepted: it is a calm notice, and it stops at the first thank-you.
- **[LOW] A pending thanks is lost if the player leaves first.** Accepted: the chip's done line already thanked them.
- **[LOW] The compost window is short on cheap crops** (a Jarrahdale ripens after about 7 growth-minutes). Mitigation: the CompostButton appears right after the pick (A6), and the Picker says "Pours give more care"; on dear crops, the window is hours.

## Mobile Checklist

- [x] **Every action has a touch path:** hold the WaterButton; KeeperButton → Picker cards; the FixButton (tap, or hold for weeds) or a tap on the trouble; CompostButton → Picker; the chip → Today; the stall's tool cards; covers lift by a tap. Nothing needs a key.
- [x] **UI is Scale-based, with 44 px targets** (Picker cards 64) and 14 px text at 844x390 and 667x375. The tube stands beside the pumpkin, under the HUD row, off the move and jump zones, and never under the thumb on Water.
- [x] **Parts are under budget:** Map 885 of 900 (+0); client-local 267 at every cap against the 290 line; Runtime +18.

## Aiden's answers to the board (2026-10-22; no proposal remains open)

1. **Yes, final.** Mabel's keepsakes hang on the outside of your gate's left post (prize ribbon, then champion ribbon), apart from build 2's medals on the rail. The left post is the one on your left as you face the gate from the walk (C1).
2. **Yes, final.** The pour works from the bubble's Water button, R and the gamepad's X, with no hold on the pumpkin.
3. **Yes, final.** Others see your troubles, scarecrow, leaves, keeper icon and keepsakes, but not your can, tube, babies, covers or Picker.
4. **"You pick the best choice."** The GM picked the UI Brief's LayoutOrder: Keeper 1, Fix 2, Compost 3, Water 4, Boost 5, Weigh 6. There are three buttons at most, and the pick priority is unchanged. It is the only left-to-right order in this document.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 5.2, the save update (schema v5: PlayerSchema and PlayerData's field lists only; nothing on screen changes). Once it is reviewed, drilled (D27) and preflighted, press Alt+P in the Heavyweight Harvest Studio session around Sat 7 Nov, use Restart servers for updates, then say 'published'. Know before you press: saves become version 5, so Drop 5 and older builds can only show them read-only (nothing saves, purchases wait); the undo is the Audience switch to Private plus a roll-forward fix, not a Version History restore.", "since": "2026-10-22" }
- { "gate": "live_publish", "ask": "Drop 6, Pumpkin Play: once every gate passes (reviewer, mirror-gate, playtester 8/8, drills D28-D34 plus the re-runs, walkthrough, blind play, fresh eyes) and the ready message has come, review its board and press Alt+P (target Fri 20 Nov, latest Tue 24 Nov), then Restart servers for updates. In your playtest before it, listen to the eight new sounds, among them the troubles' quiet arrival cue: any take you dislike goes to volume 0, and 'arrival cue off' silences the cue. Pumpkin Play stays off on live servers until the Game Master's last preflight write turns it on, so an early press is harmless; Drop 6 changes no saved shape, so restoring Drop 5.2's version is a clean undo.", "since": "2026-10-22" }

The design raises no new gate:
- the money change is covered by Aiden's OK of 2026-10-22;
- every price is a memo 4.3 coin default he approved;
- there is no new descriptor;
- Meshy (crow and snail, about 10-20 credits) stays within his standing OK, and every spend is reported;
- no Studio UI action is needed;
- his four board answers are applied as given. The only reading I had to make is "left post" (C1), taken literally as seen from the walk.

Sources (originality, carried from revision 1, 2026-10-22):
- [Roblox omni-search: "grow giant pumpkin watering"](https://apis.roblox.com/search-api/omni-search?searchQuery=grow%20giant%20pumpkin%20watering&sessionId=1&pageType=all)
- [Roblox omni-search: "crop care errands"](https://apis.roblox.com/search-api/omni-search?searchQuery=crop%20care%20errands&sessionId=1&pageType=all)
- [Roblox omni-search: "pick one fruit per vine"](https://apis.roblox.com/search-api/omni-search?searchQuery=pick%20one%20fruit%20per%20vine&sessionId=1&pageType=all)
- memo 208's 15 queries and its Grow a Garden gear sources (reports/v2/208, Sources)

Files this document was built from (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\):
- T-Interactive\games\giant-pumpkin\reports\v2\215-roblox-architect-pumpkin-play.md (revision 1), 216-experience-designer-pumpkin-play-board.md, 216-experience-spec-pumpkin-play.md, 208-roblox-architect-pumpkin-play-ideas.md
- T-Interactive\games\giant-pumpkin\art\board-pumpkin-play\index.html ("Notes for the builders")
- T-Interactive\games\giant-pumpkin\architecture.md (title), architecture-v2-drop3.md (B3 patch frame, gate posts, LanternPosts, fences), architecture-v2-drop5.md (GM decisions 59-73)
- T-Interactive\games\giant-pumpkin\state.json (v2.pumpkin_play: board_answers, board_issues, waiting)
- T-Interactive\games\giant-pumpkin\drafts\d42\PlayerSchema.luau (no seen-flag in v4)
- T-Interactive\games\giant-pumpkin\src-mirror\ReplicatedStorage\Shared\Config\Balance.luau (MaxInstantGrowsPerPlanting 3, Bubble zones, Npc.WaveStuds 20, EdgeMarginPx 8), Content.luau (crop K, prices, fall varieties); src-mirror\ServerScriptService\Services\GardenService.luau (updateTag, the client-owned tag bits, _tagSize from the template); src-mirror\StarterPlayer\StarterPlayerScripts\Client\ActionBubble.luau (setPrompts, place, the zone tests, PatchView.focusPoint), PatchView.luau (renderTags, compactTags, per-viewer bits), FairLife.luau (the keeper's new-visit beat), FolkTalk.luau (priority reactions, Notice), Stall.luau (RowTemplate, Card_<cropId>), Hud.luau (chip layout), GrowerBeds.luau (destroys its tags)
- .claude\agents\luau-notes.md

ARCHITECTURE COMPLETE
