=== GAME MASTER SESSIONS H AND S (cycle 17, Build Order "M5c Steal (cycle 17)" step 6, batch 1 of 2) ===
2026-10-07, 11:19-11:36 EDT (os.time 1791386362-1791387365). Studio 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (HOLD FAST, Team Create). Build: mirror 17b (9a51ede), reviewed PASS, playtester PASS 8/8.
Local Play only (start_stop_play). No Team Test, no save, no publish, no script edit. No instance was created or destroyed in Edit; only the Dev attributes below were set and cleared.

Setup
- get_studio_state before anything: `Current Studio Mode: Edit`.
- Edit read at the start: `ss=[] ws=[] rs=[] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) today=20733 ostime=1791386362`.
  - ServerStorage held no attributes. The helpers were installed, and they are still installed at the end.
- Player: Partydude896, UserId 45671162 (read on the Server).
- `<today>` = 20733. It was computed in the same call as each seed: H's Edit call, S's Edit call, and the H4 Server chunk (GD, `<today-1>` = 20732).
- Timing used os.clock (the Server and Client share it in local Play) and os.time.
  - DistributedGameTime appears once, in H1, as an extra field. No verdict depends on it.
- Memory store in both sessions (`PlayerData: mode Memory`).

Transports used (reported)
- DevHooks: Steal, StealRay, Mode, SpawnRival, RaidMe (plain and "stow"), RivalBank, ShieldEnd, HitOwn, GiveChest, Cargo, SaveNow, PeekStore, Rejoin (plain and with GD), Respawn.
- AgentControl:
  - `teleport` 2x in H and 25x in S. Each prints `[AgentControl] teleport Partydude896 -> … (fallback; the path to here was NOT tested)`;
  - `resetCharacter` 1x (TH9).
- Client:
  - the Toast log arm and Toast read (cycle-16 Terms, verbatim);
  - the Render snippet (its return string extended with `clock=`, as in cycle 16);
  - the Face snippet with `own.HoldHatch`, followed in the same chunk by the T7 hold (InputHoldBegin, 1.1 s, InputHoldEnd on `HoldHatch.BankPrompt`);
  - the Steal hold (verbatim) 13x;
  - the Prompt read (verbatim) 1x;
  - `Cargo_Drop:FireServer()` 7x.
- Apron moves (Server datamodel, during play only):
  - TH1 away; TH8 east, then away; TH11 back; TH12 away; TH13b back, then away.
  - Stopping play discarded them. Edit reads `HarborSafeZone=0, 52, 120` after S.
- Test aids beyond the doc (read-side only):
  - Server wrapper chunks that add os.clock stamps and frame-polling loops around the DevHooks reads. They poll for "within 0.5 s" and "within 1 s".
  - From TH5 on, a second Client `Ui_Notify` listener writes `<index>@<os.clock>` to the player attribute M5ToastTimes. The verbatim arm is untouched. The listener was armed after TH4's toast read, so TH4's toasts have no stamps.

======================================================================
SESSION H, Harbor parity: 5/5 PASS
======================================================================
Dev attributes set in Edit before play:
`today=20733 jsonOk=true attrs=1 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20733,"loginStreak":1,"dailyClaims":{"Streak":20733,"Chart":20733},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}]` (G; no DevServerMode)
Render gate: `renderSteppedPerSecond=37 clock=87266.5 os.time=1791386485` (pass).
Toast log arm: `toasts armed, run 1`.

H1 - PASS
- The read came at os.clock 87278.3, 11.8 s after the render gate (well past 8 s after join).
- Expected `DH("Steal")` → `dark`. Actual: `Steal=dark`.
- Expected census `steal=0 point=0 attrs=0`. Actual: `census=steal=0 point=0 attrs=0`.
- Full line: `name=Partydude896 uid=45671162 clock=87278.3 elapsed=17.1 DataState=Ready mode=Harbor | Steal=dark | census=steal=0 point=0 attrs=0 | Doubloons=100`

H2 - PASS
- Start position (the spawn, "the pier"): `root=0, 8.6376953125, 232`. Ship `Ship_45671162 berth=1`, and HullRoot = pivot `-25.0, 0, 200.0`.
- Expected GiveChest Small 1 and Captain 2 → `given` twice. Actual: `give1=given give2=given`.
- SaveNow: `save=saved`. PeekStore A: `"doubloons":100`, `"stats":{"robberies":0,"voyagesBanked":1,"timesRobbed":0,"protectedVoyagesLeft":3,"shipsSunk":0,"chestsBanked":1,"valueBanked":100}`.
  - A also holds loginDay 20733, loginStreak 1 and dailyClaims {"Streak":20733,"Chart":20733}.
- Teleport to the hatch stand point (3, 8, -2) ship-local: `teleport goal=-21.866029739379883, 10.946081161499023, 197.99034118652344 | after 2s … local=2.99,8.64,-1.99`.
- Render (same round): `renderSteppedPerSecond=37 clock=87302.8`. Face + T7: `faced bankPromptEnabled=true holdEnd=87311.52`.
- Expected within 2 s: toasts contain 18, and Doubloons reads 300.
  - Actual at +0.11 s: `toasts=18 Doubloons=300 clock=87311.63`.
- SaveNow: `save=saved`. PeekStore B: `B doubloons=300 stats={"robberies":0,"voyagesBanked":2,"timesRobbed":0,"valueBanked":300,"shipsSunk":0,"chestsBanked":3,"protectedVoyagesLeft":3}`.
- Expected B − A: doubloons +200, valueBanked +200, chestsBanked +2 and voyagesBanked +1, with protectedVoyagesLeft 3, robberies 0 and timesRobbed 0 unchanged.
  - Actual: doubloons 100→300 (+200), valueBanked 100→300 (+200), chestsBanked 1→3 (+2), voyagesBanked 1→2 (+1).
  - protectedVoyagesLeft stayed 3, robberies 0 and timesRobbed 0.
  - Every other field of the full B JSON equals A, except `_lock.at`.

H3 - PASS
- Expected GiveChest Small 1 → `given`. Actual: `give=given` (`cargoBefore={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]}`).
- Expected Rejoin → `started`. Actual: `rejoin=started`.
- Expected after 8 s: Cargo reads `"rack":[]` and `"floatingOwn":0`.
  - Actual: `@8.0 Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[]} DataState=Ready`.

H4 - PASS
- GD (built in the Server chunk): `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20732,"loginStreak":1,"dailyClaims":{"Streak":20732,"Chart":20733},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}`
- Expected Rejoin GD → `started`. Actual: `rejoin=started`.
- Expected within 10 s: exactly one rack row, `typeId` "Streak" at slot 1.
  - Actual: `@0.7 {"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":125,"typeId":"Streak","slot":1}]} | DataState=Ready Doubloons=100`.
- Expected within 10 s: the toasts contain 21.
  - Actual: the Client read at 87346.19 was `toasts=18`. The next, at 87352.09, was `toasts=18,21`.
  - BankService sends GiftChest through `notifyLater`, a fixed task.delay of `Streak.GiftToastDelaySeconds` (4).
  - The toast was absent at 87346.19, and that read came after the Rejoin chunk had returned. So the toast landed at about the Rejoin + 4 s, inside 10 s.
  - This session had no timestamp logger (it was added in S), so the arrival is bounded from the two reads, not stamped.
- Teleport to the hatch stand point: `local=2.96,8.64,-1.86`.
- SaveNow: `saved`. PeekStore A: `A doubloons=100 stats={"robberies":0,"voyagesBanked":1,"timesRobbed":0,"valueBanked":100,"shipsSunk":0,"chestsBanked":1,"protectedVoyagesLeft":0} dailyClaims={"Streak":20733,"Chart":20733} loginDay=20733 loginStreak=2`.
  - The GD merge reset doubloons to 100 and protectedVoyagesLeft to 0, as the Terms say.
- Render (same round): `renderSteppedPerSecond=37 clock=87373.1`. Face + T7 hold.
  - Expected: the toasts contain 18.
  - Actual: `faced bankPromptEnabled=true holdEnd=87374.64 | @0.5 toasts=18,21,18 Doubloons=225`.
- SaveNow: `saved`. PeekStore B: `B doubloons=225 stats={"robberies":0,"voyagesBanked":2,"timesRobbed":0,"valueBanked":225,"shipsSunk":0,"chestsBanked":2,"protectedVoyagesLeft":0} … Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`.
- Expected B − A: doubloons +125, valueBanked +125, chestsBanked +1 and voyagesBanked +1, with protectedVoyagesLeft unchanged.
  - Actual: +125, +125, +1 and +1; protectedVoyagesLeft 0→0.

H5 - PASS
- Expected: no StealService line and no error.
- Actual get_console_output, whole:
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -21.866029739379883, 10.946081161499023, 197.99034118652344 (fallback; the path to here was NOT tested)
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -22.106679916381836, 11.049598693847656, 198.04196166992188 (fallback; the path to here was NOT tested)
  ```

End of H:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit`.
- Cleared: `cleared H attributes; attrs=0 [] helpers=2`.

======================================================================
SESSION S, the thief: 18/18 PASS (TH0-TH14, with TH13b, TH13c and TH13d)
======================================================================
Dev attributes set in Edit before play:
`today=20733 jsonOk=true attrs=2 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20733,"loginStreak":1,"dailyClaims":{"Streak":20733,"Chart":20733},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}; DevServerMode=OpenSea]`
Render gate: `renderSteppedPerSecond=36 clock=87413.3 os.time=1791386632` (pass).
Toast log arm: `toasts armed, run 1`.
Render runs in the same round as each hold or Prompt read: 15 or 16 every time (all > 0). No hold or read was VOID, and studio-front2.ps1 was not needed.

TH0 - PASS
- Expected `DH("Mode")` reads `mode=OpenSea`. Actual: `mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`.
- Expected: the Steal read has `own.protected=true` and no `rival` key.
  - Actual: `{"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"own":{"protected":true,"cargo":0,"hull":100,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":45671162},"onRival":false,"holding":false,"pairLocks":0,"mode":"OpenSea","pvp":""}` (no `rival` key).

TH1 - PASS
- Pier respawn:
  - teleport `-2, 10.5, 106`, root `-2, 7.637939453125, 106`;
  - expected `Ship_<UserId> berth=3`; actual `Respawn=Ship_45671162 berth=3`, with HullRoot `-25, 0, 110`.
- Before the apron move, `inSafe=true`. Apron away.
- Expected `DH("Mode", -25, 110)` → `inSafe=false`. Actual: `Mode(-25,110)=inSafe=false`.

TH2 - PASS
- Expected SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
  - Actual: `SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
- Expected within 0.5 s: `rival.prompt=true`, `rival.protected=false` and `own.prompt=false`.
  - Actual @0.01 (and again @0.53): `"rival":{"protected":false,"cargo":2,…,"value":550,"prompt":true,"shieldLeft":0,"key":-1001}`, `"own":{"protected":true,…,"prompt":false,…}`.
- Rival HullRoot: `-64.99, 0, 110.0`.

TH3, the ray - PASS (with a drill-geometry note)
- Stand point:
  - expected `onRival=true` and `StealRay` → `hit=RackBase clear=true`;
  - actual `stand local=2.98,8.64,-13.00 onRival=true StealRay=hit=RackBase clear=true`.
- Rival-local (2.5, 8, -11):
  - expected `StealRay` → `clear=true`;
  - actual `capstan local=2.95,8.64,-12.99 onRival=true StealRay=hit=RackBase clear=true`.
  - Note: the teleport aimed at the right point (console `-> -62.617…, 11.077…, 99.029…`). But at x 2.5 the avatar overlaps the Capstan (x -2..2, z -14..-10), and physics pushed it to (2.95, 8.64, -12.99), almost the stand point. So this read repeats the stand-point read: it does not test a ray from beside the Capstan. The expected line holds; the point is a drill-design item for the architect (Notes).
- Rival-local (14, 1, -16):
  - expected `clear=false` and `onRival=false`;
  - actual `water local=14.00,-0.98,-16.13 onRival=false StealRay=hit=HullBody_Voxel040 clear=false`.

TH4, the grab - PASS
- Teleport to the stand point: `local=3.02,8.64,-13.00`. Render `renderSteppedPerSecond=15 clock=87477.6`.
- Expected Steal hold (Rival_1) → `enabled=true`. Actual: `enabled=true`.
- Expected within 1 s:
  - `Carrying=true`;
  - `last` starting with `grabbed uid=`, `rival.cargo=1`, `rival.shieldLeft` 295..300, `rival.prompt=false`, and `cargo.carrying.typeId=Gilded stolenFrom=-1001 percent=100`;
  - `own.protected=false`.
- Actual, read within 1 s of the grab (shieldLeft 299):
  - `Carrying=true`;
  - `"rival":{"protected":false,"cargo":1,"hull":100,"name":"Rival_1","sinking":false,"value":150,"prompt":false,"shieldLeft":299,"key":-1001},"last":"grabbed uid=8","cargo":{…,"carrying":{"percent":100,"uid":8,"typeId":"Gilded","stolenFrom":-1001}},"own":{"protected":false,…},"onRival":true,"holding":false,"pairLocks":1`.
- Expected: the toasts contain 41, then 43 within 6 s.
  - Actual: the first Toast read was `41,43` (order correct). It came about 9 s after the grab, because MCP turnaround was slow and the stamp logger was not yet armed.
  - The ≤ 6 s timing of 43 was therefore not sampled. The code sends it with `task.delay(steal.ProtectionToastDelaySeconds, …)`, which is 4 s.
- Expected: SaveNow, then PeekStore shows `protectedVoyagesLeft` 0.
  - Actual: `save=saved | PeekStore doubloons=100 stats={"robberies":0,"voyagesBanked":1,"timesRobbed":0,"valueBanked":100,"shipsSunk":0,"chestsBanked":1,"protectedVoyagesLeft":0}`.

TH5, drop let-go on the rival deck - PASS
- Client Cargo_Drop: `fired=87525.32 | @1.0 Carrying=false toasts=41,43,42 times=42@87525.38`.
- Expected within 1 s: `Carrying=false`, `cargo.floatingFor["-1001"]=1`, `rival.cargo=1`, and the toasts contain 42.
  - Actual: Carrying false at 1.0 s; the 42 arrived at +0.06 s.
  - Server read at +1.10 s: `Carrying=false … "rival":{…"cargo":1,…},"cargo":{"floatingFor":{"-1001":1},"synth":[],"rack":[]}`.

TH6, NotOwnShip - PASS
- Expected GiveChest Small 1 → `given`. Actual: `give=given`.
- Expected within 0.5 s: `own.prompt=true`.
  - Actual: `own.prompt=false` @0.00 and `own.prompt=true own.cargo=1` @0.51. The loop's wait landed at 0.51; the 4 Hz CheckHz refresh had already set it.
  - Server: `serverPrompt=true enabled=true NotOwnShip=true`.
- Render (same round): `renderSteppedPerSecond=16 clock=87548.4`.
- Expected Prompt read: `steal=false carrying=false`.
  - Actual: `action=false/🧰 Grab ashore=false cannonP1=true cannonS1=true bail=false steal=false carrying=false`.

TH7, pair lock - PASS
- Expected ShieldEnd rival → `shield=0`. Actual: `ShieldEnd rival=shield=0`.
- Expected within 0.5 s: `rival.prompt=true`. Actual: `@0.000 rival.prompt=true shieldLeft=0 cargo=1`.
- The player was still at Rival_1's stand point (`3.00,8.64,-13.01`). Render: `renderSteppedPerSecond=15 clock=87569.1`.
- Steal hold (Rival_1): `enabled=true`.
- Expected after 1 s: `last=refused pairlock` and `Carrying=false`.
  - Actual at the first read: `Carrying=false … "last":"refused pairlock" … "holding":true`.
  - Re-read well after 1 s: `Carrying=false last=refused pairlock holding=false carryingKey=false`.

TH8, hit let-go for a real carrier - PASS
- Expected SpawnRival → `rival=Rival_2 key=-1002 …`. Actual: `rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false`.
- Apron east. Expected within 0.5 s: `rival.prompt=true`. Actual: `@0.000 rival=Rival_2 prompt=true cargo=2`.
  - The raw-zone reads: `Mode(-25,110)=inSafe=false Mode(-65,110)=inSafe=false`.
- Teleport (`local=2.98,8.64,-13.06`). Render 15. Expected Steal hold (Rival_2) → `enabled=true`. Actual: `enabled=true`.
- Expected after 1 s: `last=refused safezone` and `Carrying=false`.
  - Actual: `Carrying=false … "last":"refused safezone" … "own":{…"prompt":false…}`, then at +1 s `Carrying=false last=refused safezone`.
- Apron away. Teleport (`local=2.93,8.64,-13.06`, `rival.prompt=true`). Render 15.
- Expected: hold → grabbed. Actual: `enabled=true`, then `Carrying=true … "last":"grabbed uid=11" … "carrying":{"percent":100,"uid":11,"typeId":"Gilded","stolenFrom":-1002}` (grab stamped 41@87631.80).
- Expected `DH("HitOwn")` → `released=1`. Actual: `HitOwn=released=1`.
- Expected within 1 s: `Carrying=false`, `floatingFor["-1002"]=1`, and the toasts contain 42.
  - Actual: `@0.001 Carrying=false floatingFor={"-1001":1,"-1002":1} carryingKey=false`.
  - Toast `42@87642.75`, 0.03 s after HitOwn at 87642.72.

TH9, death let-go - PASS
- Expected SpawnRival (port) → `Rival_3 key=-1003 …`. Actual: `rival=Rival_3 key=-1003 tier=0 cargo=2 value=550 inSafe=false`.
- Teleport and hold: `enabled=true`, then `Carrying=true … "last":"grabbed uid=13" … "carrying":{"percent":100,"uid":13,"typeId":"Gilded","stolenFrom":-1003}` (41@87663.73).
- `AgentControl.resetCharacter` → `reset=true`.
- Expected after 3 s: `Carrying=false`, `floatingFor["-1003"]=1`, `cargo.rack` exactly one row `slot=1 typeId=Small`, and the toasts contain 42.
  - Actual: `@3.32 Carrying=false floatingFor={"-1003":1,"-1001":1,"-1002":1} rack=[{"personal":false,"typeId":"Small","slot":1}] carryingKey=false`.
  - Toast `42@87673.52`, 0.87 s after the reset.

TH10, leave let-go - PASS (the Loot read was taken twice; see the second bullet group)
- Expected SpawnRival (port) → `Rival_4 key=-1004 …`. Actual: `rival=Rival_4 key=-1004 tier=0 cargo=2 value=550 inSafe=false`.
- Teleport and hold: `enabled=true`, then `Carrying=true … "last":"grabbed uid=15" … "stolenFrom":-1004` (41@87696.81).
- Expected Rejoin → `started`. Actual: `Rejoin=started`.
- Expected after 8 s: `floatingFor["-1004"]=1`, and a Workspace.Loot chest has Holder "floating".
  - Actual @8.02: `floatingFor={"-1003":1,"-1002":1,"-1004":1} carryingKey=false rack=[] Carrying=false`.
  - Loot read: the first read looked for Holder on the Loot Models and found none (`Loot holders=[]`). That was my mistake: CargoService.setHolder writes the attribute on the chest's `Base` part.
  - Re-read of the same state (Base parts): `ChestGilded.Base Holder=floating …@-53.0,0.0,94.4 | ChestGilded.Base Holder=floating …@-53.0,0.0,94.5 | ChestGilded.Base Holder=floating …@-53.0,-0.0,94.5`. Six spawn chests show `Holder=spawn`. Floating counts then: `{"-1003":1,"-1002":1,"-1004":1}`.
- Pier respawn: `Respawn=Ship_45671162 berth=3 hullroot=-25, 0, 110` (the Rejoin had put the ship at berth 1).

TH11, low tier, stow, sink-hold and bank - PASS
- Expected SpawnRival -2 (port) → `rival=Rival_5 key=-1005 tier=-2 cargo=2 value=550 inSafe=false`.
  - Actual: `rival=Rival_5 key=-1005 tier=-2 cargo=2 value=550 inSafe=false`.
- Expected: teleport and hold → `cargo.carrying.percent=25`.
  - Actual: `enabled=true`, then `"carrying":{"percent":25,"uid":17,"typeId":"Gilded","stolenFrom":-1005}`.
- Teleport to own-local (0, 8, 6) (`ownLocal=0.01,8.64,6.00`), then Cargo_Drop: `@1.0 Carrying=false`.
- Expected: the Steal read has `own.value=75` and `own.cargo=1`.
  - Actual: `"own":{…"cargo":1,…"value":75,"prompt":true…}`, `"rack":[{"personal":false,"stolenFrom":-1005,"typeId":"Gilded","slot":1}]`.
- Pier respawn: `Respawn=Ship_45671162 berth=3`.
  - Expected after 2 s: `own.cargo=1`, `own.value=75`, `cargo.rack[1].stolenFrom=-1005`, and the toasts contain 22.
  - Actual: `@2.03 own.cargo=1 own.value=75 rack=[{"personal":false,"typeId":"Gilded","stolenFrom":-1005,"slot":1}]`. Toast `22@87795.04`, 0.05 s after the Respawn.
- Apron back (`Mode(-25,110)=inSafe=true`). Teleport to the hatch stand point (`ownLocal=3.01,8.64,-2.01`). Render 15. Face + T7.
  - Expected: the toasts contain 18, and Doubloons reads 175.
  - Actual: `faced bankPromptEnabled=true holdEnd=87815.73 | @0.5 toasts=…,22,18 Doubloons=175` (18@87815.67).
- Expected after SaveNow: PeekStore doubloons 175, robberies 1, voyagesBanked 1, chestsBanked 1, valueBanked 100, protectedVoyagesLeft 0.
  - Actual: `save=saved | PeekStore doubloons=175 stats={"robberies":1,"voyagesBanked":1,"timesRobbed":0,"valueBanked":100,"shipsSunk":0,"chestsBanked":1,"protectedVoyagesLeft":0} | own.cargo=0 rack=[]`.

TH12, racked let-go on the thief's leave - PASS
- Apron away (`Mode(-25,110)=inSafe=false`).
- Expected SpawnRival → `Rival_6 key=-1006 …`. Actual: `rival=Rival_6 key=-1006 tier=0 cargo=2 value=550 inSafe=false`.
- Teleport and hold: `enabled=true`, then `"last":"grabbed uid=19"`, `"carrying":{"percent":100,"uid":19,"typeId":"Gilded","stolenFrom":-1006}`.
- Expected: teleport to own-local (0, 8, 6), then Cargo_Drop → `own.cargo=1`.
  - Actual: `@1.0 Carrying=false`, then `own.cargo=1 own.value=300 rack=[{"personal":false,"typeId":"Gilded","stolenFrom":-1006,"slot":1}]`.
- Expected Rejoin → `started`. Actual: `Rejoin=started`.
- Expected after 8 s: `floatingFor["-1006"]=1`, and Cargo reads `"rack":[]`.
  - Actual: `@8.02 floatingFor={"-1006":1,"-1004":1} Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`.
- Pier respawn: `Respawn=Ship_45671162 berth=3`.

TH13, robbing a robber - PASS
- Expected SpawnRival → `Rival_7 …`. Actual: `rival=Rival_7 key=-1007 tier=0 cargo=2 value=550 inSafe=false`.
- Expected: teleport and hold → grabbed (Gilded).
  - Actual: `enabled=true`, then `"last":"grabbed uid=21"`, `"carrying":{"percent":100,"uid":21,"typeId":"Gilded","stolenFrom":-1007}`.
- Expected own-local drop → `own.cargo=1`.
  - Actual: `afterDrop own.cargo=1 own.value=300 rack=[{"personal":false,"typeId":"Gilded","stolenFrom":-1007,"slot":1}]`.
- Expected ShieldEnd own → `shield=0`. Actual: `ShieldEnd own=shield=0`.
- Expected SpawnRival → `Rival_8 …`. Actual: `SpawnRival=rival=Rival_8 key=-1008 tier=0 cargo=2 value=550 inSafe=false`.
- Expected RaidMe → `grabbed uid=<n> type=Gilded slot=1 shieldLeft=300`. Actual: `RaidMe=grabbed uid=21 type=Gilded slot=1 shieldLeft=300`.
- Expected: `own.cargo=0` and `cargo.synth[1].typeId=Gilded stolenFrom=-1007`.
  - Actual: `Steal own.cargo=0 own.shieldLeft=299 synth=[{"uid":21,"key":-1008,"model":true,"typeId":"Gilded","stolenFrom":-1007,"holder":"carried"}] rack=[]`.
- Expected RivalBank → `banked salvage=0 paid=false`. Actual: `RivalBank=banked salvage=0 paid=false`; afterwards `synth=[] Doubloons=175`.
- Expected: the toasts contain 37, and no 40.
  - Actual: `…,41,41,37` (37@87921.04). A re-read 8 s later was unchanged: `…,41,41,37`, with no 40.
- Expected SaveNow, then PeekStore: doubloons 175, timesRobbed 0, robberies 1.
  - Actual: `save=saved | PeekStore doubloons=175 stats={"robberies":1,"voyagesBanked":1,"timesRobbed":0,"valueBanked":100,"shipsSunk":0,"chestsBanked":1,"protectedVoyagesLeft":0}`.

TH13b, an unanswerable carry lets go - PASS
- The apron was still away (`Mode(-25,110)=inSafe=false`).
- Expected SpawnRival → `Rival_9 key=-1009 …`. Actual: `rival=Rival_9 key=-1009 tier=0 cargo=2 value=550 inSafe=false`.
- Expected: teleport and hold → grabbed.
  - Actual: `enabled=true`, then `Carrying=true … "last":"grabbed uid=25" … "carrying":{"percent":100,"uid":25,"typeId":"Gilded","stolenFrom":-1009}` (41@87949.07).
- Apron back at 87959.57.
- Expected within 1 s: `Carrying=false`, no `cargo.carrying` key, and `cargo.floatingFor["-1009"]=1`.
  - Actual: `first=@0.200 Carrying=false carryingKey=false floatingFor={"-1006":1,"-1009":1}`.
- Expected: after this grab's 41, the toasts contain 42.
  - Actual: `…,41,42` with `41@87949.07,42@87959.78` (0.21 s after the apron move).
- Apron away (at the start of TH13c's chunk).

TH13c, robbing it back from the robber - PASS
- Expected SpawnRival → `rival=Rival_10 key=-1010 tier=0 cargo=2 value=550 inSafe=false`.
  - Actual: `rival=Rival_10 key=-1010 tier=0 cargo=2 value=550 inSafe=false`.
- Expected: hold (Rival_10) → grabbed; `last=grabbed uid=<u>` and `cargo.carrying.typeId=Gilded stolenFrom=-1010 percent=100`.
  - Actual: `enabled=true`, then `"last":"grabbed uid=27"`, `"carrying":{"percent":100,"uid":27,"typeId":"Gilded","stolenFrom":-1010}`. So u=27.
- Expected own-local drop → `own.cargo=1`, `own.value=300` and `cargo.rack[1].stolenFrom=-1010`.
  - Actual: `afterDrop own.cargo=1 own.value=300 rack=[{"personal":false,"typeId":"Gilded","stolenFrom":-1010,"slot":1}]`.
- Expected ShieldEnd own → `shield=0`. Actual: `ShieldEnd own=shield=0`.
- Expected SpawnRival → `rival=Rival_11 key=-1011 tier=0 cargo=2 value=550 inSafe=false`. Actual: identical.
- Expected RaidMe stow → `grabbed uid=<u> type=Gilded slot=1 shieldLeft=300 stowed=3`.
  - Actual: `RaidMe stow=grabbed uid=27 type=Gilded slot=1 shieldLeft=300 stowed=3`.
- Expected within 0.5 s: `own.cargo=0`, `cargo.synth []`, `rival.cargo=3`, `rival.value=850` and `rival.prompt=true`.
  - Actual: `@0.001 own.cargo=0 synth=[] rival.cargo=3 rival.value=850 rival.prompt=true`.
  - Full rival: `{"protected":false,"cargo":3,"hull":100,"name":"Rival_11","key":-1011,"value":850,"prompt":true,"shieldLeft":0,"sinking":false}`.
- Expected: the toasts contain 37. Actual: `…,41,37` (37@88007.64).
- Teleport to Rival_11's stand point (`local=3.00,8.64,-12.99 rival.prompt=true onRival=true rival.cargo=3`). Render 15.
  - Expected Steal hold (Rival_11) → `enabled=true`. Actual: `enabled=true`.
- Expected within 1 s: `Carrying=true`, `last=grabbed uid=<u>` (the same chest), `rival.cargo=2`, and `cargo.carrying.typeId=Gilded stolenFrom=-1010 percent=100`.
  - Actual: `Carrying=true … "rival":{…"cargo":2,"value":550,"prompt":false,"shieldLeft":289,"key":-1011},"last":"grabbed uid=27","cargo":{…,"carrying":{"percent":100,"uid":27,"typeId":"Gilded","stolenFrom":-1010}}`.
  - It is the same uid 27 and still stolen from -1010: NOT a reclaim, as fix round 1 requires.
  - Timing: the grab is stamped 41@88027.31. MCP turnaround put the Server read at 88037.56 (+10.25 s), not within 1 s. These fields change only at the grab or a let-go, and the 42 that marks the next let-go is stamped later (88037.71).
- Expected after Client Cargo_Drop on Rival_11's deck, within 1 s: `Carrying=false`, `cargo.floatingFor["-1010"]=1`, `own.cargo=0` and no `cargo.carrying` key; after this grab's 41, the toasts contain 42.
  - Actual: `fired=88037.65 | @1.0 Carrying=false … times=…,41@88027.31,42@88037.71`.
  - Server read at +1.10 s: `Carrying=false … "cargo":{"floatingFor":{"-1009":1,"-1006":1,"-1010":1},"synth":[],"rack":[]},"own":{…"cargo":0,…}` (no `carrying` key).
  - The chest floats for its first victim -1010. It was not stowed on your rack: no laundering.

TH13d, a reclaim, then a rival despawn with your chest on its rack - PASS
- Expected GiveChest Gilded 1 → `given`, and ShieldEnd own → `shield=0`. Actual: `GiveChest=given | ShieldEnd own=shield=0`.
- Expected SpawnRival → `rival=Rival_12 key=-1012 tier=0 cargo=2 value=550 inSafe=false`. Actual: identical.
- Expected RaidMe stow → `grabbed uid=<g> type=Gilded slot=1 shieldLeft=300 stowed=3`.
  - Actual: `RaidMe stow=grabbed uid=30 type=Gilded slot=1 shieldLeft=300 stowed=3`. So g=30.
- Expected within 0.5 s: `own.cargo=0`, `rival.cargo=3` and `rival.prompt=true`.
  - Actual: `@0.001 own.cargo=0 rival.cargo=3 rival.prompt=true rival.value=850 synth=[]`.
- Teleport to Rival_12's stand point (`local=2.99,8.64,-12.99`). Render 15.
  - Expected Steal hold (Rival_12) → `enabled=true`. Actual: `enabled=true`.
- Expected within 1 s: `Carrying=true`, `last=grabbed uid=<g>`, and `cargo.carrying.typeId=Gilded` with no `stolenFrom` and no `percent` key.
  - Actual, read at +0.35 s after the grab (41@88092.00, read 88092.35): `Carrying=true … "last":"grabbed uid=30","cargo":{"floatingFor":{"-1010":1,"-1009":1},"synth":[],"rack":[],"carrying":{"uid":30,"typeId":"Gilded"}}`. That is a reclaim.
- Expected own-local drop → `own.cargo=1`, `own.value=400`, and `cargo.rack[1]` has no `stolenFrom`.
  - Actual: `@1.0 Carrying=false`; `afterDrop own.cargo=1 own.value=400 rack=[{"personal":false,"typeId":"Gilded","slot":1}]`.
- Expected ShieldEnd own → `shield=0`, and SpawnRival → `rival=Rival_13 key=-1013 …`.
  - Actual: `ShieldEnd own=shield=0 | SpawnRival=rival=Rival_13 key=-1013 tier=0 cargo=2 value=550 inSafe=false`.
- Expected RaidMe stow → `grabbed uid=<g> type=Gilded slot=1 shieldLeft=300 stowed=3`, and `own.cargo=0`.
  - Actual: `RaidMe stow=grabbed uid=30 type=Gilded slot=1 shieldLeft=300 stowed=3 | afterRaid own.cargo=0 rival={…"cargo":3,…"name":"Rival_13","key":-1013,"value":850,"prompt":true…}`.
- Expected SpawnRival → `rival=Rival_14 key=-1014 tier=0 cargo=2 value=550 inSafe=false`. Actual: identical.
- Expected within 1 s: `own.cargo=1` and `own.value=400`; `cargo.rack` exactly one row, `slot=1 typeId=Gilded`, with no `stolenFrom`; and after the last 37, the toasts contain 38.
  - Actual: `first=@0.024 own.cargo=1 own.value=400 rack=[{"personal":false,"typeId":"Gilded","slot":1}]`.
  - Final at @0.024: `synth=[] floatingFor={"-1009":1,"-1010":1}`.
  - Toasts: `…,37,41,37,38` with `37@88119.26,38@88119.26`.

TH14 - PASS
- Expected: no error and no `StealService:` warn.
- Actual get_console_output, whole session:
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.93293380737305, 11.074379920959473, 97.0606689453125 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -62.61729431152344, 11.07707691192627, 99.02933502197266 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -51.00160217285156, 3.9758949279785156, 93.992431640625 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -62.129798889160156, 11.039104461669922, 96.99394226074219 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -62.08536148071289, 11.11694049835205, 97.05261993408203 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -62.13603210449219, 11.053837776184082, 97.0020980834961 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.99446105957031, 11, 96.99989318847656 (fallback; the path to here was NOT tested)
  [AgentControl] resetCharacter Partydude896
  [AgentControl] teleport Partydude896 -> -61.996986389160156, 11, 97.00333404541016 (fallback; the path to here was NOT tested)
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.9953498840332, 11, 97.00240325927734 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -25.051576614379883, 11.046457290649414, 115.93763732910156 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -22.11037254333496, 11.03060245513916, 107.9605712890625 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.99958801269531, 11, 96.9986801147461 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -25.09272575378418, 11.036224365234375, 115.95087432861328 (fallback; the path to here was NOT tested)
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.999996185302734, 11, 96.99998474121094 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -25.128013610839844, 11.015645027160645, 115.9779281616211 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.997867584228516, 11, 97.00283813476562 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.99564743041992, 11, 96.997802734375 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -24.9848575592041, 10.949308395385742, 116.06721496582031 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.87594223022461, 10.905975341796875, 96.9739990234375 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -62.00883102416992, 11.012799263000488, 97.00389862060547 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -24.86500358581543, 10.994363784790039, 116.00636291503906 (fallback; the path to here was NOT tested)
  ```

End of S:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit`.
- Cleared: `cleared S attributes; attrs=0 [] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) | Edit HarborSafeZone=0, 52, 120 ShipsFolder=nil os.time=1791387365`.
  - The first clear call errored on a read I added (`Ships is not a valid member of Workspace`: the Ships folder exists only in play). The second call cleared the attributes and confirmed `attrs=0`. Nothing else was touched.
- Final state: Edit, 0 ServerStorage attributes, helpers installed (left installed for sessions V, P and N), HarborSafeZone at its Edit CFrame.

======================================================================
TALLY
======================================================================
H 5/5, S 18/18 (TH0-TH14 with TH13b, TH13c, TH13d). MISS: none. VOID: none.

Fix-round-1 evidence, as designed:
- TH13: the re-grabbed chest keeps its first victim (`stolenFrom":-1007`), and the bank reads `banked salvage=0 paid=false`.
- TH13c: robbing it back is not a reclaim (`stolenFrom":-1010`, the same uid 27), and the drop floats it for -1010.
- TH13d: a reclaim from a robber's rack (no stolenFrom, no percent), and the Rival_13 despawn returns your chest (`own.cargo=1 own.value=400`, toast 38).

Notes for the Game Master (no verdict changes):
1. TH3 drill geometry (LOW, architect).
   - Rival-local (2.5, 8, -11) overlaps the Capstan, and the avatar settles at (2.95, 8.64, -12.99), the stand point. So the "beside the Capstan" ray read repeats the stand-point read.
   - A point clear of the Capstan footprint (x -2..2, z -14..-10, plus the avatar's half-width) would test what the step intends, e.g. (3.5, 8, -11) (not tried).
2. TH4 timing. The 43 toast was in the first Toast read, about 9 s after the grab, in the right order. Its ≤ 6 s timing was not sampled. The code sends it 4 s after the grab (`ProtectionToastDelaySeconds`).
3. TH13c timing. The post-grab Server read came 10.25 s after the grab's 41 stamp, not within 1 s, because of MCP turnaround. The fields read change only at the grab or a let-go, and the next let-go's 42 is stamped after that read.
4. TH6. `own.prompt=true` was first read at @0.51 (the loop's wait overshot 0.5 by 10 ms). It was false at @0.00, and the server refresh runs at 4 Hz.
5. TH10. My first Loot read looked at the Models. Holder lives on each chest's `Base` part; the re-read found three `Holder=floating` Gilded chests.
6. Observations outside the expected lines, raw, for the Game Master or reviewer:
   - TH6 Prompt read shows `cannonP1=true cannonS1=true` while you stand on Rival_1's deck, about 40 studs from your ship. Session N owns #55.
   - TH7's first post-hold read had `"holding":true`. It was false at the re-read.
   - TH13d: after your reclaim from Rival_12, Rival_12 read `shieldLeft:299`, so the robbed rack owner is shielded even on a reclaim. The expected lines do not cover this.
   - TH11: `own.prompt=true` with your stolen Gilded racked.

Test-environment notes:
- Render: about 37/s in H. In S it was 36 at the gate, then 15-16 at every later hold and read. Always > 0, so nothing was VOID. studio-front2.ps1 was not run.
- MCP turnaround varied from 0.1 s to about 10.9 s between calls, sometimes before a Client hold chunk ran and sometimes after it. Every "within N s" line was measured inside one chunk (Server polling loops) or with the Client toast-stamp logger (S, from TH5), except the two items in Notes 2 and 3.
- AgentControl.teleport is a reported transport (27 uses), plus 1 resetCharacter. Cargo_Drop:FireServer is the DropButton's remote (7 uses).
