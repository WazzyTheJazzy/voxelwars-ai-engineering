=== GAME MASTER SESSION SPR (cycle 18, fix round 1 re-run, Build Order "M5c2 Splash and chase (cycle 18)" → "Fix round 1 re-run" step 5) ===
2026-10-08, about 17:23-17:30 EDT (os.time 1791494602-1791494986). Studio d88416d3-2b7a-4711-bc30-418385938fed (HOLD FAST, Team Create). Build: mirror 18b (3778287): re-review PASS on 2 lenses, playtester PASS 8/8.
Local Play only (start_stop_play), one session. No Team Test, save or publish, and no script edit. No instance was created or destroyed in Edit. Only the two Dev attributes below were set, then cleared.

RESULT: SPR 6/6 (rows SP0, SP1 without Cam on dummy (held) and its capture, SP3, SP4, SP5, SP10). 0 MISS, 0 VOID.
- The fix holds on both sides.
  - Server Dummy read: `group=16/16 pushers=0 seen=0 groups=9`.
  - Client Dummy read: `client group=16/16 pushers=0 groups=9`.
  - Walk-in: `flat=0.15 v=0.07 under=Workspace.Ships.Rival_1.… dummyMoved=0.000`.
- Both former MISS lines now pass with the doc's own rivals and no workaround:
  - SP3 `SpawnRival (port)` → `rival=Rival_2 key=-1002 …`;
  - SP5 `SpawnRival (port)` → `rival=Rival_3 key=-1003 …`.
  In each case the empty-handed carrier was standing first (`carrier.standing=true holding=false`).
- `collide=2` (informational) still reads on both sides: the engine still forces the torso CanCollide, and the group makes it harmless.

Setup
- get_studio_state before anything: `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Player: Partydude896, UserId 45671162. Memory store (`PlayerData: mode Memory`).
- `<today>` = 20734, computed in the same Edit call that set GV.
- Timing: os.clock. The Server and Client share it in local Play; the RaidMe reply and the client toast stamps line up to within 0.06 s.

Dev attributes
- Set on ServerStorage in Edit before start_stop_play, in one call. That call also gave the pre-session read:
  `before=[] preDev=0 helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) zone=0, 52, 120 rivalCarrier=false devNoCollide=false groups=[Default,Ships,Gangplanks,Characters,LocalCharacter,Cannonballs,SinkingShips,AiShips] today=20734 ostime=1791494602 jsonOk=true after=[DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20734,"loginStreak":1,"dailyClaims":{"Streak":20734,"Chart":20734},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}} | DevServerMode=OpenSea] dev=2`
  - DevSeedJson is GV verbatim, with loginDay, Streak and Chart = 20734.
  - DevNoCollide was not registered in Edit before play. There were 8 groups: Default and Main's 7.
- Cleared in Edit after play stopped and get_studio_state read Edit:
  `cleared; before=[DevSeedJson={…GV, loginDay 20734…} | DevServerMode=OpenSea] after=[] ostime=1791494986`
- No Dev attribute was set while the session ran.

Render gate (Client, the first chunk after `Game Started`; the arm order)
- Reply: `renderSteppedPerSecond=35 | toasts armed, run 1 | state armed | stamps armed | gameTime=13.45 clock=195407.78 name=Partydude896 uid=45671162 char=true DataState=Ready root=0, 8.63792896270752, 232 aboard=` (PASS).
- The chunk ran, in order and before any DH op: the Render snippet, the Toast log arm and the State spy (all verbatim), then my timing stamps (test aids, below).
- gameTime was 13.45 (≥ 12). That matters only for a 44 near join, and SPR expects none: GV has protectedVoyagesLeft 0.
- Same-round Render reads: 33, 34, 36, 35, 31, 34 and 34. Watcher windows counted 14 frames in 0.62 s, 20 in 0.63 s, 19 in 0.62 s and 19 in 0.61 s.
- Nothing read 15 or lower, so studio-front2.ps1 was not run and no row is VOID.

Transports and test aids (reported)
- DevHooks (Server): Mode, Respawn, GiveChest, SpawnRival (port only), RaidMe carry, Steal, Cargo, RivalLetGo, ShieldEnd own.
- AgentControl.teleport, 6 times (all listed in the console under SP10):
  - the pier;
  - own-local (0, 8, 6), twice;
  - Rival_2's carrier stand point;
  - Rival_2's stand point;
  - Rival_3's carrier stand point.
  There was no resetCharacter and no farstarboard spawn.
- Apron move (Server datamodel): away in SP0 only. Stopping play restored it: Edit reads 0, 52, 120.
- Client, verbatim: the Render snippet, the Toast log arm, the State spy, the StealView read, the Dummy read (Client), the Walk-in read (its root stand-in is the doc's reported transport), TurnTo (Rival_2 twice, Rival_3 once), SP3's press arm, SP4's fx-clear line and Burst check, the Steal hold (Rival_2), Cargo_Drop:FireServer and Crew_Splash:FireServer.
- user_mouse_input: moveTo `LocalPlayer.PlayerGui.ShipHud.SplashButton`, then a left mouseButtonClick, once (SP4) → `Success`. The ClientUiQuery fallback was not needed.
- Test aids beyond the doc. Each is read-side or client-local, with no Server Instance write:
  - client-local LocalPlayer attributes:
    - M5ToastTimes (`<index>@<os.clock>`) and M18StateTimes (Steal_State pushes with os.clock);
    - M18Watch1, M18Watch3, M18Watch4 and M18Watch5: one-shot watchers. Each waits for a trigger (toast 37 or 38, or StealSplashFx added to Terrain), then takes the verbatim StealView read and the toast log 0.6 s later, counting RenderStepped;
    - M18Carrier3: the os.clock when SP3's new RivalCarrier appeared on the client. The verbatim arm presses within one 0.05 s poll of that.
    None of these names matches the census patterns, and client-set attributes do not replicate.
  - A read-only Server watcher (`_G.M18W4`, no Instance write) polled DH("Steal") each Heartbeat to time-stamp SP4's splash.last change. The SP1, SP3 and SP5 Server chunks timed their own reads after each DH call.
  - After SP10, one read-only Client GUI probe (SplashButton's AbsolutePosition and GetGuiObjectsAtPosition). It is explained under SP10.
- Twice, two MCP calls went out in one batch: the watch3 arm plus RivalLetGo, and the Rival_3 teleport plus TurnTo-and-press. The clocks prove they ran in the intended order:
  - watch3 was armed at 195502.15, before RivalLetGo at 195502.24;
  - the teleport finished at 195701.34, before TurnTo at 195701.78.

Names and uids (from the replies): Rival_1 / -1001, Rival_2 / -1002 and Rival_3 / -1003, exactly the doc's, with no rename. u1 = 7 and u2 = 7 (the same Gilded chest, back to slot 1 and grabbed again). u3 = 11, the chest stolen from Rival_2 and racked at slot 2.

======================================================================
SP0 - PASS
======================================================================
- Expected: the Toast log and the State spy were armed in the render-gate round. Pier respawn, then apron away. `DH("GiveChest", "<name>", "Gilded", 1)` → `given`. SpawnRival (port) → `rival=Rival_1 key=-1001 …`.
- Actual (one Server chunk):
  ```
  name=Partydude896 uid=45671162 DataState=Ready clock=195418.32 gameTime=24.03
  Mode=mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1
  shipBefore hull=-25.000001907348633, -2.9802322387695312e-08, 199.9992218017578
  teleport=-2, 10.5, 106
  pier root=-2, 7.637939453125, 106
  Respawn=Ship_45671162 berth=3 (0.03s)
  hull=-25, 0, 110
  apron=0, 52, 5000
  GiveChest=given
  SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false
  Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":400,"typeId":"Gilded","slot":1}]}
  clock=195420.38
  ```
- Pier respawn → `Ship_45671162 berth=3` (PASS). Apron away (PASS). GiveChest → `given` (PASS). SpawnRival (port) → `rival=Rival_1 key=-1001 …` (PASS).

======================================================================
SP1 (without Cam on dummy (held) and its capture) - PASS
======================================================================
- Watcher armed first: `watch1 armed clock=195437.37 carrierNow=false pre=splash=false fill=1.00 ready=false key=false bound=false badge=false count= fillOn=false shield=1.00 chase=false uid=nil hints=[Rival_1=,Ship_45671162=]`.
- 'RaidMe carry': PASS.
  - Expected: `grabbed uid=<u1> type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15`.
  - Actual: `RaidMe carry=grabbed uid=7 type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.06s) ret=195451.02`.
- Within 1 s, the toasts contain 37: PASS.
  - Actual: `toasts=37 times=37@195451.08` (+0.06 s).
- Within 1 s, the Steal read: PASS.
  - Expected: `own.cargo=0`, `own.shieldLeft` 295..300, `view.chase=<u1>`, `view.shieldLeft` 295..300, `view.protected=false`, `carrier.rig=R15 standing=true holding=true`.
  - Actual at +0.61 s:
    `{"rival":{"protected":false,"cargo":2,"hull":100,"graceLeft":0,"name":"Rival_1","sinking":false,"value":550,"prompt":true,"shieldLeft":0,"key":-1001},"last":"","cargo":{"floatingFor":[],"synth":[{"uid":7,"key":-1001,"model":true,"typeId":"Gilded","stolenFrom":45671162,"holder":"carried","since":0.6}],"rack":[]},"carrier":{"holding":true,"standing":true,"name":"RivalCarrier","rig":"R15"},"view":{"shieldLeft":299,"protected":false,"left":0,"chase":7},"own":{"protected":false,"cargo":0,"hull":100,"graceLeft":0,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":299,"key":45671162},"onRival":false,"graceArmed":false,"holding":false,"splash":{"readyIn":0,"last":""},"pairLocks":1,"mode":"OpenSea","rivalTier":0,"pvp":""}`
  - Steal_State push: `[1791494972.866007|false|0|7@195451.21]` (+0.19 s).
- Within 1 s, the census: PASS.
  - Expected: `attrs=0 playerAttrs=0 carrier=true`.
  - Actual at +0.61 s: `steal=1 point=2 attrs=0 playerAttrs=0 carrier=true`.
- Within 1 s, the StealView read: PASS.
  - Expected: `splash=true fill=1.00 key=true bound=true badge=true count= fillOn=true shield≥0.98 chase=true uid=<u1>`.
  - Actual (watch1, read at 195451.70, +0.68 s after the RaidMe reply; 14 RenderStepped frames in its 0.62 s window): `toast37=195451.08 read@+0.62 frames=14 | splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=1.00 chase=true uid=7 hints=[Rival_1=]`.
  - Render in the same round: `renderSteppedPerSecond=33`.
- 1 s after the carry, the Dummy read (Server): PASS.
  - Expected: `parent=Workspace display=None health=AlwaysOff state=false anchored=<n>/<n> group=<n>/<n> pushers=0 touch=0 seen=0 groups=<k> collide=<c>`, with k ≥ 9 and c informational.
  - Actual at +1.02 s: `parent=Workspace display=None health=AlwaysOff state=false anchored=16/16 group=16/16 pushers=0 touch=0 seen=0 groups=9 collide=2`.
  - n = 16 and k = 9. Server groups: `[Default,Ships,Gangplanks,Characters,LocalCharacter,Cannonballs,SinkingShips,AiShips,DevNoCollide]`. collide=2 is the engine-forced torso pair, informational (SP read 2).
- Then the Dummy read (Client): PASS.
  - Expected: `client group=<n>/<n> pushers=0 groups=<k> collide=<c>`, with the same n and k.
  - Actual (clock about 195461): `client group=16/16 pushers=0 groups=9 collide=2`.
  - n = 16 and k = 9, the same as the Server. No PhysicsService error.
- Cam on dummy (held) and its capture: not run, per SPR's scope (c18-chase-marker.png stands).
- The Walk-in read: PASS.
  - Expected: `walkIn flat=<f> v=<v> under=Workspace.Ships.Rival_1.… dummyMoved=0.000`, with f < 1.00 and v < 0.50.
  - Actual: `walkIn flat=0.15 v=0.07 under=Workspace.Ships.Rival_1.HullBody.HullBody_Voxel060 dummyMoved=0.000`.
  - Context, in the same chunk after the read: `clock=195471.54..195473.05 me=-69.32826232910156, 8.595808982849121, 111.9724349975586 hrpGroup=LocalCharacter hp=100 state=Running aboard= dummyRoot=-69.17970275878906, 8.137833595275879, 111.95358276367188`.
- Then teleport to own-local (0, 8, 6) and wait 2 s: `teleport=-25.020362854003906, 10.949527740478516, 116.06642150878906 goal=-25.020362854003906, 7.949528217315674, 116.06642150878906 local=-0.02,8.64,5.99 aboard=Ship_45671162 clock=195482.58`.

======================================================================
SP3, immunity - PASS (the former MISS line passes)
======================================================================
- Watcher armed: `watch3 armed clock=195502.15 pre=splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=0.83 chase=true uid=7 hints=[Rival_1=]`.
- RivalLetGo: PASS.
  - Expected: `DH("RivalLetGo", "<name>")` → `back slot=1`.
  - Actual: `RivalLetGo=back slot=1 at 195502.24`.
- Expected: the toasts contain 38. PASS.
  - Actual: `toasts=37,38 times=37@195451.08,38@195502.36` (+0.12 s).
- Expected: `own.cargo=1`, `view.chase=0`, `carrier.holding=false`. PASS.
  - Actual at +0.61 s: `own.cargo=1 view.chase=0 carrier.holding=false carrier={"rig":"R15","name":"RivalCarrier","holding":false,"standing":true} rack=[{"personal":false,"typeId":"Gilded","slot":1}] synth=[]`.
  - Push: `[1791494972.866007|false|0|0@195502.53]`.
- Expected: the StealView read shows `splash=false chase=false bound=false`. PASS.
  - Actual (watch3, read at 195502.99, +0.75 s after the reply; 20 frames in 0.63 s): `splash=false fill=1.00 ready=false key=true bound=false badge=true count= fillOn=true shield=0.83 chase=false uid=nil hints=[Rival_1=]`.
  - Render in the same round: `renderSteppedPerSecond=34`.
- ShieldEnd own: PASS.
  - Expected: `DH("ShieldEnd", "<name>", "own")` → `shield=0`.
  - Actual: `ShieldEnd own=shield=0`.
- [fix round 1] The Steal read first shows the standing carrier: PASS.
  - Expected: `carrier.standing=true holding=false`.
  - Actual: `Steal (before spawn) carrier={"rig":"R15","name":"RivalCarrier","holding":false,"standing":true} rival=Rival_1 own.shieldLeft=0`.
  - The census before the spawn: `steal=2 point=2 attrs=0 playerAttrs=0 carrier=true`.
- SpawnRival (port): PASS.
  - Expected: `rival=Rival_2 key=-1002 …`. Then the Steal read has no `carrier` key, and the census reads `carrier=false`. A `refused blocked` would be a MISS.
  - Actual:
    ```
    SpawnRival=rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false
    Steal (after spawn) carrierKey=false rival=Rival_2 key=-1002 own.cargo=1 own.shieldLeft=0
    census=steal=2 point=2 attrs=0 playerAttrs=0 carrier=false
    clock=195521.58
    ```
  - I spawned from aboard own-local (0, 8, 6). There was no workaround spawn.
- Teleport to Rival_2's carrier stand point: `carrier stand point (Rival_2) teleport=-68.94241333007812, 10.995424270629883, 105.93538665771484 goal=-68.94241333007812, 7.995424747467041, 105.93538665771484 rivalLocal=-3.98,8.64,-3.99 aboard="" clock=195534.87`.
- TurnTo (Rival_2) and the press arm, in one Client chunk: PASS.
  - Expected: dist 5.5..6.5, dot ≥ 0.99; the arm → `armed`.
  - Actual: `TurnTo(Rival_2) dist=5.9 dot=1.00 | armed clock=195543.46`.
- 'RaidMe carry': PASS.
  - Expected: `grabbed uid=<u2> … carrier=RivalCarrier`.
  - Actual: `RaidMe carry=grabbed uid=7 type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.05s) ret=195551.26`. The baseline before it was `splash.last="" readyIn=0`.
- Within 1 s: PASS.
  - Expected: `splash.last="refused immune"`.
  - Actual: `splash.last="refused immune" at +0.07 synthSince@change=0 readyIn=3.5`.
  - The carrier appeared on the client at 195551.30 (M18Carrier3), and the armed press followed within one 0.05 s poll. The toast `37@195551.29` and the push `[1791495073.094692|false|0|7@195551.30]` arrived.
  - It did not read `splashed`, so the VOID clause did not apply and nothing was re-run.

======================================================================
SP4, the splash - PASS
======================================================================
- Timing: the press registered at 195598.28, +46.98 s after SP3's press (about 195551.30), so the 4.5 s wait was met.
- TurnTo (Rival_2), with Render in the same chunk, then the StealView read: PASS.
  - Expected: `ready=true`.
  - Actual: `renderSteppedPerSecond=36 | clock=195568.21 carrier3Appeared=195551.30 toastTimes=37@195451.08,38@195502.36,37@195551.29 | TurnTo(Rival_2) dist=5.9 dot=1.00 | splash=true fill=1.00 ready=true key=true bound=true badge=true count= fillOn=true shield=0.94 chase=true uid=7 hints=[Rival_2=]`.
- Push read A: `me=-68.95,8.62,105.93 v=0.03 hp=100 dummy=-68.839,8.232,112.062 dhp=100 | clock=195580.59`. The Server watcher was armed in the same chunk, with baseline `last="refused immune"`.
- fx cleared, with Render in the same round as the click: PASS.
  - Expected: `fx cleared`.
  - Actual: `renderSteppedPerSecond=35 | fx cleared | fxNow=false | watch4 armed clock=195594.00`.
- SplashButton click: user_mouse_input moveTo `LocalPlayer.PlayerGui.ShipHud.SplashButton`, then a left mouseButtonClick → `Success`. The press registered at 195598.28, when StealSplashFx was added to Terrain. See SP10 for the Assistant's VirtualInput console line from this click.
- Within 1 s: PASS.
  - Expected: `splash.last="splashed uid=<u2> result=back slot=1"`, `own.cargo=1`, `view.chase=0`, `carrier.holding=false`.
    - Server watcher, first at +0.11 s: `195598.39 last="splashed uid=7 result=back slot=1" own.cargo=1 view.chase=7 carrier.holding=false`.
    - Then at +0.74 s after the press: `195599.02 (+0.63) last="splashed uid=7 result=back slot=1" own.cargo=1 view.chase=0 carrier.holding=false carrier={"rig":"R15","name":"RivalCarrier","holding":false,"standing":true} rack=[{"personal":false,"typeId":"Gilded","slot":1}] synth=[]`.
    - Push: `[1791495073.094692|false|0|0@195598.51]` (+0.23 s).
  - Expected: after the last 37, the toasts contain 38.
    - Actual: `toasts=37,38,37,38 times=37@195451.08,38@195502.36,37@195551.29,38@195598.45` (+0.17 s after the press).
  - Expected: the StealView read shows `splash=false chase=false bound=false badge=true fillOn=true`.
    - Actual (watch4, read at +0.62 s; 19 frames): `splash=false fill=0.03 ready=false key=true bound=false badge=true count= fillOn=true shield=0.84 chase=false uid=nil hints=[Rival_2=]`.
  - Expected: the Burst check (Client) → `true`.
    - Actual: `fxBurst=true`.
- Push read B: PASS.
  - Expected: `dummy` equal to A's to 3 decimals, `dhp=100`, `me` within 0.5 studs of A, `v<0.5`, `hp=100`.
  - Actual (clock 195608.36): `me=-68.98,8.67,106.08 v=0.02 hp=100 dummy=-68.839,8.232,112.062 dhp=100`.
  - The dummy is identical to A. me moved 0.16 studs (dx -0.03, dy +0.05, dz +0.15).

======================================================================
SP5, the robbed robber - PASS (the former MISS line passes)
======================================================================
- Teleport to Rival_2's stand point (3, 8, -13): `stand point (Rival_2) teleport=-61.869564056396484, 10.913097381591797, 96.97480010986328 rivalLocal=3.00,8.64,-12.99 onRival=true rival=Rival_2 rival.prompt=true rival.cargo=2 own.cargo=1 own.shieldLeft=227 clock=195623.90`.
- The Steal hold (Rival_2), with Render in the same chunk: PASS.
  - Expected: `cargo.carrying.stolenFrom=-1002`.
  - Client: `renderSteppedPerSecond=31 | hold enabled=true | holdEnd+0.5 clock=195636.29 Carrying=true toasts=37,38,37,38,41 times=…,41@195635.55`.
  - Server: `Steal: last="grabbed uid=11" carrying={"uid":11,"typeId":"Gilded","stolenFrom":-1002,"percent":100,"since":7.8} clock=195643.38`.
- Teleport to own-local (0, 8, 6), wait 2 s: `teleport own-local (0,8,6)=-25.094131469726562, 11.035703659057617, 115.95226287841797 local=0.02,8.64,6.00 aboard="Ship_45671162" Carrying=true clock=195645.40`.
- Client Cargo_Drop: PASS.
  - Expected: `own.cargo=2`.
  - Client: `aboard="Ship_45671162" Cargo_Drop sent=195651.23 Carrying=false firstFalse=+0.12`.
  - Server: `after drop: own.cargo=2 rack=[{"personal":false,"typeId":"Gilded","slot":1},{"personal":false,"typeId":"Gilded","stolenFrom":-1002,"slot":2}] carrying=nil clock=195663.44`.
- ShieldEnd own: `ShieldEnd own=shield=0`.
- [fix round 1] The Steal read first shows the standing carrier: PASS.
  - Expected: `carrier.standing=true holding=false`.
  - Actual: `Steal (before spawn) carrier={"rig":"R15","name":"RivalCarrier","holding":false,"standing":true} rival=Rival_2 own.shieldLeft=0`.
  - The census before the spawn: `steal=1 point=2 attrs=0 playerAttrs=0 carrier=true`.
- SpawnRival (port): PASS.
  - Expected: `rival=Rival_3 key=-1003 …`. A `refused blocked` would be a MISS.
  - Actual:
    ```
    SpawnRival=rival=Rival_3 key=-1003 tier=0 cargo=2 value=550 inSafe=false at 195663.44
    Steal (after spawn) carrierKey=false rival=Rival_3 key=-1003 own.cargo=2 own.shieldLeft=0
    census=steal=2 point=2 attrs=0 playerAttrs=0 carrier=false
    ```
  - There was no workaround spawn.
- Watcher armed: `watch5 armed clock=195673.42 pre=splash=false fill=0.03 ready=false key=true bound=false badge=false count= fillOn=true shield=0.63 chase=false uid=nil hints=[Ship_45671162=,Rival_3=]`.
- 'RaidMe carry': PASS.
  - Expected: `grabbed uid=<u3> type=Gilded slot=2 … carrier=RivalCarrier`.
  - Actual: `RaidMe carry=grabbed uid=11 type=Gilded slot=2 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.05s) ret=195680.95`.
- Within 1 s: PASS.
  - Expected: the toasts contain 37.
    - Actual: `37@195681.00` (+0.05 s).
  - Expected: `cargo.synth[1].stolenFrom=-1002`, `view.chase=0`, `view.shieldLeft` 295..300.
    - Actual at +0.63 s: `synth=[{"uid":11,"key":-1003,"model":true,"typeId":"Gilded","holder":"carried","stolenFrom":-1002,"since":0.6}] view={"shieldLeft":299,"protected":false,"left":0,"chase":0} own.cargo=1 own.shieldLeft=299 carrier={"rig":"R15","name":"RivalCarrier","holding":true,"standing":true}`.
    - Push: `[1791495202.805336|false|0|0@195681.13]`.
  - Expected: the StealView read shows `splash=false chase=false badge=true`.
    - Actual (watch5, read at 195681.61, +0.66 s after the reply; 19 frames): `splash=false fill=0.03 ready=false key=true bound=false badge=true count= fillOn=true shield=1.00 chase=false uid=nil hints=[Rival_3=]`.
    - Render in the same round: `renderSteppedPerSecond=34`.
- Teleport to Rival_3's carrier stand point: `carrier stand point (Rival_3) teleport=-69.09431457519531, 10.927179336547852, 105.9572982788086 goal=-69.09431457519531, 7.92717981338501, 105.9572982788086 rivalLocal=-3.98,8.64,-4.01 clock=195701.34`.
- TurnTo (Rival_3), wait 4.5 s, then Client FireServer, in one Client chunk: PASS.
  - Expected: `splash.last="refused none"`.
  - Client: `TurnTo(Rival_3) dist=6.0 dot=1.00 at 195701.78 | FireServer sent=195706.31 (+4.53)`.
  - Server: `clock=195712.01 splash.last="refused none" readyIn=0 view.chase=0 synth=[{"uid":11,"key":-1003,"model":true,"typeId":"Gilded","holder":"carried","stolenFrom":-1002,"since":31}]`.

======================================================================
SP10 - PASS
======================================================================
- The console shows no error: PASS (no game error or warning). get_console_output, whole, at the end of the session:
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -25.020362854003906, 10.949527740478516, 116.06642150878906 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -68.94241333007812, 10.995424270629883, 105.93538665771484 (fallback; the path to here was NOT tested)
  [Roblox][sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils] VirtualInput::SendMousePosition: position (395.0, 194.3) hits CoreGUI.
  Stack Begin
  Script 'sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils', Line 286
  Script 'sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils', Line 164
  Stack End
  [AgentControl] teleport Partydude896 -> -61.869564056396484, 10.913097381591797, 96.97480010986328 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -25.094131469726562, 11.035703659057617, 115.94052124023438 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -69.09431457519531, 10.927179336547852, 105.9572982788086 (fallback; the path to here was NOT tested)
  ```
  - Every line comes from the game's boot/join evidence, the AgentControl helper, or Studio's Assistant. None comes from a game script, and there is no StealService or StealView line.
  - The `VirtualInput::SendMousePosition … hits CoreGUI` line is new. It is not one of the two known lines. It comes from the MCP's own mouse-injection utility (the built-in Assistant plugin), not from the game, and it sits between the 3rd and 4th teleports, where SP4's SplashButton click was. I judge it a test-environment note, not a finding (Test-environment note 2).
  - No camera-reset line appeared this session: Cam on dummy (held) was out of scope, and the Steal hold restores CameraType inside its own chunk.
  - The ChartController "Infinite yield … ChartBeacon" warning (#56) did not appear.
- The census reads `attrs=0 playerAttrs=0`: PASS.
  - Actual: `steal=1 point=2 attrs=0 playerAttrs=0 carrier=true clock=195721.00`. The carrier is SP5's, still holding on Rival_3, and the expected line does not name it.
- The M18State log: PASS.
  - Expected: no entry equals the one before it, and the log holds an entry ending `|<u1>]` and a later entry ending `|0]`.
  - Actual: `[1791494972.866|false|0|7][1791494972.866|false|0|0][0.000|false|0|0][1791495073.095|false|0|7][1791495073.095|false|0|0][0.000|false|0|0][1791495202.805|false|0|0]`.
  - No two adjacent entries are equal. Entry 1 ends `|7]` (u1 = 7), and entry 2 ends `|0]`.
  - The spy was armed at gameTime 13.45, so the join's first push is not in the log.

======================================================================
END OF SESSION / FINAL EDIT STATE
======================================================================
- start_stop_play false → `Game Stopped`. get_studio_state, before anything else → `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Dev attributes cleared (above): `after=[]`.
- The Edit read named by the re-run step:
  `IsCollisionGroupRegistered("DevNoCollide")=false rivalCarrier=false dev=0 ssAttrs=0 HarborSafeZone=0, 52, 120 helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) groups=[Default,Ships,Gangplanks,Characters,LocalCharacter,Cannonballs,SinkingShips,AiShips] shipsFolder=false parts=306`
  - `IsCollisionGroupRegistered("DevNoCollide")` → false (expected false). Edit still holds only Default and Main's 7: the play session's registration did not reach Edit.
  - `rivalCarrier=false` (expected false).
  - `dev=0` over the 10-name dev list, and no ServerStorage attribute at all.
  - HarborSafeZone at (0, 52, 120).
  - The helpers are still installed: GameStateBridge (10061 bytes) and AgentControl (5242 bytes).
  - There is no Ships folder in Edit, and Workspace has 306 parts (Terrain excluded).

======================================================================
TALLY
======================================================================
SPR 6/6 (rows SP0, SP1 without the capture, SP3, SP4, SP5, SP10).
- PASS (6): SP0, SP1, SP3, SP4, SP5, SP10.
- MISS: none.
- VOID: none (every same-round Render read was 31-36).
- Every "within 1 s" line, timed against the action:

| line | time |
|---|---|
| SP1: 37 | +0.06 |
| SP1: Steal read, census | +0.61 |
| SP1: StealView read | +0.68 |
| SP1: Dummy read (Server) | +1.02 |
| SP3: 38 | +0.12 |
| SP3: Steal read | +0.61 |
| SP3: StealView read | +0.75 |
| SP3: refused immune | +0.07 |
| SP4: splashed | +0.11 |
| SP4: own.cargo, view.chase, holding | +0.74 |
| SP4: 38 | +0.17 |
| SP4: StealView read, Burst | +0.62 |
| SP5: 37 | +0.05 |
| SP5: synth, view | +0.63 |
| SP5: StealView read | +0.66 |

MISS list: none. Bug #63's three SP lines are re-measured and pass:
- SP1's Dummy reads: Server `group=16/16 pushers=0 seen=0 groups=9`, Client `group=16/16 pushers=0 groups=9`, and the Walk-in;
- SP3's `SpawnRival (port)` → Rival_2 / -1002;
- SP5's `SpawnRival (port)` → Rival_3 / -1003.

Test-environment notes (no game finding)
1. Render: the window stayed unthrottled the whole session (31-36 per second). studio-front2.ps1 was not needed and was not run. No capture was taken (out of SPR's scope).
2. The Assistant line `VirtualInput::SendMousePosition: position (395.0, 194.3) hits CoreGUI.` (with a TestAutomationUtils stack, lines 286 and 164) came from SP4's user_mouse_input to `LocalPlayer.PlayerGui.ShipHud.SplashButton`.
   - The click still pressed the button. StealSplashFx was added at 195598.28, inside the click window (watcher armed at 195594.00), and the server answered `splashed uid=7 result=back slot=1` at +0.11 s. No other input or FireServer was sent in that window.
   - A read-only probe after SP10 gave: `SplashButton visible=false absPos=1419.86, 449.32 absSize=198.12, 149.89 viewport=1651, 1153 inset=0, 58 ignoreInset=true | guiAt(395,194.3-inset)=[Players.Partydude896.PlayerGui.ShipHud.GuideLayer]`.
   - So the logged (395.0, 194.3) is not the button's viewport position. The utility appears to log a different coordinate space, or an intermediate mouse position. SP's identical click logged no such line.
   - This is Studio's MCP input tooling, not the game. If the Game Master wants the click path itself re-proved, ClientUiQuery's `center` is the doc's fallback.
3. Twice, two MCP calls went out in one batch (the watch3 arm plus RivalLetGo, and the Rival_3 teleport plus TurnTo-and-press). The os.clock stamps show each ran in the intended order. No result depends on a race.
4. Cargo_Drop's `own.cargo=2` Server read came about 12 s after the drop, which is MCP turnaround. The doc sets no time for that line, and the client saw `Carrying=false` at +0.12 s.
5. The engine still forces the R15 torso CanCollide: `collide=2` on both the Server and the Client. As the fix intends, it is harmless now. All 16 parts are in DevNoCollide, `pushers=0`, `seen=0`, the walk-in stood on Rival_1's deck, the dummy never moved, and both port spawns passed with a standing carrier.
6. No application was launched. No window was typed into or clicked except through the Studio MCP tools. No shell action touched Studio.
