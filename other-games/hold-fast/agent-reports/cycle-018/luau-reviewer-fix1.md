=== REVIEW REPORT ===
Cycle: 18
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-018/luau-reviewer-fix1.md
Architecture: gamemaster/architecture.md (commit 44234d2; changelog "Fix round 1 (cycle 18)" :1579-1650, Script Modifications "Cycle 18 fix round 1" FX1-FX7 :7370-7557, Build Order "Fix round 1 re-run" step 3 :20755-20769)
Task: Fix-round-1 review of ServerScriptService.Services.StealService. Bug #63 is HIGH: the RivalCarrier joins the Studio-only DevNoCollide group, and rivalSpotBlocked excludes the carrier. This lens covers the fix itself and live safety.
Scope: FOCUSED. 1 script read in full (StealService, 1473 lines, plus `git diff cf6c006 3778287 -- gamemaster/src-mirror`). 14 integration points checked: Main's group registration :38-47/:110-127, Main's DevHooks :612-625/:645-653, BoardingService.setCharacterGroup :285-289, ShipRegistry CollisionGroup writes :230/:612/:797, HullService :400, ProjectileService :174-184, DeckFollow :52-54/:233-250, CargoService.devSynthHold :1649-1667, unbindShip/dropCarrier, devSpawnRival, devRaidMe, placeCarrier, StealService.dev, StealService.init. Out of scope: the other 47 scripts. They are byte-identical to mirror 18a, which three lenses passed.
Completeness: Every in-scope script was read to its last line (1473, `return table.freeze(StealService)`) and the counts match. Studio Source is 55165 bytes, djb2 3038689267, 1473 lines, first line `--!strict`, so Studio equals mirror 18b. The mirror manifest `at` is 2026-10-08T21:04, from this cycle.
Play session: none. get_studio_state shows Edit only. All reads were in Edit. No collision group was registered. `IsCollisionGroupRegistered("DevNoCollide")` reads false. The registered groups are `[Default,Ships,Gangplanks,Characters,LocalCharacter,Cannonballs,SinkingShips,AiShips]`.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (mirror 18b, commit 3778287, 48 scripts; remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0)

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

Scripter report ISSUES, judged:
- Scripter #1 [LOW]: 16 comment lines are wider than 100 columns. ACCEPTED, no issue. They are verbatim from the FX fences. StyLua does not reflow comments, F1 and Selene are clean, and mirror 18a already had 70 comment lines over 100 columns. Column width is not a gating convention.
- Scripter #2 [LOW]: ServerStorage.AgentHelpers is installed. Noted, no issue. It belongs to the Game Master and is not build code. It only becomes HIGH at step 8: Uninstall.luau must run before staging.
- Scripter #3 [LOW]: the client-side reach of DevNoCollide is unmeasured. This goes under "Not confirmed" below as a playtest proof, not a code defect.

Step 3 focus list, point by point:
- **Live.**
  - Module load adds only three statements: `local PhysicsService = game:GetService("PhysicsService")` at :23, and the two string constants `CARRIER_COLLISION_GROUP = "DevNoCollide"` at :60 and `DEFAULT_COLLISION_GROUP = "Default"` at :61. The rest of the diff is function bodies and comments (:18-19, :907-941, :1000-1030, :1032-1085, :1202-1217).
  - carrierGroupReady's first statement is `if not RunService:IsStudio() then return false end` (:1007-1009). Its only call site is :1206, inside devRaidCarry. `carrierGroupReady(` has 2 hits: the definition at :1006 and that call.
  - buildCarrier's only call is :1209, in devRaidCarry.
  - devRaidCarry's only call is :1377, in StealService.dev. StealService.dev errors outside Studio (:1367-1369), then returns `"dark"` unless `_live` (:1370-1372).
  - rivalSpotBlocked's only call is :966, in devSpawnRival. devSpawnRival's only call is :1374, in StealService.dev. The hit at :976 is ShipRegistry.devSpawnRival, a different function.
  - StealService.dev is reached only through Main's DevHooks BindableFunction (Main :624). That function is created only under `if RunService:IsStudio()` (Main :645-653), and it is a server-side BindableFunction with no client surface.
  - Main is byte-identical, so it registers the same 7 groups. No live server ever registers DevNoCollide.
- **Order.**
  - In devRaidCarry, `if not carrierGroupReady() then return "refused carriergroup" end` (:1206-1208) is the first statement, before buildCarrier (:1209) and devRaidMe (:1210).
  - A false answer therefore creates no rig and makes no grab. No shield write (:1177), pair lock (:1178), refreshShip or `notify(player, "Raided")` (:1183) is reached.
- **The group.**
  - The whole sequence sits inside one pcall closure (:1011-1028): IsCollisionGroupRegistered, RegisterCollisionGroup (:1013), GetRegisteredCollisionGroups (:1016), every CollisionGroupSetCollidable (:1020) and every CollisionGroupsAreCollidable check (:1023).
  - The check list starts with `DEFAULT_COLLISION_GROUP` (:1015) and appends every registered group. Registration runs first, so the list includes DevNoCollide itself.
  - Default appears twice in the list (it is also returned by GetRegisteredCollisionGroups). That is harmless.
  - The result is `return ok and ready == true` (:1029). A throw makes `ok` false, and an error string in `ready` fails `== true`, so the function fails closed.
  - Groups registered later in a session: the only other registration in the mirror is Main :114, at top level during boot. Main creates DevHooks later, at :645, so StealService.dev cannot run before Main's groups exist. No module calls RegisterCollisionGroup at run time, and a carry re-pairs every group anyway.
  - Group count: Default, Main's 7 and DevNoCollide make 9 of the documented maximum of 32.
  - Group assignment: `part.CollisionGroup = CARRIER_COLLISION_GROUP` (:1081) sits inside the only BasePart loop, `for _, part in model:GetDescendants()` (:1075-1083). That loop covers every R15 limb and any accessory Handle. It also covers the `rig=min` root, which is parented to `model` at :1063, before the loop.
  - The chest the dummy holds stays in Workspace.Loot. CargoService.devSynthHold (:1649-1667) only welds it, so it is not a carrier part and keeps its existing CanCollide/CanQuery false.
- **rivalSpotBlocked.**
  - The exclusion is `local carrier = _rivalCarrier; if carrier ~= nil then table.insert(exclude, carrier.model) end` (:923-926). It reads module memory, with no Workspace name lookup.
  - unbindShip (:485-488) and dropCarrier (:210-216) are unchanged, so the carrier still goes with its rival on onShipDespawning (:1467).
- **Kid safety.**
  - In the live StealService Source, these all have 0 hits: ChangeState, PlatformStand, AssemblyLinearVelocity, AssemblyAngularVelocity, ApplyImpulse, `Velocity =`, TakeDamage, `.Health =` and loadstring.
  - `CollisionGroup =` has exactly 1 hit (:1081), on the dummy's parts only. The diff writes no player character's CollisionGroup. BoardingService :287 and DeckFollow :236 are untouched.
- **Data.**
  - `git diff cf6c006 3778287 -- gamemaster/src-mirror` touches only StealService.luau and the manifest. PlayerSchema and PlayerData are unchanged, and schema-guard reads v2 36631f4f719c5d56, unchanged.
  - StealService still has 0 `PlayerData.update` sites, and the diff adds no PlayerData call.
- **Headroom.** I measured it in Edit by compiling with `loadstring` and never calling the result: `base compile=true | max=+74 | +75: ...:1427: Out of local registers when trying to allocate devRay: exceeded limit 200`. +74 matches the design and clears the +30 floor.

Engine semantics, checked against create.roblox.com:
- PhysicsService (https://create.roblox.com/docs/reference/engine/classes/PhysicsService.md):
  - RegisterCollisionGroup, CollisionGroupSetCollidable, CollisionGroupsAreCollidable, GetRegisteredCollisionGroups and IsCollisionGroupRegistered are the current, non-deprecated API. Only the old ID-based methods are deprecated.
  - CollisionGroupSetCollidable throws on an unregistered group.
  - CollisionGroupsAreCollidable "will also return true if either of the groups are unregistered", so a failed registration cannot pass the check.
  - GetMaxCollisionGroups is "currently 32".
  - RegisterCollisionGroup has "a slight performance overhead" that scales with the number of BaseParts. Here it is paid once per Studio play session.
  - Changing group relationships is limited to server-side Scripts.
- Collisions guide (https://create.roblox.com/docs/workspace/collisions): "Under default configuration, objects in all groups collide with each other." That is why every pair is set explicitly. The guide's character example is a server Script that registers a group at run time and assigns it to client-simulated characters.
- BasePart.CollisionGroup (https://create.roblox.com/docs/reference/engine/classes/BasePart.md): the property itself is not replicated, "the engine internally replicates the value" through a private property. The same page says CanCollide must be disabled for CanQuery to take effect, which is why CanQuery = false alone did not hide the forced-collide torsos.
- RaycastParams.CollisionGroup (https://create.roblox.com/docs/reference/engine/datatypes/RaycastParams.md): "Parts in collision groups that are set to not collide with this group are ignored", and "If this property is omitted, the raycast assumes the Default collision group". OverlapParams.CollisionGroup says the same (https://create.roblox.com/docs/reference/engine/datatypes/OverlapParams.md). RespectCanCollide only switches CanQuery for CanCollide; the group filter still applies.
- So server-side, the fix hides the dummy from every affected query: rivalSpotBlocked (Default), CargoService.dropRay (Default) and ProjectileService (Cannonballs, RespectCanCollide).
- On the client, where avatar physics runs: the local character sits in LocalCharacter, a client-side write (DeckFollow :236). DeckFollow's ground ray runs in LocalCharacter with RespectCanCollide, and GuideTrail's rays run in Default. All of these ignore the dummy, provided the client's group table receives DevNoCollide and its server-set pairs.
- The docs say only the server may change group relationships, and the guide's character example only works if those relationships reach client-simulated characters. Neither page states the replication outright, though, so this is a strong inference, not a proof. It is not confirmed in this place (see below). If a client lacked the pairs, it would treat DevNoCollide as unregistered, which collides with everything. That can only happen in a Studio drill, never on a live server.

KID SAFETY:
- Paid grants: no purchases in place. The mirror has no ProcessReceipt, PurchaseFinished, PromptProductPurchase or PromptGamePassPurchase.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no trading.
- Free text between players: none. There are 0 TextBoxes in the place (Edit descendant count).
- Client-supplied amount/reward/position/outcome: none. The diff adds no remote or handler. onSplash and the Steal_State FireClient are byte-identical, and the client still sends nothing to Crew_Splash. Aiden's #7 holds: the diff adds no movement, damage, knockback or velocity write. The fix also removes the dummy as a physical obstacle that could block or push an avatar.

VERIFIED CORRECT:
- Security:
  - Three layers keep the fix dark on live servers. Main creates DevHooks only in Studio (:645). StealService.dev errors outside Studio, then returns "dark" without `_live` (:1367-1372). carrierGroupReady returns false outside Studio (:1007).
  - No remote, handler, attribute or tag was added. Crew_Splash still runs RateLimiter.allow first and `_live` second (:627-632).
- Data: there are no DataStore or PlayerData changes. The schema-guard hash is unchanged, and StealService's PlayerData.update count is 0 before and after.
- Memory and lifecycle:
  - The fix adds no connection, table or yield in a lifecycle function.
  - A refused grab destroys the rig (:1212-1214).
  - The carrier is dropped with its rival (:485-488), and dropCarrier clears `_rivalCarrier` before Destroy (:211-215).
  - Repeated carries are idempotent: registration is skipped and the pairs are set again.
  - The group outlives the dummy only in the play-session DataModel, so it never reaches Edit.
- Cross-system:
  - The group names match Main's list (:38-46). No module registers groups after boot.
  - Only player characters and ship parts get CollisionGroup writes elsewhere (BoardingService :287, ShipRegistry :230/:612/:797, HullService :400, ProjectileService :174, DeckFollow :236). None of them reaches a Workspace-root Model such as RivalCarrier.
  - placeCarrier's deck ray includes only `{ rival.ship }` (:1101-1103), so it is unaffected.
- Conventions:
  - `--!strict` is on line 1.
  - The new constants are UPPER_SNAKE, and the group name is a named constant, not a magic string in code.
  - There is no task.wait, no deprecated API (the current PhysicsService names) and no loadstring in the Source.
  - StyLua and Selene are clean (gate).
- Not confirmed: four things a static Edit read cannot prove. Each is a Session SPR step for roblox-playtester or the Game Master.
  - The client side of the group: whether each client gets DevNoCollide and its non-collide pairs mid-session. SPR's SP1 Client Dummy read (`group=n/n pushers=0 seen=0`) and the Walk-in read prove it; a bad client value is a MISS (HIGH).
  - That no part joins the rig after buildCarrier's loop. The Server Dummy read's `group=n/n` covers this.
  - SP3/SP5 `SpawnRival (port)` with an empty-handed carrier in the box must answer `rival=...`, not `refused blocked`.
  - After play stops, the Edit read must show `IsCollisionGroupRegistered("DevNoCollide")` → false.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS