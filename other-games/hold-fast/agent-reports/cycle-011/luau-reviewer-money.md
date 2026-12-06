=== REVIEW REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-reviewer-money.md
Architecture: gamemaster/architecture.md (M4 Treasure revision plus the U-patches, commit 6a851ec)
Task: code review round 1 of cycle 11 (M4 Treasure), MONEY AND DATA scope: PlayerSchema v2, PlayerData, BankService, DayMath, Shipwright_Buy, the update call sites in TutorialService and HullService, and the Main DevHooks M4 ops.
Scope: MEDIUM — 6 scripts read in full (2979 lines: PlayerSchema 107, PlayerData 1613, BankService 433, DayMath 15, ShipwrightService 342, Main 469), 14 integration points checked; out of scope: CargoService, TreasureSpawner and BoardingService internals (the cargo/server reviewer) and every client script (the client/guide reviewer). CargoService was read only at the functions BankService calls.
Completeness: every in-scope script was read to its last line. Studio line counts and byte sizes match the mirror (ed5239e) for all 8 files touched: PlayerSchema 2245, PlayerData 52179, BankService 15444, DayMath 495, ShipwrightService 11635, TutorialService 15663, HullService 23928 and Main 19805 bytes. TutorialService and HullService were read at the update call sites, as scoped: TutorialService 60-120, 265-285 and 340-441 plus its full diff; HullService 395-440 plus its full diff, which is one comment line. Lines are cited with script_read (Studio); mirror line numbers equal Source line numbers.
Play session: none (get_studio_state: Edit only); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-prereview.json: 36 files, blocking 0, findings [].
- remote-audit 0, exploit-lint 0, content-lint 0, selene 0, stylua 0.
- schema-guard 0 against .schema-snapshot.json v1 da333170be26db25 (new hash 36631f4f719c5d56). This matches the static read:
  - S1: PlayerSchema:4 is exactly `local SCHEMA_VERSION = 2`, and no other text in the file reads `SCHEMA_VERSION = <digit>`. DEFAULTS:53 is `SCHEMA_VERSION = SCHEMA_VERSION`.
  - S3: `MIGRATIONS[1] = function` is at :86.
  - F1: 0 for PlayerSchema.luau. That matters once v2 is baselined.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place. script_grep finds 0 hits for MarketplaceService, ProcessReceipt and PurchaseFinished. Doubloons are earned only (BankService.credit), and the only spend is Shipwright_Buy on earned doubloons. Nothing is sold for Robux.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no paid trading.
  - Chests are free world pickups with fixed, visible values (Content TreasureTypes; the PickupPrompt ObjectText shows the value before pickup).
  - Cargo is never tradable. CargoService.clear destroys every item of a leaving player.
  - script_grep finds 0 PolicyService hits, which is correct.
- Free text between players: no TextBox anywhere in the place (an Edit census of game:GetDescendants() counts 0).
- Client-supplied amount/reward/position/outcome: none.
  - Shipwright_Buy takes only slotIndex and optionIndex, as indices. They are type, NaN, whole and range checked in ShipwrightService.lookRow:179-201.
  - The price comes from Content (`row.PriceDoubloons`, :235), and the payout comes from server-held cargo values (BankService:237-248).
  - BankPrompt carries no client payload.

VERIFIED CORRECT:
- Security:
  - Shipwright_Buy (ShipwrightService.onBuy:210-276) runs the Data Flow's ten checks in order, silent unless noted:
    1. `RateLimiter.allow(player, "Shipwright_Buy")` is the first call, on the raw payload (:211; Balance.RemoteCooldowns.Shipwright_Buy 0.5).
    2. lookRow (:214): typeof number, x == x, x % 1 == 0 (±inf gives NaN % 1 and is refused), and range.
    3. getCharacter (Health > 0) and SeatPart nil (:218-221).
    4. The server's own `_openAt` plus a fresh distance check against Shipwright.MaxDistance (:222-228).
    5. ServerMode Harbor (:229).
    6. canWrite (:232).
    7. The price is whole and above 0, so a free or default row is never bought (:235-238).
    8. Not isOwned (:239-242).
    9. doubloons >= price, else NeedDoubloons with the shortfall (:243-246).
    10. Own ship not Sinking (:247-250).
  - The connection is written exactly `Remotes.Shipwright_Buy.OnServerEvent:Connect(` (:334), so R1 pairs it.
  - A double tap cannot charge twice, for three reasons:
    - the 0.5 s rate limit;
    - check 8 on the fresh session copy;
    - the grant's own isOwned inside spend's mutator (:254-257). The whole path is synchronous (no yield between check and commit).
  - BankPrompt (BankService.onBankPrompt:203-260) runs its checks in the architecture's order:
    - rate limit (:204; 0.8 s);
    - guard and alive, SeatPart nil (:207-210);
    - owner, not Sinking (:211);
    - `_bankBusy` (:214);
    - not Carrying (:217);
    - isAboard (:220);
    - inReach of the hatch (:223);
    - `landingOf == "Harbor"`, fresh (:226);
    - a non-empty rack (:229-232);
    - canWrite, else NotSavingBank with the cargo kept (:233-236);
    - every value `isWholeAmount` and the sum at most Bank.MaxPayout, else warn and refuse (:237-248).
  - The Equip check 7 isOwned (:146-149) refuses an unowned priced row, so a bought look can only come through Buy.
- Data (the Money list, point by point):
  - Only credit and spend write doubloons. script_grep for `doubloons`: the only server writes are BankService:126 (`+= payout`, credit) and :159 (`-= price`, spend).
    - The named Studio exceptions are PlayerData.devUpdateProbe:1519 (it must be refused) and mergeSeed `base[field]` (DevSeedJson and dev Seed, Studio only).
    - grantGift writes only dailyClaims.Streak, loginDay and loginStreak (:309-311), plus its undo (:323-327).
  - The PlayerData.update call sites are exactly the Player Data writer list:
    - TutorialService.saveFlag:87 (tutorialComplete and fightComplete, true only);
    - HullService:418-423 (`stats.shipsSunk += 1`);
    - ShipwrightService Equip:157-159 (loadout);
    - BankService credit:125, spend:151, grantGift:296 and its undo:323;
    - the dev probe PlayerData:1518.
  - CargoService never calls update. Its only mention is the comment at :6.
  - credit is module-local (`local function credit`, :110; the module is table.freeze'd at :433).
  - The bank is one synchronous block. No yield between rackItems (:229) and takeForBank (:255):
    - update, publishWallet/SetAttribute and warn do not yield;
    - takeForBank (CargoService:916-934) only edits tables and sets attributes, so it has no throw path;
    - takeForBank runs only after credit returns true (:251-255), and `_bankBusy[ship] = true` is set in the same frame (:256);
    - lidBeat clears `_bankBusy` at its end (:194), and onShipDespawning clears it too (:361).
  - credit and spend refuse a bad amount themselves:
    - credit: finite, whole, > 0 and <= MaxPayout (:111-123);
    - spend: finite, whole, > 0 (:138-149).
  - spend re-checks the price (`draft.doubloons < price`, :153) and ownership (the grant, :156) inside the mutator.
    - applied is reset at the mutator's top (:152), and spend returns `updated and applied` (:162).
    - The Shipwright grant mutates the draft only after both of its checks pass, so a false return never leaves a partial write.
    - The grant writes `draft[boughtSlot.OwnedSet]` (:258-263), never a hardcoded set.
  - BankService.init asserts:
    - MaxPayout >= Cargo.MaxSlots × max(max spawnable Value, Streak.Value × (1 + (MaxDays − 1) × DayBonusFactor)) (:398-409): 2400 >= 6 × 400;
    - every PriceDoubloons <= MaxPayout (:410-417).
    - Content independently asserts whole prices (:574), a free Default (:578-579), a priced row only in an owned set (:582), and the 13 M3_FREE_IDS at price 0 (:514-528, :589-591).
  - update commits only a reconcile-clean draft (PlayerData:1187-1193):
    - any reconcile warning refuses the update, with nothing committed, published or marked dirty;
    - the committed value is the reconciled table (:1195);
    - reconcile is idempotent on its own output (numbers clamped, sets and maps rebuilt, a reset slot lands on an owned Default), so a clean profile never self-blocks.
  - Save-soon (:1220-1228) is `math.min(lastSaveAt, os.clock() - AutosaveSeconds + EconomySaveDelaySeconds)`. It has no yield, and a burst coalesces. economyChanged (:576-596) covers doubloons, loginDay, loginStreak, chestsBanked, the SET_FIELDS key sets and every v2 map.
  - A failed or thrown save of a dirty session retries at EconomyRetrySeconds with math.min (autosaveThread:1041-1047).
  - There is no store call on any remote or prompt path:
    - every UpdateAsync/GetAsync is in PlayerData (:642, :842, :1012, :1342, :1380, :1420, :1471), each with a literal `pcall(`;
    - they are reached only from load (joinData's thread), autosave, release/closeAll and the Studio dev ops.
  - PlayerSchema v2:
    - the diff against d12aecc is the version line plus additions only (the Profile type :37-39, DEFAULTS :79-81, MIGRATIONS[1] :86-101);
    - MIGRATIONS[1] is byte-for-byte the architecture's StyLua form;
    - it is total (it type-guards every read; `p` is always a table, because load refuses a non-table first, :716-720), additive (no delete, rename or version write), idempotent (a second run sees Streak non-nil and tables present) and ends with `return p`.
  - The load transform migrates a deep copy (:749). It refuses a non-table migration result as Failed with "migration from v<n> returned <type>" and never writes it (:760-768). A missing migration is Failed (:752-757). A migration that throws is caught by the UpdateAsync pcall and ends Failed.
  - reconcileWholeMap (:250-268):
    - keeps every non-empty string key with a finite number, unknown Ids included;
    - clamps to max(0, floor(x)) with a warning;
    - drops a bad entry with a warning, and turns a non-table into {}.
    - It is wired before the generic table branch (:314-315 before :316).
  - A v1 profile loads as v2: version 1 passes :721-726, is migrated and reconciled, and the acquire writes it with SCHEMA_VERSION 2 (:772-778).
  - A v3+ profile is Newer and never written:
    - the acquire returns nil (:727-734);
    - the session is writable false (:896-899), so markReady gives Unsaved;
    - canWrite is false, so no bank, buy or gift;
    - release skips non-writable sessions (:1114);
    - the save transform refuses non-New/Loaded outcomes (:992-997).
  - grantGift (:268-332) claims at grant time, in the same update that decides the gift:
    - the claim is `dailyClaims.Streak = today`, with loginDay and loginStreak;
    - stowGift runs only when `ok and applied` (:314-317);
    - on a failed stow it undoes the claim only when hasStreakItem is false (:318-328), using the pre-claim values captured inside the mutator;
    - stowGift, placeOnRack, stowInto and ShipRegistry.adoptPart contain no yield, so the claim and the chest land in one frame.
    - One gift and one claim per UTC day: the `last >= today` return (:300-302) and the pre-check hasStreakItem (:283).
  - Grandfathering of an existing v1 profile (for example one v105 created):
    - MIGRATIONS[1] adds the three maps (Streak stays unset, because v1 builds only ever stored loginDay 0);
    - reconcile keeps its loadout, because all 13 M3 rows are price 0 forever (a boot assert), and keeps ownedCosmetics;
    - doubloons stay 0;
    - no reconcile warning arises, so every later update commits;
    - chestsBanked 0 arms TreasureStep 1 and gives no gift until the first bank.
  - The schema change is Aiden's brief 2a (intended), so it raises no schema flag.
  - The Studio store is never the launch store:
    - resolveStore refuses `Data.StoreName` in Studio (:539-543);
    - the tag must match `^[%w_]+$` and be at most 20 characters;
    - the name is at most 50 characters.
  - The Game Master's runtime note "dirty=true after no-seed Rejoins" is confirmed benign:
    - grantGift's same-day update is a committed no-op (the mutator returns at :300-302), so update marks the session dirty (:1196);
    - economyChanged is false, so there is no save-soon;
    - the 120 s autosave runs dirty or not to refresh the lock (:1061-1071), so it makes no extra store call;
    - the only difference is that a failed autosave of that session retries at 30 s instead of 120 s.
    - No change is needed.
- Memory and lifecycle:
  - PlayerData `_sessions[player]` is dropped by release (:1133-1135) and by leaveLoad; `_releasing` is decremented to nil (:1131-1132).
  - BankService:
    - `_lastPops[userId]` is cleared on PlayerRemoving (:428-430). No re-creation after a leave, because ShipRegistry.despawn destroys the ship synchronously, so lidBeat's `model.Parent ~= nil` gate stops the increment;
    - `_bankConnections[ship]` is disconnected and `_bankBusy[ship]` cleared on onShipDespawning (:355-362);
    - bindShip is idempotent and skips AI ships (:336).
  - ShipwrightService `_openAt` is cleared by clear() from Main's leave and by the poll when `player.Parent ~= Players` (:280-302).
  - Main's leave runs CargoService.clear first and the release last (:247-266). `_joined`, `_characterAdded` and `_devBusy` are cleared.
  - init functions are guarded against a second run, so the Heartbeat, PlayerRemoving and BindToClose connections are made once.
- Cross-system:
  - Remotes: Shipwright_Buy and Cargo_Drop exist as RemoteEvents (Edit census: 7 remotes). Main asserts all 7 (:67-75, :124-132).
  - Requires:
    - BankService → CargoService, BoardingService, PlayerData, RateLimiter, ShipRegistry;
    - ShipwrightService → BankService;
    - Main inits BankService before ShipwrightService (:177-178);
    - PlayerData → DayMath (a pure `math.floor(t / 86400)`, :11-13).
  - Config keys exist: Bank.{HoldSeconds, PromptMaxDistance, LidOpenDeg, LidStaggerSeconds, LidBeatSeconds, MaxPayout} (Balance:595-607), Streak.{MaxDays, DayBonusFactor, GiftToastDelaySeconds} (:610-614), Data.{EconomySaveDelaySeconds 6, EconomyRetrySeconds 30} (:545-547), RemoteCooldowns.{Shipwright_Buy 0.5, BankPrompt 0.8} (:64, :71).
  - Invariant 3 holds: 6 <= 6 < 25 < 120 and 6 < 30 < 120.
  - The wallet attributes are display only: Doubloons, ChestsBanked and OwnedCosmetics are published from the session at the end of load, failSession and the not-initialised path (:919, :931, :939, :951), and from update when changed (:1207-1213). Every server decision reads the session profile, never an attribute.
  - Dev ops are Studio-only, with two guards each:
    - DevHooks is a server-only BindableFunction created only under `RunService:IsStudio()` (Main:454-463). It is absent in Edit now.
    - PlayerData.dev errors outside Studio (:1526). That covers UpdateProbe and SeedRaw; SeedRaw is reachable only through Rejoin mode "raw", only with no session, and never over a well-formed lock (:1353-1386).
    - BankService.devState and devPopLid error outside Studio (:366, :375), and so do CargoService.devState and devGive (:1008, :986).
    - PlayerData.today reads DevDayOffset only under IsStudio (:1273). Live mode never reads DevDataMode or DevStoreTag (:1562-1564).
- Conventions:
  - All in-scope files start with `--!strict`, and the scheduling calls are task.* only (grep: no bare wait, spawn or delay).
  - There is no two-argument Instance.new.
  - Tunables are in Balance; the constants are named (STREAK_CLAIM_ID, SECONDS_PER_DAY, UPDATE_PROBE_VALUES).
  - Selene and StyLua are clean per the gate.
- Not confirmed (runtime; for the Game Master's step 7a drills on the Memory store, exact reads in the architecture's Treasure walkthrough):
  - T4: the Buy refusals, NeedDoubloons 30, then Mint: `doubloons=70 owned⊇Mint`, with a repeat refused.
    - Optional corroboration of the double tap: with the panel open and doubloons >= 100, fire `local r = game.ReplicatedStorage.Remotes.Shipwright_Buy; r:FireServer(1,6); r:FireServer(1,6)` from the Client in one chunk.
    - Expect, within 1 s, doubloons down by exactly 50 and OwnedCosmetics holding "Plum" once.
  - T5: PeekStore shows `"doubloons":70` and `"Mint":true` within 8 s, with no SaveNow.
  - T7: bank at the berth gives `doubloons=120 cargo=0 banked=2` and `lastBankPops = 1`. Session loginDay, loginStreak and dailyClaims are unchanged.
  - T8: an Unsaved session logs `NotSavingBank:nil` with no `Banked:`, and `cargo=1 doubloons=120` stays unchanged.
  - T9: the day rules.
  - T13: a raw v1 seed reads Session outcome "Loaded". PeekStore shows `"SCHEMA_VERSION":2` and `"dailyClaims":{"Streak":<today>}`, and cargo=0.
  - T14: a raw v3 seed reads Session outcome "Newer", data=Unsaved and doubloons=999, with no gift and a refused bank. PeekStore shows `"SCHEMA_VERSION":3` and `"doubloons":999` before and after a plain Rejoin.
  - Part B (Store mode, tag c11r1): a bank, a buy and the gift claim survive Stop and Play through the BindToClose release.
  - The static read predicts every one of these reads. A miss is HIGH for T4, T5, T7, T8, T13 and T14 (the architecture's list).
  - Out of scope, noted for the Game Master: ServerStorage holds a `M4TemplateBackup` Folder (no scripts). It is not code; decide before staging whether it ships.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
