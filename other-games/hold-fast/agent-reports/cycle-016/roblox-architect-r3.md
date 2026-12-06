=== CYCLE 16 PATCHES R3 ===

### N1 — Changelog: a departed member is re-routed without the party
<<<<<<< FIND
- a departed member who is not graduated (ReserveSolo/Ungraduated, never a second record beside the live one). This one is reachable but not drilled: it would need a second ungraduated Rejoin inside PA5's 60 s, and that would shift every later counter.
=======
- a departed member, re-routed without the party (graduated: Stay/Graduated; otherwise ReserveSolo/Ungraduated), never a second record beside the live one. This one is reachable but not drilled: it would need a second Rejoin of the same party inside PA5's 60 s, and that would shift every later counter.
>>>>>>> REPLACE

### N2 — Changelog decision: M5b's default without the party
<<<<<<< FIND
It also never opens a second record beside it: a member who is not graduated gets M5b's own harbor (ReserveSolo/Ungraduated).
=======
It also never opens a second record beside it: it is re-routed without the party, which is M5b's own default (graduated: Stay/Graduated; otherwise ReserveSolo/Ungraduated).
>>>>>>> REPLACE

### N3 — PARTY: drop the unused SoloReason
<<<<<<< FIND
	FullReason = "PartyFull",
	SoloReason = "Ungraduated", -- M5b's ReserveSolo reason (a member who sailed from the live record)
=======
	FullReason = "PartyFull",
>>>>>>> REPLACE

### N4 — decideJoin: re-route a departed member without the party
<<<<<<< FIND
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default instead, a harbor of its own. No yield.
		outcome, why = MatchmakingRules.Route.ReserveSolo, PARTY.SoloReason
=======
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default instead, the route without the party (a graduated player stays, any other gets a
		-- harbor of its own). route is pure: no yield.
		local solo = table.clone(facts)
		solo.partyId = ""
		outcome, why = MatchmakingRules.route(solo)
>>>>>>> REPLACE

### N5 — decideJoin note
<<<<<<< FIND
A member who sailed from the live record and is not graduated is turned to ReserveSolo/Ungraduated before the Join line, so the record its party uses is never replaced.
=======
A member who sailed from the live record is re-routed without the party before the Join line (graduated: Stay/Graduated, which reaches `return false` because record is nil and why is not PartyHarbor; otherwise ReserveSolo/Ungraduated). So the record its party uses is never replaced, and a graduated member is never sailed out by a party row.
>>>>>>> REPLACE

### N6 — Session PA Terms: Registry reads in time
<<<<<<< FIND
      - If the read is "" while the console shows the matching route or Unfreeze line, the MCP did not keep the connection. Report that as a test-environment note, and judge from the console.
=======
      - If the read is "" while the console shows the matching route or Unfreeze line, the MCP did not keep the connection. Report that as a test-environment note, and judge from the console.
    - **Registry reads in time.** A claim or a u_ lives `Harbors.ClaimSeconds` (60 s, by os.time()) from its write. So a Registry read that expects a live claim or u_ (`claims=` above 0, or `fresh=true`) is taken within 50 s of that step's Rejoin. Take it in one Server chunk with the step's Voyage read, using a `task.wait` inside the chunk for an "after 2 s" read (PA1, PA2, PA3). PA5, PA8 and PA9 give their own chunks, and PA9's window is its own (t0 + 48 to t0 + 58).
>>>>>>> REPLACE

### N7 — Reviewer walk: the departed re-route
<<<<<<< FIND
       - a departed member who is not graduated is turned to ReserveSolo/Ungraduated before the Join line, so `_parties[partyId]` is never replaced while its live record is in use;
=======
       - a departed member that reaches ReserveParty is re-routed without the party before the Join line (route on a clone with partyId "", a pure call). partyRecord is unset, partyPlaying is 0 and the follow rows already failed, so it gets graduated → Stay/Graduated (then `return false`) and otherwise ReserveSolo/Ungraduated. This includes the case of a graduated member with an ungraduated peer still joining, where route gives ReserveParty because partyJoiningGraduated is false. `_parties[partyId]` is never replaced while its live record is in use, and a graduated member is never sailed out by it;
>>>>>>> REPLACE

### N8 — PA5 and PA5b in one timed chunk
<<<<<<< FIND
       - **PA5, fail closed, then a leave after a send:**
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q5 → `set`, then `Invoke("Rejoin", "<name>")` → `started`. Note the clock: PA5b must finish within 60 s of this Rejoin.
         - Within 5 s:
           - the read shows `handoff=Sailing busy=true voyages=1 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed` and ends `partyCalls=5 party=ready,1,false`;
           - the console shows `Party u=<UserId> ok=false here=0 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`.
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
           - the read shows `handoff= busy=false voyages=0` and ends `party=-`;
           - the console shows `route=Stay/Graduated`, with no `Unfreeze` line for this voyage;
           - `peek:fake-rsv-6` → `members=0 claims=1 free=3 code=set`, and `member:<UserId>` → `psid=fake-rsv-6 fresh=true` (a leave after a send never withdraws).
       - **PA5b, no loop back into a record the player sailed from** (at once after PA5):
         - NextJoinFacts Q5b → `set` (the same party id as Q5), then Rejoin with G → `started`.
         - Within 5 s:
           - the console shows `Party u=<UserId> ok=- here=0 playing=0 harbor=- rank=0` and `route=Stay/Graduated`;
           - the read shows `handoff= busy=false voyages=0 fake=n=6 partyCalls=5` and ends `party=ready,0,true`. This proves PA5's record still existed and was skipped for this player.
         - A read ending `party=-` means more than 60 s had passed since PA5's first Rejoin, so the drill proved nothing. Stop play, confirm Edit, and run session PA again from PA0. A new session resets the fake's counters and the Memory registry, so every later psid, fake n and partyCalls stay as written. Keep PA5 → PA5b within 60 s. `harbor=local` together with `route=JoinHarbor/PartyHarbor` is a HIGH (the loop).
=======
       - **PA5, fail closed, then a leave after a send; PA5b, no loop back into a record the player sailed from.** PA5b must decide within 60 s of PA5's first decision, while PA5's record lives, so both run in one timed chunk:
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q5 → `set`. Then run this one Server chunk at once. It runs about 17 s, and each line carries its seconds (@) from the chunk's start.
           - DevHooks Rejoin answers `busy` while DataState is "Loading". DataState stays "Loading" for every join-time voyage, because finishJoin (markReady) has not run.
           - The load itself has finished, so the chunk's SetAttribute only lifts that guard. The Rejoin's own load sets "Loading" again, and Main and PlayerData stay byte-identical.
           - Each client DataState edge to Ready (the manual one, and markReady after the Rejoin) sends a Harbor_FriendHint. PA5 reads no friendCalls.
           - If the MCP cuts the chunk short, split it at `PA5b facts` and run the second half at once. That leaves one gap, still under 60 s.
           ```lua
           local hooks = game:GetService("ServerStorage").DevHooks
           local players = game:GetService("Players")
           local name = "<name>"
           local today = math.floor(os.time() / 86400)
           local G = string.format('{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":%d,"loginStreak":1,"dailyClaims":{"Streak":%d,"Chart":%d},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}', today, today, today)
           local Q5b = '{"party":{"id":"fake-party-7","members":[{"id":9000000024,"at":"away","psid":"fake-psid-none"}]}}'
           local start = os.clock()
           local out = {}
           local function step(label: string, value: unknown)
           	table.insert(out, string.format("%s @%.1f: %s", label, os.clock() - start, tostring(value)))
           end
           step("PA5 rejoin", hooks:Invoke("Rejoin", name))
           task.wait(5)
           step("PA5 read", hooks:Invoke("Voyage", name))
           players[name]:SetAttribute("DataState", "Ready") -- lifts Main's Loading guard only (see PA5)
           step("PA5 leave rejoin", hooks:Invoke("Rejoin", name, G))
           task.wait(5)
           step("PA5 leave read", hooks:Invoke("Voyage", name))
           step("PA5 peek", hooks:Invoke("Registry", name, "peek:fake-rsv-6"))
           step("PA5 member", hooks:Invoke("Registry", name, "member:" .. players[name].UserId))
           step("PA5b facts", hooks:Invoke("NextJoinFacts", name, Q5b))
           step("PA5b rejoin", hooks:Invoke("Rejoin", name, G))
           task.wait(5)
           step("PA5b read", hooks:Invoke("Voyage", name))
           return table.concat(out, "\n")
           ```
         - Expect, in order:
           - `PA5 rejoin` → `started`;
           - `PA5 read` → `handoff=Sailing busy=true voyages=1 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed`, ending `partyCalls=5 party=ready,1,false`;
           - `PA5 leave rejoin` → `started`;
           - `PA5 leave read` → `handoff= busy=false voyages=0`, ending `party=-`;
           - `PA5 peek` → `members=0 claims=1 free=3 code=set`, and `PA5 member` → `psid=fake-rsv-6 fresh=true` (a leave after a send never withdraws);
           - `PA5b facts` → `set` (Q5b, the same party id as Q5);
           - `PA5b rejoin` → `started`;
           - `PA5b read` → `handoff= busy=false voyages=0 fake=n=6 partyCalls=5`, ending `party=ready,0,true`. This proves PA5's record still existed and was skipped for this player.
         - Then one `get_console_output`:
           - PA5: `Party u=<UserId> ok=false here=0 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`, then (the leave) `route=Stay/Graduated` with no `Unfreeze` line for that voyage;
           - PA5b: `Party u=<UserId> ok=- here=0 playing=0 harbor=- rank=0` and `route=Stay/Graduated`.
         - A PA5b read ending `party=-` means PA5b decided more than 60 s after PA5's first decision (the chunk's @ stamps show it), so the drill proved nothing. Stop play, confirm Edit, set the four session attributes again (G with today's `<today>`), pass the render gate, and run session PA again from PA0. A new session resets the fake's counters and the Memory registry, so every later psid, fake n and partyCalls stay as written. `harbor=local` together with `route=JoinHarbor/PartyHarbor` is a HIGH (the loop).
>>>>>>> REPLACE

### N9 — PA8: race, Rejoin and reads in one chunk
<<<<<<< FIND
       - **PA8, a refused party berth** (within 60 s of the race, while the racer's claim lives):
         - `Registry "race:fake-rsv-7"` → `won=1 lost=1`, then NextJoinFacts Q8 → `set`, then the Toast log arm, then `Invoke("Rejoin", "<name>")` → `started` (the profile is still G).
         - Within 6 s:
           - the console shows `[HF-M5] Reserve u=9000000020 ok=true`, `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=false` and `[HF-M5] Unfreeze u=<UserId> why=Claim`, with no Teleport line;
           - the read shows `handoff= busy=false voyages=1 fake=n=6` and `refused=Claim`, and ends `partyCalls=5 party=ready,0,true`;
           - the Toast read contains `36`;
           - `peek:fake-rsv-7` → `members=3 claims=2 free=0 code=set`;
           - DataState is Ready.
=======
       - **PA8, a refused party berth.** The racer's claim lives only ClaimSeconds, so the race, the Rejoin and the reads share one chunk:
         - NextJoinFacts Q8 → `set`, then the Toast log arm, then this one Server chunk. It runs the race, the Rejoin (the profile is still G) and the reads within about 7 s.
           ```lua
           local hooks = game:GetService("ServerStorage").DevHooks
           local name = "<name>"
           local race = hooks:Invoke("Registry", name, "race:fake-rsv-7")
           local rejoin = hooks:Invoke("Rejoin", name)
           task.wait(6)
           return table.concat({
           	race,
           	rejoin,
           	hooks:Invoke("Registry", name, "peek:fake-rsv-7"),
           	hooks:Invoke("Voyage", name),
           }, " | ")
           ```
         - Expect `won=1 lost=1 | started | members=3 claims=2 free=0 code=set | <Voyage read>`. The Voyage read shows `handoff= busy=false voyages=1 fake=n=6` and `refused=Claim`, and ends `partyCalls=5 party=ready,0,true`.
         - Then:
           - the console shows `[HF-M5] Reserve u=9000000020 ok=true`, `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=false` and `[HF-M5] Unfreeze u=<UserId> why=Claim`, with no Teleport line;
           - the Toast read contains `36`;
           - DataState is Ready.
>>>>>>> REPLACE

### N10 — PA9: poll from before the hand, self-timed reads
<<<<<<< FIND
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q9 → `set`, then Rejoin with P0 → `started`. Then, at once, run this Server chunk:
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
         - Within 5 s:
           - the read shows `handoff=Sailing busy=true fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed` and ends `partyCalls=6 party=ready,1,false`;
           - the console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`.
         - Run the Toast log arm. Wait until os.clock() − t0 ≥ 48, in Server waits of at most 10 s each.
           - The hand began at most 0.25 s before t0, and the watchdog ticks at `Voyage.CheckHz` (4), so the Timeout has fired by t0 + 45.5.
           - The reads below must still land before t0 + 58. That holds: the announce follows the hand's start, so u_ and the pre-claim live until at least t0 + 59.75.
         - Then, in one Server chunk that returns the three DevHooks reads (Voyage, `peek:fake-rsv-8`, `member:<UserId>`) and lands before os.clock() − t0 = 58:
           - the console shows `[HF-M5] Unfreeze u=<UserId> why=Timeout`;
=======
         - `VoyageFake "Succeed"` → `script n=1`, then NextJoinFacts Q9 → `set`, then this one Server chunk. It rejoins with P0 itself, so it polls from before the hand exists:
           - it answers `late` if its first read already shows `busy=true`;
           - it polls the Voyage read every 0.25 s, for at most 6 s;
           - at the first read with `busy=true` (the hand and its watchdog have begun), it notes t0 = os.clock();
           - it waits 3 s and returns t0 with a fresh Voyage read. That returned read is the read below.

           Note t0. `late`, `no hand` or `rejoin …` is a HIGH; stop and report.
           ```lua
           local hooks = game:GetService("ServerStorage").DevHooks
           local name = "<name>"
           local P0 = '{"tutorialComplete":true,"fightComplete":true,"stats":{"chestsBanked":0,"valueBanked":0,"voyagesBanked":0}}'
           local rejoin = hooks:Invoke("Rejoin", name, P0)
           if rejoin ~= "started" then
           	return "rejoin " .. tostring(rejoin)
           end
           if string.find(hooks:Invoke("Voyage", name), "busy=true", 1, true) then
           	return "late"
           end
           local start = os.clock()
           while os.clock() - start < 6 do
           	task.wait(0.25)
           	if string.find(hooks:Invoke("Voyage", name), "busy=true", 1, true) then
           		local t0 = os.clock()
           		task.wait(3)
           		return string.format("t0=%.2f %s", t0, hooks:Invoke("Voyage", name))
           	end
           end
           return "no hand"
           ```
         - The returned read shows `handoff=Sailing busy=true fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed` and ends `partyCalls=6 party=ready,1,false`. The console shows `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`.
         - Run the Toast log arm. Then use Server waits of at most 10 s each until os.clock() − t0 ≥ 39.
           - The hand began at most about 0.25 s before t0, so the Timeout fires by t0 + 45.3.
           - u_ and the pre-claim are written at announce, at or after the hand's start. They live ClaimSeconds by os.time() (1 s granularity), so at least until t0 + 58.75. The read chunk lands between t0 + 48 and t0 + 58.
         - Then run this Server chunk, with t0 set to the value the first chunk returned. It waits to t0 + 48 itself, so no turn gap sits between the wait and the reads. `early <s>` means wait and run it again. `LATE` means stop play and run session PA again from PA0, as in PA5b's restart rule.
           ```lua
           local hooks = game:GetService("ServerStorage").DevHooks
           local name = "<name>"
           local t0 = 0 -- the t0 the first chunk returned
           local left = t0 + 48 - os.clock()
           if left > 9 then
           	return string.format("early %.1f", left)
           end
           if left > 0 then
           	task.wait(left)
           end
           local at = os.clock() - t0
           local userId = game:GetService("Players")[name].UserId
           return string.format(
           	"at=%.2f%s | %s | %s | %s",
           	at,
           	if at >= 58 then " LATE" else "",
           	hooks:Invoke("Voyage", name),
           	hooks:Invoke("Registry", name, "peek:fake-rsv-8"),
           	hooks:Invoke("Registry", name, "member:" .. userId)
           )
           ```
         - Expect `at=<48 to 58> | <Voyage read> | <peek> | <member>`, and:
           - the console shows `[HF-M5] Unfreeze u=<UserId> why=Timeout`;
>>>>>>> REPLACE

### N11 — decisions.md bullet
<<<<<<< FIND
and never opens a second record beside it. A member who is not graduated gets its own harbor instead.
=======
and never opens a second record beside it. It is re-routed without the party instead: a graduated member stays, and any other gets its own harbor.
>>>>>>> REPLACE

### N12 — L9 9a: the second decider's ok
<<<<<<< FIND
        - the other's `[HF-M5] Party u=<Y> ok=- here=0 playing=0 harbor=local rank=2`, with `route=JoinHarbor/PartyHarbor`;
=======
        - the other's `[HF-M5] Party u=<Y> ok=<true|false|-> here=0 playing=0 harbor=local rank=2`, with `route=JoinHarbor/PartyHarbor` (ok=- for a graduated member, or when the record already existed before its gather);
>>>>>>> REPLACE

### N13 — Risk Areas: reachable but not drilled
<<<<<<< FIND
a reservation that throws, and a departed member who is not graduated (ReserveSolo/Ungraduated beside the live record). The reviewer's case walk covers them.
=======
and a reservation that throws. Reachable but not drilled, because it would shift every later counter: a departed member's re-route without the party (ReserveSolo/Ungraduated beside the live record, or Stay/Graduated when graduated). The reviewer's case walk covers them.
>>>>>>> REPLACE

### N14 — Risk Areas: forget is not atomic
<<<<<<< FIND
  - There is no data risk. forget itself removes u_ only while u_ still names the record's harbor.
=======
  - There is no data risk. forget itself removes u_ only while u_ still names the record's harbor.
  - forget's check-then-remove is not atomic, because MemoryStore has no conditional remove. A u_ written by a later voyage within one registry round trip (plus call()'s retry backoff) can still be removed. A failed read keeps the announce-time u_ until its ClaimSeconds. Both are the same transient listing miss.
>>>>>>> REPLACE

=== DECISION SUMMARY R3 ===
Basis: I have no Studio access. I checked findings 1, 3 and 8 against the doc's own route code: the R2 row is `if facts.graduated ~= true or facts.partyJoiningGraduated ~= true then return ROUTE.ReserveParty`, joiningGraduated defaults to true, and the follow and graduation rows are as quoted. The Studio results (the loadstring runs, StyLua, Selene, mirror-gate, chunk compiles) are the verifiers' quoted reads, and I rely on them.
1. [MEDIUM] r2-code, override sends a graduated departed member into a solo harbor: FOLD (N3, N4, N5, N1, N2, N7, N11, N13). The doc's route confirms the graduated and partyJoiningGraduated=false case. I used the verifier's clone form so `facts` is never mutated; it is function-local, so the headroom is unchanged. SoloReason is removed: grep shows no other reader.
2. [LOW] r2-code, forget's read-then-remove is not atomic: FOLD (N14). Doc only; MemoryStore has no conditional remove.
3. [MEDIUM] r2-safety, the same defect: FOLD the re-route via N4. I rejected only its in-place `facts.partyId = ""` form in favour of finding 1's gate-checked clone, which gives the same outcome. I put the departed-graduated case into the reviewer walk (N7) rather than an X1 row: the re-route lives in decideJoin, not in route, and route({graduated=true, partyId=""}) → Stay/Graduated is already an X1 row. Line 1406 does not carry the claim, so I edited 1436 instead.
4. [LOW] r2-safety, forget is not atomic and a failed read keeps u_: FOLD (N14, both parts in one line).
5. [HIGH] r2-drills, PA5 to PA5b cannot fit in 60 s: FOLD (N8). The verifier's chunk is used verbatim, with the split fallback, a single console read and the reworded restart rule. Q5b and G match the Terms byte for byte.
6. [HIGH] r2-drills, PA9's t0 bound and the turn gap: FOLD (N10). The first chunk rejoins with P0 and polls from before the hand. The second chunk waits to t0+48 itself and flags `LATE`. The window note is corrected to t0+45.3 and t0+58.75.
7. [MEDIUM] r2-drills, PA8 and the other claim and u_ reads outlive ClaimSeconds: FOLD (N9, N6). The Terms rule is narrowed to reads that expect a live claim or u_, with PA9 exempt (its reads land at t0+48 or later, past 50 s by design), so the rule cannot contradict PA9.
8. [MEDIUM] r2-drills, the same defect, fixed with explicit branches and GraduatedReason: REJECT the form, FOLD the intent. Re-routing with the party removed gives the same Stay/Graduated or ReserveSolo/Ungraduated outcome without a new PARTY constant, and it stays equal to cycle 15's route by construction.
9. [LOW] r2-drills, L9 9a second decider's ok: FOLD (N12).
10. [LOW] r2-drills, two DataState edges: FOLD (inside N8).
11. [LOW] r2-drills, 1374 and 17412 disagree: FOLD (N13, plus N1 wording).
12. [LOW] r2-drills, restart rule omits attributes and render gate: FOLD (inside N8).
Unchanged: PlayerSchema, PlayerData, Main and TeleportPort stay byte-identical. The slice stays dark on live servers (every edit is after onJoin's `_live` return, or doc and drill only). Headroom and part budget are unchanged.

=== WAITING ON AIDEN ===
- None

PATCHES COMPLETE