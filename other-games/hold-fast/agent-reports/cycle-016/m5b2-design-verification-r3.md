# Cycle 16 M5b2 design, round 3: verifier findings on the R2 changes (workflow wf_f96e32ac-00f)

The architect folded these into the R3 list (roblox-architect-r3.md); its DECISION SUMMARY R3 gives every FOLD/REJECT.

## r2-code: NEEDS FIXES (2)

1. [MEDIUM] architecture.patched2.md 7423-7428 (Script Modifications, Cycle 16, MatchmakingService step 11, decideJoin: the R2 override before the Join trace) and 6928 (PARTY.SoloReason); rebuilt r3/fmt/MatchmakingService.luau 1042-1047. The same claim is in the prose at 1375, 1436, 7496, 14202, 14442 and 17412.: The R2 override turns every ReserveParty into ReserveSolo/"Ungraduated" whenever this server's live record exists. The comment and the changelog assume only a member who is not graduated gets there, but that is false. MatchmakingRules.route also returns ReserveParty for a GRADUATED player whose record is hidden (departed) when an ungraduated party member here is still joining (`graduated ~= true or partyJoiningGraduated ~= true`). I proved it in Studio on the rebuilt rules: {graduated=true, partyId="party-1", partyRecord=false, partyRank=0, partyPlaying=0, partyJoiningGraduated=false} → ReserveParty/Party, and X1 row 9 says the same. The failing case: a graduated member who sailed from this server's live record (sent, then teleport failed and they rejoin; departed is keyed by UserId) rejoins within RecordSeconds while an ungraduated party member is still joining here. The override then sends this graduated player on an unrequested voyage into a fresh solo reserved harbor, and the Join line says route=ReserveSolo/Ungraduated. M5b's default for a graduated player is Stay/Graduated, and the doc itself says the override applies "M5b's default instead", and that a graduated player is never sailed out by a party row. There is no data risk, because every send is still behind beginHandoff. It is dark until M5g, and Studio cannot reach it: no drill has a departed graduated player with an ungraduated AtJoining member, and PA5b's Q5b has here=0.
   FIX: Replace the override in decideJoin with M5b's actual default, the route with the party removed, and drop the now-unused PARTY.SoloReason row:

	if outcome == MatchmakingRules.Route.ReserveParty and liveRecord(partyId) ~= nil then
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default instead, the route without the party (a graduated player stays, any other gets a
		-- harbor of its own). No yield.
		local solo = table.clone(facts)
		solo.partyId = ""
		outcome, why = MatchmakingRules.route(solo)
	end

and delete `	SoloReason = "Ungraduated", -- M5b's ReserveSolo reason (a member who sailed from the live record)` from PARTY.

This is equivalent to cycle 15's route: the 746,496-row sweep shows partyId "" routes exactly as as-built cycle 15. Here partyRecord is false and partyPlaying is 0, so no follow row could have fired before ReserveParty. The result is therefore Stay/Graduated for a graduated member and ReserveSolo/Ungraduated otherwise. A Stay falls through to `return false`, because record is nil and why is not PartyHarbor. `solo` is function-local, so the top-level headroom stays 115. Checked on a scratch copy (r3/fix, r3/gmfix): StyLua --check clean, Selene 0/0, mirror-gate PASSED with 0 findings.

Doc text: at 1375, 1436 ("a member who is not graduated gets M5b's own harbor"), 7496, 14202, 14442 and 17412, add "a graduated one stays (Stay/Graduated)" next to each ReserveSolo/Ungraduated mention.

2. [LOW] architecture.patched2.md 6719-6724 (HarborRegistry.forget, R2); rebuilt r3/fmt/HarborRegistry.luau forget: The conditional forget is a read (getValue) followed by a separate RemoveAsync, which is not atomic. A later voyage's u_ written between the two calls is still deleted. The window is one MemoryStore round trip, plus call()'s retry backoff when throttled. The effect is the same transient "friends miss this player until the next refresh" already accepted for withdraw in Risk Areas (17427-17429). MemoryStore has no conditional remove, so nothing better exists cheaply. There is no data or safety impact.
   FIX: No code change. Extend the Risk Areas entry at 17427-17429 by one line: "forget's check-then-remove is not atomic: a u_ written by a later voyage within one registry round trip can still be removed (same transient miss)."

Verified:
- Rebuild: I reused round 2's r2/apply.py and r2/apply_ms.py, unmodified except for the doc path, in r3/apply.py and r3/apply_ms.py. Every old doc block range is remapped to patched2 through a difflib line map in r3/linemap.py; a block's end is mapped as the line before the next unchanged line, so R2 lines inserted at a block's end are kept. Result: 'anchors: all exactly once' and 'MS anchors: all exactly once' against mirror 15c (f2e5cc0; r2/base is byte-identical to gamemaster/src-mirror). Output is in r3/src/, and the StyLua-formatted copy is in r3/fmt/.
- diff r2/src → r3/src matches R2's code hunks exactly and nothing else changed. Balance, Content, FriendsPort and MatchmakingRules are byte-identical to round 2. HarborRegistry changes only in forget(userId, psid), which is conditional on the psid. MatchmakingService changes: PARTY.SoloReason; the `_joinWritable` state line; partyHandDone and reserveParty pass the psid to forget; the startReservation throw handler (returns when Ready, otherwise Failed plus withdraw when psid is set and not landed); localPartyFacts and the gather poll use `_joinWritable`; decideJoin's first statement sets `_joinWritable`; the ReserveParty→ReserveSolo override sits before the Join trace; clear sets `_joinWritable[player] = nil`.
- --!strict by reading, since no luau-analyze is installed. Every name exists: VOYAGE.OutcomeNew/OutcomeLoaded (78-79), HarborRegistry isText (92), getValue (244), removeValue (282) and USER_PREFIX, and userValue has a psid field. Every forget and withdraw call passes a narrowed `string` psid (a local plus a `~= nil` guard, or reserve's checked return). partyIdOf returns `string`, so liveRecord(partyId) type-checks. `outcome, why` are reassignable string locals. Main calls onJoin only after a `player.Parent == Players` check with no yield in between, and decideJoin sets `_joinWritable` before any yield, so no stale key survives a leave (clear nils it, including on a DevHooks Rejoin).
- Studio Edit only (studio 65a174e4-...; get_studio_state: Edit). Each rebuilt Source was reconstructed in Studio from the live mirror-15c Source plus diff ops. Byte count and a checksum were checked against r3/fmt (Studio base byte lengths 34734/27936/3227/27921/7726/39991 equal the mirror). Each was compiled with loadstring and never called, except the pure Balance, Content and MatchmakingRules and a pure awayRows cut.
- Top-level local headroom (padding binary search). MatchmakingService: 115, against 132 for the base; it must be at least 100 and the doc's +110 fits. MatchmakingRules: 188 (base 191). FriendsPort: 179 (base 187). HarborRegistry: 123 (base 123). Balance: 195. Content: 163. MatchmakingService is 1,765 lines formatted, and the doc says about 1,770.
- StyLua 2.5.2 --check (gamemaster/stylua.toml) is clean on all 6 formatted files. The only content change from formatting: the doc's two-line `_joinWritable[player] = ... or ...` is joined onto one line, which is expected under the doc's Formatting note. Selene 0.29.0 (std roblox) reports 0 errors and 0 warnings on all 6, and a sanity file confirms it flags unused and undefined variables.
- node T-Interactive/pipeline/foreman.mjs mirror-gate on r3/gm (the whole 45-script tree with the 6 rebuilt files, foreman.json, selene.toml, stylua.toml and releases/.schema-snapshot.json): MIRROR GATE PASSED with 0 findings. remote-audit: 9 handlers and 9 callers. exploit-lint, content-lint, selene and stylua: 0. schema-guard: PlayerSchema v2, hash 36631f4f719c5d56, unchanged. The repo's reports/last-gate.json is untouched.
- X1 (the doc chunk verbatim, run on the rebuilt rules): 0 failed (45 route rows, 13 needsPartyFacts rows, plus the Route.ReserveParty check). V1 (the doc chunk): 0 failed on both the rebuilt and the base module. Regression sweep: 0 of 746,496 differ (3^6·2^8 no-party fact combinations × 4 invalid party ids, against base cycle-15 route). needsFollowFacts is the same on 72 of 72 inputs.
- X2 (the doc chunk, with Balance and Content rebuilt and called): party=5,6,60 friends=60 join=5 enabled=false messages=36 idx=36,35 text=Your party's harbor is full ⛵, exactly as the doc expects. X3 (the doc chunk, on the rebuilt awayRows and isUserId cut): 0 failed.
- Live-safety greps over the full tree, comments included, are identical to round 2's tree (same hit sets). SocialService, PartyId and GetPartyAsync appear only in FriendsPort. TeleportService and ReservedServerAccessCode appear only in TeleportPort. MemoryStoreService appears only in HarborRegistry. There is no raw :SetAsync, :UpdateAsync, :RemoveAsync or :GetAsync, no loadstring, no TODO, and no bare wait(), spawn() or delay(). The new code is reachable only after onJoin's `_live` guard, and HarborRegistry.forget returns early while dark.
- R2 behaviour walk. `_joinWritable`: a Failed or Newer peer now counts as neither joining nor loading, which closes the resolve-then-yield window. A Loaded or New peer counts from the first statement of its decideJoin. The poll waits only for peers that have not reached decideJoin. Throw handler: a pre-Ready throw fails the record, so waiting hands finish VoyageFailed, and the harbor is withdrawn when psid is set and nothing landed (no hand sends before Ready); a post-Ready throw leaves the hands alone. forget is conditional on the psid. These behave as designed. The withdraw that still removes u_<first> unconditionally is the LOW the doc already accepts (17427-17429).
- Scratch only: everything is under scratchpad/c16design/r3 (src, fmt, gm, fix, gmfix, apply scripts, gen2.py/gen3.py, the S_*.luau chunks). No repo edits, no git writes, no play, and nothing was created, edited or destroyed in Studio.

## r2-safety: NEEDS FIXES (2)

1. [MEDIUM] architecture.patched2.md 7424-7428 (decideJoin, the R2 override before the Join trace; R2 patch M24), with 6928 (PARTY.SoloReason): The override sends a graduated player into an unrequested solo harbor, and its trace says Ungraduated. The override assumes only an ungraduated departed member reaches ReserveParty, and DECISION SUMMARY R2 item 5 says 'PA5b is unaffected, because it uses G, which is graduated'. That assumption is wrong. route returns ReserveParty when `graduated ~= true OR partyJoiningGraduated ~= true`. So take a graduated member who sailed from this server's live record (record.departed, so the record is hidden) while an ungraduated party member here is still joining (its _joinWritable is true). That member gets ReserveParty/Party, and the override then turns it into ReserveSolo/Ungraduated. I ran the doc's patched route as a pure loadstring in Studio Edit: graduated=true, partyRecord=false, partyPlaying=0, partyJoiningGraduated=false → ReserveParty/Party. Three things go wrong. (1) A graduated player is sent alone to a new private harbor. Possible cases: it sailed out to the open sea from the party harbor (L9c) and landed back here, or it was a Timeout-after-send member that rejoined. M5b's invariant is graduated → Stay, and the changelog says 'A graduated player's open-sea voyage is never pulled back'. Both are broken. (2) The party splits: the joining ungraduated member sees the record and goes to the party harbor, while the graduated member goes to a different harbor. (3) The Join line prints 'Ungraduated' for a graduated player, which corrupts L9 evidence. This is not partyFull's behaviour: partyFull gives a graduated player Stay. No data risk or dupe, and it does not yield. The window is narrow but reproducible in Studio: run the PA5 leave-after-send, then within 60 s set a same-id NextJoinFacts with a 'joining' member whose graduated is false, and Rejoin with G. No drill covers it.
   FIX: Replace the override with a re-route that drops the party, which gives M5b's own default. A graduated player gets Stay/Graduated; an ungraduated one gets ReserveSolo/Ungraduated. The follow rows evaluate exactly as before (they already failed to match, since ReserveParty comes after them), and route is pure, so there is no yield. The snippet compiles (loadstring, Studio Edit), and the re-routed facts return Stay/Graduated and ReserveSolo/Ungraduated respectively.
```lua
	if outcome == MatchmakingRules.Route.ReserveParty and liveRecord(partyId) ~= nil then
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default without the party instead (graduated: Stay/Graduated; otherwise
		-- ReserveSolo/Ungraduated). route is pure: no yield.
		facts.partyId = ""
		outcome, why = MatchmakingRules.route(facts)
	end
```
Then apply these doc edits:
- Delete `SoloReason = "Ungraduated", …` from PARTY (6928). It is now unused.
- In the decideJoin note (7496), the reviewer bullet (14202), changelog 1375 and 1406, Risk Areas 17412 and the decisions.md bullet (~14443), replace "a member who is not graduated is turned to ReserveSolo/Ungraduated" with "a departed member is re-routed without the party: graduated → Stay/Graduated, otherwise ReserveSolo/Ungraduated".
- Add an X1 row or a reviewer-walk line for the departed-graduated case: route({graduated=true, partyId="", partyJoiningGraduated=false, …}) → Stay/Graduated.

2. [LOW] architecture.patched2.md 6711-6721 (HarborRegistry.forget, R2 patch M13): The conditional forget reads, then removes, in two separate MemoryStore calls, and MemoryStore has no atomic conditional delete. Two consequences. (a) A new u_ written between the GetAsync and the RemoveAsync (including RemoveAsync's retry backoff) is still deleted. (b) If the read fails (bucket empty or error), getValue returns nil and the announce-time u_ is kept until its ClaimSeconds (60 s) TTL. Before R2, forget at least attempted the remove. Both windows are sub-second to a few seconds. Both are transient listing inaccuracy with no data risk, the same class as the accepted 'late withdraw drops a newer u_' LOW.
   FIX: No code change needed. Optionally extend the Risk Areas 'late withdraw' LOW with one line: "forget's read-then-remove is not atomic; a u_ rewritten inside that window, or a failed read (u_ kept until ClaimSeconds), is the same transient listing miss."

Verified:
- Diffed architecture.patched.md against architecture.patched2.md (147+/60-; scratch r3/diff.txt) and read every R2 code hunk against mirror 15c: MatchmakingService.luau (1,195 lines), HarborRegistry.luau, PlayerData.luau, MatchmakingRules.luau and Main.server.luau.
- _joinWritable is set before any yield. Main.joinData checks `player.Parent ~= Players` and then calls `pcall(MatchmakingService.onJoin, …)` with no yield in between. onJoin's `_live` check and the pcall do not yield, and the assignment is decideJoin's first statement, before publishGraduated, which does not yield either. So the entry is written only while the player is present, PlayerRemoving's clear always runs after it, and a departed Player never leaves an entry behind.
- _joinWritable is cleared on every leave path. Main.leave always calls MatchmakingService.clear through safeCall, both on a real PlayerRemoving and in DevHooks devRejoin, which awaits leave before join. clear sets `_joinWritable[player] = nil`. A Rejoin's new decideJoin writes a fresh value only after its own load, and during that load the peer reads nil, so the poll treats it as loading. No entry from a previous join survives a Rejoin.
- A Failed or Newer peer is never counted. localPartyFacts counts only `_joinWritable[peer] == true`, and the poll waits only on nil. PlayerData resolves a Failed load with hadError to defaults and then yields in bestEffortUnlock; that is round 2's window, and it now lies before decideJoin, so nothing writes the flag during it. A non-writable decideJoin never yields: route returns Stay/NotSaving, which is in FINAL_REASONS, so needsFollowFacts and needsPartyFacts are both false (Studio: needsPartyFacts("NotSaving","p") = false). So `_joinWritable = false` and `_decided = true` appear in one resumption, and that peer counts as playing (PartyHere), as the Risk text claims.
- The startReservation throw handler is correct. reserveParty sets state Ready with no statement able to throw after announce, apart from closeIfIdle's spawn. A throw before Ready happens while every JoinParty hand is still in the `state == Reserving` loop, so no hand has sent, `landed` is false in live code (only devSeedRecord seeds true), and withdraw(psid, first) removes s_, h_ and u_ when anything was announced. The waiting hands then see Failed, finish with VoyageFailed and call endHandoff, so nobody is left frozen. A throw after Ready returns without touching state, so no hand past the wait is failed. closeIfIdle returns early on a non-Ready state, so withdraw never runs twice.
- Conditional forget, end-before-psid: partyHandDone sets firstFailed and spawns no forget, since psid is nil. After announce writes u_, reserveParty's `if record.firstFailed` calls forget(first, psid), which removes it. End during announce: partyHandDone spawns forget(first, psid). That forget removes u_ if the u_ already names psid, and otherwise keeps it, and the post-announce forget then removes it. A u_ from a later voyage, which names a different psid, is kept. The reserver's u_ never outlives it beyond the Risk-accepted withdraw and TTL windows.
- The override adds no yield: liveRecord is a pure table and os.clock check, and route is pure. It fires only when localPartyFacts hid a live record, that is, for a departed member, because a visible record returns at the record row before ReserveParty. After it, the ReserveParty branch is skipped, `record` is nil and why is not PartyHarbor, so the ReserveSolo target is reached and `_parties[partyId]` is never replaced.
- Studio Edit (65a174e4-…), read-only. I extracted the doc's patched route, partyFull and needsPartyFacts verbatim (scratch r3/MatchmakingRules.patched.luau and r3/mini.luau), compiled them with loadstring and called them. These are pure, with no engine service. Results: departedGrad=ReserveParty/Party (the defect's trigger), departedGradRerouted=Stay/Graduated, departedUngrad=ReserveParty/Party, departedUngradRerouted=ReserveSolo/Ungraduated, PA5b=Stay/Graduated (PA5b's own expectation holds), notSaving=Stay/NotSaving. The forget, startReservation and replacement-override snippets all compile.
- PlayerData stays byte-identical. Its beginHandoff, endHandoff and get semantics fit the R2 code: get returns a profile only once the session is RESOLVED; beginHandoff refuses non-New/Loaded sessions; and endHandoff after a refused or ended handoff only unfreezes.
- Apart from the MEDIUM override defect, round 2's group-handoff-safety PASS still holds after R2. R2's _joinWritable, the throw handler and the conditional forget close round 2's LOW findings 1, 3 and 4 without new safety regressions, and the withdraw LOW stays accepted. No Studio play was started, nothing was edited, there were no git writes, and scratch files went only under c16design/r3/.

## r2-drills: NEEDS FIXES (8)

1. [HIGH] architecture.patched2.md 14310-14335 (PA5 and PA5b; the restart-from-PA0 rule): PA5b must reach its decideJoin before the PA5 record expires: liveRecord drops a record with open==0 once os.clock() >= expiresAt, and expiresAt is PA5's first decision + Party.RecordSeconds (60 s). As written, about 8 separate MCP calls sit between PA5's first Rejoin and PA5b's Rejoin: the Voyage read, the console, the DataState/Rejoin chunk, the Voyage read, the console, peek, member, NextJoinFacts Q5b, then Rejoin G. Each call carries the orchestrator's turn latency (about 5-15 s), so 60 s is very likely exceeded. Then the read ends party=- and the R2 rule restarts all of session PA (about 70 rounds) from PA0, which will usually overrun again. The pass lines are right, but the drill as sequenced is not executable inside its own window.
   FIX: Replace PA5's 'Rejoin → started', its 'Within 5 s' reads, the DataState chunk and PA5b's NextJoinFacts/Rejoin/read with one Server chunk. Keep `VoyageFake "Succeed"` → `script n=1` and NextJoinFacts Q5 → `set` as separate calls before it. The chunk was compile-checked with loadstring in Studio and runs about 17 s. If the MCP cuts long chunks, split it at `PA5b facts` and run the second half at once (one gap, still under 60 s).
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
Expected lines, unchanged from the doc:
- PA5 rejoin `started`;
- PA5 read `handoff=Sailing busy=true voyages=1 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed … partyCalls=5 party=ready,1,false`;
- PA5 leave rejoin `started`;
- PA5 leave read `handoff= busy=false voyages=0 … party=-`;
- PA5 peek `members=0 claims=1 free=3 code=set`;
- PA5 member `psid=fake-rsv-6 fresh=true`;
- PA5b facts `set`;
- PA5b rejoin `started`;
- PA5b read `handoff= busy=false voyages=0 … fake=n=6 … partyCalls=5 party=ready,0,true`.

Then one get_console_output for PA5's and PA5b's Party/Join lines. Reword the restart rule to: "A PA5b read ending `party=-` means PA5b decided more than 60 s after PA5's first decision (the chunk's @ stamps show it). Stop play, confirm Edit, set the four session attributes again (G with today's <today>), pass the render gate, and run session PA again from PA0."

2. [HIGH] architecture.patched2.md 14351-14382 (PA9: the polling chunk, the t0 bound and the t0+48..58 read): 1. R2 says "The hand began at most 0.25 s before t0". That holds only if the polling chunk's first read sees busy=false. The chunk is a separate MCP call made after the Rejoin returned `started`, and the hand starts well under 1 s after that (Memory load, no gather yield for Q9). So the first poll almost always already sees busy=true, and t0 = that poll time, which is X seconds (the orchestrator's turn latency, about 5-15 s) after the hand began.
2. u_<UserId> and 9000000021's pre-claim are written at announce, which is at or after hand start, and expire ClaimSeconds (60) later. The os.time() granularity of HarborRegistry.now() costs up to 1 s more. So they can expire as early as t0 − X + 59, while the reads may land up to t0+58. With X ≥ about 1 s, the bound fails: `member:<UserId>` → absent and the peek shows `claims=0 free=4`. That is a spurious FAIL on a correct build.
3. The step "wait until ≥ 48, then one chunk that lands before 58" also leaves a turn gap of up to about 15 s between the last wait call and the read chunk. Nothing in the doc controls that gap.
(The Timeout bound is fine: hand start ≤ t0, so the Timeout fires by t0+45.3.)
   FIX: Replace PA9's 'Rejoin with P0 → started. Then, at once, run this Server chunk' and its chunk with: "`VoyageFake \"Succeed\"` → `script n=1`, then NextJoinFacts Q9 → `set`, then this one Server chunk. It rejoins with P0 itself and polls from before the hand exists. Note t0. `late`, `no hand` or `rejoin …` is a HIGH; stop and report."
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
Replace the reads after the wait with this chunk. Set t0 to the value the first chunk returned. Run it after earlier Server waits of at most 10 s bring os.clock() − t0 to 39 or more. It waits to t0+48 itself, so no turn gap sits between the wait and the reads.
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
`early <s>` means run it again after a wait. `LATE` means stop and run session PA again from PA0. Both chunks compile (loadstring in Studio). Correct the window note to: "The hand began at most about 0.25 s before t0, so the Timeout fires by t0 + 45.3. u_ and the pre-claim are written at announce, at or after the hand's start, and live ClaimSeconds by os.time() (1 s granularity), so at least until t0 + 58.75. The read chunk lands between t0 + 48 and t0 + 58."

3. [MEDIUM] architecture.patched2.md 14343-14350 (PA8; the same 60 s pattern applies to PA2's and PA3's after-reads): PA8's peek expects `members=3 claims=2 free=0`. claims=2 counts the racer's claim, and that claim lives only ClaimSeconds (60 s, os.time granularity) from the `race:fake-rsv-7` call. As written, race → NextJoinFacts → Toast arm → Rejoin, then four reads (console, Voyage, Toast, peek): about 7 MCP turns, so the peek can land after 60 s and read `claims=1`. The refusal itself stays robust, because members 3 + 9000000020's claim still fill the cap. Only the claims=2 pass line is at risk. PA2's `peek:fake-rsv-2 claims=1` and `member:9000000013 fresh=true`, and PA3's `claims=4`, likewise need their reads within 60 s of the step's announce.
   FIX: PA8 becomes: "NextJoinFacts Q8 → `set`, then the Toast log arm, then this one Server chunk (race, Rejoin and the reads within about 7 s). Expect `won=1 lost=1 | started | members=3 claims=2 free=0 code=set | <Voyage read>`, the read showing `handoff= busy=false voyages=1 fake=n=6` and `refused=Claim` and ending `partyCalls=5 party=ready,0,true`. Then the Toast read (contains `36`), the console lines as listed, and DataState Ready."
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
This chunk compiles. Add to session PA's Terms: "Every Registry peek or member read in PA1-PA10 is taken within 50 s of that step's Rejoin (claims and u_ live ClaimSeconds from the announce): take the step's Voyage read and Registry reads in one Server chunk."

4. [MEDIUM] architecture.patched2.md 7423-7428 (decideJoin's R2 route override) and 7496, 14244, 1374, 1427 (its prose): The override turns every ReserveParty outcome into ReserveSolo/Ungraduated whenever a live record exists. But route() also returns ReserveParty for a graduated player when partyJoiningGraduated ~= true (X1 rows 7 and 9: a graduated member with an ungraduated peer still joining). So a graduated member who sailed from the live record would be sent into a fresh solo harbor, with the reason "Ungraduated". That is an unrequested teleport for a graduated player, against the design's own rule ("graduated: Stay"; "a party row must never sail them back") and against the override's comment. The case is rare (in practice a Timeout-after-send member who re-joins this server), and no drill covers it.
   FIX: Add `GraduatedReason = "Graduated", -- M5b's Stay reason for a graduated player` to PARTY. Replace the override with:
```lua
	if outcome == MatchmakingRules.Route.ReserveParty and liveRecord(partyId) ~= nil then
		-- [cycle 16] Only a member who sailed from this server's live record gets here (the record is
		-- hidden from it). It never opens a second record beside the one its party uses: M5b's
		-- default instead (graduated: Stay; otherwise a harbor of its own). No yield.
		if facts.graduated == true then
			outcome, why = MatchmakingRules.Route.Stay, PARTY.GraduatedReason
		else
			outcome, why = MatchmakingRules.Route.ReserveSolo, PARTY.SoloReason
		end
	end
```
In the prose at 1427, 7496, 14244 and the step-8 decision row, change "a member who is not graduated gets its own harbor" to "M5b's default: graduated, Stay/Graduated; otherwise ReserveSolo/Ungraduated".

5. [LOW] architecture.patched2.md 17350 (L9 9a, optional F9 reads): The second decider's line is given as `ok=- here=0 playing=0 harbor=local rank=2`. In the 9a timing, B's decision begins while A's gather polls for it. If B is not graduated, B's gather often reaches its first localPartyFacts before A's next 0.25 s poll tick has created the record. B then calls partyAway (live, yields), and B's Party line shows `ok=true` or `ok=false` with `harbor=local rank=2`. R2 widened only the first decider's ok.
   FIX: Change to: "the other's `[HF-M5] Party u=<Y> ok=<true|false|-> here=0 playing=0 harbor=local rank=2`, with `route=JoinHarbor/PartyHarbor` (ok=- for a graduated member, or when the record already existed before its gather)".

6. [LOW] architecture.patched2.md 14318 (PA5 chunk notes): "The client's DataState edge to Ready sends one Harbor_FriendHint" is inexact. The manual Ready replicates during the Rejoin's release, because the Memory store yields with task.wait(). The Rejoin's load then sets Loading, and markReady sets Ready again. That is two edges, so up to two hints (the second may be rate-limited). Nothing asserts on it.
   FIX: "Each client DataState edge to Ready (the manual one, and markReady after the Rejoin) sends a Harbor_FriendHint. PA5 reads no friendCalls."

7. [LOW] architecture.patched2.md 1374 vs 17412 (Risk Areas MEDIUM 'real party paths'): Line 1374 says the departed-ungraduated ReserveSolo/Ungraduated case "is reachable but not drilled". The Risk Areas rewrite lists it under "Also not reachable in Studio".
   FIX: In Risk Areas: "…a reservation that throws; and, reachable but not drilled (it would shift every later counter), a departed member's override (ReserveSolo/Ungraduated, or Stay/Graduated when graduated). The reviewer's case walk covers them."

8. [LOW] architecture.patched2.md 14335 (restart rule): "Stop play, confirm Edit, and run session PA again from PA0" does not say to restore the session attributes. Dev attributes are cleared after play stops (line 14041), and G's <today> must be recomputed. The render gate must also pass again.
   FIX: Covered by the PA5 replacement text: "…set the four session attributes again (G with today's <today>), pass the render gate, and run session PA again from PA0."

Verified:
- Diff R1→R2 read in full (147+/60-); every changed drill/doc line traced against patched2's cycle-16 code and mirror 15c (Main DevHooks 505-520, devRejoin/leave/finishJoin, MatchmakingService runVoyage/finish/attempt/onHeartbeat/devVoyage 1114-1134, TeleportPort fake, HarborRegistry claimTransform/devRace/devPeek/devMember/call(), PlayerData load/markReady/canWrite, CrewController onDataState 651-656)
- Counters chain PA0→PA12: fake n 1(PA1),2(PA2),3(PA4),4(PA4b),5(PA4c),6(PA5),7(PA9),8(PA10); partyCalls 1(PA1),2(PA4),3(PA4b),4(PA4c),5(PA5),6(PA9),7(PA10),8(PA11), none for graduated, playing or recorded joiners; reserves fake-rsv-1..9 (PA1,PA2,PA3,PA4b,PA4c,PA5,PA8,PA9,PA10); seeds per step give the needed graduation (P0/G merges, 'still G' in PA8)
- PA0's ten bad-json rows each hit a parseDevParty refusal; `{}` → set; on 15c every row returns `set` (fails as required)
- Expected Party/Join/Reserve/Claim/Teleport/InitFailed/Unfreeze lines in PA1-PA11 match the trace formats and the code paths (here/playing/harbor/rank/ok values, override not triggered in any PA step, devPartySummary uses the fake party id so party=- after a no-facts Rejoin)
- PA5 Rejoin busy rule is real (Main 515-517: DataState Loading → busy); join-time voyages keep DataState Loading until resume/finishJoin; setting DataState Ready does not let PlayerData write (canWrite needs session.handoff == nil); clear marks landed/departed and never Unfreezes; peek claims=1 / member fresh=true follow
- PA5b: departed hides the record, graduated → no partyAway → Stay/Graduated with ok=- here=0 rank=0; party=ready,0,true vs party=- correctly distinguishes the 60 s expiry
- PA9: Timeout via onHeartbeat finish(TAG.Timeout) with hand.sent → landed; peek claims=1 (9000000021), member fresh (FreshSeconds 90 > 58); Timeout bound ≤ hand start + 45.3 holds; only the t0 lower bound / read-gap is wrong (reported)
- PA10: bucket empty breaks call() at once (no retry wait), announce traces `Registry op=announce err=bucket empty`, unlisted skips claim, devCodeFor finds no s_ → code=bad, peek absent
- PA11: follow gather (isFriend + studioPresent) gives Stay/FollowFriend while the party gather still asks partyAway (partyCalls 8, ok=true here=1); friendCalls correctly dropped
- Call P: step 1/2/proof substrings are contiguous in devVoyage's format (`handoff=Sailing busy=true voyages=1`, `fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed`, `party=ready,1,true`); reserve numbering fake-rsv-1 (Q3) then fake-rsv-2 (Q2); every pass line fails on 15c
- Risk Areas rewrite: Failed/Newer peer sets _joinWritable=false and decides NotSaving with no yield, so it is already _decided when a poller sees it (Stay/PartyHere claim correct); refused late claim → finish(PartyHarborFull, Claim); late withdraw dropping a newer u_ and conditional forget described correctly
- V-regression list V4, V9-V11, V11b, V12-V14 with V12 fake=n=7 matches cycle 15 session V; step-8 buglist '#46-#51 and #53-#59' matches buglist (#52 closed); #35 append-to-ask wording matches state.json
- L9b/L9c/L9d 'proven in Studio' cross-refs: X1 rows 20-22 are the away-harbor rows, row 23 the graduated no-pull row, rows 13/14/22 the over-cap rows; L9c expected Party/Join lines match the code; L11 leave-party step is consistent
- Replacement chunks (PA5+PA5b, PA9 a/b, PA8) compile via loadstring in Studio Edit (studio 65a174e4-…); nothing executed, no edits, no play
