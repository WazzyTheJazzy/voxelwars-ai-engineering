<!-- Drop 2 build step 3a (2026-10-12): the contest server (schema v2, ContestRound, ContestService, hooks, rows 25-28).
     luau-scripter; filed verbatim by the Game Master from its handback. GM verification and D10 follow (reports/v2/drills-d2.md). -->
=== SCRIPTER REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), build step 3a: the contest server (server step 2 of Drop 2)
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405, universe 10770294697)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/47-luau-scripter-contest-server.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md
- Read: all of B, plus A1, A5, A7, A8, C1, C3, D step 3a, E (D10, D11) and the Game Master decisions 1-11.
- Decisions 7-11 were committed while I worked (22c4acf). They cover the world and the step-5 client; none changes this server step.
Mode: E cross-cutting (the server half only: 2 new modules and 8 modified scripts; no client, GUI, world or remote change)
Task: The weigh-off's server half and its data: schema v2 with migration 1, ContestRound, ContestService, StageService.showWeighOff and the podium title, the GardenService hook, publish, rail and water gain, Main wiring, Analytics.custom, and the Balance and Content rows.

SCRIPTS CREATED:
- ServerScriptService.Services.ContestService (ModuleScript, 591 lines, 21,439 bytes, djb2 1217885878). It owns:
  - rounds, entries and standings (with the fair's growers);
  - the ceremony at each boundary, the grant (idempotent through contest.lastRound) and the contest attributes;
  - Ui_Notify rows 26-28 and the contest analytics;
  - onJoin, clear, and dev("State") in Studio only.
- ReplicatedStorage.Shared.ContestRound (ModuleScript, 84 lines, 3,281 bytes, djb2 3020373265): pure round maths (bounds, lanternsLit, prizeFor, rankFor). It requires Balance only.

SCRIPTS MODIFIED:
(Lines = newlines + 1. Every write went through a guarded execute_luau chunk; see VERIFICATION.)
- ServerScriptService.Services.PlayerSchema (ModuleScript, 113 -> 142 lines; 3,127 -> 4,241 bytes; djb2 387829165 -> 4190857593). [rewrite]
  - SCHEMA_VERSION 2, type Contest, Profile.contest and DEFAULTS.contest.
  - MIGRATIONS = { [1] = function ... } inside the table literal. It adds a fresh contest table (never the frozen DEFAULTS), replaces a stray non-table contest, sets SCHEMA_VERSION 2 and returns old.
  - Header updated.
- ServerScriptService.Services.PlayerData (ModuleScript, 1489 -> 1491 lines; 48,424 -> 48,563 bytes; djb2 4214509215 -> 3077572947). [surgical]
  - SEED_NESTED_FIELDS gains "contest"; devSession gains contest.
  - The header's writer list gains ContestService; the seed comment is reflowed.
  - Nothing else: load, save, locks, reconcile, migrations and OUTCOME_NEWER are byte-identical.
- ServerScriptService.Services.StageService (ModuleScript, 679 -> 719 lines; 21,453 -> 23,376 bytes; djb2 2967712573 -> 2863555180). [surgical, rebuilt from Studio's own lines]
  - scheduleIdleDisplay(seconds: number?) uses `seconds or Visual.DisplayIdleAfterSeconds`. It is the only moved function changed; startShow's call `scheduleIdleDisplay()` is byte-identical.
  - New StageService.showWeighOff(seconds): writeDisplay(Text.DisplayWeighOff, "", ""), then scheduleIdleDisplay(seconds), the same token rule.
  - New writePodiumTitle(), called from init after writeStaticSigns. Exact path Map.Hub.Podium.TitleBoard.TitleGui.TitleLabel; it skips quietly while TitleGui is missing.
  - New export StageService.RecordShoutId = MESSAGE.ShoutRecord.
  - NAME gains Hub, Podium, TitleBoard, TitleGui and TitleLabel.
  - Header updated. resolveHub, writeStaticSigns and every other moved function are byte-identical to 4868657.
- ServerScriptService.Services.GardenService (ModuleScript, 1840 -> 2018 lines; 60,920 -> 68,072 bytes; djb2 1002407282 -> 1196708099). [surgical, rebuilt from Studio's own lines]
  - The B10 changes 2-5:
    - setHarvestHook, with a default `_harvestHook` that returns nil.
    - onHarvest calls the hook right after the cropIndex/mutationIndex locals and before pickShout and the first notify. The call is under pcall and warns on failure.
    - ContestEntry(a = rank, b = lbs) is sent between RowComplete and Harvest.
    - publishPlayer writes ContestFirsts/Seconds/Thirds/Entered, HeaviestCrop and HeaviestMutation.
    - refreshSlots and resetSlotAttributes write WaterGainLbs.
    - writeRail runs from publish (owner's patch) and from releasePatch (off, before the decor returns).
    - resolveRail resolves the rail by exact path at init.
  - Change 6 (free-patch sign copy) needed no code: releasePatch already writes Text.OwnerSignEmpty and OwnerSignEmptySub; only the Content rows changed.
  - FairRecord now compares the shout id with StageService.RecordShoutId. The dead ShoutRecord row left GardenService's MESSAGE (it never sent it).
  - MESSAGE gains ContestEntry. NAME gains the rail names, plus a new RAIL table.
  - New helpers rosetteImage and setImage. Header updated.
- ServerScriptService.Services.Analytics (ModuleScript, 193 -> 230 lines; 5,801 -> 7,238 bytes; djb2 1537398692 -> 213555125). [surgical]
  - Analytics.Custom = { WeighOffEntered, WeighOffPlace, FirstWeighOff }.
  - Analytics.custom(player, eventName, value?): task.spawn + pcall through the existing run(), with LogCustomEvent(player, name, value or 1). Unknown names are ignored. Studio logs "custom <name> <value> <player>".
  - Every existing function is byte-identical. Header updated.
- ServerScriptService.Main (Script, 357 -> 366 lines; 13,566 -> 14,238 bytes; djb2 4106680404 -> 2018097507). [surgical]
  - Requires ContestService and runs ContestService.init() last: PlayerData -> StageService -> GardenService -> ShopService -> MonetizationService -> ContestService.
  - joinData calls ContestService.onJoin after ShopService.onJoin.
  - leave: RateLimiter.clear -> ContestService.clear -> ShopService.clear -> GardenService.clear -> MonetizationService.clear -> PlayerData.release.
  - DevHooks op "Contest" -> ContestService.dev("State").
  - Header and dependency comment updated. The remotes, boot asserts and store-name assert are unchanged.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 366 -> 402 lines; 11,682 -> 13,886 bytes; djb2 4186816207 -> 4076836258). [surgical]
  - New Contest table: the server-read keys (below).
  - 8 new Audio rows.
  - Header updated.
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 703 -> 823 lines; 20,769 -> 26,406 bytes; djb2 2424005064 -> 3175038282). [surgical]
  - Types FairGrower and ContestRibbon; tables FairGrowers (+ FairGrowerById, with a duplicate-id assert) and ContestRibbons.
  - Messages 25-28; Text, Lines, Copy, Attributes and Tags rows (below).
  - The header describes rows 25-28. The writers comment is corrected: StageService has written the scale-show attributes since step 2.

REMOTES:
- No remote was added, removed or rewired.
  - Still 8 RemoteEvents, 7 OnServerEvent handlers and 8 literal FireServer call sites.
  - The gate's remote-audit reports handlers 7, callers 8, findings 0.
  - The four Garden handlers are unchanged, and each still starts with RateLimiter.allow.
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex, a?, b?, c?, d?; numbers only on rows 25-28). Handled by StarterPlayer.StarterPlayerScripts.Client.Notify, unchanged: it accepts the rows (in range, finite) and has no route for them yet (text "", nothing shown). Senders:
  - 25 ContestEntry(a = rank, b = entry lbs): fired by ServerScriptService.Services.GardenService (onHarvest, FireClient, in the harvest group before Harvest).
  - 26 ContestCeremony(a = the closed round's end time, b = player entrants): fired by ServerScriptService.Services.ContestService (closeRound, FireAllClients, only with at least 1 entrant).
  - 27 ContestFirstEntry(no values): fired by ContestService.grant through GardenService.notify (FireClient), just before 28, on a profile's first granted weigh-off.
  - 28 ContestResult(a = place 1-3, 0 = thanks; b = coins; c = entry lbs; d = entry crop index): fired by ContestService.grant through GardenService.notify, after the grant commits.
- Garden_Plant, Garden_Water, Garden_Harvest and Garden_Boost (RemoteEvent, client->server, payload: slotIndex [, seedIndex]): fired by the unchanged client, handled by GardenService. The handlers are unchanged; onHarvest's validation prefix is untouched.

INTERFACE CONTRACT:
- Attributes (B4, as built):
  - ContestService is the one writer of these, each written on change:
    - ReplicatedStorage ContestStartsAt / ContestEndsAt (number): the open round, os.time() whole seconds.
    - ContestEntrants (number): player entries in the open round.
    - ContestCeremonyUntil (number): os.time() at the close + CeremonySeconds while a ceremony runs, reset to 0 at its end.
    - PodiumRoundEndsAt (number): ContestEndsAt, or the closed round's end during a ceremony.
    - Podium{1,2,3}{Lbs, CropIndex, MutationIndex, UserId, Grower} (number). UserId is 0 for a grower; Grower is the FairGrowers index, 0 for a player; Lbs 0 is an empty place.
    - Player ContestEntryLbs and ContestPlace (number; session only, 0 = no entry).
    - Readers: the step-5 clients (Podium, Hud, PatchView, ContestCard) through ClientState.
  - GardenService.publish (from the profile) writes:
    - Player ContestFirsts, ContestSeconds, ContestThirds and ContestEntered (number);
    - Player HeaviestCrop and HeaviestMutation (string, from records).
  - GardenService.refreshSlots and resetSlotAttributes write WaterGainLbs (number) on each slot model: weightOf(settled + watering seconds) - weightOf(settled), with Brass Can seconds when owned; 0 on empty slots. Replicated, never saved.
  - GrowerIndex (FairNpc and GrowerPumpkin models) is the world-builder's; it is already set on Fairgoer1-3 and Trolley1-3. ContestService reads Content.FairGrowers, not GrowerIndex.
  - Names live in Content.Attributes, with UserId and Grower as the podium suffixes beside the existing Lbs, CropIndex and MutationIndex. The client hook names (LanternsLit, MarkerPlace, CardKind, CardCount, LastPlaceTag, LastHop, ShownRound, CeremonyPhase) are constants for step 5.
- Config keys (server-read, added now):
  - Balance.Contest.RoundSeconds = 600, OffsetSeconds = 150, CheckSeconds = 1, CeremonySeconds = 6.
  - Balance.Contest.PrizeDivisors = {2, 3, 5}, PlaceMinCoins = {40, 25, 15}, ThanksDivisor = 10, ThanksMinCoins = 10.
  - Balance.Contest.LanternAtShare = {0, 0.225, 0.45, 0.675, 0.9}, LanternOneDelaySeconds = 7.
  - Balance.Contest.RehopAtSeconds = 0.6, RehopGapSeconds = 0.4. checkConfig reads these two; Podium reads them in step 5.
  - Balance.Audio, per Game Master decision 2 and B12. Sfx.init preloads every Audio row, so each is read now.
    - WeighOffBell = {9113421863, volume 1, speed 1, regionEnd 1.5}
    - WeighOffFanfare = {1841173505, volume 0.3, speed 1, regionEnd 0}
    - PodiumHop = {9126267420, 0.3, 1.25, 0}
    - LanternLight = {9120917813, 0.2, 0.8, 0}
    - Prize = {9126073318, 0.45, 0.9, 1.0}
    - Thanks = {9116394545, 0.3, 1, 0.5}
    - PlaceTag = {9119195254, 0.25, 1, 0.3}
    - GateSparkle = {9116394545, 0.4, 1, 0.5}
- Keys deferred to step 5 (client-only readers, not added):
  - Contest: HopAtSeconds, FirstHopScale, NamesAtSeconds, ResultAtSeconds, ClearGapSeconds, ConfettiByPlace, PulseSeconds, PulseLightHex, PulseLightRange, PulseLightBrightness, HopSeconds, HopArcStuds, PodiumHopAfterLandSeconds, PodiumDisplayShare, PodiumMaxDiameterStuds, PodiumMinDiameterStuds, BellSwings, BellSwingSeconds, BellSwingDegrees, CardHoldSeconds, CardPanelWaitSeconds, CardMiniPodiumBeyondStuds, PurseHoldMaxSeconds, MarkerGlowSeconds, RailInViewStuds, RailSparkles.
  - WeighIn: HostLineAtSeconds, PlaceTagAtSeconds, PodiumHopAtSeconds, ReturnAtPlacedSeconds.
  - Npc: PriorityWaitSeconds, LineDeferMaxSeconds.
  - Sfx: LanternHearStuds.
- Content rows as built:
  - Messages: 25 ContestEntry, 26 ContestCeremony, 27 ContestFirstEntry, 28 ContestResult, all with text "" (28 rows).
  - FairGrowers (with FairGrowerById): fern/Fern/sugarpie/120, theo/Theo/cinderella/350, mabel/Mabel/jarrahdale/900.
  - ContestRibbons: first 1 #ef7d22 Contest_1st; second 2 #2aa89c Contest_2nd; third 3 #e3699b Contest_3rd; entry 0 #e8cf8a Contest_Entry.
  - Text (18):
    - OwnerSignEmpty "Waiting for a grower" and OwnerSignEmptySub "the next player to join gets it";
    - new PodiumTitle "The Weigh-Off", DisplayWeighOff "The Weigh-Off!" and RailCount "×%s".
  - Lines (10): HostCall and HostWinners.
  - Copy (92):
    - changed: ButtonFindSeeds "Seed stall", StallNextCart "Fresh seeds coming", IndexBonus "Fill row: +{coins} coins";
    - the 23 new rows exactly as B12 lists them (WaterGain through RibbonsHeaviest).
  - Tags: + GrowerPumpkin.
  - Glyphs: only U+00B7 and U+00D7.
  - These counts match playtester Test 6: Messages 28, FairGrowers 3, ContestRibbons 4, Lines 10, Text 18, Copy 92, Audio 35.
- Authority:
  - The server owns round bounds (os.time()), entries (only from a committed Garden_Harvest, with the server's weightOf), standings and ranks, the frozen podium, every grant, the display's weigh-off line, the gate rail text and images, the water gain and the podium title.
  - No client input is new. Growers are never granted anything.
- APIs:
  - ContestService: init(); enter(player, lbs, cropIndex, mutationIndex): number? (the hook); onJoin(player); clear(player); dev("State"): string (Studio only).
  - GardenService.setHarvestHook((Player, number, number, number) -> number?).
  - StageService.showWeighOff(seconds) and StageService.RecordShoutId.
  - ContestRound: bounds(t, length, offset), lanternsLit(now, startsAt, endsAt, ceremonyUntil), prizeFor(place, lbs), rankFor(lbs, podium, selfUserId).
  - Analytics.custom(player, eventName, value?) and Analytics.Custom.

INSTANCES CREATED:
- None, beyond the two ModuleScripts listed above.
- The Edit-time ServerStorage attributes DevDataMode "Store", DevStoreTag "s3a" and DevContestRoundSeconds 90 were set for the checks and are all removed. A scan of the whole DataModel finds no Dev* attribute; ServerStorage holds only Templates.

ASSETS USED:
- rbxassetid://9113421863: Audio.WeighOffBell (Game Master pick, reports/v2/43), listed under verified in content/assets.json.
- rbxassetid://1841173505: Audio.WeighOffFanfare (Game Master pick), verified in content/assets.json.
- The other six Audio rows reuse ids already in Balance and in assets.json (9126267420, 9120917813, 9126073318, 9116394545, 9119195254).
- No rbxassetid string literal was added; rail images go through Portraits.image() at runtime.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

REVIEWER'S NEXT-STEP NOTES (reports/v2/46), how each was followed:
1. Hook placement:
   - The hook runs after onHarvest's cropIndex/mutationIndex locals and before pickShout and the first notify, so the Show_<UserId> model and its LandAt exist before the standings change.
   - ContestEntry goes between RowComplete and Harvest.
2. showWeighOff has its own delay through scheduleIdleDisplay's new optional parameter. Diffed against 4868657, every other moved function in StageService is byte-identical; only scheduleIdleDisplay changed (3 lines).
3. The drift is closed by construction:
   - StageService exports RecordShoutId and GardenService compares against it; GardenService's own ShoutRecord row is gone.
   - Proved in play: a 952-lb record weigh sent FairRecord `21,1,952` and the shout `13,4,952,0,0,Partydude896`.
4. Exact paths:
   - the podium title by Map.Hub.Podium.TitleBoard.TitleGui.TitleLabel;
   - the rail by Gate.RibbonRail.RailBoard.<RailFront|RailBack>.Items.<Ribbon|First|Second|Third>.<Picture|CountLabel>.
   - Every step is a non-recursive FindFirstChild. resolveHub's recursive searches are untouched.
5. Main's init order is kept (PlayerData -> StageService -> GardenService -> ...), so GardenService.checkConfig still runs before any remote binds.
6. Sizes:
   - GardenService has 133 top-level locals (limit 150). It was 127; +6, each with a reason: RAIL, _harvestHook, rosetteImage, setImage, writeRail, resolveRail.
   - StageService: 719 lines, 66 locals (+1, writePodiumTitle). ContestService: 52 locals.
   - Counted two ways that agree: the column-0 counter (count-locals.mjs) and the Luau compiler in Studio. GardenService compiles with 67 extra locals before its final return and fails at 68 (200 - 67 = 133); StageService 134/135 (66); ContestService 148/149 (52).

DECISIONS (for the reviewer):
- B3.1 says the cart-alignment boot assert is "skipped under the Studio dev length". I assert it always, on the Balance values: RoundSeconds % Shop.WindowSeconds == 0 and OffsetSeconds % WindowSeconds == WindowSeconds / 2. It never reads the dev length, so a drill can't trip it, and a bad live config still stops the boot.
- checkConfig adds four asserts beyond B3.1, each backing a B3.5 claim:
  - PrizeDivisors ascending, and ThanksDivisor at least the 3rd divisor ("prizes are ordered");
  - CheckSeconds > 0;
  - CeremonySeconds shorter than this server's round length (the dev minimum of 30 s keeps this true);
  - the three MESSAGE ids exist.
  - Every B3.1 assert is present, including the re-fill timing check, written with (PODIUM_PLACES - 1) for the two gaps.
- onHarvest calls the hook under pcall. By the time it runs, the sale, ribbons and Index have committed, so a broken hook warns once per failure and costs only the entry. It can never cut off the harvest group (the client waits for Harvest).
- ContestService.onJoin writes the player's attributes from the open round's state, not a blind 0/0. markReady comes before MonetizationService.onJoin's pass checks, which can yield, so a harvest landing in that gap keeps its entry.
- ContestService.clear also zeroes the leaver's own ContestEntryLbs and ContestPlace. A DevHooks Rejoin keeps the same Player object, which case f relies on.
- ContestCeremonyUntil:
  - It is os.time() at the close + 6 (whole seconds), and is set back to 0 when the ceremony ends ("0 = none").
  - The podium switch runs on task.delay(CeremonySeconds) from the close, so the two can sit up to about 1 s apart (observed: …356 vs …356.3).
- DevContestRoundSeconds is read once at init (Studio only, whole 30-3600; any other value warns once), the same rule as PlayerData's Dev attributes.
- The rail and the podium title are quiet while their GUIs are missing (the task says "does nothing" and "skip quietly"); no boot warning names them. Playtester Tests 1 and 5 are where a misnamed GUI shows up.
- The rail writes the 1st/2nd/3rd Picture images from Content.ContestRibbons portraits (B10 READS: Portraits Contest_*). The ladder item uses the existing tierImage(heaviestLbs). The client owns PopScale.
- rankFor never counts an empty place (Lbs 0), matching B4's "Lbs 0 = an empty place".
- Audio.WeighOffBell volume is written as `1` (decision 2's "1.0").

NOTES FOR STEP 5 (client):
- The current client ignores rows 25-28: Notify validates them, finds no route, and drops them silently.
- A harvest that arrives in the moment between a boundary and the next 1 s boundary check closes the round from inside onHarvest, through enter's advance-first rule (B3.2). In that case:
  - ContestCeremony, [ContestFirstEntry] and ContestResult for the closed round reach the harvester before that harvest's WeighSlot. Route 26-28 outside the fact buffer.
  - showWeighOff replaces that weigh's display line.
- The podium attributes change together in one server step. The ceremony's frozen podium keeps a leaver's UserId until the end.

MIGRATION CHECK (Store mode, DevStoreTag "s3a", store GiantPumpkinPlayer_v1_Studio_s3a; the d10 store was never used):
- Seeded with `H:Invoke("Rejoin", P.Name, <d10-v1-profile.json value>, "raw")`. The first join of the session was a New profile; the Rejoin released it and stored the raw v1 value.
- After the Rejoin's load:
  - Session: outcome "Loaded", writable true, contest {lastRound 0, entered 0, firsts 0, seconds 0, thirds 0}.
  - Attributes: Coins 7613, Heaviest 777, PumpkinsSold 13, GrowTokens 2, TutorialStep 6, SlotsUnlocked 3; Seeds patch 4, lumina 1, jarrahdale 2, atlantic 2; ContestEntered/Firsts/Seconds/Thirds 0; HeaviestCrop "patch", HeaviestMutation "frosted"; ContestEntryLbs 0 and ContestPlace 0.
- PeekStore right after the load, a field-by-field diff of fixture vs stored. Exactly 3 differences:
  - SCHEMA_VERSION 1 -> 2;
  - _lock added (this session's lock);
  - contest added {firsts 0, seconds 0, thirds 0, entered 0, lastRound 0}.
  - Every v1 field is identical: slots, index, records, daily, seeds, shopBought, shopWindow, rowsPaid, receipts, coins, lastSeen and the rest.
  - This shows the migrated v2 profile is written in the load's own UpdateAsync.
- SaveNow returned "saved". PeekStore then shows SCHEMA_VERSION 2 and contest zeros, plus the join's settle (lastSeen 1791852821; s2 growthSec 448 -> 16122 at the pass's 2x); coins 7613 and the receipt ledger are unchanged.
- Session B (Stop, then Play, same tag): outcome "Loaded" (no migration needed), the same attributes, and PeekStore still v2 with contest zeros.
- Server log: only "PlayerData: mode DataStore (store GiantPumpkinPlayer_v1_Studio_s3a)". There is no reconcile warning.

D11 (Memory mode, DevContestRoundSeconds 90, the D11 seed, the creator account with all 3 passes)
- Setup:
  - Harvests went through the real Garden_Harvest from the Client after standing at the slot.
  - Client rows were recorded with the drills-v2 prelude, each prefixed with the server time.
  - A server-side recorder thread logged the RS attribute changes and took a DevHooks Contest snapshot 1 s into each ceremony.
- At boot: ContestStartsAt 1791852900, EndsAt 1791852990 (length 90), entrants 0, CeremonyUntil 0. Podium 1 = 900/crop 4/Grower 3, 2 = 350/crop 5/Grower 2, 3 = 120/crop 2/Grower 1, all UserId 0. PodiumRoundEndsAt = ContestEndsAt.
- After the seed: s1 patch 126, s2 patch 56, s3 jarrahdale 949, all ripe; UserId 45671162.
- Session 1 (cases a, b, c, d, i), about 4.3 min:
  - a: harvest s1 at 1791852960.5.
    - Rows: `18,1`, `22,1,…,0`, **`25,3,128`**, `4,1,128,128,0`. ContestEntry comes after IndexNew and before Harvest; 128 lbs is the 2x drift on 126.
    - Server: ContestEntryLbs 128, ContestPlace 3, ContestEntrants 1. Podium3 = 128/crop 1/UserId 45671162/Grower 0; Podium1Grower 3, Podium2Grower 2. Fern is off the podium.
  - b: harvest s2 (66 -> 69 lbs).
    - Rows: `18,2` and `4,1,69,69,0`, with no row 25; ContestEntryLbs is still 128 and ContestPlace 3.
  - c: at T1 = 1791852990, all three rows arrived at 991.0.
    - Rows: `26,1791852990,1`, `27`, **`28,3,25,128,1`** (max(15, 128 // 5) = 25).
    - Server: ContestThirds 1, ContestEntered 1, Coins +25 (Analytics ending 222). Session contest {lastRound 1791852990, entered 1, thirds 1}.
    - Analytics, in order:
      - `economy Source Coins 25 ending=222 Gameplay WeighOff_3rd`
      - `custom WeighOffEntered 1`
      - `custom WeighOffPlace 3`
      - `custom FirstWeighOff 1`
  - d: harvest s3 (952 lbs) in round 2 (it landed at T1 + 10.8 s).
    - Rows: `18,3`, `21,1,952` (FairRecord), `22,4,…,0`, **`25,1,952`**, `4,4,952,19040,0`, then the shout `13,4,952,0,0,Partydude896` to all.
    - Standings: Podium1 952/UserId 45671162/Grower 0, Podium2 900/Grower 3 (Mabel), Podium3 350/Grower 2 (Theo).
    - At T2 = 1791853080: `26,1791853080,1`, then **`28,1,476,952,4`** (952 // 2), and no row 27.
    - Server: ContestFirsts 1, ContestEntered 2, Coins +476 (ending 19,738). Session lastRound 1791853080.
    - Analytics: `WeighOff_1st` (Source, 476, ending=19738), `custom WeighOffEntered 1`, `custom WeighOffPlace 1`, and no FirstWeighOff.
    - T3 had no entrant: a quiet reset with no row 26; the growers are back and PodiumRoundEndsAt equals ContestEndsAt at once.
  - i (open round): bounds 1791852990..1791853080, length 90, ceremonyUntil 0. Entries ranked: the player 952 at seq 5, Mabel seq 3, Theo seq 2, Fern seq 1. Growers have seq 1-3; the player's seq is above them (4 was the 128-lb entry).
- Session 2 (cases e, h, i during a ceremony, f), about 3.4 min:
  - e: Rejoin seed {coins 500, …, contest {lastRound = Ta = 1791853350}, ripe patch in s1 and s2}.
    - Session contest.lastRound 1791853350: the new "contest" seed field works.
    - Harvest s1: `25,3,129`.
    - At Ta: **`26,1791853350,1`** arrives, with **no row 27 and no row 28**. ContestEntered 0 and ContestThirds 0; Coins = 500 + the two sales only (769). Analytics logged only the two Sale_patch lines.
  - h: a client-side timer fired harvest s2 at Ta + 2.0, inside the window.
    - Rows: `18,2`, **`25,3,140`** (rank in the new round), `4,1,140,140,0`.
    - At the fire: PodiumRoundEndsAt 1791853350 (= Ta, frozen), ContestEndsAt 1791853440, ContestCeremonyUntil 1791853356. At Ta + 3.0, PodiumRoundEndsAt was still Ta.
    - Recorder:
      - 1791853350.3: ContestStartsAt/EndsAt 1791853350/1791853440, entrants 0, CeremonyUntil 1791853356, and no PodiumRoundEndsAt change;
      - 352.0: ContestEntrants 1, with the podium untouched;
      - **356.3: CeremonyUntil 0, Podium3Lbs 140, PodiumRoundEndsAt 1791853440.**
  - i (during the ceremony, the recorder at 1791853351.3):
    - Frozen podium attributes: 900/0/3, 350/0/2, 129/45671162/0, roundEnds 1791853350.
    - DevHooks Contest: {"endsAt":1791853440, "startsAt":1791853350, "length":90, "ceremonyUntil":1791853356, "frozen": {"endsAt":1791853350, "top": [Mabel seq 3, Theo seq 2, player 129 seq 4]}, "entries": [Mabel seq 3, Theo seq 2, Fern seq 1]}.
  - f: Rejoin with no seed in the same round.
    - Before: ContestEntryLbs 140, ContestPlace 3, entrants 1.
    - After: DataState Ready, ContestEntryLbs 0, ContestPlace 0, ContestEntrants 0, Podium3UserId 0 (Fern back).
    - At Tb = 1791853440: **no row at all** (no 26, 27 or 28). The recorder logged only ContestStartsAt/EndsAt and PodiumRoundEndsAt = 1791853530; Coins stayed 769 and ContestEntered 0.
  - The first attempt at h, in session 1, landed at T1 + 10.8 s because of MCP latency. The ceremony windows were then proven at Ta with the client-side timer and the recorder.
- Session 3, B5 and publish check (Memory, no Dev attribute), about 1 min:
  - The real round: ContestStartsAt 1791853350, EndsAt 1791853950 (600 s, offset 150); growers 3/2/1 on the podium.
  - WaterGainLbs:
    - s1 fresh Patch sprout **56** (Brass Can owned; B5's "+56");
    - s2 patch 126 lbs: 12 (138 - 126);
    - empty s3-s5: 0.
  - The seeded contest {2, 1, 3, 9} published as ContestFirsts 2, ContestSeconds 1, ContestThirds 3, ContestEntered 9; HeaviestCrop "lumina", HeaviestMutation "frosted".
  - The free patch (Patch2) reads "Waiting for a grower" / "the next player to join gets it".
  - TitleGui and RailFront are absent and were skipped silently.
- Every session's server log held only "PlayerData: mode Memory …" (the designed Studio notice). The client console showed one Studio Assistant camera line, which is not from game code. All three sessions were stopped, and get_studio_state shows Edit.

GATE AND n/n:
- The same edits are in the gated copy: scratchpad\d2-build\gp\src-mirror. The 10 changed files are byte-identical to Studio (scratchpad\d2-build\s2\out was synced into it).
- `node T-Interactive/pipeline/foreman.mjs mirror-gate <gp>` exited 0: **MIRROR GATE PASSED, 35 mirrored scripts, 0 findings**. Output in scratchpad\d2-build\gate-s2.txt.
  - remote-audit 0 {handlers 7, callers 8, purchaseRegions 0}; exploit-lint 0; content-lint 0; selene 0; stylua 0.
  - schema-guard 0: version 2, hash f8bac6048cbe344a; previous {version 1, hash 89926e7981727ccb}. S2 passes (the version moved with the hash) and S3 passes (a migration from 1 inside the MIGRATIONS literal).
- Studio inventory: scratchpad\d2-build\studio-after-s2.txt, 35 sorted rows, `path|Class|RunContext|Enabled|lines|bytes|djb2`.
- `node T-Interactive/games/giant-pumpkin/tools/mirror-from-copy.mjs studio-after-s2.txt gp\src-mirror mirror-input-s2` printed **"35 Studio scripts, 35 local matches, 0 problems"**. It wrote manifest.json and page-1.json to scratchpad\d2-build\mirror-input-s2.
- After all three play sessions, the Studio inventory hashes to 401000726, the same as the saved file, so no Source changed.
- T-Interactive/games/giant-pumpkin/src-mirror was not written; it still equals the pre-step copy.
- gp\src-mirror\.mirror-manifest.json was left as the Game Master's file (mirror-gate reads it only for completeness).
- Byte-identical to the baseline: MonetizationService 2016259987, ShopService 784110909, RateLimiter 2139290368, ShopSecrets 3512674738, Products 540110262, and all 15 client scripts.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Every write chunk first asserts game.GameId == 10770294697 and game.PlaceId == 94361761899405.
  - It proves each target's current Source equals the pristine copy (djb2 + bytes), rebuilds the new Source from Studio's own lines plus literals, checks the result's djb2 + bytes, and compile-checks it with loadstring (nothing runs). Only then does it write, and it returns lines/bytes/djb2 with the first and last line.
  - ContestService went in two verified halves. The first two attempts failed to parse in the MCP and wrote nothing (cause under ISSUES).
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). Unchanged: 7 handlers, 8 callers, R1 0. Rows 25-28 are server->client only.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1 (MonetizationService.luau:385, untouched).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler was added; ContestService has no remote handler. GardenService's four handlers are unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2. No DataStore code changed, and E4 is 0.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - The place numbers 1-3, PODIUM_PLACES 3 and THANKS_PLACE 0 are structural constants.
  - The dev bounds 30/3600 are named Studio-only constants, as B12 says ("not Balance").
  - grep finds no wait(/spawn(/delay(/loadstring/TODO/FIXME/InvokeClient in the server or shared code.
- [x] Instances proved with search_game_tree / inspect_instance: the Edit inventory shows both new ModuleScripts at their B9 paths (35 scripts in all).
- [x] get_console_output clean: only the designed PlayerData mode notices, plus one Studio Assistant camera line (not game code).

ISSUES:
- None. Two MCP process lessons for luau-notes (no game impact):
  - Luau allows `;` only as a terminator after a statement. A line starting `;(x :: any).y = z` directly after `else` (or at a block's start) is a parse error. The Assistant reports it only as "CommandExecution:54: Failed to parse command code", with no line. Write such assignments through a typed `local t: any` instead.
  - A Server chunk that waited about 12 s made the MCP request time out after about 100 s of blocking. For timed drills, keep each call under about 5 s and put the waiting in a background thread inside the session (a client timer or server recorder in _G), then read its log.
- For awareness: the drill store GiantPumpkinPlayer_v1_Studio_s3a now holds a v2 profile for u_45671162. It is a Studio store; the live store was never opened.

WAITING ON AIDEN:
- None. The blueprint's Drop 2 live_publish ask already carries the v2 rollback note (B7). The schema change is additive with migration 1, checked above.

TOTAL: 10 scripts, 6,866 lines
READY FOR REVIEW