=== GAME MASTER SESSION CM (cycle 19, Build Order "M5d1 Crew core (cycle 19)" step 6, batch 2 of 2) ===
2026-10-10, about 05:55-06:08 UTC (os.time 1791611724-1791612509, about 13 min). Studio d88416d3-2b7a-4711-bc30-418385938fed (HOLD FAST, placeId 111785691949117, Team Create). Build: mirror 19a (3de83d6).
One local Play session (start_stop_play). No Team Test, no save, no publish, no script edit. In Edit, nothing was created or destroyed; only DevServerMode and DevSeedJson were set and cleared.

RESULT: CM 13/13 PASS (CM0, CM1, CM2, CM3, CM4, CM5, CM5b, CM6, CM7, CM8, CM9, CM9b, CM10). No MISS, no VOID.

Setup
- list_roblox_studios: `HOLD FAST (placeId: 111785691949117)`, id d88416d3-2b7a-4711-bc30-418385938fed. get_studio_state before anything: `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Player: Partydude896, UserId 45671162 (read on the Server). Memory store (`PlayerData: mode Memory`).
- `<today>` = 20736, computed in the same call as each GV: the Edit setup call (201) and CM9b's Rejoin chunk (247).
- Timing: os.clock, shared by the Server and the Client in local Play.
- Chunks: every execute_luau call is saved as one file per call, `chunks/201-cm-setup.luau` to `chunks/251-cm-clear-final.luau` (51 files). The Crew hold files (212, 219, 226, 237) are the Term verbatim with SHIP and PATH set.
  - One file comment is inexact: chunk 227's comment says the watcher samples Speed "every 0.25 s"; its code samples every 0.05 s. The file is what ran.

Dev attributes
- Set in Edit before start_stop_play (chunk 201). The before read: `before ss=[] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) zone=0, 52, 120 teams=0`.
- Set: `today=20736 ostime=1791611724 jsonOk=true attrs=2 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20736,"loginStreak":1,"dailyClaims":{"Streak":20736,"Chart":20736},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":0}}; DevServerMode=OpenSea]` (GV).
- Nothing was set while the session ran.
- Cleared in Edit after play stopped (chunk 251): `cleared=[DevSeedJson,DevServerMode]`.

Transports used (reported)
- DevHooks ops:
  - reads: Mode (also `Mode x z`, 2x in CM5b), Crew, CrewProbe, Session, Steal, CrewBankLast;
  - Respawn (CM0), SpawnRival (port) 2x, CrewJoinRival 8x, CrewLeave 2x, CrewLockEnd 3x, CrewBank 3x, Handoff begin and end, GraceStart rival, Rejoin with GV.
- AgentControl.teleport, 8x. Each printed `[AgentControl] teleport Partydude896 -> … (fallback; the path to here was NOT tested)`:
  - CM0: pier deck;
  - CM3: HarborSpawn;
  - CM4: rival hatch stand point;
  - CM5b: rival CannonStarboard1 stand point;
  - CM6: rival helm stand point;
  - CM8: rival CannonPort1 stand point;
  - CM9: pier deck, then Rival_2's stand point (3, 8, -13).
  - No resetCharacter, moveTo or setWalkSpeed.
- Apron moves (Server datamodel only), each followed by a 0.2 s settle (test aid):
  - CM1: away, then back;
  - CM5b: east `CFrame.new(255, 52, 110)`, then back;
  - CM8: away, then back;
  - CM9: away (SpawnRival), back (join), away (Steal hold), back (join and bank).
  - Stopping play discarded them. Edit reads 0, 52, 120.
- Client:
  - the Render snippet (verbatim body, in a do-block);
  - the Toast log arm and the Toast read (cycle 16, verbatim) and the State spy (cycle 18, verbatim);
  - the Crew HUD read (verbatim) 4x;
  - the Crew hold (verbatim) 4x;
  - the Fire snippet: AimDown 1x, Fire 1x, LeaveCannon 2x;
  - the Steal hold 1x. Its body is verbatim except one change: its early `return "no prompt"` became an if/else inside a do-block, so it shares one round with the Render snippet.
- user_mouse_input: 1 left click on the instance path `LocalPlayer.PlayerGui.ShipHud.ReturnButton` (CM3). The ClientUiQuery fallback was not needed.
- user_keyboard_input, 2 calls (CM6), each with the Render snippet in the same round:
  - `R`, wait 3000 ms, `W`;
  - `S`, wait 300 ms, `R`.
- Test aids beyond the doc (read-side; play datamodel only; gone at stop):
  - a Client `Ui_Notify` stamp listener, `<index>@<os.clock>` into M5ToastTimes;
  - CM3: ReturnButton.Activated and AboardShipId stamps (M19ClickAt, M19AboardAt);
  - CM6: a UserInputService key stamp listener for R, W and S (M19Keys);
  - CM7: a Client HUD watcher that runs the Crew HUD read every 0.05 s for 1.5 s after the CrewShipId change (M19HudFirst, M19Hud1s);
  - CM6: a Server watcher thread (`_G.M19Helm`) that logs Rival_1's SailNotch and AnchorDown changes and samples its Speed every 0.05 s. It only reads;
  - CM9: before CrewBank, a poll (up to 3 s) for Rival_2 `MooredAt == "Harbor"`. It waited 0.06 s;
  - Server wrapper chunks with os.clock stamps and polling loops for the "within n s" lines.

Render gate (chunk 202, the arm order: the Render snippet, the Toast log arm, the State spy, then the stamps and gameTime)
- `renderSteppedPerSecond=16 | toasts armed, run 1 | state armed | stamps armed clock=312524.52 gameTime=10.51`. Pass, and both logs were armed before any DH op.
- Readings by round:
  - CM0 to CM3: 16 each;
  - CM5b's fire round: 15, which is at or below 15 (throttled, not VOID);
  - after that, studio-front2.ps1 ran once (`front2 108608 wasIconic=False nowIconic=False foreground=True`). Every later round read 35-37.
- Crew hold frames: CM4 22, CM5b 6, CM6 15, CM8 15. All are above 0.

======================================================================
SESSION CM, a member of a synthetic captain's crew: 13/13 PASS
======================================================================
start_stop_play true → `Game Started`.

CM0 - PASS (chunks 203, 204; read at gameTime 33.55, DataState=Ready)
- Baseline reads:
  - Mode: `mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`;
  - Crew: `role=none … hops=0 … mode=OpenSea live=true`;
  - CrewProbe: `parity=6/6`;
  - Session: doubloons 100, protectedVoyagesLeft 0, writable true.
- Expected Pier respawn (berth 3).
  Actual: teleport `landed=-2, 10.5, 106`, root after 2 s `-2, 7.637939453125, 106`; `Respawn=Ship_45671162 berth=3 hull=-25, 0, 110 AnchorDown=true InSafeZone=true CargoCount=0`
- Expected: the Crew HUD read shows `crewShipId=nil … ownHelmPrompt=true`.
  Actual: `renderSteppedPerSecond=16 | crewShipId=nil aboard= marker=Workspace.Ships.Ship_45671162.MastFlag cargo=false/🧰 0/6 · 🟡 0 ownHelmPrompt=true`

CM1, the laid-up rule - PASS (chunk 205; toasts from chunk 206)
- Expected: apron away; SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
  Actual: `apron=0, 52, 5000 | SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`
- Expected `DH("CrewJoinRival", "<name>", -1001)` → `refused laidup`.
  Actual: `CrewJoinRival#1=refused laidup`
- Expected: apron back; `DH("CrewJoinRival", "<name>", -1001)` → `joined captain=-1001 ship=Rival_1 size=2`.
  Actual: `apron=0, 52, 120 | CrewJoinRival#2=joined captain=-1001 ship=Rival_1 size=2 (clock 312593.37, 0.00s)`
- Expected within 1 s: CrewShipId = `Rival_1`.
  Actual: `CrewShipId=Rival_1 @+0.00`
- Expected within 1 s: the toasts contain 49.
  Actual: `toasts="49" times="49@312593.39"` (+0.02 s)
- Expected within 1 s: the Crew read shows `role=member`, `own=Helm:false,Cannon:false,Stow:false,Repair:false,Ashore:false,Bank:false` and `served=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:false`.
  Actual (read at once after the join): `{"crewShipId":"Rival_1","live":true,"members":[{"writable":true,"key":45671162,"real":true}],"own":"Helm:false,Cannon:false,Stow:false,Repair:false,Ashore:false,Bank:false","role":"member","synthPaid":[],"hops":0,"served":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:false","mode":"OpenSea","shipFor":"Rival_1","captainKey":-1001}`
- Expected `DH("CrewJoinRival", "<name>", -1001)` again → `refused increw`.
  Actual: `CrewJoinRival#3=refused increw`

CM2, the HUD - PASS (chunk 207)
- Expected the Crew HUD read → `crewShipId=Rival_1 … marker=Workspace.Ships.Rival_1.MastFlag cargo=true/🧰 2/6 · 🟡 550 ownHelmPrompt=false`.
  Actual: `renderSteppedPerSecond=16 | crewShipId=Rival_1 aboard= marker=Workspace.Ships.Rival_1.MastFlag cargo=true/🧰 2/6 · 🟡 550 ownHelmPrompt=false`

CM3, Return - PASS (chunks 208-210)
- Expected: teleport to HarborSpawn (0, 4.5, 232), about 138 studs from Rival_1; wait 2 s.
  Actual: `landed=0, 7.5, 232 root=0, 8.6376953125, 232 distToRival1HullRoot=138.5 rivalHull=-64.99787139892578, -2.9802322387695312e-08, 109.99718475341797 aboard="" crewShipId=Rival_1`
- Expected in one Client round: the Render snippet and `ShipHud.ReturnButton.Visible == true`.
  Actual: `renderSteppedPerSecond=16 | ReturnButton.Visible=true text="⤴ Ship" abs=616,433 size=161,103 aboard="" | stamps armed clock=312644.00`
- ReturnButton click (user_mouse_input, instance path) → `Success`.
- Expected within 2 s: `AboardShipId == "Rival_1"`.
  Actual: `AboardShipId="Rival_1" clickAt="312650.92;" aboardAt="Rival_1@312651.03;" ReturnButton.Visible=false`. Boarded 0.11 s after Activated.

CM4, the member at the bank - PASS (chunks 211-214)
- Transport: teleport to rival-local (3, 8, -2).
  Actual: `goal=-62.045955657958984, 8.001779556274414, 107.93374633789062 … after 2s local=3.02,8.64,-2.00 aboard=Rival_1 MooredAt=Harbor AnchorDown=true CargoCount=2`
- Expected: the Crew hold (`Rival_1`, HoldHatch.BankPrompt) → `was=true … moored=Harbor`.
  Actual: `was=true dist=6.7 frames=22 moored=Harbor`
- Expected: the toasts contain 48.
  Actual: `toasts="49,48" times="49@312593.39,48@312685.40"`
- Expected: Rival_1's CargoCount stays 2.
  Actual: Client `Rival_1.CargoCount(client)=2`; Server `Rival_1 CargoCount=2 CargoValue=550 | CrewBankLast=none | Doubloons=100`. Session doubloons 100, unchanged.

CM5, the skipped member - PASS (chunks 215-217)
- Session before the Handoff: `doubloons=100 valueBanked=100 voyagesBanked=1 writable=true handoff=false`.
- Expected `DH("Handoff", "<name>", "begin")` → `ok saved` (the curtain shows).
  Actual: `Handoff begin=ok saved (clock 312723.20, 0.05s) Handoff attr=Sailing`. The client read `Handoff=Sailing`.
- Expected `DH("CrewBank", "<name>")` → `bank total=550 n=1 share=550 captain=-1001:550 members=none skipped=<uid> sum=550`.
  Actual: `CrewBank=bank total=550 n=1 share=550 captain=-1001:550 members=none skipped=45671162 sum=550 (clock 312723.25)`
- Expected: the toasts contain 47.
  Actual: `toasts="49,48,47" times="49@312593.39,48@312685.40,47@312723.29"` (+0.04 s after the CrewBank)
- Expected: the Session read's doubloons are unchanged.
  Actual: `Session after: doubloons=100 valueBanked=100 voyagesBanked=1 chestsBanked=1 writable=true handoff=true`.
- The Crew read then showed the member `"writable":false` and `"synthPaid":{"-1001":550}`; Rival_1 CargoCount=0.
- Expected `DH("Handoff", "<name>", "end")` → `ended`.
  Actual: `Handoff end=ended | Handoff attr=nil | Session doubloons=100 writable=true handoff=false`

CM5b, the grace belongs to the firing ship - PASS (chunks 218-224). Run before CM6, as the doc orders.
- Expected setup: still in Rival_1's crew, Rival_1 at the port spot; apron east.
  Actual: `setup: role=member crewShipId=Rival_1 rivalHull=-64.99790954589844, … , 109.99723052978516 ownHull=-24.999637603759766, … , 109.99983978271484`, then `apron=255, 52, 110 | own raw inSafe=false | rival raw inSafe=false`. Both hulls are outside the raw zone; the own Berth-3 hull at x -25 is inside the grown band only.
- Transport: teleport to rival-local (5.5, 8, -5) → `after 2s local=5.52,8.64,-4.99 aboard=Rival_1`.
- Expected: the Crew hold (`Rival_1`, CannonStarboard1.CannonSeat.CannonPrompt) → `was=true`, AtCannon=true and `Rival_1.CannonStarboard1.Gunner == <uid>`; wait 1.5 s.
  Actual: `was=true dist=2.2 frames=6 moored=Harbor`; `AtCannon=true Gunner=45671162 uid=45671162 reach=8 | after 1.5s AtCannon=true`
- Expected `DH("GraceStart", "<name>", "rival")` → `graceLeft=60`.
  Actual: `GraceStart rival=graceLeft=60`. The Steal read then showed `pvp="" rival.graceLeft=59 own.hull=100 rival.hull=100`.
- Expected: AimDown, then Fire up to 3 shots 3.5 s apart, until the Steal read's `pvp` reads `refused zone`.
  Actual, shot 1 (chunk 221): `renderSteppedPerSecond=15 | AimDown=sent @312811.25 | Fire=sent @312811.56`. Then (chunk 222): `clock=312811.75 (+0.12) pvp="refused zone"`. One shot was enough.
- Expected: then the Steal read shows `rival.graceLeft=0` and `own.hull=100`.
  Actual: `rival.graceLeft=0 own.hull=100 rival.hull=100 | AtCannon=true`. Full read: `{"rival":{"protected":false,"cargo":0,"hull":100,"graceLeft":0,"name":"Rival_1","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":-1001},"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"view":{"shieldLeft":0,"protected":false,"left":0,"chase":0},"own":{"protected":false,"cargo":0,"hull":100,"graceLeft":0,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":45671162},"onRival":false,"graceArmed":false,"holding":false,"splash":{"readyIn":0,"last":""},"pairLocks":0,"mode":"OpenSea","rivalTier":0,"pvp":"refused zone"}`
- Expected: LeaveCannon; apron back.
  Actual: `renderSteppedPerSecond=37 | toasts="49,48,47" … | LeaveCannon=sent @312840.34`, then `AtCannon=false Gunner=0 | apron=0, 52, 120`. No 45 appeared, because GV leaves you unprotected.

CM6, the helm and StopWhenEmpty - PASS (chunks 225-232)
- Transport: teleport to rival-local (3, 11, 24) → `after 2s local=2.97,11.57,24.02 distToPedestal=4.7 aboard=Rival_1 AnchorDown=true SailNotch=0 Helmsman=0`.
- Expected: the Crew hold (`Rival_1`, HelmPedestal.HelmPrompt) → `was=true`; AtHelm=true, `Rival_1.Helmsman == <uid>`.
  Actual: `was=true dist=2.8 frames=15 moored=Harbor`; `AtHelm=true Helmsman=45671162 uid=45671162 SailNotch=0 AnchorDown=true`
- Expected: R (raise anchor), wait 3 s, then W once → `SailNotch == 1`.
  Actual:
  - key round `renderSteppedPerSecond=37 | AtHelm=true`;
  - keys `R(gp)@312902.43;W(gp)@312905.57;` (W 3.14 s after R);
  - watcher `AnchorDown=false@312904.52,SailNotch=1@312905.63` (+0.06 s after W);
  - a direct read later: `SailNotch=1`.
  - Toast 4 (AnchorRaising, "Raising anchor") came at 312902.49.
- Expected: 8 s after the W, `Rival_1.Speed >= 10`.
  Actual: the watcher's Speed samples near W+8 s were `12.00@+7.89,12.00@+7.94,12.00@+8.00,12.00@+8.05,12.00@+8.11` (near W+5 s: `12.00@+4.94,12.00@+5.00,12.00@+5.05`). A direct read at +22.27 s: `Speed=12.00 SailNotch=1 AnchorDown=false Helmsman=45671162 AtHelm=true`.
- Expected: S, then R → within 3 s `AnchorDown == true`.
  Actual:
  - key round `renderSteppedPerSecond=37`;
  - keys `S(gp)@312947.43;R(gp)@312947.84;`;
  - watcher `SailNotch=0@312947.46,AnchorDown=true@312947.90`, so AnchorDown came 0.06 s after the R;
  - the direct poll: `AnchorDown=true @+0.00 | now SailNotch=0 Speed=0.01 AtHelm=true Helmsman=45671162`.

CM7, a leave while seated - PASS (chunks 233-235)
- Expected: the Seat read (S0) while seated.
  Actual: `S0=local=0.00,10.71,29.50 v=0.01 hp=100 seat=HelmSeat | AtHelm=true Helmsman=45671162 CrewShipId=Rival_1`
- Expected CrewLeave → `left captain=-1001 locks=1`.
  Actual: `CrewLeave=left captain=-1001 locks=1 (clock 313044.87, 0.00s)`
- Expected within 1 s: AtHelm=false, `Rival_1.Helmsman == 0`, CrewShipId nil.
  Actual: `AtHelm=false @+0.00 (now false) | Helmsman=0 @+0.00 (now 0) | CrewShipId=nil @+0.00 (now nil)`
- Expected within 1 s: the toasts contain 50.
  Actual: `50@313044.95` (+0.08 s)
- Expected within 1 s: the Crew HUD read shows `marker=…Ship_<uid>.MastFlag ownHelmPrompt=true`.
  Actual:
  - first (the watcher, at the client's CrewShipId change, 313044.95, +0.08 s after CrewLeave): `crewShipId=nil aboard=Rival_1 marker=Workspace.Ships.Ship_45671162.MastFlag cargo=false/🧰 2/6 · 🟡 550 ownHelmPrompt=true`;
  - at +1.02 s: `crewShipId=nil aboard= marker=Workspace.Ships.Ship_45671162.MastFlag … ownHelmPrompt=true`;
  - a direct read afterwards: `renderSteppedPerSecond=36 | crewShipId=nil aboard= marker=Workspace.Ships.Ship_45671162.MastFlag cargo=false/🧰 2/6 · 🟡 550 ownHelmPrompt=true`.
- Expected: the Seat read (S1), 1 s after CrewLeave: `seat=nil`, |X| ≤ 1.5, |Z − 29.5| ≤ 2, `hp=100`, and the flat distance from S0 ≤ 1.5.
  Actual: `S1 (@+1.02)=local=-0.04,11.71,29.48 v=0.07 hp=100 seat=nil`.
  - |X| = 0.04, |Z − 29.5| = 0.02, flat distance from S0 = 0.04, hp 100.
  - X is not within 0.5 of 3, so the helm exit did not place the avatar (#7 holds).
- Crew read: `role=none … "synthPaid":{"-1001":550},"hops":1 … "shipFor":"Ship_45671162"`.

CM8, the hop lock and the cannon - PASS (chunks 236-240)
- Expected `DH("CrewJoinRival", "<name>", -1001)` → `refused crewhop`.
  Actual: `CrewJoinRival#1=refused crewhop`
- Expected CrewLockEnd → `cleared=1`.
  Actual: `CrewLockEnd=cleared=1`
- Expected CrewJoinRival → `joined …` (own ship still laid up).
  Actual: `own AnchorDown=true hull=-24.999174118041992, …, 109.99998474121094 CargoCount=0 seated=nil`, then `CrewJoinRival#2=joined captain=-1001 ship=Rival_1 size=2 (clock 313091.85) CrewShipId=Rival_1`. Toast `49@313091.93`.
- Expected: apron away; from the rival CannonPort1 stand point, the Crew hold (`Rival_1`, CannonPort1.CannonSeat.CannonPrompt) → `was=true`; AtCannon=true and `Rival_1.CannonPort1.Gunner == <uid>`.
  Actual:
  - `apron=0, 52, 5000 | … after 2s local=-5.49,8.62,-5.02 aboard=Rival_1`;
  - the hold: `was=true dist=2.2 frames=15 moored=` (Rival_1 lay at z -380 after CM6, so it was not moored; nothing here needs it);
  - `AtCannon=true Gunner=45671162 uid=45671162 reach=8`.
- Expected: LeaveCannon → AtCannon=false; apron back.
  Actual: `LeaveCannon=sent @313103.70 | after 1s AtCannon=false`, then `AtCannon=false Gunner=0 | apron=0, 52, 120`.

CM9, a member's share, and a grab refused by the hop lock - PASS (chunks 241-246)
- Expected: teleport to the pier deck (-2, 7.5, 106), wait 2 s (off Rival_1's deck).
  Actual: `landed=-2, 10.5, 106 | after 2s root=-2.006103515625, 7.637939453125, 105.99462890625 aboard="" CrewShipId=Rival_1`
- Expected: apron away; SpawnRival (port) → `rival=Rival_2 key=-1002 …`.
  Actual: `apron=0, 52, 5000 | SpawnRival=rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false (clock 313156.19, 0.30s)`. Ships afterwards: `[Ship_45671162,Rival_2]`.
- Expected within 1 s: the toasts contain 51 and CrewShipId is nil.
  Actual: `CrewShipId=nil @+0.30`; `51@313156.51` (+0.32 s from the SpawnRival call; the call itself took 0.30 s).
- Expected: apron back; `DH("CrewJoinRival", "<name>", -1002)` → `joined …`.
  Actual: `apron=0, 52, 120 | CrewJoinRival -1002=joined captain=-1002 ship=Rival_2 size=2 (CrewShipId=Rival_2)`
- Expected: CrewLeave; apron away; teleport to Rival_2's stand point.
  Actual: `CrewLeave=left captain=-1002 locks=2`; `apron=0, 52, 5000 | … after 2s local=3.02,8.64,-12.99 aboard= CrewShipId=nil rival InSafeZone=false CargoCount=2`
- Expected: the Steal hold (Rival_2) → the Steal read shows `last="refused crewhop"`.
  Actual: hold round `renderSteppedPerSecond=36 | enabled=true`; Steal read `last="refused crewhop" pvp="refused zone" holding=false pairLocks=0` (pvp is CM5b's last verdict), with `"onRival":true` and the rival's cargo still 2.
- Expected: CrewLockEnd → `cleared=2`.
  Actual: `CrewLockEnd=cleared=2`
- Expected: apron back; `DH("CrewJoinRival", "<name>", -1002)` → `joined …`.
  Actual: `apron=0, 52, 120 | CrewJoinRival -1002=joined captain=-1002 ship=Rival_2 size=2 (CrewShipId=Rival_2)`
- Expected: Session read E; `DH("CrewBank", "<name>")` → `bank total=550 n=2 share=275 captain=-1002:275 members=<uid>:275 skipped=none sum=550`.
  Actual: Session E `doubloons=100 valueBanked=100 voyagesBanked=1 chestsBanked=1 protectedVoyagesLeft=0 writable=true`; `MooredAt=Harbor (waited 0.06s)`; `CrewBank=bank total=550 n=2 share=275 captain=-1002:275 members=45671162:275 skipped=none sum=550 (clock 313208.21)`
- Expected: the toasts contain 46.
  Actual: `46@313208.23` (+0.02 s)
- Expected: Session read F − E: doubloons +275, valueBanked +275, voyagesBanked +1, chestsBanked +0.
  Actual: Session F `doubloons=375 valueBanked=375 voyagesBanked=2 chestsBanked=1 protectedVoyagesLeft=0 writable=true | Doubloons attr=375`. So +275, +275, +1, +0.
- Expected: wait 2 s, then a second CrewBank → `refused empty`.
  Actual: `after 2 s CrewBank#2=refused empty | Rival_2 CargoCount=0`
- Toasts after CM9: `…,51@313156.51,49@313172.25,50@313172.25,49@313208.18,46@313208.23`. The 49/50 pair is the join and leave before the Steal hold. The client's Doubloons read 375.

CM9b, a leave by Rejoin - PASS (chunks 247, 248)
- Expected: still in Rival_2's crew after CM9.
  Actual: `before: CrewShipId=Rival_2 role=member`
- Expected `DH("Rejoin", "<name>", GV)` → `started`.
  Actual: `Rejoin(GV today=20736)=started (clock 313241.57, 0.14s)`
- Expected within 2 s: CrewShipId nil.
  Actual: `CrewShipId nil @+0.14`
- Expected within 2 s: the toasts contain 50.
  Actual: `50@313241.68` (+0.11 s)
- Expected within 2 s: the Crew read shows `role=none` and `hops=1`.
  Actual: `role=none @+0.14`; `Crew: role=none hops=1 | {"crewShipId":"nil","live":true,"members":[],…,"role":"none","synthPaid":{"-1001":550,"-1002":275},"hops":1,…,"shipFor":"Ship_45671162","captainKey":0}`
- Expected: after `DataState == "Ready"`, `DH("CrewJoinRival", "<name>", -1002)` → `refused crewhop`.
  Actual: `DataState=Ready @+0.26 | CrewJoinRival -1002=refused crewhop | own ship berth=1 hull=-24.999998092651367, …, 200 Doubloons=100`

CM10 - PASS (chunk 249; console read right after)
- Expected: the Crew census reads `crewAttrs=0`.
  Actual: `crewAttrs=0`. Also: `CrewProbe=mode=OpenSea live=true crews=0 crewShipId=nil shipFor=Ship_45671162 getShip=Ship_45671162 own=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true parity=12/12 | ships=[Rival_2,Ship_45671162]`
- Expected: the console shows no error.
  Actual: get_console_output (whole):
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> 0, 7.5, 232 (fallback; the path to here was NOT tested)
  [Roblox][sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils] VirtualInput::SendMousePosition: position (312.6, 275.4) hits CoreGUI.
  Stack Begin
  Script 'sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils', Line 286
  Script 'sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils', Line 164
  Stack End
  [AgentControl] teleport Partydude896 -> -62.045955657958984, 11.001779556274414, 107.93374633789062 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -59.430694580078125, 10.916430473327637, 104.9389419555664 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -62.03821563720703, 13.813024520874023, 134.08758544921875 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -70.52606964111328, 10.938846588134766, -384.70721435546875 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.989288330078125, 10.88642692565918, 96.93377685546875 (fallback; the path to here was NOT tested)
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  ```
  - The VirtualInput lines come from the Assistant's input tool during CM3's ReturnButton click (known; not a finding). The click still fired Activated (312650.92).
  - The second Join/Hint pair is CM9b's Rejoin.
  - There is no CrewService line, no `Main: CrewService.clear failed`, and no game error or warning.
- End-of-session toasts (chunk 250): `toasts="49,48,47,4,50,49,51,49,50,49,46,50"`; `crewShipId=nil`; State spy `[0.000|false|0|0]`.

End of CM
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Cleared, and the final Edit-state read (chunk 251): `cleared=[DevSeedJson,DevServerMode] ssAttrs=0 dev=0 helpers=[GameStateBridge(10061),AgentControl(5242)] zone=0, 52, 120 teams=0 parts=306 scripts=52 group=false ostime=1791612509`.
  - That is 50 game scripts plus the 2 helper ModuleScripts.
  - DevNoCollide is not registered.
  - The helpers are still installed.

======================================================================
TALLY
======================================================================
CM 13/13

MISSES
- None.

Test-environment notes
- Render:
  - the first rounds read 16 per second (above 15: not throttled by the rule);
  - CM5b's fire round read 15, at or below 15. That is throttled, not VOID: the row's server result does not depend on frames, and the shot landed;
  - studio-front2.ps1 ran once at that point (`wasIconic=False … foreground=True`). Every later round read 35-37;
  - every Crew hold had frames > 0 (22, 6, 15, 15).
- Tool latency stretched CM6's sail. The doc expects Rival_1 to sail about 80 studs north, but S came 41.9 s after W:
  - the 8-s read chunk only started at W+22 s, and the S/R key gate followed it;
  - Rival_1 held 12 studs/s and stopped at z -379.6 (from 110), about 490 studs north, through the cove mouth;
  - CM5b had already run, and no later step depended on Rival_1's position. CM7 and CM8 ran on it there, and CM9 despawned it;
  - every CM6 timing line is taken from the read-only watcher stamps and the client key stamps, not from the late direct reads.
- The Assistant's VirtualInput "hits CoreGUI" line appeared once (CM3's click). Neither the Assistant's camera-reset line nor the ChartController ChartBeacon infinite-yield warning (#56) appeared.
- `_G` persisted across Server chunks within the session. The CM6 watcher (`_G.M19Helm`) relied on it.

Observations (outside the expected lines; no verdict, for the Game Master)
- Hidden CargoLabel text goes stale. It read `🧰 2/6 · 🟡 550` (Visible false) after CM5 had emptied Rival_1's rack, and again after CM7's leave, when the own rack was 0. It is the same stale-while-hidden pattern as batch 1's CC4 note, and nothing is shown to the player.
- After CM7's leave, AboardShipId went from `Rival_1` to "" within about 1 s (the HUD watcher's +0.00 read shows `aboard=Rival_1`, the +1.02 read `aboard=`). The avatar still stood on Rival_1's deck at the helm's centre line. The doc names no AboardShipId expectation after a leave.
- A member's R at the rival helm brings toast 4 (AnchorRaising) to the member. This is the normal helm toast.
- CM9b's Rejoin with GV reset Doubloons from 375 to 100. GV names `"doubloons":100`, and a Rejoin seed merges, so this is the seed, not a lost share. The doc's CM9b expects nothing about doubloons.
- Rival_1 read `MooredAt=nil` at its spawn in CM1 and `Harbor` by CM4. Rival_2 needed 0.06 s after the apron came back before reading `MooredAt=Harbor`. The CrewBank ran after that, so no `refused moor` was seen.

TWO-CLIENT TOOLING: none
