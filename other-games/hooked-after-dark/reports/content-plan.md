# Hooked After Dark — Architecture Document
Cycle: 1 (hooked-after-dark, first planning pass) | Studio: not provided | Report path: T-Interactive/games/hooked-after-dark/reports/content-plan.md
Architecture: none yet, the source is the ground truth (C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-LifeIsRoblox\5ae91305-64b3-43b7-8a0c-012f3701bc3d\scratchpad\had-zip\HookedAfterDark\) | Task: plan the next content for an already-built game as a content roadmap
Task type: B | Genre: fishing +1-power tycoon (already built; continued by the user)
HOOK: When Hook Lake goes black at night, the fish you caught in the dark are the only light there is: hang them up to see deeper, and find out why the monster keeps stealing them.
ORIGINALITY CHECK: PASS
Originality scope: this verdict covers Option A only (recommended). The source as it stands today, and Option B, are RISK. Aiden's theme gate decides which applies.
Originality source: online (rblxdb.com, rowatcher.com, wikipedia.org, guide sites), chart read 2026-11-02
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 1,767 (hard limit 3,000; actual before this cycle: not measured, WorldBuilder estimate 1,356 with the mesh pack, 2,297 with stand-ins)

**Scope note.** This is a roadmap, not a build blueprint. Each milestone gets its own TYPE C document before anyone builds it. Sections that the source already answers point at the source file. All pacing numbers are hand-computed from the formulas, because I have no shell and could not run `test/run.sh`. Treat them as plus or minus 25% until the Milestone 0 bot replaces them.

## Core Concept
You drop a line down a glowing sinkhole, dodge hazards on the climb, and display the catch in an aquarium that earns while you fish. Power rises every second and sets how far you can reach.

The angle is the dark. The source already holds the parts: rod `light`, per-zone `visibility`, the saved night flag `n` on every fish, beacons and night-only fish. Nothing connects them yet, so night is only a hazard window. The plan makes your night catches the shared light source, and that light decides how deep you can survive.

The story twist keeps the monster gentle: Old Mooch steals bags and lights because he is scared of the dark too.

## Originality Check
Chart figures are from rblxdb on 2026-11-02 unless marked.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata (Option A) | Ours differs: place structure |
|---|---|---|---|---|
| Steal a Brainrot (#11, 68,756 playing, 74.3B visits) | Buy or steal meme characters, earn passive income on a base, rebirth | No stealing between players, no conveyor; income comes from fish you dodged for | Today these match closely: rarity ladder including "Brainrot God" and "Secret", mutations, `design/asset_spec.md:6` names it as the style. A replaces all of them | Vertical shaft and spire versus a flat base row. Our plots do echo its per-second income |
| Fish It! (#13, 64,150, 4.8B) | Cast, reel, collect, sell. Guides describe a Fluorescent Rod that boosts glowing fish at night | Dodge climb instead of a reel-only loop; the light is built by the player's collection, not bought as one rod | No shared words beyond "fish" | One 1,300-stud shaft, not an island map |
| Fisch (#15, 62,975, 5.1B) | Reel bar, bestiary, mutations, seas; a "Night of the Fireflies" event | Reel bar exists only at ledge pools. The Index and mutations do echo it; shared night light and server raid do not | Own mutation names under A | Depth is the map, one vertical line |
| My Fishing Brainrots (rowatcher: peak 181K Feb 2026, 222.0M visits, undated snapshot 178 online) | Idle: hatch brainrots that fish, sell, rebirth | Active dive and dodge, no pets or eggs | Today it shares the theme word. A removes it | Plots similar; shaft not |
| Fish a Brainrot (one low-reliability blog, launch Aug 2026; no player counts) | Fish brainrots, place on a plot for cash per second, fuse, rebirth | Closest loop today. No fusion here; depth, light and dodge are ours | Today near-identical in concept. A removes it | Plots similar; shaft not |

Also seen: "Brainrot Fishing +1 per second 3D obby tycoon" on web portals, and "Fishing Brainrot" and "Fish for Brainrots" kits sold on BuiltByBit. I only saw titles and listing summaries for these. The space is crowded enough that kits exist.

Verdict: as built, RISK, because loop plus metadata reads as a trend reskin. With Option A, PASS, because metadata and the night-light loop both separate it. The README's title advice ("+1 Cast Power Every Second", `README.md:191`) would undo part of that, so it is dropped.

### The theme choice (Aiden's gate). This is a design and discovery opinion, not a legal conclusion.

**Option A: differentiated identity, same mechanics (recommended).**
- **What changes:** 7 rarity names, 4 mutation names, 17 fish names and ids, zone 6, the intro, the signs, `asset_spec.md:6`, the store art. `brainrot` appears 14 times across 8 source files. Three fish meshes get remodelled, plus the sunglasses on the trumpet shark.
- **Rarity ladder:** Dull, Flicker, Glow, Bright, Blazing, Starlit, Eclipse.
- **Mutations:** Gilded, Frosted, Moonlit, Prism.
- **Fish:** plain puns, such as Toast Trout, Croissant Carp, Toaster Tuna, Disco Angler, Fridge Flounder, Trumpet Shark, Mooch Pup, The Lake Queen.
- **Story:** a fallen star instead of a brainrot meteor. The junk-fused fish stay; they are the funniest thing in the game and they are ours.
- **What it costs:** roughly one cycle of text and art, one re-render of icon and thumbnails, and the loss of search adjacency to "brainrot". New rarity words also explain themselves less quickly than Common and Rare.
- **Why now:** no save should exist yet, so renaming ids needs no migration. After launch, every rename needs one.

**Option B: stay close to the trend.**
- **What changes:** the Lurker softening and the exploit fixes, which are needed anyway. Everything else can stay.
- **Upside:** instant recognition, and the word draws clicks.
- **Risks:**
  - Roblox states it deprioritizes metadata or place files closely resembling existing games (market snapshot, Recommended For You).
  - The field is crowded, and the closest hit shows how fast it can fall (peak 181K, recent snapshot 178).
  - The trend has decayed: Steal a Brainrot went from a reported 25.8M peak to 68,756 today.
  - Wikipedia records a licensing dispute over one Italian-brainrot character in Steal a Brainrot. If B is chosen, get legal advice; this document does not assess it.

**Recommendation: A.** Fish It! and Fisch each hold about the same players as Steal a Brainrot today, without the word. Fishing is the demand, and brainrot is the crowded part.

**What differs under B:** M1 skips renames and store art and keeps Glow and the softer monster. M2 keeps the Meteor instead of the Star, with the same event. M0, M3 and every pacing number stay the same.

## Content Label
The Roblox documentation lists mild fear-based content under the **Mild** label, not Minimal. Its examples of mild fear include jump scares, creepy-looking NPCs, shrieking and ominous music. It also lists **burping** as crude humour, so the monster never burps.

The current Lurker fits those fear examples and repeats every 25 to 40 seconds at night. So the source likely breaches Minimal, as `README.md:188` itself suggests. The same audience-gate policy says Mild and Minimal reach the same audiences, so a miss costs the label target, not reach. The honest answer is still Aiden's.

**Softer Lurker that keeps the tension: Old Mooch.** The stake stays: your unsold bag, a visible countdown, a dash to safety. The fear goes.

| Today (source) | Proposed | Change type |
|---|---|---|
| Jagged teeth, wet skin, slit eyes (`asset_spec.md:57`, `WorldBuilder:1126-1135`) | Round toothless face, big round eyes with a white highlight, soft teal | Blender script, delete stand-in teeth |
| Snap rise, 0.45 s Back easing (`LurkerService:92`) | Slow bob up, 2 s Sine, visible through the whole warning | `LURKER_RISE_SECONDS` |
| `Roar` sound, shake 6 (`Ambience:152-153`) | Big splash and a low tuba note, shake 1.5 | Sound row, config |
| Red neon ring, red pulses (`LurkerService:36`, `Ambience:140`) | Amber ring, blue ripple, no red pulse | Config colours |
| "RUN!", "TOOK YOUR BAG", "digested", "jaws", tooth icons | "Old Mooch is waking up! Scoot!", "Old Mooch borrowed your bag!" | Text rows |
| Strike every 25-40 s | Every 40-60 s, warning 6 s | Config |
| Strike cannot be dodged during a Drop | Costs 1 heart on the line instead of the bag | Small code |

Fish and decor follow the same rule: no teeth on the Disco Angler, `Bones` decor swapped for `Anchor`, night ambience calm rather than ominous, and the sock lore line ("Smells exactly how you think") rewritten.

**What we will not put in:** blood or realistic violence; fear, jump scares, ominous music; gambling look on rarity or mutation reveals; romance; crude humour including burps; free-form text or drawing (0 TextBox instances in the source today, keep it so); rewarded media feeds.

**PolicyService descriptors:** the source sells no paid random items and has no `PolicyService`. One open question goes to Aiden: Server Luck Boost is paid and multiplies free rolls. If he declares it, gate it through PolicyService, fail closed.

**Title note:** "Hooked After Dark" could read as suggestive for a game aimed at kids. "Hook Lake: After Dark" keeps the idea without that reading. Included in the theme gate.

## Kit Composition
Base: none. The game has its own services, and petsim would replace rather than help. Reused: nothing. Rewritten: nothing. Hazards still honoured from `kit-hazards.md`: only one `ProcessReceipt` (`MonetizationService:145`), audio ids the experience may use.

## Retention Read
**First 10 minutes: strong loop, weak presentation.**
- The tutorial works: a guaranteed Rare within about 20 seconds of reaching the ring, enough to buy the Oak Rod, and a new zone by minute 8.
- It is silent, and it shows stand-in shapes until the mesh pack is rebuilt. Those two will cost more first-minute players than any balance issue.
- The hook is invisible for two-thirds of joins, because only a third of the cycle is night.
- A new player can lose the first bag to a strike while still learning.
- The first raid is winnable only at about 4 taps per second or better. At 3 taps per second a solo player at minute 8 loses.

**First hour: good beats, then a hole, with a hidden economy break.**
- Beats land at minutes 8, 17 and 24 (Rainbow Summit). The Abyss arrives at 38.
- From about 38 to 60 little changes except a slow Mythic drip.
- Coin sinks run out at this point.
- Rebirth becomes possible about 5 minutes before the Core, so a player can reset without seeing it. The Core then offers no event.
- The bot never saw the biggest issue: a solo raid winner has a 25% chance per night of a fish worth 45,000 coins per second. That ends the economy as soon as it lands.

**Day 1-7: real return reasons, but they fade quickly.**
- Offline cash is a good pull.
- Daily and quest coin rewards are fixed amounts: day 7 pays 10,000 coins, about half a second of top income.
- Rebirth 3 takes about 2.3 hours and rebirth 4 about 7, so at 30 minutes a day nothing visibly changes after about day 5.
- Rebirth adds multipliers, not content, and there is no weekly rhythm.

## Retention Design
- First 60 s (bounce): spawn faces the pier and glowing hole; first click drops the line; a guaranteed catch comes up with sound. No night strike hits until 5 catches.
- Visible progress every 30 s: the +N Power popup, the depth readout, the jump height, the next zone distance on the HUD.
- D1 return reason: offline cash on the pad, plus last night's glow still lit on your plot, plus income-scaled daily rewards.
- Weekly live-ops slot: Saturday Full Moon, one row in `Config.MoonEvents` with a long night and a spotlight fish. Saturday is when home traffic peaks.

## Core Loop
1. Pick a depth (chips show unlocked zones). Server checks the index against Power.
2. Drop, fish bites, climb and dodge. Tension. Server holds the hazard list and replays your lane log.
3. Land the fish. Relief and reveal. Server has already rolled it.
4. At night it is a night catch. Display it and your plot glows. Server computes `GlowLight`.
5. Next dive you see hazards sooner, so you can go deeper. Pride and reach.
6. Coins buy rods, slots and lanterns. Server prices come from Config.
7. End of night: the server pulls Old Mooch up together. Shared stakes. Server caps pulls.
8. At the Core, the story reveal unlocks Relight (rebirth), which adds new fish and a new depth.

## Prioritised Roadmap

### Milestone 0: Safe and true (fix-first). Size M.
**The player gets:** a fair game that boots, depth choice, no surprise bag loss, the slots they paid for. No new theme content.

**Depends on:** nothing. It can start before the theme gate.

**Logged exploit fixes, sequenced and not redesigned.** One content choice changes them: chosen depth means the server must store the depth and hazards on the cast, so the fix and the depth chips ship together.

| Logged item | How it lands | Why order matters |
|---|---|---|
| Free drop reroll | `DropStart` reveals the fish, and `CancelCast` is free. Any cancel sets `CastLockUntil` to the time the climb would have ended. Applies to tool unequip and respawn too (both call `cancel`) | Must not punish strikes or raids |
| Client-decided Drop outcome | `DropResult` carries a lane log. Server replays stored hazards and owns hearts | Needs `depth` and `hazards` on `CastState` |
| Auto-Reel bypass | `usedAuto` stops being read. New `Auto_Set` intent stores auto on the server; when on, the outcome is the server's roll only | Same handler rewrite |

Known limit: the hazard list still reaches the client up front, so a cheat client can dodge perfectly. It earns only a normal catch, at normal speed. Accepted as LOW; stream hazards later if deep rewards grow.

**Config rows:** `RAID_GOD_CHANCE`, `RAID_TOP_GOD_CHANCE`, `RAID_HP_BASE`, `LURKER_GRACE_CATCHES`, `AQUARIUM_COLS`, `DROP_LANE_LOG_MAX`, `REEL_MIN_SECONDS`.

**New systems:** none. Small changes to `FishingService`, `RaidService`, `LurkerService`, `WorldBuilder`, `Util`, plus depth chips in `UI`.

**New findings from reading the source:**

```
#1 [CRITICAL]: Raid fish breaks the economy
Location: RaidService:167; Config:255-256
Expected: fish value earned by depth. Actual: a solo player is always top puller, 25% per night for income 30,000 x 1.5 night
Impact: 45,000 coins/s as early as minute 8; all 21.6M of sinks gone in 8 minutes; Core skipped
Fix: luau-scripter — gate by depth (Config rows below), add one bonus roll at the player's own depth

#2 [HIGH]: Pool Reel has the same client-decided shape, and pools can reach Mythics
Location: FishingService:14, :384; Config.Ledges row 7 (species 5)
Expected: the Drop fix closes the route. Actual: exploiters move to the Summit pool (x8 Rainbow); MIN_REEL_TIME 1.2 s beats a perfect 1.75 s
Impact: fixing only the Drop moves the exploit
Fix: luau-scripter — set REEL_MIN_SECONDS to 1.75 and ignore client usedAuto here too

#3 [HIGH]: Never booted in Studio, and streaming could hide the shaft
Location: README.md:5; default.project.json (no Workspace properties)
Expected: Drop shows decor at depth. Actual: untested. If streaming is on, parts near the lure may never replicate, because the character stays on the ring
Impact: an empty shaft on the main loop
Fix: luau-scripter — first Studio boot in M0; set StreamingEnabled false, then measure memory on a phone profile

#4 [MEDIUM]: Bigger Aquarium pays for invisible fish
Location: Formulas:19 (max 20 with pass); WorldBuilder:936-937 (16 pedestals)
Impact: 4 paid slots earn but never render
Fix: luau-scripter — AQUARIUM_COLS = 6 for a 6x4 grid (x spacing 6.8), 24 pedestals

#5 [MEDIUM]: Strikes hit divers who cannot react
Location: LurkerService:97-108; Drop camera is Scriptable
Impact: bag lost with no possible response
Fix: luau-scripter — LURKER_DIVER_HEART_COST = 1, server applies it in the replay

#6 [MEDIUM]: Raid HP counts AFK players, and a loss takes everyone's bag
Location: RaidService:186, :210
Impact: a full server with idle players can lose, including for people who were away
Fix: luau-scripter — count players active in the last 60 s

#7 [LOW]: House-gate gaps
Location: all src
Actual: 0 files have --!strict, no SCHEMA_VERSION, no module named RateLimiter (E5 looks for that name; Util.allow is the limiter). C1's regex (content-lint.mjs:13) does not match Config.GamePasses names, so the zero ids pass unseen
Fix: luau-scripter — add the first three; Game Master decides whether to extend C1 or add content/monetization.json
```

**Test:** forged result refused, then a real catch counts. See the walkthrough; proof is attribute `CaughtTotal` with `DropRejects`.

**Also in M0:** the bot reruns on the live cycle (`STUDIO_FAST_CYCLE = false`) and pulls in raids. Its output replaces the hand numbers below.

### Milestone 1: Lights Out (the hook, identity, sound). Size L.
**The player gets:** the lake really goes dark. Night catches glow in their tanks. Your glow extends how far you see on the climb. Old Mooch replaces the scary Lurker. The game has sound and real fish.

**Depends on:** M0; the theme gate; the mesh rebuild and import gate; sound ids (needs a universe to prove access).

**Config rows (most of it):**
- Rarity names plus a `glow` column; mutation, fish and zone names; `nightVisibility` column on `Zones`; `IntroLines`, `PIER_SIGN`.
- 9 existing `Sounds` rows filled, `Roar` retired, 2 ambient rows added.
- All monster text and timing rows.

**New systems:** one. `GlowService` (about 120 lines) reads displayed night-caught fish, sets attributes, and feeds `light` into `DropStart`. No new remote, because Display is the action. The client tints plots and shaft lights from attributes.

**Test:** catch at night, display, then `GlowLight` rises and the next `DropStart` carries the higher `light`.

### Milestone 2: The Bottom of the Lake (an ending). Size M.
**The player gets:**
- A story moment on first reaching 1,000m: Old Mooch curled around a dim piece of the Star, scared of the dark. He hands over a Mooch Pup.
- Relight (rebirth) unlocks only after that, so nobody resets without seeing the Core.
- Relighting opens a new deepest zone, The Fallen Star, with its own landing moment.
- 6 new fish.

**Depends on:** M1 story text and softer model; M0 replay (new depth runs through it).

**Config rows:** `Zones` row 7; 6 `FishData` rows; rod row Starlight; `CAST_MAX`; `SHAFT_BOTTOM`; rebirth base and growth; Lantern and Abyss Rod prices; `Config.StoryBeats` rows.

**New systems:** one small one. `StoryService` fires `Story_Beat` from rows and stores flags.

| New fish (A names) | Tier | minDist | Income | Night only |
|---|---|---|---|---|
| Kettle Carp | 4 | 1000 | 1,200 | no |
| Lamp Eel | 5 | 1000 | 5,500 | no |
| Jukebox Jelly | 5 | 1000 | 7,000 | yes |
| Buoy Bass | 6 | 1300 | 40,000 | no |
| Moonstone Manta | 6 | 1300 | 60,000 | yes |
| Star Keeper | 7 | 1700 | 500,000 | yes |

**Test:** first drop past 1,000m sets `StoryStep` to 1; Relight is refused before that even with enough Power; `leaderstats.Rebirths` is 1 after.

### Milestone 3: Relight Seasons (rebirth content, sinks, weekly rhythm). Size L, mostly rows.
**The player gets:**
- Every Relight adds a new fish to the Index and changes the shaft's light colour.
- A long lantern ladder hung visibly on their plot.
- Rewards that keep mattering.
- A Saturday Full Moon.

**Depends on:** M2.

**Config rows:** `minRebirth` column on fish and rods (one extra check in `FishData.eligible`); 7 Relight fish; Moonbeam rod; `AQUARIUM_SLOT_PRICES` and bag rows; `PlotLanterns` rows; `coinSeconds` and `powerSeconds` on daily and quest rows; `BEACON_INCOME_SECONDS`; `RebirthColors`; `MoonEvents`.

**New systems:** `Lantern_Buy` handler in `ShopService` (about 25 lines); one moon check in `WorldClock`.

**Test:** buying a lantern raises `LanternsHung`, lowers `leaderstats.Coins` by the row price, and adds a visible part at `Workspace.Map.Plots.Plot<i>.Lantern1`. A new fish is eligible only at `minRebirth`.

## Pacing Table
**Model.**
- Drop cycle = (1 + d/300) + 2.75 x rod biteMult + (2.5 + d/220) + 3 s, plus about 25 s per bag trip.
- Night is 1/3 of live time (360 s day, 180 s night).
- Income comes from `FishData.getOdds` and display of the best catches.
- Raids are won and pay 120 s of income, about +22% coins.
- Assumes Drop-only fishing. The Summit pool (Mythic species, +50% value from mutations) could pull coin milestones 5-10 minutes earlier.

**Check against source:** warning time = (visibility + light) / (d / (2.5 + d/220)). This reproduces the README's bot table: 330m gives 0.46 s (100% landed), 700m gives 0.29 s (63%), 1100m gives 0.23 s (0%), and 1100m with light 22 gives 0.38 s (100%). So about 0.35 s of warning is what a 0.30 s player needs.

### Config changes
| Key | Today | Proposed | Why |
|---|---|---|---|
| `REBIRTH_POWER_BASE` | 50,000 (909m) | 65,000 (1,035m) | First Relight lands inside the Core |
| `REBIRTH_POWER_GROWTH` | 4 | 2.5 | Removes the 254-hour wall |
| Lantern Rod price | 750,000 | 500,000 | Closes the mid-hour hole |
| Abyss Rod price | 15,000,000 | 8,000,000 | Its light is what makes the Core fair |
| New rod: Starlight (`minRebirth` 1) | none | ×64, light 28, luck 2.4, 120M | Post-Core goal, recurring sink |
| New rod: Moonbeam (`minRebirth` 3) | none | ×128, light 34, luck 2.8, 1.5B | Same |
| `CAST_MAX` | 1,300 | 1,800 (199,141 Power) | Room for The Fallen Star |
| `RAID_GOD_CHANCE` / `RAID_TOP_GOD_CHANCE` | 0.08 / 0.25 | 0.01 / 0.03, only at depth 1,000+ | Finding #1 |
| `RAID_HP_BASE` | 500 | 400 | A 3 tap/s solo at minute 8 can now win |

### Time to each milestone, first life, minutes of play
| Milestone | Power | Bot (Studio 75 s cycle, no raids) | Today, live, no raid fish | Today, solo, raid fish at expected 36 min | Proposed |
|---|---|---|---|---|---|
| Oak Rod | | 3.4 | 2.5 | 2.5 | 2.5 |
| Fiberglass Rod | | | 5 | 5 | 5 |
| Twilight Reef, 150m | 1,139 | 8 | 8 | 8 | 8 |
| Carbon Rod | | | 10.5 | 10.5 | 10.5 |
| Midnight Zone, 300m | 5,077 | 17 | 17.4 | 17.4 | 17.4 |
| Lantern Rod | | | 25 | 25 | 22.5 |
| Rainbow Summit jump | 8,287 | | 24 | 24 | 23 |
| The Abyss, 600m | 21,389 | 34 | 38 | 38 | 37 |
| Abyss Rod | | | 54 | 40.5 | 41 |
| First rebirth possible | 50,000 / 65,000 | 54 | 61 | 54 | 62 |
| Core, 1,000m | 60,639 | | 66 | 60 | 59.5 |
| Today's cap, 1,300m | 103,201 | | 89 | 82 | second life |

Solo players who win the fish on the first night (25%) can rebirth at about minute 37 today. The proposal removes that branch.

### Rebirth curve (with Abyss Rod or better, excluding the lucky branch)
| Rebirth # | Today: Power | Today: time | Today: total | Proposed: Power | Proposed: time | Proposed: total |
|---|---|---|---|---|---|---|
| 1 | 50,000 | 1.0 h | 1.0 h | 65,000 | 1.03 h | 1.03 h |
| 2 | 200,000 | 0.87 h | 1.9 h | 162,500 | 0.75 h | 1.8 h |
| 3 | 800,000 | 2.3 h | 4.2 h | 406,250 | 0.77 h | 2.6 h |
| 4 | 3.2M | 6.9 h | 11 h | 1,015,625 | 1.2 h | 3.8 h |
| 5 | 12.8M | 22 h | 33 h | 2,539,063 | 1.75 h | 5.5 h |
| 6 | 51.2M | 74 h | 107 h | 6,347,656 | 2.8 h | 8.3 h |
| 7 | 204.8M | 254 h | 361 h | 15,869,141 | 5.3 h | 13.6 h |
| 8 | 819.2M | 853 h | 1,214 h | 39,672,852 | 11 h | 24.6 h |

Today's times are cost divided by rate, so they slightly flatter it; the proposed times include rod re-buying.

**Calendar under the proposal:**
- At 30 minutes a day: Core on day 2, Relight 7 around day 27, inside the D8-28 window.
- At the median 15 minutes a day: Core on day 4, Relight 7 around day 54.

### Coin sinks
| Sink | Today | Proposed | Resets on rebirth? |
|---|---|---|---|
| Rods | 15,771,600 | 1,628,521,600 | yes (recurring) |
| Bags | 277,750 | 27,777,750 (rows 50 slots at 2.5M, 60 at 25M) | yes |
| Aquarium slots | 5,555,500 | 665,555,500 (rows 60M, 600M; max 20, 24 with pass) | no |
| Plot Lanterns (10 rows: 1M, 4M, 15M, 60M, 250M, 1B, 4B, 15B, 60B, 250B; each +4% income, +2 glow) | none | 330,330,000,000 | no |
| Beacons | 250 flat | max(250, 30 s of income) each | recurring |
| **Total first pass** | **21.6M** | **about 332.7B** | |
| **Time to exhaust** | **21 min at 17K/s; under 1 min with a full tank of tier 6 (400K/s)** | **about 50-55 hours of play** | |

Income assumed for that estimate: 17K/s at hour 1, 85K at 2, 230K at 5, 460K at 8, 1M at 14, 2M from 25.

## Service Architecture
Paths are the source's real ones. The house default `Shared.Config.Balance` is not used here; `ReplicatedStorage.Shared.Config` stays, and moving it is not worth the churn.

```
ServerScriptService.Server.Services
  FishingService  (M0: CastState gains depth, hazards, bumps; replay; lockout)
  RaidService     (M0: reward rows, active-player HP)
  LurkerService   (M0: grace, diver heart; M1: softer)
  WorldBuilder    (M0: 6x4 grid; M2: Layer 7, nest, derived CoreMotes height)
  DataService     (M0: SCHEMA_VERSION)
  ShopService     (M2: Relight check; M3: Lantern_Buy, scaled daily)
  QuestService    (M3: scaled coins)
  WorldClock      (M3: moon row)
  RateLimiter     (M0: new, thin wrapper over Util.allow)
  GlowService     (M1: new)
  StoryService    (M2: new)
ReplicatedStorage.Shared: Config, FishData, Formulas, DropLogic (M0: replay function)
ReplicatedStorage.Remotes: existing, plus Auto_Set, Lantern_Buy, Story_Beat
StarterPlayer.StarterPlayerScripts.Client.Controllers: Drop, Fishing, UI, Ambience, Intro, Raid
Workspace.Map: built at runtime by WorldBuilder
```

### Scripts Detail
**GlowService (ModuleScript) — ServerScriptService.Server.Services.GlowService**
- Purpose: turns displayed night catches into light.
- Key functions: `recompute(player)`, `lightFor(player)`.
- Depends on: DataService, Config.
- Interacts with: AquariumService (after display changes), BeaconService, FishingService (`DropStart.light`).

**StoryService (ModuleScript) — ServerScriptService.Server.Services.StoryService**
- Purpose: fires beats from rows and stores flags.
- Key functions: `onDepthReached(player, depth)`, `canRelight(data)`.
- Depends on: DataService, Config.StoryBeats.
- Interacts with: FishingService, ShopService.

**FishingService — CURRENTLY** trusts `success` and `usedAuto`. **CHANGE** see Data Flow. **READS** `Config.Zones`, new rows. **EDGE CASES** strike during a Drop, respawn mid-climb, tool unequip, tutorial with no hazards.

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Cast (changed) | RemoteEvent | C->S | `depthIndex` integer | Rate limit 0.25 s; integer; 1 to #Zones; `Zones[i].from <= castDistance(power)`; not busy; past `CastLockUntil`; on ring or ledge; bag not full | Server computes depth; stores depth and hazards |
| DropResult (changed) | RemoteEvent | C->S | `token`, lane log of `{t, lane}` | One per token; token match; table; length up to `DROP_LANE_LOG_MAX`; t finite, rising, within climb; lane 1 to 3; time at least 85% of climb for a landing | Server replays, owns hearts, grants or Escaped; bad logs add `DropRejects` |
| Reel (changed) | RemoteEvent | C->S | `token`, `success` | Token and phase; elapsed at least `REEL_MIN_SECONDS`; ignored if auto on | Grant or Escaped |
| CancelCast (changed) | RemoteEvent | C->S | none | Rate limit 0.5 s; active cast | Cancels, sets lockout |
| Auto_Set (new) | RemoteEvent | C->S | `on` boolean | Rate limit 1 s; boolean; pass or rebirth at least 1 | Sets server auto flag and `AutoOn` attribute |
| Rebirth (changed) | RemoteEvent | C->S | none | Existing checks plus `story.coreSeen` | Relight |
| Lantern_Buy (new) | RemoteEvent | C->S | none (always next row) | Rate limit 0.3 s; next row exists; coins at least row price (from Config) | Deduct, hang lantern, recompute glow |
| Story_Beat (new) | RemoteEvent | S->C | | | Beat id; client plays camera and text |

Server -> client attributes: `ReplicatedStorage.LakeGlow`, `ReplicatedStorage.MoonRow`; on Player: `GlowLight`, `StoryStep`, `LanternsHung`, `CaughtTotal`, `DropRejects`, `CastLockUntil`, `LastDropDepth`, `AutoOn`. Each has one writer.

## Config (Balance)
New rows only; changed rows are in the Pacing Table. File: `ReplicatedStorage.Shared.Config`.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| `DROP_LANE_LOG_MAX` | int | 120 | FishingService | Bounds payload |
| `REEL_MIN_SECONDS` | number | 1.75 | FishingService | (1 - 0.3) / 0.4, a perfect reel |
| `AQUARIUM_COLS` | int | 6 | WorldBuilder | 24 pedestals |
| `LURKER_GRACE_CATCHES` | int | 5 | LurkerService | No strike on brand-new players |
| `LURKER_DIVER_HEART_COST` | int | 1 | FishingService | Fair strike during a Drop |
| `LURKER_RISE_SECONDS` | number | 2 | LurkerService | No jump scare |
| `LURKER_INTERVAL_MIN` / `MAX`, `LURKER_WARNING` | number | 40 / 60, 6 | LurkerService | Not repeated scares |
| `RAID_GOD_MIN_DEPTH` | int | 1000 | RaidService | Finding #1 |
| `RAID_BONUS_ROLL_TOP_LUCK` | number | 1.5 | RaidService | Keeps the raid exciting |
| `GLOW_POINTS_PER_LIGHT` | int | 4 | GlowService | 48 points reaches the cap |
| `GLOW_LIGHT_MAX` | int | 12 | GlowService | Bounded |
| `GLOW_SHARE_OTHERS` | number | 0.25 | GlowService | Co-play helps, solo still works |
| `BEACON_GLOW` | int | 1 | GlowService | Beacons feed the same meter |
| `BEACON_INCOME_SECONDS` | int | 30 | BeaconService | Recurring sink |

**Content tables (rows, not systems):**
- `Rarities[n].glow` = 1, 1, 2, 3, 5, 8, 12
- `Zones[n].nightVisibility`: same as day for zones 1-3; 6 less for zones 4-7. Zone 7: `{ name, from = 1300, visibility = 30 }`, decor reused
- `StoryBeats`: `{ id, atDepth, lines, rewardFish }`
- `PlotLanterns`: `{ price, incomePct = 4, glow = 2 }`
- `MoonEvents`: `{ weekday, nightLength, rareBoost, spotlightFish }`; first row Saturday, 300, 1.8
- `RebirthColors`: one colour per Relight
- `FishData.minRebirth`: 7 new rows
- `DailyRewards.coinSeconds` / `powerSeconds`: days 1, 2, 6, 7 pay 60, 120, 300, 900 s of income (old coin amount as the floor); days 4 and 7 pay 300 and 900 s of Power

**Why Glow is the right size, from the warning formula:**
- Core at night (1,035m) with the Lantern Rod: 44 / 143.8 = 0.31 s, hard for a 0.30 s player.
- Add 6 light from glow: 0.35 s, fair.
- At 1,800m with Starlight: 58 / 168.5 = 0.34 s; with full glow 0.41 s.
- Anyone who cannot manage picks a shallower chip. That is the answer to gap 4.

## Player Data
Store: `HAD_PlayerData_v4` (unchanged).

Schema additions: `schema: number = 1`, `story: { coreSeen = false, starSeen = false }`, `lanterns: number = 0`, `bestDepth: number = 0`.

Migration: `reconcile` adds new keys safely. Under Option A, fish ids change only before the first public save; after that they need an id map.

Unsure: I found nothing that shows whether a live save exists. Every product id is 0 and universe creation is still a gate, which suggests not. Aiden confirms under the `universe` entry below. If any save exists, renames need the map first.

## Monetization (design only)
No new products are proposed. README and `Config.PassInfo` prices are the earlier author's drafts, not decisions.

| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| 2x Power, 2x Money, Bigger Aquarium, Bigger Bag, Auto-Reel, VIP | Pass | Ownership check, not a receipt (`MonetizationService:33`) | R$ TBD | none |
| Coin packs, Golden Bait x5, Power Surge | Product | Existing single handler | R$ TBD | none |
| Server Luck Boost | Product | Existing | R$ TBD | Ask Aiden (see below) |
| Bag Rescue | Product | Existing | R$ TBD | Note: paying after the monster took your bag can feel like pressure. The free daily rescue stays |

All prices R$ TBD: pricing gate. All ids stay 0 until he sets them.

## World Layout
Existing world is unchanged and built by `WorldBuilder` at runtime, so `Workspace.Map` exists only in a play session. Playtester must check it through the `Server` datamodel. An Edit-mode check will see an empty map and is not a failure.

Ground plane Y=4; water Y=0; dock top Y=6. Streaming: off, finding #3. Lighting global: `ClockTime` 14 and `Brightness` 2.2 by day; night target is darker but readable on a phone, confirmed by capture.

**Art exception named.** House rule is voxel for every game; this game is built on meshes. A voxel fish at about 40 merged boxes across 192 tank slots is about 7,680 parts, far over any budget. Stand-ins (7 parts each) already push a full server past 3,000. So this game keeps its mesh pack, with the exception on Aiden's theme gate. Voxel asset names therefore do not apply. Sizes below stay on a 1-stud grid.

### Plot grid (M0)  (Workspace.Map.Plots.Plot1..8)
- Position: unchanged | Dimensions: 40x1x30 floor
- Slots: x = -17 to +17, spacing 6.8; z rows unchanged; 24 pedestals
- Part count: +24 each (8 slots x 3)
- Character: your collection on show | Life: fish bob; lights rise at night when you display

### MoochNest (M2)  (Workspace.Map.Shaft.Layer6.MoochNest)
- Position: Vector3(0, -1040, 62) center | Dimensions: 30x12x10 studs, inside the shaft and clear of the lanes at x = -10, 0, +10, z = 84
- Floor / Walls / Accent: #4A5A63 / #2F3E46 / #FFD27A (mesh-pack palette)
- Lighting: PointLight at the center, #FFD27A, range 40, dims during the beat
- Part count: ~44 | Assets: reused `Debris_*`, `Lantern`, `Lurker_Head` (softened); no new meshes
- Connections: passed by every dive at or below 1,040m
- Key objects: `MoochHome` tag `StoryProp`
- Character: a hoard of stolen lights | Life: lanterns flicker; lights up as you pass

### The Fallen Star (M2)  (Workspace.Map.Shaft.Layer7)
- Position: Vector3(0, -1550, 84) center | Dimensions: 56x500x56 studs (shaft; `SHAFT_BOTTOM` -1880)
- Floor / Walls / Accent: #2B2A4C / #1F1E38 / #FFD27A
- Lighting: 3 `LayerLight` as other layers; Star at Vector3(0, -1850, 84), PointLight range 60
- Part count: ~31 | Assets: `Fallen_Star` (the meteor mesh, renamed), `Crystal_Rainbow`
- Connections: continues the shaft from Layer 6 at Y = -1300, same 3 lanes, width 56
- Key objects: `LayerSign`; `CoreMotes` height becomes derived from the Star's Y (`WorldBuilder:513` hard-codes 1300)
- Character: the quiet bottom | Life: motes rise; Star brightens with each Relight

### Plot Lanterns (M3)  (Workspace.Map.Plots.Plot<i>.Lantern1..10)
- On the plot's rear rail, y = 12 above grass, spacing 3.5 | Asset: `Lantern` | Part count: 80 total

### SpawnLocation
`Workspace.Map.SpawnLocation` at Vector3(0, 5, -30). It carries no rotation today, so check with the dot-product test from luau-notes that it faces the pier (+Z) and fix if it does not.

### Tags
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| NightLight | Part | Dock lamps | 10 | none | Existing lamps | WorldBuilder |
| LayerFish | Model | Shaft.Layer1..7 | 21 | FishId: string | Ambient fish | WorldBuilder |
| StoryProp | Model | Shaft.Layer6.MoochNest | 1 | BeatId: string = "core" | Story camera target | WorldBuilder |
| PlotLantern | MeshPart | Plots.Plot<i> | up to 10 per plot | Row: int | Hung lanterns | ShopService |

## UI Brief
All UI is runtime-built in `Controllers/UI`.
- **Scripter wires:** depth chips (`DepthChips` frame, Scale 0.5 x 0.08, bottom center, one button per unlocked zone), glow meter on the power panel, lantern row in the shop, Relight text replacing Rebirth.
- **ui-designer polishes:** chips, meter, Story_Beat captions (keep to a few words, skippable).
- **Fix:** `DropLeft`, `DropRight` and others use `fromOffset` plus `UI.scaled`. Leave them for now, since the layout test covers phones.
- Touch targets at least 44 px. No free-text inputs. Rarity reveals avoid slot-machine styling.

## Signature Moments
1. **Lights Out (M1).** Trigger: dusk. Over 10 s the lake dims, lamps come on, your night fish light up. Aftermath: the HUD shows your `GlowLight`. World: client lighting; scripter: attributes.
2. **The Hoard (M2).** Trigger: first dive past 1,000m. The lure pauses, camera turns to Old Mooch around a flickering light, 8 s, skippable, no danger. Aftermath: Mooch Pup in your bag, Relight unlocked. Builder: nest; scripter: StoryService; ui: captions.
3. **Relight (M2).** Trigger: pressing Relight. Your glow runs down the shaft, the Star pulses for the whole server for 10 s, the shaft changes colour. Aftermath: new fish in the Index and the next depth ahead.

## Build Order
1. Aiden's theme gate can run alongside everything. M0 does not wait for it.
2. M0 server fixes and depth chips, because every later milestone reads the new `CastState`.
3. First Studio boot, part count, streaming and memory check; bot rerun on the live cycle. Replace this document's numbers.
4. After the theme decision: rename, remodel, rebuild the pack, then one Aiden import. Doing this before any rebuild avoids a second import.
5. M1 softened monster, sounds, GlowService. Then the questionnaire ask with the final behaviour to look at.
6. M2, then M3. Batch new meshes so each milestone needs one import.

## Part Budget
Estimate from reading `WorldBuilder`, assuming the mesh pack and a full 8-player server. The first Studio boot replaces it.

| Zone or agent | Parts | Notes |
|---|---|---|
| Dock and ring | 76 | Pier, 24 ring segments, lamps, signs |
| Shaft (6 layers) | 135 | 90 decor, 18 lights, 6 signs, 18 fish, core. Lake and shaft walls are Terrain, 0 parts |
| Waterfall | 36 | 7 ledges, sheet, chunks |
| Scenery | 303 | Trees, bushes, bank, lilies, logs, boat |
| Plaza | 24 | Spawn, stalls, beacons, boards |
| Plots (8) | 432 | 54 each before fish |
| Runtime: tank fish | 128 | 16 per plot |
| Runtime: characters | 128 | 8 R15 |
| Runtime: rods, held fish | 24 | |
| Runtime: bobbers, raid, debris, hazards | 70 | 8, 8, 14, 40 |
| **Actual-estimate today** | **1,356** | |
| M0: pedestals +192, tank fish +64 | 256 | 24 slots per plot |
| M1 | 0 | Lights are not parts |
| M2: nest 44, Layer 7 31 | 75 | |
| M3: lanterns | 80 | |

Total 1,767 of 3,000; reserve 1,233. Under the studio's 5,000 ceiling.

**Stand-ins are not shippable.** With 7-part fish the same full server is about 3,110, over the 3,000 limit. Today's stand-in build is about 2,297. The terrain (about 680 x 1,720 studs plus the shaft) is the likelier phone memory cost, so measure it in M0.

## PLAY-TEST WALKTHROUGH
Run in a Studio play session. Paths for runtime UI come from `scripts/ClientUiQuery.luau`. `DevCommand` is Studio-only and is named here as a transport; report its use.

### Milestone 0
Goal: a forged Drop result is refused, a real one counts, and depth choice works.
Proof: `Players.<name>` attribute `CaughtTotal` expected = value before + 1, and `DropRejects` expected >= 1, within 20 seconds of the last step.
Controls: click or tap to cast with the rod equipped; A/D or arrow keys, or buttons `DropLeft` / `DropRight`, to change lane.
Hazards per zone: `Workspace.Map` ring: Lurker strike at night, avoid by running `DevCommand("day")` first; `Shaft`: hazards, losing a fish here is expected.
Steps:
1. Spawn at `Workspace.Map.SpawnLocation`; expect `leaderstats.Power` rising by 1 per second.
2. Navigate to the ring at Vector3(0, 6, 44); land the tutorial catch; expect `CaughtTotal` = 1.
3. Client `execute_luau`: fire `DevCommand("power")` twice; expect `DepthChips` to show 3 chips.
4. Click the first chip, then cast; expect `LastDropDepth` under 60.
5. During the climb, Client: `Remotes.DropResult:FireServer(token, {})` immediately; expect `DropRejects` >= 1 and `CaughtTotal` unchanged.
6. Cast, then during the bite fire `CancelCast`, then cast at once; expect `CastLockUntil` later than now and no new `DropStart`.
7. After the lock, cast and play the climb; expect `CaughtTotal` + 1.
Abort if: `Workspace.Map` is missing in the Server datamodel, or `[Hooked After Dark] server started WITH FAILURES` appears in the console.

### Milestone 1
Goal: a night catch on display raises your dive light.
Proof: `Players.<name>` attribute `GlowLight` expected >= 1, and `ReplicatedStorage` attribute `LakeGlow` >= 4, within 5 seconds of displaying.
Steps: `DevCommand("night")`; expect `ReplicatedStorage.Phase` = "Night". Catch 4 fish at the ring; open the bag panel and press Display on each; expect the attributes above; capture the plot at `Workspace.Map.Plots.Plot<i>` to confirm visible light. Then `DevCommand("lurker")` near the ring; expect amber ring, no red, and a bag loss only after 6 s.
Abort if: the screen is too dark to read at night in `screen_capture` (and say so if no eye saw it).

### Milestone 2
Goal: the Core story gates Relight.
Proof: `Players.<name>.leaderstats.Rebirths` expected = 1 and attribute `StoryStep` >= 1, within 10 seconds of the last step.
Steps: `DevCommand("power")` until `LastDropDepth` could pass 1,000 (Power at least 65,000). Press `RebirthButton`; expect refusal and `leaderstats.Rebirths` = 0. Drop past 1,000m; expect `StoryStep` = 1 and a Mooch Pup in the bag. Press `RebirthButton`; expect `Rebirths` = 1.
Abort if: the Drop never ends after the beat, or the camera does not return.

### Milestone 3
Goal: lanterns sink coins and show on the plot; a Relight fish appears only when earned.
Proof: attribute `LanternsHung` expected = 1 and `Workspace.Map.Plots.Plot<i>.Lantern1` exists, within 5 seconds.
Steps: grant coins with `DevCommand("coins")` as needed on a test build with the first row lowered, or use `Server` to add coins and report it. Press the shop lantern button; expect `leaderstats.Coins` to drop by the row price. Check `FishData.getOdds` from Server for a `minRebirth` fish at `Rebirths` 0 and 1.
Abort if: coins fall and `LanternsHung` does not rise.

## Risk Areas
- **Never run in Studio:** physics, terrain time, jump, and water are unproven. Mitigation: first step of M0.
- **Darkness on phones:** night could become unreadable. Mitigation: floor brightness, capture checks.
- **Rarity names harder to read:** new players know Common and Rare. Mitigation: colour and a position in the Index; revisit if first-session data disagrees.
- **Glow makes night required:** day players could feel behind. Mitigation: glow is permanent once displayed, and chips always offer a safe depth.
- **Faster rebirth curve inflates income:** 8+ Relights are reached far sooner. Mitigation: lanterns and rods scale; bot and live data tune rows, not systems.
- **Mesh rebuild needs Blender:** Aiden is not at the machine, and the Game Master needs Blender on this PC. Mitigation: check first; the game still runs with stand-ins for tests, not for launch.
- **Sound rights:** Creator Store audio may not be authorized for the experience. Mitigation: test after the universe exists, list verified ids in `content/assets.json` (gate C3).
- **Saves unknown:** see Player Data.
- **Test rig dependency:** `kits/README.md` says this PC had no `luau-compile` installed; `test/run.sh` needs the `luau` CLI too. Mitigation: install or report.

## Mobile Checklist
- [x] every action has a touch path (chips and lantern button are new tap targets; existing ones are in the source)
- [ ] UI Scale-based, 44 px targets (chips new; existing mix uses `UI.scaled` plus Offset, checked by the layout test)
- [x] parts under budget (with the mesh pack; not with stand-ins)

## WAITING ON AIDEN
- { "gate": "genre", "ask": "Choose the theme: A (own identity, recommended) or B (stay close to the brainrot trend), and the title (Hooked After Dark or Hook Lake: After Dark). Blocks M1 art, not M0.", "since": "2026-11-02" }
- { "gate": "genre", "ask": "Approve keeping this game on its Blender mesh pack as an exception to the voxel-for-every-game rule; voxel fish would not fit the part budget.", "since": "2026-11-02" }
- { "gate": "universe", "ask": "Create the game's universe in Studio when M0 is ready, and confirm whether any published version or player save already exists.", "since": "2026-11-02" }
- { "gate": "studio_ui", "ask": "Import the rebuilt mesh pack (Home, Import 3D), once per milestone batch, and turn on Studio API access in Game Settings to test saving.", "since": "2026-11-02" }
- { "gate": "questionnaire", "ask": "After M1, answer the fear question with the softened Old Mooch in front of you; if it still counts as mild fear the label is Mild rather than Minimal.", "since": "2026-11-02" }
- { "gate": "questionnaire", "ask": "Decide whether paid Server Luck Boost, which multiplies free fish rolls, must be declared as a paid random item; if yes it gets a fail-closed PolicyService gate.", "since": "2026-11-02" }
- { "gate": "pricing", "ask": "Set all prices and create ids for 6 passes and 7 products (all ids are 0, all prices R$ TBD; README figures are drafts), and decide whether paid Bag Rescue stays.", "since": "2026-11-02" }
- { "gate": "spending", "ask": "No spending is required for M0-M3 (Blender and free store audio). Paid audio or models, or an ads test toward the 250 highly engaged players needed to reach under-16s, would each need your approval.", "since": "2026-11-02" }
- { "gate": "live_publish", "ask": "Going public stays yours; nothing in this roadmap publishes, and staging needs a Private target named for this game.", "since": "2026-11-02" }

## Sources
- [Live chart, rblxdb](https://rblxdb.com/best-roblox-games)
- [Roblox content maturity documentation](https://create.roblox.com/docs/production/promotion/content-maturity)
- [Steal a Brainrot, Wikipedia](https://en.wikipedia.org/wiki/Steal_a_Brainrot)
- [Is the Brainrot Trend Dying?, RoWatcher](https://rowatcher.com/news/is-the-brainrot-trend-dying-what-ccu-data-from-three-top-games-reveals)
- [My Fishing Brainrots, RoWatcher](https://rowatcher.com/games/8916375040/my-fishing-brainrots)
- [Fish It!, RoWatcher](https://rowatcher.com/games/6701277882)
- [Fish a Brainrot, blog of low reliability](https://findingdulcinea.com/fish-a-brainrot-codes/)
- [Steal a Brainrot rarity lists](https://www.digitalcitizen.life/all-brainrots-in-steal-a-brainrot/) and [mutations guide](https://deltiasgaming.com/?p=301651)
- [Fisch mutations guide](https://dotesports.com/roblox/news/all-mutations-in-fisch-and-what-they-do) and [Night of the Fireflies](https://findingdulcinea.com/fisch-night-of-the-fireflies-event/)
- [Fish It Fluorescent Rod guide](https://www.ofzenandcomputing.com/how-to-get-the-fluorescent-rod-in-fish-it/)
- [Brainrot Fishing +1 per second, portal](https://www.crazygamesonline.com/game/brainrot-fishing-1-per-second-3d-obby-tycoon)
- [Fishing Brainrot kit listing](https://builtbybit.com/resources/fishing-brainrot.98359/) and [Fish for Brainrots kit listing](https://builtbybit.com/resources/fish-for-brainrots.108605/)

ARCHITECTURE COMPLETE
