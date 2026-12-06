=== SCRIPTER REPORT ===
Cycle: 18
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117; Team Create; Edit)
Report path: gamemaster/reports/cycle-018/luau-scripter-fix1.md
Architecture: gamemaster/architecture.md (24,873 lines at commit 44234d2; Script Modifications "Cycle 18 fix round 1" 7370-7557, FX1-FX7 fences at 7386/7391/7395/7400/7438/7472/7529; changelog "Fix round 1 (cycle 18)" 1579-1650; Build Order "Fix round 1 re-run" 20745, step 1 20747-20753, step 3 20755-20769)
Mode: B targeted fixes (fix round 1: bug #63 HIGH, session SP's SP1/SP3/SP5 MISS, one root cause)
Task: apply FX1-FX7 to ServerScriptService.Services.StealService only, against mirror 18a (cf6c006); every other script byte-identical; no new remote, attribute, Balance/Content row, part or GUI; DevNoCollide never registered in Edit.

Method:
- Precondition (before any write), Studio equals mirror 18a: `50 scripts; PARITY equal=48/50 expected=48; remotes=13 helpers=true DevNoCollide=false groups=[Default,Ships,Gangplanks,Characters,LocalCharacter,Cannonballs,SinkingShips,AiShips] G=nil`. All 48 rows of the committed gamemaster/src-mirror/.mirror-manifest.json matched by path, class, bytes and djb2, StealService among them at 52673 / 2408715700. The two non-matching rows are the Game Master's play-test helpers (ServerStorage.AgentHelpers.GameStateBridge 10061/3149319076 and AgentControl 5242/2448839790). They are not in the manifest, and I did not touch them (see ISSUES #2).
- Build: a Node splice script (scratch c18fx1/build.mjs) took mirror 18a's StealService.luau and lifted each FX block from architecture.md by its fence line number, so nothing was retyped. Every anchor was asserted to occur exactly once, and every replaced region was asserted to sit on the doc's mirror-18a line range:
  ```
  FX1 header: anchor once at mirror line 17
  FX2 services: anchor once at mirror line 20
  FX3 constants: anchor once at mirror line 56
  FX4 rivalSpotBlocked: region once, mirror lines 902-931 (30 lines) replaced by 35 lines
  FX5+FX6 carrierGroupReady + buildCarrier: region once, mirror lines 990-1041 (52 lines) replaced by 86 lines
  FX7 devRaidCarry: region once, mirror lines 1158-1170 (13 lines) replaced by 16 lines
  base 52673 bytes 1425 lines -> 55165 bytes 1472 lines
  ```
  The layout puts FX5 directly before the buildCarrier comment, with one blank line on each side, after `local STOW_MODE = "stow"`. The built file is byte-identical (`cmp`) to the design verifier's fix-1 scratch build (c18design/fix1/src/ServerScriptService/Services/StealService.luau).
- Diff against mirror 18a: 11 hunks, 52 added/changed lines and 5 removed/changed lines, all inside FX1-FX7. Top-level functions: 63 after, 62 before. 59 are byte-identical, 3 changed (rivalSpotBlocked, buildCarrier, devRaidCarry), 1 is new (carrierGroupReady) and none is gone. The byte-identical ones include unbindShip, dropCarrier, placeCarrier, devRaidMe, StealService.dev, devSpawnRival, onSplash, carriesFrom, onHeartbeat, pushStates and StealService.init.
- Format and check:
  - StyLua 2.5.2 `--check` (gamemaster/stylua.toml): exit 0;
  - Selene 0.29.0 (gamemaster/selene.toml, run from gamemaster/): `0 errors 0 warnings 0 parse errors`;
  - full Foreman mirror-gate on a scratch copy of the whole 48-script tree (mirror 18a plus the new StealService, with foreman.json, selene.toml, stylua.toml and releases/.schema-snapshot.json): PASSED, 0 findings (verbatim under VERIFICATION).
  - The repo was not touched: `git status --short` is empty except for this report.
- Write: execute_luau (Edit) in two calls, both checked:
  - Stage call: the 11 line hunks (2902 bytes), put in `_G.__c18fx1` and proved on arrival by bytes and FNV-1a.
  - Apply call, in this order:
    1. require the live Source to equal mirror 18a (52673 bytes, djb2 2408715700);
    2. rebuild the Source from the staged hunks;
    3. require bytes, FNV-1a and djb2 to equal the local StyLua-checked file;
    4. compile it with `loadstring` (never called; compiling registers nothing);
    5. measure the headroom and refuse below +30;
    6. assign `.Source` exactly once, then read it back. `_G.__c18fx1` was cleared afterwards.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Services.StealService (ModuleScript, 1425 -> 1472 lines; 52673 -> 55165 bytes; FNV-1a 3578810036 -> 3094900827, djb2 2408715700 -> 3038689267) — FX1-FX7 (fix round 1, bug #63 HIGH): the Studio-only RivalCarrier goes into the DevNoCollide collision group, which collides with no group and is registered at first use in Studio only, through RaidMe "carry". rivalSpotBlocked also excludes `_rivalCarrier.model`. Line counts are newline counts, so the mirror manifest's `lines` will read 1473. [rewrite: one whole-Source assignment built from mirror 18a; 11 hunks]

REMOTES:
- None (no remote added, removed or changed; Crew_Splash's handler onSplash and Steal_State's single FireClient site are byte-identical)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None (no part, GUI, remote, tag or attribute. No collision group exists in Edit: `IsCollisionGroupRegistered("DevNoCollide")` reads false before and after the write. The registered groups are still Default plus Main's 7.)

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- #63 [HIGH] ServerScriptService.Services.StealService. All seven edits are verbatim from the architecture fences, and every line not named here is byte-identical to mirror 18a:
  - FX1 (header): two comment lines after the `-- ops RaidMe "carry", …` line (mirror :17). VERIFIED: Source lines 18-19; script_grep `DevNoCollide` hit at line 18.
  - FX2 (services): `local PhysicsService = game:GetService("PhysicsService") -- [cycle 18 fix round 1] carrierGroupReady only`, after HttpService (:20). VERIFIED: Source line 23.
  - FX3 (constants): `CARRIER_COLLISION_GROUP = "DevNoCollide"` and `DEFAULT_COLLISION_GROUP = "Default"`, after GRABBED_PREFIX (:56). VERIFIED: Source lines 60-61; script_grep `DevNoCollide` hit at line 57 (grep numbering skips blank lines).
  - FX4 (rivalSpotBlocked): the region :902-931 is replaced. The comment now says the RivalCarrier is not an obstacle, and `local carrier = _rivalCarrier` / `if carrier ~= nil then table.insert(exclude, carrier.model) end` sits before OverlapParams. VERIFIED: Source 907-941. Its only caller is devSpawnRival (`rivalSpotBlocked(` hits: 910 = the definition, 966 = the call in devSpawnRival), which is called only from StealService.dev (1374). No Workspace name lookup: the exclusion reads `_rivalCarrier`.
  - FX5 (carrierGroupReady, new): inserted before the buildCarrier comment (:990). Its first statement is `if not RunService:IsStudio() then return false end`. Registration, the pair writes and the check all sit inside one pcall. The check covers Default, the group itself (it is registered before GetRegisteredCollisionGroups is read) and every registered group, and the result is `ok and ready == true`, so it fails closed. VERIFIED: script_read 1000-1030, verbatim.
  - FX6 (buildCarrier): the region :990-1041 is replaced. The comment is rewritten, the EvaluateStateMachine comment is corrected, and `part.CollisionGroup = CARRIER_COLLISION_GROUP -- [cycle 18 fix round 1]` sits in the one BasePart loop over `model:GetDescendants()`. That loop also covers the `rig=min` root, which is a descendant of model. VERIFIED: Source 1032-1085; `CollisionGroup =` has exactly 1 hit in StealService, at 1081 (the dummy's parts).
  - FX7 (devRaidCarry): the region :1158-1170 is replaced. `if not carrierGroupReady() then return "refused carriergroup" end` is its first statement, before buildCarrier and devRaidMe, so a false answer builds and grabs nothing. VERIFIED: Source 1202-1217; `carrierGroupReady` hits at 23 (FX2 comment), 1006 (definition) and 1206 (the only call); `buildCarrier(` hits at 1037 (definition) and 1209 (the only call, in devRaidCarry); `devRaidCarry(` hits at 1205 (definition) and 1377 (the only call, in StealService.dev, after its IsStudio error and its `_live` return).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - The write returned its own read-back, equal to the local file:
    ```
    StealService: staged 1/1 ok len=2902 fnv=1924265595 hunks=11
    WROTE ServerScriptService.Services.StealService len=55165 fnv=3094900827 djb2=3038689267 lines=1472 first=--!strict class=ModuleScript | StealService compile=true max=+74 (+75 fails: [string "--!strict..."]:1427: Out of local registers when trying to allocate devRay: exceeded limit 200) | DevNoCollide registered=false
    ```
  - script_read 1440-1472 ends `ShipRegistry.onShipDespawning(unbindShip)` / `ShipRegistry.onShipRespawned(onRespawned) -- [cycle 18] …` / `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / `` / `return table.freeze(StealService)`.
  - End-of-run read: `END StealService len=55165 djb2=3038689267 | DevNoCollide=false | RivalCarrier in Workspace=0 | _G.__c18fx1=nil | RunMode=false`.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No remote code changed. Added lines contain `OnServerEvent 0`, `FireClient 0` and `FireAllClients 0`. Whole file before -> after: `OnServerEvent 1->1`, `FireClient( 2->2`. Scratch gate remote-audit: `{"handlers":10,"callers":10,"purchaseRegions":0}`, 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - Nothing is sold. No purchase code was touched.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - onSplash is byte-identical, so `RateLimiter.allow(player, SPLASH_KEY)` stays first and `_live` second. The fix adds no handler.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  - No DataStore code touched. Added lines contain `PlayerData 0`, and the StealService `PlayerData.update` count is 0->0. PlayerSchema (2245/389928830) and PlayerData (57582/119306000) are byte-identical. Scratch schema-guard: version 2, hash 36631f4f719c5d56, equal to the snapshot, 0 findings.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The only new literals are the spec's two group-name constants (FX3) and the reply string "refused carriergroup". StealService has `loadstring 0`. No Balance or Content change.
- [x] Instances proved with search_game_tree / inspect_instance
  - No instance was created. The whole-place listing (below) and the D0 read prove the tree is unchanged.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - No line comes from this run. My chunks print nothing and raised no error.
  - The log holds only the Game Master's earlier SP drill play trace: `PlayerData: mode Memory …`, `[HF-M5] Boot mode=OpenSea reason=StudioAttribute live=true harbor=-`, `[HF-M5] Join …`, `[HF-M5] Hint …`, eleven `[AgentControl] teleport Partydude896 -> … (fallback; the path to here was NOT tested)` lines, and one Assistant `execute_luau changed camera type … Resetting` line.
  - get_studio_state: `Current Studio Mode: Edit; Available DataModels: Edit`. No play session was started.
- [x] Re-run step 1, the listing (whole place after the write):
  ```
  50 scripts; PARITY equal=48/50 expected=48; remotes=13 helpers=true DevNoCollide=false groups=[Default,Ships,Gangplanks,Characters,LocalCharacter,Cannonballs,SinkingShips,AiShips] G=nil
  BAD:
  ServerStorage.AgentHelpers.GameStateBridge ModuleScript 10061 3149319076 (not in manifest)
  ServerStorage.AgentHelpers.AgentControl ModuleScript 5242 2448839790 (not in manifest)
  ```
  - That is 48 build scripts plus the 2 Game-Master helpers (the same 2 rows, with the same hashes, as before the write), and 13 remotes.
  - The 48 expected rows are mirror 18a's manifest with only the StealService row set to 55165/3038689267. So the 47 untouched scripts carry mirror 18a's bytes and djb2, row for row. Among them:
    - Main 29504/2615511116, CargoService 64644/1452482249, StealRules 9004/2934831967, HullService 25787/3434481530;
    - StealView 12485/700835823, PlayerSchema 2245/389928830, PlayerData 57582/119306000, BoardingService 27479/4253042577;
    - ProjectileService 6602/1927583660, DeckFollow 12389/379552847, GuideTrail 56860/2405616272, Balance 39666/1688087207, Content 29449/4257584893.
- [x] Re-run step 1, D0, the same reading before and after the write: `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=true`. `parts=306` as required; `helpers=true` is the Game Master's helpers (ISSUES #2).
- [x] Re-run step 1, script_grep (StealService lines only):
  ```
  DevNoCollide:
  Path: ServerScriptService.Services.StealService | Line: 18 | -- [cycle 18 fix round 1] The Studio RivalCarrier sits in DevNoCollide, a collision group registered at first
  Path: ServerScriptService.Services.StealService | Line: 57 | local CARRIER_COLLISION_GROUP = "DevNoCollide" -- [cycle 18 fix round 1] Studio only: collides with no group
  RegisterCollisionGroup:
  Path: ServerScriptService.Main | Line: 110 | 		local ok, err = pcall(PhysicsService.RegisterCollisionGroup, PhysicsService, groupName)
  Path: ServerScriptService.Services.StealService | Line: 955 | 			PhysicsService:RegisterCollisionGroup(group)
  carrierGroupReady:
  Path: ServerScriptService.Services.StealService | Line: 22 | local PhysicsService = game:GetService("PhysicsService") -- [cycle 18 fix round 1] carrierGroupReady only
  Path: ServerScriptService.Services.StealService | Line: 948 | local function carrierGroupReady(): boolean
  Path: ServerScriptService.Services.StealService | Line: 1144 | 	if not carrierGroupReady() then
  ```
  - StealService counts: DevNoCollide 2, RegisterCollisionGroup 1 (Main's hit is pre-existing; Main is byte-identical), carrierGroupReady 3.
  - The grep line numbers skip blank lines. The Source lines are 18/60, 1013, and 23/1006/1206.
- [x] Re-run step 1, IsCollisionGroupRegistered: `game:GetService("PhysicsService"):IsCollisionGroupRegistered("DevNoCollide")` reads false after the write (`DevNoCollide=false`), and still false at the end of the run.
- [x] S1 (cycle 17's chunk verbatim, on a StealRules:Clone()): `0 failed `
- [x] S1c18 (verbatim, on a clone): `0 failed `
- [x] Step-3 kid-safety grep list over the live StealService Source (plain find, per line; Source line numbers):
  ```
  Explosion 0
  ApplyImpulse 0
  AssemblyLinearVelocity = 0
  AssemblyAngularVelocity 0
  BodyVelocity 0
  BodyForce 0
  LinearVelocity 0
  VectorForce 0
  AlignPosition 0
  TakeDamage 0
  .Health = 0
  BreakJoints 1 [1066]
  ChangeState 0
  PlatformStand 0
  .Sit = 0
  TextBox 0
  SetAttribute 2 [416,417]
  FireAllClients 0
  CollisionGroup = 1 [1081]
  PivotTo 1 [1111]
  loadstring 0
  task.wait 0
  RegisterCollisionGroup 1 [1013]
  CollisionGroupSetCollidable 1 [1020]
  ```
  - BreakJoints 1066 is the pre-existing `fallbackHumanoid.BreakJointsOnDeath = false` on the Studio fallback dummy, a property and not a call; it was mirror :1023.
  - SetAttribute 416/417 are the pre-existing makePrompt lines `prompt:SetAttribute(NOT_OWN_SHIP_ATTRIBUTE, true)` / `(WHEN_EMPTY_HANDED_ATTRIBUTE, true)`, unchanged.
  - PivotTo 1111 is placeCarrier's dummy move, byte-identical.
  - In the diff's added lines: Explosion, ApplyImpulse, AssemblyLinearVelocity, AssemblyAngularVelocity, BodyVelocity, BodyForce, LinearVelocity, VectorForce, AlignPosition, TakeDamage, `.Health =`, BreakJoints, ChangeState, PlatformStand, `.Sit =`, TextBox, SetAttribute, FireAllClients, FireClient, PlayerData, `task.`, WaitForChild, `Character`, `workspace:FindFirstChild`, GetTagged and loadstring all count 0.
  - The only CollisionGroup write is 1081, inside buildCarrier's loop over the dummy model's descendants. No player character's CollisionGroup is written; BoardingService, DeckFollow and Main are byte-identical.
- [x] StealService.init's Harbor return still sits just after the Crew_Splash connect (script_read):
  ```
  1445→	-- [cycle 18, M5c2] On EVERY server, before the Harbor return: a Harbor server rate-limits Crew_Splash and
  1446→	-- drops it at `_live` (nothing queues unhandled, nothing is written).
  1447→	Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)
  1448→	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
  1449→		return -- Harbor: nothing binds (every live server before M5g)
  1450→	end
  ```
  StealService.init is byte-identical to mirror 18a.
- [x] Live safety (Build Order step 3, "Live").
  - The only new statements that run on module load are the FX2 GetService (Source 23) and the two FX3 string constants (60-61).
  - carrierGroupReady's first statement is the IsStudio return (1007), and its only caller is devRaidCarry (1206).
  - buildCarrier and devRaidCarry are reached only through StealService.dev: its Studio error comes at 1367, then its `dark` return unless `_live`.
  - rivalSpotBlocked is reached only through devSpawnRival.
  - `RunService:IsStudio()` occurrences: 3 -> 4 (the new one is carrierGroupReady's). Main is byte-identical, so no live group is added.
- [x] Headroom: StealService `max=+74` (+75 fails at 1427, devRay), against the spec's estimate of about +74 and the +30 floor. Every other script is byte-identical, so its headroom is unchanged.
- [x] Full Foreman mirror-gate on the scratch 48-script tree (StealService byte-equal to Studio by length, FNV-1a and djb2):
  ```
  remote-audit     0 finding(s)   {"handlers":10,"callers":10,"purchaseRegions":0}
  exploit-lint     0 finding(s)   {"files":48}
  content-lint     0 finding(s)   {"files":48}
  schema-guard     0 finding(s)   {"version":2,"hash":"36631f4f719c5d56","previous":{"version":2,"hash":"36631f4f719c5d56","at":"2026-09-29T00:51:45.714Z","stageVersion":132,"stagedCommit":"a8accf95367539e4b83eb0de7622c068d6d46e6f","commit":"0016e864aef08ddb6213303fb7457f59d506aa92","schemaFile":"src-mirror/ServerScriptService/Services/PlayerSchema.luau"}}
  selene           0 finding(s)   {"exit":0,"findings":0}
  stylua           0 finding(s)   {"exit":0,"dirty":0}

  totals: clean
  blocking (critical/high): 0

  MIRROR GATE PASSED — 48 mirrored script(s), place "Place5" mirrored 2026-10-08T18:54:22.225Z.
  ```
  The scratch tree carries mirror 18a's .mirror-manifest.json, of which mirror-gate reads only `complete`. The Game Master's own mirror dump (re-run step 2) writes the real manifest.
- [x] No play session started; only Edit reads, two staging/apply chunks, loadstring compiles (never called) and clone-based S chunks. Nothing was saved or published (the MCP cannot).

ISSUES:
#1 [LOW]: 16 added lines wider than 100 columns, kept verbatim from the spec
Location: ServerScriptService.Services.StealService Source lines 18, 19, 23, 60, 908, 909, 1000-1004, 1034-1036, 1074, 1204 (all comments: FX1, the FX2/FX3 trailing comments, the FX4, FX5, FX6 and FX7 comment lines, and FX6's EvaluateStateMachine trailing comment)
Expected: 100 columns where possible.   Actual: 102-117 columns, verbatim from architecture.md's fences. StyLua never reflows comments, so F1 and Selene are clean.
Impact: none.
Fix: luau-reviewer — accept, or name the lines to wrap.

#2 [LOW]: the play-test helpers are installed in the Edit place
Location: ServerStorage.AgentHelpers (GameStateBridge 10061 bytes / djb2 3149319076; AgentControl 5242 / 2448839790)
Expected: helpers=false outside a play-test step.   Actual: helpers=true, both before and after my write. The listing reads 50 LuaSourceContainers: the 48 build scripts plus these 2. They were left by the Game Master's session SP. I did not install, change or remove them.
Impact: none on this fix. Staging with them present is a HIGH by luau-notes.
Fix: Game Master — keep them for session SPR if wanted; run scripts/Uninstall.luau before step 8 (D0 then expects helpers=false), and before the re-run's mirror dump unless that dump skips AgentHelpers.

#3 [LOW]: the client-side reach of DevNoCollide's collidable pairs is still unmeasured
Location: StealService.carrierGroupReady (Source 1006-1030), which runs on the server in a Studio play session
Expected: the clients see the dummy's parts in DevNoCollide and do not collide with it.   Actual: not measurable in Edit. The design names this as its open edge (Script Modifications "Interactions and edge cases": BasePart.CollisionGroup replicates; the group's pairs reaching a client is unproved in this place).
Impact: if the pairs do not reach a client, an avatar could still bump the anchored dummy on that client (Studio drills only; no live server registers the group).
Fix: Game Master — session SPR's SP1 Client Dummy read and Walk-in read are the proof; a bad client value is a MISS (HIGH) for the luau-scripter.

WAITING ON AIDEN:
- None

TOTAL: 1 script, 1472 lines
READY FOR REVIEW
