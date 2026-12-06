=== GAME MASTER DATA DRILLS (cycle 11, Build Order M4 step 7a) ===
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (HOLD FAST, placeId 111785691949117), 2026-09-28. T0 ran in Edit at about 17:13 EDT; the play session ran 17:16-17:41 EDT.
Run by a general-purpose agent acting for the Game Master. The rules held throughout:
- one local Play session (start_stop_play), on the Memory store;
- no Team Test, no save or publish, no Studio setting changed, no script edited;
- no DataStoreService call from execute_luau. Every store read or write went through DevHooks (PeekStore, SeedLock, Rejoin seeds).
- The only Dev attribute set was `DevDayOffset` (T8: 1; T9: 3, then 0, then cleared with nil). It was set in the Server datamodel only.
Player: Partydude896 / 45671162, Ship_45671162 at Berth1.

SETUP
- Pre-check (Edit): `attrs=[] agentHelpers=false devHooks=false scripts=36 strict=36 nonStrict=[]`.
- Helpers: scratchpad/install11.luau was run verbatim through execute_luau (Edit). It returned `AgentHelpers installed: GameStateBridge (10061 bytes), AgentControl (5242 bytes)`.
  - Verified: `AgentHelpers=[AgentControl:ModuleScript,GameStateBridge:ModuleScript] ssAttrs=[] devHooks=false`.
- Fight recorder (Client), armed once, verbatim, right after start: `recorder armed, run 1 toast=true fire=true counter=true`.
  - It kept logging for the whole session (entries up to T14 at 1790631055).

DRILLS: 15/15 PASS
(T12 is a capture, not a pass/fail read. It is counted as a PASS because the capture was taken and the rack cleared.)

T0. The migration, pure (Edit): PASS
- The architecture's chunk, run verbatim, returned exactly:
  `v=2 n=1 a=table inPlace=true maps=table/table/table streakA=20000 idem=true c=table streakC=20000 doub=120 day=20000 streak=2 ver=1 mint=true`

T1. Fresh boot, no Dev attribute: PASS
- First Treasure snippet read (Server), at the first call after start:
  `data=Ready tStep=0 tDone=false doubloons=0 banked=0 owned=Canvas,Crew,Gull,HarborBlue carrying=nil walk=16.0 | moored=Harbor range=Harbor anchor=true cargo=0 value=0 compass= | aboard= local=25.0,8.8,31.9 world=0.0,8.6,232.0 | parts=179 welds=174 shipChests=0 owner=server stripe=HarborBlue port=2e6fb5 | chests=Small/50/spawn/loot@1035(-359,6,-739) Small/50/spawn/loot@1050(-401,6,-739) Small/50/spawn/loot@1090(-380,6,-790) Small/50/spawn/loot@1089(-401,6,-781) Small/50/spawn/loot@1052(-350,6,-760) Small/50/spawn/loot@1073(-410,6,-760) | health=100/100`
- Spawn chests: `spawnChests=6 allOk=true spawnPoints=8`.
  - Each Base has bottom=6.000 and stands 0.25 studs (flat) from its ChestSpawn: ChestSpawn5, 7, 4, 8, 1 and 2.
  - ChestSpawn3 (-380,-730) and ChestSpawn6 (-359,-781) were free.
- `Shipwright_Buy=RemoteEvent Cargo_Drop=RemoteEvent devHooks=true`.

T2. The chain starts: PASS
- Rejoin `{"tutorialComplete":true,"fightComplete":true}` returned "started". The in-call poll read `+0.00 data=Loading tStep=1 tDone=false`, then `+0.09 data=Ready tStep=1 tDone=false`.
- Client Guide read 0.13 s after the Rejoin returned: `GuideChain=Treasure GuideStep=1 GuideCue=World:Gangplank beacon=false tStep=1`.
- Boarded through the Berth1 Bollard BoardPrompt (Client InputHoldBegin/End from 6.8 studs): `aboard=Ship_45671162 local=-0.0,8.6,5.0 compass=Isle`.
- Standing aboard: `cue=World:HelmPedestal`. At the helm stand point, with HelmPrompt in reach: `cue=Button:ActionButton` (rule 3).
- HelmPrompt gave `AtHelm=true cue=Button:AnchorButton chain=Treasure step=1 anchor=true` (rule 4).
  - After AnchorToggle: `cue=Button:SailUpButton` (the anchor was still raising).
  - The ship was not sailed. It was left with the anchor up, which the next Rejoin respawns.
- Note: the Rejoin returns about 0.1 s before DataState reads Ready. The first call returned `data=Loading tStep=0`. The architecture's round-3 line "The Rejoin returns only after join completes" is therefore not literally true, although it held within the T2 window. Every drill below polls after the return.

T3. The gift chest: PASS
- Rejoin with the seed (doubloons 120, stats 1/120/1) returned "started". Reads:
  - `today=20724`;
  - `snap=+0.30 tDone=true doubloons=120 cargo=1 value=100 data=Ready`;
  - PeekStore hit at +6.36 s: `"SCHEMA_VERSION":2`, `"loginDay":20724`, `"upgrades":[]`, `"records":[]`, `"dailyClaims":{"Streak":20724}`, `"doubloons":120`, `"loginStreak":1`, `_lock.at` 1790630322.
- Session: `"dailyClaims":{"Streak":20724}`, `"loginDay":20724`, `"loginStreak":1`, `"outcome":"Loaded"`, `"writable":true`.
- Dev Cargo: `{"held":0,"spawn":6,"floatingOwn":0,"rack":[{"value":100,"typeId":"Streak","slot":1}]}`.
- Recorder: `GiftChest:1@1790630319.92;toast:A gift chest is on your ship! Day 1 ⭐@1790630319.92`. That is 4.03 s after the ship was added at 315.89.
- Rejoin with no seed: `+5.10 data=Ready cargo=0 value=0 doubloons=120 tDone=true`, and Cargo `rack:[]`. Session still has the claim 20724. It reads `dirty=true`, as noted in the step-3 checks.

T4. Buy refusals and the buy: PASS (HIGH drill)
- With the panel closed, the Client fired (9,1), (1,99), (1.5,1), ("1",1), (0/0,1) and (1,5), 0.6 s apart.
  - Before: `doubloons=120 owned=Canvas,Crew,Gull,HarborBlue stripe=HarborBlue`.
  - 1 s after the last fire: `doubloons=120 owned=Canvas,Crew,Gull,HarborBlue stripe=HarborBlue`.
  - Server Session: doubloons 120, ownedCosmetics unchanged.
- The panel was opened with AgentControl.teleport to (-52,5,290) (root -52.0,8.6,290.0), then Client InputHoldBegin/End on Counter.ShipwrightPrompt.
- Reads, about 1 s after each fire:
  - `open ... doubloons=120 ... gui=true`
  - `(1,2) doubloons=120 owned=Canvas,Crew,Gull,HarborBlue stripe=HarborBlue` (refused, silent)
  - `(1,7) doubloons=120 ... stripe=HarborBlue` (refused). The recorder logged `NeedDoubloons:30@1790630383.56;toast:Find 30 more 🟡`.
  - `(1,5) doubloons=70 owned=Canvas,Crew,Gull,HarborBlue,Mint stripe=Mint`. The recorder logged `Bought:nil@1790630384.63;toast:New look! 🎨`.
  - `(1,5)again doubloons=70 ... Mint stripe=Mint` (refused, silent)
- Server: `stripe=Mint port=7fd6b0`.

T5. Save-soon: PASS (HIGH drill)
- PeekStore without any SaveNow: `"doubloons":70`, `"Mint":true`, `"hullPaint":"Mint"`, `_lock.at` 1790630391.
  - The buy fired at 1790630384.55, so the store write was 6.4 s after the buy (whole-second os.time; less than 8 s).
- The PeekStore call itself was made at +12 s. The write is dated by `_lock.at`, as in the step-3 checks. The lock before the buy was the no-seed Rejoin's acquire, at about 1790630338.

T6. Bad numbers: PASS
- `nan=refused negative=refused fraction=refused | session doubloons=70 writable=true | attr=70`.

T7. Bank at the berth, and board from land: PASS (HIGH drill)
- Before: `moored=Harbor anchor=true cargo=0 value=0`.
- `GiveChest=given cargo=1 value=50`.
- Session before the bank: `loginDay=20724 loginStreak=1 dailyClaims={"Streak":20724} doubloons=70`.
- AgentControl.teleport to the BoardPoint WorldPosition gave `local=0.0,8.6,5.0 aboard=Ship_45671162`. The walk legs (3,8,3) and (3,8,-2) read `leg1 ok leg2 ok stand=2.9,8.6,-1.2`.
- BankPrompt hold (Client, 1.1 s): `holdBegin=1790630447.92 holdEnd=1790630449.05`.
  - `hit1=+0.00 doubloons=120 cargo=0 banked=2 (shipChests=1 parts=181)`
  - `hit2=+0.53 shipChests=0 parts=179`
- Server after the fact: `Bank={"lastBankPops":1} | parts=179 welds=174 shipChests=0 owner=server doubloons=120 banked=2 cargo=0`.
- Session after: `loginDay=20724 loginStreak=1 dailyClaims={"Streak":20724}` (unchanged), `doubloons=120 chestsBanked=2 valueBanked=170 voyagesBanked=2`.
- PeekStore: `doubloons=120 chestsBanked=2`, `_lock.at` 1790630455, 6 s after the bank.
- AshorePrompt (0.4 s hold): `ashore=+0.00 world=-0.0,8.6,232.0 d=0.56`. The character then walked to the Berth1 Bollard (6.8 studs) and triggered BoardPrompt: `board=+0.00 aboard=Ship_45671162`. The server confirmed `local=-0.0,8.6,5.0`.
- Rejoin: `ready=+0.10 read=+5.13 data=Ready cargo=0 value=0 doubloons=120 moored=Harbor`, and Cargo `rack:[]`. There was no second gift.

T8. An unsaved session refuses the bank: PASS (HIGH drill; see the note)
- `DevDayOffset=1` (Server), then Rejoin: `today=20725 gift=+0.27 cargo=1 value=125`.
  - Session: `dailyClaims={"Streak":20725} loginDay=20725 loginStreak=2 doubloons=120`.
  - PeekStore showed the claim at +6.67 s: `dailyClaims={"Streak":20725} loginDay=20725 loginStreak=2`, `_lock.at` 1790630522.
  - Recorder: `GiftChest:2`, "A gift chest is on your ship! Day 2 ⭐".
- The character boarded (teleport to the BoardPoint, then the walk legs, `stand=2.9,8.6,-1.3`).
- `SeedLock=unlocked SaveNow=refused data=Unsaved writable=false`. PeekStore then had no `_lock` and doubloons 120. The recorder logged `NotSaved:nil@1790630544.41`.
- BankPrompt hold 1 (1.1 s, holdBegin 1790630552.05) logged nothing and changed nothing: `cargo=1 doubloons=120 banked=2 data=Unsaved`.
- BankPrompt hold 2 (1.3 s, with client listeners): `events=[holdBegan@1790630599.51,triggered@1790630600.51,ppsTriggered:BankPrompt@1790630600.51]`, then `cargo=1 doubloons=120 data=Unsaved`.
  - The recorder logged `NotSavingBank:nil@1790630600.55;toast:Can't bank right now: your progress isn't saving@1790630600.56`, with no `Banked:` entry after it.
- The character was teleported off, then Rejoin: `ready=+0.11 data=Ready cargo=0 doubloons=120`.
  - Session: `writable=true dailyClaims={"Streak":20725} loginStreak=2`.
  - PeekStore: `_lock=true doubloons=120 dailyClaims={"Streak":20725}`.
- Note (test transport, not a game finding): no cause is known for hold 1.
  - Between the two holds nothing in the game changed: the position, the prompt state (`BankPrompt enabled=true`), `moored=Harbor`, `aboard` and `ActionButton "🟡 Bank"` were all the same. Hold 1 had no client listener, so it cannot be told whether the prompt triggered.
  - The first holds in T7 and T14 each triggered normally.
  - The refusal and the "state unchanged" reads hold for both holds.

T9. The day rules: PASS
- `DevDayOffset=3`: `today=20727 Rejoin=started gift=+0.11 cargo=1 value=100 session: loginStreak=1 dailyClaims={"Streak":20727} loginDay=20727`.
- `DevDayOffset=0`: `ready=+0.10 read=+5.12 cargo=0 doubloons=120 session: dailyClaims={"Streak":20727} loginStreak=1`.
- `DevDayOffset` cleared with nil; it read `nil`.

T10. Carry, drop, anti-teleport and death: PASS (HIGH drill; with AgentControl)
- Chest picked: Small/50 uid 5 at (-359,-739), ChestSpawn5, Holder=spawn.
  - Stand point: 5 studs toward FacePoint, flat, (-362.30, 9.6, -734.92). After the teleport the root was 5.91 studs from the Base.
- PickupPrompt (0.7 s hold): `carrying=true walk=12.8 rig=R15`.
  - Server: `Small/50/carried@2.5(-362,8.6,-737)/carry`, `rootIsAssembly=true offsetErr=0.000`.
  - Cargo: `"carrying":{"typeId":"Small","value":50}`.
- Capture of the carry pose: screen_capture returned an image. The frame was saved to `<scratchpad>/c11-drills/t10-carry-r15.png` (1652x1153, PrintWindow).
  - It shows the R15 character from the front-right holding the Small chest at the waist. The DropButton overlaps the chest's front-right corner.
  - The coin glyph renders ("70"), and so does the CargoLabel "0/6 · 0".
- Cargo_Drop: `carrying=false walk=16.0`.
  - Server: `uid5 holder=floating bottom=6.000 pos=-362.3,-735.2 anchored=true prompt=true ForUserId=45671162 carryWeld=false parent=Loot ground=Workspace.Map.TreasureIsle.IsleTier3D`.
  - Cargo: `floatingOwn:1`.
- Picked up again: `dist=3.1 carrying=true walk=12.8 holder=carried`.
- Check (c) ran here (the Died path; see below). After the respawn the character was teleported back and picked the chest up again: `carrying=true walk=12.8`.
- AgentControl.teleport to HarborSpawn while carrying: `root=0.0,8.6,232.0 carrying=true walk=12.8 | holder=carried rootIsAssembly=true offsetErr=0.000 dist=2.55`.
  - Cargo_Drop there: `holder=floating bottom=5.00 pos=0.0,5.5,231.7` (by HarborSpawn). Picked up again: `carrying=true`.
- The character walked to the Berth1 Bollard and triggered its BoardPrompt while carrying: `board=+0.07 local=-0.0,8.6,5.0`.
  - This used the game's own boardTo teleport rather than AgentControl.teleport, so it doubles as check (a).
- Walk legs, then StowPrompt: `stand=2.9,8.6,-1.1 | stowEnabled=true action=📦 Stow | events=[triggered@1790630862.03] -> carrying=true cargo=0 walk=12.8`. The stow was refused silently by the anti-teleport rule.
  - A Cargo_Drop aboard (the auto-stow path) was refused too: `carrying=true cargo=0`, with no notify.
- AgentControl.resetCharacter while carrying aboard: `hit=+0.60 carrying=false walk=16.0`.
  - The chest: `uid5 holder=floating bottom=-0.00 (SeaLevelY=0) localX=12.0 localZ=-1.3 ForUserId=45671162 parent=Loot`. That is 12 studs outboard (OutboardStuds 12) on the root's side.
  - Cargo: `{"held":0,"spawn":6,"floatingOwn":1,"rack":[]}` (no carrying). Ship: cargo=0.

T11. A sink or respawn keeps the rack: PASS
- Rejoin with the seed that clears the claims, with the character on the pier at (0,8.6,232), not aboard, and DevDayOffset nil: `gift=+0.12 cargo=1 value=100`, rack Streak/100/slot 1.
- Dev Respawn: `Respawn=Ship_45671162 ... | +0.00 new ship cargo=1 value=100 chest Streak/100 holder=rack dSlot1=0.25`.
  - The recorder logged `CargoSaved:nil@1790630908.60;toast:Your crew saved your treasure! 🧰`, 0.06 s after the Respawn returned at 908.54.
- Rejoin: `ready=+0.10 read=+5.11 cargo=0 doubloons=120`, rack [].

T12. Captures for the ui-designer: PASS (a capture)
- `GiveChest=given cargo=1 value=400`. Teleport to the BoardPoint, then the legs: `stand=2.9,8.6,-1.2`.
- `PopLid=popped | Gilded holder=rack baseLocal=-0.0,6.5,-17.7 lidC0=(80,0,0)`.
- Camera yaw snippet toward (0,6,-20): `yawToTarget=0.0 pitch=15.0`.
  - The pitch was 15, left by the T10 camera chunk. In that capture the character and the mast hide the rack.
  - A second framing was used: camera at ship-local (5,16,-6), looking at (0,7,-18).
  - That frame was saved to `<scratchpad>/c11-drills/t12-gilded-lid-slot2.png` (1652x1153). It shows the Gilded chest on middle Slot2 with its lid open near upright in the bow-row space, gold strap on top.
- Rejoin (character teleported to the pier first): `cargo=0 shipChests=0`, rack [].

T13. A stored v1 profile migrates: PASS (HIGH drill)
- Rejoin mode "raw" with the v1 seed (`loginDay` 20724, computed in the same call): `Rejoin(raw)=started sessionHit=+0.22 peekHit=+0.02 data=Ready cargo=0 (read +5.00)`.
  - Session: `"outcome":"Loaded"`, `"writable":true`, `"dailyClaims":{"Streak":20724}`, `"loginDay":20724`, `"loginStreak":1`, `"doubloons":120`.
  - PeekStore: `"SCHEMA_VERSION":2`, `"loginDay":20724`, `"upgrades":[]`, `"records":[]`, `"doubloons":120`, `"dailyClaims":{"Streak":20724}`, `_lock.at` 1790631011.
  - Cargo: `rack:[]`. There was no second gift.

T14. A newer profile is never written: PASS (HIGH drill)
- Rejoin mode "raw" with the v3 seed: `Rejoin(raw v3)=started hit=+0.21 data=Unsaved doubloons=999 cargo=0 (read +5.54)`.
  - Session: `"outcome":"Newer"`, `"writable":false`, `"doubloons":999`, `"dailyClaims":[]`, `"loginDay":0`. Cargo `rack:[]`; there was no gift.
  - PeekStore before: `{"stats":{"chestsBanked":1},"tutorialComplete":true,"SCHEMA_VERSION":3,"doubloons":999,"fightComplete":true}`. There was no `_lock`, so nothing was written.
- `GiveChest=given cargo=1 value=50 doubloons=999`. Teleport to the BoardPoint, then the legs: `stand=2.9,8.6,-1.1 action=🟡 Bank`.
- BankPrompt hold 1 (1.1 s): `events=[holdBegan@1790631054.39,triggered@1790631055.37] cargo=1 doubloons=999 data=Unsaved`. The recorder logged `NotSavingBank:nil@1790631055.42;toast:Can't bank right now: your progress isn't saving@1790631055.42`, with no `Banked:`.
- PeekStore before and after a plain Rejoin was identical: `{"stats":{"chestsBanked":1},"tutorialComplete":true,"SCHEMA_VERSION":3,"doubloons":999,"fightComplete":true}`. After the Rejoin: `data=Unsaved doubloons=999 cargo=0 outcome=Newer writable=false`.

REVIEWER CHECKS
- (a) The carry follows a teleport: PASS.
  - Berth1 BoardPrompt while carrying (T10): `(a) assemblyRoot==root: true offsetErr=0.000 walk=12.8`.
  - Exactly as specified, from the IsleLanding BoardPrompt (after the extra sail below, `moored=Isle`, 6.8 studs from the bollard): `(a) true 0.000 walk=12.8 holder=carried aboard=Ship_45671162 moored=Isle`.
- (b) Stow re-roots the chest: PASS (extra segment below).
  - `(b) root==HullRoot:true carryWeld=nil pickupPrompt=nil holder=rack walk=16.0 Carrying=false | dSlot1=0.25 parts=181 welds=175 shipChests=1 owner=server`.
  - Cargo: `rack:[{"value":150,"typeId":"Captain","slot":1}]`.
- (c) The death rule: PASS.
  - Died path:
    - Server-side `Humanoid:ChangeState(Dead)` on the client-owned character did nothing (`health=100 state=Running`, still carrying).
    - The same call from the Client datamodel killed it (`state=Dead health=0`, and `Carrying=false` at +0.13 s).
    - Cargo then read `{"held":0,"spawn":6,"floatingOwn":1,"rack":[]}` (no carrying). The chest read `holder=floating bottom=6.00 ... ForUserId=45671162 carryWeld=false anchored=true`, on the isle ground where the character died.
  - CharacterRemoving path (`LoadCharacter`, T10's resetCharacter aboard): carrying null, floatingOwn 1, `ForUserId=45671162`, at sea level 12 studs outboard.
  - Note for the reviewer's recipe: run ChangeState(Dead) on the Client. On the Server it is a no-op for a player's character.
- (d) Anti-teleport: PASS.
  - The chest was first picked up on the isle, then teleported to HarborSpawn and dropped there (it sits by HarborSpawn, bottom 5.00), then picked up again and boarded at the berth.
  - StowPrompt triggered (`triggered@1790630862.03`) but was refused: `carrying=true cargo=0`. Drop-on-deck was refused the same way. Both were silent.
- (e) Refill: PASS.
  - After the T10 pickup at (-359,-739), a spawn chest appeared at (-359,-781), ChestSpawn6, a never-filled point. Client Loot.ChildAdded logged it at 1790630697.89, about 0.5 s after the pickup; the spawn count was back to 6.
  - 60-s rule, tested afterwards with three spawn pickups in 31 s (each chest dropped at once):
    - A at (-401,-739), ~1790631124.07, refilled at (-380,-730), ChestSpawn3, never filled;
    - B at (-350,-760), refilled at (-359,-739), the T10 point, by then over 60 s old;
    - C at (-380,-790): nothing was ready, so the count stayed at 5 (`start +41.7 s after A: n=5`) until `change at +60.66 s after A: n=6`, when (-401,-739) refilled. That is A's own point, 60 s after its pickup.
- (f) Boot console: PASS. get_console_output at boot returned exactly `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`. There was no `TreasureSpawner:` line and no `CourseService: gate check failed`.
- Money double-tap corroboration: PASS. It ran after T9, with doubloons 120, after teleporting to the Counter and opening the panel (`gui=true`).
  - `r:FireServer(1,6); r:FireServer(1,6)` in one chunk. 1 s later: `doubloons=70 owned=Canvas,Crew,Gull,HarborBlue,Mint,Plum plumCount=1 stripe=Plum`.
  - The recorder logged one `Bought:nil@1790630663.02`. Server Session: doubloons 70.

EXTRA SEGMENT (for (a) as specified and for (b); after T14, in the same session)
- Rejoin raw `{"SCHEMA_VERSION":2,"doubloons":0,"tutorialComplete":true,"fightComplete":true}`: `data=Ready tStep=1 tDone=false doubloons=0 cargo=0 compass=Isle outcome=Loaded writable=true`.
- Boarded at Berth1 and took the helm (`AtHelm=true`). AnchorToggle: `anchor up after 2.1 s`. SailUp: `SailNotch=1`.
- Steering chunk, MODE "isle", verbatim; three calls:
  1. `timeout after 45 s ... dist=117 ... Speed=12.0`;
  2. `timeout ... recoveries=1 dist=222`. Between calls 1 and 2 the ship passed the mooring point, rounded the isle's east side and reached (-352,-854), near MinZ -900, heading 182;
  3. `stuck after 25 s, presses=10, recoveries=4, close=1 dist=77 ... Speed=0.0`, pinned at about (-328,-686).
- That position is 76 studs from IsleMoorPoint, inside MoorStuds 80. `range=Isle`; SailDown and AnchorToggle gave `anchor=true moored=Isle range=Isle tStep=3`.
- LeaveHelm, the legs to the hatch, then AshorePrompt: root (-380.0,7.6,-697.0), the Ashore landing.
- Captain/150 uid 15 at (-380,-730) was picked up. The ship was 68 studs (flat) from it.
- character_navigation to the Board stand point (-378.5,7.5,-680), then the IsleLanding BoardPrompt while carrying: `board=+0.00 local=-0.0,8.6,5.0`. This is (a).
- Legs to the hatch, then StowPrompt: `triggered@1790631647.69`, `carrying=false walk=16.0 cargo=1 value=150`. This is (b). tStep then read 5.

CONSOLE (the whole session; every line)
- Boot: the Memory mode line only.
- Intended warnings:
  - T6: `update refused ... doubloons was missing or not a finite number` once, and `... doubloons clamped to 0` twice;
  - T8: `lock missing or taken for Partydude896; this session stops saving`;
  - `reconciled the profile of Partydude896: ...` four times: T13 (raw v1), T14 (raw v3) twice, and the extra segment's raw v2;
  - `profile from a newer build (v3) for Partydude896; shown, never written` twice: the T14 load and the T14 plain Rejoin.
- 20 `[AgentControl]` prints: 19 teleports and 1 resetCharacter.
- There was no script error. The fraction probe still says "clamped to 0", as noted before.
- At Stop there was no new line and no "release cut by close".

FINDINGS FOR THE GAME MASTER (none is a drill miss)
1. MEDIUM, a Part A risk (walkthrough/tooling, not game code): the steering chunk's "isle" mode can overshoot between calls.
   - Call 1 timed out 117 studs from IsleMoorPoint at 12 studs/s. The agent's round trip was long enough for the ship to pass the point unwatched and wrap around the isle.
   - The chunk later returned "stuck" at 77 studs. Mooring only worked because 77 is inside MoorStuds 80.
   - computer-player Part A step 3 runs the same chunk and expects "isle reached".
   - Suggested for the architect: lower the sail, or stop within about 150 studs, before returning "timeout" in isle and home mode, or give those modes a longer SECONDS.
2. LOW, a tooling note: the first T8 BankPrompt hold (InputHoldBegin/End from execute_luau) produced nothing. The same hold with listeners fired and refused correctly. It is not attributable to game code. Watch for it in Part A; the computer-player clicks ActionButton instead.
3. INFO for the architect: DevHooks Rejoin returns about 0.1 s before DataState reads Ready (`+0.00 data=Loading`, then `+0.09 data=Ready`). The round-3 line "The Rejoin returns only after join completes" should say to poll.
4. INFO for the reviewer: check (c)'s `ChangeState(Dead)` must run on the Client datamodel. On the Server it is a no-op for a player's character.
5. Also seen, as in step 3: Session `dirty=true` after the no-seed and raw Rejoins.

END STATE
- Stop: start_stop_play(false) returned "Game Stopped". get_studio_state read `Current Studio Mode: Edit` with only Edit available.
- Dev attributes: DevDayOffset was set only in the Server datamodel and was cleared there in T9.
  - The Server's ServerStorage held only the game's own `PlayerDataMode=Memory` at the end.
  - Edit ServerStorage has no attributes.
- scripts/Uninstall.luau (Edit) returned `AgentHelpers removed (2): GameStateBridge, AgentControl`.
- Final Edit read: `agentHelpers=false devHooks=false ssAttrs=[] scripts=36 strict=36 nonStrict=[]`. This is the same as the pre-check.

TEST TRANSPORTS USED (designed, reported)
- AgentControl.teleport 19 times: HarborSpawn, the Counter, the BoardPoint WorldPosition, chest stand points. AgentControl.resetCharacter once (T10).
- Client InputHoldBegin/End on these prompts: BoardPrompt (Berth1, IsleLanding), HelmPrompt, ShipwrightPrompt, BankPrompt, AshorePrompt, StowPrompt, PickupPrompt.
- The ship-local walk (Under-way walk logic) for the deck legs. character_navigation twice: to the Berth1 bollard area, and to the isle Board stand point.
- Helm_Command fired from the Client for AnchorToggle, SailUp/Down, RudderCenter and LeaveHelm, exactly as the HelmPanel buttons fire it.
- The steering chunk, MODE "isle", verbatim, 3 calls.
- The Camera yaw snippet once. Two camera CFrame chunks for the captures.
- Client-side `Humanoid:ChangeState(Dead)` once, a drill write for check (c). A server-side attempt was a no-op.
- The Fight recorder, armed once.
