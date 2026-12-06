=== REVIEW REPORT ===
Cycle: 19
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-019/luau-reviewer-client.md
Architecture: gamemaster/architecture.md (commit 0a57d75; Build Order "M5d1 Crew core" step 3 focus, lines 23361-23394, read in full)
Task: M5d1 Crew core (dark on live servers). Client lens: the HudController change, plus kid safety, content and data across the 16 new or changed scripts. First review.
Scope: FOCUSED (client lens). I read the whole cycle-19 diff of the 16 scripts (`git diff 3778287 3de83d6 -- gamemaster/src-mirror`: 1458 additions, 114 deletions). I read HudController around every changed function: lines 40-100, 160-165, 250-256, 596-630, 1500-1580, 1755-1894 and 2040-2132, which is the tail. I read these bodies in full: BankService credit, creditPart, bankCrew and the head of onBankPrompt (135-470); HelmService forceRelease and init (420-478); SeatStation release and forceRelease (205-235, 337-365); CrewService setCrewShipId and setPersistent (129-145); ShipRegistry setSpawnAttributes and spawnFor naming (225-260, 410-440, 500-540, 644-674). 9 integration points checked. Out of scope: the server value, exploit and streaming bodies of CrewService, CrewRules, StealService, CargoService and HullService beyond their diff hunks. They are the other reviewer lens.
Completeness: the 16 Sources are byte-equal to mirror 19a in Studio. Bytes and djb2 for all 16, plus PlayerSchema and PlayerData, equal the scripter's figures and the local mirror files, so mirror line numbers are Source line numbers. Every changed hunk was read. GAP: HudController lines 101-159, 257-595, 631-1499 and 1581-1754 were not reread. They are unchanged since mirror 18b and only call `_ownShip`/`isAboardOwnShip()`, which I checked at their definitions.
Play session: none (get_studio_state: Edit only). Edit read only; the loadstring compiles were never called and the clones were never parented.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (mirror 19a, commit 3de83d6, 50 scripts; remote-audit 0 {"handlers":10,"callers":10}, exploit-lint 0, content-lint 0, schema-guard 0 {v2 36631f4f719c5d56}, selene 0, stylua 0)

SCRIPTER ISSUES JUDGED:
- Scripter #1 (149 added lines over 100 columns, kept verbatim from the spec): ACCEPTED, no issue. Every one is a comment, an assert string or a warn string. StyLua `--check` and Selene are clean (F1 0, L2 0), and line width is not a gating convention.
- Scripter #2 (CrewService reads its own CrewShipId): ACCEPTED, no issue.
  - The reads are the writer's own compare-before-write (CrewService.setCrewShipId, `player:GetAttribute(CREW_SHIP_ATTRIBUTE) ~= shipId`) and two Studio-only DevHooks reads (devProbe, devRead).
  - A client-side SetAttribute on a Player does not replicate to the server, so the value read is always the server's own write. The only branch it decides is skip-if-equal; no crew decision reads it.
  - The step-3 privacy rule (no decision trusts a replicated attribute) holds. The literal grep `GetAttribute("CrewShipId")` in ServerScriptService counts 0.
  - The architect may reword "never read by any server code" to "never read for a decision" at the next touch. Nothing to fix.
- Scripter #3 (Studio holds the cycle-19 build): the Game Master's item, not a code defect. On Harbor, Studio and mirror 19a match (50 scripts, hashes above).

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place. `script_grep "PurchaseFinished"` finds 0 matches, and no PromptProductPurchase was added.
- ProcessReceipt count: 0, no products sold (`script_grep "ProcessReceipt"` finds 0 matches).
- PolicyService: not applicable. There is no paid random item and no paid trading. The crew bank split moves earned in-game doubloons only.
- Free text between players: none.
  - The place has 0 TextBox, 0 TextChannel and 0 Team instances (Edit descendant count).
  - The added code contains no TextBox, TextChannel, TextChatService or Teams token.
  - Messages 46-53 are fixed strings that name nobody. The only argument is `{arg}`, a server number: CrewShare's share.
- Client-supplied amount/reward/position/outcome: none. No remote was added and no handler changed shape (remote-audit 10/10). Crews form only through Studio DevHooks. The client change only reads attributes and toggles prompt visibility.
- Aiden's #7 (nothing may move, damage or knock back an avatar): every added line was checked.
  - These tokens appear 0 times: PivotTo, AssemblyLinear/AngularVelocity, any Velocity, ApplyImpulse, BodyForce, VectorForce, AlignPosition, ChangeState, PlatformStand, `.Sit =`, Health, TakeDamage, Explosion, BreakJoints, CFrame, `Position =`, Anchored, WalkSpeed, JumpPower, Weld and Instance.new.
  - The leave path releases seats only through the existing, unplaced helpers:
    - HelmService.forceRelease (HelmService.luau 428): the claim release, then handBack, then unseat.
    - SeatStation.forceRelease (SeatStation.luau 344): `release(seat)` with leftSeat nil, so beginExit (the placing exit) is never taken, then handBack and destroySeatWeld.
  - The listeners are HelmService.init 466-470 and CannonService.init 425-437. Main.leave calls `safeCall("CrewService.clear", …)` first.
- Content (Minimal):
  - Messages 46-53 contain exactly two non-ASCII code points, U+1F7E1 🟡 and U+26F5 ⛵. Both are glyphs that have rendered before (cycles 15 and 11).
  - C2, re-run verbatim on unparented clones in Studio Edit: `CrewShare=46/124 CrewShareMissed=47/272 CaptainBanks=48/257 CrewJoined=49/150 CrewLeft=50/240 CrewEnded=51/250 CrewMateJoined=52/194 CrewMateLeft=53/180 | crew=4/180 synthBase=-2000 rivalBase=-1000 open=false messages=53`. Indices run 46-53, every width is ≤ 338, and the tail is exact.
  - No gambling, romance, violence or fear wording.

VERIFIED CORRECT:
- Security:
  - HudController adds no FireServer or OnServerEvent.
  - Ui_Notify's client handler (HudController 949-958) still checks typeof, integer and `1..#Content.Messages`, so it accepts rows 46-53 automatically.
  - REQUIRED_REMOTES keeps 13 names, and FireAllClients appears 0 times.
- Client logic, open sea:
  - `commandedShipId()` (HudController 94-97) returns CrewShipId only when it is a non-empty string, else `ownShipId`. CrewService writes the captain's ship's ShipId to both the captain and the joiner (CrewService 312/316 per grep), and an empty-string fallback is treated as "no crew".
  - `isAboardOwnShip` (255) compares AboardShipId with the commanded id. BoardingService.updatePlayer now writes AboardShipId from shipFor, so a member aboard the crew ship reads as aboard.
  - The OwnerOnly return in `promptAllowed` (1551) shows the crew ship's prompts and hides the member's laid-up own ship's prompts. This matches the server: CrewRules.canCommand in a crew needs the crew ship.
  - `onShipAdded` (1799) selects by ShipId. On a respawn or stream-in of the commanded ship it reselects; the member's own ship arriving does not steal `_ownShip`.
  - The CrewShipId edge (1870-1880) scans `GetTagged("Ship")` for the commanded ShipId and calls `setOwnShip` (nil until the ship streams in, after which onShipAdded selects it).
    - setOwnShip early-returns on the same model, so the captain's own-ship case is a no-op.
    - It disconnects `_ownShipConnections` before reconnecting, so connections do not stack.
    - The scan has no break. That is harmless because at most one model per ShipId exists at a time: ShipRegistry respawns only from scheduleRespawn after the despawn (ShipRegistry 644-674).
  - The extra `refilterAll()` after setOwnShip is idempotent.
- Client logic, Harbor identity:
  - CrewShipId is never written on a Harbor server: CrewService.init returns before `_live`. So `commandedShipId() == ownShipId` there.
  - isAboardOwnShip and promptAllowed reduce to their mirror-18b expressions (the old `or shipId == CrewShipId` was nil-false).
  - onShipAdded's `ShipId == "Ship_"..UserId` is equivalent to the old `OwnerUserId == UserId`. ShipRegistry.spawnFor names the ship `"Ship_" .. player.UserId` (425), and setSpawnAttributes (241-244) sets the tag, `OwnerUserId = ownerUserId` and `ShipId = ship.Name` together before parenting. AI ships carry OwnerUserId 0 and an AI name, and Studio rivals a negative key, so neither ever matched before or after.
  - The edge branch only runs on a CrewShipId change, which never happens on Harbor.
- Client top-level and headroom:
  - The only new top-level local is `commandedShipId`; `commanded` is function-local.
  - Headroom, measured in Studio Edit with `local _padN = nil` pads after line 1 and loadstring compiles (never called): +32 (+33 fails at 2110, "Out of local registers when trying to allocate tagged"). That is ≥ +30 and equals the scripter's and the spec's figure.
- Data:
  - PlayerData.update call sites are BankService (9), HullService (1), ShipwrightService (1) and TutorialService (1, through pcall). Exactly one is new: BankService.creditPart at BankService 191. Cycle 18 had 8 in BankService.
  - creditPart writes only fields the solo credit already writes: doubloons, stats.valueBanked, chestsBanked, voyagesBanked, protectedVoyagesLeft and robberies. So there is no schema change.
  - creditPart guards its inputs: `isWholeAmount` refuses NaN, infinity, non-integers, ≤ 0 and anything over MaxPayout, and `ownValue < 0 or ownValue % 1 ~= 0` refuses NaN through the modulo.
  - The other arguments are server-derived: chests and robberies come from split, and the member writes pass 0 for both.
  - PlayerSchema and PlayerData have an empty diff from 3778287 (Studio 2245/389928830 and 57582/119306000), and schema-guard reports v2 unchanged.
  - Crews live in server memory only: CrewService touches PlayerData only through `get` and `canWrite`, and contains no DataStore or Async call.
- Cross-system:
  - The CrewShipId writer is CrewService.setCrewShipId only; the readers are HudController (commandedShipId, the NotOwnShip filter unchanged at 618-619) and CrewService's own guard and Studio reads.
  - The ShipId and OwnerUserId attribute names match ShipRegistry.
  - The Balance.Crew and Dev.CrewSynthKeyBase rows exist (C2 tail).
- Conventions:
  - `--!strict` is on line 1 of the 16 Sources (scripter read-back; HudController class LocalScript).
  - No wait(), spawn() or loadstring is in the added code (exploit-lint 0); the only spawn( hits are two task.spawn calls.
  - No magic numbers were added to HudController.
- Not confirmed:
  - The open-sea behaviour (the member's HUD follows the crew ship, the laid-up own ship's prompts hide, and the edge reselects after a stream-in) cannot run live this slice. Every server is a Harbor and crews form only through Studio DevHooks.
  - roblox-playtester or the Game Master can show it in a Studio play session with DevServerMode OpenSea: run CrewJoinRival or CrewAddSynth for the local player, then read on the Client that `localPlayer:GetAttribute("CrewShipId")` equals the rival's ShipId and that the BoardPrompt or CannonPrompt on the crew ship is Enabled while the own ship's prompts are hidden. Then run CrewLeave and confirm `_ownShip` returns to `Ship_<UserId>` (marker and gauges follow).
  - The Harbor regression is a normal Harbor play session: own-ship prompts show, ReturnButton and gauges behave as in cycle 18.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS