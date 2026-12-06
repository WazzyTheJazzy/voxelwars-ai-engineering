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

## Game Master decisions at acceptance (2026-10-16)

1. **Accepted as `architecture-v2-drop4-1.md` (C-HYBRID, report 139, second version).**
   - The architect sent a first version before the final survey. This one replaces it; the first was never committed.
   - The completeness list holds:
     - HOOK, ORIGINALITY CHECK PASS (carried), Minimal, KITS none, PART BUDGET 827;
     - no new remote (Data Flow), and the existing ten keep their server validation;
     - every position from report 140 or marked "prove at build";
     - the PLAY-TEST WALKTHROUGH with its win signals (Giants 5, Grower_rosie Lbs 2520, Gathered ≥ 4, LastCheer "Podium");
     - ARCHITECTURE COMPLETE.
   - The server is untouched: no ServerScriptService change, no remote, no schema change (v3 63511b45536c0867), no product.
   - M1-M5 meet Aiden's request and his pick (a patch before the opening). Report 140's eight findings are decided in the document's own table, and the Game Master agrees with each:
     - the people rule "never overlap the subject";
     - zone 3 only for people standing still longer than 8 s;
     - C1, C3 and C4 dropped;
     - floor + 3.03;
     - no FairNpc tag on templates or clones.
2. **Studio.** The live session is `754e0097-1180-41ce-9fb8-d2eb8a5377c0`, in Edit at 14:30 UTC. Builders confirm it with `list_roblox_studios`. It holds v361 plus report 140's finalize (Map 827, scripts unchanged).
3. **The build starts now, Fri 16 Oct, half a day ahead of the document's Sat 17.** The cut decision stays Mon 19 Oct 12:00 UTC, and the order of the gates is unchanged.
4. **The eight `Portraits.Loading` pictures.**
   - **The Game Master** cuts the five from report 140's captures to 16:9 and 960 x 540: Opening 01a, Field 01b, Weighoff 02a, Week 03 and Lantern 05b. It then uploads them, writes the ids into `Config.Portraits.Loading` (a data fix on the scripter's stand-ins), proves preload Success as ImageLabels in Play, and lists them in `content/assets.json`.
   - **The world-builder** takes the two new frames, Evening (a Golden Hour sky over the stage) and Grow (a patch with a ripe giant). It uses report 140 2F's play-mode method: GUIs off, the camera held, the frame 1:1 from PrintWindow, everything put back.
   - **Finale** (the field at dev clock Sat 21 Nov, with GrowerBeds' real giants) waits for the scripter's step 2, on Mon 19 Oct.
5. **One Studio session, three builders: the world-builder, the experience-designer and the luau-scripter.**
   - Each writes only its own area, and every write chunk asserts the GameId and PlaceId.
   - **Play sessions go one at a time, under a lock.**
     - Before starting play, read the Edit attribute `ServerStorage.DevPlayLock`. If it is set and less than 10 minutes old (`os.time()`), wait 2 minutes and look again.
     - Otherwise set it to "<agent> <os.time()>", set your own Dev* attributes, play, stop, remove them, and clear the lock.
     - Never stop a play session you did not start.
     - An Edit call that fails because another builder is in play waits 2 minutes and retries.
   - The experience-designer starts no play session in this run.
6. **The SHOULDs** are built in the document's cut order as time allows.
   - **Built now, because they are cheap and code-free:**
     - S4's assets with the world-builder's templates: the six LanternFaces copies and the four templates' costume hats;
     - S1's TrolleyCard and S2's TalkButton with the experience-designer, as hidden GUIs listed in its ROLLBACK, so a cut on Monday removes them and nothing is left half-wired.
   - The world-builder reports the trolley parts and faces for S1, as names only.
   - The code for S1, S2, S3, S5 and S6 is the scripter's, after M1-M5.
7. **Content.**
   - The scripter's step 1 writes the document's draft words, lines and route steps as rows.
   - The experience-designer's handoff (report 143) replaces the words and steps in step 2. Keys never change.
   - Routes compile against the world-builder's proven marks in step 2. A mark the world-builder moves keeps its MarkId.
8. **Gates and proposals.**
   - The two WAITING ON AIDEN entries go to `v2.drop4_1.waiting`. The Server Fill ask is already on Aiden's HQ page (`gp-server-fill`).
   - The five proposals stand as the Game Master's defaults and go on the release board for Aiden.

## Game Master decisions during the build

9. **The experience-designer's build (reports 142 and 143) accepted, 2026-10-16.** The Game Master checked it in Edit:
   - LoadingBackdrop (DisplayOrder 100, ScreenInsets None, IgnoreGuiInset true) and LoadingGui (101, CoreUISafeInsets) are in ReplicatedFirst, both with ResetOnSpawn false.
   - Only the Splash shows, with its authored words. Every label a script writes is empty.
   - FolkBadge, FolkSay, GrowerSign and TrolleyCard are in Assets.Ui.
   - There is no TextBox, no tag and no text under 14 px.
   - TalkButton is hidden, and there is no stray copy in StarterGui or CoreGui.
   - Capture 01b reads well at 844x390.
10. **The handoff's open questions (143 section 9):**
    - **Q1:** there are **48 lines**, not 46. B5's table wins, and Test 6 counts 48.
    - **Q2:** the label children are **NameLabel**, never "Name" (`row.Name` is the Instance property). That covers `Programme.List.Row1..Row5.NameLabel` and `FolkBadge.Plate.NameLabel`. The walkthrough's step 1 reads `Row1.NameLabel.Text`, and Test 1 lists NameLabel. Where the built tree and the UI Brief differ on a Name, the built tree wins.
    - **Q3:** the TrolleyCard's part and face come from the world-builder's report (141) before S1 is wired.
    - **Q4:** yes. Lead.Line hides at Larger and Largest text, as the rows' When lines do. The rows carry the same facts.
    - **Q5:** the FolkBadge height under the Halloween costume hats is checked in a Halloween-week play capture, in the scripter's step 2 proofs, and again in the fresh-eyes frames.
    - **Q6:** LoadingScreen reads `Portraits.Loading` and the icons' ids from Config.Portraits directly. ClientState stays unchanged (it is on the Unchanged list), and verify chunks read Portraits directly. The five uploaded ids went to the scripter for step 1. Evening, Grow and Finale keep stand-ins until the Game Master's upload.
    - **Q7:** the playtester (Test 5) and the computer-player confirm in play with touch emulation that a tap on the curtain where the jump button will stand never jumps, and that only Skip answers.
11. **The world-builder's build (report 141) accepted, 2026-10-16.** The Game Master checked it in Edit:
    - Map 827, Hub 199, FairNpc 6, 1 SpawnLocation.
    - 79 FolkMarks, each MarkId once: Gather 7, Home 4, Stop 9, Tend 5, Walk 54.
    - Rosie, Bert, FolkParent and FolkChild in Assets.People, each with:
      - 17 BaseParts with CanCollide, CanQuery and CanTouch false, the root alone Anchored;
      - an AnimationController and no Humanoid;
      - PivotAboveFeet 3.19 (2.57 for the child);
      - no tag and no AnimSaves;
      - its costume hat beside it.
    - Six LanternFaces copies.
    - #64 on five rigs.
    - No Dev* attribute, and Lighting unchanged.
    - d41-90's round trip came out EQUAL against `world/d4-1-baseline.json`.
12. **Its issues (141 ISSUES):**
    - **#1:** yes. Fairgoer4's torsos go non-colliding too (d41-90 with WITH_FAIRGOER4 true). Test 4 then reads "#64 on all six rigs".
    - **#2:** the measured constants replace the document's:
      - Folk.WalkAnimationId 913402848, a fresh R15 character's own walk;
      - Folk.WalkAnimStudsPerSecond 6.7;
      - Folk.PivotAboveFeetStuds 3.19;
      - the templates' PivotAboveFeet, 3.19 for the adults and 2.57 for the child.
      Each template also carries an attribute WalkStudsPerSecond (6.68 for the adults, 5.39 for the child), which wins over Balance, as PivotAboveFeet does. "Five tracks" means Balance.NpcAnimations' four plus the walk.
    - **#3 and #10:** FolkRoutes uses only the proved chains in 141 section 4, with Bert going via X_Y2. The planner is directional, so a route may use only the directed legs in 141's table 2, and Test 4 re-runs d41-36 against the FolkRoutes rows as written. The B2 table's drafts are superseded where they differ.
    - **#4:** zone 3 is waived for the four H_ homes. They are the rigs' places since Drop 3, and after #64 they collide with nothing. Two overlaps are accepted, because the person stands behind the pumpkin, never in front of it: Fern's home behind a D 20 pumpkin, and the first 5 studs of her legs.
    - **#5:** recorded. A change to the Jack piles or the open gate re-runs d41-36.
    - **#6:** Cheer is exempt from the soles clause, because a cheer hops. The clause holds for Idle, Point, Wave and the walk.
    - **#7:** C2 moves (MarkId kept) to a spot where the board regular is small or out of frame in the D 8 and D 14 weigh-in shots. It must meet every rule, and the board's legs are re-proved. C9 and C10, hidden by the podium in the weigh-in shot, are accepted, because the gathering is seen from the player's own view.
    - **#8:** yes. The six SeasonParked CostumeHat Handles go CanCollide false, through d41-90 with undo rows.
    - **#9:** if S2 is built, FairFolk sets CanQuery true on a clone's HumanoidRootPart for the tap (no new part). CanCollide stays false.
    - **#11:** accepted for S1. The TrolleyCard reads near the row only.
    - **WAITING ON AIDEN:** the world pieces exist only in the open session and ship with the live_publish gate already recorded. No new gate.
13. **Loading pictures:** Evening (141 capture 04e, the fair at Golden Hour from above the growers' row) and Grow (141 capture 03a, the giant in Patch 3) are cut and uploaded. Seven of eight are real now, and only Finale waits for GrowerBeds.
14. **The scripter's step 1 (report 144) accepted, 2026-10-16.** The Game Master checked it in Studio:
    - **Scripts:** Studio's 50 scripts equal the scripter's gated copy (50 of 50 matched, 0 problems). Exactly the eight listed differ from 913f539, and every server script is unchanged.
    - **Gate:** mirror-gate PASSED with 0 findings (`reports/v2/gate-d41-step1.json`); schema v3 63511b45536c0867 unchanged.
    - **Code:** `--!strict` throughout, no deprecated call, and the tails are complete.
    - **Boot:** a Game Master play boot at Thu 29 Oct 12:30 closed by itself (ClosedBy "Ready") at 3.16 s, with Rows 5, FirstRow "lantern" and preload 17/17. The Loading moment ended on "Done", and the HUD was up.
    - **Pictures:** all eight `Portraits.Loading` ids preload Success as ImageLabels and are listed in `content/assets.json`, with the walk 913402848.
    Its issues:
    - **#1:** the two dev hooks live on `ReplicatedFirst.LoadingScreen`, because attributes on the ReplicatedFirst service never replicate. A2 is restated accordingly. The preflight's Dev* sweep covers ReplicatedFirst.LoadingScreen, and Test 8 sets the hooks there.
    - **#2:** FolkRoutes come from the proved chains in step 2 (decision 12).
    - **#3:** accepted. Skip-to-close shares `skip()` with the proved Plain path. The computer-player and the playtester use the keyboard (Return) and the cap drill, and the reviewer reads that branch.
    - **#4:** yes (decision 10, Q4). Step 2 hides Lead.Line at Larger and Largest.
    - **#5:** no new branch is needed (decision 10, Q6).
    - **#6:** accepted without the breathing and the pops.
    - **#7:** the local reading stands. "From Sun 25 Oct" is right for a US Eastern clock.
    - **#8:** step 2 re-checks the child on the proved chains.
    - **#9:** the additions are accepted: four Balance.Loading keys, two FairClient hooks, Attributes.WalkStudsPerSecond, and the handoff's motion.
15. **The world-builder's follow-up (report 145) accepted, 2026-10-16.** The Game Master checked it in Edit:
    - C2 is at (19.0, -38.0), yaw -144.6, on Hub.GreenFloor. It is out of frame in every weigh-in shot (D 4 to 20).
    - All six rigs' torsos are false/false.
    - WalkStudsPerSecond is on the templates: 6.68, and 5.39 for the child.
    - The six parked CostumeHat Handles are false.
    - Map 827, FolkMark 79, FairNpc 6, and no Dev* attribute.
    - The round trip came out EQUAL to the d4-1 baseline.
    Its findings:
    - **#12:** a worn hat Handle's CanCollide is managed by the engine. It is false about a second after the hat goes on and true after it comes off, whatever the place holds, so decision 12's #8 is closed by construction at runtime. The preflight runs d41-90 MODE "apply" (idempotent) after any Edit-time dressing pass, so the saved place holds false.
    - **#13:** where Test 4 checks a person's body at a mark, it uses `workspace:GetPartsInPart` with a 2 x 5 x 2 probe (RespectCanCollide, Hub.People excluded), not a Blockcast. A Blockcast cannot see a part its shape starts inside.
    - **#14:** C2's thin margins are accepted. A later change near (19, -38) re-runs d41-42 and d41-36.
    - **#15:** the board route is `board_direct` (C2 N3 X_N3HB H_BOARD X_N3HB N3 C2). Every other route comes from 141 section 4, in the scripter's step 2.
    - **The capture kit's Trail error** ("Parent property of TrailDot1 is locked") came from the kit's ClearAllChildren on ClientFx.Trail, not from play. The capture kits stop emptying Trail this way. Trail.layout skipping a destroyed dot is optional hardening, not a 4.1 fix.
16. **The scripter's step 2 (report 146) accepted for review, 2026-10-16.** The Game Master checked it in Studio:
    - **Scripts:** Studio's 53 scripts equal the gated copy (53 of 53). Exactly the nine listed differ, and every server script is unchanged.
    - **Gate:** mirror-gate PASSED with 0 findings (`reports/v2/gate-d41-step2.json`); schema v3 unchanged.
    - **Code:** `--!strict`, and no deprecated call.
    - **Play at Thu 29 Oct 12:30:**
      - Giants 5, with exactly the walkthrough's table (fern 1820/7, theo 2145/7, rosie 2520/7 Bronze, bert 1250/5, mabel 2875/7 Bronze);
      - Rosie's overlay reads "Rosie's Prize Pumpkin / Tended 7 days · Bronze / Fair grower" on Bed4.BedSign;
      - People Shown 7, and Mabel's badge reads "Mabel / Fair grower";
      - 0 tags under ClientFx, and FairNpc 6;
      - the server honesty check holds: 1 player, no ClientFx on the server, PrizeRace1UserId 0.
    The walkthrough is amended by its issues:
    - **#1:** step 8 reads "Gathered 0 at ContestEndsAt + 30 s, and Walking ≥ 3 at + 40 s". At +30 the family's S4 pause, Bert's C10 linger and the board's H_BOARD linger hold three people still.
    - **#2:** in step 7 the player weighs a pumpkin in that round, from a seeded ripe slot (DevSeedJson `slots.s1`, as report 146). With no entrant ContestService skips the ceremony, so no Podium cheer happens.
    - **#3:** before step 6 the player claims the gift and closes the Satchel. The gift page is a panel, and an open panel holds every folk line (B5).
    - **#4:** the Best and Beaten reactions (priority lines) reach 60 studs (`FolkTalk.ReactSayStuds`), with FolkSay's MaxDistance set for that line. The Hub growers stand 39-50 studs from the ViewMark, so a 40-stud card never shows there. This goes to the fix round.
    - **#5** (the child's 0.2-s brush once a round) and **#6** (badge clearance 0.26-0.31 under hats) are accepted.
    - **#7:** the fix round runs a Best drill: a seeded fair record heavier than the weigh, so the weigh is a personal best, not a record.
    - **#8:** Folk.MaxTurning, FairFolk.onReaction and FairLife's badge helpers are accepted, for the reviewer's attention. FairFolk runs to 1533 lines.
    - **Order:** review M1-M5 now, then the fix round, then the SHOULDs (S1-S6) and a focused review of them. The cut stays Mon 19 Oct 12:00 UTC.
17. **The card frames with real giants (report 148), 2026-10-16.**
    - **Finale:** 148 frame 01e, the field on the Grand Weigh-Off's own day (Sat 28 Nov 12:00 UTC). The giants are 15-20 studs, and Mabel and Rosie wear Champion.
    - **Field:** 148 frame 02b, Rosie beside her giant with the free bed's "Plant it here" (Tue 10 Nov). It replaces the demo-giant frame 140/01b.
    Both are cut by `tools/loading_pictures.py` and uploaded, so all eight pictures are real:
    - Field rbxassetid://113400004303785;
    - Finale rbxassetid://131854057038742.
    The ids go into Config.Portraits in the fix round, and their preload is checked there.
    Its findings:
    - **#16 (MEDIUM):** every GrowerSign label shows its first word and an ellipsis. The Sign is a child of the giant, so `Model:ScaleTo` shrinks its PixelsPerStud to 40-54, and 0 of 15 labels fit. The fix round sets `PixelsPerStud = 800 / BedSign.Size.X` (133.3) after every ScaleTo and at build, or parents the Sign to the BedSign. This was tested client-side: 15 of 15 fit. The fix is proved with a rendered capture, not only a Text read.
    - **#17:** the Finale card uses the finale's own day (Nov 28), because the Nov 21 giants are 13-18 studs.
    - **#18:** Bed 1 is empty with one player. Accepted.
18. **Review 147 (M1-M5): NEEDS FIXES, with 0 CRITICAL and 0 HIGH. Fix round 1 takes every code item now**, because the week has room:
    - **#1:** the skip keys are gated on a focused TextBox, not on `processed`. Space and ButtonA are bound to jump, so they arrive processed. Proved in play with a Space press.
    - **#2:** no ordinary folk line starts in the LineMaxSeconds + HostQuietSeconds (12 s) before the bell. Reactions are untouched. B2's "No text" at 540 holds.
    - **#3:** decision 16 #4 is built: `FolkTalk.ReactSayStuds` 60, with the card's MaxDistance set per line.
    - **#4:** after a season's end, until a newer one opens, the latest opened season's giants stay on show at their final weights, as players' Prizes do ("Your giant stays on show"). Rosie and Bert keep tending them.
    - **#5:** LoadingScreen owns the backdrop the moment it is parented, and the Loaded and re-render handlers are pcall'd.
    - **#6:** onRender reuses its Clock and slots tables. FolkRules.poseAt's Pose tables wait for Test 7's MicroProfiler.
    - **#7:** an evening within `Loading.EveningWeekdayAfterSeconds` (43200) of now shows its time alone, so the when line keeps 30 characters.
    - **#8:** the programme's local-calendar count of days to go stands, because it agrees with finaleDay and "tomorrow". A1's "Days to go" is restated to that rule. SeasonPage (unchanged in 4.1) keeps its floor rule and is aligned when it is next on a change list. That goes to next_planned.
    - **Also in the fix round:**
      - 148 #16, the GrowerSign truncation (decision 17), proved with a rendered capture;
      - the Field and Finale ids in Config.Portraits;
      - 146 #7's Best drill.
    - **Then:** a focused re-review of the fix round, then the SHOULDs.
19. **Review 147 updated (1 HIGH, 4 MEDIUM, 4 LOW).** At the Game Master's request the reviewer added report 148 #16 as #1 [HIGH] and renumbered the rest. #1 is HIGH because an M2 MUST, the "Fair grower" sign, is broken on every render for most of the season. Its fix replaces decision 17's:
    - GrowerBeds restores the template's own PixelsPerStud (80, the server SignGui's density) after its one ScaleTo (`keepSignDensity` in setScale). At 80 the labels fit, at 439.9, 133.8 and 439.9 px against text needing 396-425, 132 and 360-378 px.
    - 133.3 is rejected: it would render the text at 60% of the player's sign beside it.
    - Re-parenting the Sign into the BedSign is rejected: it puts a client GUI into a server-owned Map part and changes the walkthrough's path.
    - If a rendered capture still shows "Fair...", the experience-designer widens GrowerMark in Assets.Ui.GrowerSign.
    - Fix round 1 was told while it ran.
20. **Fix round 1 (report 149) mirrored, 2026-10-16.**
    - **Scripts:** Studio's 53 scripts equal the gated copy (53 of 53, djb2 sum 113,659,464,358). Exactly the seven listed differ from 47ca2d0, and the server is unchanged.
    - **Gate:** mirror-gate PASSED with 0 findings (`reports/v2/gate-d41-fix1.json`).
    - **Assets:** the Field and Finale ids are in `content/assets.json` (preload Success).
    - **Proved in play:**
      - the signs hold PixelsPerStud 80 through a pop, a shrink and a swell, with TextFits 15/15 and a rendered "Fair grower";
      - Space reaches skip();
      - the bell finds FolkSay.Enabled false at HostCall, twice;
      - TheoBeaten shows from the ViewMark at 56.8 studs;
      - Giants 5 at their final weights on Tue 1 Dec;
      - the evening when line stays within 30 characters across the whole season;
      - the Best drill: LastCheer "Best" and FernBest.
    Its issues:
    - **#1:** a Best line closes when the weigh-in camera leaves (about 2.7 s on screen). Accepted: the reaction belongs to the weigh-in shot, and its line reads in that time.
    - **#2:** the Edit-mode stale-require gotcha is extended in `.claude/agents/luau-notes.md` (the dependency case). check-agents passes.
    - **#3:** accepted. This harness's Space arrives unprocessed, and the change is harmless either way.
    - **#4:** done.
    - **#5:** callSoon departs from the reviewer's code, holding after the bell until the host speaks. It goes to the focused re-review.
21. **Re-review 150: PASS, 0 issues, 2026-10-16.** M1-M5 have passed review at 93a04ac.
    - **The SHOULDs now (fix-free base):** S1 the growers' rota, S2 tap to chat, S3 fair-styled host and keeper bubbles, S4 Halloween for the client folk, S5 walkers' head glances. They are built in one scripter step (report 151), then reviewed.
    - **S6 (sitting acts) is not built in this step.** It is cut first, and it would need new world marks and pose proofs. The cut decision on Mon 19 Oct 12:00 UTC confirms it.
    - **Defaults for the SHOULDs:**
      - **S1:** the TrolleyCard on each trolley's Cart face Left (141 section 9, read near the row only, decision 12 #11).
      - **S2:** a tap is the player's own request. It skips LineGapSeconds and SpeakerGapSeconds but keeps one line at a time, FolkTalk.TapCooldownSeconds, no repeats, and the quiet start (MinTutorialStep). A person with no line left answers with a wave. The clone's HumanoidRootPart takes CanQuery true for the tap (decision 12 #9), and buglist #63 is folded in.
      - **S3:** the host's and keeper's DisplayBubble lines take the FolkSay card's look (cream card, brown text). Bubbles with a TextSource (players) are untouched.
      - **S4:** the faces are handoff 143's proposal (pip kitty, fern smile, theo wow, mabel stars, rosie wink, bert sleepy). The costume hats follow report 141 section 2's wearing recipe in the Halloween dressing.
      - **S5:** the neck joint's Transform, skipped on EvaluationThrottled frames and limited to Near-tier walkers.
22. **The ui-designer's finisher pass (report 152) accepted, 2026-10-16.** The Game Master checked it in Edit:
    - GrowerMark Size X 0.33;
    - Lead.Headline AutomaticSize Y;
    - Lead.Chip MaxSize 230 x 60;
    - one script in ReplicatedFirst, and no stray preview.
    The headline fix is a real defect the build's check missed: a wrapping label with a fixed height drew one line on 640x360 and smaller phones, and at Larger text on 667x375. Its issues:
    - **#1:** FolkBadge at Larger text is an observation. It is decided once the real multipliers are measured on a phone, and goes to next_planned.
    - **#2:** none needed. 568x320 is below every current phone.
    - **#3:** the sign red's 3.75:1 is accepted. It is large text (AA large passes), and it matches the server's own SignGui beside it.
    - **#4:** a reaction card beyond the badge's 50 studs drops its lift to the badge-less offset. This goes to the scripter in the SHOULDs step's FolkTalk write.
    - **#5:** luau-notes is at its 650-line cap, so the two engine facts are recorded here instead:
      - a wrapping TextLabel draws only the lines that fit its height (use AutomaticSize Y);
      - TextBounds under a UIScale is in screen pixels.
23. **The SHOULDs S1-S5 (report 151) mirrored, 2026-10-17.**
    - **Scripts:** Studio's 53 scripts equal the gated copy (53 of 53, djb2 sum 113,343,710,292). Exactly the seven listed differ from 93a04ac: Balance, Content, ActionBubble, FairFolk, FairLife, FolkTalk and GrowerBeds. The server is unchanged.
    - **Gate:** mirror-gate PASSED with 0 findings (`reports/v2/gate-d41-shoulds.json`).
    - **Proved in play, by numbers:**
      - S4's faces and costume hats, on and off;
      - S1's rota grower home by τ 520 with its TrolleyCard, two of three on the row;
      - S3's fair-styled host and keeper bubbles, with player bubbles at Roblox's look;
      - S2's tap: line, wave, cooldown, quiet start, and #63;
      - S5's head turn, clamped at 60° and easing back;
      - Test 7 at 112 of 205 parts, 8 animated, 5 walking;
      - report 152 #4's card offset.
    Its issues:
    - **#1 and #2:** the process slips (Dev attributes left between early sessions, one 6.6-minute session) were corrected from P1 on. Every builder clears its Dev attributes and the lock in the same call that follows a stop.
    - **#3:** screen_capture rendered white, so no eye has seen S1-S5. The look frames go to the fresh-eyes run, taken by the PrintWindow method that works (world-builder's kit), together with the Halloween faces, the rota card and a head turn.
    - **#4:** Pip's kitty needs a second player, and is left to a two-player Team Test, if one runs. The code path is shared with the five that proved.
    - **#8:** the TalkButton speaks for the nearest offer. Accepted (the spec).
    - **New:** Balance.Folk.HeadTurnDegrees (60), and FairFolk's RunService.PreSimulation step for S5, which must run after the Animator's pose. Both go to the reviewer.
24. **Review 153 (the SHOULDs): NEEDS FIXES, 1 MEDIUM, 2026-10-17.** FolkTalk.tapTargets() put every speaker's rig, at any distance, on ActionBubble's tap ray, so a far walker swallowed taps meant for the stall, a plot, a sign or a pumpkin. For example, the family's 8-s pause at P2 fronts the stall from the spawn.
    - **Fix round 2 (report 156):** the reviewer's edits A-C, FolkTalk only. Tap targets are rebuilt per tap, holding only the speakers within Ui.PromptDistanceStuds. It is proved in play: the stall opens through the far family, a near tap talks, the Keeper opens the stall, and a plot taps through a far walker.
    - **Then:** the mirror, the gate and a focused re-review. The playtester starts after that.
25. **Fix round 2 (report 156) mirrored, 2026-10-17.**
    - **Change:** only FolkTalk differs from e778605 (21757 bytes, djb2 1180718435).
    - **Gate:** mirror-gate PASSED with 0 findings (`reports/v2/gate-d41-fix2.json`).
    - **Proved in play before and after:**
      - before: the far family at P2 swallowed a stall click and a plot click;
      - after: the stall opens through it, a near tap talks (FamilyHello1), the Keeper opens the stall, and a plot tap reaches Slot1.
    - **Its notes:**
      - The MCP resets a Scriptable camera to Custom after each execute_luau. Play proofs keep CameraType Custom and steer the camera with Camera.CFrame. luau-notes is at its line cap, so the note is kept here.
      - A touch tap past a far person goes to the playtester (Test 5), together with decision 10 Q7's touch check.
26. **Re-review 157: PASS, 0 issues, 2026-10-17.** All of 4.1's code (M1-M5 and S1-S5) has passed review at 8c33996, and the reviewer confirmed Studio's Edit inventory equals the mirror (53 scripts, djb2 sum 113,072,877,207). The structural playtest (report 154) runs next, then the walkthroughs, blind play and fresh eyes.
27. **The ad captures (report 155), 2026-10-17.** 25 real frames for the ad mock-ups (prompts/ad-mockups.md), with the staged items named per frame. The board is the experience-designer's (report 158). Its game findings:
    - **#19 (MEDIUM, a 4.1 regression):** the host's weigh-off announcement and the keeper's lines (TextChatService DisplayBubble) are half covered by the speaker's own new FolkBadge. This goes to fix round 3, with the playtester's findings. The badge must never cover the speaker's line: hide it while the bubble shows, or lift the bubble per message.
    - **#20 (LOW, Drop 4 and 4.1):** the tend's WaterSplash bursts at the giant's foot, inside the body, so it is invisible on any giant over about 7 studs (from about day 5). The daily tend is the game's daily action, so fix round 3 moves the burst to the giant's near rim toward the TendAnchor, or above its top. That covers both Season.prizeTended (the player's own Prize) and GrowerBeds.tended. Season is a Drop 4 module; the change is client-only and reviewed.
    - **#21 (LOW):** Lantern Night is golden hour, not night. This is Drop 4's known fresh-eyes note. A darker evening grade goes to next_planned (experience-designer), not 4.1.
    - **#22:** the ceremony frames have no crowd and no stem rosettes. The board uses the hop (2c). A re-take with the crowd is optional, after #19.
28. **Playtest 154: Tests 1-3 and 5-8 PASS, Test 4 FAIL (two HIGH), 2026-10-17. Fix round 3 takes:**
    - **#1 (HIGH), walkers skate and sink.** The walk track plays over a full-weight Idle at the same Core priority. FairFolk loads the walk at AnimationPriority.Movement (clones and adopted rigs alike), or fades Idle to weight 0 while walking. Proved in play: soles within 0.05 while walking, and foot slide at the walk-alone figures (about 0.5 studs/s).
    - **#2 (HIGH), four field legs float across the slab's step.** The legs are X_B1↔X_V4 and X_V2a↔X_V2b, where FieldPath (y 1.0) drops to Terrain (y 0.02). FolkRules interpolates the feet height across the whole leg. The fix is data, not a runtime floor ray:
      - the world-builder adds an edge pair of FolkMarks on each of the two legs: the slab's top edge, and Terrain just beyond it, about 0.5 studs apart;
      - it proves the new legs;
      - the scripter puts them into the chains of rosie, bert, trip_mabel, trip_fern and trip_theo, both ways.
      The step between an edge pair is a curb step, exempt from the soles clause.
    - **Report 155 #19 (MEDIUM):** the host's and keeper's lines must never be covered by their own badge at any distance within its reach. Player bubbles stay unchanged. The scripter chooses and proves the way.
    - **Report 155 #20 (LOW):** the tend's WaterSplash bursts where a player can see it on any size of giant: at the near rim toward the TendAnchor, or above the top. This covers both Season.prizeTended and GrowerBeds.tended.
    - **#3:** the subject-rule allowance for Fern's home legs is restated as 5.3 studs (her first leg measures 5.23). No change.
    - **#4:** the server holds 13 scripts, not 16 (Main plus 12 services). Every mention of "16" in this document means those 13.
    - **#5:** Folk.SitAnimationId stays for a later S6 (Drop 5 may take it), with no reader in 4.1.
    - **#6:** SeasonalDecor and CameraPoint are tooling tags with no runtime reader.
    - **Then:** the mirror and gate, a focused re-review, and a focused playtest re-check: Test 4's soles and the new legs, Test 5's host line.
29. **The edge marks (report 159) accepted, 2026-10-17.** The Game Master checked them in Edit:
    - FolkMark 83 (16 on Terrain), no duplicate MarkId: Walk 58, Gather 7, Home 4, Stop 9, Tend 5.
    - The four marks:
      - X_B1e on BedWalk at (94.83, 1.00, -150.99);
      - X_B1t on Terrain at (95.12, 0.02, -152.03);
      - X_V2ae on FieldPath at (93.99, 1.00, -85.00);
      - X_V2at on Terrain at (95.02, 0.02, -85.00).
    - Every MarkId Content names exists.
    - Map 827, Hub 199, FairNpc 6, one SpawnLocation.
    - Lighting 16.5 / 2.2; SeasonParked 14 (the pre-opening dressing).
    - Every costume-hat handle has CanCollide false. No Dev* attribute.
    - The d41-90 round trip is EQUAL to world/d4-1-baseline.json (4,190 entries), run twice.

    Rulings:
    - **The curb step is about 1 stud, not about 0.5 (159 #24, kept).** Table 2's BODY test (a 2 x 5 x 2 block lifted above the higher end of a leg) fails a leg that ends on Terrain within 1.0 stud of a 1-stud step face. So the t marks stand 1.03 and 1.02 studs beyond the face, and every leg is proved in the open and Halloween dressings. A crossing takes 0.29 s at the stroll speed.
    - **159 #23 (LOW) accepted under decision 28.** The legs X_B1e↔X_B1t and X_V2ae↔X_V2at are the curb step, exempt from the soles clause. There is no runtime floor ray. The playtest re-check samples the soles on every other leg. FolkRules' own poses over the five new chains put 0 poses beyond 0.05 off the curb steps.
    - **The chains.** The scripter pastes 159 section 6's chains into Content.FolkRoutes: rosie 31 steps, bert 40, trip_fern 47, trip_theo 49, trip_mabel 57. family, rosie_away, bert_away and board stay unchanged.
30. **Fix round 3 (report 160) accepted and mirrored, 2026-10-17.** The Game Master checked it in Edit:
    - Studio holds 53 scripts, djb2 sum 109,237,313,534, equal to the scripter's gated copy.
    - Exactly five scripts changed from 8c33996, each at its reported bytes and djb2: FairFolk, FairLife, GrowerBeds, Season and Content. Balance and every server script are unchanged.
    - mirror-gate on the game folder PASSED with 0 findings (reports/v2/gate-d41-fix3.json); schema v3 63511b45536c0867.
    - Captures in reports/v2/160-scripter-captures/. They are internal: they show Aiden's account name.
      - 01: the host's winners line, clear of her badge. She looks see-through because the camera's occlusion fades a part between the camera and the player's avatar; this is a framing artefact, not a bug.
      - 02: the tend splash at the own Gold Prize's near rim.
      - 03: the keeper's line with the badge aside.

    What 160 delivered:
    - **154 #1, the walk:** the walk plays at AnimationPriority.Movement over a Core Idle. Steady walking soles are -0.041..+0.035 in play, and the slide equals the walk-alone figure.
    - **155 #19, the badge:** while the speaker's bubble shows, the speaker's FolkBadge is disabled until BubbleDuration + 0.5 s. Player bubbles are unchanged. In play, 0 frames showed the badge over a showing line, for KeeperHello, HostBest and HostWinners.
    - **155 #20, the splash:** the splash bursts on the soil at the giant's near rim, toward the TendAnchor. Proved on small and Gold giants and on the own Gold Prize.
    - **154 #2, the chains:** report 159's chains are pasted. All nine routes compile at 5.00 studs/s with 159's slacks. 0 poses are beyond 0.05 off the curb steps, and in play the step legs read within 0.05.

    Rulings:
    - **160 #1, a walker's Wave is invisible under the Movement walk, but still spends WaveGapSeconds (6 s, fair-wide) and WaveRepeatSeconds.** Fix 3b removes the walker branch's wave() call in FairFolk.notice(). Walkers greet with the S5 head glance only; standing people keep their waves. This amends B4's "a walker waves at a player ahead". Report 160b proves it in play.
    - **160 #2 accepted:** the walk's 0.2-s crossfade dips the soles to about -0.15 for a moment at each start and stop, about 1% of walking frames. A shorter fade would snap. The soles clause applies to steady walking.
    - **160 #3 and #4 are information only.**

    **Then:** fix 3b; its mirror and gate; the focused re-review (161) over 8c33996 to fix 3b; and the playtest re-check (162).
31. **Fix 3b (report 160b) accepted and mirrored, 2026-10-17.**
    - **The check:** FairFolk alone changed: 1863 lines, 66,226 bytes, djb2 4,186,694,650.
      - notice()'s walker branch no longer calls wave(); it keeps glanceHead. The other hunks are comments.
      - Studio holds 53 scripts with a djb2 sum of 113,279,419,100, equal to the gated copy.
      - mirror-gate passed with 0 findings (reports/v2/gate-d41-fix3b.json).
    - **The proof in play:** a walker turned its head (52.8° and 61.6°) with no Wave started on any walking person, and a standing person's Wave played 1.9 s after a walker noticed the player.
    - **160b #1 goes to fix 3c.** A tap on a walker (the TalkButton or a world tap) with no line to give played FolkTalk's Wave, which the Movement walk hides. FairFolk.turnToward also drops the Asked turn for a walker. So the player's "Say hello" got no visible answer.
      - Fix 3c makes a walker answer every tap with its head: the S5 glance toward the player while it answers.
      - An explicit tap bypasses GlanceRepeatSeconds, and no Wave ever plays on a walking person.
      - Standing people are unchanged: the Asked turn, then a line or the Wave.
      - Only FairFolk and FolkTalk change, proved in play.
32. **Fix 3c (report 160c) accepted and mirrored, 2026-10-17.** The Game Master checked it in Edit and read the diff.
    - **Scripts:**
      - FairFolk is 1911 lines, 68,261 bytes, djb2 735,780,735;
      - FolkTalk is 573 lines, 22,414 bytes, djb2 1,726,931,828;
      - Studio holds 53 scripts with a djb2 sum of 110,374,718,578, equal to the gated copy;
      - mirror-gate passed with 0 findings (reports/v2/gate-d41-fix3c.json).
    - **What changed:**
      - A walker that the player asks answers with its head: turnToward gives answerHead for the answer's seconds, past GlanceRepeatSeconds.
      - FairFolk.play plays no emote on a walker.
      - FolkTalk offers and tap-targets a person only when FairFolk.canAnswer holds: always for a standing person, and for a walker only while its head can turn to the player.
    - **Proved in play:**
      - with no line, the head turned (40-43°) and no Wave played;
      - with a line due, the card showed with the head turned for all of it (40 of 40 samples);
      - the tap overrode GlanceRepeatSeconds;
      - a standing person made its Asked turn and gave its line;
      - a walker walking away was not offered.
    - **The edge is accepted.** A walker walking away is passed by like a person out of reach: no "Say hello", and a world tap on its back reaches what is behind it (review 153 #1's rule, 160c #2). A visible "Say hello" never does nothing.
    - **160c #1 goes to the review's fix round as GM-1.** A standing person's own notice replaces its Asked turn, because Asked and Glance share rank 1. So a person the player asked turns away about 3 s before its line ends. The Asked turn must hold for its line; the reviewer gives the exact code.
33. **Re-review 161 (fix round 3 at e7ea24e): NEEDS FIXES, 2026-10-17.** The tally is 0 CRITICAL, 0 HIGH, 1 MEDIUM and 2 LOW. Everything else in 160, 160b and 160c is VERIFIED CORRECT, including:
    - the walk at Movement, with no other priority changed;
    - the badge always coming back;
    - the splash points;
    - the five chains, equal to 159 section 6 mark for mark;
    - FolkTalk's canAnswer keeping review 153 #1's rule;
    - kid safety, with the server byte-identical.

    Fix round 4 takes all three, with the reviewer's replacement code as written:
    - **#1 (MEDIUM, GM-1).** In TURN_RANK, Asked now outranks Glance: Glance 1, Asked 2, Watch 3, Gather 4. notice()'s guard then skips the whole notice while an Asked turn runs: no Glance turn, no notice Wave, no LastNotice and no sayNotice. turnToward stamps lastGlanceAt, so no notice re-greets the player right after the answer. Proof in play: a standing speaker that the player taps holds toward the player until its card closes; no second Wave; LastNotice unchanged; no Glance turn within GlanceRepeatSeconds of the tap.
    - **#2 (LOW).** The player's tend cheers a standing grower, chosen from standers(), because a walker's Cheer does not show over its Movement walk.
    - **#3 (LOW, latent).** badgeAside leaves the badge alone when BubbleChatConfiguration.Enabled is false.

    **Then:** the mirror and gate, the reviewer's focused re-check, and the playtest re-check.
34. **Fix round 4 (report 162) accepted and mirrored, 2026-10-17.** The Game Master checked it in Edit and read the diff.
    - **The code:** it is review 161's replacement code line for line:
      - TURN_RANK becomes Glance 1, Asked 2, Watch 3, Gather 4;
      - turnToward stamps lastGlanceAt;
      - onPrize picks from standers();
      - badgeAside returns when bubble chat is disabled.
    - **The numbers:**
      - FairFolk: 1918 lines, 68,868 bytes, djb2 1,962,200,430;
      - FairLife: 1088 lines, 39,159 bytes, djb2 3,712,515,447;
      - Studio: 53 scripts, djb2 sum 114,485,225,669, equal to the gated copy;
      - mirror-gate passed with 0 findings (reports/v2/gate-d41-fix4.json).
    - **Proved in play:**
      - Bert held toward the player for his whole line and turned back at +6.3 s, against about +3 s before;
      - no second Wave played;
      - LastNotice was unchanged through the turn;
      - his next notice came only at +20.6 s;
      - a walker's tap still turned its head;
      - the gathering's turn still won over Asked.
    - **Then:** the reviewer's focused re-check (163) and the playtest re-check (164) run at the same time. The reviewer only reads in Edit.
35. **Re-check 163: PASS, 0 issues, 2026-10-17.** All of 4.1's code (M1-M5, S1-S5 and fix rounds 1-4) has passed review at 726ae45. The reviewer:
    - applied review 161's replacement text to e7ea24e itself and got 726ae45's FairFolk and FairLife byte for byte, with no other hunk;
    - confirmed that the per-kind turn table holds in the final text;
    - accepted report 162's play proof as covering review 161's "Not confirmed" list.

    Still not exercised in play:
    - a landing's Watch over a running Asked turn, which is ranked above it, as before;
    - 161 #2's tend while a rota grower walks;
    - a touch tap (the playtester's Test 5).

    The playtest re-check (164) is running.
36. **Playtest re-check 164: PASS, 2026-10-17.**
    - **What passed:** every re-run test at 726ae45. Test 3 is unchanged since 154, so the structural test stands at 8 of 8.
      - Test 4: the routes (132 legs, 0 outside the proved tables, the four old legs unused); the bodies at the four new marks; the soles in real play:
        - steady walking -0.041..+0.035;
        - the live slide equal to the walk-alone figures;
        - every non-curb step leg within 0.05;
        - the curb steps 0.25-0.27 s.
      - Test 5:
        - the host's and keeper's lines are never under their badge, which returns after +15.5 s;
        - tap to chat behaves as decisions 31-34 say;
        - taps past far people still reach the stall and a plot.
      - The splash is at the rim on small and Gold giants, for growers and for the player.
      - Test 6: the configs are clean, and all nine routes compile at 5.00 studs/s.
      - Test 7 scene (b): parts 91 / 205, Walking 1, Animated 4, emitters 43 / 60, server Heartbeat 0.37 ms.
      - Test 8: clean boots, and the cap drill ends the moment 0.357 s after the leave.
    - **Captures** are in reports/v2/164-recheck-captures/. They are internal: the own-tend frames show Aiden's account name.

    Rulings:
    - **164 #1 (LOW) goes to fix round 5.** On the player's own tend, the WaterSplash sits on the TendAnchor bearing at the near rim, the line where the player stands, so the avatar hides it from the default camera. Frames gold-own-tend/own_* and small-own-tend/own_* show the leaves, the "+N LBS" float and the banner, but no water.
      - The fix: Season.splashPoint, used for the own tend only, moves the burst about 2 studs sideways along the rim, perpendicular to the TendAnchor bearing, still on the soil at the rim. That completes 155 #20's "where a player sees it" for the game's daily action.
      - GrowerBeds stays unchanged; its tends show plainly, because the player stands elsewhere.
      - The proof: a default-camera frame of the player's own tend on a small and a Gold giant with the water visible. Then the reviewer's focused re-check.
    - **164 #2 (LOW) is accepted.** On X_V2a > X_V2ae the lead foot hangs over the slab's lip for 0.36 s before the curb step. That is how a person steps off a kerb. Moving X_V2ae back would sink the feet into the slab on the curb leg.
    - **164 #3 (LOW) is accepted.** It is Studio only: SeasonClockOffset exists only through the DevSeasonClock attribute. A dev-clock boot that draws the real date's programme is repeated once, and the walkthrough briefs say so.
    - **A process note.** Two of the playtester's lock and seed chunks lacked the place assert line. They wrote only ServerStorage attributes and removed them again. Every write chunk carries the assert.
37. **Fix round 5 (report 165) accepted and mirrored, 2026-10-17. The rule as built replaces decision 36's "about 2 studs, pick a side".**
    - **The check:**
      - Season alone changed: 815 lines, 30,943 bytes, djb2 3,877,900,880. GrowerBeds is byte-identical.
      - Studio holds 53 scripts with a djb2 sum of 115,539,164,118, equal to the gated copy.
      - mirror-gate passed with 0 findings (reports/v2/gate-d41-fix5.json).
      - The Game Master read the diff, including the right-vector sign: the player's right facing the giant, which is −X at Bed1.
    - **The rule:** on the player's own tend, Season.splashPoint puts the WaterSplash on the soil at the giant's rim:
      - 2 studs across the TendAnchor's bearing, on the camera's side first, then the other side;
      - stepping 1 stud further out on both sides while a ray from the camera to it meets the player's own character;
      - at most 6 studs across, beyond the radius on a small giant, still on the bed's soil;
      - never inside the body.
      - It uses 10 rays at most per own tend, filtered to the own character. There are no Balance keys, only four named module constants.
    - **Why it departs from decision 36:**
      - with Aiden's wide avatar, the 2-stud spot is hidden from straight behind on both small and Gold giants (frames 00a and 00b);
      - after the decision-29 camera turn from the player's left, a fixed right-hand spot is hidden 4 of 4 times.
    - **Proved in play on the final build,** with the water visible beside the avatar in every frame:
      - frame 03: a small giant, camera straight behind, 6 studs right;
      - frame 04: a Gold giant, straight behind, 4 studs right, on the rim;
      - frame 05: a Gold giant after a turn from the left, 2 studs left.
      - Frames are in reports/v2/165-scripter-captures/. They are internal: they show Aiden's account name.
    - **165 #2 (LOW) is cosmetic and not this fix's.** After the turn from the left, a bed beam's hanging lantern covers part of the avatar's head. The fresh-eyes pass judges it; no change.
    - **Then:** the reviewer's focused re-check (166), then the walkthroughs.
38. **Re-check 166: PASS, 0 issues, 2026-10-17.** All of 4.1's code (M1-M5, S1-S5, fix rounds 1-5) has passed review at 6dea240.
    - **What the reviewer confirmed:**
      - the right-vector sign: −X at Beds 1-3 and +X at Beds 4-6;
      - the camera-side choice before and after Trail.faceToward's turn, worked through for decision 29's own case;
      - the step-out bound: at most 10 rays, then the fallback;
      - the splash is never inside the body;
      - it stays on the soil on all six Prize beds, for radii 1.5 to 10 (worst margin 2.20 studs);
      - the nil paths;
      - the cost: per own tend only.
    - **Not confirmed:**
      - a small giant after a turn (worked out at 23°);
      - an avatar wider than about ±19° of screen after a turn, which is cosmetic;
      - occluders other than the own character, which decision 37 leaves outside the rule.
    - **Next:**
      - the 4.1 walkthrough (167) runs;
      - Drop 4's walkthrough re-run (168) follows it, now that the tend code is final;
      - then blind play (169) and fresh eyes.
39. **4.1's walkthrough (report 167): Level completed: yes, 2026-10-17, on the release candidate 6dea240.**
    - **The win signals:**
      - at the field: Giants 5 and Grower_rosie 2520/7, with Rosie's sign as the table says;
      - at ContestEndsAt − 50: Gathered 5. The watcher stamped 4 → 5 at −80/−79, unbroken until +14 s;
      - each gathered person stood on its mark, with feet at y 1.00;
      - LastCheer "Podium" at ContestEndsAt + 1.80 s;
      - the player's own weigh (1,015 lbs, place 1) was in that round;
      - Gathered 0 at +30 and Walking 4 at +40;
      - the server honesty check, twice: 1 player, no ClientFx and PrizeRace1UserId 0.
    - **Clean:** no bug, no game-script warning, no fallback.
    - **Captures:** reports/v2/167-player-captures/; 03 and 04 viewed by the Game Master.

    The notes, ruled:
    - **#1, the capture kit.** The display is now 1920x1080 and the Studio window 1936x1048. The PrintWindow kit (d4-62, d41-114, d41-128) refuses the window, and copies with the size check relaxed returned stale frames. screen_capture rendered the live client 6 of 6 times. Later briefs use screen_capture in play; the kit stays as it is.
    - **#2, the programme.** It leaves about 3 s after start_stop_play returns, so the computer-player could not eye it or click Skip. Report 154 proved Skip (Space and clicks) and the cap drill, and the programme frames are in reports/v2/142 and 152. Accepted.
    - **#5, a tender notices only while Near and on screen.** The walkthrough's step 6 now reads "navigate within 12 studs of that grower and face her".
    - **#6, the join.** A returning player joins at their patch, which is Drop 3's design. The walkthrough's spawn line covers new players only.
    - **#7, the gift.** The gift page opened by about τ 60, not at the join. It opens after the arrival, and the amendment "claim the gift and close the Satchel before step 6" held. Accepted.
    - **#4, the dev-clock race.** 1 of 4 boots drew the real date (164 #3, decision 36). The walkthrough boot drew "lantern" correctly.
    - **Notes #3 and #8** are information only.
40. **Drop 4's walkthrough re-run (report 168): Level completed: yes, 2026-10-17, on 6dea240.**
    - **The result:**
      - Drop 4's season loop played end to end by real input, with report 122's exact values (200 + 50 + 220 = 470 lbs, PrizeTendDays 2);
      - 4.1's programme left by itself both times (ClosedBy Ready, 3.2-4.1 s);
      - the walking people never blocked a navigation or the Prize bubble;
      - 0 stuck rounds, against 122's 15;
      - 122 #3 (the Prize bubble under an open Satchel) no longer reproduces;
      - the console was clean.
    - **168 #1 (MEDIUM) goes to fix round 6.** The host's HostSeasonIntro never plays after a new player's second weigh-in when that weigh is a best (HostBest), about half of new players.
      - **The cause,** read by the Game Master in the mirror: Season.checkIntro sets _introDone, then FairLife.greetAt walks the host to the gate, plays her Wave and calls FairLife.say. tryLine drops a non-priority line inside Npc.LineGapSeconds (6 s) of the host's last line, and HostBest was said 3-5 s earlier. So the host greets in silence, and "once a session" never retries.
      - **This is not a 4.1 regression.** WeighIn's HostBest, FairLife.tryLine's gap and Season's intro are all unchanged since 913f539. The bug is live in v361, and it matters most from the season's opening on Fri 23 Oct.
      - **The fix is client-only, in Season and FairLife as needed:** the intro becomes due only when the host can speak, or it is marked done only once its line is accepted. The proof: a second weigh-in that is a best, then idle at the patch, gives Host LastLineKey "HostSeasonIntro"; a second weigh-in that is not a best still does.
    - **The notes:**
      - Skip could not be clicked in time (as 167);
      - the Gift satchel opened 1.21 s after TutorialStep 6 (122: 0.60 s);
      - the Prize goal now reads "Plant your free Prize Pumpkin" (decision 27's copy).
    - **Captures:** reports/v2/168-player-captures/. They are internal: they show Aiden's account name.
41. **Fix round 6 (report 169) accepted and mirrored, 2026-10-17.** The Game Master checked it in Edit and read the diff.
    - **The check:**
      - Season alone changed: 823 lines, 31,485 bytes, djb2 2,762,649,743. FairLife is unchanged.
      - Studio holds 53 game scripts with a djb2 sum of 114,423,912,981, with AgentHelpers counted apart. That equals the gated copy.
      - mirror-gate passed with 0 findings (reports/v2/gate-d41-fix6.json).
    - **The fix:** introDue() also waits until `os.clock() − FairLife.lastLineAt() ≥ Npc.LineGapSeconds`, so the greet always speaks. The scripter chose option (a); option (b) would have changed greetAt for HostWelcome and HostWelcomeBack too.
      - The host-or-keeper read is safe. It can only delay the intro, by up to 6 s after a keeper line, and _introDone is not set while it waits.
    - **The proof in play:**
      - before the fix (session B0): the intro came due 3.33 s after HostBest, and the host waved at the gate in silence;
      - after the fix, with a best: HostSeasonIntro came 6.28 s and 6.63 s after HostBest, in the same frame as her Wave, at the HostMark;
      - with a weigh that is not a best: HostSeasonIntro came 3.41 s after the weigh.
      - Frames are in reports/v2/169-scripter-captures/, with no account name.
    - **169 #1 (LOW) is buglist #78's symptom, which stays open.** The intro's bubble stacks under HostBest's, because the bubble lasts 15 s against the 6-s gap. Both are readable, and the intro is the newest and lowest. Waiting for the bubble to clear would widen the window in which the player walks off. That is the owners' call, not 4.1's.
    - **169 #2 (LOW) is accepted.** A narrow window remains: if the HUD covers the host's head at the gate, the line waits up to 4 s, and another host line could replace it. This was not seen in three fixed runs.
    - **Then:** the reviewer's focused re-check (170), blind play (171), and the fresh-eyes frames (172) and judge (173).
42. **Re-check 170: PASS, 0 issues, 2026-10-17.** All of 4.1's code (M1-M5, S1-S5, fix rounds 1-6) has passed review at a95dda4. The reviewer confirmed:
    - the new check's units: os.clock against os.clock, and -math.huge before any line;
    - that it reads the same Balance.Npc.LineGapSeconds (6 s) that tryLine drops on, not FolkTalk's 25 s;
    - that the host-or-keeper read can only delay the intro;
    - that _introDone is still set only in checkIntro;
    - that A1's 40-stud rule, HostWelcome, HostWelcomeBack and the opening line are untouched;
    - that no starvation is possible.
    Only 169 #2's narrow window can still silence a greet. That needs the HUD over the host's head and a server shout or a new weigh line inside 4 s. It is accepted in decision 41.

    The reviewer's staging note stands: ServerStorage.AgentHelpers is removed before the release (the clean-up).

    **Next:** blind play (171) runs, set up by the Game Master: the lock, DevSeasonClock 1792772400 and a fresh profile.
43. **Blind play (report 171, with the Game Master's read-out): PASS, 2026-10-17, on a95dda4.** The setup was a fresh profile on opening day (DevSeasonClock 1792772400) with real input, run for 30 rounds.
    - **The pass:**
      - the programme left by itself: ClosedBy Ready, 4.0 s, FirstRow "eveningnow";
      - the host's HostWelcome was said. Its order against "Done" fell before the recorder could see it, and report 154 proved it;
      - Drop 3's gates were found through the world: TutorialStep 6 at 534.5 s and PumpkinsSold 1 at 121.4 s.
    - **Informational:**
      - walkers were noticed, up to 6 walking;
      - the gathering and the cheer were seen at the player's own first weigh-in;
      - "None looked like a real player";
      - "It did not feel like an advert";
      - no wave, notice or folk line came in 994 s. The player never stood in a standing person's glance once lines were allowed, and walkers greet with a head glance only (decision 30);
      - the field's giants were not visited.
    - **None of the seven issues is a 4.1 regression.** 4.1 adds no collidable part and no prompt. They go to the buglist for a later round, at LOW:
      - #2 "E PLANT" with no E is #75: the prompt's part was off screen while the bubble was clamped;
      - #4 is #65;
      - #7 is #73;
      - new: #85 (the stall from its west side), #86 (the notch at Patch 1's north-east corner), #87 (the cart chip's label) and #88 (the Golden Hour reason line).
    - **Next:** the fresh-eyes frames (172) and their judge (173), then the board and clean-up.
44. **Fresh eyes (frames 172, judge 173): PASS, 2026-10-17, on a95dda4.** The judge saw only the 14 frames and passed every verdict item:
    - the main loop and the next goal stay clear (A, B no);
    - the fair feels populated on a solo server, with people "doing something that fits the place" (E yes);
    - the growers read as characters, with names, roles, their own lines and their own signed beds (F);
    - nobody looks like a real player (G no);
    - the programme tells what is on and "sells nothing", not an advert (H);
    - no gambling or pressure (I no);
    - D's "empty field" is gone: other people's giants grow in their beds, and Rosie tends hers.

    The notes, ruled:
    - **C, the HUD over people's names and speech on a phone, goes to buglist #89 (MEDIUM, a follow-up, not a 4.1 blocker).** The lines were readable in 6, 9 and 11. FolkTalk and FairLife defer a line by the speaker's head, not by its card, so the card can still sit under the coin pill and the goal chip. Its owners are the experience-designer, the ui-designer and the luau-scripter. The host's covered welcome and call (3, 7) are the older #22 and #33 class.
    - **Image 8 has "no visible moment".** This is a capture timing: the capture run read LastCheer "Record" until about +2.2 s and "Podium" after, and its +2.5 s frame shows the first confetti. Report 167 timed the Podium cheer at +1.8 s.
    - **New LOW items:**
      - #90: "Fair evenings - Next: First Frost, 9:07 AM" reads as an evening in the morning;
      - #91: late in the season the goal chip does not say the finale is near.
      - The unlabelled cart meter (#87), Golden Hour (#88) and the PLANT bubble over the bag button (#15) were seen again.
    - **The coin jumps between frames** are the test's seeds.

    **Next:** the release board, published before the clean-up and the preflight.
45. **The release clean-up and preflight (reports/v2/preflight-d41.txt), 2026-10-17: the build is ready for Aiden's Alt+P.**
    - **The clean-up:** scripts/Uninstall.luau removed ServerStorage.AgentHelpers (GameStateBridge, AgentControl), behind the place assert and a DevPlayLock check.
    - **The preflight (read-only):**
      - Edit, not running; no AgentHelpers and no DevHooks;
      - ServerStorage holds SeasonParked (14, the pre-opening dressing) and Templates. Drop4Stage, an empty shell, was deleted by report 140's finalization;
      - Workspace holds Camera, Map and Terrain;
      - Layout Drop4, Status Open, Gate present and GateOpen absent;
      - Map 827 parts with 9 invisible colliders; PrizeBed 6 with 0 prompts enabled;
      - no tag under ServerStorage, and no attribute on ReplicatedStorage;
      - ReplicatedFirst holds exactly LoadingBackdrop, LoadingGui and LoadingScreen, and LoadingScreen carries no attribute;
      - Assets.People holds the four templates and their costume hats with 0 tags; LanternFaces 6; Assets.Ui's four pieces;
      - FolkMark 83, FairNpc 6, Hub 199, no ClientFx in Edit;
      - the six rigs' torsos and hat handles do not collide;
      - no stand-in portrait;
      - 7,649 instances scanned: no Dev* or SeasonClockOffset attribute and no TextBox.
    - **The scripts:** EQUAL to the committed mirror at a95dda4 (53 of 53 by path, class, RunContext, Enabled, lines, bytes and djb2; sum 114,423,912,981).
    - **The world:** the d41-90 install's status matches its table (FolkMark worst deviation 0.0000, problems []).
    - **Gates passed:**
      - reviewer: re-check 170;
      - mirror-gate: gate-d41-fix6;
      - playtester: 164;
      - walkthroughs: 167 and 168;
      - blind play: 171;
      - fresh eyes: 173;
      - the preflight.
    - **What waits on Aiden:** his Alt+P in the Studio session by Thu 22 Oct, then "Restart servers for updates". The board says so: claude.ai/artifact/JUXwNC9moKVJ1TkogiZkSc.
    - **After his publish:** published-versions are read, and the published version is verified against a95dda4.
46. **Aiden's own test (2026-10-17, Studio, after the ready message): "The loading screen lasted less than a second and assets were still loading in." This blocks the release, so fix round 7 takes it.** The board (version 3) and HQ say to hold the Alt+P.
    - **The cause,** read in the mirror: LoadingScreen leaves ("Ready") once all three of these hold, and in a warm Studio session all three can be true within a second:
      - game.Loaded has happened;
      - the first-minute preload has counted 17 of 17 items, or Loading.PreloadSeconds (4) has passed;
      - FairClient's ModulesStarted is set, or ClientWaitSeconds (3) has passed.
      Nothing waits for the world's textures and meshes, which keep downloading after Loaded (ContentProvider.RequestQueueSize), and nothing keeps the programme up long enough to be read. The agents' boots measured ShownSeconds 3-4 s with Studio in the background; Aiden saw the programme itself for under a second.
    - **The fix, in LoadingScreen and Balance.Loading:**
      - a minimum programme time, Loading.MinProgrammeSeconds (6, about two lead pictures);
      - the leave also waits for ContentProvider.RequestQueueSize to stay 0 for Loading.QueueQuietSeconds (0.5);
      - the first-minute preload extended to what still pops in at the arrival, as measured.
      The 15-s cap and Skip from 1 s stay as they are.
    - **Then:** the mirror and gate, the reviewer's re-check, a boot check (Test 8 and Skip), the preflight again and the ready message.
47. **Fix round 7 (report 174) accepted and mirrored, 2026-10-17. Aiden confirmed the minimum: "6 seconds is fine, go ahead".**
    - **The check:**
      - LoadingScreen is 1298 lines, 43,399 bytes, djb2 1,668,376,837;
      - Balance is 672 lines, 29,500 bytes, djb2 1,530,408,707;
      - Content is 2282 lines, 80,062 bytes, djb2 1,095,398,073 (three hook names only);
      - Studio holds 53 scripts with a djb2 sum of 112,292,684,349, equal to the gated copy;
      - mirror-gate passed with 0 findings (reports/v2/gate-d41-fix7.json).
      - The Game Master read the code diff.
    - **What changed:**
      - the programme stays at least Loading.MinProgrammeSeconds (6) after it is drawn;
      - the leave also needs RequestQueueSize at 0 for Loading.QueueQuietSeconds (0.5);
      - the fill counts the queue as its last step and reads "Ready" only when every wait is met;
      - the first-minute preload adds the six ReplicatedStorage.Assets folders the arrival clones from (Loading.FirstMinuteAssets), so PreloadTotal goes from 17 to 23.
    - **Proved in play at three dev clocks:**
      - ClosedBy "Ready" at 6.13-6.33 s, with the programme up 6.01-6.02 s;
      - at the leave: the queue at 0 (quiet 1.58-1.85 s), preload 23 of 23 and no tracked content still loading;
      - Skip still immediate; the cap drill 15.007 s;
      - the Loading moment ends 0.33-0.34 s after the leave;
      - HostWelcome comes after "Done";
      - frame 174-scripter-captures/01 at Done + 0.5 s is fully textured.
    - **The investigation:** in this warm Studio nothing visible was still loading at the old leave (3.8-4.5 s). Aiden's sub-second screen is the case where the leave beat the engine's fetches. The minimum time and the queue wait cover it.
    - **174 #1 (MEDIUM) goes to fix 7b.** On a live server RequestQueueSize also counts other players' avatars as they join, so "0 for 0.5 s" may never come and every join would sit until the 15-s cap. The queue rule therefore gives up Loading.QueueWaitMaxSeconds (3) after the preload and client conditions hold, and a hook records "quiet" or "timeout".
    - **174 #2 (LOW, process):** the scripter's session I3 ran 608 s, over the 5-minute limit, under its own lock.
48. **Fix 7b (report 174b) accepted and mirrored, 2026-10-17.** The Game Master checked it in Edit and read the diff.
    - **The scripts:**
      - LoadingScreen: 1319 lines, 44,474 bytes, djb2 4,272,899,361;
      - Balance: 675 lines, 29,696 bytes, djb2 1,598,208,358;
      - Content: 2284 lines, 80,194 bytes, djb2 2,140,972,573;
      - Studio: 53 scripts, djb2 sum 116,010,581,024, equal to the gated copy;
      - mirror-gate: PASSED with 0 findings (reports/v2/gate-d41-fix7b.json).
    - **The change:** loadsMet now returns how the queue's wait ended. It is "quiet" when the queue read 0 for 0.5 s, and "timeout" Loading.QueueWaitMaxSeconds (3) after the preload and client conditions first held. The leave writes it to the LeaveQueueWaited hook.
    - **Proved in play:**
      - a normal boot: "Ready" at 6.13 s, "quiet";
      - a busy-queue drill (the queue at 4-163 and never 0): the fill completed about 3.0 s after the conditions held, and the screen left at 7.20 s, "timeout", LeaveQueue 124, long before the cap;
      - Skip (3.66 s) and the cap (15.007 s) unchanged.
    - **The worst case on a busy server** is about MinProgrammeSeconds or preload-done + 3 s, plus the 0.6-s count beat, within the 15-s cap.
    - **Then:**
      - the reviewer's focused re-check (175) of fix 7 and 7b;
      - an independent playtester boot check (176);
      - the preflight again, and the ready message.
49. **Re-check 175 (fix 7 and 7b, the loading screen): PASS, 0 issues, 2026-10-17, at 450cdb0.** All of 4.1's code, the loading-screen fix included, has passed review. The reviewer confirmed:
    - the 6-s minimum counts from the drawn programme, not the Splash;
    - every term of the leave rule reads a bounded clock (PreloadSeconds, ClientWaitSeconds, QueueWaitMaxSeconds), so completion comes at most about 7 s after Loaded, and the 15-s cap wins whatever happens;
    - Skip, Plain, the dev hooks, the failed-config path and ReducedMotion are unchanged;
    - the six Assets folders preload without a stall;
    - 15 and 1 are still the only literals;
    - kid safety holds.

    **Not confirmed:** a real busy live server, a cold cache like Aiden's, and a slow phone. All three are bounded by the cap, and Aiden's own re-test will show the cold-cache case.

    **The playtester's boot check (176) is running.**
50. **Boot check 176: NEEDS FIXES (1 HIGH), 2026-10-17, at 450cdb0. Aiden picked the remedy: "6 s plus a slow 3-s fade".**
    - **What passed:** every number in the brief.
      - Three boots: ClosedBy "Ready" at 6.07-6.16 s, the programme up 6.02 s, the queue quiet, preload 23 of 23, the fill full and reading "Ready".
      - The Loading moment ends 0.35 s after the leave began, and HostWelcome comes after "Done".
      - Skip, the cap drill (15.021 s) and the busy-queue time-out (7.36 s) all behave.
      - Consoles clean. Studio matches the mirror.
    - **176 #1 (HIGH):** the arrival still fills in for 3.5-6 s after "Done". Frames 176-bootcheck-captures/02-06 show it: the near hedge and fences, the patch pumpkins, the trees and the corn appear after the screen is gone. The scene is complete 10-13 s after the client starts, whether or not the screen is up.
    - **What it is not:** a download. The queue is at 0, every content id reads Success, no instance is added, and memory counters are flat. The map holds 530 UnionOperations, and the Game Master read the Studio settings: Automatic graphics, MeshPartDetailLevel DistanceBased. So this is the engine building and rendering the unions on the client. No script can read it.
    - **Aiden's choice, from the three options offered:** the programme keeps its 6-s minimum, and Balance.Loading.FadeSeconds goes from 0.35 to 3. The backdrop then lifts slowly (Quad In: still mostly opaque for its first half), so most of the build happens behind it.
    - **The cost, accepted:** FairClient's Loading moment ends at "Done", about 3 s later, so the host's welcome comes about 3 s later. The cap path ends by 18 s, inside FairClient's MomentCapSeconds of 20. ReducedMotion keeps an instant leave.
    - **Fix 7c:** the scripter sets the fade and checks input during it (the curtain must not swallow taps for 3 s needlessly). Then:
      - the reviewer's re-check;
      - the playtester's frame series from Leaving to Done + 6 s;
      - the preflight;
      - the ready message.
    - **Follow-up, not 4.1:** the map's 530 unions (573 objects at RenderFidelity Precise) are the cost behind the build time. A later world pass could turn the heavy ones into MeshParts or simpler parts.
51. **Fix 7c (report 174c) accepted and mirrored, 2026-10-17. Studio crashed during it and was reopened by Aiden; the new studio_id is c434c83a-6f50-40f8-93a5-aefc0a7f4dea.**
    - **The check:**
      - LoadingScreen 1335 lines, 45,104 bytes, djb2 3,558,936,368; Balance 677 lines, 29,918 bytes, djb2 398,420,523. Content is unchanged.
      - Studio holds 53 scripts with djb2 sum 114,096,830,196, equal to the gated copy, and the 7c writes survived the crash.
      - mirror-gate PASSED with 0 findings (reports/v2/gate-d41-fix7c.json).
      - The diff is passInput plus FadeSeconds 3.
    - **What it does:**
      - Balance.Loading.FadeSeconds is 3, Aiden's "6 s plus a slow 3-s fade". The easing stays Quad In: the curtain is about 75% opaque at the half, and clear at 3 s.
      - From the start of the leave, every GuiObject in LoadingBackdrop passes input. The authored Active Fill had swallowed HUD and world clicks; the control run K shows it.
      - Proved: Leaving to Done 3.00-3.02 s on every path (Ready, Skip, Cap); the Bag opened during the fade; nothing left over from the programme takes a press; the cap path ends at 18.04 s, inside MomentCapSeconds 20; HostWelcome 0.8-1.4 s after Done.
    - **174c #1, the remaining fill-in, is accepted as the chosen remedy's residual and goes to buglist #92 (LOW).**
      - The near arrival (boardwalk, beds, pumpkins) builds under the thinning curtain.
      - After Done, the far right still fills in: golden trees by +0.9 s, the corn by +1.4 s, two red trees at about +3.4 s. The F2 tile reads 5.30 at +0.4 s and 1.56 at +0.9 s; 176 measured 6.3-14.1 and 2.9-5.9.
      - The one-number lever is a longer FadeSeconds; that is Aiden's call. The ready message says so.
    - **#64 is reopened (MEDIUM, pre-existing since Drop 3, not a 4.1 regression).** After the reopen, all six Hub rigs' UpperTorso and LowerTorso read CanCollide true in Edit, and the scripter read them true on the Server and the Client, at start and 10 s in. The rigs are R15 with a Humanoid. Everything else of the d41-90 install survived the reload, so the engine evidently re-enables a Humanoid rig's torso collision on load. The 4.1 install's Edit-time change cannot hold.
      - A real fix is runtime: for example the client setting the adopted rigs' torsos non-colliding for its own character's physics, or a collision group. That is a later drop.
      - Buglist #64 is corrected: it is not fixed, and it stays as in live.
    - **The crash:** the scripter's window-fronting scripts moved the Studio window to the 1080 x 1920 display just before it.
      - Rule from here on: no window-fronting or resizing scripts while Aiden is at the machine. Use screen_capture one call at a time, because captures batched in one call run in parallel and hang.
      - The scripter's F2-F5 sessions used a StringValue lock instead of the attribute; S onward used the attribute.
    - **174c #5 goes to buglist #93 (LOW).** A quick second tap on the Skip during the fade reaches whatever lies under it: on a phone layout, perhaps a HUD button. That is the HUD working as asked.
    - **Then:**
      - the reviewer's re-check (177) of 7c;
      - the playtester's short boot check (178), with screen_capture only and no window calls;
      - the preflight again;
      - the ready message.
52. **Re-check 177 PASS, boot check 178 PASS and the second preflight EQUAL, 2026-10-17: Drop 4.1 is ready for Aiden's Alt+P.**
    - **Review 177 (reports/v2/177-luau-reviewer-drop4-1-fix7c.md): VERDICT PASS, 0 issues.**
      - passInput runs once, inside leave's pcall. After it, LoadingBackdrop's 36 GuiObjects carry no Active, and LoadingGui (the Skip) is disabled at once.
      - Every waiter on "Done" takes the 3-s fade. FairClient's Loading moment ends on Done. The cap path's Done comes at about 18.05 s, inside MomentCapSeconds 20 with at least 1.95 s to spare. ReducedMotion finishes at once.
      - FadeSeconds has one reader. HARD_CAP_SECONDS 15 and SKIP_AFTER_SECONDS 1 remain the only literals.
      - Not confirmed in play: ReducedMotion's instant leave (a static reading only).
    - **Boot check 178 (reports/v2/178-roblox-playtester-drop4-1-bootcheck2.md): VERDICT PASS, 0 issues.** Tests 1, 2 and 8 ran; Tests 3-7 are unchanged since 164.
      - Four fresh-profile boots, three at Thu 22 Oct 12:00 and one at Thu 29 Oct 12:30:
        - ClosedBy Ready, ProgrammeSeconds 6.007-6.034, LeaveQueueWaited quiet, the preload 23 of 23;
        - Leaving to Done 2.986-2.998 s;
        - the Loading moment ends at Done, and HostWelcome comes 1.15-1.29 s after it.
      - The fade:
        - Quad In over 3 s, the curtain about 72-75% opaque at the half way mark;
        - Bag clicks at +0.98 s and +1.63 s after Leaving opened the Satchel during the fade;
        - from Leaving to Done the Skip's spot held nothing Active; a second Return and a click on the Skip's old spot did nothing.
      - Skip at 1.28 s gives ClosedBy Skip and the same fade (2.991 s).
      - The cap drill gives ClosedBy Cap at 15.03 s and Done at 18.07 s; the moment ended Done after 17.11 s.
      - Console: no game-script warning or error in six sessions, only PlayerData's Memory line and the engine's UIBlox FoundationProvider lines.
      - The captures (178-bootcheck-captures/), both viewed by the GM:
        - mid-fade at +1.63 s: the curtain mostly opaque and the near ground still flat;
        - Done + 0.73 s: the arrival in and textured, and the far right's golden trees and corn still missing (#92).
      - Studio was left in Edit with no Dev* or SeasonClockOffset attribute, no lock, no helpers, and 53 scripts at sum 114,096,830,196. The GM read this back independently.
    - **The second preflight (reports/v2/preflight-d41-2.txt) on c434c83a:**
      - Uninstall.luau found AgentHelpers not present (removed in the first preflight), with DevPlayLock not set.
      - The scripts are EQUAL to the mirror at e925dcb: 53 of 53 by path, class, RunContext, Enabled, lines, bytes and djb2 (sum 114,096,830,196; 1,263,752 bytes; 35,643 lines).
      - The world is as in the first preflight:
        - Map 827, Hub 199; Layout Drop4, Status Open, the gate closed; SeasonParked 14;
        - PrizeBed 6 with 0 prompts on;
        - ReplicatedFirst's three;
        - the People templates and their hats untagged; LanternFaces 6;
        - FolkMark 83 with worst deviation 0.0000; FairNpc 6;
        - TextBox 0; no Dev* or SeasonClockOffset attribute.
      - There is one difference, and it is expected: the six Hub rigs' torsos collide (#64, decision 51), as in live v361.
      - The cached _G.D41Install did not survive the crash. Step 3 therefore ran status() from world/d41-90-install.luau, with its MARKS table and helpers copied verbatim.
    - **The board** went up first as v4 (the fix in and checked, the release check running), then as v5 after the preflight (ready). It shows the two 178 frames, the residual fill-in with the FadeSeconds lever, and #64 as an older item.
    - **The ready message:**
      - Alt+P by Thu 22 Oct, Restart servers for updates, then "published".
      - Then the GM reads the published-versions list (in Aiden's Chrome, with his OK) and checks the published version against the mirror at e925dcb.
53. **LIVE: Aiden published v570 at 2026-10-17 15:35:32 UTC, and it is the reviewed build (releases/release-2026-10-17-drop4-1.md).**
    - **The proof** comes from Creator Hub's published-versions list, read in Aiden's Chrome with his OK ("published, ok to check Chrome"):
      - v570 is the current published version.
      - Its ModuleScript, Script and LocalScript Source chunks are 1,188,840, 15,904 and 59,265 bytes, the mirror at e925dcb exactly. So no AgentHelpers shipped.
      - The method still holds: 913f539 predicts v361's measured sizes.
      - The games API shows 0 playing, 0 visits and no public server, so no restart was needed.
    - **The timing:** v570 went out right after boot check 178's final sweep, about a minute before the board's v4 and before the second preflight. Every Studio call after that sweep was a read, so preflight-d41-2.txt describes v570's state.
    - **Two earlier publishes the same day,** both superseded with 0 visits:
      - v543 (11:17:03 UTC) is the a95dda4 build, published during the first preflight. Its chunk table differs from v570's only in the two script Source chunks.
      - v565 (15:03:19 UTC) was published after Studio's crash and reopen. It carries e925dcb's scripts plus one extra instance whose sizes fit the stale DevPlayLock StringValue. That instance is inert live: no script reads it, and ServerStorage does not replicate. It carried no dev-clock attribute.
    - **Schema:** v3 unchanged. Foreman's schema-snapshot for v570 wrote nothing, because 63511b45536c0867 is already the baseline (stage v361).
    - **The lesson:**
      - A "PASS" line in chat was enough for Aiden's press (v570), as was the first preflight (v543).
      - After a Studio crash he may publish the recovered state (v565). So read published-versions right after any crash.
      - Keep test instances and attributes in Edit only for the play session that needs them, as the attribute-lock protocol does. A crash can freeze whatever is there into his next publish. After a crash, check the reopened place for test leftovers first.

## Drop 4.1.1: the top row yields (buglist #89)

54. **Aiden's request and pick, 2026-10-17, after 4.1 went live as v570.**
    - **The request:** "go ahead with the phone top-bar fix". That is buglist #89 (MEDIUM; fresh eyes 173 C; frames fresh-eyes-d41/03, 05-07, 09 and 11-13). On a phone the HUD's top row (the purse, the goal chip, the round marker and its caption, and the event chip under it on the left) sits where the fair's people show their lines and names:
      - the host's welcome reads only "...tch is yours.", and her call only "...for the next one.";
      - a FolkSay card's tail is hidden, so the speaker cannot be told;
      - name badges are hidden.
    - **The cause:** a line waits only while the speaker's *head* is behind the row (FairLife.headClearAt and hudBottom; FolkTalk's quiet rules), but the card or bubble stands above the head. The host's and keeper's lines are TextChatService bubbles, which the engine draws and no script can move.
    - **Aiden's pick** (AskUserQuestion), "Top row fades (Recommended)": "While a person's line, or the name of the person you're about to talk to, sits under the coin pill or goal chip, that part of the top row fades to faint and comes back when the line ends. Nothing moves, and it works for every line, the host's and keeper's included." The rejected option was moving the lines below the row, which would also have switched the host's and keeper's bubbles to the fair's own cards.
    - **Scope:** client only. No new remote, the server stays byte-identical to 913f539, saves stay schema v3, and nothing touches purchases, ids or prices. Not in scope: #15 (the action bubble on a giant pumpkin rising into the row), #22, #33 and #78, unless the yield covers them for free.
    - **The flow:**
      - experience-designer (build) specifies the yield and writes the handoff (179);
      - luau-scripter wires it;
      - the mirror and the gate;
      - luau-reviewer;
      - roblox-playtester, including phone frames of the four cases (the host's welcome at the gate, the call at the stage, a grower's FolkSay tip, and the talk target's badge) through tools/device-view-v2.luau and crop-device.py;
      - experience-designer (look) on those frames;
      - the board, then the clean-up and preflight, then Aiden's Alt+P.
    - **Rules for every Studio call:**
      - Aiden is at the machine, so no window-fronting, resizing or PrintWindow scripts, including tools/window.ps1 (decision 51);
      - screen_capture one call at a time;
      - the attribute lock, with sessions of 5 minutes or less;
      - no test instance or attribute left in Edit beyond the session that needs it (decision 53).
55. **Handoff 179 accepted (reports/v2/179-experience-designer-drop4-1-1-build.md, 179-experience-handoff-drop4-1-1.md), 2026-10-17.**
    - **The design:**
      - Four units yield on their own, only where a line overlaps them: HudGui.Purse, GoalChip, RoundMarker (with its Caption) and EventChip.
      - They go to Opacity 0.2 with the `leave` token (0.2 s, Quad In) and come back with `settle` (0.35 s, Quad Out) after a 0.6-s clear hold. Nothing moves, and taps are unchanged.
      - **The triggers:**
        - the host's or keeper's engine bubble, by an estimate rule (anchor, text measured with TextService, BubbleMaxWidthPx 330, BubbleWrapPx 258);
        - a FolkSay card, with its tail and the speaker's name plate;
        - the FolkBadge of the Say hello target only.
      - **Beats that win:** the purse's gain beat and the chip's done beat.
      - **Precedence:** an open panel keeps the row solid.
      - **The head rule stays.** R7 makes hudBottom convert each piece by its own ScreenGui's inset, so device-view frames behave like a phone.
      - **Test hooks:** RowYield, RowYieldSpeaker, RowYieldUnits and RowYieldRects.
      - **No GUI structure:** the units are buttons, and a CanvasGroup would break the lookups and clip the caption, the glows and the "+N".
    - **The GM's answers to its five open questions:**
      1. The arrival chip stays faint for the host's bubble's life (15.5 s at most), with no per-line cap.
      2. 330 and 258 as given; the look pass tunes them on real frames.
      3. Balance.RowYield and the four Content.Attributes keys are fine in the shared modules. Every ServerScriptService script stays byte-identical.
      4. R7 is in.
      5. Opacity 0.2.
    - **Added to the scripter's task:** inventory every script writer of a Transparency property on the four units' descendants, and route each through the rest table or prove it untouched, so no two tweens fight over one property.
    - **Studio was not rendering in the designer's session** (Client RenderStepped 0 a second, ViewportSize 1 x 1). The Edit viewport is 1651 x 1153, too tall for tools/device-view-v2.luau (at most 965 px).
      - Window scripts are off limits (decision 51). So two studio_ui asks go to Aiden: maximize the Studio window on his main screen (report 172 had the viewport at 1914 x 793), click once in the 3D view, and leave it uncovered for the phone frames.
      - The look pass then calibrates the bubble estimate on the playtester's frames.
    - **Next:** luau-scripter wires 179 (report 180). Then the mirror and the gate, the reviewer, the playtester with the four cases and the negatives on phone frames, the designer's look, the board, and the clean-up and preflight.
56. **Playtest 182 (reports/v2/182-roblox-playtester-drop4-1-1.md): PARTIAL, NEEDS FIXES, 2026-10-18.**
    - **Passed:**
      - Tests 1-5, 7 and 8. 53 scripts equal the mirror at fc97449; the server is byte-identical; the console has no game-script warning, and "Hud: a yield source failed" never appeared.
      - Case 1, the arrival, on a phone frame in a rendering client, with the device view compensated (below):
        - GoalChip reads "Bubble" / "Host" and Face 0.8, under the host's whole "Welcome to the fair! This patch is yours." (182-phone-frames/case1-arrival-dvc.png, viewed by the GM). The live v570 shows only "...tch is yours." there.
        - The motion fits exactly: leave is Quad In 0.2 s from 2.059 s; the 0.6-s hold runs from the footprint's end at 15.54 s; settle is Quad Out 0.35 s from 16.144 s; Face reads 0 at 16.53 s.
        - The drawn bubble (280 x 30) lies inside the estimate (313 x 61). The estimate's top is about 29 px higher, which is the intended error toward yielding.
    - **Issue #1 (HIGH, harness only, no player impact): R7's premise was inverted.**
      - AbsolutePosition already shares WorldToScreenPoint's space, even for an IgnoreGuiInset ScreenGui. The measurements: GetGuiInset (0, 58); the device frame at Position y 243 with AbsolutePosition y 185; WorldToScreenPoint minus WorldToViewportPoint is −58.
      - So ClientState.guiRect's IgnoreGuiInset branch tests the units 58 px above where tools/device-view-v2.luau draws them. As run, the welcome bubble missed the chip by 7 px.
      - On a device and in normal play, HudGui's IgnoreGuiInset is false, so the branch never runs.
      - Fix round 1 (report 180b): guiRect returns AbsolutePosition unchanged for every ScreenGui; the branch goes; the comments are corrected. Handoff 179 sections 3.0 and 6 carry the wrong premise and are superseded here. The look pass is told so.
    - **Issue #2 (MEDIUM): Studio stopped rendering about 25 minutes in** (19:04 UTC; Edit and Client RenderStepped 0, play viewport 1 x 1). That fits the display's 15-minute idle timeout on AC (decisions.md, 2026-09-27).
      - Cases 2-4 and the negatives (a)-(e) did not run.
      - For the rerun: Aiden clicks once in the 3D view, and the GM runs the established time-boxed display hold, SetThreadExecutionState(ES_CONTINUOUS | ES_SYSTEM_REQUIRED | ES_DISPLAY_REQUIRED) in a background process. It changes no setting, it is not a window script, and the GM stops it when the test ends.
    - **Not settable from the MCP:** ReducedMotion (read-only in the Client). Its snap stays a static-only proof.
57. **Playtest rerun 182b PASSED, 0 issues, at 5c17de9, 2026-10-18.** All of it ran in the unmodified tools/device-view-v2.luau, in a rendering Studio: Aiden clicked the 3D view, and the GM ran the display hold for the test and stopped it after.
    - **Tests 1-8 PASS:** 53 scripts at sum 108,987,993,995; the server byte-identical to e925dcb; no game-script warning in 9 console reads, and "Hud: a yield source failed" never appeared.
    - **The four cases, PASS:**
      - Case 1, the arrival: GoalChip Bubble/Host in 0.039 s, Face 0.8 in 0.231 s, then back about 0.95 s after the footprint. All 17 chip pieces are faint at their exact formula and return to their authored values.
      - Case 2, the call: the purse and the chip are Bubble/Host, and the two-line call reads whole.
      - Case 3: Rosie's and Fern's cards, Card/rosie and Card/fern, with the tail and the name tag showing.
      - Case 4: Fern's badge, Badge/fern. Four tags were drawn over the row, and only the talk target's counted.
    - **The negatives, PASS:**
      - (a) the satchel keeps the row solid;
      - (b) the purse's gain beat holds it full through the count;
      - (c) Bert walking under the row yields nothing;
      - (d) the host at 129 studs yields nothing;
      - (e) a tap on the faint chip still activates it.
      - A camera turn clears the yield 0.6 s after the footprint leaves the row.
    - **The motion:** leave Quad In 0.2 s, hold 0.6 s, settle Quad Out 0.35 s, each to within a frame.
    - **The bubble estimate needs no change:** every drawn bubble lies inside its estimate.
    - **Not covered live:** the Weigh, Quick and Contest holders (their gain beat is proven), and ReducedMotion (a read-only setting).
    - **The GM viewed** case2-call, case3-rosie-card and case4-fern-badge. The host's whole call reads over a faint purse and chip, where live v570 shows "...for the next one."
    - **Next:** experience-designer look 184 on the frames, then the board, the clean-up and preflight, and the ready message.
58. **Look pass 184 (reports/v2/184-experience-designer-drop4-1-1-look.md) accepted: nothing changes for 4.1.1, 2026-10-18.**
    - **What it judged:** five phone frames from 182b, before reading any numbers, against the live v570 frames of the same moments. Every line reads whole, and the card's tail and the speaker's tag show. The faint pieces still read as present (the purse's "2,000" stays legible, and the chip keeps its shape).
    - **Its calls, all kept:**
      - Opacity 0.2. At 0.15 the coin count would be hard to find during a 15-s host line; at 0.25 the ghost words would compete with names in a crowd.
      - BubbleMaxWidthPx 330: HostCall drew exactly 330 px.
      - BubbleWrapPx 258: it errs early, never late.
      - MarginPx 6 and HoldSeconds 0.6.
    - **The punch list, routed:**
      - #1 (MEDIUM), name tags overlapping in a group: buglist #94, later drop.
      - #2 (LOW), the Say hello bubble over the person it greets: buglist #95, later drop.
      - #3 (LOW), the first goal a ghost during the welcome: as designed and accepted (decision 55).
      - #4 (LOW), ghost words crossing tags: no change.
      - #5 (LOW), the bubble estimate unmeasured at desktop size: buglist #96, the next routine pass.
    - **The erratum:** the designer appended one at the end of handoff 179, withdrawing sections 3.0 and 6's inset premise (decision 56). The earlier text is unchanged.
    - Buglist #89 is annotated as fixed in the 4.1.1 build; it moves to FIXED with Aiden's Alt+P.
    - **Next:** the board first, then the clean-up and the preflight, then the ready message.
59. **Drop 4.1.1 is ready for Aiden's Alt+P, 2026-10-18.**
    - **The board** went up first, as v1 (built and tested, the release check running) at https://claude.ai/artifact/MJYDdR8hsufh7A9LStu7Rz, then as v2 after the preflight (ready).
    - **The preflight (reports/v2/preflight-d411.txt):**
      - Uninstall.luau found no AgentHelpers (none was installed for 4.1.1), with DevPlayLock not set.
      - The scripts are EQUAL to the mirror at 5c17de9: 53 of 53 by path, class, RunContext, Enabled, lines, bytes and djb2 (sum 108,987,993,995; 1,295,681 bytes; 36,382 lines).
      - The world is as in Drop 4.1's preflight, with no Dev*, SeasonClockOffset or RowYield attribute and TextBox 0. The torsos collide as live (#64).
    - **The ready message:**
      - Alt+P before Fri 23 Oct 12:00 PM Aiden's time; Restart servers for updates if a server runs; then "published".
      - The GM then reads the published-versions list (in Aiden's Chrome, with his OK) and checks the published version's Source chunks against the mirror at 5c17de9. The predicted sizes are ModuleScript 1,220,189, Script 15,904 and LocalScript 59,845.
60. **LIVE: Aiden published v586 at 2026-10-18 20:06:00 UTC, and it is the reviewed, tested and preflighted build (releases/release-2026-10-18-drop4-1-1.md).**
    - **The proof** comes from published-versions, read in Aiden's Chrome with his OK ("published, ok to check Chrome"):
      - v586 is the current version.
      - Its Source chunks are 1,220,189, 15,904 and 59,845, the mirror at 5c17de9 exactly.
      - Its chunk table equals v570's except those two chunks, so the world is unchanged and no test attribute shipped.
      - The games API shows 0 playing, 1 visit and no server, so no restart was needed.
    - **The timing:** v586 went out right after 182b ended, before the look pass, the board and the preflight. Every Studio call after 182b's sweep was a read, so preflight-d411.txt describes it.
    - **v578 (19:09:42 UTC)** was published 12 s after playtest 182's third session stopped.
      - It carries fc97449's scripts. Its chunk table differs from v586's only in the ModuleScript Source chunk, so it carried no lock and no Dev* attribute.
      - It was the same for players: the R7 branch only ran under the device view.
      - It was live for 56 minutes, and v586 replaced it.
    - **The lesson** (memory updated): Aiden publishes builds in progress to try them live. The attribute-lock protocol, which clears each session's attributes in the next Edit call, kept both publishes clean.
    - **Schema:** v3 unchanged; the baseline stays at v361.
    - Buglist #89 moves to FIXED, live in v586.
