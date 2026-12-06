<!-- Drop 2 build step 3a review (2026-10-13): luau-reviewer, server lens, c48f9f4 against 4868657; filed verbatim by the
     Game Master from its handback. VERDICT: NEEDS FIXES (3 MEDIUM, 1 LOW, all in ContestService) -> fix round 1 (reports/v2/51). -->
=== REVIEW REPORT ===
Cycle: giant-pumpkin v2 drop 2 (one-shot folder mode), review of build step 3a (the contest server and schema v2), server lens
Studio: 03036d08-6b45-4588-920b-ff86d4e10f7a (place "Giant Pumpkin Weigh-Off", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/50-luau-reviewer-contest-server.md
Architecture: T-Interactive/games/giant-pumpkin/architecture-v2-drop2.md (read: A1, A3, A5-A8, A10, all of B (B1-B13), C1, C3, C4, E with D10/D11 and the playtester deltas, Risk Areas, Game Master decisions 1-11)
Task: Full review of the contest server, c48f9f4 against 4868657. New: ContestService and ContestRound. Modified: PlayerSchema v2, PlayerData (dev paths), StageService, GardenService, Analytics, Main, Balance and Content.
Scope: MEDIUM (a new subsystem and a schema change on a reviewed codebase) — 5 scripts read in full in Studio (1,413 lines: ContestService 591, ContestRound 84, PlayerSchema 142, Analytics 230, Main 366), plus every changed region of GardenService, StageService and PlayerData in Studio, and of Balance and Content through the mirror (hash-equal to Studio); 17 integration points checked; out of scope: MonetizationService, ShopService, RateLimiter, ShopSecrets, Products, Portraits, DayMath, PumpkinLook, RibbonLadder, FairClient and the 15 Client modules (byte-identical to 4868657; Hud, WeighIn and Notify read only where they use the server's row and coin order)
Completeness: every in-scope script read to its last line where read whole (ContestService 591/591, ContestRound 84/84, PlayerSchema 142/142, Analytics 230/230, Main 366/366); GardenService (2018), StageService (719) and PlayerData (1491) read in Studio at every hunk of the 4868657→c48f9f4 diff, with context; my own Edit inventory: 35 scripts, all --!strict, every one equal to mirror c48f9f4 by class, lines, bytes and djb2
Play session: none (get_studio_state: Edit, Edit datamodel only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Confirmed in reports/last-gate.json: 35 files, 0 findings, blocking 0, at 2026-10-13T01:10:20Z, on the c48f9f4 mirror.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 3, LOW 1)

#1 [MEDIUM]: The grant publishes the prize before the result rows, so the purse counts it before the card can hold it
Location: ServerScriptService.Services.ContestService:209-260 (grant; the order is at 237-244)   (mirror: src-mirror/ServerScriptService/Services/ContestService.luau:240)
Expected: A6 says "The purse: held from the result's arrival until the card's coins land". So ContestFirstEntry and ContestResult must reach the entrant before the Coins attribute that carries the prize. Drop 1 already works this way: GardenService.onHarvest sends its group (1346-1368) and only then publishes (1370), and WeighIn holds the purse when Harvest starts the moment (WeighIn.luau:588 and :714), before the Coins change lands. B4 asks only that row 28 goes out "after the grant commits".   Actual: grant calls GardenService.publish(player) at 240 (Coins with the prize, ContestEntered, the rail) and only then sends rows 27 and 28 (241-244). The Coins change replicates first. Hud.renderPurse, not yet held, counts the prize at once with the Coins sound and a +N float, and the hold ContestCard takes at row 28 comes too late. When a harvest closes the round, the harvester's sale also counts early, because that publish runs inside the hook, before the harvest group.
Impact: The result beat cannot play as A6 specifies (coins fly from the card into the purse). Step 5 would need a workaround for a server ordering, such as holding from ContestCeremony with a remembered entry. B3.5's sketch put publish first; A6's purse rule decides the order.
Fix: luau-scripter — send the rows first, then publish. Replace lines 209-260 (the doc comment and the whole grant) with the block below. Nothing else moves.
Current code:
```lua
-- One entrant's result (B3.5): place 1..3 by rank, else a thank-you. One update lands the coins, the
-- count and lastRound together; a profile this weigh-off already paid (lastRound) or a session that
-- cannot write gets nothing and hears nothing. Then publish (coins, the counts, the gate rail), the
-- result rows and the analytics. Never yields.
local function grant(player: Player, endsAt: number, rank: number, entry: Entry)
	local place = if rank <= PODIUM_PLACES then rank else THANKS_PLACE
	local coins = ContestRound.prizeFor(place, entry.lbs)
	local applied, firstEver, ending = false, false, 0
	local ok = PlayerData.update(player, function(draft: Profile)
		applied, firstEver, ending = false, false, 0
		local contest = draft.contest
		if contest.lastRound >= endsAt then
			return -- this weigh-off was granted already: idempotent
		end
		firstEver = contest.entered == 0
		contest.lastRound = endsAt
		contest.entered += 1
		if place == 1 then
			contest.firsts += 1
		elseif place == 2 then
			contest.seconds += 1
		elseif place == 3 then
			contest.thirds += 1
		end
		draft.coins += coins
		ending = draft.coins
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	GardenService.publish(player)
	if firstEver then
		GardenService.notify(player, MESSAGE.ContestFirstEntry)
	end
	GardenService.notify(player, MESSAGE.ContestResult, place, coins, entry.lbs, entry.cropIndex)
	Analytics.coins(
		player,
		ECONOMY.Source,
		coins,
		ending,
		ECONOMY.Gameplay,
		ECONOMY.PlaceSkus[place] or ECONOMY.ThanksSku
	)
	Analytics.custom(player, Analytics.Custom.WeighOffEntered)
	if place ~= THANKS_PLACE then
		Analytics.custom(player, Analytics.Custom.WeighOffPlace, place)
	end
	if firstEver then
		Analytics.custom(player, Analytics.Custom.FirstWeighOff)
	end
end
```
Replacement code (complete function or block, paste as-is):
```lua
-- One entrant's result (B3.5): place 1..3 by rank, else a thank-you. One update lands the coins, the
-- count and lastRound together; a profile this weigh-off already paid (lastRound) or a session that
-- cannot write gets nothing and hears nothing. Then the result rows, then publish (coins, the counts,
-- the gate rail): the rows reach the client before the coins they announce, so ContestCard can hold
-- the purse from the result's arrival (A6), as Drop 1's harvest sends its group before publish. Then
-- the analytics. Never yields.
local function grant(player: Player, endsAt: number, rank: number, entry: Entry)
	local place = if rank <= PODIUM_PLACES then rank else THANKS_PLACE
	local coins = ContestRound.prizeFor(place, entry.lbs)
	local applied, firstEver, ending = false, false, 0
	local ok = PlayerData.update(player, function(draft: Profile)
		applied, firstEver, ending = false, false, 0
		local contest = draft.contest
		if contest.lastRound >= endsAt then
			return -- this weigh-off was granted already: idempotent
		end
		firstEver = contest.entered == 0
		contest.lastRound = endsAt
		contest.entered += 1
		if place == 1 then
			contest.firsts += 1
		elseif place == 2 then
			contest.seconds += 1
		elseif place == 3 then
			contest.thirds += 1
		end
		draft.coins += coins
		ending = draft.coins
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	if firstEver then
		GardenService.notify(player, MESSAGE.ContestFirstEntry)
	end
	GardenService.notify(player, MESSAGE.ContestResult, place, coins, entry.lbs, entry.cropIndex)
	GardenService.publish(player)
	Analytics.coins(
		player,
		ECONOMY.Source,
		coins,
		ending,
		ECONOMY.Gameplay,
		ECONOMY.PlaceSkus[place] or ECONOMY.ThanksSku
	)
	Analytics.custom(player, Analytics.Custom.WeighOffEntered)
	if place ~= THANKS_PLACE then
		Analytics.custom(player, Analytics.Custom.WeighOffPlace, place)
	end
	if firstEver then
		Analytics.custom(player, Analytics.Custom.FirstWeighOff)
	end
end
```

#2 [MEDIUM]: A harvest that closes the round loses its own weigh line on the scale display
Location: ServerScriptService.Services.ContestService:273-331 (closeRound, advance, onHeartbeat) and :347 (enter's advance call). The trigger is ServerScriptService.Services.GardenService:1321-1334 (StageService.startShow, then the hook).   (mirror: src-mirror/ServerScriptService/Services/ContestService.luau:308)
Expected: B2 says showWeighOff goes idle "through the existing token rule (a weigh during it replaces it, as any weigh does)", and A3 says a harvest in the ceremony window belongs to the next round. A harvest whose own os.time() is at or past the boundary is a weigh during the weigh-off line, so its weigh line must stay on the display.   Actual: GardenService.onHarvest calls StageService.startShow, which puts the harvester's DisplayName, kind and weight on the display with a fresh idle token, and then calls the hook. When enter's advance finds the boundary passed, closeRound calls StageService.showWeighOff (308). That overwrites the display with DisplayWeighOff and empty kind and weight lines, under a newer token. The harvester's weigh-in then plays with "The Weigh-Off!" on the scale display and no name or weight. The window is the gap between the boundary and the next 1-second check, 0-1 s per round. In a full server (6 players weighing about once a minute) I estimate roughly one round in twenty. The scripter recorded this in report 47, NOTES FOR STEP 5.
Impact: That player's weigh-in title moment shows the wrong line; it is the shot C1 keeps the podium out of. The ceremony itself is unaffected.
Fix: luau-scripter — pass byHarvest from enter through advance into closeRound, and skip showWeighOff when the close came from a harvest. Replace lines 273-331 (from `-- The boundary (B3.4): the final standings,` through the end of onHeartbeat) with the block below. Then change enter's call (347-348) as shown. This block also carries #3.
Current code (273-331):
```lua
-- The boundary (B3.4): the final standings, then the next round opens at once. With no player entry
-- still here it is a quiet reset. Otherwise the ceremony: the podium frozen on the final top three,
-- ContestCeremony to every client, the display's weigh-off line, one grant per entrant in rank order,
-- and the podium's switch to the open round after CeremonySeconds. Never yields.
local function closeRound(now: number)
	table.sort(_entries, before)
	local final = table.clone(_entries)
	local closedEndsAt = _endsAt
	openRound(now)
	local entrants: { Result } = {}
	for rank, entry in final do
		local player = entry.player
		if player and player.Parent == Players then
			table.insert(entrants, { player = player, rank = rank, entry = entry })
		end
	end
	if #entrants == 0 then
		if _frozen == nil then
			publishPodium(_entries, _endsAt)
		end
		return
	end
	local top: { Entry } = {}
	for place = 1, math.min(PODIUM_PLACES, #final) do
		table.insert(top, final[place])
	end
	_ceremonyUntil = now + Tuning.CeremonySeconds
	_frozen = { endsAt = closedEndsAt, top = top }
	setAttr(ReplicatedStorage, Attr.ContestCeremonyUntil, _ceremonyUntil)
	publishPodium(final, closedEndsAt)
	Remotes.Ui_Notify:FireAllClients(
		Content.MessageIndex[MESSAGE.ContestCeremony],
		closedEndsAt,
		#entrants
	)
	StageService.showWeighOff(Tuning.CeremonySeconds)
	for _, result in entrants do
		grant(result.player, closedEndsAt, result.rank, result.entry)
	end
	task.delay(Tuning.CeremonySeconds, endCeremony, _ceremonyUntil)
end

-- The boundary check (the Heartbeat accumulator and enter): once now reaches the open round's end,
-- the round closes and the round that holds now opens, so an entry never lands in a closed round. A
-- long stall closes once (the skipped rounds had no entries); a clock that steps back moves nothing.
local function advance(now: number)
	if now >= _endsAt then
		closeRound(now)
	end
end

local function onHeartbeat(dt: number)
	_checkAccumulator += dt
	if _checkAccumulator < Tuning.CheckSeconds then
		return
	end
	_checkAccumulator = 0
	advance(os.time())
end
```
and in ContestService.enter (347-348):
```lua
	advance(os.time())
	local current = _byPlayer[player]
```
Replacement code (complete function or block, paste as-is) for 273-331:
```lua
-- The boundary (B3.4): the final standings, then the next round opens at once. With no player entry
-- still here it is a quiet reset. Otherwise the ceremony: the podium frozen on the final top three,
-- ContestCeremony to every client, the display's weigh-off line, the podium's switch to the open
-- round after CeremonySeconds, then one grant per entrant in rank order. The switch is scheduled
-- before the grants and each grant runs in its own pcall, so one entrant's error never costs the
-- others their grant and never leaves the podium frozen. byHarvest: a harvest's enter closed the
-- round; that harvest's own weigh (StageService.startShow runs just before the hook) came after the
-- boundary, so it keeps the display, as any weigh during the weigh-off line replaces it (B2). Never
-- yields.
local function closeRound(now: number, byHarvest: boolean)
	table.sort(_entries, before)
	local final = table.clone(_entries)
	local closedEndsAt = _endsAt
	openRound(now)
	local entrants: { Result } = {}
	for rank, entry in final do
		local player = entry.player
		if player and player.Parent == Players then
			table.insert(entrants, { player = player, rank = rank, entry = entry })
		end
	end
	if #entrants == 0 then
		if _frozen == nil then
			publishPodium(_entries, _endsAt)
		end
		return
	end
	local top: { Entry } = {}
	for place = 1, math.min(PODIUM_PLACES, #final) do
		table.insert(top, final[place])
	end
	_ceremonyUntil = now + Tuning.CeremonySeconds
	_frozen = { endsAt = closedEndsAt, top = top }
	setAttr(ReplicatedStorage, Attr.ContestCeremonyUntil, _ceremonyUntil)
	publishPodium(final, closedEndsAt)
	Remotes.Ui_Notify:FireAllClients(
		Content.MessageIndex[MESSAGE.ContestCeremony],
		closedEndsAt,
		#entrants
	)
	if not byHarvest then
		StageService.showWeighOff(Tuning.CeremonySeconds)
	end
	task.delay(Tuning.CeremonySeconds, endCeremony, _ceremonyUntil)
	for _, result in entrants do
		local granted, err = pcall(grant, result.player, closedEndsAt, result.rank, result.entry)
		if not granted then
			warn(
				"ContestService: the weigh-off grant failed for "
					.. result.player.Name
					.. ": "
					.. tostring(err)
			)
		end
	end
end

-- The boundary check (the Heartbeat accumulator, and enter with byHarvest true): once now reaches the
-- open round's end, the round closes and the round that holds now opens, so an entry never lands in a
-- closed round. A long stall closes once (the skipped rounds had no entries); a clock that steps back
-- moves nothing.
local function advance(now: number, byHarvest: boolean)
	if now >= _endsAt then
		closeRound(now, byHarvest)
	end
end

local function onHeartbeat(dt: number)
	_checkAccumulator += dt
	if _checkAccumulator < Tuning.CheckSeconds then
		return
	end
	_checkAccumulator = 0
	advance(os.time(), false)
end
```
and in ContestService.enter:
```lua
	advance(os.time(), true)
	local current = _byPlayer[player]
```

#3 [MEDIUM]: In closeRound, one failing grant costs every later entrant theirs and leaves the podium frozen
Location: ServerScriptService.Services.ContestService:308-312   (mirror: src-mirror/ServerScriptService/Services/ContestService.luau:309)
Expected: Every exit from a ceremony ends it (endCeremony is always scheduled), and each entrant's grant stands alone. The codebase already isolates failures this way: Main's safeCall per service, GardenService's pcall around the hook (GardenService:1334), and Analytics in its own pcall.   Actual: The grants run in a bare loop (309-311), and task.delay(endCeremony) comes after it (312). If one grant throws (GardenService.publish → refreshSlots/renderGrown or writeRail, or a notify), the loop stops. Every later-ranked entrant gets nothing and endCeremony is never scheduled. _frozen and _ceremonyUntil stay set, and the Podium attributes stay on the closed round. A quiet close cannot clear them, because closeRound publishes only when _frozen == nil, so they stay until a later round has an entrant. On the harvest path, GardenService's pcall turns all this into one warn.
Impact: One error loses coins and rosettes for other players and leaves a stale podium for at least a round. I found no path that throws in today's code; this fix is a guard.
Fix: luau-scripter — schedule the switch before the grants, and run each grant in a pcall with a warn. Both changes are inside #2's block (its task.delay line and its grant loop), so applying #2 applies #3.
Current code:
```lua
	StageService.showWeighOff(Tuning.CeremonySeconds)
	for _, result in entrants do
		grant(result.player, closedEndsAt, result.rank, result.entry)
	end
	task.delay(Tuning.CeremonySeconds, endCeremony, _ceremonyUntil)
```
Replacement code (complete function or block, paste as-is; the same lines as in #2's block):
```lua
	if not byHarvest then
		StageService.showWeighOff(Tuning.CeremonySeconds)
	end
	task.delay(Tuning.CeremonySeconds, endCeremony, _ceremonyUntil)
	for _, result in entrants do
		local granted, err = pcall(grant, result.player, closedEndsAt, result.rank, result.entry)
		if not granted then
			warn(
				"ContestService: the weigh-off grant failed for "
					.. result.player.Name
					.. ": "
					.. tostring(err)
			)
		end
	end
```

#4 [LOW]: ContestCeremonyUntil is floored to os.time(), up to 1 s before the podium actually switches
Location: ServerScriptService.Services.ContestService:299 and :109   (mirror: src-mirror/ServerScriptService/Services/ContestService.luau:299)
Expected: B4: ContestCeremonyUntil is the "end of the running ceremony".   Actual: `_ceremonyUntil = now + Tuning.CeremonySeconds` uses os.time() at the close, floored to the second. The switch is task.delay(CeremonySeconds) from the close itself, so the attribute reads up to 1 s before the podium switches. D11 recorded 1791853356 against a switch at 356.3.
Impact: For under a second, a joiner's lanterns leave the all-lit ceremony state and ripe-tag medals may show while the podium is still frozen. Cosmetic only.
Fix: luau-scripter — after #2, change two lines. In closeRound, replace `	_ceremonyUntil = now + Tuning.CeremonySeconds` with `	_ceremonyUntil = DateTime.now().UnixTimestampMillis / 1000 + Tuning.CeremonySeconds` (os.time()'s clock, to the millisecond). On line 109, replace `local _ceremonyUntil = 0 -- os.time() end of the running ceremony; 0 = none` with `local _ceremonyUntil = 0 -- the running ceremony's end (os.time()'s clock, ms); 0 = none`. Either way, step 5 decides whether the podium is frozen by PodiumRoundEndsAt ~= ContestEndsAt.

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:385, unchanged since 4868657 (djb2 2016259987). The only PurchaseFinished handler is the server's PromptGamePassPurchaseFinished (MonetizationService:386). Contest coins are free game economy, granted in ContestService.grant with no purchase involved.
- ProcessReceipt count: 1, at ServerScriptService.Services.MonetizationService:385.
- PolicyService: not applicable. There are no paid random items and no trading. Contest prizes are deterministic coins by weight, and the harvest's mutation roll is free.
- Free text between players: none. There is no TextBox in the DataModel. Rows 25-28 carry numbers only, the podium carries UserIds, the gate rail shows pictures and counts, and HostWinners names are filled in on the client. No server DisplayName write was added.
- Client-supplied amount/reward/position/outcome: none. There is no new remote, and ContestService has no handler. enter's weight is GardenService's own weightOf on the settled slot. The four Garden handlers are unchanged and take slotIndex (plus seedIndex for Plant) only.

VERIFIED CORRECT:
- Security:
  - No new remote: Remotes holds 8 RemoteEvents.
    - 7 OnServerEvent handlers (GardenService:2010-2013, ShopService:422-424), each starting with RateLimiter.allow.
    - 8 literal FireServer sites, unchanged (Satchel 141/628, Stall 238, ActionBubble 342/348/354/360/366).
  - Entries only from committed harvests: the hook runs after onHarvest's PlayerData.update commits (1270-1317).
    - The validation prefix is unchanged: RateLimiter 1244, slotRequest/canWrite 1247, unlocked, crop, reach 1254, ripe 1259.
    - Showcase never calls the hook.
  - Grants:
    - One PlayerData.update per entrant; lastRound is checked and set inside the same mutator (220-224), and the outputs reset at its top (218).
    - Whole coins: prizeFor floors and matches B3.5's four formulas and minimums (D11: 128 lbs in 3rd → 25, 952 lbs in 1st → 476).
    - Nothing goes to growers (player nil) or to a session that update refuses (PlayerData:1058-1067: unresolved, not writable (Newer 790, lost lock 854, Failed), or releasing (BindToClose)).
    - Rows 27/28 and the analytics go out only after `ok and applied`.
  - No double grant found:
    - Same server: advance closes a round once, because openRound moves _endsAt past now.
    - Two servers: the session lock holds the profile on one server, and lastRound >= endsAt blocks a second grant for the same end, including two servers a second apart.
    - Rejoin or server hop: clear drops the entry on leave (Main:195). The new session enters again only with a new harvest, and a different server holds no entry.
    - No grant for a round never entered: _entries and _byPlayer are cleared at every open (185-186), and enter advances first (347).
  - Dev paths:
    - DevContestRoundSeconds is read only in roundLength, under RunService:IsStudio (449-473), once at init.
    - ContestService.dev errors outside Studio (426). Main creates DevHooks only under IsStudio (350-359); op Contest is at 316-319.
    - No Dev* attribute on ServerStorage, ReplicatedStorage or Workspace. ServerStorage holds only Templates (no AgentHelpers).
  - The diff adds no server CFrame, PivotTo or tween write anywhere (B1's check). AnalyticsService appears only in Services.Analytics.
- Data:
  - PlayerSchema v2: SCHEMA_VERSION 2, type Contest, Profile.contest, and DEFAULTS.contest at zero.
    - MIGRATIONS[1] sits inside the table literal and builds a fresh contest table, never the frozen DEFAULTS.
    - It replaces a non-table contest, sets SCHEMA_VERSION 2 and returns the table.
  - PlayerData's acquire transform runs the migration safely:
    - It deep-copies the stored value (642), runs MIGRATIONS[1], and fails a non-table return (653-661).
    - It reconciles the result and writes it with this session's lock in the same UpdateAsync (665-671).
    - reconcile handles contest through the existing nested-table branch (270-285): the grant's whole values commit, and a bad value refuses the update.
  - PlayerData's diff against 4868657 has four hunks only: the writer list (26-28), the seed comment (113-116), SEED_NESTED_FIELDS + "contest" (126), and devSession's contest (1388).
    - Load, save, locks, reconcile, migrations and OUTCOME_NEWER are byte-identical. The store-name assert is unchanged (Main:65-68).
  - The D10 evidence matches these paths:
    - The real v1 entry loaded and was written back as v2 by the load's own UpdateAsync, with every v1 field kept.
    - A SCHEMA_VERSION 3 profile loaded as Newer: writable false and never written.
  - schema-guard: v1 → v2 (89926e7981727ccb → f8bac6048cbe344a), S2 and S3 clean.
- Memory and lifecycle:
  - _byPlayer and _entries are cleared in ContestService.clear on every leave (Main:195, safeCall) and at every open. _frozen drops at endCeremony. There are no per-player connections.
  - One Heartbeat connection, in init behind _initialized (575-588). It is a once-a-second accumulator with no per-frame work. Sorts are of 9 or fewer entries, and attributes are written on change only (B13).
  - endCeremony's token check (263-271) ignores a stale delay. A quiet close shows the growers at once. A long stall closes once and opens the round holding now. A clock step backward changes nothing, because _endsAt only moves forward.
  - Nothing yields in closeRound, grant, enter or advance:
    - The only yields in GardenService and StageService are in spawned threads (placeAtGate, fly, runShouts).
    - MonetizationService.ownsPass, called through refreshSlots in publish, is a cache read.
  - Leave order: RateLimiter → ContestService → Shop → Garden → Monetization → PlayerData.release (Main:193-204).
  - Join: ContestService.onJoin runs last in joinData (180), after markReady (170) and the yielding MonetizationService.onJoin. It writes from _byPlayer, so a harvest that lands in that gap keeps its entry.
  - DevHooks Rejoin runs the same leave and join on the same Player (devRejoin 261-281), so the entry drops (case f).
- Cross-system:
  - Round maths: ContestRound.bounds (25-28) equals B3.1, on os.time() with RoundSeconds 600 and OffsetSeconds 150. ShopService's windows are os.time() // 300 (ShopService:5, 87, 143), so every boundary lands 150 s from a cart arrival.
  - The scripter's decisions:
    - Accepted: the unconditional cart assert (503). It reads Balance only, never _length, so a drill cannot trip it, and a bad live value still stops the boot. B3.1's skip was needed only for an assert on the effective length.
    - Present: every B3.1 assert (LanternAtShare 492-500, prize rows 501-529, growers 530-545, ribbons 546-555, re-fill 557-563: 7.4 < 8).
    - Accepted, each backing a B3.5 claim: the four extra asserts.
    - Accepted: the hook under pcall, onJoin from the open round, clear zeroing the leaver's attributes, and the dev length read once.
    - Accepted: the rail and podium title skip quietly while their GUIs are missing.
      - The experience-designer has now built both, and the exact paths match.
      - Patch1-6: Gate.RibbonRail.RailBoard.RailFront/RailBack, authored with Enabled false, then .Items.Ribbon/First/Second/Third.Picture/CountLabel.
      - Hub.Podium.TitleBoard.TitleGui.TitleLabel, with Text "" in Edit.
    - Accepted: rankFor never counts an empty place (B4); WeighOffBell volume 1 (decision 2).
  - Entries:
    - enter advances first (347), ignores a lighter or equal weigh (349-351), and takes a new seq on every set or raise (352-372). Growers hold seq 1..3 and players sit above them (582).
    - The sort is lbs descending, then seq ascending (126-131), and enter returns the rank (374).
    - ContestEntry(rank, lbs) goes between RowComplete and Harvest (GardenService:1362-1368); a nil rank sends nothing.
    - The harvest group order and the result group order (ContestCeremony to all, then per entrant [27], 28) match B4.
  - Rows and attributes:
    - Rows 25-28 are Content.Messages 25-28 (28 rows), numbers only. Today's client Notify accepts them (in range, finite) and has no route, so they drop silently until step 5.
    - One writer per attribute (grep):
      - ContestService: the round, podium and entry attributes.
      - GardenService.publish: ContestFirsts/Seconds/Thirds/Entered and HeaviestCrop/HeaviestMutation.
      - refreshSlots and resetSlotAttributes: WaterGainLbs.
    - All are written on change, with names from Content.Attributes. No Contest* or Podium* attribute ships set in Edit.
  - GardenService:
    - The hook sits where report 46 asked: after startShow and the cropIndex/mutationIndex locals, before pickShout and the first notify. The hook never touches _serverRecordLbs, so pickShout's result cannot change.
    - FairRecord compares StageService.RecordShoutId (= MESSAGE.ShoutRecord, StageService:108), and GardenService's own ShoutRecord row is gone.
    - WaterGainLbs matches what onWater really adds (the flat seconds at 1110):
      - It is weightOf(settled + WaterSeconds, or PassWaterSeconds with the Brass Can) − weightOf(settled).
      - It is 0 on empty or locked slots, refreshed on the 5 s tick and at every publish.
    - writeRail:
      - It is on for an owner with harvests ≥ 1 or a rosette. The ribbon comes from tierImage (White below the first rung), and the rosettes from the Content.ContestRibbons portraits, with Text.RailCount and formatWhole. It writes on change only.
      - releasePatch disables it before setDecorShown (1416-1417), and init releases every patch (2006-2008).
    - 133 top-level locals: my count, corrected for type annotations, agrees with the scripter's compiler test.
  - StageService:
    - The diff against 4868657 is the header, five NAME rows, RecordShoutId, scheduleIdleDisplay's optional seconds (452-458), showWeighOff (606-609), writePodiumTitle (688-698) and its call in init (713). startShow's scheduleIdleDisplay() call is byte-identical.
    - A weigh during the weigh-off line replaces it through the token.
    - resolveHub's recursive names are unique under Workspace.Map: ScalePlatform, ScaleDisplay, BoardFace and SeedStall appear once each.
  - Config:
    - Balance.Contest holds the server-read B12 keys at B12's values; Shop.WindowSeconds is 300.
    - Audio has 35 rows; the 8 new ones follow decision 2 and B12, and every new id is verified in content/assets.json.
    - Content counts: Messages 28, FairGrowers 3, ContestRibbons 4, Lines 10, Text 18, Copy 92. The 23 new and 3 changed Copy rows match B12 word for word; Tags gained GrowerPumpkin.
    - FairGrowers match the world: Fairgoer1-3 and Trolley1-3 carry GrowerIndex 1-3.
    - The only glyphs added are U+00B7 ×3 and U+00D7 ×3. The copy has no pressure, countdown or gambling words.
  - Analytics.custom:
    - Fixed names from the Custom table; unknown names are ignored.
    - run() wraps each call in task.spawn + pcall. Studio writes "custom <name> <value> <player>"; live calls LogCustomEvent.
    - SKUs are WeighOff_1st, WeighOff_2nd, WeighOff_3rd and WeighOff_Thanks. The existing functions are untouched (the diff only adds).
  - Main: init runs PlayerData → StageService → GardenService → ShopService → MonetizationService → ContestService (116-121), before PlayerAdded (361-365).
  - Question 7, rows 26-28 reaching the harvester before WeighSlot: the server should keep this order.
    - Why not defer the rows: deferring 26-28 past the group would split closeRound across frames and undo "advance before enter". With #1 the rows also precede the Coins change, and with #2 that harvest keeps its display line.
    - Step 5 must:
      1. In Notify, route 26/27/28 straight to Podium and ContestCard, never into WeighQueue's fact buffer: no group is open when they arrive, and one opens in the same frame.
      2. Tie 27/28 to the latest 26 (a = the closed round's end), never to a ContestEntry.
      3. Treat a ContestEntry that follows a 26 as belonging to the new round: its place tag comes from that entry, and its hop is deferred because Podium.inCeremony() is already true (A3).
      4. Let ContestCard wait for the moment lock the weigh-in is about to take. Take the Contest purse holder at row 28 and the Weigh holder at Harvest (B9 Hud named holders).
      5. Read the podium and round attributes as one batch on the next frame: about 20 change in one server step and fire one by one.
      6. Treat the podium as frozen while PodiumRoundEndsAt ~= ContestEndsAt (#4).
      7. Give a plate a fallback name when its UserId has no Player, for example a leaver on the frozen podium seen by a joiner.
      8. Add the deferred client-only Balance keys (Contest, WeighIn, Npc, Sfx) together with their readers (Test 6).
- Conventions:
  - --!strict on all 35 scripts; task.* only.
  - No wait/spawn/delay/loadstring/TODO/InvokeClient in the ten scripts.
  - Structural constants are named (PODIUM_PLACES, THANKS_PLACE, GROWER_USER_ID, NO_GROWER, NO_INDEX), and tunables live in Balance. Top-level locals: ContestService 52, StageService 66.
  - My replacement blocks (#1-#4 applied to a scratch copy, C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\0b16eaeb-709a-42a2-a23b-600d78c66e29\scratchpad\rev50\fix\src\ContestService.luau) pass StyLua --check and Selene with the game's stylua.toml and selene.toml: 0 errors, 0 warnings.
- Byte-identical to 4868657 (my Edit hash run): MonetizationService 2016259987, ShopService 784110909, RateLimiter 2139290368, ShopSecrets 3512674738, Products 540110262, Portraits, DayMath, PumpkinLook, RibbonLadder, FairClient and all 15 Client modules.
- Not confirmed:
  - #1 depends on delivery order: an attribute change arrives before a RemoteEvent fired after it. Drop 1's weigh-in already depends on the same order. After the fix, a D11 re-run should log the client times of the Coins change and of row 28; row 28 should come first.
  - #2's window was not drilled. After the fix, fire Garden_Harvest from a client timer at T + 0.1 s, before the 1 s check. Then:
    - Server: Workspace.Map.Hub.WeighStage.ScaleDisplay.DisplayGui.NameLabel.Text should be the harvester's DisplayName, not "The Weigh-Off!".
    - Client: rows 26 → [27] → 28 should arrive before 18.
  - Clocks: an Edit read gave os.time() 1791855124, DateTime 1791855124.621 and workspace:GetServerTimeNow() 1791855126.116.
    - Every contest time is os.time()-based, and clients compare it with GetServerTimeNow (B3.1, the cart's NextRestockAt pattern). So Studio drills may show lanterns about 1.5-2 s off.
    - A live, NTP-synced server should agree. Check in a Server datamodel during play: `return os.time() - workspace:GetServerTimeNow()`.
    - The ceremony itself is driven by the notify and is unaffected.
  - A weigh already on the scale when the Heartbeat closes the round (a harvest a second or two before T) loses its display line to DisplayWeighOff for 6 s. That is A5 as written ("the scale display reads DisplayWeighOff until 6.0"). It is the architect's call, for the before/after board to judge, not a code issue.
  - The fixes at runtime: re-run D11 cases c, d and h.

WAITING ON AIDEN:
- None. Nothing in this step needs a new gate:
  - The schema change is the intended additive v2 with migration 1. It is already in the Drop 2 live_publish ask, with its rollback note.
  - No product, price or pass changes.
  - Nothing suggests the live v99 game is exploitable.

FIX ORDER: #1 and #2 are independent (grant, versus closeRound/advance/onHeartbeat plus enter's call). #3 is carried by #2's block. #4 edits one line inside #2's block, so apply it after #2. Then run the mirror and mirror-gate, a FOCUSED re-review of ContestService, and D11 cases c, d and h plus the harvest at T + 0.1 s.

VERDICT: NEEDS FIXES