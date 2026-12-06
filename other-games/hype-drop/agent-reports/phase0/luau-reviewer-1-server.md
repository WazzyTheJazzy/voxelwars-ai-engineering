=== REVIEW REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; review round 1, server and shared scope)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-reviewer-1-server.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1); an RB block beats rev 3, rev 3 beats rev 2
Task: First review of the server and shared code HYPE DROP gained this cycle (Main, the 9 Services, RhythmMath, DayMath, Config Balance/Content/Products/Assets); the client only where a server contract is at stake
Scope: FULL — 16 scripts read in full (9,571 lines), 12 integration points checked; out of scope: DropClient and the 13 StarterPlayerScripts.Client modules (two parallel reviewers), read here only for their FireServer calls, BeatInput's batch cadence and purchase handling
Completeness: every in-scope script read to its last line; the djb2 hash, bytes and line count of all 30 scripts, computed in Studio, equal src-mirror/.mirror-manifest.json, so mirror line numbers are Source line numbers; every issue's current code was re-read with script_read
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 2)

#1 [MEDIUM]: Tap batches that arrive bunched after a network stall are dropped whole
Location: ServerScriptService.Services.RateLimiter:14-31 (mirror: ServerScriptService/Services/RateLimiter.luau:14), with ReplicatedStorage.Shared.Config.Balance:31-41; called first in ServerScriptService.Services.RhythmService:698
Expected: A:604 rate-limits a client that sends at most every Rhythm.BatchSeconds (0.15 s, BeatInput:116-128) and still judges every legitimate tap; the per-tap bounds (age, strictly increasing t, MaxTapsPerSecond, one score per slot) already cap what any batch can earn.   Actual: RemoteEvents are reliable and ordered. When one packet is held up (a retransmit on Wi-Fi or mobile), the next batch waits behind it and both reach the server in the same frame; RateLimiter.allow (gap 0.1 s) returns false for the second, and onTapBatch drops it whole, silently. The tap batch is the only remote this hits: ClientState gives every other remote its gap plus Ui.SendGapMarginSeconds (ClientState:1150) and Settings_Set retries, while BeatInput paces batches 0.15 s apart against a 0.1 s gap.
Impact: on a lossy connection, about one tap per stall never reaches scoring. The client already showed PERFECT; the server records nothing for that beat (missedRun +1, and two in a row break the combo), and the player gets no explanation.
Fix: luau-scripter — add a token-bucket burst to RateLimiter (Balance.RemoteBursts; a remote with no row keeps a burst of 1, so its behaviour is unchanged) and give Rhythm_TapBatch a burst of 3. Lowering the gap to 0 instead would let a client flood the handler, so keep the bucket. This deviates from "RateLimiter verbatim" (A:126, A:311), so the Game Master records the decision.
Current code (Balance:31-41):
```lua
	-- RateLimiter: the minimum seconds between two calls of one remote by one player. The batch
	-- remote is the fastest: the client sends it at most every Rhythm.BatchSeconds.
	RemoteCooldowns = {
		Default = 0.25,
		Rhythm_TapBatch = 0.1,
		Gear_Buy = 0.2,
		Venue_Book = 1,
		Settings_Set = 0.2,
		Style_SelectGlow = 0.5,
		Boost_Use = 1,
	} :: { [string]: number },
```
Replacement code (Balance, the same block plus RemoteBursts; paste as-is):
```lua
	-- RateLimiter: the minimum seconds between two calls of one remote by one player. The batch
	-- remote is the fastest: the client sends it at most every Rhythm.BatchSeconds.
	RemoteCooldowns = {
		Default = 0.25,
		Rhythm_TapBatch = 0.1,
		Gear_Buy = 0.2,
		Venue_Book = 1,
		Settings_Set = 0.2,
		Style_SelectGlow = 0.5,
		Boost_Use = 1,
	} :: { [string]: number },

	-- RateLimiter: how many calls of one remote may arrive back to back (a token bucket refilled one
	-- call per RemoteCooldowns gap). Remote events are reliable and ordered, so after a network stall
	-- tap batches sent Rhythm.BatchSeconds apart arrive together; a remote with no row takes 1 (a
	-- plain minimum gap). RhythmService's per-tap checks still cap what any batch can score.
	RemoteBursts = {
		Rhythm_TapBatch = 3,
	} :: { [string]: number },
```
Current code (RateLimiter, the whole module):
```lua
--!strict
-- RateLimiter: the first call of every remote handler and every ProximityPrompt trigger.
-- Keyed by remote or prompt name; the minimum gap comes from Balance.RemoteCooldowns
-- (Default when the key has no row). Main calls clear(player) on PlayerRemoving.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

local RateLimiter = {}

local _lastCall: { [Player]: { [string]: number } } = {}

function RateLimiter.allow(player: Player, key: string): boolean
	if player.Parent == nil then
		return false -- a late event from a player who already left must not recreate their entry
	end
	local now = os.clock()
	local perPlayer = _lastCall[player]
	if not perPlayer then
		perPlayer = {}
		_lastCall[player] = perPlayer
	end
	local minGap = Balance.RemoteCooldowns[key] or Balance.RemoteCooldowns.Default
	local last = perPlayer[key]
	if last and now - last < minGap then
		return false
	end
	perPlayer[key] = now
	return true
end

function RateLimiter.clear(player: Player)
	_lastCall[player] = nil
end

return table.freeze(RateLimiter)
```
Replacement code (RateLimiter, the whole module; apply the Balance block first):
```lua
--!strict
-- RateLimiter: the first call of every remote handler and every ProximityPrompt trigger.
-- Keyed by remote or prompt name; the minimum gap comes from Balance.RemoteCooldowns
-- (Default when the key has no row). Each player and key has a token bucket that refills one call
-- per gap and holds at most Balance.RemoteBursts[key] calls (1 without a row, which is exactly a
-- plain minimum gap): remote events are reliable and ordered, so calls sent apart can arrive
-- together after a network stall, and a burst row lets them through. Main calls clear(player) on
-- PlayerRemoving.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

type Bucket = { tokens: number, at: number }

local RateLimiter = {}

local _buckets: { [Player]: { [string]: Bucket } } = {}

function RateLimiter.allow(player: Player, key: string): boolean
	if player.Parent == nil then
		return false -- a late event from a player who already left must not recreate their entry
	end
	local now = os.clock()
	local perPlayer = _buckets[player]
	if not perPlayer then
		perPlayer = {}
		_buckets[player] = perPlayer
	end
	local minGap = Balance.RemoteCooldowns[key] or Balance.RemoteCooldowns.Default
	local burst = Balance.RemoteBursts[key] or 1
	local bucket = perPlayer[key]
	if not bucket then
		perPlayer[key] = { tokens = burst - 1, at = now }
		return true
	end
	local tokens = if minGap > 0
		then math.min(burst, bucket.tokens + (now - bucket.at) / minGap)
		else burst
	bucket.at = now
	if tokens < 1 then
		bucket.tokens = tokens
		return false
	end
	bucket.tokens = tokens - 1
	return true
end

function RateLimiter.clear(player: Player)
	_buckets[player] = nil
end

return table.freeze(RateLimiter)
```

#2 [MEDIUM]: lastSeen and stats.playSeconds reach the profile only at join and in clear, so a crash or a shutdown release loses them and the next join pays fan mail for time spent playing
Location: ServerScriptService.Services.ProgressionService:45-49, 110-111, 154-160, 518, 622-635, 733-734 (mirror: ServerScriptService/Services/ProgressionService.luau:622)
Expected: fan mail pays for time away (A:166, FanMail.MinAwaySeconds..CapSeconds); clear stamps lastSeen and adds the session to stats.playSeconds (A:429); both survive a crash or a shutdown to within one autosave, like the rest of the profile.   Actual: onJoin writes lastSeen = the join time (540); the only other writer is clear (631-634). (a) A crash runs no clear: the store keeps lastSeen = the join time, so the next join counts the whole crashed session as "away" (fan mail up to FanMail.CapSeconds, 8 h) and the session's play time is lost. (b) On a shutdown, PlayerData.closeAll (PlayerData:1123-1145, bound at 1617) spawns every release at once, and releaseBody sets session.releasing = true before its first yield (PlayerData:1097). If PlayerRemoving reaches Main after that, ProgressionService.clear's update is refused (PlayerData:1160) and the same loss happens, on every shutdown an update publish causes.
Impact: fan mail over-pays after every crash (and after every shutdown, if the engine runs BindToClose first) by up to 8 h of passive income at FanMail.OfflineFraction; stats.playSeconds, the value of the VenueReady, CapReached and VenueBooked events economy-designer tunes from (A:323), under-counts.
Fix: luau-scripter — stamp lastSeen and the seconds played every Data.AutosaveSeconds (so every autosave carries a fresh stamp) and once more in clear: the six edits below, in ProgressionService only.
Current code (a, lines 45-49):
```lua
type Session = {
	startedAt: number, -- os.clock() when this session's play-time clock started
	readyNotified: { [number]: boolean }, -- venues whose VenueReady toast and event went out
	capLogged: { [number]: boolean }, -- venues whose CapReached event went out
}
```
Replacement code (a):
```lua
type Session = {
	stampedAt: number, -- os.clock() up to which this session's play time is in stats.playSeconds
	readyNotified: { [number]: boolean }, -- venues whose VenueReady toast and event went out
	capLogged: { [number]: boolean }, -- venues whose CapReached event went out
}
```
Current code (b, lines 110-111):
```lua
local _initialized = false
local _sessions: { [Player]: Session } = {}
```
Replacement code (b):
```lua
local _initialized = false
local _sessions: { [Player]: Session } = {}
local _stampAccumulator = 0 -- seconds since the last periodic stamp (onHeartbeat)
```
Current code (c, lines 154-160):
```lua
-- Seconds played in all, this session included (the Analytics value of VenueReady, VenueBooked and
-- CapReached).
local function playSeconds(player: Player, profile: Profile): number
	local session = _sessions[player]
	local thisSession = if session then math.floor(os.clock() - session.startedAt) else 0
	return profile.stats.playSeconds + thisSession
end
```
Replacement code (c):
```lua
-- Seconds played in all, this session included (the Analytics value of VenueReady, VenueBooked and
-- CapReached): the stamped total plus the seconds since this session's last stamp.
local function playSeconds(player: Player, profile: Profile): number
	local session = _sessions[player]
	local unstamped = if session then math.floor(os.clock() - session.stampedAt) else 0
	return profile.stats.playSeconds + unstamped
end

-- One update: lastSeen = now, and the whole seconds played since the last stamp join
-- stats.playSeconds (the fraction waits for the next stamp). It runs every Data.AutosaveSeconds and
-- on leave, so every autosave carries a fresh stamp: a crash, or a shutdown whose release starts
-- before PlayerRemoving, loses at most one interval, and fan mail never pays for time played.
local function stamp(player: Player, session: Session)
	local played = math.floor(os.clock() - session.stampedAt)
	local now = os.time()
	local ok = PlayerData.update(player, function(draft: Profile)
		draft.lastSeen = now
		draft.stats.playSeconds += played
	end)
	if ok then
		session.stampedAt += played
	end
end

-- The periodic stamp for every loaded session (init connects it to Heartbeat).
local function onHeartbeat(dt: number)
	_stampAccumulator += dt
	if _stampAccumulator < Balance.Data.AutosaveSeconds then
		return
	end
	_stampAccumulator = 0
	for player, session in _sessions do
		if player.Parent == Players and PlayerData.canWrite(player) then
			stamp(player, session)
		end
	end
end
```
Current code (d, line 518):
```lua
	_sessions[player] = { startedAt = os.clock(), readyNotified = {}, capLogged = {} }
```
Replacement code (d):
```lua
	_sessions[player] = { stampedAt = os.clock(), readyNotified = {}, capLogged = {} }
```
Current code (e, lines 622-635):
```lua
-- Leave (Main, before PlayerData.release): lastSeen = now, stats.playSeconds += this session.
function ProgressionService.clear(player: Player)
	local session = _sessions[player]
	_sessions[player] = nil
	if session == nil then
		return
	end
	local played = math.floor(os.clock() - session.startedAt)
	local now = os.time()
	PlayerData.update(player, function(draft: Profile)
		draft.lastSeen = now
		draft.stats.playSeconds += played
	end)
end
```
Replacement code (e):
```lua
-- Leave (Main, before PlayerData.release): one last stamp (lastSeen = now and the seconds played
-- since the previous stamp), then the session goes.
function ProgressionService.clear(player: Player)
	local session = _sessions[player]
	_sessions[player] = nil
	if session == nil then
		return
	end
	stamp(player, session)
end
```
Current code (f, lines 733-734):
```lua
	Remotes.Boost_Use.OnServerEvent:Connect(onBoostUse)
end
```
Replacement code (f):
```lua
	Remotes.Boost_Use.OnServerEvent:Connect(onBoostUse)
	RunService.Heartbeat:Connect(onHeartbeat) -- the periodic lastSeen / playSeconds stamp
end
```
Verification: case (a) is certain from the code (no other lastSeen writer). Case (b) depends on whether the engine runs BindToClose before PlayerRemoving on a shutdown, which a static read cannot settle. After the fix, a Studio Store-mode drill (DevDataMode "Store") shows it: play 3 minutes, then DevHooks PeekStore(userId) without leaving; stats.playSeconds has grown and lastSeen is no older than about 2 x Data.AutosaveSeconds.

#3 [LOW]: An early tap on beat 0 scores or not depending on the player's ping
Location: ServerScriptService.Services.RhythmService:720-724 (mirror: ServerScriptService/Services/RhythmService.luau:722)
Expected: one slot rule on both sides: RhythmMath.slotOf makes a tap up to half a period before beat 0 slot 0, and BeatInput.predict (BeatInput:72-76) sends and predicts it that way.   Actual: `not track.playing` drops the whole batch until SetService flips SetState to Playing, on its first Heartbeat past TrackStartTime (SetService:343-349). A beat-0 tap 0.1 s early from a low-ping player arrives before that flip and is dropped; the same tap from a high-ping player arrives after it and scores Perfect.
Impact: the first beat of every track is decided by ping: the client showed PERFECT and the server counts a missed beat (missedRun +1).
Fix: luau-scripter — remove the Playing condition. In a Gap, SetService.current() is already the next track, so scoreTap gives every Gap tap a negative slot and refuses it (RhythmService:540), and the closed-slot check (543) is unchanged. A:604's literal "t ≥ TrackStartTime" is implemented by neither side today; this follows the shared slotOf. If the architect wants the literal rule instead, it must change in RhythmMath for both sides.
Current code:
```lua
	local state = _states[player]
	local track = SetService.current()
	if state == nil or track == nil or not track.playing then
		return
	end
```
Replacement code:
```lua
	local state = _states[player]
	local track = SetService.current()
	if state == nil or track == nil then
		return
	end
	-- No Playing check: in a Gap, SetService.current() is the next track, so scoreTap refuses every
	-- tap whose slot is negative and scores only an early tap on beat 0 (the shared slotOf rule
	-- BeatInput predicts with), whatever the batch's arrival time.
```

#4 [LOW]: One client can flood CalibrationApplied past the server's analytics budget
Location: ServerScriptService.Services.ProgressionService:432-434 -> ServerScriptService.Services.Analytics:281-307 (mirror: ServerScriptService/Services/Analytics.luau:281)
Expected: the module keeps every event under the per-server AnalyticsService budget it cites (Analytics:15-17: 120 + 20 x CCU requests per minute; Hit and Passive are batched for that reason).   Actual: every accepted Settings_Set on audioOffset logs one CalibrationApplied. Settings_Set allows a call every 0.2 s (Balance:38), so one client stepping its offset back and forth sends 300 custom events a minute, more than the 280 an 8-player server may send.
Impact: requests over the budget are throttled, so that server can lose other players' custom events (VenueReady, CapReached, VenueBooked: the alignment metric, A:323). Gameplay is unaffected. Not confirmed: whether the engine throttles per event name or per server.
Fix: luau-scripter — log CalibrationApplied at most once per player per Balance.Analytics.CalibrationLogGapSeconds (60), inside Analytics, and forget the player in Analytics.clear. Four edits: Balance, then three in Analytics.
Current code (a, Balance:470-475):
```lua
	Analytics = {
		StudioLogSize = 50,
		-- Hit and Passive Cheers are summed per player and logged once per this many seconds and on
		-- leave: AnalyticsService allows 120 + 20 x CCU requests per minute per server.
		EconomyFlushSeconds = 60,
	},
```
Replacement code (a):
```lua
	Analytics = {
		StudioLogSize = 50,
		-- Hit and Passive Cheers are summed per player and logged once per this many seconds and on
		-- leave: AnalyticsService allows 120 + 20 x CCU requests per minute per server.
		EconomyFlushSeconds = 60,
		-- A client may send Settings_Set 5 times a second, so CalibrationApplied logs at most once per
		-- player per this many seconds.
		CalibrationLogGapSeconds = 60,
	},
```
Current code (b, Analytics:126-130):
```lua
local _log: { string } = {}
local _warnedFailure = false
local _initialized = false
local _flushAccumulator = 0
local _pending: { [Player]: { [string]: Pending } } = {} -- player -> batched source -> summed Cheers
```
Replacement code (b):
```lua
local _log: { string } = {}
local _warnedFailure = false
local _initialized = false
local _flushAccumulator = 0
local _pending: { [Player]: { [string]: Pending } } = {} -- player -> batched source -> summed Cheers
local _calibrationAt: { [Player]: number } = {} -- os.clock() of each player's last CalibrationApplied
```
Current code (c, Analytics:279-307):
```lua
-- One custom event by its name in Analytics.Custom, with value (a counter omits it and counts 1)
-- and, optionally, the venue index it happened in. An unknown name is ignored.
function Analytics.custom(player: Player, eventName: string, value: number?, venue: number?)
	if not isCustomName(eventName) then
		return
	end
	local amount = if value ~= nil then value else COUNTER_VALUE
	local venueRow = if venue ~= nil then Content.Venues[venue] else nil
	local venueId = if venueRow ~= nil then venueRow.id else ""
	run(function()
		if IS_STUDIO then
			record(
				string.format(
					"custom %s %s %s %s",
					eventName,
					tostring(amount),
					venueId,
					player.Name
				)
			)
		elseif venueId ~= "" then
			AnalyticsService:LogCustomEvent(player, eventName, amount, {
				[CUSTOM_FIELD_VENUE] = venueId,
			})
		else
			AnalyticsService:LogCustomEvent(player, eventName, amount)
		end
	end)
end
```
Replacement code (c):
```lua
-- One custom event by its name in Analytics.Custom, with value (a counter omits it and counts 1)
-- and, optionally, the venue index it happened in. An unknown name is ignored. CalibrationApplied
-- comes from a client's Settings_Set, so it is logged at most once per player per
-- Balance.Analytics.CalibrationLogGapSeconds: the server's request budget stays for every other event.
function Analytics.custom(player: Player, eventName: string, value: number?, venue: number?)
	if not isCustomName(eventName) then
		return
	end
	if eventName == Custom.CalibrationApplied then
		if player.Parent ~= Players then
			return -- a late call for a player who already left must not recreate their entry
		end
		local now = os.clock()
		local last = _calibrationAt[player]
		if last ~= nil and now - last < Balance.Analytics.CalibrationLogGapSeconds then
			return
		end
		_calibrationAt[player] = now
	end
	local amount = if value ~= nil then value else COUNTER_VALUE
	local venueRow = if venue ~= nil then Content.Venues[venue] else nil
	local venueId = if venueRow ~= nil then venueRow.id else ""
	run(function()
		if IS_STUDIO then
			record(
				string.format(
					"custom %s %s %s %s",
					eventName,
					tostring(amount),
					venueId,
					player.Name
				)
			)
		elseif venueId ~= "" then
			AnalyticsService:LogCustomEvent(player, eventName, amount, {
				[CUSTOM_FIELD_VENUE] = venueId,
			})
		else
			AnalyticsService:LogCustomEvent(player, eventName, amount)
		end
	end)
end
```
Current code (d, Analytics:329-333):
```lua
-- Flush and forget the player (PlayerRemoving; init connects it).
function Analytics.clear(player: Player)
	Analytics.flush(player)
	_pending[player] = nil
end
```
Replacement code (d):
```lua
-- Flush and forget the player (PlayerRemoving; init connects it).
function Analytics.clear(player: Player)
	Analytics.flush(player)
	_pending[player] = nil
	_calibrationAt[player] = nil
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Services.MonetizationService:319-352 (grantReceipt; the ledger check, the grant and the ledger entry in one update, then saveNow), assigned once at :464. script_grep "PurchaseFinished" finds only the server's PromptGamePassPurchaseFinished (MonetizationService:465), which activates a pass only after UserOwnsGamePassAsync confirms it on a live server (:287); Client.Panels:670-671 is a comment. No row has an id (gate #5), so Products.ById and PassById are empty: nothing can be prompted, granted or priced live.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:464
- PolicyService: not applicable. Nothing random is sold and nothing is tradable (Products, Content); A:120 declares none.
- Free text between players: none. search_game_tree finds no TextBox in the game (the only hit is Studio's own Material picker under RobloxPluginGuiService). Player-facing names are the Roblox DisplayName, set by the server on the NamePlate (StageService:203) and in the ShoutVenue shout (ProgressionService:398 -> SetService:464); every other Ui_Notify slot is a number.
- Client-supplied amount/reward/position/outcome: none. Handlers take indices (gearIndex, settingIndex, valueIndex, glowIndex, boostIndex) or intent (Venue_Book). Rhythm_TapBatch's tap times are a bounded measurement (RhythmService:733-738) that the server judges itself (scoreTap 535-565). Prices, levels, caps and rewards come from Balance, Content and RhythmMath.

VERIFIED CORRECT:
- Security:
  - Rhythm_TapBatch (RhythmService:697-749) meets A:597-604 and the R3 note at A:1315:
    - RateLimiter.allow runs first (698), then typeof table (701), ipairs to Rhythm.MaxTapsPerBatch (705-708), and every value a finite number or the batch is dropped (709-711);
    - booth and canWrite (717);
    - per tap: receive-time bound -FutureToleranceSeconds..MaxTapAgeSeconds (733-736), strictly increasing t (737), and Rhythm.MaxTapsPerSecond over the trailing second (738, allowRate 476-487);
    - scoreTap: slot inside the track and above lastScoredSlot (540), closed slots refused (543), rests ignored in the tutorial (547) and a miss after it (554-560), judgement computed on the server with RhythmMath (556-557).
    - One score per slot, so a fabricated perfect stream earns what a perfect human earns.
  - Gear_Buy (ProgressionService:297-362): rate (298), whole index 1..#Gear (301), booth and canWrite (304), venueMin (309), level below the venue's levelCap (313), cheers >= gearCost (317), all re-checked inside the one update (327-340); tutorial 2 -> 3 (334-336).
  - Venue_Book (364-404): rate, booth, canWrite, RhythmMath.venueReady before and inside the update (372, 382); venue + 1 only, nothing reset, the backdrop swaps on the next downbeat.
  - Settings_Set (406-435): rate, whole settingIndex in 1..#Settings, whole valueIndex within the row's min..max (410-417), canWrite.
  - Style_SelectGlow (437-460): rate, index, canWrite, owned or pass-owned per the server cache (449).
  - Boost_Use (462-507): rate, index, booth, canWrite, a token held and SetState Playing (474). Hype Shot also needs RhythmService.canUseHypeShot (942-953: set row, no drop armed or running, meter not full, MinGapBeats past); Crowd Push needs no headline armed (482). The token is spent with a re-check inside the update (489-497).
  - Direction: no FireServer on the server and no OnServerEvent on the client. Ui_Notify is server to client only (FireClient in 5 services; FireAllClients only in SetService.shout:464). No RemoteFunction anywhere.
  - Studio-only paths cannot run on a live server:
    - DevHooks exists only when RunService:IsStudio() (Main:1133-1142), as a BindableFunction in ServerStorage;
    - every dev entry point errors outside Studio (PlayerData:1511, Analytics:363, StageService:681, SetService:471, RhythmService:992, ProgressionService:642, MonetizationService:478);
    - DevOwnedPasses (MonetizationService:193), DevSeedJson (PlayerData:776), DevDayOffset (1197), DevDataMode and DevStoreTag (1575-1609), the Studio load budget (751-756) and the Offline mode (224-226) all sit behind IsStudio;
    - a live server always opens HypeDropPlayer_v1 (1575-1577).
    - The live place holds no AgentHelpers and no stale DevHooks.
- Data:
  - PlayerData, store access:
    - every store call is pcall(store.UpdateAsync, store, ...) inside withRetry (817, 990) or a best-effort unlock (580), with RetryAttempts, exponential backoff and a budget read (472-502);
    - the store resolves lazily in the first load, never at module scope (505-534).
  - PlayerData, session lock and close:
    - session lock with the stale and take-over rules (703-716, 838-840) and a lock check in every save (976-983);
    - the release writes _lock = nil (985), and a stale autosave can never overwrite it;
    - BindToClose waits for every release up to CloseBudgetSeconds (1123-1145, bound at 1617).
  - PlayerData, profile integrity:
    - update never yields and refuses any reconcile warning (1154-1181);
    - SCHEMA_VERSION 1 is stamped on every profile (363), and a missing migration fails the load without writing (718-739).
  - Leave order (Main:963-974): RateLimiter, RhythmService, ProgressionService, MonetizationService, StageService, then PlayerData.release last. A normal leave loses nothing but the sub-Cheer carry and an unfinished drop's payout.
  - Integer rule: per-hit pay carries in memory and only its floor reaches update (RhythmService:402-433). Cheers and lifetimeEarned are clamped at CheersCap 1e15 by every writer (RhythmService:409-410; ProgressionService:537-538, 586-587, 653). Main:625-633 asserts every top gear cost is below the cap.
  - MonetizationService:
    - the ledger check, grant and ledger entry happen in one update (329-340), trimmed to ReceiptLedgerSize (295-314);
    - saveNow lands before PurchaseGranted (344-346); an unknown player or product returns NotProcessedYet (361-365); the handler runs in pcall (374);
    - a receipt that arrives while the profile loads waits for it (324).
- Memory and lifecycle:
  - Every player-keyed table is cleared on leave:
    - RateLimiter._lastCall (Main:964), RhythmService._states (978-986), ProgressionService._sessions (622-635), MonetizationService._owned and _confirming (445-448), StageService._boothOf and booth.owner (660-676), PlayerData._sessions and _releasing (1105-1120), Analytics._pending (its own PlayerRemoving, 330-333), Main's _joined, _joinToken and _characterAdded (996-1005).
    - Late paths cannot recreate an entry: Parent checks at RateLimiter:15, Analytics:218, RhythmService:968, ProgressionService:515, MonetizationService:185 and 211, and joinData's join token (920-944).
  - Connections: every module-level connection is made once inside an idempotent init. The only per-player connection (CharacterAdded, Main:989) is disconnected on leave (999-1003).
  - StageService on the deck:
    - placeAtDeck pivots to DeckSpot + RootHeightOffset, anchors the root and sets WalkSpeed 0, UseJumpPower and JumpPower 0 (528-549);
    - it adds DJHeadphones through AddAccessory in pcall and destroys it on failure (378-390), again on every CharacterAdded. The live Assets.Accessories.DJHeadphones is an Accessory with a MeshPart Handle and HatAttachment.
  - StageService on leave:
    - clear removes the headphones and resets the booth: gear destroyed, OwnerUserId 0, SwapBeat -1, Venue 1, the default glow, the Garage backdrop, pit and rows, and the plate "OPEN" / Garage / 👥 0 / 🏆 0 (332-341, 198-213);
    - RhythmService.clear resets the booth's DropStartBeat, DropEndBeat and Combo before it (978-986);
    - a pending venue swap stops on reset (swapToken, 586-604), and a gear landing checks its player (ProgressionService:286-295).
  - State machines:
    - drop: arms with MinGapBeats measured in server time and not in a boss after step 2, starts (meter 0, drops +1), pays once when its last slot closes (state.drop = nil), carries to the next track, and a stale drop is dropped at the next track (RhythmService:569-608, 646-670, 754-779, 854-871);
    - headline: arms, lands, carries and ends with the meter frozen while armed (SetService:226-260, 305-335, 423-432), and the co-op bonus is paid once per headline (RhythmService:899-921);
    - boss: a win or loss once per track, bossHits reset at every track start (755-808, 861);
    - beat clock: derived from time, one onBeat per crossed beat, each in pcall (SetService:337-368).
- Cross-system:
  - Remotes: 6 client-to-server remotes with one handler each and 6 client senders with the same payload shapes (ClientState:1192, 1257, 1289, 1325, 1379; BeatInput:103 sends {number}). The 7 RemoteEvents exist in ReplicatedStorage.Remotes.
  - Config: every Balance, Content and Assets key the server reads exists.
  - Booths: all 8 Booth-tagged Models carry BoothIndex 1..8, 18 FanIndex cards with Impostor decals, 4 Row strips, 11 Anchor_ attachments, DeckLights, GlowStrip and a Gear folder. Booth4's attributes match A:980, and its plate labels have TextScaled false.
  - Ui_Notify: every sender's slots match the header contract in Content.
  - Boot: the init order matches A:268, and lazy requires break the three cycles (SetService to RhythmService, RhythmService to ProgressionService, MonetizationService to ProgressionService).
- Conventions: --!strict on all 16. task.* only (no wait, spawn or delay); Instance.new, then Parent; typed public APIs. Every tunable lives in Balance (the named constants left in code are unit facts or spec sentinels). One ModuleScript per system; Domain_Action remote names.
- Not confirmed:
  - Anchoring and the headphones on a real avatar: walkthrough step 1 checks the root within 4 studs of (-12, 7.5, -28); add a check that Character.DJHeadphones exists.
  - #1 in a play session: a Client chunk fires Rhythm_TapBatch twice in one frame with valid taps for two consecutive beats. Today TapsScored rises by 1; after the fix, by 2.
  - #2's shutdown order (BindToClose vs PlayerRemoving) is the engine's.
  - Main's boot reads of MeshPart properties on a live server (scripter run 2, issue #5): playtester Test 7.2 (AssetAudit "ok" in a play session).
  - Walkthrough step 8 can miss its 12 s when FillCrowd lands in a track's last ~19 beats (scripter run 2, issue #1). Call FillCrowd while TrackLengthBeats - beat > 24.
  - VIP Booth's "gold NamePlate trim" (A:858) has no instance to colour (scripter run 2, issue #3): a spec gap for the architect and ui-designer. Nothing grants it until the pass has an id.

WAITING ON AIDEN:
- pricing: already open as gate #5 (do not duplicate). Add to that decision: a Hype Shot buys a drop, and every drop pays a Cheers burst (perHitBase x Meter.DropBurstHits, x2 on a Perfect downbeat) and at least venue.fanMult x Fans.PerDrop Fans (RhythmService:598-608). A Crowd Push brings forward a headline's co-op Cheers and Fans. A:864 says Cheers packs and Fans are never sold. Aiden decides whether those products stay as designed when he prices them.
- studio_ui: already open as gate #4 (do not duplicate): Players.MaxPlayers still reads 60 in Edit, and A:1326 needs 8. The code copes with a 9th player (BoothIndex 0, the StageFull toast).

FIX ORDER: #1 (the Balance block, then RateLimiter), #2, #3, #4 (its Balance block, then the three Analytics edits). They do not depend on each other; then the mirror and mirror-gate.

VERDICT: NEEDS FIXES
