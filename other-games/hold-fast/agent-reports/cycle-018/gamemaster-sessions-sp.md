=== GAME MASTER SESSION SP (cycle 18, Build Order "M5c2 Splash and chase (cycle 18)" step 6, batch 2 of 2) ===
2026-10-08, about 15:55-16:10 EDT (os.time 1791489343-1791490194). Studio d88416d3-2b7a-4711-bc30-418385938fed (HOLD FAST, Team Create). Build: mirror 18a (cf6c006): review PASS x3, playtester PASS 8/8, ui-designer done.
Local Play only (start_stop_play). No Team Test, no save, no publish, no script edit. No instance was created or destroyed in Edit. Only the two Dev attributes below were set and cleared.

RESULT: SP 9/12 (rows SP0, SP1, SP1b, SP2-SP10). 3 MISS rows (SP1, SP3, SP5), all HIGH for the luau-scripter, from ONE root cause: the RivalCarrier dummy's UpperTorso and LowerTorso end up CanCollide=true. No VOID row.
- SP1's Dummy read reads `collide=2`, not `collide=0`.
- Because a CanCollide part ignores CanQuery=false, the standing carrier then blocks StealService.rivalSpotBlocked. Every later `SpawnRival (port)` taken while a carrier stands at the port spot answers `refused blocked` (SP3 and SP5).
- SP3-SP10 were run on a reported workaround path, so the remaining steps could be tested (see "Workaround path"). Every rival name and key after SP3 is shifted (rename table below). Every other expected line passed.

Setup
- get_studio_state before anything: `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Player: Partydude896, UserId 45671162. Memory store (`PlayerData: mode Memory`).
- `<today>` = 20734, computed in the same Edit call that set GV.
- Timing: os.clock (the Server and Client share it in local Play) and os.time.

Dev attributes
- Set in Edit before start_stop_play (one call):
  `before=[] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) zone=0, 52, 120 rivalCarrier=false today=20734 ostime=1791489343 jsonOk=true after=[DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20734,"loginStreak":1,"dailyClaims":{"Streak":20734,"Chart":20734},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}} | DevServerMode=OpenSea]` (GV)
- Cleared in Edit after play stopped:
  `cleared; ssAttrs=[] dev=0 HarborSafeZone=0, 52, 120 helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) rivalCarrier=false shipsFolder=false parts=306 ostime=1791490194`
- No Dev attribute was set while the session ran.

Render gate (Client, first chunk after `Game Started`)
- `renderSteppedPerSecond=34 clock=190148.98 gameTime=15.49 | toasts armed, run 1 | state armed | stamps armed name=Partydude896 uid=45671162 char=true DataState=Ready root=0, 8.63792896270752, 232 aboard=` (pass).
- In the same chunk, right after the Render snippet and before any DH op: the Toast log arm (verbatim), the State spy (verbatim) and my stamp listeners (test aids, below).
- Every later same-round Render run read 15, except one 35 (SP1's read round). The capture hold averaged 20.5 per second. Watchers counted frames inside each "within 1 s" window: 18 in 0.63 s, 19 in 0.51 s, 12 in 0.81 s, 10 in 0.71 s and 9 in 0.62 s. Nothing read 0, so no row is VOID. studio-front2.ps1 ran twice (see Notes 3).

Transports and test aids used (reported)
- DevHooks (Server): Mode, Respawn, GiveChest, SpawnRival (port, farstarboard), RaidMe (carry and plain), Steal, Cargo, RivalLetGo, ShieldEnd own, SinkOwn, GraceStart rival, GraceEnd rival.
- AgentControl.teleport: 12 times (all in the console list under SP10). No resetCharacter.
- Apron moves (Server datamodel): away in SP0; back and away in SP1b; back in SP7; away in SP8. Stopping play restored it: Edit reads 0, 52, 120.
- Client, verbatim: the Render snippet, the Toast log arm, the State spy, the StealView read, TurnTo (Rival_3 and Rival_5 after the rename, so the doc's Rival_2 and Rival_3), SP3's press arm, Face with own.CannonPort1.CannonSeat plus the force-hold with `FORCE = false`, the Steal hold (Rival_3; and Rival_6 in SP6's chunk), SP6's stand-in chunk, Cam on dummy, the camera restore, SP4's fx-clear line, the Fire snippet (Fire x3, LeaveCannon x2), Cargo_Drop:FireServer and Crew_Splash:FireServer.
- user_keyboard_input F x1 (SP2). user_mouse_input moveTo plus left click on `LocalPlayer.PlayerGui.ShipHud.SplashButton` x1 (SP4). The ClientUiQuery fallback was not needed.
- Test aids beyond the doc. Each is read-side or client-local; there is no Server instance write.
  - Client-local player attributes:
    - M5ToastTimes: `<index>@<os.clock>`;
    - M18StateTimes: Steal_State pushes with os.clock;
    - M18Watch1, 2, 4 and 5: one-shot watchers that wait for a press (StealSplashFx added to Terrain, or a UIS F) or a new RivalCarrier, then take the verbatim StealView read and the toast log at +0.5 to +0.7 s, counting RenderStepped;
    - M18Press3: a stamp line appended inside SP3's arm, after `r:FireServer()`.
    None of these matches the census patterns.
  - SP2's "0.5-1.5 s after the F press" Client `Crew_Splash:FireServer()` was sent by the pre-armed Client watcher at +0.81 s. It is the same transport on a timer, like SP3's armed press.
  - Server read-only watchers kept their logs in `_G` (M18W, M18W4, M18Probe; no Instance write). They polled DH("Steal") each frame to time-stamp splash.last changes.
  - Read-only Server queries: which RivalCarrier parts collide; rivalSpotBlocked's own GetPartBoundsInBox at the port spot.
  - Read-only Client ball watchers after each Fire: Projectiles, the `Impact` attribute and the position.

Rename table (from the SpawnRival replies)
| doc | actual | why |
|---|---|---|
| Rival_1 / -1001 | Rival_1 / -1001 | - |
| (none) | Rival_2 / -1002 at farstarboard | workaround after SP3's `refused blocked` |
| Rival_2 / -1002 | Rival_3 / -1003 | |
| (none) | Rival_4 / -1004 at farstarboard | workaround after SP5's `refused blocked` |
| Rival_3 / -1003 | Rival_5 / -1005 | |
| Rival_4 / -1004 (SP6, SP7) | Rival_6 / -1006 | |
| Rival_5 / -1005 (SP8, SP9) | Rival_7 / -1007 | |
- u1 = 7. u2 = 7 too: it is the same Gilded chest, let go back to slot 1 and grabbed again, so its uid is kept. u3 = 13 (the chest stolen from Rival_3, racked at slot 2).

======================================================================
SP0 - PASS
======================================================================
- Expected: arm the State spy (done in the gate chunk: `state armed`). Pier respawn, then apron away. `DH("GiveChest", "<name>", "Gilded", 1)` → `given`. SpawnRival (port) → `rival=Rival_1 key=-1001 …`.
- Actual (one Server chunk):
  ```
  name=Partydude896 uid=45671162 DataState=Ready clock=190160.14 gameTime=26.68
  Mode=mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1
  shipBefore berth=1 hull=-24.999998092651367, -2.9802322387695312e-08, 199.99951171875
  pier root=-2, 7.637939453125, 106
  Respawn=Ship_45671162 berth=3 (0.03s) hull=-25, 0, 110
  Mode(-25,110) before=inSafe=true
  apron=0, 52, 5000 Mode(-25,110) after=inSafe=false
  GiveChest=given
  SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false
  Cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":400,"typeId":"Gilded","slot":1}]}
  ```

======================================================================
SP1, marker, button and badge - MISS (HIGH): the Dummy read
======================================================================
- Client watcher armed first: `watch armed clock=190180.25 carrierNow=false pre=splash=false fill=1.00 ready=false key=false bound=false badge=false count= fillOn=false shield=1.00 chase=false uid=nil hints=[Ship_45671162=,Rival_1=]`.
- 'RaidMe carry': PASS.
  - Expected: `grabbed uid=<u1> type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15`.
  - Actual: `RaidMe carry=grabbed uid=7 type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.03s) ret=190191.52`.
- Within 1 s, the toasts contain 37: PASS. `toasts=37 times=37@190191.59` (+0.07 s).
- Within 1 s, the Steal read: PASS.
  - Expected: `own.cargo=0`, `own.shieldLeft` 295..300, `view.chase=<u1>`, `view.shieldLeft` 295..300, `view.protected=false`, `carrier.rig=R15 standing=true holding=true`.
  - Actual at +0.61 s: `"carrier":{"holding":true,"standing":true,"name":"RivalCarrier","rig":"R15"},"view":{"shieldLeft":299,"protected":false,"left":0,"chase":7},"own":{"protected":false,"cargo":0,…,"shieldLeft":299,"key":45671162}`, `"synth":[{"uid":7,"key":-1001,"model":true,"typeId":"Gilded","stolenFrom":45671162,"holder":"carried","since":0.6}]`.
  - The Steal_State push came at 190191.75 (+0.23 s): `[1791489713.4|false|0|7]`.
- Within 1 s, the census: PASS.
  - Expected: `attrs=0 playerAttrs=0 carrier=true`.
  - Actual at +0.61 s: `census=steal=1 point=2 attrs=0 playerAttrs=0 carrier=true`.
- Within 1 s, the StealView read: PASS.
  - Expected: `splash=true fill=1.00 key=true bound=true badge=true count= fillOn=true shield≥0.98 chase=true uid=<u1>`.
  - Actual (watcher, read at 190192.23, +0.71 s after the RaidMe reply; 18 RenderStepped frames in its 0.63 s window): `splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=1.00 chase=true uid=7 hints=[Rival_1=]`.
  - Render in the same round: `renderSteppedPerSecond=35 clock=190203.46`.
- 1 s after the carry, the Dummy read: MISS.
  - Expected: `parent=Workspace display=None health=AlwaysOff state=false anchored=<n>/<n> collide=0 touch=0`.
  - Actual at +1.01 s: `Dummy=parent=Workspace display=None health=AlwaysOff state=false anchored=16/16 collide=2 touch=0`.
  - Follow-up reads (read-only):
    - Server: `serverCollide=[UpperTorso,LowerTorso] canQuery=[] humState=FallingDown rigType=R15 clock=190211.98`;
    - Client: `clientCollide=[UpperTorso,LowerTorso]`.
  - StealService.buildCarrier sets CanCollide false on every part before parenting. The two R15 torso parts are CanCollide=true about 20 s later, and the Humanoid's state reads FallingDown even though EvaluateStateMachine=false. The engine re-enables the torso collision.
  - Consequences seen in this session:
    - the dummy has two collidable (anchored) parts;
    - CanQuery=false does not hide a CanCollide part from spatial queries, so rivalSpotBlocked finds them (SP3 and SP5).
- Cam on dummy, capture, camera restore: PASS (judged by the Game Master and the ui-designer; my read below).
  - Method, as briefed (the U2 attempt-4 method):
    - a background shell ran studio-front2.ps1, waited 4 s, then ran capture-studio.ps1;
    - at the same time, one Client chunk applied Cam on dummy's writes verbatim and re-applied them every RenderStepped for 12.5 s.
  - Shell: `start 15:57:33.33 | front2 108608 wasIconic=False nowIconic=False foreground=True | capture start 15:57:40.22 | saved gamemaster/reports/cycle-018/c18-chase-marker.png (1652x1153, PrintWindow) | capture end 15:57:41.69`.
  - Client (the render gate for the capture; it counted across the hold, which contains the capture): `cam on dummy (held 12.5 s) renderSteppedPerSecond=20.5 camType=Scriptable chase=true uid=7 adornee=Workspace.Loot.ChestGilded.Base localClock=15:57:46`.
  - Camera restore (verbatim): `camType=Custom clock=190263.25`.
  - Capture path: gamemaster/reports/cycle-018/c18-chase-marker.png (1652x1153). What it shows (viewed with Read):
    - the camera is about 10 studs off the dummy, on Rival_1's deck;
    - the black R15 RivalCarrier stands with its back to the camera, holding the Gilded chest (brown with gold bands) at chest height;
    - just above and left of the chest floats the ChaseMarker: a round gold disc with a dark outline and a red toolbox 🧰 glyph, against the sea;
    - there is no name tag and no health bar above the dummy, the chest or the disc. The only name on screen is Studio's play-test panel "Partydude896" (top right, CoreGui);
    - the HUD shows DoubloonLabel 100, ShieldBadge (shield glyph, gold ShieldFill bar), SplashButton ("Splash" with the wave glyph and an "F" KeyLabel) at the right edge, and the Roblox top-left menu buttons. A cannon is in the foreground and the mast on the right.
  - This matches "the gold 🧰 disc above the chest and no name".

======================================================================
SP1b, the guards - PASS
======================================================================
- Teleport to own-local (-5.5, 8, -5), wait 2 s: `goal=-30.406320571899414, 8.094057083129883, 105.0495376586914 local=-5.52,8.64,-4.99 aboard=Ship_45671162 AtCannon=nil clock=190265.39`.
- Face `own.CannonPort1.CannonSeat`, then the force-hold, in one chunk with the Render snippet.
  - Expected: AtCannon=true.
  - Actual: `renderSteppedPerSecond=15 | faced | was=true | holdEnd=190275.82 | AtCannon=true @+0.5`.
- Render 15, so studio-front2.ps1 was run once (Notes 3), then the read was repeated.
  - Expected: the StealView read shows `splash=false bound=false chase=true`.
  - Actual: `renderSteppedPerSecond=15 clock=190293.47 AtCannon=true | splash=false fill=1.00 ready=false key=true bound=false badge=true count= fillOn=true shield=0.66 chase=true uid=7 hints=[Rival_1=]`.
- Client `Crew_Splash:FireServer()`.
  - Expected: `splash.last="refused character"`.
  - Actual: `sent clock=190303.69 AtCannon=true`, then Server `clock=190303.78 splash.last="refused character" readyIn=3.5 view.chase=7 AtCannon=true`.
- LeaveCannon.
  - Expected: within 1 s, `splash=true bound=true`.
  - Actual: `renderSteppedPerSecond=15 | LeaveCannon sent=190317.34 | read @+0.81 frames=12 splashVisibleAt=+0.13 AtCannon=false | splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=0.58 chase=true uid=7 hints=[Rival_1=]`.
- Apron back; wait 4 s: `apron back=0, 52, 120 at 190325.19 | Mode(root)=inSafe=true | waited 4.01 s -> clock=190329.20`.
- Client FireServer.
  - Expected: `splash.last="refused zone"`.
  - Actual: `sent clock=190336.59`, then Server `clock=190336.99 splash.last="refused zone" readyIn=3.2 view.chase=7`.
  - This press came 32.9 s after the "refused character" press, past its 3.5 s server charge.
- Apron away: `apron away=0, 52, 5000 Mode(-25,110)=inSafe=false`.
- SP1b's last press: 190336.59.

======================================================================
SP2, a miss and the cooldown - PASS
======================================================================
- Timing rules met:
  - the F press at 190397.04 came +60.45 s after SP1b's last press (≥ 4 s);
  - it came +205.5 s after SP1's RaidMe; `synth[1].since` read 205.5 at the press (≥ 4).
- Teleport to own-local (0, 8, 6), wait 2 s: `teleport goal=-24.978797912597656, 7.949764251708984, 116.06612396240234 local=-0.01,8.62,6.02 aboard=Ship_45671162 | watcher armed 190378.15 baseline last="refused zone" readyIn=0 chase=7 synthSince=186.6`.
- Render (same round as the press): `renderSteppedPerSecond=15 clock=190393.90 | client watch armed | pre: splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=0.33 chase=true uid=7 hints=[Rival_1=]`.
- Press F (user_keyboard_input keyPress F) → `Success`. The press registered at 190397.04 (StealSplashFx added).
- Within 1 s: PASS.
  - Expected: `splash.last="refused range"`, `splash.readyIn` 2.5..3.5, the StealView read shows `fill<0.50`, `view.chase=<u1>`, and no 38.
  - Server watcher: `190397.08 last="refused range" readyIn=3.5 chase=7 since=205.5` (+0.04 s), then `190397.58 (+0.5 read) last="refused range" readyIn=3 chase=7`.
  - Client watcher: `press=190397.04 via fxAdded | read @+0.51 frames=19 splash=true fill=0.10 ready=false key=true bound=true badge=true count= fillOn=true shield=0.31 chase=true uid=7 hints=[Rival_1=] | … | toasts=37 times=37@190191.59` (no 38).
- 0.5-1.5 s after the F press, Client FireServer: PASS.
  - Expected: `splash.last="refused cooldown"`, and `readyIn` is not above the previous read.
  - Actual: the watcher's FireServer went at +0.81 s. Server: `190397.87 last="refused cooldown" readyIn=2.8 chase=7 since=206.3` (2.8 ≤ 3.0, the previous read).
- Wait 4.5 s: PASS.
  - Expected: `fill=1.00`.
  - Actual at +22.03 s (MCP turnaround): `renderSteppedPerSecond=15 clock=190419.07 (press +22.03) | splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=0.24 chase=true uid=7 hints=[Rival_1=]`.

======================================================================
SP3, immunity - MISS (HIGH): SpawnRival (port) refused blocked; the rest PASS on the workaround path
======================================================================
- RivalLetGo: PASS.
  - Expected: `DH("RivalLetGo", "<name>")` → `back slot=1`.
  - Actual: `RivalLetGo=back slot=1 at 190429.12`.
  - Expected: the toasts contain 38. Actual: `toasts=37,38 times=37@190191.59,38@190429.29` (+0.17 s).
  - Expected: `own.cargo=1`, `view.chase=0`, `carrier.holding=false`.
    - Actual at +0.62 s: `own.cargo=1 view.chase=0 carrier.holding=false carrier={"rig":"R15","name":"RivalCarrier","holding":false,"standing":true} rack=[{"personal":false,"typeId":"Gilded","slot":1}] synth=[]`.
  - Expected: the StealView read shows `splash=false chase=false bound=false`.
    - Actual: `renderSteppedPerSecond=15 clock=190439.17 | splash=false fill=1.00 ready=false key=true bound=false badge=true count= fillOn=true shield=0.17 chase=false uid=nil hints=[Rival_1=]`.
- ShieldEnd own: PASS.
  - Expected: `DH("ShieldEnd", "<name>", "own")` → `shield=0`.
  - Actual: `ShieldEnd own=shield=0`.
- SpawnRival (port): MISS.
  - Expected: `rival=Rival_2 key=-1002 …`; then the Steal read has no `carrier` key, and the census reads `carrier=false`.
  - Actual:
    ```
    SpawnRival=refused blocked
    Steal carrierKey=true own.shieldLeft=0 rival=Rival_1
    census=steal=2 point=2 attrs=0 playerAttrs=0 carrier=true
    ```
  - My chunk then went on to teleport to Rival_1's carrier stand point: `rivalLocal=-3.99,8.64,-4.02 aboard="" clock=190452.32`. That was harmless; the next chunk moved me back aboard.
  - Cause (read-only rivalSpotBlocked query at the port spot): `pivot=-64.9998779296875, 0, 110.00094604492188 hits=[Workspace.RivalCarrier.UpperTorso(CanCollide=true,CanQuery=false,safe=false); Workspace.RivalCarrier.LowerTorso(CanCollide=true,CanQuery=false,safe=false)]`.
  - The empty-handed carrier stays on Rival_1 ("until its rival goes"). Its two collidable torso parts sit inside the new rival's clearance box. rivalSpotBlocked excludes Ships, Loot, Terrain and player characters, not the Workspace-level RivalCarrier. The check runs before the old rival despawns.
  - The doc has no re-run rule for this case.
- Workaround path (test method, reported):
  - teleport back aboard own-local (0, 8, 6);
  - `SpawnRival(farstarboard)`, which despawns Rival_1 and so drops its carrier;
  - then SpawnRival (port) again.
  ```
  back aboard own local=-0.00,8.64,5.99 aboard="Ship_45671162"
  WORKAROUND SpawnRival(farstarboard)=rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false carrierAfter=false
  SpawnRival(port)=rival=Rival_3 key=-1003 tier=0 cargo=2 value=550 inSafe=false
  Steal carrierKey=false rival=Rival_3 key=-1003 own.cargo=1 own.shieldLeft=0
  census=steal=2 point=2 attrs=0 playerAttrs=0 carrier=false
  ```
  - On this path, the no-carrier line holds: the Steal read has no `carrier` key, and the census reads `carrier=false`. Rename from here on: the doc's Rival_2 / -1002 is Rival_3 / -1003.
- Teleport to Rival_3's carrier stand point: `carrier stand point (Rival_3) goal=-68.99881744384766, 8, 106.00220489501953 rivalLocal=-4.00,8.64,-4.00 clock=190533.71`.
- TurnTo (Rival_3) and the press arm, one Client chunk: PASS.
  - Expected: dist 5.5..6.5, dot ≥ 0.99; the arm → `armed`.
  - Actual: `TurnTo(Rival_3) dist=5.9 dot=1.00 | armed clock=190544.53`.
- 'RaidMe carry': PASS.
  - Expected: `grabbed uid=<u2> … carrier=RivalCarrier`.
  - Actual: `RaidMe carry=grabbed uid=7 type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.01s) ret=190552.28`.
- Within 1 s: PASS.
  - Expected: `splash.last="refused immune"`.
  - Actual: `splash.last="refused immune" at +0.05 synthSince@change=0 readyIn=3.5`.
  - The armed press went at 190552.32 (`M18Press3=190552.32 carrier=true`). The VOID clause did not apply, so no re-run.

======================================================================
SP4, the splash - PASS (on the workaround path, Rival_3 = the doc's Rival_2)
======================================================================
- Timing: the click came at 190602.71, +50.39 s after SP3's press (≥ 4.5 s).
- TurnTo (Rival_3) with Render, then the StealView read: PASS.
  - Expected: `ready=true`.
  - Actual: `renderSteppedPerSecond=15 clock=190570.03 | press3=190552.32 carrier=true | TurnTo(Rival_3) dist=6.0 dot=1.00 | splash=true fill=1.00 ready=true key=true bound=true badge=true count= fillOn=true shield=0.94 chase=true uid=7 hints=[Rival_3=]`.
- Push read A: `me=-68.84,8.71,106.00 v=0.03 hp=100 dummy=-68.989,8.178,112.103 dhp=100` (clock 190582.30).
- fx cleared, with Render: PASS.
  - Expected: `fx cleared`.
  - Actual: `renderSteppedPerSecond=15 clock=190598.23 | fx cleared | fxNow=false | watch armed`.
- SplashButton click: user_mouse_input moveTo `LocalPlayer.PlayerGui.ShipHud.SplashButton`, then mouseButtonClick left → `Success`. The press registered at 190602.71.
- Within 1 s: PASS.
  - Expected: `splash.last="splashed uid=<u2> result=back slot=1"`, `own.cargo=1`, `view.chase=0`, `carrier.holding=false`.
    - Server watcher: `190602.77 last="splashed uid=7 result=back slot=1" own.cargo=1 view.chase=7 carrier.holding=false rack=[{"personal":false,"typeId":"Gilded","slot":1}]` (+0.06 s), then `190603.38 (+0.60) … own.cargo=1 view.chase=0 carrier.holding=false synth=[]`.
    - The push `[1791490074.1|false|0|0]` came at 190602.96 (+0.25 s).
  - Expected: after the last 37, the toasts contain 38.
    - Actual: `toasts=37,38,37,38 times=…,37@190552.32,38@190602.79`.
  - Expected: the StealView read shows `splash=false chase=false bound=false badge=true fillOn=true`.
    - Actual (watcher, read @+0.71, frames=10): `splash=false fill=0.05 ready=false key=true bound=false badge=true count= fillOn=true shield=0.83 chase=false uid=nil hints=[Rival_3=]`.
  - Expected: the StealSplashFx Burst check → `true`.
    - Actual: `fxBurst=true`.
- Push read B: PASS.
  - Expected: `dummy` equal to A's to 3 decimals, `dhp=100`, `me` within 0.5 studs of A, `v<0.5`, `hp=100`.
  - Actual (clock 190613.28): `me=-68.88,8.66,105.94 v=0.04 hp=100 dummy=-68.989,8.178,112.103 dhp=100`. The dummy is identical to A, and me moved 0.09 studs.

======================================================================
SP5, the robbed robber - MISS (HIGH): SpawnRival (port) refused blocked again; the rest PASS on the workaround path
======================================================================
- Teleport to Rival_3's stand point (3, 8, -13): `rivalLocal=2.99,8.64,-13.00 onRival=true rival=Rival_3 rival.prompt=true rival.cargo=2 rival.shieldLeft=0 own.cargo=1 own.shieldLeft=210 clock=190641.46`.
- Steal hold (Rival_3), with Render in the same chunk: PASS.
  - Expected: `cargo.carrying.stolenFrom=-1002`, here -1003.
  - Actual: `renderSteppedPerSecond=15 | hold enabled=true holdEnd=190653.97 | Carrying=true | toasts=…,41 times=…,41@190653.71`, then Server `last="grabbed uid=13" carrying={"uid":13,"typeId":"Gilded","stolenFrom":-1003,"percent":100,"since":7.3}`.
- Teleport to own-local (0, 8, 6), wait 2 s: `own-local=0.02,8.64,6.01 aboard="Ship_45671162" Carrying=true`.
- Client Cargo_Drop: PASS.
  - Expected: `own.cargo=2`.
  - Actual: `Cargo_Drop sent=190672.04 Carrying=false firstFalse=+0.05`, then Server `own.cargo=2 rack=[{"personal":false,"typeId":"Gilded","slot":1},{"personal":false,"typeId":"Gilded","stolenFrom":-1003,"slot":2}]`.
- ShieldEnd own: `ShieldEnd own=shield=0`.
- SpawnRival (port): MISS.
  - Expected: `rival=Rival_3 key=-1003 …`, here Rival_4 / -1004.
  - Actual:
    ```
    SpawnRival(port)=refused blocked clock=190703.19 carrierPresent=true
    blockers=[Workspace.RivalCarrier.UpperTorso,Workspace.RivalCarrier.LowerTorso]
    ```
  - Same cause as SP3. The empty-handed carrier from SP3/SP4 still stands on Rival_3 at the port spot.
- Workaround path, same as SP3:
  ```
  WORKAROUND SpawnRival(farstarboard)=rival=Rival_4 key=-1004 tier=0 cargo=2 value=550 inSafe=false carrierAfter=false
  SpawnRival(port) again=rival=Rival_5 key=-1005 tier=0 cargo=2 value=550 inSafe=false
  rival=Rival_5 key=-1005 carrierKey=false own.cargo=2 own.shieldLeft=0 clock=190703.26
  ```
  Rename: the doc's Rival_3 / -1003 is Rival_5 / -1005.
- 'RaidMe carry': PASS.
  - Expected: `grabbed uid=<u3> type=Gilded slot=2 … carrier=RivalCarrier`.
  - Actual: `RaidMe carry=grabbed uid=13 type=Gilded slot=2 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.03s) ret=190710.88`.
- Within 1 s: PASS.
  - Expected: the toasts contain 37. Actual: `37@190710.91` (+0.03 s).
  - Expected: `cargo.synth[1].stolenFrom=-1002`, here -1003.
    - Actual at +0.61 s: `synth=[{"uid":13,"key":-1005,"model":true,"typeId":"Gilded","holder":"carried","stolenFrom":-1003,"since":0.6}]`.
  - Expected: `view.chase=0`, `view.shieldLeft` 295..300.
    - Actual at +0.61 s: `view={"shieldLeft":299,"protected":false,"left":0,"chase":0}`.
  - Expected: the StealView read shows `splash=false chase=false badge=true`.
    - Actual (watcher, read @+0.62 after the new carrier appeared, frames=9): `splash=false fill=0.05 ready=false key=true bound=false badge=true count= fillOn=true shield=1.00 chase=false uid=nil hints=[Rival_5=]`.
    - Render in the same round: `renderSteppedPerSecond=15 clock=190716.87`.
- Teleport to Rival_5's carrier stand point: `rivalLocal=-4.01,8.64,-4.01 clock=190731.45`.
- TurnTo (Rival_5), wait 4.5 s, then Client FireServer: PASS.
  - Expected: `splash.last="refused none"`.
  - Actual: `TurnTo(Rival_5) dist=6.0 dot=1.00 at 190734.35 | FireServer sent=190738.85 (+4.50)`, then Server `splash.last="refused none" readyIn=0 view.chase=0 synth=[{"uid":13,"key":-1005,…,"stolenFrom":-1003,"since":33.9}]`.

======================================================================
SP6, the travel floor - PASS (Rival_6 = the doc's Rival_4)
======================================================================
- SpawnRival (farstarboard): PASS.
  - Expected: `rival=Rival_4 key=-1004 tier=0 cargo=2 value=550 inSafe=false`, here Rival_6 / -1006.
  - Actual: `SpawnRival(farstarboard)=rival=Rival_6 key=-1006 tier=0 cargo=2 value=550 inSafe=false | carrierAfter=false synthAfter=[]`.
- Teleport to Rival_6's stand point, wait 2 s: `rivalLocal=3.00,8.64,-13.00 onRival=true rival.prompt=true own.cargo=1 ownShipId=Ship_45671162 rivalHull=94.99898529052734, -2.98e-08, 109.99563598632812 ownHull=-25.000587463378906, -2.98e-08, 109.99791717529297`.
- One Client chunk: Render, then the Steal hold (Rival_6) without its return, then the stand-in (both verbatim): PASS.
  - Expected: `carrying=true`, `aboard` equal to your ship's ShipId (not ""), and `t<2.0`.
  - Actual: `renderSteppedPerSecond=15 | carrying=true aboard=Ship_45671162 t=1.6 | enabled=true holdEndClock=190779.29 dropSent=true`. The grab toast was 41@190779.00.
  - The Cargo_Drop was sent aboard your own deck at t 1.3 and refused by the floor. The row is not VOID.
- The Steal read: PASS.
  - Expected: `cargo.carrying.stolenFrom=-1004` (here -1006), `own.cargo=1`.
  - Actual: `carrying={"uid":19,"typeId":"Gilded","stolenFrom":-1006,"percent":100,"since":10.4} own.cargo=1 rack=[{"personal":false,"typeId":"Gilded","slot":1}] aboard="Ship_45671162" ownLocal=-0.01,8.64,6.00 last="grabbed uid=19"`.
- The stow: PASS.
  - Expected: with `since ≥ 4` and the aboard check matching, Cargo_Drop → within 1 s `Carrying=false`, `own.cargo=2`, and a rack row with `stolenFrom=-1004` (here -1006).
  - Actual:
    - Client: `aboard reads="Ship_45671162"@+0.0 | Cargo_Drop sent=190799.50 | Carrying=false firstFalse=+0.07`. `since` was 20.5 at the drop (grab 190779.00).
    - Server at 190801.42 (+1.92 s; MCP turnaround, the drop itself is synchronous): `Carrying=false own.cargo=2 rack=[{"personal":false,"typeId":"Gilded","slot":1},{"personal":false,"typeId":"Gilded","stolenFrom":-1006,"slot":2}] carrying=[]`.

======================================================================
SP7, the sink and grace arming - PASS
======================================================================
- Apron back: `apron back=0, 52, 120`.
- 'SinkOwn': PASS.
  - Expected: `sinking=true`.
  - Actual: `SinkOwn=sinking=true at 190817.90`.
- Within 20 s: PASS.
  - Expected: `own.sinking=false`, `own.cargo=1`, and `cargo.rack` is exactly one row, `slot=1 typeId=Gilded` with no `stolenFrom`.
  - Actual:
    - `@+16.16 own.sinking=false own.cargo=1 rack=[{"personal":false,"typeId":"Gilded","slot":1}] floatingFor={"-1003":1} graceArmed=true own.graceLeft=0`;
    - `@+16.68 … berth=3 hull=-25.0000057220459, 0, 110.0000228881836 inSafe=true`;
    - `root=-25.129257202148438, 8.64493179321289, 114.9781494140625 aboard=Ship_45671162`.
- `cargo.floatingFor` has no "-1004" key (here "-1006"): PASS.
  - Its only key, "-1003", is chest uid 13 (first victim Rival_3, the doc's -1002). Rival_5's carrier held it, and it was let go into the water when SP6's farstarboard spawn despawned Rival_5. SP6's `synthAfter=[]` shows the release. That is the doc's own flow (the doc's Rival_3 goes at SP6 too), and the expected line names only -1004.
- The toasts contain 22: PASS. `toasts=…,13,14,22 times=…,13@190817.97,14@190834.03,22@190834.03` (13 ShipSinking, 14 ShipBack, 22 CargoSaved).
- `graceArmed=true`; `own.graceLeft=0`: PASS (above).

======================================================================
SP8, the grace starts outside and ends at your cannon - PASS (Rival_7 = the doc's Rival_5)
======================================================================
- Apron away: PASS.
  - Expected: within 0.5 s, `graceArmed=false` and `own.graceLeft` 55..60.
  - Actual: `apron away at 190854.15 | graceArmed=false own.graceLeft=59 at +0.06`.
- RaidMe: PASS.
  - Expected: `DH("RaidMe", "<name>")` → `refused protected`.
  - Actual: `RaidMe=refused protected`. The rival was Rival_6.
- SpawnRival (port): PASS.
  - Expected: `rival=Rival_5 key=-1005 …`, here Rival_7 / -1007.
  - Actual: `SpawnRival(port)=rival=Rival_7 key=-1007 tier=0 cargo=2 value=550 inSafe=false`, then `rival=Rival_7 key=-1007 rival.hull=100 own.graceLeft=59 pvp=""`. No carrier stood then, and the spot was clear.
- Teleport to own-local (-5.5, 8, -5): `ownLocal=-5.50,8.64,-5.01 aboard="Ship_45671162" AtCannon=false clock=190875.50`.
- Render, Face and force-hold, one chunk: PASS.
  - Expected: AtCannon=true.
  - Actual: `renderSteppedPerSecond=15 | faced | was=true holdEnd=190879.28 | AtCannon=true ownLocal=-5.50,7.71,-9.00`.
- Wait 1.5 s, then Fire 1: `Fire1 sent=190880.78 | ball=Cannonball impact=Hull pos=-56.0345458984375, 5.347137451171875, 101.04650115966797`. The first shot reached, so no AimDown was needed.
- After the hit: PASS.
  - Expected: `pvp=allowed`, `rival.hull=80`, `own.graceLeft=0`.
  - Actual: `clock=190888.52 pvp="allowed" rival=Rival_7 rival.hull=80 own.graceLeft=0 rival.graceLeft=0 rival.prompt=true AtCannon=true`.
  - The grace had about 32 s left at the shot, so the 0 is the shot ending it.

======================================================================
SP9, a graced target - PASS
======================================================================
- 'GraceStart rival': PASS.
  - Expected: `graceLeft=60`, and within 0.5 s, `rival.prompt=false`.
  - Actual: `GraceStart rival=graceLeft=60 at 190897.25 | prompt=false first at +0.01 | @+0.52 rival.prompt=false rival.graceLeft=59 pvp="allowed"`.
- Fire 2 (27.37 s after fire 1): PASS.
  - Expected: `pvp=refused grace`, `rival.hull=80`, and no 45.
  - Actual: `Fire sent=190908.15 | ball=Cannonball impact=World pos=-56.00163269042969, 4.887009620666504, 100.9502182006836` (the same point fire 1 hit; a refused hit parks as World). Server: `clock=190913.93 pvp="refused grace" rival.hull=80 rival.graceLeft=43 rival.prompt=false own.graceLeft=0`. Toasts: `37,38,37,38,41,37,41,13,14,22` (no 45).
- 'GraceEnd rival': PASS.
  - Expected: `graceLeft=0`, and within 0.5 s, `rival.prompt=true`.
  - Actual: `GraceEnd rival=graceLeft=0 at 190921.20 | prompt=true first at +0.01 | @+0.51 rival.prompt=true rival.graceLeft=0`.
- Fire 3 (23.10 s after fire 2): PASS.
  - Expected: `pvp=allowed`, `rival.hull=60`.
  - Actual: `Fire sent=190931.25 | ball=Cannonball impact=Hull pos=-56.06719970703125, 5.014904975891113, 100.968017578125`. Server: `clock=190936.86 pvp="allowed" rival.hull=60 rival.graceLeft=0 rival.prompt=true own.graceLeft=0`.
- LeaveCannon: `LeaveCannon sent=190943.08 | @+1.0 AtCannon=false`.
- Fire spacing: 27.37 s and 23.10 s (≥ 3.5 s each).

======================================================================
SP10 - PASS
======================================================================
- The console shows no error: PASS. get_console_output (whole, end of the session) has no error and no game warning. The one Assistant camera-reset line is known; it comes from SP1's Cam on dummy hold chunk.
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.1 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [Roblox][sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Actions.ExecuteLuauActions] The execute_luau changed camera type. Resetting from Enum.CameraType.Scriptable back to Enum.CameraType.Custom
  [AgentControl] teleport Partydude896 -> -30.406320571899414, 11.094057083129883, 105.0495376586914 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -24.978797912597656, 10.949764251708984, 116.06612396240234 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -69.13575744628906, 10.931295394897461, 106.00166320800781 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -25.114704132080078, 10.971875190734863, 116.03619384765625 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -68.99881744384766, 11, 106.00220489501953 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.912071228027344, 11.050939559936523, 97.05427551269531 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -24.931777954101562, 11.043118476867676, 115.94052124023438 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -69.10160827636719, 10.968218803405762, 106.04369354248047 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> 97.99900817871094, 11, 96.99559020996094 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -30.606327056884766, 10.95193099975586, 105.04166412353516 (fallback; the path to here was NOT tested)
  ```
  - The ChartController "Infinite yield … ChartBeacon" warning (LOW #56) did not appear.
  - The "refused blocked" replies print nothing to the console; they are DevHooks return strings.
- The census reads `attrs=0 playerAttrs=0`: PASS. `steal=1 point=2 attrs=0 playerAttrs=0 carrier=false clock=190953.56`.
- The M18State log: PASS.
  - Expected: no entry equals the one before it, and the log holds an entry ending `|<u1>]` and a later entry ending `|0]`.
  - Actual: `[1791489713.371|false|0|7][1791489713.371|false|0|0][0.000|false|0|0][1791490074.125|false|0|7][1791490074.125|false|0|0][0.000|false|0|0][1791490232.734|false|0|0]`.
  - No two adjacent entries are equal. Entry 1 ends `|7]` (u1 = 7) and entry 2 ends `|0]`.
  - The spy was armed after the join push, so the join's first state is not in the log.

======================================================================
END OF SESSION / FINAL EDIT STATE
======================================================================
- start_stop_play false → `Game Stopped`. get_studio_state, before anything else → `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Edit read after the clear: `cleared; ssAttrs=[] dev=0 HarborSafeZone=0, 52, 120 helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) rivalCarrier=false shipsFolder=false parts=306 ostime=1791490194`.
  - ServerStorage has no Dev* attribute (none at all).
  - HarborSafeZone is at (0, 52, 120).
  - The helpers are still installed: GameStateBridge (10061 bytes) and AgentControl (5242 bytes).
  - There is no RivalCarrier and no Ships folder in Edit. Workspace parts: 306, Terrain excluded.

======================================================================
TALLY
======================================================================
SP 9/12 (12 rows: SP0, SP1, SP1b, SP2-SP10).
- PASS (9): SP0, SP1b, SP2, SP4, SP6, SP7, SP8, SP9, SP10. SP4 and SP6-SP9 ran on the workaround path, with the rivals renamed.
- MISS (3, one finding): SP1, SP3, SP5.
- VOID: none.
- Lines inside the MISS rows that passed:
  - SP1: everything except the Dummy read (the grab, 37, the Steal read, the census, the StealView read, the capture);
  - SP3: everything after the workaround (RivalLetGo, 38, ShieldEnd, TurnTo, the arm, the grab, `refused immune` at +0.05 s);
  - SP5: everything except the SpawnRival line.

MISS list
1. HIGH (luau-scripter), SP1 Dummy read: `collide=2`, expected `collide=0`.
   - The R15 RivalCarrier's UpperTorso and LowerTorso are CanCollide=true about 1 s after RaidMe carry. StealService.buildCarrier sets CanCollide false on every part, and EvaluateStateMachine=false did not stop the engine from turning the torso collision back on. The Humanoid also reads FallingDown.
   - Effect 1: the dummy has two anchored collidable parts, which the design rules out ("can never push an avatar" relies on no collision).
   - Effect 2: CanQuery=false does not apply to a CanCollide part. So StealService.rivalSpotBlocked, which excludes Ships, Loot, Terrain and characters but not the Workspace-level RivalCarrier, sees the torsos and refuses a SpawnRival whose clearance box covers a standing carrier.
2. HIGH (luau-scripter), SP3: `SpawnRival (port)` → `refused blocked`, expected `rival=Rival_2 key=-1002 …`. Blockers: `Workspace.RivalCarrier.UpperTorso`, `Workspace.RivalCarrier.LowerTorso`. Same root cause as 1.
3. HIGH (luau-scripter), SP5: `SpawnRival (port)` → `refused blocked`, expected `rival=Rival_3 key=-1003 …` (Rival_4 / -1004 after the rename). Same blockers, same root cause as 1.
- Options for the luau-scripter. Not tried, and no game change was made:
  - keep the carrier's torsos non-colliding, for example a CollisionGroup that collides with nothing, or a re-assert after parenting;
  - and/or add the RivalCarrier to rivalSpotBlocked's exclude list;
  - and/or drop the carrier before the block check in devSpawnRival.
- A re-run of SP3 and SP5's SpawnRival lines (no workaround) is needed after the fix. Studio-only code (DevHooks / RivalCarrier) is involved; no live-server path is affected.

Workaround path (test-method deviation, for the Game Master to accept or discount)
- At each `refused blocked` (SP3, SP5), I teleported aboard my own ship and ran `SpawnRival (farstarboard)`. It despawns the current rival, which drops its RivalCarrier; then I ran `SpawnRival (port)` again.
- Both use doc-defined DevHooks ops only. No script, instance or game state was changed beyond what these ops do.
- Each workaround spends one rival number, so every later rival and key is shifted (rename table).

Test-environment notes (no game finding)
1. Camera: Studio's Assistant reset the camera once (the hold chunk), as known. Holding Cam on dummy's writes every frame inside one chunk while the background capture ran gave a correct dummy view on the first try.
2. The capture-studio.ps1 minimized-window guard was not triggered. front2 reported `wasIconic=False` both times.
3. RenderStepped read 15 in nearly every same-round Render run after the gate (34) and SP1's read round (35). studio-front2.ps1 ran twice:
   - inside the capture command: `front2 108608 wasIconic=False nowIconic=False foreground=True`;
   - once after SP1b's first 15 (15:58:25): `front2 108608 wasIconic=False nowIconic=False foreground=True`.
   The next read was still 15. The window was neither minimized nor reported in the background, so this looks like Studio's unfocused frame throttle (Aiden may be using the PC). Every hold, read, click, key and capture had RenderStepped above 0 in its round, so nothing is VOID.
4. SP2's `fill=1.00` read came +22 s after the press, and SP6's `own.cargo=2` Server read came +1.9 s after the drop; both are MCP turnaround. Every "within 1 s" line was timed by in-session watchers (os.clock) armed before the action.
5. UserInputService.InputBegan did not report the injected F before StealSplashFx appeared. The watcher keyed on the fx (press() creates it) and worked.
6. SP7's floatingFor holds "-1003" (chest uid 13, let go when Rival_5 and its carrier despawned at SP6's spawn). That is consistent with the doc's flow; it is mentioned only so a later read is not mistaken for a leak.
7. No application was launched, and no window was typed into or clicked except through the Studio MCP tools. The only shell actions were studio-front2.ps1 and capture-studio.ps1.
