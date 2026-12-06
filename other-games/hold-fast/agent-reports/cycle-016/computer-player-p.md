=== TEST REPORT ===
Cycle: 16
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-016/computer-player-p.md
Architecture: gamemaster/architecture.md
Task: computer-player call P (Build Order "M5b2 Party routing (cycle 16)" step 7b): the "Party routing walkthrough (M5b2, cycle 16)" on a lit Studio open-sea server with the Studio fakes.
Walkthrough: a graduated kid on a lit open-sea server finds the party's harbor full (stays, one toast 36), then joins the party's harbor when it has a berth; win signal Players.<name> attribute Handoff == "Sailing" plus the Voyage proof read (handoff=Sailing busy=true voyages=1, fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed, party=ready,1,true)

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Players.<name> attribute Handoff = "Sailing" within 5 s of step 4's Rejoin returning `started`, plus the Voyage read `handoff=Sailing busy=true voyages=1` + `fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed`, ending `party=ready,1,true`
- Observed (Server, round 12, after Invoke("Rejoin") returned `started`, t0 = os.clock 14271.853):
  - Handoff: `Rejoin=started t0=14271.853 sailingSeenAfter=0.2239195000147447 ... Handoff=Sailing DataState=Loading` (Sailing seen 0.22 s after Rejoin)
  - Voyage read at +0.22 s: `live=true mode=OpenSea harbor=- graduated=true handoff=Sailing busy=true voyages=1 list=0/0 hints=2 fake=n=0 units=22 friendCalls=10 refused=- partyCalls=0 party=ready,1,true`
  - Voyage read at +6.98 s (round 13): `live=true mode=OpenSea harbor=- graduated=true handoff=Sailing busy=true voyages=1 list=0/0 hints=2 fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed units=24 friendCalls=10 refused=- partyCalls=0 party=ready,1,true` (Handoff still Sailing at +6.98 s)
- Match: yes, with ONE timing caveat. Every fragment of the proof is observed at its expected value. Handoff == "Sailing" and `handoff=Sailing busy=true voyages=1 ... party=ready,1,true` were observed at +0.22 s, inside the 5 s window. The fragment `fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed` was first captured at +6.98 s; my +0.22 s read had `fake=n=0` and my polling chunk stopped at the first sight of Sailing, so the exact moment the fake JoinParty ran (between +0.22 s and +6.98 s) is not pinned and I cannot prove it fell inside 5 s. This is a gap in my read timing, not an observed defect. If the 5 s bound on the fake hand matters, one short re-run that polls for `fake=n=1` pins it. I wrote `yes` because the goal (joining the party's harbor, JoinParty on the record's code through the fake) is observed end to end; the Game Master decides whether the bound needs pinning.
- Game responded: yes. Server: `[HF-M5] Handoff ok=true result=saved`, `Claim ok=true`, `Teleport kind=Reserved attempt=1`, Handoff=Sailing, DataState Ready -> Loading. Client: VoyageCurtain Enabled=true at +0.00 s after Rejoin (curtainSeenAt 14272.188854900014, UI read `curtain=true`), beacon false, wallet false during the handoff.
- Pre-session state: fresh (round 1 Voyage read `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 ... fake=n=0 ... partyCalls=0 party=-`; Handoff nil)

STEP-BY-STEP EVIDENCE (each read against its expected line):
- Render gate: Client RenderStepped `render frames/s=36 elapsed=1.03 viewport=1651, 1153` (>0, no studio-front call needed).
- Step 1 (6 s after join, player Partydude896, uid 45671162, DataState=Ready, Handoff=nil): Voyage `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 units=7 friendCalls=5 refused=- partyCalls=0 party=-` PASS. Console `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated` PASS.
- Step 2: Toast arm -> `toasts armed, run 1`; NextJoinFacts(Q3) -> `set`; Rejoin -> `started`. After 6 s: Toast read `TOASTS=[36]` PASS (no other index); Voyage `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=2/3 hints=2 fake=n=0 units=18 friendCalls=10 refused=- partyCalls=0 party=ready,0,true` PASS; `DataState=Ready` PASS; console `[HF-M5] Reserve u=9000000014 ok=true`, `[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=5`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/PartyFull` all PASS.
- Step 3: character_navigation (0, 7.5, 246) from (0, 8.6, 232); arrived (0.00, 7.64, 245.33), 0.69 studs from target (limit 2). `Handoff=nil` PASS. UI read `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true wallet=true:🟡 100` (curtain=false) PASS.
- Step 4: NextJoinFacts(Q2) -> `set`; Rejoin -> `started`. Handoff=Sailing at +0.22 s PASS; UI read `curtain=true beacon=false open=nil handoff=Sailing wallet=false:🟡 100` PASS. Console `[HF-M5] Reserve u=9000000013 ok=true`, `[HF-M5] Party u=45671162 ok=- here=0 playing=0 harbor=local rank=2`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/PartyHarbor`, `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Claim u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1` all PASS, in that order. No console line contains `FAKE-`.
- Step 5: start_stop_play is_start=false, then get_studio_state: Edit only.
- Abort conditions: none hit (live=true; route Stay/Graduated; toast 36 and Party line present; Sailing within 10 s; no `FAKE-` in any [HF-M5] line).

OBSERVATIONS (not issues):
- The walkthrough says the fake Succeed leaves the session frozen. I did not see a freeze: Server and Client chunks kept answering. A later Server read at +73.9 s gave `Handoff=nil DataState=Ready ... handoff= busy=false voyages=1 ... fake=n=1 last=JoinParty:fake-rsv-2:code=ok:attempts=1:result=Succeed ... refused=Timeout ... party=ready,0,true` with the player at (0, 7.64, 245.33), alive, and a Client read at +65 s had `VoyageCurtain Enabled=false`. So the handoff watchdog released the player after a timeout once the fake teleport never moved them. This looks like the designed fail-safe, with no real teleport to follow; I note it so the Game Master sees the Studio-fake behaviour is "released after timeout", not "frozen".
- The one screenshot (taken after the handoff, ~+25 s) shows the lit pier, the ship, the wallet 100, and a cream band across the lower part of the screen that is probably the curtain fading out. No human eye on the curtain at its fullest; the state is proven by `VoyageCurtain.Enabled` reads, not by the image.

MOVEMENT AUDIT:
- character_navigation: WORKS (step 3: (0.00, 8.60, 232.00) -> (0.00, 7.64, 245.33), 13.3 studs; 0.69 studs from the target)
- user_keyboard_input: NOT TESTED (the Walkthrough names no key or button; join is by DevHooks Rejoin)
- Mode used: NAV-ONLY
- Rounds spent on movement diagnosis: 0
- AgentControl fallbacks: - None
- Transports other than movement: Server DevHooks Invoke("NextJoinFacts"/"Rejoin"/"Voyage") as the Walkthrough prescribes (Rejoin is the join transport, since Studio has no second player); Client chunks for the Toast log arm, Toast read and the UI read.

ROUTE TAKEN:
- Planned: spawn HarborSpawn -> step 1 reads -> Toast arm, Q3, Rejoin (party full, stay) -> pier foot (0, 7.5, 246) -> Q2, Rejoin (party harbor has a berth, join) -> stop
- Actual: followed in order, one zone (Workspace.Map.HarborCove / Shore pier deck), no detours; never left the deck (x stayed 0). Rounds 1-2 start and step 1; rounds 3-7 step 2; rounds 8-10 step 3; rounds 11-14 step 4; rounds 15-17 extra evidence (screenshot, curtain geometry, end state); round 18 stop.

ROUND BUDGET:
- Rounds used: 18/20 | wall clock: under 10/20 min (Walkthrough box 20 min; play span os.clock 14185 -> 14346, about 2.7 min, plus tool latency) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 0 / 0

DEATHS: 0 total

WHAT WORKED:
- Join routing on a graduated kid: Stay/Graduated with no party; Stay/PartyFull when the party's harbor has no berth (Q3, rank 5, one toast index 36, DataState Ready, no handoff); JoinHarbor/PartyHarbor when it has one (Q2, rank 2).
- Handoff pipeline end to end: PlayerData.beginHandoff wrote Handoff=Sailing within 0.22 s of Rejoin, curtain up on the Client, save, claim, then TeleportPort's fake JoinParty on fake-rsv-2 (`code=ok attempts=1 result=Succeed`).
- Reserve lines named the right fake party members (9000000014 for Q3, 9000000013 for Q2) and no `FAKE-` code leaked into any [HF-M5] line.
- The step 2 Toast read `36` is an exact match, with no stray join toast.
- Handoff watchdog released the player (Handoff nil, DataState Ready, busy=false) about 70 s later without errors (`refused=Timeout`).
- Console and `GameStateBridge.recentErrors()` stayed clean the whole session.

BUGS FOUND:
- None

Issues Found:
- None

Console: clean (get_console_output at rounds 2, 7, 14: only `PlayerData: mode Memory ...`, `[HF-M5] Boot/Join/Hint/Reserve/Party/Handoff/Claim/Teleport` lines; no errors or warnings; recentErrors [] at rounds 8 and 17)
Screenshots: 1 taken, 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (Dev attributes untouched: DevServerMode=OpenSea, DevRouteOnJoin=true, DevFriendsJson 439 chars, DevSeedJson 294 chars, no DevVoyagesDark / DevHarborId / DevTeleportScript)

PLAY SESSION STOPPED: yes
