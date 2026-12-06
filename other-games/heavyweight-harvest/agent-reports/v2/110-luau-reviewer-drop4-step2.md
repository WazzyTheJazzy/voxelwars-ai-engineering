=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 4 "Prize Pumpkin Season", review of build step 2 (the season server)
Studio: 73b7c827-a7bd-4eeb-b16d-89d18dce8cca (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/110-luau-reviewer-drop4-step2.md (returned here, not written; the Game Master files it)
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop4.md (report 101 verbatim + Game Master decisions 1-13; decision 2: RaceAllowsInstantGrow = true; decision 13: walkthrough step 8 reads PrizeNextTendAt)
Task: build step 2 against the step-1 mirror (68bf96a..b3c13e4): SeasonService and StandingsService (new), GardenService, ShopService, Main, Analytics, SeasonCalendar (105 #2) and Content (105 #3). Also report 106's deviations 1-13, report 105's fixes and notes, and report 104's swap contract.
Scope: MEDIUM — 6 scripts read in full: SeasonService 1,563, StandingsService 1,022, SeasonCalendar 555, ShopService 483, Main 401 and Analytics 244 (4,268 lines). GardenService and Content were read by hunk, each hunk with its enclosing functions and the functions they call. 19 integration points checked. Out of scope: the 36 scripts that are byte-identical to step 1 (manifest), the client (build step 5), and the world GUIs (experience-designer, report 107, not built yet).
Completeness: GAP: some lines of GardenService and Content were not re-read this run:
- GardenService (2,091 lines): everything outside its 10 hunks.
- Content (1,325 lines): lines 211-335, 467-559 and 840-1049.
- Why: git diff 68bf96a..b3c13e4 shows no other change in these files. GardenService equals v258 there, and Content equals the text report 105 reviewed.
- What was read: every hunk with its enclosing function and callees, plus both tails (GardenService 2064-2091, Content 1289-1325).
- Mirror equals Studio. The 8 mirror files match Studio by bytes, lines and djb2 (my Edit read; for example SeasonService 51,753 bytes, 1,563 lines, 3772031547). The place holds 44 scripts with sum 108,725,581,020.
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 2 received (2 blocking)
- R1 ServerScriptService\Services\SeasonService.luau:1557 — FIX → issue #1. Season_Tend: Studio script_grep "Season_" finds hits only in Balance, Main and SeasonService. No client file fires it until build step 5's Client.Season.tend().
- R1 ServerScriptService\Services\SeasonService.luau:1558 — FIX → issue #1. Season_Face: the same; the caller is build step 5's face picker.
- Every other rule is 0 (gate-d4-step2.json): exploit-lint, content-lint, selene, stylua, and schema-guard (v3 63511b45536c0867 over v2 f8bac6048cbe344a).

ISSUES: 4 (CRITICAL 0, HIGH 1, MEDIUM 1, LOW 2)

#1 [HIGH]: Season_Tend and Season_Face have no client caller (Foreman R1 x2, the expected gap until build step 5)
Location: ServerScriptService.Services.SeasonService:1557-1558 (mirror: src-mirror/ServerScriptService/Services/SeasonService.luau:1557). The callers belong in StarterPlayer.StarterPlayerScripts.Client.ClientState:82-91 and :184-193, and in the new Client.Season.
Expected: the architecture's literal FireServer call sites:
- Client.Season.tend() fires Remotes.Season_Tend:FireServer().
- The face picker fires Remotes.Season_Face:FireServer(faceIndex).
- remote-audit then pairs each handler with a caller by leaf name, and mirror-gate passes before the release.
Actual: both handlers are bound and fully validated, but nothing fires them. mirror-gate fails on exactly these two findings; it is not forced.
Impact:
- No player can plant or tend yet, and the release gate stays shut until step 5, as it should.
- Until then only an exploiter could send these events. They would get exactly one legitimate tend or one face pick, because every check in VERIFIED CORRECT runs first.
- Nothing is published. The server lines stay as they are.
Fix: luau-scripter (build step 5) — add the two remotes to ClientState's RemoteSet and Remotes, and fire them from Client.Season by exact path, with no alias. Then mirror and run mirror-gate (expect 0 findings).
Current code (server, kept as is):
```lua
	Remotes.Season_Tend.OnServerEvent:Connect(onTend)
	Remotes.Season_Face.OnServerEvent:Connect(onFace)
```
Current code (client, ClientState:82-91 and :184-193):
```lua
export type RemoteSet = {
	Garden_Plant: RemoteEvent,
	Garden_Water: RemoteEvent,
	Garden_Harvest: RemoteEvent,
	Garden_Boost: RemoteEvent,
	Shop_BuySeed: RemoteEvent,
	Shop_BuySlot: RemoteEvent,
	Gift_Claim: RemoteEvent,
	Ui_Notify: RemoteEvent,
}
```
```lua
ClientState.Remotes = {
	Garden_Plant = remoteEvent("Garden_Plant"),
	Garden_Water = remoteEvent("Garden_Water"),
	Garden_Harvest = remoteEvent("Garden_Harvest"),
	Garden_Boost = remoteEvent("Garden_Boost"),
	Shop_BuySeed = remoteEvent("Shop_BuySeed"),
	Shop_BuySlot = remoteEvent("Shop_BuySlot"),
	Gift_Claim = remoteEvent("Gift_Claim"),
	Ui_Notify = remoteEvent("Ui_Notify"),
} :: RemoteSet
```
Replacement code (ClientState, both blocks, paste as-is):
```lua
export type RemoteSet = {
	Garden_Plant: RemoteEvent,
	Garden_Water: RemoteEvent,
	Garden_Harvest: RemoteEvent,
	Garden_Boost: RemoteEvent,
	Shop_BuySeed: RemoteEvent,
	Shop_BuySlot: RemoteEvent,
	Gift_Claim: RemoteEvent,
	Ui_Notify: RemoteEvent,
	Season_Tend: RemoteEvent, -- Drop 4: no payload (intent: tend my Prize Pumpkin)
	Season_Face: RemoteEvent, -- Drop 4 (S1): a Content.LanternFaces index, 1..6
}
```
```lua
ClientState.Remotes = {
	Garden_Plant = remoteEvent("Garden_Plant"),
	Garden_Water = remoteEvent("Garden_Water"),
	Garden_Harvest = remoteEvent("Garden_Harvest"),
	Garden_Boost = remoteEvent("Garden_Boost"),
	Shop_BuySeed = remoteEvent("Shop_BuySeed"),
	Shop_BuySlot = remoteEvent("Shop_BuySlot"),
	Gift_Claim = remoteEvent("Gift_Claim"),
	Ui_Notify = remoteEvent("Ui_Notify"),
	Season_Tend = remoteEvent("Season_Tend"),
	Season_Face = remoteEvent("Season_Face"),
} :: RemoteSet
```
Replacement code (Client.Season, the two literal call sites R1 pairs, inside the step-5 module):
```lua
local Remotes = ClientState.Remotes

-- Tend my Prize Pumpkin: intent only. SeasonService decides whether it plants, tends or does nothing
-- (season open, own bed in reach, a tend left today, the 3 h gap), on server time.
function Season.tend()
	Remotes.Season_Tend:FireServer()
end

-- A face picker button's fixed index into Content.LanternFaces (1..6), never text.
local function pickFace(faceIndex: number)
	Remotes.Season_Face:FireServer(faceIndex)
end
```

#2 [MEDIUM]: A race write whose retries all fail is never asked again unless the player weighs, tends or joins again
Location: ServerScriptService.Services.StandingsService:763-769 (writeBody's tail) and :952 (checkConfig) (mirror: src-mirror/ServerScriptService/Services/StandingsService.luau:763)
Expected:
- queueWrite's own comment (:816): "after a failed write the same value asks again (after the gap)".
- The architecture: a failed write retries without yielding a handler.
- The weekly race has no copy in the profile, so its OrderedDataStore is the only record. Build 2 reads weekly champions back from these stores ("so weeks 1-3 count").
Actual:
- When all 3 withRetry attempts fail (about 3 s, with 1 s and 2 s back-off), writeBody only clears busy.
- slot.pending stays above slot.written, and nothing schedules another write.
- Only that player's next queueWrite to the same store re-arms it: another race weigh that week, or a tend or join for the Prize race.
- If the player leaves first, clear (:863) drops the idle slot.
Impact: during a DataStore outage, a player's best weigh of the week can be missing from the weekly race for good. The Prize race back-fills from the profile at the next tend or join; the weekly race does not. This is rare and silent, and in build 2 it could cost a weekly champion their record.
Fix: luau-scripter — replace writeBody's tail so that a failed write re-kicks after the gap while its player is present. Also make checkConfig require WriteMinGapSeconds above 0, so a failing store is asked at most once per gap. Budget: during an outage this costs at most 3 calls per slot every 30 s, which only exceeds the OrderedWrite budget while every call is failing anyway. That budget is separate from PlayerData's standard budgets.
Current code (:763-769):
```lua
	local byUser = _slots[name]
	if ok and slot.pending > slot.written then
		kick(name, userId, slot) -- a higher value arrived during the write
	elseif slot.player.Parent ~= Players and not slot.scheduled and byUser then
		byUser[userId] = nil
	end
end
```
Replacement code (block, paste as-is):
```lua
	local byUser = _slots[name]
	local present = slot.player.Parent == Players
	if slot.pending > slot.written and (ok or present) then
		-- A higher value arrived during the write, or every retry failed while its player is still
		-- here: kick waits out the gap since this write started, then asks again (the weekly race
		-- has no copy in the profile, so nothing else would back-fill it).
		kick(name, userId, slot)
	elseif not present and not slot.scheduled and byUser then
		byUser[userId] = nil
	end
end
```
Current code (:952):
```lua
			and Tuning.WriteMinGapSeconds >= 0
```
Replacement code (line, paste as-is):
```lua
			and Tuning.WriteMinGapSeconds > 0
```

#3 [LOW]: A SeasonClockOffset attribute saved into the place would reach every client on a live server
Location: ServerScriptService.Services.SeasonService:1458-1480, readDevClock (mirror: src-mirror/ServerScriptService/Services/SeasonService.luau:1459)
Expected: "SeasonClockOffset (Studio only, absent live)" (Data Flow), guaranteed by the code itself.
Actual:
- Only Studio code writes the attribute, and nothing ever clears it.
- An attribute left on ReplicatedStorage in Edit would therefore ship. It is absent today: my Edit read shows no attribute on ReplicatedStorage.
- Once shipped, it would shift every client's step-5 season clock (GetServerTimeNow() + SeasonClockOffset), while the server keeps using os.time().
Impact: clients would show wrong countdowns, a wrong evening chip and a wrong Ready state. The server stays right, because it never reads the attribute. It takes a human slip in Edit, and the preflight checks Dev* names only.
Fix: luau-scripter — clear the attribute at the top of readDevClock (one line). Game Master: add SeasonClockOffset to the preflight's attribute check.
Current code:
```lua
-- Studio only: DevSeasonClock (a whole Unix time) sets the dev clock; any other value is ignored.
local function readDevClock()
	if not RunService:IsStudio() then
		return
	end
```
Replacement code (block, paste as-is; the rest of the function is unchanged):
```lua
-- Studio only: DevSeasonClock (a whole Unix time) sets the dev clock; any other value is ignored.
-- The offset attribute is cleared first everywhere, so a SeasonClockOffset saved into the place by
-- mistake can never shift the clients' season clock on a live server ("absent live").
local function readDevClock()
	ReplicatedStorage:SetAttribute(Attr.SeasonClockOffset, nil)
	if not RunService:IsStudio() then
		return
	end
```

#4 [LOW]: A rejoin on the same server reuses its UserId's write slot, which still holds the old Player object
Location: ServerScriptService.Services.StandingsService:791-818, queueWrite (mirror: src-mirror/ServerScriptService/Services/StandingsService.luau:791)
Expected: a write's result lands on the boards and in WeekBestLbs for the player who is on the server.
Actual:
- A slot that was busy or scheduled when its player left survives clear (:863).
- When the same UserId rejoins this server, queueWrite reuses that slot, but slot.player is still the old Player.
- So onWritten returns early (:712), and writeBody drops the slot afterwards (:766) even though the player is present.
Impact: after a same-server rejoin within the 30 s gap, that one write moves no board row and no WeekBestLbs until the next refresh (at most 300 s later). The store itself is correct. Cosmetic.
Fix: luau-scripter — re-point the slot to the current Player in queueWrite (one line).
Current code:
```lua
local function queueWrite(name: string, player: Player, value: number, week: number)
	if value <= 0 then
		return
	end
	local byUser = _slots[name]
	if byUser == nil then
		byUser = {}
		_slots[name] = byUser
	end
	local slot = byUser[player.UserId]
	if slot == nil then
		slot = {
			player = player,
			week = week,
			pending = 0,
			written = 0,
			lastAt = -math.huge,
			busy = false,
			scheduled = false,
		}
		byUser[player.UserId] = slot
	end
	if value > slot.pending then
		slot.pending = value
	end
	-- kick writes only what is new; after a failed write the same value asks again (after the gap).
	kick(name, player.UserId, slot)
end
```
Replacement code (complete function, paste as-is):
```lua
local function queueWrite(name: string, player: Player, value: number, week: number)
	if value <= 0 then
		return
	end
	local byUser = _slots[name]
	if byUser == nil then
		byUser = {}
		_slots[name] = byUser
	end
	local slot = byUser[player.UserId]
	if slot == nil then
		slot = {
			player = player,
			week = week,
			pending = 0,
			written = 0,
			lastAt = -math.huge,
			busy = false,
			scheduled = false,
		}
		byUser[player.UserId] = slot
	end
	-- A rejoin on this server keeps the UserId's slot (its gap, its write in flight) for the new Player
	-- object, so the write lands on the boards and in WeekBestLbs, and clear finds it.
	slot.player = player
	if value > slot.pending then
		slot.pending = value
	end
	-- kick writes only what is new; after a failed write the same value asks again (after the gap).
	kick(name, player.UserId, slot)
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385, unchanged. Step 2 adds no product, pass, price or grant. The Grand Weigh-Off coins are a gameplay Source written inside one PlayerData.update (SeasonService:400-422).
- ProcessReceipt count: 1, at MonetizationService:385 (Studio script_grep "ProcessReceipt ="). "PurchaseFinished" appears only in the server's PromptGamePassPurchaseFinished handler (MonetizationService:188, 386).
- PolicyService: not applicable. There is no paid random item and no paid trading. The Prize Pumpkin has no roll, fall seeds cost coins, and fair evenings are free, time-based look shares that are the same for everyone. The standing questionnaire entry (2026-10-14) already covers them.
- Free text between players: none; there is no TextBox anywhere in the DataModel (Edit census: 0). Race boards and bed signs take a DisplayName only as a string.format argument in fixed Text templates. Lantern faces are a whole-number index from 1 to 6.
- Client-supplied amount/reward/position/outcome: none. Season_Tend carries nothing. Season_Face carries an index validated against 1..#Content.LanternFaces. The weekly race entry uses the server's committed harvest weight and the server's own clock.

VERIFIED CORRECT:
- Security:
  - onTend (SeasonService:893-947), checks in order:
    - RateLimiter "Season_Tend" first (1 s, Balance:45); no payload is read.
    - PatchIndex > 0, read from the server-written attribute.
    - PlayerData.canWrite.
    - SeasonState Open, from seasonAt(now()).
    - The bed of the player's own PatchIndex, with the HumanoidRootPart within Season.ReachStuds (16) of its TendAnchor.
    - One update: rollover, then tendBlock:
      - the first tend plants;
      - a later UTC day's first tend counts the missed days, then adds dayGain(k);
      - an extra tend needs tendsToday < 4 and lastTendAt + 10,800 <= now.
    - Everything runs on server time and fails silently.
  - onFace (:950-995), checks in order:
    - RateLimiter "Season_Face" first.
    - wholeInRange 1..6, which refuses a non-number, NaN, +/-inf and fractions (tested with 8 bad payloads in D13).
    - PatchIndex; canWrite; the Halloween dressing on.
    - Planted this season, checked on both the cached block and the draft.
    - Own bed and reach.
    - One update that writes season.face only.
  - The Prize is purchase-proof:
    - SeasonService requires no Products, MonetizationService or GardenService.
    - instantGrows appears only in raceEntry, onHarvest and devHarvest.
    - tendBlock reads only the block, the season row and t.
    - Nothing bought reaches lbs, tendDays, the medal, the keepsake or the Prize race value, which is built from shownLbs and prizeTie.
  - Dev paths: Season, Standings, Garden and Shop dev() all error outside Studio. DevHooks is created only under IsStudio (Main:385-394). Every Dev* attribute read sits behind IsStudio (SeasonService:1460-1463, StandingsService:971-984). Live, _offset stays 0, so now() is os.time().
- Data:
  - Every profile write is a PlayerData.update mutator: recordFinale, rollover, accrue, tendBlock and the face.
    - It works on a deep-copied draft (PlayerData:1074).
    - The draft commits only when reconcile has nothing to fix (whole, non-negative numbers; keepsakes a string to true set).
    - It is saved by the autosave, release and BindToClose paths under the session lock.
    - canWrite gates both handlers and settle.
  - The block resets only inside rollover, after recordFinale on the same draft.
    - recordFinale returns nil only for an unplanted, already-recorded or not-yet-due block.
    - configProblems forbids overlapping Seasons rows (SeasonCalendar:480-484), so a known season's planted block is never reset unrecorded.
    - Keepsakes and title are untouched by the reset.
    - An unknown id (D13's 99) resets. That is correct only while shipped Seasons rows are never removed, which is Content's append-only rule.
  - The finale is granted exactly once, and coins and keepsake land together or not at all.
    - Coins, keepsake, finaleLbs and finaleAt are written in one draft, guarded by finaleAt > 0 inside that draft.
    - Every path goes through that guard: the clock pass (present players, every second); onJoin (the next join, including after endsAt via Content.SeasonById); rollover (an older season).
    - A crash before the save loses all four together, and the next join records them once.
    - A late save after a lock takeover is refused, because PlayerData.runSave needs its own lockId (:888-895). The taking server's record is then the only one.
    - The scripter's D13 showed a second join repeats nothing, a join-time finale grants once, and the record also lands after endsAt.
  - My independent port (scratchpad review110/season-port.js) agrees with the code:
    - Missed days are counted once whether or not the player joins between tends.
    - They stop at the day before the finale's UTC day and never run after the record.
    - The planting-only case gives 1,950 lbs at the finale.
    - The walkthrough gives 200, then +50 at PrizeNextTendAt, then +220, for 470.
    - The absolute clock 1792782900 is refused when the plant landed after 16:15:00, so decision 13's amendment is right.
- StandingsService:
  - Writes:
    - Each write is pcall(store.UpdateAsync, store, key, transform) inside withRetry (3 attempts), started by task.spawn from kick.
    - It keeps the maximum: the transform returns nil when the store already holds as much.
    - At most one write per player per store per 30 s; higher values asked for meanwhile coalesce into the next one.
    - A caller is never yielded; writeBody's first yield is the store call itself.
    - The gap after a failed write is issue #2.
  - Budget at 20 players, against Roblox's current server limits for ordered stores (create.roblox.com, fetched today):
    - OrderedList (GetSortedAsync): budget 45/min. Usage: 2 reads per 300 s refresh plus 2 at each week change, about 0.4/min.
    - OrderedRead (GetAsync and UpdateAsync): budget 860/min. Usage: 1 GetAsync per join, 20 at a week change, plus the writes.
    - OrderedWrite: budget 130/min. Usage: at most 2 stores x 20 players x 2/min = 80/min in the worst case. Realistically only tends, joins and new weekly bests write.
    - The ordered budgets are separate from PlayerData's standard budgets.
  - Studio never touches a live store:
    - Memory mode (the default) returns the module stand-in before any DataStoreService call (resolveStore:281-285).
    - Store mode needs DevDataMode "Store" and a valid tag, and every name then ends in "_Studio_<tag>".
    - resolveStore refuses a Studio name without that suffix, or any name over 50 characters, before GetOrderedDataStore (:286-298).
    - Live names are asserted at init to be 50 characters or fewer; the longest is 28.
  - Names:
    - A present player's own DisplayName, else one batched UserService:GetUserInfosByUserIdsAsync with retry.
    - Cached for 3,600 s and pruned.
    - A failed lookup keeps the boards' current rows (refreshBody:640-646).
    - Unnamed ids are left out, and only DisplayNames are shown.
  - Values:
    - raceValue = whole lbs x 1000 + min(tie, 999), and decodeRace is its exact inverse.
    - The largest possible value is 36,210,999, below 2^53.
    - The Prize tie is 999 on the opening UTC day and one less each day after.
    - The weekly tie is floor((weekEnd - t) x 999 / weekLength), clamped to 0..999. The port shows it stays in range and never rises through any of the 5 weeks.
- Pre-opening proof (Aiden publishes Thu 22 Oct; the season opens by itself in a running server). Port output and code trace:
  - At 15:59:59 UTC Fri 23 Oct:
    - The state is "Before", week 0, no evening, and FairEventNext is 1 at 16:07:30.
    - Tends are refused (SeasonService:902-905), faces are refused (:963-966), raceEntry says "season not open", and PrizeReady is false.
    - Bed signs read "Prize bed".
    - Shop window 5975903 lists no fall crop.
    - lookMultiplier is 1, which is v258's roll.
    - The saved Edit dressing is the pre-opening one: Gate at home, 14 pieces in SeasonParked, the 7 everyday pieces at home.
  - At 16:00:00, the next clock pass (CheckSeconds 1, :1233-1244) does all of the following:
    - publishSeason sets SeasonState "Open" and SeasonWeek 1.
    - applyDressing sees the new key: Gate goes to SeasonParked with ParkedFrom "Map/FestivalField/Entrance", and GateOpen goes home.
    - Present players get PrizeReady true, and their bed signs read "Plant it here" (:557-560, :745-771).
    - ShopService's next pass (StockCheckSeconds 1) reaches window 5975904. That window's start equals 1792771200, Porcelain's first sale.from, so it lists Porcelain, publishes Stock_porcelain, and sends the Restock toast with no RareRestock for an always-stocked crop.
    - At 16:07:30, FairEvent 1 turns on and lookMultiplier("golden") returns 3.
  - A server started later gets the same state from init's forced pass (:1553-1556), whatever dressing the place was saved in. In Studio, all 14 ParkedFrom homes resolve (the six CostumeHats to NPC Models with a Humanoid), and no swapped piece carries a tag.
- Look roll (GardenService:939-983):
  - With every multiplier at 1, it does the same arithmetic in the same Mutations order as v258 (the lines removed in the diff):
    - shares[i] = share x 1, which is exact;
    - the same two RNG draws, chance at :979, then the pick at :950;
    - the same `pick < share` walk;
    - a total of 0 still returns nil, false;
    - festival = SeasonService.now() < FestivalEndsAt, which is os.time() live;
    - the guaranteed Golden (:971-976) still comes first.
  - During an evening:
    - The favoured share is x3 and the total renormalises.
    - The shares array is built once per pick, so the total and the walk always agree.
    - Golden Hour gives 40/75/15/20 over 150 = 26.67/50/10/13.33; D14 observed 26.48/50.19/10.09/13.24.
  - Planting and the race entry:
    - onPlant uses SeasonService.isReleased (:1052). Shipped crops have availableFrom 0, and held fall seeds plant forever from their release (buglist #1).
    - SeasonService.onHarvest runs only after ok and outcome.applied (:1334), inside pcall with a warn (:1366-1375).
    - It gets the pre-harvest slot.instantGrows from the PlayerData.get deep copy (slotRequest:1033).
- ShopService:
  - stockFor (107-139):
    - For a row without sales, isOnSaleAt with offset 0 is exactly v258's isCropActive (GardenService:502-505).
    - So the 7 shipped crops' stock, pity and fallback are unchanged, and each crop keeps its own seeded Random.
  - onBuySeed buys only what currentStock lists (:226-231).
  - announceRestock (:161-180) equals report 105 #1's block byte for byte.
  - checkConfig (:425-435) and configProblems both assert sales windows on 300 s boundaries; every Content window divides by 300.
  - The Studio-only cache key and republish branch (:386-389) never fire live.
- Main:
  - REQUIRED_REMOTES lists 10 (:28-39), and Studio holds those 10 RemoteEvents.
  - RUNTIME_SUBFOLDERS includes "Prize" (:41).
  - Init order is PlayerData, StageService, StandingsService, SeasonService, GardenService, ShopService, MonetizationService, ContestService (:127-134).
  - Join calls SeasonService.onJoin after ContestService.onJoin (:193-194).
  - Leave runs RateLimiter, Contest, Season, Shop, Garden, Monetization, then PlayerData.release (:207-219), so the bed frees before the patch is reassigned.
  - DevHooks Season and Standings exist only in Studio.
- Dressing (applyDressing :1166-1193) matches report 104's contract:
  - Re-parent only. Show = Parent to home, then clear ParkedFrom. Hide = set ParkedFrom, then Parent to SeasonParked.
  - No CFrame write, no PivotTo, no tag, no AddAccessory, and no yield anywhere in the pass.
  - A destroyed piece is skipped.
  - A parked piece with no home warns once and stays parked.
  - SeasonParked is created only if missing and is never cleared.
  - Every 10 s a forced pass repairs any drift.
- Memory and lifecycle:
  - SeasonService:
    - _states is cleared in clear, which also disconnects the PatchIndex connection and destroys the model; a repeat join disconnects first.
    - There is one Heartbeat connection (init is guarded), and the clock pass wraps each player in pcall with warnOnce.
    - No yield in a handler, settle, the clock pass or the dressing pass.
  - StandingsService:
    - _weekBest is cleared in clear.
    - Write slots are dropped when idle, or after their write once the player has left.
    - _names is pruned, and refreshes never overlap.
- Cross-system (Studio, Edit, read only):
  - 6 PrizeBed Models, each with BedIndex 1-6, Soil, TendAnchor and a TendPrompt with Enabled false.
  - Templates.Pumpkin is Body (with WeightTag), Ribs, Face, Stem, Leaf and Rosette. All are anchored with CanCollide and CanQuery false, so a 20-stud Prize never blocks a walk.
  - 6 LanternFaces unions, Neon #ffd35c.
  - No attribute at all on ReplicatedStorage, ServerStorage or Workspace.
  - Content Messages 29 and 30 are numbers only. The Attributes and Tags names match both services. Balance Season and Standings rows are as specified, and RaceAllowsInstantGrow true is honoured in raceEntry (:1016).
- Conventions:
  - --!strict is on line 1 of all 44 scripts in Studio.
  - The changed scripts use task.* only, with no wait, spawn, delay, loadstring, TODO or two-argument Instance.new.
  - Every tunable comes from Balance, and the remaining literals are named constants.
  - Selene and StyLua report 0.
- Report 105 landed:
  - #1: announceRestock is the review's block.
  - #2: weekOf and dayGain use the positive range tests (SeasonCalendar:96-101, 280-285).
  - #3: PrizeBedDay, SeasonDayLeft and PrizeDay are added (Content:824, 989, 993); the bed sign uses PrizeBedDay at one tend-day (SeasonService:533-538).
  - Notes:
    - (a) a finale is recorded from Content.SeasonById, also after endsAt;
    - (b) coins are floored (:409);
    - (c) store names are 50 characters or fewer live, an over-long Studio suffix falls back to Memory, and resolveStore refuses names over 50;
    - (d) the weekly tie stays within 0..999 (:498-506);
    - (e) SeasonBlock and SeasonRow are aliased apart (:70-72);
    - (f) R1 is as expected (issue #1);
    - (g) title is untouched.
- Report 106 deviations: all 13 accepted.
  1. Store calls take the season row: an older season's record lands in its own store.
  2. FairEventWeigh is logged in onHarvest: same event and value, one call.
  3. Roll goes to GardenService.dev: avoids a require cycle.
  4. The extra dev ops are Studio only.
  5. WeekRaceNote is a neutral disclosure, not shown beside a price (decision 13).
  6. The Jack face as the S1 fallback is the existing friendly face (decision 13).
  7. The face carries over a rollover and shows only in its own season's Halloween window.
  8. The finale day is never counted as a missed day.
  9. b is the tend's own gain, and c includes the missed days.
  10. The bed-sign wording (decision 13).
  11. PrizeReady is never true for a tend the server would refuse.
  12. One unyielding pass in init order.
  13. Memory mode never calls DataStoreService.
- Report 106 issues: #1 (walkthrough step 8) is confirmed by my port; #3 matches buglist #58; #4 is the experience-designer's.
- Not confirmed:
  - Luau strict type check of SeasonService and StandingsService. No analyzer is reachable here. The likely nit is the IsA refinement after a negated early return (withinReach:510-517, devHarvest:1402-1406). Confirm with Studio Script Analysis or roblox-playtester Test 2.
  - The world-GUI contract, not built yet: Edit has no SignGui on ArchSign or the beds, and no RaceGui on either board.
    - Only TextLabels found by exact name are written: Entrance.ArchSign.SignGui.TitleLabel; Bed<k>.BedSign.SignGui.{OwnerLabel, DaysLabel}; {WeekRaceBoard, PrizeRaceBoard}.RaceFace.RaceGui.{Title, Sub, Row1..Row5}.
    - A Frame or TextButton under one of those names is skipped silently.
    - Check in playtester Test 6, in the open dressing: every label non-empty with TextBounds > 0 within 10 s of a Memory boot.
  - The rollover's older-season record path (buglist #58) needs a second Seasons row to drill.
  - The D16 store results are the scripter's evidence; this review confirms the code paths they ran.
  - Build-2 note for the architect: the Prize race store holds each player's weight only as of their last tend, join or finale record. An absent player's finale weight reaches the store only at their next join, so the Hall of Fame snapshot must allow for that.
  - Informational, architecture A2 table: a player who plants at the opening and tends 4 a day reaches Champion on tend-day 34, not 33, and at most 36,210 lbs, not 36,260. The reason is that the opening Friday from 16:00 UTC holds only 3 tends. Bronze 6/9, Silver 14/20, Gold 22/31 and 1-a-day 20,720 all match.

WAITING ON AIDEN:
- None

FIX ORDER: #1 is build step 5 (the client callers plus ClientState's two rows). #2, #3 and #4 are independent server edits that can land in the same step-5 change: StandingsService.writeBody's tail and the checkConfig line, SeasonService.readDevClock, and StandingsService.queueWrite. Then mirror, run mirror-gate (expect 0 findings), and a focused re-review of step 5 plus those three functions.

VERDICT: NEEDS FIXES