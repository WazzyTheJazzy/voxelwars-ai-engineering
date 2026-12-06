=== GAME MASTER SESSIONS V, P AND N (cycle 17, Build Order "M5c Steal (cycle 17)" step 6, batch 2 of 2) ===
2026-10-07, 11:44-12:01 EDT (os.time 1791387850-1791388856). Studio 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (HOLD FAST, Team Create). Build: mirror 17b (9a51ede), reviewed PASS, playtester PASS 8/8.
Local Play only (start_stop_play). No Team Test, no save, no publish, no script edit. No instance was created or destroyed in Edit; only the Dev attributes below were set and cleared.

Setup
- get_studio_state before anything: `Current Studio Mode: Edit`.
- Edit read at the start: `ss=[] ws=[] rs=[] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) today=20733 ostime=1791387850 apron=0, 52, 120`.
  - ServerStorage held no attributes. The helpers were installed, and they are still installed at the end.
- Player: Partydude896, UserId 45671162 (read on the Server).
- `<today>` = 20733, computed in the same call as each seed: V's, P's and N's Edit calls, and the Server chunks that built GD, GP and GV for the Rejoins (V7, V8, V9, P2). `<today-1>` = 20732.
- Timing used os.clock (the Server and Client share it in local Play) and os.time.
- Memory store in all three sessions (`PlayerData: mode Memory`).

Transports used (reported)
- DevHooks: Mode, Respawn, GiveChest, SpawnRival, RaidMe, RivalLetGo, RivalBank, ShieldEnd, Steal, SaveNow, PeekStore, Rejoin (with GD, GP, GV, and plain).
- AgentControl.teleport: 5x in V, 4x in P, 6x in N. Each prints `[AgentControl] teleport Partydude896 -> … (fallback; the path to here was NOT tested)`. No resetCharacter.
- Client:
  - the Toast log arm (cycle-16 Terms, verbatim) and the Toast read, once per session;
  - beside it, as in batch 1 from TH5, a second `Ui_Notify` listener that writes `<index>@<os.clock>` to the player attribute M5ToastTimes. The verbatim arm is untouched. Both were armed right after each render gate;
  - the Render snippet (its return string extended with `clock=`), in the same chunk as, or the round right before, every hold, E press and Prompt read;
  - Face, verbatim, with `own.CannonPort1.CannonSeat` (V5, P1, P2), `own.HoldHatch` (N1, N3), `own.CannonStarboard1.CannonSeat` (N4) and `own.BailHatch` (N5, twice);
  - the force-hold with `FORCE = false`, verbatim, 3x (V5, P1, P2);
  - the Fire snippet: Fire 11x (V5 1, P1 1, P2 1, P3 2, P3b 2, P4 4), LeaveCannon 4x (V5, P1, N2, N3). AimDown was never needed;
  - the Prompt read, verbatim, 5x (N1, N3, N4, N5 twice);
  - `user_keyboard_input` E (keyDown, 600 ms, keyUp) 3x (N2, N3, N4).
- Session N's sail (the steps below say which parts are verbatim):
  - the HelmPrompt (InputHoldBegin/End after a camera face);
  - `Remotes.Helm_Command` with Content.HelmCommandIndex: AnchorToggle 2x, SailUp 1x and LeaveHelm 1x. This is the remote the HelmPanel buttons fire;
  - the steering chunk with `MODE = "isle"`: verbatim 1x, then 1x with one adaptation (Session N, Notes 1).
- Apron moves (Server datamodel, during play only):
  - V0: away;
  - P1: away; P3: west; P3b: east; P4: away.
  - Stopping play discarded them. Edit reads `HarborSafeZone=0, 52, 120` after each session.
- Test aids beyond the doc (read-side, play datamodel only, discarded at stop):
  - Server wrapper chunks with os.clock stamps;
  - "wait until fire + 2 s" Server reads after each Client Fire;
  - in N4, a Client watcher that stamps the E key's InputBegan and the first frame the root is within 4 studs of the AshorePoint (player attributes N4Key and N4Arrive).

======================================================================
SESSION V, the victim: 10/10 PASS (V0-V9)
======================================================================
Dev attributes set in Edit before play:
`today=20733 jsonOk=true attrs=2 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20733,"loginStreak":1,"dailyClaims":{"Streak":20733,"Chart":20733},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}; DevServerMode=OpenSea] ostime=1791387939` (GV)
Render gate: `renderSteppedPerSecond=15 clock=88732.5 os.time=1791387951` (pass).
Toast log arm: `toasts armed, run 1`. Stamps: `stamps armed clock=88742.57`.
First read: `name=Partydude896 uid=45671162 clock=88748.0 DataState=Ready | Mode=mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1 | Steal={…"own":{"protected":false,"cargo":0,…,"shieldLeft":0,"key":45671162},…,"mode":"OpenSea","pvp":""} | Doubloons=100 root=0, 8.6376953125, 232`.

V0 - PASS
- Pier respawn: teleport `-2, 10.5, 106`, root `-2, 7.637939453125, 106`; `Respawn=Ship_45671162 berth=3`; HullRoot `-25, 0, 110`.
- Apron away: before, `inSafe=true`; after, `Mode(-25,110)=inSafe=false`.
- Expected GiveChest Captain 1 and Gilded 2 → `given`. Actual: `give Captain1=given | give Gilded2=given`.
- Expected SpawnRival (port) → `Rival_1`. Actual: `SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.

V1 - PASS
- Expected RaidMe → `grabbed uid=<n> type=Gilded slot=2 shieldLeft=300`. Actual: `RaidMe=grabbed uid=8 type=Gilded slot=2 shieldLeft=300` (at 88763.44).
- Expected: the Steal read has `own.cargo=1`, `own.shieldLeft` 295..300, `own.prompt=false`, and `cargo.synth[1].typeId=Gilded holder=carried model=true stolenFrom=<UserId>`.
  - Actual @0.001: `"own":{"protected":false,"cargo":1,…,"value":150,"prompt":false,"shieldLeft":299,"key":45671162}`, `"synth":[{"uid":8,"key":-1001,"model":true,"stolenFrom":45671162,"holder":"carried","typeId":"Gilded"}]`, `"rack":[{"personal":false,"typeId":"Captain","slot":1}]`, `pairLocks":1`.
- Expected: the toasts contain 37. Actual: `toasts=37 times=37@88763.49` (0.05 s after the RaidMe).

V2 - PASS
- Expected RaidMe → `refused shield`. Actual: `V2 RaidMe=refused shield`.

V3 - PASS
- Expected RivalLetGo → `back slot=2`. Actual: `V3 RivalLetGo=back slot=2` (at 88773.74).
- Expected `own.cargo=2` and `cargo.synth` `[]`. Actual @0.001: `own.cargo=2 own.value=550 synth=[] rack=[{"personal":false,"typeId":"Captain","slot":1},{"personal":false,"typeId":"Gilded","slot":2}]`.
- Expected: the toasts contain 38. Actual: `toasts=37,38 times=37@88763.49,38@88773.79` (0.05 s after the let-go).

V4 - PASS
- Expected ShieldEnd own → `shield=0`. Actual: `ShieldEnd own=shield=0`.
- Expected RaidMe → `refused pairlock`. Actual: `RaidMe=refused pairlock`.
- Expected SpawnRival (port) → `Rival_2`. Actual: `SpawnRival=rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false`.
- Expected RaidMe → `grabbed … type=Gilded slot=2 …`. Actual: `RaidMe=grabbed uid=8 type=Gilded slot=2 shieldLeft=300`.
- Expected RivalBank → `banked salvage=100 paid=true`. Actual: `RivalBank=banked salvage=100 paid=true` (at 88785.77). Doubloons then read 200.
- Expected: the toasts contain 40. Actual: `toasts=37,38,37,40` with `37@88785.80,40@88785.80`.
- Expected after SaveNow, PeekStore: doubloons 200, timesRobbed 1, robberies 0, voyagesBanked 1, chestsBanked 1, valueBanked 100, protectedVoyagesLeft 0.
  - Actual: `SaveNow=saved | PeekStore doubloons=200 stats={"robberies":0,"voyagesBanked":1,"timesRobbed":1,"valueBanked":100,"shipsSunk":0,"chestsBanked":1,"protectedVoyagesLeft":0}`.

V5, hit let-go for a synthetic carrier - PASS
- Expected ShieldEnd own; SpawnRival (port) → `Rival_3`. Actual: `ShieldEnd own=shield=0 | SpawnRival=rival=Rival_3 key=-1003 tier=0 cargo=2 value=550 inSafe=false`.
- Expected GiveChest Gilded 2 → `given`; RaidMe → grabbed. Actual: `GiveChest Gilded2=given | RaidMe=grabbed uid=15 type=Gilded slot=2 shieldLeft=300`.
- Teleport to own-local (-5.5, 8, -5), wait 2 s: `ownLocal=-5.52,8.64,-5.01 rival.hull=100 rival=Rival_3 own.cargo=1 synth=[{"uid":15,"key":-1003,"model":true,"typeId":"Gilded","stolenFrom":45671162,"holder":"carried"}]`. Rival HullRoot `-64.9999, 0, 110.00004`.
- Render, Face (`own.CannonPort1.CannonSeat`) and the force-hold (`FORCE = false`), one Client chunk.
  - Expected → AtCannon=true. Actual: `renderSteppedPerSecond=15 | faced | was=true holdEnd=88812.75 | AtCannon=true @+0.5`.
- Fire 1 at yaw 0 / pitch 0: `sent fire1 clock=88820.74` (8 s after the seat, so past the 1.5 s load wait).
- Expected on the first landed hit: `rival.hull=80`, `pvp=allowed`, `own.cargo=2`, and `cargo.synth` `[]`.
  - Actual: `@+5.48 after fire1: rival.hull=80 pvp=allowed own.cargo=2 own.value=550 synth=[] rack=[{"personal":false,"typeId":"Captain","slot":1},{"personal":false,"typeId":"Gilded","slot":2}] AtCannon=true`.
  - Only one shot was fired, so hull 80 is the first landed hit. No AimDown was needed. The read came at +5.48 s because of MCP turnaround. The 38 stamp below dates the hit.
- Expected: the toasts contain 38. Actual: `…,37,38` with `38@88820.93`, 0.19 s after the Fire.
- Expected LeaveCannon → AtCannon=false. Actual: `LeaveCannon sent=88832.47 | @+1.0 AtCannon=false`.

V6, a full rack floats - PASS
- Expected ShieldEnd own; SpawnRival (port) → `Rival_4`; RaidMe → grabbed (slot 2).
  - Actual: `ShieldEnd own=shield=0 | SpawnRival=rival=Rival_4 key=-1004 tier=0 cargo=2 value=550 inSafe=false | RaidMe=grabbed uid=15 type=Gilded slot=2 shieldLeft=300`.
- Expected GiveChest Small to slots 2-6 → `given` five times. Actual: `GiveChest Small 2-6=given,given,given,given,given`.
- Expected RivalLetGo → `floated`. Actual: `RivalLetGo=floated` (at 88843.90).
- Expected: the toasts contain 39. Actual: `…,37,39` with `37@88843.94,39@88843.94`.
- Expected `floatingFor["<UserId>"]=1`. Actual: `floatingFor={"45671162":1} own.cargo=6 synth=[]`.
- Expected: that chest Base's PickupPrompt has `ForUserId = <UserId>`. Actual: `ChestGilded.Base Holder=floating TypeId=Gilded PickupPrompt=true ForUserId=45671162 enabled=true @-53.0,0.5,96.5`.

V7, personal - PASS
- GD (built in the Server chunk): `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20732,"loginStreak":1,"dailyClaims":{"Streak":20732,"Chart":20733},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}`
- Expected Rejoin GD → `started`. Actual: `Rejoin GD=started @88863.70`. `@8 DataState=Ready`.
- Pier respawn: root `-2, 7.637939453125, 106`; `Respawn=Ship_45671162 berth=3`.
- Expected after 2 s: `cargo.rack` has exactly one row, `slot=1 typeId=Streak personal=true`.
  - Actual: `@+2 rack=[{"personal":true,"typeId":"Streak","slot":1}] own.cargo=1 own.value=125 floatingFor=[]`.
  - The Rejoin cleared V6's float (`floatingFor=[]`).
- Expected ShieldEnd own; SpawnRival (port); RaidMe → `refused nothing`.
  - Actual: `ShieldEnd own=shield=0 | SpawnRival=rival=Rival_5 key=-1005 tier=0 cargo=2 value=550 inSafe=false | RaidMe=refused nothing`.
- Toasts outside the expected lines: `21@88867.85` (GiftChest, 4.15 s after the Rejoin) and `22@88873.84` (CargoSaved at the Pier respawn).

V8, Protected - PASS
- GP (built in the Server chunk): `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20733,"loginStreak":1,"dailyClaims":{"Streak":20733,"Chart":20733},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":3}}`
- Expected Rejoin GP → `started`. Actual: `Rejoin GP=started @88885.48`. `@8 DataState=Ready`.
- Pier respawn: `Respawn=Ship_45671162 berth=3`.
- Expected GiveChest Gilded 1 → `given`. Actual: `GiveChest Gilded1=given`.
- Expected `own.protected=true`. Actual: `own.protected=true own.cargo=1 rack=[{"personal":false,"typeId":"Gilded","slot":1}]`.
- Expected SpawnRival (port); RaidMe → `refused protected`.
  - Actual: `SpawnRival=rival=Rival_6 key=-1006 tier=0 cargo=2 value=550 inSafe=false | RaidMe=refused protected`.

V9, a victim rejoin during a synthetic carry - PASS
- Expected Rejoin GV → `started`. Actual: `Rejoin GV=started @88908.40`. `@8 DataState=Ready`. Pier respawn: `Respawn=Ship_45671162 berth=3`.
- Expected GiveChest Gilded 1; ShieldEnd own; SpawnRival (port); RaidMe → grabbed.
  - Actual: `GiveChest Gilded1=given | ShieldEnd own=shield=0 | SpawnRival=rival=Rival_7 key=-1007 tier=0 cargo=2 value=550 inSafe=false | RaidMe=grabbed uid=29 type=Gilded slot=1 shieldLeft=300`.
  - `afterRaid own.protected=false own.cargo=0 synth=[{"uid":29,"key":-1007,"model":true,"typeId":"Gilded","stolenFrom":45671162,"holder":"carried"}]`.
- Expected Rejoin → `started`. Actual: `Rejoin=started @88918.46`.
- Expected after 8 s: the Steal read still lists the synthetic carry with `model=true`.
  - Actual: `@8.04 synth=[{"uid":29,"key":-1007,"model":true,"typeId":"Gilded","stolenFrom":45671162,"holder":"carried"}] own.cargo=0 rack=[] rival=Rival_7 berth=1`.
- Expected RivalLetGo → `back slot=1`, onto your new ship wherever it is berthed.
  - Actual: `RivalLetGo=back slot=1 @88926.49 | after own.cargo=1 rack=[{"personal":false,"typeId":"Gilded","slot":1}] synth=[]`. The ship was at berth 1, after the Rejoin; no Pier respawn was made.
- Expected: the toasts contain 38. Actual: `38@88926.53`, 0.04 s after the let-go.
- Whole V toast log: `toasts=37,38,37,40,37,38,37,39,21,22,37,38 times=37@88763.49,38@88773.79,37@88785.80,40@88785.80,37@88800.50,38@88820.93,37@88843.94,39@88843.94,21@88867.85,22@88873.84,37@88918.51,38@88926.53`.

V console (get_console_output, whole session; no error, no warning, no StealService line):
```
PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -30.511642456054688, 11.033790588378906, 105.06797790527344 (fallback; the path to here was NOT tested)
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
```

End of V:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit`.
- Cleared: `cleared V attributes; attrs=0 [] helpers=2 apron=0, 52, 120 os.time=1791388166`.

======================================================================
SESSION P, PvP: 5/5 PASS (P1, P2, P3, P3b, P4)
======================================================================
Dev attributes set in Edit before play:
`today=20733 jsonOk=true attrs=2 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20733,"loginStreak":1,"dailyClaims":{"Streak":20733,"Chart":20733},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}; DevServerMode=OpenSea] ostime=1791388173` (G)
Render gate: `renderSteppedPerSecond=14 clock=88964.1 os.time=1791388183` (pass).
Toast log arm: `toasts armed, run 1`. Stamps: `stamps armed clock=88972.31`.

P1 - PASS
- Start read: `name=Partydude896 DataState=Ready ShipsSunk=0 Mode=mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`.
- Pier respawn: root `-2, 7.637939453125, 106`; `Respawn=Ship_45671162 berth=3`. Apron away: `Mode(-25,110)=inSafe=false`.
- SpawnRival (port): `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
- Teleport to own-local (-5.5, 8, -5), wait 2 s: `ownLocal=-5.50,8.64,-5.00 own.protected=true rival.hull=100 pvp="" clock=88986.13`.
- Render, Face (`own.CannonPort1.CannonSeat`) and the force-hold (`FORCE = false`).
  - Expected → AtCannon=true. Actual: `renderSteppedPerSecond=15 | faced | was=true holdEnd=88995.54 | AtCannon=true @+0.5`.
- Fire 1: `P1 fire1 clock=89004.88` (9.3 s after the seat).
- Expected: `rival.hull=100` throughout; `pvp=refused shooter` after a shot reaches the hull; `own.protected=true`.
  - Actual: `@+6.11 after P1 fire1: rival.hull=100 pvp="refused shooter" own.protected=true AtCannon=true`.
  - The expected verdict came after shot 1, so no more shots were fired ("up to 3").
  - A later read, at the start of P2's chunk, was still `rival.hull=100 pvp="refused shooter" ShipsSunk=0`.
- Expected LeaveCannon → AtCannon=false. Actual: `LeaveCannon sent=89017.89 | @+1.0 AtCannon=false`.

P2 - PASS
- GV (built in the Server chunk), with `<today>` 20733 and protectedVoyagesLeft 0.
- Expected Rejoin GV → `started`. Actual: `Rejoin GV=started @89031.27`. `@8 DataState=Ready`.
- Pier respawn: `Respawn=Ship_45671162 berth=3`; `Mode(-25,110)=inSafe=false` (the apron is still away).
- SpawnRival (port), a new rival: `rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false`.
- Teleport, wait 2 s: `ownLocal=-5.50,8.63,-5.00 own.protected=false rival=Rival_2 rival.hull=100 pvp="refused shooter" ShipsSunk=0`.
  - That `pvp` is P1's value: `_lastPvp` is one server-wide field.
- Render, Face and the force-hold. Expected → AtCannon=true. Actual: `renderSteppedPerSecond=14 | faced | was=true holdEnd=89052.41 | AtCannon=true @+0.5`.
- Fire 1: `P2 fire1 clock=89057.07`.
- Expected → `rival.hull=80`, `pvp=allowed`. Actual: `@+5.89 after P2 fire1: rival.hull=80 pvp="allowed" own.protected=false rival.prompt=true AtCannon=true ShipsSunk=0`. No AimDown was needed.
- Expected: ShipsSunk unchanged. Actual: 0 before, 0 after.

P3 - PASS
- Apron west (at 89070.76).
- Expected `DH("Mode", -65, 110)` → `inSafe=false`. Actual: `Mode(-65,110)=inSafe=false Mode(-25,110)=inSafe=false`.
  - At +0.6 s: `rival.prompt=false rival.hull=80 pvp="allowed"`.
- Fire twice, 3.62 s apart: `P3 fire1=89076.24 fire2=89079.86 AtCannon=true`.
- Expected: `rival.hull` stays 80, `pvp=refused zone`, and `rival.prompt=false`.
  - Actual: `@+6.46 after P3 fire2: rival.hull=80 pvp="refused zone" rival.prompt=false AtCannon=true`.

P3b, the shooter in the band (r2) - PASS
- Apron east (at 89093.26).
- Expected `DH("Mode", -25, 110)` → `inSafe=false`. Actual: `Mode(-25,110)=inSafe=false Mode(-65,110)=inSafe=false`.
  - At +0.6 s: `rival.prompt=true rival.hull=80 pvp="refused zone"` (P3's value).
- Fire twice, 3.60 s apart: `P3b fire1=89098.74 fire2=89102.34 AtCannon=true`.
  - The cannon fired from the band: `pvp` moved on to the value below.
- Expected: `rival.hull` stays 80, `pvp=refused shooterzone`, and `rival.prompt=true`.
  - Actual: `@+5.67 after P3b fire2: rival.hull=80 pvp="refused shooterzone" rival.prompt=true AtCannon=true`.

P4 - PASS
- Apron away: `apron away @89119.92 | Mode(-25,110)=inSafe=false | rival=Rival_2 hull=80 prompt=true ShipsSunk=0`.
- Expected: Fire every 3.5 s until `rival.sinking=true` (4 more landed hits).
  - Actual (Client loop: Fire, wait 3.6 s, then read the rival's replicated HullHealth and Sinking attributes):
    `shot1@89120.01 hull=60 sinking=false ; shot2@89123.62 hull=40 sinking=false ; shot3@89127.22 hull=20 sinking=false ; shot4@89130.84 hull=0 sinking=true`.
  - That is exactly 4 more landed hits.
  - The Steal read's `sinking` field is that same `Sinking` attribute. My Server read was meant to follow at once, but MCP turnaround put it at +12.76 s, when the rival was already gone. So `sinking=true` is evidenced by the replicated attribute, not by a Steal read.
- Expected: the toasts contain no 9 (PracticeSunk), and ShipsSunk is unchanged.
  - Actual: `toasts="" times="" ShipsSunk=0`, read at 89151.75 (20.9 s after shot 4). Server: `ShipsSunk=0`.
- Expected after 12 s: the Steal read has no `rival` key.
  - Actual @+12.76 s after shot 4: `rivalKey=false ShipsSunk=0 Steal={"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"own":{"protected":false,"cargo":0,"hull":100,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":45671162},"onRival":false,"holding":false,"pairLocks":0,"mode":"OpenSea","pvp":"allowed"}`.
- Expected: the console shows no error. Actual (whole session), with no error and no warning:
```
PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -30.5, 11, 105 (fallback; the path to here was NOT tested)
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -30.5, 11, 105 (fallback; the path to here was NOT tested)
```
- Toast-log note: P's log stayed "" all session, in the verbatim arm and in the stamp listener alike. No P step sends a toast: the Rejoin is same-day (no gift), the Pier respawns had empty racks (no CargoSaved), and no chest moved. So "no 9" holds, but nothing in P separately proves the logger was alive. In V the same arm logged across three Rejoins.

End of P:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit`.
- Cleared: `cleared P attributes; attrs=0 [] helpers=2 apron=0, 52, 120 os.time=1791388385`.

======================================================================
SESSION N, bug #55: 5/5 PASS (N1-N5); the sail to the isle needed a transport adaptation (Notes 1)
======================================================================
Dev attributes set in Edit before play:
`today=20733 jsonOk=true attrs=2 [DevSeedJson={…G, identical to P's…}; DevServerMode=OpenSea] ostime=1791388409` (G)
Render gate: `renderSteppedPerSecond=14 clock=89200.0 os.time=1791388419` (pass).
Toast log arm: `toasts armed, run 1`. Stamps: `stamps armed clock=89208.72`.

Sail to the isle and anchor - MooredAt == "Isle" reached, with a DEVIATION in the steering transport
- Start: `ship berth=1 hull=-24.99999, 0, 200.00003 yaw=0.0 MooredAt=Harbor AnchorDown=true TreasureStep=7`.
- Boarding: teleport to the helm stand point, own-local (3, 11, 24): `helmStand local=2.98,11.63,23.99 AboardShipId=Ship_45671162`.
- HelmPrompt hold: `helm hold enabled=true hold=0.0 | AtHelm=true CompassTarget= NextGateRelDeg=0 AnchorDown=true`.
- AnchorToggle, then SailUp: `AnchorDown=false after 2.1 s | SailUp sent; SailNotch=1 Speed=2.50 AtHelm=true`.
- Seed facts: `TreasureStep=7 TreasureComplete=true ChartState=Done CourseGate=4 FightComplete=true | CompassTarget="" NextGateRelDeg=0 HeadingDeg=0`, and `IsleMoorPoint=-380, 0, -630 ArriveStuds=40`.
- The steering chunk, verbatim (`MODE = "isle"`): `steer isle: timeout (furled; call again) after 46 s, presses=2, recoveries=0, close=0 dist=361, CourseGate=4 CourseComplete=true NextGateRelDeg=0.0 RudderNotch=0 Speed=11.5`.
  - Under seed G, CourseService.treasureTarget publishes no isle bearing: TreasureComplete is true and ChartState is Done, so CompassTarget is "". NextGateRelDeg therefore stays 0, and the verbatim chunk can only sail straight ahead (north). It cannot reach the isle with this seed.
- Adapted chunk. One change: for `MODE == "isle"` with `CompassTarget ~= "Isle"`, rel is taken from the hull frame toward `Landing.IsleMoorPoint` (`math.deg(math.atan2(l.X, -l.Z))`). That is the cycle-13 rule spar mode already uses after FightComplete. Everything else is unchanged, and the helm still goes through Helm_Command.
  - Result: `steer isle (hull-frame rel): isle reached TreasureStep=7 after 47 s, presses=7, recoveries=0, close=0 dist=15, rel=1.0 RudderNotch=0 Speed=0.5 pos=-370,-641 LandingInRange=Isle MooredAt=`.
- AnchorToggle: `@0.2 AnchorDown=true MooredAt=Isle LandingInRange=Isle Speed=0.0 AtHelm=true`. LeaveHelm: `AtHelm=false`.

N1 - PASS
- Teleport to own-local (-5.5, 8, -5): `ownLocal=-5.48,8.63,-5.01 MooredAt=Isle AnchorDown=true Aboard=Ship_45671162 AtHelm=false ServerMode=OpenSea`.
- Render, Face (`own.HoldHatch`), wait 1 s, then the Prompt read, in one Client chunk.
- Expected: `action=true/Man cannon ashore=false cannonP1=true cannonS1=false`.
- Actual: `renderSteppedPerSecond=15 | faced | action=true/Man cannon ashore=false cannonP1=true cannonS1=false bail=false steal=nil carrying=nil`.

N2 - PASS
- Render, same round: `renderSteppedPerSecond=16 clock=89493.19 AtCannon=nil`.
- Expected: E (`user_keyboard_input`, hold 0.6 s) → AtCannon=true.
  - Actual: `Success`, then `AtCannon=true seat=Workspace.Ships.Ship_45671162.CannonPort1.CannonSeat clock=89493.94`.
- LeaveCannon: `AtCannon=false`.

N3 - PASS
- Teleport to own-local (5.5, 8, -5): `ownLocal=5.51,8.63,-4.99 AtCannon=false MooredAt=Isle`.
- Render, Face (`own.HoldHatch`), wait 1 s, then the Prompt read.
  - Expected: `action=true/Man cannon ashore=false cannonP1=false cannonS1=true`.
  - Actual: `renderSteppedPerSecond=16 | faced | action=true/Man cannon ashore=false cannonP1=false cannonS1=true bail=false steal=nil carrying=nil`.
- Render, same round: `renderSteppedPerSecond=15 clock=89526.07 AtCannon=false`.
- Expected: E (hold 0.6 s) → AtCannon=true.
  - Actual: `Success`, then `AtCannon=true seat=Workspace.Ships.Ship_45671162.CannonStarboard1.CannonSeat clock=89526.84`.
- LeaveCannon: `AtCannon=false`.

N4 - PASS
- Teleport to own-local (3, 8, -2): `ownLocal=3.00,8.63,-1.98 AtCannon=false MooredAt=Isle`.
- Render, Face (`own.CannonStarboard1.CannonSeat`), wait 1 s, then the Prompt read.
  - Expected: `action=true/👣 Go ashore ashore=true cannonS1=false`.
  - Actual: `renderSteppedPerSecond=16 | faced | action=true/👣 Go ashore ashore=true cannonP1=false cannonS1=false bail=false steal=nil carrying=nil`.
- Render, same round, with the ashore watcher armed: `renderSteppedPerSecond=16 | ashore watcher armed clock=89567.65`.
- Expected: E (hold 0.6 s) → within 2 s, your root is within 4 studs of IsleLanding.Bollard.AshorePoint (-380, 7.5, -697).
  - Actual: `N4Key=89567.77 N4Arrive=89568.10 dist=0.04 pos=-380, 7.54208517074585, -697`. The root arrived 0.33 s after E went down.
- Next Server read: `Aboard=` (empty), root `-380, 7.638671875, -697`.

N5, the leaking group - PASS
- Teleport back aboard to own-local (5.5, 8, 5): `ownLocal=5.52,8.63,4.99 Aboard=Ship_45671162 serverWaterLevel=0 MooredAt=Isle`.
- Client `SetAttribute("WaterLevel", 0.3)` on your ship (`origWaterLevel=0 -> set 0.3 (now 0.3)`). Then Render, Face (`own.BailHatch`), wait 1 s, and the Prompt read.
  - Expected: `action=true/Man cannon bail=false`.
  - Actual: `renderSteppedPerSecond=15 | faced | action=true/Man cannon ashore=false cannonP1=false cannonS1=false bail=false steal=nil carrying=nil`.
- Teleport to own-local (0, 8, 3.5): `ownLocal=-0.02,8.64,3.51 Aboard=Ship_45671162 serverWaterLevel=0`.
  - The server's WaterLevel stayed 0 while the Client read 0.3. The server never overwrote the cue.
- Render, Face (`own.BailHatch`), wait 1 s, and the Prompt read.
  - Expected: `action=true/Bail water` and `bail=true`.
  - Actual: `clientWaterLevel before reset=0.3 | renderSteppedPerSecond=15 | faced | action=true/Bail water ashore=false cannonP1=false cannonS1=false bail=true steal=nil carrying=nil`.
- Expected: reset WaterLevel to 0 on the Client. Actual: `WaterLevel reset to 0` (in the same chunk).

N console (get_console_output, whole session; no error, no warning, no StealService line):
```
PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
[HF-M5] Hint u=45671162 ids=0 listed=0
[AgentControl] teleport Partydude896 -> -22.101457595825195, 13.856420516967773, 224.0777587890625 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -369.2080383300781, 11.00637149810791, -633.3712158203125 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -377.6070251464844, 10.978748321533203, -640.4915161132812 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -373.72918701171875, 11.000612258911133, -641.185302734375 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -371.1136474609375, 11.100977897644043, -648.0009765625 (fallback; the path to here was NOT tested)
[AgentControl] teleport Partydude896 -> -367.94268798828125, 10.975242614746094, -643.5147094726562 (fallback; the path to here was NOT tested)
```
N toast log: `toasts="4" times="4@89288.68"` (4 is AnchorRaising, from the first AnchorToggle).

End of N:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit`.
- Cleared: `cleared N attributes; attrs=0 [] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) | Edit HarborSafeZone=0, 52, 120 ShipsFolder=nil wsAttrs=0 rsAttrs=0 os.time=1791388856`.
- Final state: Edit, 0 ServerStorage attributes, the helpers installed (left installed, as instructed), and HarborSafeZone at its Edit CFrame.

======================================================================
TALLY
======================================================================
V 10/10, P 5/5, N 5/5. MISS: none. VOID: none (RenderStepped was 14-16 at every gate, hold, E press and Prompt read; studio-front2.ps1 was not needed).
With batch 1: H 5/5, S 18/18, V 10/10, P 5/5, N 5/5.

Evidence, as designed:
- V1: the synthetic first grab stamps your UserId (`"stolenFrom":45671162`).
- V4: `banked salvage=100 paid=true`, and PeekStore `doubloons=200 timesRobbed=1 robberies=0`.
- V5: a landed hit on the synthetic carrier's ship returns the chest (`own.cargo=2 synth=[]`, toast 38 at +0.19 s).
- P: rules 2-3. `refused shooter` when the shooter is Protected, `allowed` (hull 80), `refused zone`, `refused shooterzone`; a sink with no ShipsSunk credit and no toast 9.
- N1-N5 (#55): open-sea client nearest-wins, isle-moored: CannonPort1 at its stand point, CannonStarboard1 at its stand point, AshorePrompt at the hatch point (to the AshorePoint in 0.33 s), the aft cannon beats a far BailPrompt, and the BailPrompt wins when it is nearest.

Notes for the Game Master (no verdict changes):
1. Session N setup, a drill-design gap (LOW, architect) and a transport deviation, for the Game Master to accept or reject.
   - The step says to sail to the isle "with the Treasure walkthrough's steering chunk". Under seed G, CourseService publishes no isle bearing (TreasureComplete=true, ChartState=Done, so `CompassTarget=""`), and NextGateRelDeg stays 0.
   - The verbatim chunk ran once and timed out going straight north: `timeout (furled; call again) … NextGateRelDeg=0.0`.
   - I then ran it with one change: a hull-frame bearing to `Landing.IsleMoorPoint`, the same rule spar mode uses after FightComplete. That reached `isle reached … dist=15`, and AnchorToggle gave `MooredAt=Isle`.
   - Boarding was a teleport to the helm stand point plus a HelmPrompt hold. The anchor, sail and leave-helm went through Helm_Command. The doc names no transport for these.
   - N1-N5 do not depend on how the ship reached the isle; they depend only on `MooredAt=Isle` and ServerMode OpenSea, both read.
   - A future drill could add this hull-frame isle rule to the chunk for completed-chain seeds, or seed N with `{"tutorialComplete":true,"fightComplete":true}` (TreasureStep 1, compass Isle), as call O did.
2. Read timing. Five state reads came later than the step's nominal moment because of MCP turnaround (5-13 s). In each case the state read can only have changed at the event it checks:
   - V5 (+5.48 s) and P2 (+5.89 s), after one shot each. The V5 38 stamp (+0.19 s) dates the hit.
   - P1 (+6.11 s).
   - P3 (+6.46 s) and P3b (+5.67 s).
   - P4: the Steal read meant for `sinking=true` landed at +12.76 s, after the rival despawned. `sinking=true` is evidenced by the replicated `Sinking` attribute, read on the Client 3.6 s after shot 4.
3. Fewer shots than the maximum. V5, P1 and P2 each met their expected line on shot 1, so no AimDown and no second shot was sent ("up to 3"). P3 and P3b fired exactly twice, and P4 exactly 4 times.
4. Observations outside the expected lines, raw:
   - V7: GiftChest 21 arrived 4.15 s after the GD Rejoin, and CargoSaved 22 at the Pier respawn (the gift held and restored).
   - V9: after the plain Rejoin, the ship was at berth 1 and the synthetic carry survived with `model=true`. RivalLetGo put it back there.
   - P2: before any P2 shot, `pvp` still read P1's `"refused shooter"`. `_lastPvp` is one server-wide field, used by the Studio read only.
   - N4: the Client's AboardShipId still read Ship_45671162 0.3 s after the arrival ashore. The next Server read showed `Aboard=` (empty).

Test-environment notes:
- Render: 15 (V gate), 14 (P gate), 14 (N gate), and 14-16 at every hold, E press and Prompt read. Always > 0, so nothing was VOID.
- MCP turnaround varied from about 0.1 s to about 13 s. Every "within N s" line was measured inside one chunk, from the Client toast stamps, or from the N4 watcher, except the reads listed in Note 2.
- Transports: AgentControl.teleport 15x in this batch, no resetCharacter; the Fire snippet 15x (11 Fire, 4 LeaveCannon); user_keyboard_input E 3x; Helm_Command 4x; the steering chunk 2x (1 verbatim, 1 adapted).
- Play-datamodel writes beyond the doc:
  - the player attributes M5ToastTimes, N4Key and N4Arrive, written by my Client listeners;
  - SteerRun, written by the steering chunk itself;
  - the Face camera moves.
  Stopping play discarded all of them. N5's WaterLevel was set and reset on the Client, as the doc says.
