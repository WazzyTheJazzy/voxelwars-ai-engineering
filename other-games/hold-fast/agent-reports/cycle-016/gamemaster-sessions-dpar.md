=== GAME MASTER SESSIONS D, PA, R AND THE V-REGRESSION (cycle 16, Build Order "M5b2 Party routing (cycle 16 ...)" step 4) ===
2026-10-06, 14:13-14:30 EDT (os.time 1791310403-1791311397). Studio 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (HOLD FAST, Team Create). Build: mirror 16a (e5d5ed2), the six cycle-16 scripts reviewed PASS. Local Play only (start_stop_play); no Team Test, no save, no publish, no script edit, no instance created or destroyed in Edit (only the Dev attributes below were set and cleared).

Setup
- get_studio_state before anything: Edit. ServerStorage attributes at start: 0.
- Helpers: `helpers=AgentControl(ModuleScript,5242),GameStateBridge(ModuleScript,10061)`. Left installed (still there at the end).
- Player Partydude896, UserId 45671162 (read on the Server).
- `<today>` = 20732 (math.floor(os.time()/86400)), computed in the same call that set or used G (PA's Edit call, the PA3/PA5/PA7 Server chunks, R6's Server chunk, V's Edit call).
- F = the DevFriendsJson of cycle 15's Terms, one line, 439 chars, JSONDecode ok. This report does not repeat its code fields. Every friend or party id in this report is synthetic (9000000001-9000000099); no access code was printed or seen.
- Timing: os.clock (Server and Client share the clock in local Play) and os.time only. Never DistributedGameTime.
- Every session opened with the render gate (Render snippet, Client). Every reading was well above 0; studio-front.ps1 was never needed.

Transports used (reported)
- DevHooks: Voyage, NextJoinFacts, Rejoin, VoyageFake, Registry (peek, member, race, bucket), Handoff (probe), Session, PeekStore, Cargo, GiveChest.
- Client: the Toast log arm and Toast read (cycle-16 Terms, verbatim), the UI read and Layout read (cycle-15 walkthrough chunks), D2's and V10's fire chunks, the Fire calls, `prompt:InputHoldBegin(); prompt:InputHoldEnd()` (Stand).
- AgentControl.teleport: R4b Stand x1 and the move to (0, 7.5, 246) x1; V Stand x6 (V10, V11, V11b, V12, V13, V14). Each prints `[AgentControl] teleport Partydude896 -> 21, 10.5, 248 (fallback; the path to here was NOT tested)` (or `-> 0, 10.5, 246`).
- Not named by the Build Order (cycle 15's FINDING 1, still true): after the Stand teleport the play camera looks -Z (`camLook=-0, -0.2588190734386444, -0.965925931930542 boardOnScreen=false pt=826,-24485,-0.1 actionButton=false`), so the VoyagePrompt is off-screen and an InputHoldBegin on it does nothing. One `user_keyboard_input` Left-arrow hold of 1 s per session (once in R before R4b's hold, once in V before V10's hold) turned only the camera (`camLook=-0.8546894192695618, -0.2588191032409668, 0.4500207304954529 boardOnScreen=true actionButton=true root=21, 7.637929916381836, 248`; the root did not move). The orientation survived every later teleport and Rejoin in that session; every Stand hold then opened the panel in 0.08-0.11 s. No literal (camera-away) hold was attempted.
- In V12, V13 and V14 the Toast log arm and the Fire ran in one Client chunk (the arm code verbatim, then the FireServer line), so the arm cannot miss the fire's toast.

======================================================================
SESSION D (dark): 4/4 PASS
======================================================================
Dev attributes set in Edit before play: `jsonOk=true attrs=4 [DevFriendsJson=F(439 chars); DevRouteOnJoin=true; DevServerMode=OpenSea; DevVoyagesDark=true]`. No seed.
Render gate: `renderSteppedPerSecond=35 clock=11219.1 os.time=1791310435` (pass).

D1 - PASS
- Expected Voyage read: `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=- partyCalls=0 party=-`
- Actual (os.time 1791310441, the first Server read): `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=- partyCalls=0 party=-`
- Expected: DataState "Ready" within 5 s of join. Actual: `DataState=Ready` at that first read (a dark server prints no Join line to time it; the MCP cannot sample exactly 5 s).
- Expected UI read: `live=false board=0 prompt=nil crew=false curtain=false beacon=false open=nil handoff= graduated=nil`
- Actual: `live=false board=0 prompt=nil crew=false curtain=false beacon=false open=nil handoff= graduated=nil wallet=true:🟡 0`

D2 - PASS
- Expected chunk: `0,0`. Actual: `0,0`.
- Expected Voyage read unchanged: `hints=0 fake=n=0 units=0 friendCalls=0 refused=-`
- Actual: `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=- partyCalls=0 party=-`

D3 - PASS
- Expected: no `[HF-M5]` line and no error.
- Actual get_console_output, whole: `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`

D4 (new) - PASS (one Server chunk: NextJoinFacts Q1, Rejoin, task.wait(5), reads)
- Expected NextJoinFacts Q1: `set`. Actual: `facts=set`.
- Expected Rejoin: `started`. Actual: `rejoin=started`.
- Expected after 5 s: `live=false … fake=n=0 units=0 friendCalls=0 refused=- partyCalls=0 party=-`
- Actual (@5.1): `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=- partyCalls=0 party=-`
- Expected DataState Ready. Actual: `DataState=Ready`.
- Expected console: no `[HF-M5]` line and no error. Actual, whole: `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`

End of D: start_stop_play false -> `Game Stopped`; get_studio_state `Current Studio Mode: Edit`. Cleared the four attributes: `cleared D attributes; attrs=0`.

======================================================================
SESSION PA (party): 16/16 PASS (PA0-PA12, with PA4b, PA4c and PA5b)
======================================================================
Dev attributes set in Edit before play: `today=20732 attrs=4 [DevFriendsJson=F(439 chars); DevRouteOnJoin=true; DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20732,"loginStreak":1,"dailyClaims":{"Streak":20732,"Chart":20732},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}; DevServerMode=OpenSea]`.
Render gate: `renderSteppedPerSecond=37 os.time=1791310545` (pass). Memory store (`PlayerData: mode Memory`).
One session, no restart: PA5b decided 10.3 s after PA5's first decision, and PA9's read landed at 48.01. The fake's counters ran as written: reserves fake-rsv-1..9, fake n 0..8, partyCalls 0..8.
Each Toast log arm returned `toasts armed, run <n>` (runs 1-8). No Toast read came back "": the MCP kept every connection.

PA0, start and parse - PASS
- Expected 6 s after join: console `route=Stay/Graduated`; read `fake=n=0 partyCalls=0 party=-`.
- Actual read (os.time 1791310550, about 10 s after start): `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 units=7 friendCalls=5 refused=- partyCalls=0 party=-`, DataState=Ready.
- Actual console: `[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated`, `[HF-M5] Hint u=45671162 ids=5 listed=3`.
- Expected the 10 bad NextJoinFacts -> `bad json` each, then `{}` -> `set`.
- Actual (in list order): `1:bad json | 2:bad json | 3:bad json | 4:bad json | 5:bad json | 6:bad json | 7:bad json | 8:bad json | 9:bad json | 10:bad json | empty:set`

PA1, the reserver - PASS
- Expected VoyageFake "Succeed": `script n=1`; NextJoinFacts Q1: `set`. Actual: `fake=script n=1 | facts=set`. Toast log arm: `toasts armed, run 1`.
- Expected Rejoin with P0: `started`. Actual: `rejoin=started`.
- Expected within 5 s read: `handoff=Sailing busy=true voyages=1 fake=n=1 last=JoinParty:fake-rsv-1:code=ok:attempts=1:result=Succeed` … ending `partyCalls=1 party=ready,1,false`
- Actual (@0.9): `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 list=0/0 hints=1 fake=n=1 last=JoinParty:fake-rsv-1:code=ok:attempts=1:result=Succeed units=13 friendCalls=5 refused=- partyCalls=1 party=ready,1,false`
- Expected UI read `curtain=true`. Actual: `live=true board=2 prompt=true crew=false curtain=true beacon=false open=nil handoff=Sailing graduated=false wallet=false:🟡 100`
- Expected `peek:fake-rsv-1` -> `members=0 claims=3 free=1 code=set`. Actual: `members=0 claims=3 free=1 code=set`
- Expected `member:<UserId>` -> `psid=fake-rsv-1 fresh=true`. Actual: `psid=fake-rsv-1 fresh=true`
- (DataState at @0.9: `Loading`, Handoff `Sailing`; not an expected line.)
- Expected console (Reserve/Handoff either order): Party `ok=true here=2 playing=0 harbor=- rank=0`, Join `route=ReserveParty/Party`, Reserve `ok=true`, Handoff `ok=true result=saved`, Claim `ok=true`, Teleport `kind=Reserved attempt=1`.
- Actual console:
  `[HF-M5] Party u=45671162 ok=true here=2 playing=0 harbor=- rank=0`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party`
  `[HF-M5] Reserve u=45671162 ok=true`
  `[HF-M5] Handoff u=45671162 ok=true result=saved`
  `[HF-M5] Claim u=45671162 ok=true`
  `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`
- Expected VoyageFake "end": `ended`. Actual: `end=ended`.
- Expected after 2 s: `peek:fake-rsv-1` -> `absent`, `member:<UserId>` -> `absent`. Actual: `peek=absent`, `member=absent`.
- Expected read `handoff= busy=false` ending `party=failed,0,false`. Actual: `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=2/3 hints=2 fake=n=1 last=JoinParty:fake-rsv-1:code=ok:attempts=1:result=Succeed units=27 friendCalls=10 refused=DevEnd partyCalls=1 party=failed,0,false`
- Expected Toast read contains `34`, DataState Ready. Actual: Toast read `34`; `DataState=Ready`. Console after end: `[HF-M5] Unfreeze u=45671162 why=DevEnd`.

PA2, a member's failure never withdraws a landed record - PASS
- Expected VoyageFake "FailInit:GameFull" `script n=1`, NextJoinFacts Q2 `set`. Actual: `fake=script n=1 | facts=set`. Arm: `toasts armed, run 2`.
- Expected Rejoin `started`. Actual: `rejoin=started`.
- Expected within 6 s read: `handoff= busy=false voyages=1 fake=n=2 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameFull` ending `party=ready,0,true`
- Actual (@4.6): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=3/3 hints=3 fake=n=2 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameFull units=42 friendCalls=15 refused=Failed partyCalls=1 party=ready,0,true`
- Expected Toast contains `34`, DataState Ready. Actual: Toast read `34`; `DataState=Ready` (@4.6).
- Expected console: `Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `Reserve u=9000000013 ok=true`, `Claim u=<UserId> ok=true`, `Teleport u=<UserId> kind=Reserved attempt=1`, `InitFailed u=<UserId> result=GameFull decision=final`, `Unfreeze u=<UserId> why=GameFull`.
- Actual console:
  `[HF-M5] Reserve u=9000000013 ok=true`
  `[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=2`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor`
  `[HF-M5] Handoff u=45671162 ok=true result=saved`
  `[HF-M5] Claim u=45671162 ok=true`
  `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`
  `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`
  `[HF-M5] Unfreeze u=45671162 why=GameFull`
- Expected after 2 s more: `peek:fake-rsv-2` -> `members=0 claims=1 free=3 code=set`; `member:9000000013` -> `psid=fake-rsv-2 fresh=true`.
- Actual (@6.6): `members=0 claims=1 free=3 code=set`; `psid=fake-rsv-2 fresh=true`.

PA3, over the cap (graduated) - PASS
- Expected NextJoinFacts Q3 `set`. Actual: `facts=set`. Arm: `toasts armed, run 3`. Expected Rejoin with G `started`. Actual: `rejoin=started`.
- Expected after 6 s Toast contains `36`. Actual: `36`.
- Expected read `handoff= busy=false voyages=0 fake=n=2` ending `party=ready,0,true`.
- Actual (@6.1): `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=4/3 hints=4 fake=n=2 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameFull units=53 friendCalls=20 refused=- partyCalls=1 party=ready,0,true`
- Expected `peek:fake-rsv-3` -> `members=0 claims=4 free=0 code=set`. Actual: `members=0 claims=4 free=0 code=set`
- Expected console: `Reserve u=9000000014 ok=true`, `Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=5`, `route=Stay/PartyFull`.
- Actual: `[HF-M5] Reserve u=9000000014 ok=true`, `[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=5`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/PartyFull`
- Expected DataState Ready. Actual: `DataState=Ready`.

PA4, a party member's harbor elsewhere - PASS
- Expected VoyageFake "FailInit:GameFull" `script n=1`, Q4 `set`. Actual: `fake=script n=1 | facts=set`. Arm: `toasts armed, run 4`. Rejoin with P0: `rejoin=started`.
- Expected within 6 s read: `fake=n=3 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull`, `handoff=`, `partyCalls=2`.
- Actual (@4.6): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=5/3 hints=5 fake=n=3 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull units=67 friendCalls=25 refused=Failed partyCalls=2 party=-`
- Expected Toast contains `33`, DataState Ready. Actual: `33`; `DataState=Ready`.
- Expected console: `Party u=<UserId> ok=true here=0 playing=0 harbor=away rank=0`, `route=JoinHarbor/PartyHarbor`, `Claim u=<UserId> ok=true`.
- Actual: `[HF-M5] Party u=45671162 ok=true here=0 playing=0 harbor=away rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Claim u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`, `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`, `[HF-M5] Unfreeze u=45671162 why=GameFull`
- Expected after 2 s `peek:fake-psid-1` -> `members=2 claims=0 free=2 code=set`. Actual (@6.7): `members=2 claims=0 free=2 code=set`

PA4b, that harbor is full (not graduated) - PASS
- Expected VoyageFake `script n=1`, Q4b `set`. Actual: `fake=script n=1 | facts=set`. Arm: `toasts armed, run 5`. Rejoin: `rejoin=started`.
- Expected after 6 s Toast contains `36`, then `34`. Actual: `36,34`.
- Expected read `fake=n=4 last=ReserveSolo:fake-rsv-4:code=ok:attempts=1:result=FailInit:GameFull`, `handoff=`, `partyCalls=3`.
- Actual (@6.1): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=6/3 hints=6 fake=n=4 last=ReserveSolo:fake-rsv-4:code=ok:attempts=1:result=FailInit:GameFull units=83 friendCalls=30 refused=Failed partyCalls=3 party=-`
- Expected console: `Party u=<UserId> ok=true here=0 playing=0 harbor=away rank=0`, `route=ReserveSolo/PartyFull`, `Reserve u=<UserId> ok=true`.
- Actual: `[HF-M5] Party u=45671162 ok=true here=0 playing=0 harbor=away rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveSolo/PartyFull`, `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Reserve u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`, `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`, `[HF-M5] Unfreeze u=45671162 why=GameFull`
- Expected DataState Ready. Actual: `DataState=Ready`.

PA4c, a non-friend's harbor never opens - PASS
- Expected VoyageFake `script n=1`, Q4c `set`. Actual: `fake=script n=1 | facts=set`. Arm: `toasts armed, run 6`. Rejoin: `rejoin=started`.
- Expected within 6 s read: `fake=n=5 last=JoinParty:fake-rsv-5:code=ok:attempts=1:result=FailInit:GameFull`, `partyCalls=4`, ending `party=failed,0,false`.
- Actual (@4.6): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=7/3 hints=7 fake=n=5 last=JoinParty:fake-rsv-5:code=ok:attempts=1:result=FailInit:GameFull units=103 friendCalls=35 refused=Failed partyCalls=4 party=failed,0,false`
- Expected console: `Party u=<UserId> ok=true here=0 playing=0 harbor=- rank=0`, `route=ReserveParty/Party`.
- Actual: `[HF-M5] Party u=45671162 ok=true here=0 playing=0 harbor=- rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party`, `[HF-M5] Reserve u=45671162 ok=true`, `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Claim u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`, `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`, `[HF-M5] Unfreeze u=45671162 why=GameFull`
- Expected Toast contains `34`, DataState Ready. Actual: `34`; `DataState=Ready`.
- Expected after 2 s `peek:fake-rsv-5` -> `absent`. Actual (@6.6): `absent`

PA5 and PA5b (one timed chunk, not split) - PASS both
- Expected VoyageFake "Succeed" `script n=1`, Q5 `set`. Actual: `fake=script n=1 | facts=set`. Then the chunk at once, verbatim (name filled in). Its return:
  `PA5 rejoin @0.1: started`
  `PA5 read @5.1: live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 list=0/0 hints=7 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed units=109 friendCalls=35 refused=- partyCalls=5 party=ready,1,false`
  `PA5 leave rejoin @5.2: started`
  `PA5 leave read @10.2: live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=8/3 hints=8 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed units=116 friendCalls=40 refused=- partyCalls=5 party=-`
  `PA5 peek @10.2: members=0 claims=1 free=3 code=set`
  `PA5 member @10.2: psid=fake-rsv-6 fresh=true`
  `PA5b facts @10.2: set`
  `PA5b rejoin @10.4: started`
  `PA5b read @15.4: live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=9/3 hints=9 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed units=123 friendCalls=45 refused=- partyCalls=5 party=ready,0,true`
- Expected, in order, against actual:
  - `PA5 rejoin` -> `started`: `started`. PASS
  - `PA5 read` -> `handoff=Sailing busy=true voyages=1 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed`, ending `partyCalls=5 party=ready,1,false`: as above. PASS
  - `PA5 leave rejoin` -> `started`: `started`. PASS
  - `PA5 leave read` -> `handoff= busy=false voyages=0`, ending `party=-`: as above. PASS
  - `PA5 peek` -> `members=0 claims=1 free=3 code=set`: same. `PA5 member` -> `psid=fake-rsv-6 fresh=true`: same. PASS (a leave after a send never withdraws)
  - `PA5b facts` -> `set`: `set`. PASS
  - `PA5b rejoin` -> `started`: `started`. PASS
  - `PA5b read` -> `handoff= busy=false voyages=0 fake=n=6 partyCalls=5`, ending `party=ready,0,true`: as above. PASS. PA5b decided at @10.4, 10.3 s after PA5's first decision (@0.1): inside the 60 s window, so the drill counts.
- Expected console: PA5 `Party u=<UserId> ok=false here=0 playing=0 harbor=- rank=0` and `route=ReserveParty/Party`, then (the leave) `route=Stay/Graduated` with no `Unfreeze` for that voyage; PA5b `Party u=<UserId> ok=- here=0 playing=0 harbor=- rank=0` and `route=Stay/Graduated`.
- Actual console (one get_console_output after the chunk):
  `[HF-M5] Party u=45671162 ok=false here=0 playing=0 harbor=- rank=0`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party`
  `[HF-M5] Reserve u=45671162 ok=true`
  `[HF-M5] Handoff u=45671162 ok=true result=saved`
  `[HF-M5] Claim u=45671162 ok=true`
  `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated`   (the leave; no Unfreeze line anywhere for that voyage)
  `[HF-M5] Hint u=45671162 ids=5 listed=3`
  `[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=- rank=0`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated`   (PA5b)
  `[HF-M5] Hint u=45671162 ids=5 listed=3`
- No `harbor=local` with `route=JoinHarbor/PartyHarbor` (the loop HIGH) appeared.

PA6, PartyHere - PASS
- Expected Q6 `set`. Actual: `facts=set`. Rejoin with P0: `rejoin=started`.
- Expected console: `Party u=<UserId> ok=- here=0 playing=1 harbor=- rank=0`, `route=Stay/PartyHere`.
- Actual: `[HF-M5] Party u=45671162 ok=- here=0 playing=1 harbor=- rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/PartyHere`
- Expected read `fake=n=6 handoff= busy=false partyCalls=5`. Actual (@3.1): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=0 list=10/3 hints=10 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed units=130 friendCalls=50 refused=- partyCalls=5 party=-`
- Expected DataState Ready. Actual: `DataState=Ready`.

PA7, an all-graduated party stays - PASS
- Expected Q7 `set`. Actual: `facts=set`. Rejoin with G: `rejoin=started`.
- Expected console: `Party u=<UserId> ok=- here=1 playing=0 harbor=- rank=0`, `route=Stay/Graduated`.
- Actual: `[HF-M5] Party u=45671162 ok=- here=1 playing=0 harbor=- rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated`
- Expected read `fake=n=6 partyCalls=5`. Actual (@3.1): `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=11/3 hints=11 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed units=137 friendCalls=55 refused=- partyCalls=5 party=-` (DataState Ready).

PA8, a refused party berth (chunk verbatim) - PASS
- Expected Q8 `set`. Actual: `facts=set`. Arm: `toasts armed, run 7`.
- Expected: `won=1 lost=1 | started | members=3 claims=2 free=0 code=set | <Voyage read>`, the read showing `handoff= busy=false voyages=1 fake=n=6` and `refused=Claim`, ending `partyCalls=5 party=ready,0,true`.
- Actual: `won=1 lost=1 | started | members=3 claims=2 free=0 code=set | live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=1 list=12/3 hints=12 fake=n=6 last=JoinParty:fake-rsv-6:code=ok:attempts=1:result=Succeed units=150 friendCalls=60 refused=Claim partyCalls=5 party=ready,0,true`
- Expected console: `[HF-M5] Reserve u=9000000020 ok=true`, `[HF-M5] Party u=<UserId> ok=- here=0 playing=0 harbor=local rank=2`, `route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Claim u=<UserId> ok=false`, `[HF-M5] Unfreeze u=<UserId> why=Claim`, no Teleport line.
- Actual:
  `[HF-M5] Reserve u=9000000020 ok=true`
  `[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=2`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor`
  `[HF-M5] Handoff u=45671162 ok=true result=saved`
  `[HF-M5] Claim u=45671162 ok=false`
  `[HF-M5] Unfreeze u=45671162 why=Claim`
  `[HF-M5] Hint u=45671162 ids=5 listed=3`   (no Teleport line for this hand)
- Expected Toast contains `36`, DataState Ready. Actual: `36 | DataState=Ready` (DataState read as the replicated Player attribute on the Client, same chunk as the Toast read).

PA9, a Timeout after a send counts as landed - PASS
- Expected VoyageFake "Succeed" `script n=1`, Q9 `set`. Actual: `fake=script n=1 | facts=set`.
- First chunk (verbatim). Expected: not `late`, `no hand` or `rejoin …`; the returned read `handoff=Sailing busy=true fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed` ending `partyCalls=6 party=ready,1,false`.
- Actual: `t0=11559.73 live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 list=0/0 hints=12 fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed units=156 friendCalls=60 refused=- partyCalls=6 party=ready,1,false`. t0 = 11559.73.
- Expected console: `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0`, `route=ReserveParty/Party`.
- Actual: `[HF-M5] Party u=45671162 ok=true here=1 playing=0 harbor=- rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party`, `[HF-M5] Reserve u=45671162 ok=true`, `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Claim u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`
- Toast log arm: `toasts armed, run 8`. Server waits (each at most 10 s): `since t0: before=12.1 after=22.1`, `before=25.7 after=35.8`, `before=39.1 after=39.1`.
- Second chunk (verbatim, t0 = 11559.73). Expected `at=<48 to 58> | <Voyage read> | <peek> | <member>`.
- Actual: `at=48.01 | live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=13/3 hints=13 fake=n=7 last=JoinParty:fake-rsv-8:code=ok:attempts=1:result=Succeed units=165 friendCalls=65 refused=Timeout partyCalls=6 party=ready,0,true | members=0 claims=1 free=3 code=set | psid=fake-rsv-8 fresh=true` (no `early`, no `LATE`).
  - read `handoff= busy=false refused=Timeout` ending `party=ready,0,true`: matches. PASS
  - `peek:fake-rsv-8` -> `members=0 claims=1 free=3 code=set`: matches. PASS
  - `member:<UserId>` -> `psid=fake-rsv-8 fresh=true`: matches. PASS
  - console `[HF-M5] Unfreeze u=<UserId> why=Timeout`: `[HF-M5] Unfreeze u=45671162 why=Timeout`. PASS
  - Toast read contains `34`: `34`. PASS

PA10, an unlisted party harbor still sails - PASS
- Ran as one Server chunk in the written order (VoyageFake, bucket:0, NextJoinFacts, Rejoin, then the reads), so the bucket stayed empty up to the decision.
- Expected `script n=1`, `bucket=0`, `set`, `started`. Actual: `fake=script n=1`, `bucket0=bucket=0`, `facts=set`, `rejoin=started`.
- Expected within 5 s console: `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0`, `route=ReserveParty/Party`, `[HF-M5] Reserve u=<UserId> ok=true`, `[HF-M5] Registry op=announce err=bucket empty`, `[HF-M5] Handoff u=<UserId> ok=true result=saved`, `[HF-M5] Teleport u=<UserId> kind=Reserved attempt=1`, no Claim line for this hand.
- Actual:
  `[HF-M5] Party u=45671162 ok=true here=1 playing=0 harbor=- rank=0`
  `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party`
  `[HF-M5] Reserve u=45671162 ok=true`
  `[HF-M5] Registry op=announce err=bucket empty`
  `[HF-M5] Handoff u=45671162 ok=true result=saved`
  `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`   (no Claim line)
- Expected read `handoff=Sailing busy=true fake=n=8 last=JoinParty:fake-rsv-9:code=bad:attempts=1:result=Succeed` ending `partyCalls=7 party=ready,1,false`.
- Actual (@0.9): `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 list=0/0 hints=13 fake=n=8 last=JoinParty:fake-rsv-9:code=bad:attempts=1:result=Succeed units=165 friendCalls=65 refused=- partyCalls=7 party=ready,1,false`
- Expected `peek:fake-rsv-9` -> `absent`. Actual: `absent`.
- Expected `bucket:reset` -> `bucket=<n>`, VoyageFake "end" -> `ended`, DataState Ready. Actual: `reset=bucket=120`, `end=ended`, `DataState=Ready` (then `[HF-M5] Unfreeze u=45671162 why=DevEnd`; read after: `… handoff= busy=false … refused=DevEnd partyCalls=7 party=failed,0,false`).

PA11, a follow beats the party's new harbor - PASS
- Expected Q11 `set`, Rejoin with P0 `started`. Actual: `facts=set`, `rejoin=started`.
- Expected within 6 s console: `[HF-M5] Party u=<UserId> ok=true here=1 playing=0 harbor=- rank=0`, `route=Stay/FollowFriend`.
- Actual: `[HF-M5] Party u=45671162 ok=true here=1 playing=0 harbor=- rank=0`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/FollowFriend`
- Expected read `handoff= busy=false fake=n=8` ending `partyCalls=8 party=-`.
- Actual (@4.1): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=0 list=15/3 hints=15 fake=n=8 last=JoinParty:fake-rsv-9:code=bad:attempts=1:result=Succeed units=183 friendCalls=75 refused=- partyCalls=8 party=-`
- Expected DataState Ready. Actual: `DataState=Ready`.

PA12 - PASS
- Expected: get_console_output has no line containing `FAKE-` and no error.
- Actual: no `FAKE-` anywhere, no error, no warning. The whole session's console, verbatim:
```
PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=2 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party
[HF-M5] Reserve u=45671162 ok=true
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] Unfreeze u=45671162 why=DevEnd
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Reserve u=9000000013 ok=true
[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=2
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] InitFailed u=45671162 result=GameFull decision=final
[HF-M5] Unfreeze u=45671162 why=GameFull
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Reserve u=9000000014 ok=true
[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=5
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/PartyFull
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=0 playing=0 harbor=away rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] InitFailed u=45671162 result=GameFull decision=final
[HF-M5] Unfreeze u=45671162 why=GameFull
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=0 playing=0 harbor=away rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveSolo/PartyFull
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Reserve u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] InitFailed u=45671162 result=GameFull decision=final
[HF-M5] Unfreeze u=45671162 why=GameFull
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=0 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party
[HF-M5] Reserve u=45671162 ok=true
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] InitFailed u=45671162 result=GameFull decision=final
[HF-M5] Unfreeze u=45671162 why=GameFull
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=false here=0 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party
[HF-M5] Reserve u=45671162 ok=true
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=- here=0 playing=1 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/PartyHere
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=- here=1 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Reserve u=9000000020 ok=true
[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=2
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=false
[HF-M5] Unfreeze u=45671162 why=Claim
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=1 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party
[HF-M5] Reserve u=45671162 ok=true
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Claim u=45671162 ok=true
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] Unfreeze u=45671162 why=Timeout
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=1 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveParty/Party
[HF-M5] Reserve u=45671162 ok=true
[HF-M5] Registry op=announce err=bucket empty
[HF-M5] Handoff u=45671162 ok=true result=saved
[HF-M5] Teleport u=45671162 kind=Reserved attempt=1
[HF-M5] Unfreeze u=45671162 why=DevEnd
[HF-M5] Hint u=45671162 ids=5 listed=3
[HF-M5] Party u=45671162 ok=true here=1 playing=0 harbor=- rank=0
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/FollowFriend
[HF-M5] Hint u=45671162 ids=5 listed=3
```
- Every Party line matches `[HF-M5] Party u=%d ok=%s here=%d playing=%d harbor=%s rank=%d` and carries no party id, psid, code or member id. The Reserve lines for the seeded records name the record's reserver (u=9000000013, 9000000014, 9000000020), as the Terms say.
- End of PA: start_stop_play false -> `Game Stopped`; get_studio_state `Current Studio Mode: Edit`. Cleared DevServerMode, DevRouteOnJoin, DevFriendsJson and DevSeedJson: `cleared PA attributes; attrs=0`.

======================================================================
SESSION R (route on join; cycle 15's R1-R6 as written): 7/7 PASS
======================================================================
Dev attributes set in Edit before play: `attrs=4 [DevFriendsJson=F(439 chars); DevRouteOnJoin=true; DevSeedJson={"tutorialComplete":true,"fightComplete":true,"stats":{"chestsBanked":1,"valueBanked":50}}; DevServerMode=OpenSea]` (P1).
Render gate: `renderSteppedPerSecond=35 os.time=1791310935 clock=11718.2` (pass). Toast log arm right after it: `toasts armed, run 1`.
Join: the load/handoff lock stamp `lock.at=1791310931` (the join is at or just before it).

R1 - PASS
- Expected read: `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed`, new tail `partyCalls=0 party=-`.
- Actual (os.time 1791310950, about 19 s after join; the state holds until the 45 s watchdog): `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 list=0/0 hints=0 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed units=4 friendCalls=0 refused=- partyCalls=0 party=-`
- Expected DataState "Loading". Actual: `DataState=Loading`.
- Expected UI read `curtain=true`. Actual: `live=true board=2 prompt=true crew=false curtain=true beacon=false open=nil handoff=Sailing graduated=false wallet=false:🟡 0`
- Expected console `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=ReserveSolo/Ungraduated`.
- Actual: `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveSolo/Ungraduated`, then `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Reserve u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`. No Party line (no party facts).

R2 - PASS (read at os.time 1791310987, +56 s from the lock stamp)
- Expected `handoff= busy=false`, DataState "Ready", the VoyageFailed toast.
- Actual: `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=1/3 hints=1 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed units=14 friendCalls=5 refused=Timeout partyCalls=0 party=-`; `DataState=Ready Handoff=nil`; Toast read `34,25` (34 VoyageFailed; 25 is ChartReady, Content row "A treasure map is waiting at the board! 🗺", the label's text at the read: reported, not failed).
- Expected exactly one `[HF-M5] Unfreeze u=<UserId> why=Timeout`. Actual: `[HF-M5] Unfreeze u=45671162 why=Timeout`, once in the whole session.
- Expected Cargo empty rack. Actual: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`.
- Expected Session has no "Streak" key in dailyClaims. Actual: `"dailyClaims":[]` (whole Session: `{"ownedCosmetics":{"Gull":true,"HarborBlue":true,"Canvas":true,"Crew":true},"loginDay":0,"fightComplete":true,"writable":true,"doubloons":0,"outcome":"Loaded","lockId":"ca1a0221-816e-4e0d-ab28-c8869e16c2a4:1acd5bb4-c87b-4b4e-9d8d-56e61d6f7861","tutorialComplete":true,"shipsSunk":0,"loadout":{...},"dirty":false,"state":"resolved","dailyClaims":[],"voyagesBanked":0,"valueBanked":50,"handoff":false,"chestsBanked":1,"loginStreak":0}`).
- Expected probe `applied`, Session `"handoff":false` and `"writable":true`, PeekStore `_lock.id` = Session lockId.
- Actual: `probe=applied`; `Session handoff=false writable=true outcome=Loaded lockId=ca1a0221-816e-4e0d-ab28-c8869e16c2a4:1acd5bb4-c87b-4b4e-9d8d-56e61d6f7861`; `PeekStore _lock.id=ca1a0221-816e-4e0d-ab28-c8869e16c2a4:1acd5bb4-c87b-4b4e-9d8d-56e61d6f7861 at=1791310931 eq=true`.

R3 - PASS (arm `toasts armed, run 2`; one Server chunk)
- Expected NextJoinFacts `{"followUserId":9000000001}` `set`, VoyageFake "FailInit:GameFull", Rejoin. Actual: `facts=set`, `fake=script n=1`, `rejoin=started`.
- Expected within 6 s: `last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull`, `handoff=`, DataState Ready.
- Actual (@5.6): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=2/3 hints=2 fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull units=28 friendCalls=10 refused=Failed partyCalls=0 party=-`; `DataState=Ready Handoff=nil`.
- Expected toasts "That harbor is full now ⚓" then the GiftChest toast. Actual Toast read: `33,21` (FriendHarborGone, then GiftChest).
- Expected Cargo one rack chest. Actual: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":100,"typeId":"Streak","slot":1}]}`.
- Expected `peek:fake-psid-1` `claims=0`. Actual: `members=2 claims=0 free=2 code=set`.
- Console: `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/FollowHarbor`, `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Claim u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`, `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`, `[HF-M5] Unfreeze u=45671162 why=GameFull`.

R4 - PASS
- NextJoinFacts `{"followUserId":9000000004,"followPresent":true}` -> `set`; Rejoin -> `started`.
- Expected console `route=Stay/FollowFriend`. Actual: `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/FollowFriend`.
- Expected fake n unchanged and DataState Ready within 5 s. Actual: `DataState Ready after 0.14 s`; `… fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull … partyCalls=0 party=-` (unchanged at 2). Cargo `{"held":0,"spawn":6,"floatingOwn":0,"rack":[]}` (the leave cleared R3's chest).

R4b - PASS (first run; the seed check held)
- NextJoinFacts `set`; `Rejoin(P0)` -> `started`; console `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/FollowFriend`; `DataState Ready after 0.19 s`.
- Expected first (Server) TreasureComplete == false. Actual: `TreasureComplete=false`.
- Expected UI read `prompt=true`. Actual: `live=true board=2 prompt=true crew=false curtain=false beacon=false open=nil handoff= graduated=false wallet=true:🟡 0 | TreasureComplete(client)=false`
- Stand: teleport `21, 10.5, 248 | root=21, 7.6376953125, 248`, 2 s; camera turn (see Transports); hold. Expected VoyageOpen == true within 1 s. Actual: `VoyageOpen=true after 0.08 s crew=true`.
- Expected UI read `crew=true`. Actual: `live=true board=2 prompt=false crew=true curtain=false beacon=false open=true handoff= graduated=false wallet=true:🟡 0` (prompt=false is the panel's own prompt hide, as in cycle 15).
- Expected Layout read `go=🏠 goOn=true`. Actual: `go=🏠 goOn=true badge=false friends=Friend1:Tester A,Friend2:Tester B,Friend3:Tester C dim=Friend2 minButtonPx=156 textboxes=0`
- Expected after teleport to (0, 7.5, 246): VoyageOpen false within 1 s. Actual: `before=true teleport -> 0, 10.5, 246; VoyageOpen=false after 0.28 s`.

R5 - PASS (arm `toasts armed, run 3`)
- NextJoinFacts `{"followUserId":9000000099}` -> `set`; VoyageFake "FailInit:GameEnded" -> `script n=1`; Rejoin -> `started`.
- Expected `route=ReserveSolo/Ungraduated`. Actual: `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveSolo/Ungraduated` (then Handoff saved, `Reserve u=45671162 ok=true`, `Teleport u=45671162 kind=Reserved attempt=1`, `InitFailed u=45671162 result=GameEnded decision=final`, `Unfreeze u=45671162 why=GameEnded`).
- Expected `last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded`. Actual (@4.1): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=5/3 hints=5 fake=n=3 last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded units=56 friendCalls=26 refused=Failed partyCalls=0 party=-`
- Expected VoyageFailed toast and Ready. Actual: Toast read `34`; `DataState=Ready`.

R6 - PASS
- `Rejoin(name, G)` with today 20732 -> `started`.
- Expected `route=Stay/Graduated`, fake n unchanged, `graduated=true`.
- Actual: `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated`; `Ready after 0.19 s; @1.2 read=live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=6/3 hints=6 fake=n=3 last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded units=63 friendCalls=31 refused=- partyCalls=0 party=-`

Every R read ends `partyCalls=0 party=-`, as the cycle-16 line requires. Console: no Party line, no `FAKE-`, no error; the two `[AgentControl] teleport …` notes.
End of R: start_stop_play false -> `Game Stopped`; get_studio_state `Current Studio Mode: Edit`. Cleared the four attributes: `cleared R attributes; attrs=0`.

======================================================================
SESSION V-REGRESSION (cycle 15's V4, V9-V11, V11b, V12-V14): 8/8 PASS
======================================================================
Dev attributes set in Edit before play: `attrs=3 [DevFriendsJson=F(439 chars); DevHarborId=fake-psid-9; DevSeedJson=G(today 20732, 294 chars)]`.
Render gate: `renderSteppedPerSecond=35 os.time=1791311148` (pass).

V4 - PASS
- Expected read: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 friendCalls=5 refused=-`, units above 0.
- Actual (os.time 1791311162; MCP latency put it past 6 s, a steady state): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 units=12 friendCalls=5 refused=- partyCalls=0 party=-`; DataState=Ready.
- Expected UI read: `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true`. Actual: `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true wallet=true:🟡 100`
- Expected both earlier beacons off. Actual: `ShipwrightBeacon.Enabled=false ChartBeacon.Enabled=false`.
- Expected member `psid=fake-psid-9 fresh=true`. Actual: `psid=fake-psid-9 fresh=true`.
- Expected peek `members=1 claims=0 free=3 code=set`. Actual: `members=1 claims=0 free=3 code=set`.
- Expected console `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=yes` and `[HF-M5] Harbor listed=true`. Actual: both verbatim, then `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff`, `[HF-M5] Hint u=45671162 ids=5 listed=3`. No ChartBeacon infinite-yield warning this time.

V9 - PASS
- Fired Voyage_Request(1) from the spawn: `fired Voyage_Request(1) from root=0, 8.63792896270752, 232 clock=11954.7`.
- Expected after 2 s: `fake=n=0 voyages=0 refused=Distance`.
- Actual (clock 11961.0, +6.3 s; a first read at +1.1 s already showed the same): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 units=12 friendCalls=5 refused=Distance partyCalls=0 party=-`

V10 - PASS
- Stand: `21, 10.5, 248 | root=21, 7.6376953125, 248 | ship=Workspace.Ships.Ship_45671162 BerthIndex=1`; camera turn; hold `VoyageOpen=true after 0.08 s crew=true`.
- Expected VoyageFake "FailInit:GameFull" `script n=1`. Actual: `script n=1`.
- Expected chunk `1,0,34`. Actual: `1,0,34`.
- Expected read `handoff= busy=false voyages=1 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull`. Actual: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=1 list=2/3 hints=2 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull units=23 friendCalls=5 refused=Failed partyCalls=0 party=-`
- Expected Toast text "Couldn't set sail. You're still here ⚓". Actual: `toast visible=false text=Couldn't set sail. You're still here ⚓` (read after its 3 s; the chunk's first index was 34).
- Expected UI read `curtain=false open=false`, wallet visible "🟡 100". Actual: `live=true board=2 prompt=true crew=false curtain=false beacon=false open=false handoff= graduated=true wallet=true:🟡 100`
- Expected root within 2 studs of the Stand point, BerthIndex unchanged. Actual: `root=21, 7.637929916381836, 248 d3=0.14 dXZ=0.00`; `BerthIndex=1` (1 before).
- Expected probe `applied`, Session `"handoff":false` and `"writable":true`, PeekStore `_lock.id` = Session lockId. Actual: `probe=applied`; `Session handoff=false writable=true outcome=Loaded lockId=dd542d7e-0453-49c3-830f-21b2f9130e55:841c6143-5429-40c7-b517-d3a310e483c3`; `PeekStore _lock.id=dd542d7e-0453-49c3-830f-21b2f9130e55:841c6143-5429-40c7-b517-d3a310e483c3 eq=true DataState=Ready`.
- 11 s waited: the next fire came at clock 12033.59 (this failure was before 12004).

V11 - PASS
- Stand: teleport, hold `VoyageOpen=true after 0.08 s crew=true`. VoyageFake `FailInit:Flooded,Succeed` -> `script n=2`. Arm `toasts armed, run 1`. Fire at clock 12033.59.
- Expected after 8 s: `handoff=Sailing busy=true fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed`, `curtain=true`.
- Actual (+8.0 s): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff=Sailing busy=true voyages=2 list=3/3 hints=3 fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed units=30 friendCalls=10 refused=Failed partyCalls=0 party=-`; Client `curtain=true handoff=Sailing open=false`.
- Expected VoyageFake "end" `ended`. Actual: `end=ended` (clock 12048.9).
- Expected read `handoff= busy=false` and the VoyageFailed toast. Actual: `… handoff= busy=false voyages=2 list=3/3 hints=3 fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed units=34 friendCalls=10 refused=DevEnd partyCalls=0 party=-`, DataState Ready; Toast read `34`, toast text `Couldn't set sail. You're still here ⚓`, curtain=false.
- 11 s waited (V11b's fire at 12072.01).

V11b - PASS
- Stand: teleport, hold `VoyageOpen=true after 0.11 s crew=true`. VoyageFake `Succeed` -> `script n=1`. Fire at clock 12072.01; Client `Handoff=Sailing after 0.11 s curtain=true`.
- Expected within 3 s: `handoff=Sailing busy=true fake=n=4`. Actual (clock 12072.24, +0.23 s): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff=Sailing busy=true voyages=3 list=4/3 hints=4 fake=n=4 last=OpenSea:-:code=-:attempts=1:result=Succeed units=41 friendCalls=10 refused=DevEnd partyCalls=0 party=-`
- Expected Rejoin `started`. Actual: `rejoin=started`.
- Expected within 5 s: `handoff= busy=false voyages=0`; Session `Loaded` and `"handoff":false`; PeekStore `_lock.id` = the new lockId; DataState Ready.
- Actual: `Ready after 0.14 s; @0.44 read=live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=0/0 hints=5 fake=n=4 last=OpenSea:-:code=-:attempts=1:result=Succeed units=54 friendCalls=13 refused=- partyCalls=0 party=-`; `Session outcome=Loaded handoff=false writable=true lockId=dd542d7e-0453-49c3-830f-21b2f9130e55:c7811af3-9f7d-4d93-8787-9df400d2b363 (old dd542d7e-0453-49c3-830f-21b2f9130e55:841c6143-5429-40c7-b517-d3a310e483c3)`; `PeekStore _lock.id=dd542d7e-0453-49c3-830f-21b2f9130e55:c7811af3-9f7d-4d93-8787-9df400d2b363 eqNew=true eqOld=false DataState=Ready Handoff=nil @0.50`.
- Expected no `[HF-M5] Unfreeze` for this voyage. Actual: after `[HF-M5] Teleport u=45671162 kind=Public attempt=1` the next voyage line is `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff`. No Unfreeze.

V12 - PASS
- Stand: teleport, hold `VoyageOpen=true after 0.11 s crew=true`. VoyageFake `FailInit:Failure,FailInit:Failure,FailInit:Failure` -> `script n=3`. Arm + fire at clock 12101.76 (`toasts armed, run 2`).
- Expected after 10 s: `fake=n=7 last=OpenSea:-:code=-:attempts=3:result=FailInit:Failure`, `handoff=`, VoyageFailed.
- Actual (+10.1 s): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=1 list=5/3 hints=5 fake=n=7 last=OpenSea:-:code=-:attempts=3:result=FailInit:Failure units=59 friendCalls=15 refused=Failed partyCalls=0 party=- DataState=Ready`; Toast read `34`, text `Couldn't set sail. You're still here ⚓`, curtain=false.
- Console: `Teleport … kind=Public attempt=1`, `InitFailed … result=Failure decision=retry`, `attempt=2`, `… decision=retry`, `attempt=3`, `InitFailed u=45671162 result=Failure decision=final`, `Unfreeze u=45671162 why=Failure`.
- 11 s waited (V13's fire at 12130.76).

V13 - PASS
- Stand: teleport, hold `VoyageOpen=true after 0.08 s crew=true`. VoyageFake `Throw,Throw,Throw` -> `script n=3`. Arm + fire at clock 12130.76 (`toasts armed, run 3`).
- Expected after 8 s: `fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw`, `handoff=`.
- Actual (+8.1 s): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=2 list=6/3 hints=6 fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw units=66 friendCalls=15 refused=Failed partyCalls=0 party=- DataState=Ready`; Toast read `34`, curtain=false.
- Console logs each throw as `InitFailed … result=Failure decision=retry|final`, as in cycle 15 (attempt step 3), then `Unfreeze u=45671162 why=Failure`.
- 11 s waited (V14's fire at 12160.79).

V14 - PASS
- Expected GiveChest `given`, Cargo one rack chest. Actual: `GiveChest=given | Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]}`.
- Stand: teleport, hold `VoyageOpen=true after 0.11 s crew=true`. Arm + fire at clock 12160.79 (`toasts armed, run 4`).
- Expected Toast "Bank your treasure first 🟡". Actual (+1 s): `toasts=31 toast visible=true text=Bank your treasure first 🟡 curtain=false`.
- Expected fake n unchanged at 10, read `handoff= refused=Cargo`. Actual: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=2 list=6/3 hints=6 fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw units=66 friendCalls=15 refused=Cargo partyCalls=0 party=-`
- Expected Rejoin, then DataState Ready. Actual: `rejoin=started; DataState=Ready after 0.14 s; Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`; read `… voyages=0 list=0/0 hints=7 fake=n=10 … refused=- partyCalls=0 party=-`.

V console (whole session): the Boot, Harbor, Join and Hint lines; Handoff, Teleport (kind=Public), InitFailed and Unfreeze lines as quoted above; six `[AgentControl] teleport …` notes. No Party line, no `FAKE-`, no error, no warning.
End of V: start_stop_play false -> `Game Stopped`; get_studio_state `Current Studio Mode: Edit`. Cleared DevSeedJson, DevFriendsJson and DevHarborId.

Final Edit state (os.time 1791311397): `cleared V attributes; attrs=0 helpers=AgentControl,GameStateBridge devhooks=nil scripts=47` (45 game scripts plus the 2 AgentHelpers modules, still installed for step 7). Studio is in Edit; no play session left running.

======================================================================
TALLY
======================================================================
D 4/4, PA 16/16 (PA0-PA12, counting PA4b, PA4c and PA5b; 13/13 on the numbered steps), R 7/7, V 8/8.
MISSES: none. No HIGH. No step needed a re-run, and session PA never hit its restart rule (PA5b at +10.3 s; PA9 at=48.01, no `early`, no `LATE`).

Test-environment notes
1. Stand camera (cycle 15 FINDING 1, unchanged): the Stand teleport leaves the play camera facing -Z, away from the board, so the VoyagePrompt is not shown and InputHoldBegin would do nothing. One 1 s Left-arrow camera turn per lit session (R, V) fixed it for the rest of that session; the character never moved. The Build Order's Stand still does not say to turn the camera (doc-sync item already in next_planned since cycle 15).
2. MCP latency: some reads landed later than the written second (R1 at about +19 s, V4 at about +14-19 s, D1/PA0 at about +6-10 s). Each is a steady state that holds until a later event (the watchdog, a Rejoin), so the reads still judge the step. Every read with a timing contract (PA1-PA4c, PA5/PA5b, PA8, PA9, PA10, V11, V11b, V12, V13) was taken inside one Server chunk with os.clock stamps, and each stamp is inside its window.
3. R2's Toast read was `34,25`: 25 is ChartReady ("A treasure map is waiting at the board! 🗺"), the resume's chart toast for P1 (no Chart claim today). Reported, not failed (an ordered subsequence containing 34).
4. The Toast log arm kept its connection in every run (16 arms); no read came back "".
5. Render: 35-37 RenderStepped per second at every gate; the studio-front script was not needed. No ChartBeacon or Lighthouse infinite-yield warning appeared in any of the four sessions (cycle 15's LOW #56 did not recur here).
6. PA8's DataState was read on the Client (the replicated Player attribute) in the same call as the Toast read; the Server read in the PA8 chunk shows `busy=false` and the Unfreeze line.
7. Budget: about 115 MCP calls, about 17 min wall clock (14:13-14:30 EDT).

SESSIONS: D 4/4 PASS, PA 16/16 PASS, R 7/7 PASS, V 8/8 PASS
PLAY SESSION STOPPED: yes (Edit confirmed after each of the four sessions)
