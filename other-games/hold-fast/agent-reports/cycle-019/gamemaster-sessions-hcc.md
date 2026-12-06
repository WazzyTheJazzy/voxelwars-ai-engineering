=== GAME MASTER SESSIONS H AND CC (cycle 19, Build Order "M5d1 Crew core (cycle 19)" step 6, batch 1 of 2) ===
2026-10-10, about 05:32-05:46 UTC (os.time 1791610362-1791611165). Studio d88416d3-2b7a-4711-bc30-418385938fed (HOLD FAST, placeId 111785691949117, Team Create). Build: mirror 19a (3de83d6); review PASS x4, playtester PASS 8/8; Studio proven equal to it today (rows hash 3997880912).
Local Play only (start_stop_play). No Team Test, no save, no publish, no script edit. In Edit, nothing was created or destroyed except the helper install (chunk 003); only the Dev attributes below were set and cleared.

RESULT: H 7/8 (1 MISS: H6b's first line, a GiveChest on a slot the doc's own H5 left occupied), CC 9/9. No VOID.

Helper install (the Game Master's tooling step, delegated)
- Chunk: `chunks/003-install-helpers.luau`, run verbatim through execute_luau (Edit).
- Expected: `AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)`
- Actual:   `AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)` - PASS.
- The helpers are still installed at the end (final Edit read below).

Setup
- list_roblox_studios: `HOLD FAST (placeId: 111785691949117)`, id d88416d3-2b7a-4711-bc30-418385938fed. get_studio_state before anything: `Current Studio Mode: Edit / Available DataModels: Edit`.
- Edit read at the start (chunk 101): `before ss=[] ws=[] rs=[] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) zone=0, 52, 120 teams=0`.
- Player: Partydude896, UserId 45671162 (read on the Server).
- `<today>` = 20736, computed in the same call as each seed: H's Edit call (101), CC's Edit call (118) and CC4c's Server chunk (139, G for the Rejoin).
- Memory store in both sessions (`PlayerData: mode Memory`).
- Timing: os.clock, which the Server and Client share in local Play. gameTime (DistributedGameTime) is an extra field only.
- Render: every Render snippet and every Crew hold read above 15 (33-37 per second; holds frames=50, 50, 51 and 15). The window was never found throttled or minimized, so studio-front2.ps1 was not run.
- Chunks: every execute_luau call is saved as one file per call, `chunks/101-hcc-h-setup.luau` to `chunks/142-hcc-cc-clear-final.luau` (42 files). The Crew hold files (107, 124, 128, 133) are the Term verbatim with SHIP and PATH set.

Transports used (reported)
- DevHooks ops: CrewProbe, Crew, CrewAddSynth, CrewKickSynth, CrewJoinRival, CrewLeave, CrewLockEnd, CrewBank, CrewBankLast, Steal, Session, GiveChest, Cargo, SaveNow, PeekStore, Respawn, Rejoin (plain in H6b; G in CC4c), SpawnRival (port), SinkOwn, Mode.
- AgentControl.teleport: 3x in H (H4 hatch stand point, H5 pier deck, H6 HarborSpawn), 6x in CC (CC0 pier deck, CC2 and CC3 hatch stand point, CC4b pier deck and own-local (-5.5, 8, -5), CC4c pier deck). Each printed `[AgentControl] teleport Partydude896 -> … (fallback; the path to here was NOT tested)`. No resetCharacter, moveTo or setWalkSpeed.
- Apron moves (Server datamodel, CC4b only): away `CFrame.new(0, 52, 5000)`, back `CFrame.new(0, 52, 120)`. Stopping play discarded them; Edit reads 0, 52, 120 after each session.
- Client: the Render snippet (verbatim body); the Toast log arm and Toast read (cycle 16, verbatim); the State spy (cycle 18, verbatim); the Crew HUD read (verbatim); the Crew hold (verbatim) 4x; the Fire snippet with AimDown 1x, Fire 1x, LeaveCannon 1x.
- user_mouse_input: 1 left click on the instance path `LocalPlayer.PlayerGui.ShipHud.ReturnButton` (H6); the ClientUiQuery fallback was not needed.
- Test aids beyond the doc (read-side, play datamodel only, gone at stop):
  - a Client `Ui_Notify` stamp listener writing `<index>@<os.clock>` to the client-local attribute M5ToastTimes (the cycle-17/18 precedent), both sessions;
  - in H6, Client listeners on ReturnButton.Activated (M19ClickAt) and on AboardShipId changes (M19AboardAt), client-local attributes;
  - in CC2 and CC3, a Server watcher thread that polled the DevHooks read `CrewBankLast` every 0.05 s and stamped its first change into `_G.M19BankWatch` (it only reads); and `_G.M19Probe` (one number, CC0) to confirm `_G` persists across Server chunks;
  - Server wrapper chunks with os.clock stamps and polling loops for the "within n s" lines.

======================================================================
SESSION H, Harbor parity: 7/8 (H6b MISS on its first line)
======================================================================
Dev attributes set in Edit before play (chunk 101):
`set: today=20736 ostime=1791610362 jsonOk=true attrs=[DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20736,"loginStreak":1,"dailyClaims":{"Streak":20736,"Chart":20736},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}]` (G; no DevServerMode)
start_stop_play true → `Game Started`.
Render-gate round (chunk 102; the arm order: Render snippet, Toast log arm, State spy, then gameTime):
`renderSteppedPerSecond=36 | toasts armed, run 1 | state armed | stamps armed clock=311197.59 gameTime=10.43` (pass; armed before any DH op).

H1 - PASS
- The Server read came at gameTime 21.96 (DataState=Ready), more than 8 s after join. Workspace.Ships held 2 ships (`Ai_1,Ship_45671162`), so k = 6 × 2 = 12. Own ship at berth 1.
- Expected CrewProbe → `mode=Harbor live=false crews=0 crewShipId=nil shipFor=Ship_<uid> getShip=Ship_<uid> own=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true parity=<k>/<k>`
  Actual: `mode=Harbor live=false crews=0 crewShipId=nil shipFor=Ship_45671162 getShip=Ship_45671162 own=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true parity=12/12`
- Expected the Crew read shows `role=none hops=0 members=[] synthPaid=[]`
  Actual: `{"crewShipId":"nil","live":false,"members":[],"own":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true","role":"none","synthPaid":[],"hops":0,"served":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true","mode":"Harbor","shipFor":"Ship_45671162","captainKey":0}`
- Expected the Crew census → `crewAttrs=0`
  Actual: `crewAttrs=0`

H2 - PASS (chunk 104, clock 311219.59)
- Expected `DH("CrewAddSynth", "<name>")` → `dark`. Actual: `CrewAddSynth=dark`
- Expected `DH("CrewJoinRival", "<name>", -1001)` → `dark`. Actual: `CrewJoinRival=dark`
- Expected `DH("CrewLeave", "<name>")` → `dark`. Actual: `CrewLeave=dark`
- Expected `DH("CrewLockEnd", "<name>")` → `dark`. Actual: `CrewLockEnd=dark`
- Expected `DH("CrewBank", "<name>")` → `refused nocrew`. Actual: `CrewBank=refused nocrew`
- Expected `DH("CrewBankLast", "<name>")` → `none`. Actual: `CrewBankLast=none`
- Expected `DH("Steal", "<name>")` → `dark`. Actual: `Steal=dark`

H3 - PASS (chunk 105: the Render snippet and the Crew HUD read in one round, read at the spawn, 25.6 studs from the own HelmPedestal)
- Expected the Crew HUD read → `crewShipId=nil … marker=Workspace.Ships.Ship_<uid>.MastFlag … ownHelmPrompt=true`
  Actual: `renderSteppedPerSecond=37 | crewShipId=nil aboard= marker=Workspace.Ships.Ship_45671162.MastFlag cargo=false/🧰 0/6 · 🟡 0 ownHelmPrompt=true | helmDist=25.6 clock=311235.40`

H4, bank parity - PASS
- Expected GiveChest Small 1 and Captain 2 → `given` twice.
  Actual: `give1=given give2=given cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1},{"value":150,"typeId":"Captain","slot":2}]} save=saved`
- SaveNow then PeekStore A: `save=saved`; A has `"doubloons":100` and `"stats":{"robberies":0,"voyagesBanked":1,"timesRobbed":0,"protectedVoyagesLeft":3,"shipsSunk":0,"chestsBanked":1,"valueBanked":100}` (`_lock.at` 1791610474).
- Expected transport: AgentControl.teleport to own-local (3, 8, -2), then wait 2 s.
  Actual: `teleport goal=-22.136157989501953, 8.05037784576416, 198.00238037109375 landed=-22.136157989501953, 11.05037784576416, 198.00238037109375 | after 2s local=3.01,8.64,-2.02 aboard=Ship_45671162 Doubloons=100 clock=311252.30` (Harbor: the ship is at berth 1).
- Expected hold: the Crew hold (`Ship_<uid>`, `{"HoldHatch","BankPrompt"}`) → `was=true … frames>0 moored=Harbor`, dist ≤ the BankPrompt's 8.
  Actual (chunk 107): `was=true dist=6.5 frames=50 moored=Harbor`
- Expected the toasts contain 18 and none of 44-53 (and, from cycle 18's H4, Doubloons reads 300).
  Actual: `toasts="18" times="18@311266.07" M18State=""`; `Doubloons=300`; Cargo after `"rack":[]`.
- Expected the PeekStore deltas are exact: B − A = doubloons +200, valueBanked +200, chestsBanked +2, voyagesBanked +1, protectedVoyagesLeft 3 unchanged.
  Actual B: `"doubloons":300`, `"stats":{"robberies":0,"voyagesBanked":2,"timesRobbed":0,"protectedVoyagesLeft":3,"shipsSunk":0,"chestsBanked":3,"valueBanked":300}`. So doubloons 100→300 (+200), valueBanked 100→300 (+200), chestsBanked 1→3 (+2), voyagesBanked 1→2 (+1), protectedVoyagesLeft 3→3. Every other field of B equals A except `_lock.at` (1791610474 → 1791610499).

H5 (cycle 18's H6, despawn parity) - PASS (chunk 110)
- Expected `DH("GiveChest", "<name>", "Small", 1)` → `given`.
  Actual: `give=given cargo0={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]}`
- Expected Pier respawn → `Ship_<UserId> berth=3`.
  Actual: teleport `landed=-2, 10.5, 106`, root after 2 s `-1.98779296875, 7.637939453125, 106.002685546875`; `Respawn=Ship_45671162 berth=3 (0.01s) respawnClock=311303.06 hull=-25, 0, 110`
- Expected within 3 s `DH("Cargo", "<name>")` shows exactly one rack row, typeId Small at slot 1 (held and restored).
  Actual: `found=@0.00 {"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]} | misses=0`
- Expected the toasts contain 22.
  Actual: `toasts="18,22" times="18@311266.07,22@311303.08"` (22 at +0.02 s after the Respawn).

H6, Return parity - PASS
- Expected transport: `AgentControl.teleport("<name>", Vector3.new(0, 4.5, 232))`; wait 2 s; about 124 studs from the Berth-3 HullRoot.
  Actual (chunk 112): `landed=0, 7.5, 232 root=0, 8.6376953125, 232 distToHullRoot=124.8 hull=-25.00003433227539, -8.940696716308594e-08, 110.00016784667969 aboard= clock=311322.70`
- Expected in one Client round: the Render snippet (RenderStepped > 0) and `ShipHud.ReturnButton.Visible == true`.
  Actual (chunk 113): `renderSteppedPerSecond=36 | ReturnButton.Visible=true text="⤴ Ship" abs=1007,656 size=264,149 aboard="" | stamps armed clock=311345.64`
- ReturnButton click: user_mouse_input left click, instance path `LocalPlayer.PlayerGui.ShipHud.ReturnButton` → `Success`.
- Expected within 2 s `AboardShipId == "Ship_<uid>"`.
  Actual (chunk 114): `AboardShipId="Ship_45671162" clickAt="311349.87;" aboardAt="Ship_45671162@311349.93;" ReturnButton.Visible=false clock=311357.55`. AboardShipId arrived 0.06 s after Activated.

H6b, leave parity - MISS on line 1; the other lines PASS (chunk 115)
- Expected `DH("GiveChest", "<name>", "Small", 1)` → `given`.
  Actual: `give=refused` - **MISS.** The cargo read just before it was `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]}`: slot 1 still held H5's Small chest. The doc says so itself ("H5 ... leaves your ship at Berth 3, with the Small chest held and restored"), and nothing between H5 and H6b banks or moves it. CargoService.devGive returns "refused" for a taken slot (mirror 19a, CargoService.luau:1525-1526 `if slotTaken(ship, slot) then return "refused" end`). The game did what it was built to do; the doc's step order put the give on an occupied slot. It was not re-run (the doc gives no re-run). Console: no line from the op (full console under H7).
- Expected `DH("Rejoin", "<name>")` → `started`.
  Actual: `Rejoin=started (0.08s, clock 311368.66)`
- Expected after 8 s, `DH("Cargo", "<name>")` reads `"rack":[]` and `"floatingOwn":0` (M4: a leave destroys your cargo).
  Actual (clock 311376.69, DataState=Ready): `{"held":0,"spawn":6,"floatingOwn":0,"rack":[]}`. The rack held a chest when the leave ran (H5's Small, read 0.0 s before the Rejoin), so this line still shows a leave destroying cargo.
- Expected the Crew read shows `role=none hops=0`.
  Actual: `{"crewShipId":"nil","live":false,"members":[],"own":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true","role":"none","synthPaid":[],"hops":0,"served":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true","mode":"Harbor","shipFor":"Ship_45671162","captainKey":0}`
- Expected get_console_output has no `Main: CrewService.clear failed` line.
  Actual: no such line (console below).

H7 - PASS
- Expected: the console shows no CrewService line and no error.
- Actual get_console_output at the end of H (whole):
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -22.136157989501953, 11.05037784576416, 198.00238037109375 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> 0, 7.5, 232 (fallback; the path to here was NOT tested)
  [Roblox][sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils] VirtualInput::SendMousePosition: position (293.8, 246.7) hits CoreGUI.
  Stack Begin
  Script 'sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils', Line 286
  Script 'sabuiltin_Assistant.rbxm.Assistant.Packages._Index.AssistantUI.AssistantUI.Util.TestAutomationUtils', Line 164
  Stack End
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  ```
  - The VirtualInput lines come from the Assistant's own input tool during the H6 click (test environment, not the game). The click still reached the button: the Activated stamp is 311349.87.
  - The second Join/Hint pair is H6b's Rejoin. There is no CrewService line, no `Main: CrewService.clear failed`, and no game error.
- End-of-session toasts (chunk 116): `toasts="18,22" times="18@311266.07,22@311303.08" M18State="" crewShipId=nil`. Nothing from 44-53 appeared on this Harbor server, and the State spy saw no push.

End of H
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Cleared in Edit (chunk 117): `cleared=[DevSeedJson] attrs=0 helpers=[GameStateBridge,AgentControl] zone=0, 52, 120 teams=0 ostime=1791610645`.

======================================================================
SESSION CC, captain with synthetic members: 9/9 PASS
======================================================================
Dev attributes set in Edit before play (chunk 118):
`today=20736 ostime=1791610705 jsonOk=true attrs=2 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20736,"loginStreak":1,"dailyClaims":{"Streak":20736,"Chart":20736},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}; DevServerMode=OpenSea] zone=0, 52, 120` (G)
start_stop_play true → `Game Started`.
Render-gate round (chunk 119, the arm order): `renderSteppedPerSecond=33 | toasts armed, run 1 | state armed | stamps armed clock=311502.20 gameTime=1.67` (pass). Armed at gameTime 1.67, so the join 44 was logged (`44@311510.75`) and no Toast label fallback was needed.

CC0 - PASS (chunk 120; read at gameTime 20.55, DataState=Ready)
- Mode: `mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`; Workspace.Ships `[Ship_45671162]`, so k = 6.
- Expected the Crew read shows `mode=OpenSea live=true role=none`.
  Actual: `{"crewShipId":"nil","live":true,"members":[],"own":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true","role":"none","synthPaid":[],"hops":0,"served":"Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true","mode":"OpenSea","shipFor":"Ship_45671162","captainKey":0}`
- Expected CrewProbe shows `crews=0 parity=<k>/<k>`.
  Actual: `mode=OpenSea live=true crews=0 crewShipId=nil shipFor=Ship_45671162 getShip=Ship_45671162 own=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true parity=6/6`
- Expected Pier respawn → `Ship_<uid> berth=3`.
  Actual: teleport `landed=-2, 10.5, 106`, root after 2 s `-2, 7.637939453125, 106`; `Respawn=Ship_45671162 berth=3 hull=-25, 0, 110`

CC1, Protected means every member - PASS (chunk 121; toasts from chunk 122)
- Expected `DH("CrewAddSynth", "<name>", 3, true)` → `joined captain=<uid> ship=Ship_<uid> size=2 key=-2001`.
  Actual (clock 311560.39): `joined captain=45671162 ship=Ship_45671162 size=2 key=-2001`
  - Expected within 1 s CrewShipId = `Ship_<uid>`. Actual: `CrewShipId=Ship_45671162 @+0.00`
  - Expected within 1 s the toasts contain 52. Actual: `52@311560.48` (+0.09 s)
  - Expected within 1 s the Steal read shows `own.protected=true view.protected=true view.left=3`. Actual: `ok@+0.00 own.protected=true view.protected=true view.left=3`; full read `{"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"view":{"shieldLeft":0,"protected":true,"left":3,"chase":0},"own":{"protected":true,"cargo":0,"hull":100,"graceLeft":0,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":45671162},"onRival":false,"graceArmed":false,"holding":false,"splash":{"readyIn":0,"last":""},"pairLocks":0,"mode":"OpenSea","pvp":""}`
- Expected `DH("CrewAddSynth", "<name>", 0, true)` → `… size=3 key=-2002`.
  Actual (clock 311560.92): `joined captain=45671162 ship=Ship_45671162 size=3 key=-2002`
  - Expected within 0.5 s `own.protected=false view.protected=false view.left=3`. Actual: `ok@+0.06 own.protected=false view.protected=false view.left=3`
- Expected `DH("CrewKickSynth", "<name>", -2002)` → `removed key=-2002 size=2`; the toasts contain 53; within 0.5 s `own.protected=true`.
  Actual (clock 311561.50): `removed key=-2002 size=2`; `53@311561.53` (+0.03 s); `ok@+0.28 own.protected=true view.protected=true view.left=3`
- Expected `DH("CrewAddSynth", "<name>", 3, false)` → `… key=-2003`; within 0.5 s `own.protected=false`; then `DH("CrewKickSynth", "<name>", -2003)`.
  Actual (clock 311562.31): `joined captain=45671162 ship=Ship_45671162 size=3 key=-2003`; `ok@+0.28 own.protected=false view.protected=false view.left=3`; then (clock 311562.89) `removed key=-2003 size=2`.
- Toast read after CC1: `toasts="44,52,52,53,52,53" times="44@311510.75,52@311560.48,52@311560.98,53@311561.53,52@311562.36,53@311562.92" crewShipId=Ship_45671162`. State spy: `[0.000|false|3|0][0.000|true|3|0][0.000|false|3|0][0.000|true|3|0]` (one push per protection change: steps 2, 3, 4 and the -2003 kick).
- Crew read after CC1: `{"crewShipId":"Ship_45671162","live":true,"members":[{"left":3,"writable":true,"key":-2001,"real":false}],…,"role":"captain","synthPaid":[],"hops":2,…,"shipFor":"Ship_45671162","captainKey":45671162}`

CC2, the split with a remainder - PASS
- Expected `DH("CrewAddSynth", "<name>", 3, true)` → `… size=3 key=-2004`.
  Actual (chunk 123): `joined captain=45671162 ship=Ship_45671162 size=3 key=-2004`
- Expected GiveChest Captain 1 and Gilded 2 → `given` twice.
  Actual: `give Captain 1=given give Gilded 2=given cargo={"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":150,"typeId":"Captain","slot":1},{"value":400,"typeId":"Gilded","slot":2}]} CargoCount=2`
- Session read A: `"doubloons":100`, `"valueBanked":100`, `"chestsBanked":1`, `"voyagesBanked":1`, `"protectedVoyagesLeft":3`, `"writable":true`, `"state":"resolved"`.
- Transport: `teleport goal=-21.864757537841797, 7.948151111602783, 108.0009536743164 landed=-21.864757537841797, 10.948150634765625, 108.0009536743164 | after 2s local=2.99,8.64,-1.99 aboard=Ship_45671162 MooredAt=Harbor`
- Expected the Crew hold (`Ship_<uid>`, HoldHatch.BankPrompt) → `was=true … moored=Harbor`; the toasts contain 18.
  Actual (chunk 124): `was=true dist=6.6 frames=50 moored=Harbor`; `18@311619.95`
- Expected within 1 s, CrewBankLast → `bank total=550 n=3 share=183 captain=<uid>:184 members=-2001:183,-2004:183 skipped=none sum=550`.
  Actual (chunk 125): the watcher saw the line first at 311619.89, 0.06 s before the client logged toast 18 (so within 1 s of the bank): `bank total=550 n=3 share=183 captain=45671162:184 members=-2001:183,-2004:183 skipped=none sum=550`. A direct read afterwards gave the same line.
- Expected Session read B − A: doubloons +184, valueBanked +184 (550 own: 183/183/184), chestsBanked +2, voyagesBanked +1, protectedVoyagesLeft 3 → 2.
  Actual B: `"doubloons":284`, `"valueBanked":284`, `"chestsBanked":3`, `"voyagesBanked":2`, `"protectedVoyagesLeft":2`. So +184, +184, +2, +1, 3→2.
- Expected the Crew read shows `synthPaid {"-2001":183,"-2004":183}`, and own `CargoCount == 0`.
  Actual: `"synthPaid":{"-2001":183,"-2004":183}` (members `[{"left":3,"writable":true,"key":-2001,"real":false},{"left":3,"writable":true,"key":-2004,"real":false}]`, role captain); `CargoCount=0 Doubloons=284`.
- Toasts after CC2 (chunk 126): `…,52@311606.42,18@311619.95,44@311623.96`.

CC3, the skip - PASS
- Expected `DH("CrewKickSynth", "<name>", -2004)`; `DH("CrewAddSynth", "<name>", 3, false)` → `… key=-2005`.
  Actual (chunk 127): `removed key=-2004 size=2`; `joined captain=45671162 ship=Ship_45671162 size=3 key=-2005`
- GiveChest Small 1 and Captain 2: `give Small 1=given give Captain 2=given`, rack Small slot 1 (50) and Captain slot 2 (150), CargoCount=2.
- Session read C: `"doubloons":284`, `"valueBanked":284`, `"chestsBanked":3`, `"voyagesBanked":2`, `"protectedVoyagesLeft":2`.
- Bank as in CC2: transport `after 2s local=3.01,8.64,-1.98 aboard=Ship_45671162 MooredAt=Harbor`; the Crew hold (chunk 128) `was=true dist=6.6 frames=51 moored=Harbor`; toast `18@311675.34`.
- Expected CrewBankLast → `bank total=200 n=2 share=100 captain=<uid>:100 members=-2001:100 skipped=-2005 sum=200`.
  Actual (chunk 129; watcher first change at 311675.31): `bank total=200 n=2 share=100 captain=45671162:100 members=-2001:100 skipped=-2005 sum=200`
- Expected Session D − C: doubloons +100, valueBanked +100, chestsBanked +2, voyagesBanked +1, protectedVoyagesLeft 2 → 1.
  Actual D: `"doubloons":384`, `"valueBanked":384`, `"chestsBanked":5`, `"voyagesBanked":3`, `"protectedVoyagesLeft":1`. So +100, +100, +2, +1, 2→1. (Chunk 129 reuses chunk 125's format string, so its reply labels this read "Session B=". It is Session read D.)
- Expected the Crew read shows `synthPaid -2001 = 283` and no `-2005` key.
  Actual: `"synthPaid":{"-2001":283,"-2004":183}` (members -2001 (3, writable true) and -2005 (3, writable false)); `CargoCount=0`.

CC4, a sink keeps the crew - PASS (chunks 130, 131)
- Expected SinkOwn → `sinking=true`; the toasts contain 13.
  Actual (clock 311709.37): `SinkOwn=sinking=true`; `13@311709.42`
- Expected within 20 s the Crew read shows `role=captain shipFor=Ship_<uid>`.
  Actual: `back=@+16.11 newModel=true berth=3 hull=-25, -0.0000016689300537109375, 110.00001525878906`. The Crew read: `{"crewShipId":"Ship_45671162","live":true,"members":[{"left":3,"writable":true,"key":-2001,"real":false},{"left":3,"writable":false,"key":-2005,"real":false}],…,"role":"captain",…,"shipFor":"Ship_45671162","captainKey":45671162}`. While the ship was down, the read showed `shipFor=nil role=captain` (from +8.25 s), which is "nil while it respawns".
- Expected CrewShipId is unchanged.
  Actual: `CrewShipId seen=[Ship_45671162] changedSamples=0` (sampled every 0.25 s across the 16.1 s).
- Expected the Crew HUD read's marker is `…Ship_<uid>.MastFlag`.
  Actual (Render snippet in the same round): `renderSteppedPerSecond=37 | crewShipId=Ship_45671162 aboard=Ship_45671162 marker=Workspace.Ships.Ship_45671162.MastFlag cargo=false/🧰 2/6 · 🟡 200 ownHelmPrompt=true | adorneeInCurrentModel=true`
- Toasts: `…,13@311709.42,14@311725.45` (14 ShipBack, +16.03 s).

CC4b, a Protected player never lands a hit from his unprotected crew ship - PASS
- Expected state: members -2001 (3, true) and -2005 (3, false); own protectedVoyagesLeft 1; the Steal read `own.protected=false view.protected=false view.left=1`.
  Actual (chunk 132): `own.protected=false view.protected=false view.left=1 protectedVoyagesLeft=1 members=[-2001(3,true),-2005(3,false)]`
- Pier respawn: teleport `landed=-2, 10.5, 106`; `Respawn=Ship_45671162 berth=3`. Apron away: `apron=0, 52, 5000`.
- Expected SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
  Actual: `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`
- Teleport to own-local (-5.5, 8, -5): `goal=-30.5, 8, 105 landed=-30.5, 11, 105 | after 2s local=-5.49,8.64,-5.00 aboard=Ship_45671162 InSafeZone=false`
- Expected the Crew hold (`Ship_<uid>`, CannonPort1.CannonSeat.CannonPrompt) → `was=true`, AtCannon=true; wait 1.5 s.
  Actual (chunk 133): `was=true dist=2.2 frames=15 moored=Harbor`; (chunk 134) `AtCannon=true Gunner=45671162 reach=8 clock=311809.50 | after 1.5s AtCannon=true clock=311811.02`
- Expected AimDown, then Fire up to 3 shots 3.5 s apart, until the Steal read shows `pvp=refused shooter`, with `rival.hull=100`.
  Actual: shot 1 (chunk 135): `renderSteppedPerSecond=36 | AimDown=sent @311824.46 | Fire=sent @311824.77`. Steal read (chunk 136): `pvp="refused shooter" rival.hull=100 own.hull=100 own.protected=false | AtCannon=true`. One shot was enough. Full read: `{"rival":{"protected":false,"cargo":2,"hull":100,"graceLeft":0,"name":"Rival_1","sinking":false,"value":550,"prompt":true,"shieldLeft":0,"key":-1001},"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"view":{"shieldLeft":0,"protected":false,"left":1,"chase":0},"own":{"protected":false,"cargo":0,"hull":100,"graceLeft":0,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":45671162},"onRival":false,"graceArmed":false,"holding":false,"splash":{"readyIn":0,"last":""},"pairLocks":0,"mode":"OpenSea","rivalTier":0,"pvp":"refused shooter"}`
- Expected the toasts contain exactly one 45.
  Actual (chunk 137): `toasts="44,52,52,53,52,53,52,18,44,53,52,18,13,14,45"`. The log holds exactly one 45 (`45@311824.97`, 0.2 s after the Fire).
- LeaveCannon then apron back: `LeaveCannon=sent @311846.78`; (chunk 138) `AtCannon=false Gunner=0 | apron=0, 52, 120`.

CC4c, full, and a Rejoin while crewed - PASS (chunk 139)
- Expected `DH("CrewAddSynth", "<name>", 3, true)` → `… size=4 key=-2006`.
  Actual: `joined captain=45671162 ship=Ship_45671162 size=4 key=-2006`
- Expected `DH("CrewAddSynth", "<name>")` → `refused full`.
  Actual: `refused full`
- Expected `DH("Rejoin", "<name>", G)` → `started`; within 2 s CrewShipId nil and the Crew read shows `role=none`.
  Actual: `Rejoin(G today=20736)=started (0.13s, clock 311887.24)`; `CrewShipId nil @+0.00 | role=none @+0.00`. Crew read taken as soon as both held: `{"crewShipId":"nil","live":true,"members":[],…,"role":"none","synthPaid":{"-2001":283,"-2004":183},"hops":3,…,"shipFor":"Ship_45671162","captainKey":0}`
- Expected: wait for `DataState == "Ready"`; Pier respawn.
  Actual: `DataState=Ready @+0.11 | Pier teleport landed=-2, 10.5, 106 | Respawn=Ship_45671162 berth=3`

CC5, the disband - PASS (chunk 140)
- Expected `DH("CrewAddSynth", "<name>", 3, true)` → `joined captain=<uid> ship=Ship_<uid> size=2 key=-2008`.
  Actual: `joined captain=45671162 ship=Ship_45671162 size=2 key=-2008` (CrewShipId then `Ship_45671162`)
- Expected CrewLeave → `disbanded members=1`.
  Actual (clock 311908.76): `disbanded members=1`
- Expected within 1 s: CrewShipId nil, the Crew read shows `role=none`, and the Crew census reads `crewAttrs=0`.
  Actual: `CrewShipId nil @+0.00 | role=none @+0.00 | census=crewAttrs=0 @+0.00`; Crew `{"crewShipId":"nil","live":true,"members":[],…,"role":"none","synthPaid":{"-2001":283,"-2004":183},"hops":4,…,"captainKey":0}`

CC6 - PASS
- Expected: the console shows no error.
- Actual get_console_output at the end of CC (whole):
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -21.864757537841797, 10.948150634765625, 108.0009536743164 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -21.886661529541016, 10.947219848632812, 107.96366882324219 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -30.5, 11, 105 (fallback; the path to here was NOT tested)
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  ```
- End-of-session toasts (chunk 141): `toasts="44,52,52,53,52,53,52,18,44,53,52,18,13,14,45,52,44,52"`, times `…,45@311824.97,52@311887.16,44@311899.35,52@311908.28`; `crewShipId=nil`; State spy `[0.000|false|3|0][0.000|true|3|0][0.000|false|3|0][0.000|true|3|0][0.000|true|2|0][0.000|false|2|0][0.000|false|1|0][0.000|true|1|0]`.

End of CC
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit / Available DataModels: Edit / Focused DataModel in the viewport: Edit`.
- Cleared and the final Edit-state read (chunk 142): `cleared=[DevSeedJson,DevServerMode] ssAttrs=0 dev=0 helpers=[GameStateBridge(10061),AgentControl(5242)] zone=0, 52, 120 teams=0 parts=306 scripts=52 group=false ostime=1791611165`. That is 50 game scripts plus the 2 helper ModuleScripts. DevNoCollide is not registered.

======================================================================
TALLY
======================================================================
H 7/8, CC 9/9

MISSES
1. H6b, line 1: `DH("GiveChest", "<name>", "Small", 1)` expected `given`, actual `refused`.
   - Severity: HIGH. The doc says "A miss in H is HIGH, for the luau-scripter", so it stays HIGH here.
   - Evidence for the Game Master: the cause is the doc's step order, not the build.
     - Slot 1 still held H5's held-and-restored Small chest (the cargo read just before the op shows it), and devGive refuses a taken slot (CargoService.luau:1525-1526).
     - H6b's remaining lines all passed with that chest on the rack: Rejoin `started`; after 8 s `"rack":[]` and `"floatingOwn":0`; role=none hops=0; no `Main: CrewService.clear failed`.
     - A doc-sync fix would be to give on slot 2, or to drop the give and use H5's chest. That is the Game Master's and the architect's call; this run did not re-run the step and did not touch the game.
   - Console: no line from the op (H7's full console above).

Test-environment notes
- The render gate passed in every round: 33-37 RenderStepped per second, and the Crew holds read frames=50/50/51/15. No VOID, and studio-front2.ps1 was not needed.
- The Assistant's input tool logged `VirtualInput::SendMousePosition: position (293.8, 246.7) hits CoreGUI.` with a TestAutomationUtils stack during H6's ReturnButton click. The click still fired ReturnButton.Activated (stamp 311349.87), and AboardShipId followed 0.06 s later. It is a tool line, not a game line.
- Neither the Assistant's camera-reset line nor the ChartController ChartBeacon infinite-yield warning (#56) appeared in either console read.
- `_G` persists across Server chunks within one Play session (CC1 read back CC0's `_G.M19Probe=311519.01…`). The CrewBankLast watcher relied on it for the "within 1 s" timing of CC2 and CC3.

Observations (outside the expected lines; no verdict, for the Game Master)
- CC4's Crew HUD read shows `cargo=false/🧰 2/6 · 🟡 200` after the respawn, although the rack had been empty since CC3's bank (CargoCount 0). The label is hidden (Visible false), so the text looks stale-while-hidden (CC3's pre-bank 2 chests, 200). Nothing is shown to the player. H3's hidden label read `🧰 0/6 · 🟡 0`.
- A 44 (ProtectedVoyages) followed CC2's bank at +4.0 s, when the crew ship was Protected. None followed CC3's bank, when member -2005 was unwritable and the view read protected=false. That fits the badge rule (the badge shows Protected only when the crew ship is), but the doc names no 44 expectation in CC2 or CC3.
- No 51 (CrewEnded) or 50 reached the captain on CC4c's Rejoin or CC5's disband. Only synthetic members were in those crews, so no client could receive one; the doc expects none.

TWO-CLIENT TOOLING: none
