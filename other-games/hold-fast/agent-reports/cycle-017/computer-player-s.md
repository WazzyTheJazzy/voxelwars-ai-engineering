=== TEST REPORT ===
Cycle: 17
Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-017/computer-player-s.md
Architecture: gamemaster/architecture.md
Task: computer-player call S (Build Order "M5c Steal (cycle 17)" step 7, call S): play "Steal walkthrough (M5c1, cycle 17)" on a lit Studio open-sea server. Board a Studio rival ship at sea, take its best chest, carry it to your own ship, stow it and bank it.
Walkthrough: Steal walkthrough (M5c1, cycle 17). Goal: steal Rival_1's best chest, carry, stow, bank. Win signal: Players.<name>.Doubloons == 400 within 5 s of the bank, and after DH("SaveNow") DH("PeekStore", <UserId>) shows "doubloons":400, "robberies":1, "voyagesBanked":1, "chestsBanked":1, "protectedVoyagesLeft":0.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): `Players.Partydude896` attribute `Doubloons` = 400 (100 + 400 x 75 x 100 // 10000), and the PeekStore line after SaveNow with doubloons 400, robberies 1, voyagesBanked 1, chestsBanked 1, protectedVoyagesLeft 0.
- Observed (Server, round 28, after the BankPrompt hold; player Partydude896, UserId 45671162):
  - Server read: `Doubloons=400 leaderstats/attrs ChestsBanked=1 CargoCount=0`.
  - Server watcher stamps (read-only listeners on `Ship_45671162.HoldHatch.BankPrompt` and a 0.05 s poll of the player's Doubloons attribute, os.clock):
    `92353.63 BankPrompt HoldBegan` / `92354.62 BankPrompt HoldEnded` / `92354.62 BankPrompt Triggered` / `92354.66 Doubloons 100->400`.
    So the credit landed 0.04 s after the hold completed (the hold itself lasted 0.99 s), well inside 5 s. The first read after the bank was 8.6 s later (MCP turnaround) and read 400, so the 5-s window is proven by the stamps, not by that late read.
  - SaveNow, then PeekStore (same chunk): `SaveNow=saved`; PeekStore fragments, verbatim: `"stats":{"robberies":1,"voyagesBanked":1,"timesRobbed":0,"protectedVoyagesLeft":0,"shipsSunk":0,"chestsBanked":1,"valueBanked":100}` and `"doubloons":400`.
- Match: yes (all five proof values).
- Game responded: BankPrompt triggered, Doubloons 100 -> 400, own ship `CargoCount=0` and the Steal read `own.cargo=0 own.value=0`, toasts `41,43,18` (Client Toast read), HUD `DoubloonLabel "🟡 400"` (screenshot ScreenCapture_1 also shows 400 and "Go ashore").
- Pre-session state: fresh. Edit read before start: ServerStorage attributes `DevSeedJson` (G) and `DevServerMode=OpenSea`, helpers installed, HarborSafeZone at (0, 52, 120). Step 1 read after start: Doubloons 100, `mode=OpenSea`, `own.protected=true`, no `rival` key, `DataState=Ready`. Not a won state.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0.0, 8.6, 232.0) -> (-1.99, 7.64, 106.67), 125.3 studs)
- user_keyboard_input: WORKS (round 2: W held 1 s, (-1.99, 7.64, 106.67) -> (-2.16, -1.20, 90.95), 18.0 studs; it walked off the pier end into the water, InWater=true, no damage)
- Mode used: BOTH. `# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH`. character_navigation for the pier, gangplank, deck, and the water; keys for the rail jumps (A or D plus Space), the last studs to the stand point (W), and every prompt (E: ClimbPrompt x2, StealPrompt, StowPrompt, BankPrompt).
- Rounds spent on movement diagnosis: 7 (round 3 returning to the pier after the audit; rounds 10-12 after navigation climbed the ladder truss, issue #1; rounds 14-16 after "Path Blocked" at the stand point). The 2 audit rounds count in the budget.
- AgentControl fallbacks: - None (no moveTo, teleport, resetCharacter or setWalkSpeed; every deck, pier and water leg was walked).

ROUTE TAKEN:
- Planned: HarborSpawn -> Pier1 -> DH Respawn berth 3 -> apron away -> SpawnRival (port) -> Berth3 gangplank -> own deck (6, 8, 0) -> port rail (-9, 8, 0), jump -> Rival_1.LadderStarboard, E -> stand point rival-local (3, 8, -13) -> hold E 2.3 s -> jump from the starboard rail -> Ship_<UserId>.LadderPort, E -> hatch stand point own-local (3, 8, -2), hold Stow -> apron back -> hold Bank -> Proof.
- Actual (HarborCove only, no zone time-boxed, every step completed in order):
  - Step 1 (round 0, start): render gate `renderSteppedPerSecond=15`; Toast log arm `toasts armed, run 1`; Steal read `{"last":"","cargo":{"floatingFor":[],"synth":[],"rack":[]},"own":{"protected":true,"cargo":0,...,"prompt":false,...},"onRival":false,...,"mode":"OpenSea","pvp":""}` (no `rival` key); `DataState=Ready`; DH Mode `mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`. Console: four lines, no error.
  - Step 2 (rounds 1-4): nav to Pier1, then at (-1.77, 7.64, 105.18): `Respawn=Ship_45671162 berth=3`, HullRoot (-25, 0, 110); `preApron inSafe=true`; apron away `CFrame.new(0, 52, 5000)`; `postApron inSafe=false`.
  - Step 3 (round 5): `SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`; at +0.51 s `"rival":{"protected":false,"cargo":2,...,"value":550,"prompt":true,...,"key":-1001}`, `own.prompt=false`, `own.protected=true`. Rival HullRoot (-64.99, 0, 110).
  - Step 4 (round 7): character_navigation to (-19, 8.6, 110), which crossed Berth3.Gangplank (Part at (-11.5, 4.5, 110), 6 x 1 x 8). Read: own-local (6.99, 8.64, -0.28), `AboardShipId=Ship_45671162`.
  - Step 5 (rounds 8-13): nav to the port rail, own-local (-8.24, 8.64, -0.49); A + Space for 1.8 s -> swam to (-49.87, -1.21, 109.58), `inWater=true`. Nav to `Workspace.Ships.Rival_1.LadderStarboard` made the character CLIMB the TrussPart to its top: (-53.03, 7.47, 109.92), rival-local (11.85, 7.64, -0.12), `InWater=false`, `onRival=false`, `AboardShipId=""`, distance to ClimbPrompt 8.7 (MaxActivationDistance 8): issue #1. D held 0.7 s dropped me into the water (-43.5, -1.18, 109.8); nav to the water point (-51.5, -1, 110) -> (-49.13, -1.20, 109.60), 4.9 from the prompt; E held 0.6 s (prompt HoldDuration 0.3). Steal read: `onRival=true`, `InWater=false`, `AboardShipId=""`, rival-local (-0.01, 8.63, 5.01). (The read ran right after the key release; the 3-s window was not stamped.)
  - Step 6 (rounds 14-17): nav to the exact stand point (-62.13, 8.6, 97.0) returned `Path Blocked`; nav to (-61, 8.6, 101) worked (rival-local (3.64, 8.64, -8.27)), then W held 0.28 s -> rival-local (3.64, 8.63, -13.68), 5.06 from StealPoint (StealPrompt MaxActivationDistance 6). Render in the same chunk: `renderSteppedPerSecond=15 clock=92220.5`. Prompt read, verbatim: `action=true/🧰 Grab ashore=true cannonP1=true cannonS1=true bail=false steal=nil carrying=nil`. Optional Client read: `stealPromptEnabled(client)=true`.
  - Step 7 (round 18): E held 2.5 s (StealPrompt HoldDuration reads 2.0). Server read about 7 s later (`shieldLeft` 293): `Carrying=true`, `"rival":{"protected":false,"cargo":1,"hull":100,"name":"Rival_1","sinking":false,"value":150,"prompt":false,"shieldLeft":293,"key":-1001}`, `"last":"grabbed uid=8"`, `"carrying":{"percent":100,"uid":8,"typeId":"Gilded","stolenFrom":-1001}`, `"own":{"protected":false,...}`, `"onRival":true`, `"pairLocks":1`. Toast read `41,43`.
  - Step 8 (rounds 19-21): from rival-local (3.64, 8.63, -13.68) D + Space (0.45 s then jump) -> swam to (-38.91, -1.15, 96.17), `Carrying=true`, `inWater=true`. Nav to the water point (-39, -1, 109); E held 0.6 s on LadderPort.ClimbPrompt -> own-local (0.02, 8.64, 5.01), `AboardShipId=Ship_45671162`, `Carrying=true`.
  - Step 9 (rounds 22-24): nav to (-22, 8.6, 108) -> own-local (2.62, 8.64, -1.07). Render `renderSteppedPerSecond=16` and Face (HoldHatch) in the same round; StowPrompt `enabled=true/📦 Stow`, hold 0.3. E held 0.7 s. Read: `Carrying=false CargoCount=1 CargoValue=300`; Steal read `"cargo":{...,"rack":[{"personal":false,"stolenFrom":-1001,"typeId":"Gilded","slot":1}]}`, `"own":{"cargo":1,...,"value":300,"prompt":true,...}`, rival `cargo` still 1.
  - Step 10 (round 25): apron back `CFrame.new(0, 52, 120)`: `InSafeZone=true after 0.17 s`, `Mode(-25,110)=inSafe=true`. Pre-move `InSafeZone=false`.
  - Step 11 (rounds 26-28): render `renderSteppedPerSecond=16 clock=92349.3` and Face; client read `action=true/🟡 Bank`, `bankEnabled(client)=true`; E held 1.4 s. Proof as in GOAL VERIFICATION. Toasts `41,43,18`.
  - Step 12: `start_stop_play false` -> `Game Stopped`; `get_studio_state` -> `Current Studio Mode: Edit`, `Available DataModels: Edit`.

ROUND BUDGET:
- Rounds used: about 28/30 (counting each action plus its read as one round; a few stand-alone reads are folded in) | wall clock: about 8 min of 25 (Edit pre-flight os.time 1791391156 to stop-confirm os.time 1791391626 = 470 s) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 7 / 0

DEATHS: 0 total
- Health 100/100 at every read; isAlive never false. Falling off the pier end (round 2) and every rail jump were harmless.

WHAT WORKED:
- The whole steal loop with real keys and walked legs: ClimbPrompt on the rival's starboard ladder and on my own port ladder; StealPrompt hold; the grab (`Carrying=true`, `last=grabbed uid=8`, Gilded `stolenFrom=-1001`, `percent=100`, rival cargo 2 -> 1, rival prompt false); the carry across open water (`Carrying` stayed true through two swims and one ladder); StowPrompt on my rack (`CargoCount=1`, `CargoValue=300`, `stolenFrom=-1001` kept on the rack row); the apron-back safe-zone flip in 0.17 s; BankPrompt paying exactly 400 (100 + 300) with the credit stamped 0.04 s after the hold ended; SaveNow and PeekStore agreeing with the Proof on all five values.
- `own.protected` flipped true -> false on the grab, and PeekStore `protectedVoyagesLeft` reads 0 (seed default 3, spent by the steal, as the Proof expects). `robberies` 0 -> 1 and `voyagesBanked` stayed 1, `chestsBanked` stayed 1, `valueBanked` stayed 100: a stolen-chest bank counts as a robbery, not a voyage, matching the drill (TH11).
- Toasts 41 (GrabbedChest), 43 (ProtectionOver) and 18 (Banked) arrived in the specified order. The DoubloonLabel read "🟡 400".
- Console clean of game errors; no StealService, CargoService or BankService line; GameStateBridge recentErrors 0 (read at the proof).
- Render gate: 15 (start), 15 (step 6 Prompt read), 16 (step 9 stow), 16 (step 11 bank). No hold or read was VOID.

BUGS FOUND:
- Issue #1 (LOW): the ladder TrussPart is climbable by walking, and the top of the ladder is out of the ClimbPrompt's reach.

Issues Found:
#1 [LOW]: Rival_1.LadderStarboard (a TrussPart) is climbed by walking into it, and its top is 8.7 studs from the ClimbPrompt (reach 8)
Location: Workspace.Ships.Rival_1.LadderStarboard (TrussPart, centre (-54.0, -1.15, 110.0)) and its child ClimbPrompt (MaxActivationDistance 8, HoldDuration 0.3, key E). The same build applies to Ship_<UserId>.LadderPort, which I did not walk into.
Expected: Walkthrough step 5: navigate to the ladder and press E; within 3 s `onRival=true`, `InWater=false`.
Actual: character_navigation to the ladder's instance path made the avatar climb the truss physically. It stopped at (-53.03, 7.47, 109.92), rival-local (11.85, 7.64, -0.12), humanoid state Running, `InWater=false`, `onRival=false`, `AboardShipId=""`, 8.7 studs from the ClimbPrompt (reach 8), so E could not fire. I dropped back into the water (D held 0.7 s), swam to (-49.13, -1.20, 109.60) (4.9 from the prompt) and pressed E there: `onRival=true`, rival-local (-0.01, 8.63, 5.01).
Impact: a player who walks into the ladder (the natural move) climbs to a ledge about 1 stud under deck height where the prompt is out of reach and they are not "aboard". It cost 3 rounds here. Not tested: whether the avatar can step from that ledge onto the deck without pressing E (it would then stand on the rival with `onRival=false`, so the StealPrompt state is unknown); nothing in this run shows a bypass of the steal rules.
Fix: world-builder (or luau-scripter if the prompt is the lever) - decide the intended entry: either place the prompt so the ladder top is inside its 8-stud reach (or raise MaxActivationDistance), or make the truss non-climbable so E is the only way up; then re-probe both ladders by walking into them and stepping from the top onto the deck.

Notes (not issues):
1. Walkthrough step 5 transport. character_navigation to the ladder's instance path climbs the truss (issue #1). What worked: swim to a water point about 5 studs from the ladder base, e.g. (-51.5, -1, 110) for Rival_1.LadderStarboard and (-39, -1, 109) for Ship_45671162.LadderPort, then hold E 0.6 s.
2. Walkthrough step 6 stand point. character_navigation to the exact stand point (rival-local (3, 8, -13), world (-62.13, 8.6, 97.0)) returned `Path Blocked`. That point is at the Capstan footprint (the drill's note 1 recorded the avatar settling at (2.95, -12.99)). A reachable route: nav to world (-61, 8.6, 101) (rival-local (3.64, 8.64, -8.27)), then W held 0.28 s, ending at rival-local (3.64, 8.63, -13.68), 5.06 from StealPoint. The StealPrompt reach is 6, so the hold worked from there. Architect: the walkthrough could name this approach point.
3. Step 7 timing not sampled. The Server read after the grab came about 7 s later (`shieldLeft` 293, so not within 1 s); the expected `rival.shieldLeft` 295..300 and the "toast 43 within 6 s" were therefore not sampled. 43 was present, in order after 41, at that first read. The drill (TH4) has the same limit; the code sends 43 on a 4 s delay.
4. Step 5's "within 3 s" read (`onRival=true`) likewise ran right after the key release, not stamped.
5. StealPrompt.HoldDuration reads 2.0 (the walkthrough and Terms hold 2.3 s); I held 2.5 s and it fired.
6. Store vs attribute: PeekStore after the bank shows `"graduated":false` while the player's `Graduated` attribute reads true (snapshot, seed G sets neither a graduated field nor changes it). No expectation in this walkthrough covers it, and routing here is `Stay/StudioOff`. For the M5g live script (L0 "A has banked at least once there (graduated)") the Game Master may want to confirm that a profile persists `graduated` as intended.
7. Round 2's keyboard audit walked me off the pier end at z of about 100 into the water: harmless, expected for a W hold from the pier's end.
8. DevHooks use beyond the Terms' list, all read-only: `DH("Mode")` at step 1, `DH("Mode", -25, 110)` before and after each apron move (steps 2 and 10). The Server watcher (a `shared` table plus a polling thread and Triggered/HoldBegan/HoldEnded listeners on the BankPrompt) wrote no instance, attribute or leaderstat; it ended with play. The apron was moved only at steps 2 and 10, exactly as written (Edit read after stop: HarborSafeZone (0, 52, 120)).

Console: clean. Read at start (round 0) and after the bank (round 28), the same four lines both times: `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`, `[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-`, `[HF-M5] Join u=45671162 load=Loaded wait=0.0 route=Stay/StudioOff`, `[HF-M5] Hint u=45671162 ids=0 listed=0`. No AgentControl line (no fallback used), no StealService, CargoService or BankService line.
Screenshots: 1 taken (ScreenCapture_1, round 28, after the bank), 0 timed out. It drew the HUD only (DoubloonLabel 400, "Go ashore", compass 000, Speed 0); the 3D viewport was white (the known display-state behaviour), so no eye saw the scene. None at round 1 (render-gate read 15 instead); no verdict rests on a picture.
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes (ServerStorage.AgentHelpers has GameStateBridge and AgentControl). Dev attributes `DevSeedJson` and `DevServerMode` are untouched; the Game Master clears them.

PLAY SESSION STOPPED: yes (start_stop_play is_start false; get_studio_state reads Edit, Available DataModels: Edit)
