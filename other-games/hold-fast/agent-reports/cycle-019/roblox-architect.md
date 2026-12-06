=== CYCLE 19 PATCHES ===

### P1 — Header echo and the cycle-19 summary
<<<<<<< FIND
Cycle: 18 | Studio: 0ea5a4f3-07ad-4595-a0f9-bf19b33eabea (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-018/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5c2 Splash and chase" (cycle 18). This revision makes the victim's counterplay build-ready as slice **M5c2**.
=======
Cycle: 19 | Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-019/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5d Crews" (cycle 19). The slice is built as **M5d1 Crew core**. This revision is written against mirror 18b (48 scripts, 13 remotes), which is staged as v235 (roblox-publisher verify, cycle 18). The schema baseline is v2 36631f4f719c5d56.

M5d1 stays dark on live servers. While `Balance.Server.OpenSeaEnabled` is false, every live server is a Harbor, and on a Harbor server:
- `CrewService.init` returns after its config asserts. No crew can exist, so no attribute is written and no streaming persistence changes.
- Every refactored owner check reduces to the expression it replaces:
  - `shipFor` = `ShipRegistry.getShip`;
  - `canCommand` = `getOwner(ship) == player`;
  - `membersOf` = `{}`;
  - `playersOf` = `{owner}`;
  - `bankPlan` = nil.
- HudController's commanded ship is `Ship_<UserId>`. It follows a crew ship only when `CrewShipId` exists, and that attribute is never written on a Harbor server.

M5d1 adds:
- the pure `CrewRules` and the new `CrewService`: membership, the laid-up own ship, `shipFor`, `canCommand`, the hop lock, the seat-release listener, the crew ship's streaming persistence for real members, and the Studio synthetic crewmates;
- 23 serve call sites in BoardingService, HelmService, CannonService, SeatStation, HullService, CargoService and BankService;
- the captain-banks split in BankService (conserved exactly);
- three steal-coherence changes in StealService/StealRules:
  - Protected means every member (the shooter side stays the shooter's own Protected);
  - the respawn grace belongs to the firing ship;
  - same-crew, crew-hop and interim member grabs are refused;
- HudController's commanded ship;
- `ShipRegistry.devRivalShip` (Studio only);
- Balance `Crew` and Dev rows, and Messages 46-53;
- DevHooks for crews.

There is no new remote (Crew_Splash from cycle 18 is unchanged) and no new GUI. Invites, CrewView and the crew steal layer are slice **M5d2** (cycle 20).

Counts: 0 parts; 50 scripts (2 new, 14 changed); 13 remotes; no schema change. The decisions are in the changelog, "Cycle 19 (M5d1 Crew core, TYPE B)".

Cycle 18's revision: TYPE B "M5 Open Sea", slice "M5c2 Splash and chase" (cycle 18). This revision makes the victim's counterplay build-ready as slice **M5c2**.
>>>>>>> REPLACE

### P2 — Changelog list
<<<<<<< FIND
M5c1 Steal (cycle 17) and M5c2 Splash and chase (cycle 18) are in the changelog.
=======
M5c1 Steal (cycle 17), M5c2 Splash and chase (cycle 18) and M5d1 Crew core (cycle 19) are in the changelog.
>>>>>>> REPLACE

### P3 — Slice line
<<<<<<< FIND
Slice: M5c2 Splash and chase (cycle 18; TYPE B "M5 Open Sea"; code, config, GUI and docs only, no world or template change; dark on live servers)
=======
Slice: M5d1 Crew core (cycle 19; TYPE B "M5 Open Sea", the first half of "M5d Crews"; code, config and docs only, no world, template, remote or GUI change; dark on live servers)
>>>>>>> REPLACE

### P4 — Originality source
<<<<<<< FIND
Originality source: online. Cycle 18 ran the brief TYPE B re-check on 2026-10-08:
=======
Originality source: online. Cycle 19 ran the brief TYPE B re-check on 2026-10-09 with one web search ("roblox pirate ship crew game sail together split treasure"):
- It re-found Cargo Pirates (a row) and Pirate Legends (Also checked). Pirate Legends' listing describes crew roles on one ship, assigned by the captain.
- It adds no row. Crews sharing one ship are a genre staple.
- M5d1 is dark on live servers and changes no title, icon, keyword or zone layout.

Cycle 18 ran the brief TYPE B re-check on 2026-10-08:
>>>>>>> REPLACE

### P5 — PART BUDGET marker
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 17; D0 parts=306). Cycle 18 (M5c2) adds 0 parts
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 18; D0 parts=306). Cycle 19 (M5d1) adds 0 parts in Workspace and 0 in ServerStorage. A crew uses ships that already exist: each member keeps his own ship, laid up at its berth. Cycle 18 (M5c2) adds 0 parts
>>>>>>> REPLACE

### P6 — Notes for the Game Master: cycle 19
<<<<<<< FIND
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout
=======
- **Cycle 19 (M5d1 Crew core)** (Build Order, "M5d1 Crew core (cycle 19)"):
  - **Stage.** v235 (cycle 18) is the current stage. Cycle 19 is staged by a new Path B publish, which roblox-publisher asks for at step 8.
  - **World.** 0 parts anywhere. The template does not change, so the world-builder is not called.
  - **Scripts.** 50 in total:
    - 2 new: `ServerScriptService.Services.CrewRules` and `CrewService`;
    - 14 changed: Balance, Content, ShipRegistry, BoardingService, HelmService, CannonService, SeatStation, HullService, CargoService, BankService, StealRules, StealService, Main and HudController;
    - byte-identical: PlayerSchema, PlayerData, MatchmakingService, GuideView, CrewController, ShipwrightController and StealView.
  - **Remotes and GUI.** 13 remotes, unchanged. No GuiObject is added or changed.
  - **Data.** No schema change.
  - **The Game Master:**
    - runs D0, C1 and C2 in Edit;
    - runs sessions H (Harbor parity), CC (captain with synthetic members) and CM (member of a synthetic captain's crew);
    - is the only caller of the crew DevHooks.
  - **computer-player** runs call H, call T (with its step-8 DropButton change) and call CR.
  - **At step 8** the Game Master:
    - replaces the M5d next_planned row with M5d2 and amends M5e, M5f, M5g and Tooling;
    - annotates #9 and #35;
    - records the decisions.
- **Decisions recorded.** This document applies your four cycle-3 decisions throughout
>>>>>>> REPLACE

### P7 — Changelog: Cycle 19
<<<<<<< FIND
## Cycle 18 (M5c2 Splash and chase, TYPE B)
This is the fifth slice of M5 "Open Sea".
=======
## Cycle 19 (M5d1 Crew core, TYPE B)
This is the sixth slice of M5 "Open Sea". M5c2 passed the quality gate in cycle 18 and is STAGED as v235 (Path B; verify IDENTICAL). Mirror 18b is identical to v235. The slice comes from next_planned[0], the M5d row.

**Sources.** Four surveys and one verifier round were checked against this document, mirror 18b, luau-notes and the Roblox docs. The surveys covered:
- server call sites;
- platform and testability;
- exploits, privacy and kid safety;
- experience and UI.

The architect has no Studio access. Studio facts are marked "(survey read)", and step 0 measures them again.

**Scope: split.** The whole M5d row cannot be built and proven in one cycle. It holds:
- about 37 refactored server sites;
- a new service;
- 3-4 remotes, each needing its client (R1 fails a handler that no client file fires);
- a new client script plus a ui-designer pass;
- the anti-harassment rules;
- the bank split;
- the full crew steal layer: one answering ship for every carry, C1/C2, crew reclaim and splash, and the crew pair lock;
- two Studio synthetic-crew harnesses.

Each earlier steal slice needed its own cycle and a fix round. M5d is therefore split the way M5c was:
- **M5d1 Crew core (cycle 19)** is everything below. Crews form only through Studio DevHooks, so no player can form one on any server until M5d2.
- **M5d2 Crew invites and crew steal (cycle 20)** has its own next_planned row (Build Order, step 8). It holds the remotes, CrewView, the anti-harassment set and the crew steal layer.

Every M5d1 behaviour is proven solo:
- pure tables (C1);
- local Play with the player as captain of synthetic members (session CC);
- local Play with the player as a member of a Studio rival's crew (session CM and call CR);
- the Harbor regressions (session H, calls H and T).

A real two-account crew is Aiden's M5g step (L15, written in M5d2). It is never quality-gate evidence. No two-client probe is planned.

**The rules** (open-sea servers only; a "Crews" block follows the Steal rules):
- **A crew** is one captain and up to `Crew.MaxSize − 1` (3) members, held in CrewService's memory. The captain owns the crew ship. Crews exist only on an open-sea server, and only between graduated players.
- **The laid-up own ship.** A member keeps his own ship. Joining needs:
  - the member's own ship laid up: present, not Sinking, anchored, HullRoot inside a SafeZone;
  - its rack empty (CargoCount 0);
  - the member not carrying, not seated (and not AtHelm or AtCannon) and writable;
  - no crew-hop lock with that crew.

  While he serves, the crew ship is the only ship he commands. His laid-up ship is never his to sail, stow on or bank from, so a crew never sails two ships, and an empty laid-up rack in safe water has nothing to rob. ShipRegistry keeps one ship per player.
- **canCommand(player, ship, verb)** uses the closed verb set Helm, Cannon, Stow, Repair, Ashore and Bank. An unknown verb is always refused.
  - Off the open sea, or with no crew, it is `getOwner(ship) == player`.
  - In a crew, the ship must be the crew ship, and Bank is the captain's alone.
- **shipFor(player)** is the crew ship in a crew (nil while it respawns), else `getShip(player)`. Every serve site that names "your ship" asks it: AboardShipId, the berth and landing boards, and Ship_ReturnRequest.
- **membersOf(ship)** lists the real non-captain members of the crew the ship carries. StopWhenEmpty counts the owner plus them, so a ship sailed by a crewmate keeps sailing while the captain swims.
- **playersOf(ship)** is the owner plus membersOf. ShipSinking, Leak and Raided reach every sailor, with no names.
- **Streaming.** ShipRegistry makes a player ship PersistentPerPlayer for its owner only. CrewService also adds every real member as a persistent player of a real captain's crew ship (on join, and again when that ship respawns), and removes him when he leaves. So a member's HUD, marker and ReturnButton keep the crew ship at any distance. Studio rivals are Atomic and skipped. Every engine call runs in pcall.
- **Leave, removal, disband.**
  - In one frame: the record goes, CrewShipId clears, the persistence goes, and the leaver is hop-locked with the captain and every remaining member, both ways (`Crew.LeaveGrabLockSeconds` 180, keyed by UserId, so a rejoin keeps it).
  - The `onMemberLeft` listeners in HelmService and CannonService release his seats on the crew ship with forceRelease: the claim first, then the seat, never placed.
  - No avatar is moved (#7). A Return takes him home.
  - A captain leaving the crew or the server, or a Studio rival's ship despawning, disbands the crew (CrewEnded). Main's leave runs `CrewService.clear` first, so seats are released while the ships exist. A DevHooks Rejoin runs the same leave (proven by CC4c and CM9b).
  - A captain's leave still forgets the crew rack, exactly as a solo leave does today (a loss, not a leak). A captain hand-off is a later feature.
- **The bank split** happens at the captain's BankPrompt, or the Studio synthetic captain's DevHooks CrewBank.
  - The eligible members are the plan's writable ones. With n = eligible + 1, each eligible member gets `total // n` and the captain gets the rest (`CrewRules.bankShares`). The own value is split the same way.
  - An unwritable member is skipped (CrewShareMissed, nothing paid), and his part stays with the crew.
  - The order, in one frame with no yield:
    1. the captain's write; a refusal moves nothing;
    2. `takeForBank`;
    3. each eligible member's write. A member write that fails in that frame moves its part to the captain in a second write: never retried, never paid twice;
    4. the toasts and the salvage.
  - Stats:
    - each paid part adds `valueBanked` (its own-value part), and `voyagesBanked +1` plus the open-sea protected decrement when the rack held an own chest;
    - `chestsBanked` and `robberies` go to the captain only.
    - The own-value part is a stat only. The captain's own part can exceed his doubloon part by the floor carry (own 203, stolen 5, three members: 53 against 52), so it is never compared with the doubloon amount.
  - Value is conserved: captain + Σ shares = total (C1's exhaustive table), and Σ own parts = ownPayout.
- **Protected (crew):**
  - a crew ship is Protected only while its captain is (failing closed, as today) and every member is (a writable profile with voyages left; an unwritable member counts as not Protected);
  - the shooter side stays the shooter's own Protected (`isPlayerProtected(shooter)`, unchanged), so a Protected player never lands a hit from any ship. Because the shooter needs canCommand Cannon (captain or member), an unprotected shooter already means an unprotected crew ship;
  - the badge (Steal_State) shows Protected only when the crew ship is Protected, and voyages left stay the player's own;
  - ProtectedShot reads the shooter's own protection (`ownProtection`), so a Protected member whose shot is refused still hears it.
- **The grace belongs to the ship.** A shot from any sailor ends the firing ship's owner's grace (`ownerKeyOf(firingShip)`), so a graced crew ship cannot shoot while it is immune.
- **Grabs:**
  - `ownShip` also covers the thief's crew (sameCrew), and a crewmate's laid-up ship;
  - a new refusal, `crewhop`, covers the hop lock;
  - an interim refusal, `crew`, refuses any member's grab. M5d2 lifts it when the crew ship answers a member's carry. A captain grabs exactly as a solo player does.
- **CrewShipId** is the crew ship's ShipId (`Ship_<UserId>`, or `Rival_<n>` in Studio), set for the captain and every member. It is written only by CrewService, only on an open-sea server, and never read by any server code.

**Live-safety contract.** The reviewer proves "unchanged on Harbor" for every refactored path:
1. **The site table** (Script Modifications, "Cycle 19"): file:line, the old expression, the new call, and its Harbor reduction. Each diff is mechanical.
2. **CrewService.init** returns at `serverMode() ~= "OpenSea"` before `_live = true` or any listener. `_crews`, `_crewOf`, `_hops` and `_synth` are written only by paths that start behind `_live` (join, leave, the dev mutators) or behind `RunService:IsStudio()`. So on a Harbor server:
   - `crewOfPlayer` and `crewOfShip` are always nil;
   - `canCommand` = `CrewRules.canCommand({live=false…})` = `isOwner` for each known verb (C1 rows "noCrew" and "dark");
   - `membersOf` returns the frozen EMPTY;
   - `bankPlan` is nil;
   - `hopLocked`, `sameCrew` and `isMember` are false;
   - no AddPersistentPlayer or RemovePersistentPlayer runs.
3. **Greps.**
   - `CrewShipId` has SetAttribute sites only in CrewService (setCrewShipId), and no server GetAttribute.
   - `AddPersistentPlayer`/`RemovePersistentPlayer` appear only in ShipRegistry.spawnFor and CrewService.setPersistent.
   - There is no `FireAllClients`.
   - Every `CrewService.dev` mutator returns `dark` before any write off the open sea.
   - pvpAllowed's `shooterProtected = isPlayerProtected(shooter)` is byte-identical.
4. **Play proof:**
   - session H (H1 CrewProbe parity k/k with `live=false` and `crewAttrs=0`; H2 every crew op `dark` or `refused nocrew`; H3 the HUD follows `Ship_<uid>`; H4/H5 the cycle-18 bank and despawn parity verbatim; H6 Return parity from 124 studs);
   - computer-player call H (board, helm, StopWhenEmpty while walking, ladder, cannon prompt and command);
   - computer-player call T (ashore, landing board, the onDrop own-deck auto-stow at step 8, the StowPrompt at step 8b, bank).
   - Repair/Bail, placeOnDeath, the stolen-drop branch (open sea only), the SeatStation re-claim and the Leak/ShipSinking toasts rest on the diff, plus C1 and H1's verb parity.

**ShipId decision.** No player attribute named ShipId is added. It would replicate on every live server and collide with the ship model's own ShipId. `CrewShipId` is the one crew fact:
- on a Harbor server, and therefore on every live server before M5g, it never exists;
- on an open-sea server it replicates to every client. That reveals crew membership, which is visible by sight anyway, and UserIds are already in ship names. It is accepted, because the roster, protection and voyages never go into an attribute.

The four client files that hard-code `Ship_<UserId>`:
- HudController follows the commanded ship;
- GuideView (tutorial only; crews are graduated only), CrewController (the voyage badges match the owner-only canVoyage) and ShipwrightController (Harbor only) stay byte-identical.

**Privacy and data:**
- PlayerSchema is byte-identical (v2 36631f4f719c5d56). The split writes only existing v2 fields.
- Crews, hop locks, the synthetic records and the ledger are server memory.
- Toasts name nobody. There is no TextBox, no remote and no Teams use.
- `#Teams:GetChildren() == 0` is asserted, because Teams would change every server's player list.

**Counts:**
- 0 parts; 50 scripts; 13 remotes.
- Balance: `Crew.MaxSize` and `LeaveGrabLockSeconds`; `Dev.CrewSynthKeyBase`.
- Content: Messages 46-53.
- No schema change.

**Proof:**
- in Edit: D0, C1 (204 cases), C2;
- sessions H, CC (with CC4b: a Protected captain's shot from his unprotected crew ship is still refused, toast 45; CC4c: full, and a Rejoin while crewed) and CM (with CM8b: a member's shot ends the firing ship's grace; CM9b: a Rejoin while crewed);
- computer-player calls H, T and CR;
- mirror-gate PASS: R1 has nothing new, and there is no S0-S3.

**Survey and verifier proposals not taken** (reasons in the cycle report's decision summary):
- the whole row in one cycle;
- any new `Crew_*` remote or crew GUI this cycle;
- a ShipId player attribute;
- Teams or tags;
- despawning a member's ship;
- a member's other verbs on his laid-up ship;
- the firing ship's Protected as the shooter side;
- the skipped share to the captain over an all-recipient divisor, and the voyage roster;
- losing a failed member write;
- clamping the captain's own-value part;
- CrewController's servingId;
- auto-leave at handoff;
- a CaptainOnly prompt attribute;
- extending getShipById to rivals;
- a rival-count cap;
- sticky Protected loss, the crew pair lock and the answering-ship rewrite (all M5d2);
- respawn boarding of members.

## Cycle 18 (M5c2 Splash and chase, TYPE B)
This is the fifth slice of M5 "Open Sea".
>>>>>>> REPLACE

### P8 — Originality verdict
<<<<<<< FIND
The cycle-18 re-check adds Classic Pirates. The verdict stands: its loss surface is everything you carry when you are sunk, while ours never moves cargo by sinking, and a raided chest can come back.
=======
The cycle-18 re-check adds Classic Pirates. The verdict stands: its loss surface is everything you carry when you are sunk, while ours never moves cargo by sinking, and a raided chest can come back. The cycle-19 re-check (web search 2026-10-09) re-found Cargo Pirates and Pirate Legends. Crews on one ship are a genre staple. Ours keeps the hook: the base ship is never taken, a member keeps his own ship, and a crew splits one bank. The re-check adds no row.
>>>>>>> REPLACE

### P9 — Service tree: CrewRules and CrewService
<<<<<<< FIND
    CrewService             (ModuleScript) [M5d]  crews, invites, CrewShipId
=======
    CrewRules               (ModuleScript) [cycle 19, M5d1]  pure: Verb (Helm, Cannon, Stow, Repair, Ashore, Bank), canCommand, joinRefusal, bankShares, pairKey
    CrewService             (ModuleScript) [cycle 19, M5d1]  OpenSea only: crews in server memory, shipFor, canCommand, membersOf/playersOf, everyMemberProtected, sameCrew, isMember, hopLocked, bankPlan, onMemberLeft, clear, CrewShipId (its only writer), the crew ship's streaming persistence for real members; Studio-only dev ops, synthetic crewmates and the ledger (devPay); [M5d2] invites and Crew_State
>>>>>>> REPLACE

### P10 — Service tree: ShipRegistry
<<<<<<< FIND
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, adoptPart [M2], [cycle 14, M5a] the boot mode cached at init, the berth order by server mode, inSafeZone and devState; [cycle 17, M5c1] releasePart, inSafeZoneGrown and the Studio-only devSpawnRival/devDespawnRival (_rivalShips)
=======
    ShipRegistry            (ModuleScript) [M1]  spawn/despawn ships at berths, lookups, adoptPart [M2], [cycle 14, M5a] the boot mode cached at init, the berth order by server mode, inSafeZone and devState; [cycle 17, M5c1] releasePart, inSafeZoneGrown and the Studio-only devSpawnRival/devDespawnRival (_rivalShips); [cycle 19] the Studio-only devRivalShip
>>>>>>> REPLACE

### P11 — Service tree: the crew remotes move to M5d2
<<<<<<< FIND
    Crew_Invite             (RemoteEvent) [M5d]
    Crew_Respond            (RemoteEvent) [M5d]
=======
    Crew_Invite             (RemoteEvent) [M5d2]  not created in cycle 19: R1 needs its handler and CrewView in one build
    Crew_Respond            (RemoteEvent) [M5d2]  not created in cycle 19 (action index; Data Flow)
    Crew_State              (RemoteEvent) [M5d2]  server -> one client; not created in cycle 19
>>>>>>> REPLACE

### P12 — Service tree: CrewGui
<<<<<<< FIND
UIAnimations (ui-designer); M5d adds the crew list
=======
UIAnimations (ui-designer); M5d2 adds CrewPanel and the CrewView module
>>>>>>> REPLACE

### P13 — Scripts Detail: CrewService
<<<<<<< FIND
- **CrewService** [M5d]:
  - crews of up to `Crew.MaxSize`;
  - one resolver, `shipFor(player)`, and one predicate, `canCommand(player, ship, verb)`, replace the owner checks at every call site;
  - the captain banks, and the split follows BankService's rounding rule;
  - crews exist only in OpenSea and only for graduated players, so the tutorial guide never sees one;
  - it sets `CrewShipId`.
=======
- **CrewRules** [cycle 19, M5d1] (ModuleScript, ServerScriptService.Services.CrewRules).
  - It is pure: the closed `Verb` set, `canCommand(facts)`, `joinRefusal(facts)`, `bankShares(total, paidMembers)` and `pairKey(a, b)`.
  - It requires nothing, so C1 tests it on a clone in Edit.
- **CrewService** [cycle 19, M5d1] (ModuleScript, ServerScriptService.Services.CrewService).
  - Purpose: crews on an open-sea server.
  - Key functions:
    - `shipFor`, `canCommand`, `membersOf` and `playersOf`;
    - `everyMemberProtected`, `sameCrew`, `isMember`, `inCrew` and `hopLocked`;
    - `bankPlan` and `devPay`;
    - `onMemberLeft` and `clear`;
    - `dev`, and `init`.
  - Depends on: ShipRegistry, PlayerData, MatchmakingRules (pure), CrewRules, Balance and Content. It requires no service that requires it.
  - Required by: BoardingService, HelmService, CannonService, SeatStation, HullService, CargoService, BankService, StealService and Main.
  - Crews exist only in OpenSea and only for graduated players, so the tutorial guide never sees one. The captain banks with the split. It is the only writer of `CrewShipId`, and it keeps a real captain's crew ship streaming-persistent for every real member.
  - The full code is in Script Modifications, "Cycle 19". M5d2 adds the invites.
>>>>>>> REPLACE

### P14 — Data Flow: Ship_ReturnRequest
<<<<<<< FIND
3) own ship exists; character guard passes 4) not aboard own ship AND
=======
3) `CrewService.shipFor(player)` exists (your own ship; [cycle 19] your crew's ship while you serve in a crew on an open-sea server); character guard passes 4) not aboard that ship AND
>>>>>>> REPLACE

### P15 — Data Flow: Cannon_Command
<<<<<<< FIND
4) the ship: the player owns it (crew [M5]); not `Sinking`;
=======
4) the ship: `CrewService.canCommand(player, ship, Cannon)` (the owner; [cycle 19] on an open-sea server also a member of the crew it carries); not `Sinking`;
>>>>>>> REPLACE

### P16 — Data Flow: the M5d2 crew remotes
<<<<<<< FIND
| Crew_Invite [M5d] | RemoteEvent | client -> server | `targetUserId` (picked from a player list) | rate limit; integer; target in this server, not self, not in a crew; caller is captain; crew below `Crew.MaxSize`; `Crew.InviteCooldownSeconds` | pending invite with TTL; Ui_Notify to target |
| Crew_Respond [M5d] | RemoteEvent | client -> server | `accept: boolean` | rate limit; boolean; a pending, unexpired invite exists | join the crew (sets `CrewShipId`) or clear the invite |
=======
| Crew_Invite [M5d2, planned; not built in cycle 19] | RemoteEvent | client -> server | `candidateIndex, listVersion` (into the server's own Crew_State candidate list; never a UserId) | Planned order (cycle 20 specifies it): 1) rate limit 2) `if not _live then return end` 3) whole numbers in range; listVersion current 4) caller is crewless or a captain with a free slot 5) per-captain cooldown, one pending invite per target, a per-pair decline mute, `CrewRules.joinRefusal` for both. Silent, with one nameless toast | a pending invite with an id and a TTL; Crew_State to both |
| Crew_Respond [M5d2, planned] | RemoteEvent | client -> server | `actionIndex` (Accept, Decline, Leave, Remove) plus `inviteId` or `memberIndex` | 1) rate limit 2) `_live` 3) whole numbers in range 4) Accept: inviteId == the server's pending id, then joinRefusal; Leave: never refused; Remove: captain only | join, decline (mute), leave or remove (the M5d1 leave effects) |
| Crew_State [M5d2, planned] | RemoteEvent | server -> client | the owner-only roster, candidates, pending invite and version (numbers and booleans only) | no OnServerEvent handler (the Steal_State pattern) | CrewView |
>>>>>>> REPLACE

### P17 — Data Flow: StealPrompt check 6
<<<<<<< FIND
    6. not the thief's own ship: OwnerUserId ≠ thief.UserId and getOwner ≠ thief. This is the server side of NotOwnShip; crews come in M5d;
=======
    6. not the thief's own ship: OwnerUserId ≠ thief.UserId and getOwner ≠ thief. This is the server side of NotOwnShip. [cycle 19] It is also never his crew's ship or a crewmate's laid-up ship (`CrewService.sameCrew`); refusal `own`;
       - 6a. [cycle 19] no crew-hop lock between the thief and the ship's owner key (`CrewService.hopLocked`); refusal `crewhop`;
       - 6b. [cycle 19, M5d1 interim] the thief is not a crew member who is not its captain (`CrewService.isMember`); refusal `crew`. M5d2 lifts this.
>>>>>>> REPLACE

### P18 — Data Flow pushes: cycle 19
<<<<<<< FIND
  - Later pushes:
    - `CrewShipId` [M5d].
=======
  - Cycle 19 (M5d1) pushes:
    - The player attribute `CrewShipId` is the ShipId of the crew ship you serve on, for the captain too. CrewService is its only writer. It is written only on an open-sea server, only while you are in a crew, and cleared on leave. No server code reads it.
    - `Ui_Notify` gains CrewShare (46, arg = your part), CrewShareMissed (47), CaptainBanks (48), CrewJoined (49), CrewLeft (50), CrewEnded (51), CrewMateJoined (52) and CrewMateLeft (53). No toast names a player.
    - A real member is a persistent streaming player of a real captain's crew ship while he serves (engine replication, no payload).
    - Crews, hop locks, synthetic records and the ledger stay in server memory.
  - Later pushes:
    - [M5d2] `Crew_State` to the one player.
>>>>>>> REPLACE

### P19 — Steal rules: own ship and crews
<<<<<<< FIND
  - It is not the thief's own ship. From M5d: not the victim's crew, and not a player who left that crew within `Crew.LeaveGrabLockSeconds`. Until M5d, "crew" means the owner alone.
=======
  - It is not the thief's own ship. [cycle 19] It is also not the thief's crew's ship or a crewmate's laid-up ship (`own`), and no crew-hop lock pairs the thief with the ship's owner key (`crewhop`; `Crew.LeaveGrabLockSeconds`, both ways, set at every leave, removal and disband). [M5d1 interim] A crew member who is not the captain cannot grab (`crew`) until M5d2 answers his carry by the crew ship.
>>>>>>> REPLACE

### P20 — Steal rules: Protection
<<<<<<< FIND
- **Protection:** a ship is Protected while its owner has `stats.protectedVoyagesLeft > 0`. From M5d, its captain and every crew member must have it.
=======
- **Protection:** a ship is Protected while its owner has `stats.protectedVoyagesLeft > 0`. [cycle 19] A crew ship is Protected only while its captain is and every member is. A member counts only with a writable profile and voyages left; a Studio synthetic member counts by its own flags. The shooter side stays the shooter's own Protected (unchanged), so a Protected player never lands a hit from any ship, and his refused shot still sends ProtectedShot.
>>>>>>> REPLACE

### P21 — The Crews rules block
<<<<<<< FIND
## Config (Balance)
| Key | Type | Default | Read by | Why |
=======
**Crews [M5d1, cycle 19]** (CrewService with the pure CrewRules; open-sea servers only; the code is in Script Modifications, "Cycle 19").
- **Who:**
  - a captain (the crew ship's owner) and up to `Crew.MaxSize − 1` members, all graduated;
  - in M5d1 crews form only through Studio DevHooks: `CrewAddSynth`, the captain's synthetic members; and `CrewJoinRival`, you join a Studio rival's crew;
  - M5d2 adds invites.
- **Join** (`CrewRules.joinRefusal`, first match):
  - `dark`, `self`, `increw`, `captain` (the captain serves in another crew), `graduation`, `captainship` (missing or Sinking), `full`, `crewhop`;
  - then, for a real joiner only: `notsaving`, `carrying`, `seated` (SeatPart, AtHelm or AtCannon), `laidup` (own ship present, not Sinking, anchored, HullRoot inside a SafeZone) and `cargo` (own CargoCount ≠ 0).
- **Command** (`CrewService.canCommand(player, ship, verb)`; verbs Helm, Cannon, Stow, Repair, Ashore, Bank):
  - with no crew it is `getOwner(ship) == player`;
  - in a crew, only the crew ship, and Bank is the captain's;
  - an unknown verb is refused.
- **Serve sites:**
  - `shipFor` answers AboardShipId, the berth and IsleLanding boards and Ship_ReturnRequest;
  - StopWhenEmpty counts the owner plus `membersOf`;
  - ShipSinking, Leak and Raided reach `playersOf`;
  - a member at the crew ship's BankPrompt hears CaptainBanks.
- **Streaming:** a real member is a persistent player of a real captain's crew ship while he serves (added on join and on the ship's respawn, removed on leave).
- **Bank:**
  - n = 1 + the writable members; each member gets `total // n` (CrewShare), and the captain gets the rest (Banked);
  - the own value is split the same way (a stat; never compared with the doubloon part);
  - unwritable members are skipped (CrewShareMissed);
  - the captain writes first, then the rack empties, then the members write. A member write that fails moves its part to the captain in the same frame;
  - chestsBanked and robberies go to the captain only.
- **Leave** (DevHooks CrewLeave and CrewKickSynth, a server leave or a Rejoin):
  - the record, CrewShipId, the persistence, the hop locks, the seat listeners and the toast, all in one frame;
  - a captain's leave disbands the crew (CrewEnded);
  - no avatar is moved.
- **Steal:** see the Steal rules (own, crewhop, the M5d1 interim `crew`, Protected; the shooter side stays the shooter's own Protected; a shot ends the firing ship's grace).

## Config (Balance)
| Key | Type | Default | Read by | Why |
>>>>>>> REPLACE

### P22 — Config: crew remote cooldowns move to M5d2
<<<<<<< FIND
| RemoteCooldowns.Crew_Invite / Crew_Respond [M5d] | number | 1 / 0.5 | RateLimiter (CrewService) | |
=======
| RemoteCooldowns.Crew_Invite / Crew_Respond [M5d2] | number | 1 / 0.5 | RateLimiter (CrewService) | not added in cycle 19: no remote reads them until M5d2 |
>>>>>>> REPLACE

### P23 — Config: Crew rows
<<<<<<< FIND
| Crew.MaxSize / InviteTtlSeconds / InviteCooldownSeconds [M5d] | number | 4 / 60 / 10 | CrewService | |
=======
| Crew.MaxSize [cycle 19, M5d1] | number | 4 | CrewService (CrewRules.joinRefusal; init asserts a whole number ≥ 2) | the captain and three members: one ship's helm and cannons with room to spare. Members keep their own berths, so crews never seat more players than berths |
| Crew.InviteTtlSeconds / InviteCooldownSeconds / DeclineMuteSeconds [M5d2] | number | 60 / 10 / 300 | CrewService | not added in cycle 19: no reader until the invites |
>>>>>>> REPLACE

### P24 — Config: Crew.LeaveGrabLockSeconds
<<<<<<< FIND
| Crew.LeaveGrabLockSeconds [M5d] | number | 180 | StealService, CrewService | no grab between a crew and a player who left it this recently (crew hopping) |
=======
| Crew.LeaveGrabLockSeconds [cycle 19, M5d1] | number | 180 | CrewService (the hop locks; init asserts ≥ 0), StealService (grabFacts.crewHop), CrewRules.joinRefusal (`crewhop`) | No grab and no re-join, either way, between a player who left a crew (leave, removal or disband) and that crew's captain or any member, for 3 min. The lock is keyed by UserId, so a rejoin keeps it |
>>>>>>> REPLACE

### P25 — Config: Dev.CrewSynthKeyBase
<<<<<<< FIND
| Graduation.MinBankedVoyages [cycle 15, M5b] | number | 1 | MatchmakingService (MatchmakingRules.graduated) |
=======
| Dev.CrewSynthKeyBase [cycle 19] | number | -2000 | CrewService.dev (CrewAddSynth), init assert (< Dev.RivalKeyBase) | Studio only. Synthetic crewmates are -2001, -2002, …, 1,000 below the rival keys and far below Studio test players (-1..-8). A synthetic is known by CrewService's own `_synth` record, never by its sign. CrewAddSynth refuses a key that a rival or a Player holds |
| Graduation.MinBankedVoyages [cycle 15, M5b] | number | 1 | MatchmakingService (MatchmakingRules.graduated) |
>>>>>>> REPLACE

### P26 — Content: Messages 46-53
<<<<<<< FIND
  - Rows 31-35 are appended at the end, so every earlier index is unchanged, and the client's range check grows with `#Content.Messages`.
=======
  46. CrewShare "+{arg} 🟡 crew share!" [cycle 19, M5d1] (BankService; each paid crew member; arg = his part).
  47. CrewShareMissed "Not saving: your share went to the crew 🟡" [cycle 19] (BankService; a member skipped as unwritable, or whose write failed).
  48. CaptainBanks "Your captain banks the crew's chests ⛵" [cycle 19] (BankService; a member at the crew ship's BankPrompt).
  49. CrewJoined "You joined the crew! ⛵" [cycle 19] (CrewService; the joiner).
  50. CrewLeft "You're sailing your own ship again ⛵" [cycle 19] (CrewService; a member who left; M5d2 also sends it on removal, so a removal is never singled out).
  51. CrewEnded "Your captain left, so the crew ended ⛵" [cycle 19] (CrewService; every member at a disband).
  52. CrewMateJoined "A new crewmate is aboard! ⛵" [cycle 19] (CrewService; the captain).
  53. CrewMateLeft "A crewmate left the crew ⛵" [cycle 19] (CrewService; the captain).
  - [cycle 19] Rows 46-53 are appended. Their glyphs (⛵ 🟡) already render, and there is no ⚓, 👤 or 👥 (bug #57). No row names a player. C2 measures each at 14 px GothamBold against the Toast's 338 px (survey read: at most 272).
  - Rows 31-35 are appended at the end, so every earlier index is unchanged, and the client's range check grows with `#Content.Messages`.
>>>>>>> REPLACE

### P27 — Player Data: no schema change
<<<<<<< FIND
## Player Data
- **[cycle 18, M5c2] No schema change.**
=======
## Player Data
- **[cycle 19, M5d1] No schema change, and I am sure.**
  - PlayerSchema and PlayerData are byte-identical.
  - The crew split writes only existing v2 fields, through `PlayerData.update` (synchronous, never yielding): `doubloons`, `stats.valueBanked`, `chestsBanked` (captain only), `voyagesBanked`, `protectedVoyagesLeft` and `robberies` (captain only).
  - There is no new writer module: BankService stays the only doubloon writer.
  - Crews, hop locks, the synthetic records and the Studio ledger are server memory.
  - Step 0 and step 5 read the schema hash v2 36631f4f719c5d56 unchanged.
- **[cycle 18, M5c2] No schema change.**
>>>>>>> REPLACE

### P28 — UI Brief: M5d1 adds no GuiObject
<<<<<<< FIND
## Signature Moments
=======
**M5d1 crews (cycle 19): no GuiObject.**
- Nothing is added, moved or restyled, and the ui-designer has no M5d1 scope.
- HudController follows the commanded ship: `CrewShipId` when set (open-sea servers only), else `Ship_<UserId>`. So CompassBar, the gauges, HullGauge, CargoLabel, OwnShipMarker, ReturnButton, the aboard tests, the berth prompt filter and the OwnerOnly filter follow the crew ship. A member's own laid-up ship's OwnerOnly prompts hide. GuideView (tutorial) and the server's CourseService stay on the player's own ship.
- On a Harbor server every pixel is unchanged.
- M5d2 adds `ShipHud.CrewButton`, `ShipHud.InviteCard` and `CrewGui.CrewPanel`, with a CrewView module and a ui-designer pass. The surveys' geometry (CrewButton Pos (0.02,0.47) Size (0.10,0.13); InviteCard Pos (0.30,0.27) Size (0.40,0.27)) is the starting point for cycle 20.

## Signature Moments
>>>>>>> REPLACE

### P29 — Script Modifications: Cycle 19
<<<<<<< FIND
## Script Modifications
**Cycle 18** (M5c2 Splash and chase, TYPE B). CURRENTLY = the cycle-17 mirror at a4da3e6
=======
## Script Modifications
**Cycle 19** (M5d1 Crew core, TYPE B). CURRENTLY = mirror 18b, staged as v235 (48 scripts, 13 remotes). Anchors are quoted from mirror 18b, and line numbers are mirror 18b's (`File.luau:line`). The cycle-18 section follows, from the next bold "Cycle 18" line.
- **New (2):** `ServerScriptService.Services.CrewRules` and `CrewService` (ModuleScripts, full code below).
- **Changed (14):** Balance, Content, ShipRegistry, BoardingService, HelmService, CannonService, SeatStation, HullService, CargoService, BankService, StealRules, StealService, Main and HudController.
- **Byte-identical:** PlayerSchema, PlayerData, MatchmakingService, MatchmakingRules, RateLimiter, ShipController, ProjectileService, AiShipService, GuideView, GuideTrail, CrewController, ShipwrightController, StealView, DeckFollow and every UIAnimations.
- **Order:** Balance and Content → CrewRules → ShipRegistry → CrewService → the services (BoardingService, HelmService, SeatStation, CannonService, HullService, CargoService, BankService, StealRules, StealService) → Main → HudController.
  - Scripts over about 150 lines are rewritten whole from mirror 18b, chunked at function boundaries (luau-notes). Every line not named here stays byte-identical. StyLua is the formatter of record.
- **Require graph.** CrewService requires only ShipRegistry, PlayerData, MatchmakingRules, CrewRules, Balance and Content. BoardingService now requires CrewService, and every other changed service already requires BoardingService or ShipRegistry. No cycle exists, and none may be added: CrewService never requires a service that requires it, and seat release goes through `onMemberLeft`.
- **Headroom** (top-level locals; survey read, re-measured at step 0c and by the reviewer; anything below +30 stops the build):

| Script | Before (survey) | New top-level locals | After |
|---|---|---|---|
| HudController | +33 | commandedShipId | +32 |
| GuideView | +9 | untouched | +9 |
| StealService | +74 | CrewService, memberProtected, ownProtection | +71 |
| CargoService | +97 | CrewService | +96 |
| Main | +125 | CrewService | +124 |
| HullService | +137 | CrewService | +136 |
| BoardingService | +140 | CrewService | +139 |
| BankService | +153 | CrewRules, CrewService, _lastCrewBank, creditPart, bankCrew | +148 |
| CannonService | +157 | CrewService | +156 |
| HelmService | +165 | CrewService | +164 |
| SeatStation | +174 | CrewService | +173 |
| StealRules / ShipRegistry | +195 / +136 | none (fields only) | unchanged |

- **The site table** (serve sites; on a Harbor server each new call reduces to the old expression, see CrewService's header):

| # | Site (mirror 18b) | Old | New | Harbor reduction |
|---|---|---|---|---|
| 1 | BoardingService:220-226 countAboard | owner aboard → 1 | owner + `CrewService.membersOf(ship)` | membersOf = EMPTY → 1 or 0 |
| 2 | BoardingService:333 updatePlayer | `ShipRegistry.getShip(player)` | `CrewService.shipFor(player)` | = getShip |
| 3 | BoardingService:368-372 onHeartbeat | own ship's MooredAt/LandingInRange | + an ownerless crew ship's | served == ship → skipped |
| 4 | BoardingService:392 onBoardPrompt | getShip | shipFor | = getShip |
| 5 | BoardingService:473 onLandingBoardPrompt | getShip | shipFor | = getShip |
| 6 | BoardingService:497 onAshorePrompt | `getOwner(ship) ~= player` | `not canCommand(…, Ashore)` | = owner test |
| 7 | BoardingService:534 onReturnRequest | getShip | shipFor | = getShip |
| 8 | HelmService:270 onHelmPrompt | `getOwner(ship) ~= player` | `not canCommand(…, Helm)` | = owner test |
| 9 | HelmService:312-321 onOccupantChanged | `owner ~= nil and occupantPlayer == owner`; claimHelm(owner) | `occupantPlayer ~= nil and canCommand(occupantPlayer, ship, Helm)`; claimHelm(occupantPlayer) | the same player, the same test |
| 10 | HelmService.init | — | `CrewService.onMemberLeft` listener | never fires (no crew) |
| 11 | CannonService:156 onCannonPrompt | `getOwner(ship) ~= player` | `not canCommand(…, Cannon)` | = owner test |
| 12 | CannonService:285 onCannonCommand | `getOwner(ship) ~= player` | `not canCommand(…, Cannon)` | = owner test |
| 13 | CannonService.init | — | onMemberLeft listener | never fires |
| 14 | SeatStation:275-286 onOccupantChanged | owner re-claim | `canCommand(occupantPlayer, ship, Cannon)` | as #9 |
| 15 | HullService:238 promptAllowed | `getOwner(ship) ~= player` | `not canCommand(…, Repair)` | = owner test |
| 16 | HullService:413-417 beginSinking | ShipSinking to owner | to `CrewService.playersOf(ship)` | = {owner} |
| 17 | HullService:559-570 applyHit | Leak to owner (FightComplete) | to each of playersOf (his own FightComplete) | = {owner} |
| 18 | CargoService:703 stowSlot | `getOwner(ship) ~= player` | `not canCommand(…, Stow)` | = owner test |
| 19 | CargoService:741 placeOnDeath | `getOwner(ship) == player` | `canCommand(…, Stow)` | = owner test |
| 20 | CargoService:931 onDrop (stolen) | `getOwner(ship) ~= player` | `not canCommand(…, Stow)` | = owner test |
| 21 | CargoService:936 onDrop | `getOwner(ship) ~= player` | `not canCommand(…, Stow)` | = owner test |
| 22 | BankService:274 onBankPrompt | `getOwner(ship) ~= player` | `not canCommand(…, Bank)` + the CaptainBanks branch | = owner test; the branch needs `canCommand(Stow)` while `canCommand(Bank)` is false → never on Harbor |
| 23 | BankService:319 onBankPrompt | the solo block | `bankPlan` branch first | bankPlan = nil → the solo block, byte-identical |
| — | StealService and StealRules | (open-sea only) | Protected, protectionOf (badge) / ownProtection (ProtectedShot), grabFacts, Raided, the firing ship's endGrace | Harbor returns before any bind; Crew_Splash returns at `_live`; pvpAllowed's shooter side is byte-identical |
| — | HudController:89/247/1543/1789/1859 | `Ship_<UserId>` | `commandedShipId()` | CrewShipId never exists → `ownShipId` |

- **Owner-only forever** (never a canCommand call; the scripter leaves these alone):
  - BoardingService:368 (the own ship's landing attributes) and :706 onShipRespawned (members Return);
  - HullService:467 waterCap and :596 (tutorial);
  - CargoService:1016 (rack hold), 1155/1185/1199 (gift, chart, count), 1251 hasAny, 1456 clear and every dev function;
  - BankService grantGift, grantChart and devPopLid;
  - Main:289 (loadout) and :428 isOccupied;
  - MatchmakingService canVoyage;
  - TutorialService, ChartService, ShipwrightService, CourseService and AiShipService;
  - ShipRegistry name, OwnerOnly and spawnFor's persistence for the owner;
  - StealService tierOfShip, carryUnanswerable (r3, captain carries only until M5d2), carriesFrom/splash/chase, every dev op, and CargoService.letGoFromShip/grabFromRack/onPickup (M5d2);
  - the clients GuideView, CrewController, ShipwrightController, ShipVisuals and StealView.
- **AboardShipId readers** (unchanged code; for a member the value now names the crew ship; accepted):
  - Main:428 isOccupied: DevHooks Respawn answers `busy` for a member aboard the crew ship;
  - StealService:609 splashLead: it leads for a member aboard a real captain's crew ship; a rival's id is not in getShipById, so it uses the root, as before;
  - BoardingService:710 onShipRespawned: it boards only the owner;
  - AiShipService:600 provoke uses getShip(shooter): a member's shot on an AI ship targets his laid-up ship in safe water. Accepted for M5d1 and noted for M5e.
- **Teams:** none. No script touches the Teams service (the playtester asserts 0 children).

**CR. CrewRules (new ModuleScript, ServerScriptService.Services.CrewRules):**
```lua
--!strict
-- CrewRules [cycle 19, M5d1]: the pure crew rules (architecture "Crews"). No service, instance or clock:
-- callers pass every fact and every Balance number, so the drills test each row on a clone in Edit.
-- CrewService and BankService use it.

export type CommandFacts = {
	verb: string, -- a CrewRules.Verb value; anything else is refused
	live: boolean, -- an open-sea server (crews exist only there)
	inCrew: boolean, -- the player captains or serves in a crew
	isOwner: boolean, -- ShipRegistry.getOwner(ship) == player
	isCrewShip: boolean, -- the ship is the player's crew ship
	isCaptain: boolean, -- the player captains that crew
}

export type JoinFacts = {
	live: boolean,
	synthetic: boolean, -- a Studio synthetic joiner: no ship, character, seat or profile facts
	captainIsJoiner: boolean,
	joinerInCrew: boolean,
	captainIsMember: boolean, -- the captain serves in another crew
	captainGraduated: boolean,
	joinerGraduated: boolean,
	captainShipOk: boolean, -- the crew ship exists and is not Sinking
	crewSize: number, -- the captain plus members now (1 for a new crew)
	maxSize: number,
	hopLocked: boolean, -- the joiner and the captain or a member left one crew within Crew.LeaveGrabLockSeconds
	joinerWritable: boolean,
	carrying: boolean,
	seated: boolean, -- SeatPart, AtHelm or AtCannon
	ownShipLaidUp: boolean, -- own ship present, not Sinking, anchored, HullRoot inside a SafeZone
	ownRackEmpty: boolean, -- own ship's CargoCount is 0
}

local VERBS: { [string]: string } = {
	Helm = "Helm", -- HelmService: HelmPrompt, the seat re-claim
	Cannon = "Cannon", -- CannonService: CannonPrompt, Cannon_Command; SeatStation's re-claim
	Stow = "Stow", -- CargoService: stowSlot, placeOnDeath, onDrop
	Repair = "Repair", -- HullService: RepairPrompt, BailPrompt
	Ashore = "Ashore", -- BoardingService: AshorePrompt
	Bank = "Bank", -- BankService: BankPrompt (the captain alone)
}

local CrewRules = {}

-- The closed verb set every crew call site names (Script Modifications "Cycle 19", the site table).
CrewRules.Verb = table.freeze(VERBS)

function CrewRules.isVerb(verb: string): boolean
	return VERBS[verb] == verb
end

-- May the player use this verb on this ship? Off the open sea, or with no crew, it is the owner test every call
-- site used before (getOwner(ship) == player), for every known verb. In a crew only the crew ship counts, and
-- Bank is the captain's. An unknown verb is always refused.
function CrewRules.canCommand(f: CommandFacts): boolean
	if not CrewRules.isVerb(f.verb) then
		return false
	end
	if not f.live or not f.inCrew then
		return f.isOwner
	end
	if not f.isCrewShip then
		return false -- a member's own laid-up ship is not his to command while he serves
	end
	return f.verb ~= VERBS.Bank or f.isCaptain
end

-- The join's refusal reason (the first match), or nil when the join may go. A Studio synthetic joiner skips the
-- rows that need a Player.
function CrewRules.joinRefusal(f: JoinFacts): string?
	if not f.live then
		return "dark"
	elseif f.captainIsJoiner then
		return "self"
	elseif f.joinerInCrew then
		return "increw"
	elseif f.captainIsMember then
		return "captain"
	elseif not f.captainGraduated or not f.joinerGraduated then
		return "graduation"
	elseif not f.captainShipOk then
		return "captainship"
	elseif f.crewSize >= f.maxSize then
		return "full"
	elseif f.hopLocked then
		return "crewhop"
	elseif f.synthetic then
		return nil
	elseif not f.joinerWritable then
		return "notsaving"
	elseif f.carrying then
		return "carrying"
	elseif f.seated then
		return "seated"
	elseif not f.ownShipLaidUp then
		return "laidup"
	elseif not f.ownRackEmpty then
		return "cargo"
	end
	return nil
end

-- One crew bank: total split between the captain and paidMembers members. Each member gets
-- total // (paidMembers + 1); the captain gets the rest, so the parts sum to total exactly and the captain's
-- part is the largest by at most paidMembers. Whole numbers in, whole numbers out.
function CrewRules.bankShares(total: number, paidMembers: number): (number, number)
	local share = total // (paidMembers + 1)
	return share, total - share * paidMembers
end

-- The key of an unordered pair of keys (the crew-hop lock).
function CrewRules.pairKey(a: number, b: number): string
	return tostring(math.min(a, b)) .. ":" .. tostring(math.max(a, b))
end

return table.freeze(CrewRules)
```

**CS. CrewService (new ModuleScript, ServerScriptService.Services.CrewService):**
```lua
--!strict
-- CrewService [cycle 19, M5d1]: crews on an open-sea server (architecture "Crews"). A crew is a captain, who
-- owns the crew ship, and up to Crew.MaxSize - 1 members, in server memory only. shipFor resolves the ship a
-- player serves on, canCommand decides one verb on one ship (CrewRules), and membersOf/playersOf answer who a
-- ship's StopWhenEmpty count and toasts reach. On a Harbor server (every live server while
-- Balance.Server.OpenSeaEnabled is false) init returns after its config asserts: no crew can exist, nothing is
-- written, and each answer is the old owner expression (shipFor = ShipRegistry.getShip, canCommand =
-- getOwner(ship) == player, membersOf = {}, playersOf = {owner}, bankPlan = nil).
-- A member keeps his own ship laid up in safe water (the join rule) and commands only the crew ship while he
-- serves. A leave, a removal or a disband never moves an avatar: onMemberLeft listeners (HelmService,
-- CannonService) release his seats. The one replicated fact is the player attribute CrewShipId (the crew ship's
-- ShipId, for the captain too), written only here and only on an open-sea server; no server code reads it.
-- A real member is also a persistent streaming player of a real captain's crew ship while he serves, so his HUD
-- and ReturnButton keep it at any distance (ShipRegistry persists a ship for its owner only).
-- M5d1 forms crews only through the Studio DevHooks below; M5d2 adds the invite remotes and CrewView.
-- Requires ShipRegistry, PlayerData, MatchmakingRules (pure), CrewRules (pure), Balance and Content only, so
-- every service that asks it can require it without a cycle.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local CrewRules = require(script.Parent.CrewRules)
local MatchmakingRules = require(script.Parent.MatchmakingRules)
local PlayerData = require(script.Parent.PlayerData)
local ShipRegistry = require(script.Parent.ShipRegistry)

local OPEN_SEA_MODE = "OpenSea"
local CREW_SHIP_ATTRIBUTE = "CrewShipId"
local HULL_ROOT_NAME = "HullRoot"
local SHIPS_FOLDER_NAME = "Ships"
local DARK = "dark"
local JOINED_PREFIX = "joined "
local VERB_ORDER = { -- the DevHooks reads' fixed order
	CrewRules.Verb.Helm,
	CrewRules.Verb.Cannon,
	CrewRules.Verb.Stow,
	CrewRules.Verb.Repair,
	CrewRules.Verb.Ashore,
	CrewRules.Verb.Bank,
}

export type Payee = { key: number, player: Player?, writable: boolean } -- player nil: a Studio synthetic
export type BankPlan = { captainKey: number, captain: Player?, members: { Payee } }
export type LeftListener = (player: Player, ship: Model?) -> ()
type Member = { key: number, player: Player? }
type Crew = {
	captainKey: number, -- a UserId, or (Studio) a rival key
	captain: Player?, -- nil only for a Studio synthetic captain (a DevHooks rival)
	shipId: string, -- the crew ship's ShipId, fixed at forming (Ship_<UserId> or Rival_<n>; stable across a respawn)
	members: { Member }, -- never the captain; join order
}
type Hop = { a: number, b: number, untilAt: number } -- os.clock() until
type Synth = { voyagesLeft: number, writable: boolean } -- Studio only

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("CrewService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local CrewService = {}
CrewService.Verb = CrewRules.Verb -- the closed verb set every call site names

local EMPTY: { Player } = table.freeze({})
local _initialized = false
local _live = false -- an open-sea server: the only place a crew can exist
local _crews: { [number]: Crew } = {} -- captain key -> crew
local _crewOf: { [number]: Crew } = {} -- the captain key and every member key -> crew
local _hops: { [string]: Hop } = {} -- CrewRules.pairKey -> the crew-hop lock
local _leftListeners: { LeftListener } = {}
local _synth: { [number]: Synth } = {} -- Studio only: synthetic members (never filled live)
local _synthPaid: { [number]: number } = {} -- Studio only: the synthetic payees' ledger
local _synthCount = 0 -- Studio only

local function notify(player: Player?, messageId: string?, arg: number?)
	local messageIndex = if messageId then Content.MessageIndex[messageId] else nil
	if player ~= nil and messageIndex ~= nil and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function ownerKeyOf(ship: Model): number
	local key = ship:GetAttribute("OwnerUserId")
	return if typeof(key) == "number" then key else 0
end

-- The crew ship: the captain's ShipRegistry ship (nil while it respawns), or in Studio a rival's.
local function captainShip(crew: Crew): Model?
	local captain = crew.captain
	if captain ~= nil then
		return ShipRegistry.getShip(captain)
	end
	return if RunService:IsStudio() then ShipRegistry.devRivalShip(crew.captainKey) else nil
end

-- The crew this ship carries (its owner key captains one), or nil. Always nil on a Harbor server.
local function crewOfShip(ship: Model): Crew?
	if not _live then
		return nil
	end
	local key = ownerKeyOf(ship)
	return if key ~= 0 then _crews[key] else nil
end

local function crewOfPlayer(player: Player): Crew?
	return if _live then _crewOf[player.UserId] else nil
end

local function isMemberKey(crew: Crew, key: number): boolean
	for _, member in crew.members do
		if member.key == key then
			return true
		end
	end
	return false
end

local function setCrewShipId(player: Player?, shipId: string?)
	if
		player ~= nil
		and player.Parent == Players
		and player:GetAttribute(CREW_SHIP_ATTRIBUTE) ~= shipId
	then
		player:SetAttribute(CREW_SHIP_ATTRIBUTE, shipId)
	end
end

-- A real member keeps a real captain's crew ship streamed (ShipRegistry makes it persistent for its owner only):
-- HudController's commanded ship, ReturnButton and marker need it at any distance. A Studio rival (Atomic) and a
-- synthetic member (no Player) are skipped. Never errors: it runs inside a spawn listener and the leave path.
local function setPersistent(ship: Model?, player: Player?, on: boolean)
	if
		ship == nil
		or player == nil
		or ship.ModelStreamingMode ~= Enum.ModelStreamingMode.PersistentPerPlayer
	then
		return
	end
	local ok, err = pcall(function()
		if on then
			ship:AddPersistentPlayer(player)
		else
			ship:RemovePersistentPlayer(player)
		end
	end)
	if not ok then
		warn("CrewService: crew ship persistence failed: " .. tostring(err))
	end
end

-- A crew-hop lock between two keys, both ways; expired locks go when a new one is set.
local function lockHop(a: number, b: number)
	local now = os.clock()
	for key, hop in _hops do
		if hop.untilAt <= now then
			_hops[key] = nil
		end
	end
	_hops[CrewRules.pairKey(a, b)] =
		{ a = a, b = b, untilAt = now + Balance.Crew.LeaveGrabLockSeconds }
end

-- One member leaves (a leave, a removal or a disband), in one frame: the record, the hop locks (the leaver with
-- the captain and with every member who stays), CrewShipId, the persistence, the seat listeners (given the crew
-- ship as it is now, nil while it respawns) and the toast. Never moves an avatar.
local function removeMember(crew: Crew, member: Member, messageId: string?)
	local index = table.find(crew.members, member)
	if index == nil then
		return
	end
	table.remove(crew.members, index)
	_crewOf[member.key] = nil
	_synth[member.key] = nil
	lockHop(member.key, crew.captainKey)
	for _, other in crew.members do
		lockHop(member.key, other.key)
	end
	local player = member.player
	if player ~= nil then
		setCrewShipId(player, nil)
		local ship = captainShip(crew)
		setPersistent(ship, player, false)
		for _, listener in _leftListeners do
			local ok, err = pcall(listener, player, ship)
			if not ok then
				warn("CrewService: a member-left listener failed: " .. tostring(err))
			end
		end
		notify(player, messageId)
	end
end

-- A crew with no member left ends: the captain is crewless again.
local function dissolveIfEmpty(crew: Crew)
	if #crew.members > 0 or _crews[crew.captainKey] ~= crew then
		return
	end
	_crews[crew.captainKey] = nil
	_crewOf[crew.captainKey] = nil
	setCrewShipId(crew.captain, nil)
end

-- Every member out (the captain left the crew or the server, or a Studio rival's ship went), then the crew ends.
local function disband(crew: Crew)
	for _, member in table.clone(crew.members) do
		removeMember(crew, member, "CrewEnded")
	end
	dissolveIfEmpty(crew)
end

-- One real member leaves on his own (DevHooks CrewLeave, a server leave or a Rejoin).
local function leaveCrew(crew: Crew, player: Player): boolean
	for _, member in crew.members do
		if member.player == player then
			removeMember(crew, member, "CrewLeft")
			notify(crew.captain, "CrewMateLeft")
			dissolveIfEmpty(crew)
			return true
		end
	end
	return false
end

-- Graduation is derived, never stored (MatchmakingService.graduatedOf's rule).
local function graduatedOf(player: Player): boolean
	local profile = PlayerData.get(player)
	if profile == nil then
		return false
	end
	return MatchmakingRules.graduated(
		profile.tutorialComplete,
		profile.fightComplete,
		profile.stats.voyagesBanked,
		Balance.Graduation.MinBankedVoyages
	)
end

-- Own ship laid up: present, not Sinking, anchored, its HullRoot inside a SafeZone.
local function laidUp(player: Player): boolean
	local ship = ShipRegistry.getShip(player)
	local root = if ship then ship:FindFirstChild(HULL_ROOT_NAME) else nil
	return ship ~= nil
		and root ~= nil
		and root:IsA("BasePart")
		and ship:GetAttribute("Sinking") ~= true
		and ship:GetAttribute("AnchorDown") == true
		and ShipRegistry.inSafeZone(root.Position)
end

-- Own rack empty: CargoService's CargoCount attribute is exactly 0 (a missing attribute fails closed).
local function rackEmpty(player: Player): boolean
	local ship = ShipRegistry.getShip(player)
	return ship ~= nil and ship:GetAttribute("CargoCount") == 0
end

local function isSeated(player: Player): boolean
	local character = player.Character
	local humanoid = if character then character:FindFirstChildOfClass("Humanoid") else nil
	return (humanoid ~= nil and humanoid.SeatPart ~= nil)
		or player:GetAttribute("AtHelm") == true
		or player:GetAttribute("AtCannon") == true
end

local function hopLockedWith(key: number, captainKey: number, crew: Crew?): boolean
	if CrewService.hopLocked(key, captainKey) then
		return true
	end
	if crew ~= nil then
		for _, member in crew.members do
			if CrewService.hopLocked(key, member.key) then
				return true
			end
		end
	end
	return false
end

-- Join a member to captainKey's crew (forming it on the first member), after CrewRules.joinRefusal. The joiner
-- is a Player, or in Studio a synthetic key (joiner nil). "joined captain=<k> ship=<id> size=<n>" or
-- "refused <reason>".
local function join(captainKey: number, captain: Player?, joinerKey: number, joiner: Player?): string
	local crew = _crews[captainKey]
	local ship: Model? = nil
	if crew ~= nil then
		ship = captainShip(crew)
	elseif captain ~= nil then
		ship = ShipRegistry.getShip(captain)
	elseif RunService:IsStudio() then
		ship = ShipRegistry.devRivalShip(captainKey)
	end
	local captainCrew = _crewOf[captainKey]
	local refusal = CrewRules.joinRefusal({
		live = _live,
		synthetic = joiner == nil,
		captainIsJoiner = joinerKey == captainKey,
		joinerInCrew = _crewOf[joinerKey] ~= nil,
		captainIsMember = captainCrew ~= nil and captainCrew.captainKey ~= captainKey,
		captainGraduated = captain == nil or graduatedOf(captain),
		joinerGraduated = joiner == nil or graduatedOf(joiner),
		captainShipOk = ship ~= nil and ship:GetAttribute("Sinking") ~= true,
		crewSize = if crew then #crew.members + 1 else 1,
		maxSize = Balance.Crew.MaxSize,
		hopLocked = hopLockedWith(joinerKey, captainKey, crew),
		joinerWritable = joiner ~= nil and PlayerData.canWrite(joiner),
		carrying = joiner ~= nil and joiner:GetAttribute("Carrying") == true,
		seated = joiner ~= nil and isSeated(joiner),
		ownShipLaidUp = joiner ~= nil and laidUp(joiner),
		ownRackEmpty = joiner ~= nil and rackEmpty(joiner),
	})
	local shipId = if ship then ship:GetAttribute("ShipId") else nil
	if refusal == nil and type(shipId) ~= "string" then
		refusal = "captainship"
	end
	if refusal ~= nil then
		return "refused " .. refusal
	end
	local crewShipId: string = if type(shipId) == "string" then shipId else ""
	local formed: Crew = crew
		or { captainKey = captainKey, captain = captain, shipId = crewShipId, members = {} }
	if crew == nil then
		_crews[captainKey] = formed
		_crewOf[captainKey] = formed
		setCrewShipId(captain, formed.shipId)
	end
	table.insert(formed.members, { key = joinerKey, player = joiner })
	_crewOf[joinerKey] = formed
	setCrewShipId(joiner, formed.shipId)
	setPersistent(ship, joiner, true)
	notify(joiner, "CrewJoined")
	notify(formed.captain, "CrewMateJoined")
	return string.format(
		"joined captain=%d ship=%s size=%d",
		captainKey,
		formed.shipId,
		#formed.members + 1
	)
end

-- The ship this player serves on: his crew's ship while he is in a crew on an open-sea server (nil while it
-- respawns), else his own (ShipRegistry.getShip, exactly as before).
function CrewService.shipFor(player: Player): Model?
	local crew = crewOfPlayer(player)
	if crew == nil then
		return ShipRegistry.getShip(player)
	end
	return captainShip(crew)
end

-- May this player use verb (a CrewService.Verb value) on this ship? With no crew (every Harbor server) it is
-- exactly getOwner(ship) == player for every known verb; an unknown verb is always refused (CrewRules).
function CrewService.canCommand(player: Player, ship: Model, verb: string): boolean
	local crew = crewOfPlayer(player)
	return CrewRules.canCommand({
		verb = verb,
		live = _live,
		inCrew = crew ~= nil,
		isOwner = ShipRegistry.getOwner(ship) == player,
		isCrewShip = crew ~= nil and captainShip(crew) == ship,
		isCaptain = crew ~= nil and crew.captain == player,
	})
end

-- The real non-captain members of the crew this ship carries, or the shared empty list (no crew, and always on a
-- Harbor server). BoardingService.countAboard calls it every Heartbeat, so the empty path allocates nothing.
function CrewService.membersOf(ship: Model): { Player }
	local crew = crewOfShip(ship)
	if crew == nil then
		return EMPTY
	end
	local list: { Player } = {}
	for _, member in crew.members do
		local player = member.player
		if player ~= nil then
			table.insert(list, player)
		end
	end
	return list
end

-- Everyone a ship's toasts reach: its owner, then its crew's members. {owner} (or {}) on a Harbor server.
function CrewService.playersOf(ship: Model): { Player }
	local list: { Player } = {}
	local owner = ShipRegistry.getOwner(ship)
	if owner then
		table.insert(list, owner)
	end
	for _, member in CrewService.membersOf(ship) do
		table.insert(list, member)
	end
	return list
end

function CrewService.inCrew(player: Player): boolean
	return crewOfPlayer(player) ~= nil
end

-- A crew member who is not its captain (StealService's M5d1 interim grab refusal; M5d2 lifts it).
function CrewService.isMember(player: Player): boolean
	local crew = crewOfPlayer(player)
	return crew ~= nil and crew.captain ~= player
end

-- The player's crew holds key (its captain or a member). False with no crew.
function CrewService.sameCrew(player: Player, key: number): boolean
	local crew = crewOfPlayer(player)
	return crew ~= nil and (crew.captainKey == key or isMemberKey(crew, key))
end

-- A crew-hop lock pairs these two keys (either order) right now.
function CrewService.hopLocked(a: number, b: number): boolean
	local hop = _hops[CrewRules.pairKey(a, b)]
	return hop ~= nil and hop.untilAt > os.clock()
end

-- Every member of the crew this ship carries is Protected (protectedOf decides a real member; a Studio synthetic
-- member by its flags: writable with voyages left). True with no crew, so a solo ship's rule is its owner's.
function CrewService.everyMemberProtected(ship: Model, protectedOf: (Player) -> boolean): boolean
	local crew = crewOfShip(ship)
	if crew == nil then
		return true
	end
	for _, member in crew.members do
		local player = member.player
		if player ~= nil then
			if not protectedOf(player) then
				return false
			end
		else
			local synth = _synth[member.key]
			if synth == nil or not synth.writable or synth.voyagesLeft <= 0 then
				return false
			end
		end
	end
	return true
end

-- The crew bank's payees for BankService (decided in the bank's frame): nil with no crew or no member (every
-- Harbor server). writable is PlayerData.canWrite for a real member, the Studio flag for a synthetic one.
function CrewService.bankPlan(ship: Model): BankPlan?
	local crew = crewOfShip(ship)
	if crew == nil or #crew.members == 0 then
		return nil
	end
	local members: { Payee } = {}
	for _, member in crew.members do
		local player = member.player
		local writable = false
		if player ~= nil then
			writable = PlayerData.canWrite(player)
		else
			local synth = _synth[member.key]
			writable = RunService:IsStudio() and synth ~= nil and synth.writable
		end
		table.insert(members, { key = member.key, player = player, writable = writable })
	end
	return { captainKey = crew.captainKey, captain = crew.captain, members = members }
end

-- Studio only (BankService's crew split): a synthetic payee's part goes to a ledger instead of a profile, so the
-- drills add up every part. False, with nothing recorded, outside Studio or for a key in no crew. Never errors,
-- because it runs inside the bank's frame.
function CrewService.devPay(key: number, amount: number): boolean
	if not RunService:IsStudio() or _crewOf[key] == nil then
		return false
	end
	_synthPaid[key] = (_synthPaid[key] or 0) + amount
	return true
end

-- HelmService and CannonService release a leaving member's seats on the crew ship (never placed).
function CrewService.onMemberLeft(listener: LeftListener)
	table.insert(_leftListeners, listener)
end

-- Main's leave (every server; nothing with no crew) and a DevHooks Rejoin: a captain's crew disbands, a member
-- leaves. Main runs it first in a leave, so seats on the crew ship are released while the ships exist.
function CrewService.clear(player: Player)
	local crew = _crewOf[player.UserId]
	if crew == nil then
		return
	end
	if crew.captain == player then
		disband(crew)
	else
		leaveCrew(crew, player)
	end
end

-- Studio DevHooks ---------------------------------------------------------------------------------------------

local function verbMatrix(player: Player, ship: Model?): string
	if ship == nil then
		return "none"
	end
	local parts: { string } = {}
	for _, verb in VERB_ORDER do
		table.insert(parts, verb .. ":" .. tostring(CrewService.canCommand(player, ship, verb)))
	end
	return table.concat(parts, ",")
end

local function countLocks(key: number): number
	local count = 0
	for _, hop in _hops do
		if hop.untilAt > os.clock() and (hop.a == key or hop.b == key) then
			count += 1
		end
	end
	return count
end

-- CrewProbe (any mode): canCommand against the owner test on every ship in Workspace.Ships, for every verb.
local function devProbe(player: Player): string
	local total, same, crews = 0, 0, 0
	local folder = workspace:FindFirstChild(SHIPS_FOLDER_NAME)
	if folder then
		for _, ship in folder:GetChildren() do
			if ship:IsA("Model") then
				local owned = ShipRegistry.getOwner(ship) == player
				for _, verb in VERB_ORDER do
					total += 1
					if CrewService.canCommand(player, ship, verb) == owned then
						same += 1
					end
				end
			end
		end
	end
	for _ in _crews do
		crews += 1
	end
	local own = ShipRegistry.getShip(player)
	local served = CrewService.shipFor(player)
	return string.format(
		"mode=%s live=%s crews=%d crewShipId=%s shipFor=%s getShip=%s own=%s parity=%d/%d",
		ShipRegistry.serverMode(),
		tostring(_live),
		crews,
		tostring(player:GetAttribute(CREW_SHIP_ATTRIBUTE)),
		if served then served.Name else "nil",
		if own then own.Name else "nil",
		verbMatrix(player, own),
		same,
		total
	)
end

-- Crew (any mode): the player's crew as JSON.
local function devRead(player: Player): string
	local crew = crewOfPlayer(player)
	local members: { { [string]: any } } = {}
	if crew ~= nil then
		for _, member in crew.members do
			local mp = member.player
			local synth = _synth[member.key]
			table.insert(members, {
				key = member.key,
				real = mp ~= nil,
				left = if synth then synth.voyagesLeft else nil,
				writable = if synth then synth.writable elseif mp then PlayerData.canWrite(mp) else false,
			})
		end
	end
	local paid: { [string]: number } = {}
	for key, amount in _synthPaid do
		paid[tostring(key)] = amount
	end
	local served = CrewService.shipFor(player)
	return HttpService:JSONEncode({
		mode = ShipRegistry.serverMode(),
		live = _live,
		role = if crew == nil then "none" elseif crew.captain == player then "captain" else "member",
		captainKey = if crew then crew.captainKey else 0,
		crewShipId = tostring(player:GetAttribute(CREW_SHIP_ATTRIBUTE)),
		shipFor = if served then served.Name else "nil",
		own = verbMatrix(player, ShipRegistry.getShip(player)),
		served = verbMatrix(player, served),
		members = members,
		hops = countLocks(player.UserId),
		synthPaid = paid,
	})
end

-- CrewAddSynth(voyagesLeft?, writable?): a synthetic member joins the player's crew (the player is, or becomes,
-- its captain).
local function devAddSynth(player: Player, voyagesLeft: unknown, writable: unknown): string
	local left = if voyagesLeft == nil then 0 else voyagesLeft
	if type(left) ~= "number" or left % 1 ~= 0 or left < 0 then
		return "bad voyages"
	end
	if writable ~= nil and type(writable) ~= "boolean" then
		return "bad writable"
	end
	local own = _crewOf[player.UserId]
	if own ~= nil and own.captain ~= player then
		return "refused member"
	end
	_synthCount += 1
	local key = Balance.Dev.CrewSynthKeyBase - _synthCount
	if ShipRegistry.devRivalShip(key) ~= nil or Players:GetPlayerByUserId(key) ~= nil then
		return "refused key"
	end
	_synth[key] = { voyagesLeft = left, writable = writable ~= false }
	local reply = join(player.UserId, player, key, nil)
	if string.sub(reply, 1, #JOINED_PREFIX) ~= JOINED_PREFIX then
		_synth[key] = nil
		return reply
	end
	return reply .. " key=" .. tostring(key)
end

-- CrewKickSynth(key): the captain removes one synthetic member.
local function devKickSynth(player: Player, key: unknown): string
	local crew = _crewOf[player.UserId]
	if crew == nil or crew.captain ~= player or type(key) ~= "number" then
		return "refused nocrew"
	end
	for _, member in crew.members do
		if member.key == key and member.player == nil then
			removeMember(crew, member, nil)
			notify(player, "CrewMateLeft")
			dissolveIfEmpty(crew)
			return string.format("removed key=%d size=%d", key, #crew.members + 1)
		end
	end
	return "refused nomember"
end

-- CrewJoinRival(rivalKey): the player joins the crew of the Studio rival with that key (a synthetic captain).
local function devJoinRival(player: Player, rivalKey: unknown): string
	if type(rivalKey) ~= "number" or rivalKey % 1 ~= 0 or rivalKey >= Balance.Dev.RivalKeyBase then
		return "bad key"
	end
	if ShipRegistry.devRivalShip(rivalKey) == nil then
		return "refused norival"
	end
	return join(rivalKey, nil, player.UserId, player)
end

-- CrewLeave: a member leaves; a captain disbands.
local function devLeave(player: Player): string
	local crew = _crewOf[player.UserId]
	if crew == nil then
		return "refused nocrew"
	end
	if crew.captain == player then
		local count = #crew.members
		disband(crew)
		return string.format("disbanded members=%d", count)
	end
	local captainKey = crew.captainKey
	leaveCrew(crew, player)
	return string.format("left captain=%d locks=%d", captainKey, countLocks(player.UserId))
end

-- CrewLockEnd: every hop lock that touches the player goes.
local function devLockEnd(player: Player): string
	local cleared = 0
	for key, hop in _hops do
		if hop.a == player.UserId or hop.b == player.UserId then
			_hops[key] = nil
			cleared += 1
		end
	end
	return "cleared=" .. tostring(cleared)
end

-- Studio DevHooks only (Main): the reads Crew and CrewProbe answer in any mode; CrewAddSynth, CrewKickSynth,
-- CrewJoinRival, CrewLeave and CrewLockEnd answer "dark" off the open sea, before any write.
function CrewService.dev(op: string, player: Player, first: unknown, second: unknown): string
	if not RunService:IsStudio() then
		error("CrewService.dev is Studio only")
	end
	if op == "Crew" then
		return devRead(player)
	elseif op == "CrewProbe" then
		return devProbe(player)
	end
	if not _live then
		return DARK
	end
	if op == "CrewAddSynth" then
		return devAddSynth(player, first, second)
	elseif op == "CrewKickSynth" then
		return devKickSynth(player, first)
	elseif op == "CrewJoinRival" then
		return devJoinRival(player, first)
	elseif op == "CrewLeave" then
		return devLeave(player)
	elseif op == "CrewLockEnd" then
		return devLockEnd(player)
	end
	return "unknown op"
end

-- Config asserts on every server (a bad row stops the boot), then the binds on an open-sea server only.
function CrewService.init()
	if _initialized then
		return
	end
	_initialized = true
	local rows = Balance.Crew
	assert(
		rows.MaxSize % 1 == 0 and rows.MaxSize >= 2,
		"CrewService: Crew.MaxSize must be a whole number of at least 2"
	)
	assert(rows.LeaveGrabLockSeconds >= 0, "CrewService: Crew.LeaveGrabLockSeconds must be at least 0")
	assert(
		Balance.Dev.CrewSynthKeyBase % 1 == 0 and Balance.Dev.CrewSynthKeyBase < Balance.Dev.RivalKeyBase,
		"CrewService: Dev.CrewSynthKeyBase must be a whole number below Dev.RivalKeyBase"
	)
	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		return -- Harbor: no crew, no listener, no attribute (every live server before M5g)
	end
	_live = true
	ShipRegistry.onShipDespawning(function(ship: Model)
		local crew = crewOfShip(ship)
		if crew ~= nil and crew.captain == nil then
			disband(crew) -- Studio: a synthetic captain's rival went, so its crew ends
		end
	end)
	-- A captain's crew ship came back (a sink respawn or a DevHooks Respawn): its real members are persistent
	-- players of the new model again. setPersistent never errors, so this listener never aborts a spawn.
	ShipRegistry.onShipSpawned(function(ship: Model)
		local crew = crewOfShip(ship)
		if crew ~= nil then
			for _, member in crew.members do
				setPersistent(ship, member.player, true)
			end
		end
	end)
end

return table.freeze(CrewService)
```

**B1. Balance.**
- Header, after `-- [cycle 18, M5c2] Splash, RemoteCooldowns.Crew_Splash, four Steal rows and three Dev rows.` (:10), add:
  ```lua
  -- [cycle 19, M5d1] Crew (MaxSize, LeaveGrabLockSeconds) and Dev.CrewSynthKeyBase.
  ```
- Insert the Crew table after the Splash table's closing `	},` (:749), before `	-- [M3] Studio only, used when ServerStorage has no DevDataMode, DevStoreTag or [cycle 14]` (:750):
  ```lua
  	-- [cycle 19, M5d1] Crews (CrewService, CrewRules, BankService's split, StealService's crew-hop test). Read
  	-- only on an open-sea server; every live server stays a Harbor until M5g. M5d2 adds the invite rows.
  	Crew = {
  		MaxSize = 4, -- the captain and up to three members
  		LeaveGrabLockSeconds = 180, -- no grab or re-join either way between a player who left a crew and that crew
  	},
  ```
- After `		RivalFarAbeamStuds = 120, …` (:766) add:
  ```lua
  		CrewSynthKeyBase = -2000, -- [cycle 19] Studio synthetic crewmates are CrewSynthKeyBase - n (-2001, -2002, ...), below every rival key
  ```

**B2. Content.**
- Header, after `-- Cycle 18 (M5c2, splash and chase): 2 Messages rows (ProtectedVoyages, ProtectedShot) and StealHints.` (:20), add:
  ```lua
  -- Cycle 19 (M5d1, crew core): 8 Messages rows (CrewShare .. CrewMateLeft).
  ```
- After `	{ Id = "ProtectedShot", Text = "Protected ships can't hit or be hit 🛡️" },` (:307) add:
  ```lua
  	-- [cycle 19, M5d1] Crews (BankService, CrewService); open-sea servers only; no names.
  	{ Id = "CrewShare", Text = "+{arg} 🟡 crew share!" },
  	{ Id = "CrewShareMissed", Text = "Not saving: your share went to the crew 🟡" },
  	{ Id = "CaptainBanks", Text = "Your captain banks the crew's chests ⛵" },
  	{ Id = "CrewJoined", Text = "You joined the crew! ⛵" },
  	{ Id = "CrewLeft", Text = "You're sailing your own ship again ⛵" },
  	{ Id = "CrewEnded", Text = "Your captain left, so the crew ended ⛵" },
  	{ Id = "CrewMateJoined", Text = "A new crewmate is aboard! ⛵" },
  	{ Id = "CrewMateLeft", Text = "A crewmate left the crew ⛵" },
  ```

**R1. ShipRegistry.**
- Header, after `-- devSpawnRival/devDespawnRival (synthetic rivals in _rivalShips; never filled on a live server).` (:10), add:
  ```lua
  -- [cycle 19, M5d1] devRivalShip (Studio only): a rival by owner key, for CrewService's synthetic captains.
  ```
- After devDespawnRival (:879-889), add:
  ```lua
  -- [cycle 19, M5d1] Studio only (CrewService: a synthetic captain's crew ship, and the DevHooks key checks): the
  -- live rival with this owner key, or nil. getShipById stays byte-identical.
  function ShipRegistry.devRivalShip(ownerKey: number): Model?
  	if not RunService:IsStudio() then
  		error("ShipRegistry.devRivalShip is Studio only")
  	end
  	for ship, key in _rivalShips do
  		if key == ownerKey then
  			return ship
  		end
  	end
  	return nil
  end
  ```
- spawnFor's `ship:AddPersistentPlayer(player)` (:466) is byte-identical; the members' persistence lives in CrewService.

**BO. BoardingService.**
- Header, after `-- It reads the player attribute Carrying (CargoService) and requires nothing new.` (:14), add:
  ```lua
  -- [cycle 19, M5d1] The serve sites ask CrewService (requires it): AboardShipId, the berth and landing boards and
  -- Ship_ReturnRequest follow shipFor, the AshorePrompt takes canCommand Ashore, StopWhenEmpty counts membersOf,
  -- and an ownerless crew ship's landing attributes come from its members' loop. On a Harbor server each is the
  -- old owner expression.
  ```
- Before `local RateLimiter = require(script.Parent.RateLimiter)` (:25) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- Replace countAboard (:219-226) with:
  ```lua
  -- Players aboard who count for StopWhenEmpty: the owner, plus [cycle 19, M5d1] every member of the crew this ship
  -- carries (CrewService.membersOf is empty without a crew, and always on a Harbor server, so there it is the owner
  -- alone, as in M1). A Studio synthetic captain's rival counts its members only.
  function BoardingService.countAboard(ship: Model): number
  	local count = 0
  	local owner = ShipRegistry.getOwner(ship)
  	if owner and BoardingService.isAboard(owner, ship) then
  		count = 1
  	end
  	for _, member in CrewService.membersOf(ship) do
  		if BoardingService.isAboard(member, ship) then
  			count += 1
  		end
  	end
  	return count
  end
  ```
- Replace updatePlayer (:324-347) with:
  ```lua
  local function updatePlayer(player: Player, elapsed: number)
  	local parts = BoardingService.getCharacter(player)
  	if not parts then
  		-- No character this tick: not aboard, not in the water; InWaterSeconds keeps its value.
  		setIfChanged(player, "AboardShipId", "")
  		setIfChanged(player, "InWater", false)
  		return
  	end
  	local aboardShipId = ""
  	local ship = CrewService.shipFor(player) -- [cycle 19] the ship you serve on (your own without a crew)
  	if ship and BoardingService.isAboard(player, ship) then
  		local shipId = ship:GetAttribute("ShipId")
  		aboardShipId = if type(shipId) == "string" then shipId else ""
  	end
  	local belowSurface = parts.root.Position.Y
  		< Balance.World.SeaLevelY + Balance.Tutorial.OverboardY
  	local swimming = parts.humanoid:GetState() == Enum.HumanoidStateType.Swimming
  	local inWater = aboardShipId == "" and (belowSurface or swimming)
  	local seconds = if inWater then (_inWaterSeconds[player] or 0) + elapsed else 0
  	_inWaterSeconds[player] = seconds
  	setIfChanged(player, "AboardShipId", aboardShipId)
  	setIfChanged(player, "InWater", inWater)
  	setIfChanged(player, "InWaterSeconds", seconds)
  end
  ```
- Replace onHeartbeat (:357-381) with:
  ```lua
  local function onHeartbeat(dt: number)
  	_accumulator += dt
  	if _accumulator < 1 / Balance.Boarding.AboardCheckHz then
  		return
  	end
  	local elapsed = _accumulator
  	_accumulator = 0
  	for _, player in Players:GetPlayers() do
  		-- [M4] The landing attributes on the player's own ship, outside and before updatePlayer's
  		-- character guard, so a dead or respawning owner's ship still updates. Each write runs in
  		-- its own pcall and only on a change.
  		local ship = ShipRegistry.getShip(player)
  		if ship then
  			pcall(setShipAttributeIfChanged, ship, "MooredAt", BoardingService.landingOf)
  			pcall(setShipAttributeIfChanged, ship, "LandingInRange", BoardingService.rangeOf)
  		end
  		-- [cycle 19, M5d1] A crew ship that no Player owns (a Studio synthetic captain's rival) gets the same two
  		-- attributes from its members' loop. On a Harbor server shipFor is getShip, so this never runs there.
  		local served = CrewService.shipFor(player)
  		if served and served ~= ship and ShipRegistry.getOwner(served) == nil then
  			pcall(setShipAttributeIfChanged, served, "MooredAt", BoardingService.landingOf)
  			pcall(setShipAttributeIfChanged, served, "LandingInRange", BoardingService.rangeOf)
  		end
  		local ok, err = pcall(updatePlayer, player, elapsed)
  		if not ok and not _warnedPlayers[player] then
  			_warnedPlayers[player] = true -- one line per player, never a per-tick flood
  			warn(
  				"BoardingService: aboard check failed for " .. player.Name .. ": " .. tostring(err)
  			)
  		end
  	end
  end
  ```
- In onBoardPrompt (:383-420), replace the comment `-- Berth<N>.Bollard BoardPrompt: boards the owner onto their own moored ship.` and the line `	local ship = ShipRegistry.getShip(player)` (:392) with:
  ```lua
  -- Berth<N>.Bollard BoardPrompt: boards the owner onto their own moored ship ([cycle 19] or a crew member onto
  -- the crew ship at its captain's berth).
  ```
  and
  ```lua
  	local ship = CrewService.shipFor(player) -- [cycle 19] BOARD: the ship you serve on
  ```
  The rest of the function is byte-identical.
- In onLandingBoardPrompt (:463-485), replace `	local ship = ShipRegistry.getShip(player)` (:473) with:
  ```lua
  	local ship = CrewService.shipFor(player) -- [cycle 19] BOARD: the ship you serve on
  ```
- In onAshorePrompt (:489-519), replace `	if ShipRegistry.getOwner(ship) ~= player or isSinking(ship) then` (:497) with:
  ```lua
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Ashore) or isSinking(ship) then -- [cycle 19]
  ```
- In onReturnRequest (:523-561), replace `	local ship = ShipRegistry.getShip(player)` (:534) with:
  ```lua
  	local ship = CrewService.shipFor(player) -- [cycle 19] RETURN: the ship you serve on (your own without a crew)
  ```
- Every other line is byte-identical. The ClimbPrompt's line 440 is unchanged: on an open sea anyone may climb.

**HE. HelmService.**
- Header, after `-- helm through forceRelease when a sink starts. AI ships have no helm to bind.` (:8), add:
  ```lua
  -- [cycle 19, M5d1] The HelmPrompt and the seat re-claim ask CrewService.canCommand Helm (the owner; his crew on an
  -- open-sea server); a member who leaves a crew lets go of its helm (onMemberLeft, never placed).
  ```
- After `local BoardingService = require(script.Parent.BoardingService)` (:16) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- In onHelmPrompt, replace:
  ```lua
  	if ShipRegistry.getOwner(ship) ~= player then -- crew may take the helm from M5
  		return
  	end
  ```
  (:270-272) with:
  ```lua
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Helm) then -- [cycle 19] the owner, or his crew
  		return
  	end
  ```
- Replace onOccupantChanged (:296-331) with:
  ```lua
  local function onOccupantChanged(ship: Model, seat: Seat)
  	local occupant = seat.Occupant
  	local expected = _helmHumanoid[ship]
  	if occupant == nil then
  		if expected then
  			releaseHelm(ship, true) -- the helmsman left the seat: the helm exit places them
  		end
  		return
  	end
  	if occupant == expected then
  		ShipController.setNetworkOwnerCheck(ship)
  		return
  	end
  	-- Only the HelmPrompt seats anyone (HelmSeat is CanTouch false). If the seat filled after the
  	-- prompt's claim was undone, a player who may take this helm keeps it unless the ship is Sinking [M2]
  	-- ([cycle 19] CrewService.canCommand Helm: the owner, or on an open-sea server his crew); anyone else is
  	-- ejected.
  	local character = occupant.Parent
  	local occupantPlayer = if character then Players:GetPlayerFromCharacter(character) else nil
  	if
  		expected == nil
  		and occupantPlayer ~= nil
  		and CrewService.canCommand(occupantPlayer, ship, CrewService.Verb.Helm)
  		and ship:GetAttribute("Sinking") ~= true
  	then
  		claimHelm(ship, occupantPlayer, occupant)
  		ShipController.setNetworkOwnerCheck(ship)
  		return
  	end
  	-- An ejected occupant was welded into the server-owned ship: hand the root back once the weld
  	-- is gone (as forceRelease does for an unclaimed occupant), never placed.
  	if occupantPlayer then
  		handBack(occupantPlayer)
  	end
  	unseat(seat)
  end
  ```
- Replace init (:454-466) with:
  ```lua
  function HelmService.init()
  	if _initialized then
  		return
  	end
  	_initialized = true
  	ShipRegistry.onShipSpawned(function(ship: Model)
  		HelmService.bindShip(ship)
  	end)
  	ShipRegistry.onShipDespawning(HelmService.unbindShip)
  	-- [cycle 19, M5d1] A member who leaves a crew lets go of its helm, never placed (forceRelease: the claim first,
  	-- then the seat). Never fires on a Harbor server.
  	CrewService.onMemberLeft(function(player: Player, ship: Model?)
  		if ship ~= nil and _helmsman[ship] == player then
  			HelmService.forceRelease(ship)
  		end
  	end)
  	Remotes.Helm_Command.OnServerEvent:Connect(function(player: Player, commandIndex: unknown)
  		onHelmCommand(player, commandIndex)
  	end)
  end
  ```
- Helm_Command (:363) is unchanged: it is bound to the seat and the helmsman, and the leave path empties the seat.

**CA. CannonService.**
- Header, after `-- and Gunner. AI ships are not bound here: AiShipService aims and fires their cannons itself.` (:9), add:
  ```lua
  -- [cycle 19, M5d1] CannonPrompt and Cannon_Command ask CrewService.canCommand Cannon; a member who leaves a crew
  -- lets go of its cannons (onMemberLeft, never placed).
  ```
- After `local BoardingService = require(script.Parent.BoardingService)` (:17) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- In onCannonPrompt (:147-183), replace the comment `-- CannonPrompt: rate limit, the character guard, the owner (crew from M5), not Sinking, the` with `-- CannonPrompt: rate limit, the character guard, [cycle 19] canCommand Cannon (the owner, or his crew), not Sinking, the`.
- In onCannonPrompt, replace:
  ```lua
  	if ShipRegistry.getOwner(ship) ~= player then
  		return
  	end
  	if ship:GetAttribute("Sinking") == true then
  		return
  	end
  	if player:GetAttribute("TutorialComplete") ~= true then
  		return
  	end
  	if not inCannonZone(ship) then
  ```
  (:156-165) with:
  ```lua
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Cannon) then -- [cycle 19]
  		return
  	end
  	if ship:GetAttribute("Sinking") == true then
  		return
  	end
  	if player:GetAttribute("TutorialComplete") ~= true then
  		return
  	end
  	if not inCannonZone(ship) then
  ```
- In onCannonCommand, replace:
  ```lua
  	if ShipRegistry.getOwner(ship) ~= player then -- crew from M5
  		return
  	end
  ```
  (:285-287) with:
  ```lua
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Cannon) then -- [cycle 19] the owner, or his crew
  		return
  	end
  ```
- Replace init (:407-425) with:
  ```lua
  function CannonService.init()
  	if _initialized then
  		return
  	end
  	_initialized = true
  	for _, row in Content.CannonCommands do
  		if _commandHandlers[row.Id] == nil then
  			warn("CannonService: no handler for CannonCommands row " .. row.Id)
  		end
  	end
  	ShipRegistry.onShipSpawned(function(ship: Model)
  		CannonService.bindShip(ship)
  	end)
  	ShipRegistry.onShipDespawning(CannonService.unbindShip)
  	HullService.onSinking(onSinking)
  	-- [cycle 19, M5d1] A member who leaves a crew lets go of its cannons, never placed. Never fires on a Harbor
  	-- server.
  	CrewService.onMemberLeft(function(player: Player, ship: Model?)
  		local states = if ship then _shipCannons[ship] else nil
  		if states == nil then
  			return
  		end
  		for _, state in states do
  			if SeatStation.occupantOf(state.seat) == player then
  				SeatStation.forceRelease(state.seat)
  			end
  		end
  	end)
  	Remotes.Cannon_Command.OnServerEvent:Connect(function(player: Player, commandIndex: unknown)
  		onCannonCommand(player, commandIndex)
  	end)
  end
  ```

**SS. SeatStation.**
- After `local BoardingService = require(script.Parent.BoardingService)` (:16) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19] the re-claim's crew test
  ```
- In onOccupantChanged (:257-294), replace from `	-- Only a prompt seats anyone (every station seat is CanTouch false). If the seat filled after` through the re-claim's closing `	end` (:271-287) with:
  ```lua
  	-- Only a prompt seats anyone (every station seat is CanTouch false). If the seat filled after
  	-- the prompt's claim was undone, a player who may man it keeps it unless the ship is Sinking ([cycle 19]
  	-- CrewService.canCommand Cannon: every station seat is a cannon seat (M2); the owner, or on an open-sea
  	-- server his crew); anyone else is ejected.
  	local ship = binding.ship
  	local character = occupant.Parent
  	local occupantPlayer = if character then Players:GetPlayerFromCharacter(character) else nil
  	if
  		expected == nil
  		and occupantPlayer ~= nil
  		and CrewService.canCommand(occupantPlayer, ship, CrewService.Verb.Cannon)
  		and ship:GetAttribute("Sinking") ~= true
  	then
  		claim(binding, occupantPlayer, occupant)
  		ShipController.setNetworkOwnerCheck(ship)
  		return
  	end
  ```
  The eject lines that follow are byte-identical.

**HU. HullService.**
- Header, after `-- [cycle 18, M5c2] devSink (Studio only): StealService's DevHooks SinkOwn.` (:15), add:
  ```lua
  -- [cycle 19, M5d1] Repair and Bail ask CrewService.canCommand Repair; ShipSinking and Leak reach every sailor of
  -- the ship (CrewService.playersOf: the owner alone on a Harbor server).
  ```
- After `local BoardingService = require(script.Parent.BoardingService)` (:25) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- Replace promptAllowed with its comment (:221-248) with:
  ```lua
  -- The prompts every hull prompt shares: rate limit, the character guard, [cycle 19] CrewService.canCommand Repair
  -- (the owner; on an open-sea server his crew too), not Sinking, aboard (nobody patches or bails from the water),
  -- then reach.
  local function promptAllowed(
  	player: Player,
  	state: HullState,
  	key: string,
  	holder: BasePart,
  	prompt: ProximityPrompt
  ): boolean
  	if not RateLimiter.allow(player, key) then
  		return false
  	end
  	local parts = BoardingService.getCharacter(player)
  	if not parts then
  		return false
  	end
  	local ship = state.ship
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Repair) then
  		return false
  	end
  	if state.sinking or ship:GetAttribute("Sinking") == true then
  		return false
  	end
  	if not BoardingService.isAboard(player, ship) then
  		return false
  	end
  	return BoardingService.inReach(parts.root, holder, prompt.MaxActivationDistance)
  end
  ```
- In beginSinking (:391-438), replace:
  ```lua
  	if state.isPlayerShip then
  		local owner = ShipRegistry.getOwner(ship)
  		if owner then
  			notify(owner, "ShipSinking", Balance.Sink.Seconds + Balance.Sink.RespawnSeconds)
  		end
  	else
  ```
  (:413-418) with:
  ```lua
  	if state.isPlayerShip then
  		-- [cycle 19] everyone who sails her: the owner alone on a Harbor server (CrewService.playersOf)
  		for _, sailor in CrewService.playersOf(ship) do
  			notify(sailor, "ShipSinking", Balance.Sink.Seconds + Balance.Sink.RespawnSeconds)
  		end
  	else
  ```
- In applyHit (:504-590), replace:
  ```lua
  	if state.isPlayerShip then
  		-- The first hole sends Leak, but only after the owner's first fight: in it the water cap and
  		-- the mercy rule make patching unnecessary, and the guide cues FIRE.
  		local owner = ShipRegistry.getOwner(ship)
  		if
  			holesBefore == 0
  			and state.holes > 0
  			and owner
  			and owner:GetAttribute("FightComplete") == true
  		then
  			notify(owner, "Leak")
  		end
  	elseif shooter ~= nil and shooter.Parent == Players then
  ```
  (:559-571) with:
  ```lua
  	if state.isPlayerShip then
  		-- The first hole sends Leak, but only after each sailor's first fight: in it the water cap and
  		-- the mercy rule make patching unnecessary, and the guide cues FIRE. [cycle 19] Every sailor of the ship
  		-- (CrewService.playersOf: the owner alone on a Harbor server).
  		if holesBefore == 0 and state.holes > 0 then
  			for _, sailor in CrewService.playersOf(ship) do
  				if sailor:GetAttribute("FightComplete") == true then
  					notify(sailor, "Leak")
  				end
  			end
  		end
  	elseif shooter ~= nil and shooter.Parent == Players then
  ```
  The rest of applyHit is byte-identical.

**CG. CargoService.**
- Header, after `-- devSynthItem, devSynthHold (the RivalCarrier).` (:32), add:
  ```lua
  -- [cycle 19, M5d1] The own-deck tests (stowSlot, placeOnDeath, onDrop) ask CrewService.canCommand Stow: the owner,
  -- or on an open-sea server a member of the crew the ship carries. Every steal path is unchanged until M5d2.
  ```
- After `local BoardingService = require(script.Parent.BoardingService)` (:45) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- In stowSlot (:693-724), replace the comment's first line `-- Stow checks 3-9 for a carrier whose character guard already passed: the owner (M4 has no` and the next line `-- crew), not Sinking, …` with:
  ```lua
  -- Stow checks 3-9 for a carrier whose character guard already passed: [cycle 19] canCommand Stow (the owner, or
  -- his crew on an open-sea server), not Sinking, still carrying this item, aboard, the hatch reach when one is given (Drop's
  ```
  Keep the remaining comment lines. Then replace `	if ShipRegistry.getOwner(ship) ~= player or isSinking(ship) then` (:703) with:
  ```lua
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Stow) or isSinking(ship) then
  ```
- In placeOnDeath (:730-767), replace `		if ship and ShipRegistry.getOwner(ship) == player and not isSinking(ship) then` (:741) with:
  ```lua
  		if ship and CrewService.canCommand(player, ship, CrewService.Verb.Stow) and not isSinking(ship) then -- [cycle 19]
  ```
- In onDrop (:915-949), replace:
  ```lua
  	if item.stolenFromUserId ~= nil and (ship == nil or ShipRegistry.getOwner(ship) ~= player) then
  ```
  (:931) with:
  ```lua
  	if
  		item.stolenFromUserId ~= nil
  		and (ship == nil or not CrewService.canCommand(player, ship, CrewService.Verb.Stow)) -- [cycle 19]
  	then
  ```
  and replace `		if ShipRegistry.getOwner(ship) ~= player then` (:936) with:
  ```lua
  		if not CrewService.canCommand(player, ship, CrewService.Verb.Stow) then -- [cycle 19] your deck, or your crew's
  ```

**BK. BankService.**
- Header, after `-- rack; endProtection (the grab) and isBusy. Also requires StealRules.` (:17), add:
  ```lua
  -- [cycle 19, M5d1] The BankPrompt asks CrewService.canCommand Bank (the owner; on an open-sea server the crew's
  -- captain; a member hears CaptainBanks). A crew of two or more banks through bankCrew: CrewRules.bankShares, the
  -- captain's write first, then the rack, then each writable member's share, a failed member write moved to the
  -- captain in the same frame. Studio only: devCrewBank (a synthetic captain) and devCrewBankLast. Also requires
  -- CrewRules and CrewService.
  ```
- After `local CargoService = require(script.Parent.CargoService)` (:27) add:
  ```lua
  local CrewRules = require(script.Parent.CrewRules) -- [cycle 19]
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- After `local _lastPops: { [number]: number } = {} -- UserId -> lid pops the last bank wrote (DevHooks)` (:66) add:
  ```lua
  local _lastCrewBank: string? = nil -- [cycle 19] Studio only: the last crew bank's ledger line (DevHooks CrewBankLast)
  ```
- After credit (:162), add:
  ```lua
  -- [cycle 19, M5d1] One crew payee's write (one in-memory update, no yield): doubloons += amount and
  -- stats.valueBanked += ownValue; chestsBanked += chests (the captain's only); when the rack held an own chest
  -- (voyage), voyagesBanked += 1 and, on an open-sea server, one protected voyage ends; robberies += robberies
  -- (the captain's only). It refuses a bad amount itself. ownValue is only a stat (valueBanked), so it is never
  -- compared with amount. Returns (committed, the last protected voyage ended).
  local function creditPart(
  	player: Player,
  	amount: number,
  	ownValue: number,
  	chests: number,
  	voyage: boolean,
  	robberies: number,
  	openSea: boolean
  ): (boolean, boolean)
  	if not isWholeAmount(amount, Balance.Bank.MaxPayout) or ownValue < 0 or ownValue % 1 ~= 0 then
  		warn("BankService: crew credit refused: bad amount")
  		return false, false
  	end
  	local ended = false
  	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
  		ended = false
  		draft.doubloons += amount
  		draft.stats.valueBanked += ownValue
  		draft.stats.chestsBanked += chests
  		if voyage then
  			draft.stats.voyagesBanked += 1
  			if openSea and draft.stats.protectedVoyagesLeft > 0 then
  				draft.stats.protectedVoyagesLeft -= 1
  				ended = draft.stats.protectedVoyagesLeft == 0
  			end
  		end
  		draft.stats.robberies += robberies
  	end)
  	return ok, ok and ended
  end
  ```
  ownValue is only a stat (valueBanked). The captain's own part can exceed his doubloon part by the floor carry (own 203, stolen 5, three members: 53 against 52), so it is not compared with amount. Σ own parts still equals ownPayout exactly, and C1 pins the case (rows carryShare and carryOwn).
- After lidBeat (:241-258), add bankCrew:
  ```lua
  -- [cycle 19, M5d1] A crew bank's writes, in the bank's frame with no yield, after every bank check. The eligible
  -- payees are the plan's writable members; the rest are skipped (CrewShareMissed, nothing paid, and their part
  -- stays with the crew). CrewRules.bankShares gives each eligible member total // n and the captain the rest
  -- (n = eligible + 1), and splits the own value the same way. Order: 1) the captain's write (refused: nothing
  -- moved, nil); 2) the items leave the rack (takeForBank); 3) each eligible member's write; a write that fails in
  -- this frame moves its part to the captain in a second write (never retried, never paid twice); 4) the toasts and
  -- the salvage. chestsBanked and robberies go to the captain only. captain is nil only for a Studio synthetic
  -- captain (DevHooks CrewBank), whose parts go to CrewService's Studio ledger. Returns the models (nil when refused)
  -- and the ledger line.
  local function bankCrew(
  	captain: Player?,
  	ship: Model,
  	items: { CargoService.CargoItem },
  	split: StealRules.BankSplit,
  	plan: CrewService.BankPlan,
  	openSea: boolean
  ): ({ Model }?, string)
  	local total = split.ownPayout + split.stolenPayout
  	local eligible: { CrewService.Payee } = {}
  	local skipped: { string } = {}
  	local missed: { Player } = {}
  	for _, payee in plan.members do
  		if payee.writable then
  			table.insert(eligible, payee)
  		else
  			table.insert(skipped, tostring(payee.key))
  			local member = payee.player
  			if member ~= nil then
  				table.insert(missed, member)
  			end
  		end
  	end
  	local share, captainPart = CrewRules.bankShares(total, #eligible)
  	local ownShare, captainOwn = CrewRules.bankShares(split.ownPayout, #eligible)
  	local voyage = split.ownCount > 0
  	local captainEnded = false
  	if captain ~= nil then
  		local committed, ended = creditPart(
  			captain,
  			captainPart,
  			captainOwn,
  			split.ownCount,
  			voyage,
  			split.robberies,
  			openSea
  		)
  		if not committed then
  			return nil, "refused captain"
  		end
  		captainEnded = ended
  	elseif not CrewService.devPay(plan.captainKey, captainPart) then
  		return nil, "refused captain"
  	end
  	local models = CargoService.takeForBank(ship, items)
  	local parts: { string } = {}
  	local paidSum, moveBack, moveBackOwn = 0, 0, 0
  	for _, payee in eligible do
  		local member = payee.player
  		local paid = true -- a zero share writes nothing
  		if share > 0 then
  			if member ~= nil then
  				local committed, ended = creditPart(member, share, ownShare, 0, voyage, 0, openSea)
  				paid = committed
  				if committed then
  					notify(member, "CrewShare", share)
  					if ended then
  						task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, member, "ProtectionOver")
  					end
  				else
  					table.insert(missed, member)
  				end
  			else
  				paid = CrewService.devPay(payee.key, share)
  			end
  		end
  		if paid then
  			paidSum += share
  			table.insert(parts, tostring(payee.key) .. ":" .. tostring(share))
  		else
  			moveBack += share
  			moveBackOwn += ownShare
  			table.insert(parts, tostring(payee.key) .. ":0")
  		end
  	end
  	if moveBack > 0 then
  		local moved = if captain ~= nil
  			then (creditPart(captain, moveBack, moveBackOwn, 0, false, 0, false))
  			else CrewService.devPay(plan.captainKey, moveBack)
  		if moved then
  			captainPart += moveBack
  		else
  			warn("BankService: a crew share could not move to the captain; " .. tostring(moveBack) .. " lost")
  		end
  	end
  	if captain ~= nil then
  		notify(captain, "Banked", captainPart)
  		if captainEnded then
  			task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, captain, "ProtectionOver")
  		end
  	end
  	for _, member in missed do
  		notify(member, "CrewShareMissed")
  	end
  	-- [cycle 17] Salvage, once per stolen chest, after the items left _items in this frame.
  	for _, owed in split.salvage do
  		local victim = Players:GetPlayerByUserId(owed.userId)
  		if victim then
  			BankService.salvage(victim, owed.amount)
  		end
  	end
  	local line = string.format(
  		"bank total=%d n=%d share=%d captain=%d:%d members=%s skipped=%s sum=%d",
  		total,
  		#eligible + 1,
  		share,
  		plan.captainKey,
  		captainPart,
  		if #parts > 0 then table.concat(parts, ",") else "none",
  		if #skipped > 0 then table.concat(skipped, ",") else "none",
  		captainPart + paidSum
  	)
  	if RunService:IsStudio() then
  		_lastCrewBank = line
  	end
  	return models, line
  end
  ```
  The "lost" branch cannot be reached in practice. The captain's own write committed in this frame with no yield, and moveBack ≤ total ≤ Bank.MaxPayout is whole. The reviewer confirms this.
- Replace onBankPrompt with its comment (:260-342) with:
  ```lua
  -- BankPrompt (Data Flow, silent unless noted): 1) rate limit, 2) the character guard (alive, not seated),
  -- 3) [cycle 19] CrewService.canCommand(player, ship, Bank): the owner (every Harbor server), or the crew's captain
  -- on an open-sea server; a member of the crew it carries hears CaptainBanks, 4) not Sinking, 5) no pop running,
  -- 6) not carrying (stow first), 7) aboard, 8) the hatch reach, 9) moored in the harbor (anchored inside a
  -- BankZone, fresh), 10) a rack to bank, 11) a savable session (else NotSavingBank; the cargo stays), 12) every
  -- value whole and above 0 and the payout at most Bank.MaxPayout (else warn: a config bug never reaches a
  -- profile). Then one synchronous block with no yield: [cycle 19] a crew of two or more banks through bankCrew;
  -- otherwise the block below, unchanged.
  local function onBankPrompt(player: Player, ship: Model, hatch: BasePart, prompt: ProximityPrompt)
  	if not RateLimiter.allow(player, BANK_KEY) then
  		return
  	end
  	local parts = BoardingService.getCharacter(player)
  	if not parts or parts.humanoid.SeatPart ~= nil then
  		return
  	end
  	if not CrewService.canCommand(player, ship, CrewService.Verb.Bank) or isSinking(ship) then
  		-- [cycle 19] a member of the crew this ship carries: only the captain banks. Never on a Harbor server,
  		-- where Stow and Bank are both the owner test.
  		if not isSinking(ship) and CrewService.canCommand(player, ship, CrewService.Verb.Stow) then
  			notify(player, "CaptainBanks")
  		end
  		return
  	end
  	if _bankBusy[ship] then
  		return
  	end
  	if player:GetAttribute("Carrying") == true then
  		return
  	end
  	if not BoardingService.isAboard(player, ship) then
  		return
  	end
  	if not BoardingService.inReach(parts.root, hatch, prompt.MaxActivationDistance) then
  		return
  	end
  	if BoardingService.landingOf(ship) ~= LANDING_HARBOR then
  		return
  	end
  	local items = CargoService.rackItems(ship)
  	if #items == 0 then
  		return
  	end
  	if not PlayerData.canWrite(player) then
  		notify(player, "NotSavingBank")
  		return
  	end
  	-- [cycle 17, M5c1] The split (StealRules.bankSplit). On a Harbor rack it is the M4 sum.
  	local entries: { StealRules.BankItem } = {}
  	for _, item in items do
  		if not isWholeAmount(item.value, Balance.Bank.MaxPayout) then
  			warn("BankService: a " .. item.typeId .. " chest has a bad value; bank refused")
  			return
  		end
  		table.insert(entries, {
  			value = item.value,
  			stolenFromUserId = item.stolenFromUserId,
  			payoutPercent = item.payoutPercent,
  		})
  	end
  	local split = StealRules.bankSplit(entries, player.UserId, Balance.Steal.SalvagePercent)
  	local payout = split.ownPayout + split.stolenPayout
  	if payout > Balance.Bank.MaxPayout then
  		warn("BankService: payout " .. payout .. " is above Bank.MaxPayout; bank refused")
  		return
  	end
  	-- [cycle 19, M5d1] A crew of two or more: the split, in this frame (bankCrew). The plan is nil on every Harbor
  	-- server and for a ship that carries no crew, so the block below runs exactly as before.
  	local plan = CrewService.bankPlan(ship)
  	if plan ~= nil then
  		local crewModels =
  			bankCrew(player, ship, items, split, plan, ShipRegistry.serverMode() == OPEN_SEA_MODE)
  		if crewModels == nil then
  			notify(player, "NotSavingBank")
  			return
  		end
  		_bankBusy[ship] = true
  		_lastPops[player.UserId] = 0
  		task.spawn(lidBeat, player, ship, crewModels)
  		return
  	end
  	-- One synchronous block: the profile changes, then the items leave the rack in the same frame,
  	-- so a leave, a despawn or a second prompt during the pop finds nothing to float, hold or bank.
  	local committed, protectionEnded =
  		credit(player, split, ShipRegistry.serverMode() == OPEN_SEA_MODE)
  	if not committed then
  		notify(player, "NotSavingBank")
  		return
  	end
  	local models = CargoService.takeForBank(ship, items)
  	_bankBusy[ship] = true
  	_lastPops[player.UserId] = 0
  	notify(player, "Banked", payout)
  	-- [cycle 17] Salvage, once per stolen chest, after the items left _items in this frame.
  	for _, owed in split.salvage do
  		local victim = Players:GetPlayerByUserId(owed.userId)
  		if victim then
  			BankService.salvage(victim, owed.amount)
  		end
  	end
  	if protectionEnded then
  		task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, player, "ProtectionOver")
  	end
  	task.spawn(lidBeat, player, ship, models)
  end
  ```
- After devPopLid (:519-534), add:
  ```lua
  -- [cycle 19, M5d1] Studio DevHooks "CrewBank" only: the synthetic captain of the player's crew (a DevHooks rival)
  -- banks its rack through bankCrew, under the BankPrompt's ship checks (not Sinking, no pop running, moored in
  -- the harbor, a rack, whole values, the payout cap). A real captain banks with the BankPrompt. Returns the ledger
  -- line, or "refused <reason>".
  function BankService.devCrewBank(player: Player): string
  	if not RunService:IsStudio() then
  		error("BankService.devCrewBank is Studio only")
  	end
  	local ship = CrewService.shipFor(player)
  	local plan = if ship then CrewService.bankPlan(ship) else nil
  	if ship == nil or plan == nil or plan.captain ~= nil then
  		return "refused nocrew"
  	end
  	if isSinking(ship) or _bankBusy[ship] then
  		return "refused busy"
  	end
  	if BoardingService.landingOf(ship) ~= LANDING_HARBOR then
  		return "refused moor"
  	end
  	local items = CargoService.rackItems(ship)
  	if #items == 0 then
  		return "refused empty"
  	end
  	local entries: { StealRules.BankItem } = {}
  	for _, item in items do
  		if not isWholeAmount(item.value, Balance.Bank.MaxPayout) then
  			return "refused value"
  		end
  		table.insert(entries, {
  			value = item.value,
  			stolenFromUserId = item.stolenFromUserId,
  			payoutPercent = item.payoutPercent,
  		})
  	end
  	local split = StealRules.bankSplit(entries, plan.captainKey, Balance.Steal.SalvagePercent)
  	if split.ownPayout + split.stolenPayout > Balance.Bank.MaxPayout then
  		return "refused payout"
  	end
  	local models, line =
  		bankCrew(nil, ship, items, split, plan, ShipRegistry.serverMode() == OPEN_SEA_MODE)
  	if models == nil then
  		return line
  	end
  	_bankBusy[ship] = true
  	_lastPops[player.UserId] = 0
  	task.spawn(lidBeat, player, ship, models)
  	return line
  end

  -- [cycle 19] Studio DevHooks "CrewBankLast" only: the last crew bank's ledger line, or "none".
  function BankService.devCrewBankLast(): string
  	if not RunService:IsStudio() then
  		error("BankService.devCrewBankLast is Studio only")
  	end
  	return _lastCrewBank or "none"
  end
  ```

**SR. StealRules.**
- Header, after `-- stow's travel-time floor); hitAllowed also refuses a graced target (targetGraced).` (:6), add:
  ```lua
  -- [cycle 19, M5d1] grabRefusal gains crewhop (the crew-hop lock) and crew (the M5d1 interim: a crew member who is
  -- not its captain cannot grab until M5d2); ownShip now also covers the thief's crew.
  ```
- In GrabFacts (:13-33), replace `	ownShip: boolean, -- the target is the thief's own ship (crew from M5d)` with:
  ```lua
  	ownShip: boolean, -- the target is the thief's own ship, [cycle 19] his crew's ship or a crewmate's laid-up ship
  	crewHop: boolean?, -- [cycle 19] a crew-hop lock pairs the thief with the ship's owner key (nil = no)
  	crewMember: boolean?, -- [cycle 19, M5d1 interim] the thief serves in a crew he does not captain (nil = no)
  ```
- In grabRefusal (:166-201), replace:
  ```lua
  	elseif f.ownShip then
  		return "own"
  	elseif f.sinking then
  ```
  with:
  ```lua
  	elseif f.ownShip then
  		return "own"
  	elseif f.crewHop == true then
  		return "crewhop" -- [cycle 19]
  	elseif f.crewMember == true then
  		return "crew" -- [cycle 19, M5d1] until M5d2 answers a member's carry by the crew ship
  	elseif f.sinking then
  ```
- devRaidMe's literal omits both optional facts (nil = no), so it is byte-identical.

**ST. StealService.**
- Header, after `-- use (Studio only) that collides with no group: the engine forces an R15's torso CanCollide back on.` (:19), add:
  ```lua
  -- [cycle 19, M5d1] Crews (CrewService): a crew ship is Protected only while its captain and every member are; the
  -- badge follows the crew ship; ownShip covers the crew, crewhop and the interim crew refusal join the grab; Raided
  -- reaches the crew; a shot ends the firing ship's grace. The shooter side stays the shooter's own Protected, and
  -- ProtectedShot reads it (ownProtection).
  ```
- After `local CargoService = require(script.Parent.CargoService)` (:32) add:
  ```lua
  local CrewService = require(script.Parent.CrewService) -- [cycle 19]
  ```
- Replace isShipProtected with its comment (:171-178) with:
  ```lua
  -- [cycle 19, M5d1] A crew member counts as Protected only with a writable profile and voyages left: a member whose
  -- session cannot write never lends protection to a crew ship (the owner's own rule above fails closed).
  local function memberProtected(member: Player): boolean
  	local profile = if PlayerData.canWrite(member) then PlayerData.get(member) else nil
  	return profile ~= nil and profile.stats.protectedVoyagesLeft > 0
  end

  -- A Studio rival is never Protected; any other ownerless ship (AI, released) always is. [cycle 19] A crew ship is
  -- Protected only while its captain is (failing closed) and every member is (memberProtected; a Studio synthetic
  -- member by its flags). Without a crew it is the owner's rule, as before.
  local function isShipProtected(ship: Model): boolean
  	local owner = ShipRegistry.getOwner(ship)
  	if owner then
  		return isPlayerProtected(owner) and CrewService.everyMemberProtected(ship, memberProtected)
  	end
  	return not isRivalShip(ship)
  end
  ```
- Replace protectionOf with its comment (:197-207) with:
  ```lua
  -- [cycle 18] The player's own view of protection: Protected only for a writable profile with voyages left, and
  -- the voyages left (0 while the session cannot write). The server's fail-closed rule (isPlayerProtected,
  -- isShipGuarded) is unchanged. [cycle 19] ProtectedShot reads this: your own protection refused the shot.
  local function ownProtection(player: Player): (boolean, number)
  	local profile = if PlayerData.canWrite(player) then PlayerData.get(player) else nil
  	if profile == nil then
  		return false, 0
  	end
  	local left = profile.stats.protectedVoyagesLeft
  	return StealRules.isProtected(true, left), left
  end

  -- [cycle 19] What the badge, the hint and ProtectedVoyages show: your own view, and in a crew Protected also needs
  -- the crew ship to be Protected, so the badge never shows on a ship that can be hit. Voyages left stay your own.
  -- Without a crew (every Harbor server) it is ownProtection, as in cycle 18.
  local function protectionOf(player: Player): (boolean, number)
  	local protected, left = ownProtection(player)
  	if protected and CrewService.inCrew(player) then
  		local crewShip = CrewService.shipFor(player)
  		protected = crewShip ~= nil and isShipProtected(crewShip)
  	end
  	return protected, left
  end
  ```
- In tellProtectedShot (:500-514), replace `	local protected = protectionOf(shooter)` (:504) with:
  ```lua
  	local protected = ownProtection(shooter) -- [cycle 19] your own protection refused the shot
  ```
- In grabFacts (:314-358), replace:
  ```lua
  		ownShip = ownerKeyOf(ship) == thief.UserId or ShipRegistry.getOwner(ship) == thief,
  ```
  (:331) with:
  ```lua
  		ownShip = ownerKeyOf(ship) == thief.UserId
  			or ShipRegistry.getOwner(ship) == thief
  			or CrewService.sameCrew(thief, ownerKeyOf(ship)), -- [cycle 19] your crew's ship or a crewmate's laid-up one
  		crewHop = CrewService.hopLocked(thief.UserId, ownerKeyOf(ship)), -- [cycle 19]
  		crewMember = CrewService.isMember(thief), -- [cycle 19, M5d1 interim] lifted in M5d2
  ```
- In onGrab (:362-405), replace `	notify(ShipRegistry.getOwner(ship), "Raided")` (:401) with:
  ```lua
  	for _, sailor in CrewService.playersOf(ship) do -- [cycle 19] the owner and his crew (no names)
  		notify(sailor, "Raided")
  	end
  ```
- In pvpAllowed (:516-548), replace the comment's last line `-- takes no hit.` with `-- takes no hit. [cycle 19] A shot ends the FIRING SHIP's grace (its owner's key), whoever fired. The shooter side
-- stays the shooter's own Protected, so a Protected player never lands a hit from any ship.`. Replace `	endGrace(shooter.UserId)` (:520) with:
  ```lua
  	endGrace(ownerKeyOf(firingShip)) -- [cycle 19] the firing ship's grace, whoever fired
  ```
  `		shooterProtected = isPlayerProtected(shooter),` (:531) stays byte-identical. For a solo ship, `firingShip`'s owner is the shooter (canCommand Cannon), so the endGrace line equals the old value.

**MA. Main.**
- Header, after `-- [cycle 18, M5c2] Remotes Crew_Splash and Steal_State; DevHooks SinkOwn, GraceStart and GraceEnd (StealService.dev).` (:20), add:
  ```lua
  -- [cycle 19, M5d1] CrewService: init right after PlayerData (it binds only on an open-sea server), clear first in a
  -- leave, and DevHooks Crew, CrewProbe, CrewAddSynth, CrewKickSynth, CrewJoinRival, CrewLeave, CrewLockEnd,
  -- CrewBank and CrewBankLast. No remote is added (REQUIRED_REMOTES keeps 13 names).
  ```
- After `local PlayerData = require(script.Parent.Services.PlayerData)` (:214) add:
  ```lua
  local CrewService = require(script.Parent.Services.CrewService) -- [cycle 19, M5d1]
  ```
- After `PlayerData.init() -- picks the store mode, binds BindToClose and starts the autosave` (:234) add:
  ```lua
  CrewService.init() -- [cycle 19, M5d1] config asserts; binds only on an open-sea server
  ```
- Replace leave (:348-374) with:
  ```lua
  -- Every service's clear, the despawn, then the release last: in its own thread (a slow save never
  -- keeps a departed player's ship in its berth), or inline when awaited (DevHooks Rejoin).
  local function leave(player: Player, awaitRelease: boolean)
  	RateLimiter.clear(player)
  	-- [cycle 19] First: the player's crew (a captain's disbands, a member leaves), so seats on a crew ship are
  	-- released while the ships exist. Nothing on a Harbor server.
  	safeCall("CrewService.clear", CrewService.clear, player)
  	-- [M4] Then every chest of the leaving player (carried, rack, held, floating) is destroyed,
  	-- so nothing of theirs is left for anyone, and the despawn below finds no rack to hold.
  	-- [cycle 17] A stolen chest lets go to its victim instead (CargoService.releaseStolen).
  	safeCall("CargoService.clear", CargoService.clear, player)
  	safeCall("StealService.clear", StealService.clear, player) -- [cycle 17] the hold record (CargoService.clear already let go any stolen chest)
  	safeCall("ChartService.clear", ChartService.clear, player) -- [cycle 12] the session-only map (a DevHooks Rejoin keeps the Player)
  	safeCall("MatchmakingService.clear", MatchmakingService.clear, player) -- [cycle 15] the panel, the list, a handoff record (never endHandoff: the release below writes the frozen snapshot)
  	safeCall("TutorialService.clear", TutorialService.clear, player)
  	safeCall("ShipwrightService.clear", ShipwrightService.clear, player)
  	safeCall("CourseService.clear", CourseService.clear, player)
  	safeCall("CannonService.clear", CannonService.clear, player) -- releases a cannon claim
  	safeCall("HelmService.clear", HelmService.clear, player)
  	safeCall("HullService.clear", HullService.clear, player)
  	safeCall("AiShipService.clear", AiShipService.clear, player)
  	safeCall("BoardingService.clear", BoardingService.clear, player)
  	-- Also cancels a pending sink respawn and frees a berth held for the player.
  	safeCall("ShipRegistry.despawn", ShipRegistry.despawn, player)
  	if awaitRelease then
  		safeCall("PlayerData.release", PlayerData.release, player)
  	else
  		task.spawn(safeCall, "PlayerData.release", PlayerData.release, player)
  	end
  end
  ```
- In onDevInvoke, insert before `	elseif op == "Mode" then` (:626):
  ```lua
  	elseif
  		op == "Crew"
  		or op == "CrewProbe"
  		or op == "CrewAddSynth"
  		or op == "CrewKickSynth"
  		or op == "CrewJoinRival"
  		or op == "CrewLeave"
  		or op == "CrewLockEnd"
  		or op == "CrewBank"
  		or op == "CrewBankLast"
  	then
  		-- [cycle 19, M5d1] Studio crews (CrewService.dev; its mutators answer "dark" off the open sea) and the crew
  		-- bank reads (BankService). Each resolves the player by name first.
  		local player = findPlayer(first)
  		if player == nil then
  			return "no player"
  		end
  		local target: Player = player
  		if op == "CrewBank" then
  			return callDev(op, function(): string
  				return BankService.devCrewBank(target)
  			end)
  		elseif op == "CrewBankLast" then
  			return callDev(op, function(): string
  				return BankService.devCrewBankLast()
  			end)
  		end
  		return callDev(op, function(): string
  			return CrewService.dev(op, target, second, third)
  		end)
  ```
- REQUIRED_REMOTES is unchanged (13 names).

**HC. HudController.**
- Header: after the file's last header comment line, add:
  ```lua
  -- [cycle 19, M5d1] The commanded ship: CrewShipId (CrewService, open-sea servers only) when set, else Ship_<UserId>;
  -- _ownShip, the aboard test and the OwnerOnly filter follow it, and the CrewShipId edge reselects it.
  ```
- After `local ownShipId = SHIP_ID_PREFIX .. localPlayer.UserId` (:89) add:
  ```lua
  -- [cycle 19, M5d1] The ship you command: your crew's ship while CrewShipId is set (CrewService writes it on an
  -- open-sea server only), else your own. On a Harbor server CrewShipId never exists, so this is ownShipId.
  local function commandedShipId(): string
  	local crewShipId = localPlayer:GetAttribute("CrewShipId")
  	return if type(crewShipId) == "string" and crewShipId ~= "" then crewShipId else ownShipId
  end
  ```
- Replace isAboardOwnShip (:246-248) with:
  ```lua
  local function isAboardOwnShip(): boolean
  	return _ownShip ~= nil and localPlayer:GetAttribute("AboardShipId") == commandedShipId() -- [cycle 19]
  end
  ```
- Replace `	return shipId == ownShipId or shipId == localPlayer:GetAttribute("CrewShipId")` (:1543) with:
  ```lua
  	return shipId == commandedShipId() -- [cycle 19] your ship, or your crew's while you serve (your laid-up ship's prompts hide)
  ```
  The NotOwnShip lines (:610-611) are unchanged.
- Replace onShipAdded (:1783-1793) with:
  ```lua
  local function onShipAdded(instance: Instance)
  	if instance:IsA("Model") then
  		if _shipPromptWatch[instance] == nil then
  			_shipPromptWatch[instance] = instance.DescendantAdded:Connect(considerPrompt)
  		end
  		scanPrompts(instance)
  		-- [cycle 19] the commanded ship by its ShipId (Ship_<UserId> iff OwnerUserId is yours: ShipRegistry sets
  		-- both before parenting)
  		if instance:GetAttribute("ShipId") == commandedShipId() then
  			setOwnShip(instance)
  		end
  	end
  end
  ```
- In onPlayerAttribute, replace:
  ```lua
  	elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then
  		refilterAll() -- [cycle 12] ChartSpot: the ForChartSpot edge
  ```
  (:1859-1860) with:
  ```lua
  	elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then
  		if name == "CrewShipId" then
  			-- [cycle 19, M5d1] the commanded ship changed: follow it (nil until it streams in; onShipAdded then
  			-- selects it). Never fires on a Harbor server.
  			local commanded: Model? = nil
  			for _, tagged in CollectionService:GetTagged(SHIP_TAG) do
  				if tagged:IsA("Model") and tagged:GetAttribute("ShipId") == commandedShipId() then
  					commanded = tagged
  				end
  			end
  			setOwnShip(commanded)
  		end
  		refilterAll() -- [cycle 12] ChartSpot: the ForChartSpot edge
  ```

**Cycle 18** (M5c2 Splash and chase, TYPE B). CURRENTLY = the cycle-17 mirror at a4da3e6
>>>>>>> REPLACE

### P30 — Progression Arc
<<<<<<< FIND
  - **M5d crews:** sail one ship together and split the bank.
=======
  - **M5d1 crew core** (cycle 19, dark on live servers): sail one ship together and split the bank. Members keep their own ships laid up, a crew ship is Protected only when everyone is, and a hop between crews locks grabs for 3 min. It escalates the game with the first shared ship and the first shared bank. In Studio, crews form only through DevHooks.
  - **M5d2 crew invites and crew steal** (cycle 20): pick-from-list invites, the crew panel, and the crew steal layer (one answering ship, crew reclaims and splash, the crew pair lock).
>>>>>>> REPLACE

### P31 — Build Order: M5d1 Crew core (cycle 19)
<<<<<<< FIND
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
=======
- **M5d1 Crew core (cycle 19)** (TYPE B slice; 0 parts, 2 new scripts, 0 new remotes, no GUI change, no schema change)
  - The Studio MCP is used on the HOLD FAST session, studio d88416d3-2b7a-4711-bc30-418385938fed (Team Create; also the Private stage).
  - **Terms.** These carry over verbatim from Build Order "M5c2 Splash and chase (cycle 18)" and, through it, "M5c Steal (cycle 17)":
    - DH, seeds (G, GV, GP), apron moves (away, east, back), Berth 3, Pier respawn, the rival stand point (rival-local (3, 8, -13), the StealPoint spot), Steal hold, Prompt read, Face (your own ship only), Toast log arm and read, cannon controls (the Fire snippet: Fire, AimDown and LeaveCannon), the render gates, the arm order, Dev attributes (set in Edit before start_stop_play, cleared after play stops; step 8's D0 expects dev=0) and the helpers rule;
    - the Steal read with its cycle-18 fields (`graceLeft`, `view.*`, `pvp`), 'SpawnRival (port)', 'SinkOwn' and 'GraceStart rival'.

    New terms:
    - **Crew read** = `DH("Crew", "<name>")`, a JSON with `mode`, `live`, `role` (none/captain/member), `captainKey`, `crewShipId`, `shipFor`, `own` and `served` (verb:bool lists, order Helm, Cannon, Stow, Repair, Ashore, Bank), `members[{key, real, left, writable}]`, `hops` (live locks touching you) and `synthPaid`. An expected read writes `field=value` for the JSON's `"field":value` and names only the fields it checks. JSONEncode writes an empty list or map as `[]`.
    - **CrewProbe** = `DH("CrewProbe", "<name>")` → `mode=<m> live=<b> crews=<n> crewShipId=<attr> shipFor=<ship> getShip=<ship> own=<verbs> parity=<same>/<total>`. Parity compares canCommand with `getOwner == you` for every verb on every ship in Workspace.Ships.
    - **Crew ops:**
      - `DH("CrewAddSynth", "<name>", left, writable)` → `joined captain=<uid> ship=Ship_<uid> size=<n> key=<k>`;
      - `DH("CrewKickSynth", "<name>", key)` → `removed key=<k> size=<n>`;
      - `DH("CrewJoinRival", "<name>", rivalKey)` → `joined captain=<rivalKey> ship=Rival_<n> size=2` or `refused <reason>`;
      - `DH("CrewLeave", "<name>")` → `left captain=<k> locks=<n>` or `disbanded members=<n>`;
      - `DH("CrewLockEnd", "<name>")` → `cleared=<n>`;
      - `DH("CrewBank", "<name>")` → the ledger line;
      - `DH("CrewBankLast", "<name>")` → the last ledger line or `none`.
    - **Ledger line** = `bank total=<t> n=<n> share=<s> captain=<key>:<part> members=<key>:<part>,…|none skipped=<keys>|none sum=<t>`.
    - **Session read** = `DH("Session", "<name>")` (PlayerData: doubloons, valueBanked, chestsBanked, voyagesBanked, protectedVoyagesLeft; in memory).
    - **Crew census** (Server): `local n = 0 for _, pl in game.Players:GetPlayers() do for k in pl:GetAttributes() do if k == "CrewShipId" or k == "ShipId" then n += 1 end end end return "crewAttrs=" .. n`. Expect `crewAttrs=0` wherever a drill expects no crew.
    - **Crew HUD read** (Client):
      ```lua
      local lp = game.Players.LocalPlayer
      local pg = lp.PlayerGui
      local m, c = pg.OwnShipMarker, pg.ShipHud.CargoLabel
      local own = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
      local helm = own and own:FindFirstChild("HelmPedestal") and own.HelmPedestal:FindFirstChild("HelmPrompt")
      return string.format("crewShipId=%s aboard=%s marker=%s cargo=%s/%s ownHelmPrompt=%s", tostring(lp:GetAttribute("CrewShipId")), tostring(lp:GetAttribute("AboardShipId")), m.Adornee and m.Adornee:GetFullName() or "nil", tostring(c.Visible), c.Text, helm and tostring(helm.Enabled) or "nil")
      ```
    - **Rival stand points** (rival-local; convert with `Rival_<n>.HullRoot.CFrame:PointToWorldSpace`, reach with `AgentControl.teleport` (a reported transport), wait 2 s):
      - helm (3, 11, 24): the M1 helm approach, about 4.5 studs from HelmPedestal (x -1..1, z 26..28), inside the HelmPrompt's reach;
      - hatch (3, 8, -2): the M4 hatch stand point, 6.3 studs from HoldHatch at (0, 5.5, -7), inside the BankPrompt's 8;
      - CannonPort1 (-5.5, 8, -5) and CannonStarboard1 (5.5, 8, -5).
      - The cycle-17 rival stand point (3, 8, -13) stays the StealPrompt point only.
    - **Crew hold** (Client; one chunk: it faces, render-gates and holds, because the Assistant resets CameraType after every chunk). `SHIP` is `Rival_<n>` or `Ship_<uid>`. `PATH` is `{"HoldHatch","BankPrompt"}`, `{"HelmPedestal","HelmPrompt"}`, `{"CannonPort1","CannonSeat","CannonPrompt"}` or `{"CannonStarboard1","CannonSeat","CannonPrompt"}`. It never forces `Enabled`, so `was=true` also proves that the HUD shows you that prompt:
      ```lua
      local SHIP, PATH = "Rival_1", { "HoldHatch", "BankPrompt" }
      local RunService = game:GetService("RunService")
      local lp = game.Players.LocalPlayer
      local p = workspace.Ships:FindFirstChild(SHIP)
      for _, n in PATH do p = p and p:FindFirstChild(n) end
      if not (p and p:IsA("ProximityPrompt")) then return "no prompt" end
      local h = p.Parent
      local at = if h:IsA("Attachment") then h.WorldPosition else h.Position
      local root = lp.Character.HumanoidRootPart
      local cam = workspace.CurrentCamera
      local frames = 0
      local conn = RunService.RenderStepped:Connect(function()
      	frames += 1
      	cam.CameraType = Enum.CameraType.Scriptable
      	cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 4, 0), at)
      end)
      task.wait(0.3)
      local was = p.Enabled
      p:InputHoldBegin()
      task.wait(p.HoldDuration + 0.1)
      p:InputHoldEnd()
      conn:Disconnect()
      cam.CameraType = Enum.CameraType.Custom
      return string.format("was=%s dist=%.1f frames=%d moored=%s", tostring(was), (at - root.Position).Magnitude, frames, tostring(workspace.Ships[SHIP]:GetAttribute("MooredAt")))
      ```
      Expect `was=true`, `dist` ≤ the prompt's reach and `frames > 0`. With `frames=0` the hold is VOID: bring Studio to the front and repeat. A BankPrompt hold also reads `moored=Harbor`.
    - **Seat read** (Server; `SHIP` is the ship whose helm you hold):
      ```lua
      local P = game.Players["<name>"]
      local hrp, hum = P.Character.HumanoidRootPart, P.Character:FindFirstChildOfClass("Humanoid")
      local l = workspace.Ships.Rival_1.HullRoot.CFrame:PointToObjectSpace(hrp.Position)
      return string.format("local=%.2f,%.2f,%.2f v=%.2f hp=%d seat=%s", l.X, l.Y, l.Z, hrp.AssemblyLinearVelocity.Magnitude, hum.Health, tostring(hum.SeatPart))
      ```
      The helm exit that a placed avatar would get is Helm.ExitOffset (3, 8, 29.5), 3 studs to starboard of HelmSeat (0, 8.5, 29.5). An avatar released with forceRelease stays on the seat's centre line (x ≈ 0).
    - **Toast log indices** add 13 ShipSinking, 46 CrewShare, 47 CrewShareMissed, 48 CaptainBanks, 49 CrewJoined, 50 CrewLeft, 51 CrewEnded, 52 CrewMateJoined and 53 CrewMateLeft.
    - **No two-client tooling.** No execute_luau chunk in this cycle names StudioTestService, ExecuteMultiplayerTestAsync, AddPlayers or PartyEmulatorService. At step 4 and at step 7, the Game Master greps every chunk it ran this cycle (its scratch chunk files) and every agent report in `gamemaster/reports/cycle-019/` for these names. The expected count is 0.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **D0:** expect `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`. The listing shows 48 scripts and 13 remotes. `#game:GetService("Teams"):GetChildren()` → 0.
     - b. **Repo:**
       - a fresh dump (MCP REFERENCE, Script mirror steps 1-3) equals the committed mirror 18b: after it, `git diff --stat HEAD -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
       - the schema snapshot reads v2 36631f4f719c5d56.
     - c. **Headroom:** the cycle-8 padding method, against the "Cycle 19" table (Script Modifications). A value more than 3 below the survey's number is a note, and anything that would land below +30 stops the build.
     - d. **script_grep:**
       - 0 hits each for `CrewService`, `CrewRules`, `canCommand`, `shipFor`, `devRivalShip`, `CrewShare` and `CaptainBanks`;
       - `CrewShipId` has exactly 4 hits, all in StarterGui.ShipHud.HudController. Match them by content, because script_grep's line numbers can differ from the mirror's (:611, :1513, :1543, :1859): `holderId == localPlayer:GetAttribute("CrewShipId")`, the `[M5] CrewShipId` comment, `shipId == ownShipId or shipId == localPlayer:GetAttribute("CrewShipId")` and `elseif name == "CrewShipId"`;
       - `AddPersistentPlayer` has 1 hit (ShipRegistry), and `RemovePersistentPlayer` has 0;
       - Balance has `OpenSeaEnabled = false`.
     - e. **No glyph step:** ⛵ and 🟡 already render (cycles 11 and 15).
  1. **world-builder:** not called. There is no world or template change.
  2. **luau-scripter**, in the Script Modifications order ("Cycle 19"). Verify in Edit:
     - **C1** (pure, on clones):
       ```lua
       local SSS = game:GetService("ServerScriptService").Services
       local C = require(SSS.CrewRules:Clone())
       local S = require(SSS.StealRules:Clone())
       local B = require(game:GetService("ReplicatedStorage").Shared.Config.Balance:Clone())
       local failed, cases = {}, 0
       local function check(name, got, want) cases += 1 if got ~= want then table.insert(failed, name .. "=" .. tostring(got)) end end
       local verbs = { "Helm", "Cannon", "Stow", "Repair", "Ashore", "Bank" }
       for _, v in verbs do for _, live in { false, true } do for _, owner in { false, true } do for _, ship in { false, true } do for _, cap in { false, true } do
       	local f = { verb = v, live = live, inCrew = false, isOwner = owner, isCrewShip = ship, isCaptain = cap }
       	check("noCrew/" .. v, C.canCommand(f), owner)
       	if not live then f.inCrew = true check("dark/" .. v, C.canCommand(f), owner) end
       end end end end end
       local function crew(v, ship, cap, owner) return C.canCommand({ verb = v, live = true, inCrew = true, isOwner = owner, isCrewShip = ship, isCaptain = cap }) end
       for _, v in verbs do
       	check("member/" .. v, crew(v, true, false, false), v ~= "Bank")
       	check("captain/" .. v, crew(v, true, true, true), true)
       	check("laidUp/" .. v, crew(v, false, false, true), false)
       	check("otherShip/" .. v, crew(v, false, true, false), false)
       end
       check("unknownVerb", C.canCommand({ verb = "Paint", live = false, inCrew = false, isOwner = true, isCrewShip = true, isCaptain = true }), false)
       local bad = 0
       for total = 0, B.Bank.MaxPayout do for k = 0, 3 do
       	local s, c = C.bankShares(total, k)
       	if c + s * k ~= total or s ~= math.floor(total / (k + 1)) or c < s or c - s > k or s % 1 ~= 0 or c % 1 ~= 0 then bad += 1 end
       end end
       check("bankShares", bad, 0)
       local s3, c3 = C.bankShares(550, 2) check("550share", s3, 183) check("550captain", c3, 184)
       local s4, c4 = C.bankShares(200, 2) check("200share", s4, 66) check("200captain", c4, 68)
       local s5, c5 = C.bankShares(550, 0) check("550alone", s5 .. "/" .. c5, "550/550")
       local s6, c6 = C.bankShares(208, 3) local o6, oc6 = C.bankShares(203, 3) check("carryShare", s6 .. "/" .. c6, "52/52") check("carryOwn", o6 .. "/" .. oc6, "50/53")
       local J = { live = true, synthetic = false, captainIsJoiner = false, joinerInCrew = false, captainIsMember = false, captainGraduated = true, joinerGraduated = true, captainShipOk = true, crewSize = 1, maxSize = 4, hopLocked = false, joinerWritable = true, carrying = false, seated = false, ownShipLaidUp = true, ownRackEmpty = true }
       local function join(t) local c = table.clone(J) for k, v in t do c[k] = v end return C.joinRefusal(c) end
       check("joinOk", join({}), nil) check("dark", join({ live = false }), "dark") check("self", join({ captainIsJoiner = true }), "self")
       check("increw", join({ joinerInCrew = true }), "increw") check("captain", join({ captainIsMember = true }), "captain")
       check("gradCap", join({ captainGraduated = false }), "graduation") check("gradJoin", join({ joinerGraduated = false }), "graduation")
       check("ship", join({ captainShipOk = false }), "captainship") check("full", join({ crewSize = 4 }), "full") check("size3", join({ crewSize = 3 }), nil)
       check("hop", join({ hopLocked = true }), "crewhop") check("fullBeforeHop", join({ crewSize = 4, hopLocked = true }), "full")
       check("notsaving", join({ joinerWritable = false }), "notsaving") check("carrying", join({ carrying = true }), "carrying")
       check("seated", join({ seated = true }), "seated") check("laidup", join({ ownShipLaidUp = false }), "laidup") check("cargo", join({ ownRackEmpty = false }), "cargo")
       check("synth", join({ synthetic = true, joinerWritable = false, carrying = true, seated = true, ownShipLaidUp = false, ownRackEmpty = false }), nil)
       check("synthHop", join({ synthetic = true, hopLocked = true }), "crewhop")
       check("pair", C.pairKey(5, -1001) == C.pairKey(-1001, 5), true)
       local G = { mode = "OpenSea", character = true, carrying = false, ownShip = false, sinking = false, bankBusy = false, protected = false, now = 10, shieldUntil = 0, pairLocked = false, targetInZone = false, thiefInZone = false, thiefShipInZone = false, standing = true, inReach = true, rayClear = true, holdOk = true, writable = true, hasStealable = true }
       local function grab(t) local c = table.clone(G) for k, v in t do c[k] = v end return S.grabRefusal(c) end
       check("grabOk", grab({}), nil) check("crewhop", grab({ crewHop = true }), "crewhop") check("crew", grab({ crewMember = true }), "crew")
       check("ownFirst", grab({ ownShip = true, crewHop = true }), "own") check("hopBeforeCrew", grab({ crewHop = true, crewMember = true }), "crewhop")
       check("crewBeforeSinking", grab({ crewMember = true, sinking = true }), "crew") check("falseFacts", grab({ crewHop = false, crewMember = false }), nil)
       return cases .. " cases " .. #failed .. " failed " .. table.concat(failed, "; ")
       ```
       Expect exactly `204 cases 0 failed `.
     - **C2** (config, on clones):
       ```lua
       local RS = game:GetService("ReplicatedStorage")
       local B = require(RS.Shared.Config.Balance:Clone())
       local Ct = require(RS.Shared.Config.Content:Clone())
       local TS = game:GetService("TextService")
       local out = {}
       for _, id in { "CrewShare", "CrewShareMissed", "CaptainBanks", "CrewJoined", "CrewLeft", "CrewEnded", "CrewMateJoined", "CrewMateLeft" } do
       	local i = Ct.MessageIndex[id]
       	local text = (Ct.Messages[i] and Ct.Messages[i].Text or "?"):gsub("{arg}", "275")
       	table.insert(out, string.format("%s=%s/%d", id, tostring(i), math.ceil(TS:GetTextSize(text, 14, Enum.Font.GothamBold, Vector2.new(2000, 100)).X)))
       end
       return string.format("%s | crew=%s/%s synthBase=%s rivalBase=%s open=%s messages=%d", table.concat(out, " "), B.Crew.MaxSize, B.Crew.LeaveGrabLockSeconds, B.Dev.CrewSynthKeyBase, B.Dev.RivalKeyBase, tostring(B.Server.OpenSeaEnabled), #Ct.Messages)
       ```
       Expect indices 46-53 in that order, each width ≤ 338, and `| crew=4/180 synthBase=-2000 rivalBase=-1000 open=false messages=53`.
     - **Regression:** cycle 18's S1 and S1c18 are unchanged: `0 failed `.
     - **Compile:** the 16 Sources compile. The listing shows 50 scripts and 13 remotes. D0 is unchanged.
  3. **luau-reviewer**, with the Foreman findings. Focus:
     - **Live safety:**
       - every site table row against the mirror diff: a mechanical replacement whose Harbor reduction holds;
       - CrewService.init's Harbor return comes before `_live = true` and both listeners;
       - every crew-table write sits behind `_live` (join, leaveCrew, disband, the dev mutators) or behind IsStudio;
       - the bank block below the plan branch is byte-identical to mirror 18b's;
       - pvpAllowed's `shooterProtected = isPlayerProtected(shooter)` is byte-identical; only its endGrace line changes;
       - GuideView, CrewController, ShipwrightController, StealView, PlayerSchema, PlayerData, MatchmakingService and AiShipService are byte-identical.
     - **Require graph:** CrewService requires only the six modules listed. Add no require of CrewService into ShipRegistry, PlayerData or MatchmakingRules.
     - **Value:**
       - bankCrew's order: captain write → takeForBank → member writes → move-back;
       - no `task.wait`, `WaitForChild` or yielding call anywhere between the first and the last write;
       - creditPart never compares ownValue with amount (the floor carry, C1 carryOwn);
       - `devPay` never errors;
       - salvage runs once per stolen chest;
       - the ledger line's `sum` equals `total` in every drill;
       - the solo `credit` is byte-identical.
     - **Exploits:**
       - no client value reaches a crew decision (there is no remote);
       - canCommand's verbs are server constants, and an unknown verb is refused;
       - `sameCrew`, `crewhop` and the interim `crew` refusal are in grabFacts;
       - no server code reads `CrewShipId` (grep `GetAttribute("CrewShipId")` in ServerScriptService → 0);
       - a Protected player never lands a hit (shooter side unchanged), and tellProtectedShot reads ownProtection;
       - every dev path errors outside Studio: CrewService.dev, devRivalShip, devCrewBank, devCrewBankLast; devPay returns false.
     - **Streaming:** setPersistent is the only new caller of Add/RemovePersistentPlayer; it skips non-PersistentPerPlayer models, pcalls every engine call, adds on join and on the crew ship's spawn, and removes in removeMember. The onShipSpawned listener cannot throw (a throwing spawn listener aborts the spawn).
     - **Kid safety:**
       - no PivotTo, velocity, impulse, ChangeState, PlatformStand, `.Sit =` or Health write is added;
       - the leave path uses forceRelease (never placed);
       - toasts name nobody; there is no TextBox or TextChannel; no Teams.
     - **Privacy:**
       - `CrewShipId` SetAttribute sites only in CrewService.setCrewShipId;
       - no FireAllClients;
       - Steal_State's payload is still from the player's own key.
     - **Headroom:** every script ≥ +30 (HudController about +32, StealService about +71).
  4. **ui-designer:** not needed. No GuiObject is added or changed, and HudController's change is logic only. If step 4b calls it anyway, its scope is a read-only confirmation (`UI DESIGNED: 0`).
     - 4b'. Mirror and `mirror-gate`: PASS. There is no new remote, so R1 has nothing new. No S0-S3.
  5. **roblox-playtester expectations:**
     - Test 1: 50 scripts. CrewRules and CrewService are at `ServerScriptService.Services`, `--!strict`. CrewService is over 15 KB.
     - Test 2: there is no `wait(`, `spawn(`, `loadstring` or `TODO`. BankService exports devCrewBank and devCrewBankLast; ShipRegistry exports devRivalShip.
     - Test 3: 13 remotes, unchanged. REQUIRED_REMOTES lists 13.
     - Test 4: 306 Workspace parts, Sloop 179, and no new tag. `#Teams:GetChildren() == 0`.
     - Test 5: every GUI is unchanged from cycle 18 (ShipHud has 18 children), and there is no TextBox.
     - Test 6: the config reads match C2. Content.Messages 46-53 are the crew rows. `Server.OpenSeaEnabled` is false.
     - Test 7: the reviewer's greps.
     - Test 8: a Harbor boot (no DevServerMode) has no error and no `CrewService:` line. After 10 s, the Crew census reads `crewAttrs=0`, and CrewProbe reads `live=false crews=0`.
  6. **Game Master drill sessions** (Memory store; the helpers are installed; the arm order applies to every session).
     - **Session H, Harbor parity** (Edit: DevSeedJson = G, no DevServerMode):
       - **H1**, 8 s after join:
         - CrewProbe → `mode=Harbor live=false crews=0 crewShipId=nil shipFor=Ship_<uid> getShip=Ship_<uid> own=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:true parity=<k>/<k>` (k = 6 × the ships in Workspace.Ships);
         - the Crew read shows `role=none hops=0 members=[] synthPaid=[]`;
         - the Crew census → `crewAttrs=0`.
       - **H2:**
         - `DH("CrewAddSynth", "<name>")`, `DH("CrewJoinRival", "<name>", -1001)`, `DH("CrewLeave", "<name>")` and `DH("CrewLockEnd", "<name>")` each → `dark`;
         - `DH("CrewBank", "<name>")` → `refused nocrew`;
         - `DH("CrewBankLast", "<name>")` → `none`;
         - `DH("Steal", "<name>")` → `dark`.
       - **H3:** the Crew HUD read → `crewShipId=nil … marker=Workspace.Ships.Ship_<uid>.MastFlag … ownHelmPrompt=true` (the HelmPrompt value is read away from the helm).
       - **H4:** cycle 18's H4 bank parity verbatim. The PeekStore deltas are exact, and the toasts contain 18 and none of 46-53.
       - **H5:** cycle 18's H6 despawn parity verbatim. It ends with a Pier respawn, so your ship is at Berth 3.
       - **H6**, Return parity:
         - `AgentControl.teleport("<name>", Vector3.new(0, 4.5, 232))` (HarborSpawn; reported); wait 2 s. HarborSpawn is about 124 studs from the Berth-3 HullRoot. (The join berth will not do: Berth 1 at (-25, 0, 200) is about 41 studs away, and both the server and the button need more than `Boarding.ReturnMinDistance` 60.)
         - in one Client round: the Render snippet (RenderStepped > 0) and `LocalPlayer.PlayerGui.ShipHud.ReturnButton.Visible == true`;
         - ReturnButton click (user_mouse_input, instance path `LocalPlayer.PlayerGui.ShipHud.ReturnButton`; ClientUiQuery `center` as the fallback) → within 2 s, `AboardShipId == "Ship_<uid>"`.
         - Visible false at more than 60 studs is a HIGH miss. RenderStepped 0 is VOID.
       - **H7:** the console shows no CrewService line and no error.
       - A miss in H is HIGH, for the luau-scripter.
     - **Session CC, captain with synthetic members** (Edit: DevServerMode = "OpenSea", DevSeedJson = G):
       - **CC0:** 8 s after join, the Crew read shows `mode=OpenSea live=true role=none`, and CrewProbe shows `crews=0 parity=<k>/<k>`. Pier respawn (`Ship_<uid> berth=3`).
       - **CC1**, Protected means every member:
         - `DH("CrewAddSynth", "<name>", 3, true)` → `joined captain=<uid> ship=Ship_<uid> size=2 key=-2001`. Within 1 s: CrewShipId = `Ship_<uid>`; the toasts contain 52; the Steal read shows `own.protected=true view.protected=true view.left=3`.
         - `DH("CrewAddSynth", "<name>", 0, true)` → `… size=3 key=-2002`. Within 0.5 s: `own.protected=false view.protected=false view.left=3`.
         - `DH("CrewKickSynth", "<name>", -2002)` → `removed key=-2002 size=2`; the toasts contain 53. Within 0.5 s: `own.protected=true`.
         - `DH("CrewAddSynth", "<name>", 3, false)` → `… key=-2003`. Within 0.5 s: `own.protected=false` (an unwritable member is not Protected). Then `DH("CrewKickSynth", "<name>", -2003)`.
       - **CC2**, the split with a remainder:
         - `DH("CrewAddSynth", "<name>", 3, true)` → `… size=3 key=-2004`;
         - GiveChest Captain 1 and Gilded 2 → `given` twice; Session read A;
         - from the hatch stand point, the Crew hold (`Ship_<uid>`, HoldHatch.BankPrompt) → `was=true … moored=Harbor`; the toasts contain 18;
         - within 1 s, CrewBankLast → `bank total=550 n=3 share=183 captain=<uid>:184 members=-2001:183,-2004:183 skipped=none sum=550`;
         - Session read B − A: doubloons +184, valueBanked +184 (550 own: 183/183/184), chestsBanked +2, voyagesBanked +1, protectedVoyagesLeft 3 → 2;
         - the Crew read shows `synthPaid {"-2001":183,"-2004":183}`, and own `CargoCount == 0`.
       - **CC3**, the skip:
         - `DH("CrewKickSynth", "<name>", -2004)`; `DH("CrewAddSynth", "<name>", 3, false)` → `… key=-2005`;
         - GiveChest Small 1 and Captain 2; Session read C; bank as in CC2;
         - CrewBankLast → `bank total=200 n=2 share=100 captain=<uid>:100 members=-2001:100 skipped=-2005 sum=200`;
         - Session D − C: doubloons +100, valueBanked +100, chestsBanked +2, voyagesBanked +1, protectedVoyagesLeft 2 → 1;
         - the Crew read shows `synthPaid -2001 = 283` and no `-2005` key.
       - **CC4**, a sink keeps the crew: SinkOwn → `sinking=true`; the toasts contain 13. Within 20 s: the Crew read shows `role=captain shipFor=Ship_<uid>`, CrewShipId is unchanged, and the Crew HUD read's marker is `…Ship_<uid>.MastFlag`.
       - **CC4b**, a Protected player never lands a hit from his unprotected crew ship:
         - state: members -2001 (3, true) and -2005 (3, false), so the crew ship is not Protected; your own protectedVoyagesLeft is 1 (G 3 − CC2 − CC3). The Steal read shows `own.protected=false view.protected=false view.left=1`;
         - Pier respawn; apron away; SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`;
         - teleport to own-local (-5.5, 8, -5); the Crew hold (`Ship_<uid>`, CannonPort1.CannonSeat.CannonPrompt) → `was=true`, AtCannon=true; wait 1.5 s;
         - AimDown, then Fire up to 3 shots 3.5 s apart until the Steal read shows `pvp=refused shooter`, with `rival.hull=100`. The toasts contain exactly one 45 (ProtectedShot reads your own protection, not the crew view);
         - LeaveCannon; apron back.
       - **CC4c**, full, and a Rejoin while crewed (Main's leave runs CrewService.clear first):
         - `DH("CrewAddSynth", "<name>", 3, true)` → `… size=4 key=-2006`, then `DH("CrewAddSynth", "<name>")` → `refused full`;
         - `DH("Rejoin", "<name>", G)` → `started`; within 2 s: CrewShipId nil and the Crew read shows `role=none`;
         - wait for `DataState == "Ready"`; Pier respawn.
       - **CC5**, the disband:
         - `DH("CrewAddSynth", "<name>", 3, true)` → `joined captain=<uid> ship=Ship_<uid> size=2 key=-2008`;
         - CrewLeave → `disbanded members=1`;
         - within 1 s: CrewShipId nil, the Crew read shows `role=none`, and the Crew census reads `crewAttrs=0`.
       - **CC6:** the console shows no error.
       - A miss in CC is HIGH, for the luau-scripter.
     - **Session CM, a member of a synthetic captain's crew** (Edit: DevServerMode = "OpenSea", DevSeedJson = GV):
       - **CM0:** Pier respawn (berth 3). The Crew HUD read shows `crewShipId=nil … ownHelmPrompt=true`.
       - **CM1**, the laid-up rule:
         - apron away; SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`;
         - `DH("CrewJoinRival", "<name>", -1001)` → `refused laidup`;
         - apron back; `DH("CrewJoinRival", "<name>", -1001)` → `joined captain=-1001 ship=Rival_1 size=2`;
         - within 1 s: CrewShipId = `Rival_1`; the toasts contain 49; the Crew read shows `role=member`, `own=Helm:false,Cannon:false,Stow:false,Repair:false,Ashore:false,Bank:false` and `served=Helm:true,Cannon:true,Stow:true,Repair:true,Ashore:true,Bank:false`;
         - `DH("CrewJoinRival", "<name>", -1001)` again → `refused increw`.
       - **CM2**, the HUD: the Crew HUD read → `crewShipId=Rival_1 … marker=Workspace.Ships.Rival_1.MastFlag cargo=true/🧰 2/6 · 🟡 550 ownHelmPrompt=false`.
       - **CM3**, Return: teleport (reported) to HarborSpawn (0, 4.5, 232), about 138 studs from Rival_1; wait 2 s. In one Client round: the Render snippet and `ShipHud.ReturnButton.Visible == true`. ReturnButton click → within 2 s `AboardShipId == "Rival_1"`.
       - **CM4**, the member at the bank: from the rival hatch stand point, the Crew hold (`Rival_1`, HoldHatch.BankPrompt) → `was=true … moored=Harbor`. The toasts contain 48. Rival_1's CargoCount stays 2.
       - **CM5**, the skipped member:
         - `DH("Handoff", "<name>", "begin")` → `ok saved` (the curtain shows: expected);
         - `DH("CrewBank", "<name>")` → `bank total=550 n=1 share=550 captain=-1001:550 members=none skipped=<uid> sum=550`;
         - the toasts contain 47, and the Session read's doubloons are unchanged;
         - `DH("Handoff", "<name>", "end")` → `ended`.
       - **CM6**, the helm and StopWhenEmpty:
         - from the rival helm stand point, the Crew hold (`Rival_1`, HelmPedestal.HelmPrompt) → `was=true`; AtHelm=true, `Rival_1.Helmsman == <uid>`;
         - R (raise anchor), wait 3 s, then W once → `SailNotch == 1`;
         - 8 s after the W, `Rival_1.Speed >= 10` (the old count would have stopped the ship after Ship.EmptyGraceSeconds 5);
         - S, then R → within 3 s `AnchorDown == true`.
       - **CM7**, a leave while seated:
         - the Seat read (S0) while seated;
         - CrewLeave → `left captain=-1001 locks=1`;
         - within 1 s: AtHelm=false, `Rival_1.Helmsman == 0`, CrewShipId nil, the toasts contain 50, and the Crew HUD read shows `marker=…Ship_<uid>.MastFlag ownHelmPrompt=true`;
         - the Seat read (S1), 1 s after CrewLeave: `seat=nil`, |X| ≤ 1.5, |Z − 29.5| ≤ 2, `hp=100`, and the flat (X, Z) distance from S0 ≤ 1.5 (never placed). An S1 with X within 0.5 of 3 (Helm.ExitOffset) means the helm exit placed the avatar: HIGH (#7), for the luau-scripter.
       - **CM8**, the hop lock and the cannon:
         - `DH("CrewJoinRival", "<name>", -1001)` → `refused crewhop`;
         - CrewLockEnd → `cleared=1`;
         - CrewJoinRival → `joined …` (own ship still laid up);
         - apron away; from the rival CannonPort1 stand point, the Crew hold (`Rival_1`, CannonPort1.CannonSeat.CannonPrompt) → `was=true`; AtCannon=true and `Rival_1.CannonPort1.Gunner == <uid>`;
         - LeaveCannon → AtCannon=false; apron back.
       - **CM8b**, the grace belongs to the firing ship:
         - still in Rival_1's crew; apron east (`CFrame.new(255, 52, 110)`): your Berth-3 HullRoot (x -25) is then inside the grown zone only, and Rival_1 (x -65) is outside both;
         - from the rival CannonStarboard1 stand point, the Crew hold (`Rival_1`, CannonStarboard1.CannonSeat.CannonPrompt) → `was=true`, AtCannon=true; wait 1.5 s;
         - `DH("GraceStart", "<name>", "rival")` → `graceLeft=60`;
         - AimDown, then Fire up to 3 shots 3.5 s apart until the Steal read's `pvp` reads `refused zone` (a ball landed on Ship_<uid>; pvpAllowed ends the grace before the zone test). Then the Steal read shows `rival.graceLeft=0` and `own.hull=100`. The old rule leaves `rival.graceLeft` above 50;
         - LeaveCannon; apron back.
       - **CM9**, a member's share, and a grab refused by the hop lock:
         - apron away; SpawnRival (port) → `rival=Rival_2 key=-1002 …`. Within 1 s the toasts contain 51 (Rival_1 went, so its crew ended) and CrewShipId is nil;
         - apron back; `DH("CrewJoinRival", "<name>", -1002)` → `joined …`;
         - CrewLeave; apron away; teleport to Rival_2's stand point; the Steal hold (Rival_2) → the Steal read shows `last="refused crewhop"`;
         - CrewLockEnd; apron back; `DH("CrewJoinRival", "<name>", -1002)` → `joined …`;
         - Session read E; `DH("CrewBank", "<name>")` → `bank total=550 n=2 share=275 captain=-1002:275 members=<uid>:275 skipped=none sum=550`;
         - the toasts contain 46. Session read F − E: doubloons +275, valueBanked +275, voyagesBanked +1, chestsBanked +0;
         - wait 2 s (the lid pop holds `_bankBusy` for about 0.9 s), then a second CrewBank → `refused empty`.
       - **CM9b**, a leave by Rejoin (Main's leave runs CrewService.clear first):
         - still in Rival_2's crew after CM9;
         - `DH("Rejoin", "<name>", GV)` → `started`;
         - within 2 s: CrewShipId nil, the toasts contain 50, and the Crew read shows `role=none` and `hops=1`;
         - after `DataState == "Ready"`, `DH("CrewJoinRival", "<name>", -1002)` → `refused crewhop`.
       - **CM10:** the console shows no error, and the Crew census reads `crewAttrs=0`.
       - A miss in CM is HIGH, for the luau-scripter. A `refused` reply caused by the test environment (the apron, a spawn spot) is VOID and is re-run once.
  7. **computer-player calls:**
     - call H: the unseeded M1 + Fight regression in Harbor mode (no Dev attribute). It also checks that the console shows no CrewService line;
     - call T: Part A of the Treasure walkthrough (M4), in Harbor mode, with one change at step 8 (Stow):
       - standing at the hatch stand point (3, 8, -2) and carrying, click `LocalPlayer.PlayerGui.ShipHud.DropButton` (user_mouse_input; ClientUiQuery `center` as the fallback) instead of the ActionButton's Stow;
       - within 2 s, step 8's reads hold: `cargo=1 value=<the noted value> carrying=false walk=16.0 tStep=5` (onDrop's own-deck auto-stow through stowSlot: sites 18 and 21);
       - step 8b keeps the ActionButton's Stow (the StowPrompt path), and the rest of Part A is verbatim.

       This is the ashore, landing-board, drop-to-stow, StowPrompt and bank regression. Site 19 (placeOnDeath) and site 20 (the stolen-drop branch, open sea only) rest on the diff;
     - call CR: "Crew core walkthrough (M5d1, cycle 19)", in PLAY-TEST WALKTHROUGH.
  8. **Step-8 lists:**
     - **buglist:** no change is planned. #61 and #64 stay open (Harbor-visible). Add any new finding.
     - **next_planned:**
       - replace row 0 (M5d) with: "M5d2 Crew invites and crew steal (cycle 20; dark on live servers). Remotes: Crew_Invite (candidateIndex, listVersion into the server's own Crew_State list), Crew_Respond (actionIndex into Content.CrewActions {Accept, Decline, Leave, Remove}, plus inviteId or memberIndex) and the owner-only Crew_State push (FireClient; numbers and booleans only). Each is connected on every server, rate limit first, then the OpenSea `_live` check, and fired by a new CrewGui.CrewView ModuleScript in the same build (R1). CrewController inits CrewView only when ServerMode is OpenSea, with a per-panel mode. ShipHud.CrewButton, ShipHud.InviteCard (a two-tap Accept with an arm delay, a TtlBar with no digits) and CrewGui.CrewPanel (two-tap Leave; captain-only two-tap remove; an InviteRow pick list from Players, or Studio DevCrewNames; DisplayName only; no TextBox); a ui-designer pass. Anti-harassment: one pending invite per target, Crew.InviteCooldownSeconds per captain, Crew.DeclineMuteSeconds per captain-target pair after a decline, expiry or removal, a client block-list auto-decline and pick-list filter, and the same nameless 'No answer this time' for a decline and an expiry. Invites only between graduated players in safe water. The crew steal layer: one answering ship (CrewService.shipFor) in grabFacts.thiefShipInZone, carryUnanswerable (graced by the ship's owner key) and CargoService.letGoFromShip; a stolen chest stows only on shipFor(carrier); rules C1/C2 (crew pickups and reclaims belong to the crew; a leave or a removal while carrying ends the carry); reclaim, isStolen and the floating pickup as first-victim crew tests; splash, chase and Steal_State shieldUntil on crew keys; the crew pair lock; sticky loss of crew Protected until safe water; remove the M5d1 interim 'crew' grab refusal. The invite and Protected toasts. Optional Studio DevHooks: SinkOwn 'rival' for a member's ShipSinking proof. The M5g live script gains L15 (a real two-account crew, including a member 1,500 studs from the crew ship who still sees ReturnButton and boards with it, the ShipSinking, Leak and Raided toasts on the member's client, and a member's board at the captain's berth). The two-client StudioTestService / Party Simulator probe stays Aiden's call.";
       - amend M5e: "[cycle 19] a crew member keeps his own berth and laid-up ship, so crews never free berths: Server.OpenSeaMaxShips 8 still seats 8 players. AiShipService's provoke (getShip(shooter)) targets a member's laid-up ship when he fires from a crew ship; decide whether the AI answers the crew ship";
       - amend M5f: "[cycle 19] crew stats come from split parts (valueBanked and voyagesBanked per paid part; chestsBanked and robberies the captain's), so a tier never counts one chest twice. After M5g: a captain hand-off when a captain leaves (today the crew rack goes with him, as a solo leave) and a crew offer to a party on arrival";
       - amend M5g: "[cycle 19] M5d1 forms crews only through Studio DevHooks, so a live open-sea server has no crew until M5d2 ships; L15 (crews) is written in M5d2 and runs only once M5d2 is staged";
       - amend Tooling: "luau-notes STUDIO RULES: no agent chunk names StudioTestService, ExecuteMultiplayerTestAsync, AddPlayers or PartyEmulatorService without Aiden's recorded OK (cycle 19)".
     - **decisions.md:**
       - the M5d1/M5d2 split;
       - CrewShipId as the one crew attribute, open-sea only, never read by the server (no ShipId player attribute);
       - no Teams or tags for crews;
       - the laid-up own ship and the join rule;
       - one commanded ship per player, with the closed verb set;
       - membersOf counts for StopWhenEmpty;
       - real members are persistent streaming players of a real captain's crew ship;
       - the split rule (writable divisor, remainder to the captain, move-back, stats by part, the own-value part a stat only);
       - Protected means every member; the shooter side stays the shooter's own Protected; ProtectedShot reads the shooter's own protection;
       - the grace belongs to the firing ship;
       - the crew-hop lock (both ways, keyed by UserId);
       - the interim member grab refusal;
       - a leave never moves an avatar (forceRelease);
       - CrewService.clear first in a leave;
       - Studio synthetic crewmates (keys -2001…, a ledger instead of a profile).
     - **waiting_on_aiden** (never remove an entry):
       - annotate #9: "(cycle 19: a crew member keeps his own berth and laid-up ship, so crews do not seat extra players; Max Players stays 8 with the open sea on)";
       - annotate #35: "(cycle 19: M5d1 adds no live step; L15 (crews) arrives with M5d2)";
       - merge roblox-publisher's WAITING ON AIDEN entry (the cycle-19 Path B publish).
     - **ROLLBACK line:** "git revert --no-edit <each cycle-19 commit, newest first, from `git log --format=%h --grep='^cycle 19' de693a6..HEAD`>. Never revert an Aiden-resolution or engine-defaults commit that landed in that range. de693a6 holds the cycle-18 STAGED v235 record and stays. In Studio (Edit):
       - delete ServerScriptService.Services.CrewRules and ServerScriptService.Services.CrewService;
       - re-sync Balance, Content, ShipRegistry, BoardingService, HelmService, CannonService, SeatStation, HullService, CargoService, BankService, StealRules, StealService, Main and HudController from the reverted mirror.

       No part, remote, tag, GuiObject or attribute was created in Edit. There is no data step: no schema change, and the crew splits wrote only existing v2 fields on Studio open-sea servers (Memory store). v235 is the stage's rollback target. Restoring a version in Version History also reverts the team's working place (HOLD FAST), so that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
>>>>>>> REPLACE

### P32 — Build Order: the M5 slice list
<<<<<<< FIND
  - **M5d** Crews.
  - **M5e** The open-sea world (outposts, isles, walls, water) and the load drill for gate #9.
=======
  - **M5d1** Crew core (cycle 19, dark on live servers): CrewService and CrewRules; shipFor and canCommand at the 23 serve sites; the captain-banks split; Protected for every member; the crew-hop lock; the HUD's commanded ship; crews formed by Studio DevHooks only (above).
  - **M5d2** Crew invites and crew steal (cycle 20): the remotes and CrewView, the anti-harassment set, and the crew steal layer (next_planned).
  - **M5e** The open-sea world (outposts, isles, walls, water) and the load drill for gate #9.
>>>>>>> REPLACE

### P33 — Part Budget: M5d1
<<<<<<< FIND
**M5c2 slice (cycle 18):**
=======
**M5d1 slice (cycle 19):**
- **Workspace in Edit:** 306 BaseParts, unchanged. The world-builder is not called.
- **ServerStorage:** unchanged.
- **Runtime:** a crew adds no part.
  - Each member's own ship stays at its berth, laid up, so the 8-ship peak row is unchanged.
  - A member's persistence on the crew ship streams a ship that already exists; it adds no part to the server.
  - Studio-only DevHooks rivals used as crew ships are the cycle-17 rivals: one at a time, in drills only.
- The 2,800 total holds, and the reserve stays at 208.

**M5c2 slice (cycle 18):**
>>>>>>> REPLACE

### P34 — PLAY-TEST WALKTHROUGH: cycle 19 order
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 18 (M5c2 Splash and chase).**
=======
## PLAY-TEST WALKTHROUGH
**Cycle 19 (M5d1 Crew core).** The quality gate runs in the order given by Build Order "M5d1 Crew core (cycle 19)":
- the Game Master's D0, C1 and C2 (Edit);
- sessions H (Harbor parity), CC (captain with synthetic members) and CM (member of a synthetic captain's crew);
- computer-player call H (the unseeded M1 + Fight regression, Harbor), call T (Treasure Part A, Harbor, with step 8's DropButton stow) and call CR ("Crew core walkthrough (M5d1, cycle 19)");
- mirror-gate PASS, with PlayerSchema byte-identical.

The cycle's goal and proof come from call CR. Within 2 s of its step 6:
- `Players.<name>` attribute `Doubloons` equals D0 + 275;
- `DH("CrewBankLast", "<name>")` reads `bank total=550 n=2 share=275 captain=-1001:275 members=<UserId>:275 skipped=none sum=550`.

A real two-account crew is L15 of "The M5g live script" (written in M5d2). It is never quality-gate evidence.

**Cycle 18 (M5c2 Splash and chase).**
>>>>>>> REPLACE

### P35 — The Crew core walkthrough
<<<<<<< FIND
### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
=======
### Crew core walkthrough (M5d1, cycle 19)
**Goal:** join a captain's crew (a Studio synthetic captain), sail on its ship, and earn a crew share of its bank.

**Proof** (Server). Within 2 s of step 6:
- `Players.<name>:GetAttribute("Doubloons")` equals D0 + 275 (PlayerData);
- `DH("CrewBankLast", "<name>")` reads `bank total=550 n=2 share=275 captain=-1001:275 members=<UserId>:275 skipped=none sum=550` (BankService).

**Setup** (by the Game Master, before the call):
- The helpers are installed.
- In Edit, `DevServerMode = "OpenSea"` and `DevSeedJson = GV`. No other Dev attribute is set.
- The round budget is 30 and the wall clock is 25 min. The computer-player starts and stops the session.
- Its first Client round after Game Started runs the Render snippet (RenderStepped > 0) and then the Toast log arm (the arm order). Step 1's Toast log arm is that round.
- It is given these Terms verbatim from Build Order "M5d1 Crew core (cycle 19)": the Crew read, the Crew HUD read, the apron moves, the rival stand points, the Crew hold (used only as the fallback when E does not trigger after two presses; report it), the Toast log arm and read with the cycle-19 indices, and the Render snippet.
- Its DevHooks calls are Respawn, SpawnRival, CrewJoinRival, CrewBank, CrewBankLast and Crew, each with the player name first.

**Controls:**
- character_navigation on decks and the pier;
- E for HelmPrompt and BankPrompt;
- W, S and R at the helm;
- Space to leave the helm;
- a left click on `LocalPlayer.PlayerGui.ShipHud.ReturnButton` (user_mouse_input).

**Hazards per zone:**
- `Workspace.Map.HarborCove`: the water around Berth 3. Swimming is expected, and there is no damage.
- `Workspace.Ships.Rival_1`: none. At notch 1 it sails about 80 studs north in step 8, through the open cove mouth.

**Steps:**
1. Spawn at `Workspace.Map.HarborCove.HarborSpawn`. In the first Client round, the Render snippet and the Toast log arm. Eight seconds after join:
   - the Crew read shows `mode=OpenSea live=true role=none`, and `DataState == "Ready"`;
   - record `Doubloons` as D0.
2. From HarborSpawn (not aboard), run `DH("Respawn", "<name>", 3)` → `Ship_<UserId> berth=3`. Move the apron away (Server). Run `DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`. Move the apron back.
3. Run `DH("CrewJoinRival", "<name>", -1001)` → `joined captain=-1001 ship=Rival_1 size=2`. Within 1 s:
   - the toasts contain 49;
   - the Crew HUD read shows `crewShipId=Rival_1`, `marker=Workspace.Ships.Rival_1.MastFlag`, `cargo=true/🧰 2/6 · 🟡 550` and `ownHelmPrompt=false`.
4. You are still at HarborSpawn, about 138 studs from Rival_1. In one Client round: the Render snippet and `ShipHud.ReturnButton.Visible == true`. Click `LocalPlayer.PlayerGui.ShipHud.ReturnButton`. Within 2 s, `AboardShipId == "Rival_1"`.
5. Navigate to the rival hatch stand point, rival-local (3, 8, -2), and hold E on `Rival_1.HoldHatch.BankPrompt` (the Crew hold is the fallback). The toasts contain 48 ("Your captain banks the crew's chests ⛵"), and Rival_1 still reads `CargoCount == 2`.
6. Run `DH("CrewBank", "<name>")` → the proof line. Within 1 s:
   - the toasts contain 46;
   - the proof reads hold;
   - `Rival_1.CargoCount == 0`.
7. Navigate to the rival helm stand point, rival-local (3, 11, 24), and press E on `Rival_1.HelmPedestal.HelmPrompt` (the Crew hold is the fallback). `AtHelm == true` and `Rival_1.Helmsman == UserId`.
8. Press R, wait 3 s, then press W once. `Rival_1.SailNotch == 1`. Eight seconds after W, `Rival_1.Speed >= 10`.
9. Press S, then R. Within 3 s `Rival_1.AnchorDown == true`. Press Space, and `AtHelm == false`.
10. Stop play (`start_stop_play`, `is_start: false`) and confirm Edit.

**Abort if** the build is broken, not the player:
- step 1 shows `mode=Harbor` or `live=false`;
- step 3 answers anything but `joined …`, after one apron re-check (report the reply);
- step 4 shows `ReturnButton.Visible == false` with RenderStepped > 0, or never boards after two clicks 20 s apart (the Return cooldown);
- step 7's HelmPrompt never seats after two holds;
- any console error names CrewService, BankService, BoardingService or HelmService.

### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
>>>>>>> REPLACE

### P36 — The M5g live script: L15 placeholder
<<<<<<< FIND
- **Result:** pass or fail per step, with the screenshots. Any FAIL reverts the switch in the next build (the M5g rule).
=======
- **L15 Crews (M5d2).** M5d2 writes this step: a real two-account crew (invite, decline and mute, block, accept, sail together, the split onto two DataStore profiles, a leave mid-voyage, and a crew across a voyage). It also proves what no solo drill can: a member 1,500 studs from the crew ship still sees ReturnButton and boards with it (streaming persistence); the ShipSinking, Leak and Raided toasts reach the member's client; and a member boards at the captain's berth. M5d1 adds no live step, because crews form only through Studio DevHooks. Record "not run (M5d2 not staged)" until then.
- **Result:** pass or fail per step, with the screenshots. Any FAIL reverts the switch in the next build (the M5g rule).
>>>>>>> REPLACE

### P37 — Risk Areas: cycle 19
<<<<<<< FIND
## Risk Areas
- **HIGH [cycle 18]: a splash, a push or new UI on a live Harbor server.**
=======
## Risk Areas
- **HIGH [cycle 19]: a refactored owner check behaves differently on a live Harbor server.**
  - Mitigations:
    - the site table and its mechanical diff;
    - CrewService's Harbor return before `_live`;
    - CrewRules makes canCommand the owner test whenever there is no crew or no open sea (C1 "noCrew" and "dark");
    - membersOf returns the frozen EMPTY;
    - the bank's solo block is byte-identical behind a nil plan.
  - Proof: session H (CrewProbe parity k/k, Return parity), computer-player calls H and T (with the DropButton stow), and the reviewer.
- **HIGH [cycle 19]: value created or lost in a crew bank.**
  - Mitigations:
    - CrewRules.bankShares (C1 is exhaustive to Bank.MaxPayout, and pins the own-value floor carry);
    - the captain writes first, and a refusal moves nothing;
    - no yield between writes;
    - a failed member write moves its part to the captain;
    - skipped members are excluded from the divisor;
    - the `sum` field of every ledger line.
  - Proof: CC2, CC3, CM5 and CM9, plus call CR.
- **MEDIUM [cycle 19]: a protected newbie sheltering a veteran crew, or a graced crew ship shooting.**
  - Mitigations:
    - Protected needs every member (an unwritable member counts as not Protected);
    - the shooter side stays the shooter's own Protected, so a Protected member never lands a hit from an unprotected crew ship;
    - a shot ends the firing ship's grace.
  - Proof: CC1, CC4b, CM8b and the reviewer. A kick to regain Protected (sticky loss) needs player-driven kicks, so it is M5d2's.
- **MEDIUM [cycle 19]: a member's carry with no answering hit.**
  - Mitigation: the interim `crew` refusal (no member grabs in M5d1), and `sameCrew` and `crewhop` in the grab. A member's non-stolen find may still go to his own deck after a leave. That is M5d2's C2 rule, and in M5d1 it is reachable in Studio only.
- **LOW [cycle 19]:**
  - a member sees StealPrompts on other ships that the server refuses (`crew`), Studio only until M5d2;
  - a member's HUD (CompassBar, gauges, HullGauge, CargoLabel, OwnShipMarker) follows the crew ship. Course gates (CourseService, keyed by owner) and GuideView stay on the owner's own ship and progress, which is harmless because crews are graduated only;
  - a member on a rival crew ship that sinks hears "Your ship will be back", but rivals never respawn (Studio only);
  - members are not boarded at a crew-ship sink respawn (they Return);
  - a member's crew ship is streaming-persistent for him (AddPersistentPlayer on join and respawn); every drill uses an Atomic Studio rival or a synthetic member, so this is proven by the reviewer and in L15 only;
  - the member side of `playersOf` (ShipSinking 13, Leak, Raided) and a member's berth and landing board (sites 4 and 5) have no solo drill: SinkOwn and HitOwn target your own ship only, and a Studio rival has no berth. They rest on the diff and C1, and on M5d2's L15. An optional Studio SinkOwn "rival" target is listed in the M5d2 row;
  - a member's shot on an AI ship provokes it toward his laid-up ship (AiShipService, unchanged); noted for M5e.
- **HIGH [cycle 18]: a splash, a push or new UI on a live Harbor server.**
>>>>>>> REPLACE

### P38 — Mobile Checklist and WAITING ON AIDEN: cycle 19
<<<<<<< FIND
## WAITING ON AIDEN
Cycle 18 (M5c2) raises no new entry:
=======
- [x] M5d1 (cycle 19):
  - No button or GUI is added. Every crew action in M5d1 is a Studio DevHooks op.
  - A member uses the existing touch paths on the crew ship: ActionButton, HelmPanel, CannonPanel, ReturnButton and DropButton.
  - Eight fixed toasts fit the Scale Toast (C2).
  - Workspace holds 306 parts in Edit, unchanged.

## WAITING ON AIDEN
Cycle 19 (M5d1) raises no new entry:
- Nothing is sold, priced, random-for-money or tradeable, and nothing is spent. A crew split moves earned doubloons only.
- No questionnaire change: there is no free text, no player-to-player channel (no remote in M5d1), and no avatar effect (#7 stands: a leave never moves an avatar).
- No two-client probe is needed. Every M5d1 rule is proven solo with Studio synthetic crewmates and rivals. The real two-account crew is M5g's L15 (written in M5d2).
- Staging uses the usual Path B publish, which roblox-publisher raises at step 8.

At step 8 the Game Master annotates #9 and #35 (Build Order M5d1, step 8). It never removes an entry.

Cycle 18 (M5c2) raises no new entry:
>>>>>>> REPLACE

### P39 — Sources: cycle 19
<<<<<<< FIND
Sources:
- Cycle 18 (TYPE B re-check and M5c2 facts, 2026-10-08):
=======
Sources:
- Cycle 19 (TYPE B re-check, 2026-10-09):
  - [Cargo Pirates (BETA)](https://www.roblox.com/games/2992586197) (re-found by a web search for "roblox pirate ship crew game sail together split treasure")
  - [Pirate Legends](https://www.roblox.com/games/8811261919) (the same search; its listing describes captain-assigned crew roles on one ship)
  - Survey reads: [Attributes (replication)](https://create.roblox.com/docs/en-us/scripting/attributes.md), [Players](https://create.roblox.com/docs/en-us/reference/engine/classes/Players.md), [Teams](https://create.roblox.com/docs/players/teams), [StudioTestService](https://create.roblox.com/docs/reference/engine/classes/StudioTestService), [Studio testing modes](https://create.roblox.com/docs/en-us/studio/testing-modes.md), [Text filtering](https://create.roblox.com/docs/en-us/ui/text-filtering.md)
- Cycle 18 (TYPE B re-check and M5c2 facts, 2026-10-08):
>>>>>>> REPLACE

### P40 — Files read: cycle 19
<<<<<<< FIND
Files read (cycle 18):
=======
Files read (cycle 19):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md: the header and notes, changelog 18, Originality, the Service tree, Scripts Detail (HelmService, CannonService, StealService, CrewService), Data Flow (rows, StealPrompt, pushes, Steal rules), Config (crew, Steal, Splash and Dev rows), Content Messages, Player Data, the UI Brief head, the Script Modifications head, Progression Arc, Build Order M5c (Terms) and M5c2 (Terms, steps 0-8, session H), Part Budget, PLAY-TEST WALKTHROUGH (the cycle-18 order, the Treasure walkthrough's Controls, Navigation and Part A, the Steal and Splash walkthroughs, the M5g live script), Risk Areas, Mobile Checklist, WAITING ON AIDEN and Sources.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\ (mirror 18b):
  - read whole: StealService, StealRules, BoardingService, HelmService, CannonService, BankService, Main;
  - read in part: ShipRegistry (header, state, release, setSpawnAttributes, goLive, init, listeners, spawnFor's persistence, getShip through devDespawnRival), SeatStation (release through clear), HullService (header, promptAllowed through applyHit), ProjectileService (impact), CargoService (header, types, state, stowSlot, placeOnDeath, onCarrierDown, onPickup, onStowPrompt, onDrop, onHeartbeat, bindShip, onShipDespawning head, rackItems through devGive head), PlayerData (update, get, canWrite, devHandoff, dev), MatchmakingService (graduatedOf, canVoyage tail, onVoyageRequest, onJoinRequest), MatchmakingRules (graduated), AiShipService (getShip callers), TutorialService (the treasure-step checks), ShipController (StopWhenEmpty, setNetworkOwnerCheck), Balance (header, World berth orders, Helm.ExitOffset, Boarding Return rows, Steal through Dev), Content (Messages tail, StealHints, the Content table), HudController (constants, refs, isAboardOwnShip, the NotOwnShip filter, CargoFormat, returnButtonWanted, promptAllowed, setOwnShip, onShipAdded, onShipRemoved, onPlayerAttribute, the tag wiring), and greps for AboardShipId, CrewShipId and the persistence calls.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json: next_planned, the M5 rows, buglist ids and waiting_on_aiden ids.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md.

Files read (cycle 18):
>>>>>>> REPLACE

### P41 — Scripts Detail: BoardingService countAboard
<<<<<<< FIND
- `countAboard(ship)`: the owner in M1, the crew from M5.
=======
- `countAboard(ship)`: the owner in M1; [cycle 19] the owner plus `CrewService.membersOf(ship)` (Script Modifications, "Cycle 19").
>>>>>>> REPLACE

### P42 — Scripts Detail: HelmService prompt check
<<<<<<< FIND
  1. the player owns the ship (crew from M5);
=======
  1. the player owns the ship; [cycle 19] `CrewService.canCommand(player, ship, Helm)`, which on an open-sea server also admits a member of the crew the ship carries (Script Modifications, "Cycle 19");
>>>>>>> REPLACE

### P43 — Scripts Detail: CannonPrompt check
<<<<<<< FIND
  3. the owner (crew [M5]);
=======
  3. the owner; [cycle 19] `CrewService.canCommand(player, ship, Cannon)`, which on an open-sea server also admits a member of the crew the ship carries (Script Modifications, "Cycle 19");
>>>>>>> REPLACE

=== DECISION SUMMARY ===

**Scope.** The slice is split. M5d1 Crew core is built in cycle 19. M5d2 Crew invites and crew steal is cycle 20, and its exact next_planned row is in Build Order M5d1, step 8.

Why it cannot be built and proven in one cycle:
- The remote-audit gate (R1, high) fails any handler that no client fires. So Crew_Invite, Crew_Respond and Crew_State must ship in the same build as a new client script (CrewView) and a ui-designer pass.
- On top of that come the anti-harassment set, the full crew steal layer (one answering ship for every carry, C1/C2, crew reclaim, splash and chase, the crew pair lock) and about 37 refactored sites.
- Every earlier steal slice needed its own cycle plus a fix round.

M5d1 keeps every safety invariant without remotes:
- crews form only through Studio DevHooks;
- members cannot grab (the interim `crew` refusal), so no crew carry exists to answer;
- Protected means every member, and the shooter side stays the shooter's own;
- the grace belongs to the firing ship;
- `sameCrew` and `crewhop` gate grabs.

**Live safety.**
- Every live server is a Harbor. There, CrewService.init returns before `_live`, and each refactored site reduces to the expression it replaces.
- The reviewer proves this with:
  - the per-site table and mechanical diff;
  - CrewService's single Harbor return;
  - the bank's byte-identical solo block;
  - pvpAllowed's byte-identical shooter side;
  - greps: CrewShipId written only in CrewService and read by no server code; persistence calls only in ShipRegistry.spawnFor and CrewService.setPersistent; no FireAllClients.
- Harbor play-tests regress it:
  - session H: CrewProbe parity k/k, every crew op `dark`, the HUD on Ship_<uid>, bank and despawn parity, and Return parity from 124 studs;
  - computer-player call H: board, helm, StopWhenEmpty, ladder, cannon;
  - computer-player call T: ashore, landing board, the DropButton auto-stow (sites 18 and 21), the StowPrompt, bank.
- Repair/Bail, placeOnDeath, the stolen-drop branch, the SeatStation re-claim and the Leak/Sinking toasts rest on the diff plus C1.

**ShipId.** No ShipId player attribute is added. It would replicate on every live server and collide with the ship model's own ShipId. `CrewShipId` is the one crew fact. It is written only on open-sea servers, so on a Harbor server (every live server) it never exists.

**Value and data.**
- n = 1 + the writable members. Each member gets total // n, and the captain gets the remainder.
- Skipped members get CrewShareMissed and no pay.
- The captain writes first, then the rack empties, then the members write. A failed member write moves its part to the captain in the same frame.
- There is no yield and no double credit, and C1's table is exhaustive.
- The own-value part is a stat only and is never compared with the doubloon part. Σ own parts equals ownPayout.
- PlayerSchema does not change. Crews live in server memory only.

**Verifier findings folded in:**
- 1 and 20: H6 now starts with the ship at Berth 3 (H5 ends with a Pier respawn), teleports to HarborSpawn about 124 studs away, and reads `ReturnButton.Visible` with the render gate in the click's round. CM3 and CR step 4 get the same precondition.
- 3 and 15: rival stand points are added (helm, hatch, both forward cannons) with a single-chunk Crew hold, used with no forced `Enabled` in CC2, CC4b, CM4, CM6, CM8, CM8b and as the fallback in CR.
- 4, 5 and 23: the wait before CM9's second CrewBank, the empty-table JSON encoding, and C1's exact count (204 with the two new rows).
- 6 and 22: step 0d expects 4 CrewShipId hits, matched by content.
- 8: the HUD risk line is corrected.
- 9: the AboardShipId readers and AiShipService's provoke are listed with their accepted M5d1 behaviour.
- 10: "no new remote" replaces "no Crew_* remotes". P41-P43 tag the three stale owner-rule lines.
- 11: real members are streaming-persistent on a real captain's crew ship (join, respawn, leave), with pcall. The proof is the reviewer and L15.
- 12: the shooter side stays `isPlayerProtected(shooter)`, and ProtectedShot reads `ownProtection`. Headroom drops to +71.
- 13: the `ownValue > amount` clause is dropped from creditPart, and C1 pins the floor carry.
- 16: call T's step 8 stows by DropButton.
- 17: CM7 uses a rival-local Seat read that tells placed from not placed.
- 18 (CM8b) and 19 (CC4c, CM9b): accepted.
- 21: the member-side gaps go to Risk Areas and L15.
- 24: CR's render gate and arm are its first round, and the Toast indices are extended.
- 25: the Crew census and a named grep target for the two-client names.
- 26: `increw` in CM1.

**Verifier findings rejected or changed:**
- **7 (clamp the captain's own part):** rejected in favour of 13. A clamp would break Σ own parts = ownPayout (valueBanked) for no benefit. Dropping the comparison keeps both doubloons and the stat exact.
- **18's CC4b as written (expect `pvp=allowed` from a Protected captain):** rejected, because finding 12 keeps the shooter side. CC4b now proves the opposite: `refused shooter` plus exactly one toast 45, while the crew-view badge reads not Protected.
- **2 and 14 (carry over the cycle-18 Census and Push read):** superseded. The Crew census (25) replaces the census checks, and the Seat read (17) replaces the Push read. Cycle 18's Census cannot see CrewShipId.
- **14 (the hatch stand point is "cycle 17's Term on Rival_<n>"):** rejected. Cycle 17's rival stand point (3, 8, -13) is the StealPoint spot, 7.2 studs from HoldHatch. The M4 hatch point (3, 8, -2) is used (finding 3).
- **15 (helm stand point (3, 11, 21) and a FORCE flag):** the M1 helm approach (3, 11, 24), about 4.5 studs from the pedestal, is used instead. FORCE is removed: every M5d1 hold must show the HUD filter's real state.
- **22 (exact script_grep line numbers 564/1413/1443/1738):** the architect cannot verify Studio's numbering from the files, so the expectation is 4 hits matched by content.
- **26 (`cargo` join row in play):** dropped as too heavy, because emptying a non-crew rack needs a full bank. C1 covers `cargo`.
- **21 (optional SinkOwn "rival" op):** not added in M5d1. It is listed as optional in the M5d2 row.

**Survey proposals rejected or deferred:**
- **The whole row in one cycle (surveys 2, 3, 4):** split, for the reasons above.
- **Crew_* remotes and the crew GUI in cycle 19:** moved to M5d2 because of R1, the ui-designer pass and the anti-harassment set.
- **A ShipId player attribute:** rejected (live safety, name collision).
- **Teams or player tags for crews:** rejected. They change every server's player list. The decision is recorded, and the playtester asserts zero Teams.
- **Despawning a member's own ship:** rejected. He keeps it laid up, so ShipRegistry and about 25 getShip callers stay unchanged.
- **A member's other owner verbs on his laid-up ship (survey 1):** rejected, so each player commands one ship.
- **shooterProtected = the firing ship's Protected (survey 1; it was in the draft):** rejected (verifier 12). A Protected member could land hits from an unprotected crew ship and keep his immunity afterwards. Survey 3's "shooter OR firing ship" reduces to the shooter's own rule under every-member Protected.
- **Skipped shares to the captain over an all-recipient divisor, and a voyage roster (survey 3):** rejected for M5d1. The writable-only divisor keeps the skipped part with the crew, and the roster belongs with player-driven kicks (M5d2).
- **Losing a failed member write with a warn (survey 3):** rejected in favour of the conserving move-back to the captain.
- **CrewController servingId (surveys 2, 4):** rejected. canVoyage stays owner-only, so CrewController is byte-identical.
- **Auto-leave at voyage handoff (a MatchmakingService change):** rejected. Membership ends at PlayerRemoving. A member who is handing off is unwritable (skipped) and not Protected, and MatchmakingService stays byte-identical.
- **CaptainOnly prompt attribute:** rejected. The server answers CaptainBanks instead, with no template or attribute change.
- **Extending getShipById to rivals:** rejected in favour of a Studio-only `devRivalShip`, so the live lookup is byte-identical.
- **Capping `_rivalCount`:** rejected. CrewAddSynth refuses a key that a rival or a Player holds.
- **Deferred to M5d2:** sticky Protected loss, the crew pair lock, the answering-ship rewrite, C1/C2, and crew reclaim, splash and chase. All of them need member grabs or player-driven kicks.
- **Boarding members at a crew-ship sink respawn:** deferred (LOW). Members use Return.
- **Deferring the member side if the cycle runs long (survey 1):** rejected. Session CM and call CR are core proof, because helm, cannon, Return and the share are the slice's member behaviour.
- **Invite and Protected toast rows (CrewInviteSent, CrewNoAnswer, CrewCantJoin, CrewFull, CrewUnprotected, CrewSafeWater):** deferred to M5d2, because nothing reads them in M5d1.
- **GuideView changes:** none (headroom +9; crews are graduated-only).

=== WAITING ON AIDEN ===
- None. Cycle 19 raises no new entry. At step 8 the Game Master annotates #9 and #35 and merges roblox-publisher's Path B publish entry.

PATCHES COMPLETE