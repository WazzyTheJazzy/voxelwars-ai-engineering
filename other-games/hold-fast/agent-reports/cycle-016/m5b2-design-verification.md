# Cycle 16 M5b2 design, round 1: verifier findings on the architect draft (workflow wf_6428ba77-7e3)

The architect folded these into the revised list (roblox-architect.md); its DECISION SUMMARY gives every FOLD/REJECT.

## executability: NEEDS FIXES (6)

1. [HIGH] P2 REPLACE: 'The schema baseline is v2 36631f4f719c5d56. The stage is still v158. Cycles 14 and 15 wait together on Aiden's Path B publish (#36).' -> 'The schema baseline is v2 36631f4f719c5d56. The stage is v185: cycles 14 and 15 (M5a + M5b, dark), STAGED 2026-10-06 through Aiden's Path B publish (#36, resolved), with rollback to v158.'
P8 REPLACE: 'M5b passed the quality gate in cycle 15. With M5a it is STAGE BLOCKED on Aiden's one Path B publish (#36). The current STAGED build is still v158.' -> 'M5b passed the quality gate in cycle 15. With M5a it is STAGED as v185 (2026-10-06; roblox-publisher verify IDENTICAL; #33 and #36 resolved; rollback v158).'
P21 REPLACE: 'CURRENTLY = mirror 15c (f2e5cc0; 45 scripts; staged nowhere yet, because #36 is pending).' -> 'CURRENTLY = mirror 15c (f2e5cc0; 45 scripts; STAGED as v185).'
P23 step 8 waiting_on_aiden: delete the bullet 'if #36 is still open, annotate that one Path B publish now stages cycles 14, 15 and 16.'
P23 ROLLBACK: 'git revert --no-edit d030e80..<last cycle-16 commit>. This reverts every cycle-16 commit; d030e80, cycle 15's last record, stays.' -> 'git revert --no-edit d66d2b0..<last cycle-16 commit>. This reverts every cycle-16 commit after d66d2b0, which stays (it holds the cycle-15 STAGED v185 record and cycle 16 step 1).' Also: 'since d030e80' -> 'since d66d2b0', and 'Restoring an earlier stage version in Version History' -> 'Restoring the previous stage version (v185) in Version History'.
P37: 'At step 8 the Game Master annotates three existing entries' -> 'two existing entries', and drop the bullet '#36, if still open (one publish now stages cycles 14-16).'
P7: no change.: The stage facts are out of date. Commit d66d2b0 (HEAD, after d030e80) records that cycles 14+15 are STAGED as v185 (roblox-publisher IDENTICAL; rollback v158), and that #33 and #36 are RESOLVED (state.json last_action, stats.last_stage, waiting_on_aiden #36). The patches still say: 'The stage is still v158. Cycles 14 and 15 wait together on Aiden's Path B publish (#36)' (P2); 'STAGE BLOCKED on ... (#36). The current STAGED build is still v158' (P8); 'staged nowhere yet, because #36 is pending' (P21); '#36, if still open' (P23 step 8, P37). The ROLLBACK line 'git revert --no-edit d030e80..<last cycle-16 commit>' would also revert d66d2b0, which holds the STAGED v185 record and cycle 16 step 1. 'Restoring an earlier stage version' should name v185 as the restore target.
   FIX: Treat v185 as the current stage everywhere:
- the stage is v185 (cycles 14+15, M5a+M5b, dark; STAGED 2026-10-06), and its rollback target is v158;
- #33 and #36 are resolved, so drop the '#36, if still open' annotation;
- mirror 15c is what is staged;
- the revert range starts after d66d2b0, and a stage restore goes to v185.

2. [MEDIUM] P21 Balance block: '-- one GetPartyAsync answer per party lasts this long (an error too)' -> '-- one party answer (FriendsPort.partyAway) lasts this long (an error too)'; '-- the platform's largest party: at most this many GetPartyAsync rows are read' -> '-- the platform's largest party: at most this many party rows are read'.
P21 MatchmakingRules RouteFacts: 'partyId: unknown, -- Player.PartyId: text of 1..64 characters in a party, "" otherwise' -> 'partyId: unknown, -- FriendsPort.partyIdOf: text of 1..64 characters in a party, "" otherwise'.
P21 MatchmakingService gatherPartyFacts: '-- ok is the GetPartyAsync outcome ("-" when it was not asked).' -> '-- ok is the FriendsPort.partyAway outcome ("-" when it was not asked).'
P23 step 1 grep bullet: '`SocialService`, `GetPartyAsync` and `%.PartyId` appear only in FriendsPort;' -> '`SocialService`, `GetPartyAsync` and `PartyId` appear only in FriendsPort (comments included; script_grep reads whole sources);'.: Step 1's script_grep expects `SocialService`, `GetPartyAsync` and `%.PartyId` to appear only in FriendsPort, and the reviewer repeats that grep. The patch's own code lines (trailing comments included) contradict it:
- Balance: 'CacheSeconds = 5, -- one GetPartyAsync answer per party ...' and 'MaxMembers = 6, -- ... GetPartyAsync rows are read';
- MatchmakingRules RouteFacts: 'partyId: unknown, -- Player.PartyId: text of 1..64 ...';
- MatchmakingService gatherPartyFacts comment: '-- ok is the GetPartyAsync outcome'.
script_grep cannot strip comments, so the reviewer will either raise a false finding or have to guess what 'over code lines' means.
   FIX: Keep the names SocialService, GetPartyAsync and PartyId out of every file except FriendsPort, comments included. That keeps the grep exact.

3. [MEDIUM] P27 Setup: 'It is given Q2, Q3, the Armed Rejoin chunk and the Toast recorder verbatim (Build Order "M5b2", Terms).' -> 'It is given Q2, Q3, the Armed Rejoin chunk, the Toast recorder (Build Order "M5b2", Terms) and the UI read (the Client chunk headed "VoyageUI read" in "Voyages and friends walkthrough (M5b, cycle 15)"), all verbatim.'
P23 step 7b: 'verbatim, with Q2, Q3 and the two chunks.' -> 'verbatim, with Q2, Q3, the Armed Rejoin chunk, the Toast recorder and the VoyageUI read.': Call P (the party walkthrough) uses 'the UI read' in step 3 (`curtain=false`) and step 4 (`curtain=true`). Setup lists what computer-player receives verbatim: Q2, Q3, the Armed Rejoin chunk and the Toast recorder. The UI read is not on that list. computer-player has no snippet for it and would have to guess the Client code. The snippet lives in the cycle-15 walkthrough and is labelled 'VoyageUI read', not 'UI read'.
   FIX: Add the cycle-15 VoyageUI read (Client) to the list of chunks call P receives, under the name the steps use.

4. [MEDIUM] P23 step 4 session P: rename 'P0, start and parse' -> 'PA0, start and parse', 'P1, the reserver' -> 'PA1, ...', and so on through 'P8:' -> 'PA8:'. Session label: 'session P (P0-P8)' -> 'session P (PA0-PA8)' in P8 (Proof), P26 and the DECISION SUMMARY. P35 Risk Areas: 'session P's P1 (...), P2 (...) and P5 (...)' -> 'session P's PA1 (...), PA2 (...) and PA5 (...)'. P8 Player data: 'P1, P2 and P5 prove' -> 'PA1, PA2 and PA5 prove'. P32 L9d: 'session P P3 and P4b' -> 'session P PA3 and PA4b'. Seed references stay as written ('Invoke("Rejoin", "<name>", P0)').: Session P's step names P0-P8 collide with cycle 15's seed names P, P0 and P1, which the same steps pass as seeds. For example, step 'P1, the reserver' runs `Invoke("Rejoin", "<name>", P0)`, while 'P0, start and parse' is also a step, and P1 is also a seed in cycle 15's Terms. The Game Master, the reviewer and Risk Areas all cite 'P1, P2 and P5', so the steps and the seeds cannot be told apart without guessing.
   FIX: Rename the session-P steps PA0-PA8. Keep P0/P1 for the seeds only.

5. [LOW] P21 MatchmakingService types: PartyRecord gains 'firstOut: boolean, -- the reserver's hand ended without landing'; newRecord sets 'firstOut = false,'.
partyHandDone: replace
	elseif userId == record.first and record.psid ~= nil then
		task.spawn(HarborRegistry.forget, userId)
with
	elseif userId == record.first then
		record.firstOut = true
		if record.psid ~= nil then
			task.spawn(HarborRegistry.forget, userId)
		end
reserveParty: after 'HarborRegistry.announce(psid, code, record.first, extras)' add
	if record.firstOut and not record.landed then
		task.spawn(HarborRegistry.forget, record.first)
	end
The Local headroom count is unchanged (a field, not a local).: In HarborRegistry, a party reserver can keep a stale u_ key. Suppose the reserver's JoinParty hand ends while the record is still reserving (its beginHandoff refused, it left, or it hit a Timeout before the send). partyHandDone sees record.psid == nil and skips forget. reserveParty then announces and writes u_<first>. If other members' hands are open, closeIfIdle does not withdraw, so friends are shown the reserver in a harbor it never reached for ClaimSeconds (60 s). That contradicts the changelog line 'A reserver whose own voyage did not land loses its u_ key at once'.
   FIX: Record that the reserver is out. After announce, forget its u_ if it is out and has not landed.

6. [LOW] P23 Terms, Armed Rejoin: after the chunk add 'With seed G, build G in the same chunk with `<today>` = `math.floor(os.time() / 86400)` and pass it as the third argument; the chunk still returns `armed`.'
PA0 list: 'six members' -> '`{"party":{"id":"x","members":[{"id":9000000011,"at":"joining"},{"id":9000000012,"at":"joining"},{"id":9000000013,"at":"joining"},{"id":9000000014,"at":"joining"},{"id":9000000015,"at":"joining"},{"id":9000000016,"at":"joining"}]}}`'.
PA2, PA4, PA4b and PA4c: '`VoyageFake "FailInit:GameFull"`' -> '`VoyageFake "FailInit:GameFull"` → `script n=1`'.: Three items in session P are incomplete enough to force a guess:
- the Armed Rejoin 'with seed G' (PA3) does not say that G's `<today>` must be computed inside that Server chunk;
- PA0's 'six members' bad-json case has no literal JSON;
- PA2, PA4, PA4b and PA4c each start with `VoyageFake "FailInit:GameFull"` but give no expected return.
   FIX: Spell each one out.

Verified:
- All 39 patches applied with a unique FIND each: 39/39, exit 0, 17,871 lines, written to scratchpad/c16design/architecture.patched.md. The patch list ends with 'PATCHES COMPLETE' / '=== END ==='.
- check_md reports 1 issue, the known baseline: the '|x|' row in the Shore table, now at line 5385 (table at 5376). No new table or fence issue.
- Header markers: '# Hold Fast — Architecture Document' (line 1), HOOK, ORIGINALITY CHECK: PASS, CONTENT LABEL TARGET: Minimal, KITS USED: none, PART BUDGET: 2800 (hard limit 3000; 306 actual; +0 this cycle). 'ARCHITECTURE COMPLETE' is the last line (17871).
- Studio, read-only on 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (HOLD FAST, Edit mode): 306 Workspace BaseParts (307 counts Terrain), 29 ProximityPrompts game-wide, Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5, dev=0, helpers=false, 45 scripts, 11 remotes. This matches step 0a's D0 line.
- Compile headroom measured with loadstring compiles (never called) matches the survey exactly: MatchmakingService +132, MatchmakingRules +191, FriendsPort +187, HarborRegistry +123. No script contains PartyId, SocialService, GetPartyAsync, ReserveParty or JoinParty (step 0d).
- Every edit anchor in P21 matches mirror 15c: Balance header line 7 and the Friends table at 698-700; Content header line 17 and NotSavingVoyage at 291; MatchmakingRules ROUTE at 84-85, isWhole ending at 100, the NotSaving block, FINAL_REASONS and MAX_USER_ID; HarborRegistry header line 18, announce comment and body at 454-483, withdraw ending at 493; FriendsPort header line 7 and clear at 99-101; MatchmakingService header line 11, finish's claim/withdraw block at 301-305, attempt's stale return, runVoyage's _voyages line 405 and the ReserveSolo tail at 475-478, onJoin at 555-637, clear, devVoyage, devNextFacts. Every helper the design calls exists: isText, isWhole, notify, trace, graduatedOf, TAG.Timeout/Closing/Claim/Failed/DevEnd, VOYAGE.GatherPollSeconds, cap, liveClaims, newHarbor, validHarbor, removeValue, PlayerData.get/isClosing.
- HarborRegistry.claim's transform does not count the caller's own claim, so a pre-claimed member, or the reserver re-claiming, succeeds. The expected claims=3/free=1 (PA1), claims=1/free=3 (PA2, PA5) and claims=4/free=0 (PA3) hold.
- TeleportPort's fake reserve does not yield and numbers fake-rsv-<n> per session; the fake teleport records any label. The fake counts n=1..6 and the fake-rsv-1..6 psids across session P, and fake-rsv-1/fake-rsv-2 with n=1 in call P, are consistent. Fake codes start 'FAKE-R', so PA8's 'no FAKE-' check is meaningful.
- VoyageFake "end" calls finish with TAG.DevEnd, not Timeout. So the reserver's hand in PA1 counts as not landed, and the expected withdraw (peek and member absent, party=failed,0,false) follows.
- Traced by hand: all 41 V4 route rows and 13 needsPartyFacts rows match the patched route code. The row ranges named in the doc (1-5, 6-10, 11-16, 17-19, 20-23, 24-25, 26-30, 31-41), row 23 (no loop), row 29 (Dark) and rows 13/14/22 (over the cap) are correct.
- The session P expectations (Party-line fields, route reasons, partyCalls 1→5, toast indexes 36/34/33, toast texts) follow from the patched code and the cycle-15 seeds G, P0 and F: Tester A free 2, Tester B free 0, Tester E an error id. Messages rows 33/34/35 are FriendHarborGone, VoyageFailed and NotSavingVoyage in Content.
- SocialService.yaml: GetPartyAsync rows carry UserId, PlaceId, JobId, PrivateServerId and ReservedServerAccessCode, in invite-acceptance order, and the call yields. Player.PartyId is a readable string, "" outside a party, NotReplicated. FriendsPort's live adapter reads only the four allowed fields.
- Live safety holds in the code: onJoin's first `if not _live then return false end` is unchanged; partyIdOf, partyPeers and partyAway return before any property read or engine call while dark; SocialService is resolved only in livePartyAway (live, not Studio); Balance.Server.OpenSeaEnabled = false (line 513).
- The next_planned clause the patch quotes for removal from the Doc sync row matches state.json word for word. waiting_on_aiden #35's note still describes the L3/L4 mismatch that P29/P30/P33 fix.
- Repo: HEAD d66d2b0 changes no src-mirror file since f2e5cc0. The schema snapshot reads version 2, hash 36631f4f719c5d56. Every path in the step-2 byte-identical git diff exists.

## correctness-data-safety: NEEDS FIXES (11)

1. [HIGH] P21 (MatchmakingRules route party block), P15, P8 ("The party rows" list and Decisions), P23 step 1 V4 row 24: Follow routing regresses for any player with a non-empty PartyId. The party block sits before the follow block, and row 9 (ReserveParty) catches every ungraduated partied joiner. Examples: (a) a partied kid follows a non-party friend who is playing on this server. Cycle 15 gives Stay/FollowFriend; cycle 16 sends the kid to a new harbor, away from the friend it asked to join. V4 row 24 writes this in as expected. (b) A partied kid follows a friend into the friend's harbor elsewhere. Cycle 15 gives JoinHarbor/FollowHarbor; cycle 16 reserves a separate harbor. Either way the kid lands alone whenever its party members are not in this server yet. This also breaks the design's own FollowFriend precedent ("here beats a harbor entry") and Aiden's "friends land together" rule.
   FIX: Split the party block so an explicit follow sits after the same-server party rows (record, PartyHere) and before the away and ReserveParty rows. In route, after the NotSaving return:
```lua
	if isPartyId(facts.partyId) then
		if facts.partyRecord == true then
			if
				isWhole(facts.partyRank, 1, math.huge)
				and isWhole(facts.partyFree, 0, math.huge)
				and (facts.partyRank :: number) <= (facts.partyFree :: number)
			then
				return ROUTE.JoinHarbor, "PartyHarbor"
			end
			return partyFull(facts.graduated)
		end
		if isWhole(facts.partyPlaying, 1, math.huge) then
			return ROUTE.Stay, "PartyHere"
		end
	end
	-- (cycle-15 follow block, unchanged)
	if isPartyId(facts.partyId) then
		if facts.graduated ~= true and facts.partyHarbor == true then
			if isWhole(facts.partyFree, 1, math.huge) then
				return ROUTE.JoinHarbor, "PartyHarbor"
			end
			return partyFull(facts.graduated)
		end
		if facts.graduated ~= true or facts.partyJoiningGraduated ~= true then
			return ROUTE.ReserveParty, "Party"
		end
	end
	-- (Graduated / Ungraduated, unchanged)
```
Update the documented row order everywhere to: final reasons, record, PartyHere, follow, away, ReserveParty, Graduated/Ungraduated. In V4, change row 24 to `{ with({ followUserId = A, followFriend = true, followPresent = true }), "Stay", "FollowFriend" }` and add `{ with({ followUserId = A, followFriend = true, followHarbor = true }), "JoinHarbor", "FollowHarbor" }` and `{ with({ partyRecord = true, partyRank = 2, partyFree = 4, followUserId = A, followFriend = true, followPresent = true }), "JoinHarbor", "PartyHarbor" }`. onJoin needs no change: a FollowHarbor outcome still reaches the existing `outcome == route.JoinHarbor and followPsid ~= nil` branch. needsFollowFacts is unchanged.

2. [MEDIUM] P21 (MatchmakingService: PartyRecord type, reserveParty, runVoyage JoinParty branch): reserveParty ignores announce's result and still sets the record Ready. Each JoinParty hand, the reserver's included, then calls HarborRegistry.claim. claimTransform cancels on an absent h_ (`if not validHarbor(old) then return nil`), so a failed announce (MemoryStore error, empty bucket, throttle) makes every member's claim fail. The whole party then ends in finish(PartyHarborFull, TAG.Claim): nobody sails, and every member gets the false toast "Your party's harbor is full". This contradicts the patch's own comment ("A failed announce leaves the harbor unlisted; the party still sails") and cycle 15's ReserveSolo behaviour, which sails unclaimed.
   FIX: 1. Add `listed: boolean, -- announce succeeded: members claim berths` to PartyRecord, and `listed = false,` to newRecord.
2. In reserveParty, use `record.listed = HarborRegistry.announce(psid, code, record.first, extras)`.
3. In the JoinParty branch, replace the claim block with:
```lua
		target.psid = psid
		hand.code = code
		if party.listed then
			local claimed = HarborRegistry.claim(psid, player.UserId)
			hand.claimed = claimed
			if _hand[player] ~= hand then
				releaseStale(player, hand)
				return
			end
			trace("Claim u=%d ok=%s", player.UserId, tostring(claimed))
			if not claimed then
				finish(player, MESSAGE.PartyHarborFull, TAG.Claim, hand)
				return
			end
		end
```
4. In the changelog, add: an unlisted party harbor sails unclaimed, as ReserveSolo does. The Studio drills are unchanged, because the Memory announce succeeds. Optionally add a P-step that uses `Registry "bucket:0"` before a Q1 Rejoin and expects `Claim` absent and `last=JoinParty:...:result=Succeed`.

3. [MEDIUM] P21 (MatchmakingService: PartyRecord, partyHandDone, clear, localPartyFacts), P8/P35 (no-loop claims): The record row (row 6) has no graduation guard and stays joinable for Party.RecordSeconds (60 s) after the members have landed (landed records are never withdrawn). Suppose a graduated member reaches the party harbor and quickly taps "🌊 Open sea" (L9c). The Public teleport can match it back to the origin public server, which now has room. There onJoin finds the live record, the member is already in order (rank ≤ 4), and row 6 returns JoinHarbor/PartyHarbor, which sails it straight back into the harbor. That is the loop the design says cannot happen ("a party row must never sail them back"). V4 row 23 only covers row 8.
   FIX: Remember who already sailed from a record, and treat the record as absent for them.
- Add `sent: { [number]: boolean }, -- members whose hand sent from this record` to PartyRecord, with `sent = {},` in newRecord.
- In partyHandDone, start with `if landed then record.sent[userId] = true end`. clear passes hand.sent; finish passes Timeout-and-sent, so both paths mark it.
- In localPartyFacts, after `local record = liveRecord(partyId)`, add `if record ~= nil and record.sent[player.UserId] then record = nil end`.
- Add a drill P5b, run within 60 s of P5's first Rejoin: `NextJoinFacts {"party":{"id":"fake-party-7","members":[{"id":9000000020,"at":"away","psid":"fake-psid-none"}]}}`, then `Rejoin <name> G`. Expect `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=- rank=0` and `route=Stay/Graduated`. Without the fix it reads `harbor=local` and `route=JoinHarbor/PartyHarbor`.
- Add a sentence to the changelog's rejoin-loop bullet and to the Risk Areas MEDIUM loop entry.

4. [MEDIUM] P21 (localPartyFacts), P8 ("an unknown graduation counts as not graduated"), P35 (LOW graduated-party entry): The graduation rule fails open, toward a teleport the player did not ask for. A peer still loading at the JoinFactsSeconds deadline, so `PlayerData.get(peer) == nil`, is counted as joining and not graduated. A graduated decider is then sent to a harbor (ReserveParty), where it would get Stay/Graduated today. A peer whose load failed is a variant: failSession resolves on defaults, so the peer looks ungraduated, then routes NotSaving and stays. The graduated player ends up alone in a harbor. The lens asks that an unknown fact never cause an unrequested teleport.
   FIX: Count only loaded peers. In localPartyFacts, replace the inner `else` branch with:
```lua
			elseif PlayerData.get(peer) ~= nil then
				table.insert(joining, peer.UserId)
				if not graduatedOf(peer) then
					joiningGraduated = false
				end
			end
```
An unloaded peer decides on its own arrival. It finds the decider playing (PartyHere) or the decider's record (row 6), so the party still lands together. Change P8 and P35 to "a peer whose profile is not loaded at the decision is not counted; it joins by row 6 or 7 when it decides", and drop the LOW "graduated party whose second member is still loading". Keep one residual LOW: a peer whose load failed looks ungraduated, because PlayerData stays byte-identical.

5. [MEDIUM] P2, P8 (intro), P21 ("CURRENTLY = mirror 15c ... staged nowhere yet, because #36 is pending"), P23 step 8 (waiting_on_aiden #36 annotation, ROLLBACK line), P37: The stage facts are stale. state.json stats.last_stage reads "2026-10-06 11:23 STAGED v185 (cycles 14 + 15 ...) Rollback: v158", and #36 is marked RESOLVED by Aiden (commit d66d2b0). The patch still says the stage is v158, that cycles 14 and 15 wait on #36, and that "one Path B publish now stages cycles 14, 15 and 16". The ROLLBACK range `git revert --no-edit d030e80..<last cycle-16 commit>` also includes d66d2b0. That commit records the STAGED v185 verify and Aiden's resolution of #36, so a rollback would revert Aiden's state.json entry (CLAUDE.md: never remove one).
   FIX: - **P2:** "The stage is v185 (cycles 14 and 15, M5a + M5b, dark; STAGED 2026-10-06, #36 resolved; rollback v158)."
- **P8 intro:** "M5b passed the quality gate in cycle 15, and with M5a it is STAGED as v185 (#36 resolved 2026-10-06). Mirror 15c (f2e5cc0) holds 45 scripts and equals v185."
- **P21:** "CURRENTLY = mirror 15c (f2e5cc0; 45 scripts; staged as v185)."
- **P23 step 8:** delete the "if #36 is still open" annotation. Cycle 16's own Path B ask comes from roblox-publisher's WAITING ON AIDEN at step 8.
- **ROLLBACK:** "git revert --no-edit d66d2b0..<last cycle-16 commit>. This reverts every cycle-16 commit after d66d2b0 (cycle 15's verify and cycle 16 step 1, which stays) ... Restoring v185 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **P37:** replace the #36 bullet with "Staging cycle 16 needs one new Path B publish (roblox-publisher raises it at step 8)."

6. [LOW] P21 (reserveParty / partyHandDone): Race between forget and announce. reserveParty sets `record.psid` before HarborRegistry.announce yields. If the reserver's hand ends unlanded inside that window, partyHandDone spawns forget, which removes u_<first>. announce's last setValue then writes u_<first> again (TTL ClaimSeconds). If another hand is open, closeIfIdle does not withdraw, and friends' panels list a harbor the reserver is not in for up to 60 s.
   FIX: - Add `firstDone: boolean` to PartyRecord, false in newRecord.
- In partyHandDone's `elseif userId == record.first` branch, set `record.firstDone = true` before the forget check, and drop the `record.psid ~= nil` condition.
- In reserveParty, after the announce line, add `if record.firstDone and not record.landed then task.spawn(HarborRegistry.forget, record.first) end`.
- Keep `if record.psid ~= nil then task.spawn(HarborRegistry.forget, userId) end` in partyHandDone for the case where the reservation had already finished.

7. [LOW] P21 (onJoin, _decided): `_decided[player] = true` is set only on onJoin's success path. If onJoin throws, Main's pcall runs finishJoin and the player plays on, but every later party member's localPartyFacts counts it as joining forever. That player takes a place (and a pre-claim) in each new record, and its graduation can pull a graduated joiner into a harbor the stuck player never takes.
   FIX: Rename the body to `local function onJoinBody(...)`. MatchmakingService.onJoin then becomes:
```lua
	local ok, result = pcall(onJoinBody, player, loadOutcome, loadSeconds, resume)
	if _live and player.Parent == Players then
		_decided[player] = true
	end
	if not ok then
		error(result, 0)
	end
	return result
```
This adds one top-level local; the headroom is about 117. Alternatively, accept it and record it as a LOW in Risk Areas.

8. [LOW] P21 (Balance Party comments, MatchmakingRules RouteFacts comment), P23 step 1 grep list: Several of step 1's greps would fail on the patch's own comments. `GetPartyAsync` appears in Balance's `CacheSeconds = 5, -- one GetPartyAsync answer per party ...`. `%.PartyId` appears in MatchmakingRules's `partyId: unknown, -- Player.PartyId: text of 1..64 ...`. Both are code lines with trailing comments, so a per-line script_grep "only in FriendsPort" check hits them.
   FIX: Reword the comments:
- Balance: `CacheSeconds = 5, -- one party-lookup answer per party lasts this long (an error too)`.
- MatchmakingRules: `partyId: unknown, -- the player's party id: text of 1..64 characters in a party, "" otherwise`.

Alternatively, state in step 1 that each grep runs on lines with `%-%-.*$` stripped.

9. [LOW] P8 (FriendsPort decision bullet), P23 step 3 (Codes and privacy): The doc says an away harbor's code comes from HarborRegistry.resolveCode after the atomic claim. As built, runVoyage's JoinHarbor branch (MatchmakingService.luau 441-460) resolves the code first and claims afterwards; P15 states this correctly. A reviewer checking claim-then-resolve would raise a false finding.
   FIX: In P8 write: "An away harbor's code comes from `HarborRegistry.resolveCode`, followed by the atomic claim, through M5b's JoinHarbor branch." In step 3 write: "an away harbor's code comes only from `HarborRegistry.resolveCode` in M5b's JoinHarbor branch (resolve, then claim)."

10. [LOW] P21 (MatchmakingService onJoin and other long lines), P23 step 1 Format: Some of the patch code is not StyLua-formatted. With column_width 100 and tabs counted as 4, `\t\tlocal away = gatherPartyFacts(player, partyId, facts.graduated == true, studioParty, deadline)` is 102 columns, so `stylua --check` (F1) fails if the code is pasted verbatim.
   FIX: The scripter formats each of the 6 Sources with StyLua (gamemaster/stylua.toml) before writing them through the MCP, and the patch says so. Or wrap the line now:
```lua
		local away =
			gatherPartyFacts(player, partyId, facts.graduated == true, studioParty, deadline)
```

11. [LOW] P8 ("Party membership alone never opens someone else's harbor"), P9, P23 step 8 (#34 annotation): The kid-safety wording is ambiguous. Rows 6 and 9 put party members together in one harbor, and two members need not be friends: the platform party is the consent. Only row 8 (a harbor elsewhere) needs a verified friend. The sentence as written, and the #34 annotation, suggest friendship gates every party harbor.
   FIX: P8: "Party membership alone never opens a harbor elsewhere (row 8 needs a verified friend). Members in one server go together into their party's own harbor (rows 6 and 9) whether or not every pair are Roblox friends; the platform party is the consent." #34 annotation: "(cycle 16: the answer also governs a party member's join into an existing harbor elsewhere; party members who start in the same server share their party's own harbor.)"

Verified:
- Studio HOLD FAST (65a174e4) equals mirror 15c by byte length for MatchmakingService 39991, MatchmakingRules 7726, FriendsPort 3227, HarborRegistry 27921, TeleportPort 7339, PlayerData 57083, Balance 34734 and Content 27936 (one execute_luau read in Edit). f2e5cc0 exists, and `git diff --stat f2e5cc0 -- gamemaster/src-mirror` (manifest excluded) is empty.
- Every FIND anchor checked (P1-P39 headers and lines, including P9 at its 2-space indent, the L3/L4/L6/L11/L13 lines and the Account A Evidence line) occurs exactly once in gamemaster/architecture.md. The mirror line anchors in P21 match: MatchmakingService 301-305, 475-478 and 555-637; MatchmakingRules 84-85 and 100; HarborRegistry 454-483 and 493; FriendsPort 101; Balance 7 and 698-700; Content 17 and 291.
- The proposed MatchmakingRules party block compiles (loadstring compile only, never called). All 41 V4 cases and 13 needsPartyFacts cases evaluate to their stated expectations against the proposed code. V1 and V2 rows carry no party fields and route as before.
- Live-safety holds. onJoin's first statement `if not _live then return false end` is unchanged. partyIdOf, partyPeers and partyAway return before any PartyId read or engine call while dark. livePartyAway (SocialService) is reached only when _live and not _fake. clear's additions are table reads and writes. attempt's isClosing check is reachable only through runVoyage, which a dark server never runs.
- `open` is counted exactly once per JoinParty hand: +1 in runVoyage after `_hand[player] = hand`, and -1 in finish (after `_hand[player] = nil`) or in clear (before nil). The two are mutually exclusive by the `_hand[player] ~= hand` guard. releaseStale does not touch the record.
- The per-member group handoff keeps cycle 15's lock protocol: one beginHandoff each, InitFailed routed per player by TeleportPort, endHandoff only through finish, no endHandoff in clear, and no PlayerData.update on the party path. TeleportPort is byte-identical and passes `{ player }`.
- HarborRegistry announce: extras are computed before the h_ transform, which stays pure; they are capped at cap()-1 and the reserver is skipped. claimTransform excludes the claimant's own pre-claim from `others`, so a pre-claimed member's claim succeeds. forget goes through removeValue (E4 forms hold).
- SocialService.yaml: GetPartyAsync rows carry UserId, PlaceId, JobId, PrivateServerId and ReservedServerAccessCode, ordered by invite acceptance and listing only members in the experience. FriendsPort reads neither the code nor any other field. Player.yaml: PartyId has read security None, tags Hidden and NotReplicated, and is "" outside a party.
- The session P expectations trace through the code: fake n and fake-rsv numbering (reserves and attempts are counted separately in TeleportPort), partyCalls 1-5, party= summaries, peek claims and free, and the toast indexes 36 and 34. G and P0 are not gift-eligible, so no GiftChest toast enters the recorder windows. The walkthrough call P proof read is consistent.
- The next_planned Doc sync clause to drop exists verbatim, the M5b2 row is next_planned[0], and #35's note text matches the alignment described.
- Foreman exploit-lint E1-E5 and content-lint C1-C3 have no rule that the patch code trips: no loadstring, no unprotected store call, no permission flag and no asset id.

## testability: NEEDS FIXES (11)

1. [HIGH] P21 (MatchmakingService reserveParty and the JoinParty branch); P8 and P15 wording; P23 step 4 session P: The patch says "A failed announce leaves the harbor unlisted; the party still sails", but the code does not do this, and no drill tests it. When HarborRegistry.announce fails (live: a MemoryStore error, throttle or empty bucket; Studio: `Registry "bucket:0"`), no h_<psid> is written. Every JoinParty hand, the reserver's included, then calls HarborRegistry.claim. claimTransform cancels on an absent value (mirror HarborRegistry.luau 378-399), so claim returns false and the hand ends with finish(PartyHarborFull, TAG.Claim). Nobody in the party sails. Each member gets the misleading toast "Your party's harbor is full ⛵", and ungraduated kids are left on the public open-sea server. That is the outcome the friends requirement forbids. Cycle 15's ReserveSolo never claims after announce, so it really does still sail; the party path breaks that parity.
   FIX: 1) PartyRecord gains `listed: boolean, -- announce succeeded; false: an unlisted harbor, members send without a claim (the record's order still caps it)`. newRecord sets `listed = false`.
2) In reserveParty, replace `HarborRegistry.announce(psid, code, record.first, extras)` with `record.listed = HarborRegistry.announce(psid, code, record.first, extras)`.
3) In the JoinParty branch, replace the claim block (from `local claimed = HarborRegistry.claim(psid, player.UserId)` to the `if not claimed then … end`) with:
```lua
		if party.listed then
			local claimed = HarborRegistry.claim(psid, player.UserId)
			hand.claimed = claimed
			if _hand[player] ~= hand then
				releaseStale(player, hand)
				return
			end
			trace("Claim u=%d ok=%s", player.UserId, tostring(claimed))
			if not claimed then
				finish(player, MESSAGE.PartyHarborFull, TAG.Claim, hand)
				return
			end
		end
```
4) Add session P drill P11, run after P10 and before P8:
- `Registry "bucket:0"` → `bucket=0`.
- `VoyageFake "Succeed"` → `script n=1`.
- NextJoinFacts `{"party":{"id":"fake-party-12","members":[{"id":9000000022,"at":"joining"}]}}` → `set`.
- `Invoke("Rejoin","<name>",P0)` → `started`.
- Within 5 s, the console shows `[HF-M5] Reserve u=<UserId> ok=true`, `[HF-M5] Registry op=announce err=bucket empty` and `[HF-M5] Teleport u=<UserId> kind=Reserved attempt=1`, and no Claim line for this hand.
- The Voyage read shows `handoff=Sailing busy=true` and `last=JoinParty:fake-rsv-9:code=bad:attempts=1:result=Succeed`, and ends `party=ready,1,false`. `code=bad` is expected: no s_ was written, so the fake cannot match the code.
- `peek:fake-rsv-9` → `absent`.
- Then `VoyageFake "end"` → `ended`, and `Registry "bucket:reset"`.
5) Remove "the party still sails" unless fix 3 lands.

2. [MEDIUM] P23 Terms (Armed Rejoin, Toast recorder); P23 step 4 P3 and P4b; P27 step 2: The new blocking Toast recorder (a Client chunk that connects, then task.wait(10)) must start within 3 s of the Server's `armed` return, because the Rejoin fires 3 s later and the PartyHarborFull toast goes out at the join decision, milliseconds after. Two sequential MCP round trips, made by the Game Master or the computer-player, often take longer than 3 s. The toast is then missed, `36` never appears, and call P's abort rule ("recorder returns no 36") fails a working build. The project already has a proven non-blocking recorder pattern: the M2Log fight recorder, used in cycle-013 session P, which arms, returns at once and logs to a client-only LocalPlayer attribute. It removes the race and the need for a delayed Server thread.
   FIX: Replace the two Terms chunks with these two.

**Toast log arm** (Client; returns at once; re-arming clears the log):
```lua
local lp = game:GetService("Players").LocalPlayer
local run = (lp:GetAttribute("M5Run") or 0) + 1
lp:SetAttribute("M5Run", run)
lp:SetAttribute("M5Toasts", "")
game:GetService("ReplicatedStorage").Remotes.Ui_Notify.OnClientEvent:Connect(function(index)
	if lp:GetAttribute("M5Run") ~= run then return end
	local log = lp:GetAttribute("M5Toasts") or ""
	lp:SetAttribute("M5Toasts", if log == "" then tostring(index) else log .. "," .. tostring(index))
end)
return "toasts armed, run " .. run
```
**Toast read** (Client): `return game:GetService("Players").LocalPlayer:GetAttribute("M5Toasts")`.

The sequence is always: arm, then a plain synchronous `Invoke("Rejoin","<name>"[, seed])` → `started`, then the Toast read after 6 s.
- P3 and P27 step 2 expect `36`. P4b expects `36,34`.
- If the read is "" after the console shows `route=…/PartyFull`, the MCP did not keep the connection. Report that as a test-environment note and judge from the console.
- Delete the Armed Rejoin chunk.
- In P27, change the Controls and abort rule to match: "Toast read has no 36 and no Party line".

3. [MEDIUM] P23 step 4 session P (P1, P2, P4, P4c); P27: "The VoyageFailed toast shows" (P1), "the Toast shows 'Couldn't set sail…'" (P2), "'That harbor is full now ⚓'" (P4) and "VoyageFailed shows" (P4c) do not say how to read them. The toast is visible for only Ui.ToastSeconds (3 s), and the step 4 sessions run without the computer-player's recorder, so the Game Master has no defined read. A human-eye or capture check after a "within 6 s" read is likely to fall outside the 3 s window. In the mirror, HudController.showToast sets Toast.Text and only hides the label afterwards, so the text stays readable after the toast hides.
   FIX: Arm the Toast log (previous issue) once after the render gate in session P, and re-arm it before each of P1, P2, P4 and P4c. Replace each "toast shows" line with an exact read:
- P1 after `end`: Toast read `34`.
- P2: `34`.
- P4: `33`.
- P4c: `34`.
Alternatively, for one toast, read Client `return game.Players.LocalPlayer.PlayerGui.ShipHud.Toast.Text` and expect the exact Content text. It persists after the 3 s hide until the next toast.

4. [MEDIUM] P21 (Balance Party table comments; MatchmakingRules RouteFacts comment) vs P23 step 1 script_grep: The step-1 greps expect `SocialService`, `GetPartyAsync` and `%.PartyId` to appear only in FriendsPort "over code lines". The specified code puts those words in trailing comments on code lines elsewhere:
- Balance `CacheSeconds = 5, -- one GetPartyAsync answer per party …`;
- Balance `MaxMembers = 6, -- … at most this many GetPartyAsync rows are read`;
- MatchmakingRules `partyId: unknown, -- Player.PartyId: text of 1..64 …`.
A script_grep over code lines hits Balance and MatchmakingRules, so the Game Master's verification reports a failure that is not one, or the grep gets hand-waved, which defeats the live-safety proof.
   FIX: Reword the three comments so the names appear only in FriendsPort:
- Balance: `CacheSeconds = 5, -- one party answer per party id lasts this long (an error too)` and `MaxMembers = 6, -- the platform's largest party: at most this many party rows are read`.
- MatchmakingRules: `partyId: unknown, -- the player's party id (FriendsPort.partyIdOf): text of 1..64 characters in a party, "" otherwise`.
Then state the grep rule once: "a hit anywhere on the line, comments included".

5. [MEDIUM] P23 step 4 session P; P18/P16 (row 36's second trigger): No drill reaches the new JoinParty claim refusal (finish(PartyHarborFull, TAG.Claim) on a record harbor), which is the second documented trigger for Messages row 36. In every session-P drill the record's harbor has room at the hand's claim. The refusal can be driven with existing Studio tools: devRace (`Registry "race:<psid>"`) writes h_ with cap-1 members plus one winning claim, and announce's transform keeps a valid old h_ (it adds claims and does not reset members).
   FIX: Add P9 after P7 (reserves are at 6, attempts at n=6, partyCalls at 5, profile G):
- `Registry "race:fake-rsv-7"` → `won=1 lost=1`.
- NextJoinFacts `{"party":{"id":"fake-party-10","members":[{"id":9000000020,"at":"sailing"}]}}` → `set`.
- Arm the Toast log, then `Invoke("Rejoin","<name>")` → `started`.
- Within 6 s, the console shows `[HF-M5] Reserve u=9000000020 ok=true`, `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=false` and `[HF-M5] Unfreeze u=<UserId> why=Claim`, with no Teleport line.
- The Voyage read shows `handoff= busy=false voyages=1 fake=n=6` and `refused=Claim`, and ends `partyCalls=5 party=ready,0,true`.
- The Toast read is `36`.
- `peek:fake-rsv-7` → `members=3 claims=2 free=0 code=set`.
- DataState is Ready.
Run it within 60 s of the race, because the racer's claim expires after ClaimSeconds.

6. [MEDIUM] P23 step 4 session P; P8 group cases: The rule "a Timeout after a send counts as landed" (finish → partyHandDone(record, id, why == Timeout and hand.sent)) has no drill. Neither has the matching claim that a landed reserver is not forgotten. P5 covers only the leave-after-send path (clear). The case can be driven with the TeleportPort fake: "Succeed" leaves the hand Sailing until the Voyage.HandoffTimeoutSeconds (45) watchdog fires.
   FIX: Add P10 after P9:
- `VoyageFake "Succeed"` → `script n=1`.
- NextJoinFacts `{"party":{"id":"fake-party-11","members":[{"id":9000000021,"at":"joining"}]}}` → `set`.
- `Invoke("Rejoin","<name>",P0)` → `started`.
- Within 5 s:
  - the Voyage read shows `handoff=Sailing busy=true fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed` and ends `partyCalls=6 party=ready,1,false`;
  - the console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`.
- Arm the Toast log, then wait 47 s, timed with os.clock.
- Then:
  - the console shows `[HF-M5] Unfreeze u=<UserId> why=Timeout`;
  - the read shows `handoff= busy=false refused=Timeout` and ends `party=ready,0,true`;
  - `peek:fake-rsv-8` → `members=0 claims=1 free=3 code=set` (9000000021's pre-claim; this player's claim was given back);
  - `member:<UserId>` → `psid=fake-rsv-8 fresh=true` (no forget, no withdraw);
  - the Toast read is `34`.
- Take every read within 60 s of the Reserve line, before the announce-time u_ and the pre-claim expire.

7. [MEDIUM] P8 (Proof), P15, P35 (Risk Areas); P21 FriendsPort livePartyAway: Several new behaviours cannot be exercised with one client and the existing fakes, and the patch does not say so. Its Proof lists imply full coverage.
(a) A failed party reserve (record Failed → every waiting hand VoyageFailed): TeleportPort's fake reserve never fails, and TeleportPort must stay byte-identical.
(b) Two real hands open in one record (the open count, and withdraw only on the last).
(c) A reserver's forget while another member's hand is open. P1 and P4c run forget and withdraw together, and withdraw also deletes the reserver's u_, so forget is never seen on its own.
(d) attempt's new isClosing branch, since BindToClose ends the session.
(e) The real-peer branches of localPartyFacts and the loading poll (partyPeers returns {} under _fake).
(f) livePartyAway's row filter.
Item (f) is a pure transformation that can be tested in Edit.
   FIX: 1) Add to the changelog "Cycle 16" Proof, and to the MEDIUM Risk "real party paths", this line: "Not reachable in Studio, so proven by the reviewer's case walk and M5g L9 only: a failed party reserve, two real hands in one record, forget while another hand is open, attempt's isClosing branch, and the members-here branches of localPartyFacts and its loading poll."
2) Make the row filter testable. Move livePartyAway's loop into `function FriendsPort.awayRows(rows: unknown, placeId: number, jobId: string, maxRows: number): { AwayMember }?`. It is pure and returns nil when rows is not a table. livePartyAway becomes `return FriendsPort.awayRows(rows, game.PlaceId, game.JobId, Balance.Party.MaxMembers)` after its pcall.
3) Add V6 (Edit, on a clone of FriendsPort), with `row(u,p,j,s) = {UserId=u,PlaceId=p,JobId=j,PrivateServerId=s}`, P=111 and J="job-here". Each case and its expected output:
- `{}` → "";
- one valid row → "9000000001:psid-a";
- PlaceId 222 → "";
- JobId == J → "";
- psid "" → "";
- UserId 1.5 → "";
- UserId NaN → "";
- {"junk", a valid row} → only the valid row;
- seven valid rows with maxRows 6 → the first six;
- rows "junk" → nil.
Expect `0 failed `.

8. [LOW] P23 step 4 P0: "six members" is the only P0 parse case without literal JSON, so the drill is not exact or repeatable.
   FIX: Replace it with `{"party":{"id":"x","members":[{"id":9000000011,"at":"joining"},{"id":9000000012,"at":"joining"},{"id":9000000013,"at":"joining"},{"id":9000000014,"at":"joining"},{"id":9000000015,"at":"joining"},{"id":9000000016,"at":"joining"}]}}` → `bad json`.

9. [LOW] P23 step 4 P3 and P4b; P27 step 2: The toast expectations are exact (`36`, `36,34`), but a Rejoin runs finishJoin and the other join-time Ui_Notify senders (BankService, TutorialService, CargoService and others), so an unrelated join toast would fail a correct build. The patch does not establish a baseline for the P0-profile Rejoin.
   FIX: Phrase each one as an ordered subsequence: "the Toast read contains 36" and "contains 36 then 34". Any other index is reported, not failed. Or run one baseline Rejoin with `{}` NextJoinFacts first and expect its Toast read to be "".

10. [LOW] P23 step 4 session P: "Party before follow" and the shared JoinFactsSeconds deadline (the follow gather consumes the party gather's time) are proven only by pure V4 rows 24-25. No drill runs both gathers through the rewritten onJoin.
   FIX: Add a last P drill:
- `VoyageFake "Succeed"`;
- NextJoinFacts `{"followUserId":9000000001,"followPresent":true,"party":{"id":"fake-party-13","members":[{"id":9000000023,"at":"joining"}]}}` → `set`;
- `Invoke("Rejoin","<name>",P0)`.
Within 6 s:
- the console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`, not FollowFriend;
- the read's partyCalls has gone up by 1, and friendCalls by 1.
Then `VoyageFake "end"` → `ended`.

11. [LOW] P32 (L9b): L9b claims that landing in A's harbor "proves JoinHarbor/PartyHarbor". B decides on a public server that Aiden's F9 cannot see. If B launches through the Roblox Party's join (which may set FollowUserId), M5b's FollowHarbor row lands B in the same harbor, so what Aiden can see does not tell the two rows apart.
   FIX: Reword the L9b proof:
- "Record which launch button B used (place page Play, or the Party's Join).
- PASS: B lands in A's harbor (curtain on B's screen, then A's ship). A's F9: `[HF-M5] Join u=<B> load=Loaded wait=<10 or less> route=Stay/Harbor`.
- This cannot tell PartyHarbor from FollowHarbor. The PartyHarbor row's proof is session P's P4 (and V4 rows 20-22)."

Verified:
- Read from the mirror at commit d030e80 (all 45 scripts were checked equal to the Studio session today, by bytes and djb2 hash): MatchmakingService, MatchmakingRules, FriendsPort, TeleportPort and HarborRegistry in full; Main's DevHooks (Rejoin and its seed argument, Voyage, VoyageFake, NextJoinFacts, Registry); PlayerData (beginHandoff sets Handoff to Sailing; isClosing); HudController (showToast and onUiNotify); Content Messages rows 33-35.
- Voyage read format (devVoyage): the new ` partyCalls=%d party=%s` tail is appended after refused=, so every 'ends with partyCalls=… party=…' expectation is right. Under cycle 15's rule ('an expected read names only the fields it checks') the non-contiguous field lists are valid.
- The fake psid and attempt numbering fits the code (fake-rsv-<n> counts reserves; fake=n=<n> counts teleport attempts only). Session P: P1 rsv-1/n=1, P2 rsv-2/n=2, P3 rsv-3/n=2, P4 n=3, P4b rsv-4/n=4, P4c rsv-5/n=5, P5 rsv-6/n=6, P6/P7 n=6. Call P: step 2 rsv-1/n=0, step 4 rsv-2/n=1.
- partyCalls counts fit the code: P1=1, P2 and P3 not asked, P4=2, P4b=3, P4c=4, P5=5 (the fake failure counts), P6/P7=5. Call P stays at 0 (the record and graduated paths return before partyAway).
- Every Party line (ok/here/playing/harbor/rank) and Join route= in P1-P7 and call P steps 1-4 matches the specified onJoin, gatherPartyFacts and localPartyFacts code.
- Registry peek and member results match the HarborRegistry code: P1 claims=3 free=1 (the reserver's re-claim reuses its own key), then absent after end (unclaim runs before withdraw's h_ removal in the Memory adapter's yield order). P2 claims=1 free=3. P3 claims=4 free=0 (extras capped at cap-1). P4 members=2 claims=0 free=2 (seed members = cap - free). P5 claims=1 and the u_ kept.
- Teleport results: GameFull is 'final' at attempt 1 (RETRY_KINDS has no GameFull). JoinHarbor+GameFull sends FriendHarborGone (33); JoinParty and ReserveSolo send VoyageFailed (34). The texts match Content.
- code=ok for JoinParty: the record's announce writes s_ with the reserve's FAKE-R<n>, and TeleportPort's fake compares it through devCodeFor.
- Every P0 bad-json case, and `{}` → set, is rejected or accepted as stated by the specified parseDevParty and devNextFacts.
- D4 and call H while dark: onJoin returns first; FriendsPort._fake is isStudio even while dark, so devPartyCalls() is 0; partyIdOf returns "", so party=-; trace prints nothing.
- Walking all 41 V4 route rows and 13 needsPartyFacts rows through the proposed route code (after the five final reasons) gives exactly the expected outcome and reason for each.
- The walkthrough proof names attribute Handoff == "Sailing" plus a Voyage read that the code produces exactly (party=ready,1,true: the seeded record is landed, one hand open).
- L3, L4, L11 kind=Reserved and L6 kind=Public match the as-built trace, which prints TeleportPort.Kind (Reserved/Public), and the OpenSea board row's Kind.Public. L9a, L9b and L9c's harbor and public-server lines are on servers that account A (the owner) is in. L13's 'no Party line' is a visible negative read.
- Toast.Text persists after the toast hides (HudController.showToast), and an armed non-blocking client recorder is the proven pattern here (cycle-013 session P report), so the recorder fix can be carried out.
- Read-only, from files: no Studio write, no play session, no store or Social/Teleport call, no repo or git write.
