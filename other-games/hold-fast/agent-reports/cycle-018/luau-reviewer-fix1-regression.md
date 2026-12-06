=== REVIEW REPORT ===
Cycle: 18
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-018/luau-reviewer-fix1-regression.md
Architecture: gamemaster/architecture.md (commit 44234d2; changelog "Fix round 1 (cycle 18)" 1579-1650; Script Modifications "Cycle 18 fix round 1" 7370-7557, FX1-FX7; Build Order "Fix round 1 re-run" step 3, 20755)
Task: Regression lens on fix round 1 (bug #63 HIGH). StealService is the only script changed between mirror 18a (cf6c006) and mirror 18b (3778287). The fix adds the Studio-only DevNoCollide carrier group and the rivalSpotBlocked carrier exclusion.
Scope: FOCUSED — 1 script changed. StealService's changed regions were read in Studio (Source 900-1225, through the last line of devRaidCarry and into devRivalBank). Its context was read from mirror 18b, which matches Studio by djb2: 100-120, 207-220, 245-275, 474-492 and 1362-1420. 17 integration points were checked. Out of scope: the other 47 scripts. They are byte-identical to mirror 18a (git diff shows only StealService.luau and the manifest, and 48/48 Studio hashes match below), and three lenses already passed them.
Completeness: StealService has 1473 lines (manifest). Every changed hunk was read in Studio to its end. The rest of the file was proved byte-identical to mirror 18a function by function (below); it was not re-read. Studio and mirror 18b match 48/48 by bytes and djb2, including StealService at 55165 / 3038689267. The only extra scripts are ServerStorage.AgentHelpers.GameStateBridge and AgentControl.
Play session: none (get_studio_state: Edit, Edit DataModel only). Edit reads only. The two S chunks ran on unparented StealRules clones. Nothing registered DevNoCollide, and no carrier code ran. After the run, `IsCollisionGroupRegistered("DevNoCollide")` reads false, the groups are Default plus Main's 7 (Ships, Gangplanks, Characters, LocalCharacter, Cannonballs, SinkingShips, AiShips), and `RivalCarrier` is not in Workspace.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- On mirror 18b (3778287, 48 scripts), gate-fix1.json reads `blocking 0, findings []`: remote-audit 0 {handlers 10, callers 10}, exploit-lint 0, content-lint 0, schema-guard 0 (v2 36631f4f719c5d56, unchanged), selene 0, stylua 0. There is nothing to judge.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

Scripter report ISSUES, judged:
- **#1 (16 comment lines over 100 columns): accepted, no change.**
  - The lines are verbatim from the FX1-FX7 fences, and all of them are comments.
  - StyLua (`column_width = 100`) does not reflow comments, and F1 and Selene are clean.
  - Mirror 18a already had 76 lines over 100 columns (tab = 4), and three lenses passed them. Mirror 18b has 91.
  - This is house practice, not a regression. No issue is raised.
- **#2 (AgentHelpers installed): noted, not an issue for this diff.** The Game Master installed them for the SP/SPR drills. If they are still there at step 8 staging, it is a HIGH (luau-notes AGENT HELPERS), and scripts/Uninstall.luau must run before the stage.
- **#3 (client reach of the group pairs): a runtime item, not a static defect.** It is listed under Not confirmed for session SPR.

REGRESSION PROOF (StealService, mirror 18a → 18b, each function from its definition to its column-0 `end`):
- **Functions.** 18a has 62 top-level functions and 18b has 63. 59 are byte-identical, 3 changed (rivalSpotBlocked, buildCarrier, devRaidCarry), 1 is new (carrierGroupReady), none is gone, and the order is the same.
- **Byte-identical, among others:** onSplash, carriesFrom, splashLead, pushStates, refreshGraces, onRespawned, pvpAllowed, onGrab, grabFacts, bindShip, unbindShip, dropCarrier, placeCarrier, devRaidMe, devSpawnRival, devRivalBank, devSinkOwn, devGrace, devRead, devRay, onHeartbeat, StealService.clear, StealService.dev and StealService.init.
- **Top level, added:** `local PhysicsService = game:GetService("PhysicsService")` (23), plus two string constants: `CARRIER_COLLISION_GROUP = "DevNoCollide"` (60) and `DEFAULT_COLLISION_GROUP = "Default"` (61).
- **Header:** 2 comment lines (18-19).
- **Everything else** is byte-identical. The diff is 57 changed lines, all inside FX1-FX7.
- **Changed code against the FX fences:** each one matches its spec block verbatim (Studio 907-941, 1000-1030, 1032-1085, 1202-1217).

QUERY WALK (what could hit the dummy now; the dummy is parented to Workspace directly, never to a ship, at 1115):
1. **CargoService dropRay / letGoTarget** (CargoService:520-539, 564-565): Exclude Loot and characters, IgnoreWater, no CollisionGroup set, so it runs in Default. DevNoCollide does not collide with Default, so the ray now ignores the dummy, forced-CanCollide torsos included. Before the fix, the torsos could be the drop floor.
2. **ProjectileService ball ray** (ProjectileService:106, params 180-184): Exclude, `CollisionGroup = Cannonballs`, RespectCanCollide true. Cannonballs does not collide with DevNoCollide, so a ball passes through the dummy and never lands on it.
3. **GuideTrail world ray** (GuideTrail:985, `_worldParams` 412-414/1076): Exclude, Default group, so the dummy is ignored. **GuideTrail ship ray** (974, `_shipParams` Include `{ ship }` at 852): it only sees the ship, and the dummy is not in a ship, so it is unchanged.
4. **DeckFollow ground ray** (DeckFollow:185, params 50-54): `CollisionGroup = LocalCharacter`, RespectCanCollide true. LocalCharacter does not collide with DevNoCollide, so the dummy is never deck. This holds only if the group pairs replicate to the client (Not confirmed, SPR).
5. **placeCarrier's deck ray** (StealService:1101-1108): Include `{ rival.ship }`, and it runs before `model.Parent = workspace` (1115), so it is unchanged.
6. **BoardingService.standingOn** (BoardingService:208-218 → standingAboard): `ShipMath.inBox` on AboardVolume, with no ray and no overlap, so it is unchanged.
7. **rivalSpotBlocked** (StealService:910-941): Default OverlapParams plus an explicit exclude of `_rivalCarrier.model` (923-926; it reads the upvalue declared at 116, not a Workspace name). It is doubly clear now.
8. **StealService rackRay** (262): Include `{ entry.ship }`, so it is unchanged.

Group writers that could undo the dummy's group:
- BoardingService.bindCharacter (287/312) runs only on player characters, through Main's CharacterAdded (382-387).
- DeckFollow.assertLocalGroup (235-249) runs only on the local character.
- ShipRegistry (230, 612, 797) runs only on ship descendants.
- HullService (400) runs only on a sinking ship's parts.
- No Workspace-wide DescendantAdded exists on either side.
- Nothing unregisters or renames a group (`UnregisterCollisionGroup` and `RenameCollisionGroup`: 0 hits in the mirror).

KID SAFETY:
- Paid grants: no purchases in place (none touched by this diff; ProcessReceipt and PromptPurchase code are byte-identical, and nothing is sold).
- ProcessReceipt count: 0, no products sold (unchanged; no file other than StealService differs).
- PolicyService: not applicable, no paid random items or trading.
- Free text between players: no TextBox in StealService (0 hits), and the diff adds no GUI or remote.
- Client-supplied amount/reward/position/outcome: none. No handler changed. The only handler is `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)` (1447), and onSplash is byte-identical and takes `player` only.
- Aiden's #7 grep, run on the whole StealService Source in Studio (plain find, per line). Each of these reads 0: Explosion, ApplyImpulse, `AssemblyLinearVelocity =`, AssemblyAngularVelocity, BodyVelocity, BodyForce, LinearVelocity, VectorForce, AlignPosition, TakeDamage, `.Health =`, ChangeState, PlatformStand, `.Sit =`, TextBox, FireAllClients, loadstring, task.wait and WaitForChild.
  - The non-zero hits are all expected:
    - BreakJoints 1 [1066]: `fallbackHumanoid.BreakJointsOnDeath = false` on the Studio fallback dummy, a property and pre-existing.
    - PivotTo 1 [1111]: placeCarrier moves the dummy only, byte-identical.
    - `CollisionGroup =` 1 [1081]: the dummy's parts only.
    - `FireClient(` 2 [122, 762] and SetAttribute 2 [416, 417]: pre-existing and byte-identical.
  - No player character's CollisionGroup is written by this diff.

VERIFIED CORRECT:
- Security:
  - **Live reach.** On module load, the only new statements are GetService (23) and two string constants (60-61).
  - carrierGroupReady's first statement is `if not RunService:IsStudio() then return false end` (1007), and its only caller is devRaidCarry (1206).
  - buildCarrier's only caller is devRaidCarry (1209). devRaidCarry's only caller is StealService.dev (1379, via CARRY_MODE), which errors outside Studio (1367-1368) and returns `dark` unless `_live` (1370-1371).
  - rivalSpotBlocked's only caller is devSpawnRival (966), which is reached only through StealService.dev.
  - `IsStudio()` sites went from 3 to 4; the new one is 1007.
  - Main is byte-identical (29504 / 2615511116), so no live group is added. On a Harbor server (OpenSeaEnabled false), StealService.dev returns `dark` before any carrier code.
- Order and fail-closed:
  - devRaidCarry checks the group first (1206-1208), before buildCarrier and devRaidMe. `refused carriergroup` builds, grabs, shields, pair-locks and toasts nothing.
  - Registration, the pair writes and the check all sit inside one pcall (1011-1028). `names` holds Default, every registered group, and the group itself, because the group is registered before GetRegisteredCollisionGroups is read.
  - `ok and ready == true` (1029) fails closed on a throw or on any collidable pair.
  - In buildCarrier, the single loop over `model:GetDescendants()` sets the group on every BasePart (1075-1083), the `rig=min` root included, since it is parented to the model at 1063.
- Data: PlayerSchema's diff is empty (git diff --quiet; Studio 2245 / 389928830). `PlayerData.update` appears 0 times in StealService in both 18a and 18b. Every other update site (Bank 9, Cargo 1, Chart 1, Hull 2, PlayerData 3, Shipwright 2, Tutorial 2) is in a byte-identical file. schema-guard reads v2 36631f4f719c5d56, unchanged.
- Memory and lifecycle:
  - The carrier still leaves with its rival: unbindShip (485-488, byte-identical) calls dropCarrier when `carrier.key == ownerKeyOf(ship)`, and dropCarrier (210-216) clears `_rivalCarrier` before Destroy.
  - The exclusion holds no reference beyond the call.
  - The group stays registered on the play server until play stops. It holds no part after the dummy goes, and it is never created in Edit (read false now).
  - A repeat carry skips registration and re-sets the pairs, so it is idempotent.
- Cross-system:
  - Studio matches the mirror 18b manifest 48/48 by bytes and djb2.
  - 13 remotes are unchanged (no remote code in the diff; `OnServerEvent` 1, `FireClient(` 2, same as 18a).
  - Group count is 8 now and 9 with DevNoCollide, within the 32-group limit.
  - S1 (Build Order "M5c Steal (cycle 17)" step 2, verbatim, on `StealRules:Clone()`, Edit): `0 failed `.
  - S1c18 (Build Order M5c2 step 2, verbatim, on a clone, Edit): `0 failed `.
- Conventions:
  - `--!strict` is unchanged on line 1. The new constants are UPPER_SNAKE, and carrierGroupReady is camelCase and typed `(): boolean`.
  - No `wait`, `spawn` or `delay`. No magic numbers: the only new literals are the two spec constants and the reply string.
  - Headroom, measured in Studio by compiling (never calling) the Source with top-level locals added: +74 compiles, and +75 fails at 1353 ("Out of local registers … devRay"). That is at least +30, as the spec requires, and matches the spec's ~+74.
- Not confirmed:
  - **Client side of the group.** Whether DevNoCollide and its non-collidable pairs reach each client mid-session, so the dummy's forced-CanCollide torsos never push or block an avatar there and DeckFollow's LocalCharacter ray ignores them. Proof: session SPR's SP1 Client Dummy read (`group=n/n pushers=0 seen=0`) and the Walk-in read (no push, the deck below you). A bad client value is a MISS, HIGH, for luau-scripter.
  - **Server side.** SP1's Server Dummy read with `group=n/n` proves every dummy part (including any part the R15 build adds after the loop, if one exists) sits in DevNoCollide. SP3's and SP5's `SpawnRival (port)` with an empty-handed carrier in the box must return `rival=…`, not `refused blocked`.
  - **After play stops.** The Edit read must show `IsCollisionGroupRegistered("DevNoCollide")` → false, `rivalCarrier=false` and `dev=0`.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS