=== SCRIPTER REPORT ===
Cycle: 11
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-011/luau-scripter-a.md
Architecture: gamemaster/architecture.md (M4 Treasure revision, commit 32aea21)
Mode: A full build (M4 server and data, Build Order M4 step 2 items 1-3; part A of a two-scripter split)
Task: Balance, Content and DayMath first; Remotes Shipwright_Buy and Cargo_Drop; PlayerSchema v2, PlayerData, BoardingService, HelmService, CannonService, HullService, CargoService, TreasureSpawner, BankService, ShipwrightService, TutorialService, CourseService and Main.

Base check: before the first edit, all 32 Studio Sources matched the d12aecc mirror byte for byte (djb2 per script, the same as .mirror-manifest.json).

SCRIPTS CREATED:
- ReplicatedStorage.Shared.DayMath (ModuleScript, 15 lines, 495 bytes, djb2 3223637575): the pure UTC day helper. utcDay(t) = floor(t / 86400); it requires nothing.
- ServerScriptService.Services.CargoService (ModuleScript, 1066 lines, 34722 bytes, djb2 4288644255): every cargo item and its one holder, in memory only.
  - The flows: spawn chests, pickup, carry weld, StowPrompt, stowInto, Cargo_Drop and the drop ray, the death rule (in pcall, it always ends the carry), floating loot and its expiry, the sink hold and restore (onShipDespawning / onShipPreparing), clear, stowGift, freeSlot, hasStreakItem, rackItems and takeForBank.
  - Studio-only devGive and devState, each behind an IsStudio error guard.
  - It is the only writer of Carrying, CargoCount, CargoValue, the Base attributes TypeId, Value, Holder and Uid, and the Chest tag.
- ServerScriptService.Services.TreasureSpawner (ModuleScript, 148 lines, 4429 bytes, djb2 1184430716): fills the 8 ChestSpawn points.
  - Rule: at most 6 chests active, one fill per tick, rows chosen by Weight with a server Random. Weight-0 Streak never spawns.
  - Placement: the pivot is the spawn top, and each chest turns in yaw only to face Treasure.FacePoint.
  - Respawn: a point comes back 60 s after its chest is picked up.
- ServerScriptService.Services.BankService (ModuleScript, 433 lines, 15444 bytes, djb2 3698001839): the only doubloon writer.
  - The BankPrompt with its 12 checks, then the bank as one synchronous block.
  - credit is module-local. spend puts the price check and the grant inside the mutator.
  - grantGift claims the gift at grant time. The stow runs in pcall, and a failed stow undoes the claim.
  - The lid pop is one C0 write per chest.
  - The init asserts check MaxPayout against the rows and every price.
  - Studio-only devState and devPopLid.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 535 -> 625 lines, 29376 bytes, djb2 4243922259) [surgical, 6 edits]
  - HarborBounds.MinZ -900, and 6 new RemoteCooldowns keys.
  - New tables Cargo, Treasure, Landing, Bank and Streak.
  - Data.EconomySaveDelaySeconds and EconomyRetrySeconds, with invariant 3 in a comment.
  - Guide.TreasureEnabled and Ui.CountUpSeconds.
  - Three extra presentation keys, listed under ISSUES #2.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 463 -> 676 lines, 22477 bytes, djb2 3963883704) [surgical, 14 edits]
  - New tables: TreasureSteps (6), TreasureTypes (4, keyed by Id) and TreasureStepIndex.
  - 7 priced rows appended, so the M3 indices are unchanged, and 8 Messages rows (24 in all).
  - M3_FREE_IDS, plus the price, owned-set and treasure asserts. They replace the old "every price is 0" assert.
- ServerScriptService.Services.PlayerSchema (ModuleScript, 84 -> 107 lines, 2245 bytes, djb2 389928830) [surgical, 4 edits]
  - `local SCHEMA_VERSION = 2`.
  - dailyClaims, upgrades and records added to the Profile type and to DEFAULTS.
  - `MIGRATIONS[1] = function`, in the spec's StyLua form.
  - `git diff --no-index` against the d12aecc mirror shows the version line changed and additions only.
- ServerScriptService.Services.PlayerData (ModuleScript, 1326 -> 1613 lines, 52179 bytes, djb2 905735015) [surgical, 26 edits]
  - Load and reconcile: the migration-returns-a-table check; WHOLE_MAP_FIELDS and reconcileWholeMap, placed before the generic table branch.
  - update commits only a reconcile-clean draft. Save-soon uses math.min, and a failed autosave retries after EconomyRetrySeconds.
  - New reads and attributes: publishWallet (Doubloons, ChestsBanked, OwnedCosmetics), getProgress.treasureComplete, and today() with the Studio-only DevDayOffset.
  - Dev support: mergeSeed takes the M4 fields and the maps, devSession has the M4 fields, and there are new dev ops UpdateProbe and SeedRaw. It requires DayMath.
- ServerScriptService.Services.BoardingService (ModuleScript, 522 -> 727 lines, 26330 bytes, djb2 785828726) [surgical, 11 edits]
  - landingOf and rangeOf.
  - MooredAt and LandingInRange, written in onHeartbeat before updatePlayer's guard, each in its own pcall.
  - boardTo(allowCarry). The berth BoardPrompt accepts landingOf == "Harbor". The ladder passes allowCarry.
  - The IsleLanding BoardPrompt, bound through the Landing tag.
  - AshorePrompt, bound with the ladders. Its AshorePoints are resolved once at init.
- ServerScriptService.Services.HelmService (ModuleScript, 464 -> 468 lines, 16112 bytes, djb2 3166178622) [surgical, 1 edit]: the Carrying refusal replaces the comment.
- ServerScriptService.Services.CannonService (ModuleScript, 412 -> 415 lines, 13820 bytes, djb2 3528612827) [surgical, 1 edit]: the CannonPrompt refuses a carrier, beside the SeatPart test.
- ServerScriptService.Services.HullService (ModuleScript, 740 -> 740 lines, 23928 bytes, djb2 3327071757) [surgical, 1 edit]: a comment only, the spec's exact text.
- ServerScriptService.Services.ShipwrightService (ModuleScript, 220 -> 342 lines, 11642 bytes, djb2 1772662752) [surgical, 6 edits]
  - Shipwright_Buy: 10 ordered checks, then BankService.spend with a grant into slot.OwnedSet, then applySlot and the Bought toast. NeedDoubloons carries the shortfall.
  - Equip is unchanged.
- ServerScriptService.Services.TutorialService (ModuleScript, 339 -> 440 lines, 15663 bytes, djb2 1756705624) [surgical, 9 edits]
  - TreasureStep and TreasureComplete are set in start.
  - A live FightComplete sets TreasureStep 1 and no longer sends ShipwrightReady.
  - tickTreasure and its 6 checks; ShipwrightReady comes at a live TreasureComplete.
  - init warns for missing treasure checks.
- ServerScriptService.Services.CourseService (ModuleScript, 295 -> 343 lines, 12175 bytes, djb2 693885485) [surgical, 4 edits]
  - CompassTarget: Isle for steps 1-2 (through the lane exit), Home for steps 5-6 or unbanked cargo after the chain, otherwise "".
  - The NextGate* bearings follow the target.
  - It is the only writer of CompassTarget; see ISSUES #3.
- ServerScriptService.Main (Script, 398 -> 469 lines, 19805 bytes, djb2 2136421633) [surgical, 14 edits]
  - Startup: Workspace.Loot, REQUIRED_REMOTES +2, and the M4 init order (LoadoutService, CargoService, TreasureSpawner, BankService, ShipwrightService).
  - Player lifecycle: grantGift after markReady; CargoService.clear first in leave.
  - DevHooks: onDevInvoke(op, first, second, third) and devRejoin(player, seedJson, mode), where mode "raw" means SeedRaw and "seeded raw" counts as success. New ops Cargo, UpdateProbe, Bank, GiveChest and PopLid; each returns "no player" for a bad name, and an error comes back as a string.

REMOTES:
- Shipwright_Buy (RemoteEvent, client->server, payload: slotIndex: number, optionIndex: number)
  - Fired by StarterGui.ShipwrightGui.ShipwrightController (part B; script_grep line 617 `Remotes.Shipwright_Buy:FireServer(slotIndex, optionIndex)`).
  - Handled by ServerScriptService.Services.ShipwrightService (`Remotes.Shipwright_Buy.OnServerEvent:Connect(`).
- Cargo_Drop (RemoteEvent, client->server, payload: none; extra arguments ignored)
  - Fired by StarterGui.ShipHud.HudController (part B; script_grep line 684 `Remotes.Cargo_Drop:FireServer()`).
  - Handled by ServerScriptService.Services.CargoService (`Remotes.Cargo_Drop.OnServerEvent:Connect(`).
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: number?)
  - Fired by BankService, CargoService, ShipwrightService and TutorialService, with the 8 new Messages rows (index range-checked by the client).
  - No OnServerEvent handler.

INTERFACE CONTRACT: N/A (Mode A). The attributes and writers used are the spec's:
- Carrying, CargoCount/CargoValue and the Base TypeId/Value/Holder/Uid: CargoService.
- MooredAt/LandingInRange: BoardingService.
- CompassTarget: CourseService.
- TreasureStep/TreasureComplete: TutorialService.
- Doubloons/ChestsBanked/OwnedCosmetics: PlayerData.
- doubloons in the profile: BankService only.

INSTANCES CREATED:
- ReplicatedStorage.Remotes.Shipwright_Buy (RemoteEvent): the M4 buy remote.
- ReplicatedStorage.Remotes.Cargo_Drop (RemoteEvent): the M4 drop remote.
- Proof: search_game_tree lists Remotes with 7 RemoteEvents.
- Runtime only (none in Edit): Workspace.Loot (Main step 3), and the chest ChestGlow, LootBeacon, BeaconGlyph, PickupPrompt and CarryWeld (CargoService).

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau
- Studio path: ServerScriptService.Services.PlayerSchema, as the task asked. gamemaster/foreman.json dataSchemaFile already reads the mirror path above.
- A local schema-guard run on my tree against releases/.schema-snapshot.json (v1 da333170be26db25) gives no findings. S1 reads 2; S2 is quiet (the version moved); S3 is quiet (MIGRATIONS[1] = function). New hash 36631f4f719c5d56.

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Every Source was checked by whole-Source djb2 equality with my local file after StyLua and Selene. All 16 match.
  - Each also passes a loadstring compile and head/tail reads.
  - All 19 Services modules load from an unparented clone of the folder: no module-scope error and no require cycle.
  - Method: multi_edit exact-string edits (up to 26 on PlayerData) instead of full-Source rewrites. The djb2 match proves the whole Source, not just the tail.
- [x] Remote cross-reference: every client fire has a server handler with the same payload, and every handler has a caller (R1)
  - Part B's fires are in Studio (script_grep above).
  - A local mirror-gate on my server tree shows only these 2 R1 findings until the client fire lines are present. With the two fire lines added, remote-audit reads 0.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - The rate limit is the first call in Shipwright_Buy, Cargo_Drop, PickupPrompt, StowPrompt, BankPrompt, AshorePrompt and the IsleLanding BoardPrompt.
  - Client arguments are only slotIndex and optionIndex.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  - SeedRaw writes through `pcall(store.UpdateAsync, ...)` inside withRetry. exploit-lint reports 0.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with search_game_tree / inspect_instance
  - Remotes: 7.
  - World names my code resolves, all present with the right class: IsleLanding.Bollard.AshorePoint, HarborSpawn.AshorePoint, HarborCove.BankZone, the IsleLanding BoardPrompt, LootModels x3 (PrimaryPart Base plus a LidMotor Motor6D), the Sloop's HoldHatch with 3 prompts, RackBase Slot1-6, tags ChestSpawn 8, BankZone 1 and Landing 1, and Figureheads.Seahorse.
- [x] get_console_output clean
  - No line from my writes. The only lines are "StreamingMinRadius/StreamingTargetRadius is not a valid member" from another agent's 'AssistantCommand' chunk, and an older "PlayerData: mode Memory" warn. I never call PlayerData.init.
- [x] Drill T0 (Edit, fresh clone of PlayerSchema, the walkthrough chunk verbatim) returned exactly:
  `v=2 n=1 a=table inPlace=true maps=table/table/table streakA=20000 idem=true c=table streakC=20000 doub=120 day=20000 streak=2 ver=1 mint=true`
- [x] PlayerSchema:
  - It holds the exact line `local SCHEMA_VERSION = 2`, and no other `SCHEMA_VERSION = <digit>` text (grep hits: line 4, the type field, and `SCHEMA_VERSION = SCHEMA_VERSION` twice).
  - `MIGRATIONS[1] = function` is present.
  - vendored StyLua `--check` (gamemaster/stylua.toml) passes, and Selene (gamemaster/selene.toml) is clean.
- [x] StyLua `--check` and Selene run over the whole 36-file scratch tree: 0 findings.
- [x] Connections written exactly: `Remotes.Shipwright_Buy.OnServerEvent:Connect(` (StyLua puts the function on the next line, as for Equip) and `Remotes.Cargo_Drop.OnServerEvent:Connect(`.
- [x] doubloons writers:
  - script_grep `doubloons %-=`: BankService:143 only.
  - `doubloons %+=`: BankService:111 only.
  - `%.doubloons =`: PlayerData:1445 only, the dev UpdateProbe (Studio-only, a named exception). mergeSeed writes through `base[field]`.
  - The PlayerData.update call sites are TutorialService, HullService, ShipwrightService (Equip), BankService (credit, spend, grantGift and its undo) and the PlayerData dev probe.
  - CargoService never calls update; its only mention is a comment.
- [x] GuideRules check (the architecture's chunk, on an unparented clone of Shared, with B's GuideRules): `0 failed`. GuideRules.validate() is empty and GuideTrailRules.validate() is empty.
- [x] M2 checks (Fight walkthrough chunk, on clones): `0 failed`.
- [x] HudController compiles with loadstring plus 10 extra top-level locals, and GuideView with plus 9. Both are part B's files; I only ran the check.
- [x] Kid-safety greps, outside comments, over all 37 scripts:
  - ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, TextBox, Decal, Texture, loadstring and MemoryStoreService: 0 each.
  - Content rare, legendary, lucky, odds, mystery and spin: 0 each.
  - Cycle-9 Health greps (Explosion, Fire instance, TakeDamage, .Health=, .MaxHealth=, BreakJoints, ChangeState Dead): 0 each.
- [x] Script count
  - 36 game scripts are at the Service Architecture paths, all --!strict. Part B's four client scripts have landed (new hashes).
  - The 37th LuaSourceContainer is ServerStorage.VoxelKit.VoxelBuilder, the Game Master's build-time kit, which step 4.9 removes.
- [x] BankService.init asserts, evaluated on fresh clones of Balance and Content:
  - MaxPayout 2400 >= need 2400 (max spawn value 400, day-7 gift 250).
  - Worst price 400 <= 2400.
  - Gift values by day: 100, 125, 150, 175, 200, 225, 250, then 250.
  - Content: EV 92.5; rows 7/5/4/4; 24 Messages; 6 TreasureSteps; no DailyCharts, RenownTiers, TideEvents or HoldUpgrades.
  - isOwned matches the price rule on every row.
- [ ] Boot check and drills T1, T3, T6 and T11
  The Game Master's (round-3 contract): I started no play session.

ISSUES:
#1 [LOW]: CargoService does not require PlayerData
Location: ServerScriptService.Services.CargoService (requires)
Expected: the Scripts Detail require list names PlayerData.   Actual: CargoService never uses it (it "never calls PlayerData.update"), so the require is left out. An unused require would be a Selene warning, and leaving it out keeps the graph a strict subset (no cycle).
Impact: none. The reviewer's grep "CargoService never calls PlayerData.update" is trivially true.
Fix: architect: drop PlayerData from CargoService's require line in Scripts Detail, or accept as built.

#2 [LOW]: three presentation keys added to Balance.Cargo
Location: ReplicatedStorage.Shared.Config.Balance, Cargo.GlowColorHex "FFD27A", Cargo.BeaconSizePx 40, Cargo.BeaconLiftStuds 3
Expected: the Config table lists no key for the glow colour or the LootBeacon size and offset (the spec gives them as literals).   Actual: they live in Balance under the no-magic-numbers rule, and each has one reader (CargoService.cloneChest).
Impact: none. The playtester's "M4 Balance rows at their defaults" read finds three extra rows.
Fix: architect: add the three rows to the Config table, or accept.

#3 [LOW]: CompassTarget is also written "" during the course and the fight chain
Location: ServerScriptService.Services.CourseService checkShip
Expected: the spec writes CompassTarget "once the course is done and the fight chain is not running".   Actual: the same single writer also writes "" (only on a change) during the course and while the fight chain runs.
Impact: positive. A player ship's CompassTarget is never nil once CourseService ticks, so HudController's `CompassTarget ~= ""` arrow rule never sees nil on a fresh ship.
Fix: none. Recorded for the reviewer.

#4 [LOW]: no Luau type-check pass was possible
Location: all 16 scripts
Expected: a strict type-check run.   Actual: the MCP has no Script Analysis output, and no luau-analyze is installed locally. The strict annotations follow the as-built patterns (typeof or type refinement, `:: any` casts where a map entry is cleared). Every script compiles, and all Services modules load from clones.
Impact: a type warning would show only in Studio's Script Analysis. It is not a runtime error.
Fix: luau-reviewer: glance at Script Analysis for the 16 scripts if Studio shows any.

#5 [LOW]: stale M3 header line in ShipwrightService
Location: ServerScriptService.Services.ShipwrightService, header line 5
Expected: current header text.   Actual: the as-built line still reads "there is no Shipwright_Buy until M4". It is still true, and the [M4] paragraph under it describes the buy.
Impact: none.
Fix: luau-scripter: reword on the next touch.

Notes for the Game Master's runtime checks. These are not issues, only things to read.
- The Carrying attribute stays nil until a player's first carry (then true/false). The Treasure snippet prints "nil" before that.
- BankService.init read through a cloned module sees the Edit VM's cached pre-cycle Content (the known gotcha). That is why its asserts were evaluated on fresh clones. The boot check is the live proof.

WAITING ON AIDEN:
- None

TOTAL: 16 scripts (4 created, 12 modified), 8627 lines
READY FOR REVIEW

=== FIX ROUND 1 ===
Source: gamemaster/reports/cycle-011/roblox-architect-u.md, DECISION SUMMARY "Code change 2: CourseService". Edit only; I started no play session. I did not touch GuideRules (scripter B's code change 1).

SCRIPTS MODIFIED:
- ServerScriptService.Services.CourseService (ModuleScript, 343 -> 354 lines, 12175 -> 12861 bytes, djb2 693885485 -> 265754420) [surgical, 3 edits]
  - The constants `LANDING_ISLE = "Isle"`, `CHEST_STEP = 3` and `STOW_STEP = 4` sit beside ISLE_STEP_LAST and HOME_STEP_FIRST.
  - treasureTarget is the given function. The CargoCount read moves up. `lostIsle` points "Isle" at steps 3-4 while the player is not Carrying, CargoCount < 1 and MooredAt ~= "Isle".
  - The header's M4 line names steps 3-4.
- ServerScriptService.Services.ShipwrightService (ModuleScript, 342 -> 342 lines, 11642 -> 11635 bytes, djb2 1772662752 -> 56915856) [surgical, 1 edit]
  - The optional LOW #5: header line 5 now reads "set. [M4] adds Shipwright_Buy (below)." Comment only.

FIXES APPLIED:
- U2 [MEDIUM, closes luau-scripter-b #1] ServerScriptService.Services.CourseService: code change 2, applied exactly as given.
  - VERIFIED: the base djb2 before the edit was 693885485, as required.
  - The treasureTarget block in my file is byte-identical to the architect's 25-line block (diff empty).
  - Studio read-back shows the new function. djb2 265754420 matches my StyLua- and Selene-clean local file.
- LOW #5 ServerScriptService.Services.ShipwrightService: header reworded.
  - VERIFIED: Studio djb2 56915856 matches my local file.

VERIFICATION:
- [x] djb2 and lines match my local files (CourseService 12861 bytes, 354 lines; ShipwrightService 11635 bytes, 342 lines). --!strict is on line 1, and the tails are `return table.freeze(...)`.
- [x] loadstring compiles both.
- [x] The Services folder loads from an unparented clone: 19 of 19 modules, 0 failed, no module-scope error.
- [x] StyLua `--check` and Selene run over the whole scratch tree: 0 findings.
  - The mirror-gate run on that tree has no E, C or S findings, apart from the 2 known R1 lines caused by the old client files in my copy (see the main report).
- [x] Truth table of the Studio text of treasureTarget, run through loadstring with stubs: 13 of 13 as intended.
  - "Isle" at steps 1-2, and at steps 3-4 with no chest carried or on the rack and the ship not moored at the isle.
  - "" at steps 3-4 once moored at the isle, while carrying, or with a stocked rack.
  - "" when TreasureComplete is true with an empty rack. "Home" at step 5 with cargo, and when complete with cargo.
- [ ] Proof in play
  Game Master's Part A step 4b.

ISSUES:
- None new. LOW #5 is closed. #1-#4 are unchanged.

WAITING ON AIDEN:
- None

READY FOR REVIEW
