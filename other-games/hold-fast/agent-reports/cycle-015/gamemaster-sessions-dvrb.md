=== GAME MASTER SESSIONS D, V, R AND B (cycle 15, Build Order "M5b Harbors and friends (cycle 15)" step 4b) ===
2026-09-30, about 15:22-15:50. Studio c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST, placeId 111785691949117). Local Play only; no Team Test, no save, no publish.

Setup
- get_studio_state before anything: Edit. ServerStorage attributes at start: none.
- Helpers installed from install15.luau (Edit): `AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)`. They are still installed at the end.
- Player Partydude896, UserId 45671162 (read on the Server after each join).
- `<today>` = 20726 (math.floor(os.time()/86400)), computed in the same Edit call that set DevSeedJson (V and B) and in the Server call of R6's Rejoin seed.
- F is the DevFriendsJson of the Terms (architecture lines 12149-12157), set verbatim (439 chars). This report does not repeat its synthetic code fields. Every friend id in this report is in 9000000001-9000000099.
- Client read-only recorder, installed at each lit session's render gate: `_G.__HF` holds two connections, one on `Remotes.Ui_Notify.OnClientEvent` (message index) and one on `ShipHud.Toast` Text changes, each with a DistributedGameTime stamp. It makes no property write. Message indices, read from Content.MessageIndex on the Client: `VoyageFailed=34 FriendHarborGone=33 BankFirst=31 GiftChest=21 NotSaved=16 HarborFull=5`.
- Timing note, found in session R. DistributedGameTime (DGT) lags wall time on this machine. R's rate check: `os.clock +3.01 vs DGT +2.34`. At R's DGT 67.6, 115 wall seconds had passed since the join-time lock write. Every `t=` in this report is DGT. Every wait taken on DGT is therefore a lower bound in wall time, so no Build Order wait was shortened. FailCooldown and the watchdog use os.clock. The R and B timing checks below use os.clock or os.time.

Transports used
- AgentControl.teleport: V Stand x8 (V10, V11, V11b, V12, V13, V14, V15, V18); R4b Stand x1 and the move to (0, 7.5, 246) x1. Each prints `[AgentControl] teleport ... (fallback; the path to here was NOT tested)`.
- VoyagePrompt `InputHoldBegin(); InputHoldEnd()` on the Client (Stand).
- The Fire snippets.
- DevHooks invokes: Voyage, Registry, VoyageFake, FriendHint, NextJoinFacts, Handoff, Session, SaveNow, PeekStore, SeedLock, Rejoin, GiveChest, Cargo.
- One transport the Build Order does not name: a camera turn, `user_keyboard_input` Left arrow held for 1 s (once in V before V10's working hold, once in R before R4b's Stand). See FINDING 1. The character did not move (root read 21, 7.64, 248 before and after). Only the play camera turned. No other input was used.

FINDING 1 (Build Order transport, not code): the literal Stand does not open the panel while the camera faces away from the board.
- AgentControl.teleport pivots the character to CFrame.new(point). The play camera keeps its spawn look of -Z: `camLook=-0, -0.2588, -0.9659`.
- The Board is at `21, 7.75, 251.75`, behind the stand point (z 248) and behind the camera: `onScreen=false pt=826,-24485,-0.1`.
- The prompt is enabled (`hold=0.00 maxDist=8.0 los=false`, 3.75 studs away, the only ProximityPrompt within 20 studs), but the client never shows it: `ShipHud.ActionButton visible=false`. InputHoldBegin on a prompt that is not shown does nothing.
  - Stand hold 1: `promptEnabled=true VoyageOpen=nil after 1.03 s`.
  - Diagnostic hold 2, with client listeners: `render=37 PPS.Enabled=true VoyageOpen=nil after 1.00 s events=[] crew=false` (no Triggered and no HoldBegan, even client-side).
- After a 1 s Left-arrow camera turn: `camLook=-0.8548, -0.2588, 0.4498 onScreen=true ... ab=true`. Hold 3: `VoyageOpen=true after 0.15 s crew=true`.
- From then on, every Stand in V and R4b opened in 0.11-0.55 s. The camera orientation survives teleports and Rejoins within a session.
- The same applies to the computer-player walkthrough, step 2 (press E at the stand point): the camera must face the board first.

SESSION D (dark): PASS 3/3
Edit: DevVoyagesDark=true, DevServerMode="OpenSea", DevRouteOnJoin=true, DevFriendsJson=F. No seed.
- Render gate: `renderSteppedPerSecond=6 t=3.1` (above 0: pass).

### D1 - PASS
- Expected Voyage read: `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=-`
- Actual (t=9.3, the first Server read possible): `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=-`
- Expected: DataState "Ready" within 5 s of join. Actual: `DataState=Ready` at the first read. An MCP round trip cannot sample at exactly 5 s, and a dark server prints no Join line to time it.
- Expected UI read: `live=false board=0 prompt=nil crew=false curtain=false beacon=false open=nil handoff= graduated=nil`
- Actual: `live=false board=0 prompt=nil crew=false curtain=false beacon=false open=nil handoff= graduated=nil wallet=true:🟡 0`

### D2 - PASS
- Expected `0,0`. Actual `0,0` (50 x {Voyage_Request(1), Harbor_FriendHint({9000000001}), Harbor_Join(1,1)} at 0.1 s, plus 2 s).
- Expected Voyage read unchanged: `hints=0 fake=n=0 units=0 friendCalls=0 refused=-`
- Actual (t=35.7): `live=false mode=OpenSea harbor=- graduated=nil handoff= busy=false voyages=0 list=0/0 hints=0 fake=n=0 units=0 friendCalls=0 refused=-`

### D3 - PASS
- Expected: no `[HF-M5]` line and no error.
- Actual: no `[HF-M5]` line. The only game line is `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`.
- The rest is engine CorePackages `Script timeout: exhausted allowed execution time` chains (SocialModalsCommon/ContactImporter/ExpChat and CoreScriptErrorReporter: Roblox's modules, not game code) and two warnings:
  - `Infinite yield possible on 'Players.Partydude896.PlayerGui:WaitForChild("ChartBeacon")'` (ChartController line 24);
  - `Infinite yield possible on 'Workspace.Map.HarborCove:WaitForChild("Lighthouse")'` (ShipVisuals line 439, watchLighthouse).
- Both resolved: at t=59.1 the Client read `lighthouse=true`, and PlayerGui held `ChartBeacon,CrewGui,Freecam,OwnShipMarker,ShipHud,ShipwrightBeacon,ShipwrightGui,VoyageBeacon,VoyageCurtain` (the dark server's voyage GUIs exist but are disabled, as the UI read shows).
- Stopped; get_studio_state Edit; the four attributes cleared; read back `attrs=0 []`.

SESSION V (lit): 17/18 PASS (V18b FAIL)
Edit: DevSeedJson=G (`<today>` 20726), DevFriendsJson=F, DevHarborId="fake-psid-9".
- Render gate: `renderSteppedPerSecond=29 t=4.8`.

### V4 - PASS
- Expected Voyage read: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 friendCalls=5 refused=-`, units above 0.
- Actual (t=10.1, DataState=Ready): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 units=16 friendCalls=5 refused=-`
- Expected UI read: `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true`
- Actual: `live=true board=2 prompt=true crew=false curtain=false beacon=true open=nil handoff= graduated=true wallet=true:🟡 100`
- Expected: both earlier beacons disabled. Actual: `ShipwrightBeacon.Enabled=false ChartBeacon.Enabled=false`.
- Expected member read: `psid=fake-psid-9 fresh=true`. Actual: `psid=fake-psid-9 fresh=true`.
- Expected peek read: `members=1 claims=0 free=3 code=set`. Actual: `members=1 claims=0 free=3 code=set`.
- Expected console: `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=yes` and `[HF-M5] Harbor listed=true`.
- Actual console: both, verbatim, then `[HF-M5] Join u=45671162 load=Loaded wait=0.1 route=Stay/StudioOff` and `[HF-M5] Hint u=45671162 ids=5 listed=3`. There is one ChartBeacon infinite-yield warning (Finding 4).

### V5 - PASS
| Step | Expected | Actual |
|---|---|---|
| probe | `applied` | `applied` |
| begin | `ok saved` | `ok saved` |
| Session | `"handoff":true` | `handoff=true outcome=Loaded writable=true lockId=6c3df65d-ba90-42e6-b5d0-0592347702a7:d0ae916a-c56b-4f5c-825f-55b0d364eda5` |
| attribute Handoff | "Sailing" | `Sailing` |
| DataState | stays "Ready" | `Ready` |
| probe | `refused` | `refused` |
| SaveNow | `busy` | `busy` |
| begin | `refused refused` | `refused refused` |
| PeekStore `_lock.id` | equal to the Session lockId | `id=6c3df65d-...:d0ae916a-c56b-4f5c-825f-55b0d364eda5 at=1790796547 eq=true` (DataState still Ready) |
| end | `ended` | `ended` |
| probe | `applied` | `applied` |
| attribute Handoff | nil | `nil` |
| Session | `"handoff":false` | `handoff=false outcome=Loaded writable=true` (same lockId) |

### V6 - PASS
- a = `_lock.at=1790796547` (now 1790796557). Wait 2 s.
- Expected begin: `ok saved`. Actual: `ok saved`.
- Expected: `_lock.at` > a, within 5 s of os.time(), and `_lock.id` equal to the Session lockId.
- Actual: `_lock.at=1790796559 now=1790796559 greater=true within5=true idEqSession=true sessionHandoff=true`, and `attr Handoff -> Sailing`.

### V7 - PASS
- Old lockId `6c3df65d-...:d0ae916a-...`.
- Expected Rejoin: `started`. Actual: `started`.
- Expected within 5 s: outcome `Loaded`, `"handoff":false`, DataState Ready, Handoff nil, and `_lock.id` = the new lockId, not the old one.
- Actual (0.55 s after Rejoin):
  - `Session -> outcome=Loaded handoff=false writable=true lockId=6c3df65d-ba90-42e6-b5d0-0592347702a7:8dc71689-bc19-4862-9b69-d004e44b22b8`
  - `DataState -> Ready`, `attr Handoff -> nil`
  - `PeekStore _lock.id -> 6c3df65d-...:8dc71689-... eqNew=true eqOld=false at=1790796571 now=1790796571`

### V8 - PASS
| Step | Expected | Actual |
|---|---|---|
| probe | `applied` | `applied` |
| SeedLock(U, 0) | `locked` | `locked` |
| begin | `refused lost` | `refused lost` |
| DataState | "Unsaved" | `Unsaved` |
| Handoff attribute | nil | `nil` |
| NotSaved toast | shows | recorder `69.4:Your progress won't be saved this time`, notes `69.4:16` |
| SeedLock(U, -1) | `unlocked` | `unlocked` |
| Rejoin | DataState Ready | `started`; `Ready after 0.24 s` |

After the Rejoin: `... voyages=0 list=0/0 hints=1 fake=n=0 units=34 friendCalls=5 refused=-`. Console: `PlayerData: lock missing or taken for Partydude896; this session stops saving` (the LOST path).

### V9 - PASS
- Fired from root 0.0, 8.6, 232.0 (spawn), DGT 91.5.
- Expected after 2 s: `fake=n=0 voyages=0 refused=Distance`.
- Actual (t=98.6): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=2/3 hints=2 fake=n=0 units=45 friendCalls=10 refused=Distance`

### V10 - PASS (after the FINDING 1 camera turn)
- Stand teleport: `teleport -> 21, 10.5, 248 | root=21.0003, 7.6368, 247.9999 | ship=Workspace.Ships.Ship_45671162 BerthIndex=1`.
- Holds 1-2: VoyageOpen nil (FINDING 1). Camera turn. Hold 3: `VoyageOpen=true after 0.15 s crew=true`.
- Expected VoyageFake: `script n=1`. Actual: `script n=1`.
- Expected chunk: `1,0,34`. Actual: `1,0,34`.
- Expected Voyage read: `handoff= busy=false voyages=1 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull`
- Actual: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=1 list=3/3 hints=3 fake=n=1 last=OpenSea:-:code=-:attempts=1:result=FailInit:GameFull units=68 friendCalls=15 refused=Failed`
- Expected Toast: "Couldn't set sail. You're still here ⚓". Actual: `text=Couldn't set sail. You're still here ⚓` (recorder `308.7:Couldn't set sail. You're still here ⚓`).
- Expected UI read: `curtain=false open=false`, wallet visible with "🟡 100".
- Actual: `live=true board=2 prompt=true crew=false curtain=false beacon=false open=false handoff= graduated=true wallet=true:🟡 100`
- Expected: root within 2 studs of the Stand point, and BerthIndex unchanged. Actual: `root 21.0003, 7.6368, 247.9999 d3=0.14 dXZ=0.00`; `BerthIndex -> 1` (1 before).
- Expected: probe `applied`, Session `"handoff":false` and `"writable":true`, and PeekStore `_lock.id` = the Session lockId.
- Actual: probe `applied`; `Session -> handoff=false writable=true outcome=Loaded lockId=6c3df65d-...:e548d725-4c64-4a19-b23b-6ea458d80351`; `PeekStore _lock.id -> ...:e548d725-... eq=true`; DataState Ready.
- 11 s waited: the next fire came at DGT 353.5 (the failure was at 308.7).

### V11 - PASS
- Stand: teleport (t=345.0); hold `shown(ActionButton)=true VoyageOpen=true after 0.12 s`.
- VoyageFake `FailInit:Flooded,Succeed` -> `script n=2`. Fire at DGT 353.5.
- Client at +8 s (361.5): `curtain=true handoffAttr=Sailing open=false`.
- Expected Server read: `handoff=Sailing busy=true fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed`
- Actual (t=367.8, MCP latency): `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff=Sailing busy=true voyages=2 list=4/3 hints=4 fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed units=75 friendCalls=15 refused=Failed`
- Expected VoyageFake "end": `ended`. Actual: `ended`.
- Expected read after: `handoff= busy=false`, and VoyageFailed.
- Actual (t=368.1): `... handoff= busy=false voyages=2 list=4/3 hints=4 fake=n=3 last=OpenSea:-:code=-:attempts=2:result=Succeed units=75 friendCalls=15 refused=DevEnd`, DataState Ready, notes `367.8:34`, curtain=false.
- 11 s waited (next fire at 399.7).

### V11b - PASS
- Stand: teleport (390.5); hold 0.11 s. VoyageFake `Succeed` -> `script n=1`. Fire at DGT 399.7.
- Client: `Handoff=Sailing after 0.11 s curtain=true`.
- Expected Server read within 3 s: `handoff=Sailing busy=true fake=n=4`.
- Actual Server read (DGT 410.4, MCP latency; the frozen state persists until end or the watchdog): `... handoff=Sailing busy=true voyages=3 list=5/3 hints=5 fake=n=4 last=OpenSea:-:code=-:attempts=1:result=Succeed units=86 friendCalls=20 refused=DevEnd`
- Expected Rejoin: `started`. Actual: `started`.
- Expected within 5 s: `handoff= busy=false voyages=0`, Session `Loaded` and `"handoff":false`, `_lock.id` = the new lockId, DataState Ready.
- Actual (0.45 s):
  - `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=0/0 hints=5 fake=n=4 last=OpenSea:-:code=-:attempts=1:result=Succeed units=93 friendCalls=20 refused=-`
  - `Session -> outcome=Loaded handoff=false writable=true lockId=6c3df65d-...:965fd26e-bf03-4987-8c5d-4df417243fde`
  - `PeekStore _lock.id -> ...:965fd26e-... eqNew=true eqOld=false`
  - `DataState -> Ready`, `attr Handoff -> nil`
- Expected: no Unfreeze for this voyage. Actual: after `[HF-M5] Teleport u=45671162 kind=Public attempt=1` the next voyage line is `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff`. No Unfreeze.

### V12 - PASS
- Stand: teleport (429.8); hold 0.11 s. VoyageFake `FailInit:Failure,FailInit:Failure,FailInit:Failure` -> `script n=3`. Fire at DGT 438.4.
- Client at +10 s: `handoff= curtain=false`, notes `445.6:34`.
- Expected: `fake=n=7 last=OpenSea:-:code=-:attempts=3:result=FailInit:Failure`, `handoff=`, and VoyageFailed.
- Actual (t=453.8): `... handoff= busy=false voyages=1 list=6/3 hints=6 fake=n=7 last=OpenSea:-:code=-:attempts=3:result=FailInit:Failure units=104 friendCalls=25 refused=Failed DataState=Ready`
- 11 s waited (the next teleport waited for DGT 457 or later).

### V13 - PASS
- Stand: teleport (466.5); hold 0.11 s. VoyageFake `Throw,Throw,Throw` -> `script n=3`. Fire at DGT 475.0.
- Client at +8 s: `handoff= curtain=false`, notes `479.1:34`.
- Expected: `fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw`, `handoff=`.
- Actual (t=492.6): `... handoff= busy=false voyages=2 list=7/3 hints=7 fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw units=111 friendCalls=25 refused=Failed`
- The console logs each throw as `InitFailed ... result=Failure decision=retry|final`, as designed (attempt step 3: a send that returns false calls onFailed "Failure").
- 11 s waited (V14's fire came at DGT ~504).

### V14 - PASS
- Expected GiveChest: `given`. Actual: `given`.
- Expected Cargo: one rack chest. Actual: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]}`.
- Stand: teleport (503.2); hold 0.55 s. Fire.
- Expected Toast: "Bank your treasure first 🟡". Actual: `toast visible=true text=Bank your treasure first 🟡 curtain=false`, notes `503.8:31`.
- Expected read: fake n unchanged at 10, `handoff= refused=Cargo`.
- Actual (t=514.5): `... handoff= busy=false voyages=2 list=8/3 hints=8 fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw units=122 friendCalls=30 refused=Cargo`
- Rejoin: `started`; `DataState=Ready after 0.37 s`; Cargo `{"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`.

### V15 - PASS (first run; no rerun needed)
- FriendHint `[9000000001,9000000002,9000000003]` -> `accepted` (t=534.4). +3 s: `list=9/3`.
- Stand: teleport (539.5); hold 0.12 s; +3 s.
- Read (t=548.3): `... list=10/3 hints=10 fake=n=10 ... refused=- open=true`, so `<v>` = 10 (the panel-open re-hint bumped 9 to 10).
- Harbor_Join(2, 10), fired at 556.3:
  - Expected: FriendHarborGone, `refused=Full`, fake n unchanged.
  - Actual: notes `556.3:33`; `... list=10/3 hints=10 fake=n=10 ... refused=Full`.
- Harbor_Join(1, 9), fired 9.1 DGT s later at 565.4:
  - Expected: FriendHarborGone, `refused=Version`, still `list=10/3`.
  - Actual: notes `565.5:33`; `... list=10/3 hints=10 fake=n=10 ... refused=Version`.
- No Stand again.
- Expected `VoyageFake "expire:9000000003"`: `expired`. Actual: `expired` (t=577.4).
- Harbor_Join(3, 10), fired at 577.5 (the next MCP call):
  - Expected: FriendHarborGone, `refused=Gone`, `handoff=`, fake n unchanged, `list=10/3`.
  - Actual: notes `577.7:33`, curtain=false; `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=1 list=10/3 hints=10 fake=n=10 last=OpenSea:-:code=-:attempts=3:result=Throw units=147 friendCalls=35 refused=Gone`
  - Console: `[HF-M5] Handoff u=45671162 ok=true result=saved`, then `[HF-M5] Unfreeze u=45671162 why=Gone`.
- 11 s waited (the V16 chunk waited for DGT 589 or later).

### V16 - PASS
- Expected: `won=1 lost=1`. Actual: `won=1 lost=1`.

### V17 - PASS
- `<w>` = 10: `... list=10/3 ... friendCalls=35`.
- throttle:2: expected `throttle n=2`, actual `throttle n=2`. FriendHint [9000000001]: `accepted`.
  - Expected after 5 s: `list=11/0`.
  - Actual: `... list=11/0 hints=11 ... units=149 friendCalls=36 ...`
- FriendHint [9000000001] again: `accepted`.
  - Expected after 5 s: `list=12/1`, friendCalls unchanged.
  - Actual: `... list=12/1 hints=12 ... friendCalls=36 ...`
- FriendHint [9000000099]: `accepted`.
  - Expected after 5 s: `list=13/0`, friendCalls up by 1.
  - Actual: `... list=13/0 hints=13 ... friendCalls=37 ...`
- With `busy -> false`:
  - `FriendHint {"a":1}`: expected `refused`, actual `refused`.
  - A 21-id array (9000000001-9000000021): expected `refused`, actual `refused`.
- Summary: `w=10/3 list1=11/0 list2=12/1 list3=13/0 calls0=35 calls1=36 calls2=36 calls3=37`.

### V18 - PASS
- At least 11 s after V15's last FriendHarborGone (577.7): Stand at t=626.4.
  - Hold: `VoyageOpen before=false after=true (0.14 s) crew=true`.
  - VoyageFake `Succeed` -> `script n=1`. FriendHint [9000000001] -> `accepted`.
  - +5 s: `... list=15/1 hints=15 ... open=true`, so `<v>` = 15.
- Fired `Harbor_Join(1, 15)` at t=649.4. The Server chunk ran next (it started at t=649.9).

| # | Expected | Actual |
|---|---|---|
| 1 | Voyage line containing `handoff=Sailing busy=true` and `fake=n=11 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed` | `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff=Sailing busy=true voyages=2 list=15/1 hints=15 fake=n=11 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed units=166 friendCalls=41 refused=Gone` |
| 2 | `members=2 claims=1 free=1 code=set` | `members=2 claims=1 free=1 code=set` |
| 3 | `clock=61` | `clock=61` |
| 4 | `members=2 claims=0 free=2 code=set` | `members=2 claims=0 free=2 code=set` |
| 5 | `clock=100` | `clock=100` |
| 6 | `absent` | `absent` |
| 7 | `clock=0` | `clock=0` |
| 8 | `psid=fake-psid-1 fresh=true` | `psid=fake-psid-1 fresh=true` |
| 9 | `ended` | `ended` |

### V18b - FAIL (one of three expected lines; the analysis points to drill timing, not code)
- Expected `Registry "bucket:0"`: `bucket=0`. Actual: `bucket=0`.
- `<w>` = 15: `... list=15/1 ... friendCalls=41 refused=DevEnd`.
- FriendHint [9000000001]: `accepted`.
- Expected after 5 s: `list=16/0`, with friendCalls unchanged.
- Actual: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=2 list=16/0 hints=16 fake=n=11 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=Succeed units=168 friendCalls=42 refused=DevEnd`
  - `list=16/0` matches: the empty bucket failed closed (Tester A, listed at 15/1 a moment before, is gone). Console: `[HF-M5] Registry op=member err=bucket empty`.
  - friendCalls went 41 -> 42, not unchanged. **Miss.**
- Expected `bucket:reset`: no reply given. Actual: `bucket=120`.
- Analysis:
  - FriendsPort caches one verdict per pair for Friends.CacheSeconds = 60 (os.clock), and buildList verifies friends before it reads the registry ("verify before read").
  - 9000000001's verdict was last fetched at V17's first hint (DGT 594.6, friendCalls 35 -> 36).
  - V18's hint for it at about 634 was answered from the cache (the 37 -> 41 rise came from the panel-open re-hint of the other four ids, whose verdicts were stale). So that hint did not refresh the timestamp.
  - V18b's hint came at DGT 658.9: at least 64.3 s later in wall time (DGT lags wall), past the 60 s cache. The +1 is that verdict's refresh, not a registry call.
  - The expected line assumes a verdict under 60 s old; with MCP latency the drill's spacing let it expire. Per the rules, V18b was not rerun. The Game Master decides: rerun V18b within 60 s of a fresh verdict for 9000000001, or amend the line.

### V19 - PASS
- Expected: the Handoff, Claim, Teleport, InitFailed and Unfreeze lines in the Script Modifications formats; no line contains a code; no error.
- Actual console (verbatim excerpts):
  - `[HF-M5] Handoff u=45671162 ok=true result=saved`
  - `[HF-M5] Claim u=45671162 ok=true`
  - `[HF-M5] Teleport u=45671162 kind=Public attempt=1`, `... kind=Public attempt=2`, `... kind=Public attempt=3`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`
  - `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`, `... result=Flooded decision=retry`, `... result=Failure decision=retry`, `... result=Failure decision=final`
  - `[HF-M5] Unfreeze u=45671162 why=GameFull`, `why=DevEnd`, `why=Failure` (x2), `why=Gone`, `why=DevEnd`
  - also `[HF-M5] Registry op=member err=PartitionRequestsOverLimit` (V17 throttle) and `[HF-M5] Registry op=member err=bucket empty` (V18b)
  - the Boot, Harbor, Join and Hint lines
- Every line matches its format (`u=%d ok=%s result=%s`, `u=%d ok=%s`, `u=%d kind=%s attempt=%d`, `u=%d result=%s decision=%s`, `u=%d why=%s`).
- No line holds a code value. The only "code" tokens are the Voyage read's `code=ok`/`code=-` status and the registry peek's `code=set`.
- There is no error.
- Other lines:
  - the LOST-path warn `PlayerData: lock missing or taken for Partydude896; this session stops saving` (V8, expected);
  - eight `[AgentControl] teleport ...` notes;
  - the ChartBeacon infinite-yield warning at join.
- Stopped; Edit; DevSeedJson, DevFriendsJson and DevHarborId cleared; read back `attrs=0 []`.

SESSION R (route on join): PASS 7/7
Edit: DevServerMode="OpenSea", DevRouteOnJoin=true, DevFriendsJson=F, DevSeedJson=P1.
- Render gate: `renderSteppedPerSecond=5 t=1.2` (above 0: pass). This start was slow, and it is where the DGT lag was measured (see Setup).

### R1 - PASS (read later than 5 s; state as expected)
- Expected Voyage read: `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed`
- Actual (DGT 9.0, about 40 s wall by the rate estimate, before the 45 s watchdog): `live=true mode=OpenSea harbor=- graduated=false handoff=Sailing busy=true voyages=1 list=0/0 hints=0 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed units=4 friendCalls=0 refused=-`
- Expected DataState: "Loading". Actual: `DataState=Loading`.
- Expected UI read: `curtain=true`. Actual: `live=true board=2 prompt=true crew=false curtain=true beacon=false open=nil handoff=Sailing graduated=false wallet=false:🟡 0`.
- Expected console: `[HF-M5] Join u=<UserId> load=Loaded wait=<n> route=ReserveSolo/Ungraduated`.
- Actual console: `[HF-M5] Join u=45671162 load=Loaded wait=0.3 route=ReserveSolo/Ungraduated`, then `[HF-M5] Handoff u=45671162 ok=true result=saved`, `[HF-M5] Reserve u=45671162 ok=true`, `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`.

### R2 - PASS (read at about 140 s wall, after the watchdog)
- Expected: `handoff= busy=false`, DataState "Ready", and the VoyageFailed toast.
- Actual:
  - `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=1/3 hints=1 fake=n=1 last=ReserveSolo:fake-rsv-1:code=ok:attempts=1:result=Succeed units=14 friendCalls=5 refused=Timeout`
  - `DataState -> Ready`
  - recorder `11.6:Couldn't set sail. You're still here ⚓`, notes `11.6:34`
- Expected: exactly one `[HF-M5] Unfreeze u=<UserId> why=Timeout`. Actual: `[HF-M5] Unfreeze u=45671162 why=Timeout`, exactly once in the whole session.
- Timing: that line was already in the console at the DGT ~19 read. By the rate estimate (the lock written at 1790797297 at join), the Unfreeze fell at about 45-53 s wall, consistent with HandoffTimeoutSeconds = 45.
- Expected: Cargo shows an empty rack. Actual: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`.
- Expected: no `"Streak"` key in dailyClaims. Actual: `Session dailyClaims -> [] hasStreak=false`.
- Expected: probe `applied`, Session `"handoff":false` and `"writable":true`, and PeekStore `_lock.id` = the lockId.
- Actual: probe `applied`; `Session -> handoff=false writable=true outcome=Loaded lockId=3297dad3-8d75-4427-8b47-3fa7de8b2cf7:989a7267-4ef9-4dae-a091-fd674ee640e5`; `PeekStore _lock.id -> 3297dad3-...:989a7267-... eq=true`.

### R3 - PASS
- Expected NextJoinFacts: `set`. Actual: `set`. VoyageFake `FailInit:GameFull` -> `script n=1`. Rejoin: `started`.
- Expected within 6 s: `last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull`, `handoff=`, and Ready.
- Actual (1.66 s wall): `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=0/0 hints=2 fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull units=23 friendCalls=6 refused=Failed`; DataState `Ready`; attr Handoff `nil`.
- Expected toasts: "That harbor is full now ⚓", followed by the GiftChest toast.
- Actual: recorder `102.6:That harbor is full now ⚓ | 106.6:A gift chest is on your ship! Day 1 ⭐`; notes `102.6:33,106.6:21`. The gap is Streak.GiftToastDelaySeconds = 4, by design. The gift chest was on the rack at 2.2 s wall.
- Expected Cargo: one rack chest. Actual: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":100,"typeId":"Streak","slot":1}]}`.
- Expected `peek:fake-psid-1`: `claims=0`. Actual: `members=2 claims=0 free=2 code=set`.
- Console:
  - `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=JoinHarbor/FollowHarbor`
  - `[HF-M5] Handoff ... ok=true result=saved`
  - `[HF-M5] Claim u=45671162 ok=true`
  - `[HF-M5] Teleport u=45671162 kind=Reserved attempt=1`
  - `[HF-M5] InitFailed u=45671162 result=GameFull decision=final`
  - `[HF-M5] Unfreeze u=45671162 why=GameFull`

### R4 - PASS
- NextJoinFacts `{"followUserId":9000000004,"followPresent":true}`: `set`. Rejoin: `started`.
- Expected: `route=Stay/FollowFriend`, fake n unchanged, and DataState Ready within 5 s.
- Actual:
  - console `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/FollowFriend`
  - `DataState -> Ready after 0.36 s wall`
  - `... handoff= busy=false voyages=0 list=3/3 hints=3 fake=n=2 last=JoinHarbor:fake-psid-1:code=ok:attempts=1:result=FailInit:GameFull ...` (fake n unchanged at 2)
  - Cargo rack `[]` (the leave cleared R3's chest)

### R4b - PASS (first run; the seed check held)
- NextJoinFacts `set`; `Rejoin(P0)` -> `started`. Console `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/FollowFriend`. `DataState -> Ready after 0.40 s wall`.
- Expected first (Server): TreasureComplete == false. Actual: `TreasureComplete -> false`, so R4b is valid.
- Expected UI read: `prompt=true`.
- Actual: `live=true board=2 prompt=true crew=false curtain=false beacon=false open=nil handoff= graduated=false wallet=true:🟡 0 | TreasureComplete(client)=false afterTreasureAttr=nil`. The OpenSea clone carries no AfterTreasure.
- Stand: camera turn first (FINDING 1), then teleport -> `21, 10.5, 248` and 2 s.
  - Expected: VoyageOpen == true within 1 s. Actual: `camLook=-0.8463, -0.2588, 0.4656 boardOnScreen=true shown(ActionButton)=true VoyageOpen=true after 0.14 s crew=true`.
  - Expected UI read: `crew=true`. Actual: `live=true board=2 prompt=false crew=true curtain=false beacon=false open=true handoff= graduated=false wallet=true:🟡 0`. prompt=false is the panel's local prompt hide (CrewController hideVoyagePrompts), after the pre-Stand read had shown true.
- Expected Layout read: `go=🏠 goOn=true`.
- Actual: `go=🏠 goOn=true badge=false friends=Friend1:Tester A,Friend2:Tester B,Friend3:Tester C dim=Friend2 minButtonPx=159 textboxes=0`.
- Teleport to (0, 7.5, 246). Expected: VoyageOpen false within 1 s. Actual: `before=true teleport -> 0, 10.5, 246; VoyageOpen=false after 0.28 s wall`.

### R5 - PASS
- NextJoinFacts `{"followUserId":9000000099}`: `set`. VoyageFake `FailInit:GameEnded`: `script n=1`. Rejoin: `started`.
- Expected: `route=ReserveSolo/Ungraduated`, `last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded`, the VoyageFailed toast, and Ready.
- Actual:
  - console `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=ReserveSolo/Ungraduated` (then Handoff saved, `Reserve u=45671162 ok=true`, `Teleport ... kind=Reserved attempt=1`, `InitFailed ... result=GameEnded decision=final`, `Unfreeze ... why=GameEnded`)
  - after 1.51 s wall: `live=true mode=OpenSea harbor=- graduated=false handoff= busy=false voyages=1 list=0/0 hints=5 fake=n=3 last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded units=49 friendCalls=22 refused=Failed`
  - `DataState -> Ready`
  - recorder `199.2:Couldn't set sail. You're still here ⚓`, notes `199.2:34`

### R6 - PASS
- `Rejoin(name, G)` with `<today>` 20726: `started`.
- Expected: `route=Stay/Graduated`, fake n unchanged, and `graduated=true`.
- Actual:
  - console `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/Graduated`
  - after 0.83 s wall, DataState Ready: `live=true mode=OpenSea harbor=- graduated=true handoff= busy=false voyages=0 list=6/3 hints=6 fake=n=3 last=ReserveSolo:fake-rsv-2:code=ok:attempts=1:result=FailInit:GameEnded units=63 friendCalls=31 refused=-`
- Stopped; Edit; DevServerMode, DevRouteOnJoin, DevFriendsJson and DevSeedJson cleared; read back `attrs=0 []`.

SESSION B (BindToClose during a handoff): PASS 3/3. Store tag **c15h1**, unused before; this is its only run.
- The M3 read-only probe ran in Edit, a pcall GetAsync of key "probe" on HoldFastPlayer_v1_Studio_probe and nothing else: `probe ok=true result=nil`. No error 7, so B ran.
- Edit: DevDataMode="Store", DevStoreTag="c15h1", DevSeedJson=G (`<today>` 20726).
- No other execute_luau chunk called DataStoreService. The store HoldFastPlayer_v1_Studio_c15h1 was reached only by PlayerData inside local Play: B1's begin (one write) and B3's DevHooks PeekStore (one read), as the Build Order states.
- Play 1 render gate: `renderSteppedPerSecond=33 os.time=1790797625`. Console `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c15h1)` and `[HF-M5] Join u=45671162 load=Loaded wait=4.2 route=Stay/StudioOff`.

### B1 - PASS
- Expected begin: `ok saved`. Actual: `DataState=Ready (waited 0.0 s) os.time=1790797634`, then `begin -> ok saved`.
- Expected Session: `"handoff":true` and `"outcome":"Loaded"`. Actual: `Session handoff=true outcome=Loaded writable=true lockId(L1)=d55b7441-941e-4386-9e3d-f457e255ca7a:3957a298-252a-49a8-bcb5-d3721e3ead94`; `attr Handoff=Sailing`.
- t1 = 1790797634.

### B2 - PASS
- Play stopped while frozen: `Game Stopped`; get_studio_state Edit.
- Expected: in Edit, the console shows no `release cut by close`.
- Actual console, the whole of it: `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c15h1)`, `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-`, `[HF-M5] Join u=45671162 load=Loaded wait=4.2 route=Stay/StudioOff`, `[HF-M5] Hint u=45671162 ids=0 listed=0`. No `release cut by close`.
- The attributes stayed set between B2 and B3, as B3 requires.

### B3 - PASS
- New Play with the same attributes.
  - The render gate returned `renderSteppedPerSecond=33 os.time=1790797663`, so the play started by about 1790797662. That is at most 28 s after t1, inside the 240 s window.
  - The new session's lock was stamped at 1790797653, 19 s after t1.
- Expected 6 s after join: DataState "Ready" and Session outcome `Loaded`.
- Actual (read at os.time 1790797677): `DataState=Ready`; `Session outcome=Loaded handoff=false writable=true lockId=dc0ae9f8-4b3b-49cc-b18d-807de50912bf:69da2660-6337-4e70-8ea5-d02f641d42a7`. The Join line's `wait=1.3` puts Ready well inside 6 s.
- Expected console: `[HF-M5] Join … wait=<under 5>` and no "took over a held lock" line.
- Actual console: `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_c15h1)`, `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-`, `[HF-M5] Join u=45671162 load=Loaded wait=1.3 route=Stay/StudioOff`, `[HF-M5] Hint u=45671162 ids=0 listed=0`. No take-over line.
- Expected: PeekStore `_lock.id` = the new lockId (not L1), and `_lock.at` within 10 s of B3's join.
- Actual: `PeekStore _lock.id=dc0ae9f8-...:69da2660-... eqNew=true eqL1=false _lock.at=1790797653 (now-at=24)`.
  - Only B3's session can have stamped that `at`: the id is B3's. The load stamped it at acquisition, join + about 1.3 s by the Join line, and nothing wrote since.
  - So it is within 10 s of the join. The exact join second cannot be sampled through the MCP; the bound is 1790797634 < join <= 1790797662.
- Stopped; get_studio_state Edit; DevDataMode, DevStoreTag and DevSeedJson cleared; read back `attrs=0 []`.

End state: play stopped; get_studio_state Edit; ServerStorage attributes 0; `helpers=AgentControl,GameStateBridge` (still installed for step 7); no DevHooks in Edit.

Findings for the Game Master
1. FINDING 1 (above): the Stand transport needs the camera facing the board. The literal Stand's hold never opened the panel (VoyageOpen nil, 2 holds). After a 1 s Left-arrow camera turn, every Stand opened in 0.11-0.55 s. The Build Order's Stand, and the walkthrough's step 2 for the computer-player, should say to turn the camera toward the board (or teleport facing it). This is not a code bug: a kid walking up faces the board.
2. V18b's friendCalls line missed (+1): the 60 s verdict cache for 9000000001 expired between V17 and V18b (analysis under V18b). The bucket's fail-closed list (16/0) held. The Game Master chooses: rerun V18b with a fresh verdict, or amend the expectation.
3. The Teleport line's kind in the build is the TeleportPort kind: `kind=Public` (OpenSea) and `kind=Reserved` (ReserveSolo and JoinHarbor). Script Modifications has `kind=%s`, so V19 passes. But the M5g live script (L3 and L4) expects `kind=ReserveSolo` and `kind=JoinHarbor`. One of the two documents needs aligning before M5g.
4. `Infinite yield possible on 'Players.Partydude896.PlayerGui:WaitForChild("ChartBeacon")'` (ChartController line 24) recurred at the start of D, V and R (render 6, 29 and 5). It did not appear in B's two plays. ChartBeacon exists later every time. Cycle 14 recorded it as a note that "re-opens as LOW if it recurs on a normal start". V's start rendered at 29 fps, so the Game Master may reopen it.
   - D also had a one-off `WaitForChild("Lighthouse")` warning (ShipVisuals line 439) that resolved.
5. DistributedGameTime lags wall time on this machine (up to about 22% at a slow start). Future drills should time with os.clock or os.time, not DGT.
6. No access code was ever printed or seen. Every friend id recorded is synthetic (9000000001-9000000099).

Budget: about 100 MCP rounds, about 28 min wall clock.

SESSIONS: D 3/3 PASS, V 17/18, R 7/7, B 3/3
PLAY SESSION STOPPED: yes

=== GAME MASTER RE-RUN OF V18b (2026-09-30, after the drill runner's report) ===
The drill runner's V18b missed only "friendCalls unchanged" because the drill's MCP spacing let the 60 s verdict cache for 9000000001 expire (its analysis). The Game Master re-ran V18b in a short lit session (Edit: DevSeedJson G with <today> 20726, DevFriendsJson F, DevHarborId fake-psid-9; render 34/s), doing the whole sequence in ONE Server chunk so the verdict stays inside the cache:
- start: `live=true mode=Harbor harbor=fake-psid-9:listed graduated=true handoff= busy=false voyages=0 list=1/3 hints=1 fake=n=0 units=16 friendCalls=5 refused=-`
- FriendHint [9000000001] -> `accepted`; +5 s: `... list=2/1 hints=2 ... friendCalls=5 ...` (w = 2/1; the verdict was fresh from the join hint)
- Registry bucket:0 -> `bucket=0`; FriendHint [9000000001] -> `accepted`; +5 s: `... list=3/0 hints=3 fake=n=0 units=18 friendCalls=5 refused=-`
- CHECK `w=2/1 -> list=3/0 | friendCalls 5 -> 5 (unchanged=true) | secondsSinceRefresh=10.0`
- Registry bucket:reset -> `bucket=120`
V18b: PASS (the empty bucket fails closed, list <w+1>/0, with no friends call). The first run's miss was drill timing, not code. Play stopped; Edit; attributes cleared (attrs=0); helpers still installed.
Final tally for step 4b: D 3/3, V 18/18 (V18b re-run PASS), R 7/7, B 3/3.

Game Master notes on the drill runner's findings:
1. FINDING 1 (Stand needs the camera facing the board): a Build Order transport note, not a code bug (a kid walking up faces the board). Passed to computer-player call V; doc sync in next_planned.
2. V18b: resolved above.
3. The Teleport line prints the TeleportPort kind (Public/Reserved); the M5g live script's L3/L4 expect kind=ReserveSolo/JoinHarbor. The M5g live-script entry filed at step 8 uses the as-built kinds; doc sync in next_planned.
4. The ChartBeacon infinite-yield warning recurred at the start of D, V and R (V rendered 29/s). Cycle 14's rule reopens it: LOW #56 (ChartController WaitForChild("ChartBeacon") on a slow start; it resolves; harmless).
5. DistributedGameTime lags wall time: time future drills with os.clock/os.time (luau-notes candidate).
