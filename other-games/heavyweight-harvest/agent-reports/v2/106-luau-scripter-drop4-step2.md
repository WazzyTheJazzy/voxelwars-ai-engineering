=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", build step 3 (luau-scripter, server step 2)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/106-luau-scripter-drop4-step2.md (returned here, not written; the Game Master files it and writes the repo mirror)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (A1-A7, Service Architecture, Scripts Detail, Data Flow, Config, Player Data, Monetization and Policy, World Layout, Script Modifications, walkthrough, D13-D16, GM decisions 1-9) + report 104 (world-builder swap contract) + report 105 (reviewer fixes #1-#3, notes a-g, folded in at the Game Master's request)
Mode: E cross-cutting (two new services, four modified scripts, two step-1 scripts re-touched for report 105)
Task: SeasonService and StandingsService (new); GardenService, ShopService, Main and Analytics changes; the two remotes; review 105 #1-#3 and notes (a)-(g); the server parts of drills D13-D16.

**Outcome**
- All 8 scripts are in Studio, byte-identical to the gated scratch copy. Place: 44 scripts, 25,149 lines, djb2 sum 108,725,581,020.
- Two play sessions (Memory; then the Studio store `_Studio_d16`) ran every server part of D13-D16, plus the walkthrough's server steps 1 and 6-11 (the proof is PrizeTendDays 2, PrizeLbs 470). Both sessions were stopped, and get_studio_state shows Edit only.
- **mirror-gate on the scratch copy: FAILED, on exactly 2 findings.** Both are R1 for Season_Tend and Season_Face, which have no client caller until build step 5. The task and review note (f) both expect this. Every other gate is 0: exploit-lint, content-lint, schema-guard v3, Selene, StyLua.
- Nothing saved or published. Every Dev attribute I set has been removed.

SCRIPTS CREATED:
- ServerScriptService.Services.SeasonService (ModuleScript, 1563 lines) — the season clock (now() = os.time() + a Studio-only offset, 0 live) and the ReplicatedStorage season/evening attributes; the Prize Pumpkin.
  - Tend rules, extra tends and lazy missed days. Medals. The idempotent Grand Weigh-Off record (keepsake, coins = floor(lbs x PrizeCoinsPerLb), row 30), done in the clock pass for present players or at the next join. The rollover.
  - The Prize model Workspace.Runtime.Prize.Prize_<UserId> (5 parts, prizeDiameter, lantern/Jack/plain face). Bed OwnerUserId and bed signs.
  - The Season_Tend and Season_Face handlers in v1 order.
  - The dressing swaps (field gate, Halloween set, costumes): re-parent only, ShowWhen/ParkedFrom per report 104. The arch sign.
  - onHarvest (weekly race + FairEventWeigh). DevHooks Season State/Clock/Finale/Harvest.
  - Asserts #SeasonCalendar.configProblems() == 0 at init. It reads no pass, product or boost in the Prize path: grep finds instantGrows only in raceEntry/onHarvest/devHarvest, and there is no Products or MonetizationService require.
  - The architecture estimated about 650 lines. It is longer because of StyLua's wrapped signatures, the dressing, the dev ops and the header.
- ServerScriptService.Services.StandingsService (ModuleScript, 1022 lines) — the Prize race and the weekly race in OrderedDataStores.
  - Top-10 reads every Standings.RefreshSeconds, and at once on a season/week change.
  - DisplayNames: a present player's own, else UserService:GetUserInfosByUserIdsAsync, batched and cached NameCacheSeconds.
  - The ReplicatedStorage PrizeRace<i>/WeekRace<i> UserId/Lbs/Name, WeekRaceCrop and StandingsAt attributes. Player WeekBestLbs/PrizeRank/WeekRank. Both boards' RaceGui rows (only once built).
  - Writes: pcall(store.UpdateAsync, store, key, transform), keeping the maximum, inside withRetry, in task.spawn. At most one per player per store every WriteMinGapSeconds; a later value coalesces and waits for the gap.
  - A committed write also merges into the shown rows at once.
  - Requires Balance, Content and SeasonCalendar only. DevHooks Standings State/Refresh/FailNext.

SCRIPTS MODIFIED:
- ServerScriptService.Services.GardenService (ModuleScript, 2018 -> 2091 lines) — 10 hunks. [surgical, hash-verified]
  - Requires SeasonService.
  - The look pick moved into pickLook(festival): each share x SeasonService.lookMultiplier, the same order/arithmetic/RNG draws as v258 when multipliers are 1. rollMutation's festival test reads SeasonService.now().
  - onPlant uses SeasonService.isReleased(crop) (buglist #1). isCropActive stays exported.
  - After the harvest commits, before the group: pcall(SeasonService.onHarvest, player, crop, lbs, slot.instantGrows, SeasonService.now()) with a warn on failure.
  - dev("Roll", n). init hands SeasonService.setPublisher(GardenService.publish).
  - 3 new top-level locals (136 of 200).
- ServerScriptService.Services.ShopService (ModuleScript, 453 -> 483 lines) — 13 hunks. [surgical, hash-verified]
  - stockFor lists via SeasonService.isOnSaleAt(crop, windowStart), which is SeasonCalendar.isOnSale(crop, t + offset). The pity and fallback rows use it too: identical to isCropActive for the 7 shipped crops.
  - announceRestock is the reviewer's exact replacement (report 105 #1).
  - checkConfig asserts every sales window is on Shop.WindowSeconds boundaries.
  - Studio only: the stock cache keys on the clock offset, and a stock changed by the dev clock is republished without a toast.
- ServerScriptService.Main (Script, 366 -> 401 lines) — 9 hunks. [surgical, hash-verified]
  - REQUIRED_REMOTES + Season_Tend, Season_Face. RUNTIME_SUBFOLDERS + "Prize".
  - Requires and init order: PlayerData -> StageService -> StandingsService -> SeasonService -> GardenService -> ShopService -> MonetizationService -> ContestService.
  - Join: SeasonService.onJoin after ContestService.onJoin.
  - Leave: RateLimiter -> ContestService -> SeasonService -> ShopService -> GardenService -> MonetizationService -> PlayerData.release.
  - DevHooks "Season" (sub-op; Roll goes to GardenService.dev) and "Standings". Header updated.
- ServerScriptService.Services.Analytics (ModuleScript, 230 -> 244 lines) — Custom gains PrizePlanted, PrizeTended, PrizeMedal, SeasonResult, FairEventWeigh, WeekRaceEntered, LanternFace (10 of 100). The header names the GrandWeighOff_<medal id> SKU and the fall crops' prefix SKUs (61 of 100). [surgical, hash-verified]
- ReplicatedStorage.Shared.SeasonCalendar (ModuleScript, 554 -> 555 lines) — weekOf and dayGain replaced with the reviewer's exact code (report 105 #2). [surgical, hash-verified]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1322 -> 1325 lines) — PrizeBedDay "Tended 1 day", SeasonDayLeft "1 day to go", PrizeDay "Tended 1 day", beside their plurals (report 105 #3). Keys added only. [surgical, hash-verified]

REMOTES:
- Season_Tend (RemoteEvent, client->server, payload: none, intent "tend my Prize Pumpkin") fired by: none yet; build step 5 adds Client.Season.tend() with the literal Remotes.Season_Tend:FireServer(). Handled by ServerScriptService.Services.SeasonService (onTend).
  - Checks, in order: RateLimiter (1 s); PatchIndex > 0; canWrite; SeasonState Open; Bed<PatchIndex> resolved and joined; reach <= Season.ReachStuds (16) from its TendAnchor; one update (rollover, missed days, the tend rule).
  - R1 flags it until step 5.
  - script_grep "Season_" before this step: Balance only; no client file fires either remote.
- Season_Face (RemoteEvent, client->server, payload: faceIndex: whole number 1..#Content.LanternFaces (6)) fired by: none yet; step 5's face picker adds Remotes.Season_Face:FireServer(faceIndex). Handled by SeasonService (onFace).
  - Checks, in order: RateLimiter (1 s); typeof number, finite, whole, in range; PatchIndex > 0; canWrite; halloween dressing on; block planted this season; bed and reach; one update (season.face).
  - R1 flags it until step 5.
- Ui_Notify (RemoteEvent, server->client) — new rows sent: 29 PrizeTended (a tend-days, b lbs the tend added, c total lbs, d tends today) and 30 SeasonResult (a medal tier 0-4, b final lbs, c coins). The current Notify.route has no branch for them, so the client ignores them until step 5.
- Garden_Plant, Garden_Harvest, Shop_BuySeed — payloads unchanged. Plant now tests release only; Harvest feeds the race; BuySeed lists by sales window.

INTERFACE CONTRACT:
- Attributes. One writer each, written on change:
  - ReplicatedStorage (SeasonService): SeasonId, SeasonState, SeasonOpenAt, SeasonFinaleAt, SeasonEndsAt, SeasonWeek, FairEvent, FairEventEndsAt, FairEventNext, FairEventNextAt, Dressing ("halloween" | ""), SeasonClockOffset (Studio only, absent live). Read by the step-5 client.
  - ReplicatedStorage (StandingsService): PrizeRace<i>UserId/Lbs/Name and WeekRace<i>UserId/Lbs/Name (i = 1..10), WeekRaceCrop (0 = any fall), StandingsAt (season clock at the read).
  - Player (SeasonService): PrizeLbs (shown weight, missed days included), PrizeTendDays, PrizeTendsToday, PrizeNextTendAt (season clock; 0 = now or none), PrizeReady (Open, bed, canWrite, tend allowed), PrizeMedal, PrizeFace, PrizeResultLbs, PrizeResultMedal.
  - Player (StandingsService): WeekBestLbs, PrizeRank, WeekRank.
  - Bed model: OwnerUserId (SeasonService).
  - Prize model: OwnerUserId, BedIndex, Lbs, Medal, Face (shown lantern face index, 0 = plain or Jack).
  - Swapped pieces: ParkedFrom (SeasonService, while parked).
- Config keys read: Balance.Season.{TendBaseLbs 200, TendStepLbs 20, TendsPerDay 4, ExtraTendGapSeconds 10800, ExtraTendShare 0.25, NeglectLbsPerDay 50, ReachStuds 16, PrizeMin/MaxDiameterStuds 3/20, PrizeStudsPerCbrtLb 0.6, PrizeCoinsPerLb 1, CheckSeconds 1, DressingCheckSeconds 10, TieBreakScale 1000}; Balance.Standings.* (all 8); Balance.Data.{RetryAttempts, RetryBaseSeconds, StudioStoreSuffix}; Balance.Dev.{StudioDataMode, StudioStoreTag}; Balance.Mutation.FestivalEndsAt; Balance.Visual.TemplateDiameterStuds; Balance.Garden.PatchCount; Balance.Shop.WindowSeconds. No new Balance key.
- Authority:
  - The server owns every Prize number: weight, days, tends, medal, finale, coins, keepsakes. It also owns bed ownership (from PatchIndex), the race values and their ties, the dressing and the season clock.
  - The client sends only "tend" and a face index.
  - Weekly race tie (note d): floor((weekEndsAt - t) x 999 / (weekEndsAt - weekStartsAt)), clamped 0..999, so the earlier weigh in the week ranks first.
  - Prize race tie: SeasonCalendar.prizeTie (999 on the opening day, -1 per day).

INSTANCES CREATED:
- ReplicatedStorage.Remotes.Season_Tend (RemoteEvent) — Edit, idempotent chunk; search_game_tree shows both under Remotes (10 remotes).
- ReplicatedStorage.Remotes.Season_Face (RemoteEvent) — same.
- Run time only (by code, not in Edit): Workspace.Runtime.Prize (Main) and the Prize_<UserId> models (SeasonService).
- Play-session-only drill fixtures (destroyed at Stop; Edit check shows 0): stand-in SignGui/RaceGui on Bed1/Bed2 and both RaceFaces.
- Tool state: _G.__d4s2 in the Edit VM, 0 pieces left, cleared.

ASSETS USED:
- None (no rbxassetid in any script; C3 0).

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged this step; v3)

FIXES APPLIED: (report 105, folded in by the Game Master)
- #1 [LOW] ServerScriptService.Services.ShopService — announceRestock replaced with the reviewer's complete function, in the same change as stockFor. VERIFIED:
  - Studio Source equals the draft (djb2 789195402).
  - D15 replay over 288 real stock windows each: v258's rule would toast 288/288 in week 3 (an always crop in 153), 288/288 in week 4 (153), 288/288 in the encore (147).
  - The new rule toasts 135, 135 and 141, and never an always crop (0).
- #2 [LOW] ReplicatedStorage.Shared.SeasonCalendar — weekOf and dayGain replaced with the reviewer's exact positive range tests. VERIFIED: Source djb2 3155146619; weeks still 1, 2 and 5 at the drill clocks; dayGain 200/220/240 in D13.
- #3 [LOW] ReplicatedStorage.Shared.Config.Content — PrizeBedDay, SeasonDayLeft, PrizeDay added. VERIFIED:
  - djb2 1503026378.
  - SeasonService's bed sign uses PrizeBedDay at one tend-day: the fixture read "Partydude896's Prize Pumpkin" / "Tended 1 day".
  - SeasonDayLeft and PrizeDay are for the step-5 SeasonPage.
- Review 105 notes for step 2:
  - (a) After endsAt (seasonAt nil), the fall finale is recorded from Content.SeasonById[season.id]. D13, Mon 7 Dec: 15,700 lbs Gold.
  - (b) coins = math.floor(lbs x PrizeCoinsPerLb).
  - (c) checkConfig asserts every live race store name <= 50 characters (longest "GiantPumpkinRace_fall2026_w5", 28). In Studio Store mode a suffixed name over 50 (a 20-character tag gives 56) puts the races in Memory with one warning; "d16" gives 39. resolveStore refuses any name over 50.
  - (d) The weekly tie is defined in INTERFACE CONTRACT and stays within 0..999 (D16: 997, 894).
  - (e) Types are SeasonBlock = PlayerSchema.Season and SeasonRow = Content.Season.
  - (f) R1 x2 is expected until step 5 (ISSUES #2).
  - (g) Nothing to do now: the title is untouched.

DEVIATIONS FROM THE ARCHITECTURE (each deliberate, for luau-reviewer):
1. **Store calls take the season row.** recordPrize(player, row, lbs, tie) and recordRace(player, row, week, lbs, tie), so a rollover's older-season finale lands in its own store.
2. **FairEventWeigh is logged inside SeasonService.onHarvest.** GardenService makes one call instead of two.
3. **DevHooks Season Roll is routed by Main to GardenService.dev("Roll", n).** The look pick lives there, and SeasonService must not require GardenService.
4. **Extra Studio-only dev ops for the drills:** Season Harvest {player, crop, lbs, instantGrows} (the real raceEntry, timed), Standings Refresh, Standings FailNext.
5. **The WeekRaceBoard's Sub line shows Copy.WeekRaceNote** ("Boosts and passes count in the weekly race", decision 2). No Text row names the Sub line.
6. **Unpicked Prizes wear the Jack-o'-Lantern face in Halloween week.** The Neon #ffd35c face (the S1 fallback) goes on every unpicked Prize, so Lantern Night shows a row of lit giants. A picked face is the LanternFaces template, swapped in after painting (report 104).
7. **The lantern face carries over a season rollover** ("the choice stays saved for next year").
8. **Missed days count up to the day before the finale's UTC day.** The finale day adds nothing: tends close at 18:00.
9. **PrizeTended b is the tend's own gain; missed-day growth shows in c.** D13 Monday: b 240, c 925 after a missed Sunday.
10. **Bed sign text:**
    - free bed: "Prize bed" / "";
    - holder not planted: "Prize bed" / "Plant it here" (Open only);
    - planted: "<DisplayName>'s Prize Pumpkin" / "Tended N day(s)";
    - recorded: "Final weight: N lbs".
11. **PrizeReady also requires a resolved bed and canWrite.**
12. **The dressing pass handles each piece in its init order** (pieces at home first, then parked), not "all hides, then all shows". A pass never yields, so no frame shows both pieces or neither.
13. **Memory-mode race "stores" are module tables under the unsuffixed names.** Memory mode never calls DataStoreService.

D13 — Prize rules (Session 1, Memory, DevSeasonClock 1792772100 = Fri 23 Oct 16:15 UTC). Season_Tend fired from the Client datamodel; character 3.68 studs from Bed1.TendAnchor:
- **Boot (walkthrough step 1):**
  - SeasonState Open, SeasonId 1, SeasonWeek 1, FairEvent 1 ending 1792772850, next 2 at 1792775250.
  - Stock_porcelain 3, Stock_blackfutsu 0.
  - GateOpen at home, Gate in SeasonParked (14 of 22 swap pieces parked).
  - PrizeTendDays 0, PrizeReady true. Bed1 OwnerUserId 45671162.
  - Console: only "PlayerData: mode Memory ...".
- **Plant:** row 29 (1, 200, 200, 1); PrizeLbs 200, TendsToday 1, Ready false, NextTendAt 1792782937 (the tend landed at season clock 1792772137). Two more tends at once: nothing changed.
- **Model:** Prize_45671162, 5 parts.
  - Body #f5a43a, Ribs #e08b25, Face body colour, Stem, Leaf. No WeightTag, no Rosette.
  - Pivot (116, 1, -129) on Bed1's soil, LookVector (0, 0, -1) toward the TendAnchor.
  - Scale 0.6664 = prizeDiameter(470) 4.665 / 7. Attributes Lbs 470, BedIndex 1.
- **Extra tends (+2 h / +3 h):**
  - +2 h (1792779337): refused.
  - +3 h (1792782937): PrizeReady true in the same pass; tend (1, 50, 250, 2).
- **Next day (walkthrough step 10, Sat 24 Oct 12:35, 1792845300):** tend (2, 220, 470, 1), so **PrizeTendDays 2, PrizeLbs 470**.
- **Saturday's other extra tends:** (2, 55, 525, 2), (2, 55, 580, 3), (2, 55, 635, 4). NextTendAt Sun 00:00 (1792886400).
- **Skipped Sunday:**
  - Mon 26 Oct 00:15 showed 685 before the tend.
  - Tend (3, 240, 925, 1): +50 + 240.
  - Extra tends (3, 60, 985, 2), (3, 60, 1045, 3), (3, 60, 1105, 4).
- **5th tend, Mon 12:16 (gap passed):** refused (1105, TendsToday 4).
- **Face (Halloween):**
  - 0, 7, 2.5, "3", NaN, inf, -1 and nil were all refused.
  - 2 gave PrizeFace 2. The model wore Face_wink, Neon #ffd35c, 3.54 x 2.22 x 1.33 (template x 0.8862), at offset (0, 0.22, -2.44). Analytics LanternFace 2.
- **Finale, present player (1795888860):**
  - SeasonState Closed. 32 missed days (+1,600): finaleLbs 2,705, Bronze, keepsake fall2026_bronze.
  - Coins 0 -> 2,705 (GardenService.publish). Row 30 (1, 2705, 2705) once.
  - PrizeResultLbs 2705, PrizeResultMedal 1, PrizeReady false.
  - Economy Source Coins 2705 ending 2705 Gameplay GrandWeighOff_bronze; custom SeasonResult 1; custom PrizeMedal 1.
  - A tend after finaleAt: refused.
- **Second join (Rejoin):** nothing repeated: coins 2705, keepsakes unchanged, no notify, no analytics.
- **Finale at join (Rejoin seeded with an unrecorded 8,000 lbs, accrued to 20780):**
  - 8,200 Silver, keepsake fall2026_silver, coins 100 -> 8,300, row 30 (2, 8200, 8200), GrandWeighOff_silver.
  - Another Rejoin: nothing repeated.
- **After endsAt (Mon 7 Dec, note a):** SeasonId 0, SeasonState "". A seeded unrecorded 15,000 lbs recorded 15,700 Gold, keepsake fall2026_gold, coins 15,700.
- **Stale season.id 99 (clock week 1):** reset to zeros with face 5 kept; keepsakes and coins unchanged; no SeasonResult; model removed; PrizeReady true.
- **Analytics seen:** PrizePlanted 1, PrizeTended 1-4, PrizeMedal 1, SeasonResult 1/2/3, LanternFace 2.

D14 — evenings. Attributes and DevHooks Season Roll 20000; observed/expected percent:
- **Fri 16:15, Golden Hour:** FairEvent 1, ends 1792772850, next 2@1792775250. frosted 26.48/26.67, golden 50.19/50.00, moonlit 10.09/10.00, jack 13.24/13.33.
- **Fri 16:30, no evening:** 40.28/40, 24.97/25, 14.46/15, 20.29/20.
- **Fri 17:15, First Frost:** 2, frosted 66.88/66.67.
- **Fri 18:15, Harvest Moon:** 3, moonlit 34.40/34.62.
- **Mon 26 Oct 00:15, Lantern Night:** 4, Dressing "halloween", next 2@1792976850; jack 42.84/42.86.
- **Mon 01:15:** First Frost, next 4 (Lantern Night every other hour).
- **Sun 1 Nov 22:15:** Lantern Night, jack 43.18/42.86, next 1.
- **Mon 2 Nov 00:15:** Harvest Moon, festival false, moonlit 43.13/42.86, jack 0.00/0.00.
- **Mon 2 Nov 00:30:** 50.07/50, 29.62/30, 20.31/20, 0/0.
- **Overall:** every favoured share is within 0.6 points (limit ±2).
- **Scan:** 896 slots, 84 Lantern Nights, 0 outside 26 Oct-2 Nov or ending after FestivalEndsAt. configProblems() == 0 is asserted at boot.

D15 — sales (DevHooks Stock, dev clock cleared):
- **Stock by window:**
  - 5975903 (before the opening): patch, sugarpie, lumina; no fall crop.
  - 5975904 and 5977919 (week 1): porcelain 3.
  - 5977920 (Fri 30 Oct 16:00): blackfutsu 3, no porcelain. 5978160 (Sat 31 Oct): blackfutsu 2.
  - 5979936: fairytale 2. 5981952 and 5983967: kabocha.
  - 5983968 (encore) and 5986295: all four.
  - 5986296 (finale): none.
- **Held seed (real Garden_Plant):** refused on Thu 22 Oct (unreleased); planted on Sat 31 Oct (released, off sale, live Stock_porcelain 0).
- **RareRestock:** as in FIXES #1.

D16 — standings:
- **Memory (Session 1):**
  - A boosted Porcelain (InstantGrows 1) weighed through the real Garden_Harvest in week 5 (Sat 21 Nov 12:15, Harvest Moon) recorded 297894 (297 lbs, tie 894). WeekBestLbs 297, WeekRank 1. Analytics FairEventWeigh 3 and WeekRaceEntered 5. The harvest group was unchanged.
  - A lower 120: store kept 297894.
  - Patch in week 5: "not this week's race crop".
  - FailNext 2 + Fairytale 500: the call returned in 0.0003 s; "try 1/2 failed: dev FailNext"; stored 500894.
- **Studio store (Session 2: DevDataMode Store, DevStoreTag d16; rows seeded in Edit):**
  - State: mode DataStore, suffix "_Studio_d16". The only stores opened were GiantPumpkinPrize_fall2026_Studio_d16 and GiantPumpkinRace_fall2026_w1_Studio_d16.
  - Names resolved: 156 builderman, 261 Shedletsky, 1 Roblox.
  - Tie: 5000999 (156) above 5000998 (261), in the store's sort and in PrizeRace1/2.
  - Encode/decode: 480997 decodes to (480, 997); 5000999 to (5000, 999).
  - WeekBestLbs 321 was read at join.
  - Plant wrote 200999 (PrizeRank 4).
  - Week 1, Porcelain:
    - 450 recorded 450997 (WeekRank 1).
    - Lower 200: no change. Black Futsu in week 1: refused.
    - Boosted 470 (InstantGrows 3) recorded after the 30 s gap (decision 2).
    - FailNext 2 + 480: the call returned in 0.0001 s; written 33.2 s later (gap + 2 retries).
  - Edit read afterwards: prize 156:5000999 261:5000998 1:300999 45671162:200999; week 45671162:480997 156:400900 1:350950.

Studio never touches a live store:
- In Memory (the Studio default), StandingsService makes no DataStoreService call at all.
- In Store mode every name is built with Balance.Data.StudioStoreSuffix .. tag.
- resolveStore refuses, before any DataStoreService call, any Studio name without that suffix or over 50 characters.
- Session 2's State lists only the two _Studio_d16 stores.
- A live server resolves the mode without reading any Dev attribute.

Dressing at three dev clocks (Session 1; Hub 199 in every state):
- **Pre-opening:** Gate home, 14 parked.
- **Halloween:** costumes on, Halloween set home, 8 parked. Map 826 + 5 FreeDecor parts parked by the occupied patch = report 104's 831.
- **After:** everyday pieces home, 14 parked.
- **Tag census:** the one tagged instance under ServerStorage is v258's own FreePatchDecor (Patch 1's decor while owned), not season code.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Each install checked the original bytes/djb2, applied the hunks by plain find, compared bytes/djb2 with the draft, compiled with loadstring, and read back. 44 of 44 scripts are strict. script_read tails: SeasonService 1545-1563, StandingsService 1008-1022.
- [x] Remote cross-reference: payloads match the architecture. Every handler has a caller (R1) except Season_Tend and Season_Face, whose callers are build step 5 (ISSUES #2).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService:385; untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). onFace refused 8 bad payloads. Both handlers start with RateLimiter.allow.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 3 (unchanged). StandingsService uses pcall(store.UpdateAsync, ...)/GetSortedAsync/GetAsync inside withRetry; E4 0.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Named constants only: calendar seconds, dev bounds, API names. loadstring appears only in my Edit install chunks.
- [x] Instances proved with search_game_tree / inspect_instance. Season_Tend and Season_Face are under ReplicatedStorage.Remotes. Edit dressing is unchanged (Gate home, SeasonParked 14). No fixture leaked.
- [x] get_console_output clean. Boot shows only the PlayerData mode line. The only warnings are the 4 intended "dev FailNext" lines and the MCP tool's own camera reset line.
- [ ] Luau strict type check. No analyzer is reachable. Types were walked by hand. Studio Script Analysis is the reviewer's check. Possible nit: devHarvest's IsA refinement before raceEntry.
- [x] Every Edit write chunk asserted GameId and PlaceId. Play-session chunks acted through DevHooks or remotes only.
- [x] Play sessions: 2, both stopped (Edit). Dev attributes removed: DevSeasonClock (session 1); DevDataMode, DevStoreTag and DevSeasonClock (session 2). A scan of every service finds no Dev* attribute.

ISSUES:
#1 [MEDIUM]: Walkthrough step 8 uses an absolute clock the extra tend has not reached
Location: architecture-v2-drop4.md, PLAY-TEST WALKTHROUGH steps 8-9
Expected: DevHooks Season Clock 1792782900 makes PrizeReady true.   Actual: the next extra tend opens at the step-6 tend time + 10,800 (PrizeNextTendAt). The step-6 tend happens after spawn on the season clock (37 s in my run; minutes for a computer-player), so at 1792782900 PrizeReady stays false and the step-9 tend is refused.
Impact: the computer-player run would fail at step 9; the game itself is right.
Fix: Game Master — at step 8 set the clock to the player's PrizeNextTendAt attribute (read on the Server), not the absolute value. The expected values 250 and 470 stand. Step 10 (next UTC day) is unaffected.
#2 [HIGH]: Foreman R1 x2 until the client ships (expected)
Location: ServerScriptService.Services.SeasonService:1557 (Season_Tend) and :1558 (Season_Face)
Expected: a FireServer site per handler.   Actual: no client file fires either remote yet.
Impact: mirror-gate blocks until build step 5. Players cannot tend before the client exists.
Fix: luau-scripter (build step 5) — Client.Season.tend() with the literal Remotes.Season_Tend:FireServer(), and the face picker with Remotes.Season_Face:FireServer(faceIndex), by exact path (no alias).
#3 [LOW]: The rollover's "record an older season, then reset" path cannot occur with one Seasons row
Location: SeasonService.rollover
Expected: D13 "a seeded stale season.id rolls over after recording".   Actual: only fall2026 exists. Its unrecorded finale records at join, including after endsAt, and a stale id (99) resets. The combination needs a second row.
Impact: none now.
Fix: luau-scripter — re-run D13's rollover when a winter row is added.
#4 [LOW]: World GUIs not built yet
Location: Bed<k>.BedSign.SignGui, both RaceFace.RaceGui, Entrance.ArchSign.SignGui
Expected: labels written.   Actual: the bed and board writers were proven with play-session fixtures. The arch TitleLabel is written once at init (not fixture-tested).
Impact: none until step 4.
Fix: experience-designer (step 4) — build them with the UI Brief names in Edit.

WAITING ON AIDEN:
- None. No price, product, schema change, publish or spend. The Studio stores *_Studio_d12 and *_Studio_d16 hold drill data only.

NOTES FOR STEP 5 (client):
- Season clock = workspace:GetServerTimeNow() + (ReplicatedStorage.SeasonClockOffset or 0). The client saw it in Session 1.
- Rows 29 and 30 need Notify branches.
- PrizeNextTendAt is on the season clock.
- PrizeFace is the saved pick; the model's Face attribute is what it wears now.
- Use PrizeDay/SeasonDayLeft at 1.

SCRIPT IDENTITY (Studio holds exactly these bytes; lines = newlines + 1):
- ServerScriptService.Services.SeasonService (ModuleScript, NEW) -> src-mirror/ServerScriptService/Services/SeasonService.luau: 1,563 lines; 51,753 bytes; djb2 3772031547
- ServerScriptService.Services.StandingsService (ModuleScript, NEW) -> src-mirror/ServerScriptService/Services/StandingsService.luau: 1,022 lines; 32,334 bytes; djb2 1444843525
- ServerScriptService.Services.GardenService -> src-mirror/ServerScriptService/Services/GardenService.luau: 2,018 -> 2,091 lines; 68,072 -> 71,354 bytes; djb2 1196708099 -> 2614855040
- ServerScriptService.Services.ShopService -> src-mirror/ServerScriptService/Services/ShopService.luau: 453 -> 483 lines; 14,932 -> 16,728 bytes; djb2 784110909 -> 789195402
- ServerScriptService.Main (Script) -> src-mirror/ServerScriptService/Main.server.luau: 366 -> 401 lines; 14,238 -> 15,885 bytes; djb2 2018097507 -> 3332333289
- ServerScriptService.Services.Analytics -> src-mirror/ServerScriptService/Services/Analytics.luau: 230 -> 244 lines; 7,238 -> 8,430 bytes; djb2 213555125 -> 2328443870
- ReplicatedStorage.Shared.SeasonCalendar -> src-mirror/ReplicatedStorage/Shared/SeasonCalendar.luau: 554 -> 555 lines; 19,749 -> 19,901 bytes; djb2 4262106848 -> 3155146619
- ReplicatedStorage.Shared.Config.Content -> src-mirror/ReplicatedStorage/Shared/Config/Content.luau: 1,322 -> 1,325 lines; 45,334 -> 45,532 bytes; djb2 2109131319 -> 1503026378
- This step: 8 scripts, 7,684 lines.
- Place: 42 -> 44 scripts; 22,408 -> 25,149 lines; djb2 sum 100,369,415,157 -> 108,725,581,020. A full listing taken after both sessions matches.
- **Gated scratch copy:** C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\d4s2\gate. It holds foreman.json, selene.toml, stylua.toml, releases/.schema-snapshot.json, content/, and src-mirror with the 8 drafts and their manifest rows (44 scripts, 25,149 lines, sum 108,725,581,020 = Studio).
  - `node T-Interactive/pipeline/foreman.mjs mirror-gate <copy>`: **MIRROR GATE FAILED — 2 blocking, both R1** (SeasonService.luau:1557 Season_Tend, :1558 Season_Face).
  - remote-audit 2 (9 handlers, 8 callers); exploit-lint 0; content-lint 0.
  - schema-guard 0: v3 63511b45536c0867 over snapshot v2 f8bac6048cbe344a.
  - selene 0 (exit 0); stylua 0 dirty.
  - The report is at gate\reports\last-gate.json.
- Drafts (same bytes): ...\scratchpad\d4s2\new\. Originals: \orig and \ref. Install chunks: \chunks. The repo, including src-mirror/, was not touched (git diff empty).
TOTAL: 44 scripts, 25149 lines
READY FOR REVIEW
