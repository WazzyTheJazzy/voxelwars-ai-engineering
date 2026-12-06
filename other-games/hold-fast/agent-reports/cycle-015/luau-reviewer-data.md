=== REVIEW REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/luau-reviewer-data.md
Architecture: gamemaster/architecture.md
Task: TYPE B M5b "Harbors and friends": review PlayerData (handoff freeze), the new second store module HarborRegistry, CargoService.hasAny and Main's join/leave split (mirror 15a, d10049b; diff against 8aab75b).
Scope: MEDIUM — 2 scripts read in full (HarborRegistry 901 + PlayerData 1739 lines), Main's changed regions plus lines 240-626 to its last line (387 lines), CargoService 984-1050 (hasAny and clear) plus its state declarations; ~3100 lines; 14 integration points checked (MatchmakingService finish/onFailed/attempt/runVoyage/onJoin/gather/init/clear/watchdog, TeleportPort reserve/teleport/fake devCodeFor, BankService bank path, CargoService.clear holders, Main DevHooks gate, REQUIRED_REMOTES instances, Balance.Data/Voyage/Harbors values); out of scope: MatchmakingService handlers, TeleportPort/FriendsPort internals, remotes and CrewController beyond the handoff and registry seams (the two parallel reviewers), world, UI.
Completeness: every in-scope script read to its last line, counts matched against the Studio inventory and the mirror 15a manifest (HarborRegistry 902 split lines / 27681 bytes, PlayerData 1740 / 57083, Main 626 / 27681, CargoService 1138 / 37365); Main 1-239 read as the 8aab75b..d10049b hunks only (header, constants, REQUIRED_REMOTES, step 4b, require, init line; the unchanged boot code is outside this task).
Play session: none

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Gate as a whole (remote-audit 0, exploit-lint 0 over 44 files, content-lint 0, schema-guard 0 at v2 36631f4f719c5d56, selene 0, stylua 0): AGREED. My read matches it: every HarborRegistry store call is pcall(map.X, map, ...) in one statement (mirror 248, 259, 276, 286; Studio-only 681-718 and 819-830), and no line in the file has a colon-form SetAsync/UpdateAsync/RemoveAsync/IncrementAsync/GetAsync call; the PlayerData store calls are the untouched pcall(store.UpdateAsync, store, ...) forms; `git diff --stat 8aab75b d10049b -- .../PlayerSchema.luau` prints nothing; last-gate.json 18:49:09Z has 0 findings on the 18:47:06Z mirror. The gate cannot see issue #1 (a refresh that re-lists an emptied harbor) or #2 (a flag set after a yield): both are ordering bugs, not lint.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: The harbor refresh re-lists a harbor whose keys were removed because it emptied (memberLeft) or its reserver never came (withdraw)
Location: ServerScriptService.Services.HarborRegistry:412-434 (refresh), with 555-591 (bootHarbor's loop) and 617-635 (memberLeft)   (mirror: ServerScriptService/Services/HarborRegistry.luau:412)
Expected: Architecture Service Architecture ("When the last member leaves, the harbor also removes its s_ and h_") and Script Modifications "Cycle 15" memberLeft ("When none are left, also Remove s_ and h_, so a stale tile finds the harbor gone and never re-creates an empty reserved server"); Build Order M5b step 4 sign-off item "removes its keys when the harbor empties".
Actual: bootHarbor's loop (587-590) keeps calling refresh() every RefreshSeconds for the server's life, and refresh() writes s_ (fresh at, the same code) and Updates h_ (membersTransform(0, {}) re-creates it through the create rule) with no check that anyone is present. So:
  (a) the last member leaves: memberLeft removes s_ and h_ (633-634); if the 60 s refresh fires before BindToClose runs HarborRegistry.close (or the server dies without BindToClose), s_ and h_ come back fresh for FreshSeconds (90 s);
  (b) a ReserveSolo whose teleport finally fails after the reserved server booted and listed: finish spawns withdraw (u_, s_, h_ removed), and the booted, empty harbor re-Sets s_ and h_ every 60 s for as long as that instance lives.
  A JoinHarbor from a tile built before the removal then passes resolveCode (fresh s_) and claim (fresh h_, members 0) and teleports a kid into an empty reserved server alone (or starts a new instance of it). The spec's two sentences conflict for the empty case ("a raced removal heals within RefreshSeconds" undoes the intended removal); the code follows the spec literally, so this is a spec gap as much as a code one.
Impact: narrow and benign (no data, no security, no Robux): a friend-join can land a kid alone in an empty harbor instead of getting the FriendHarborGone toast, which breaks the "friends land together" promise the removal exists for, and the second store module cannot be signed off with its removal invariant open. HarborRegistry.close at shutdown removes the keys again, so the exposure is the window before close, or up to 90 s after a crash.
Fix: luau-scripter — replace refresh() with the block below (a two-statement guard: an empty harbor writes nothing; with anyone present it heals raced removals exactly as before); the architect's refresh sentence should gain "an empty harbor writes nothing" in the next changelog.
Current code:
```lua
-- One refresh of a listed harbor: s_ (the same code, a new at), a u_ per present player, then h_
-- (members = #Players, expired claims and present players' claims pruned, created when absent).
-- It re-Sets s_ and u_ every time, so a raced removal heals within RefreshSeconds.
local function refresh()
	local psid, code = _harborPsid, _harborCode
	if psid == nil or code == nil or _state ~= STATE_LISTED or _closing then
		return
	end
	local harbors = Balance.Harbors
	setValue("refresh", SERVER_PREFIX .. psid, serverValue(psid, code), harbors.ExpirySeconds)
```
Replacement code (complete function, paste as-is):
```lua
-- One refresh of a listed harbor: s_ (the same code, a new at), a u_ per present player, then h_
-- (members = #Players, expired claims and present players' claims pruned, created when absent).
-- It re-Sets s_ and u_ every time, so a raced removal heals within RefreshSeconds. An empty harbor
-- writes nothing: memberLeft (the last member gone) or withdraw (the reserver never came) removed
-- its keys, and a refresh must never list an empty reserved server again.
local function refresh()
	local psid, code = _harborPsid, _harborCode
	if psid == nil or code == nil or _state ~= STATE_LISTED or _closing then
		return
	end
	if #Players:GetPlayers() == 0 then
		return
	end
	local harbors = Balance.Harbors
	setValue("refresh", SERVER_PREFIX .. psid, serverValue(psid, code), harbors.ExpirySeconds)
	local ids = presentUserIds(nil)
	local drop: { [string]: boolean } = {}
	for _, id in ids do
		drop[tostring(id)] = true
		setValue("refresh", USER_PREFIX .. id, userValue(psid), harbors.ExpirySeconds)
	end
	updateValue(
		"refresh",
		HARBOR_PREFIX .. psid,
		membersTransform(#ids, drop),
		harbors.ExpirySeconds
	)
end
```
Why this is safe: the boot refresh with nobody present was only re-stamping announce's own s_ (at = announce time, fresh 90 s) and h_ (the reserver's claim); the reserver's arrival runs memberJoined (u_, s_, h_), and a join that lands while "finding" is covered by the first refresh after listing, which now runs with that player present. Accepted residue: one refresh already in flight when the last member leaves can still land after memberLeft's removes; close() at BindToClose removes them again.
Verification: code read (this path cannot be drilled in solo Play); after the fix the Game Master re-runs session V's harbor-boot drill: `[HF-M5] Harbor listed=true`, then after the join `Registry peek:<DevHarborId>` reads `members=1 ... code=set`, proving a listed harbor with a player still writes.

#2 [LOW]: hand.sent is set only after the (yielding, live) TeleportAsync returns, so a watchdog Timeout during the send resumes finishJoin with the gift on
Location: ServerScriptService.Services.MatchmakingService:359-385 (attempt)   (mirror: ServerScriptService/Services/MatchmakingService.luau:369)
Expected: Architecture "Cycle 15" decisions: "A watchdog resume after a sent teleport skips the gift, so a daily gift is never claimed onto a rack that a late departure would destroy" (Main.finishJoin's `and not skipGift`, fed by finish's `why == TAG.Timeout and hand.sent`).
Actual: live, TeleportPort.teleport yields inside pcall(service.TeleportAsync, ...) (TeleportPort:200/203); `hand.sent = true` runs only after it returns (381). The watchdog (867-901) finishes a hand at its deadline whatever its inFlight/sent state, so a Timeout that lands while TeleportAsync is still yielding runs resume(player, false): grantGift claims today's gift (dailyClaims.Streak saved) onto the rack, then the send completes, the player departs, CargoService.clear destroys the chest, and the claim stands.
Impact: rare (a send in flight at the 45 s deadline, i.e. after a slow beginHandoff or a late retry); costs one free daily gift chest; no dupe, no store corruption. The Studio fake returns at once, so no drill shows it. Overlaps the MatchmakingService reviewer.
Fix: luau-scripter — set hand.sent before the send (meaning "a send was started"; a thrown send is conservative: a later Timeout skips the gift, and every non-Timeout finish ignores the flag).
Current code:
```lua
	hand.attempt += 1
	hand.inFlight = true
	local target = hand.target
	trace("Teleport u=%d kind=%s attempt=%d", player.UserId, target.kind, hand.attempt)
	local sent = TeleportPort.teleport({ player }, {
		label = target.label,
		kind = target.kind,
		code = hand.code,
		psid = target.psid,
		attempt = hand.attempt,
	})
	if sent then
		hand.sent = true
	else
		onFailed(player, VOYAGE.ResultFailure)
	end
end
```
Replacement code (complete function, paste as-is):
```lua
-- One teleport attempt. The cargo re-check runs with no yield before the send: a spawn chest picked
-- up during the resolve would otherwise be destroyed by the departure. hand.sent is set before the
-- send, which yields live (TeleportAsync): a watchdog Timeout during it must still skip the gift.
function attempt(player: Player, hand: Hand)
	if _hand[player] ~= hand or player.Parent ~= Players then
		return
	end
	if CargoService.hasAny(player) then
		finish(player, MESSAGE.BankFirst, TAG.Cargo, hand)
		return
	end
	hand.attempt += 1
	hand.inFlight = true
	hand.sent = true
	local target = hand.target
	trace("Teleport u=%d kind=%s attempt=%d", player.UserId, target.kind, hand.attempt)
	local sent = TeleportPort.teleport({ player }, {
		label = target.label,
		kind = target.kind,
		code = hand.code,
		psid = target.psid,
		attempt = hand.attempt,
	})
	if not sent then
		onFailed(player, VOYAGE.ResultFailure)
	end
end
```

KID SAFETY:
- Paid grants: no purchases in place (script_grep ProcessReceipt 0, PurchaseFinished 0); nothing in this scope grants anything
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random or trading (voyages and harbors are free)
- Free text between players: no TextBox in the game (search_game_tree TextBox finds only Studio's own RobloxPluginGuiService.MaterialPicker, not game content); the registry carries userIds, psids, member and claim counts only, never a name or text
- Client-supplied amount/reward/position/outcome: none in this scope; HarborRegistry, the PlayerData handoff, Main's join split and CargoService.hasAny take no client value; codes and psids exist only in server memory (the three new handlers take an index, a cleanHint-validated and friend-verified id list, and a list version; their handlers are the parallel reviewer's)

VERIFIED CORRECT:
- Security: HarborRegistry is the only file naming MemoryStoreService (script_grep: HarborRegistry:11 comment, :170 code); the service is resolved inside adapter() only (160-180): nil while dark (`not _live`), the Memory adapter whenever `_isStudio`, and live-and-not-Studio `pcall(game.GetService, game, "MemoryStoreService")` then `pcall(service.GetHashMap, service, Harbors.MapName)`, cached, never at module scope; every public function refuses on `not _live` before any adapter call (announce 453, withdraw 482, memberHarbor 492, resolveCode 509, claim 522, unclaim 538, bootHarbor 556, memberJoined 598, memberLeft 618, close 641); every dev function calls requireStudio. Codes never leave server memory: the only print is trace() (78, live only) with fixed formats ("Registry op=%s err=%s" with the op label and 40 chars of the service error, "Harbor listed=%s"); devPeek prints `code=set|none`; devCodeFor is Studio-only and its one caller, TeleportPort's fake (145/156), records only `code=ok|bad|-`. Balance.Server.OpenSeaEnabled reads false in Studio Source; no Dev attribute is set on ServerStorage in Edit; no AgentHelpers present.
- Data (second store module, SIGN-OFF): HarborRegistry is signed off as the place's second store module once #1 lands; nothing else in it needs to change. Docs re-checked 2026-09-30 on create.roblox.com: "The data in MemoryStoreService is isolated between Studio and production" (Memory stores); the experience quota is 1000 + 120 x CCU request units per minute; a hash map UpdateAsync consumes at least two units; under contention the service retries the transform until it succeeds, it returns nil (cancel) or retries run out, so a transform may run more than once; expiration at most 3,888,000 s; values at most 32 KB. Against that: (1) every try is pcall(map.X, map, ...) inside call() (204-240), bounded at Harbors.RetryAttempts 2 with RetryBaseSeconds x 2^n; (2) the bucket refills each 60 s of os.clock to 40 + 80 x #Players, is charged per try (1 per Get/Set/Remove, 2 per Update, matching the docs' minimum), and an empty bucket or a spent retry returns false/nil with one live trace line, so every reader fails closed (memberHarbor nil, resolveCode nil, claim false, announce false and the voyage sails unlisted); summed over servers 40N + 80 CCU stays under 1000 + 120 CCU whenever every server has a player, and steady use is about 3 + P units a minute per listed harbor, far under the single-structure limit; (3) readers validate exact shape, v == 1 and now()-freshness (validServer 292-299 with psid match and a non-empty code, validUser 301-307, validHarbor 322-329 with whole members and a string->finite claims map); (4) claimTransform (378-400) resets outcome.claimed at its top, cancels on absent/malformed/stale, prunes expired claims, cancels when members + other unexpired claims reach #World.HarborBerthOrder (4), else writes this user's claim; it touches no Instance (cap() and now() read Balance and os.time only) and never yields; claim returns `ok and result ~= nil and outcome.claimed` (533), so a cancelled or errored claim is false and a retried claim is idempotent (its own key is excluded from "others"); every other transform (membersTransform 363-374, announce 468-473, unclaim 542-549, seeded 695-705, race 819-821) is equally pure; (5) the Studio Memory adapter (128-156) yields with task.wait() before and after each call and never between read, transform and write, JSON-copies every value, cancels on a nil result, checks expiry against now(); (6) memberLeft removes u_, then s_ and h_ when nobody remains (617-635), close() removes u_ of present players, s_ and h_ within Harbors.CloseSeconds (639-658) and is bound to BindToClose only for a listed harbor (MatchmakingService:1072-1075), with the refresh gap in #1; (7) keys are u_<userId> / s_<psid> / h_<psid>, well under the key limit, values under 200 bytes. MatchmakingService only calls get, canWrite, beginHandoff, endHandoff and isClosing: the writer allowlist is unchanged.
- Data (the handoff): the PlayerData diff against 8aab75b is exactly the spec's list: header comment; `handoff: number?` in Session and `handoff = nil` in newSession; the frozen HANDOFF table; one added line each in onHeartbeat (`and session.handoff == nil`), update (`or session.handoff ~= nil`) and canWrite; the update comment's one reworded line; devSaveNow's busy test; devSession's `handoff`; unfreeze, beginHandoff, endHandoff, isClosing (1316-1403) and devHandoff (1629-1646) byte-identical to the spec blocks (scripted diff: identical); the Handoff dev branch. load, makeAcquireTransform, runSave, saveTransform, releaseBody, release, closeAll, markLost and markReady have no hunk. With no handoff in flight every added test is a no-op (the field is nil from newSession and failSession; only beginHandoff sets it), so load, acquire/renew/take-over, autosave, update, save-soon, BindToClose, the PlayerRemoving release and Memory mode are unchanged. runSave(HANDOFF.Kind): `final = kind == KIND_RELEASE` is false, so the write keeps `_lock = {id, at = os.time()}`; a LOST result there marks the session lost only when not releasing, as for an autosave. beginHandoff always writes once after its guard (no dirty test), true only on "saved"; every other exit unfreezes the frozen session it holds (not `_sessions[player]`) and, when the write did not land, restores the pre-write lastSaveAt and applies autosaveThread's EconomyRetrySeconds rule. endHandoff and unfreeze touch only `session.handoff` and the Handoff attribute: no store, lock or DataState. Failure walk: last-moment TeleportInitFailed -> onFailed -> finish -> endHandoff, lock never released, autosave resumes 120 s after the handoff write; retry chain inside 45 s keeps `_lock.at` far from LockStaleSeconds 300; a Timeout (45 s > LockWaitSeconds 25) unfreezes only after any destination would already have taken over, and any later source write then finds a foreign lock and is refused (LOST, no clobber); LOST during the wait or the write -> markLost toasted once, beginHandoff "lost", MatchmakingService quiet; PlayerRemoving during the wait -> release sets releasing -> "left"; PlayerRemoving during the write -> the release write and the handoff write race on one key, both carry the same frozen snapshot, and whichever lands second either clears the lock (release) or finds it gone (handoff -> LOST, no markLost while releasing); BindToClose mid-handoff -> closeAll's release writes the frozen snapshot, waitFor/withRetry are cut at closeDeadline, runVoyage also checks isClosing before any teleport; crash before the write -> the last autosave's lock, take-over after 25 s; crash after the write -> take-over after 25 s loads the handoff snapshot, equal to memory; a watchdog Timeout during a slow beginHandoff unfreezes early but runVoyage's stale-hand check stops the teleport and `saving` stays true until the write returns, so no second save overlaps; rejoin loop -> reserved and VIP servers Stay, only a public OpenSea server routes. No dupe or loss: update refuses throughout the freeze, BankService refuses at canWrite before it touches the rack (BankService:241), so doubloons stay in the one snapshot; hasAny covers exactly the four holders CargoService.clear destroys (carried, the ship's rack, the held rack, floating loot with originUserId) and is re-checked in attempt with no yield before TeleportAsync (MatchmakingService:365-373, TeleportPort:182-204); the spec's hasAny block is byte-identical (scripted diff).
- Memory and lifecycle: unfreeze clears the attribute only when the Player's current session is not itself handing off and the Player is still in Players (a DevHooks Rejoin reuses the Player); finish runs at most once per hand (`_hand[player] ~= hand` guard) and MatchmakingService.clear drops the hand with no endHandoff (the release writes the frozen snapshot); HarborRegistry keeps no per-player table (only module state; `_mem`, `_seeded`, `_seededHarbors`, `_expired` are Studio drill tables bounded by the seed); bootHarbor's loop exits on `_closing`; the seeded refresher runs only in Studio after devSeed.
- Cross-system: Main.finishJoin holds the old joinData tail (8aab75b lines 246-272) byte for byte in the same order, only with the leading `if player.Parent ~= Players then return end` and `and not skipGift` (scripted diff); joinData, the finishJoin header and step 4b match the spec blocks exactly; a dark server's onJoin returns false as its first statement (MatchmakingService:563) and a live Stay with no follow id has no yield before finishJoin (memberJoined is task.spawned; the only yield is the spec's bounded follow gather); onJoin never lets finishJoin run twice (Main returns on `voyaging == true`; resume runs only from finish, once per hand). leave calls MatchmakingService.clear after ChartService.clear and before the release. devRejoin's `PlayerData.endHandoff` (Main:437) is reachable only through onDevInvoke, bound to ServerStorage.DevHooks inside `if RunService:IsStudio()` (Main:610-619). REQUIRED_REMOTES' four new names exist as RemoteEvents under ReplicatedStorage.Remotes. PlayerData's "lost"/"left" match VOYAGE.HandoffLost/HandoffLeft; HarborRegistry's "listed" matches VOYAGE.ListedState; PlayerData is the only writer of the Handoff attribute (script_grep: SetAttribute on HANDOFF.Attribute only in PlayerData; CrewController only reads it).
- Conventions: --!strict first line on all four; task.* only; no print outside trace; constants UPPER_SNAKE, private state _leading; every tunable in Balance.Harbors/Voyage/Data (the 60 s bucket period and the 1/2 unit costs are documented service facts, not tunables).
- Scripter readings (luau-scripter.md ISSUES #1): (c) ACCEPTED: charging the bucket per try matches the service, where each try is a request; dev `bucket:<n>` restarting the refill minute is Studio-only and keeps a drill value from being refilled mid-drill. (d) ACCEPTED: exact field counts fail closed (a future shape must bump v anyway); the claim transform cancelling on a stale h_ is the spec's "absent or malformed" with the readers' freshness rule; unclaim keeping h_.at is right, since an unclaim must never make a dead harbor read fresh; claim's own `at = now()` (spec) cannot resurrect a dead harbor for others, because memberHarbor still needs a fresh u_ and resolveCode a fresh s_. (e) ACCEPTED: a Studio-only divergence; memRead treats an expired entry as absent and an UpdateAsync over it sees nil, which is the live contract; `_clockOffset` applies only under `_isStudio`. (g) ACCEPTED: it keeps "harbors" s_ fresh past FreshSeconds for drills and leaves the listed psid to its own refresh; while "finding" `_harborPsid` is nil, so the refresher may re-write the same seeded code once, which is harmless. Grep note CONFIRMED: `PlayerData%.update` has exactly one new hit, devHandoff's "probe" (PlayerData mirror 1642), behind PlayerData.dev's IsStudio error; it joins the named Studio-only exceptions.
- Not confirmed: the live MemoryStore, TeleportService and platform paths (M5g live script: `[HF-M5] Registry`, `Harbor listed=`, `Claim`, `Unfreeze` lines); the handoff drills V5-V8, V11b and B1-B3 (Game Master's sessions V and B) prove the freeze, the refused probe and BindToClose on a Studio DataStore. Known by design: during the freeze every PlayerData.update is refused (a sink credit or a first fightComplete earned in those seconds is dropped; a graduated Harbor->OpenSea sailor already has both flags), and a chest picked up while TeleportAsync itself is yielding is destroyed on departure like any unbanked cargo on leave (never a profile value).

WAITING ON AIDEN:
- None

FIX ORDER: #1 (HarborRegistry.refresh), then #2 (MatchmakingService.attempt); independent, one scripter round; then the Game Master re-mirrors, re-runs mirror-gate and session V's harbor-boot drill, and calls this review again.

VERDICT: NEEDS FIXES
