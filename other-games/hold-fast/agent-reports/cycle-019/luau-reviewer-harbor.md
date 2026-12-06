=== REVIEW REPORT ===
Cycle: 19
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage v235)
Report path: gamemaster/reports/cycle-019/luau-reviewer-harbor.md
Architecture: gamemaster/architecture.md (commit 0a57d75: changelog "Cycle 19" 1490-1640, site table 7672-7700, Build Order step 3 focus 23361-23394)
Task: M5d1 Crew core, dark on live servers. Lens: Harbor (live) parity checked site by site, 16 new or changed scripts against mirror 18b.
Scope: MEDIUM (lens-limited). Read in full: 2 new scripts (CrewRules 116 lines, CrewService 758 lines). Read as the complete `git diff 3778287 3de83d6` (every hunk, 1576 diff lines, ±6 context lines): the 14 changed scripts. Targeted reads: 14 integration points. Out of scope: the open-sea behaviour of crews (value, streaming, M5d1 drills) beyond what touches Harbor parity, since other lenses cover it.
Completeness: GAP. The 14 changed scripts were read hunk by hunk, plus their changed functions in full (HelmService onOccupantChanged 299-334, HudController promptAllowed 1522-1552 and setOwnShip 1764-1790, Main leave 354-380). Their other regions were not reread line by line, because `git diff --name-status` proves they are byte-identical to mirror 18b. Studio equals mirror 19a: I computed a djb2 for each of the 50 Sources in Studio Edit, and all 50 match `.mirror-manifest.json` bytes+hash (50/50, 0 mismatches). Mirror line numbers are therefore Source line numbers. `script_read` with line ranges errored in this session (the tool's own parameter check), so line-level reads came from the hash-proven mirror.
Play session: none (get_studio_state: Edit only). Nothing started, nothing written.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (gate-prereview.json, mirror 19a, 50 scripts; remote-audit 0 {"handlers":10,"callers":10}, exploit-lint 0, content-lint 0, schema-guard 0 v2 36631f4f719c5d56, selene 0, stylua 0)

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: The "no server code reads CrewShipId" wording is literally false
Location: ServerScriptService.Services.CrewService:11-12 (mirror: ServerScriptService/Services/CrewService.luau:12). Spec text: architecture.md:1573, 5317, 7853.
Expected: the comment and the spec say what the code does.   Actual: CrewService reads its own attribute in three places:
- setCrewShipId:133, a compare-before-write;
- devProbe:556, Studio-only DevHooks;
- devRead:594, Studio-only DevHooks.
No crew decision reads it. A client cannot write a server-side Player attribute, and the step-3 literal grep `GetAttribute("CrewShipId")` in ServerScriptService counts 0 (the reads go through CREW_SHIP_ATTRIBUTE). Judgement on scripter ISSUES #2: accepted as safe. The privacy rule's intent (no decision trusts the attribute) holds. Only the wording is wrong.
Impact: none at runtime. A future reviewer could misjudge a real decision-read as "already ruled out".
Fix: luau-scripter (on the next touch of CrewService), with the architect mirroring the same words at architecture.md:1573, 5317 and 7853. Reword the comment: "no server decision reads it (only setCrewShipId's skip-if-equal and the Studio DevHooks reads)".
Current code:
```lua
-- ShipId, for the captain too), written only here and only on an open-sea server; no server code reads it.
```
Replacement code (complete function or block, paste as-is):
```lua
-- ShipId, for the captain too), written only here and only on an open-sea server; no server decision reads it
-- (only setCrewShipId's skip-if-equal and the Studio DevHooks reads).
```

KID SAFETY:
- Paid grants: no purchases in the place. `ProcessReceipt`, `PurchaseFinished`, `PromptProductPurchase` and `PromptGamePassPurchase` each count 0 over all 50 Sources.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. No paid random items and no trading. The bank split moves only earned in-game doubloons, open sea only.
- Free text between players: none. TextBox count is 0 in Studio (Edit read) and 0 in the mirror. No TextChannel. Teams has 0 children. The 8 new toasts (Content 46-53) name nobody.
- Client-supplied amount/reward/position/outcome: none. No remote and no OnServerEvent/FireServer were added (13 RemoteEvents in Studio, unchanged). The crew inputs are Studio DevHooks only (a BindableFunction created only under `RunService:IsStudio()`, Main:683-692).
- #7 (no avatar moved or damaged): the added non-comment lines contain 0 each of PivotTo, AssemblyLinearVelocity, ApplyImpulse, ChangeState, PlatformStand, `.Sit =`, `.Health`, TakeDamage, Teams, task.wait and WaitForChild. The leave path releases seats with forceRelease only.

VERIFIED CORRECT:
- Security: no handler was added or changed.
  - Every crew write sits behind `_live`, or behind IsStudio plus `_live`. CrewService:
    - join (292) has exactly two callers, devAddSynth:624 and devJoinRival:657. Both are reached only through CrewService.dev, which errors outside Studio (691-693) and answers `dark` when `not _live` (699-701).
    - removeMember and dissolveIfEmpty run only when `_crewOf[uid]` is non-nil, which only join sets.
    - `_hops` is written only by lockHop (from removeMember) and devLockEnd.
    - `_synth` and `_synthPaid` are written only in devAddSynth, removeMember and devPay. devPay checks IsStudio and `_crewOf[key]`, and has no error path.
  - Studio-only guards: CrewService.dev, ShipRegistry.devRivalShip, BankService.devCrewBank and devCrewBankLast all `error(...)` outside Studio. captainShip's rival branch and bankPlan's synthetic `writable` check IsStudio.
- Harbor boot (the root of every reduction):
  - A live server is a Harbor. In Main:149-160, `MatchmakingRules.modeFor` gives HARBOR_MODE "Disabled" while `Balance.Server.OpenSeaEnabled = false` (Studio Source reads `OpenSeaEnabled = false`). It sets ReplicatedStorage ServerMode at Main:160, before `ShipRegistry.init()` at :237, which caches `_bootMode` (ShipRegistry:304).
  - `CrewService.init()` (Main, after PlayerData.init) runs its three asserts (MaxSize 4, LeaveGrabLockSeconds 180, CrewSynthKeyBase -2000 < RivalKeyBase -1000: all pass), then returns at CrewService:736-737. That return comes before `_live = true` (739) and before both ShipRegistry listeners (740, 748).
  - Hence on Harbor:
    - crewOfShip and crewOfPlayer are always nil (109, 117);
    - shipFor = ShipRegistry.getShip (358-360);
    - canCommand = CrewRules.canCommand{live=false} = isOwner = `getOwner(ship) == player`, for every known verb (CrewRules:56-61);
    - membersOf = the frozen EMPTY, no allocation;
    - playersOf = {owner} or {};
    - bankPlan = nil;
    - everyMemberProtected = true;
    - inCrew, isMember and sameCrew are false;
    - hopLocked is false (`_hops` is empty);
    - no SetAttribute, no Add/RemovePersistentPlayer, no listener ever fires.
- Site-by-site reductions (mirror 18b to 19a diff). Every one equals the old expression:
  1. BoardingService countAboard: the owner test is unchanged. The loop runs over EMPTY, so the result is 1 or 0, as before.
  2. updatePlayer: `shipFor(player)` = `getShip(player)`.
  3. onHeartbeat: `served = shipFor = getShip = ship`, so `served ~= ship` is false and the block is skipped. The owner block above it (getShip, 380-384) is byte-identical.
  4. onBoardPrompt: shipFor = getShip.
  5. onLandingBoardPrompt: shipFor = getShip.
  6. onAshorePrompt: `not canCommand(Ashore)` = `getOwner(ship) ~= player`.
  7. onReturnRequest: shipFor = getShip.
  8. HelmService onHelmPrompt: `not canCommand(Helm)` = the owner test.
  9. HelmService onOccupantChanged: `occupantPlayer ~= nil and getOwner(ship) == occupantPlayer` ≡ `owner ~= nil and occupantPlayer == owner`. `claimHelm(ship, occupantPlayer)` is the same player. The removed `local owner` has no later use (299-334 read in full). The eject path is byte-identical.
  10. HelmService.init's onMemberLeft listener is registered but never fires.
  11. CannonService onCannonPrompt: = owner test.
  12. CannonService onCannonCommand: = owner test.
  13. CannonService.init's listener (it uses `_shipCannons`, declared at :70) never fires.
  14. SeatStation onOccupantChanged: reduces as in #9 with Cannon. The ShipRegistry require was removed, and its only use was this re-claim.
  15. HullService promptAllowed: = owner test.
  16. beginSinking: a loop over {owner} gives the same single ShipSinking with Sink.Seconds+RespawnSeconds.
  17. applyHit Leak: the same `holesBefore == 0 and holes > 0` gate. The loop over {owner} checks `owner:GetAttribute("FightComplete") == true`, so it is identical (the call-H single `Leak:nil` holds).
  18. CargoService stowSlot: = owner test.
  19. placeOnDeath: `ship and getOwner==player and not sinking`, identical.
  20. onDrop, stolen branch: `ship == nil or getOwner ~= player`, identical.
  21. onDrop, own deck: = owner test.
  22. BankService onBankPrompt: `not canCommand(Bank)` = `getOwner ~= player`. The CaptainBanks branch needs `canCommand(Stow)` (= owner) while `canCommand(Bank)` (= owner) is false: a contradiction, so it never runs. For an owner on a Sinking ship, `not isSinking` is false. isSinking (BankService:105) is a pure attribute read, so evaluating it twice is harmless.
  23. BankService onBankPrompt plan branch: bankPlan = nil. The solo block below it is byte-identical (the diff has no hunk past the inserted branch).
- StealService and StealRules (Harbor):
  - StealService.init returns at its Harbor test (1481-1483) before setPvpDecider, onHit and any bind. pvpAllowed's endGrace change is therefore open-sea only, and `shooterProtected = isPlayerProtected(shooter),` is untouched (the only pvpAllowed hunk is the endGrace line).
  - Where they are reachable at all:
    - isShipProtected = `isPlayerProtected(owner) and true`;
    - protectionOf = ownProtection, which is mirror 18b's protectionOf with only the name changed;
    - tellProtectedShot's switch to ownProtection is equal on Harbor;
    - grabFacts: `ownShip` gains `or false`, `crewHop` false, `crewMember` false, so grabRefusal's two new rows (`== true` tests) are skipped;
    - Raided loops over {owner}. The old `notify(nil)` was a no-op (StealService:126 guards nil).
- AiShipService provoke (600, byte-identical): `getShip(shooter)`. On Harbor a ball's shooter can man only his own ship's cannon (#11, #12 = owner), so the shooter ship is unchanged.
- HudController (Harbor: CrewShipId is never written, since its only SetAttribute is CrewService:135, unreachable):
  - commandedShipId() = ownShipId.
  - isAboardOwnShip and promptAllowed are identical. Old: `shipId == ownShipId or shipId == nil-attribute`, with shipId already a string.
  - onShipAdded: `ShipId == "Ship_"..uid` ⟺ `OwnerUserId == uid`. ShipRegistry sets both in setSpawnAttributes (243-244) before parenting (466/564/869). Names: player "Ship_"..UserId, AI "Ai_"..n with owner 0, rival "Rival_"..n with a negative key. No other server writer of either attribute exists. ShipwrightController's preview copy strips every tag before clearing both attributes, so it never reaches onShipAdded.
  - The onPlayerAttribute CrewShipId block never fires on Harbor. The ChartSpot path is unchanged. The other CrewShipId read (618-619) is byte-identical.
- Main:
  - leave: `safeCall("CrewService.clear", …)` returns at once, because `_crewOf` is empty. Every later clear is in the same order as 18b.
  - onDevInvoke: the new Crew* branch is Studio only (DevHooks), and no earlier branch shadows these op names.
- Data: no DataStore code was touched (PlayerSchema and PlayerData are byte-identical; schema-guard v2 is unchanged). creditPart and bankCrew are reachable only with a non-nil bankPlan, which is open-sea only.
- Memory and lifecycle:
  - `_leftListeners` gets 2 entries, once each, because the HelmService and CannonService inits are `_initialized`-guarded.
  - On Harbor no table grows. membersOf's EMPTY path allocates nothing per Heartbeat. canCommand builds one small facts table per prompt or command (not per frame).
- Cross-system:
  - Require graph: CrewService requires exactly Balance, Content, CrewRules, MatchmakingRules, PlayerData and ShipRegistry. Those require only ReplicatedStorage Config/Shared and PlayerSchema, so no cycle exists.
  - Main requires PlayerData (217) before CrewService (218), so the new transitive load from SeatStation adds no earlier side effect.
  - CrewService's module-scope `remoteEvent("Ui_Notify")` follows the same pattern as nine other services, and Ui_Notify exists. Studio holds 13 remotes, matching the Main REQUIRED_REMOTES list and the gate.
  - Content Messages 46-53 are appended after ProtectedShot, so existing indices do not move.
- Byte-identical: `git diff --name-status 3778287 3de83d6` lists only the 16 in-scope files (+ manifest). The named set GuideView, CrewController, ShipwrightController, StealView, PlayerSchema, PlayerData, MatchmakingService and AiShipService is identical (`git diff --quiet` passes), as are the other 26. Studio hashes for all 34 equal the manifest.
- Conventions:
  - Headroom, measured in Studio Edit by compiling padded copies (`local _padN = nil` after line 1, binary search, never run or assigned): HudController +32 (+33 fails at 2110 "tagged"), StealService +71, CargoService +96, Main +124, HullService +136, BoardingService +139, CrewService +142, BankService +148, CannonService +156, HelmService +164, SeatStation +174. All are ≥ +30 and equal the spec's After column. GuideView +9 is unchanged and untouched.
  - Scripter ISSUES #1 (149 comment and assert lines wider than 100 columns): accepted. StyLua and Selene are clean, and width is not a gating convention.
  - Scripter ISSUES #3 (Studio holds the dark cycle-19 build): accepted. It is a Game Master staging note, not a code defect.
- Not confirmed: runtime parity still needs a live check. The proof steps:
  - session H: H1 CrewProbe `live=false parity k/k crewAttrs=0`; H2 every crew op `dark`/`refused nocrew`; H3 the HUD selects `Ship_<uid>` after a DevHooks Respawn; H6b a Rejoin prints no `Main: CrewService.clear failed`;
  - computer-player call H: one `Leak` and one `ShipSinking:16`;
  - call T: onDrop auto-stow and bank.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. #1 is a comment and spec rewording, done on the next touch.

VERDICT: PASS