=== PUBLISHER REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117; Team Create; Edit mode)
Report path: gamemaster/reports/cycle-010/roblox-publisher-verify.md
Architecture: gamemaster/architecture.md
Task: step 8 verification (step 9 of my procedure) for cycle 10 (M3 Customize), after the human publish.
Stage target: universe 10767863521 / place 111785691949117

STAGED
Path: B (human publish in Studio, verified by probe)
Version: 105  (previous 82)
Universe: 10767863521
Place: 111785691949117
Pre-flight: studio c87ff585-7e00-4d85-a79e-58f6e67942be; get_studio_state: Edit only, no play session running.
- Pre-flight chunk (execute_luau, Edit), re-run this call: name=HOLD FAST placeId=111785691949117 gameId=10767863521 teamCreate=true scripts=32 helperScripts=0 parts=165 (raw BasePart scan) spawnLocations=1 agentHelpers=false. placeId/gameId equal the stage pair and this Team Create session is itself the stage place (build-place stage, Route 1).
- script_grep "ProcessReceipt\s*=": no matches (0 handlers).
- search_game_tree ServerStorage: holds exactly ProjectileParts (Cannonball, HolePatch), ShipParts (Figureheads, FlagEmblems) and ShipTemplates (Sloop) — no AgentHelpers, no GameStateBridge, no AgentControl.
- Studio fingerprint (fingerprint.luau, re-run this call through execute_luau Edit, overwritten to gamemaster/reports/cycle-010/studio-fingerprint.json for the record): 32 scripts, all sourceReadable=true; workspaceParts=164, sloopParts=175, agentHelpers=false, voxelKit=false; tags Interactable=14/Goal=1/Checkpoint=3/CameraPoint=4/Buoy=9/Berth=4/Gangplank=4/CourseGate=4; remotes Cannon_Command/Helm_Command/Ship_ReturnRequest/Shipwright_Equip/Ui_Notify; world zones HarborCove 104 + SparringWaters 3 + Shore 30 + BuoyCourse 27 = 164; spawn Workspace.Map.HarborCove.HarborSpawn; collision groups AiShips/Cannonballs/Characters/Default/Gangplanks/LocalCharacter/Ships/SinkingShips, shipsShips=false, charactersShips=false, localCharacterShips=true, shipsGangplanks=false. Matches the pre-publish studio-fingerprint.json the Game Master had already checked 32/32 against the d12aecc mirror; no drift since.
- Mirror committed d12aecc (git status --porcelain -- gamemaster/src-mirror: clean this call; git log -1: d12aecc) — matches the Mirror: line.
- MIRROR GATE PASSED — 32 mirrored script(s), re-run this call (remote-audit 0, exploit-lint 0, content-lint 0, schema-guard v1 hash da333170be26db25, selene 0, stylua 0; blocking 0); equals scripts=32 from the pre-flight chunk.
- roblox-playtester VERDICT: PASS (gamemaster/reports/cycle-010/roblox-playtester.md, 8/8, 0 issues — already recorded in the Task's Mirror gate/Playtest context, unchanged since the earlier STAGE BLOCKED run).
- No CRITICAL or HIGH bugs open (gamemaster/buglist.md: MEDIUM #32 and LOW #28/#29/#30/#31/#33 only, unchanged).
Verification: FINGERPRINT OK — place version 105, 85 script(s) (85 source-readable), workspace parts 164, spawns 1, agentHelpers false -> gamemaster/reports/cycle-010/stage-fingerprint.json.
              STAGE DIFF IDENTICAL — cloud place version 105 (85 script(s)) vs mirror of "HOLD FAST" (32 script(s)): 32 matched, 0 missing, 0 changed, 0 class mismatch, 0 unreadable; cloud extras: 53 (above 0) engine default(s), 0 engine changed, 0 engine unreadable, 0 unexpected; engine layout as expected (StarterPlayer: PlayerModule 51 + RbxCharacterSounds 2, matching v38/v39/v59/v82); no PROVENANCE line (provenance probe --fingerprint --version 105 of 10767863521/111785691949117); studio scripts: 32 matched, 0 differing, 0 unreadable (against gamemaster/reports/cycle-010/studio-fingerprint.json, re-confirmed this call); fields: 0 difference(s) — this covers the Game Master's extra check: tags (Interactable 14 among them), world/zone part counts (HarborCove 104, which holds the FigureheadDisplay plinth — its count is unchanged between Studio and the cloud fingerprint), remotes (Shipwright_Equip:RemoteEvent present), and collision groups on the cloud fingerprint all match Studio's exactly. Cloud fingerprint independently checked (node inspection of stage-fingerprint.json): tags.Interactable=14, remotes include "Shipwright_Equip:RemoteEvent", zones {"HarborCove":104,"SparringWaters":3,"BuoyCourse":27,"Shore":30}, agentHelpers=false, spawns=["Workspace.Map.HarborCove.HarborSpawn"], collision groups identical to Studio's. No GameStateBridge or AgentControl script appears among the 32 matched scripts or the 53 engine defaults. spawns 1; agentHelpers false. placeVersion 105 is above the rollback point (82).
              Build-place stage publish signal: Human publish: done (Aiden, "published and saved") AND Version History: v105 marked Published (Game Master's read, Creator Hub, "September 28, 2026 at 1:02 AM", the newest version, no v106; v104 and older unmarked on page 1). <n>=105 matches the probed version. games API "updated" for universe 10767863521: 2026-09-28T05:02:18.6696947Z (corroboration only — equals v105's 1:02 AM EDT save time and the unchanged "Previous updated" value, confirming the publish marked the existing save Published and created no newer version, as in cycles 7-9).

Rollback: version 82. Path A: none (no Rojo project for Hold Fast; Path A cannot reach STAGED for a build-place stage in any case).
          Path B: Aiden restores version 82 in Creator Hub > place 111785691949117 > Version History (studio_ui).
          Build-place stage: restoring also reverts the team's working place (the HOLD FAST Team Create session the team builds in); restoring is Aiden's call.
Changed since previous stage: M3 Customize — the Shipwright counter and FigureheadDisplay plinth with four free look-slot groups (hull stripe, sails, figurehead, flag with Star/Wave emblems) applied live with a ViewportFrame preview; the first saved player data (PlayerData on HoldFastPlayer_v1, schema v1 + fightComplete, per-load session lock, retries, autosave, BindToClose); a returning player keeps tutorial/fight/look progress with a post-fight beacon. 32 scripts (was 26), 164 Workspace parts (was 159), Sloop unchanged at 175 plus 5 new ShipParts unions. Nothing sold, pick-from-list only, no trading.

WAITING ON AIDEN:
- None
