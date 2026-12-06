=== GAME MASTER SESSIONS H AND P (cycle 18, Build Order "M5c2 Splash and chase (cycle 18)" step 6, batch 1 of 2) ===
2026-10-08, about 15:40-15:48 EDT (os.time 1791488396-1791488908). Studio d88416d3-2b7a-4711-bc30-418385938fed (HOLD FAST, placeId 111785691949117, Team Create). Build: mirror 18a (cf6c006): review PASS x3, playtester PASS 8/8, ui-designer done.
Local Play only (start_stop_play). No Team Test, no save, no publish, no script edit. No instance was created or destroyed in Edit. Only the Dev attributes below were set and cleared.

RESULT: H 6/6 PASS, P 7/7 PASS. No MISS, no VOID. One test-environment note on P1's toast line (see P1 and Notes 1).

Setup
- get_studio_state before anything: `Current Studio Mode: Edit / Available DataModels: Edit`.
- Edit read at the start: `ss=[] ws=[] rs=[] helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) zone=0, 52, 120 today=20734 ostime=1791488396`.
  - ServerStorage held no attributes. The helpers were installed, and they are still installed at the end.
- Player: Partydude896, UserId 45671162 (read on the Server).
- `<today>` = 20734. It was computed in the same call as each seed: H's Edit call, P's Edit call, and P5's Server chunk (GP).
- Timing: os.clock (the Server and Client share it in local Play) and os.time. DistributedGameTime appears as an extra field only; no verdict depends on it.
- Memory store in both sessions (`PlayerData: mode Memory`).
- The display hold was already running (Game Master). RenderStepped read 31-36 in every Render run, never at or below 15, so studio-front2.ps1 was not run.

Transports used (reported)
- DevHooks: Steal, Mode (plain and with x, z), GiveChest, Cargo, SaveNow, PeekStore, Respawn, SpawnRival (port), Rejoin (GP).
- AgentControl.teleport: 2x in H, 5x in P. Each prints `[AgentControl] teleport Partydude896 -> … (fallback; the path to here was NOT tested)`. No resetCharacter.
- Client:
  - the Render snippet (verbatim; its return string extended with `clock=`, and once with `gameTime=`) as each session's gate and in the same round as every hold, read, key press and the bank;
  - the Toast log arm (cycle-16 Terms, verbatim) and the Toast read;
  - the State spy (verbatim) in H;
  - the StealView read (verbatim) 3x in H and 3x in P; the Hint read (verbatim) 1x;
  - Face (verbatim) with `own.HoldHatch` + the T7 BankPrompt hold, in one chunk (H4, P6); Face with `own.CannonPort1.CannonSeat` + the force-hold with `FORCE = false` (verbatim), in one chunk (P5);
  - the Steal hold (verbatim) 1x (P3);
  - the Fire snippet: Fire 2x (P5), LeaveCannon 1x (P5). AimDown was never needed;
  - `Cargo_Drop:FireServer()` 1x (P4), followed in the same chunk by a Carrying poll;
  - H2's two 50-shot FireServer loops (verbatim);
  - user_keyboard_input F x3 (H3).
- Apron moves (Server datamodel, during P only): P2 away, P6 back. Stopping play discarded them; Edit reads HarborSafeZone 0, 52, 120 after each session.
- Test aids beyond the doc (read-side, play datamodel only, gone at stop):
  - Server wrapper chunks with os.clock stamps and polling loops (H6's Cargo poll);
  - a Client `Ui_Notify` stamp listener writing `<index>@<os.clock>` to the player attribute M5ToastTimes (the cycle-17 precedent), in both sessions;
  - in P only: a Client Steal_State stamp listener (player attribute M18StateTimes, `[shieldUntil|protected|left|chase]@clock`) and a ShieldBadge watcher (M18BadgeTimes: Visible and CountLabel.Text changes with os.clock). These are client-local player attributes; none matches the census patterns (^Chase, ^Shield, ^Protected, ^Grace), and they never replicate to the server;
  - in P5, after each verbatim Fire, a Client impact watcher in the same chunk: it records the new ball under Workspace.Projectiles, its `Impact` attribute and position, and whether that position lies in Rival_2's bounding box (+1 stud). It writes nothing;
  - in P1, one Client read of `ShipHud.Toast` (the HUD toast label) to settle the 44 line (Notes 1).

======================================================================
SESSION H, Harbor parity: 6/6 PASS
======================================================================
Dev attributes set in Edit before play:
`today=20734 ostime=1791488412 jsonOk=true attrs=1 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20734,"loginStreak":1,"dailyClaims":{"Streak":20734,"Chart":20734},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}]` (G; no DevServerMode)
start_stop_play → `Game Started`.
Render gate: `renderSteppedPerSecond=36 clock=189208.69 gameTime=9.97` (pass).
Toast log arm: `toasts armed, run 1`. State spy: `state armed`. Stamps: `stamps armed clock=189222.26`.

H1 - PASS
- The read came at Server gameTime 23.82 (well past 8 s after join).
- Expected `DH("Steal", "<name>")` → `dark`. Actual: `Steal=dark`.
- Expected census → `steal=0 point=0 attrs=0 playerAttrs=0 carrier=false`. Actual: `census=steal=0 point=0 attrs=0 playerAttrs=0 carrier=false`.
- Full Server line: `name=Partydude896 uid=45671162 clock=189222.41 gameTime=23.82 DataState=Ready mode=Harbor | Steal=dark | census=steal=0 point=0 attrs=0 playerAttrs=0 carrier=false | Doubloons=100 ship=Ship_45671162 berth=1 hull=-24.99995231628418, -5.960464477539063e-08, 199.99998474121094`
- Render (same round): `renderSteppedPerSecond=35 clock=189231.76`.
- Expected StealView read → `splash=false fill=1.00 ready=false key=false bound=false badge=false count= fillOn=false shield=1.00 chase=false uid=nil hints=[]`.
  - Actual: `splash=false fill=1.00 ready=false key=false bound=false badge=false count= fillOn=false shield=1.00 chase=false uid=nil hints=[]` (identical).
  - SplashButton's children: `ButtonStroke:UIStroke,CooldownFill:Frame,Corner:UICorner,KeyLabel:TextLabel,MinTouchSize:UISizeConstraint,PressScale:UIScale,ReadyRing:Frame,SplashLabel:TextLabel`. The PressScale UIScale is there, as expected.
- Expected after 10 s, M18State reads "". Actual: `M18State="" clock=189236.93` (the spy was armed at about 189209-189210, so about 27 s later).

H2, the refusal - PASS
- Console before (baseline, 4 lines): `PlayerData: mode Memory …`, `[HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-`, `[HF-M5] Join u=45671162 …`, `[HF-M5] Hint u=45671162 ids=0 listed=0`.
- Expected Crew_Splash x50 → `sent 50`. Actual: `sent 50`.
  - Expected: get_console_output has no new line (no "invocation queue", no StealService). Actual: the same 4 lines, no new line.
  - Expected `DH("Steal", "<name>")` → `dark`. Actual: `clock=189260.04 Steal=dark`.
  - Expected: M18State reads "", and the census is unchanged. Actual: `M18State="" clock=189260.18`; `census=steal=0 point=0 attrs=0 playerAttrs=0 carrier=false` (unchanged from H1).
- Steal_State FireServer x50 → `sent 50`. Record any console line: none. The console stayed at the same 4 lines (re-read after the burst and again after H4 and H6). No queue warning, so no precedent note is needed.

H3 - PASS
- Render (same round): `renderSteppedPerSecond=34 clock=189275.65`.
- F pressed three times (user_keyboard_input: keyPress F, wait 500 ms, keyPress F, wait 500 ms, keyPress F) → `Success`.
- Expected: the StealView read is unchanged. Actual: `splash=false fill=1.00 ready=false key=false bound=false badge=false count= fillOn=false shield=1.00 chase=false uid=nil hints=[]` (identical to H1).
- Expected: no toast. Actual: `toasts="" times="" M18State="" clock=189285.33`.

H4, bank parity - PASS
- Expected GiveChest Small 1 and Captain 2 → `given` twice. Actual: `give1=given give2=given`, cargo `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1},{"value":150,"typeId":"Captain","slot":2}]}`.
- SaveNow: `save=saved`. PeekStore A: `"doubloons":100`, `"stats":{"robberies":0,"voyagesBanked":1,"timesRobbed":0,"protectedVoyagesLeft":3,"shipsSunk":0,"chestsBanked":1,"valueBanked":100}` (also loginDay 20734, loginStreak 1, dailyClaims {"Streak":20734,"Chart":20734}).
- Teleport to the hatch stand point (3, 8, -2) on your ship: `teleport goal=-22.044757843017578, 11.0324125289917, 198.06336975097656 | after 2s local=2.98,8.64,-2.01 aboard=Ship_45671162`.
- Render (same round): `renderSteppedPerSecond=36 clock=189308.78`. Face (`own.HoldHatch`) + T7 hold, one chunk.
- Expected: the toasts contain 18 and no 44 or 45, and Doubloons reads 300.
  - Actual: `faced bankPromptEnabled=true holdEnd=189310.32 | @+1.5 toasts="18" times="18@189310.28" Doubloons=300`.
- SaveNow: `save=saved`. PeekStore B: `"doubloons":300`, `"stats":{"robberies":0,"voyagesBanked":2,"timesRobbed":0,"protectedVoyagesLeft":3,"shipsSunk":0,"chestsBanked":3,"valueBanked":300}`; Cargo after: `"rack":[]`.
- Expected B − A: exactly doubloons +200, valueBanked +200, chestsBanked +2 and voyagesBanked +1, with protectedVoyagesLeft 3 unchanged.
  - Actual: doubloons 100→300 (+200), valueBanked 100→300 (+200), chestsBanked 1→3 (+2), voyagesBanked 1→2 (+1); protectedVoyagesLeft 3→3. Every other field of B equals A except `_lock.at`.

H5 - PASS
- Expected: the console shows no StealService or StealView line.
- Actual get_console_output at the end of H (whole):
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=Harbor reason=StudioDefault live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -22.044757843017578, 11.0324125289917, 198.06336975097656 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  ```

H6, despawn parity - PASS
- Expected `DH("GiveChest", "<name>", "Small", 1)` → `given`. Actual: `give=given`, cargo `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]}`.
- Pier respawn: teleport `goal=-2, 10.5, 106`, root after 2 s `-2.006591796875, 7.637939453125, 105.994873046875`.
  - Expected `Ship_<UserId> berth=3`. Actual: `Respawn=Ship_45671162 berth=3 (0.03s) respawnClock=189331.42 hull=-25, 0, 110`.
- Expected within 3 s: `DH("Cargo", "<name>")` shows exactly one rack row, typeId Small at slot 1.
  - Actual: `found=@0.03 {"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":50,"typeId":"Small","slot":1}]} | misses=0`.
- Expected: the toasts contain 22. Actual: `toasts="18,22" times="18@189310.28,22@189331.51"` (22 at +0.09 s after the Respawn).

End of H:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit / Available DataModels: Edit`.
- Cleared in Edit: `cleared H attributes; attrs=0 [] helpers=2 zone=0, 52, 120 ostime=1791488568`.

======================================================================
SESSION P, the Protected view: 7/7 PASS
======================================================================
Dev attributes set in Edit before play (after H's were cleared):
`today=20734 ostime=1791488605 jsonOk=true attrs=2 [DevSeedJson={"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20734,"loginStreak":1,"dailyClaims":{"Streak":20734,"Chart":20734},"ownedCosmetics":{"Mint":true,"Plum":true,"Lemon":true},"loadout":{"hullPaint":"CoralRed"},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1}}; DevServerMode=OpenSea] zone=0, 52, 120` (G)
start_stop_play → `Game Started`.
Render gate: `renderSteppedPerSecond=31 clock=189406.18 gameTime=13.39` (pass).
Toast log arm: `toasts armed, run 1`. Stamps (toast, state, badge): `stamps armed clock=189406.45 gameTime=13.66`.

P1 - PASS (the third line is judged from the HUD toast label; test-environment note)
- Server read at gameTime 19.45: `DataState=Ready | Mode=mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`.
- Expected: the Steal read has `own.protected=true` and `view.protected=true view.left=3 view.chase=0 view.shieldLeft=0`.
  - Actual: `Steal={"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"view":{"shieldLeft":0,"protected":true,"left":3,"chase":0},"own":{"protected":true,"cargo":0,"hull":100,"graceLeft":0,"name":"Ship_45671162","sinking":false,"value":0,"prompt":false,"shieldLeft":0,"key":45671162},"onRival":false,"graceArmed":false,"holding":false,"splash":{"readyIn":0,"last":""},"pairLocks":0,"mode":"OpenSea","pvp":""}`.
- Render (same round): `renderSteppedPerSecond=36 clock=189423.52`.
- Expected StealView read: `splash=false bound=false badge=true count=3 fillOn=false chase=false`.
  - Actual: `splash=false fill=1.00 ready=false key=false bound=false badge=true count=3 fillOn=false shield=1.00 chase=false uid=nil hints=[]`.
- Expected: within 20 s of join, the toasts contain 44.
  - Toast read at 189423.75 (gameTime 30.95): `toasts="" times="" stateTimes="" badgeTimes="init visible=true count=3@189406.45"`.
  - HUD toast label, read at 189444.35: `TextLabel visible=false | text=Protected voyages left: 3 🛡️`. That is Content.Messages 44 (ProtectedVoyages) with arg 3. Nothing else could have set that text: it was the session's only Ui_Notify, and no other message carries "{arg}" = 3 here.
  - So the 44 reached this client before the stamp listener was armed (189406.45, gameTime 13.66), which is at most 13.7 s after join. That is within 20 s. The verbatim log was armed at gameTime about 13.4-13.6, just after the toast: StealService delays the session's first ProtectedVoyages by Steal.VoyagesToastDelaySeconds (12) from the first push at join, and this session's render gate returned at gameTime 13.39.
  - P5 reproduces the same path with the log already armed: the new 44 lands +12.42 s after its Rejoin.
  - Verdict: PASS, judged from the HUD label, in the spirit of the cycle-16 Toast read rule ("judge from the console" when the log missed). If the Game Master requires log evidence for this line, it is a test-method miss (the arm came after a 12 s toast), not a game miss. See Notes 1.

P2 - PASS
- Pier respawn: root `-2, 7.637939453125, 106`; expected `Ship_<UserId> berth=3`, actual `Respawn=Ship_45671162 berth=3 hull=-25, 0, 110`.
- Apron away: `Mode(-25,110) before=inSafe=true | apron=0, 52, 5000 | after=inSafe=false`.
- Expected SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
  - Actual: `SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
- Teleport to the stand point, wait 2 s: `stand goal=-61.91859817504883, 10.880865097045898, 96.94647979736328 local=3.02,8.64,-12.99 onRival=true rival.prompt=true own.protected=true serverObjectText="" clock=189471.16`.
- Render (same round): `renderSteppedPerSecond=36 clock=189480.02`.
- Expected the Hint read → `hint=Ends your protection 🛡️` (step 0e's glyph, CHOSEN "🛡️"). Actual: `hint=Ends your protection 🛡️`.
- Expected the Server read of `workspace.Ships.Rival_1.RackBase.StealPoint.StealPrompt.ObjectText` → "". Actual: `serverObjectText="" clock=189484.92`.

P3 - PASS
- Render (same round): `renderSteppedPerSecond=35 clock=189495.28`.
- Expected the Steal hold (Rival_1) → grabbed. Actual: hold → `enabled=true`. Server at 189511.93: `Carrying=true`, `"last":"grabbed uid=8"`, `"carrying":{"uid":8,"typeId":"Gilded","percent":100,"stolenFrom":-1001,"since":14.1}`, `rival` `"cargo":1,"shieldLeft":285,"prompt":false`, `pairLocks":1`.
  - The grab time is 189497.83 (the 41 stamp, and `since` 14.1 at 189511.93 agrees).
- Expected: the toasts contain 41, then 43 within 6 s.
  - Actual: `toasts="41,43" times="41@189497.83,43@189501.77"`. 43 came 3.94 s after 41.
- Expected within 1 s: `view.protected=false view.left=0`.
  - The Steal_State push `[0.0|false|0|0]@189498.00` came 0.17 s after the grab. The Server Steal read (taken at +14.1 s, after the MCP turnaround) shows `"view":{"shieldLeft":0,"protected":false,"left":0,"chase":0}` and `own.protected=false`. The view field is the last push, so it held from 189498.00.
- Expected within 1 s: the StealView read shows `badge=false`.
  - The badge watcher shows `visible=false@189498.00` (0.17 s after the grab).
  - Render (same round as the read): `renderSteppedPerSecond=35 clock=189513.04`. StealView read: `splash=false fill=1.00 ready=false key=false bound=false badge=false count=3 fillOn=false shield=1.00 chase=false uid=nil hints=[]`.
  - Note: `count=3` stays in the hidden badge's CountLabel. StealView's refreshBadge returns before touching the count once the badge is hidden, so the stale digit is invisible. That is cosmetic only, and the expected line does not name count.

P4 - PASS
- Client, on the rival deck (`local=3.02,8.64,-12.99`, `carrying=true`): Cargo_Drop:FireServer() (a reported transport) at 189522.74.
- Expected `Carrying=false`. Actual: Client `Carrying=false firstFalse=+0.11`; Server at 189528.84 `Carrying=false`.
- Expected `cargo.floatingFor["-1001"]=1`. Actual: `"cargo":{"floatingFor":{"-1001":1},"synth":[],"rack":[]}`, `rival.cargo=1`.
- Expected: the toasts contain 42. Actual: `toasts="41,43,42" times="41@189497.83,43@189501.77,42@189522.85"`.

P5, ProtectedShot - PASS
- GP, built in the Server chunk: `{"tutorialComplete":true,"fightComplete":true,"doubloons":100,"loginDay":20734,"loginStreak":1,"dailyClaims":{"Streak":20734,"Chart":20734},"stats":{"chestsBanked":1,"valueBanked":100,"voyagesBanked":1,"protectedVoyagesLeft":3}}`.
- Expected `DH("Rejoin", "<name>", GP)` → `started`. Actual: `Rejoin GP=started @189534.91`.
- Expected within 20 s: the toasts contain a new 44.
  - Actual: `found=44@189547.33 (+12.42 after Rejoin)`; `toasts="41,43,42,44"`.
  - State pushes: `[0.0|false|0|0]@189535.10[0.0|true|3|0]@189535.34`. The badge came back: `visible=true@189535.34`.
- Pier respawn: `berthBefore=1 | pier root=-1.991455078125, 7.637939453125, 105.998779296875 | Respawn=Ship_45671162 berth=3 hull=-25, 0, 110`. The apron was still away: `Mode(-25,110)=inSafe=false`.
- SpawnRival (port): `rival=Rival_2 key=-1002 tier=0 cargo=2 value=550 inSafe=false`. Steal read: `own.protected=true view.protected=true view.left=3 pvp=""`.
- Teleport to own-local (-5.5, 8, -5), wait 2 s: `ownLocal=-5.48,8.64,-5.00 own.protected=true rival=Rival_2 rival.hull=100 pvp="" AtCannon=nil`.
- Render (same round): `renderSteppedPerSecond=35 clock=189577.77`.
- Face (`own.CannonPort1.CannonSeat`) + force-hold (`FORCE = false`), one chunk. Expected → AtCannon=true. Actual: `faced | was=true | holdEnd=189578.37 | AtCannon=true @+0.5`.
- Wait 1.5 s: Fire 1 came at 189591.07, 12.7 s after the seat.
- Expected: Fire (AimDown and up to 3 shots, 3.5 s apart, as V5) until `pvp=refused shooter`. The toasts contain exactly one 45.
  - Fire 1: `sent fire1 clock=189591.07 | balls=1 ball kind=World at=+0.39 pos=-55.9,5.9,101.0 inRivalBox=true nearest=Barrel(0.9) | AtCannon=true rivalHull=100 toasts="41,43,42,44,45" times="…,44@189547.33,45@189591.43"`.
  - Server at fire 1 + 7.15 s: `pvp="refused shooter" rival.hull=100 own.protected=true view.protected=true view.left=3 AtCannon=true`.
  - Shot 1 met the line, so no AimDown and no further shot was sent ("up to 3"). One 45, at +0.36 s after the Fire.
- Expected: one more Fire 3.5 s later that reaches the hull → still `refused shooter`, and still exactly one 45.
  - Fire 2: `sent fire2 clock=189611.45 (fire1 +20.38) | balls=1 ball kind=World at=+0.25 pos=-56.0,5.1,101.0 inRivalBox=true nearest=Barrel(1.0) | AtCannon=true rivalHull=100 toasts="41,43,42,44,45" times="…,44@189547.33,45@189591.43"`.
  - Server at fire 2 + 13.60 s: `pvp="refused shooter" rival.hull=100 own.protected=true AtCannon=true`.
  - The ball landed on Rival_2 (Impact "World" at the rival's deck, inside its bounding box, 1.0 stud from its Barrel; a refused PvP hit is parked as World by ProjectileService). The toast log still holds exactly one 45.
  - Spacing note: fire 2 came 20.38 s after fire 1, not 3.5 s, because of MCP turnaround and the Server read between them. It is still inside Steal.ProtectedShotToastSeconds (30), so "still exactly one 45" tests the once-per-30-s rule as intended.
- LeaveCannon: `LeaveCannon sent=189625.13 | @+1.0 AtCannon=false`.

P6, a protected bank - PASS
- Expected GiveChest Small 1 → `given`. Actual: `give=given`.
- Apron back: `apron=0, 52, 120 Mode(-25,110)=inSafe=true`.
- Hatch stand point: `hatch local=3.02,8.63,-2.01 | own.cargo=1 own.protected=true view.left=3 Doubloons=100`.
- Render (same round): `renderSteppedPerSecond=33 clock=189651.31`. Face (`own.HoldHatch`) + T7 hold, one chunk.
- Expected: the toasts contain 18, then 44 within 6 s.
  - Actual: `faced bankPromptEnabled=true holdEnd=189652.83 | 18@189652.79 44@189657.02 (44-18=4.23) | toasts="41,43,42,44,45,18,44"`, Doubloons=150.
  - State push `[0.0|true|2|0]@189652.98`.
- Expected `view.left=2`. Actual (Server, 189668.56): `"view":{"shieldLeft":0,"protected":true,"left":2,"chase":0}`, `own.protected=true`.
- Render (same round): `renderSteppedPerSecond=36 clock=189669.73`.
- Expected StealView read `count=2`. Actual: `splash=false fill=1.00 ready=false key=false bound=false badge=true count=2 fillOn=false shield=1.00 chase=false uid=nil hints=[]`.

P7 - PASS
- Expected: the console shows no error.
- Actual get_console_output at the end of P (whole), with no error and no warning:
  ```
  PlayerData: mode Memory (in-memory store, Studio only; nothing persists)
  [HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -61.91859817504883, 10.880865097045898, 96.94647979736328 (fallback; the path to here was NOT tested)
  [HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff
  [HF-M5] Hint u=45671162 ids=0 listed=0
  [AgentControl] teleport Partydude896 -> -2, 10.5, 106 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -30.49079132080078, 10.963850021362305, 104.93280029296875 (fallback; the path to here was NOT tested)
  [AgentControl] teleport Partydude896 -> -21.978286743164062, 10.974902153015137, 107.93325805664062 (fallback; the path to here was NOT tested)
  ```

End of P:
- start_stop_play false → `Game Stopped`; get_studio_state → `Current Studio Mode: Edit / Available DataModels: Edit`.
- Cleared in Edit: `cleared P attributes; ssAttrs=[] dev=0 HarborSafeZone=0, 52, 120 helpers=GameStateBridge(ModuleScript,10061),AgentControl(ModuleScript,5242) rivalCarrier=false shipsFolder=false … ostime=1791488908`.
  - That chunk's `parts=307` counted Terrain. D0's own count (Terrain excluded) was re-run: `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=true | terrainIsBasePart=true`.

======================================================================
FINAL EDIT STATE
======================================================================
- get_studio_state: Edit (only the Edit DataModel).
- ServerStorage has no Dev* attribute (no attribute at all; dev=0).
- HarborSafeZone is at 0, 52, 120.
- The helpers are still installed: ServerStorage.AgentHelpers holds GameStateBridge (10061 bytes) and AgentControl (5242 bytes).
- Workspace has 306 parts (D0 count), prompts 29, tags unchanged. No RivalCarrier and no Ships folder in Edit.

======================================================================
TALLY
======================================================================
H 6/6, P 7/7.
MISS list: none. (No row met the HIGH rule for session H.)
VOID list: none. RenderStepped read 31-36 in every same-round Render run.

Notes (test environment and test method; no game finding)
1. P1's toast line: the verbatim Toast log was armed about 13.4-13.6 s into the server, after StealService's first ProtectedVoyages. That toast is scheduled Steal.VoyagesToastDelaySeconds (12 s) after the join push, so the log read "". The HUD toast label proves the 44 arrived (`Protected voyages left: 3 🛡️`) before gameTime 13.66, and P5 proves the same path in the log (+12.42 s after its Rejoin). I judged the line PASS from the label. Suggested drill fix for the architect: P1 should arm the Toast log before the render gate's 1 s count (or in the same chunk), or measure 44 against a Rejoin, as P5 does. Otherwise a normal 10-13 s gate makes this line a race.
2. P3's hidden ShieldBadge keeps CountLabel "3" (StealView.refreshBadge returns before updating the count once the badge is hidden). It is invisible, and no expected line names it. It is mentioned only so that a later read of `count=` on a hidden badge is not mistaken for a stale view.
3. P5's "3.5 s later" second Fire came 20.38 s after the first, because of MCP turnaround and a Server read. It stayed inside the 30 s ProtectedShot window, so the once-only check holds. "Reaches the hull" was proven by a read-only Client impact watcher (the ball's Impact attribute and position, inside Rival_2's bounding box). `pvp` alone cannot show a second refusal, because `_lastPvp` was already "refused shooter".
4. The Assistant's camera-reset lines did not appear in either session: Face, the Steal hold and the Hint read each restore CameraType inside their own chunk. The ChartController "Infinite yield … ChartBeacon" warning (LOW #56) did not appear either.
5. The HOLD FAST window was never found minimized. Every Render read was 31-36, and studio-front2.ps1 was not run. No application was launched, and no window was typed into or clicked except through the Studio MCP.
6. H2's Steal_State burst produced no console line, so there is no queue-warning precedent note.
