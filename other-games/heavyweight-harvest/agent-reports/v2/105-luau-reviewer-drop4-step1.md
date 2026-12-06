=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", review of build step 1 (an early, focused review of the save format and the season maths)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/105-luau-reviewer-drop4-step1.md (returned here, not written; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (report 101 verbatim + Game Master decisions 1-9; decision 2: Standings.RaceAllowsInstantGrow = true)
Task: build step 1 against the v258 mirror (bd7514e..68bf96a): PlayerSchema v3, PlayerData field lists and dev paths, Balance, Content, Portraits (37 stand-ins), the new SeasonCalendar; first review of these six.
Scope: MEDIUM — 6 scripts read in full (4,297 lines), 14 integration points checked; out of scope: the 36 scripts byte-identical to v258 (manifest hashes, bd7514e vs 68bf96a), and build step 2 (SeasonService, StandingsService, GardenService, ShopService, Main, Analytics), which luau-scripter is writing in Studio now
Completeness: every in-scope script read to its last line, counts matched (PlayerSchema 199, PlayerData 1,500, Balance 563, Content 1,322, Portraits 159, SeasonCalendar 554 = the manifest's line counts)
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- reports/v2/gate-d4-step1.json (2026-10-15T14:20:37Z): 42 files, 0 findings, 0 blocking. Schema-guard reads v3 63511b45536c0867 over the v2 snapshot f8bac6048cbe344a, and S2/S3 are clean.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: "Step 1 must never ship alone" has two more effects than report 103 names
Location: ServerScriptService.Services.ShopService:149-166 (announceRestock, v258, unchanged) (mirror: src-mirror/ServerScriptService/Services/ShopService.luau:149), together with ServerScriptService.Services.PlayerSchema:14 (SCHEMA_VERSION = 3)
Expected: the architecture's step-2 ShopService change ("announceRestock skips always crops, so an always-stocked fall variety never repeats RareRestock every 5 min") lands together with stockFor's sale windows. Nothing from this working session is published before the Drop 4 gates pass.
Actual: report 103 names three effects of publishing step 1 alone: the stock listing (#1), the season not running (#1) and the four unreleased crops on the client (#2). Published as it stands, the place would also do two more things:
- (a) RareRestock would fire in every 5-minute window from Fri 6 Nov 16:00 UTC; on v258 it fires in about 46% of windows. Fairytale has rarity 3 (= Shop.RareToastMinRarity) and always = true, so it is listed in every window. In the ~54% of windows with no Jarrahdale, Cinderella, Peanut or Atlantic, every server toasts "Fairytale seeds just came in on the cart!". In week 4 the toast names Kabocha. Changing stockFor alone still leaves this in weeks 3-5.
- (b) Every joining player's save would migrate to v3 (acquire transform, PlayerData 648-677). The publish could then not be undone by a Version History restore, because v258 loads v3 as OUTCOME_NEWER, read-only.
Impact: none while step 1 stays in Studio. Nothing is released before Fri 23 Oct, D12 used GiantPumpkinPlayer_v1_Studio_d12, and Studio never opens the launch store (PlayerData 482-486). An early publish would bring a false, near-constant cart toast and a half-built drop that every player's save is committed to. The same applies to any v258 hotfix published from this session, such as the FestivalEndsAt one-row hotfix in Risk Areas.
Fix:
- luau-scripter: in build step 2, replace announceRestock with the block below, together with the stockFor change.
- Game Master: keep "never publish this working session before the Drop 4 gates pass" in the preflight. Build any v258 hotfix from the v258 version, not from this session.
Current code:
```lua
local function announceRestock(stock: Stock)
	local restockIndex = Content.MessageIndex.Restock
	if restockIndex then
		Remotes.Ui_Notify:FireAllClients(restockIndex)
	end
	local rarest: number? = nil
	local rarestRarity = Shop.RareToastMinRarity - 1
	for index, crop in Content.Crops do
		if (stock[crop.id] or 0) > 0 and crop.rarity > rarestRarity then
			rarest = index
			rarestRarity = crop.rarity
		end
	end
	local rareIndex = Content.MessageIndex.RareRestock
	if rarest and rareIndex then
		Remotes.Ui_Notify:FireAllClients(rareIndex, rarest)
	end
end
```
Replacement code (complete function, paste as-is; the only always crop among the 7 shipped ones is Patch Pumpkin, rarity 1, so v258's toasts are unchanged):
```lua
local function announceRestock(stock: Stock)
	local restockIndex = Content.MessageIndex.Restock
	if restockIndex then
		Remotes.Ui_Notify:FireAllClients(restockIndex)
	end
	-- An always-stocked crop is listed in every window, so it never "just came in on the cart"
	-- (Drop 4: an always-stocked fall variety would otherwise repeat RareRestock every window).
	local rarest: number? = nil
	local rarestRarity = Shop.RareToastMinRarity - 1
	for index, crop in Content.Crops do
		if not crop.always and (stock[crop.id] or 0) > 0 and crop.rarity > rarestRarity then
			rarest = index
			rarestRarity = crop.rarity
		end
	end
	local rareIndex = Content.MessageIndex.RareRestock
	if rarest and rareIndex then
		Remotes.Ui_Notify:FireAllClients(rareIndex, rarest)
	end
end
```

#2 [LOW]: weekOf and dayGain (and so extraTendGain) return NaN for a NaN argument
Location: ReplicatedStorage.Shared.SeasonCalendar:94-100 and :277-284 (mirror: src-mirror/ReplicatedStorage/Shared/SeasonCalendar.luau:95, :279)
Expected: the comments promise "0 before it and from finaleAt" and "0 below tend-day 1". Every other function returns a finite value for NaN: seasonAt nil and "", fairEvent (0, 0), nextFairEvent the season's first evening, isOnSale and dressingOn false, prizeDiameter 3, medalFor 0, raceValue and decodeRace 0, prizeTie 999.
Actual: NaN fails both `t < row.openAt` and `t >= row.finaleAt`, so weekOf returns math.min(NaN, 5), which is NaN (reproduced in the JS port). `k < 1` is false for NaN and +inf, so dayGain returns NaN or inf.
Impact: none reachable today. The server passes os.time() (plus a whole Studio offset), k comes from the reconciled profile's whole tendDays, PlayerData.update refuses any NaN draft, and no remote carries a time or a k. This hardens the pure module that both sides will call.
Fix: luau-scripter — at the next touch of SeasonCalendar, write both guards as positive range tests, so NaN and ±inf fail closed. Every real input gives the same result as before.
Current code:
```lua
-- The race week at t: 1..#raceCrops from openAt, 0 before it and from finaleAt.
function SeasonCalendar.weekOf(row: Season?, t: number): number
	if row == nil or t < row.openAt or t >= row.finaleAt then
		return 0
	end
	return math.min((t - row.openAt) // row.weekSeconds + 1, #row.raceCrops)
end
```
```lua
-- A day's first tend on tend-day k (k counts the tend-days, this one included): TendBaseLbs +
-- TendStepLbs x (k - 1), whole; 0 below tend-day 1.
function SeasonCalendar.dayGain(k: number): number
	if k < 1 then
		return 0
	end
	return math.floor(Tuning.TendBaseLbs + Tuning.TendStepLbs * (math.floor(k) - 1))
end
```
Replacement code (complete functions, paste as-is):
```lua
-- The race week at t: 1..#raceCrops from openAt, 0 before it, from finaleAt and for a t that is
-- not a time (the range test is written so that NaN fails it).
function SeasonCalendar.weekOf(row: Season?, t: number): number
	if row == nil or not (t >= row.openAt and t < row.finaleAt) then
		return 0
	end
	return math.min((t - row.openAt) // row.weekSeconds + 1, #row.raceCrops)
end
```
```lua
-- A day's first tend on tend-day k (k counts the tend-days, this one included): TendBaseLbs +
-- TendStepLbs x (k - 1), whole; 0 below tend-day 1 and for a k that is not a finite number.
function SeasonCalendar.dayGain(k: number): number
	if not (k >= 1 and k < math.huge) then
		return 0
	end
	return math.floor(Tuning.TendBaseLbs + Tuning.TendStepLbs * (math.floor(k) - 1))
end
```

#3 [LOW]: "Tended 1 days" on every planter's first day, and "1 days to go"
Location: ReplicatedStorage.Shared.Config.Content:823 (Text.PrizeBedDays), :987 (Copy.SeasonDaysLeft), :990 (Copy.PrizeDays) (mirror: src-mirror/ReplicatedStorage/Shared/Config/Content.luau:823, 987, 990)
Expected: the architecture's day-0 walk has the new player "see 'Tended 1 day'" after planting. Content already pairs plural rows with singular ones (GiftSeeds/GiftSeed, GoalBackSeeds/GoalBackSeed).
Actual: the rows are plural only. The bed sign (server, step 2) and the Season tab (client, step 5) will read "Tended 1 days" on day one, and the tab will read "1 days to go" on the eve of the Grand Weigh-Off.
Impact: cosmetic, but it is the first line every planter reads on their own bed sign, and it appears in the Lantern Night ad frame.
Fix: luau-scripter — add three singular rows beside the plural ones. Keys are only added; nothing is reordered or renamed. The step-2 bed-sign writer and the step-5 SeasonPage use the singular row when the count is 1.
Current code (three separate lines):
```lua
	PrizeBedDays = "Tended %s days",
```
```lua
	SeasonDaysLeft = "{n} days to go",
```
```lua
	PrizeDays = "Tended {n} days",
```
Replacement code (each line becomes two, exact-string edits):
```lua
	PrizeBedDays = "Tended %s days",
	PrizeBedDay = "Tended 1 day", -- PrizeBedDays when the count is 1 (like GiftSeed)
```
```lua
	SeasonDaysLeft = "{n} days to go",
	SeasonDayLeft = "1 day to go", -- SeasonDaysLeft when n is 1
```
```lua
	PrizeDays = "Tended {n} days",
	PrizeDay = "Tended 1 day", -- PrizeDays when n is 1
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385 (unchanged). Step 1 adds no product, pass, price or grant.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385 (Studio script_grep). "PurchaseFinished" appears only in the server's PromptGamePassPurchaseFinished (MonetizationService:386). No client handler exists.
- PolicyService: not applicable; there is no paid random item or paid trading. Fall seeds cost coins. Fair evenings are free, time-based look shares, the same for everyone. The Prize Pumpkin has no roll. The standing questionnaire entry (2026-10-14) already names the evenings.
- Free text between players: none. The only TextBox in the DataModel is Studio's own MaterialPicker plugin GUI (RobloxPluginGuiService). The new Text rows take a DisplayName only as a string.format argument, and LanternFaces is a pick-from-list of six.
- Client-supplied amount/reward/position/outcome: none. Step 1 adds no remote and no handler; it adds only the RemoteCooldowns rows Season_Tend = 1 and Season_Face = 1. SeasonCalendar takes its time from the caller, and no remote carries a time.

VERIFIED CORRECT:
- Security:
  - Step 1 adds no remote, handler or client script. The 8 RemoteEvents are unchanged, and the manifest diff shows the 36 untouched scripts byte-identical to v258.
  - SeasonCalendar is pure: no clock, no Instance, no state, and it requires only Balance, Content and DayMath. No script requires it yet (grep), so no client can feed the server a time through it; the client copy drives only the client's own display.
  - The Standings store prefixes in Balance are only names; the stores stay server-only.
- Data:
  - MIGRATIONS[2] (PlayerSchema 179-191) is additive. It replaces only a non-table season or keepsakes, or a non-string title, each with a fresh table: emptySeason() builds a new one per call, and keepsakes gets `{}`. It never uses DEFAULTS. It then sets SCHEMA_VERSION 3 and returns the table. It runs on deepCopy(old) (PlayerData 648), so an UpdateAsync re-run of the transform starts clean. MIGRATIONS[1] is byte-identical.
  - Every load path ends with all three fields well formed:
    - New (no stored value): deepCopy(DEFAULTS) (607). The Studio seed path (601-605) reconciles.
    - v1: [1] then [2] in one transform (650-670).
    - v2: [2]. v3: no migration.
    - v1, v2 and v3 then reconcile (671) and are written back with this session's lock in the same UpdateAsync (675-677).
    - v4: reconciled in memory only, and the transform returns nil, nil as OUTCOME_NEWER (626-633); it is shown and never written (787-798).
  - How reconcile treats the new fields:
    - season is a DEFAULTS table: whole, non-negative numbers field by field (274-289).
    - keepsakes is a set via SET_FIELDS (268): reconcileSet keeps string keys whose value is true.
    - title is checked by type (290-295).
    - No path aliases the frozen DEFAULTS: deepCopy at 506, 567, 601 and 607, and reconcileSet returns deepCopy(default).
  - Diff proof (PlayerData, bd7514e..68bf96a): there are only seven hunks:
    - the header comment (27-31);
    - SET_FIELDS and its comment (108-110);
    - the seed comment (116-119);
    - SEED_TOP_FIELDS "title" (128) and SEED_NESTED_FIELDS "season" (130);
    - mergeSeed's set loop (371-378);
    - devSession (1395-1397).
    withRetry, resolveStore, the lock code, the acquire transform with OUTCOME_NEWER, loadBody, runSave, release/closeAll, update and saveNow are all byte-identical.
  - Correction to the task's premise: SET_FIELDS is not dev-only. reconcileTable reads it on every load and every update (268).
    - Its one new key, keepsakes, is in no v2 profile and nested nowhere.
    - Every v2 key keeps its branch: rowsPaid as a set, receipts as the ledger, the three whole maps, and tables and scalars by DEFAULTS type. So v2 fields reconcile exactly as on v258.
    - The only behaviour change is that keepsakes is validated. Without the entry it would have been an unchecked nested table.
  - mergeSeed (601, under the Studio-only seed at 698-709; 1230, devSeed) and devSession sit behind RunService:IsStudio(); PlayerData.dev errors on a live server (1418-1421).
  - No path loses a v2 save:
    - Every failure returns nil, nil and writes no profile data: corrupt value (615-618), unversioned value (620-625), missing or bad migration (651-667), every attempt errored (750-754; only our own lock is cleared).
    - A v258 server still holding a session can never overwrite a v3 save, because its save transform needs its own lock (888-895).
    - The one lossy case is the documented one: progress made on a v258 server that showed a v3 save is never written, and receipts wait.
  - D12 part 2 (report 103) exercised exactly these paths.
- Memory and lifecycle: step 1 adds no connection, task, loop or player-keyed table. SeasonCalendar keeps no state. Content, Balance and Portraits are deep-frozen data. PlayerData's lifecycle code is unchanged.
- Cross-system:
  - Calendar: every Unix time equals the architecture's table, checked with node from 1792771200 (Fri 23 Oct 16:00) to 1795996800 (Mon 30 Nov 00:00); FestivalEndsAt is 1793577600 (Mon 2 Nov 00:00). Each time sits on a 300 s and a 3600 s boundary.
  - Fair evenings: I ran an independent JS port over all 896 hourly slots (C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\review105\calendar-port.js). It reproduces the scripter's scan:
    - Golden Hour 271, First Frost 271, Harvest Moon 270, Lantern Night 84.
    - No Lantern Night falls outside 26 Oct - 2 Nov; the last one ends Sun 1 Nov 22:27:30 UTC.
    - There are 0 mismatches at every evening's start and end ±1 s, and windows are half-open. nextFairEvent is strictly after t, and returns (0, 0) once the next start reaches endsAt.
    - The kind is rotation[slot % n + 1] from the window that holds the slot's start, with slots counted from openAt (the architecture's rule). So Lantern Night falls every other hour.
    - configProblems' lastEnd (469-474) uses the last slot starting inside the window, so the FestivalEndsAt check is conservative.
  - Weeks and races:
    - weekOf returns 0/1/1/2/4/5/5/5/0 at openAt-1, openAt, +1w-1, +1w, +4w-1, +4w, +5w, finaleAt-1 and finaleAt.
    - weekEndsAt(1..4) is the next Friday 16:00, and weekEndsAt(5) is finaleAt.
    - countsForRace takes the crop id in weeks 1-4, and crop.season == row.key ("fall2026") for "*fall"; the word after "*" is only a label.
  - Sales:
    - isReleased reads availableFrom only.
    - isOnSale uses the half-open sales windows, else v1's availableFrom/Until. That matches GardenService.isCropActive (492-495) for the 7 shipped crops, so step 2's swap leaves their stock unchanged.
    - saleEndsAt joins Kabocha's week 4 to the encore (1795888800) and keeps Porcelain's week 1 at 1793376000.
  - Prize maths:
    - dayGain gives 200, 220, 380 (k = 10) and 920 (k = 37); extraTendGain gives 50 and 55; 200 + 50 + 220 = 470, the walkthrough's proof.
    - prizeDiameter is clamped to 3..20, and NaN or 0 gives 3. medalFor is inclusive at 2,500, 7,500, 15,000 and 30,000.
    - raceValue = whole lbs x 1000 + min(tie, 999). The season maximum is about 36.3 M, exact in a double, and decodeRace inverts it.
    - prizeTie is 999 on the opening UTC day (20749) and one less each day after, so the earlier planter ranks first.
  - configProblems: walked against these rows statically; every check passes, so it returns {}.
  - Content:
    - Crops 8-11 are appended after atlantic with the architecture's values: prices, K, v, palettes, shopSeed 811-841, rarity, stock 2-3, always, moon, season and sales.
    - No shipped row was removed or reordered: 0 deleted non-comment lines in Content and Portraits, and in Balance only the FestivalEndsAt line.
    - Messages 29 (PrizeTended) and 30 (SeasonResult) are appended; Notify validates indexes against #Messages (Notify:268).
    - FairEvents' soundKeys are Balance.Audio rows, their lineKeys are Lines rows and their lookIds are Mutations ids.
    - Tags gains PrizeBed. SeasonById and FairEventIndex/ById are built with duplicate asserts.
  - Balance: Season (20 keys) and Standings (8 keys) equal the Config table, with RaceAllowsInstantGrow true (decision 2). GardenService:943 and Satchel:182 read FestivalEndsAt 1793577600 with no code change.
  - Portraits: each of the 37 stand-ins equals the existing id it names, and all are already verified ids (C3 0).
  - Consumers of the new Crops rows:
    - GardenService.publish (820-830) now writes 28 more attributes per player.
    - GardenService.checkConfig (1665-1671) and Showcase (1604) accept the new rows.
    - GoalPicker.indexGoal needs at least 2 cards found (175), so it never targets an unreleased crop.
    - The Satchel Index total becomes 11 x 4 = 44 (223).
  - Studio, read only: the six Sources in Studio match the reviewed mirror today by bytes and djb2. PlayerSchema 6,543/2905333482; PlayerData 48,877/2945280752; Balance 22,966/156954855; Content 45,334/2109131319; Portraits 5,750/3938013770; SeasonCalendar 19,749/4262106848. Place 94361761899405, game 10770294697.
- Conventions:
  - `--!strict` is on line 1 of all six. There is no wait, spawn, delay, Instance.new or loadstring. SeasonCalendar's only literals are named constants and the cube root's 1/3. StyLua and Selene are clean.
  - Deviations 1-5 are accepted:
    - `{ from, to }`: `until` is a Luau keyword.
    - `{total}` in TendCount and RaceOut: step 5 must fill it.
    - WeekRaceNote: decision 2, neutral words.
    - PrizeMedalEntry as a full row, and the four fall crops' shoutOnMutation false: Jarrahdale, the tier just above them, is false too.
    - devSession's extra fields are Studio-only.
  - Kid-safety words: the added rows hold no urgency word, no odds or multiplier ("More {look} pumpkins"), and nothing scary.
- Not confirmed:
  - Luau strict type check of the six scripts: no analyzer is reachable (none on PATH, and the MCP has no Script Analysis). My manual walk of SeasonCalendar's annotations found nothing, and the clean server and client require (report 103) proves the scripts run. Confirm with Studio's Script Analysis, or at roblox-playtester Test 2.
  - The D12 store results are the scripter's evidence. This review confirms the code paths they exercise.
  - The medal stand-ins are rosette and ribbon art, which the architecture says medals must never resemble (report 103 #3). The Game Master's upload and the matching content/assets.json rows must land before release.
  - For step 2's review (not step-1 defects):
    - (a) seasonAt returns nil from endsAt on. A player who first returns after Mon 30 Nov must get the fall finale recorded from Content.SeasonById[season.id].
    - (b) Floor the Grand Weigh-Off coins (lbs x PrizeCoinsPerLb), or PlayerData.update refuses the draft.
    - (c) "GiantPumpkinRace_fall2026_w5" is 28 characters live. With "_Studio_" and a 20-character DevStoreTag it reaches 56, over the 50-character store-name limit. Assert the length as PlayerData's MAX_STORE_NAME_LENGTH does.
    - (d) The weekly race's tie is not defined here; only prizeTie is. Keep it within 0..999.
    - (e) PlayerSchema.Season and Content.Season share a type name. Alias them apart in SeasonService.
    - (f) Remote-audit R1 will flag Season_Tend and Season_Face until step 5 adds the literal FireServer sites. Run mirror-gate after step 5, as the build order does.
    - (g) Build 2's title must be stored from a server list, never as client text.

WAITING ON AIDEN:
- None

FIX ORDER: #1 inside build step 2, with ShopService.stockFor's sale windows (luau-scripter is in ShopService now). #2 and #3 are independent and go in at the next touch of SeasonCalendar and Content. None of them blocks step 2.

VERDICT: PASS