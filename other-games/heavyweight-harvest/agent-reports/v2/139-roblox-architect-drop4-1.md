# Giant Pumpkin — Architecture Document
Cycle: giant-pumpkin v2 drop 4.1 "The fair comes alive", the blueprint (a patch on the live Drop 4) | Studio: 754e0097-1180-41ce-9fb8-d2eb8a5377c0 (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, GameId 10770294697; the prompt's 73b7c827-a7bd-4eeb-b16d-89d18dce8cca is gone, report 140 #7); no Studio call made | Report path: T-Interactive/games/giant-pumpkin/reports/v2/139-roblox-architect-drop4-1.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (live as place version 361 since 2026-10-16, schema v3, mirror src-mirror/ at 913f539, 47 scripts, Game Master decisions 1-33) on -drop3, -drop2 and architecture-v2.md; forward: architecture-v2-drop5.md | Task: Drop 4.1's feature document (C-HYBRID), scoped to a patch: a loading screen that shows what is on at the fair, and a first wave of NPC life for a player alone in a server (brief prompts/fair-alive.md; Aiden's request of 2026-10-16 and his pick of a patch before the season opens)
Task type: C-HYBRID | Genre: cosy pumpkin-growing contest (Simulation), the live game Giant Pumpkin Weigh-Off
Feature: The fair comes alive (Drop 4.1): the loading programme and the fair's people, wave 1
HOOK: You grow your own Prize Pumpkin all autumn: tend it every day and it grows more each time, and on 28 November everyone's is weighed at the Grand Weigh-Off.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle giant-pumpkin v2 drop 5 (report 126, online 2026-10-15), on Drop 4's (report 101, online 2026-10-14). This patch changes neither the loop, the metadata nor the place structure.
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 827 (hard limit 1200; actual before this cycle 827)

## How to read this document

- **This version replaces the one I sent earlier today.**
  - That one predates the final survey (report 140, 396 lines) and used the stale Studio id.
  - Changed here: the Studio id; report 140's findings #1-#8, decided below; the crowd spots C1, C3 and C4 dropped; floor + 3.03 for every pose; no FairNpc tag on templates; the card pictures cut from 140-world-captures.
- **Format.** A patch document (C-HYBRID) on the live Drop 4. It becomes `architecture-v2-drop4-1.md` and wins over drop4 wherever they disagree for the client and the world. Anything not named here is unchanged. Drop 5's document still holds for Drop 5, with the amendments in "Drop 5 under 4.1".
- **The server is untouched.**
  - Every script under ServerScriptService stays byte-identical to 913f539.
  - No remote is added.
  - No schema change: saves stay v3, hash 63511b45536c0867.
  - No product, pass or id changes.
  - Everything new runs on each player's client, driven by server time. The shared Config modules gain rows that only the client reads.
- **Inputs, all read:**
  - the brief;
  - the research memo (report 138: adopted, with the departures below);
  - the world-builder's survey (report 140: the rigs, the beds, five proven stroll loops L1-L5, ten crowd spots, the clear bed spots, headroom, ten captures in reports/v2/140-world-captures/);
  - fresh eyes (report 134 D and H) and blind play (127, 130);
  - the code: FairLife, CountrysideLife, Content, Balance and FairClient, plus ClientState, PatchView, WeighIn, Podium, Notify, GoalPicker, ActionBubble, SeasonService and SeasonPage where they touch this;
  - `world/d4-drop4-inventory.json`.
- **Positions.**
  - Every position below is report 140's measurement, unless marked **"prove at build"**.
  - "Prove at build" marks a new connector or extension leg. The world-builder adds it and proves it with report 140's method before the scripter relies on it.
  - Where a measurement and this document differ, the measurement wins, as long as it keeps the rules here.
- **Report 140's findings, as decided here:**

| # | Finding | Decision | Section |
|---|---|---|---|
| 1 MEDIUM | The Hub is at 199/200, and the six rigs are 104 of those parts | Every added person is client-local. Templates and clones have CanCollide off on every BasePart (UpperTorso and LowerTorso included), are posed at floor + 3.03, and **never carry the FairNpc tag**. The client-local line rises 100 → 205, with reasons. | B7, Part Budget |
| 2 | The 35° "cone" is the vertical half-field; the stage yard shows in the shot | **The people rule is "never overlap the subject":** no person may cover the pumpkin, the ScaleDisplay or the ScalePlatform in the real weigh-in shot. Being in frame is allowed, because an audience is wanted. The 8-stud cone rule for static pieces is unchanged. C3 and C4 are dropped: their heads loom at the shot's lower-right edge (capture 02b). | World Layout |
| 3 | Keep-clear zone 3 cannot hold for walkers | Zone 3 now applies only to a person standing still for longer than a pause (8 s). Walkers and pauses are exempt, since people never collide. Its examples are the C and T spots. | B2, World Layout |
| 4 | The field path's mouth is inside the cone | Walkers may cross the cone at the walks' east ends and at the FestivalPath mouth, because it is the only way into the field. They never stop there, and the subject rule holds. | B2 |
| 5 | The Trail threads the Bed1/Bed2 gap and the strip west of Bed1 | Tend spots come only from 2B's clear table. | B3 |
| 6 | d4-90's undo and apply are retired | Never run them. The world-builder adds their refusal at its first touch. | Timeline |
| 7 | The Studio id is stale | 754e0097-1180-41ce-9fb8-d2eb8a5377c0 everywhere | header |
| 8 | Rig soles sit 0.16 above the floor | FairFolk poses every person, adopted rigs included, at feet + 3.03 | B7 |

- **Where this departs from the memo (report 138):**
  1. **The programme's rows live in Content (ReplicatedStorage), not in a ReplicatedFirst module.** The Task says Drop 5's rides arrive as Content rows, and the dates need one source (SeasonCalendar on Content.Seasons). The first frame needs no config. A late Config means only that the screen keeps its splash a little longer.
  2. **Lines carry no player names, not even inside a fixed template.** This reads the brief's "fixed lines only, never player text" strictly.
  3. **Gather, stop and tend spots are FolkMark Attachments in the world (0 parts), not offsets from PodiumMark in Balance.** This keeps positions in the world, proven there (Test 2: no absolute world position in scripts).
  4. **A standing person's glance is a 1.8 s whole-body turn, FairLife's existing turn.** The neck-Transform head glance is S5.
  5. **Four visitors.** They are Rosie and Bert (named fair growers, who become Drop 5's racers) and a family (an adult and a child, unnamed). Bed 1 gets a sixth giant-keeper, Pip Furrow (the keeper), so any free bed can hold a giant. The memo's stall queue (#6) and evening crowds (#7) go to Drop 5.

| Ask (the Task) | Section |
|---|---|
| A loading screen: ReplicatedFirst, RemoveDefaultLoadingScreen, game.Loaded, PreloadAsync of instances | A |
| It shows what is on, adapting to the date; Drop 5's rides arrive as rows | A1, Config, Drop 5 under 4.1 |
| A way in, a hard cap, never a trap, never an ad, no urgency beside a price, the phone layout under the top bar | A2, A5, Content Label |
| NPC life for a solo player: population and interaction | B |
| Never posing as players; fixed lines; rate-limited chatter | B5, B6 |
| Client-side; rig and animation budgets; culling and LOD; reuse of FairLife, CountrysideLife, FairNpc, Hub.People | B7, Service Architecture |
| No schema change, purchases untouched, Minimal | Player Data, Monetization, Content Label |
| The world's conventions: reserved names, colliding decor, the cone, no new Trail crossing, part caps | World Layout |
| 4.1's client-local line with reasons, and Drop 5's line | Part Budget |
| The timeline, a strict MUST/SHOULD cut, every builder's job | Scope cut, Timeline and Build Order |
| The walkthrough, playtester deltas, gates | PLAY-TEST WALKTHROUGH, Playtester manifest deltas, WAITING ON AIDEN |

## Overview

One patch with two parts, by Thu 22 Oct, so the fair is alive when the ads start on Fri 23 Oct.

1. **The loading programme.** A one-page "Today at the fair" covers the join while the world, the Terrain, the voxel unions, the images and the sounds arrive.
   - It shows a picture of the lead event and up to five rows of what is on, dated in the player's own time zone, all at once. Even a 3-second load shows every event; a carousel would not.
   - The rows follow the season's calendar by themselves: before the opening; this week's variety and race; a fair evening now or next; Lantern Nights; the Grand Weigh-Off; the results; the season's end.
   - Skip from 1 s, a hard cap of 15 s, no forced wait, honest progress, silent, no prices, no ticking clocks.
2. **The fair's people, wave 1.** This is about routines, reactions and shared moments, not just more bodies (memo 0.1).
   - **The field is never empty.** Every free Prize bed holds a fair grower's giant, drawn on the client. Each grows on schedule by the players' own rules. Its bed sign reads "Mabel's Prize Pumpkin · Fair grower". It fades out the moment a player takes the bed.
   - **People with routines.** Four new people (Rosie, Bert and a family) walk the survey's proven loops. Rosie and Bert tend their giants in the field for most of each round.
   - **The weigh-off gathers the fair.** Before every weigh-off, the walkers and the Records Board regular gather at the stage. They cheer when the winner's pumpkin hops onto the podium, then drift back to their routines.
   - **People notice you.** Standing people glance and wave. They greet you once a visit and pass on a tip. They clap at your personal bests and cheer your records. A podium grower takes losing to you well ("Well grown! You beat my Jarrahdale."). The growers in the field cheer your tend.
   - **Never a fake player.** Named people wear a fair-style role badge; visitors wear no name at all. Lines appear on a fair-styled card, never in chat. Nobody is ever in the player list, on a board or in a count.

**A solo player's first ten minutes after 4.1, on opening day:**
- The programme covers the join, and the host waves at the gate only once it has gone, never under it.
- During Drop 3's plant, water and weigh:
  - the family passes on the North Walk and pauses at Patch 1's gate front;
  - Fairgoer4 reads the Records Board;
  - Rosie and Bert head up the walk towards the field.
- At the bell (9:00 of the round), five people gather around the stage and cheer the winners at 10:00.
- At the second weigh-in, the season intro sends the player to the field.
  - Five growers' sprouts wait there, each with a name and "Tended 1 day".
  - Rosie looks up from her bed: "Tend it once a day and it grows more each day." That answers fresh eyes' unanswered question G.

## Feature Scope

- **Flavour:** C-HYBRID.
  - Code: one ReplicatedFirst script, two pure shared modules, three client modules, four small client changes.
  - UI: two ReplicatedFirst ScreenGuis and three world-GUI templates.
  - Config: Balance and Content rows, plus Portraits ids.
  - World: FolkMark Attachments on existing floors, four rig templates in ReplicatedStorage, and buglist #64's rig properties.
  - Server and data: none.
- **Agents:**
  - build: experience-designer (build mode), world-builder, luau-scripter, Game Master (pictures);
  - check: luau-reviewer, ui-designer (finisher), roblox-playtester, computer-player (walkthrough, blind play, fresh-eyes frames).
- **World changes:** yes, with 0 Map parts.
- **Actuals before this cycle** (report 140 and the mirror):

  | Item | Actual | Line |
  |---|---|---|
  | Map | 827 (838 in the Halloween dressing) | 880 |
  | Hub | 199 (104 of them the six rigs) | 200 |
  | FairPaths | 34 | 35 |
  | FestivalField | 55 (66) | 75 |
  | Client-local parts, measured worst (Halloween and Lantern Night, solo) | 33; 44 with a full 16-dot Trail | 100 |

  Also 47 scripts, 10 RemoteEvents, schema v3.

## Content Label

Minimal, unchanged. What we will not put in:
- **Fear.**
  - Glances last at most 1.8 s.
  - Nobody follows, stares at or blocks you; people never collide.
  - People appear and leave beyond 150 studs, never beside the camera. The child is a cheerful fairgoer.
- **Violence or harm:** none.
- **A gambling look.**
  - The programme is a static page with a calm cross-fade: no reel, no spinner, no wheel.
  - No person bets, picks winners or talks odds.
  - The evening row says "More Golden pumpkins for a while", the host's own words, never a multiplier.
- **Romance and crude humour:** none. The anonymous pair is a parent and child.
- **Free text.**
  - Every line is a fixed Content.Lines row of 50 characters or fewer, with no player name inside. No TextBox.
  - Names appear only on role badges and bed-sign overlays, from Content.
- **Rewarded media feeds:** the programme is one page, not a feed. It scrolls nothing and rewards nothing.
- **Urgency beside a price.**
  - The programme holds no price, no Robux glyph, no pass, no "new offer", no "hurry" and no "last chance".
  - Dates and days only, never a seconds countdown. "Grand Weigh-Off in 30 days" is the longest unit.

PolicyService descriptors Aiden declares: none (unchanged). Drop 4's standing questionnaire question is not widened.

## Kit Composition

Base: none. The petsim kit does not fit; `kits/README.md` lists petsim only. Hazards still honoured:
- one ProcessReceipt, untouched;
- no custom chat: the speech card is a BillboardGui, never TextChatService;
- audio only from takes already verified (no new key);
- the store `GiantPumpkinPlayer_v1` untouched.

## Retention Design (what changes)

- **First 60 s (bounce).**
  - The programme covers the pop-in and leaves as soon as the first-minute assets are in.
  - The arrival beats start after it, not under it: the host's greet, the welcome back, the gift, the first trail.
  - Drop 3's minute is otherwise unchanged. No person speaks before the first weigh-in.
- **Visible progress every 30 s.**
  - People pass on the walks and pause at patch fronts. A glance or a wave when you pass.
  - In the field, a grower's scheduled tend splashes its giant, and the giant grows.
  - Every 10 minutes, the gathering at the bell shows that the weigh-off is coming (fresh eyes A: the clock "never says whether I must be there").
- **D1 return reason.**
  - The growers' giants grow every day ("Tended 8 days" tomorrow).
  - The programme names what is new: this week's variety, Lantern Nights from Mon 26 Oct.
- **Weekly live-ops slot:** unchanged. The programme's rows read the season's config, so no publish is needed through 30 Nov.

## A. The loading programme

### A1. What it shows

- **The page.**
  - Left 55%: a lead picture with a headline, one line and a chip.
  - Right: "Today at the fair · Fri 23 Oct" over up to `Loading.MaxRows` (5) rows, each with a 32 px icon, a name and a "when".
- **Choosing rows.** FairShowcase evaluates every Content.LoadingCards row's rule at the season clock `t`.
  - It keeps the rows that show, sorts them by priority (ties keep row order) and takes the first five.
  - The lead shows row 1, then cross-fades through the rows' pictures every `Loading.LeadCycleSeconds` (3) while the screen stays.
  - It marks the lead's row with an outline and a small arrow, not colour alone.
- **The clock.** `t = workspace:GetServerTimeNow() + (ReplicatedStorage SeasonClockOffset or 0)`, which is ClientState.seasonNow's formula. The offset exists in Studio only, so the dev clock drives it.
- **Local dates.** `DateTime.fromUnixTimestamp(t):FormatLocalTime(format, LocalizationService.RobloxLocaleId)`, with SeasonPage's formats ("ddd D MMM", "ddd D MMM, h:mm A", "h:mm A").
- **Days to go.** SeasonPage's rule: `floor((finaleAt − t) / 86400)`, shown from 1.

| # | id | rule (FairShowcase.Rules) | priority | icon (Portraits) | picture (Portraits.Loading) | name / when / lead (Content.Copy keys; draft words) |
|---|---|---|---|---|---|---|
| 1 | eveningnow | eveningNow: an evening runs now | 100 | the evening's `Event_<Name>` | Evening | LoadEveningNowName "{event} now" / LoadEveningNowWhen "More {look} pumpkins for a while" / LoadEveningNowLead "The fair's evening is on at the weigh-in." |
| 2 | finaleday | finaleDay: the local date of finaleAt, before finaleAt | 99 | Items.Medal_Gold | Finale | LoadFinaleDayName "Today: the Grand Weigh-Off" / LoadFinaleDayWhen "{time}" / LoadFinaleDayLead "Every Prize Pumpkin is weighed. Medals for every grower." |
| 3 | halloweenweekend | dates: from 1793318400 (Fri 30 Oct 00:00 UTC) to 1793577600 (Mon 2 Nov) | 98 | Items.Event_LanternNight | Lantern | LoadWeekendName "Halloween weekend" / LoadWeekendWhen "Lantern Night every other hour" / LoadWeekendLead "Lantern-faced giants glow at the Prize Pumpkin Field." |
| 4 | opening | beforeOpen: before the current or next season's openAt | 95 | Items.Prize | Opening | LoadOpeningName "Prize Pumpkin Season" / LoadOpeningWhen "Opens {datetime}" / LoadOpeningLead "Grow one free giant all autumn." |
| 5 | results | finaleDone: finaleAt ≤ t < endsAt | 95 | Items.Medal_Gold | Finale | LoadResultsName "The Grand Weigh-Off is done" / LoadResultsWhen "Medals for every grower" / LoadResultsLead "See every final weight at the Prize Pumpkin Field." |
| 6 | lantern | window "halloween", leadSeconds 345600 (from Thu 22 Oct 00:00) | 92 on, 80 soon | Items.Event_LanternNight | Lantern | LoadLanternName "Lantern Nights" / LoadLanternWhen "Halloween week" (soon: LoadLanternWhenSoon "From {date}") / LoadLanternLead "Lantern faces for your Prize Pumpkin." |
| 7 | season | seasonOpen: openAt ≤ t < finaleAt, and not on the finale's local day | 90 | Items.Prize | Field | LoadSeasonName "Prize Pumpkin Season" / LoadSeasonWhen "Grand Weigh-Off in {n} days" (one: LoadSeasonWhenOne "Grand Weigh-Off tomorrow") / LoadSeasonLead "Tend your free giant once a day." |
| 8 | over | afterEnd: t ≥ the last season's endsAt and no next season | 90 | Items.Prize | Field | LoadOverName "Thanks for a great season!" / LoadOverWhen "Your giant stays on show" / LoadOverLead "The weigh-off goes on every 10 minutes." |
| 9 | week | weekRace: seasonOpen and the week's race is one crop | 85 | that crop's plain portrait | Week | LoadWeekName "This week: {crop}" / LoadWeekWhen "Until {date}" (`SeasonCalendar.saleEndsAt`) / LoadWeekLead "New at the stall, with a race for the heaviest." |
| 10 | encore | weekEncore: seasonOpen and the race is "*fall" | 85 | Items.SeedBag | Week | LoadEncoreName "Every fall variety is back" / LoadEncoreWhen "Until {date}" / LoadEncoreLead "This week's race: the heaviest fall pumpkin." |
| 11 | evenings | eveningNext: openAt ≤ t < endsAt, none now, a next one exists | 70 | the next evening's `Event_<Name>` | Evening | LoadEveningsName "Fair evenings" / LoadEveningsWhen "Next: {event}, {time}" / LoadEveningsLead "A fair evening every hour, each with its own look." |
| 12 | weighoff | always | 40 | Items.Contest_1st | Weighoff | LoadWeighOffName "The Weigh-Off" / LoadWeighOffWhen "Every {n} minutes" (n = Contest.RoundSeconds / 60) / LoadWeighOffLead "Weigh your heaviest pumpkin. The top 3 win rosettes." |
| 13 | grow | always | 30 | the Atlantic Giant's plain portrait | Grow | LoadGrowName "Grow a giant" / LoadGrowWhen "In your own patch" / LoadGrowLead "Plant, water and weigh it on the fair's stage." |

**The programme through the season** (UTC clocks; Test 8 and the walkthrough check the first-row ids):

| When | Rows, in order (the first is the lead) |
|---|---|
| Thu 22 Oct (the release day) | opening "Opens Fri 23 Oct, 12:00 PM" (US Eastern), lantern "From Mon 26 Oct", weighoff, grow |
| Fri 23 Oct 16:15 (Golden Hour) | eveningnow, season, week (Porcelain Doll until Fri 30 Oct), lantern (soon), weighoff |
| Thu 29 Oct 12:30 | lantern, season "in 30 days", week, evenings "Next: First Frost, 1:07 PM" (UTC), weighoff |
| Sat 31 Oct, a Lantern Night | eveningnow, halloweenweekend, lantern, season, week (Black Futsu) |
| 2-27 Nov | (eveningnow), season, week or encore, evenings, weighoff, grow |
| Sat 28 Nov before 18:00 UTC | (eveningnow), finaleday, encore, evenings, weighoff |
| 28-30 Nov after the finale | results, (eveningnow) or evenings, weighoff, grow |
| from Mon 30 Nov | over, weighoff, grow |

**Content rules** (the reviewer reads every Copy row):
- Every row is a free thing to do.
- No price, no Robux, no pass, no "hurry" or "last chance".
- Dates and days, never seconds.
- Lengths: a name of 24 characters or fewer, a "when" of 30 or fewer, a lead of 60 or fewer.
- No spoilers: Drop 5's games show only from their release.

### A2. Timing, Skip and the cap

- **Two boot literals.** `HARD_CAP_SECONDS = 15` and `SKIP_AFTER_SECONDS = 1` are the only constants in `ReplicatedFirst.LoadingScreen`. Both must hold before Balance can arrive. Test 2 checks they are the only literals; every other tunable is `Balance.Loading`.
- **The order** (the memo's pitfalls designed out):
  1. Wait for PlayerGui, with a timeout, never forever. Parent LoadingBackdrop, and LoadingGui showing the Splash (text and colour only, no image). Only then call `ReplicatedFirst:RemoveDefaultLoadingScreen()`, so nothing flickers.
  2. Before anything can fail, schedule `task.delay(HARD_CAP_SECONDS, leave, "Cap")` and the Skip at `SKIP_AFTER_SECONDS`. Everything after this runs inside pcall.
  3. **Config.** WaitForChild for Shared, Config and the required modules, each with the time left to the cap. When they arrive, require FairShowcase and fade the Programme in over the Splash. If they never arrive, the Splash stays until the screen leaves.
  4. **Pictures.** Preload each row's picture and icon as ImageLabel instances, never strings (decision 21's note), with the per-asset callback. A row's picture fades in when its own asset arrives; until then the row shows its colour and icon.
  5. **Loaded.** On `game:IsLoaded()` or `game.Loaded`: status "Almost there", then the first-minute preload (A3).
  6. **Leave (ClosedBy "Ready")** when the preload is done or `Loading.PreloadSeconds` (4) has passed, and FairClient has started (its `ModulesStarted` attribute above 0; waited for at most `Loading.ClientWaitSeconds`, 3, after Loaded). The HUD therefore exists when the screen leaves.
- **Skip** (from 1 s; ClosedBy "Skip").
  - After Loaded, it leaves at once.
  - Before Loaded, it hides the programme behind a plain "Almost there…", because the world cannot be shown before its scripts run. It then leaves the moment Loaded fires, or at the cap.
- **No minimum wait.** A cached join leaves in about 1-2 s. The same information is on the Season tab and the event chip.
- **Leave.**
  - It runs once, is idempotent and cannot error.
  - Fade: `Loading.FadeSeconds` (0.35), or 0 with ReducedMotion.
  - It sets `LoadingGui:SetAttribute("Phase", "Done")`, then destroys both guis.
  - It writes test hooks on the LoadingScreen script itself: `LoadingPhase` ("Splash", "Programme", "Plain", "Leaving", "Done"), `ClosedBy` ("Ready", "Skip", "Cap", "Dev"), `ShownSeconds`, `Rows`, `FirstRow`, `PreloadDone`, `PreloadTotal`.
- **Studio only** (`RunService:IsStudio()`; ReplicatedFirst attributes the preflight removes):
  - `DevSkipLoading` leaves at once (ClosedBy "Dev"), for drills;
  - `DevLoadingIgnoreLoaded` never treats the game as loaded, which tests the cap.
- **Once per join.** ResetOnSpawn is false on both guis. A respawn never brings the screen back, and ReplicatedFirst scripts run once per join.

### A3. Preload and progress

- **The first-minute set**, as instances, after Loaded. ContentProvider's own advice: "only preload essential assets, not the entire Workspace".
  - The NPC animations, as Animation instances: `Balance.NpcAnimations` plus `Folk.WalkAnimationId`. This also removes buglist #14's cause (Idle's length read 0 while loading).
  - The arrival sounds, as unparented Sound instances (`Loading.FirstMinuteSounds`): UiTap, Plant, Water, Coins, GrowStep, Harvest.
  - `StarterGui.{Loading.FirstMinuteGuis}`: HudGui, ActionGui, MomentGui.
  - `Workspace.Map.{Loading.FirstMinuteMap}`: Hub, Patches and FairPaths, the arrival area.
- **Honest progress.**
  - Before Loaded: an indeterminate shimmer and "Loading the fair".
  - After Loaded: n of N assets from the callback, "Almost there", then "Ready".
  - Never a fake timer, never `RequestQueueSize`, never a bar parked at 99%.
- **Silent.** The player's volume settings are not loaded yet.

### A4. The handshake with the first minute

- **FairClient holds the moment lock while the screen is up.**
  - After its inits, if `PlayerGui.LoadingGui` exists and its Phase is not "Done", it calls `ClientState.beginMoment("Loading")`.
  - It ends the moment on Phase "Done", on the gui's Destroying, or at the backstop `Loading.MomentCapSeconds` (20), whichever comes first.
  - It connects first and checks second, so a screen that leaves during init cannot strand the lock.
- **Every beat that already waits on `ClientState.busy()` now waits for the screen** (code read):
  - Notify's welcome back (its BufferSeconds 30 outlasts the cap);
  - Satchel's gift pop;
  - Season's A1 intro;
  - GoalPicker's onboarding, plot and Prize trails;
  - ActionBubble's focus;
  - Notify's notices;
  - ContestCard's result.
- **One beat drops instead of waiting: PatchView's first greet.**
  - Today it clears `_greetPending` and then skips the greet if busy.
  - 4.1 moves the busy check into the condition, so "HostWelcome" plays after the screen. Today any join overlay would lose the host's welcome.

### A5. Layout (the experience-designer builds; the numbers are the brief)

- **Two ScreenGuis**, both in ReplicatedFirst, both ResetOnSpawn false.
  - `LoadingBackdrop`: ScreenInsets None, IgnoreGuiInset true, DisplayOrder 100. Artwork only, so the top 58 px band under Roblox's top bar shows only the backdrop and its bunting.
  - `LoadingGui`: ScreenInsets CoreUISafeInsets, DisplayOrder 101. Every word and the Skip button.
- **Usable area** (report 138 2.5): about 750 x 311 at 844x390, about 635 x 301 at 667x375.

  | | 844x390 | 667x375 |
  |---|---|---|
  | Lead picture (16:9) | about 412 x 232 | about 349 x 196 |
  | Right column width | about 337 | about 286 |

- **On the picture:** the lead's headline (24 px) and line (16 px) sit on a scrim over its lower part. The chip (14-15 px) sits at its top-left.
- **The right column:** the heading (18 px) and five rows of 44 px or more. Each row has a 32 px icon, a name (16-18 px bold) and a "when" (14-15 px).
- **The bottom strip:** the progress bar (6 px) and the status (14 px) under the picture.
- **Skip:** bottom right of the right column, at least 96 x 44 px, inside the safe area.
- **If five rows do not fit at 667x375** at those sizes, `Loading.MaxRows` drops to 4. Test 5 decides; it is a config row.
- **Tall screens** (portrait tablets): the picture on top, the rows below.
- **Colours** from the fair's palette, body text at 4.5:1 or better:
  - backdrop: warm brown #3a2416 with a gradient to #5b3a24;
  - text: cream #f3e3c3;
  - Skip and the highlight: pumpkin #ef7d22.

### A6. Accessibility and input

- **Text** uses fixed TextSize, wrapping and AutomaticSize, never TextScaled, so `GuiService.PreferredTextSize` applies. At Larger and Largest, each row drops its "when" line.
- **ReducedMotionEnabled:** no cross-fades; the lead swaps, or stays on row 1.
- **PreferredTransparency** multiplies the panels' background transparency.
- **Skip input:** touch and mouse (Activated), Enter or Space, gamepad ButtonA or ButtonB, from 1 s. Never Escape, which is Roblox's menu.

## B. The fair's people, wave 1

### B1. The cast

| id | Who | Rig | Owner (client) | Routine | Prize giant (bed) | Badge |
|---|---|---|---|---|---|---|
| (host) | Hattie Marrow | Hub.People.Host | FairLife (unchanged beats) | stage, greets, podium | none | "Hattie Marrow · Fair host" |
| (keeper) | Pip Furrow | Hub.People.Keeper | FairLife (unchanged; a tap still opens the stall) | the stall | Bed 1, when free | "Pip Furrow · Seed stall" |
| fern | Fern (FairGrowers 1) | Hub.People.Fairgoer1 | FairFolk (adopted) | the growers' row; S1 tend trips | Bed 2 | "Fern · Fair grower" + the sun hat |
| theo | Theo (2) | Fairgoer2 | FairFolk | the row; S1 | Bed 3 | "Theo · Fair grower" + sun hat |
| mabel | Mabel (3) | Fairgoer3 | FairFolk | the row; S1 | Bed 6 | "Mabel · Fair grower" + sun hat |
| board | (the Records Board regular) | Fairgoer4 | FairFolk | the board; gathers at the bell | none | none |
| rosie | Rosie | Assets.People.Rosie (new) | FairFolk | tends Bed 4 most of each round; gathers | Bed 4 | "Rosie · Fair grower" + sun hat |
| bert | Bert | Assets.People.Bert (new) | FairFolk | lingers at the stage, then tends Bed 5; gathers | Bed 5 | "Bert · Fair grower" + sun hat |
| parent | a fairgoer | Assets.People.FolkParent (new) | FairFolk | the family's circuit | none | none |
| child | a fairgoer's child | Assets.People.FolkChild (new, 0.8 scale) | FairFolk | 2.5 studs behind the parent | none | none |

- **Rosie and Bert** are the fair names Drop 5 introduces for the regatta. 4.1 introduces them, so the racers are people the player has met.
- **Voices** (the experience-designer writes the final lines in them):
  - Mabel: the forty-autumn veteran, proud and a warm rival.
  - Theo: young, excitable, measures everything.
  - Fern: gentle, talks to her pumpkins.
  - Rosie: cheerful and practical, the field's teacher.
  - Bert: laid-back, rests on Sundays.

### B2. Routines on server time, and the gathering

**The model** (pure, in FolkRules; the same picture on every client, as memo 1.4 and Drop 5's racers do):

- **The round.** Every routine is anchored on the weigh-off round.
  - τ = t − ContestStartsAt, from ClientState.contest(). It falls back to `ContestRound.bounds(serverNow, Contest.RoundSeconds, Contest.OffsetSeconds)` while the attributes read 0 at boot.
- **The anchor.** A route's anchor is where its person stands across the round boundary: a gather spot at the stage, or a grower's home on the row.
  - It is reached at `anchorArrive`: Contest.RoundSeconds − Folk.GatherLeadSeconds = 600 − 80 = 520, 20 s before the call at 540.
  - It is left at `anchorLeave` (`Folk.GatherHoldSeconds`, 14), after the ceremony's clear at 6 and the re-hop at 7.4.
- **Steps.** A route is an ordered list of steps over FolkMarks. Kinds:
  - **walk:** a waypoint passed through;
  - **pause:** a fixed `seconds`, at most `Folk.CorridorPauseSeconds` (8). A pause may stand on a Trail corridor, because report 140 #3 shows the loops share the corridors;
  - **linger:** flexible, only at a spot that meets zone 3: 4 or more studs from every required Trail route;
  - **tend:** a linger at a bed's clear spot (2B);
  - **anchor.**
- **Timing.**
  - FolkRules walks each leg at `Folk.StrollStudsPerSecond` (5) and adds the pauses.
  - It gives the slack (anchorArrive − anchorLeave − walking − pauses) to the lingers, by their `share`.
- **Motion.**
  - The walk animation plays at `speed / Folk.WalkAnimStudsPerSecond`, measured at build so feet do not slide.
  - Walkers face their direction of travel, smoothed through corners over `Folk.TurnReachStuds` (1.5, CountrysideLife's ground reach).
  - The child walks `Folk.GroupGapStuds` (2.5) behind the parent on the same proven line, never beside it. At stops it takes the step's `pairMark`.
- **Route changes apply at the next round boundary,** when every route stands at its anchor:
  - **Before the opening** (SeasonState "Before", the field's gate shut), Rosie and Bert walk their `away` routes and linger at the stage. They switch at the first boundary after 16:00 UTC Fri 23 Oct; the opening itself falls at τ 450.
  - **A player takes a grower's bed mid-round:** the grower fades out with the giant (0.3 s, a DirtPuff) and fades in once on the away route.
  - **S1's rota** picks its walking grower at the boundary.
- **Short Studio rounds** (`DevContestRoundSeconds` other than 600): people hold at their anchors. This is documented Studio-only degradation.
  - Testers can warp the folk clock with the client-local attribute `Workspace.ClientFx.People.DevRoundOffset` (seconds, read in Studio only).
  - It moves the routines only. The real weigh-off does not move, so the cheer still waits for the real ceremony.
- **The cone (report 140 #2, #4).** People are 4.6 studs tall, under the 8-stud rule.
  - They may stand in the weigh-in frame as an audience, but never over the subject (World Layout).
  - Walkers cross the cone only at the North Walk's east end and the FestivalPath mouth, the one way into the field, and never stop there.

**The gathering** (memo #1, the bell as the fair's countdown):

| Round time | What happens |
|---|---|
| 495-520 | The walkers converge on the stage along their routes' last legs |
| 520 | Five people stand at their gather spots, each facing the scale: C2 (Fairgoer4), C5 and C6 (the family), C9 (Rosie), C10 (Bert). The growers are on their row; the host comes to the podium at the call |
| 540 (the bell, HostCall) | The crowd shifts on its idles. No text, so nothing competes with the host |
| ceremony +1.4 s (1st place's hop; Podium's existing `FairLife.cheer()`) | Every gathered person and the growers cheer, each starting 0-0.4 s apart (`Folk.CheerStaggerSeconds`), over the existing Claps |
| +7 s | The highest-placed fair grower below the local player says its line (B4), after the podium clears at 6 s |
| 14 | They drift back to their routines |

**The crowd spots used.**
- In the shot, all measured by report 140 2D:
  - C5, C6, C9 and C10 stand in the weigh-in frame as small figures on the lower flanks;
  - C2's head reaches the frame's bottom edge at D 8 and above.
- **C1, C3 and C4 are not used:**
  - C1 stands on Green_FlowerBorder_East (x 22.5..24.5);
  - C3's and C4's heads loom large at the shot's lower-right edge (capture 02b).
- **Lingers use only C7, C8, C9 and C10.**
- **More spots:** report 140 found more free cells (the north-east yard x 46..62, z −36..−29, and a strip x 30..34, z −34..−28). The world-builder measures new spots there if Drop 5 needs them.

**The routes** (draft step lists).
- The experience-designer's handoff sets the final steps and shares; FolkRules derives the times.
- MarkIds are in World Layout; "X" marks a leg to prove at build.

| Route | Anchor | Steps | Lingers |
|---|---|---|---|
| family (parent; the child behind, pairMarks at stops) | C5 (child C6), Watch | C5 → F2 (pause 6, Point at the growers' row) → F3 → F4 → X_F4S4 → S4 (pause 6, Patch 6 front) → S3 → S2 (pause 6, Patch 5 front) → S1 → X_S1W (pause 6, Patch 4 front; there and back on the lane) → S1 → S8 → X_S8P3 → P3 → P2 (pause 8, the stall front) → P1 → X_P1N9 → N9 → N1 → X_N1W (pause 6, Patch 1 front; there and back) → N1 → N2 (pause 8, Point at the Records Board) → N3 → N4 → N5 (pause 6, Patch 3 front) → N6 → X_N6C7 → C7 (linger) → C5 | C7 1.0 (child C8), Chat; about 5 min a round in the south-east yard, as small figures in any weigh-in shot |
| rosie | C9, Watch | C9 → N6 → N5 → X_E1 → X_E2 → X_E3 → X_G1 (the field's gate) → R1 (pause 4, into the field) → R2 → R3 → R4 → X_B1 (the BedWalk's west end) → X_V4 → T4W (tend, Bed 4) → X_V4 → X_B1 → R5 → R6 → R7 → R8 → X_G1 → X_E3 → X_E2 → X_E1 → N5 → N6 → C9 | T4W 1.0 (about 7 min a round) |
| rosie_away | C9 | C9 → N6 → N5 → N4 → N3 → N2 (pause 8) → N1 → N9 → N8 → N7 → N6 → C9 | C9 1.0, Chat |
| bert | C10, Watch | C10 (linger) → N6 → N5 → X_E1 … X_G1 → R1 (pause 4) → R2 → R3 → R4 → X_B1 → X_B2 (the Bed4/Bed5 gap mouth) → T5W (tend, Bed 5) → back the same way → C10 | C10 0.35, T5W 0.65 (in the field about τ 200-480) |
| bert_away | C10 | C10 → N6 → N5 → N4 → N3 → N4 → N5 → N6 → C10 | C10 1.0, Chat |
| board (Fairgoer4) | C2, Watch | C2 → X_C2N3 → N3 → H_BOARD (linger, Look at the board) → N3 → X_C2N3 → C2 | H_BOARD 1.0 (leaves home about τ 508) |
| trip_fern / trip_theo / trip_mabel (S1) | H_FERN / H_THEO / H_MABEL, Look | home → X_Y1 → X_Y2 → X_E2 → X_E3 → X_G1 → R1 → R2 → R3 → X_V2 / X_V3 / X_V6 → T2R / T3R / T6R (tend) → back → home | the tend 1.0 |

- **Field coverage.** Someone tends in the field from about τ 50 to 480, and both Rosie and Bert from about 200 to 430.
- **The rota (S1).** `Folk.GrowerRota` is {"mabel", "theo", "fern"}. Round n's grower is `rota[n % 3 + 1]`, where n = floor((startsAt − Contest.OffsetSeconds) / Contest.RoundSeconds).
  - Two of the three stay on the row in every weigh-in shot (memo #2).
  - The one away hangs `Assets.Ui.TrolleyCard` "Back for the bell" (Copy TrolleyAway) on its trolley: a GUI, 0 parts.

### B3. The growers' giants in the free beds (GrowerBeds)

- **Who and where.** Each FairFolk row with `bed > 0` keeps a giant there: Pip 1, Fern 2, Theo 3, Rosie 4, Bert 5, Mabel 6.
  - A giant shows while its bed's `OwnerUserId` is 0, i.e. no player in the server holds Patch k (SeasonService writes OwnerUserId at the join), and once the season has opened.
  - A solo player on Patch 1 sees five growers' giants beside their own bed.
- **Weight: the players' own rules, never purchases** (FolkRules.growerLbs, pure):
  - **Planting:** at `openAt + plantDelaySeconds`.
  - **Daily tends:** at the row's `tendHours` (UTC). The day's first tend adds `SeasonCalendar.dayGain(k)`.
  - **Extra tends:** each needs `Season.ExtraTendGapSeconds` since the last tend, at most `Season.TendsPerDay` a day, and adds `floor(dayGain(k) × Season.ExtraTendShare)`.
  - **Rest days:** a `restWeekdays` day adds `Season.NeglectLbsPerDay` once it has passed.
  - **The finale:** tends close at finaleAt, and the weight then holds.
  - **Size:** `SeasonCalendar.prizeDiameter` and `medalFor`, as for players' Prizes.
  - **Yardsticks:** Fern, at one tend a day, finishes exactly where a player tending once a day from the opening does. Mabel shows the four-a-day ceiling.

| Grower (bed) | Plants (after 16:00 Fri 23 Oct) | Tends (UTC) | Thu 29 Oct 12:30 (the walkthrough clock) | At the Grand Weigh-Off |
|---|---|---|---|---|
| Pip (1) | +240 s | 6:00 | (Bed 1 is the solo player's) | 20,720 lbs, Gold |
| Fern (2) | +120 s | 12:00 | 1,820 lbs, 7 tend-days, D 7.3 | 20,720, Gold |
| Theo (3) | +300 s | 9:00, 18:00 | 2,145, 7, D 7.7 | 25,620, Gold |
| Rosie (4) | +60 s | 7:00, 13:00, 20:00 | **2,520, 7, Bronze**, D 8.2 | 30,800, Champion |
| Bert (5) | +600 s | 15:00, Sundays off | 1,250, 5 tend-days, D 6.5 | 16,570, Gold |
| Mabel (6) | +30 s | 1:00, 7:00, 13:00, 19:00 | 2,875, 7, Bronze, D 8.5 | 35,880, Champion, D 19.8 |

- **The model.** A client-local clone of `ReplicatedStorage.Assets.PumpkinPreview` (the Podium's template), set up as SeasonService builds a Prize:
  - **Parts:** the stem Rosette and the weight tag are removed, leaving 5 parts.
  - **Colours:** Body and Ribs in the season row's prizePalette, SmoothPlastic.
  - **Face:** plain in the body colour. In the Halloween dressing (`SeasonCalendar.dressingOn(row, "halloween", t)`) it becomes the Jack face: Neon in `Content.MutationById.jack.faceHex` (#ffd35c), SeasonService's colour. S4 swaps in each grower's own lantern face.
  - **Placing:** ScaleTo the diameter over `Visual.TemplateDiameterStuds`, pivoted with `PumpkinLook.slotPivot(soil, anchor)`.
  - **Collision:** the template's own settings, exactly as players' Prize models (a free bed's giant answers a bump as a real one does).
  - **Name and hooks:** `Workspace.ClientFx.Growers.Grower_<id>`, with FolkId, BedIndex, Lbs, TendDays, Medal and Face.
- **The sign overlay.** A clone of `Assets.Ui.GrowerSign` (SurfaceGui), Adornee `Bed<k>.BedSign`.
  - It copies SignGui's layout (report 140 2B): Face Front, CanvasSize 800 x 600, LightInfluence 0.2, OwnerLabel 0.92 x 0.64 at TextSize 76, DaysLabel 0.92 x 0.19 at 44.
  - ZOffset is one above SignGui, over an opaque Panel, so the server's "Prize bed" never shows through.
  - OwnerLabel uses `Text.PrizeBedOwner` with the grower's name ("Rosie's Prize Pumpkin").
  - GrowerMark reads "Fair grower" (`Copy.PlateGrowerMark`), with the podium plate's SunHat mark.
  - DaysLabel uses the server's own wording rows (`Text.PrizeBedDays`, `PrizeBedDay`, `PrizeBedDaysMedal`, `PrizeBedDayMedal`), and `PrizeBedFinal` after the finale.
  - It hides the moment the bed is taken; the server's sign, unchanged, then shows the player.
- **Life.**
  - **Ambient:** at a grower's scheduled tend, a shown giant within `Folk.TendFxStuds` (80) of the camera gets a WaterSplash burst, a re-scale pop (Motion pop) and the Water take at roll-off 40. If the grower is at its bed, it plays its tend gesture.
  - **Reactive:** a taken bed shrinks its giant out (leave 0.2 s) with a DirtPuff; a freed bed pops it back (pop 0.18 s).
- **Never on a board.** StandingsService, StageService and ContestService never see a client-local giant, so the race boards stay players only. Rosie says so: "We growers aren't on the boards. They're yours!"

### B4. Noticing and reactions (FairFolk moves, FolkTalk speaks)

| Trigger | Who | What | Limit |
|---|---|---|---|
| You are within `Folk.GlanceStuds` (15) and inside `Folk.GlanceConeDegrees` (75) of a standing person's facing | that person (Near tier) | turns to you over Motion.SettleSeconds, holds `Folk.GlanceSeconds` (1.8), turns back | `Folk.GlanceRepeatSeconds` (20) per person |
| The same, for the field's tenders | Rosie, Bert, the S1 grower | look up from the giant: the same turn, within `Folk.TendNoticeStuds` (30), any direction | as above |
| A glance | that person | Wave | `Folk.WaveRepeatSeconds` (180) per person; never two folk waves within `Folk.WaveGapSeconds` (6) |
| A walker passes within GlanceStuds ahead | the walker | Wave while walking (no turn, no line) | the wave limits |
| A walker's next 3 studs come within `Folk.YieldStuds` (3) of your character | the walker | eases up to `Folk.YieldSideStuds` (2) aside, then back to its line (local only) | — |
| A glance, inside the speech budget (B5) | that person | its next line (the greeting first, then tips) | B5 |
| Any of your weigh-ins (WeighIn's existing `FairLife.watch`) | standing folk within `Folk.ReactStuds` (45) of the scale | turn to watch for Npc.WatchSeconds (4), as the fairgoers do today | — |
| Your personal best (`FairLife.cheer("Best")`) | up to `Folk.BestCheerers` (3) nearest standers within ReactStuds, plus the nearest grower | they cheer; the grower says its bestLine (a priority line) | `FolkTalk.ReactRepeatSeconds` (300) per grower |
| Your fair record (`FairLife.cheer("Record")`) | every shown person | they cheer (the host's record shout exists) | — |
| The podium's 1st hop (`FairLife.cheer()`: kind "Podium") | the gathered crowd and the growers | they cheer, staggered | — |
| The ceremony + `FolkTalk.BeatenDelaySeconds` (7), when you placed 1-3 and a Hub grower placed below you (read from ClientState.contest().podium; off the podium counts as below) | the highest-placed such grower | its beatenLine ("Well grown! You beat my Jarrahdale.") | once per grower per session; never when you lose |
| Your tend (Season's PrizeTendsToday rising) | a grower within `Folk.TendCheerStuds` (30) of you | cheers (no line) | — |
| A light pumpkin | — | no reaction | — |

### B5. The speech budget and the lines

- **The card.** Folk lines show on `Assets.Ui.FolkSay`, one pooled BillboardGui.
  - Adornee is the speaker's Head; MaxDistance `FolkTalk.SayStuds` (40); AlwaysOnTop false, so walls hide it.
  - A cream card with brown 16 px text, at most 2 lines, never the speaker's name (the badge has it).
  - It never enters the chat window, and it is styled unlike player chat: an honesty marker.
  - It sidesteps `BubbleChatConfiguration.BubbleDuration` (30 s by default, one global setting). A line lives `FolkTalk.LineMinSeconds`-`LineMaxSeconds` (4-6 s; 4 + 0.05 s per character).
  - The host and the keeper keep DisplayBubble, unchanged. S3 styles their bubbles.
- **The budget** (report 138 3.2):
  - **Spacing:** one folk line on screen at a time; at least `FolkTalk.LineGapSeconds` (25) between any two; at least `SpeakerGapSeconds` (90) per speaker.
  - **Quiet moments:** no line within `HostQuietSeconds` (6) of a host or keeper line, during a moment, with a panel open, with the head behind the HUD row (FairLife's rule, exposed as `FairLife.headClearAt`), or outside the Near tier.
  - **Quiet start:** nothing in the first `QuietAfterJoinSeconds` (60), and nothing before `MinTutorialStep` (3, the first weigh-in).
  - **Long stays:** the rate halves after `LongStaySeconds` (600) within `LongStayStuds` (60) of one spot.
  - **No repeats:** each person's pool is drawn in order, greeting first, without repeats within a session. When it runs out, the person goes quiet and only gestures.
  - **Reactions** (bestLine, beatenLine) are priority lines. They skip the gap rules, still wait for an empty card and a clear head for at most `Npc.PriorityWaitSeconds` (6), then drop.
- **The lines** (Content.Lines; the designer may change words, never keys).
  - Each is 50 characters or fewer, with no names, no prices, no odds and nothing negative. The reviewer reads every one.
  - `Content.FolkLineWhen` gates a key by context: "seasonOpen", "beforeOpen", "halloween", "evening:<id>" or "gather". A key with no entry is always allowed.

| Person | Keys and draft words |
|---|---|
| Rosie | RosieHello "Morning! My giant's drinking well today."; RosieTip1 "Tend it once a day and it grows more each day." (seasonOpen); RosieTip2 "Missed a day? It still grows a little." (seasonOpen); RosieTip3 "Come back in 3 hours for an extra tend!" (seasonOpen); RosieTip4 "We growers aren't on the boards. They're yours!"; RosieTip5 "Lantern faces are out for Halloween week!" (halloween); RosieWait "The field opens soon. I can't wait!" (beforeOpen); RosieBest "Ooh, that's your best one yet!" |
| Bert | BertHello "Ah, hello. Lovely weather for pumpkins."; BertTip1 "I tend mine once a day. Slow and steady." (seasonOpen); BertTip2 "I rest on Sundays. It still grows a little!" (seasonOpen); BertTip3 "The weigh-off's every ten minutes. Good fun!"; BertTip4 "Medals go to every grower on 28 November." (seasonOpen); BertTip5 "Have a look at the race boards by the gate."; BertWait "Field's still shut. Soon, though." (beforeOpen); BertBest "Now that's a fine pumpkin." |
| Mabel | MabelHello "Forty autumns growing giants. Still a thrill!"; MabelTip1 "My Jarrahdale's 900 lbs. Think you can beat it?"; MabelTip2 "Four tends a day. That's my secret." (seasonOpen); MabelTip3 "Big pumpkins need patience. And water."; MabelTip4 "Ribbons pay their weight in coins, you know."; MabelBest "Now that's a pumpkin!"; MabelBeaten "Well grown! You beat my Jarrahdale." |
| Theo | TheoHello "Did you see the scale? I measure everything!"; TheoTip1 "Every watering adds pounds. I keep a chart!"; TheoTip2 "Golden Hour means more Golden pumpkins!" (seasonOpen); TheoTip3 "My Cinderella's 350 lbs. Beat me fair and square!"; TheoTip4 "Heavier pumpkins sell for more coins!"; TheoBest "A personal best! I saw it on the scale!"; TheoBeaten "Whoa, you beat my Cinderella! Well grown!" |
| Fern | FernHello "Shh, my pumpkins are napping. Hello!"; FernTip1 "I sing to my Sugar Pies every morning."; FernTip2 "Moon seeds grow while you're away!"; FernTip3 "Small pumpkins are sweet. Big ones win, though!"; FernTip4 "My Sugar Pie is 120 lbs. Isn't she lovely?"; FernBest "Lovely! What a beauty."; FernBeaten "Oh, well done! You beat my Sugar Pie." |
| parent | FamilyHello1 "Lovely day for the fair!"; FamilyHello2 "Have you seen the giants on the stage?"; FamilyHello3 "Those Prize Pumpkins are huge this year!" (seasonOpen); FamilyHello4 "We come for the weigh-off every time."; FamilyGolden "What a golden evening!" (evening:goldenhour); FamilyLantern "Look at all the lantern faces!" (evening:lanternnight); FamilyGather "Here comes the weigh-off!" (gather) |
| child | KidHello "Pumpkins! Pumpkins everywhere!" |
| board | BoardHello "I check the Records Board every day."; BoardTip1 "Someone's going to beat that record soon."; BoardTip2 "The heaviest pumpkins end up on this board!" |

### B6. Never a fake player

- **No Player object.** People are client-local models or Map rigs. So they are never in:
  - the player list, the leaderstats or the chat window;
  - any count;
  - a race board, Fair Records or StandingsService.
  - The podium's fair growers keep their existing "Fair grower" plate and sun hat.
- **Badges, not name tags.** Named people wear `Assets.Ui.FolkBadge`: a wooden tag with the name (16 px bold) and the role (14 px). Growers add the sun hat. MaxDistance is `Npc.NameDisplayStuds` (50).
  - The Humanoid's own display is off (DisplayDistanceType None).
  - FairLife badges the host and the keeper; FairFolk badges the growers.
  - Visitors and Fairgoer4 carry no name at all.
- **Looks.** Templates are built from a HumanoidDescription with body colours and the fair's voxel accessories only.
  - Never a real user's avatar (no `CreateHumanoidModelFromUserId`).
  - Never a catalog username, never a generated name.
- **Words.** Fixed lines on a fair-styled card (B5), never chat.

### B7. Rigs, tiers and phone budgets

- **Templates** (`ReplicatedStorage.Assets.People`, built by the world-builder):
  - **Body:** R15 Blocky, matching the six (report 140 2A.1: 15 MeshParts + HumanoidRootPart + accessory handles; AnimationConstraint joints; about 224 instances each).
  - **Animation:** the Humanoid is replaced by an AnimationController and Animator (Roblox's guidance for NPCs that move by our own code; report 138 1.4). If the world-builder's play test shows the five tracks do not drive these AnimationConstraint rigs under an AnimationController, the fallback is the six's own setup: Humanoid with EvaluateStateMachine false, HealthDisplayType AlwaysOff, DisplayDistanceType None.
  - **Physics:** HumanoidRootPart Anchored; every other BasePart unanchored and Massless. Every BasePart has CanCollide, CanQuery and CanTouch false; that includes UpperTorso and LowerTorso (report 140 #1).
  - **No FairNpc tag**, on the template or on any clone. FairLife sets up every FairNpc-tagged model once at init, and `GetTagged` would find a tagged template even in ReplicatedStorage.
  - **Cleanliness:** no AnimSaves folder (templates replicate at join with streaming off); no clothing ids; at most 19 BaseParts each.
  - **Attribute `PivotAboveFeet`** (number): 3.03 for the adults (report 140 #8); the child's own value, measured by the world-builder.
- **Posing.** FairFolk poses every person, clones and adopted rigs alike, at mark.y + PivotAboveFeet (`Folk.PivotAboveFeetStuds` 3.03 when a rig has no attribute). Soles meet the floor (y 1.0 on walks, yards and the green; 0.02 on bare Terrain).
- **The adopted Hub rigs** are never re-parented, because they are Map parts. In the Far tier only their tracks stop.
- **Tiers** (memo 3.2), ranked once a second by camera distance:

| Tier | Distance | New rigs | Adopted rigs |
|---|---|---|---|
| Near | up to `Folk.NearStuds` (60), on screen | shown, all tracks; glance, wave, speak | as Near |
| Mid | 60 to `Folk.FarStuds` (150), or off screen | shown, moving; Idle and Walk only; no bubbles | Idle |
| Far | beyond 150 | parked (parent nil, faded over 0.3 s) | tracks stopped |

- **Caps.**
  - At most `Folk.MaxAnimatedOnScreen` (12) rigs animating on screen, the host and keeper included; the farthest drop to Mid first. The busiest scene, the gathering, is 9.
  - At most `Folk.MaxWalking` (6) walkers moved per frame. The routes peak at 6: four visitors, Fairgoer4 and the S1 grower.
- **Movement.**
  - Walkers move in one `workspace:BulkMoveTo` of their roots per frame. The scripter falls back to PivotTo if a jointed rig does not follow its root.
  - No PathfindingService and no Humanoid:MoveTo at run time. Every leg is an authored, proven mark-to-mark line (memo 1.4).
- **Client-local parts:** see Part Budget (line 205; measured worst expected about 146).
- **Per-frame movers:** B8's 23, plus at most 6 walkers and at most 3 turning, is 32. Drop 1's guessed line of 30 becomes 32, with this count.
- **Engine throttling.** `Workspace.ClientAnimatorThrottling` stays at its default. Whether it covers client-created models is unconfirmed (memo 1.4), so we cull ourselves.

## Service Architecture

53 scripts, up from 47: Script 1, LocalScript 2, ModuleScript 50. With every SHOULD cut it is still 53, because S1-S6 only add code to these modules.

```
ReplicatedFirst
  LoadingScreen (LocalScript)                       NEW (luau-scripter)
  LoadingBackdrop, LoadingGui (ScreenGui)           NEW (experience-designer)
ReplicatedStorage
  Shared: Config.Balance MODIFIED, Config.Content MODIFIED, Config.Portraits MODIFIED (Game Master);
          FairShowcase NEW (pure), FolkRules NEW (pure); SeasonCalendar, DayMath, PumpkinLook, RibbonLadder, ContestRound UNCHANGED
  Remotes: the 10 RemoteEvents, UNCHANGED
  Assets: People NEW (Rosie, Bert, FolkParent, FolkChild; no tag); Ui (+FolkBadge, FolkSay, GrowerSign; +TrolleyCard S1);
          LanternFaces NEW (S4: copies of ServerStorage.Templates.LanternFaces' six faces)
ServerScriptService: UNCHANGED (all 16 scripts byte-identical)
ServerStorage: UNCHANGED (Templates, SeasonParked)
StarterGui: UNCHANGED (+ActionGui.Bubble.Buttons.TalkButton, S2)
StarterPlayer.StarterPlayerScripts
  FairClient (LocalScript)                          MODIFIED
  Client: GrowerBeds, FairFolk, FolkTalk            NEW
          FairLife, PatchView, WeighIn              MODIFIED; ActionBubble MODIFIED (S2 only)
          everything else                           UNCHANGED
Workspace: Map (+FolkMark Attachments on existing floors; #64 rig properties), ClientFx (+People, +Growers; client-local)
```

**Require graph (no cycle):**
- FairShowcase requires Balance, Content, Portraits, SeasonCalendar and DayMath.
- FolkRules requires Balance, Content, SeasonCalendar and DayMath.
- LoadingScreen requires FairShowcase once Config arrives.
- GrowerBeds requires ClientState, FolkRules, SeasonCalendar, PumpkinLook, Fx and Sfx.
- FairFolk requires ClientState, FolkRules, FairLife, GrowerBeds, ContestRound and Fx.
- FolkTalk requires ClientState, FairFolk, FairLife, FolkRules, GrowerBeds, and ActionBubble for S2.
- FairLife requires none of them; it calls back through registered handlers.

### Scripts Detail

**LoadingScreen (LocalScript) — ReplicatedFirst.LoadingScreen**
- **Purpose:** A2-A4: the guis, the default screen's removal, the cap, Skip and input, config, the rows and pictures, the first-minute preload, the leave, the hooks.
- **Key functions:** `show()`, `leave(by)` (idempotent), `loadConfig()`, `renderProgramme(programme)`, `preloadRow(row)`, `firstMinute()`, `onInput(input)`.
- **Depends on:** ContentProvider, GuiService, UserInputService, LocalizationService; FairShowcase, Balance, Content and Portraits after they arrive.
- **Size:** about 380 lines.

**FairShowcase (ModuleScript, pure) — ReplicatedStorage.Shared.FairShowcase**
- `programmeAt(t)` returns `{ heading: string, rows: { { id, icon, picture, name, when, lead } } }`.
- The frozen `Rules` table holds A1's rule names, so Test 6 can check every row's rule exists.
- Local-time formatting with the player's locale, as ClientState.localTime does; a small `{key}` filler.
- Reads no clock, touches no Instance. About 260 lines.

**FolkRules (ModuleScript, pure) — ReplicatedStorage.Shared.FolkRules**
- `compileRoute(route, marks, roundSeconds)` returns a timeline, or nil and a problem. The marks are plain positions and yaws, never Instances.
- `poseAt(timeline, τ)` returns { position, yaw, moving, speed, stepIndex, kind, act }.
- `legSpeeds(timeline)` and `slack(timeline)` for Test 6.
- `growerLbs(row, season, t)` returns { lbs, tendDays, lastTendAt, nextTendAt, planted }.
- `rotaFor(roundIndex)`; `lineAllowed(key, context)`; `nextLine(pool, used, context)`.
- About 300 lines.

**GrowerBeds (ModuleScript) — StarterPlayer.StarterPlayerScripts.Client.GrowerBeds**
- **Purpose:** B3.
- `init(folder)`: the beds by tag PrizeBed (Soil, TendAnchor, BedSign); the templates PumpkinPreview, GrowerSign and (S4) LanternFaces; the FairFolk rows with beds.
- `onSecond()`: owners, weights, faces, signs and the tend burst. `onRender(dt)`: the rare pop and shrink.
- Also `holds(id)`, `bedOf(id)` and `onTend(handler)`.
- About 330 lines.

**FairFolk (ModuleScript) — StarterPlayer.StarterPlayerScripts.Client.FairFolk**
- **Purpose:** B1, B2, B4 (motion) and B7.
- **`init(folder)`:**
  - adopts the four Fairgoer rigs (`FairLife.release("Fairgoer")`);
  - clones the four templates, parked, and asserts none carries a tag;
  - reads the FolkMarks and compiles every route; a bad route is warned once and its person left at the anchor;
  - fits badges;
  - registers `FairLife.onWatch` and `onCheer`.
- **`onRender(dt)`:** poses, yields, turns and fades, in one BulkMoveTo.
- **`onSecond()`:** tiers and caps, the round's route, the gathering state, the hooks.
- **Also:** `people()`, `person(id)`, `turnToward(person, point, seconds)`, `play(person, emote)`.
- **Hooks** on `Workspace.ClientFx.People`: Shown, Animated, Walking, Gathered, LastNotice, LastCheer. On each person: FolkId, FolkState ("Walk", "Pause", "Linger", "Tend", "Gather", "Home", "Parked") and FolkTier.
- About 650 lines.

**FolkTalk (ModuleScript) — StarterPlayer.StarterPlayerScripts.Client.FolkTalk**
- **Purpose:** B4's lines and B5: the pooled FolkSay card, the budget, the pools and FolkLineWhen.
- The bestLine and beatenLine reactions; it reads `ClientState.contest()` at the ceremony.
- S2's tap-to-chat provider.
- Hook: LastLine on the People folder. About 420 lines.

## Data Flow

No remote is added, changed or fired by anything in this patch.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| none new | — | — | — | — | — |
| Garden_Plant, Garden_Water, Garden_Harvest, Garden_Boost, Shop_BuySeed, Shop_BuySlot, Gift_Claim, Season_Tend, Season_Face, Ui_Notify | RemoteEvent | as Drop 4 | unchanged | unchanged: Drop 4's handlers, byte-identical at 913f539 (RateLimiter, types, range, PatchIndex, canWrite, state, reach, one update) | unchanged |

- **Server-owned attributes the new client code reads, read-only:**
  - ReplicatedStorage: ContestStartsAt, ContestEndsAt, the Podium places, SeasonState, SeasonOpenAt, SeasonFinaleAt, FairEvent, FairEventNext, Dressing, and SeasonClockOffset (Studio);
  - each PrizeBed's OwnerUserId;
  - the player's TutorialStep, PrizeTendsToday and Heaviest.
- **It writes** only client-local instances and attributes: B7's hooks, LoadingScreen's hooks and LoadingGui.Phase.
- **Server → client pushes:** unchanged.

## Config (Balance and Content: new rows only)

**Balance.Loading**

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| PreloadSeconds | number | 4 | LoadingScreen | the first-minute preload never holds the screen longer (memo) |
| ClientWaitSeconds | number | 3 | LoadingScreen | after Loaded, wait at most this for FairClient's ModulesStarted, so the HUD exists |
| MaxRows | number | 5 | FairShowcase, LoadingScreen | rows on the page; 4 if 667x375 cannot fit 5 at 44 px |
| LeadCycleSeconds | number | 3 | LoadingScreen | slower than one read |
| FadeSeconds | number | 0.35 | LoadingScreen | the leave; 0 with reduced motion |
| MomentCapSeconds | number | 20 | FairClient | backstop: the Loading moment always ends |
| FirstMinuteSounds | {string} | {"UiTap","Plant","Water","Coins","GrowStep","Harvest"} | LoadingScreen | the arrival's sounds |
| FirstMinuteGuis | {string} | {"HudGui","ActionGui","MomentGui"} | LoadingScreen | the arrival's images |
| FirstMinuteMap | {string} | {"Hub","Patches","FairPaths"} | LoadingScreen | the arrival area, never the whole Workspace |

The script's two boot literals sit outside Balance: HARD_CAP_SECONDS 15 and SKIP_AFTER_SECONDS 1 (A2).

**Balance.Folk**

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| NearStuds / FarStuds | number | 60 / 150 | FairFolk | the tiers (memo 3.2) |
| MaxAnimatedOnScreen / MaxWalking | number | 12 / 6 | FairFolk | the phone rig budget |
| StrollStudsPerSecond / MinStrollStudsPerSecond / MaxStrollStudsPerSecond | number | 5 / 3.5 / 7 | FolkRules | a stroll, not the 16 of a player; the leg-speed check |
| PivotAboveFeetStuds | number | 3.03 | FairFolk | soles on the floor (report 140 #8); a template's PivotAboveFeet attribute wins |
| WalkAnimationId | number | 507777826 | FairFolk, LoadingScreen | Roblox's default R15 walk, checked against a fresh character's Animate at build |
| WalkAnimStudsPerSecond | number | 16 (measured at build) | FairFolk | AdjustSpeed(speed / this): no foot slide |
| TurnReachStuds | number | 1.5 | FolkRules | corners turn smoothly |
| GroupGapStuds | number | 2.5 | FolkRules | the child trails on the proven line |
| CorridorPauseSeconds | number | 8 | FolkRules | the longest stand on a Trail corridor (zone 3 restated) |
| GatherLeadSeconds / GatherHoldSeconds | number | 80 / 14 | FolkRules | at the stage 20 s before the bell; away after the re-hop |
| GlanceStuds / GlanceConeDegrees / GlanceSeconds / GlanceRepeatSeconds | number | 15 / 75 / 1.8 / 20 | FairFolk | a glance of 2 s or less, no staring |
| TendNoticeStuds | number | 30 | FairFolk | tenders look up when you reach the field (Bed 1's anchor is 26.9 from Rosie's spot) |
| WaveRepeatSeconds / WaveGapSeconds | number | 180 / 6 | FairFolk | waves stay special |
| YieldStuds / YieldSideStuds | number | 3 / 2 | FairFolk | walkers step aside |
| CheerStaggerSeconds | number | 0.4 | FairFolk | cheers never in unison |
| ReactStuds / BestCheerers / TendCheerStuds | number | 45 / 3 / 30 | FairFolk | ReactStuds = Npc.WatchRadiusStuds; a few claps for a PB; one cheer for a tend |
| TendPointEverySeconds / ChatGestureEverySeconds | {number} | {8, 14} / {6, 9} | FairFolk | varied idles (memo 1.1) |
| TendFxStuds | number | 80 | GrowerBeds | a grower's tend splash only near the camera |
| GrowerRota | {string} | {"mabel","theo","fern"} | FolkRules | S1: one grower walks each round |
| SitAnimationId | number | 2506281703 | FairFolk | S6 only |

**Balance.FolkTalk**

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| LineGapSeconds / SpeakerGapSeconds / HostQuietSeconds | number | 25 / 90 / 6 | FolkTalk | the memo's budget; never over the host |
| LineMinSeconds / LineMaxSeconds / LineSecondsPerChar / LineMaxChars | number | 4 / 6 / 0.05 / 50 | FolkTalk | 4-6 s on screen; checkConfig asserts the length |
| QuietAfterJoinSeconds / MinTutorialStep | number | 60 / 3 | FolkTalk | the first minute and the first weigh-in stay Drop 3's |
| LongStaySeconds / LongStayStuds / LongStayGapScale | number | 600 / 60 / 2 | FolkTalk | halve the chatter for a player who stays put |
| ReactRepeatSeconds / BeatenDelaySeconds | number | 300 / 7 | FolkTalk | a grower's reaction stays rare; after the podium clears |
| SayStuds | number | 40 | FolkTalk | the card's MaxDistance (bubble chat's MinimizeDistance) |
| TapCooldownSeconds | number | 5 | FolkTalk | S2 |

**Content: rows, not systems** (append only)
- **`LoadingCards`** (13 rows, A1). Fields: id, rule, priority, prioritySoon?, icon, picture, name, when, lead, nameSoon?, whenSoon?, window?, leadSeconds?, from?, to?.
- **`FairFolk`** (9 rows, B1 and B3). Fields:
  - id; name? (nil for an unnamed visitor; a Hub grower's comes from FairGrowers); role (a Copy key);
  - the rig, at most one of:
    - growerIndex: 1-3 adopts the Hub rig with that GrowerIndex, 0 = none;
    - hubHome?: "Board" adopts Fairgoer4 by its Home attribute, which no script read until now;
    - template?: an Assets.People model;
    - none of the three means a giant only (Pip);
  - route ("" = stays home), away?, rota (S1), bed, plantDelaySeconds, tendHours, restWeekdays (0 = Sunday), face?;
  - shirtHex? (read by Drop 5's racers), lines, bestLine?, beatenLine?.
  - Rows: pip (giant only, bed 1, tendHours {6}), fern, theo, mabel, board, rosie, bert, parent, child.
- **`FolkRoutes`** (9 rows, B2). Fields: id, anchorArrive, anchorLeave, and steps of { mark, kind, seconds?, share?, act?, pairMark? }.
- **`FolkLineWhen`:** the line-key-to-context map (B5).
- **`Lines`:** the 46 keys in B5.
- **`Copy`:**
  - the 13 rows' names, whens and leads, with their Soon and One variants (A1);
  - LoadHeading "Today at the fair · {date}", LoadStatusLoading "Loading the fair", LoadStatusAlmost "Almost there", LoadStatusReady "Ready", LoadSkip "Skip", LoadPlain "Almost there…";
  - RoleHost "Fair host" and RoleKeeper "Seed stall" (growers reuse PlateGrowerMark "Fair grower");
  - TrolleyAway "Back for the bell" (S1) and ButtonTalk "Say hello" (S2).
  - The splash's own words ("Giant Pumpkin Weigh-Off", "Loading the fair") are authored in the gui, because they show before Content arrives.
- **`Attributes`:**
  - new: LoadingPhase, ClosedBy, ShownSeconds, Rows, FirstRow, PreloadDone, PreloadTotal, ModulesStarted (FairClient's hook name, now shared), FolkId, FolkState, FolkTier, Shown, Animated, Walking, Gathered, LastNotice, LastCheer, LastLine, Giants, TendDays, DevRoundOffset, PivotAboveFeet, and the FolkMark attributes MarkId and Kind;
  - reused: Phase, Lbs, Medal, Face, BedIndex, Home, GrowerIndex;
  - no new name may collide with an existing value.
- **`Tags`:** + FolkMark.
- **`Portraits.Loading`** (Game Master): Opening, Field, Week, Evening, Lantern, Finale, Weighoff, Grow.
  - Real Studio frames at 16:9 (960 x 540), with no UI and no text.
  - Each must preload with Success as an ImageLabel in Play and be listed verified in `content/assets.json`.
  - Five are cut from report 140's captures (2556 x 1153, cropped to 16:9): Opening from 01a (the field from its entrance), Field from 01b (the BedWalk with six giants), Weighoff from 02a (the stage at a weigh-in), Week from 03 (the green and the stall), Lantern from 05b ("the best card frame").
  - Three are new: Evening (a Golden Hour sky over the stage), Grow (a patch with a ripe giant), Finale (the field at dev clock Sat 21 Nov, with GrowerBeds' real giants).
  - 04 (the windmill hill) is kept for Drop 5's Kite Hill row.

## Player Data

None. The schema stays v3 (hash 63511b45536c0867). Nothing new reads or writes a saved field, and schema-guard S2/S3 see no change. Unsure: no.

## Monetization (design only)

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| none new | — | ProcessReceipt, the ledger and the 7 ids unchanged | unchanged | none |

There is no pricing gate. The programme shows no price, and no person mentions Robux, passes or offers.

## World Layout

- **Ground, lighting, streaming:** unchanged (ClockTime 16.5, Brightness 2.2, 18 PointLights). StreamingEnabled stays off: Map 827 plus client-local 205 is 1,032, under B8's 1,200 even counted together.
- **The weigh-in rule for people (report 140 #2): "never overlap the subject".**
  - In the real weigh-in shot, no person may cover the pumpkin, the ScaleDisplay or the ScalePlatform. The shot is the eye at mark − LookVector × 0.5 × D, FieldOfView 70, aimed at the midpoint of the landing and the display. It is checked for D 4, 8, 14 and 20 at 16:9 and 844x390.
  - Being in frame is allowed: an audience is wanted.
  - B5 zone 1's 8-stud cone rule stays as written for static pieces. People, at 4.6 studs, are under it.
  - Report 140 measured C2, C5, C6, C9 and C10 (and C7, C8): none overlaps in any of eight shots.
- **B5 zone 3, restated (report 140 #3).** It applies to people standing still longer than `Folk.CorridorPauseSeconds` (8 s): lingers, tends, gathers and homes stand 4 or more studs from every required Trail route. Walkers and pauses are exempt, because people never collide. The C and T spots are its examples.
- **The cone crossing (report 140 #4).** Walkers may cross the cone at the North Walk's east end (x 74-96) and the FestivalPath mouth, the field's only way in. They never stop there.
- **The 4.1 install.** `world/d41-90-install.luau` has status, apply, undo and a round trip against `world/d4-1-baseline.json` (report 140's finalized Drop 4, 4,190 entries).
  - It covers the FolkMarks, the Assets.People templates, the Ui templates if staged there, and #64's property rows (old values recorded).
  - Every write chunk asserts `game.GameId == 10770294697 and game.PlaceId == 94361761899405`.
  - d4-90's undo and apply are retired and never run (report 140 #6).

**FolkMarks.** Each is an Attachment tagged FolkMark, named `Folk_<MarkId>`, on the floor part under it (or on Workspace.Terrain on the field's lawn). Attributes are MarkId and Kind. Its WorldPosition is at the feet, and its orientation is report 140's yaw (yaw 0 faces −Z, 90 faces −X). They cost 0 parts.

| MarkIds | Positions (x, z), feet y | Source | Use |
|---|---|---|---|
| C2, C5..C10 | C2 (26, −9) yaw −114; C5 (46.5, 22) yaw 1; C6 (50, 25.5) yaw 9; C7 (54, 29) yaw 15; C8 (58, 32.5) yaw 20; C9 (46, −29.5) yaw 180; C10 (50, −30) yaw 172; y 1.0, each facing the platform (46, 0) | report 140 2D: 4.5+ from every required route, 2+ outside the cone, 3.4+ from loops, 4+ apart, off the podium's viewing floor, no overlap in the real shot | gathers C2 (board), C5/C6 (family), C9 (Rosie), C10 (Bert); lingers C7/C8 (family), C9/C10 (away and Bert). C1, C3 and C4 are not used (B2) |
| N1..N9 (L1) | (−30, −41.5), (−22, −41.5) [Records front, yaw 0], (3, −41.5), (28, −41.5), (43, −41.5) [Patch 3 front], (43, −31), (18, −31), (−7, −31), (−30, −31) | 2C, 9 legs proved in all three dressings | the family, Rosie, Bert, the board |
| P1..P5 (L2) | (−28, −12), (−28, −3.5) [stall front, yaw 90], (−28, 8), (−10, 8), (−10, −12) | 2C | the family |
| S1..S8 (L3) | (−30, 41.5), (−6, 41.5) [Patch 5 front, yaw 180], (18, 41.5), (43, 41.5) [Patch 6 front, yaw 180], (43, 31), (18, 31), (−7, 31), (−30, 31) | 2C | the family |
| F1..F6 (L4) | (34, 20), (44, 27) [by the growers' row], (54, 34), (47, 39), (40, 33), (34, 27) | 2C | the family |
| R1..R8 (L5, open dressing only) | (89, −62) [the arch], (89, −92), (89, −122), (89, −140), (91.5, −140), (91.5, −122), (91.5, −92), (91.5, −62) | 2C | Rosie, Bert, S1 |
| T4W, T5W (S1: T2R, T3R, T6R) | T4W (102, −165) yaw −90; T5W (132, −165) yaw −90; T2R (146, −115) yaw 0; T3R (176, −115) yaw 0; T6R (176, −179) yaw 180; feet on Terrain y 0.02, facing the bed's centre | 2B's clear table: 4+ from the 78 bed routes, a 3-wide body free, 4 studs from a 20-stud giant's skin. Never Bed1 east or Bed2 west (the Trail threads that gap, #5) | tend spots. Each bed's other clear 2B spots are the fallback if a leg will not prove |
| H_BOARD, H_FERN, H_THEO, H_MABEL | (−12.5, −45.5) yaw 69.4; (58, 14), (58, 20), (58, 26) yaw 90; y 1.0 | 2A.1 (the rigs' homes) | adopted rigs' homes |
| X_N1W, X_S1W | (−44, −41.5) yaw 0; (−44, 41.5) yaw 180 [the Patch 1 and Patch 4 fronts] | prove at build. The loops stop at x −30, the LanternPosts at (−35, ±35) block connectors west of x −34, and the lanes z ±41.5 are free from x −98 to 93 (2C) | the family's there-and-back pauses at the solo player's most likely patch |
| X_E1..X_E3, X_G1 | (60, −41.5), (77, −41.5), (90, −45), (90, −56) | prove at build (open dressing), walkers only (the cone crossing) | the walk to the field |
| X_B1, X_B2, X_V4, X_Y1, X_Y2, X_V2, X_V3, X_V6 and the loop connectors (X_F4S4, X_S8P3, X_P1N9, X_N6C7, X_C2N3) | the intended points in B2 | prove at build | connectors |

- **The proof for every leg a route uses** (report 140's method, NPC rigs excluded):
  - the planner (AgentRadius 2, AgentHeight 5, AgentCanJump false) plans Success at no more than 1.03 times the straight leg;
  - legs of 30 studs or less;
  - 0 centre-line crossings (rays at 1.5, 3 and 4.5 studs, chord under 0.5);
  - the 2 x 5 x 2 body sweeps clear;
  - no non-colliding decor taller than 1 stud within 1.5 studs.
- **Where a person may stand still.** Linger, tend and gather marks meet zone 3. None stands on the lawn (x −22..22, z −22..22), inside the cone, within 4 studs of a gate opening, or on a flower border.
- **Not a Trail target.** No mark is ever a Trail goal: 4.1 adds no Trail route, and the 126 required routes are re-run with people and 20-stud giants present.

**Templates** (`ReplicatedStorage.Assets.People`, not counted in the Map; no tag):

| Template | Look (body colours; voxel accessories from shared-assets) | Scale | PivotAboveFeet |
|---|---|---|---|
| Rosie | shirt #e3699b (Drop 5's rosie); a voxel hat distinct from the six's, recoloured | 1.0 | 3.03 |
| Bert | shirt #c9a46a (Drop 5's bert); a flat cap in a new colour | 1.0 | 3.03 |
| FolkParent | an autumn palette (the designer's); a scarf or beret | 1.0 | 3.03 |
| FolkChild | a bright palette; a knit hat | 0.8 (BodyHeightScale and BodyWidthScale) | measured |

- **Each template** has a FolkTemplate attribute, PrimaryPart HumanoidRootPart and at most 19 BaseParts, and passes B7.
- **The growers' colours.** The world-builder reports Fern's, Theo's and Mabel's actual torso colours, and these go into their FairFolk rows' shirtHex for Drop 5's boats.

**Buglist #64, folded in now.** Host, Keeper and Fairgoer1-3 get UpperTorso and LowerTorso CanCollide false (report 140 2A.1: true on those five), as recorded rows with an undo.
- FairFolk turns and walks these rigs, and a colliding torso turning into a player's character would shove it.
- It also ends #66's camera pull-in for all six.
- Drop 5's W4 drops its #64 clause.

**Reserved names.** No new instance is named ScalePlatform, ScaleDisplay, BoardFace, SeedStall, CustomerMark, ViewMark, PodiumMark, WeighCameraMark, CartRoute or CartStop. No new decor: the giants are client-local and collide as players' Prizes do.

### SpawnLocation

`Workspace.Map.Hub.SpawnLocation` at Vector3(0, 1.5, 0), unchanged (LookVector +X, the stage). Players still arrive at their patch's ArrivalPoint, now after the programme leaves.

### Tags

| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| FolkMark | Attachment | Hub (C, F, H marks on GreenFloor and StageYard), FairPaths (N, S, X_E on NorthWalk and SouthWalk; X_G1 on FestivalPath), FestivalField (R on FieldPath, X_B on BedWalk), Terrain (T and X_V marks on the field's lawn) | as built, about 75; the builder reports each MarkId once | MarkId: string = unique; Kind: string = "Walk", "Stop", "Gather", "Tend" or "Home" | FairFolk's routes; never a Trail goal | world-builder |
| FairNpc | Model | Hub (Hub.People) | 6, unchanged | as Drop 4 | FairLife's set-up at init; **never on Assets.People or ClientFx.People** | unchanged |
| PrizeBed, GrowerPumpkin and the rest | as Drop 4 | unchanged | unchanged | unchanged | read by GrowerBeds and FairFolk | unchanged |

No tag goes under ServerStorage, and no tag goes on a ShowWhen piece.

## UI Brief

- **Global rules:** Scale sizing; 44 px targets; 14 px text at 844x390 and 667x375; no TextBox; nothing under the top bar except LoadingBackdrop's art; colours at 4.5:1 or better.
- **Ownership:** the experience-designer builds (build mode, no scripts) and writes the handoff; the scripter wires the Names; the ui-designer polishes after review.

| Job | Stable Names | Notes |
|---|---|---|
| Backdrop | `ReplicatedFirst.LoadingBackdrop.Fill.{Gradient}`, `.Bunting` | ScreenInsets None, IgnoreGuiInset true, DisplayOrder 100; frames only, no image |
| Splash (the first frame) | `LoadingGui.Splash.{Title, Status}` | text and colour only; authored words; visible at start |
| Programme | `LoadingGui.Programme.Lead.{Picture, Scrim, Chip, Headline, Line, Dots.Dot1..Dot5}`; `.List.{Heading, Row1..Row5.{Icon, Name, When, Highlight}}`; `.Footer.{Progress.{Track, Fill, Shimmer}, Status}`; `LoadingGui.Preload` (hidden ImageLabels the script fills) | A5's sizes; rows 44 px or more, AutomaticSize, wrapped; Visible false until config |
| Skip | `LoadingGui.SkipButton.{Label}` | at least 96 x 44, bottom right of the safe area; Visible false until 1 s |
| Plain | `LoadingGui.Plain.{Label}` | "Almost there…" after an early Skip |
| Role badge | `Assets.Ui.FolkBadge` (BillboardGui) `.Plate.{Name, Role, SunHat}` | wooden tag; 16/14 px; MaxDistance 50; AlwaysOnTop false |
| Speech card | `Assets.Ui.FolkSay` (BillboardGui) `.Card.{Label}`, `.Tail` | cream card, brown 16 px, at most 2 lines, MaxDistance 40, AlwaysOnTop false |
| Grower sign | `Assets.Ui.GrowerSign` (SurfaceGui) `.Panel.{OwnerLabel, GrowerMark, SunHat, DaysLabel}` | SignGui's canvas and sizes; opaque Panel; ZOffset above SignGui |
| Trolley card (S1) | `Assets.Ui.TrolleyCard` (SurfaceGui) `.Card.{Label}` | the world-builder names the trolley part and face |
| Talk (S2) | `ActionGui.Bubble.Buttons.TalkButton.{Icon, Label, KeyHint}` | 44 px or more; 👋 (Emoji 1.0) as the icon |

## Signature Moments

1. **The programme at the join.**
   - Trigger: the join.
   - What happens: the season's events on one page, in your time zone. The lead picture cross-fades through them, and Skip comes up at 1 s.
   - It lasts the load (at most 15 s); then the host waves at your gate.
   - Builders: experience-designer (guis), luau-scripter (LoadingScreen, FairShowcase, the handshake), Game Master (the eight pictures).
2. **The bell gathers the fair.**
   - Trigger: 9:00 of every round.
   - What happens: five people stand around the stage. At the winner's hop they cheer, staggered, over the claps, and a beaten grower takes it well. At 10:14 they drift off.
   - Builders: world-builder (the C spots and legs), experience-designer (motion handoff), luau-scripter (FairFolk, FolkTalk).
3. **The field is never empty.**
   - Trigger: any visit after the opening.
   - What happens: five growers' giants with their names and medals. Rosie or Bert is tending, looks up and offers a tip. At a grower's tend hour, its giant splashes and grows. In Halloween week the row of giants glows with lantern faces: the ad's frame.
   - Builders: luau-scripter (GrowerBeds), experience-designer (GrowerSign), world-builder (T marks), Game Master (the Field and Lantern pictures).

## Script Modifications

**FairClient (LocalScript)**
- **CURRENTLY:** 273 lines, 24 modules. The ModulesStarted hook is a local constant.
- **CHANGE:**
  - SHARED_NAMES + "FolkRules"; CLIENT_FX_FOLDERS + "People", "Growers".
  - Require and init GrowerBeds, FairFolk and FolkTalk after CountrysideLife; ButtonFeel and then Notify stay last.
  - Render steps + GrowerBeds, FairFolk. Second steps + GrowerBeds, FairFolk, FolkTalk.
  - A4's Loading moment: connect, then check; three ways to end.
  - STARTED_HOOK = `Content.Attributes.ModulesStarted`.
- **READS:** PlayerGui.LoadingGui, Balance.Loading.
- **EDGE CASES:** no LoadingGui (Studio DevSkipLoading, or the cap already passed) means no moment. A module whose init fails is left out, as today.
- **INTERACTION:** every `busy()` reader (A4).

**FairLife**
- **CURRENTLY:** 840 lines; owns all six rigs.
- **CHANGE:**
  - `release("Fairgoer")` returns its own Npc records and drops them from `_npcs`. Its DescendantAdded and DescendantRemoving handlers keep those records' visuals current, so a costume hat swapped in at Halloween still fades with its wearer (Drop 4 decision 20 #1).
  - `onCheer(handler)` and `onWatch(handler)`. `cheer(kind: string?)` passes "Best", "Record", or "Podium" when nil. `watch(position)` calls the handlers.
  - `headClearAt(position)` and `lastLineAt()` for FolkTalk.
  - FolkBadges for the host and the keeper: DisplayDistanceType None, and the badge follows setVisible's fades.
  - S3: `TextChatService.OnBubbleAdded` styles bubbles that have no TextSource (the host's and keeper's DisplayBubble lines).
- **READS:** Assets.Ui.FolkBadge; Copy RoleHost, RoleKeeper.
- **EDGE CASES:** if FairFolk fails to start, `release` is never called and the four fairgoers behave exactly as today. The keeper's tap and the host's beats are unchanged.
- **INTERACTION:** FairFolk, FolkTalk, WeighIn, Podium; Season, Notify, PatchView and GoalPicker through the unchanged greet API.

**WeighIn**
- **CURRENTLY:** line 515 calls `FairLife.cheer()` on a personal best or record.
- **CHANGE:** `FairLife.cheer(if weigh.record then "Record" else "Best")`, one line. Nothing else.

**PatchView**
- **CURRENTLY:** onSecond clears `_greetPending` before testing `busy()`, so a greet due under a moment is dropped.
- **CHANGE:** `if _greetPending and ClientState.canAct() and not ClientState.busy() then`, so the HostWelcome waits for the screen.
- **EDGE CASES:** the player stays "fresh" under the screen (no input reaches the patch while busy).

**ActionBubble (S2 only)**
- **CHANGE:**
  - `addProvider(provider)` offering { distance, point, mode, view, prompt }, ranked after the stall at equal distance: exactly Drop 5's specification.
  - Mode "Talk" with TalkButton, and a client-created Style Custom prompt under the person's root.
  - The person's rig joins onTap's ray include list, as the Keeper's does.
  - Folds buglist #63: the Prize bubble hides while a panel is open.
- **EDGE CASES:** a provider that errors is dropped for the session. Slots, the Prize bed and the stall keep their ranks.

**Config.Balance and Config.Content:** the rows in Config; Content's header names the 4.1 rows.
**Config.Portraits (Game Master):** the Loading table.

**Unchanged:** every server script; PlayerSchema (v3); ClientState, GoalPicker, Hud, Season, FairEvents, SeasonPage, Notify, Satchel, Stall, Podium, ContestCard, CountrysideLife, Trail, Sfx, Fx and the rest.

## Existing System Interactions

| System | How 4.1 touches it | Edge cases |
|---|---|---|
| The moment lock (ClientState) | "Loading" is a moment while the screen is up | ends by Phase, Destroying or the 20 s backstop; a quick Skip releases the beats at once |
| PatchView, Notify, Satchel, Season, GoalPicker, ActionBubble, ContestCard | their beats wait for the screen (A4) | the welcome-back buffer (30 s) outlasts the cap (15 s) |
| FairLife (host, keeper) | beats unchanged; badges and hooks added | the fairgoers are released only if FairFolk starts; templates carry no FairNpc tag, so FairLife never sets one up |
| WeighIn | `watch` (unchanged) and `cheer(kind)` | a first weigh-in that is a best cheers as before |
| Podium | its `FairLife.cheer()` at 1st's hop also cheers the crowd; ContestCard untouched | FolkTalk reads the frozen podium at the ceremony only |
| SeasonService (server, read-only) | bed OwnerUserId and the server's signs drive GrowerBeds | an overlay never writes the server's SignGui |
| SeasonService's Halloween costume swaps | adopted rigs' hats are re-parented by the server, as today | FairLife's visuals bookkeeping keeps them fading with their wearer |
| SeasonCalendar | dates, evenings, dressing, diameter, medal, dayGain | the Studio offset moves programme, giants and lines together |
| ContestService (server, read-only) | ContestStartsAt and ContestEndsAt anchor the routines | 0 at boot falls back to ContestRound.bounds; dev rounds hold people at their anchors |
| StandingsService, StageService | never see a person or a giant | the boards stay players only |
| The Trail (PathfindingService) | people never collide; giants stand inside fenced beds; tend spots avoid the Bed1/Bed2 gap and the strip west of Bed1 | Test 4 re-runs the 126 routes with both present |
| CountrysideLife | unchanged; shares the per-frame budget (B7) | — |
| TextChatService | FolkSay is a billboard; host and keeper keep DisplayBubble (S3 styles them) | BubbleDuration is not changed, so player chat is untouched |
| The weigh-in camera | people never overlap its subject (the rule above, measured in 2D) | C3 and C4 are not used; walkers cross the cone only at the field's way in |

## Scope cut

**MUST** (4.1 does not ship without these):
- **M1, the programme.** LoadingScreen, LoadingBackdrop, LoadingGui and FairShowcase; the 13 LoadingCards rows and the eight pictures; A4's handshake (FairClient, PatchView); the Studio dev hooks.
- **M2, the growers' giants.** Six FairFolk rows with beds, FolkRules.growerLbs, GrowerBeds and GrowerSign; the Jack face in Halloween week; vacate and return; the tend splash.
- **M3, the people.** FairFolk with the adopted four; the four templates; the routes family, rosie, rosie_away, bert, bert_away and board; the tiers and caps; the yield; the badges; #64.
- **M4, the gathering.** The C spots, the cheer hook, dispersal.
- **M5, noticing and reactions.** FolkTalk; the FolkSay card; the budget; the 46 lines; the Best, Record, Podium, Beaten and Tend reactions; the WeighIn line.

**SHOULD** (cut the last listed first; each falls back cleanly):

| # | Item | Fallback if cut |
|---|---|---|
| S1 | The growers' rota (the trip routes, TrolleyCard) | the Hub growers stay on their row |
| S2 | Tap to chat (the ActionBubble provider, TalkButton, #63) | no Talk mode; providers come with Drop 5 as planned |
| S3 | Fair-styled bubbles for the host and the keeper | default bubbles |
| S4 | Halloween for the client folk: the growers' own lantern faces (Assets.LanternFaces) and costume hats on the four templates | the plain Jack face, everyday hats |
| S5 | Walkers' head glances through the neck's Transform, skipped on EvaluationThrottled frames | a wave only |
| S6 | Sitting acts at hay stacks and benches (needs proven poses) | "Look" |

**The cut decision:** Mon 19 Oct 12:00 UTC, by the Game Master. Any S not code-complete is cut by not building it; nothing is left half-wired.

## Timeline and Build Order

Every Studio write chunk asserts the GameId and PlaceId. The live session is 754e0097-1180-41ce-9fb8-d2eb8a5377c0; builders confirm it with `list_roblox_studios`. Never publish work in progress: Alt+P is Aiden's.

0. **Fri 16 Oct (now), Game Master:** accept this blueprint; send the world-builder the X legs to prove; open the experience-designer's build run.
1. **Sat 17 Oct, in parallel:**
   - **world-builder:**
     - the four templates (B7), with a play test that the five tracks and the walk drive them;
     - every FolkMark and every leg proved (World Layout);
     - #64 with undo;
     - S4's LanternFaces copies, if S4 is in;
     - the refusal in d4-90's undo and apply when no Drop4Stage and no D4 attribute exists (report 140 #6);
     - `world/d41-90-install.luau`, with status, apply, undo and a round trip that comes out EQUAL against `world/d4-1-baseline.json`;
     - captures of the gather spots in the weigh-in shot.
     - Report: the new MarkIds with their leg proofs, the rigs' torso colours, the child's PivotAboveFeet, and Map 827.
   - **experience-designer (build mode):**
     - LoadingBackdrop and LoadingGui at 844x390, 667x375 and 1920x1080, with sample text;
     - FolkBadge, FolkSay and GrowerSign (plus TrolleyCard and TalkButton if S1 and S2 are in);
     - the handoff: the Names; motion tokens; each person's acts, emotes and timings; the final 46 lines and every Copy row within their lengths; the FolkRoutes step lists and shares against the proved marks.
   - **luau-scripter, step 1** (Edit, then play): FolkRules and FairShowcase, with unit cases (B3's weight table at three clocks, A1's season table); the Balance and Content rows; LoadingScreen; FairClient's handshake; PatchView. Then mirror-gate.
   - **Game Master:** cut and upload the five card pictures from 140-world-captures (A1's mapping); capture Evening and Grow; set Portraits.Loading; confirm preload Success in Play; update `content/assets.json`.
2. **Sun 18 Oct, luau-scripter step 2:** GrowerBeds, FairFolk and FolkTalk; the FairLife and WeighIn changes. Play proofs: the walkthrough's steps 3-8, and Test 7's scene counts.
3. **Mon 19 Oct:** the SHOULDs in cut order; the cut decision at 12:00 UTC; the Game Master's Finale picture (dev clock Sat 21 Nov, with real growers' giants); mirror and mirror-gate.
4. **Tue 20 Oct:**
   - **luau-reviewer, client lens:**
     - the screen can never trap; the handshake;
     - the speech budget, plus a kid-safety read of every line and Copy row;
     - the FairLife release and handlers;
     - no server change; the two literals; no FairNpc tag on templates;
     - S2's ActionBubble change, if it is in.
     - Then the fix round and a focused re-review.
   - **ui-designer finisher:** LoadingGui and the world GUIs at four sizes.
   - **roblox-playtester:** 8/8.
5. **Wed 21 Oct:**
   - **computer-player:**
     - Drop 4's walkthrough re-run, now behind the programme: PrizeTendDays 2, PrizeLbs 470;
     - 4.1's walkthrough;
     - a short blind play.
   - Fresh-eyes frames and the judge; the board.
   - **The clean-up and the preflight:**
     - helpers removed;
     - no Dev* attribute on ServerStorage or ReplicatedFirst; no SeasonClockOffset;
     - d41-90's state recorded;
     - the guis in ReplicatedFirst and not in StarterGui;
     - no tag under Assets.People.
   - Only after the preflight does the Game Master say "gates passed", because Aiden publishes on those words.
6. **Thu 22 Oct:** Aiden's Alt+P; restart servers. Read-only live checks: the published version's Source chunks equal the mirror, and a live join shows "Opens Fri 23 Oct".
7. **Fri 23 Oct 16:00 UTC:** the season opens by itself. The programme, the giants and Rosie's route follow by config.

## Part Budget

| Folder or line | Before (report 140) | 4.1 | Line | Notes |
|---|---|---|---|---|
| Map | 827 (838 Halloween) | 827 (838) | 880 | FolkMarks are Attachments; #64 is properties |
| Hub / FairPaths / FestivalField | 199 / 34 / 55 (66) | unchanged | 200 / 35 / 75 | no rig can join Hub.People (1 spare, report 140 #1) |
| Runtime, server | ≤ 222 | ≤ 222 | — | unchanged |
| Client-local | 33 measured worst (44 with a full Trail), line 100 | expected worst about 146 | **205** | see below |
| Animated rigs on screen / walking | 6 / 0 | ≤ 12 / ≤ 6 | 12 / 6 | the gathering scene is 9 |
| Per-frame movers | 23 | ≤ 32 | 32 | + 6 walkers, + 3 turners |
| ReplicatedStorage.Assets | — | + 4 templates (≤ 76 parts, about 900 instances), 3-5 GUI templates | not counted | replicated at join (streaming off): no AnimSaves, no tag |
| ReplicatedFirst | 0 | 1 LocalScript + 2 ScreenGuis (about 60 GuiObjects) | not counted | small, so it reaches the client first |

- **Why 205:**
  - Drop 4's line of 100 is its own pools at their caps: proxies 30, Trail 16, podium 19, birds 7, weigh copy 6, props 4, rings 10, spare.
  - 4.1 adds its pools at their caps: 4 rigs × 19 = 76; at most 5 giants × 5 = 25 (six beds, less the player's own); S1's watering can, 1. That makes 100 + 102 = 202, plus 3 spare = 205.
  - The measured worst should be about 44 + 76 + 25 + 1 = 146, since the tiers park far rigs. Test 7 reports it.
- **Drop 5's line becomes 290:** 205 plus its 85 (boats, pulls, kites, ducklings; report 126 board #3). If Drop 5 grows the visitor pool to six (the memo's suggestion), that is 38 more, and it needs Test 7's measured worst behind it.
- **Map and client-local together:** 4.1 is 827 + 205 = 1,032 and Drop 5 is 870 + 290 = 1,160. Both stay under B8's 1,200 even counted together.

## Drop 5 under 4.1 (the amendments Drop 5's document takes)

1. **Lines:** client-local 290, not 185. Map 870 is unchanged, because 4.1 adds no Map part; Hub 205 unchanged. Scripts go from 63 to 69.
2. **FairLife and FairFolk:**
   - FairLife no longer owns the fairgoers, so Drop 5's FairLife items (HostFairGames, HostFeatured, #14) apply to the host.
   - Fern, Theo, Mabel, Rosie and Bert are FairFolk rows. FairRacers keeps paceSeconds and cropId, and reads name and shirtHex from Content.FairFolk by the same id: one source.
   - Drop 5's people at its games (spectators at the pond, the stall queue, evening crowds) are new FolkRoutes rows and marks, under 4.1's rules and budgets: the subject rule, zone 3 for people standing still, no FairNpc tag, floor + 3.03.
3. **ActionBubble:** if S2 shipped, `addProvider` and #63 exist, and Drop 5 adds the FairPlay and PropLife providers. If not, Drop 5 builds them as planned.
4. **W4 and the marks:**
   - W4 drops its #64 clause (done).
   - W4's move of the growers to (58, 1, 12 / 20 / 28) moves H_FERN, H_THEO and H_MABEL with them.
   - Drop 5's Test 4 re-proves every FolkRoute leg near the row and the Records Board.
   - W1, W3 and W8 touch no FolkMark.
5. **The programme:**
   - five LoadingCards rows (regatta, pull, kite, guess, ducks), each from its release date with a new FairShowcase rule "fromRelease";
   - a "featured" rule badges this week's featured game ("Counts double this week");
   - the other games rotate by day through the last row when no evening is live (memo 3.4);
   - five Portraits.Loading captures; Kite Hill can start from capture 04;
   - the page's code does not change.
6. **The finale pause:** Drop 5's finale pause gathers the fair through 4.1's gather spots (a FolkRoutes variant for 28 Nov).
7. **Tests:** Drop 5's Test 7 busiest scene adds 4.1's people; its fresh eyes keeps 4.1's three people questions.
8. **Start:** Drop 5's Studio work starts after 4.1's Alt+P (Thu 22 Oct), on the 4.1 code (still v3). D17 part 1 runs on that.

## PLAY-TEST WALKTHROUGH

**Goal:** as a returning player in Halloween week, see the programme and skip it, find the growers' giants in the free beds with honest signs, meet a grower tending in the field, and watch the fair gather at the stage and cheer the weigh-off. All of it happens on the client, with the server untouched.

**Proof:**
- **Client** (`execute_luau`, datamodel_type "Client"; 4.1 is client-only by design):
  - within 5 s of reaching the field (step 5): `Workspace.ClientFx.Growers` attribute Giants = 5, and `Workspace.ClientFx.Growers.Grower_rosie` Lbs = 2520 with TendDays 7 (written by GrowerBeds);
  - at ContestEndsAt − 50 s (step 7): `Workspace.ClientFx.People` attribute Gathered ≥ 4, and LastCheer = "Podium" within 3 s of that round's ceremony (both written by FairFolk).
- **Server, the honesty check** (datamodel_type "Server"): `#Players:GetPlayers() == 1`, `workspace:FindFirstChild("ClientFx") == nil`, and ReplicatedStorage PrizeRace1UserId is 0 or the player's UserId.

**Prep** (Game Master, Edit; all removed at clean-up):
- ServerStorage DevSeasonClock 1793277000 (Thu 29 Oct 2026 12:30 UTC: Halloween week, season week 1, day 7; no evening now, First Frost next at 13:07:30);
- DevDataMode Memory;
- DevSeedJson `{"tutorialStep":6,"coins":2000,"records":{"harvests":6,"heaviestLbs":320,"heaviestCrop":"lumina","heaviestMutation":"","coinsEarned":4000}}` (a returning player, because lines need TutorialStep 3 or more);
- no DevContestRoundSeconds (real 600-s rounds); no ReplicatedFirst attribute;
- helpers installed.

**Controls:**
- Click by instance path: `PlayerGui.LoadingGui.SkipButton`.
- E and R prompts unchanged.
- character_navigation at speed 1; retry a short navigation once.
- Check RenderStepped > 0 before play (decision 19 #6).

**Hazards per zone:**
- Workspace.Map.Hub, Patches, FairPaths and FestivalField: none. People never collide, giants block like any pumpkin, and nothing hurts.

**Steps** (solo; PatchIndex 1):
1. Start play.
   - Within 2 s (Client): `PlayerGui.LoadingBackdrop` and `PlayerGui.LoadingGui` exist, and `ReplicatedFirst.LoadingScreen` LoadingPhase is "Splash" or "Programme".
   - Within 5 s: LoadingPhase is "Programme", Rows 5, FirstRow "lantern", and `LoadingGui.Programme.List.Row1.Name.Text` is not empty.
   - Take a screen_capture.
2. After 1 s, click `PlayerGui.LoadingGui.SkipButton`.
   - Within 1 s: ClosedBy "Skip" (or "Ready" if it had already left: both pass), ShownSeconds ≤ 15, and `PlayerGui.LoadingGui` is gone.
   - Within 2 s: `PlayerGui.HudGui` is visible.
3. Within 5 s (Client):
   - `Workspace.ClientFx.People` Shown ≥ 1;
   - `Hub.People.Fairgoer3` (Mabel) has a FolkBadge whose `Plate.Role.Text` is "Fair grower";
   - no instance under `ReplicatedStorage.Assets.People` or `Workspace.ClientFx.People` carries the FairNpc tag.
   - Run the server honesty check.
4. Navigate to `Workspace.Map.FestivalField.PrizeBeds.Bed1.TendAnchor`, by Drop 4's route through the field's gate.
5. On arrival (Client):
   - Giants 5.
   - The five giants, each with its Face material Neon (Halloween):

     | Model | BedIndex | Lbs | TendDays | Medal |
     |---|---|---|---|---|
     | Grower_fern | 2 | 1820 | 7 | — |
     | Grower_theo | 3 | 2145 | 7 | — |
     | Grower_rosie | 4 | 2520 | 7 | 1 |
     | Grower_bert | 5 | 1250 | 5 | — |
     | Grower_mabel | 6 | 2875 | 7 | 1 |

   - Rosie's overlay `Workspace.ClientFx.Growers.Grower_rosie.Sign.Panel` reads OwnerLabel "Rosie's Prize Pumpkin", DaysLabel "Tended 7 days · Bronze", GrowerMark "Fair grower".
   - No Grower_ model has BedIndex 1, and Bed1's OwnerUserId is the player's.
6. Read Rosie's and Bert's FolkState.
   - If one reads "Tend", navigate within 12 studs of that grower. Expect LastNotice "rosie" (or "bert") within 3 s, and a FolkSay line within 25 s, with LastLine starting "Rosie" (or "Bert").
   - If neither reads "Tend" (round time under about 50), wait at the field, 70 s at most.
7. Navigate to `Workspace.Map.Hub.Podium.ViewMark` before ContestEndsAt − 70 (server time).
   - At ContestEndsAt − 50: Gathered ≥ 4 (5 expected: C2, C5, C6, C9, C10), and each gathered person stands within 1 stud of its mark. Take a screen_capture.
   - Within 3 s of the ceremony: LastCheer "Podium".
8. At ContestEndsAt + 30 s: Gathered 0 and Walking ≥ 3. Stop play; get_studio_state shows Edit.

**Abort if:**
- the screen still shows 16 s after step 1;
- HudGui is missing 20 s after start;
- any error from LoadingScreen, FairShowcase, FolkRules, GrowerBeds, FairFolk, FolkTalk, FairLife or FairClient;
- a person appears in the player list or on a board;
- People Shown exceeds 8, or Giants exceeds 5 (a pool leak);
- CameraType stays Scriptable 5 s after a moment.

**BLIND PLAY:**
- Setup: a fresh Memory profile; DevSeasonClock 1792772400 (Fri 23 Oct 16:20 UTC, opening day, Golden Hour); real input; 10 minutes or 30 rounds.
- Pass:
  - the programme left by itself or by Skip within 15 s;
  - the host's HostWelcome came after it (LastLineKey's time is after LoadingPhase "Done");
  - Drop 3's gates: TutorialStep ≥ 5 and PumpkinsSold ≥ 1, found through the world.
- Informational: whether it noticed the walkers, a wave, the gathering or a giant.

**Fresh eyes:**
- Ten frames, added to Drop 4's set:
  1. the programme before the opening at 844x390;
  2. the programme in Halloween week at 667x375;
  3. the arrival after it, a fresh player with the host's wave;
  4. the family pausing at Patch 1's front;
  5. the gathering at the call;
  6. the cheer;
  7. the field with five lantern-faced giants and Rosie tending;
  8. a FolkSay tip;
  9. a grower's bed sign;
  10. the field on 21 Nov with big giants.
- Questions:
  - "At minute 3 on a solo server, does the fair feel populated?"
  - "Do the growers read as characters?"
  - "Does any NPC read as a real player?"
  - "Did the first screen tell you what's on at the fair? Did it feel like an advert?"
- Pass: the main loop and the next goal stay clear; no frame reads as an advert, a fake player or gambling; D's "empty field" is gone.

## Playtester manifest deltas

| Test | Must now find |
|---|---|
| Test 1, structure | 53 scripts at the paths above. ReplicatedFirst holds LoadingScreen (LocalScript), LoadingBackdrop and LoadingGui (ResetOnSpawn false, DisplayOrder 100 and 101, ScreenInsets None and CoreUISafeInsets). Assets.People holds 4 templates, each with: AnimationController and Animator (or the documented Humanoid fallback); every BasePart CanCollide, CanQuery and CanTouch false; root Anchored; ≤ 19 BaseParts; a PivotAboveFeet attribute; no AnimSaves; **no tag**. Assets.Ui holds FolkBadge, FolkSay and GrowerSign. FolkMark Attachments: each MarkId once, and every MarkId a FolkRoutes step names is present. 10 RemoteEvents; Map 827; Hub 199; FairNpc 6; 1 SpawnLocation |
| Test 2, substance | `--!strict`; byte-identical to 913f539 except the modified list; all 16 server scripts identical; schema hash 63511b45536c0867 unchanged; no new FireServer site; LoadingScreen's only literals are HARD_CAP_SECONDS 15 and SKIP_AFTER_SECONDS 1; no absolute world position in scripts; no TextBox; no write to Players, leaderstats or any server attribute by the new modules |
| Test 3, remotes | 10 remotes, 10 literal FireServer sites, Ui_Notify rows 1-30, all unchanged |
| Test 4, world | Every FolkRoute leg: planner Success at ≤ 1.03, legs ≤ 30 studs, 0 CROSSING, BODY and INSIDE (d4-98, NPC rigs excluded). Linger, tend, gather and home marks ≥ 4 studs from every required route (zone 3 restated), off the lawn and the flower borders, outside the cone. Pauses ≤ 8 s. **The subject rule:** no gather or linger figure, and no walker on a leg inside the cone, overlaps the pumpkin, the ScaleDisplay or the ScalePlatform in the real weigh-in shot for D 4, 8, 14 and 20 at 16:9 and 844x390 (report 140 2D's projection). The 126 required Trail routes re-run with all five giants at 20 studs and the people present: crossings unchanged. Every pose's soles within 0.05 of the floor. #64 on all six rigs. Reserved names unused. No tag under ServerStorage |
| Test 5, UI | LoadingGui at 844x390, 667x375, 1920x1080 and a portrait tablet: rows ≥ 44 px, Skip ≥ 96 x 44, text ≥ 14 px, nothing in the top band but backdrop art. No price, no Robux glyph, no seconds. The ReducedMotion path. PreferredTextSize Largest drops the when lines. FolkBadge, FolkSay and GrowerSign legible at 14 px at their distances. The overlay covers the server's "Prize bed" fully |
| Test 6, tags and config | Every LoadingCards rule exists in FairShowcase.Rules, and every Copy key exists. Every line ≤ 50 characters. FairFolk rows have at most one rig source. Every FolkRoutes leg speed is in [3.5, 7], with slack ≥ 0 at 5 studs/s. Balance.Loading, Folk and FolkTalk keys present and read. growerLbs equals B3's table at Thu 22 Oct 12:00 (all 0), Thu 29 Oct 12:30 and Sat 28 Nov 19:00. FairShowcase's first rows equal A1's table at three clocks. The 8 Portraits.Loading ids preload Success in Play (ImageLabels). Walk 507777826 loads and plays on a template clone |
| Test 7, performance | Scene (a): the gathering and ceremony seen from the green at 844x390, at Lantern Night, with Drop 4's load. Scene (b): the field at dev clock 28 Nov 17:00 (giants about 15-20 studs), at a grower's tend hour. Limits: client-local ≤ 205 (report the measured worst); animated rigs on screen ≤ 12; walking ≤ 6; per-frame movers ≤ 32; emitters ≤ 60/s; server Heartbeat ≤ 20 ms. Report the MicroProfiler's stepAnimation |
| Test 8, boot | Clean boots at three dev clocks (Thu 22 Oct 12:00, Thu 29 Oct 12:30, Tue 1 Dec 12:00), with the programme's first rows opening, lantern and over. The screen leaves by itself within 15 s, and the Loading moment ends within 1 s of the leave. For a fresh profile, HostWelcome comes after LoadingPhase "Done". With DevLoadingIgnoreLoaded: ClosedBy "Cap" at 15 ± 0.5 s, and the moment ends. No warnings from game scripts |

## Risk Areas

- **The screen traps a player** (game.Loaded never fires, PreloadAsync hangs, a render error).
  - Mitigation: the cap is scheduled before anything can fail; pcall around the rest; Skip from 1 s; FairClient's 20 s backstop; Test 8's stubbed-Loaded case.
- **The arrival beats are lost under the overlay.**
  - Mitigation: the Loading moment and PatchView's fix. The blind play and Test 8 check HostWelcome's order.
- **A template carries the FairNpc tag, and FairLife sets it up as a seventh person.**
  - Mitigation: templates and clones are untagged (B7); FairFolk asserts it at init; Tests 1 and 3 check it; the preflight lists Assets.People's tags.
- **Phone cost.**
  - Mitigation: the tiers, the caps, AnimationController, parked pools, and Test 7 measured at two scenes.
- **A person is read as a player.**
  - Mitigation: badges, no names on visitors, the card instead of chat, and a fresh-eyes question.
- **Chatter that nags.**
  - Mitigation: the budget, no repeats, silence before the first weigh-in, long-stay halving, the reviewer's read, fresh eyes.
- **The FairLife hand-off breaks today's watch, cheer or costumes.**
  - Mitigation: release returns FairLife's own records, so its visuals bookkeeping keeps running. If FairFolk fails, the fallback is today's behaviour, and Drop 4's walkthrough re-runs.
- **Walkers clip through fences, or cover the weigh-in subject.**
  - Mitigation: every leg is proved, and Test 4 checks the subject rule, including the cone crossing.
- **Three build days.**
  - Mitigation: the strict cut and the Monday 12:00 decision. Every date is config, and 4.1 changes no saved data, so the patch can land any day.
  - If it misses Thu 22 Oct, nothing breaks: the season opens on Drop 4 alone.
- **The live session holds 4.1 work in progress from Sat 17 Oct.**
  - Mitigation: a Drop 4 hotfix before Thu would start from v361 (Drop 4 decision 11's rule); d41-90's undo removes the world part; the scripts revert to the 913f539 mirror.
  - d4-90's undo and apply stay retired.
- **Aiden publishes on the words "gates passed".**
  - Mitigation: the board comes first, then the clean-up and the preflight, and only then those words.
- **A grower's giant beside a smaller real leader on the board confuses.**
  - Mitigation: "Fair grower" on every bed sign and badge, and Rosie's line "We growers aren't on the boards. They're yours!"
- **Studio short rounds hold people at their anchors.**
  - Mitigation: documented; tests use real rounds or DevRoundOffset.
- **The walk animation's speed slides the feet.**
  - Mitigation: WalkAnimStudsPerSecond is measured at build.

## Mobile Checklist

- [x] **Every action has a touch path.** Skip is at least 96 x 44, and a tap anywhere is never required. People react to presence, not input. S2's Talk is the bubble's 44 px button.
- [x] **UI is Scale-based, with 44 px targets and 14 px text** at 844x390 and 667x375. Nothing interactive sits under the top bar, and the programme holds inside CoreUISafeInsets.
- [x] **Parts are under budget:** Map 827 of 880; client-local 205 (about 146 measured worst expected); at most 12 animated rigs and 6 walkers.

## Proposals for Aiden's review (not gates)

1. **New people:** Rosie and Bert as two new fair growers (the regatta racers in Drop 5), a family of visitors, and Pip Furrow's giant in Bed 1 when it is free.
2. **The growers' routines:** Mabel tends 4 times a day, Rosie 3, Theo 2, Fern once (your yardstick), Bert once with Sundays off, and Pip once. Their giants grow by the players' own rules and never appear on any board.
3. **The loading screen as a one-page programme:** no forced wait, Skip from 1 s, a 15-s cap, silent.
4. **Rationed chatter:** people glance, wave and pass on a tip, with one line on screen at a time, 25 s apart, 90 s per person, no repeats in a visit, and nothing before your first weigh-in.
5. **No names in lines:** player names never appear in a line, not even inside a fixed template.

## WAITING ON AIDEN

- { "gate": "live_publish", "ask": "Drop 4.1 'The fair comes alive': once every gate passes (reviewer, mirror-gate, playtester 8/8, Drop 4's and 4.1's walkthroughs, a short blind play, fresh eyes), review the board and press Alt+P by Thu 22 Oct, then restart servers for updates; the season still opens by itself Fri 23 Oct 16:00 UTC. This patch changes no saved data (saves stay version 3) and no purchase, so restoring v361 in Version History is a clean undo for it.", "since": "2026-10-16" }
- { "gate": "studio_ui", "ask": "Optional: in Game Settings > Places (or the place's settings in Creator Hub), set Server Fill to fill each server to its maximum of 6 before opening another, so the few early players share servers instead of each getting a 1-player server (report 138 3.3). Leave Roblox's default if you prefer.", "since": "2026-10-16" }

Sources:
- [Loading screens (Roblox docs)](https://create.roblox.com/docs/players/loading-screens)
- [ReplicatedFirst (Roblox docs)](https://create.roblox.com/docs/reference/engine/classes/ReplicatedFirst)
- [ContentProvider (Roblox docs)](https://create.roblox.com/docs/reference/engine/classes/ContentProvider)
- [ScreenInsets (Roblox docs)](https://create.roblox.com/docs/en-us/reference/engine/enums/ScreenInsets.md)
- [GuiService (Roblox docs)](https://create.roblox.com/docs/en-us/reference/engine/classes/GuiService)
- [Experience controls, the 58 px top band (DevForum)](https://devforum.roblox.com/t/studio-beta-for-experience-controls-available-now/2567355)
- [Inconsistent Top Bar (DevForum)](https://devforum.roblox.com/t/inconsistent-top-bar/3228098)
- [ClientAnimatorThrottlingMode (Roblox docs)](https://create.roblox.com/docs/en-us/reference/engine/enums/ClientAnimatorThrottlingMode.md)
- [Improve performance: NPC guidance (Roblox docs)](https://create.roblox.com/docs/performance-optimization/improve)
- [NPC Animation Optimization (DevForum)](https://devforum.roblox.com/t/npc-animation-optimization/1316172)
- [Bubble chat (Roblox docs)](https://create.roblox.com/docs/chat/bubble-chat)
- [Community Standards (Roblox)](https://about.roblox.com/community-standards)
- Report 138's full source index (T-Interactive/games/giant-pumpkin/reports/v2/138-research-fair-alive.md).

Files this document was built from (all under C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\worktrees\gp-environment\T-Interactive\games\giant-pumpkin\):
- prompts\fair-alive.md
- reports\v2\138-research-fair-alive.md, 140-world-builder-drop4-1-survey.md (final, 396 lines), 140-world-captures\ (10 JPEGs), 134-fresh-eyes-judge-drop4.md, 127-blind-play-drop4-gm-readout.md, 130-blind-play-drop4-run2-gm-readout.md
- architecture-v2-drop4.md, architecture-v2-drop5.md, architecture-v2-drop3.md (B5, B8)
- world\d4-drop4-inventory.json
- state.json, buglist.md (#14, #63, #64, #66, #78)
- src-mirror\StarterPlayer\StarterPlayerScripts\:
  - FairClient.client.luau
  - Client\FairLife, CountrysideLife, ClientState, PatchView, WeighIn, Podium, Notify, GoalPicker, ActionBubble, SeasonPage
- src-mirror\ReplicatedStorage\Shared\: Config\Content, Config\Balance, ContestRound, PumpkinLook
- src-mirror\ServerScriptService\Services\SeasonService

ARCHITECTURE COMPLETE
