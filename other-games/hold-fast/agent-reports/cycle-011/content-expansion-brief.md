# Content expansion brief (Aiden, 2026-09-28)

**From:** the "Gameplay system explanation" session.
**For:** the cycle-11 Game Master.
**What this is:** a planning brief. It changes no code and no Studio state, and nothing in it is a gate.

Aiden adopted seven additions:
- treasure maps
- a bigger hold
- friends in your harbor
- a trophy deck
- regattas
- fishing with a Captain's Log
- ship mascots

They fill the design's thin spots:
- co-play (a Roblox ranking signal, "intentional co-play days")
- reasons to come back tomorrow
- long-term goals
- the "tycoon base" half of the core concept

A design review with measurements changed where two of them land. Aiden then decided the following (AskUserQuestion answers, 2026-09-28):
- **Treasure maps and digging get their own cycle: cycle 12, "Charts",** right after M4 passes the quality gate. They are not in cycle 11. M4 already adds carry, stow, bank and probably moor, so "dig" gets its own milestone and stays that milestone's one new verb (architecture.md:4387).
- **The bigger hold comes after M5.**
  - `CargoRack.mjs` fills its 12×8 base with six 4-stud slots, so 10 slots means a bigger footprint and a Sloop re-author.
  - M4 has one isle, with at most 6 active chests and a 90 s respawn, so extra slots add little there.
  - At M5 more slots also mean more cargo lost per steal or sinking.
- **Cycle 11 takes only the small forward-compatible hooks in section 2,** so that nothing is rebuilt and no second schema bump is needed later.
- **The cycle-11 session does all the repo and design work.** The other session wrote only this file.

## 1. New milestone order

| # | Milestone | Content | New verb | Depends on |
|---|---|---|---|---|
| 1 | Cycle 11: M4 Treasure | As designed now, plus the hooks in section 2 | carry, stow, bank | the running design |
| 2 | Cycle 12: Charts | ChartBoard map, beacon to the isle, dig spots, bonus chest | dig | M4 quality gate |
| 3 | M5 Open Sea | As designed, plus friends routing as a **hard requirement** | steal, splash | published universe; gate #9 (server size) |
| 4 | Hold | Rack to 8 slots, then 10 only if the budget allows; doubloons only, never Robux | (upgrade) | the M5 economy |
| 5 | M7 Harbor pride | Regatta personal best; then a leaderboard and trophies | race | — |
| 6 | M8 Captain's Log | The log and mascots; fishing only after an Originality re-check against Fish It | fish | Originality re-check |
| — | M6 Cosmetics | Unchanged; runs whenever Aiden's pricing gate #8 lands | — | gate #8 |

**Avoid list** (Aiden agreed; record it in decisions.md):

| Idea | Why not |
|---|---|
| Sea monsters, Kraken | Breaks the "no creatures" differentiator (Originality Check, Ship. [AGE OF STEEL]) and "no fear" |
| Bigger ship classes | 8 player ships × 180 already take 1,440 of 2,800 parts, and Aiden chose one template ship |
| Free-form building | Build A Boat overlap |
| Ghost ships, night storms | Breaks "no fear" (Content Label) |
| Avatar combat | Moves the label to Mild; it is gate #6 |
| Eggs or any paid random item | Gambling look, PolicyService, and the Steal An Egg overlap |

## 2. Fold into M4 now

`architect:revise` in wf_d4ab60d1-bf9 had already started (11:40) when this was written. These items become **a small lettered patch series applied after the revise step and before step 3**, reviewed by the usual executability verifier.

- **a. PlayerSchema v2 with generic keyed maps.**
  - Add `dailyClaims = {}` (claim Id → UTC day number), `upgrades = {}` (upgrade Id → level) and `records = {}` (record Id → number).
  - If the revised M4 document already bumps to v2 (for doubloons or the Streak fix), put the three maps into that same v2. Otherwise this is the v2.
  - Write an explicit, additive `MIGRATIONS[1]`, even though reconcile fills defaults. S3 requires it, and a missing `MIGRATIONS[v]` makes the load Failed (architecture.md:2439).
  - Strike architecture.md:3053, "Every field through M6 exists in v1, so later milestones need no migration."
  - After this, later milestones add Ids to these maps, not new fields: `dailyClaims.Chart`, `upgrades.Hold`, `records.BestCourseTenths`, and the log flags.
  - Reconcile must keep unknown keys inside the maps, the way it keeps unknown Ids in `ownedCosmetics` (PlayerData.luau:225-265). Each map's value type is a whole number (reconcile clamps numbers to `max(0, floor(x))`).
  - The S2/S3 baseline (v1 `da333170be26db25`, commit f7d84f7) now guards this bump.
- **b. One daily-claim mechanism.** Whatever fixes the survey's Streak-chest rejoin farm should write `dailyClaims.Streak = utcDay` **at grant time**, inside the same `PlayerData.update` that grants the chest. Charts will later use `dailyClaims.Chart` the same way.
  - Writing at grant time, not at bank time, closes the "dig or grant, drop at sea, rejoin, grant again, a friend picks up the floating loot" loop.
  - With a full hold, nothing is granted, no claim is written, and a toast says "Hold full, bank first".
- **c. The DailyCharts row shape** becomes `{DayMod, IsleId, DigSpotId, BonusTypeId}`. This is a Content-only change; no reader is built in M4.
- **d. Progression Arc and Build Order.** Add one line each for Charts (cycle 12), the M5 friends routing requirement, Hold, M7 and M8, in the order of section 1. Add a note that M6 floats on gate #8.
- **e. Rack.**
  - The rack stays at 6 slots in M4, with no footprint change.
  - Hold rows will later live in their own `Content.HoldUpgrades` table, with no `productKey` column. They are never in `ownedCosmetics`, which M6 grants from Robux, and never in `ownedWeapons`, which M5 CannonTypes read.

## 3. Design notes for later milestones

For the architect when each of these milestones gets its own cycle. These are notes only; they are not specs.

**Charts (cycle 12, TYPE C)**
- **ChartBoard** (voxel asset #15, 2 parts, never placed) goes near HarborSpawn.
  - Its `ChartGui` shows today's isle and today's **fixed** chest tier, with text set only by the server.
  - The bonus chest is a weight-0 `TreasureTypes` row, like Streak. That way nothing reads as a loot box (Content Label, "no gambling look").
- **Take the map** with a prompt at the board. The map is session-only; the claim is what gets saved.
- **Guidance:** a new `ChartController` that copies the ShipwrightBeacon pattern (`ShipwrightController.client.luau:205-231`: an Attachment under Terrain at a Config Vector3; show conditions; delay).
  - MaxDistance must be at least 1,200 studs. The isle is about 1,100 studs from the harbor, beyond `StreamingTargetRadius` 1024, so the dig-spot Part is usually not streamed in and cannot be the adornee.
  - **Do not extend the tutorial guide.** `GuideRules.resolve` runs only during the tutorial and fight chains, and GuideView is at 189 of 200 top-level locals.
- **The X** shows only on the map holder's screen. Place 0 extra marker parts.
  - The dig spots are identical sand mounds on Tier3, along the landing → jetty → IsleStep route.
  - Keep them off the jetty line (x -384..-376) and at least 6 studs from ChestSpawns and palms.
- **Dig** is a hold prompt. The chest goes straight into the rack through the Streak stow path, with no isle carry and so no chest theft on shared servers. The claim is written at grant time.
- The new writer joins the `PlayerData.update` allowlist (architecture.md:3070) and the reviewer's grep.

**M5 friends routing (hard requirement)**
- Today every server is a Harbor with 4 shared berths, so friends currently play together. M5 as designed breaks that:
  - an ungraduated player is sent alone to a solo reserved harbor;
  - following a friend can't reach a reserved server;
  - two new friends get two harbors.
- Suggested design:
  - A MemoryStore harbor registry, user Id → reserved access code with an expiry.
  - An `IsFriendsWith` check when a player follows or joins a friend.
  - `TeleportAsync` of the whole party into one harbor, up to 4 berths.
  - A graduated player can visit a friend's harbor.
  - Paid private servers keep friends together.
- Tell the reviewer that MemoryStore is a new store module; the rules currently say PlayerData is the only one (architecture.md:2389).

**Hold (after M5)**
- `upgrades.Hold`, bought through the `Content.HoldUpgrades` rows with doubloons.
- A content-lint rule so that no Robux product can ever grant one.
- It needs a RackBase footprint re-author. Parts are +2 per extra slot row per ship, ×8 at peak, out of the 254 reserve, unless the held-back HullSides lever (architecture.md:5786-5788) is used.
- Price it from the M5 economy. The first step is 8 slots.

**M7 Harbor pride**
- **Regatta.**
  - CourseService computes the personal best into `records` (in tenths, whole numbers). It never feeds a reward (the shipsSunk rule, architecture.md:3077).
  - The course re-run path must not break tutorial steps 4 and 8 or GuideView's `courseDone`.
  - A leaderboard needs an OrderedDataStore, which means amending the "PlayerData is the only store module" rule with reviewer sign-off.
  - An in-server board means little in solo harbors.
- **Trophies and mascots share ONE `Deck` loadout slot,** for +8 parts at peak, not +16.
  - It uses the existing slot pattern (LoadoutService.applySlot and ShipParts models pivoted in the Sloop frame; no attachments).
  - Earned trophies show with a plain progress bar. There are no locked silhouettes (Content Label, architecture.md:750).

**M8 Captain's Log**
- The log's flags and counters live in `records`.
- Mascots use the Deck slot. They are earned, never hatched, and never "pets" or "eggs" in the title, description or icon.
- Fishing comes only after an Originality re-check against Fish It (85K players). "Bank your treasure" stays the lead line.

## 4. Voxel assets to author before each milestone

Author them with generators in `T-Interactive/shared-assets/voxel/src/hold-fast/` and check each with `check-specs.mjs`.

| Milestone | Assets |
|---|---|
| Charts | DigSpot sand mound; optionally a map scroll |
| Hold | CargoRack re-author (8, then 10 slots) |
| M7 | TrophyShelf, DeckLantern, RenownBanner; a race ring built from Buoy |
| M8 | FishingRod, a fish set, a Parrot, and mascot variants of the Seagull and Crab |

## 5. What the cycle-11 session records in step 7

- **decisions.md:** the content expansion, the order in section 1, the avoid list, and "Hold is never sold for Robux".
- **state.json `next_planned`:**
  - rows for Charts (cycle 12), M5 friends routing, Hold, M7 and M8;
  - replace the old "M2 Fight, M3 Customize, M4 Treasure, M5 Open Sea, M6 Cosmetics" sequence row.
- **STUDIO.md:** "Now".
