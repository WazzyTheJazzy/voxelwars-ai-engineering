# Plan: expand Hold Fast's content roadmap

## Context
On 2026-09-28 Aiden adopted seven additions:
- treasure maps
- a bigger hold
- friends in your harbor
- a trophy deck
- regattas
- fishing with a Captain's Log
- ship mascots

They fill the gaps in the current design: playing with friends, reasons to come back tomorrow, long-term goals, and the "tycoon base" half of the core concept.

Cycle 11 (M4 Treasure) is being designed right now in another session. Its workflow `wf_d4ab60d1-bf9` has finished 4 surveys, the architect draft is running, and verifiers and a revise step come next. The design review of this plan found two problems:
- **The bigger hold doesn't fit M4.** `CargoRack.mjs` fills its 12×8 base with six 4-stud slots, so more slots means rebuilding the Sloop. M4 also has at most 6 active chests, so a bigger hold adds little.
- **Too many new actions.** Carry, stow, bank and moor are already four. Maps and digging would make five.

**Aiden's decisions:**
- Maps and digging get their own cycle, cycle 12 "Charts", right after M4 passes the quality gate.
- The bigger hold comes after M5.
- Cycle 11 builds only small forward-compatible hooks now.
- The cycle-11 session does all the work. This session writes the brief and hands it over, so two sessions never edit `state.json` or `architecture.md` at once.

## New milestone order

| # | Milestone | Content | New verb | Depends on |
|---|---|---|---|---|
| 1 | Cycle 11: M4 Treasure | As designed now, plus the hooks in Step A1 | carry, stow, bank | running design |
| 2 | Cycle 12: Charts | ChartBoard map, beacon to the isle, dig spots, bonus chest | dig | M4 quality gate |
| 3 | M5 Open Sea | As designed, plus friends routing as a **hard requirement** | steal, splash | published universe, gate #9 server size |
| 4 | Hold | Rack to 8 slots, then 10 only if the budget allows; doubloons only | (upgrade) | M5 economy |
| 5 | M7 Harbor pride | Regatta personal best, then leaderboard and trophies | race | — |
| 6 | M8 Captain's Log | Log and mascots; fishing only after an Originality re-check against Fish It | fish | Originality re-check |
| — | M6 Cosmetics | Unchanged; runs whenever Aiden's pricing gate #8 lands | — | gate #8 |

## Step A: this session, after approval

### A1. Write the brief
Create `gamemaster/reports/cycle-011/content-expansion-brief.md`. It is the only file this session creates, and it touches no other repo file. It contains four parts.

**1. Decisions, roadmap and avoid list.** Aiden's decisions, the table above, and the avoid list:
- sea monsters
- bigger ship classes
- free building
- ghost ships or night storms
- avatar combat (gate #6)
- eggs or any paid random item

**2. Fold into the running M4 design now.** These go into the architect's revise step. If revise has already run, they become a small lettered patch series before step 3.
- **a. PlayerSchema v2 with generic keyed maps.** Add `dailyClaims = {}` (claim Id → UTC day), `upgrades = {}` (Id → level) and `records = {}` (Id → number).
  - Write an explicit, additive `MIGRATIONS[1]`. A missing migration makes the load return Failed.
  - Strike architecture.md:3053, "Every field through M6 exists in v1".
  - After this, later milestones add Ids, not fields, so they need no further schema bumps. PlayerData reconcile (`PlayerData.luau:225-265`) fills the defaults.
- **b. One daily-claim mechanism.** The fix for the survey's Streak-chest rejoin farm writes `dailyClaims.Streak` at grant time. Charts will later write `dailyClaims.Chart` the same way.
- **c. The DailyCharts row shape** becomes `{DayMod, IsleId, DigSpotId, BonusTypeId}`. This changes Content only.
- **d. Progression Arc and Build Order.** Add one-line entries for Charts, the M5 friends routing, Hold, M7 and M8, in the new order.
- **e. Rack.** It stays at 6 slots. Hold rows will live in their own `Content.HoldUpgrades` table and never in `ownedCosmetics` or `ownedWeapons`.

**3. Design notes for later milestones.** The architect uses these when each milestone's own cycle designs it.
- **Charts**
  - The ChartBoard (an existing 2-part asset, never placed yet) shows today's isle and today's **fixed** chest tier, so nothing looks like a loot box. The bonus chest is a weight-0 TreasureTypes row, like Streak.
  - A take-map prompt gives the map. A new ChartController copies the ShipwrightBeacon pattern (`ShipwrightController.client.luau:205-231`): an Attachment under Terrain at a Config Vector3, with MaxDistance of 1,200 studs or more, because the isle is about 1,100 studs away, beyond `StreamingTargetRadius` 1024.
  - Do not extend the tutorial guide. It only runs during the tutorial and fight, and GuideView is at 189 of 200 locals.
  - The X shows only on the map holder's screen. The dig spots are identical sand mounds on Tier3, off the jetty line and at least 6 studs from ChestSpawns and palms.
  - A dig hold prompt puts the chest straight into the rack through the Streak stow path. The claim is written at grant time. With a full hold, nothing is granted, no claim is written, and a "Hold full, bank first" toast shows.
  - The new writer joins the `PlayerData.update` allowlist (architecture.md:3070).
- **M5 friends routing**
  - A MemoryStore harbor registry maps user Id → access code, with an expiry, checked with `IsFriendsWith`.
  - A party teleports together with `TeleportAsync`, and paid private servers keep friends together.
  - The reviewer is told that MemoryStore is a new store module. The rules currently say PlayerData is the only one.
- **Hold**
  - Stored as `upgrades.Hold` from the `Content.HoldUpgrades` table, which has no productKey column.
  - A lint rule makes sure no Robux product can grant one.
  - It needs a RackBase footprint re-author and costs about ×8 parts at peak. Price it from the M5 economy.
- **M7**
  - CourseService computes the personal best into `records`, and it never feeds a reward (the same rule as shipsSunk, architecture.md:3077).
  - The course re-run path must not break tutorial steps 4 and 8.
  - The leaderboard needs an OrderedDataStore and an amendment to the store rule.
  - Trophies and mascots share **one** Deck loadout slot, for +8 parts at peak.
  - Earned trophies show with a plain progress bar and no locked silhouettes (Content Label, 750).
- **M8**
  - The log lives in `records`.
  - Mascots are earned, never hatched, and never called "pets" or "eggs" in the title or store page.
  - Fishing waits for the Originality re-check. "Bank your treasure" stays the lead line.

**4. Voxel assets to author before each milestone.** Use `T-Interactive/shared-assets/voxel/src/hold-fast/` and check each with `check-specs.mjs`.
- Charts: DigSpot mound, and optionally a map scroll.
- Hold: the CargoRack re-author.
- M7: TrophyShelf, DeckLantern, RenownBanner, and a race ring built from Buoy.
- M8: FishingRod, a fish set, a Parrot, and mascot variants of the Seagull and Crab.

### A2. Hand-off
- Use `ListAgents` to find the busy session running cycle 11 (workflow `wf_d4ab60d1-bf9`).
- `SendMessage` it: point at the brief, ask it to fold section 2 into the current M4 revise step without interrupting the running workflow, and record the rest in its step 7.
- If no live session matches, tell Aiden. The brief sits in the newest `reports/cycle-*` folder, so the next cycle-11 run reads it in step 1.

### A3. No commit here
The cycle-11 session commits the brief in its step 7 with `git add -A`.

## Step B: the cycle-11 session, prompted by the brief
- **Revise step:** fold in section 2 (a–e). The verifiers check the schema v2 migration and the claim-at-grant rule.
- **Step 7 records:**
  - a `decisions.md` entry covering the content expansion, the order, the avoid list, and that Hold is never sold for Robux;
  - `state.json` `next_planned` gets rows for Charts (cycle 12), M5 friends routing, Hold, M7 and M8, replacing the old "M2…M6" sequence row;
  - STUDIO.md "Now" updated.
- **Cycle 12 (Charts)** runs as a normal TYPE C cycle once Aiden says go.

## Verification
- **The hand-off landed.** The brief exists at the path, SendMessage reports it delivered, and the cycle-11 session acknowledges.
- **The design took the hooks.** After cycle 11's design is applied, grep `gamemaster/architecture.md` for:
  - `SCHEMA_VERSION = 2`, `dailyClaims`, `upgrades`, `records` and `MIGRATIONS[1]`;
  - no remaining "Every field through M6 exists in v1";
  - `DigSpotId` in DailyCharts;
  - Charts, Hold, M7 and M8 in the Progression Arc and Build Order.
- **The cycle-11 build passes.**
  - `node T-Interactive/pipeline/foreman.mjs mirror-gate` PASSes, with S2/S3 accepting the v2 bump against the v1 snapshot.
  - The M4 data drills show that a rejoin cannot re-claim the Streak chest.
  - The normal quality gate passes: reviewer PASS, playtester PASS, player "Level completed: yes".
- **The roadmap is recorded.** After step 7, `state.json` `next_planned` and `T-Interactive/docs/decisions.md` carry it.
