=== CYCLE 11 ROUND 2 PATCHES ===
Cycle: 11 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117). I made no Studio call: this run has Read, Grep, Glob and web tools only. | Report path: gamemaster/reports/cycle-011/roblox-architect-r2.md
Architecture: arch_c11.md (the 92 round-1 patches already applied) | Task: M4 Treasure, design round 2 | Task type: C-HYBRID | Genre: naval
Base: `C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/m4design/arch_c11.md`

**How to apply**
- Apply R1 to R187 in order.
- Each FIND is copied verbatim. I checked each one with Grep against arch_c11.md and it occurs exactly once. The file uses LF line endings, has no curly quotes, and none of the FIND lines has trailing whitespace.

**What I checked the findings against**
- `T-Interactive/pipeline/lib/gates/schema-guard.mjs`: lines 40-49 (`hasMigrationFrom`) and 72-107 (S1-S3).
- `gamemaster/releases/.schema-snapshot.json`: v1, hash da333170be26db25.
- In `gamemaster/src-mirror/`:
  - PlayerSchema.luau
  - PlayerData.luau: lines 97, 192-265, 540-625 and 996-1034
  - GuideView.luau: lines 1020-1103, 1245-1314 and 1539-1602
  - BoardingService.luau: lines 248-289
  - ShipwrightController.client.luau: lines 471-613
  - HudController.client.luau: lines 455-520
  - CannonService.luau: lines 134-157
- Agent contracts: roblox-playtester.md:19 and :275, ui-designer.md:53 and :65, luau-scripter.md:253-257.
- Aiden's brief: `gamemaster/reports/cycle-011/content-expansion-brief.md`.

### R1 — Header: economy bullet (brief 2a/2b)
<<<<<<< FIND
- the doubloon economy: values, prices, the save-soon rule, the gift chest and its streak. PlayerSchema is unchanged (v1, byte-identical);
=======
- the doubloon economy: values, prices, the save-soon rule, and the gift chest and its streak (claimed at grant time in `dailyClaims.Streak`). PlayerSchema goes v1 → v2. The change is additive: the maps `dailyClaims`, `upgrades` and `records`, plus `MIGRATIONS[1]`. This follows section 2 of Aiden's content-expansion brief (2026-09-28);
- the brief's forward hooks: the DailyCharts row shape for cycle 12 Charts, the Hold note, and the new milestone order (Progression Arc, Build Order);
>>>>>>> REPLACE

### R2 — Header notes: the schema bump
<<<<<<< FIND
  - leaves PlayerSchema byte-identical (v1). The committed schema snapshot (`gamemaster/releases/.schema-snapshot.json`, v1, hash da333170be26db25, recorded for v105 at f7d84f7) makes S2/S3 live, and they must pass with no bump;
=======
  - bumps PlayerSchema to v2 (brief 2a) with three additive maps and `MIGRATIONS[1]`. The committed schema snapshot (`gamemaster/releases/.schema-snapshot.json`, v1, hash da333170be26db25, recorded for v105 at f7d84f7) makes S2/S3 live, and they must pass with the bump:
    - no S2, because the version moved;
    - no S3, because `MIGRATIONS[1]` exists;
>>>>>>> REPLACE

### R3 — Historical: releasePart note superseded (#51)
<<<<<<< FIND
The new `releasePart` undoes an adopt before any drop, sink, grab or owner-leave.
=======
The new `releasePart` undoes an adopt before any drop, sink, grab or owner-leave. (Superseded by Scripts Detail "M4, treasure", cycle 11: M4 moves no live chest off a rack, and releasePart is built in M5.)
>>>>>>> REPLACE

### R4 — Historical: pickup order superseded (#51)
<<<<<<< FIND
    - Pickup runs `releasePart`, unanchors the Base, then creates `CarryWeld` (hand to Base, parented to Base), all in one frame.
=======
    - (Superseded by Scripts Detail "M4, treasure", cycle 11: the CarryWeld joins the HumanoidRootPart, and M4 has no releasePart.) Pickup runs `releasePart`, unanchors the Base, then creates `CarryWeld` (hand to Base, parented to Base), all in one frame.
>>>>>>> REPLACE

### R5 — Historical: carry hand superseded (#51)
<<<<<<< FIND
    - The carry hand is `RightHand` (R15) or `Right Arm` (R6).
=======
    - The carry hand is `RightHand` (R15) or `Right Arm` (R6). (Superseded in cycle 11: CarryWeld joins the HumanoidRootPart at `Cargo.CarryOffset`.)
>>>>>>> REPLACE

### R6 — Changelog: verifier passes (#21)
<<<<<<< FIND
and two verifier passes were checked against the mirror, the voxel kit, luau-notes, the schema snapshot and the cycle-10 reports.
=======
and one verifier pass (correctness) were checked against the mirror, the voxel kit, luau-notes, the schema snapshot and the cycle-10 reports. Round 2 folded in two things: the executability, economy-data and client-integration verifier findings, and section 2 of Aiden's content-expansion brief (2026-09-28).
>>>>>>> REPLACE

### R7 — Changelog: PlayerSchema v1 → v2 (#24, brief 2a)
<<<<<<< FIND
- PlayerSchema does not change.
=======
- PlayerSchema v1 → v2 (additive): the maps `dailyClaims`, `upgrades` and `records`, plus `MIGRATIONS[1]` (brief 2a).
>>>>>>> REPLACE

### R8 — What a kid gets: the gift is claimed at grant time (brief 2b)
<<<<<<< FIND
- From the next day, a gift chest waits on your ship each time you join, until you bank it.
=======
- From the next day, a gift chest waits on your ship at your first join of each UTC day. It is claimed the moment it lands on your rack, so bank it before you leave.
>>>>>>> REPLACE

### R9 — Decision 4: credit is module-local (#28)
<<<<<<< FIND
   2. `BankService.credit` (one in-memory `PlayerData.update`);
=======
   2. BankService's module-local `credit` (one in-memory `PlayerData.update`; it refuses a bad payout itself);
>>>>>>> REPLACE

### R10 — Decision 6: reconcile-clean drafts only (#27, #28)
<<<<<<< FIND
   - `PlayerData.update` refuses any draft with a non-finite, negative or fractional number.
=======
   - `PlayerData.update` refuses any draft that reconcile would change: a non-finite, negative or fractional number, a missing or wrong-typed field, an unowned loadout, or a bad map entry. `spend` and `credit` also reject a bad amount themselves.
>>>>>>> REPLACE

### R11 — Decision 7: the gift is claimed at grant time (brief 2b, #3, #25, #43)
<<<<<<< FIND
   - After TreasureComplete, each join on a UTC day later than `loginDay` puts a Streak chest (100..250) on your rack.
   - Banking it sets `loginDay` and `loginStreak` in the same update. BankService is their only writer.
   - `loginDay` doubles as the claim day, so the schema does not change.
=======
   - After TreasureComplete, the first join on a UTC day later than `dailyClaims.Streak` puts a Streak chest (100..250) on your rack.
   - The claim is written at grant time (brief 2b). `BankService.grantGift` runs one `PlayerData.update` that sets `dailyClaims.Streak = today`, `loginDay = today` and `loginStreak`. The chest is stowed in the same frame, and only when that update applied.
   - A rejoin the same day gets no second gift. A gift left unbanked at leave is gone, like any cargo.
   - With no free slot, nothing is granted, no claim is written, and the toast reads "Hold full, bank first" (RackFull).
   - BankService is the only writer of `dailyClaims`, `loginDay` and `loginStreak` (grantGift). `credit` writes only doubloons and the stats.
   - Charts (cycle 12) will claim `dailyClaims.Chart` the same way.
>>>>>>> REPLACE

### R12 — Decision 8: Charts go to cycle 12 (brief 2c/2d, #4)
<<<<<<< FIND
8. **Deferred to M5** (M4 has one isle and no voyages): DailyCharts, RenownTiers, TideEvents/Golden Tide, AI-ship cargo,
=======
8. **Deferred** (M4 has one isle and no voyages): DailyCharts to cycle 12 "Charts" (row shape `{DayMod, IsleId, DigSpotId, BonusTypeId}`, brief 2c); to M5: RenownTiers, TideEvents/Golden Tide, AI-ship cargo,
>>>>>>> REPLACE

### R13 — Decision 12: the drills list (#9, #31)
<<<<<<< FIND
    - The Game Master runs drills T1-T11.
=======
    - The Game Master runs drills T0-T14. They include the v1 → v2 migration (T0, T13) and a Newer profile (T14).
    - The luau-scripter runs T0, T1, T3, T6 and T11 in its verification. Those need no AgentControl.
>>>>>>> REPLACE

### R14 — Decisions 13-14: schema v2 and forward hooks (brief 2a, 2c-2e)
<<<<<<< FIND
    - Call 3 is the unseeded M1 + Fight regression, with the moved beacon read.
=======
    - Call 3 is the unseeded M1 + Fight regression, with the moved beacon read.
13. **PlayerSchema v2 (Aiden's brief 2a).**
    - v2 adds three generic keyed maps. Each is `{[string]: number}` with whole values ≥ 0:
      - `dailyClaims = {}` (claim Id → UTC day);
      - `upgrades = {}` (upgrade Id → level);
      - `records = {}` (record Id → number).
    - Later milestones add Ids to these maps, never new fields: `dailyClaims.Chart`, `upgrades.Hold`, `records.BestCourseTenths`, and the log flags.
    - `MIGRATIONS[1]` is explicit and additive. It adds the three maps and carries a v1 `loginDay` into `dailyClaims.Streak`, so a gift already banked today on a v1 build is not granted twice. It deletes and renames nothing.
    - A v1 profile migrates to v2 in the load transform. A v3+ profile stays Newer and is never written.
    - Once v2 profiles exist, a v1 build (a restore to v105) shows them as Newer: read-only (Risk Areas).
    - `Data.StoreName` stays `HoldFastPlayer_v1`. Its suffix is not the schema version, and renaming it would orphan every profile.
14. **Forward hooks (brief 2c-2e).**
    - DailyCharts rows are `{DayMod, IsleId, DigSpotId, BonusTypeId}`. This is the Content spec only: M4 has no table and no reader.
    - The rack stays at 6 slots.
    - Hold rows will live in `Content.HoldUpgrades` (no `productKey`), never in `ownedCosmetics` or `ownedWeapons`.
    - The milestone order is in the Progression Arc.
>>>>>>> REPLACE

### R15 — Retention D1: when the gift is claimed (brief 2b)
<<<<<<< FIND
  - It is claimed only by banking it, so it also teaches the bank decision. If it is not banked, it comes back at your next join that day.
=======
  - It is claimed when it lands on your rack (`dailyClaims.Streak`, brief 2b). Its doubloons count only once you bank it, so it also teaches the bank decision. A rejoin the same day brings no second gift.
>>>>>>> REPLACE

### R16 — Retention D1: the Daily Chart moves to cycle 12 (brief 2d)
<<<<<<< FIND
  - The Daily Chart moves to M5, when there are 3 isles and a ChartBoard to show them.
=======
  - The Daily Chart moves to cycle 12 "Charts" (Aiden's brief, 2026-09-28): a ChartBoard, today's isle and dig spot, and a fixed bonus chest claimed in `dailyClaims.Chart` at grant time.
>>>>>>> REPLACE

### R17 — Service tree: CargoService (#25)
<<<<<<< FIND
sink hold/restore, gift chest; writes Carrying, CargoCount, CargoValue
=======
sink hold/restore, the gift stow (stowGift); writes Carrying, CargoCount, CargoValue
>>>>>>> REPLACE

### R18 — Service tree: BankService (#25)
<<<<<<< FIND
BankPrompt; the only doubloon writer (credit, spend); loginDay/loginStreak; the lid pop
=======
BankPrompt; the only doubloon writer (credit, spend); the gift grant (grantGift: dailyClaims.Streak, loginDay, loginStreak); the lid pop
>>>>>>> REPLACE

### R19 — Main joinData: grantGift (#25)
<<<<<<< FIND
    - After step 5's markReady, and only while `player.Parent == Players`: `safeCall("CargoService.offerGift", CargoService.offerGift, player)`.
=======
    - After step 5's markReady, and only while `player.Parent == Players`: `safeCall("BankService.grantGift", BankService.grantGift, player)`.
      - BankService already requires CargoService, so the grant lives in BankService. CargoService never calls PlayerData.update.
>>>>>>> REPLACE

### R20 — Main DevHooks: op count
<<<<<<< FIND
  - **DevHooks** gains two ops, each of which returns `"no player"` for a bad name:
=======
  - **DevHooks** gains these ops (two in round 1, four more in round 2). Each returns `"no player"` for a bad name:
>>>>>>> REPLACE

### R21 — Main DevHooks: Bank, GiveChest, PopLid, raw Rejoin (#5, #10, #31)
<<<<<<< FIND
    - `"UpdateProbe", playerName, kind`: forwards `PlayerData.dev("UpdateProbe", player, kind)`.
=======
    - `"UpdateProbe", playerName, kind`: forwards `PlayerData.dev("UpdateProbe", player, kind)`.
    - `"Bank", playerName`: the read-only JSON from `BankService.devState(player)`, which is `{ lastBankPops = n }`.
      - n is the number of lid pops the player's last bank wrote. It resets to 0 when a bank starts.
      - This lets a drill read the pop after the fact.
    - `"GiveChest", playerName, typeId, slot`: calls `CargoService.devGive(player, typeId, slot)`.
      - It places one chest of that TreasureTypes row on the player's own ship, at that free slot, through cloneChest and stowInto. `originUserId` is the player and there is no `pickupPos`.
      - It writes no profile.
      - It returns "given", or "refused" for no ship, a Sinking ship, a bad typeId or slot, or a taken slot.
    - `"PopLid", playerName, slot`: calls `BankService.devPopLid(player, slot)`.
      - It makes lidBeat's one C0 write on the rack chest at that slot, without banking, so a screen_capture can judge the open lid. A Rejoin clears the rack.
      - It returns "popped" or "refused".
    - `"Rejoin"` gains a fourth argument, `mode`. With `mode == "raw"`, the seed goes through `PlayerData.dev("SeedRaw", player.UserId, seedJson)` instead of Seed.
    - Like every DevHooks op, these exist only in Studio play sessions.
>>>>>>> REPLACE

### R22 — PlayerSchema: the version line (brief 2a)
<<<<<<< FIND
- Its version line is exactly `local SCHEMA_VERSION = 1`, untyped.
=======
- From cycle 11 its version line is exactly `local SCHEMA_VERSION = 2`, untyped. In v1 it was `local SCHEMA_VERSION = 1`.
>>>>>>> REPLACE

### R23 — PlayerSchema: MIGRATIONS[1] and the migration contract (brief 2a, #22, #26)
<<<<<<< FIND
  - `MIGRATIONS: { [number]: (any) -> any } = {}`. Entry `[v]` turns a v profile into v+1; the table is empty in v1;
=======
  - `MIGRATIONS: { [number]: (any) -> any } = {}`. Entry `[v]` turns a v profile into v+1. The table was empty in v1. From cycle 11 it holds exactly `MIGRATIONS[1]`, written after the declaration:
    ```lua
    MIGRATIONS[1] = function(p: any): any
    	for _, name in { "dailyClaims", "upgrades", "records" } do
    		if type(p[name]) ~= "table" then
    			p[name] = {}
    		end
    	end
    	if p.dailyClaims.Streak == nil and type(p.loginDay) == "number" and p.loginDay == p.loginDay and p.loginDay > 0 then
    		p.dailyClaims.Streak = p.loginDay
    	end
    	return p
    end
    ```
  - **The migration contract:**
    - `MIGRATIONS[v]` takes the deep-copied stored value, mutates it, and always ends with `return p`.
    - It is total: it type-guards every field it reads, so odd stored data never makes it throw. A throw would make that player Failed on every join.
    - It is additive and idempotent: run again on its own output, it changes nothing.
    - It never deletes or renames a v1 field (`loginDay` and `loginStreak` stay), and it never writes the version. Reconcile stamps SCHEMA_VERSION.
    - It follows the transform contract: no yield, no warn, no Instance access.
    - `MIGRATIONS[1] = function` satisfies schema-guard's `hasMigrationFrom(text, 1)`.
  - [v2] DEFAULTS gains `dailyClaims = {}`, `upgrades = {}` and `records = {}`.
  - [v2] `export type Profile` gains `dailyClaims: { [string]: number }`, `upgrades: { [string]: number }` and `records: { [string]: number }`;
>>>>>>> REPLACE

### R24 — PlayerSchema: the edit that goes with the bump (#24)
<<<<<<< FIND
- It is StyLua-formatted (F1 clean) and carries only a one-line header comment before its first schema snapshot. Once a snapshot exists, S2 hashes the whole file. From then on, any edit (comments and formatting included) goes with a SCHEMA_VERSION bump and a MIGRATIONS entry.
=======
- It is StyLua-formatted (F1 clean) and carries only a one-line header comment before its first schema snapshot. Once a snapshot exists, S2 hashes the whole file. From then on, any edit (comments and formatting included) goes with a SCHEMA_VERSION bump and a MIGRATIONS entry.
- The cycle-11 edit is that bump (v1 → v2 with `MIGRATIONS[1]`).
  - `git diff d12aecc -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` shows the version line changed, and everything else is an addition: the three map fields in DEFAULTS and the Profile type, and `MIGRATIONS[1]`. No v1 field is removed, renamed or retyped.
  - The header comment never contains `SCHEMA_VERSION = <digit>`.
>>>>>>> REPLACE

### R25 — PlayerData load: a migration that returns a non-table is Failed (#22, brief 2a loader)
<<<<<<< FIND
a missing `MIGRATIONS[v]` is **Failed** (return nil), so there is never a loop without progress.
=======
a missing `MIGRATIONS[v]` is **Failed** (return nil), so there is never a loop without progress.
  - [cycle 11] A migration that returns anything but a table is **Failed** too, with the reason "migration from v<n> returned <type>" (return nil). A forgotten `return` can therefore never reconcile a v1 player's profile into defaults and write it.
  - The loop at PlayerData.luau:614 becomes `local migrated = migrate(value); if type(migrated) ~= "table" then result.outcome = OUTCOME_FAILED; result.reason = "migration from v" .. tostring(at) .. " returned " .. typeof(migrated); return nil, nil end; value = migrated`.
  - A migration that throws ends as Failed through the UpdateAsync pcall and is never written.
  - From v2, a v1 profile migrates to v2 here. A v3+ profile stays **Newer** and is never written.
>>>>>>> REPLACE

### R26 — PlayerData reconcile: the whole-number maps (brief 2a, #2, #23)
<<<<<<< FIND
  - `ownedCosmetics` and `ownedWeapons` keep every string key whose value is `true`, unknown Ids included, so a renamed row never deletes something paid for later. `receipts` keeps string keys with number values;
=======
  - `ownedCosmetics` and `ownedWeapons` keep every string key whose value is `true`, unknown Ids included, so a renamed row never deletes something paid for later. `receipts` keeps string keys with number values;
  - [cycle 11] `dailyClaims`, `upgrades` and `records` are the `WHOLE_MAP_FIELDS`, declared as `local WHOLE_MAP_FIELDS: { [string]: boolean } = { dailyClaims = true, upgrades = true, records = true }`. They are reconciled like this:
    - every non-empty string key whose value is a finite number is kept, unknown Ids included;
    - each value is clamped to `math.max(0, math.floor(x))`, with one list entry if that changed it;
    - a non-string key, a non-number, NaN or ±inf is dropped, with one list entry;
    - a missing or non-table map becomes `{}`.
  - `reconcileWholeMap(field, value, warnings)` does this. reconcileTable (PlayerData.luau:226-265) calls it through `elseif WHOLE_MAP_FIELDS[key] then result[key] = reconcileWholeMap(field, current, warnings)`, placed before the generic `type(defaultValue) == "table"` branch. That branch would otherwise copy map entries verbatim.
  - `SET_FIELDS` cannot hold these maps, because it keeps only `true` values;
>>>>>>> REPLACE

### R27 — PlayerData update: a draft commits only if reconcile leaves it unchanged (#2, #27, #28)
<<<<<<< FIND
  - **[M4] Before reconcile, it validates the draft.** The top-level `doubloons`, `loginDay` and `loginStreak`, and every number in `stats`, must be finite, whole (`x % 1 == 0`) and at least 0.
    - Otherwise it warns "update refused: <field>", returns false and leaves the profile unchanged.
    - The load-time clamp in reconcile stays, for stored data only. This way a NaN payout never wipes a wallet, an overdraft never becomes a free item, and a negative price never mints doubloons.
=======
  - **[M4, round 2] A draft commits only when reconcile leaves it unchanged.** After the mutator: `local profile, warnings = reconcile(draft); if #warnings > 0 then warn("PlayerData: update refused for " .. player.Name .. ": " .. table.concat(warnings, "; ")); return false end`.
    - When it refuses, the profile is unchanged, nothing is published, and nothing is marked dirty.
    - Every committed profile is already reconcile-clean, so no legitimate writer ever warns. The writers are HullService's +1, the Tutorial booleans, an Equip of an owned row, Buy's grant with its loadout, credit, and grantGift.
    - The rule catches:
      - NaN, negative and fractional numbers;
      - a nil or wrong-typed field (`doubloons = nil` would wipe the wallet to 0, `stats = nil` would end TreasureComplete, and `ownedCosmetics = nil` would wipe purchases);
      - an unowned loadout;
      - a bad map entry.
    - The load-time clamp in reconcile stays, for stored data only. A NaN payout never wipes a wallet, and an overdraft never becomes a free item.
    - `spend` and `credit` also refuse a non-positive or fractional amount themselves (BankService), so a negative price never mints doubloons.
    - `update` still returns true for a committed no-op (a mutator that returned early). A caller that must know whether its mutator applied therefore keeps its own `applied` flag (BankService.spend, grantGift).
>>>>>>> REPLACE

### R28 — Save-soon: the keys it watches (#25, #29)
<<<<<<< FIND
  - **[M4] Save-soon.** When the commit changes `doubloons`, `loginDay`, `loginStreak`, `stats.chestsBanked` or the `ownedCosmetics` key set, it sets
=======
  - **[M4] Save-soon.** When the commit changes `doubloons`, `loginDay`, `loginStreak`, `stats.chestsBanked`, the key set of any `SET_FIELDS` entry (`ownedCosmetics`, `ownedWeapons`), or any key or value in `dailyClaims`, `upgrades` or `records`, it sets
>>>>>>> REPLACE

### R29 — Retry: keep the sooner save stamp (#32)
<<<<<<< FIND
`session.lastSaveAt = os.clock() - Data.AutosaveSeconds + Data.EconomyRetrySeconds`.
=======
`session.lastSaveAt = math.min(session.lastSaveAt, os.clock() - Data.AutosaveSeconds + Data.EconomyRetrySeconds)`. A sooner save-soon stamp, set by a bank during the failed save, is then kept.
>>>>>>> REPLACE

### R30 — Dev Seed: the M4 fields (#19)
<<<<<<< FIND
  - `"Seed", userId, json`: merges `tutorialComplete`, `fightComplete`, `stats.shipsSunk` and `loadout.*` from the JSON into the stored profile
=======
  - `"Seed", userId, json`: merges `tutorialComplete`, `fightComplete`, `stats.shipsSunk` and `loadout.*` from the JSON into the stored profile. [M4] It also merges doubloons, loginDay, loginStreak, ownedCosmetics, stats.chestsBanked/valueBanked/voyagesBanked and the three v2 maps (see PlayerData [M4 changes]). It merges into the stored profile
>>>>>>> REPLACE

### R31 — Dev Session: the M4 fields (#19)
<<<<<<< FIND
  - `"Session", player`: returns `{ state, writable, dirty, outcome, lockId, loadout, tutorialComplete, fightComplete, shipsSunk }` as JSON.
=======
  - `"Session", player`: returns `{ state, writable, dirty, outcome, lockId, loadout, tutorialComplete, fightComplete, shipsSunk }` as JSON. [M4] It adds doubloons, ownedCosmetics, loginDay, loginStreak, chestsBanked, valueBanked, voyagesBanked and dailyClaims (see PlayerData [M4 changes]).
>>>>>>> REPLACE

### R32 — Stow check 9: a nil pickupPos (#34)
<<<<<<< FIND
Ships move only on the server, so a character teleported home with a chest cannot stow it.
=======
Ships move only on the server, so a character teleported home with a chest cannot stow it. An item with `pickupPos == nil` (a gift or a dev chest) is refused here. That is unreachable in M4, where no rack chest can be lifted, but it becomes live with M5 steal and Charts.
>>>>>>> REPLACE

### R33 — Death stow: a nil pickupPos floats (#34)
<<<<<<< FIND
       - the flat distance from HullRoot to `item.pickupPos` is at most `Cargo.MaxStowFromPickupStuds`.
=======
       - `item.pickupPos` is not nil, and the flat distance from HullRoot to it is at most `Cargo.MaxStowFromPickupStuds`. A nil pickupPos floats the chest (step 3) and never throws inside the death handler.
>>>>>>> REPLACE

### R34 — clear(): restore WalkSpeed (#48)
<<<<<<< FIND
  - sets `Carrying = false` while `player.Parent == Players` (a DevHooks Rejoin).
=======
  - sets `Carrying = false` while `player.Parent == Players` (a DevHooks Rejoin);
  - when it dropped a carry, restores the speed: `local h = player.Character and player.Character:FindFirstChildOfClass("Humanoid"); if h and h.Health > 0 then h.WalkSpeed = StarterPlayer.CharacterWalkSpeed end`. A DevHooks Rejoin keeps the character, so later drills walk at 16.
>>>>>>> REPLACE

### R35 — CargoService: offerGift becomes stowGift (brief 2b, #3, #25)
<<<<<<< FIND
- **`offerGift(player)`** (Main's joinData, after markReady) runs only when all of these hold:
  - `PlayerData.canWrite(player)`;
  - the profile has `fightComplete` and `stats.chestsBanked >= 1` (TreasureComplete);
  - `profile.loginDay < PlayerData.today()`;
  - no `Streak` item of theirs exists in any holder;
  - their ship exists, is not Sinking and has a free slot.
=======
- **`stowGift(player, value): boolean`** [round 2] has one caller, BankService.grantGift. CargoService never calls PlayerData.update (brief 2b). It is synchronous and runs in the same frame in which grantGift's update committed:
  - it re-checks that the player's ship exists, is not Sinking and has a free slot, and returns false otherwise. grantGift pre-checked all three in the same frame, so this does not fail in practice;
  - a `Streak` item (ChestCaptain visual, `originUserId` the player, `pickupPos` nil) goes on the lowest free slot through stowInto, and `publishCargo` runs;
  - it writes nothing to the profile and never touches a carry in progress.
- **`freeSlot(ship): number?`** and **`hasStreakItem(player): boolean`** (in any holder) are read-only helpers for grantGift's pre-checks.
>>>>>>> REPLACE

### R36 — CargoService: devGive replaces offerGift's body (#10, #25)
<<<<<<< FIND
  Then:
  - `nextStreak = if profile.loginDay == today - 1 then math.min(profile.loginStreak + 1, Streak.MaxDays) else 1`;
  - `value = math.floor(TreasureTypes.Streak.Value * (1 + (nextStreak - 1) * Streak.DayBonusFactor))`, which gives 100, 125 and so on, up to 250;
  - a `Streak` item (ChestCaptain visual, `originUserId` the player, no pickupPos) goes on the rack through stowInto;
  - `Ui_Notify(GiftChest, nextStreak)` follows after `Streak.GiftToastDelaySeconds`.
  - It writes nothing. The gift is claimed only by banking it. A rejoin before banking offers it again (the old one went with the leave), and nothing is credited twice.
=======
- **`devGive(player, typeId, slot)`** is for the Studio DevHooks "GiveChest" only. It places one chest of that row at that free slot, the same way stowGift does, with no pickupPos and no profile write. It refuses a missing or Sinking ship, an unknown typeId, a slot outside 1..`Cargo.MaxSlots`, or a taken slot.
>>>>>>> REPLACE

### R37 — BankService: what it writes and exports (#25, #28)
<<<<<<< FIND
- **It is the only module that writes `doubloons`.** It also writes `stats.voyagesBanked`, `stats.chestsBanked`, `stats.valueBanked`, `loginDay` and `loginStreak`.
=======
- **It is the only module that writes `doubloons`.** It also writes:
  - `stats.voyagesBanked`, `stats.chestsBanked` and `stats.valueBanked` (credit);
  - `dailyClaims.Streak`, `loginDay` and `loginStreak` (grantGift).
- It exports `spend`, `grantGift`, and the Studio-only `devState` and `devPopLid`. `credit` is module-local, because only the BankPrompt handler calls it.
>>>>>>> REPLACE

### R38 — BankPrompt: the local credit
<<<<<<< FIND
  1. `ok = BankService.credit(player, items, payout)`;
=======
  1. `ok = credit(player, items, payout)` (module-local);
>>>>>>> REPLACE

### R39 — BankPrompt: reset the pop counter (#5)
<<<<<<< FIND
  4. set `_bankBusy[ship] = true`, send `Ui_Notify(Banked, payout)`, and `task.spawn(lidBeat, ship, models)`.
=======
  4. set `_bankBusy[ship] = true` and `_lastPops[player.UserId] = 0`, send `Ui_Notify(Banked, payout)`, and `task.spawn(lidBeat, player, ship, models)`.
>>>>>>> REPLACE

### R40 — credit: validate the payout (#28)
<<<<<<< FIND
- **`credit(player, items, payout): boolean`** is one `PlayerData.update`. It reads `today = PlayerData.today()` before the call. The mutator:
=======
- **`credit(player, items, payout): boolean`** (module-local) first refuses a bad amount itself: `if not (type(payout) == "number" and payout == payout and math.abs(payout) ~= math.huge and payout % 1 == 0 and payout > 0 and payout <= Bank.MaxPayout) then warn("BankService: credit refused: bad payout"); return false end`. After that it is one `PlayerData.update`. The mutator:
>>>>>>> REPLACE

### R41 — credit: no Streak branch (brief 2b, #25)
<<<<<<< FIND
  - when an item is a `Streak`: `if draft.loginDay < today then draft.loginStreak = if draft.loginDay == today - 1 then math.min(draft.loginStreak + 1, Streak.MaxDays) else 1; draft.loginDay = today end`.
=======
  - [round 2] it has no Streak branch. The gift was claimed at grant time (grantGift), so banking a gift chest only adds its value, like any chest.
>>>>>>> REPLACE

### R42 — spend: validate the price (#28)
<<<<<<< FIND
- **`spend(player, price, grant: (draft) -> boolean): boolean`**:
=======
- **`spend(player, price, grant: (draft) -> boolean): boolean`** first refuses a bad price itself: `if not (type(price) == "number" and price == price and math.abs(price) ~= math.huge and price % 1 == 0 and price > 0) then warn("BankService: spend refused: bad price"); return false end`. Then it:
>>>>>>> REPLACE

### R43 — BankService.grantGift (brief 2b, #3, #25, #43)
<<<<<<< FIND
- **`lidBeat(ship, models)`.**
=======
- **`grantGift(player)`** [round 2; brief 2b] is Main's joinData call after markReady. It is synchronous and never yields.
  - Pre-checks, all silent:
    - `PlayerData.canWrite(player)`;
    - the profile has `fightComplete` and `stats.chestsBanked >= 1` (TreasureComplete);
    - `player.Parent == Players`;
    - the ship exists and is not Sinking;
    - `not CargoService.hasStreakItem(player)`.
  - No free slot (`CargoService.freeSlot(ship) == nil`):
    - if a gift is due (`(profile.dailyClaims.Streak or 0) < PlayerData.today()`), send `Ui_Notify(RackFull)` ("Hold full, bank first") after `Streak.GiftToastDelaySeconds`;
    - then return. Nothing is granted and no claim is written.
    - At a real join the rack is empty, so this is the path Charts will use.
  - Then:
    ```lua
    local today = PlayerData.today()
    local applied, streak, value = false, 0, 0
    local ok = PlayerData.update(player, function(draft)
    	applied = false
    	local claims = draft.dailyClaims
    	local last = claims.Streak or 0
    	if last >= today then
    		return
    	end
    	streak = if last == today - 1 then math.min(draft.loginStreak + 1, Streak.MaxDays) else 1
    	value = math.floor(TreasureTypes.Streak.Value * (1 + (streak - 1) * Streak.DayBonusFactor))
    	claims.Streak = today
    	draft.loginDay = today
    	draft.loginStreak = streak
    	applied = true
    end)
    if ok and applied then
    	CargoService.stowGift(player, value)
    	-- then Ui_Notify(GiftChest, streak) after Streak.GiftToastDelaySeconds
    end
    ```
  - The claim, the streak day and the chest land in one frame. The claim is in the same update that grants the chest, and stowGift runs only when that update applied.
  - `update` returns true for a committed no-op, so the `applied` flag, set inside the mutator, is the test. `value` and `streak` come from the draft, never from a pre-read copy.
  - `dailyClaims.Streak` is the one claim day. A rejoin the same day gets no second gift, and a gift left unbanked at leave is gone.
  - `loginDay` is written in step with the claim, for display and devSession only; no rule reads it.
  - The streak continues when the last claim was yesterday. Values are 100 on day 1, then +25 per consecutive day, up to 250 on day 7.
- **`lidBeat(player, ship, models)`.**
>>>>>>> REPLACE

### R44 — lidBeat: the pop counter and devPopLid (#5, #10)
<<<<<<< FIND
  - After the last pop it waits `Bank.LidBeatSeconds`, destroys every model whose Parent is not nil (its RootWeld goes with it), and clears `_bankBusy[ship]`.
=======
  - After the last pop it waits `Bank.LidBeatSeconds`, destroys every model whose Parent is not nil (its RootWeld goes with it), and clears `_bankBusy[ship]`.
  - [round 2] Each pop write adds 1 to `_lastPops[player.UserId]`.
  - `devState(player)` (Studio DevHooks "Bank") returns `{ lastBankPops = n }` as JSON.
  - `devPopLid(player, slot)` (Studio DevHooks "PopLid") makes the same one C0 write on the player's rack chest at that slot, without banking.
>>>>>>> REPLACE

### R45 — BoardingService: where MooredAt is written (#16)
<<<<<<< FIND
`LandingInRange = rangeOf(ship)`, setting each only when it changed. BoardingService is their only writer.
=======
`LandingInRange = rangeOf(ship)`, setting each only when it changed. BoardingService is their only writer.
  - [round 2] It writes them in `onHeartbeat`, for each player's ship (`ShipRegistry.getShip`), outside and before `updatePlayer`'s character guard (BoardingService.luau:248-255). Each write runs in its own pcall.
  - So a dead or respawning owner's ship still updates.
>>>>>>> REPLACE

### R46 — PlayerData [M4 changes]: header
<<<<<<< FIND
**PlayerData [M4 changes]** (PlayerSchema.luau is not touched)
=======
**PlayerData [M4 changes]** (PlayerSchema goes to v2 in the same cycle; see PlayerSchema, load step 4, reconcile and update above)
>>>>>>> REPLACE

### R47 — mergeSeed: the v2 maps (#31)
<<<<<<< FIND
`stats.valueBanked` and `stats.voyagesBanked`. reconcile checks their types.
=======
`stats.valueBanked` and `stats.voyagesBanked`. reconcile checks their types.
  - [round 2] It also takes `dailyClaims`, `upgrades` and `records`. A map given as a JSON object replaces the stored map wholesale, so `{}` clears it.
  - An empty Lua table encodes as `[]` in JSON, so PeekStore shows an empty map as `[]`.
>>>>>>> REPLACE

### R48 — devSession: dailyClaims (#31)
<<<<<<< FIND
- **devSession's JSON** adds `doubloons`, `ownedCosmetics`, `loginDay`, `loginStreak`, `chestsBanked`, `valueBanked` and `voyagesBanked`.
=======
- **devSession's JSON** adds `doubloons`, `ownedCosmetics`, `loginDay`, `loginStreak`, `chestsBanked`, `valueBanked`, `voyagesBanked` and [round 2] `dailyClaims`.
>>>>>>> REPLACE

### R49 — dev SeedRaw (#31)
<<<<<<< FIND
  - It returns "refused" when update returned false. Otherwise it returns "applied", which is a finding.
=======
  - It returns "refused" when update returned false. Otherwise it returns "applied", which is a finding.
- **dev `"SeedRaw", userId, json`** [round 2] is Studio only, reached through a DevHooks Rejoin with mode "raw".
  - It writes the decoded table verbatim through the normal UpdateAsync, with no merge and no reconcile, so a drill can store a v1 or a v3 profile.
  - It runs only while no session exists for that user.
  - It refuses "locked" when the stored `_lock` is well formed, and "bad json" when the JSON does not decode to a table.
  - It returns "seeded raw".
>>>>>>> REPLACE

### R50 — PlayerData writer comment (#25)
<<<<<<< FIND
- The header's writer comment becomes "ShipwrightService (loadout), TutorialService, HullService, BankService (the economy, credit and spend) from M4".
=======
- The header's writer comment becomes "ShipwrightService (loadout), TutorialService, HullService, BankService (the economy: credit, spend and grantGift) from M4".
>>>>>>> REPLACE

### R51 — Shipwright grant writes slot.OwnedSet (#29)
<<<<<<< FIND
  - `BankService.spend(player, price, grant)`. `grant(draft)` returns false if `draft.ownedCosmetics[row.Id] == true`. Otherwise it sets `draft.ownedCosmetics[row.Id] = true` and `draft.loadout[slot.Field] = row.Id`, and returns true;
=======
  - `BankService.spend(player, price, grant)`. The grant writes the slot's own owned set (round 2), never a hardcoded one:
    ```lua
    local function grant(draft: any): boolean
    	if PlayerData.isOwned(draft, slot, row) then
    		return false
    	end
    	local set = draft[slot.OwnedSet]
    	if type(set) ~= "table" then
    		return false
    	end
    	set[row.Id] = true
    	draft.loadout[slot.Field] = row.Id
    	return true
    end
    ```
    All four M4 slots use `ownedCosmetics`. The rule stops a later priced row in another set (M5 CannonTypes, in `ownedWeapons`) from charging, writing the wrong set, and staying buyable;
>>>>>>> REPLACE

### R52 — The grant is the only owned-set write (#29)
<<<<<<< FIND
- The grant is the only `ownedCosmetics` write, and it runs only inside `spend`'s update.
=======
- The grant is the only owned-set write (`profile[slot.OwnedSet]`), and it runs only inside `spend`'s update.
>>>>>>> REPLACE

### R53 — WhenAshore needs FightComplete (#44)
<<<<<<< FIND
  - `WhenAshore` (AshorePrompt): shown only while not carrying, with `MooredAt ~= ""` and not bankable;
=======
  - `WhenAshore` (AshorePrompt): shown only while not carrying, with `MooredAt ~= ""`, not bankable, and [round 2] `FightComplete == true`.
    - A fresh ship at its berth reads MooredAt "Harbor", so without this rule the M1 tutorial would offer "👣 Go ashore".
    - The rule is cosmetic; the server handler is unchanged;
>>>>>>> REPLACE

### R54 — WhenEmptyHanded on the helm and cannons (#45)
<<<<<<< FIND
  - `WhenEmptyHanded` (PickupPrompt): shown only while not carrying;
=======
  - `WhenEmptyHanded` (PickupPrompt, and [round 2] the template's HelmPrompt and 4 CannonPrompts, set by chunk m4c): shown only while not carrying;
>>>>>>> REPLACE

### R55 — refilterAll: the FightComplete edge (#44)
<<<<<<< FIND
  - `refilterAll` runs on the `Carrying` edge and on your ship's `CargoCount` and `MooredAt` edges.
=======
  - `refilterAll` runs on the `Carrying` and [round 2] `FightComplete` edges, and on your ship's `CargoCount` and `MooredAt` edges.
>>>>>>> REPLACE

### R56 — HudController: the ship finder on the isle (#49)
<<<<<<< FIND
and a `CompassTarget` change runs refreshCompass.
=======
and a `CompassTarget` change runs refreshCompass.
- **Ship finder [round 2].**
  - refreshMarker also hides OwnShipMarker while `TreasureStep == 3`, you are not carrying, and your ship's `MooredAt == "Isle"`. It uses a `_cargo` helper, so there is no new local. On the isle the chest beacons are then the only cue.
  - It refreshes on the TreasureStep, Carrying and MooredAt edges.
>>>>>>> REPLACE

### R57 — TutorialPanel: the fight row shows before the treasure row (#39)
<<<<<<< FIND
  - refreshTutorial tries it before refreshFightRow.
=======
  - refreshTutorial tries it before refreshFightRow, with this order rule (round 2), so a live FightComplete still shows 5/5 first (Signature Moment 4):
    - refreshTreasureRow returns false while `FightComplete == true and _cargo.liveFight and not _cargo.fightRowDone`. `_cargo.liveFight` is set when FightComplete turns true while `dataLoaded()`;
    - in refreshFightRow's FightComplete branch (HudController.client.luau:480-486), the delayed hide becomes `if _tutorialHideToken == token then _cargo.fightRowDone = true; refreshTutorial() end`;
    - a restored FightComplete (already true when DataState first reads Ready or Unsaved) sets `_cargo.fightRowDone = true` at once;
    - call 3 therefore reads 5/5 at the sink, then 1/6 within `Ui.ToastSeconds` + 1 s. The fields live in `_cargo`, so the local count is unchanged.
>>>>>>> REPLACE

### R58 — ShipwrightController: tile size, listeners, refreshTiles (#1, #36, #46, #47)
<<<<<<< FIND
- **WalletLabel** shows `Doubloons`.
=======
- **WalletLabel** shows `Doubloons`.
- **Tile size [round 2].**
  - After each clone, showTab sets `tile.Size = UDim2.fromScale(1 / math.max(#rows, 4), 1)`. `rows` is already showTab's local (ShipwrightController.client.luau:484-490).
  - Why: the template's (0.25,1) fits only 4 tiles, and M4's HullStripes tab holds 7. Tiles 5-7 would run past the panel, over the jump button and off screen.
  - With 7 rows a tile is about 58x70 px at 844x390.
- **Listeners [round 2].** onPlayerAttribute (ShipwrightController.client.luau:592-612) gains:
  - `Doubloons` → WalletLabel, refreshTiles (BuyButton text and Interactable), refreshBeacon;
  - `OwnedCosmetics` → refreshTiles, clear a pending buy whose row is now owned, refreshBeacon;
  - `TreasureComplete` → `onTreasureComplete`. The old FightComplete branch and its `_beaconWaiting` logic move there unchanged; FightComplete no longer drives the beacon.
- **refreshTiles** also sets `PriceLabel.Visible = not owned` and `SelectedRing.Visible = (row.Id == _selected[slot.Id])`. PriceLabel and Check never show together: Check marks the equipped row, which is always owned.
>>>>>>> REPLACE

### R59 — GuideRules snapshot: define bankable and treasure (#20, #37)
<<<<<<< FIND
  - the snapshot gains `treasureStep`, `treasureComplete`, `carrying`, `mooredAt`, `landingInRange`, `cargoCount` and `bankable`;
=======
  - the snapshot gains `treasure`, `treasureStep`, `treasureComplete`, `carrying`, `mooredAt`, `landingInRange`, `cargoCount` and `bankable`, and the `Snapshot` type gains `treasure: boolean?`. `bankable` means: not carrying, your ship's `MooredAt == "Harbor"`, and `CargoCount > 0` (HudController's WhenBankable rule);
>>>>>>> REPLACE

### R60 — GuideView: declare TREASURE before SHIP_TARGETS (#15)
<<<<<<< FIND
  - `SHIP_TARGETS` gains `TREASURE.HatchTarget = "HoldHatch"`.
=======
  - `SHIP_TARGETS` gains `TREASURE.HatchTarget = "HoldHatch"`. `TREASURE` is declared above `SHIP_TARGETS` (GuideView.luau:237), because the array literal reads it at load; a later declaration would be a nil reference at load.
>>>>>>> REPLACE

### R61 — GuideView: the treasure snapshot mode and the Landing world kind (#37, #38)
<<<<<<< FIND
  - `_treasure.update(s, ship)` fills the snapshot fields;
=======
  - **Snapshot mode (round 2).** As built, buildSnapshot returns early at `if not Guide.Enabled or (s.complete and not s.fight) or flow == nil` (GuideView.luau:1044-1047), before bindShip and before every ship, place and motion field. After FightComplete, `s.fight` is false, so without these changes the treasure chain would never bind the ship or fill a field. All of them are expression changes, with no new top-level local:
    1. After the `s.fight` line, add `s.treasure = s.complete and s.fightComplete and Balance.Guide.TreasureEnabled and _treasure.running()`. `_treasure.running()` reads TreasureStep in 1..#TreasureSteps and `TreasureComplete ~= true`.
    2. `local flow = if s.fight then flowOf(fightStep, true) elseif s.treasure then _treasure.flowOf() else flowOf(step)`. `_treasure.flowOf()` returns `Content.TreasureSteps[TreasureStep].Guide`.
    3. The guard becomes `(s.complete and not s.fight and not s.treasure)`.
    4. At the end, add `elseif s.treasure then _treasure.update(s, ship)` beside the `_fight.update` call. `_treasure.update(s, ship)` fills the treasure fields.
    5. rebuild passes `if _snapshot.fight then _snapshot.fightStep elseif _snapshot.treasure then _snapshot.treasureStep else _snapshot.step` (GuideView.luau:1601).
    6. applyCue's Chain becomes `if off then nil elseif fight then FIGHT.ChainFight elseif _snapshot.treasure then TREASURE.ChainTreasure else FIGHT.ChainTutorial`, and its Flow is `_treasure.flowOf()` in the treasure chain (GuideView.luau:1543-1547).
    7. updateMotionFields and updateDeckFields receive the treasure flows (Isle, Anchor, Chest, Stow, Home, Bank). A flow they do not know leaves their coach fields nil.
  - **The isle landing target (round 2).** `TREASURE.WorldLanding = "Landing"` is its own world kind. Reusing WORLD_GANGPLANK would send GuideTrail.buildRoute down the pier's worldRoute.
    - In updateWorldTarget, before the ship-local lookup: `if target == TREASURE.LandingTarget then local b = _treasure.bollard() if b then _worldKind = TREASURE.WorldLanding; _worldPart = b end return end`. `_treasure.bollard()` is the FindFirstChild chain to `Workspace.Map.TreasureIsle.IsleLanding.Bollard`.
    - In worldPoint: `elseif kind == TREASURE.WorldLanding then local p = _worldPart return if p and p.Parent then p.Position + liftOffset else nil`.
    - GuideTrail.buildRoute returns FRAME_NONE for an unknown kind off the ship, so the trail stays hidden and GuideTrail stays unchanged.
>>>>>>> REPLACE

### R62 — GuideView: the chain name
<<<<<<< FIND
  - GuideChain "Treasure", with GuideStep = TreasureStep.
=======
  - GuideChain "Treasure" (`TREASURE.ChainTreasure`), with GuideStep = TreasureStep and GuideFlow = the step's Guide.
>>>>>>> REPLACE

### R63 — Data Flow Shipwright_Buy effect (#29)
<<<<<<< FIND
then sets `ownedCosmetics[row.Id] = true`, `loadout[slot.Field] = row.Id` and `doubloons -= price`.
=======
then sets `profile[slot.OwnedSet][row.Id] = true` (ownedCosmetics for every M4 slot), `loadout[slot.Field] = row.Id` and `doubloons -= price`.
>>>>>>> REPLACE

### R64 — Data Flow Cargo_Drop check 3 (#45)
<<<<<<< FIND
2) `_carried[player]` exists 3) character guard, alive 4) the server computes
=======
2) `_carried[player]` exists 3) character guard, alive, `SeatPart == nil` (round 2) 4) the server computes
>>>>>>> REPLACE

### R65 — Config: who reads the Streak row (#25)
<<<<<<< FIND
| CargoService (offerGift), BankService (credit) |
=======
| BankService (grantGift; the init assert) |
>>>>>>> REPLACE

### R66 — Messages: RackFull wording (brief 2b)
<<<<<<< FIND
  20. RackFull "Your rack is full. Bank first!" [M4] (CargoService).
=======
  20. RackFull "Hold full, bank first" [M4]. Sent by CargoService at a stow, and by BankService.grantGift when a gift is due and no slot is free. Round 2 takes the brief's wording (2b).
>>>>>>> REPLACE

### R67 — Messages: GiftChest sender
<<<<<<< FIND
(CargoService, arg = the streak day).
=======
(BankService.grantGift, arg = the streak day).
>>>>>>> REPLACE

### R68 — Content: M3 rows note
<<<<<<< FIND
so nothing is grandfathered and the schema is untouched.
=======
so nothing is grandfathered (the cycle-11 v2 bump adds maps only and prices nothing).
>>>>>>> REPLACE

### R69 — Content assert: priced rows sit in an owned set (#29)
<<<<<<< FIND
  - [M4] every TreasureTypes Value is a whole number above 0
=======
  - [round 2] every row with PriceDoubloons > 0 sits in a slot whose `OwnedSet` is a SET_FIELDS key (`ownedCosmetics` or `ownedWeapons`);
  - [M4] every TreasureTypes Value is a whole number above 0
>>>>>>> REPLACE

### R70 — Content: who places the Streak row
<<<<<<< FIND
(never spawned; CargoService.offerGift places it).
=======
(never spawned; BankService.grantGift claims it and CargoService.stowGift places it).
>>>>>>> REPLACE

### R71 — Content: deferred-list intro (#4)
<<<<<<< FIND
- Deferred to M5 (cycle 11), because M4 has one isle, no voyages and no steal:
=======
- Deferred in cycle 11, because M4 has one isle, no voyages and no steal: RenownTiers and TideEvents go to M5, DailyCharts to cycle 12, and HoldUpgrades to after M5. None of these tables exists in M4's Content, and Test 3 counts none of them:
>>>>>>> REPLACE

### R72 — Content: the DailyCharts shape and the Hold note (brief 2c, 2e)
<<<<<<< FIND
  - `DailyCharts` (rows `{DayMod, IsleId, BonusTypeId}`, with a visible, deterministic bonus);
=======
  - `DailyCharts` [cycle 12 "Charts"; Aiden's brief 2c]: rows `{DayMod, IsleId, DigSpotId, BonusTypeId}`, with a visible, deterministic bonus.
    - The shape is fixed now. M4 builds no table and no reader, so the "every new row has a reader" rule is untouched.
    - The claim will be `dailyClaims.Chart`, written at grant time like the Streak gift;
  - `HoldUpgrades` [after M5; brief 2e]:
    - The rack stays at 6 slots (`Cargo.MaxSlots`) in M4, with no footprint change.
    - Hold rows will live in their own `Content.HoldUpgrades` table with no `productKey` column, bought with doubloons only into `upgrades.Hold`.
    - They are never in `ownedCosmetics` (which M6 grants from Robux) or `ownedWeapons` (which M5 CannonTypes read).
    - M4 adds nothing else for Hold;
>>>>>>> REPLACE

### R73 — Player Data: what M4 saves (brief 2a/2b)
<<<<<<< FIND
    - `loginDay` (the UTC day of the last banked gift chest) and `loginStreak`.
=======
    - `loginDay` (the UTC day of the last granted gift chest, kept in step with `dailyClaims.Streak`) and `loginStreak` (that gift's streak day);
    - [v2] `dailyClaims.Streak`: the UTC day the gift was claimed, at grant time. `upgrades` and `records` stay empty in M4.
>>>>>>> REPLACE

### R74 — Player Data: the schema heading (brief 2a)
<<<<<<< FIND
- **Schema v1** (`ServerScriptService.Services.PlayerSchema`, `local SCHEMA_VERSION = 1`):
=======
- **Schema v2** (`ServerScriptService.Services.PlayerSchema`, `local SCHEMA_VERSION = 2` from cycle 11; v1 is the same list without the three maps):
>>>>>>> REPLACE

### R75 — Player Data: the version field
<<<<<<< FIND
  - `SCHEMA_VERSION: number = 1` (in DEFAULTS it is written
=======
  - `SCHEMA_VERSION: number = 2` (in DEFAULTS it is written
>>>>>>> REPLACE

### R76 — Player Data: the v2 maps (brief 2a)
<<<<<<< FIND
  - `receipts: {[string]: number} = {}` (the M6 ledger)
=======
  - `receipts: {[string]: number} = {}` (the M6 ledger)
  - [v2] `dailyClaims: {[string]: number} = {}` (claim Id → UTC day number: `Streak` from M4, `Chart` from cycle 12)
  - [v2] `upgrades: {[string]: number} = {}` (upgrade Id → level: `Hold` after M5)
  - [v2] `records: {[string]: number} = {}` (record Id → whole number: `BestCourseTenths` from M7, the Captain's Log flags from M8)
  - Map values are whole numbers ≥ 0. Reconcile keeps unknown Ids, the way it keeps unknown Ids in `ownedCosmetics`, and clamps values to `math.max(0, math.floor(x))`.
>>>>>>> REPLACE

### R77 — Player Data: strike the "no migration" sentence (brief 2a)
<<<<<<< FIND
  Every field through M6 exists in v1, so later milestones need no migration.
=======
  Later milestones add Ids to the three v2 maps (`dailyClaims.Chart`, `upgrades.Hold`, `records.BestCourseTenths`, the log flags), not new fields, so no second bump is planned.
>>>>>>> REPLACE

### R78 — Player Data: when the store is written (#25, #29)
<<<<<<< FIND
  - [M4] `Data.EconomySaveDelaySeconds` after an economy change (doubloons, the ownedCosmetics keys, loginDay, loginStreak, stats.chestsBanked).
=======
  - [M4] `Data.EconomySaveDelaySeconds` after an economy change: doubloons, the ownedCosmetics or ownedWeapons keys, loginDay, loginStreak, stats.chestsBanked, and any entry of dailyClaims, upgrades or records.
>>>>>>> REPLACE

### R79 — Player Data: one snapshot
<<<<<<< FIND
A spend and its grant, or a bank and its gift claim, sit in one snapshot, so a loss is consistent and never a dupe.
=======
A spend and its grant, or a gift and its claim, sit in one snapshot, so a loss is consistent and never a dupe. A lost claim only means that the gift, which lived in memory, can come again.
>>>>>>> REPLACE

### R80 — Hard rule: BankService's writes (#25, brief 2b)
<<<<<<< FIND
    - BankService from M4, through `credit` and `spend` only. It writes `doubloons`, `stats.voyagesBanked`, `stats.chestsBanked`, `stats.valueBanked`, `loginDay` and `loginStreak`.
=======
    - BankService from M4, through `credit`, `spend` and `grantGift` only. It writes `doubloons`, `stats.voyagesBanked`, `stats.chestsBanked` and `stats.valueBanked` (credit), and `dailyClaims.Streak`, `loginDay` and `loginStreak` (grantGift). CargoService never calls update.
>>>>>>> REPLACE

### R81 — Hard rule: the named exceptions to the greps (#35)
<<<<<<< FIND
  - The reviewer greps the `PlayerData.update` call sites against this list. PlayerData's own dev ops and the DevSeedJson seed write only in Studio.
=======
  - The reviewer greps the `PlayerData.update` call sites and the `doubloons` assignments against this list. The named exceptions are:
    - `PlayerSchema.DEFAULTS` and `MIGRATIONS[1]` (maps only);
    - PlayerData's own `mergeSeed`, its dev ops (`SeedRaw` included), the dev `UpdateProbe` (a self-call of update) and the DevSeedJson seed. All of these are Studio only, behind `RunService:IsStudio()`.
>>>>>>> REPLACE

### R82 — Player Data: Migration (brief 2a)
<<<<<<< FIND
- **Migration:** none, because this is a new store.
=======
- **Migration:** v1 → v2 through `MIGRATIONS[1]` in the load transform (cycle 11; PlayerSchema). v1 had none, because it was a new store.
>>>>>>> REPLACE

### R83 — Schema-guard: now live (#24)
<<<<<<< FIND
  - `mirror-gate` never writes `releases/.schema-snapshot.json`, and Hold Fast stages by Path B, so S2 and S3 stay inert until the Game Master adds a reviewed snapshot step (next_planned). Until then, every cycle report says "schema-guard: S0/S1 only (no snapshot)".
=======
  - `mirror-gate` never writes `releases/.schema-snapshot.json`. Since f7d84f7 the Game Master records it after each STAGED (`foreman.mjs schema-snapshot`, CLAUDE.md step 8). The current snapshot is v1 da333170be26db25 for v105, so S2 and S3 are live.
  - After cycle 11's v2 is STAGED, step 8 records the v2 baseline. Until then S2 cannot fire on a further v2 edit (the snapshot says 1, the file says 2), so the reviewer diffs PlayerSchema by hand against the round-2 spec.
>>>>>>> REPLACE

### R84 — M4 schema block, part 1 (#24, brief 2a)
<<<<<<< FIND
  **M4 (cycle 11): PlayerSchema does not change, and I am sure.**
  - Every field M4 uses is in v1: `doubloons`, `ownedCosmetics`, `stats.voyagesBanked/chestsBanked/valueBanked`, `loginDay` and `loginStreak`.
  - The 13 M3 rows stay free forever. No equipped look ever loses ownership, whether in reconcile at load or in any update, so nothing needs grandfathering.
  - `loginDay` doubles as the gift claim day, so no new field is needed.
=======
  **M4 (cycle 11): PlayerSchema goes to v2, additively, and I am sure (Aiden's brief 2a).**
  - v2 adds `dailyClaims`, `upgrades` and `records` (whole-number maps) and `MIGRATIONS[1]`. No v1 field is removed, renamed or retyped.
  - The 13 M3 rows stay free forever. No equipped look ever loses ownership, whether in reconcile at load or in any update, so nothing needs grandfathering.
  - `dailyClaims.Streak` is the gift's claim day (brief 2b). `MIGRATIONS[1]` seeds it from a v1 `loginDay`, so a gift banked on a v1 build today is not granted twice.
>>>>>>> REPLACE

### R85 — M4 schema block, part 2
<<<<<<< FIND
it loads unchanged: its looks are free rows and its doubloons are 0.
=======
it migrates to v2 at its next load: its looks are free rows, its doubloons are 0, and its maps start empty.
  - `Data.StoreName` stays `HoldFastPlayer_v1`. Its suffix is not the schema version, and renaming it would orphan every profile.
>>>>>>> REPLACE

### R86 — M4 schema block, part 3: the proof (#2, #24)
<<<<<<< FIND
  - `PlayerSchema.luau` stays byte-identical to d12aecc: the scripter never opens it.
  - **The proof:**
    - schema-guard reports no S0-S3 finding. S2/S3 compare against the committed snapshot `gamemaster/releases/.schema-snapshot.json` (version 1, hash da333170be26db25, recorded for v105 at f7d84f7);
    - the reviewer also runs `git diff --exit-code d12aecc -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau`.
  - Migration: none.
  - Any later shape change is SCHEMA_VERSION 2 plus `MIGRATIONS[1]`, checked against that snapshot. v1 servers then show v2 profiles as Newer and never write them.
=======
  - **The proof:**
    - schema-guard, against the committed snapshot `gamemaster/releases/.schema-snapshot.json` (version 1, hash da333170be26db25, recorded for v105 at f7d84f7):
      - S1 reads `local SCHEMA_VERSION = 2` (the first match in the raw text);
      - no S2, because the version moved from snapshot v1;
      - no S3, because `hasMigrationFrom(text, 1)` is true for `MIGRATIONS[1] = function`;
    - the reviewer runs `git diff d12aecc -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau`. It must show only the version line changed plus additions: the three map fields in DEFAULTS and the Profile type, and `MIGRATIONS[1]`;
    - drills T0 (the pure migration check), T13 (a stored v1 profile loads as v2) and T14 (a v3 profile stays Newer and is never written).
  - Migration: `MIGRATIONS[1]` (PlayerSchema).
  - After v2 profiles exist, any v1 build shows them as Newer and never writes them, so banks made there are lost (Risk Areas). A v1 build means a restore to v105 or earlier, or an old server still running after the publish.
>>>>>>> REPLACE

### R87 — LootModels build pivot (#17)
<<<<<<< FIND
built at `CFrame.new(300, 60, 20k)` in `Workspace.LootBuild`
=======
built at `CFrame.new(300, 60, 20 * i)`, i = 1..3, in `Workspace.LootBuild`
>>>>>>> REPLACE

### R88 — TreasureIsle: plain-Part properties (#18)
<<<<<<< FIND
  - Total: 50 parts (tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 9, IsleLanding 2, palms 12, boulders 4, ChestSpawn 8, IsleCamera 1).
=======
  - Total: 50 parts (tiers 12, IsleUnderJetty 1, IsleStep 1, jetty 9, IsleLanding 2, palms 12, boulders 4, ChestSpawn 8, IsleCamera 1).
  - Plain Parts (round 2):
    - every tier box, IsleUnderJetty and IsleStep is Anchored, CanCollide and CanQuery true, CanTouch false, Material SmoothPlastic (the Shore convention), in its row's colour. IsleUnderJetty and IsleStep are sand #E8D39A;
    - IsleCamera is Anchored, CanCollide and CanQuery false, Transparency 1;
    - VoxelBuilder anchors its own output, and chunk m4w reports any unanchored isle part.
>>>>>>> REPLACE

### R89 — UI Brief: CargoLabel position (#42)
<<<<<<< FIND
Pos (0.71,0.075) Size (0.085,0.04)
=======
Pos (0.84,0.195) Size (0.14,0.06)
>>>>>>> REPLACE

### R90 — UI Brief: PriceLabel, Check and the tile size (#1, #36, #47)
<<<<<<< FIND
Pos (0,0) Size (0.62,0.26), Visible false
=======
Pos (0,0) Size (1,0.26), ZIndex 3, BackgroundColor3 #23262A, BackgroundTransparency 0.2, Visible false (round 2)
      Check (resized, round 2)  Pos (0.6,0) Size (0.4,0.3)   (PriceLabel and Check never show together)
    Options.OptionTemplate Size: set per tab by ShipwrightController to UDim2.fromScale(1 / math.max(#rows, 4), 1) (round 2; 7 HullStripes tiles fill Options exactly, UIListLayout Horizontal, Padding 0)
     
>>>>>>> REPLACE

### R91 — UI Brief: DoubloonLabel when Unsaved (#42)
<<<<<<< FIND
so a kid never sees a false 0 during Loading. Under Unsaved it reads
=======
so a kid never sees a false 0 during Loading. Under Unsaved (round 2) it reads "🪙 N" in TextColor3 #9AA0A6, with no suffix: the old "💾✕" suffix overflowed 72 px, and the NotSavingBank toast carries the message. Before round 2 it read
>>>>>>> REPLACE

### R92 — UI Brief: CargoLabel bullet (#42)
<<<<<<< FIND
`CargoCount > 0` or you carry.
=======
`CargoCount > 0` or you carry. Round 2: it sits at Pos (0.84,0.195) Size (0.14,0.06), under HullGauge, with UITextSizeConstraint MinTextSize 14.
>>>>>>> REPLACE

### R93 — UI Brief: tiles in the buy flow (#1, #36, #47)
<<<<<<< FIND
    - an owned tile behaves as in M3, and WalletLabel shows `Doubloons`.
=======
    - an owned tile behaves as in M3, and WalletLabel shows `Doubloons`;
    - tiles are sized `1 / max(#rows, 4)` of Options by ShipwrightController, so their Size is script-owned. At 844x390 a 7-tile row is about 58x70 px, which is above the 44 px minimum;
    - PriceLabel spans the tile top over a #23262A band. Check marks the equipped (owned) row, so the two never show together.
>>>>>>> REPLACE

### R94 — UI Brief: positions (#42)
<<<<<<< FIND
DoubloonLabel ends at x 0.795 (< 0.80), and CargoLabel ends at y 0.115, above the SailUpButton pointer band (0.12).
=======
DoubloonLabel ends at x 0.795 (< 0.80). CargoLabel (round 2) spans x 0.84..0.98 and y 0.195..0.255: under HullGauge (y 0.125..0.185), above AnchorButton (0.28) and FireButton (0.27), and right of SailColumn (x ≤ 0.83). At its old position (0.71,0.075), its text needed about 105 px of width in a 72 px label.
>>>>>>> REPLACE

### R95 — UI Brief: script-owned properties
<<<<<<< FIND
    - PriceLabel and SelectedRing on the tiles;
=======
    - PriceLabel and SelectedRing on the tiles, and each tile's Size (round 2);
>>>>>>> REPLACE

### R96 — UI Brief: the ui-designer's label and tile checks (#1, #36, #42)
<<<<<<< FIND
    - checks the wallet and cargo labels against HullGauge at 844x390;
=======
    - checks the wallet and cargo labels at 844x390 with "🪙 2400" and "🧰 6/6 · 🪙 2400", and with the AnchorButton GuidePointer showing (the pointer sits above AnchorButton, in CargoLabel's band). If they collide, the recorded fallback hides CargoLabel while AtHelm or AtCannon, because the helm docks own that corner;
    - checks the HullStripe tab with 7 tiles at 844x390: every tile inside the panel (x 0.31..0.79), and every NameLabel at MinTextSize 14 or larger. If "Midnight" does not fit its 58 px tile, the row's DisplayName becomes "Night". That is a Content text change; the Id stays Midnight;
>>>>>>> REPLACE

### R97 — UI Brief: the ui-designer judges captures the Game Master supplies (#10)
<<<<<<< FIND
    - judges `Cargo.CarryOffset` on one R15 and one R6 capture;
=======
    - judges `Cargo.CarryOffset` on the R15 carry capture, and the Gilded middle-slot lid on its capture. The Game Master attaches both from drills T10 and T12, because the ui-designer cannot carry, stow or bank. R6 is untested: the avatar type is not pinned, and no drill can switch it (Risk Areas, LOW);
>>>>>>> REPLACE

### R98 — Script Modifications: new scripts (#25)
<<<<<<< FIND
- **New (4):** DayMath, CargoService, TreasureSpawner, BankService (with its init asserts).
=======
- **New (4):** DayMath, CargoService, TreasureSpawner, BankService (with its init asserts).
  - Round 2: `BankService.grantGift` (the claim) and `CargoService.stowGift` (the chest) replace offerGift, and `credit` is module-local.
  - Studio dev helpers: `CargoService.devGive`, `BankService.devState` and `BankService.devPopLid`.
>>>>>>> REPLACE

### R99 — Script Modifications: PlayerData (#2, #22, #23, #27, #31, #32)
<<<<<<< FIND
  - CHANGE: validate the draft; save-soon; the failed-save retry; publishWallet; getProgress.treasureComplete; today(); the mergeSeed and devSession fields; dev UpdateProbe.
=======
  - CHANGE:
    - commit only a reconcile-clean draft (round 2);
    - the migration-returns-a-table check (:614);
    - `WHOLE_MAP_FIELDS` and `reconcileWholeMap` in reconcileTable (:226-265);
    - save-soon, with the SET_FIELDS and map keys;
    - the failed-save retry, with `math.min`;
    - publishWallet; getProgress.treasureComplete; today();
    - the mergeSeed fields (maps included) and the devSession fields;
    - dev UpdateProbe and SeedRaw.
>>>>>>> REPLACE

### R100 — Script Modifications: PlayerSchema (brief 2a, #24, #43)
<<<<<<< FIND
- **PlayerSchema.** Unchanged, byte-identical.
=======
- **PlayerSchema.**
  - CURRENTLY: v1 (`local SCHEMA_VERSION = 1`, MIGRATIONS empty; hash da333170be26db25).
  - CHANGE:
    - `local SCHEMA_VERSION = 2`;
    - DEFAULTS and the Profile type gain `dailyClaims`, `upgrades` and `records` (`{[string]: number}`, empty);
    - `MIGRATIONS[1]`, exactly as in Scripts Detail.
  - EDGE CASES:
    - a v1 profile migrates on load, and a v3+ profile stays Newer;
    - MIGRATIONS[1] is idempotent and total;
    - no text in the file reads `SCHEMA_VERSION = <digit>` except the version line.
>>>>>>> REPLACE

### R101 — Script Modifications: Main
<<<<<<< FIND
- **Main.** CHANGE: Workspace.Loot, REQUIRED_REMOTES, the init order, CargoService.clear first in leave, offerGift after markReady, and the DevHooks ops Cargo and UpdateProbe.
=======
- **Main.** CHANGE:
  - Workspace.Loot, REQUIRED_REMOTES and the init order;
  - CargoService.clear first in leave;
  - BankService.grantGift after markReady;
  - the DevHooks ops Cargo, UpdateProbe, Bank, GiveChest and PopLid, and Rejoin's raw mode.
>>>>>>> REPLACE

### R102 — Script Modifications: BoardingService (#16)
<<<<<<< FIND
  - CHANGE: landingOf and rangeOf; MooredAt and LandingInRange in the aboard loop;
=======
  - CHANGE: landingOf and rangeOf; MooredAt and LandingInRange in the aboard loop's onHeartbeat, before updatePlayer's character guard;
>>>>>>> REPLACE

### R103 — Script Modifications: CannonService refuses a carrier (#45)
<<<<<<< FIND
- **HelmService.** CHANGE: the Carrying refusal (HelmService.luau:279).
=======
- **HelmService.** CHANGE: the Carrying refusal (HelmService.luau:279).
- **CannonService.** CHANGE (round 2): the CannonPrompt handler refuses a carrier with `if player:GetAttribute("Carrying") == true then return end`, beside the SeatPart test (CannonService.luau:157).
>>>>>>> REPLACE

### R104 — Script Modifications: ShipwrightService (#29)
<<<<<<< FIND
  - CHANGE: Shipwright_Buy (ten checks, BankService.spend, applySlot).
=======
  - CHANGE: Shipwright_Buy (ten checks, BankService.spend with a grant into `slot.OwnedSet`, applySlot).
>>>>>>> REPLACE

### R105 — Script Modifications: HudController (#39, #44, #49)
<<<<<<< FIND
  - the treasure row and `{treasuresteps}`.
=======
  - the treasure row and `{treasuresteps}`, shown after the live fight row (round 2);
  - WhenAshore needs FightComplete, and refreshMarker hides the finder on the isle during FindChest (round 2).
>>>>>>> REPLACE

### R106 — Script Modifications: ShipwrightController (#36, #46, #47)
<<<<<<< FIND
  - the beacon on TreasureComplete and affordability.
=======
  - the beacon on TreasureComplete and affordability;
  - round 2: the tile Size per tab; the Doubloons, OwnedCosmetics and TreasureComplete listeners; PriceLabel and SelectedRing in refreshTiles.
>>>>>>> REPLACE

### R107 — Script Modifications: the guide (#15, #37, #38)
<<<<<<< FIND
  - `s.moored` accepts a harbor-moored ship (GuideView.luau:840-841);
=======
  - `s.moored` accepts a harbor-moored ship (GuideView.luau:840-841);
  - round 2: the treasure snapshot mode (buildSnapshot, rebuild, applyCue); `TREASURE` declared above `SHIP_TARGETS`; the `Landing` world kind;
>>>>>>> REPLACE

### R108 — Script Modifications: the Unchanged list
<<<<<<< FIND
- **Unchanged:** RateLimiter, ShipMath, VoxelParts, CannonMath, ShipRegistry (releasePart waits for M5), ShipController, LoadoutService, CannonService, SeatStation, ProjectileService, AiShipService, GuideTrail, GuideTrailRules, ShipVisuals, DeckFollow, both UIAnimations, PlayerSchema.
=======
- **Unchanged:** RateLimiter, ShipMath, VoxelParts, CannonMath, ShipRegistry (releasePart waits for M5), ShipController, LoadoutService, SeatStation, ProjectileService, AiShipService, GuideTrail, GuideTrailRules, ShipVisuals, DeckFollow, both UIAnimations.
>>>>>>> REPLACE

### R109 — Historical: ShipRegistry releasePart (#51)
<<<<<<< FIND
    - New `releasePart` [M4].
=======
    - New `releasePart` [M4]. (Superseded in cycle 11: it is built in M5.)
>>>>>>> REPLACE

### R110 — Historical: HullService (#21, #51)
<<<<<<< FIND
  - HullService: HoleSlots on HullRoot; `adoptPart`; hand-back on unseat; `releasePart` before cargo floats.
=======
  - HullService: HoleSlots on HullRoot; `adoptPart`; hand-back on unseat; `releasePart` before cargo floats. (Superseded in cycle 11: M4 has no releasePart and no cargo float on a sink.)
>>>>>>> REPLACE

### R111 — Historical: CargoService (#21, #51)
<<<<<<< FIND
  - CargoService: LootModels; the pickup order (releasePart, unanchor, then CarryWeld on RightHand or Right Arm); stow; RackBase slots; only Base is RootWelded; the Streak chest.
=======
  - CargoService: LootModels; the pickup order (releasePart, unanchor, then CarryWeld on RightHand or Right Arm); stow; RackBase slots; only Base is RootWelded; the Streak chest. (Superseded by Scripts Detail "M4, treasure", cycle 11: an HRP weld, and releasePart is built in M5.)
>>>>>>> REPLACE

### R112 — Historical: BankService (#21, #51)
<<<<<<< FIND
  - BankService: tweens `LidMotor.C0` after the write.
=======
  - BankService: tweens `LidMotor.C0` after the write. (Superseded in cycle 11: one C0 write per lid, no tween.)
>>>>>>> REPLACE

### R113 — Progression Arc: the new milestone order (brief 2d)
<<<<<<< FIND
- **M5 OpenSea:** outposts, isles, other crews, and the steal layer on unbanked cargo.
- **M6 Cosmetics shop:** cosmetic spending only.
=======
- **Cycle 12 Charts (TYPE C, after M4 passes the quality gate):**
  - A ChartBoard by HarborSpawn shows today's isle, dig spot and fixed bonus chest.
  - You take the map, sail and dig, and the chest goes straight into your rack. It is claimed at grant time in `dailyClaims.Chart`.
  - The escalation is one new verb, dig, and a reason to come back tomorrow.
- **M5 OpenSea:** outposts, isles, other crews, and the steal layer on unbanked cargo.
  - Friends routing is a hard requirement (brief section 3): friends who follow each other land in one harbor. It uses a MemoryStore harbor registry, an `IsFriendsWith` check and a party `TeleportAsync` of up to 4 berths.
  - Why: a solo reserved harbor would otherwise split friends up.
- **Hold (after M5):**
  - The rack grows to 8 slots, then to 10 only if the part budget allows.
  - It is bought with doubloons only, through `Content.HoldUpgrades` into `upgrades.Hold`, and never for Robux.
  - More slots means more to bank, and more to lose at M5's sea.
- **M7 Harbor pride:** a regatta personal best in `records`, then a leaderboard and trophies on one shared Deck slot. The new verb is race.
- **M8 Captain's Log:** the log and earned mascots, which are never hatched. Fishing comes only after an Originality re-check against Fish It.
- **M6 Cosmetics shop:** cosmetic spending only. It floats on Aiden's pricing gate #8 and runs whenever that lands.
>>>>>>> REPLACE

### R114 — Build Order M4 step 0: the baseline note (#24)
<<<<<<< FIND
       - Do not re-record it this cycle; CLAUDE.md step 8 records a new one only after a new STAGED, and with PlayerSchema unchanged it stays the same.
=======
       - Do not re-record it now. CLAUDE.md step 8 records the v2 baseline after this cycle's STAGED. Until then S2 cannot fire on a further v2 edit, and the reviewer diffs PlayerSchema by hand.
>>>>>>> REPLACE

### R115 — Build Order M4 step 0: the fallback proof
<<<<<<< FIND
       - If the file is missing or differs, S2/S3 are not live. The proof then falls back to the `git diff --exit-code d12aecc` check (P49), and the report says so.
=======
       - If the file is missing or differs, S2/S3 are not live. The proof then falls back to the `git diff d12aecc` additions-only check (Player Data, "M4 (cycle 11)"), and the report says so.
>>>>>>> REPLACE

### R116 — Build Order M4 step 2: scripter order (brief 2a, #45)
<<<<<<< FIND
     3. PlayerData (not PlayerSchema), BoardingService, HelmService, HullService (comment), CargoService, TreasureSpawner, BankService, ShipwrightService, TutorialService, CourseService, Main.
=======
     3. PlayerSchema (v2: the version line, the three maps, `MIGRATIONS[1]`), PlayerData, BoardingService, HelmService, CannonService (the carrier refusal), HullService (comment), CargoService, TreasureSpawner, BankService, ShipwrightService, TutorialService, CourseService, Main.
>>>>>>> REPLACE

### R117 — Build Order M4 step 2: verify the schema line (brief 2a)
<<<<<<< FIND
       - PlayerSchema.luau is byte-identical to d12aecc;
=======
       - PlayerSchema contains the exact line `local SCHEMA_VERSION = 2`, no other `SCHEMA_VERSION = <digit>` text, and `MIGRATIONS[1] = function`. Its diff against d12aecc is the version line plus additions only;
>>>>>>> REPLACE

### R118 — Build Order M4 step 2: which drills the scripter runs (#9)
<<<<<<< FIND
       - drills T1-T11 (PLAY-TEST WALKTHROUGH, Treasure walkthrough) each read as written. The scripter reports every drill's line;
=======
       - drills T0, T1, T3, T6 and T11 (PLAY-TEST WALKTHROUGH, Treasure walkthrough) each read as written. These need no AgentControl, and the scripter never installs the scripts/ helpers (its contract). T2, T4, T5, T7-T10 and T12-T14 are the Game Master's (step 7a). The scripter reports each drill's line;
>>>>>>> REPLACE

### R119 — Build Order M4 step 3: expected schema-guard result (#24)
<<<<<<< FIND
     - Run the mirror and mirror-gate against the committed schema snapshot. Expect no S0, S1, S2 or S3 finding, because PlayerSchema is unchanged.
=======
     - Run the mirror and mirror-gate against the committed schema snapshot. Expect no S0, S1, S2 or S3 finding:
       - S1 reads `local SCHEMA_VERSION = 2`;
       - S2 stays quiet because the version moved from snapshot v1;
       - S3 stays quiet because `hasMigrationFrom(text, 1)` finds `MIGRATIONS[1] = function`.
>>>>>>> REPLACE

### R120 — Build Order M4 step 3: the reviewer line (#24)
<<<<<<< FIND
     - Pass the reviewer `schema-guard: S0-S3 clean against .schema-snapshot.json v1 da333170be26db25; PlayerSchema unchanged` plus the `git diff --exit-code d12aecc` result.
=======
     - Pass the reviewer `schema-guard: S0-S3 clean against .schema-snapshot.json v1 da333170be26db25; PlayerSchema v1 -> v2 (additive, MIGRATIONS[1])`, plus the output of `git diff d12aecc -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau`.
>>>>>>> REPLACE

### R121 — Reviewer focus: update rule (#27, #28)
<<<<<<< FIND
       - update refuses non-finite, negative or fractional numbers before reconcile;
=======
       - update commits only a reconcile-clean draft (any reconcile warning refuses it); spend and credit reject a non-positive or fractional amount themselves; credit is module-local;
>>>>>>> REPLACE

### R122 — Reviewer focus: schema v2 (brief 2a, #22, #23, #29)
<<<<<<< FIND
       - PlayerSchema is byte-identical.
=======
       - PlayerSchema v2:
         - `local SCHEMA_VERSION = 2`;
         - the diff against d12aecc is the version line plus additions;
         - `MIGRATIONS[1]` matches Scripts Detail (additive, idempotent, total, ends with `return p`);
         - PlayerData refuses a migration that returns a non-table;
         - `reconcileWholeMap` keeps unknown Ids and clamps values;
         - the Shipwright grant writes `slot.OwnedSet`.
>>>>>>> REPLACE

### R123 — Reviewer focus: the gift grant (brief 2b, #25)
<<<<<<< FIND
       - offerGift writes nothing and gives at most one Streak item per player.
=======
       - grantGift:
         - claims `dailyClaims.Streak` inside the same update that decides the gift;
         - stows only when that update applied (the `applied` flag);
         - gives at most one Streak item per player per UTC day;
         - grants and claims nothing on a full rack.
       - CargoService never calls PlayerData.update (grep), and the allowlist reads BankService (credit, spend, grantGift);
>>>>>>> REPLACE

### R124 — Build Order M4 step 5: the ui-designer (#10)
<<<<<<< FIND
  5. **ui-designer:** style the M4 elements per the UI Brief at 1651x1153, and at 844x390 if the emulator allows. Judge `Cargo.CarryOffset` on one R15 and one R6 capture, and a Gilded lid pop on a middle rack slot. Run the gambling-look check.
=======
  5. **ui-designer:**
     - Style the M4 elements per the UI Brief at 1651x1153, and at 844x390 if the emulator allows. This includes the 7-tile HullStripes tab and the moved CargoLabel.
     - Judge `Cargo.CarryOffset` and the Gilded middle-slot lid on the captures the Game Master attaches from drills T10 and T12. The ui-designer cannot carry, stow or bank itself, and R6 is recorded as untested.
     - Run the gambling-look check.
>>>>>>> REPLACE

### R125 — Test 1: the script count and the schema line (#12, brief 2a)
<<<<<<< FIND
       - the 4 new scripts (36 in all, 37 with the ui-designer's UIAnimations count unchanged);
=======
       - the 4 new scripts: 36 in all, both UIAnimations included; the ui-designer adds none;
       - PlayerSchema contains the exact line `local SCHEMA_VERSION = 2` and `MIGRATIONS[1]`;
>>>>>>> REPLACE

### R126 — Test 3: the Content counts (#4)
<<<<<<< FIND
       - Content has 24 Messages, 6 TreasureSteps, 4 TreasureTypes and option rows 7/5/4/4.
=======
       - Content has 24 Messages, 6 TreasureSteps, 4 TreasureTypes and option rows 7/5/4/4. It has no DailyCharts, RenownTiers, TideEvents or HoldUpgrades table (cycle 12 and later).
>>>>>>> REPLACE

### R127 — Test 4: m4d reads the template in place (#8)
<<<<<<< FIND
       - chunk m4d on a clone of the template in a temporary `Workspace.TemplateBuild`, destroyed before m4w runs;
=======
       - chunk m4d, which reads `ServerStorage.ShipTemplates.Sloop` in place (no clone, no TemplateBuild; nothing is created or destroyed);
>>>>>>> REPLACE

### R128 — Test 5: the tile sizing and CargoLabel (#1, #36, #42)
<<<<<<< FIND
     - **Test 5:** Scale sizing; BuyButton and DropButton at least 0.12 of screen height; both CoreGui corners clear; no TextBox.
=======
     - **Test 5:** Scale sizing; BuyButton and DropButton at least 0.12 of screen height; both CoreGui corners clear; no TextBox.
       - Round 2: `script_grep` finds the tile sizing `UDim2.fromScale(1 / math.max(#rows, 4), 1)` in ShipwrightController.
       - CargoLabel sits at Pos (0.84,0.195) Size (0.14,0.06) with UITextSizeConstraint MinTextSize 14.
       - The 7-tile layout itself is read in Part A step 12.
>>>>>>> REPLACE

### R129 — Test 6: exclude the backup template from tag counts (#7)
<<<<<<< FIND
       - tags: Interactable 16, ChestSpawn 8, BankZone 1, Landing 1, CameraPoint 5, SafeZone 0;
=======
       - tags, counting only instances outside `ServerStorage.M4TemplateBackup` (`not inst:IsDescendantOf(backup)`; the raw Interactable count reads 24 while the backup exists): Interactable 16, ChestSpawn 8, BankZone 1, Landing 1, CameraPoint 5, SafeZone 0;
>>>>>>> REPLACE

### R130 — Test 6: WhenEmptyHanded on the helm and cannons (#45)
<<<<<<< FIND
       - the hatch prompts' OwnerOnly and filter attributes;
=======
       - the hatch prompts' OwnerOnly and filter attributes, and `WhenEmptyHanded = true` on the template's HelmPrompt and its 4 CannonPrompts (round 2);
>>>>>>> REPLACE

### R131 — Test 7: mirror-gate with the bump (brief 2a)
<<<<<<< FIND
       - mirror-gate PASS with S2 and S3 live;
=======
       - mirror-gate PASS with S2 and S3 live (PlayerSchema v2 against snapshot v1: no S0-S3 finding);
>>>>>>> REPLACE

### R132 — Step 7a: the drill run and early captures (#10, #31)
<<<<<<< FIND
     - a. **Game Master: drills T1-T11**, in play sessions on the Memory store, with no Dev attribute set except where a drill sets one. Then stop play. A missed drill is a finding for the luau-scripter.
=======
     - a. **Game Master: drill T0 in Edit, then drills T1-T14**, in play sessions on the Memory store. No Dev attribute is set except where a drill sets one. Then stop play. A missed drill is a finding for the luau-scripter.
       - T10's carry capture and T12 also run earlier: after the review passes and before step 5, so the ui-designer has the captures.
>>>>>>> REPLACE

### R133 — Step 8: the ROLLBACK line (#30)
<<<<<<< FIND
     - Pre-flight additions:
=======
     - The cycle report's ROLLBACK line adds: "After v2 profiles exist, rolling back to v105 or earlier makes them read-only (Newer) on that build. Restore only with Aiden's approval, knowing that banks made there are lost."
     - Pre-flight additions:
>>>>>>> REPLACE

### R134 — decisions.md: the gift claim (brief 2b)
<<<<<<< FIND
       - the gift chest, with `loginDay` as the claim day;
=======
       - the gift chest, claimed at grant time in `dailyClaims.Streak` (brief 2b); on a full rack it shows "Hold full, bank first" and writes no claim;
>>>>>>> REPLACE

### R135 — decisions.md: schema v2 and the round-2 decisions (#30, #33, brief 1-2)
<<<<<<< FIND
       - PlayerSchema unchanged;
=======
       - PlayerSchema v1 → v2 (additive maps and `MIGRATIONS[1]`, brief 2a); `Data.StoreName` stays `HoldFastPlayer_v1`;
       - after v2 profiles exist, a restore to v105 or earlier makes them read-only (Newer) on that build: restore only with Aiden's approval, knowing banks made there are lost;
       - update commits only a reconcile-clean draft, and spend and credit validate their own amounts;
       - a harbor sink restores the rack at the berth without the stow's anti-teleport check. This is accepted M4 kindness; M5 floats cargo on a sink;
       - the content expansion (brief sections 1 and 2): the milestone order, the avoid list, and "Hold is never sold for Robux";
>>>>>>> REPLACE

### R136 — decisions.md: Charts to cycle 12 (brief 2c/2d)
<<<<<<< FIND
       - DailyCharts, Renown and TideEvents moved to M5;
=======
       - Charts (DailyCharts, rows `{DayMod, IsleId, DigSpotId, BonusTypeId}`) moved to cycle 12; Renown and TideEvents moved to M5;
>>>>>>> REPLACE

### R137 — next_planned: the new order (brief 2d, brief section 5)
<<<<<<< FIND
       - M5: StealService with `releasePart`, cargo floating on an OpenSea sink, DailyCharts, RenownTiers and TideEvents;
=======
       - cycle 12 Charts: ChartBoard, dig spots and the bonus chest, with `dailyClaims.Chart` claimed at grant time;
       - M5: StealService with `releasePart`, cargo floating on an OpenSea sink, RenownTiers and TideEvents, plus friends routing as a hard requirement;
       - Hold (after M5): `Content.HoldUpgrades`, `upgrades.Hold`, 8 then 10 slots, doubloons only;
       - M7 Harbor pride and M8 Captain's Log; M6 floats on gate #8. These rows replace the old "M2 Fight, M3 Customize, M4 Treasure, M5 Open Sea, M6 Cosmetics" sequence row;
       - the v2 schema baseline, which CLAUDE.md step 8 records after STAGED;
>>>>>>> REPLACE

### R138 — Chunk m4c: WhenEmptyHanded on the helm and cannons (#45)
<<<<<<< FIND
    return "patched: run chunk m4d, the step-7 parent check, then move the Sloop back"
=======
    -- 6. [round 2] HelmPrompt and the 4 CannonPrompts hide while carrying (HudController's WhenEmptyHanded filter).
    local emptyHanded = 0
    for _, d in sloop:GetDescendants() do
    	if d:IsA("ProximityPrompt") and (d.Name == "HelmPrompt" or d.Name == "CannonPrompt") then
    		d:SetAttribute("WhenEmptyHanded", true)
    		emptyHanded += 1
    	end
    end
    assert(emptyHanded == 5, "expected 1 HelmPrompt and 4 CannonPrompts, found " .. emptyHanded)
    return "patched: run chunk m4d and the step-7 parent check; step 1b moves the Sloop back"
>>>>>>> REPLACE

### R139 — Chunk m4d header (#8)
<<<<<<< FIND
  Chunk m4d (the M4 template verify; the playtester re-runs it on a clone in a temporary TemplateBuild, Test 4):
=======
  Chunk m4d (the M4 template verify, read-only). During step 1a it reads `Workspace.TemplateBuild.Sloop`; otherwise it reads `ServerStorage.ShipTemplates.Sloop` in place, so the playtester's Test 4 creates and destroys nothing:
>>>>>>> REPLACE

### R140 — Chunk m4d: find the Sloop in either place (#8)
<<<<<<< FIND
    local sloop = (workspace:FindFirstChild("TemplateBuild") :: Folder):FindFirstChild("Sloop") :: Model
=======
    local build = workspace:FindFirstChild("TemplateBuild")
    local sloop = ((build and build:FindFirstChild("Sloop")) or (game:GetService("ServerStorage"):FindFirstChild("ShipTemplates") :: Folder):FindFirstChild("Sloop")) :: Model
    assert(sloop, "no Sloop in Workspace.TemplateBuild or ServerStorage.ShipTemplates")
>>>>>>> REPLACE

### R141 — Chunk m4s header (#17)
<<<<<<< FIND
  Chunk m4s (ShipParts.Figureheads.Seahorse; Edit; after m4c has moved the Sloop back):
=======
  Chunk m4s (ShipParts.Figureheads.Seahorse; Edit; after step 1b has moved the Sloop back to ShipTemplates):
>>>>>>> REPLACE

### R142 — Chunk m4s: assert the Sloop is back (#17)
<<<<<<< FIND
    local PIVOT = (sloop:FindFirstChild("HullRoot") :: BasePart).CFrame
=======
    assert(sloop, "run step 1b first: the Sloop is not in ShipTemplates")
    local PIVOT = (sloop:FindFirstChild("HullRoot") :: BasePart).CFrame
>>>>>>> REPLACE

### R143 — Chunk m4w: report unanchored isle parts (#18)
<<<<<<< FIND
    for _, d in isle:GetDescendants() do if d:IsA("BasePart") then isleParts += 1 end end
=======
    for _, d in isle:GetDescendants() do if d:IsA("BasePart") then isleParts += 1; if not d.Anchored then bad(d.Name .. " unanchored") end end end
>>>>>>> REPLACE

### R144 — Build Order: cycle 12 Charts (brief 2d)
<<<<<<< FIND
- **M5 "Open Sea"** (B-sized):
=======
- **Cycle 12 "Charts"** (TYPE C, right after M4 passes the quality gate; Aiden's brief, 2026-09-28):
  - the ChartBoard (voxel asset #15) near HarborSpawn, showing today's isle and fixed bonus chest (a weight-0 TreasureTypes row);
  - a session-only map, and a ChartController beacon with MaxDistance ≥ 1,200;
  - dig spots on Tier3, and a hold-prompt dig that stows straight into the rack through the gift's stow path, claimed at grant time in `dailyClaims.Chart`;
  - `Content.DailyCharts` rows `{DayMod, IsleId, DigSpotId, BonusTypeId}`;
  - the new writer joins the update allowlist. There is no schema bump, because v2's maps cover it.
- **M5 "Open Sea"** (B-sized):
>>>>>>> REPLACE

### R145 — Build Order M5: friends routing (brief 2d)
<<<<<<< FIND
  - Needs the published universe (10767863521, confirmed in step 0d), multi-client tests,
=======
  - **Friends routing is a hard requirement** (brief section 3):
    - a MemoryStore harbor registry (user Id → reserved access code, with an expiry);
    - an `IsFriendsWith` check on follow or join;
    - a party `TeleportAsync` into one harbor (up to 4 berths);
    - graduated players may visit a friend's harbor, and paid private servers keep friends together;
    - the reviewer is told that MemoryStore is a new store module (the rules say PlayerData is the only one).
  - Needs the published universe (10767863521, confirmed in step 0d), multi-client tests,
>>>>>>> REPLACE

### R146 — Build Order: Hold, M7, M8, and M6 floating (brief 2d, 2e)
<<<<<<< FIND
- **M6 "Cosmetics & economy"** (C-SYSTEMIC): ShopService, ReceiptService and the ShopStall (StallFloor box-checked). Blocked on the pricing gate and real product ids.
=======
- **Hold** (after M5):
  - `Content.HoldUpgrades` rows (no `productKey`), bought with doubloons into `upgrades.Hold`;
  - a content-lint rule so that no Robux product can grant one;
  - a RackBase re-author: 8 slots first, then 10 only if the budget allows (+2 parts per extra slot row per ship, ×8 at peak, from the 254 reserve);
  - priced from the M5 economy.
- **M7 "Harbor pride"**: a regatta personal best in `records` (in tenths, whole numbers; never a reward). Then a leaderboard (an OrderedDataStore, with reviewer sign-off) and trophies that share one Deck loadout slot with M8's mascots.
- **M8 "Captain's Log"**: the log's flags and counters in `records`, and earned mascots on the Deck slot. Fishing comes only after an Originality re-check against Fish It.
- **M6 "Cosmetics & economy"** (C-SYSTEMIC): ShopService, ReceiptService and the ShopStall (StallFloor box-checked). Blocked on the pricing gate and real product ids. It floats on gate #8 and runs whenever that lands, anywhere in this order.
>>>>>>> REPLACE

### R147 — M1 Trail row 6: the Capstan stand point is on the coaming (#41)
<<<<<<< FIND
MainMastB>Capstan` at the helm exit, endLocal (0, 5, -8)
=======
MainMastB>Capstan` at the helm exit, endLocal (0, 6, -8) (from cycle 11 the stand point is on the HatchCoaming top, Y 6; buried=0 over the coaming)
>>>>>>> REPLACE

### R148 — Fight walkthrough step 6: the guide goes on to Treasure (#40)
<<<<<<< FIND
   - The Guide snippet reads Off within 1 s. TutorialPanel hides within 4 s.
=======
   - [M4, cycle 11] Within 2 s: GuideChain Treasure, GuideStep 1, and GuideCue not Off (World:HelmPedestal once standing aboard). TutorialPanel shows 5/5, then 1/6 within Ui.ToastSeconds + 1 s. (Before M4, the guide read Off within 1 s and the panel hid within 4 s.)
>>>>>>> REPLACE

### R149 — M2 Guide reads, rows 5-6 (#40)
<<<<<<< FIND
| 5-6 | Fight 5 → Off | Button:FireButton, or Wait while reloading → Off at FightComplete | |
=======
| 5-6 | Fight 5 → Treasure 1 | Button:FireButton, or Wait while reloading → Treasure 1 at FightComplete [M4] | |
>>>>>>> REPLACE

### R150 — M2 Guide reads, rows 7-9 (#40)
<<<<<<< FIND
| 7-9 | Off | Off | the fight is complete |
=======
| 7-9 | Treasure 1 [M4] | standing: World:HelmPedestal; at the helm: the sail prep (Button:AnchorButton, then Button:SailUpButton) | the fight is complete and the treasure chain runs (before M4: Off) |
>>>>>>> REPLACE

### R151 — Treasure snippet: the shipChests counter (#6)
<<<<<<< FIND
local chests = {}
=======
local chests = {}
local shipChests = 0
>>>>>>> REPLACE

### R152 — Treasure snippet: count chests on the ship (#6)
<<<<<<< FIND
"loot" else "other"
=======
"loot" else "other"; if where == "ship" then shipChests += 1 end
>>>>>>> REPLACE

### R153 — Treasure snippet: print the base bottom (#14)
<<<<<<< FIND
base.Position.X, base.Position.Y, base.Position.Z,
=======
base.Position.X, base.Position.Y - base.Size.Y / 2, base.Position.Z,
>>>>>>> REPLACE

### R154 — Treasure snippet: the format string (#6)
<<<<<<< FIND
| parts=%d welds=%d owner=%s stripe=%s port=%s |
=======
| parts=%d welds=%d shipChests=%d owner=%s stripe=%s port=%s |
>>>>>>> REPLACE

### R155 — Treasure snippet: the arguments (#6)
<<<<<<< FIND
parts, welds, if hr then
=======
parts, welds, shipChests, if hr then
>>>>>>> REPLACE

### R156 — Treasure snippet: expected reads (#6, #14)
<<<<<<< FIND
- The expected ship reads are `parts = 179 + 2 × rack chests`, `welds = parts − 5 − rack chests`, and `owner=server`.
=======
- The expected ship reads are `parts = 179 + 2 × shipChests`, `welds = parts − 5 − shipChests`, and `owner=server`.
  - `shipChests` counts every Chest-tagged Base under the ship, whatever its Holder: "rack", or "banked" during the lid pop, which lasts up to (n−1) × 0.3 + 0.6 s after a bank.
  - Each chest line prints the Base's bottom Y (`Position.Y − Size.Y / 2`), which is the base-bottom value the drills read.
>>>>>>> REPLACE

### R157 — Drill T0: the pure migration check (brief 2a, #31)
<<<<<<< FIND
- **T1. Fresh boot** (no Dev attribute). Within 10 s:
=======
- **T0. The migration, pure** (Edit, read-only; no store call; the luau-scripter and the Game Master).
  - `execute_luau` (Edit) requires `ServerScriptService.Services.PlayerSchema` and runs `MIGRATIONS[1]` on three fresh tables:
    - (a) the v1 sample `{SCHEMA_VERSION=1, doubloons=120, loginDay=20000, loginStreak=2, ownedCosmetics={HarborBlue=true, Mint=true}, stats={chestsBanked=3}}`;
    - (b) the output of (a), run again;
    - (c) sample (a) with `dailyClaims = "junk"`.
  - Expect:
    - each call returns a table, and the three maps are tables;
    - (a) has `dailyClaims.Streak = 20000`, and every v1 field keeps its value: doubloons 120, loginDay 20000, loginStreak 2, Mint true, and SCHEMA_VERSION still 1 (the migration never writes the version);
    - (b) equals (a) field by field (idempotent);
    - (c) has `dailyClaims` as a table with Streak 20000;
    - the module reads `SCHEMA_VERSION == 2`, and `#MIGRATIONS == 1`.
- **T1. Fresh boot** (no Dev attribute). Within 10 s:
>>>>>>> REPLACE

### R158 — Drill T2: the restored guide read (#37)
<<<<<<< FIND
- **T2. The chain starts.** Rejoin with `{"tutorialComplete":true,"fightComplete":true}`. Within 3 s: `tStep=1 tDone=false`; `compass=Isle` once aboard; Client `ShipwrightBeacon.Enabled = false`; and at the helm GuideCue is not Off.
=======
- **T2. The chain starts.** Rejoin with `{"tutorialComplete":true,"fightComplete":true}`. Within 3 s: `tStep=1 tDone=false`; `compass=Isle` once aboard; Client `ShipwrightBeacon.Enabled = false`; and at the helm GuideCue is not Off.
  - Round 2, the restored post-fight snapshot: within 3 s of the Rejoin, the Client Guide snippet reads GuideChain "Treasure" and GuideStep 1.
  - Once aboard, GuideCue is not "Wait": World:HelmPedestal while standing, Button:AnchorButton or Button:SailUpButton at the helm.
>>>>>>> REPLACE

### R159 — Drill T3: the grant-time claim (brief 2b, #3)
<<<<<<< FIND
  - Rejoin with no seed: again `cargo=1 value=100` (unbanked, so offered again) and `doubloons=120`.
=======
  - Session (the grant-time claim, brief 2b): `dailyClaims.Streak` = today, `loginDay` = today and `loginStreak` 1.
  - Within 8 s, `PeekStore` (save-soon) shows `"SCHEMA_VERSION":2`, `"dailyClaims":{"Streak":<today>}`, `"upgrades":[]` and `"records":[]`. An empty map encodes as `[]`.
  - Rejoin with no seed: `cargo=0` and `doubloons=120`. The claim is already written, and the unbanked gift went with the leave.
>>>>>>> REPLACE

### R160 — Drill T6: the scripter's own baseline (#9)
<<<<<<< FIND
- **T6. Bad numbers.** `UpdateProbe` with `nan`, `negative` and `fraction` each returns "refused", and Session still shows `doubloons 70`.
=======
- **T6. Bad numbers.** `UpdateProbe` with `nan`, `negative` and `fraction` each returns "refused", and Session still shows `doubloons 70`. In the scripter's own run, which skips T4, Session instead shows the doubloons it read before the probes.
>>>>>>> REPLACE

### R161 — Drill T7: a dev chest on the rack (#3, #10)
<<<<<<< FIND
  - The ship spawned anchored inside the BankZone (`moored=Harbor`), holding T3's gift.
=======
  - The ship spawned anchored inside the BankZone (`moored=Harbor`) with an empty rack, because T3's second Rejoin took the gift away.
  - Run Dev `GiveChest <name> Small 1`: it returns "given", and the snippet reads `cargo=1 value=50`.
>>>>>>> REPLACE

### R162 — Drill T7: read the pop after the fact (#5)
<<<<<<< FIND
  - Within 3 s: `doubloons=170 cargo=0 banked=2`, and each chest's `LidMotor.C0` has changed. Within 2 s more, no Chest is on the ship.
=======
  - Within 3 s: `doubloons=120 cargo=0 banked=2`, and Dev `Bank` shows `lastBankPops = 1`. The pop is read after the fact, because the chest can be gone before any read.
  - Within 2 s more: `shipChests=0` and `parts=179`.
>>>>>>> REPLACE

### R163 — Drill T7: the bank does not touch the claim (brief 2b)
<<<<<<< FIND
  - Session: `loginDay` = today and `loginStreak 1`. `PeekStore` shows them within 8 s.
=======
  - Session: the bank leaves `loginDay`, `loginStreak` and `dailyClaims` unchanged, because credit writes only doubloons and the stats. `PeekStore` shows `"doubloons":120` within 8 s.
>>>>>>> REPLACE

### R164 — Drill T8: the claim is saved before the Unsaved step (#3)
<<<<<<< FIND
  - Set `DevDayOffset = 1`, then Rejoin. The gift reads `value=125` (day 2).
=======
  - Set `DevDayOffset = 1`, then Rejoin. The gift reads `value=125` (day 2), and Session shows `dailyClaims.Streak` = today (the offset day) and `loginStreak 2`.
  - Wait until `PeekStore` shows that claim (save-soon, within 8 s) before the next bullet.
>>>>>>> REPLACE

### R165 — Drill T8: doubloons are unchanged
<<<<<<< FIND
with `cargo=1 doubloons=170` unchanged.
=======
with `cargo=1 doubloons=120` unchanged.
>>>>>>> REPLACE

### R166 — Drill T8: no re-offer after Unsaved (#3)
<<<<<<< FIND
  - Rejoin (Ready) and bank it: `doubloons=295 loginStreak=2`.
=======
  - Rejoin (Ready): `cargo=0` and `doubloons=120`. The claim was written at grant time and saved, so the same day brings no second gift (brief 2b), and the refused bank lost nothing.
>>>>>>> REPLACE

### R167 — Drill T9: a gap resets the streak (#3)
<<<<<<< FIND
  - `DevDayOffset = 3` and Rejoin: the gift reads `value=100` (a gap). Bank it: `loginStreak=1`.
=======
  - `DevDayOffset = 3` and Rejoin: the gift reads `value=100` (a gap: the last claim is two days back). Session shows `loginStreak 1` and `dailyClaims.Streak` = today.
>>>>>>> REPLACE

### R168 — Drill T9: a claim ahead of today (#3)
<<<<<<< FIND
  - `DevDayOffset = 0` and Rejoin: `cargo=0` (loginDay is ahead of today, so no gift).
=======
  - `DevDayOffset = 0` and Rejoin: `cargo=0` (`dailyClaims.Streak` is ahead of today, so no gift).
>>>>>>> REPLACE

### R169 — Drill T10: pick a present chest (#11, #10)
<<<<<<< FIND
  - Teleport to (−380, 9, −725) and trigger the nearest chest's PickupPrompt: `carrying=true walk=12.8`, with the chest `Holder=carried /carry` within 3 studs of the root.
=======
  - Read the Treasure snippet's chest list and pick a `Holder=spawn` chest. Teleport to its stand point: 5 studs from its Base toward `Treasure.FacePoint` (−380, 6, −713), flat, at Y 9, as in Navigation (M4). For the (0,+30) spawn that is (−380, 9, −725).
  - Trigger its PickupPrompt: `carrying=true walk=12.8`, with the chest `Holder=carried /carry` within 3 studs of the root.
  - Take a screen_capture of the carry pose (R15) for the ui-designer.
>>>>>>> REPLACE

### R170 — Drill T11: clear the claims in the seed (#3, #31)
<<<<<<< FIND
  - Rejoin with `{"tutorialComplete":true,"fightComplete":true,"doubloons":120,"loginDay":0,"loginStreak":0,"stats":{"chestsBanked":1,"valueBanked":120,"voyagesBanked":1}}`. `DevDayOffset` must already be cleared (T9). Expect `cargo=1 value=100` (not banked).
=======
  - Rejoin with `{"tutorialComplete":true,"fightComplete":true,"doubloons":120,"loginDay":0,"loginStreak":0,"dailyClaims":{},"stats":{"chestsBanked":1,"valueBanked":120,"voyagesBanked":1}}`. The `{}` clears the stored claims. `DevDayOffset` must already be cleared (T9). Expect `cargo=1 value=100` (not banked).
>>>>>>> REPLACE

### R171 — Drill T11: no second gift after the Rejoin (#3)
<<<<<<< FIND
  - Rejoin: that rack is gone and the gift is offered again.
=======
  - Rejoin: that rack is gone, and `cargo=0`, because today's gift was claimed at grant time.
>>>>>>> REPLACE

### R172 — Drills T12-T14 and the drill footer (#10, #31, brief 2a)
<<<<<<< FIND
Then stop play and clear DevSeedJson and DevDayOffset. T4, T5, T7, T8 and T10 are HIGH if they miss.
=======
- **T12. Captures for the ui-designer** (with AgentControl).
  - Run Dev `GiveChest <name> Gilded 2` ("given").
  - Teleport onto BoardPoint and walk `{ (3, 8, 3), (3, 8, −2) }`.
  - Run Dev `PopLid <name> 2` ("popped").
  - Aim with the Camera yaw snippet toward the rack at (0, 6, −20), and take a screen_capture: a Gilded lid open on a middle slot.
  - Then Rejoin. The rack clears, and the snippet reads `cargo=0`.
- **T13. A stored v1 profile migrates** (the schema drill, brief 2a).
  - Rejoin with mode "raw" and the seed `{"SCHEMA_VERSION":1,"doubloons":120,"tutorialComplete":true,"fightComplete":true,"loginDay":<today>,"loginStreak":1,"stats":{"chestsBanked":1,"valueBanked":120,"voyagesBanked":1}}`, with `<today>` computed in the same Server call.
  - Within 8 s:
    - Session `outcome` reads "Loaded", and the snippet reads `data=Ready`;
    - `PeekStore` shows the migrated value the acquire wrote: `"SCHEMA_VERSION":2`, `"dailyClaims":{"Streak":<today>}`, `"upgrades":[]`, `"records":[]`, `"doubloons":120` and `"loginDay":<today>`;
    - `cargo=0`, because MIGRATIONS[1] carried the v1 claim, so there is no second gift today.
- **T14. A newer profile is never written.**
  - Rejoin with mode "raw" and `{"SCHEMA_VERSION":3,"doubloons":999,"tutorialComplete":true,"fightComplete":true,"stats":{"chestsBanked":1}}`.
  - Within 8 s: Session `outcome` "Newer", `data=Unsaved`, `doubloons=999` (the display copy), and no gift.
  - Run Dev `GiveChest <name> Small 1`, walk to the hatch stand point as in T7, and trigger BankPrompt. Expect the Toast "Can't bank right now: your progress isn't saving", with `cargo=1` and `doubloons=999` unchanged.
  - `PeekStore` shows `"SCHEMA_VERSION":3` and `"doubloons":999`, both before and after a plain Rejoin.

Then stop play and clear DevSeedJson and DevDayOffset.
- T0, T4, T5, T7, T8, T10, T13 and T14 are HIGH if they miss. T12 is a capture, not a pass/fail read.
- `today` in every drill is `math.floor(os.time() / 86400)` plus any DevDayOffset, read in the same Server call.
>>>>>>> REPLACE

### R173 — Part A step 6: the isle landing cue (#38)
<<<<<<< FIND
   - Within 2 s: `carrying=true walk=12.8 tStep=4`; the chest reads `/carry` within 4 studs; Client `DropButton.Visible = true` and `ReturnButton.Visible = false`.
=======
   - Within 2 s: `carrying=true walk=12.8 tStep=4`; the chest reads `/carry` within 4 studs; Client `DropButton.Visible = true` and `ReturnButton.Visible = false`.
   - Client (round 2): GuideLayer's GuideCue reads "World:IsleLanding", and GuideWorldPoint's X and Z are within 1 stud of `Workspace.Map.TreasureIsle.IsleLanding.Bollard`'s.
>>>>>>> REPLACE

### R174 — Part A step 10: beacon timing (#13)
<<<<<<< FIND
    - 5 s after the bank: Client `ShipwrightBeacon.Enabled = true`.
=======
    - Within 7 s of the bank (the 4 s delay, one TutorialService tick, replication, and the read): Client `ShipwrightBeacon.Enabled = true`.
>>>>>>> REPLACE

### R175 — Part A step 12: the layout read, and step 12b (#1, #36, #50)
<<<<<<< FIND
Client: `Options.Mint.Check.Visible = true`, and BuyButton is hidden.
=======
Client: `Options.Mint.Check.Visible = true`, and BuyButton is hidden.
    - Layout (round 2), a Client read with the HullStripe tab shown. Options holds 7 tiles, and for each tile:
      - `AbsolutePosition.X + AbsoluteSize.X <= Panel.AbsolutePosition.X + Panel.AbsoluteSize.X + 1`;
      - `AbsoluteSize.Y >= 0.12 ×` the screen height.
12b. **Equip through the new tile handler.**
    - Click `Panel.Options.CoralRed` (free). Within 1 s: `stripe=CoralRed`, BuyButton hidden, and no SelectedRing visible.
    - Then click `Panel.Options.Mint` (owned now). Within 1 s: `stripe=Mint`, with `doubloons` unchanged.
>>>>>>> REPLACE

### R176 — Part B session 2: no second gift (#3, #25)
<<<<<<< FIND
   - Start play. Within 35 s: `doubloons=150`, `owned` contains Midnight, `stripe=Midnight`, `banked=2`, `cargo=0` (no second gift today), and Session shows `loginDay` = today with `loginStreak 1`.
=======
   - Start play. Within 35 s, expect:
     - `doubloons=150`, `owned` contains Midnight, `stripe=Midnight` and `banked=2`;
     - `cargo=0`: no second gift today, because session 1 claimed it at grant time;
     - Session shows `dailyClaims.Streak` = today, `loginDay` = today and `loginStreak 1`;
     - `PeekStore` shows `"SCHEMA_VERSION":2`.
>>>>>>> REPLACE

### R177 — Call 3: the panel order, the replaced M2 reads, and no Go ashore in M1 (#39, #40, #44)
<<<<<<< FIND
- `TutorialPanel.StepCounter.Text` reads "1/6" once the fight row hides;
=======
- `TutorialPanel.StepCounter.Text` reads "5/5" at the sink, then "1/6" within `Ui.ToastSeconds` + 1 s. The fight row shows first (HudController, TutorialPanel order);
- M2 step 6 reads as patched in the Fight walkthrough: within 2 s, GuideChain Treasure, GuideStep 1, and GuideCue not Off. TutorialPanel shows 5/5, then 1/6;
- the M2 Guide reads table uses the patched rows 5-6 ("→ Treasure 1 at FightComplete") and 7-9 ("Treasure 1");
- at M1 steps 1-3, your ship is moored at its berth inside the BankZone, and `ShipHud.ActionButton.Text` never reads "👣 Go ashore" (WhenAshore needs FightComplete);
>>>>>>> REPLACE

### R178 — Abort line: define shipChests (#6)
<<<<<<< FIND
- `parts` other than 179 + 2 × rack chests (or +1 with an emblem) while the ship exists, or `welds ~= parts − 5 − rack chests`;
=======
- `parts` other than 179 + 2 × shipChests (or +1 with an emblem) while the ship exists, or `welds ~= parts − 5 − shipChests`. `shipChests` is a snippet field that counts every Chest-tagged Base under the ship, whatever its Holder (rack, or banked during the lid pop);
>>>>>>> REPLACE

### R179 — Risk: the cargo dupe rules (brief 2b)
<<<<<<< FIND
    - the gift is credited only by banking it, and banking sets `loginDay`;
=======
    - the gift is claimed at grant time (`dailyClaims.Streak`, in the same update that decides it) and credited only by banking it. A rejoin the same day gets no second gift;
>>>>>>> REPLACE

### R180 — Risk: data-loss decisions, the schema line
<<<<<<< FIND
    - the saved shape sits in PlayerSchema under schema-guard (S0/S1 now; S2/S3 once a snapshot step exists).
=======
    - the saved shape sits in PlayerSchema under schema-guard. S0-S3 are live since the v105 snapshot, and the schema is v2 from cycle 11.
>>>>>>> REPLACE

### R181 — Risk: the S2/S3 inert entry is resolved (#24)
<<<<<<< FIND
- **MEDIUM [M3]: schema-guard S2 and S3 are inert on Hold Fast.**
=======
- **Resolved (f7d84f7, cycle 11): schema-guard S2 and S3 were inert on Hold Fast.**
  - The Game Master now records the snapshot after each STAGED (v1 da333170be26db25 for v105).
  - Until cycle 11's v2 baseline is recorded, S2 cannot fire on a further v2 edit, so the reviewer diffs PlayerSchema by hand.
  - The history:
>>>>>>> REPLACE

### R182 — Risk: the doubloon proof, and the new schema, sink and pickupPos risks (#30, #33, #34)
<<<<<<< FIND
  - Proof: drills T4-T8 and Part B.
=======
  - Proof: drills T4-T8, T13, T14 and Part B.
- **HIGH [M4]: the v1 → v2 schema step (brief 2a).**
  - It is one-way. Once any v2 profile is written, every v1 build loads it as Newer. A v1 build is a restore to v105 or earlier, or an old server still running after the publish. On such a build the profile is:
    - read-only, with DataState Unsaved;
    - refused at the bank with NotSavingBank;
    - given no gift.
  - Nothing is corrupted, but banks made there are lost.
  - Decisions:
    - `MIGRATIONS[1]` is additive, idempotent and total, and always returns the table;
    - a migration that returns a non-table is Failed and never written;
    - reconcile keeps unknown map Ids and clamps values;
    - update commits only reconcile-clean drafts;
    - the store name stays `HoldFastPlayer_v1`.
  - Rollback: a restore to v105 or earlier after v2 profiles exist is Aiden's call, with this cost stated in the cycle report's ROLLBACK line. After the Path B publish, old stage servers are shut down (WAITING ON AIDEN).
  - Proof: T0 (pure), T13 (a stored v1 loads as v2), T14 (a v3 stays Newer and unwritten), schema-guard S0-S3 clean, and the reviewer's diff.
- **LOW [M4]: a harbor sink carries isle chests home.**
  - A ship moored on the isle's north side (z ≈ -550) sits about 40 studs outside SparringWaters' edge. A sink there restores the rack at the berth through stowInto, skipping the stow's anti-teleport check.
  - It is not a dupe (one holder, no profile write), only a shortcut. It is recorded as M4 kindness in decisions.md, and M5 floats cargo on an OpenSea sink.
- **LOW [M4]: a nil pickupPos.**
  - Gift and dev chests have no pickupPos. Stow check 9 and the death stow refuse them and the chest floats, so nothing ever subtracts a nil.
  - This is unreachable in M4, where no rack chest can be lifted. It becomes live with M5 steal and Charts.
>>>>>>> REPLACE

### R183 — Risk: the lid clip is judged on T12's capture (#10)
<<<<<<< FIND
`Bank.LidOpenDeg` is 80, and the ui-designer checks one middle-slot Gilded pop.
=======
`Bank.LidOpenDeg` is 80. The ui-designer judges drill T12's capture of a Gilded lid on middle Slot2 (DevHooks GiveChest and PopLid).
>>>>>>> REPLACE

### R184 — Risk: the carry pose, and R6 untested (#10)
<<<<<<< FIND
- **LOW [M4]: the carry pose.** `Cargo.CarryOffset` is judged on R15 and R6 captures; a clipping avatar is a Balance tweak.
=======
- **LOW [M4]: the carry pose.** `Cargo.CarryOffset` is judged on drill T10's R15 capture; a clipping avatar is a Balance tweak.
  - R6 is untested: the avatar type is not pinned, and switching it is a Game Settings action.
  - The weld joins the HumanoidRootPart, which is 2x2x1 on both rigs, so the offset should carry over.
>>>>>>> REPLACE

### R185 — WAITING ON AIDEN: the stage-server shutdown (#30)
<<<<<<< FIND
- None (cycle 11 raises no new gate)
=======
- { "gate": "studio_ui", "ask": "After the Path B publish of the cycle-11 build (PlayerSchema v2), shut down any stage servers still running the old build, or use 'Migrate to latest update', so that no v1 server meets a v2 profile (it would show the profile read-only and lose that session's banks).", "since": "2026-09-28" }
>>>>>>> REPLACE

### R186 — WAITING ON AIDEN: intro line
<<<<<<< FIND
Cycle 11 (M4) raises nothing. For Aiden's information:
=======
Cycle 11 (M4) raises only the studio_ui entry above. For Aiden's information:
>>>>>>> REPLACE

### R187 — WAITING ON AIDEN: his profile and the brief
<<<<<<< FIND
- If his real `HoldFastPlayer_v1` profile exists from v105, it loads unchanged: M3 looks stay free and the schema is untouched.
=======
- If his real `HoldFastPlayer_v1` profile exists from v105, it migrates to schema v2 at its next load: three empty maps are added and nothing is removed. M3 looks stay free. A later restore to v105 would show it read-only.
- Section 2 of his content-expansion brief (2026-09-28) is folded in:
  - schema v2 with the generic maps;
  - the gift claimed at grant time;
  - the DailyCharts row shape for cycle 12;
  - the new milestone order;
  - the Hold note.
- None of these is a gate.
>>>>>>> REPLACE

=== DECISION SUMMARY ===

**Brief section 2**

| Item | Verdict | Where and how |
|---|---|---|
| a. Schema v2 | Folded | R1, R2, R7, R14, R22-R27, R47-R49, R73-R77, R82-R86, R99-R100, R114-R122, R125, R131, R157, R159, R172, R176, R182 |

What item a changes:
- PlayerSchema has the exact line `local SCHEMA_VERSION = 2`.
- It gains the maps `dailyClaims`, `upgrades` and `records`, and an explicit `MIGRATIONS[1]`. The migration is additive, idempotent and total, and writes only inside the new maps.
- The "Every field through M6" line is struck.
- Reconcile uses `WHOLE_MAP_FIELDS`: unknown Ids are kept and values are clamped to max(0, floor(x)).
- The loader migrates v1 to v2, keeps v3+ as Newer, and treats a migration that returns a non-table as Failed.
- The schema-guard expectation is: S1 reads 2; no S2 or S3 (`hasMigrationFrom` matches `MIGRATIONS[1] = function`).
- The playtester (Test 1) and the reviewer expect `local SCHEMA_VERSION = 2`.
- Game Master drills T0 (pure), T13 (a stored v1 migrates) and T14 (a v3 stays Newer).

| Item | Verdict | Where and how |
|---|---|---|
| b. One daily-claim mechanism | Folded | R11, R19, R35-R43, R66, R80, R123, R159-R171 |
| c. DailyCharts row shape | Folded | R12, R72, R126, R136, R144 |
| d. Progression Arc and Build Order | Folded | R113, R137, R144-R146 |
| e. Rack and Hold | Folded | R14, R72 |

Notes on items b to e:
- **b.**
  - `BankService.grantGift` writes `dailyClaims.Streak = today` inside the same `PlayerData.update` that decides the gift. The chest is stowed in the same frame, only when the update applied (the `applied` flag).
  - A full rack grants and claims nothing and sends the toast "Hold full, bank first" (RackFull's text is now the brief's wording).
- **c.**
  - The shape is `{DayMod, IsleId, DigSpotId, BonusTypeId}`.
  - Decided explicitly: M4's Content gets no DailyCharts table. "No reader in M4" plus the "every new row has a reader" rule mean an empty table would add risk for no gain, and Test 3 now asserts that no such table exists.
- **d.**
  - Lines for Charts (cycle 12), the M5 friends-routing hard requirement, Hold, M7 and M8, in the order of section 1.
  - M6 floats on gate #8.
- **e.**
  - The rack stays at 6 slots.
  - Hold rows go in `Content.HoldUpgrades` (no productKey), never in ownedCosmetics or ownedWeapons. Nothing else is added for Hold.

**Round-2 findings**

| # | Finding | Verdict | How it was folded, or why rejected | Patches |
|---|---|---|---|---|
| 1 | Shipwright tiles overflow the panel | Folded, via #36's mechanism | The fixed template size `(1/7,1)` is rejected: a script-set `1/max(#rows,4)` sizes every tab correctly without shrinking the 4- and 5-row tabs. The ScrollingFrame fallback is not needed. | R58, R90, R93, R96, R128, R175 |
| 2 | Schema statements contradict brief 2a | Folded | All roughly 13 places are rewritten together. Map validation comes from #27's rule plus #23's `reconcileWholeMap`. | |
| 3 | Gift design contradicts brief 2b | Folded | loginStreak moves to grant time too, so credit no longer touches the gift. T3, T7, T8, T9 and T11 are rewritten. | R35-R43, R159-R171 |
| 4 | Charts milestone and row shape | Folded | See brief item c. | |
| 5 | The lid pop cannot be read in time | Folded, option 1 | Through a separate DevHooks "Bank" op, because CargoService cannot require BankService. | R21, R39, R44, R162 |
| 6 | "Rack chests" undefined | Folded | A `shipChests` field is added to the snippet. | R151-R156, R178 |
| 7 | Tag count includes the backup template | Folded | | R129 |
| 8 | The playtester clones the template | Folded | m4d reads the template in place. | R127, R139, R140 |
| 9 | The scripter cannot run AgentControl drills | Folded, variant of (b) | The scripter runs T0, T1, T3, T6 and T11. T2, T5, T8 and T9 from the finding's list need movement or depend on T4/T7 state. luau-scripter.md:254-256 forbids it installing the helpers. | R13, R118, R160 |
| 10 | The ui-designer cannot make the captures | Folded | GiveChest/devGive, plus a PopLid op so the lid stays open long enough to capture. T12 is added, T10 takes the R15 capture, and the Game Master runs both before step 5. R6 is recorded as untested (Risk LOW) and not raised as a gate, because nothing needs it. | |
| 11 | T10 teleports to a point that may be empty | Folded | | R169 |
| 12 | Script count reads 37 | Folded | | R125 |
| 13 | 5 s beacon read has no margin | Folded | Changed to 7 s. | R174 |
| 14 | The snippet prints the base centre | Folded | The snippet now prints the base bottom, so the T1 and T10 texts stay correct. | R153 |
| 15 | TREASURE declared after SHIP_TARGETS | Folded | | R60 |
| 16 | MooredAt goes stale while the owner is dead | Folded | | R45, R102 |
| 17 | m4s header, missing assert, "20k" | Folded | | R141, R142, R87 |
| 18 | Isle Parts: anchoring and material unspecified | Folded | Material is SmoothPlastic, per the voxel/Shore convention, not Sand or Grass. m4w checks anchoring. | R88, R143 |
| 19 | Dev op descriptions list only M3 fields | Folded | | R30, R31 |
| 20 | `bankable` undefined in the snapshot | Folded | | R59 |
| 21 | Changelog and historical text | Folded | | R6, R110-R112 |
| 22 | A migration returning nil wipes a profile | Folded | Confirmed at PlayerData.luau:614. | R23, R25 |
| 23 | Reconcile copies map entries verbatim | Folded | Confirmed at :226-265; SET_FIELDS at :97 keeps only `true`. | R26 |
| 24 | "Unchanged" proofs fail by design | Folded | Includes "keep do-not-re-record" and "keep store name v1". | R84-R86, R114-R122 |
| 25 | Naive grant-time claim has five traps | Folded, all five | grantGift lives in BankService, so there is no require cycle; an applied flag; the draft is the source; the save-soon keys; no Streak branch in credit; the allowlist and greps. | |
| 26 | Exact MIGRATIONS[1] content | Folded exactly | | R23 |
| 27 | Draft validation has holes | Folded | Every existing writer produces a reconcile-clean draft, so no false refusal. | R27 |
| 28 | A negative price mints doubloons | Folded | credit is module-local. | R37, R40, R42 |
| 29 | Buy grant hardcodes ownedCosmetics | Folded | Grant into `slot.OwnedSet`, a Content assert, and SET_FIELDS save-soon. | R51, R52, R63, R69 |
| 30 | Newer profiles after a rollback | Folded | Risk, ROLLBACK line, decisions.md, and a studio_ui entry. | R133, R135, R182, R185 |
| 31 | The migration never runs in a drill | Folded | T0, SeedRaw, T13, T14, and the map fields in mergeSeed and devSession. | |
| 32 | Retry overwrites a sooner save stamp | Folded | | R29 |
| 33 | A sink carries isle chests home | Folded, option 1 | Recorded in Risk and decisions.md. | R135, R182 |
| 34 | A nil pickupPos throws | Folded | | R32, R33, R182 |
| 35 | Greps hit the allowed exceptions | Folded | | R81 |
| 36 | Tiles overflow the panel (client view) | Folded | | R58 |
| 37 | The guide returns early after FightComplete | Folded, all 9 points | Confirmed at GuideView.luau:1038-1047, 1543-1547 and 1601. | R59, R61, R62, R158 |
| 38 | World:IsleLanding has no world kind | Folded | Confirmed at GuideView.luau:1245-1285. The read moves to Part A step 6: in T10 the chain is already complete, so the guide is Off. | R61, R173 |
| 39 | The panel skips 5/5 | Folded | | R57, R177 |
| 40 | Call 3 replays M3 guide reads | Folded | The Fight walkthrough and the table rows are patched. The "M1 row-11" part is rejected: at unseeded M1 step 11 FightComplete is false, so `FightEnabled = false` still yields Off. | R148-R150, R177 |
| 41 | Capstan stand point is on the coaming | Folded, trail row 6 only | The camera-yaw lines are left alone, because yaw ignores Y. The Test 4 route check is rejected: Test 4 runs in Edit and the route is a runtime client computation. Call 3's row 6 already reads the route and now also buried=0. | R147 |
| 42 | Wallet and cargo labels too small | Folded | A fallback is recorded for the AnchorButton pointer overlap. | R89, R91, R92, R94, R96 |
| 43 | Brief a-c conflicts | Folded | See brief items a-c. | |
| 44 | Go ashore shows during M1 | Folded | | R53, R55, R177 |
| 45 | Carriers at the helm and cannons | Folded | m4c sets WhenEmptyHanded on 5 prompts, with an assert; CannonService refuses a carrier; Cargo_Drop checks SeatPart; Test 6 checks the attribute. | R138, R54, R103, R64, R130 |
| 46 | Controller listeners not named | Folded | Confirmed at ShipwrightController:592-612. | R58, R106 |
| 47 | PriceLabel layout | Folded | | R90, R93 |
| 48 | clear() leaves WalkSpeed low | Folded | | R34 |
| 49 | The ship finder competes on the isle | Folded | | R56, R105 |
| 50 | The tile handler is not re-read | Folded | | R175 |
| 51 | Historical text contradicts M4 | Folded | | R3-R5, R109-R112 |

=== WAITING ON AIDEN ===
- { "gate": "studio_ui", "ask": "After the Path B publish of the cycle-11 build (PlayerSchema v2), shut down any stage servers still running the old build, or use 'Migrate to latest update', so that no v1 server meets a v2 profile (it would show the profile read-only and lose that session's banks).", "since": "2026-09-28" }

PATCHES COMPLETE