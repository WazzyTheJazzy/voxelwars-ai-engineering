=== REVIEW REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-015/luau-reviewer-server.md
Architecture: gamemaster/architecture.md
Task: TYPE B "M5 Open Sea", slice M5b: review the server matchmaking side (MatchmakingRules, MatchmakingService, TeleportPort, FriendsPort, the Balance/Content rows, Main step 4b, the join split and the init), with live-safety and privacy first.
Scope: MEDIUM — 6 scripts read in full (3289 lines): MatchmakingService 1196, HarborRegistry 902 (for the port dark gates only), Main 626, MatchmakingRules 220, TeleportPort 233, FriendsPort 112. Also every diff hunk of Balance (+52) and Content (+60) against 8aab75b, plus the switch line. 17 integration points checked. Out of scope: the PlayerData handoff body and the HarborRegistry sign-off (the other server reviewer's), and CrewController and HudController logic and UI (the client reviewer's). CrewController was read only at its dark gate, its three FireServer sites and its hint builder.
Completeness: every in-scope script read to its last line. Studio equals mirror 15a (d10049b): an Edit-mode djb2 check matched the manifest's lines, bytes and hash for all 15 in-scope and neighbouring scripts, and the place has 44 scripts. The cited lines were re-read with script_read (MatchmakingService 359-386 and 1180-1196). Mirror line numbers are Source line numbers.
Play session: none (get_studio_state: Edit only; I started none).

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Whole-gate judgement: CLEAN, confirmed. last-gate.json shows 44 files, 0 findings, 0 blocking, on mirror at 2026-09-30T18:47:06Z (15a).
  - R1: the three client->server handlers are written literally `Remotes.<Name>.OnServerEvent:Connect` (MatchmakingService:976, 985, 994). Their callers are literally `Remotes.Voyage_Request:FireServer(...)`, `Remotes.Harbor_Join:FireServer(index, listVersion)` and `Remotes.Harbor_FriendHint:FireServer(ids)` (CrewController:360, 374, 471). The payload shapes match.
  - Harbor_FriendList has no server handler; its only server use is `FireClient` (MatchmakingService:270).
  - R3: the parameter names are destinationIndex, ids, friendIndex and listVersion. `ids` are lookup keys that the server verifies; none is an amount.
  - E4: every MemoryStore call is `pcall(map.X, map, …)` (HarborRegistry:248, 259, 276, 286, 681-705, 819, 830).
  - E5: RateLimiter is first in every handler.
  - S0-S3: `git diff 8aab75b d10049b` has no PlayerSchema hunk.
  - No false positive to argue, and no GATE-CLEAN needed.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: A send that fails synchronously is charged to whichever hand is current, not to the hand that made the attempt
Location: ServerScriptService.Services.MatchmakingService:380-384   (mirror: ServerScriptService/Services/MatchmakingService.luau:380)
Expected: onFailed counts one failure per attempt, and "a late, repeated or foreign event does nothing" (Script Modifications, Cycle 15, onFailed 1).
Actual: onFailed looks up `_hand[player]`, not the `hand` argument.
- The live `TeleportPort.teleport` yields inside TeleportAsync.
- If the watchdog or a DevHooks "end" finishes that hand during the yield, and a new hand starts and is in flight, a throw from the old send is counted as the new hand's failure.
Impact:
- This needs a TeleportAsync yield longer than the 10 s fail cooldown, so it is practically unreachable.
- The worst outcome is one extra retry or an early VoyageFailed toast.
- No lock, data or code exposure.
Fix: luau-scripter — in `attempt`, change `else` to `elseif _hand[player] == hand then` (a one-line change; the next time MatchmakingService is touched).
Current code:
```lua
	if sent then
		hand.sent = true
	else
		onFailed(player, VOYAGE.ResultFailure)
	end
```
Replacement code (complete block, paste as-is):
```lua
	if sent then
		hand.sent = true
	elseif _hand[player] == hand then
		onFailed(player, VOYAGE.ResultFailure)
	end
```

#2 [LOW]: Main's step-5 comment does not list the four cycle-15 remotes that REQUIRED_REMOTES now asserts
Location: ServerScriptService.Main:176-177   (mirror: ServerScriptService/Main.server.luau:176)
Expected: the comment names every remote the assert loop requires (lines 73-85). Actual: it stops at "[M4] Shipwright_Buy and Cargo_Drop".
Impact: comment drift only. The assert itself is correct: 11 RemoteEvents are present in Studio.
Fix: luau-scripter — replace the comment the next time Main is touched. It adds no local and changes no code.
Current code:
```lua
-- 5. The remotes (the three M1 ones, [M2] Cannon_Command, [M3] Shipwright_Equip, and [M4]
-- Shipwright_Buy and Cargo_Drop) must exist before any service binds.
```
Replacement code (complete block, paste as-is):
```lua
-- 5. The remotes (the three M1 ones, [M2] Cannon_Command, [M3] Shipwright_Equip, [M4]
-- Shipwright_Buy and Cargo_Drop, and [cycle 15] Voyage_Request, Harbor_FriendHint,
-- Harbor_Join and Harbor_FriendList) must exist before any service binds.
```

SCRIPTER READINGS (luau-scripter.md ISSUES #1), the four in my scope:
- (a) CONFIRMED. `finish(..., why, hand, tag)`: a final failure records `refused=Failed` (TAG.Failed, the spec's "(Failed)"), and the `[HF-M5] Unfreeze` line prints the TeleportResult name (MatchmakingService:350-356, 309-310).
  - That name is an enum name, not a code, and it is the evidence M5g needs.
  - skipGift keys on `why == "Timeout"` (317), and no TeleportResult has that name.
- (b) CONFIRMED. releaseStale (279-290) withdraws a ReserveSolo harbor whose hand went stale after `hand.code` was set (475-478). This follows finish's own rule for a ReserveSolo with a psid (303-304), and it also heals a race:
  - if finish runs during `announce`, its withdraw can land before announce's writes;
  - releaseStale's second withdraw, after announce returns, removes them;
  - a double Remove is harmless.
- (f) CONFIRMED. Harbor_Join with no list is refused silently, with `refused=Version` (MatchmakingService:771-773).
  - The Data Flow sends the FriendHarborGone toast and the list re-send only for a mismatched version (782-785).
  - An honest client cannot send a join with no list, so silence is the right answer to an exploit-shaped call.
- (i) CONFIRMED. parseFriend (907-924) requires a non-empty code and a whole free in 0..#HarborBerthOrder (= 4, Balance:104) when a psid is present. Anything else makes parseDevWorld return nil, and init warns once and keeps the empty world (1011-1018).
  - This fails closed: a Studio drill never runs with a half-seeded registry.
- (c), (d), (e) and (g) are HarborRegistry and (h) is CrewController: they belong to the other two reviewers. Nothing I read contradicts them.

KID SAFETY:
- Paid grants: no purchases in the place. script_grep `ProcessReceipt` and `PurchaseFinished` return 0 hits, and nothing in M5b is paid.
- ProcessReceipt count: 0, no products sold (M6 not built).
- PolicyService: not applicable. No paid random items and no paid trading; M5b has no reward roll.
- Free text between players: none.
  - search_game_tree finds one TextBox in the whole DataModel, and it is Studio's own plugin GUI (RobloxPluginGuiService.MaterialPicker…), not game UI. There are 0 under StarterGui.
  - DevFriendNames carries only `{id, name}` for synthetic Studio rows (MatchmakingService:1048-1059).
  - Live names are the platform DisplayNames from the viewer's own GetFriendsOnlineAsync, drawn on the viewer's screen only.
  - Toast rows 31-35 name no player (Content Messages 31-35), and `notify` sends an index only (219-224).
- Client-supplied amount, reward, position or outcome: none.
  - Voyage_Request takes an index into Content.Voyages.
  - Harbor_Join takes an index plus the version of the server's own list.
  - Harbor_FriendHint takes candidate ids that the server verifies with IsFriendsWith before any lookup.
  - The target psid, the code, the teleport kind and the destination all come from server state (710-712, 795-806).
- Two taps before a teleport: CrewController sends only on a second tap (client reviewer). The server adds board proximity (`_openAt` plus MaxDistance, checked fresh), rate limits, the per-session cap and the fail cooldown.
  - The route on join teleports with no tap, by design: architecture live-safety item 3, and only on a lit public open-sea server.
- Gambling look: no random reward and no reveal on the server side. The visuals are the ui-designer's.

VERIFIED CORRECT:
- Security (LIVE-SAFETY):
  - The switch. `OpenSeaEnabled = false,` appears exactly once, at Balance:513 (script_grep `OpenSeaEnabled`: every other hit is a comment or the fact field). `Balance.Server.OpenSeaEnabled` is read in code only at Main:145 (modeFor) and Main:166 (voyagesLive).
  - One predicate. `MatchmakingRules.voyagesLive` (106-111) returns `openSeaEnabled == true` outside Studio.
    - Main:164-168 passes `devDark = if isStudio then ServerStorage:GetAttribute("DevVoyagesDark") else nil`, so a live server reads no Dev attribute.
    - The result is boot-fixed and restored by the watcher at 169-175.
    - It is written on dark servers as false, as the spec says.
  - The handlers. Each of the three runs exactly two statements first: `if not RateLimiter.allow(player, VOYAGE.<Key>) then return end` on the raw payload, then `if not _live then return end`:
    - Voyage_Request: 977-982;
    - Harbor_FriendHint: 986-991;
    - Harbor_Join: 996-1001.
    - RateLimiter.allow also refuses a departed player (RateLimiter:15-17).
  - onJoin. Its first statement is `if not _live then return false end` (563-565).
    - Main:317-329 wraps it in pcall with no yield, and then runs finishJoin.
    - finishJoin (268-299) equals the old joinData tail (8aab75b lines 246-272) byte for byte. A text diff shows the one change: `and not skipGift` at 292, plus the leading Parent guard (269-271).
    - So the dark join path is unchanged apart from `loadStart = os.clock()`.
  - init. It reads Dev attributes only inside `if _live and _isStudio` (1010-1027).
    - It calls the port inits with the dark flags (1037-1040), then `if not _live then return end` (1042-1044).
    - That return comes before the seed and DevFriendNames (1046-1060), the harbor boot and BindToClose (1064-1075), the board (1077), the Heartbeat (1078) and the Boot print (1079).
    - `trace` prints only while `_live` (201-205).
  - The ports refuse while dark before any engine call:
    - TeleportPort: init returns at 97 before the only `game:GetService("TeleportService")` (113, live and not Studio only); reserve returns at 130 and teleport at 183.
    - FriendsPort: isFriend returns at 56.
    - HarborRegistry: every public function starts `if not _live` (452, 481, 491, 508, 521, 537, 555, 596, 617, 639). `adapter()` returns nil while dark (161) and resolves `MemoryStoreService` only live and outside Studio, inside pcall (170).
    - No module scope calls GetService for either service. script_grep `TeleportService` finds TeleportPort only; `MemoryStoreService` finds HarborRegistry only; `IsFriendsWith` finds FriendsPort only; `ReservedServerAccessCode` finds TeleportPort:199 only.
  - Dark clear. MatchmakingService.clear (1090-1110) on a dark server clears only empty tables. `closePanel` runs only if `_openAt` holds the player, and `memberLeft` only with a listed harbor, so no attribute or port call happens.
  - The world stays dark. The VoyageBoard exists only as ServerStorage.WorldTemplates.VoyageBoard (with Board.VoyagePrompt), and Workspace has no VoyageBoard, VoyagePrompt or VoyageBeacon in Edit.
  - REMOTES (validation in Data Flow order):
    - Voyage_Request: `isWhole(1..#Voyages)` rejects NaN and ±inf (693), then `row.FromMode == serverMode` (698), `NeedsGraduation` against the server's own graduatedOf (702) and canVoyage (706).
    - canVoyage (642-688), in order:
      - the character guard (alive via `Health > 0` in BoardingService:133) and `SeatPart == nil`;
      - `_openAt` and MaxDistance, checked fresh;
      - isClosing;
      - Busy;
      - the cap or `_failUntil` (VoyageFailed);
      - hasAny (BankFirst);
      - step 7: `ship ~= nil and Sinking`, or OpenSea and not a BasePart HullRoot inside a SafeZone (MoorFirst). With no ship, Harbor mode passes and OpenSea mode refuses, exactly as the spec's step 7 says;
      - canWrite (NotSavingVoyage).
      - Every refusal records `_refused` only while the player is present (226-234).
    - Harbor_FriendHint: busy is dropped, not queued (745-747), then cleanHint (170-196):
      - a table with the count capped at 21;
      - keys exactly 1..n;
      - each value a whole number in 1..2^53;
      - the caller and duplicates dropped.
    - Harbor_Join, in order (770-806): the list exists (Version); both values whole (Index); version equal (Version, a toast and a re-send of the current list); index in range; canVoyage; `entry.free > 0` (Full). The target psid and friendUserId come from the server's entry.
    - No stranger lookup. buildList (719-740) calls memberHarbor only for ids not in this server that `FriendsPort.isFriend` confirmed. runVoyage re-verifies friendship before the handoff (406-416). The follow gather at join verifies friendship before any presence or registry read (498-502).
    - Harbor_FriendList: `{userId, freeBerths}` only, sent by FireClient to the one player (264-272). No psid, code, JobId or member list.
  - VoyagePrompt, in order (811-828): the rate limit, the character guard and `BoardingService.inReach`. Then it republishes Graduated, sets `_openAt`, and sets `VoyageOpen = true`.
- Data (HANDOFF RUNNER):
  - runVoyage:
    - Its first statement is `if player.Parent ~= Players or _hand[player] ~= nil then return end` (390-392).
    - The hand is set synchronously, with `_voyages += 1`.
    - The hand is re-checked after every yield: isFriend 409, beginHandoff 419, resolveCode 442, claim 452, reserve 463, announce 475.
    - After a claim, or after the announce, a stale hand runs releaseStale (unclaim or withdraw).
    - The teleport starts only after `beginHandoff` returned true, and the cargo and closing re-checks follow it (427-434).
  - attempt (361-385): it re-checks the hand and the Parent, and re-checks hasAny with no yield before the send.
  - onFailed (323-357) returns at once when there is no hand, the attempt is not in flight, or `failedAttempt == attempt`. `ignore` leaves the state untouched; `retry` delays with the same hand; `final` goes to finish with FriendHarborGone only for a JoinHarbor that ended in GameFull or GameEnded.
  - finish (295-319):
    - it returns unless `_hand[player] == hand`, then clears the hand;
    - it unclaims or withdraws, then runs endHandoff;
    - the cooldown, the `_refused` record, the print and the toast happen only while the player is present;
    - resume runs only while the player is present, with skipGift = Timeout and sent.
  - Exactly one finishJoin per join:
    - onJoin returns true only after `task.spawn(runVoyage)`;
    - at join no hand can exist, because the remotes need canWrite, which needs DataState Ready after markReady, and DevHooks Rejoin refuses while Loading (Main:514);
    - every runVoyage exit either calls finish (which resumes) or leaves on a stale hand, and a hand only goes stale through clear (the player left) or through an earlier finish (which already resumed);
    - a thrown runVoyage is caught by the watchdog (889-901), 45 s after the start.
  - No frozen-forever path: every hand held by a present player ends in finish, which runs endHandoff.
  - Codes: in server memory only (`hand.code`; HarborRegistry `_harborCode` and `_mem`).
    - Every trace format carries user ids, enum names, counts and route tags only.
    - devVoyage prints the harbor psid (a DevHarborId in Studio), never a code.
    - The TeleportPort fake records `code=ok|bad|-` (153-167).
    - devPeek prints `code=set|none`, and devCodeFor is reachable only from the fake.
    - script_grep `TeleportData` and `GetJoinData` return 0 hits.
  - Privacy in Studio: DevFriendNames is written only under `_live` and `_isStudio` (1046-1059). In Studio:
    - the follow id comes only from NextJoinFacts, never `player.FollowUserId` (582-591);
    - the FriendsPort fake treats only DevFriendsJson ids as friends;
    - CrewController never calls GetFriendsOnlineAsync (CrewController:440-447).
    - ServerStorage holds no DevFriendsJson in Edit today.
    - The 9000000001-9000000099 range is a drill-data rule (architecture:12159); no engine-sourced friend id can enter a Studio run.
- Memory and lifecycle:
  - `_voyages` is set only after runVoyage's Parent check, with no yield in between.
  - `_failUntil` and `_refused` are written only under a Parent guard.
  - `_hintBusy` is set only from a rate-limited handler, which refuses departed players. The wrapper clears it only while the player is present, and clear always drops it.
  - `_verified` is set after buildList's Parent check, with no yield.
  - FriendsPort caches a verdict only while `player.Parent == Players` (87-94), so a late isFriend from a gather thread past its deadline never re-creates a cleared cache.
  - `_gradConn` is disconnected in clear.
  - Main's leave calls MatchmakingService.clear (Main:347) before the release, with no endHandoff. devRejoin's `PlayerData.endHandoff` (Main:437) is reachable only through DevHooks, which exists only under `RunService:IsStudio()` (Main:610-619).
  - The R2 guard for a leave during the gather: `if player.Parent ~= Players then return false end` (608-610). Main's finishJoin then returns at its own guard.
  - The close poll and the watchdog each collect first and act after, so no table is mutated while it is being iterated (873-901).
- Cross-system:
  - Remotes: 11 RemoteEvents in ReplicatedStorage.Remotes, and REQUIRED_REMOTES asserts all 11 before MatchmakingService is required (Main:73-85, 178-186, 221).
  - Requires: every required module exists as a ModuleScript. MatchmakingService.init runs after ShipwrightService.init and before PlayerAdded is connected (Main:241, 621-625).
  - Attributes: "Sinking" is written by HullService:391 and :665; "HullRoot", "ChestsBanked", "AtHelm" and "AtCannon" match their existing writers.
  - Balance rows match V3 exactly:
    - RemoteCooldowns 2/30/2/0.5;
    - Voyage 8/14/4/1/3/10/45/50/10/10/5/5 and the beacon row;
    - Teleport 3/2/5/1;
    - Harbors HoldFastHarbors_v1/60/180/90/60/30/40/80/20/2/1/5;
    - Friends 60 and Graduation 1.
  - Content: Messages rows 31-35 are appended after NotSavingChart. Voyages holds OpenSea (from Harbor, graduation) and Harbor (from OpenSea); VoyageIndex and the asserts are in place.
  - MatchmakingRules: modeFor is byte-identical; only header line 4 changed, plus the block inserted before the return.
  - CargoService.hasAny matches the spec verbatim. No rack cargo is saved in the profile (PlayerSchema has no cargo field), so a join-time route never meets a restored rack; the daily gift comes after the route.
- Conventions:
  - `--!strict` is on line 1 of all six.
  - Only `task.*` is used.
  - Every name lives in the frozen VOYAGE, TAG, MESSAGE and KIND tables.
  - The only literal kept out of Balance is `GatherPollSeconds = 0.25`, the spec's own poll step (marked not a tunable).
  - Types are declared for Hand, Target, Entry and InitOptions.
  - The dev entry points error outside Studio: MatchmakingService.dev (1161-1163), TeleportPort devScript and devRecord, FriendsPort.devCalls and HarborRegistry's requireStudio.
- Not confirmed (static read; each needs the named session):
  - Runtime of the dark path, remote spam and the unchanged DataState edge: session D (D1/D2) and computer-player call H.
  - Lit list, freeze, fake teleports, claims and the watchdog: session V.
  - Route on join, NextJoinFacts and resume or skipGift: session R.
  - BindToClose during a handoff: session B.
  - The real TeleportService, MemoryStore, IsFriendsWith and platform-follow paths are M5g-only (architecture:1397).
  - A TeleportInitFailed that arrives after a retry has started cannot be tied to its attempt, because the engine event carries no attempt id. The worst case is one early final or one extra retry.
  - A JoinHarbor that times out after its send releases its claim. If that teleport lands later, the harbor can briefly hold more than 4 while place MaxPlayers is higher. This is spec-conformant and rare.

WAITING ON AIDEN:
- live_publish: this is the same entry roblox-architect raised in cycle 15 (architecture:15495 and 16002); add it once and do not duplicate it.
  - The code confirms that any verified Roblox friend of anyone listed in a harbor can see that harbor and its free berths, and can join it through Harbor_Join. That includes a friend of a visitor, who is a stranger to the host kid.
  - It does not apply the friend's "who can join me" or online-visibility settings, because the server cannot read them, and a modified client can hint any of its friends.
  - This is unreachable on every live server while OpenSeaEnabled is false. Decide before the M5g switch.

FIX ORDER: n/a (two independent LOW items for the scripter's next touch of MatchmakingService and Main)

VERDICT: PASS
