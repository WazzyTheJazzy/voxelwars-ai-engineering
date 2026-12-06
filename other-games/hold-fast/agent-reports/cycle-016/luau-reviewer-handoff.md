=== REVIEW REPORT ===
Cycle: 16
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage v185)
Report path: gamemaster/reports/cycle-016/luau-reviewer-handoff.md
Architecture: gamemaster/architecture.md (0d6da3c; changelog "Cycle 16" 1340-1550, Build Order M5b2 step 3 focus 14191-14238)
Task: M5b2 Party routing, first review. This report covers one lens: the group handoff, the party record and HarborRegistry.
Scope: MEDIUM (lens-limited). Four scripts read in full: MatchmakingService 1771, HarborRegistry 941, MatchmakingRules 288 and FriendsPort 277 (3277 lines). PlayerData was read for its handoff and close paths (lines 1088-1403: waitFor, releaseBody, release, closeAll, update, canWrite, unfreeze, beginHandoff, endHandoff, isClosing). Main was read for joinData and leave (300-395), and TeleportPort for its API shape. 14 integration points were checked. Out of scope:
- Balance and Content beyond the Party rows and the berth count;
- the live-safety greps, codes/privacy and dev parsing, beyond what the handoff touches (other lenses);
- the UI scripts, which are byte-identical.
Completeness: every in-scope script was read to its last line. Studio equals mirror 16a for all 8 scripts touched by this lens. Bytes and djb2 match (MatchmakingService 61126/363626663, HarborRegistry 29161/273744735, FriendsPort 9266/3976461167, MatchmakingRules 11169/1415009649, Balance 35194/1958914714, Content 28174/3373925408, PlayerData 57083/475043163, TeleportPort 7339/975906405). Mirror line numbers are Studio line numbers.
Play session: none (get_studio_state: Edit only). Edit was read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (remote-audit 0 {"handlers":9,"callers":9}, exploit-lint 0, content-lint 0, schema-guard 0 v2 36631f4f719c5d56, selene 0, stylua 0)
- Scripter ISSUES #1 (partyPeers' dark return is its second statement): no change needed. FriendsPort.luau:150 is `local peers: { Player } = {}`, a local table and not a read. The return at 151-153 comes before any PartyId read, Players call or engine call, so the contract ("before any PartyId read or engine call") holds as written.
- Scripter ISSUES #2 (comment lines over 100 columns): no change needed. StyLua (the formatter of record, column_width 100) does not reflow comments, F1 is clean, and earlier cycles already have over-width comments (Balance 367, 650-651, 664; Content 132, 484, 708-709).
- Scripter ISSUES #3: stale (v185 is Published). Not a code matter.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: A party record's withdraw removes the reserver's u_ without checking which harbor it names
Location: ServerScriptService.Services.MatchmakingService:345-352 (closeIfIdle) and :408-411 (startReservation); ServerScriptService.Services.HarborRegistry:507-528   (mirror: ServerScriptService/Services/MatchmakingService.luau:351, :410; HarborRegistry.luau:512)
Expected: the changelog says a reserver's u_ is removed "only while it still names the party's harbor, so a u_ from a later voyage is kept". forget enforces this (HarborRegistry 520-528).
Actual: when a party harbor is withdrawn, closeIfIdle and startReservation call `HarborRegistry.withdraw(psid, record.first)`. The cycle-15 withdraw removes `u_<first>` unconditionally (line 512). A u_ that names this harbor has already been removed conditionally by forget, so for a party this delete is redundant at best.
Here is how it happens:
1. The reserver's JoinParty hand fails, so forget runs.
2. The reserver plays here and, after FailCooldownSeconds (10 s), sails a ReserveSolo from the board. Its announce writes `u_ = <new psid>`.
3. The last other member's hand then ends without landing, for example an InitFailed final after retries or a save wait (it can take up to the 45 s watchdog).
4. closeIfIdle withdraws, and the reserver's new u_ is deleted.
Impact: for that player's friends, the new harbor is missing from the panel and the follow rows until memberJoined on arrival, or the next refresh (RefreshSeconds), writes u_ again. It heals itself. There is no data loss, no frozen member and no shared harbor withdrawn: s_ and h_ are only removed when open == 0 and nothing landed, and that is correct.
Fix: luau-scripter — add `HarborRegistry.withdrawParty`, which forgets the reserver's u_ under forget's own psid check and then removes s_ and h_. Call it from closeIfIdle and startReservation in place of withdraw. ReserveSolo keeps withdraw as it is. Architect: add it to Script Modifications at the next touch.
Current code (HarborRegistry, after forget):
```lua
function HarborRegistry.forget(userId: number, psid: string)
	if not _live or not isText(psid) then
		return
	end
	local user = getValue("forget", USER_PREFIX .. userId)
	if type(user) == "table" and user.psid == psid then
		removeValue("forget", USER_PREFIX .. userId)
	end
end
```
Replacement code (HarborRegistry, the same function followed by the new one, paste as-is):
```lua
function HarborRegistry.forget(userId: number, psid: string)
	if not _live or not isText(psid) then
		return
	end
	local user = getValue("forget", USER_PREFIX .. userId)
	if type(user) == "table" and user.psid == psid then
		removeValue("forget", USER_PREFIX .. userId)
	end
end

-- [cycle 16, M5b2] A party harbor no member reached: the reserver's u_ only while it still names
-- this harbor (forget), then s_ and h_, so a u_ from the reserver's later voyage is kept.
function HarborRegistry.withdrawParty(psid: string, userId: number)
	if not _live or not isText(psid) then
		return
	end
	HarborRegistry.forget(userId, psid)
	removeValue("withdraw", SERVER_PREFIX .. psid)
	removeValue("withdraw", HARBOR_PREFIX .. psid)
end
```
Current code (MatchmakingService 350-351):
```lua
	record.state = PARTY.Failed
	task.spawn(HarborRegistry.withdraw, psid, record.first)
```
Replacement code:
```lua
	record.state = PARTY.Failed
	task.spawn(HarborRegistry.withdrawParty, psid, record.first)
```
Current code (MatchmakingService 409-411):
```lua
		if psid ~= nil and not record.landed then
			task.spawn(HarborRegistry.withdraw, psid, record.first) -- no hand sends before Ready
		end
```
Replacement code:
```lua
		if psid ~= nil and not record.landed then
			task.spawn(HarborRegistry.withdrawParty, psid, record.first) -- no hand sends before Ready
		end
```

KID SAFETY:
- Paid grants: no purchases in the place. The mirror grep for ProcessReceipt and PurchaseFinished finds nothing, and the party path makes no PlayerData.update call and grants nothing.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable (no paid random items, no trading).
- Free text between players: none. TextBox count in Studio is 0, and party data never reaches a client or an attribute.
- Client-supplied amount/reward/position/outcome: none. No remote was added or changed. Party facts come from Player.PartyId on the server and from SocialService via FriendsPort; the client supplies none of them.

VERIFIED CORRECT:
- Security:
  - The three handlers are byte-identical, each running the rate limit and then the dark check (MatchmakingService 1455-1483).
  - onJoin's first statement is still `if not _live then return false end` (1105-1107), before the pcall(decideJoin).
  - NextJoinFacts "party" is reached only through dev(), which errors outside Studio (1737).
- Data / the group handoff, case by case:
  - **A member's final InitFailed.** onFailed reaches only that player's own hand (_hand[player]) and calls finish(why = TeleportResult name). That name is never "Timeout", so partyHandDone gets landed = false (487). The member unclaims only its own berth (479-480); `finish` never withdraws a JoinParty harbor, and the 481 branch is for ReserveSolo only. endHandoff unfreezes the member without a write (PlayerData 1396). Members whose sends landed have already gone through clear with hand.sent, so landed = true and closeIfIdle returns (347). If this member is the reserver, forget runs only when psid is set (365-368).
  - **BindToClose mid-group.** closeAll sets `_closing` synchronously (PlayerData 1152). attempt checks isClosing before cargo and before any send (551-554), and a delayed retry runs attempt again, so it is covered. runVoyage also checks after beginHandoff (625). If beginHandoff is mid-save when release starts, it returns "left" (1359-1361). Members already sent are released with their frozen snapshot, because update and canWrite refuse while handoff is set (1191, 1312).
  - **A crash between steps.** There is no new store write. beginHandoff's write keeps the lock, and the destination takes over after LockWaitSeconds (25). Registry keys expire with FreshSeconds and ClaimSeconds.
  - **A leave mid-gather.** Both gathers re-check Parent (997, 1014). onJoin marks _decided only while `player.Parent == Players` (1109-1111). clear clears _decided and _joinWritable (1578-1579). Main calls onJoin only after its own Parent check (Main 312).
  - **A leave mid-hand.** clear runs partyHandDone(record, uid, hand.sent) and then `_hand[player] = nil` (1574-1577), with no yield in between (closeIfIdle and forget are task.spawn'd and have no re-entry). Every later step of runVoyage stops on `_hand[player] ~= hand`, a late claim goes through releaseStale (697-699), and clear neither unclaims nor calls endHandoff.
  - **The rejoin loop.** The party rows come after the five final reasons (Rules 160-174). The away row needs graduated ~= true (Rules 200). departed hides the record (790-792). A departed member that reaches ReserveParty while the live record exists is re-routed on `table.clone(facts)` with partyId "" (1042-1050), and route is pure. The newRecord at 1069 can therefore never replace a live record.
  - **The dupe argument.** The member is frozen from beginHandoff until departure or endHandoff. The cargo re-check runs with no yield before each send (555-558). The party path makes no PlayerData.update call.
- Data / the confirm bullets:
  - `open` is +1 only at hand creation, synchronously inside the task.spawn of runVoyage (598, after the early return at 580). It is −1 exactly once: finish returns unless `_hand[player] == hand` (474), and clear nils the hand right after its decrement. The value is clamped with math.max.
  - closeIfIdle withdraws only a record that is Ready, has open == 0, has not landed and has a psid (347).
  - startReservation withdraws only after a throw before Ready and with landed false (404-411). Hands wait while the record is Reserving (680), so nothing has been sent.
  - Landed and departed are set only for a sent hand that ended by clear or by Timeout (358-362, 487, 1575).
  - forget runs only for the reserver that did not land: in partyHandDone when psid is set (363-368), and after the announce when firstFailed is set (390-392), which covers an end during the announce's yields. It removes the key only while u_.psid == psid (HarborRegistry 524-527).
  - listed is announce's return value (389). An unlisted harbor skips the claim and sails (694-706).
  - The ReserveParty branch spawns runVoyage (1070) before startReservation (1075).
  - From localPartyFacts (1018) to newRecord, the order insert (1064) or the spawn there is no yield. That stretch contains route, trace/print, FireClient, liveRecord, table.clone and graduatedOf/PlayerData.get.
  - onJoin wraps decideJoin in a pcall, marks _decided and re-raises with `error(result, 0)` (1108-1114).
  - _joinWritable is decideJoin's first statement (941). The poll waits only while a peer is undecided, has no hand and has a nil _joinWritable (852-858).
  - A record past its time stays joinable only while a hand is open (337, 425), and a hand keeps its own reference.
- Data / HarborRegistry:
  - announce computes its extras before the transform (472-480), capped at cap() − 1 with the reserver skipped. order[] is also de-duplicated in newRecord (429-434).
  - The h_ transform is pure: it uses now(), liveClaims and validHarbor, with no yield and no Instance, and one expiresAt for all claims (494-498).
  - A pre-claimed member re-claims fine, because claimTransform counts only the other claims (388-394).
  - forget and announce return before any adapter call while dark (467, 521).
  - Every adapter call is `pcall(map.X, map, …)` inside call()'s bounded retry and bucket (249-290).
- Memory and lifecycle:
  - _decided and _joinWritable are cleared in clear.
  - _parties is swept in newRecord and liveRecord.
  - _partyCache is swept on each partyAway call.
  - _gradConn is unchanged. No new connections.
- Cross-system:
  - The TeleportPort.reserve and teleport signatures match their use (TeleportPort 129, 182).
  - Balance.Party.RecordSeconds (60) and Balance.World.HarborBerthOrder are used. Content row PartyHarborFull is sent through MESSAGE.PartyHarborFull (132, 703, 1060).
  - Route.ReserveParty is reached only when needsPartyFacts is true, so `here` is set.
- Conventions:
  - --!strict on line 1 of all four files.
  - task.* only.
  - Names and fixed values are in the frozen PARTY and VOYAGE tables; tunables are in Balance.Party.
- Not confirmed (static read only; these are for the Game Master's sessions and M5g L9):
  - two real hands open in one record, with forget while another member's hand is open;
  - attempt's isClosing branch under a real BindToClose;
  - a reservation that throws (startReservation's withdraw);
  - the real arrival stagger landing two members on one code.

  A narrower relative of #1, accepted as LOW in the design: announce writes the reserver's u_ unconditionally. If a reservation outlasts the reserver's 10 s fail cooldown and the reserver starts a newer voyage in that time, the announce overwrites the newer u_ and the after-announce forget then removes it. This also heals on arrival or refresh. The way to see it: session PA with a scripted slow reserve, then a ReserveSolo from the board within the window, then `Registry member:<id>`.

WAITING ON AIDEN:
- None

FIX ORDER: #1 at the scripter's next touch of HarborRegistry/MatchmakingService. It is LOW and does not block.

VERDICT: PASS