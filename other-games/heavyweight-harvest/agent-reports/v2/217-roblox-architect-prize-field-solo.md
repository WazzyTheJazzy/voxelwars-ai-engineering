# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 ("Heavyweight Harvest" on Roblox; live v723 = Drop 4.1.4), a Drop 5 addendum: the Prize Field in a one-player server (report 217) | Studio: not provided (no Studio call made) | Report path: T-Interactive/games/giant-pumpkin/reports/v2/217-roblox-architect-prize-field-solo.md (no Write tool: the Game Master files this verbatim)
Architecture: architecture-v2-drop4.md (the Prize Pumpkin Field) and architecture-v2-drop4-1.md (B3, B6); architecture-v2-drop5.md (GM decisions 1-70), rebase reports/v2/185, layout architecture-v2-layout.md; src-mirror/ at 2748546 (55 scripts, live v723); fresh eyes 134 (D, H) and 173, blind play 171 | Task: TYPE C, a focused feature document folded into Drop 5's build (release Thu 5 Nov; Studio after Drop 4.2, about Sat 24 Oct): Aiden's item 2 (2026-10-22), make a one-player server feel alive, the Prize Field first, with the growers' giants reading as fair folk, never fake players, never taking a prize, place or standings row; plus the two or three other places a solo player feels alone, as flagged proposals
Task type: C-SYSTEMIC | Genre: (no Genre line in the prompt; Aiden's genre from architecture-v2-drop5.md) a cosy county-fair farming game: grow giant pumpkins, weigh them at the fair, the Prize Pumpkin Season to the Grand Weigh-Off on Sat 28 Nov
Feature: The Prize Field for one (item 2): the growers' giants, live since Drop 4.1, gain their routines on their signs, and the Prize board says it is the players'; three solo-server fixes proposed
Kits: none | Content label target: Minimal
HOOK: You can race a hollowed-out giant pumpkin across the Mill Pond, and every fair game you play punches your daily Fair Card toward a free prize.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle giant-pumpkin v2 report 215 (online, Roblox omni-search API, 2026-10-22) and report 126 (online, 2026-10-15); this feature changes neither the loop, the metadata nor the place structure
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 885 (hard limit 1200; actual before this cycle 844)

## How to read this document

- **This is a Drop 5 addendum (C-SYSTEMIC).** It ships inside Drop 5's build and Alt+P, with no release of its own.
  - It wins over architecture-v2-drop4-1.md B3 for the growers' bed signs.
  - It wins over architecture-v2-drop5.md and rebase 185 for the Content rows it names.
  - Anything not named here is unchanged. Nothing already built is re-specified.
- **Every `file:line` refers to the mirror at 2748546** (= live v723). luau-scripter re-anchors each hunk on Drop 4.2's mirror when Drop 5's Studio window opens, as rebase 185 did.
- **The finding comes first** (Overview), because it changes what item 2 costs.
- **P1-P3 are flagged proposals.** The GM takes or leaves each one. None is in the MUST.

## Overview

**The finding: item 2's fill is already live.**
- **Drop 4.1 built it** as MUST M2 (architecture-v2-drop4-1.md B3, "The growers' giants in the free beds"). It has been live since v570 (17 Oct) and is in today's v723. The pieces:
  - `StarterPlayer.StarterPlayerScripts.Client.GrowerBeds` (646 lines);
  - `ReplicatedStorage.Shared.FolkRules.growerLbs`;
  - six `Content.FairFolk` rows with beds: pip 1, fern 2, theo 3, rosie 4, bert 5, mabel 6.
- **What a one-player server shows.** GardenService gives a joining player the lowest free patch (GardenService.luau:1456), so a solo player always holds Patch 1 and Bed 1 is theirs.
  - Beds 2-6 show Fern's, Theo's, Rosie's, Bert's and Mabel's giants.
  - Each bed sign carries an overlay: "<Name>'s Prize Pumpkin", "Fair grower", and the tend-days with the medal.
  - The giants plant 30-600 s after the season opens and grow by the players' own tend rules, never by a purchase.
- **It already meets every hard limit** in the Task (F3):
  - a claimed bed's giant steps aside in the frame the claim arrives;
  - nothing is saved and there is no remote;
  - it runs on the client only;
  - it never appears on a board.
- **Why the field looked bare.**
  - state.json `next_planned` (line 634) still carries fresh eyes 134 D's finding from before 4.1.
  - Today (22 Oct) the field is closed, and GrowerBeds draws nothing before `openAt` (Fri 23 Oct 16:00 UTC), by design.
  - The judge of 4.1's fresh eyes (report 173 D) answered "Empty anywhere? Mostly no" and wrote "Other people's giants grow in their own beds".
- **For the GM:** close `next_planned` line 634 as delivered by Drop 4.1 B3.

**What a solo player sees in the field, by date.** Weights come from FolkRules.growerLbs. Diameter D = clamp(0.6 x cbrt(lbs), 3, 20), in a 24-stud bed.

| UTC | Fern (Bed 2) | Theo (3) | Rosie (4) | Bert (5) | Mabel (6) | A Prize planted then |
|---|---|---|---|---|---|---|
| Fri 23 Oct 16:15, the opening | 200 lbs · 3.5 studs | 200 · 3.5 | 200 · 3.5 | 200 · 3.5 | 200 · 3.5 | 200 · 3.5 |
| Mon 26 Oct 12:00, Halloween week | 920 · 5.8 | 1,035 · 6.1 | 1,200 · 6.4 | 470 · 4.7 | 1,330 · 6.6 | 200 · 3.5 |
| Thu 5 Nov 12:30, Drop 5's release | 4,620 · 10.0 | 5,610 · 10.7 | 6,650 · 11.3 | 3,400 · 9.0 | 7,705 · 11.9 | 200 · 3.5 |
| Sat 7 Nov 12:30, this walkthrough | 5,600 · 10.7 | 6,825 · 11.4 | 8,100 · 12.0 | 4,260 · 9.7 | 9,400 · 12.7 | 200 · 3.5 |
| Sat 28 Nov 18:00, the Grand Weigh-Off | 20,720 · 16.5 | 25,620 · 17.7 | 30,800 · 18.8 | 16,570 · 15.3 | 35,880 · 19.8 | — |

Pip's giant (Bed 1) shows only when Patch 1 is free and another patch is held.

**What item 2's words still ask that 4.1 does not give, and what this document does:**

| Item 2's words | Live today | This document |
|---|---|---|
| "fill the unclaimed beds with the fair growers' giants" | Done (4.1 M2) | Nothing to build. F3 records the rules Drop 5 must keep |
| "named fair folk with their own sign and story, never fake players" | The sign has the name, "Fair grower" and the tend-days. The story lives only in spoken lines, and Mabel, Theo and Fern say theirs on the growers' row at the Hub, not at their beds | **F1:** each grower's routine on its sign |
| "so it looks like a contest" | The five giants form a ladder of sizes, but nothing says why they differ. The players' board at the field's gate reads "Top Prize Pumpkins" beside bigger, unranked giants | **F1** (why the sizes differ) and **F2** ("Players' top Prize Pumpkins") |
| "from day one" | This season's day one is Fri 23 Oct, tomorrow, 13 days before Drop 5. All six beds start together as 3.5-stud sprouts | **F4:** keep the start line; nothing to build |
| "make a one-player server feel alive" (beyond the field) | 4.1's people, gathering and lines; 4.1.3's cast; 4.1.4's cat | **P1-P3**, flagged |

**Cost of the MUST:**
- 4 modules modified: Content, Balance, FolkRules, GrowerBeds;
- 1 GUI label: `GrowerSign.Panel.StoryLabel`;
- 0 Map parts, 0 client-local parts, 0 remotes, 0 saved fields, 0 lines of server code.

## Feature Scope

- **Flavour:** C-SYSTEMIC. Code, config and one label on a world SurfaceGui template. No world change.
- **Agents:**
  - luau-scripter: Content, Balance, FolkRules, GrowerBeds; and ContestService or StageService only if P1 or P3 is taken.
  - experience-designer, build mode: StoryLabel and its fit. Its Drop 5 copy review also covers the six story lines and the title.
  - luau-reviewer: the client lens, plus the server lens if P1 or P3 is taken.
  - ui-designer: the finisher pass on the sign and both titles.
  - roblox-playtester: the manifest rows below.
  - computer-player: this walkthrough, after Drop 5's own.
  - Game Master: the HQ note, `next_planned`, the opening-day capture, one fresh-eyes frame.
  - world-builder: not needed.
- **World changes:** no.
- **Actuals today (2748546 = v723):**
  - 55 scripts; 10 RemoteEvents; Ui_Notify rows 30.
  - Saves are schema v3 live; v4 arrives with Drop 4.2, about Sat 24 Oct.
  - Map 844: Hub 197 of 205, FestivalField 55 of 75.
  - Client-local measured about 120 of the 290 line: 4.1's 112 plus the cat's 8 unions. The five giants' 25 parts are already inside it.
- **At Drop 5's end (its plan, with this feature):** about 71 scripts, 15 RemoteEvents, Ui_Notify rows 38, schema v4, Map about 885 of 900, client-local 205 at Drop 5's caps (267 with Drop 6's).

## Content Label

Minimal, unchanged. What we will not put in:
- **For the growers:** no rank, no weight duel, and no "beat", "vs" or "rival" wording.
- **In a story line:** no player name, weight, clock time or price.
- **Urgency:** none.
- **Free text:** none. Only fixed Content rows, and no TextBox.
- **Nothing that makes a grower look like a player:**
  - no Player object;
  - no DisplayName on a grower's sign;
  - "Fair grower" stays on every grower sign and badge.
- **Untouched by this feature:** gambling looks, fear, violence, romance, crude humour and media feeds.

PolicyService descriptors Aiden declares: none (unchanged).

## Feature Design

### F1. Each grower's sign tells its routine (MUST)

- **What.** A new line on the GrowerSign overlay, between "Fair grower" and the tend-days line: the grower's routine in its own voice. The text is a `Content.Copy` row named by the FairFolk row's new `story` field.
- **Why it makes the field a contest without a rank.**
  - On Sat 7 Nov the five giants range from 9.7 studs (Bert) to 12.7 (Mabel).
  - With the routines on the signs, a solo player reads the reason along the BedWalk: the more tends a day, the bigger the giant.
  - That is the extra-tend rule (up to `Season.TendsPerDay` 4 tends a day, each 3 h after the last, each adding a quarter of the day's gain), shown by five neighbours instead of a tutorial.
  - It compares growing styles, never people.
- **The rows.** The words are drafts: the experience-designer may change words, never keys. Each must name its row's real routine.

| FairFolk row (bed) | `story` (Copy key) | Draft words (chars) | The schedule it must match | D on Sat 7 Nov |
|---|---|---|---|---|
| pip (1) | GrowerStoryPip | "Once a day, on his break" (24) | tendHours {6} | (Bed 1 is the solo player's) |
| fern (2) | GrowerStoryFern | "Once a day, with a song" (23) | {12} | 10.7 |
| theo (3) | GrowerStoryTheo | "Twice a day, by the chart" (25) | {9, 18} | 11.4 |
| rosie (4) | GrowerStoryRosie | "Three tends a day" (17) | {7, 13, 20} | 12.0 |
| bert (5) | GrowerStoryBert | "Once a day, never Sundays" (25) | {15}, restWeekdays {0} | 9.7 |
| mabel (6) | GrowerStoryMabel | "Four tends a day" (16) | {1, 7, 13, 19} | 12.7 |

- **The voices are 4.1's (B1):**
  - Fern sings to her pumpkins (FernTip1).
  - Theo keeps a chart (TheoTip1).
  - Rosie is the field's teacher.
  - Bert rests on Sundays (BertTip2).
  - Mabel's secret is four tends a day (MabelTip2).

  They also fit Drop 6's errands: Fern for care, Theo for keepers, Mabel for weight, Pip for crops.
- **Rules:**
  - one line, at most `Folk.SignStoryMaxChars` (26) characters, no placeholder;
  - a change to a row's tendHours or restWeekdays changes its story in the same hunk;
  - the honesty of the words is checked by review (Test 6 prints each story beside its schedule), not by code.
- **Who sees it:** every player, on every free bed. A claimed bed's overlay is off, and the server's own sign shows that player.
- **No weight goes on any grower's sign** (rebase 185 A7).
  - A Prize giant follows D = 0.6 x cbrt(lbs); the Guess pumpkin follows D = cbrt(lbs).
  - So a weighed Prize giant beside the Guess cart would be a false yardstick by a factor of about 4.6.

### F2. The Prize board says it is the players' (MUST)

- **What.** `Content.Text.PrizeRaceTitle` changes from "Top Prize Pumpkins" to "Players' top Prize Pumpkins" (27 characters).
  - StandingsService writes it on `FestivalField.PrizeRaceBoard.RaceFace.RaceGui.Title` (StandingsService.luau:457).
  - SeasonPage writes it on the Season tab's `PrizeRace.Title` (SeasonPage.luau:446).
  - No code changes.
- **Why.** In a one-player server this board, at the field's gate, often holds one row: the player's ("1. 200 lbs · <name>"). Five bigger giants stand unranked behind it.
  - That brings back the question a blind player asked of the podium in Drop 2: "am I first or is Mabel?" (buglist #32). There it was answered with "Players' best".
  - One word answers it here, and it states the default rule out loud.
- **Fit.** The designer checks both titles at 844x390 and 667x375. The fallback is "Players' Prize Pumpkins" (23).
- **The week board's title is unchanged** ("This week's heaviest {crop}"): no grower has a weekly-race entry.

### F3. Kept as built: the fill, the step-aside, never above a player (no change)

These are the rules Drop 5 must not break:

| Rule | How it holds today (2748546) | What could break it |
|---|---|---|
| **The fill** | GrowerBeds shows a FairFolk row's giant while its bed's OwnerUserId is 0 and the bed is not the local player's own (GrowerBeds.luau:431-434), from `openAt + plantDelaySeconds` | A row losing its `bed`. FolkRules.configProblems reports a duplicate or a bad index |
| **A claim steps it aside at once** | **On the claimer's client:** its own bed counts as taken the moment its PatchIndex arrives (`bedTaken`), before any server write. **Server:** SeasonService writes OwnerUserId at every join (SeasonService.luau:819-821), every leave (1309-1310) and every clock pass (1238; `Season.CheckSeconds` 1 s). **Other clients:** GrowerBeds' OwnerUserId change signal runs updateAll at once (633-638); in that frame the overlay goes off and the giant shrinks out over `Motion.LeaveSeconds` (0.2 s) with a DirtPuff | Nothing in this feature writes OwnerUserId. The walkthrough's step 6 proves it again |
| **Never a prize, place or standings row** | The giants are client-local (`Workspace.ClientFx.Growers`), so StandingsService, StageService and ContestService never see one. The field has no rank. Medals are absolute weights (2,500 / 7,500 / 15,000 / 30,000 lbs) | F2 now says it. No Drop 5 module reads a Grower_ model |
| **Never a fake player** | No Player object, so never in the player list, a count or chat. "Fair grower" on every grower sign and badge. A grower sign shows Content's name in `Text.PrizeBedOwner`, never a DisplayName | F1 keeps the honesty mark and adds no name |
| **Purchase-proof** | growerLbs reads no pass, product or boost | — |
| **No saved data, no remote** | GrowerBeds writes only client-local instances | — |

**The 16+ question (fresh eyes 134 H).** The judge thought older players would leave over "rivals that look like computer characters" and "no one real to beat".
- 4.1.3's storybook cast, badges and lines answered the first. Fresh eyes 173 G: "Anyone who looks like a real player? No."
- This design keeps the growers as neighbours and yardsticks, never opponents: no rank, no weight duel, no "beat Mabel" goal.
- Putting the growers on the field's board, or in a field ranking, would make them exactly the computer rivals the 16+ player in fresh eyes H would leave over. It would also let fiction decide a real player's place.
- The contest with real people stays on the players' boards, now titled so.
- **The default rule stands: a grower's giant never takes a prize, a place or a standings row from a player.**

**Two older rules sit beside it, unchanged.** Both are pace-setters in games, not Prize giants.
- The 10-minute weigh-off seeds Fern 120, Theo 350 and Mabel 900 on the podium every round. That is Drop 2's rule: a player must beat a grower to place, and growers are never granted anything.
- Drop 5's regatta racers keep fixed, published paces. Their places are shown and never paid.

### F4. Day one: the start line (no build)

- **This season's day one is before Drop 5.** It is Fri 23 Oct at 16:00 UTC, tomorrow.
  - That day all six beds hold 3.5-stud sprouts: the five growers' and the player's.
  - Halloween week's lantern-faced giants are 4.7-6.6 studs.
  - By Drop 5's release they are 9.0-11.9 studs.
- **That is the season's honest start.**
  - Fair folk and players all start at 200 lbs.
  - Fern, tending once a day, finishes exactly where a player tending once a day from the opening does (4.1 B3's yardstick).
- **A head start would fill the opening fortnight, but:**
  - it needs a FolkRules change, because configProblems refuses a negative plantDelaySeconds (FolkRules.luau:883);
  - it makes every grower impossible for any player to catch;
  - shipped mid-season, every grower's giant would jump on the day it shipped.

  Recommended: keep the start line (Proposals for Aiden, 2).
- **For the GM, Fri 23 Oct after 16:10 UTC:** take one capture of the field from the BedWalk, so Aiden's HQ note shows the five signed sprouts. Drop 4.2's D17 part 1 already needs SeasonState "Open" at that time.

## World Layout (nothing moves: where the feature reads)

- **Unchanged:**
  - ground: the Terrain lawn at y 0, walk surfaces with top y 1;
  - lighting: ClockTime 16.5, Brightness 2.2;
  - StreamingEnabled off;
  - colours: bed soil #5b3a24, straw rim #d9b95f, rails #8a5a35 / #6e4527; the GrowerSign panel stays cream, with fair red #c8473a and ink text.
- **Part count:** +0 Map, +0 client-local.

| Instance (under `Workspace.Map.FestivalField` unless noted) | Size (studs) | Position | Notes |
|---|---|---|---|
| PrizeBeds.Bed1 / Bed2 / Bed3 .Soil | 24 x 1 x 24, top y 1 | (116 / 146 / 176, 0.5, −129) | First row, z −141..−117 |
| PrizeBeds.Bed4 / Bed5 / Bed6 .Soil | 24 x 1 x 24, top y 1 | (116 / 146 / 176, 0.5, −165) | Second row, z −177..−153 |
| Bed<k>.TendAnchor | 2 x 2 x 1, invisible | (bx, 2.5, −142) for Beds 1-3; (bx, 2.5, −152) for Beds 4-6 | The player's TendPrompt; reach `Season.ReachStuds` 16 |
| Bed<k>.BedSign | 6 x 3 x 0.4 union on stakes | (bx − 8, 2, −142) facing −Z; (bx − 8, 2, −152) facing +Z | Carries the server's SignGui. The GrowerSign overlay sits one ZOffset above it on a 480 x 240 canvas at 80 px per stud |
| BedWalk | 104 x 1 x 8 | (138, 0.5, −147), x 86..190, z −151..−143 | Where the signs are read, 1-9 studs away |
| FieldPath | 8 x 1 x 93 | (90, 0.5, −104.5) | From the FarmGate opening at (90, 0, −58.5), 10 wide |
| PrizeRaceBoard / WeekRaceBoard | face 10 x 7 x 0.5 at y 3..10 | bases (99, 0, −116) / (99, 0, −96), facing −X | F2's title goes on the Prize board's `RaceGui.Title` |
| `Workspace.ClientFx.Growers.Grower_<id>` (client-local) | 5 parts each, at most 5 giants; D from the table | Each soil's top centre (bx, 1, bz), facing its TendAnchor | Unchanged |
| FolkMarks T4W and T5W (Rosie, Bert); T2R, T3R, T6R (the rota) | — | (102, 0.02, −165), (132, 0.02, −165); (146, 0.02, −115), (176, 0.02, −115), (176, 0.02, −179) | Unchanged |

**The GrowerSign's hierarchy (`ReplicatedStorage.Assets.Ui.GrowerSign`; SurfaceGui, Face Front, PixelsPerStud 80, ZOffset 1):**

```
Board, Nail1..4, PanelShadow
Panel (opaque cream, 208 px tall in the 240 px canvas)
  OwnerLabel   Nunito Heavy 52, fair red, one line   "Mabel's Prize Pumpkin"     unchanged
  SunHat, GrowerMark  Nunito ExtraBold 32, fair red  "Fair grower"               unchanged (the honesty mark; Size X 0.33 per report 152)
  StoryLabel   NEW: Nunito ExtraBold 30, ink, one line, Text "", Visible false   "Four tends a day"
  DaysLabel    Nunito ExtraBold 44, ink              "Tended 16 days · Silver"   unchanged
```

- **Connections:** unchanged.
- **Character:** the fair's show field. Six named beds where the player's giant grows in sight of the fair's growers'.
- **Life:**
  - ambient: at a grower's tend hour its giant splashes and swells (within 80 studs of the camera), and Rosie or Bert tends at their bed most of each round;
  - reactive: a claimed bed's giant shrinks out with a DirtPuff in the frame the claim arrives, and the tenders look up within 30 studs and cheer the player's tend.

## Script Modifications

**Config.Content (ModuleScript) — ReplicatedStorage.Shared.Config.Content**
- **CURRENTLY:**
  - the FolkPerson type at Content.luau:277-297 has no story field;
  - the six bed rows are among the FairFolk rows at 1711-1864;
  - `Text.PrizeRaceTitle` reads "Top Prize Pumpkins" (958);
  - `Copy.PlateGrowerMark` reads "Fair grower" (1144).
- **CHANGE:**
  - FolkPerson gains `story: string?` after `face`, commented "a Copy key: its giant's routine on its bed sign (GrowerBeds); required when bed > 0".
  - The six bed rows gain `story = "GrowerStory<Id>"`.
  - Copy gains the six GrowerStory rows (F1), with a comment that each names its row's tend count and rest day.
  - `Text.PrizeRaceTitle` becomes "Players' top Prize Pumpkins".
- **READS:** nothing.
- **EDGE CASES:**
  - Rows without a bed (board, parent, child) carry no story. The field is optional, so no other row changes.
  - This lands in the same edit as Drop 5's own Content hunk.

**Config.Balance (ModuleScript)**
- **CHANGE:** `Folk.SignStoryMaxChars = 26`, among the Folk rows (Balance.luau:618-658).
- **EDGE CASES:** the designer may set another number after the fit check; FolkRules checks every story against it.

**FolkRules (ModuleScript, pure) — ReplicatedStorage.Shared.FolkRules**
- **CURRENTLY:** configProblems (FolkRules.luau:789 onward) checks each FairFolk row's rig source, routes, bed (878-881), plant delay, tend hours, rest days, role and face.
- **CHANGE**, about 12 lines inside the bed check:
  - a row with bed > 0 names a `story` that is a Content.Copy key;
  - its text is 1..`Folk.SignStoryMaxChars` characters (utf8.len), with no placeholder (the same PLACEHOLDER test as checkLine);
  - `Folk.SignStoryMaxChars` is whole and at least 1.
- **READS:** Balance.Folk, Content.Copy.
- **EDGE CASES:** a failing row is reported by FairFolk.init's existing warn loop (FairFolk.luau:1779-1781). Nothing asserts, so the people still start.

**GrowerBeds (ModuleScript) — StarterPlayer.StarterPlayerScripts.Client.GrowerBeds**
- **CURRENTLY:** 646 lines. `build()` (193-257) clones the GrowerSign and sets OwnerLabel, GrowerMark and the DaysLabel reference.
- **CHANGE**, about 8 lines:
  - in `build()`, after GrowerMark, find `Panel.StoryLabel` (TextLabel);
  - set its Text to `ClientState.copy(person.story)` when the row has a story, else "";
  - set `Visible = Text ~= ""`;
  - add a `STORY_LABEL` constant and one header line.
- **READS:** `Content.FairFolk[].story`, Content.Copy.
- **EDGE CASES:**
  - A template without StoryLabel (the GUI step slipped) is skipped quietly, like the other `ClientState.find` lookups.
  - A missing Copy key: ClientState.copy returns "" and warns once (ClientState.luau:581-589), and the label hides.
  - The text is set at each build, so a new face or a new season rebuilds the giant and sets it again.
  - keepSignDensity (263-268) is untouched. The label lives inside the Sign, so it keeps the template's density.
- **INTERACTION:** FairFolk's `bedOf`, `holds` and `onTend` are unchanged.

**Unchanged:** StandingsService and SeasonPage (both read the changed Text row), SeasonService, FairFolk, FolkTalk, every other script.

## Data Flow

**No new remote.**

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| none new | — | — | — | — | — |
| Season_Tend (the player plants or tends their own bed) | RemoteEvent | C→S | none (intent) | Unchanged: RateLimiter (1 s), PatchIndex > 0, canWrite, season Open, the bed of this PatchIndex, reach ≤ 16 studs from its TendAnchor, the tend rule, one update | Unchanged. This feature reads nothing from it |
| The other 9 live remotes and Drop 5's 5 | RemoteEvent | as built | unchanged | unchanged | unchanged |

- **Read on the client, read-only:**
  - each PrizeBed's OwnerUserId (SeasonService, its one writer) and BedIndex (world);
  - the local player's PatchIndex;
  - ReplicatedStorage SeasonClockOffset (Studio only);
  - the season rows, through SeasonCalendar at `ClientState.seasonNow()`.
- **Written:** only client-local instances (`Workspace.ClientFx.Growers`, the overlay's StoryLabel.Text).
- **Server → client pushes:** unchanged. If P1 is taken, Ui_Notify row 26 (ContestCeremony) fires at every boundary, with b = 0 when nobody entered.

## Config (new rows only)

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Folk.SignStoryMaxChars | number | 26 | FolkRules.configProblems | The widest story that fits the sign's 439-px column at 30 px. The designer measures and may change it |

**Content, rows only:**
- `FolkPerson.story` (optional Copy key);
- `story` on the six bed rows;
- Copy GrowerStoryPip, GrowerStoryFern, GrowerStoryTheo, GrowerStoryRosie, GrowerStoryBert and GrowerStoryMabel (F1);
- `Text.PrizeRaceTitle` "Players' top Prize Pumpkins";
- if P2 is taken: `Text.TodayBestNone` "Be the first today!".

## Player Data

None.
- No saved field is read or written, and nothing per player is saved.
- Drop 4.2's v4 shape (drafts/d42/PlayerSchema.luau, hash caffd607e8eae291) is untouched.
- Schema-guard S2/S3 see no change.
- Unsure: no.

## Existing System Interactions

| System | How this touches it | Edge cases |
|---|---|---|
| GrowerBeds (4.1 B3) | The sign gains the story line | Covered in Script Modifications. After the finale, DaysLabel shows `PrizeBedFinal` (4.1's behaviour) and the story stays |
| SeasonService (server) | None: its OwnerUserId and its SignGui under the overlay are read-only here | The overlay never writes SignGui |
| StandingsService, SeasonPage | They write the changed Text row | Title fit on the 10-stud board face and in the Season tab. Build 2's Hall of Fame mode writes its own title |
| FolkRules, FairFolk | configProblems gains the story check | It warns once and never stops FairFolk |
| Drop 5's Guess the Weight (rebase A7) | No weight is added to any sign, so Prize giants stay non-yardsticks | After the finale's pause (from 18:20 on 28 Nov) every bed sign shows a final weight (4.1 and Drop 4). Noted for build 2 |
| Drop 5's S8 (racing growers out of view) | None: a racing grower's giant stays in its bed | — |
| `Fair.LiveEnabled` | Not used: the story is not a game | An early Alt+P ships at worst a hidden, empty label |
| Drop 4 build 2 (Hall of Fame, the finale ceremony) | None. If its ceremony shows the growers' giants, it does so as the fair's own, never in the Hall of Fame (the default rule) | — |
| Drop 6 (report 215) | None. The stories agree with its errand givers | — |
| ContestService (P1 only) | The quiet reset becomes the growers' ceremony | See P1 |

## Proposals: the other places a solo player feels alone (flagged; the GM's call)

**P1 (recommended for Drop 5): a weigh-off nobody entered ends in silence.**
- **What happens today.**
  - The call always runs (Podium.luau:698-707): the bell rings, WeighOffBell sounds, and the host walks to the podium with HostCall: "Weigh-off soon! Weigh your best, or grow it for the next one."
  - 4.1 gathers five people at the stage 20 s before the call.
  - Then ContestService.closeRound treats a round with no player entry as a quiet reset (ContestService.luau:296-301).
  - Podium's quiet boundary sends the host home and darkens the lanterns (Podium.luau:1151-1156). There is no fanfare, no hop, no cheer and no winners line.
  - A solo player who tends and plays games between weigh-ins sees most rounds end this way, and the crowd that gathered walks off.
- **The smallest fix:** about 6 lines on the server.
  - Run the ceremony whenever the closed round's standings hold any entry. Content.FairGrowers are seeded at every round's open (openRound, 183-197; checkConfig asserts at least 3 growers, 549-550), so that is every boundary.
  - The grant loop still runs over player entrants only, so nobody is granted anything when nobody entered.
  - The ContestCeremony row carries b = 0.
- **What a solo player then sees every 10 minutes:**
  - the fanfare;
  - Fern, Theo and Mabel hopping 3rd to 1st with confetti, and the claps;
  - the gathered crowd's cheer (People LastCheer "Podium");
  - the host's line: "1st Mabel! 2nd Theo! 3rd Fern! Well grown, everyone!".

  It also shows a new player what a weigh-off is before they enter one. Fresh eyes 134 A said the clock "never says how a pumpkin gets in".
- **What does not change:**
  - no grant, no place for any player, no standings row, no saved field, no remote, no client code;
  - Podium.ceremony ignores its entrants argument (885);
  - ContestResult and ContestFirstEntry still go to entrants only;
  - FolkTalk's beatenLine needs a player on the podium, so it stays silent.
- **For the reviewer:**
  - Confirm ContestCard.noteCeremony (567-573) only records and shows no card without a ContestResult.
  - If Drop 5's GuessService hooks the ceremony instead of the round's end, its reveal then fires at every boundary. That matches its blueprint ("at the end of the first weigh-off round").
  - Build 2's Grand Weigh-Off ceremony must hold the 18:02:30 boundary's ceremony, as it already would for any entrant.
- **Drill D35** (Studio; DevContestRoundSeconds 60; Memory): a round with no weigh closes with:
  - ContestCeremonyUntil > 0 within 1 s;
  - Podium CeremonyPhase "Ceremony";
  - Host LastLineKey "HostWinners" (the player standing in the podium's view);
  - People LastCheer "Podium";
  - coins and contest.entered unchanged.

  The next round, with a weigh, grants once, exactly as today.
- **The rule note:** it changes the weigh-off's presentation rule (Drop 2's "quiet reset"), not a prize, place or standing. That is why it is the GM's call, not part of the MUST.
- **Cost:** S.

**P2 (recommended, no cost): Drop 5's game signs say "No one yet today".**
- **Where:** Drop 5's five game signs show `Text.TodayBestNone` "No one yet today" (architecture-v2-drop5.md, Content). In a one-player server every sign reads it until the player plays that game, around minutes 5-10 of a first session.
- **The smallest fix:** `Text.TodayBestNone` "Be the first today!" (19 characters), in Drop 5's own Content hunk. That hunk is not written yet, so the change costs nothing. The regatta sign already shows the racers' paces.

**P3 (optional, LOW): the Records Board in a fresh server.**
- **Where:** `Hub.RecordsBoard` ("Fair Records · Players' best"). It is kept per server, in memory (StageService.luau:334-388), with `Records.BoardSize` 3. A solo player tops it after one weigh-in, and every row after theirs repeats "Your giant could be here" with the pumpkin glyph.
- **The smallest fix:** the invitation on the first empty row only, blank after it. That is one condition in StageService.refreshBoard, and it is the field boards' rule (Drop 4 decision 16 #5).
- **Why only optional:**
  - the invitation reads as a goal (fresh eyes 134 frame 15: "Get my name on it");
  - the board fills as soon as two players share a server (Social Slots off, decision 54);
  - it opens a reviewed server script for one line.

**Checked, no fix proposed:**
- **The podium:** never empty. ContestService seeds Fern 120, Theo 350 and Mabel 900 at every round's open, with "Fair grower" plates (Drop 3, #44). P1 makes it move when nobody entered.
- **The field around the bell.**
  - The field's tenders gather at the stage, so nobody stands in the field from about τ 505 to the next round's τ 30: about two minutes of every ten. Fresh eyes 173 frame 14: "nobody is here, and the field is quiet".
  - The smallest fix would be for Bert to keep his giant company through the bell: his route's anchor moves from C10 to T5W (a FolkRoutes row; the legs are already proved both ways).
  - That costs the stage crowd its fifth person in the fair's liveliest frame (fresh eyes 173 frame 7). Not recommended: the giants, signs and lanterns stay, and the empty field shows where everyone went.
- **The race boards:** global, players only, and sparse while the game has 1 visit. Their first empty row invites, and F2 names them the players'.

## Build Order (inside Drop 5)

The steps follow rebase 185's REVISED BUILD ORDER. Stage A already shipped as Drop 4.1.2.

0. **Now, on paper (GM):**
   - accept this addendum;
   - write the HQ note for Aiden (Proposals 1);
   - close `next_planned` line 634;
   - decide P1-P3;
   - have the experience-designer review the six stories and the title along with Drop 5's copy.
1. **Fri 23 Oct, after 16:10 UTC (GM):** the field capture from the BedWalk, during Drop 4.2's D17 part 1.
2. **Sat 24-Mon 26 Oct, after Drop 4.2's Alt+P (rebase step 3):**
   - **luau-scripter step 1:** the Content and Balance rows and FolkRules' story check, inside Drop 5's step-1 hunk (plus P2's row if taken); then mirror-gate.
   - **experience-designer, build mode** (together with the bubble buttons, GameGui and CardGui):
     - add `Assets.Ui.GrowerSign.Panel.StoryLabel` (Text "", Visible false);
     - re-lay the panel: owner 52, mark 32, story 30 and days 44 in the 208-px panel;
     - check the fit of all six stories and both titles in Edit (TextFits and TextBounds, the v2-d41-98c method);
     - if 30 px cannot fit: first drop the owner line to 48 px, then move the story onto the mark's row, right of "Fair grower". Never drop "Fair grower".
3. **Mon 26-Wed 28 Oct, only if P1 or P3 is taken (rebase step 4, the server):** ContestService's condition (StageService's for P3), then D35 in play under the DevPlayLock.
4. **Fri 30 Oct-Mon 2 Nov (luau-scripter step 3, the client):** the story in GrowerBeds.build, then this walkthrough's steps 1-6 in one play session of 5 minutes or less.
5. **Mon 2-Wed 4 Nov (GM, rebase step 7):**
   - the mirror and the gate;
   - the reviewer's client lens: GrowerBeds' hunk, FolkRules' check, the six stories read against their rows and for kid safety, and the title (plus the server lens for P1 or P3);
   - the ui-designer's finisher pass: the sign from the walk and from 2 studs in front, at 844x390 and 667x375, and both titles;
   - the playtester's rows;
   - the computer-player runs this walkthrough after Drop 5's own;
   - fresh eyes gains one frame and one question;
   - one before-and-after sign pair goes on the board.
6. **Thu 5 Nov:** it ships in Drop 5's Alt+P.

## Part Budget impact

| Line | Today | This feature | After Drop 5 (its plan) | Line |
|---|---|---|---|---|
| Map | 844 | +0 | about 885 | 900 (hard limit 1,200) |
| FestivalField | 55 | +0 | 61 (Drop 5's Guess cart) | 75 |
| Hub | 197 | +0 | 200 (A16's +3) | 205 |
| Client-local | about 120 measured | +0 (a TextLabel is not a part; the five giants' 25 parts are already counted) | 205 at Drop 5's caps; 267 with Drop 6 | 290 |
| Map + client-local | — | — | about 1,175 | 1,200 |
| Scripts / RemoteEvents | 55 / 10 | +0 / +0 (4 modules modified) | about 71 / 15 | — |

Total about 885 of the 900 Map line; reserve about 15.

## PLAY-TEST WALKTHROUGH

**Goal:** as a solo player in Drop 5's window:
- find five growers' giants in the free Prize beds, each with its name, "Fair grower", its routine and its tend-days;
- plant your own giant beside them;
- see a claimed bed's giant step aside at once and come back when the bed is freed;
- confirm nothing of the growers reaches the server or a board.

**Proof:** `Workspace.ClientFx.Growers` attribute **Giants** (written by GrowerBeds):
- **5** within 5 s of reaching Bed 1 in step 3;
- **4** within 0.5 s of step 6's claim write;
- **5 again within 2.5 s** of that write.

Also, within 5 s of reaching Bed 1, `Grower_mabel` shows **Lbs 9400**, **TendDays 16** and `Sign.Panel.StoryLabel.Text` equal to `Content.Copy.GrowerStoryMabel`.

Read with `execute_luau`, datamodel_type "Client". The feature is client-only by design, as 4.1 was, and the server honesty check in step 7 backs it.

**Prep** (GM, Edit; everything removed at clean-up):
- ServerStorage DevSeasonClock **1794054600** (Sat 7 Nov 2026 12:30 UTC):
  - no grower tends between 12:00:01 and 12:59:59;
  - no fair evening until 13:07:30;
  - Halloween is over, so the faces are plain.
- DevDataMode "Memory".
- DevSeedJson `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}`.
- No DevContestRoundSeconds.
- The helpers installed; the DevPlayLock taken.
- RenderStepped > 0 read just before start_stop_play. The proofs are attributes, which update on the Heartbeat fallback (205b); only the capture needs Studio drawing.

**Controls:**
- E for the TendPrompt.
- Click by path: `PlayerGui.LoadingGui.SkipButton`, `PlayerGui.SatchelGui.Satchel.CloseButton`, `PlayerGui.ActionGui.Bubble.Buttons.TendButton`.
- character_navigation at speed 1; retry a short navigation once.
- Step 6's single server write is a Studio transport; report it as one.

**Hazards per zone:** none in `Workspace.Map.FestivalField`, `Hub`, `FairPaths` or `Patches`. Fences and giants are solid, and nothing hurts.

**Steps** (solo; PatchIndex 1):
1. **Start play.**
   - Within 18 s: `ReplicatedFirst.LoadingScreen` LoadingPhase is "Done". Click SkipButton after 1 s if the screen still shows. Close the gift's satchel if it opens.
   - On the Server: Players.<name> PatchIndex is 1.
   - On the Server: `Workspace.Map.FestivalField.PrizeBeds.Bed1` OwnerUserId is the player's UserId, and Bed2-Bed6 read 0.
2. **Within 5 s, on the Client:**
   - `Workspace.ClientFx.Growers` Giants is 5;
   - `Workspace.ClientFx.Growers:FindFirstChild("Grower_pip")` is nil.
3. **Walk to Bed 1.**
   - Navigate to `Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor` through the FarmGate opening (90, 0, −58.5) and the BedWalk (about 17 s from Patch 1's gate).
   - Expect `ActionGui.Bubble` Mode "Prize".
4. **Read the five giants** within 5 s of arriving (Client):

   | Model | BedIndex | Lbs | TendDays | Medal | Sign.Panel.StoryLabel.Text | Sign.Panel.DaysLabel.Text |
   |---|---|---|---|---|---|---|
   | Grower_fern | 2 | 5600 | 16 | 1 | Copy.GrowerStoryFern | "Tended 16 days · Bronze" |
   | Grower_theo | 3 | 6825 | 16 | 1 | Copy.GrowerStoryTheo | "Tended 16 days · Bronze" |
   | Grower_rosie | 4 | 8100 | 16 | 2 | Copy.GrowerStoryRosie | "Tended 16 days · Silver" |
   | Grower_bert | 5 | 4260 | 13 | 1 | Copy.GrowerStoryBert | "Tended 13 days · Bronze" |
   | Grower_mabel | 6 | 9400 | 16 | 2 | Copy.GrowerStoryMabel | "Tended 16 days · Silver" |

   For each giant also check:
   - `Sign.Enabled` is true and `StoryLabel.Visible` is true;
   - `GrowerMark.Text` is "Fair grower";
   - `OwnerLabel.Text` is `string.format(Content.Text.PrizeBedOwner, <name>)`;
   - the Face material is SmoothPlastic.

   If Studio draws, take one screen_capture from (130, 6, −147) looking +X along the walk: the fresh-eyes frame.
5. **Plant.** Press E, or click TendButton.
   - Server: PrizeTendDays 1, PrizeLbs 200, and `Workspace.Runtime.Prize.Prize_<UserId>` with BedIndex 1.
   - Client, within 2 s: Giants is still 5.
   - Server, within 10 s: ReplicatedStorage PrizeRace1UserId is the player's UserId and PrizeRace2UserId..PrizeRace10UserId are 0.
   - Server: `FestivalField.PrizeRaceBoard.RaceFace.RaceGui.Title.Text` equals `Content.Text.PrizeRaceTitle`.
6. **The claim** (the Studio transport: the MCP cannot add a second player).
   - (a) Client: start a recorder of Giants and of `Grower_fern.Sign.Enabled`, stamped with os.clock().
   - (b) Server: `workspace.Map.FestivalField.PrizeBeds.Bed2:SetAttribute("OwnerUserId", 1)`. This stands for a player holding Patch 2.
   - (c) Client, 3 s later: read the recorder. Expect:
     - Giants 4 and Sign.Enabled false within 0.5 s of (b);
     - Giants 5, Sign.Enabled true and Grower_fern Lbs 5600 again within 2.5 s of (b), once SeasonService's next clock pass writes 0 back (no player holds Patch 2, so the server stays the authority);
     - Bed2's OwnerUserId reads 0 on the Server.
   - If Fern is this round's rota grower, she ends her trip (FairFolk's taken-bed rule). That is expected and harmless.
7. **The honesty check, then stop** (Server):
   - `#Players:GetPlayers() == 1`;
   - `workspace:FindFirstChild("ClientFx") == nil`;
   - no `Grower_` model anywhere on the server.

   Stop play; get_studio_state shows Edit. The next Edit call clears the Dev* attributes and the lock.

**Abort if:**
- Giants is not 5 within 10 s of step 3 while SeasonState is "Open";
- any `Grower_` model has BedIndex 1, or more than 5 show;
- any shown giant's StoryLabel is empty;
- a grower's name appears in a PrizeRaceBoard row;
- Giants stays 4 for more than 3 s after step 6(b);
- any error comes from GrowerBeds, FolkRules, FairFolk, FolkTalk, FairClient, SeasonService or StandingsService;
- the camera stays Scriptable 5 s after a moment.

**Fresh eyes adds:**
- one frame: the second row's three signs from the BedWalk on Sat 7 Nov;
- one question: "Do the growers' giants read as the fair's own, as other players, or as computer opponents?"

Pass: "the fair's own".

## Playtester manifest deltas

| Test | Must now find |
|---|---|
| Test 1, structure | `Assets.Ui.GrowerSign.Panel` holds OwnerLabel, SunHat, GrowerMark, StoryLabel (TextLabel, Text "", Visible false) and DaysLabel |
| Test 2, substance | GrowerBeds differs from Drop 4.2's mirror only by the story hunk. SeasonService, StandingsService, SeasonPage, FairFolk and FolkTalk are byte-identical (unless P1 or P3 is taken). No new FireServer site |
| Test 5, UI | On every shown giant, StoryLabel.TextFits is true and the text reads at 14 px or more from the BedWalk and from 2 studs in front, at 844x390 and 667x375. The overlay still covers the server's "Prize bed" fully. The Prize board's Title and the Season tab's `PrizeRace.Title` fit |
| Test 6, config | `FolkRules.configProblems()` is empty. A printed table of each bed row (id, bed, tendHours, restWeekdays, story key, text, length) for the reviewer's honesty read. growerLbs equals this document's Sat 7 Nov 12:30 values, as a fourth clock beside 4.1's three |
| Test 8, boot | Clean boot, with no GrowerBeds warning and no ClientState copy warning |

## Risk Areas

- **HIGH (trust, not code): Aiden expects item 2 to arrive with Drop 5, and on Fri 23 Oct he will see sprouts.**
  - Mitigation: the HQ note with the opening capture and the size table, sent before the season's first evening.
- **MEDIUM: a story drifts from its schedule.**
  - Mitigation: Test 6's side-by-side table, the reviewer's read, and Content's comment. The stories are honest by review, not by code.
- **MEDIUM: 16+ players read the growers as rivals anyway.**
  - Mitigation: no rank, the "Players'" title, "Fair grower" kept, and fresh eyes' added question.
- **LOW: the sign gets crowded.**
  - Mitigation: the fallback order in Build Order step 2.
- **LOW: a weight on a grower's sign would bring back the false Guess yardstick.**
  - Mitigation: F1 forbids it, and the reviewer checks that no lbs appear on a GrowerSign before the finale.
- **LOW: an early Alt+P mid-build.**
  - Effect: the label ships hidden and empty, which is harmless.
- **LOW (P1 only): a ceremony every 10 minutes in every server.**
  - Mitigation: Test 7's server Heartbeat limit (20 ms or less) covers it.

## Mobile Checklist

- [x] Every action has a touch path: no new action (signs are read; the TendButton is unchanged).
- [x] UI is Scale-based with 44 px targets: StoryLabel lives on a world canvas. The only screen change is the Season tab's title text.
- [x] Parts are under budget: +0 Map, +0 client-local.

## Proposals for Aiden's review (not gates)

1. **Item 2's status, in words for HQ:** "Your item 2 shipped in Drop 4.1 (17 Oct). From the season's opening on Fri 23 Oct at 16:00 UTC, every free Prize bed holds a fair grower's giant beside yours, with its own sign: Fern's, Theo's, Rosie's, Bert's and Mabel's in a one-player server. They start as sprouts with yours, grow by the same tend rules, and reach 9-12 studs by Drop 5. Drop 5 adds each grower's routine to its sign and 'Players'' to the Prize board."
2. **Keep the start line:** no head start for the growers (F4).
3. **P1:** every weigh-off ends with the growers' bows, even when nobody entered (recommended).
4. **P2 and P3:** "Be the first today!" on the games' signs (recommended); the Records Board's single invitation (optional).
5. **The words:** the six routine lines (F1's drafts) and "Players' top Prize Pumpkins".

## WAITING ON AIDEN

- None

No new gate. Drop 5's existing live_publish entry covers this feature, which ships inside Drop 5's Alt+P.

Files this document was built from (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\):
- .claude\agents\luau-notes.md
- T-Interactive\games\giant-pumpkin\: architecture-v2-drop4.md, architecture-v2-drop4-1.md, architecture-v2-drop5.md (with decisions 1-70), architecture-v2-layout.md, state.json (next_planned, drop4_1, pumpkin_play), buglist.md
- T-Interactive\games\giant-pumpkin\reports\v2\: 134-fresh-eyes-judge-drop4.md, 143-experience-handoff-drop4-1.md (3.3), 152-ui-designer-drop4-1.md, 171-blind-play-drop4-1-gm-readout.md, 172-computer-player-fresh-frames-drop4-1.md, 173-fresh-eyes-judge-drop4-1.md, 185-roblox-architect-drop5-rebase.md, 215-roblox-architect-pumpkin-play.md
- T-Interactive\games\giant-pumpkin\src-mirror\ (2748546):
  - StarterPlayer\StarterPlayerScripts\Client\: GrowerBeds, FairFolk, FairLife, Podium, Notify, Hud, ContestCard, ClientState
  - ReplicatedStorage\Shared\: FolkRules, SeasonCalendar, Config\Content, Config\Balance
  - ServerScriptService\Services\: SeasonService, StandingsService, ContestService, StageService, GardenService
- T-Interactive\kits\README.md; T-Interactive\docs\policies\audience-gate.md

ARCHITECTURE COMPLETE
