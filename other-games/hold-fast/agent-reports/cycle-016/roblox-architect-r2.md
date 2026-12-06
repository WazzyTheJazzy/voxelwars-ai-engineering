=== CYCLE 16 PATCHES R2 ===

### M1 — Header: the cycle-15 party sentence is history
<<<<<<< FIND
Party routing moves to a new slice, M5b2, because it needs two real players in one server. The schema does not change. Every decision is in the changelog under "Cycle 15 (M5b Harbors and friends, TYPE B)".
=======
Party routing moved to a new slice, M5b2 (built in cycle 16, above), because it needs two real players in one server. The schema does not change. Every decision is in the changelog under "Cycle 15 (M5b Harbors and friends, TYPE B)".
>>>>>>> REPLACE

### M2 — Header: the V-regression range includes V11b
<<<<<<< FIND
session R and a V-regression (cycle 15's V4 and V9-V14);
=======
session R and a V-regression (cycle 15's V4, V9-V11, V11b and V12-V14);
>>>>>>> REPLACE

### M3 — Changelog: paths that Studio cannot reach or that are not drilled
<<<<<<< FIND
- the members-here branches of localPartyFacts and its loading poll (partyPeers is empty under the fake).
=======
- the members-here branches of localPartyFacts and its loading poll, with the `_joinWritable` guard (partyPeers is empty under the fake);
- a reservation that throws (startReservation withdraws what it announced);
- a departed member who is not graduated (ReserveSolo/Ungraduated, never a second record beside the live one). This one is reachable but not drilled: it would need a second ungraduated Rejoin inside PA5's 60 s, and that would shift every later counter.
>>>>>>> REPLACE

### M4 — Changelog: only a writable join counts as joining
<<<<<<< FIND
- A peer whose profile is still not loaded at the deadline is not counted.
=======
- A peer counts as joining only once its own join decision has begun on a writable load (New or Loaded). MatchmakingService's `_joinWritable` records this before that decision's first yield, so PlayerData stays byte-identical. Two kinds of peer are not counted:
  - a peer still loading at the deadline;
  - a peer whose load Failed or was Newer. A Failed load resolves on defaults, so its graduation is unknown, and such a peer Stays with NotSaving.
>>>>>>> REPLACE

### M5 — Changelog: forget is conditional
<<<<<<< FIND
loses its u_ key (`HarborRegistry.forget`).
=======
loses its u_ key (`HarborRegistry.forget`). forget removes the key only while it still names the party's harbor, so a u_ from a later voyage is kept.
>>>>>>> REPLACE

### M6 — Changelog: what happens when a berth claim is refused at the hand
<<<<<<< FIND
- **A member past the berths keeps M5b's default** (graduated: Stay; otherwise its own harbor), plus the toast. It is never left alone on an open-sea server as a new player.
=======
- **A member past the berths keeps M5b's default** (graduated: Stay; otherwise its own harbor), plus the toast. At the decision, it is never left alone on an open-sea server as a new player.
  - A berth claim can also be refused later, at the hand. Either a late member with no pre-claim lost its berth to an outsider, or the registry errored.
  - That claim ends like any refused claim: the member stays here, unfrozen, with the PartyHarborFull toast and the fail cooldown, as M5b's FriendHarborGone stays.
  - For a member who is not graduated, that means the open sea until it sails home from the board (Risk Areas).
>>>>>>> REPLACE

### M7 — Changelog: a departed member never opens a second record
<<<<<<< FIND
For the same reason, a member who already sailed from this server's record never routes into that record again.
=======
For the same reason, a member who already sailed from this server's record never routes into that record again. It also never opens a second record beside it: a member who is not graduated gets M5b's own harbor (ReserveSolo/Ungraduated).
>>>>>>> REPLACE

### M8 — Changelog: what PA2 proves
<<<<<<< FIND
so the harbor stays listed (PA2).
=======
so the harbor stays listed. PA2 proves the landed guard on a landed flag that the drill seeds; PA5 and PA9 prove the real landed paths.
>>>>>>> REPLACE

### M9 — Changelog proof: V-regression range
<<<<<<< FIND
session R; and the V-regression (cycle 15's V4 and V9-V14);
=======
session R; and the V-regression (cycle 15's V4, V9-V11, V11b and V12-V14);
>>>>>>> REPLACE

### M10 — Scripts Detail: route's outcomes now include ReserveParty
<<<<<<< FIND
returns (`Stay` | `ReserveSolo` | `JoinHarbor`, reason). The table is under Script Modifications, "Cycle 15", MatchmakingRules. Its rows, in order:
=======
returns (`Stay` | `ReserveSolo` | `JoinHarbor` | [cycle 16] `ReserveParty`, reason). The M5b table is under Script Modifications, "Cycle 15", MatchmakingRules, and the party rows are under "Cycle 16". The M5b rows, in order:
>>>>>>> REPLACE

### M11 — Local headroom: one more top-level local
<<<<<<< FIND
MatchmakingService: +132 → about +116. There are 16 new top-level locals: `PARTY`, `_parties`, `_decided`, `liveRecord`,
=======
MatchmakingService: +132 → about +115. There are 17 new top-level locals: `PARTY`, `_parties`, `_decided`, `_joinWritable`, `liveRecord`,
>>>>>>> REPLACE

### M12 — Line estimate
<<<<<<< FIND
grows to about 1,500 lines.
=======
grows to about 1,770 lines. Mirror 15c has 1,195. Round 1's edits measured 1,745 on a StyLua-formatted scratch copy, and R2 adds about 25.
>>>>>>> REPLACE

### M13 — HarborRegistry.forget removes u_ only while it names the record's harbor
<<<<<<< FIND
-- [cycle 16, M5b2] A party's reserver whose own voyage did not land: its announce-time u_ goes, so no
-- friend is shown a harbor that player is not in. The harbor's other keys stay.
function HarborRegistry.forget(userId: number)
	if not _live then
		return
	end
	removeValue("forget", USER_PREFIX .. userId)
end
=======
-- [cycle 16, M5b2] A party's reserver whose own voyage did not land: its announce-time u_ goes, so no
-- friend is shown a harbor that player is not in. Only while it still names that harbor: a later
-- voyage's u_ stays. The harbor's other keys stay.
function HarborRegistry.forget(userId: number, psid: string)
	if not _live or not isText(psid) then
		return
	end
	local user = getValue("forget", USER_PREFIX .. userId)
	if type(user) == "table" and user.psid == psid then
		removeValue("forget", USER_PREFIX .. userId)
	end
end
>>>>>>> REPLACE

### M14 — PARTY: M5b's ReserveSolo reason
<<<<<<< FIND
	FullReason = "PartyFull",
=======
	FullReason = "PartyFull",
	SoloReason = "Ungraduated", -- M5b's ReserveSolo reason (a member who sailed from the live record)
>>>>>>> REPLACE

### M15 — State: _joinWritable
<<<<<<< FIND
local _decided: { [Player]: boolean } = {} -- [cycle 16] onJoin has decided this player's route
=======
local _decided: { [Player]: boolean } = {} -- [cycle 16] onJoin has decided this player's route
local _joinWritable: { [Player]: boolean } = {} -- [cycle 16] this join's load was New or Loaded (set before decideJoin's first yield)
>>>>>>> REPLACE

### M16 — partyHandDone: conditional forget
<<<<<<< FIND
		if record.psid ~= nil then
			task.spawn(HarborRegistry.forget, userId)
		end
=======
		local psid = record.psid
		if psid ~= nil then
			task.spawn(HarborRegistry.forget, userId, psid)
		end
>>>>>>> REPLACE

### M17 — reserveParty: conditional forget
<<<<<<< FIND
task.spawn(HarborRegistry.forget, record.first) -- announce wrote its u_ after the hand ended
=======
task.spawn(HarborRegistry.forget, record.first, psid) -- announce wrote its u_ after the hand ended
>>>>>>> REPLACE

### M18 — startReservation: a throw before Ready withdraws what was announced
<<<<<<< FIND
		if not ok then
			record.state = PARTY.Failed
			warn("MatchmakingService: the party reservation failed: " .. tostring(err))
		end
=======
		if ok then
			return
		end
		warn("MatchmakingService: the party reservation failed: " .. tostring(err))
		if record.state == PARTY.Ready then
			return -- the throw came after Ready: the hands go on, and closeIfIdle still closes it
		end
		record.state = PARTY.Failed
		local psid = record.psid
		if psid ~= nil and not record.landed then
			task.spawn(HarborRegistry.withdraw, psid, record.first) -- no hand sends before Ready
		end
>>>>>>> REPLACE

### M19 — localPartyFacts comment
<<<<<<< FIND
-- already sailed from it), the loaded members here still joining (each one's graduation; a member
-- whose profile is not loaded is not counted: it decides on its own arrival) and the members here
=======
-- already sailed from it), the members here still joining whose own decision began on a writable
-- load (each one's graduation; any other is not counted: it decides on its own arrival, or Stays
-- unsaved) and the members here
>>>>>>> REPLACE

### M20 — localPartyFacts: count only writable joins
<<<<<<< FIND
elseif PlayerData.get(peer) ~= nil then
=======
elseif _joinWritable[peer] == true then
>>>>>>> REPLACE

### M21 — gatherPartyFacts comment
<<<<<<< FIND
-- absent): while a party member here is still loading, a poll until each has a profile (so its
=======
-- absent): while a party member here has not begun its own decision, a poll until each has (so its
>>>>>>> REPLACE

### M22 — gatherPartyFacts poll
<<<<<<< FIND
if undecided and PlayerData.get(peer) == nil then
=======
if undecided and _joinWritable[peer] == nil then
>>>>>>> REPLACE

### M23 — decideJoin: set _joinWritable first
<<<<<<< FIND
	publishGraduated(player)
	local previous = _gradConn[player]
=======
	-- [cycle 16] First, before any yield: party peers count this join as joining only when writable.
	_joinWritable[player] = loadOutcome == VOYAGE.OutcomeNew
		or loadOutcome == VOYAGE.OutcomeLoaded
	publishGraduated(player)
	local previous = _gradConn[player]
>>>>>>> REPLACE

### M24 — decideJoin: a departed member never replaces the live record
<<<<<<< FIND
			found.rank
		)
	end
=======
			found.rank
		)
	end
	if outcome == MatchmakingRules.Route.ReserveParty and liveRecord(partyId) ~= nil then
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default instead, a harbor of its own. No yield.
		outcome, why = MatchmakingRules.Route.ReserveSolo, PARTY.SoloReason
	end
>>>>>>> REPLACE

### M25 — decideJoin note
<<<<<<< FIND
A FollowFriend or FollowHarbor outcome reaches the same branches
=======
A member who sailed from the live record and is not graduated is turned to ReserveSolo/Ungraduated before the Join line, so the record its party uses is never replaced. A FollowFriend or FollowHarbor outcome reaches the same branches
>>>>>>> REPLACE

### M26 — clear: drop _joinWritable
<<<<<<< FIND
	_decided[player] = nil
=======
	_decided[player] = nil
	_joinWritable[player] = nil
>>>>>>> REPLACE

### M27 — Terms: Rejoin answers busy during a join-time voyage
<<<<<<< FIND
`ServerStorage.DevHooks:Invoke("Rejoin", "<name>", <seed>)`. Expect `started`.
=======
`ServerStorage.DevHooks:Invoke("Rejoin", "<name>", <seed>)`. Expect `started`. A Rejoin while a join-time voyage is frozen (DataState "Loading") answers `busy`. Only PA5 needs such a Rejoin, and it uses its own chunk.
>>>>>>> REPLACE

### M28 — X1 legend
<<<<<<< FIND
       - 1-5: junk party ids;
=======
       - 1-4: junk party ids (nil, "", 65 characters, a number); 5: the 64-character boundary (valid);
>>>>>>> REPLACE

### M29 — Reviewer: startReservation's withdraw
<<<<<<< FIND
closeIfIdle withdraws only a Ready record with no open hand and nothing landed;
=======
closeIfIdle withdraws only a Ready record with no open hand and nothing landed. startReservation withdraws only a record that threw before Ready (nothing was sent);
>>>>>>> REPLACE

### M30 — Reviewer: the departed override
<<<<<<< FIND
       - a departed member's localPartyFacts sees no record (the no-loop rule for the record row);
=======
       - a departed member's localPartyFacts sees no record (the no-loop rule for the record row);
       - a departed member who is not graduated is turned to ReserveSolo/Ungraduated before the Join line, so `_parties[partyId]` is never replaced while its live record is in use;
>>>>>>> REPLACE

### M31 — Reviewer: conditional forget
<<<<<<< FIND
(covering an end during the announce's yields);
=======
(covering an end during the announce's yields). forget removes u_ only while it names the record's psid;
>>>>>>> REPLACE

### M32 — Reviewer: who counts as joining
<<<<<<< FIND
       - Only loaded peers count as joining.
=======
       - Only peers whose own decideJoin began on a New or Loaded load count as joining. `_joinWritable` is set before decideJoin's first yield and cleared in clear.
         - A peer still loading, Failed or Newer is never counted.
         - The poll waits only while a peer has not begun its decision.
>>>>>>> REPLACE

### M33 — PA1: what the post-end reads prove
<<<<<<< FIND
nothing landed, so the record withdrew its harbor;
=======
nothing landed, so the record withdrew its harbor. withdraw also removes u_<first>, so this read cannot tell forget from withdraw. forget alone is proven only by the reviewer's walk and L9;
>>>>>>> REPLACE

### M34 — PA2 heading
<<<<<<< FIND
**PA2, a member's failure keeps a harbor others reached:**
=======
**PA2, a member's failure never withdraws a landed record, and gives back only its own berth** (devSeedRecord seeds the landed flag; the real landed paths are PA5 and PA9):
>>>>>>> REPLACE

### M35 — PA5: lift the Loading guard for the second Rejoin
<<<<<<< FIND
         - Then Rejoin with G → `started`. Within 5 s:
=======
         - Then run this one Server chunk.
           - DevHooks Rejoin answers `busy` while DataState is "Loading", and DataState stays "Loading" for every join-time voyage, because finishJoin (markReady) has not run.
           - The load itself has finished, so setting the attribute only lifts that guard. The Rejoin's own load sets "Loading" again, and Main and PlayerData stay byte-identical.
           - The client's DataState edge to Ready sends one Harbor_FriendHint. PA5 reads no friendCalls.
           ```lua
           local name = "<name>"
           local today = math.floor(os.time() / 86400)
           local G = string.format('{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":%d,"loginStreak":1,"dailyClaims":{"Streak":%d,"Chart":%d},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}', today, today, today)
           game:GetService("Players")[name]:SetAttribute("DataState", "Ready")
           return game:GetService("ServerStorage").DevHooks:Invoke("Rejoin", name, G)
           ```
         - Expect `started`. Within 5 s:
>>>>>>> REPLACE

### M36 — PA5b miss rule: restart the session
<<<<<<< FIND
         - A read ending `party=-` means more than 60 s had passed since PA5's first Rejoin. The drill proved nothing: run PA5 and PA5b again with fresh party ids. `harbor=local` together with `route=JoinHarbor/PartyHarbor` is a HIGH (the loop).
=======
         - A read ending `party=-` means more than 60 s had passed since PA5's first Rejoin, so the drill proved nothing. Stop play, confirm Edit, and run session PA again from PA0. A new session resets the fake's counters and the Memory registry, so every later psid, fake n and partyCalls stay as written. Keep PA5 → PA5b within 60 s. `harbor=local` together with `route=JoinHarbor/PartyHarbor` is a HIGH (the loop).
>>>>>>> REPLACE

### M37 — PA9: t0 from the hand's start
<<<<<<< FIND
then NextJoinFacts Q9 → `set`, then Rejoin with P0 → `started`. Note t0 = os.clock() on the Server.
=======
then NextJoinFacts Q9 → `set`, then Rejoin with P0 → `started`. Then, at once, run this Server chunk:
           - it polls the Voyage read every 0.25 s, for at most 6 s;
           - at the first read with `busy=true` (the hand and its watchdog have begun), it notes t0 = os.clock();
           - it waits 3 s and returns t0 with a fresh Voyage read. That returned read is the read below.

           Note t0. `no hand` is a HIGH.
           ```lua
           local hooks = game:GetService("ServerStorage").DevHooks
           local start = os.clock()
           while os.clock() - start < 6 do
           	if string.find(hooks:Invoke("Voyage", "<name>"), "busy=true", 1, true) then
           		local t0 = os.clock()
           		task.wait(3)
           		return string.format("t0=%.2f %s", t0, hooks:Invoke("Voyage", "<name>"))
           	end
           	task.wait(0.25)
           end
           return "no hand"
           ```
>>>>>>> REPLACE

### M38 — PA9: the wait bound
<<<<<<< FIND
Wait until os.clock() − t0 ≥ 47, in Server waits of at most 10 s each.
=======
Wait until os.clock() − t0 ≥ 48, in Server waits of at most 10 s each.
           - The hand began at most 0.25 s before t0, and the watchdog ticks at `Voyage.CheckHz` (4), so the Timeout has fired by t0 + 45.5.
           - The reads below must still land before t0 + 58. That holds: the announce follows the hand's start, so u_ and the pre-claim live until at least t0 + 59.75.
>>>>>>> REPLACE

### M39 — PA11: no friendCalls baseline
<<<<<<< FIND
- Note the read's friendCalls as <f>. NextJoinFacts Q11 → `set`, then Rejoin with P0 → `started`.
=======
- NextJoinFacts Q11 → `set`, then Rejoin with P0 → `started`.
>>>>>>> REPLACE

### M40 — PA11: friendCalls is not checked
<<<<<<< FIND
the read shows `handoff= busy=false fake=n=8 friendCalls=<f+1>` and ends `partyCalls=8 party=-`;
=======
the read shows `handoff= busy=false fake=n=8` and ends `partyCalls=8 party=-`.
             - `route=Stay/FollowFriend` needs followFriend == true, so it proves the follow gather's isFriend.
             - friendCalls is not checked: the client's join hint at DataState Ready also verifies its five synthetic ids (about +5);
>>>>>>> REPLACE

### M41 — PA12: name the attributes
<<<<<<< FIND
has no line containing `FAKE-` (no code) and no error. Stop; confirm Edit; clear the attributes.
=======
has no line containing `FAKE-` (no code) and no error. Stop; confirm Edit; clear DevServerMode, DevRouteOnJoin, DevFriendsJson and DevSeedJson.
>>>>>>> REPLACE

### M42 — V-regression range (session text)
<<<<<<< FIND
run V4 and V9-V14 as written.
=======
run V4, V9-V11, V11b and V12-V14 as written (V12's fake=n=7 counts V11b's attempt).
>>>>>>> REPLACE

### M43 — Playtester Test 1: helpers installed
<<<<<<< FIND
- **Test 1:** 45 scripts; the 6 changed ones keep `--!strict` and substance.
=======
- **Test 1:** 45 scripts, not counting `ServerStorage.AgentHelpers` (installed since step 4, 2 modules; 47 with them). The 6 changed ones keep `--!strict` and substance.
>>>>>>> REPLACE

### M44 — Buglist range (#52 is FIXED)
<<<<<<< FIND
M5b2 folds in no bug, and #46-#59 stay open with their owners.
=======
M5b2 folds in no bug, and #46-#51 and #53-#59 stay open with their owners.
>>>>>>> REPLACE

### M45 — decisions.md: departed rule
<<<<<<< FIND
       - A member who sailed from a record is never routed back into it (no loop).
=======
       - A member who sailed from a record is never routed back into it (no loop), and never opens a second record beside it. A member who is not graduated gets its own harbor instead.
>>>>>>> REPLACE

### M46 — decisions.md: who counts as joining
<<<<<<< FIND
A peer not loaded at the decision is not counted, and decides on its own arrival.
=======
A peer counts as joining only once its own decision began on a writable load. A peer still loading, Failed or Newer is not counted; it decides on its own arrival.
>>>>>>> REPLACE

### M47 — #35: append to its ask
<<<<<<< FIND
       - annotate #35's note: 
=======
       - append to #35's `ask`, after its existing "(Game Master note: …)": 
>>>>>>> REPLACE

### M48 — Walkthrough header: V-regression range
<<<<<<< FIND
- session D (with D4), session PA (PA0-PA12), session R and the V-regression (V4, V9-V14);
=======
- session D (with D4), session PA (PA0-PA12), session R and the V-regression (V4, V9-V11, V11b and V12-V14);
>>>>>>> REPLACE

### M49 — Walkthrough header: the cycle's goal and proof
<<<<<<< FIND
- mirror-gate PASS, with PlayerSchema, PlayerData, Main and TeleportPort byte-identical.
=======
- mirror-gate PASS, with PlayerSchema, PlayerData, Main and TeleportPort byte-identical.

The cycle's goal and proof are call P's. Within 5 s of its step-4 Rejoin, both of these hold:
- `Players.<name>` has `Handoff == "Sailing"`;
- the Voyage read contains `last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed` and ends `party=ready,1,true`.
>>>>>>> REPLACE

### M50 — Call P proof: substrings that the read prints
<<<<<<< FIND
- the Voyage read contains `handoff=Sailing busy=true voyages=1 fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed` and ends with `party=ready,1,true`.
=======
- the Voyage read contains `handoff=Sailing busy=true voyages=1` and `fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed`, and ends with `party=ready,1,true`.
>>>>>>> REPLACE

### M51 — Call P step 2: split substrings
<<<<<<< FIND
`handoff= busy=false voyages=0 fake=n=0` and ends `party=ready,0,true`
=======
`handoff= busy=false voyages=0` and `fake=n=0`, and ends `party=ready,0,true`
>>>>>>> REPLACE

### M52 — Call P step 4: 5 s, as the proof
<<<<<<< FIND
   - Within 2 s: `Handoff == "Sailing"`, and the UI read shows `curtain=true`.
   - Within 5 s: the proof read.
=======
   - Within 5 s: `Handoff == "Sailing"`, the UI read shows `curtain=true`, and the proof read holds.
>>>>>>> REPLACE

### M53 — L9a: ok can be false
<<<<<<< FIND
ok=<true|-> here=<0|1> playing=0 harbor=- rank=0`, with `route=ReserveParty/Party`;
=======
ok=<true|false|-> here=<0|1> playing=0 harbor=- rank=0`, with `route=ReserveParty/Party` (ok=- when A decided first, because A is graduated);
>>>>>>> REPLACE

### M54 — L9 FAIL: no Party line in that case
<<<<<<< FIND
    - `route=ReserveSolo/Ungraduated` for B: the party facts were missing (record the Party line's ok=).
=======
    - `route=ReserveSolo/Ungraduated` for B: B's party id was not read (no `[HF-M5] Party u=<B>` line appears then; record that).
>>>>>>> REPLACE

### M55 — L9b/L9c after 9b
<<<<<<< FIND
- **L9b A party member already in a harbor.**
=======
- **If 9b ran** (no party harbor):
  - L9b and L9c are "not run (9b)". Record "proven in Studio: PA4 and X1 rows 20-22 (L9b); PA5b and X1 row 23 (L9c)".
  - Optionally, both leave the game and launch again together from the Party, to try for 9a once more. 9a needs both joins to overlap.
- **L9b A party member already in a harbor.**
>>>>>>> REPLACE

### M56 — L11: leave the party first
<<<<<<< FIND
  - B plays the place from its page, not following.
=======
  - First, A and B leave the L9 Party in the Roblox app (a party changes B's join route).
  - B plays the place from its page, not following.
>>>>>>> REPLACE

### M57 — L11: drop the late instruction
<<<<<<< FIND
 A and B are not in a party here: after L9, leave the party in the app first.
=======
>>>>>>> REPLACE

### M58 — Risk Areas: the not-reachable list
<<<<<<< FIND
attempt's isClosing branch, and the members-here branches of localPartyFacts and its loading poll. The reviewer's case walk covers them.
=======
attempt's isClosing branch, the members-here branches of localPartyFacts and its loading poll (with the `_joinWritable` guard), a reservation that throws, and a departed member who is not graduated (ReserveSolo/Ungraduated beside the live record). The reviewer's case walk covers them.
>>>>>>> REPLACE

### M59 — Risk Areas: a failed-load peer is no longer counted
<<<<<<< FIND
- **LOW [cycle 16]: a party peer whose load failed looks ungraduated.** A failed load resolves on defaults (PlayerData stays byte-identical). So a graduated decider can be sent into a harbor while that peer stays behind with NotSaving. It is rare (a store failure at join), and the decider can sail out from the board.
=======
- **LOW [cycle 16]: a party peer whose load failed or was Newer.** A Failed load resolves on defaults, so its graduation is unknown.
  - Such a peer is never counted as joining: `_joinWritable` counts only a decision begun on a New or Loaded load, and PlayerData stays byte-identical.
  - The loading poll waits until its decision has begun. The peer then Stays (NotSaving) and counts as playing, so a graduated decider gets Stay/PartyHere instead of an unrequested harbor.
>>>>>>> REPLACE

### M60 — Risk Areas: what a refused claim does
<<<<<<< FIND
- **LOW [cycle 16]: a peer still loading when an ungraduated member reserves has no pre-claim.** It joins the record by row 6 with its own claim when it decides, so an outsider's claim could take its berth first. It then keeps its own route, with the PartyHarborFull toast.
=======
- **LOW [cycle 16]: a peer still loading when an ungraduated member reserves has no pre-claim.** It joins the record by row 6 and makes its own claim when it decides, so an outsider's claim can take its berth first.
  - Its claim is then refused (finish, TAG.Claim). It stays on this server, unfrozen, with the PartyHarborFull toast and the fail cooldown, exactly as a refused follow claim does (PA8 shows this for a graduated player).
  - A registry error at the claim ends the same way, with the same toast.
  - For a member who is not graduated, that means the open sea until it sails home from the board.
  - Accepted while the open sea is dark. M5g L9 records it if seen.
>>>>>>> REPLACE

### M61 — Risk Areas: a late withdraw drops a newer u_
<<<<<<< FIND
- **LOW [cycle 16]: one PrivateServerId on several instances**
=======
- **LOW [cycle 16]: a record's late withdraw can drop the reserver's newer u_.**
  - withdraw (cycle 15's code, shared with ReserveSolo, unchanged) removes u_<first> along with the harbor's keys.
  - It runs only when the record's last hand ends, which can be up to the 45 s watchdog later. By then a reserver whose own voyage failed may have sailed again (after FailCooldownSeconds) with a fresh u_.
  - Friends' panels then miss that player until its new harbor's next refresh (within `Harbors.RefreshSeconds`).
  - There is no data risk. forget itself removes u_ only while u_ still names the record's harbor.
- **LOW [cycle 16]: one PrivateServerId on several instances**
>>>>>>> REPLACE

### M62 — Aiden note: the live script's steps
<<<<<<< FIND
steps L0-L13 (with L4b). The reads are:
=======
steps L0-L13 (with L4b; cycle 16 wrote L9 as 9a/9b and added L9b-L9d). The reads are:
>>>>>>> REPLACE

=== DECISION SUMMARY R2 ===
I have no Studio access. I checked these reads in the mirror myself:
- Main.server.luau 505-520 (Rejoin `busy` on Loading) and 422-457 (`_devBusy` is cleared when devRejoin returns);
- PlayerData.luau 862-916 (resolveFailed, then the yielding bestEffortUnlock), 949, 971 and 1247 (get returns a profile only once the session is RESOLVED);
- CrewController 651-656 (sendHint on the edge to Ready);
- MatchmakingService 1114-1134 (devVoyage format; busy = `_hand ~= nil`);
- Balance 664-668 (Voyage.CheckHz 4, HandoffTimeoutSeconds 45);
- buglist.md (#52 is under FIXED).

I took the line counts from the verifiers' measurements.

1. FOLD (M12): about 1,770 lines (the measured 1,745 plus about 25 lines from R2).
2. FOLD (M4, M11, M15, M19-M23, M26, M32, M46, M59): `_joinWritable` as proposed.
   - The resolve-then-yield window is real (PlayerData 863-864 and 912-915).
   - A Newer peer is now also excluded. That is correct, because it Stays with NotSaving and never follows.
   - Risk entry 17339 is rewritten: the fix retires its scenario.
   - Headroom is about +115, and the compile check's +110 still fits.
3. FOLD (M6, M60): option (a), the doc fix.
4. FOLD, modified (M18, M29): the throw handler withdraws only before Ready and when nothing landed.
   - It leaves a Ready record's state alone, so the hands already past the wait are not failed by a throw in closeIfIdle.
5. FOLD, modified (M14, M24, M25, M30, M3, M7, M45): the override sits before the Join trace and sets why = "Ungraduated".
   - The Join line then honestly reads ReserveSolo/Ungraduated, instead of printing ReserveParty/Party for a ReserveSolo voyage.
   - It adds no yield.
   - PA5b is unaffected, because it uses G, which is graduated.
6. FOLD, partial (M13, M16, M17, M5, M31, M61): forget becomes conditional on the psid it names.
   - REJECT changing withdraw: it is cycle-15 code shared with ReserveSolo, and the miss is transient. It is accepted as LOW under Risk Areas instead.
7. FOLD (M33, M34, M8).
8. FOLD (M35, M27): the mirror confirms Rejoin answers `busy` on Loading. The chunk's G matches the Terms' G byte for byte, and Main stays byte-identical.
9. FOLD (M39, M40): confirmed. Every Rejoin that ends at Ready sends the five-id hint.
10. FOLD (M50, M51): confirmed by the devVoyage format (list= and hints= sit between voyages= and fake=).
11. FOLD (M36): restarting from PA0 keeps every counter as written. The Memory registry and the fake counters are per-session.
12. FOLD (M55): the retry advice is a neutral relaunch together, because no launch order guarantees 9a.
13. REJECT as written: ≥ 50 against the old t0 is still unsafe, because the Timeout can fire as late as t0 + 50.25 when the load and gather take 5 s. Finding 20's polled t0 replaces it (M37, M38).
14. FOLD (M53, M54).
15. FOLD (M52).
16. FOLD (M44): #52 is FIXED in buglist.md.
17. FOLD (M47).
18. FOLD (M41).
19. FOLD (M60, plus M6 for the changelog): this is the doc fix, not the code alternative, which would need a new drill row.
20. FOLD, tightened (M37, M38).
    - The poll runs every 0.25 s and waits 3 s for the send.
    - The wait is ≥ 48: the watchdog ticks at CheckHz 4, so the Timeout fires by t0 + 45.5.
    - The t0 + 58 bound holds, because the announce follows the hand's start.
21. REJECT: finding 11's session restart is simpler and keeps every expected value literal. Its point that the old text was underspecified is folded through M36.
22. FOLD (M56, M57).
23. FOLD (M10).
24. FOLD (M28): confirmed by X1 row 5 (`string.rep("a", 64)` → ReserveParty/Party).
25. FOLD (M12, merged with finding 1).
26. FOLD (M49).
27. FOLD (M43).
28. FOLD (M62).
29. FOLD (M2, M9, M42, M48): confirmed. V11b brings fake n to 4 before V12's three attempts make 7.
30. FOLD (M1).

PlayerSchema, PlayerData, Main and TeleportPort stay byte-identical. The slice stays dark: every new path is still behind onJoin's `_live` return and the dark ports.

=== WAITING ON AIDEN ===
- None (no new gate: no price, descriptor, spend, universe, Studio UI action or schema change).

PATCHES COMPLETE