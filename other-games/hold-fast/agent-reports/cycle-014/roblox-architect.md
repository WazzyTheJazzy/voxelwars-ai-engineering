=== CYCLE 14 PATCHES ===
Cycle: 14 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-014/roblox-architect.md
Architecture: gamemaster/architecture.md (12,689 lines, cycle 13) | Task: TYPE B "M5 Open Sea", first slice "M5a Open Sea foundations" | Genre: naval (Aiden's) | Kits: none (T-Interactive/kits/README.md: no kit fits) | Content label target: Minimal

### P1 — Header echo and task line
<<<<<<< FIND
Cycle: 13 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-013/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE C (C-HYBRID) "Post-Charts LOW batch" (cycle 13). This revision folds
=======
Cycle: 14 | Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-014/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", first slice "M5a Open Sea foundations" (cycle 14). M5 as specified is several cycles of work. This revision splits it into slices M5a to M5g and makes M5a build-ready against the as-built code: mirror 13b (72b5312, 38 scripts), staged as HOLD FAST v158, schema baseline v2 36631f4f719c5d56.

M5a is dark. Every live server stays a Harbor (`Balance.Server.OpenSeaEnabled = false`), and the open sea can be reached only in Studio, through the Edit-only attribute `ServerStorage.DevServerMode`. M5a adds:
- Pier2 and Pier3 with Berth5-8;
- the harbor's safe-water apron, `HarborCove.HarborSafeZone`;
- one berth order per server mode;
- the server mode, decided once at boot by the new pure module `MatchmakingRules` and cached by ShipRegistry for the server's life;
- the open-sea cannon zone;
- no practice ship on an open-sea server;
- course buoys that no longer collide.

The slice adds 85 parts (Workspace 221 → 306), 1 new script (39 in all) and 0 remotes (still 7). The schema does not change.

Friends routing is Aiden's hard requirement. It lands in the next slice, M5b. No public server runs the open sea before Aiden's live friends test passes on the Private stage (M5g).

Every decision is in the changelog, "Cycle 14 (M5a Open Sea foundations, TYPE B)", including each survey proposal that was accepted, deferred or rejected.

Cycle 13's revision ("Post-Charts LOW batch", C-HYBRID) folds
>>>>>>> REPLACE

### P2 — Changelog pointer
<<<<<<< FIND
Charts (cycle 12) and the Post-Charts LOW batch (cycle 13) are in the changelog.
=======
Charts (cycle 12), the Post-Charts LOW batch (cycle 13) and M5a Open Sea foundations (cycle 14) are in the changelog.
>>>>>>> REPLACE

### P3 — Task type
<<<<<<< FIND
Task type: C-HYBRID | Genre: naval
=======
Task type: B | Genre: naval
>>>>>>> REPLACE

### P4 — TYPE B carries no Feature line
<<<<<<< FIND
Feature: Post-Charts LOW batch (cycle 13)
HOOK: Your ship is your base
=======
HOOK: Your ship is your base
>>>>>>> REPLACE

### P5 — Originality source
<<<<<<< FIND
Originality source: carried from cycle 9. That check was online
=======
Originality source: online (cycle 14's TYPE B re-check: a web search and the Sea of Pirates game page, 2026-09-30); every other row is carried from cycle 9. That check was online
>>>>>>> REPLACE

### P6 — Originality note for cycle 14
<<<<<<< FIND
No web check was run in cycle 13.
=======
No web check was run in cycle 13. Cycle 14 (M5a) adds two mirrored piers in the cove and a dark server-mode switch. It changes no live loop, title, icon, keyword or zone layout. The re-check adds one row, Sea of Pirates, which differs from us in all three columns.
>>>>>>> REPLACE

### P7 — Part budget marker line
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 221 in Workspace (world-builder, cycle 12: TOTAL PART COUNT 221 / 250; state.json stats.total_parts 221). Cycle 13 adds 0 parts anywhere
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 221 in Workspace (world-builder, cycle 12: TOTAL PART COUNT 221 / 250; unchanged by cycle 13; state.json stats.total_parts 221). Cycle 14 (M5a) adds 85 in Workspace, for 306: HarborCove.Pier2 and Pier3 with Berth5-8 and LampPost5-8 (76), HarborCove.HarborSafeZone (1), and Shore.BeachUnderPier2/3 (2) plus ShoreStubWest1-3/East1-3 (6). It adds nothing in ServerStorage. The reserve drops from 246 to 210 (Part Budget). Cycle 13 adds 0 parts anywhere
>>>>>>> REPLACE

### P8 — Notes for the Game Master: cycle 14
<<<<<<< FIND
  - #38 and #39 were already fixed in cycle 12. The Game Master moves them to FIXED and cleans `next_planned` (step 8).
=======
  - #38 and #39 were already fixed in cycle 12. The Game Master moves them to FIXED and cleans `next_planned` (step 8).
- **Cycle 14 (M5a Open Sea foundations)** (Build Order, "M5a Open Sea foundations (cycle 14)"):
  - adds 85 Workspace parts (306 in all):
    - Pier2 and Pier3, with Berth5-8 and LampPost5-8, cloned from Pier1's box-checked pieces (no UnionAsync, no VoxelKit);
    - HarborSafeZone, BeachUnderPier2/3 and six shore stubs;
    - the shore steps get narrower, and 16 buoy parts stop colliding;
  - 39 scripts: MatchmakingRules is new and 7 scripts change. Still 7 remotes. No schema or Content change;
  - the Game Master runs:
    - D0 and the pure drills in Edit;
    - session H (Harbor) and session O (the open sea in Studio);
    - it sets and clears the new Edit-only attribute DevServerMode, together with DevSeedJson;
    - it arms the ball watcher (a Studio play-datamodel attribute, `ServerStorage.DrillBalls`) before any Fire it needs to count;
  - computer-player runs call H (the M1 + Fight regression) and call O (the open-sea walkthrough);
  - nothing changes for a live player: every live server stays a Harbor until M5g.
>>>>>>> REPLACE

### P9 — Changelog section for cycle 14
<<<<<<< FIND
## Originality Check
The figures come from the Roblox games API
=======
## Cycle 14 (M5a Open Sea foundations, TYPE B)
This is the first slice of M5 "Open Sea". Charts and the Post-Charts LOW batch are built, reviewed and staged: HOLD FAST v158, mirror 13b (38 scripts), PlayerSchema v2 baseline 36631f4f719c5d56. Aiden's "continue" started the next milestone in next_planned.

Four surveys were checked against this document, mirror 13b, luau-notes and the Roblox docs:
- the spec against the as-built code;
- multiplayer and testability;
- the steal economy and player safety;
- the world and the build.

Three verifiers then reviewed the draft. Their 20 findings are folded in, and the report's DECISION SUMMARY gives each one's disposition.

The architect has no Studio access. Studio facts below come from the surveys' read-only reads and are marked "(survey read)". A cycle-14 drill proves each one again before anything depends on it.

**Why M5 is sliced.** As specified, M5 cannot be built or proven in one cycle, for four reasons:
- **Teleports do not run in Studio.** The docs say: "TeleportService doesn't support playtesting in Roblox Studio. You must publish the game and test in the Roblox client." They also say a teleport "can still fail at the last moment without throwing an error and leave the user in the server" (TeleportInitFailed). So friends routing needs Studio fakes for its cycle proof, and a live test for its real proof.
- **No path reached OpenSea mode.** Main wrote `ServerMode` from `World.DefaultServerMode` (Main.server.luau:121), and Balance had no `Dev.StudioServerMode`.
- **The steal layer and crews need two players.** Our proof tools have one client: there is no Team Test on HOLD FAST and no second client.
- **The written design had two traps:**
  - "Save and release the lock before every teleport" left a player with no session when a teleport failed at the last moment.
  - The grab reused the pickup order, which overwrites `originUserId` (CargoService.luau:641) and so forgets the victim.

**The slices.** They are listed in the Progression Arc and Build Order, and become next_planned rows at M5a step 8.
1. **M5a foundations** (this cycle, dark):
   - the mode resolver;
   - Pier2 and Pier3 with Berth5-8;
   - the safe-water apron;
   - one berth order per mode;
   - the open-sea cannon zone;
   - no practice ship on an open-sea server;
   - non-colliding course buoys.
2. **M5b harbors and friends** (dark on live servers). Friends routing, with:
   - `MatchmakingRules.route`;
   - `MatchmakingService`, `TeleportPort` and `FriendsPort`, each with a Studio fake;
   - `HarborRegistry` (MemoryStore) behind a Memory adapter;
   - the lock-keeping teleport handoff;
   - derived graduation;
   - `Voyage_Request`, `Harbor_FriendHint` and `Harbor_Join`;
   - a VoyageBoard.
3. **M5c steal**, proven solo from both sides against Studio-only synthetic rivals.
4. **M5d crews.**
5. **M5e the open-sea world and load:** outposts, isles, the walls and water, and the load drill that answers gate #9.
6. **M5f depth and live-ops:** renown, tides and cannon types.
7. **M5g live enablement**, in this order:
   - a reviewed change turns the switch on in a build staged only to the Private stage;
   - Aiden runs the live multi-account test there;
   - live_publish can be asked only after that test passes.

**Friends routing (Aiden's hard requirement) and the live rule.**
- **Where it lands.** Friends routing lands in M5b, the next slice. The design is under Scripts Detail, "M5, open sea", and the M5b cycle writes it out against that section.
- **How M5b proves it in Studio:**
  - a pure decision-table drill of `MatchmakingRules.route`, covering: public, reserved and VIP servers; graduated and not; follow; party; a friend's harbor full or gone; and the Studio case;
  - fake-port drills: teleport success, TeleportInitFailed with retry, and final failure followed by an unfreeze;
  - handoff drills through SeedLock and PeekStore;
  - the Harbor walkthrough still reaching `Level completed: yes`.
- **How it is proven live (M5g).** Aiden runs a live multi-account test on the Private stage, in the M5g build with the switch on:
  - a party joins together;
  - a player joins a friend's harbor;
  - a graduated player visits;
  - an ungraduated player follows;
  - a teleport fails and the player recovers;
  - the lock hands off on `HoldFastPlayer_v1`.

  The M5b cycle writes the step-by-step script, and each step names the read that proves it. The Game Master files that script under waiting_on_aiden when M5b is staged. The live test is never quality-gate evidence.
- **The rule.** `Balance.Server.OpenSeaEnabled` is false in every build before M5g. M5g then runs in this order:
  1. A reviewed change sets the switch true in a build staged only to the Private stage: HOLD FAST, universe 10767863521, where only Aiden's accounts can join. roblox-publisher's pre-flight refuses a stage universe that is not Private.
  2. Aiden runs the live multi-account friends test there.
  3. Only a pass lets the live_publish ask go to Aiden. A fail reverts the switch in the next build.
  - Every reviewer greps the switch. It must be false before M5g, and true only in an M5g-or-later build staged to a Private universe.
  - Going public stays Aiden's live_publish gate. So no public player ever meets the open sea before friends routing is proven live.
  - M5b's routing, registry and teleport code is also dark on live servers while the switch is off (Scripts Detail, MatchmakingService).

**What M5a builds.**
1. **`MatchmakingRules.modeFor`**, a pure module. Main calls it once, at boot step 4. ShipRegistry caches the mode at init, and every service reads it from there for the server's life. A later write to the replicated attribute is put back with a warning.
   - A reserved server is a Harbor.
   - Any other live server is a Harbor while `Server.OpenSeaEnabled` is not exactly true.
   - Studio reads the Edit-only `ServerStorage.DevServerMode`, else `Dev.StudioServerMode` ("Harbor"). This follows the DevDataMode pattern.
   - `ReplicatedStorage.ServerModeReason` records why. DevHooks `Mode` reads both attributes.
2. **The world** (World Layout, "HarborCove and Shore additions [M5a, cycle 14]"):
   - Pier2 and Pier3, Berth5-8, LampPost5-8 and BeachUnderPier2/3, cloned and shifted ±80 in x from Pier1's box-checked pieces;
   - the shore steps narrowed to x ±(120..140), plus six 4-stud stubs at x ±(38..42);
   - `HarborCove.HarborSafeZone`, a separate apron (x ±260, z -160..400);
   - 16 course-buoy parts set to CanCollide false.
3. **One berth order per mode:** `World.HarborBerthOrder {1,2,3,4}` and `World.OpenSeaBerthOrder {1,2,5,6,7,8,3,4}`, with `BerthCount` 8. The harbor tutorial keeps Pier1 only. `World.BerthOrder` is removed.
4. **The open-sea cannon zone.**
   - CannonService's prompt and Fire test `inCannonZone`: SparringWaters in Harbor mode (unchanged), and outside every SafeZone in OpenSea mode.
   - ShipController writes the ship attribute `InSafeZone` in OpenSea mode only.
   - HudController's cannon filter follows it.
   - `ShipRegistry.inSafeZone` is the one test.
5. **No practice ship on an open-sea server** (AiShipService.init).
6. **`World.OpenSeaBounds` holds the HarborBounds values until M5e.** The as-built ±1800/-2800 bounds would pin ships on the existing walls at x ±800 and z -1100 (survey read: the water ends at those walls).
7. **DevHooks:**
   - `Mode` reads the mode and berth state; with an x and a z it reads the live `inSafeZone` at that point instead;
   - `Respawn` takes an optional berth index, honoured only when that berth is in the mode's order.

**What a Harbor player sees.**
- Every rule is unchanged.
- The visible differences are:
  - two empty piers (their berth prompts are OwnerOnly and nobody owns berths 5-8 in a harbor);
  - narrower shore steps, plus stubs beside Pier1's berths;
  - buoys a ship can sail through, so the old buoy pin is gone. This reverses cycle 4's "buoy pins stay by design", and call H proves the course.
- The staged build keeps M1-M4 and Charts working for a solo player.

**Counts.**
- 85 parts (Workspace 306); the reserve is 210 (Part Budget).
- 39 scripts: 1 new, 7 changed.
- 7 remotes.
- No schema, Content or store change. PlayerSchema, PlayerData and BankService are byte-identical.

**Survey proposals.**
- **Accepted into M5a:**
  - the Edit-only DevServerMode, read once at boot, with `Dev.StudioServerMode` as the fallback (surveys 1 and 2);
  - the dark switch `OpenSeaEnabled` (surveys 1 and 2). It lives under `Balance.Server`, beside `OpenSeaMaxShips`;
  - piers cloned rather than rebuilt; the shore steps at ±(120..140), not ±(118..140); the separate HarborSafeZone apron; course buoys CanCollide false; one berth order per mode; OpenSeaBounds held at HarborBounds until M5e (survey 4);
  - no practice ship in OpenSea (survey 1).
  - Added by the architect: the shore stubs, so a harbor swimmer still has a way out beside Pier1.
- **Accepted as design for later slices,** written now into Scripts Detail "M5, open sea", the Steal rules, Data Flow and Config:
  - route on join, never on a platform follow;
  - the server verifies a client's friend hint with `IsFriendsWithAsync`;
  - the harbor registry keyed per player in a harbor; `TeleportPort` and `FriendsPort` with Studio fakes;
  - the lock-keeping handoff in place of release-before-teleport;
  - the rack must be empty before a voyage;
  - graduation derived, never stored;
  - a VIP server never bounces a player (surveys 1 and 2);
  - the steal economy (survey 3):
    - value-conserving salvage;
    - the shield starts at the first grab;
    - the stolen-chest let-go rule;
    - a cargo-only splash with no avatar push;
    - personal Gift and Chart chests are never stealable;
    - the chest marker replaces the revenge marker, with no names in copy;
    - a sink keeps the rack;
    - ship-level Protected, decremented per open-sea bank;
    - the crew-hop lock;
    - a stow anchor reset at the grab;
    - steal keyed by a thief key, with Studio synthetic rivals;
  - the crew resolver `shipFor` and `canCommand` (survey 1);
  - `LandingId`-scoped outpost bank volumes and IsleId chest pools (survey 4).
- **Deferred:**
  - `ShipRegistry.releasePart` and the pure steal and combat rules → M5c. They land with their callers; M5a has no caller, so they would be dead code.
  - Bank payout rounding and the MaxPayout re-derivation → M5c/M5f, with the modifiers that need them.
  - HullService rule 2 (SafeZone) → M5c. No player ball can hit a player ship before M5c.
  - OpenSeaCamera → M5e.
  - The GhostFleet load drill → M5e.
  - The StudioTestService / Party Simulator multi-client probe → M5d, and only with Aiden's OK, because it changes a hard testing constraint.
- **Rejected:** listed in the report's DECISION SUMMARY, and recorded in decisions.md at step 8:
  - floating the rack on an open-sea sink;
  - avatar knockback;
  - reusing the pickup order for the grab;
  - releasing the lock before a teleport;
  - tagging the BankZone as the SafeZone;
  - a runtime `SetServerMode` DevHook;
  - routing as the first slice.

**Proof.**
- D0 and W1 (Edit reads).
- M1 and M2, the pure checks on clones.
- Sessions H and O (the Game Master's drills).
- Computer-player call H (the unseeded M1 + Fight regression, with `recoveries=0` expected on every gate steer) and call O (Open Sea foundations walkthrough).
- mirror-gate with no S0-S3, and PlayerSchema byte-identical.

## Originality Check
The figures come from the Roblox games API
>>>>>>> REPLACE

### P10 — Originality row
<<<<<<< FIND
| Sink a Ship (web search 2026-09-26) | Sink enemy ships, capture points, buy and upgrade ships | No capture points and no buying power. One template ship with cosmetic slots | No "Sink a". Our description never leads with sinking | No capture-point map |
=======
| Sink a Ship (web search 2026-09-26) | Sink enemy ships, capture points, buy and upgrade ships | No capture points and no buying power. One template ship with cosmetic slots | No "Sink a". Our description never leads with sinking | No capture-point map |
| Sea of Pirates (web search and game page 2026-09-30; no visit count shown; "early development") | Defeat skeletons for resources and treasure, sell loot at outposts, upgrade loot | No creatures and no selling. Chests are banked for doubloons, the ship is a permanent base, and only unbanked cargo can be taken, by other ships | No "Sea of", "Pirates" or skull flag. The title "Hold Fast" and the banked-cargo icon share nothing with it | A solo harbor and a buoy course first, then outposts with banks. Its outposts are shops |
>>>>>>> REPLACE

### P11 — Originality verdict
<<<<<<< FIND
The cycle-9 re-check of the cannon-combat games holds: M2's cannons are a learning drill against a practice ship, and the metadata keeps fight words out.
=======
The cycle-9 re-check of the cannon-combat games holds: M2's cannons are a learning drill against a practice ship, and the metadata keeps fight words out. The cycle-14 re-check adds Sea of Pirates, a PvE loot-and-sell game. It keeps the verdict: ours has no creatures and no shop loop, and its only loss is unbanked cargo.
>>>>>>> REPLACE

### P12 — Content Label: the dark open sea adds no damage path
<<<<<<< FIND
  - Before M5, a player's ball damages only the practice ship, and the practice ship's ball damages only the ship it is duelling.
  - "Overboard" means swimming, never dying.
=======
  - Before M5, a player's ball damages only the practice ship, and the practice ship's ball damages only the ship it is duelling.
  - [cycle 14, M5a] The open sea adds no damage path:
    - an open-sea server has no practice ship;
    - a player's ball still damages only an AI ship, so an open-sea shot hits only the map.
  - The splash is decided: cargo-only, with no avatar push (M5c; Data Flow, Crew_Splash).
  - "Overboard" means swimming, never dying.
>>>>>>> REPLACE

### P13 — Service tree: ShipRegistry
<<<<<<< FIND
releasePart [M5; specified in cycle 11]
=======
[cycle 14, M5a] the boot mode cached at init, the berth order by server mode, inSafeZone and devState; releasePart [M5c; specified in cycle 11]
>>>>>>> REPLACE

### P14 — Service tree: the M5 modules by slice
<<<<<<< FIND
    MatchmakingService      (ModuleScript) [M5]  server mode, reserved harbor, teleports
=======
    MatchmakingRules        (ModuleScript) [cycle 14, M5a]  pure: modeFor (the server mode, once at boot); [M5b] route (friends routing)
    MatchmakingService      (ModuleScript) [M5b]  routing on join, Voyage_Request, Harbor_FriendHint, Harbor_Join, the teleport handoff; dark on live servers until M5g
    TeleportPort            (ModuleScript) [M5b]  the only TeleportService caller; a recording Studio fake with failure injection
    FriendsPort             (ModuleScript) [M5b]  IsFriendsWithAsync, cached per pair; a Studio fake seeded from DevFriendsJson
    HarborRegistry          (ModuleScript) [M5b]  the MemoryStore harbor registry (the second store module), behind a Memory adapter in Studio
    StealRules              (ModuleScript) [M5c]  pure steal and combat rules
>>>>>>> REPLACE

### P15 — Service tree: the DevServerMode attribute
<<<<<<< FIND
DevStoreTag and [M4] DevDayOffset (an integer day shift for PlayerData.today) exist only while
=======
DevStoreTag, [M4] DevDayOffset (an integer day shift for PlayerData.today) and [cycle 14] DevServerMode ("Harbor" | "OpenSea"; Main reads it once at boot through MatchmakingRules) exist only while
>>>>>>> REPLACE

### P16 — Service tree: the M5b remotes
<<<<<<< FIND
    Voyage_Request          (RemoteEvent) [M5]
=======
    Voyage_Request          (RemoteEvent) [M5b]
    Harbor_FriendHint       (RemoteEvent) [M5b]
    Harbor_Join             (RemoteEvent) [M5b]
>>>>>>> REPLACE

### P17 — Service tree: ServerMode attribute
<<<<<<< FIND
  (attribute ServerMode: string = "Harbor" [M1])
=======
  (attributes ServerMode: string = "Harbor" [M1], fixed at boot from cycle 14 (Main, MatchmakingRules.modeFor; ShipRegistry caches it, and the attribute is its replica for clients); ServerModeReason: string [cycle 14])
>>>>>>> REPLACE

### P18 — Service tree: Shore additions
<<<<<<< FIND
seabed, beach, shore steps, cove arms, boulders, edge walls, ShoreCamera
=======
seabed, beach, shore steps, cove arms, boulders, edge walls, ShoreCamera; [cycle 14] BeachUnderPier2/3, ShoreStubWest1-3/East1-3
>>>>>>> REPLACE

### P19 — Service tree: HarborCove line
<<<<<<< FIND
[cycle 12] + ChartBoard (Model, Atomic: Board, Frame)
=======
[cycle 12] + ChartBoard (Model, Atomic: Board, Frame); [cycle 14, M5a] + Pier2, Pier3 (Folders), Berth5-8, LampPost5-8, HarborSafeZone
>>>>>>> REPLACE

### P20 — Scripts Detail: CannonPrompt zone check
<<<<<<< FIND
  5a. the ship's HullRoot is within `Sparring.RadiusStuds` (flat distance) of `Sparring.Center`. This is M2 only; M5's SafeZone rules replace it (cycle 9 delta);
=======
  5a. the cannon zone (`inCannonZone`):
     - in Harbor mode, the ship's HullRoot is within `Sparring.RadiusStuds` (flat distance) of `Sparring.Center` (cycle 9 delta);
     - [cycle 14, M5a] in OpenSea mode, the HullRoot is outside every SafeZone-tagged Part (`ShipRegistry.inSafeZone`). Fire checks the same zone;
>>>>>>> REPLACE

### P21 — Scripts Detail: HullService rule 2 moves to M5c
<<<<<<< FIND
  2. inside a SafeZone [M5] → false;
=======
  2. inside a SafeZone [M5c] → false. Cycle 14 keeps it a comment: no player ball can hit a player ship before M5c;
>>>>>>> REPLACE

### P22 — Scripts Detail: the M5 block, sliced
<<<<<<< FIND
M5, open sea:
- **MatchmakingService**:
  - A reserved server (`PrivateServerId ~= ""` and `PrivateServerOwnerId == 0`) is `Harbor`, and a public server is `OpenSea`. In Studio the mode comes from `Dev.StudioServerMode`.
  - Public server with a player who has not graduated: show the custom loading screen (ReplicatedFirst), then `ReserveServer` and `TeleportAsync` with a `TeleportOptions` whose `ReservedServerAccessCode` is the reserved code, into a solo harbor.
  - `Voyage_Request(1)` sends the crew to public servers. `Voyage_Request(2)` sends them to a reserved harbor, the same way.
  - Save and release the lock before every teleport.
- **CrewService**: crews up to `Crew.MaxSize`.
  - The captain owns the ship. Crew members do not spawn ships, and bank payouts are split evenly.
  - It sets the player attribute `CrewShipId`: the captain's ShipId, or your own for a captain or a solo player. HudController's prompt filter reads it.
- **StealService**: the Steal rules below.
  - `StealPrompt` sits on the victim ship's `RackBase` (a single Part) and never carries `OwnerOnly`.
  - The grab runs CargoService's pickup order, starting with `releasePart`.
  - CrewSplash is part of StealService: a carrier hit by a splash drops their cargo.
  - `endProtection(player)` is called on a grab or on a protected hit.
=======
M5, open sea. Sliced in cycle 14 into M5a-M5g (changelog, "Cycle 14"). An item marked "built" exists. Every other item is the design each later slice starts from, and that slice's cycle writes it out against the as-built code.
- **MatchmakingRules** [M5a, cycle 14, built] is pure. `modeFor(facts) -> (mode, reason)` (Script Modifications, "Cycle 14"). Main calls it once, at boot, and ShipRegistry caches the result.
  - A reserved server (`PrivateServerId ~= ""` and `PrivateServerOwnerId == 0`) is a Harbor.
  - A public or VIP server is OpenSea only while `Server.OpenSeaEnabled` is exactly true, which first happens in M5g's Private-stage build.
  - Studio reads the Edit-only `ServerStorage.DevServerMode`, else `Dev.StudioServerMode`.
  - `route(facts)` joins it in M5b.
- **MatchmakingService** [M5b]:
  - **Dark until M5g.** On a live server (`IsStudio()` false) while `Server.OpenSeaEnabled` is not exactly true:
    - Voyage_Request, Harbor_FriendHint and Harbor_Join refuse silently, right after the rate limit;
    - route-on-join returns Stay;
    - no TeleportPort, HarborRegistry or FriendsPort call is made.

    In Studio every path runs against the fakes. The reviewer greps that each handler checks this before any yielding call.
  - **Routing is decided at join, never on a platform follow.** A reserved harbor can be reached only by a teleport that carries its access code. `MatchmakingRules.route(facts)` returns one of `Stay`, `ReserveSolo`, `JoinHarbor(index)` or `ReserveParty(members)`. Its facts are plain values:
    - the mode, and whether the server is a VIP server;
    - derived graduation;
    - `Player.FollowUserId`;
    - the `Player.PartyId` members (`SocialService:GetPlayersByPartyId`);
    - verified friend harbors and their free berths (at most 4, `HarborBerthOrder`).
  - **Friends.** The client sends a hint list (`Harbor_FriendHint`) of up to 20 online friends from `GetFriendsOnlineAsync`, which only the LocalPlayer can call.
    - The server verifies each id through `FriendsPort` (`Player:IsFriendsWithAsync` in pcall, off the handler path, cached per pair) and reads `HarborRegistry`.
    - `Harbor_Join(index)` names an index into the server's verified list, never an id or a code.
  - **`HarborRegistry`** is a MemoryStore hash map, `HoldFastHarbors_v1`.
    - It holds one key, `u_<userId>`, per player currently in a reserved harbor, mapped to `{code, freeBerths, at}`. Every member of one harbor points at that harbor's code, so a friend of any member (host, party member or visitor) can find it.
    - Only the harbor server holding those players writes their keys. It refreshes them every 60 s with a 180 s expiry, and removes a member's key when that member leaves.
    - Studio uses a Memory adapter. The docs say "The data in MemoryStoreService is isolated between Studio and production" (Memory stores, Sources), so even a real Studio call could not touch the live registry.
    - It is the second store module. The reviewer and decisions.md record the exception, and a grep keeps HarborRegistry the only file that names MemoryStoreService.
  - **`TeleportPort`** is the only caller of TeleportService (`ReserveServerAsync`, then `TeleportAsync` with `ReservedServerAccessCode`), with bounded retries on `TeleportInitFailed`.
    - Under `RunService:IsStudio()` it never calls TeleportService. It records each request and can inject a failure through DevHooks.
  - **The lock is never released before a teleport.**
    - `PlayerData.beginHandoff` freezes writes (DataState "Saving") and makes one save that keeps the lock.
    - `endHandoff` unfreezes after a failed teleport.
    - PlayerRemoving releases as it does today. The destination's load takes the lock at its next `Data.LockPollSeconds` poll.
  - **Graduation is derived, never stored:** `tutorialComplete and fightComplete and stats.voyagesBanked >= Graduation.MinBankedVoyages`. The v2 `graduated` field stays unwritten.
  - **Voyages and VIP servers.**
    - A VIP server never bounces a player.
    - An ungraduated player on a public open-sea server is routed to a harbor: their own solo harbor, or a friend's.
    - A voyage needs an empty rack.
    - Any failure fails closed: the player stays where they are.
  - **Proof (M5b):**
    - a pure route decision-table drill;
    - fake-port drills;
    - handoff drills through SeedLock and PeekStore;
    - the Harbor regression.
    - The live proof belongs to M5g. M5b writes its step-by-step live script, with each step's proving read: `ServerMode`/`ServerModeReason` on the destination, the player's `DataState`, the PeekStore lock owner and save count, and the `Ui_Notify` shown after a failed teleport.
- **StealService** [M5c] applies the Steal rules below. It is keyed by a thief key: a Player, or, in Studio only, a synthetic negative id that only DevHooks can reach. The pure `StealRules` module holds the decisions. `ShipRegistry.releasePart` and `CargoService.grabFromRack` are built with it.
- **CrewService** [M5d]:
  - crews of up to `Crew.MaxSize`;
  - one resolver, `shipFor(player)`, and one predicate, `canCommand(player, ship, verb)`, replace the owner checks at every call site;
  - the captain banks, and the split follows BankService's rounding rule;
  - crews exist only in OpenSea and only for graduated players, so the tutorial guide never sees one;
  - it sets `CrewShipId`.
>>>>>>> REPLACE

### P23 — Data Flow: Cannon_Command zone rule
<<<<<<< FIND
Fire only while the ship's HullRoot is within `Sparring.RadiusStuds` (flat) of `Sparring.Center`, until M5's SafeZone rules replace it (no cannon fire over the berths where new players spawn); not in a SafeZone [M5].
=======
In Harbor mode, Fire only while the ship's HullRoot is within `Sparring.RadiusStuds` (flat) of `Sparring.Center` (no cannon fire over the berths where new players spawn); [cycle 14, M5a] in OpenSea mode, Fire only while the HullRoot is outside every SafeZone-tagged Part (`ShipRegistry.inSafeZone`, through `CannonService.inCannonZone`; the harbor apron covers every berth).
>>>>>>> REPLACE

### P24 — Data Flow: Voyage_Request and the M5b rows
<<<<<<< FIND
| Voyage_Request [M5] | RemoteEvent | client -> server | `destinationIndex` (1 OpenSea, 2 Harbor) | rate limit; integer in range; OpenSea requires `graduated`; caller is the captain or solo; not carrying; not Sinking; cooldown | save + unlock, then TeleportAsync of the crew (reserved code for Harbor) |
=======
| Voyage_Request [M5b] | RemoteEvent | client -> server | `destinationIndex` (into `Content.Voyages`: 1 OpenSea, 2 Harbor) | 1) rate limit 2) dark: on a live server (`IsStudio()` false) with `Server.OpenSeaEnabled` not exactly true, refuse silently 3) integer in range 4) character guard 5) OpenSea needs derived graduation 6) the caller is the captain or solo 7) not carrying, and the rack empty (`CargoCount == 0`, else `Ui_Notify(BankFirst)`) 8) own ship moored in the harbor, or no ship; not Sinking 9) `PlayerData.canWrite` 10) not already handing off. The M5b cycle writes the final row | `PlayerData.beginHandoff` (one lock-keeping save), then `TeleportPort.teleport` (with the reserved code for a Harbor). A failed teleport runs `endHandoff`. The lock is never released before a teleport (cycle 14 decision) |
| Harbor_FriendHint [M5b] | RemoteEvent | client -> server | up to 20 friend userIds, a hint from the client's `GetFriendsOnlineAsync` | 1) `RateLimiter.allow(player, "Harbor_FriendHint")` 2) dark check (as Voyage_Request 2) 3) a table of at most 20 whole positive numbers, none of them the caller 4) each id verified on the server through `FriendsPort` (`IsFriendsWithAsync` in pcall, off the handler path, cached per pair) and `HarborRegistry`. Silent on failure | the server's own verified friend-harbor list for this player, in index order. The client never learns a code |
| Harbor_Join [M5b] | RemoteEvent | client -> server | `friendIndex` (into the server's verified list) | 1) rate limit 2) dark check (as Voyage_Request 2) 3) integer in range 4) the entry is still verified and fresh 5) that harbor has a free berth (at most 4) 6) Voyage_Request's checks 4-10 | the handoff, then `TeleportPort.teleport` with that harbor's code. A full or gone harbor answers `Ui_Notify(FriendHarborGone)` |
>>>>>>> REPLACE

### P25 — Data Flow: Crew_Splash is cargo-only
<<<<<<< FIND
| Crew_Splash [M5] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea and not in a SafeZone; character guard passes; the server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing | knockback at `Splash.KnockbackSpeed` (no damage); if carrying, the item drops |
=======
| Crew_Splash [M5c] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea; character guard passes; caller and target outside every SafeZone. The server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing that carries a chest stolen from the caller's crew ship, is not in the caller's crew, and is past `Splash.TargetImmunitySeconds` | the chest pops out under the let-go rule (Steal rules), and a client-only water burst plays. No avatar push and no damage (cycle 14 decision; any knockback would be Aiden's questionnaire gate) |
>>>>>>> REPLACE

### P26 — Server -> client pushes: cycle 14 attributes
<<<<<<< FIND
  - later: `CrewShipId`, `RevengeTargetShipId`/`RevengeUntil` and `ShieldUntil` [M5].
=======
  - Cycle 14 (M5a):
    - the ReplicatedStorage attributes `ServerMode` (fixed at boot; a replica of ShipRegistry's cached mode) and `ServerModeReason` (Main);
    - the ship attribute `InSafeZone` (ShipController). It is written on player ships in OpenSea mode only, at `Ship.AttributeHz`, and never in Harbor mode.
  - later: `CrewShipId` [M5d]; `ChaseChestUid` / `ChaseUntil` and `ShieldUntil` [M5c]. From cycle 14 the revenge marker becomes a chest marker, and every timer attribute uses `workspace:GetServerTimeNow()`.
>>>>>>> REPLACE

### P27 — Steal rules: cycle 14 decisions
<<<<<<< FIND
**Steal rules [M5]** (StealService, all server-side):
- **Where:** OpenSea mode only.
  - The target's HullRoot and the thief are both outside every `SafeZone`.
  - The target is not Protected and is past `ShieldUntil`.
  - The thief is not in the victim's crew.
- **Protection:** a player's first `NewPlayer.ProtectedVoyages` open-sea voyages are Protected (`stats.protectedVoyagesLeft`). No one can grab from or damage a Protected ship.
  - Grabbing cargo ends protection at once.
  - So does a Protected player's cannonball hitting another player's ship. ProjectileService resolves this when the ball lands, because the target is unknown at Fire. The hit deals no damage. Hits on AI ships are normal.
- **Grab:** a `StealPrompt` hold on the victim's `RackBase` (`Steal.GrabHoldSeconds`) moves the top CargoItem from the victim's `_shipCargo` to `_carried[thief]`. It is the same object, still with one holder, and the visual follows the pickup order.
  - The victim's crew gets `Ui_Notify(Raided)`.
  - For them, the thief's ship becomes `RevengeTargetShipId` for `Steal.RevengeMarkerSeconds`.
- **Drop:** a splash or a cannon hit on the carrier's ship makes the item float.
- **Stow by a different crew:** the item is marked `stolen`.
  - If the origin owner is still in the server, they get a salvage bank write of `floor(value * Steal.SalvageShare)`. It is additive and goes to their own profile.
  - Their shield starts: `ShieldUntil = now + Steal.ShieldSeconds`.
- **Low-renown victim:** if the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's, the payout is multiplied by `Steal.LowTargetPayoutFactor`.
=======
**Steal rules [M5c]** (StealService with the pure StealRules, all server-side). Cycle 14 folds in the steal survey's decisions. The M5c cycle writes the remote and prompt rows.
- **Where:** OpenSea mode only.
  - Neither the target's HullRoot nor the thief stands inside a SafeZone grown by `Steal.SafeZoneMarginStuds`.
  - The target is not Protected, is past `ShieldUntil`, is not Sinking and is not mid-bank.
  - The thief is not in the victim's crew, and did not leave it within `Crew.LeaveGrabLockSeconds`.
- **Protection:** a ship is Protected while its captain and every crew member have `stats.protectedVoyagesLeft > 0`.
  - A protected voyage ends at each open-sea bank, inside BankService's credit mutator.
  - Only a grab ends protection early.
  - A Protected shooter's hit on a player ship does nothing, and protection stays. AI ships take hits normally.
- **Grab:** a `StealPrompt` hold (`Steal.GrabHoldSeconds`) on the victim's `RackBase`.
  - The thief must be aboard the victim's deck (the server's aboard test on that ship), with a clear server raycast to RackBase.
  - `CargoService.grabFromRack(thiefKey, victimShip)` moves the top non-personal item. It never reuses the pickup order.
    - The item records `stolenFromUserId`, `stolenFromShipId` and `payoutFactor` (stamped at the grab), and it still has one holder: the thief.
    - It keeps `originUserId` as the victim's, because the victim-only float and `CargoService.clear`'s floating sweep both key on it (CargoService.luau:329, :1012).
  - Its stow anchor `pickupPos` resets to the victim HullRoot's flat position. Ships move only on the server, so the anti-teleport rule holds.
  - The shield starts at the first successful grab: `ShieldUntil = workspace:GetServerTimeNow() + Steal.ShieldSeconds`. So a ship loses at most one chest per shield.
  - The victim's crew gets `Ui_Notify(Raided)`, with no player name. A gold chest marker shows over the carried chest for them while it is carried (`ChaseChestUid`, `ChaseUntil`). There is no marker on the thief's ship.
- **Let go:** a splash, a cannon hit on the carrier's ship, the thief's death or reset, or the thief leaving.
  - The chest goes back to the victim's rack if the victim is in the server with a ship and a free slot (`Ui_Notify(ChestBack)`).
  - Otherwise it floats, for the victim only.
  - Main's leave runs `StealService.letGo(player)` before `CargoService.clear`, so a leaving thief's stolen chest returns or floats and is never destroyed with the thief's own cargo.
  - A leaving victim's clear never touches a chest another player carries.
- **Sink:** a sink keeps the rack in every mode (the M4 hold and restore). Floating a sunk rack is a later, separately reviewed decision (`Steal.SinkFloatsCargo`, false).
- **Stow and bank by a different crew:** the item is `stolen`. Value is conserved:
  - the thief's bank pays `floor(value × (1 − Steal.SalvageShare) × payoutFactor)`. It credits doubloons and `stats.robberies` only, and adds nothing to voyagesBanked, valueBanked, chestsBanked, daily claims, charts or the protected-voyage count;
  - the victim, if in the server and writable, gets salvage of `floor(value × Steal.SalvageShare)` through `BankService.salvage`, which writes only doubloons and `stats.timesRobbed`;
  - salvage and robberies never feed a reward, a tier or a board.
- **Low-renown victim:** `payoutFactor` is `Steal.LowTargetPayoutFactor` when, at the grab, the victim's renown tier is `Steal.LevelGapThreshold` or more below the thief's. M5f re-tunes the gap.
- **Solo proof (M5c), both sides.** Studio-only DevHooks:
  - `SpawnRival(tier)`: a synthetic rival ship with an owner key below 0, a rack of 2 non-personal chests, and a renown tier for payoutFactor;
  - `RaidMe`: a synthetic thief grabs your top chest;
  - `RivalLetGo`;
  - `RivalBank`: the synthetic thief stows and banks what it carries;
  - `RivalCarrier`: a Studio-only R15 dummy character that carries the stolen chest, so a real splash can target it. The M5c cycle states how the splash search admits the dummy, in Studio only.

  A synthetic victim counts as "not in the server": no salvage and no rack return, so the chest floats.
  - **Thief side** (you rob SpawnRival):
    - you carry (`Carrying` true);
    - the rival ship's `ShieldUntil` is later than now;
    - you stow and bank, and PeekStore shows doubloons + `floor(value × (1 − SalvageShare) × payoutFactor)` and `stats.robberies` + 1.
  - **Victim side** (RaidMe):
    - `Ui_Notify` Raided, `ChaseChestUid`/`ChaseUntil` on you, and your ship's `ShieldUntil` set;
    - then either RivalLetGo gives ChestBack, restores your `CargoCount` and puts the chest back on the rack;
    - or RivalBank makes PeekStore show your doubloons + `floor(value × SalvageShare)` and `stats.timesRobbed` + 1;
    - a splash on RivalCarrier pops the chest out.
  - A real two-client run is Aiden's live gate and never quality-gate evidence.
>>>>>>> REPLACE

### P28 — Steal rules: personal chests
<<<<<<< FIND
- **Never stealable:** ships, slots, cosmetics, Robux items, doubloons and progression. None of them are cargo.
=======
- **Never stealable:**
  - ships, slots, cosmetics, Robux items, doubloons and progression, none of which are cargo;
  - personal chests. The Gift and Chart chests are marked `personal` at placeOnRack, because a claimed daily reward must never be lost.
>>>>>>> REPLACE

### P29 — Config: DefaultServerMode
<<<<<<< FIND
| World.DefaultServerMode [M1] | string | "Harbor" | Main | M1 is always the harbor |
=======
| World.DefaultServerMode [M1] | string | "Harbor" | ShipRegistry.serverMode (fallback only) | from cycle 14 Main writes ServerMode from MatchmakingRules.modeFor, and ShipRegistry caches it at init; this row is read only while the attribute is missing |
>>>>>>> REPLACE

### P30 — Config: BerthCount and the berth orders
<<<<<<< FIND
| World.BerthCount [M1] | number | 4 | ShipRegistry | Berth-tagged Parts expected in the map; M5 sets 8 (Pier2 Berth5-6, Pier3 Berth7-8) |
| World.BerthOrder [M1] | {number} | {1, 2, 3, 4} ({1, 2, 5, 6, 7, 8, 3, 4} from M5) | ShipRegistry | Berth3/4 sit in Berth1/2's lanes, so they fill last; up to 6 ships share no lane |
=======
| World.BerthCount [M1] | number | 8 (4 before cycle 14) | ShipRegistry, Main (DevHooks Respawn) | Berth-tagged Parts expected in the map: Pier1 Berth1-4, Pier2 Berth5-6, Pier3 Berth7-8 (cycle 14, M5a) |
| World.HarborBerthOrder [cycle 14, M5a] | {number} | {1, 2, 3, 4} | ShipRegistry | a harbor uses Pier1 only (the lane exit and the guide trail know only Pier1); Berth3/4 sit in Berth1/2's lanes, so they fill last. It replaces World.BerthOrder |
| World.OpenSeaBerthOrder [cycle 14, M5a] | {number} | {1, 2, 5, 6, 7, 8, 3, 4} | ShipRegistry | up to 6 ships share no lane; open-sea players have graduated, so no tutorial cue needs Pier2/3 |
>>>>>>> REPLACE

### P31 — Config: Ai.MaxShips
<<<<<<< FIND
| Ai.MaxShips [M2] | number | 1 (2 from M5) | AiShipService, ShipRegistry | part budget: 2 x 180 at peak; Convoy Day never exceeds it |
=======
| Ai.MaxShips [M2] | number | 1 (M5f decides a second, for Convoy Day) | AiShipService, ShipRegistry | part budget: 2 x 180 at peak; Convoy Day never exceeds it. From cycle 14 an open-sea server spawns no practice ship |
>>>>>>> REPLACE

### P32 — Config: M5 remote cooldowns
<<<<<<< FIND
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
=======
| RemoteCooldowns.Voyage_Request / Crew_Invite / Crew_Respond / Crew_Splash [M5] | number | 2 / 1 / 0.5 / 0.3 | RateLimiter | |
| RemoteCooldowns.Harbor_FriendHint / Harbor_Join [M5b] | number | 10 / 2 | RateLimiter (MatchmakingService) | one hint per 10 s (the client sends one at join and on a friends-list change); one join tap per 2 s; the yielding work runs off the handler path |
| RemoteCooldowns.StealPrompt [M5c] | number | 1.6 | RateLimiter (StealService) | 0.8 × Steal.GrabHoldSeconds, as for the M2 and M4 holds |
>>>>>>> REPLACE

### P33 — Config: the M5 rows by slice
<<<<<<< FIND
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds / RevengeMarkerSeconds [M5] | number | 2 / 0.25 / 300 / 180 | StealService | rage budget softeners |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little |
| Splash.Range / ConeDeg / CooldownSeconds / KnockbackSpeed [M5] | number | 10 / 60 / 4 / 20 | StealService | non-damaging "hit" |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService, ProjectileService | the first 3 open-sea voyages are safe; attacking or stealing ends protection |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingService | tutorial plus one solo bank |
| Server.OpenSeaMaxShips [M5] | number | 8 | ShipRegistry | 8 berths (Berth1-8 on Pier1-3); 8 x 180 plus Ai.MaxShips 2 x 180 fit the 2800 budget with the accepted floor unions |
| Dev.StudioServerMode [M5] | string | "Harbor" | MatchmakingService | Studio has no reserved servers |
| World.OpenSeaBounds [M5] | table | {MinX=-1800, MaxX=1800, MinZ=-2800, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} | ShipController | public map; 200 studs inside the M5 edge walls on the west, east and north, and 240 on the south beyond the arms (the HarborBounds cap) |
=======
| Steal.GrabHoldSeconds / SalvageShare / ShieldSeconds [M5c] | number | 2 / 0.25 / 300 | StealService, BankService | rage-budget softeners. Value is conserved: the thief banks value × (1 − SalvageShare) and the victim's salvage is value × SalvageShare. The shield starts at the first grab (cycle 14 decisions). RevengeMarkerSeconds is dropped: the chest marker lasts while the stolen chest is carried |
| Steal.SafeZoneMarginStuds / MaxChestsPerRaid / SinkFloatsCargo [M5c] | number / number / boolean | 40 / 1 / false | StealService, CargoService | a SafeZone grows by half a ship length for grab, splash and damage; one chest per shield; a sink keeps the rack (cycle 14) |
| Crew.LeaveGrabLockSeconds [M5d] | number | 180 | StealService, CrewService | no grab between a crew and a player who left it this recently (crew hopping) |
| Steal.LevelGapThreshold / LowTargetPayoutFactor [M5] | number | 2 / 0.25 | StealService, BankService | robbing newer players pays little. The factor is stamped at the grab; M5f re-tunes the gap |
| Splash.Range / ConeDeg / CooldownSeconds / TargetImmunitySeconds [M5c] | number | 10 / 60 / 4 / 4 | StealService | cargo-only: a carrier of a chest stolen from your crew ship lets it go. There is no avatar push (cycle 14 decision; KnockbackSpeed is dropped) |
| NewPlayer.ProtectedVoyages [M5] | number | 3 | StealService, BankService | the first 3 open-sea banks are Protected voyages (the count drops inside BankService's credit mutator; M5c). Only a grab ends protection early. A Protected shooter's hit on a player ship does nothing. It must equal PlayerSchema.DEFAULTS.stats.protectedVoyagesLeft (an M5c boot assert) |
| Graduation.MinBankedVoyages [M5] | number | 1 | MatchmakingRules (M5b) | graduation is derived, never stored: tutorialComplete and fightComplete and stats.voyagesBanked >= this (cycle 14 decision). The v2 `graduated` field stays unwritten |
| Server.OpenSeaMaxShips [M5] | number | 8 | ShipRegistry | 8 berths (Berth1-8 on Pier1-3); 8 x 180 plus Ai.MaxShips 2 x 180 fit the 2800 budget with the accepted floor unions |
| Server.OpenSeaEnabled [cycle 14, M5a] | boolean | false | Main (MatchmakingRules.modeFor); from M5b also MatchmakingService's dark check | false in every build before M5g. M5g runs in order: a reviewed change sets it true in a build staged only to the Private stage; Aiden runs the live multi-account friends test there; live_publish only after a pass (a fail reverts it). Every reviewer greps it |
| Dev.StudioServerMode [cycle 14, M5a] | string | "Harbor" | Main (MatchmakingRules.modeFor) | Studio only, used when ServerStorage has no DevServerMode attribute (the DevDataMode pattern); live servers never read it |
| World.OpenSeaBounds [M5] | table | {MinX=-560, MaxX=560, MinZ=-900, MaxZ=360, ArmSpanX=260, OutsideArmsMaxZ=160} (the HarborBounds values, cycle 14) | ShipController | the water and walls still end at x ±800 and z -1100 (survey read), so open-sea bounds stay the harbor's until M5e. M5e restores {±1800, -2800}, 200 studs inside the new walls, with a boot assert |
>>>>>>> REPLACE

### P34 — Player Data: cycle 14
<<<<<<< FIND
  **Cycle 12 (Charts): PlayerSchema does not change, and I am sure.**
=======
  **Cycle 14 (M5a): PlayerSchema does not change, and I am sure.**
  - M5a adds no saved field and no writer: no script in this slice makes a new `PlayerData.update` call.
    - PlayerSchema.luau, PlayerData.luau and BankService.luau stay byte-identical; the reviewer diffs them against 72b5312.
    - `ServerMode`, `ServerModeReason` and `InSafeZone` are session attributes.
  - M5 as a whole needs no v3. v2 already holds `graduated`, `stats.protectedVoyagesLeft`, `timesRobbed`, `robberies`, `ownedWeapons.Standard` and `loadout.cannonType`.
    - Graduation is derived and never written (M5b), so `graduated` stays false in every profile and nothing reads it.
  - Later writers join the allowlist in their own slice, and that slice's reviewer greps them. In M5c:
    - `BankService.salvage` (doubloons and `stats.timesRobbed`);
    - the thief's bank (doubloons and `stats.robberies` only);
    - the protected-voyage decrement inside BankService's credit mutator.
    - Then `economyChanged` gains `stats.protectedVoyagesLeft`, in PlayerData.luau and never in PlayerSchema.luau.
  - M5b's `beginHandoff`/`endHandoff` change PlayerData.luau only.
  - Proof:
    - `git diff --stat 72b5312 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing;
    - mirror-gate reports no S0-S3.

  **Cycle 12 (Charts): PlayerSchema does not change, and I am sure.**
>>>>>>> REPLACE

### P35 — Monetization: private servers
<<<<<<< FIND
| Private server (friends' open sea) | Roblox private servers | engine; MatchmakingService treats `PrivateServerOwnerId ~= 0` as OpenSea | R$ TBD | none |
=======
| Private server (friends' open sea) | Roblox private servers | engine; `MatchmakingRules.modeFor` makes a VIP server (`PrivateServerOwnerId ~= 0`) OpenSea only while `Server.OpenSeaEnabled`, else Harbor. From M5b it never bounces a player. Enabling private servers is part of pricing gate #8 | R$ TBD | none |
>>>>>>> REPLACE

### P36 — Explicit collision: course buoys
<<<<<<< FIND
  - [M2] `SparringBuoy` Float and Lamp: CanCollide false and CanQuery false, so no ship pins on it.
=======
  - [M2] `SparringBuoy` Float and Lamp: CanCollide false and CanQuery false, so no ship pins on it.
  - [cycle 14, M5a] BuoyCourse `BuoyLeft`/`BuoyRight` Float and Lamp: CanCollide false, CanQuery true (raycasts still see them). No ship pins on a course buoy, and the Berth5, Berth7 and Berth8 lanes cross Gate1, Gate2 and FinishGate buoys.
>>>>>>> REPLACE

### P37 — Shore part count
<<<<<<< FIND
- **Part count:** 30. **Voxel assets:** Boulder. **Assets:** none.
=======
- **Part count:** 30 (38 from cycle 14: + BeachUnderPier2/3 and ShoreStubWest1..3 / ShoreStubEast1..3). **Voxel assets:** Boulder. **Assets:** none.
>>>>>>> REPLACE

### P38 — Shore swimmer exits
<<<<<<< FIND
  - Swimmers leave the water by ShoreStepWest1..3 and ShoreStepEast1..3 (1-stud risers).
=======
  - Swimmers leave the water by ShoreStepWest1..3 and ShoreStepEast1..3 (1-stud risers).
    - From cycle 14 the steps span x ±(120..140), and ShoreStubWest1..3 / ShoreStubEast1..3 (x ±(38..42)) give a way out beside Pier1's berths.
    - Anywhere else, a swimmer climbs their own ship's ladder or uses the ReturnButton.
>>>>>>> REPLACE

### P39 — Shore key objects: steps, stubs, BeachUnderPier2/3
<<<<<<< FIND
  | ShoreStepWest1 / East1 | (100,51,4) | (∓90,-22.5,242) | 3 | x ±(40..140), z 240..244 |
  | ShoreStepWest2 / East2 | (100,50,4) | (∓90,-23,238) | 2 | z 236..240 |
  | ShoreStepWest3 / East3 | (100,49,4) | (∓90,-23.5,234) | 1 | z 232..236 |
=======
  | ShoreStepWest1 / East1 | (20,51,4) | (∓130,-22.5,242) | 3 | x ±(120..140), z 240..244 (cycle 14; before: (100,51,4) at (∓90,-22.5,242), x ±(40..140)) |
  | ShoreStepWest2 / East2 | (20,50,4) | (∓130,-23,238) | 2 | z 236..240 (cycle 14; before: 100 wide at ∓90) |
  | ShoreStepWest3 / East3 | (20,49,4) | (∓130,-23.5,234) | 1 | z 232..236 (cycle 14; before: 100 wide at ∓90) |
  | ShoreStubWest1 / East1 [cycle 14] | (4,51,4) | (∓40,-22.5,242) | 3 | x ±(38..42), z 240..244; the steps' colour and material; 1 stud clear of the Berth1/2 lanes (to |x| 37) and the Berth5/7 lanes (from |x| 43) |
  | ShoreStubWest2 / East2 [cycle 14] | (4,50,4) | (∓40,-23,238) | 2 | z 236..240 |
  | ShoreStubWest3 / East3 [cycle 14] | (4,49,4) | (∓40,-23.5,234) | 1 | z 232..236 |
  | BeachUnderPier2 / BeachUnderPier3 [cycle 14] | (24,51,6) | (±80,-22.5,244) | 3 | clones of BeachUnderPier (HarborCove and Shore additions [M5a]) |
>>>>>>> REPLACE

### P40 — Shore clearances
<<<<<<< FIND
  - M5 shrinks the shore steps to x ±(118..140), which clears the M5 lanes at |x| 43..67 and 93..117.
=======
  - [cycle 14, M5a] The shore steps shrink to x ±(120..140), 3 studs clear of the Berth6/Berth8 lanes (to |x| 117). The stubs at x ±(38..42) sit in the 6-stud gap between the Berth1/2 lanes and the Berth5/7 lanes, 1 stud clear of each.
>>>>>>> REPLACE

### P41 — Shore life line
<<<<<<< FIND
Reactive, a swimmer can climb the shore steps anywhere along their 100-stud fronts.
=======
Reactive, a swimmer can climb the shore steps anywhere along their 20-stud fronts (100 before cycle 14), or the 4-stud stubs beside Pier1's berths.
>>>>>>> REPLACE

### P42 — HarborCove lighting
<<<<<<< FIND
  - 4 PointLights named `LampLight` (Range 20, Brightness 1.5, #FFD27A), one in each `LampPost<N>.Lamp` Part, at (-11,10,238), (11,10,238), (-11,10,124) and (11,10,124).
=======
  - 4 PointLights named `LampLight` (Range 20, Brightness 1.5, #FFD27A), one in each `LampPost<N>.Lamp` Part, at (-11,10,238), (11,10,238), (-11,10,124) and (11,10,124). [cycle 14] LampPost5-8 add 4 more, cloned with their posts, at (69,10,238), (91,10,238), (-69,10,238) and (-91,10,238).
>>>>>>> REPLACE

### P43 — HarborCove part count
<<<<<<< FIND
- **Part count:** 99 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, HarborSpawn 1, HarborCamera 1). The additions in the Part Budget row come on top: FigureheadDisplay 5 [M3], BankZone 1 [M4] and [cycle 12] ChartBoard 2.
=======
- **Part count:** 99 (pier 36, berths 28, lamps 12, hut 8, lighthouse 5, decor 8, HarborSpawn 1, HarborCamera 1). The additions in the Part Budget row come on top:
  - FigureheadDisplay 5 [M3];
  - BankZone 1 [M4];
  - [cycle 12] ChartBoard 2;
  - [cycle 14, M5a] 77: Pier2 18, Pier3 18, Berth5-8 28, LampPost5-8 12 and HarborSafeZone 1 (HarborCove and Shore additions [M5a]).
>>>>>>> REPLACE

### P44 — BankZone keeps its tag
<<<<<<< FIND
    - Tag `BankZone` only; `SafeZone` joins it at M5.
=======
    - Tag `BankZone` only, in every milestone. [cycle 14] The harbor's SafeZone is the separate, larger `HarborCove.HarborSafeZone` (HarborCove and Shore additions [M5a]), so banking and the harbor-moored board keep this box.
>>>>>>> REPLACE

### P45 — BuoyCourse: non-colliding buoys
<<<<<<< FIND
    - `Float`: union, a 5x6.5x5 box at y -3..3.5, collides.
    - `Lamp`: Part, a 2-stud Neon cube at y 3.5..5.5 (recoloured through `VoxelParts.setColor`).
=======
    - `Float`: union, a 5x6.5x5 box at y -3..3.5. From cycle 14 (M5a) it is CanCollide false and CanQuery true; before that it collided.
    - `Lamp`: Part, a 2-stud Neon cube at y 3.5..5.5 (recoloured through `VoxelParts.setColor`). CanCollide false and CanQuery true from cycle 14.
>>>>>>> REPLACE

### P46 — OpenSea block: M5e heading
<<<<<<< FIND
- **OpenSea [M5]** (Workspace.Map.OpenSea, a Folder):
=======
- **OpenSea [M5e]** (Workspace.Map.OpenSea, a Folder). It is not built before M5e. The M5e cycle writes full zone blocks against these cycle-14 decisions:
  - every existing Shore part stays, so Harbor servers keep their tested walls. EdgeWallNorth, EdgeWallWest and EdgeWallEast gain a `HarborWall` tag and are destroyed at boot on an open-sea server;
  - the new water comes from 4 FillBlocks under the Terrain region limit, plus 4 new seabed tiles and 8 new walls (+12 parts);
  - outpost bank volumes carry their own `LandingId` and are never plain `BankZone` twins, so a harbor berth never boards you onto a ship moored at an outpost. Each outpost gets its own SafeZone apron;
  - every ChestSpawn carries an `IsleId`. TreasureSpawner fills one pool per isle, and the new isles only in OpenSea;
  - the isles get a landing or an explicit swim-only decision. The Shipwright and Charts get an open-sea decision; until then both refuse outside Harbor mode, as built.

  The original layout, kept as M5e's starting point:
>>>>>>> REPLACE

### P47 — OpenSea block: the pier block becomes the M5a build spec
<<<<<<< FIND
  - HarborCove gains two mirrored piers, each built like Pier1. Their gangplanks sit 0.5 stud toward the pier, like Berth1-4:
    - `Pier2` (deck x 68..92, z 172..244): 6 PierSections at pivots (80,0,178+12k), k 0..5 (18 parts).
      - `Berth5`: ShipPivot (55,0,200), lane x 43..67. Bollard (70,4,192), gangplank (68.5,4,200) with walk x 65.5..71.5, sign (69,4,208) Face Right.
      - `Berth6`: ShipPivot (105,0,200), lane x 93..117. Bollard (90,4,192), gangplank (91.5,4,200) with walk x 88.5..94.5, sign (91,4,208) Face Left.
      - 7 parts per berth (14). LampPost5/6 at (69,4,238) and (91,4,238) (6). `BeachUnderPier2` at x 68..92, z 241..247, top 3 (1).
    - `Pier3` (deck x -92..-68): 6 PierSections at pivots (-80,0,178+12k) (18 parts).
      - `Berth7`: ShipPivot (-55,0,200), lane x -67..-43. Bollard (-70,4,192), gangplank (-68.5,4,200) with walk x -71.5..-65.5, sign (-69,4,208) Face Left.
      - `Berth8`: ShipPivot (-105,0,200), lane x -117..-93. Bollard (-90,4,192), gangplank (-91.5,4,200) with walk x -94.5..-88.5, sign (-91,4,208) Face Right.
      - 14 berth parts. LampPost7/8 at (-69,4,238) and (-91,4,238) (6). `BeachUnderPier3` at x -92..-68 (1).
    - Berth5..8 are Models directly under `Workspace.Map.HarborCove`, like Berth1..4.
  - ShoreStepWest1..3 and ShoreStepEast1..3 shrink to x ±(118..140), which clears the new lanes (0 parts).
  - The BankZone stays M4's (280,40,190) at (0,10,155), covering x -140..140, and so Berth1-8 and their lanes (to x ±117). It gains the `SafeZone` tag.
  - `Balance.World.BerthCount` becomes 8, and `World.BerthOrder` becomes {1, 2, 5, 6, 7, 8, 3, 4}.
=======
- **HarborCove and Shore additions [M5a, cycle 14]**. Built in cycle 14: HarborCove +77, Shore +8, 85 parts, so Workspace goes from 221 to 306.
  - Every piece except the stubs and the apron is a clone of an already box-checked M1 piece, moved in x only. The world-builder therefore runs no UnionAsync and needs no VoxelKit. Rebuilding the pieces, as the M5 spec had it, would have reopened the union-fallback and box-check risks.
  - **Clone rule.**
    - A Model: `local c = src:Clone(); c:PivotTo(src:GetPivot() + Vector3.new(dx, 0, 0)); c.Name = <new name>; c.Parent = <parent>`.
    - A BasePart: `c.CFrame = src.CFrame + Vector3.new(dx, 0, 0)`.
    - Clones keep their tags, attributes, CollisionGroups, prompt children (with `OwnerOnly`), PointLights, CanCollide, CanQuery and CanTouch, and every other property. The world-builder rewrites only what this block names.
    - Build 10-15 instances per chunk.
  - `HarborCove.Pier2` (Folder): `PierSection01..06` are clones of `HarborCove.Pier.PierSection07..12`, dx +80.
    - Pivots (80,0,178+12(k-1)), k 1..6.
    - Decks x 68..92, z 172..244, top Y 4.
    - 18 parts.
  - `HarborCove.Pier3` (Folder): the same six clones with dx -80 (decks x -92..-68). 18 parts.
  - `Berth5..8` are Models directly under HarborCove, like Berth1..4, with 7 parts each (28):

    | New | Clone of | dx | ShipPivot | Bollard pivot | Gangplank pivot (walk x) | BerthSign pivot | BerthGui Face | Lane (ship footprint x) |
    |---|---|---|---|---|---|---|---|---|
    | Berth5 | Berth1 | +80 | (55,0,200) | (70,4,192) | (68.5,4,200) (65.5..71.5) | (69,4,208) | Right (kept) | 43..67 |
    | Berth6 | Berth2 | +80 | (105,0,200) | (90,4,192) | (91.5,4,200) (88.5..94.5) | (91,4,208) | Left (kept) | 93..117 |
    | Berth7 | Berth2 | -80 | (-55,0,200) | (-70,4,192) | (-68.5,4,200) (-71.5..-65.5) | (-69,4,208) | Left (kept) | -67..-43 |
    | Berth8 | Berth1 | -80 | (-105,0,200) | (-90,4,192) | (-91.5,4,200) (-94.5..-88.5) | (-91,4,208) | Right (kept) | -117..-93 |

    - After each clone, set four things:
      - the Model name, `Berth<N>`;
      - the `Bollard` attribute `BerthIndex = N`;
      - the `Gangplank` attribute `BerthIndex = N`;
      - `BerthSign.Board.BerthGui.BerthLabel.Text = "<N>"`.
    - Everything else carries over: the Bollard's tags `Berth` + `Interactable` (InteractKind "Board") and its `BoardPrompt` ("⚓ Board", OwnerOnly true); the plank's tag `Gangplank` and group `Gangplanks`. Each sign faces its own pier's centre line, as on Pier1.
    - The Bollard sits inside BollardTrim by design; the zone audit lists it under `buried`, as for Berth1..4.
  - `LampPost5..8` are Models under HarborCove, 3 parts each (12). Each keeps its `Lamp.LampLight`:
    - LampPost5 = LampPost1 +80 → (69,4,238);
    - LampPost6 = LampPost2 +80 → (91,4,238);
    - LampPost7 = LampPost2 −80 → (-69,4,238);
    - LampPost8 = LampPost1 −80 → (-91,4,238).
  - `Shore.BeachUnderPier2` / `BeachUnderPier3` are clones of `Shore.BeachUnderPier` with dx ±80: (24,51,6) at (±80,-22.5,244), x ±(68..92), top 3. Each sits under its pier's shore joint and inside BeachMain. Parent: `Workspace.Map.Shore` (Persistent). 2 parts.
  - The shore steps narrow, and six stubs are added (Shore block, key objects). 6 new parts.
  - `HarborCove.HarborSafeZone`: a Part (520,200,560) at (0,52,120), so x -260..260, y -48..152, z -160..400.
    - Transparency 1; CanCollide, CanQuery and CanTouch false; Anchored; SmoothPlastic; CastShadow false.
    - Tag `SafeZone` only, and no attribute. 1 part.
    - It covers every berth and lane, the beach, the hut and Counter, the ChartBoard, the arms, the lighthouse, and a 220-stud apron past the cove mouth (z 60 → -160).
    - A 12° shot from the 6-stud muzzle reaches about 198 studs flat (`Cannon.BallSpeed` 160, `BallGravity` 60). So an open-sea ship cannot fire over the berths from outside the zone.
    - SparringWaters (north edge z -210) and every AI carrot stay outside it. The carrots stay within `Ai.LeashStuds` (190) of (-360,-360), so z ≤ -170.
    - It is not a BankZone. Banking, `MooredAt = "Harbor"` and the berth board keep the M4 `BankZone` box.
    - `ShipRegistry.inSafeZone` polls it with `ShipMath.inBox`, never with Touched.
  - `Workspace.Map.BuoyCourse`: CanCollide false on the 16 course-buoy parts (each `BuoyLeft`/`BuoyRight` `Float` union and `Lamp` Part). CanQuery stays true. 0 parts.
  - No new CameraPoint: OpenSeaCamera comes with M5e.
  - **Proof:** the world-builder's W1 chunk (Build Order, M5a step 1) checks:
    - `parts=306` and the tag counts;
    - every berth;
    - 0 colliding course-buoy parts;
    - the apron, the steps and the stubs;
    - a lane sweep with every lane clear.
  - `Balance.World`: `BerthCount = 8`, `HarborBerthOrder = {1,2,3,4}`, `OpenSeaBerthOrder = {1,2,5,6,7,8,3,4}`. `OpenSeaBounds` holds the HarborBounds values until M5e (Config).
>>>>>>> REPLACE

### P48 — Tags: Berth and Gangplank rows
<<<<<<< FIND
| Berth [M1] | Part (Berth<N>.Bollard, the flattened core; CanCollide false) | HarborCove | 4 (+4 at M5: Berth5-6 on Pier2, Berth7-8 on Pier3; outpost bollards are never tagged) | BerthIndex: number = 1..4 (5..8 at M5) | berth assignment, BoardPrompt | world-builder |
| Gangplank [M1] | Part (Berth<N>.Gangplank) | HarborCove | 4 (+4 at M5) | BerthIndex: number = 1..4 (5..8 at M5) | collision-group check | world-builder |
=======
| Berth [M1] | Part (Berth<N>.Bollard, the flattened core; CanCollide false) | HarborCove | 8 from cycle 14 (4 before; Berth5-6 on Pier2, Berth7-8 on Pier3; outpost bollards are never tagged) | BerthIndex: number = 1..8 | berth assignment (the mode's berth order), BoardPrompt | world-builder |
| Gangplank [M1] | Part (Berth<N>.Gangplank) | HarborCove | 8 from cycle 14 (4 before) | BerthIndex: number = 1..8 | collision-group check | world-builder |
>>>>>>> REPLACE

### P49 — Tags: Interactable count
<<<<<<< FIND
17 in Edit from cycle 12 (16 in M4, 14 in M3, 12 in M2, 7 before); +4 at M5;
=======
21 in Edit from cycle 14 (Berth5-8's Bollards; 17 from cycle 12, 16 in M4, 14 in M3, 12 in M2, 7 before);
>>>>>>> REPLACE

### P50 — Tags: SafeZone row
<<<<<<< FIND
| SafeZone [M5] | Part | HarborCove (the BankZone Part), Outposts | 3 | — | no steal, no damage | world-builder |
=======
| SafeZone [cycle 14, M5a] | Part (HarborCove.HarborSafeZone, (520,200,560) at (0,52,120), Transparency 1, CanCollide/CanQuery/CanTouch false) | HarborCove (+ an apron per outpost at M5e) | 1 from cycle 14 (+2 at M5e) | — | the open-sea cannon zone from M5a (ShipRegistry.inSafeZone: CannonService, and ShipController's InSafeZone). From M5c: no steal, no splash and no player-ship damage inside | world-builder |
>>>>>>> REPLACE

### P51 — Prompt filter attributes: the cannon zone
<<<<<<< FIND
- `InSparringOnly: boolean` on CannonPrompt: hidden unless your ship is inside SparringWaters. The server refuses CannonPrompt and Fire outside the zone until M5's SafeZone rules exist.
=======
- `InSparringOnly: boolean` on CannonPrompt: hidden unless your ship is inside the cannon zone. That is SparringWaters in Harbor mode. From cycle 14, in OpenSea mode, it is anywhere your ship's `InSafeZone` reads false (HudController's `fireZone`). The server refuses CannonPrompt and Fire outside the zone (`CannonService.inCannonZone`).
>>>>>>> REPLACE

### P52 — Tags: cycle 14 attributes
<<<<<<< FIND
[cycle 12] Charts adds:
- **Interactable:** `ChartBoard.Board` (InteractKind "Chart") joins the tag
=======
[cycle 14, M5a] adds two attributes:
- the ship attribute `InSafeZone: boolean`. ShipController writes it on player ships in OpenSea mode only, at `Ship.AttributeHz`; it is nil in Harbor mode;
- `ServerModeReason: string` on ReplicatedStorage (Main): StudioAttribute, StudioDefault, StudioInvalid, Reserved, Disabled, Vip or Public.

[cycle 12] Charts adds:
- **Interactable:** `ChartBoard.Board` (InteractKind "Chart") joins the tag
>>>>>>> REPLACE

### P53 — Connection Point: secondary exits and Pier2/3
<<<<<<< FIND
  - From the water onto `ShoreStepWest1..3` / `ShoreStepEast1..3`: tops 1, 2 and 3 above the surface, at z 232..244 along x ±(40..140).
=======
  - From the water onto `ShoreStepWest1..3` / `ShoreStepEast1..3`: tops 1, 2 and 3 above the surface, at z 232..244, along x ±(120..140) from cycle 14 (x ±(40..140) before). Also onto `ShoreStubWest1..3` / `ShoreStubEast1..3`, at x ±(38..42).
  - [cycle 14, M5a] Pier2 (x 68..92) and Pier3 (x -92..-68) meet BeachMain at z 244 exactly like Pier1, with `Shore.BeachUnderPier2/3` under the joints. Berth5-8 ships leave north through the cove mouth, like Berth1-4.
>>>>>>> REPLACE

### P54 — Script Modifications: cycle 14
<<<<<<< FIND
## Script Modifications
**Cycle 13** (Post-Charts LOW batch, C-HYBRID).
=======
## Script Modifications
**Cycle 14** (M5a Open Sea foundations, TYPE B). CURRENTLY = mirror 13b (72b5312; 38 scripts; staged as HOLD FAST v158).
- **New (1):** `ServerScriptService.Services.MatchmakingRules`, a pure ModuleScript.
- **Changed (7):** Balance, Main, ShipRegistry, ShipController, CannonService, AiShipService, HudController.
- **Byte-identical.** The reviewer diffs these against 72b5312; any change is a finding:
  - PlayerSchema, PlayerData, Content, BankService, CargoService, BoardingService, HullService, HelmService, CourseService, TutorialService, TreasureSpawner, ChartService, ShipwrightService, LoadoutService, ProjectileService, SeatStation, RateLimiter;
  - GuideRules, GuideView (its 9 spare locals untouched), GuideTrail, GuideTrailRules, ShipMath, VoxelParts, CannonMath, DayMath;
  - ShipVisuals, DeckFollow, ChartController, ShipwrightController, and both UIAnimations.
- **Nothing else new:** no new remote (REQUIRED_REMOTES unchanged; Remotes stay at 7), no store module, no schema change, no Content row.
- **Local headroom.** Figures are top-level local names, counted from the mirror's line-start `local` statements:
  - Main 61 → 67;
  - ShipRegistry 54 → 59;
  - CannonService 41 → 43;
  - ShipController 27, AiShipService 67 and HudController are +0. HudController's new fields go into `CANNON` and `_cannon`, and its new `mode` local is inside a function, so it stays at +33;
  - MatchmakingRules about 6.
  - Every file is far from 200. The scripter compiles each with loadstring (compile only, never run), and HudController with loadstring plus 33 extra top-level locals.
- **Formatting:** StyLua (gamemaster/stylua.toml: column_width 100, tabs). Every code line below fits in 100 columns. Run `stylua --check` on the 8 files.

- **MatchmakingRules** (luau-scripter; new ModuleScript at `ServerScriptService.Services.MatchmakingRules`).
  - CREATE:
```lua
--!strict
-- MatchmakingRules [cycle 14, M5a]: the pure rules of Hold Fast's server mode. It requires nothing
-- and calls no engine API: Main passes plain facts once at boot, and drills call it with tables.
-- [M5b] route(facts), the friends-routing decision table, joins modeFor here.

export type ModeFacts = {
	isStudio: boolean, -- RunService:IsStudio()
	devMode: unknown, -- ServerStorage.DevServerMode; Main passes nil on a live server
	privateServerId: unknown, -- game.PrivateServerId
	privateServerOwnerId: unknown, -- game.PrivateServerOwnerId
	openSeaEnabled: unknown, -- Balance.Server.OpenSeaEnabled
	studioDefault: unknown, -- Balance.Dev.StudioServerMode
}

local HARBOR_MODE = "Harbor"
local OPEN_SEA_MODE = "OpenSea"

local MatchmakingRules = {}

local function asMode(value: unknown): string?
	if value == HARBOR_MODE or value == OPEN_SEA_MODE then
		return value :: any
	end
	return nil
end

-- The server mode and why.
-- Studio: DevServerMode ("StudioAttribute"), else Dev.StudioServerMode ("StudioDefault"), else
-- Harbor ("StudioInvalid").
-- Live: a reserved server is a Harbor ("Reserved"); any other server is a Harbor while
-- OpenSeaEnabled is not exactly true ("Disabled"), else OpenSea ("Vip" for a paid private
-- server, "Public" otherwise). A live server never reads devMode.
function MatchmakingRules.modeFor(facts: ModeFacts): (string, string)
	if facts.isStudio == true then
		local default = asMode(facts.studioDefault)
		local fallback = default or HARBOR_MODE
		if facts.devMode == nil then
			return fallback, if default then "StudioDefault" else "StudioInvalid"
		end
		local dev = asMode(facts.devMode)
		if dev then
			return dev, "StudioAttribute"
		end
		return fallback, "StudioInvalid"
	end
	local rawId = facts.privateServerId
	local rawOwner = facts.privateServerOwnerId
	local privateServerId = if type(rawId) == "string" then rawId else ""
	local ownerId = if type(rawOwner) == "number" then rawOwner else 0
	if privateServerId ~= "" and ownerId == 0 then
		return HARBOR_MODE, "Reserved"
	end
	if facts.openSeaEnabled ~= true then
		return HARBOR_MODE, "Disabled"
	end
	if privateServerId ~= "" then
		return OPEN_SEA_MODE, "Vip"
	end
	return OPEN_SEA_MODE, "Public"
end

return table.freeze(MatchmakingRules)
```
  - READS: nothing (pure).
  - EDGE CASES:
    - a non-boolean `openSeaEnabled` counts as not enabled;
    - a non-string `PrivateServerId` counts as "";
    - a stray DevServerMode on a live server is ignored twice: Main never reads it outside Studio, and modeFor ignores `devMode` when `isStudio` is false (drill M1 row 7).
  - INTERACTION: only Main requires it in M5a.

- **Balance** (luau-scripter).
  - CURRENTLY:
    - `World.BerthCount = 4`, `World.BerthOrder = {1,2,3,4}` (Balance.luau:89-90);
    - `OpenSeaBounds` holds ±1800 / -2800 (:36-43);
    - `Server` holds only `OpenSeaMaxShips` (:493-495);
    - `Dev` holds StudioDataMode and StudioStoreTag (:637-642).
  - CHANGE:
    - 1. The `OpenSeaBounds` local (keep its field order):
```lua
-- [cycle 14, M5a] The harbor sea's bounds until M5e widens the water and adds the open-sea walls;
-- then {MinX -1800, MaxX 1800, MinZ -2800}, 200 studs inside them. Read only in OpenSea mode.
local OpenSeaBounds: Bounds = {
	MinX = -560,
	MaxX = 560,
	MinZ = -900,
	MaxZ = 360,
	ArmSpanX = 260,
	OutsideArmsMaxZ = 160,
}
```
    - 2. In `World`, replace `DefaultServerMode`, `BerthCount` and `BerthOrder` (:88-90) with:
```lua
		-- Only a fallback: from cycle 14 Main writes ServerMode from MatchmakingRules.modeFor.
		DefaultServerMode = "Harbor",
		BerthCount = 8, -- [cycle 14, M5a] Pier1 Berth1-4, Pier2 Berth5-6, Pier3 Berth7-8
		-- [cycle 14, M5a] Fill orders by server mode. A harbor uses Pier1 only (the lane exit and the
		-- guide trail know only Pier1). Berth3/4 sit in Berth1/2's lanes, so they fill last in both.
		HarborBerthOrder = { 1, 2, 3, 4 } :: { number },
		OpenSeaBerthOrder = { 1, 2, 5, 6, 7, 8, 3, 4 } :: { number },
```
    - 3. `Server`:
```lua
	Server = {
		OpenSeaMaxShips = 8, -- [M5] read only when ServerMode is "OpenSea"
		-- [cycle 14] Every live server stays a Harbor while this is false. It turns true only in M5g:
		-- a reviewed change, in a build staged only to the Private stage, where Aiden runs the live
		-- friends test; live_publish only after that test passes. False in every build before M5g.
		OpenSeaEnabled = false,
	},
```
    - 4. `Dev` gains `StudioServerMode = "Harbor", -- [cycle 14] used when ServerStorage has no DevServerMode`. Its comment (:637-638) becomes `-- [M3] Studio only, used when ServerStorage has no DevDataMode, DevStoreTag or [cycle 14]` / `-- DevServerMode attribute. Live servers never read them.`
    - The header comment names the cycle-14 keys.
  - READS: ShipRegistry (the orders and BerthCount), Main (OpenSeaEnabled, StudioServerMode and BerthCount), ShipController (OpenSeaBounds).
  - EDGE CASES:
    - `World.BerthOrder` is removed. Only ShipRegistry read it (mirror grep), and M2 proves it is nil.
    - Balance deep-freezes, so drills read a clone.

- **ShipRegistry** (luau-scripter).
  - CURRENTLY:
    - `serverMode()` re-reads the ReplicatedStorage attribute on every call (:85-88);
    - one global `Balance.World.BerthOrder` is used in init (:285-292) and spawnFor (:360);
    - a preferred berth is taken whenever it is free (:352-358);
    - there is no SafeZone lookup;
    - the header says releasePart is not built (:7-8).
  - CHANGE:
    - a. Header lines 7-8 (`-- [M2] spawnAi / despawnAi, adoptPart, held berths and the sink respawn. [M4] releasePart is` / `-- specified but not built yet.`) become:
```lua
-- [M2] spawnAi / despawnAi, adoptPart, held berths and the sink respawn. [cycle 14, M5a] The server
-- mode, cached at init; the berth order by mode, inSafeZone (SafeZone-tagged Parts) and devState
-- (Studio). releasePart is specified but not built yet (M5c).
```
    - b. Add three lines:
      - `local RunService = game:GetService("RunService")`, after the ReplicatedStorage line;
      - `local ShipMath = require(ReplicatedStorage.Shared.ShipMath)`, after the Content require;
      - `local SAFE_ZONE_TAG = "SafeZone" -- [cycle 14, M5a] the harbor apron; outposts from M5e`, after INTERACTABLE_TAG.
    - c. After `_preparingListeners` add `local _bootMode: string? = nil -- [cycle 14] set once by init (Main's step-4 mode)`. `serverMode()` becomes:
```lua
local function serverMode(): string
	if _bootMode then
		return _bootMode
	end
	local mode = ReplicatedStorage:GetAttribute("ServerMode")
	return if type(mode) == "string" then mode else Balance.World.DefaultServerMode
end

-- [cycle 14, M5a] The fill order for this server's mode (the mode is fixed at boot).
local function berthOrder(): { number }
	return if serverMode() == OPEN_SEA_MODE
		then Balance.World.OpenSeaBerthOrder
		else Balance.World.HarborBerthOrder
end
```
    - d. In init, add as the first statement `_bootMode = serverMode() -- [cycle 14] fixed for the server's life`. Main set ServerMode at step 4, before any init, and ShipRegistry.init is the first init. Then replace the `#Balance.World.BerthOrder` warn and its pivot loop (:285-292) with:
```lua
	-- [cycle 14, M5a] Both fill orders: whole indices in 1..BerthCount, no repeats, each with a
	-- Berth-tagged Bollard and a ShipPivot; the open-sea order fills every berth.
	for _, order in { Balance.World.HarborBerthOrder, Balance.World.OpenSeaBerthOrder } do
		local seen: { [number]: boolean } = {}
		for _, index in order do
			if index % 1 ~= 0 or index < 1 or index > Balance.World.BerthCount or seen[index] then
				warn("ShipRegistry: bad or repeated berth " .. tostring(index) .. " in a berth order")
			end
			seen[index] = true
			if not findShipPivot(index) then
				warn("ShipRegistry: Berth" .. index .. " has no Berth-tagged Bollard with a ShipPivot")
			end
		end
	end
	if #Balance.World.OpenSeaBerthOrder ~= Balance.World.BerthCount then
		warn("ShipRegistry: #Balance.World.OpenSeaBerthOrder differs from Balance.World.BerthCount")
	end
	if #CollectionService:GetTagged(SAFE_ZONE_TAG) == 0 then
		warn("ShipRegistry: no SafeZone-tagged Part; open-sea cannons would fire over the berths")
	end
```
    - e. The `ShipRegistry.serverMode` comment (:298) becomes `-- [cycle 14] The mode Main wrote at boot step 4 (MatchmakingRules.modeFor), cached by init; the` / `-- ReplicatedStorage attribute ServerMode is its replica for clients.`
    - f. In spawnFor, step 1:
      - after the OpenSea cap check, add `local order = berthOrder()`;
      - the preferred branch becomes `if preferredBerth ~= nil and table.find(order, preferredBerth) ~= nil then`;
      - the loop becomes `for _, index in order do`;
      - the step-1 comment says: "the first free berth in this mode's order; a preferred berth is taken only when it is in that order (a sink respawn's berth always is)";
      - the function comment's "Balance.World.BerthOrder" becomes "the mode's berth order".
    - g. After `ShipRegistry.berthPivot`:
```lua
-- [cycle 14, M5a] True when the point lies inside any SafeZone-tagged Part (ShipMath.inBox). The
-- server holds every tagged Part (it streams nothing); no client calls this.
function ShipRegistry.inSafeZone(point: Vector3): boolean
	for _, zone in CollectionService:GetTagged(SAFE_ZONE_TAG) do
		if zone:IsA("BasePart") and ShipMath.inBox(zone, point) then
			return true
		end
	end
	return false
end

-- [cycle 14] Studio only (DevHooks Mode): the mode's berth order and the live counts.
function ShipRegistry.devState(): string
	if not RunService:IsStudio() then
		error("ShipRegistry.devState is Studio only")
	end
	local order: { string } = {}
	for _, index in berthOrder() do
		table.insert(order, tostring(index))
	end
	return string.format(
		"order=%s berths=%d safeZones=%d aiShips=%d playerShips=%d",
		table.concat(order, ","),
		#CollectionService:GetTagged(BERTH_TAG),
		#CollectionService:GetTagged(SAFE_ZONE_TAG),
		#ShipRegistry.getAiShips(),
		countPlayerShips()
	)
end
```
  - READS: Balance.World.HarborBerthOrder, OpenSeaBerthOrder and BerthCount; the tags Berth and SafeZone; ShipMath.inBox; the ServerMode attribute (once, at init).
  - EDGE CASES:
    - in Harbor, the order is {1,2,3,4} as before;
    - a sink respawn's held berth came from the same order, so it is honoured;
    - a DevHooks preferred berth outside the order falls back to the first free berth (drill H2);
    - a later write to the ServerMode attribute never reaches a service, because the cache wins. Main's freeze handler repairs the replica (drill O6);
    - boot warns only while the world and Balance disagree (steps 1 and 2 land together before any play session).
  - INTERACTION: ShipController and CannonService call `inSafeZone`; Main calls `devState` and `inSafeZone` (DevHooks Mode). No `berthOrder` export: no caller exists before M5b/M5e.

- **Main** (luau-scripter).
  - CURRENTLY: step 4 sets `ServerMode` from `Balance.World.DefaultServerMode` (Main.server.luau:120-121). `devRespawn(player)` takes no berth (:371-375). DevHooks has no `Mode` op.
  - CHANGE:
    - a. The header gains: `-- [cycle 14, M5a] ServerMode comes from MatchmakingRules.modeFor at step 4 and is fixed for the` / `-- server's life; DevHooks Mode reads it, and Respawn takes an optional berth index.`
    - b. After `local DATA_STATE_LOADING = "Loading"` add:
```lua
local DEV_SERVER_MODE_ATTRIBUTE = "DevServerMode" -- [cycle 14] Edit-only, read in Studio only
local STUDIO_INVALID_REASON = "StudioInvalid" -- [cycle 14] MatchmakingRules.modeFor's warn case
```
    - c. Replace step 4, which is exactly these two lines: `-- 4. Server mode (M1 is always the solo harbor; MatchmakingService decides from M5).` and `ReplicatedStorage:SetAttribute("ServerMode", Balance.World.DefaultServerMode)`. The new step 4:
```lua
-- 4. [cycle 14, M5a] The server mode, decided once here by MatchmakingRules.modeFor and fixed for
-- the server's life: ShipRegistry.init caches it, and a later write to the attribute (a replica
-- for clients) is put back with a warning. Studio reads the Edit-only ServerStorage attribute
-- DevServerMode, else Balance.Dev.StudioServerMode; a live server never reads it, and stays a
-- Harbor while Balance.Server.OpenSeaEnabled is false (until M5g).
local MatchmakingRules = require(script.Parent.Services.MatchmakingRules)
local isStudio = RunService:IsStudio()
local serverMode, serverModeReason = MatchmakingRules.modeFor({
	isStudio = isStudio,
	devMode = if isStudio then ServerStorage:GetAttribute(DEV_SERVER_MODE_ATTRIBUTE) else nil,
	privateServerId = game.PrivateServerId,
	privateServerOwnerId = game.PrivateServerOwnerId,
	openSeaEnabled = Balance.Server.OpenSeaEnabled,
	studioDefault = Balance.Dev.StudioServerMode,
})
if serverModeReason == STUDIO_INVALID_REASON then
	warn("Main: DevServerMode or Dev.StudioServerMode is invalid; using " .. serverMode)
end
ReplicatedStorage:SetAttribute("ServerMode", serverMode)
ReplicatedStorage:SetAttribute("ServerModeReason", serverModeReason)
ReplicatedStorage:GetAttributeChangedSignal("ServerMode"):Connect(function()
	if ReplicatedStorage:GetAttribute("ServerMode") ~= serverMode then
		warn("Main: ServerMode is fixed at boot; restoring " .. serverMode)
		ReplicatedStorage:SetAttribute("ServerMode", serverMode)
	end
end)
```
    - d. `devRespawn` becomes:
```lua
-- [cycle 14] berth: an optional preferred berth index, honoured only when it is in the mode's
-- order and free (ShipRegistry.spawnFor); validated before the despawn.
local function devRespawn(player: Player, berth: unknown): string
	local preferred: number? = nil
	if berth ~= nil then
		if type(berth) ~= "number" then
			return "bad berth"
		end
		local index = berth :: number
		if index ~= index or index % 1 ~= 0 or index < 1 or index > Balance.World.BerthCount then
			return "bad berth"
		end
		preferred = index
	end
	ShipRegistry.despawn(player)
	local ship = ShipRegistry.spawnFor(player, preferred)
	if ship == nil then
		return "none"
	end
	if preferred == nil then
		return ship.Name
	end
	return ship.Name .. " berth=" .. tostring(ship:GetAttribute("BerthIndex"))
end
```
      - The Respawn branch calls `devRespawn(target, second)`.
      - `index % 1` on ±inf gives NaN, which fails `~= 0` and so is refused.
    - e. In `onDevInvoke`, insert a new branch just before the `end` that closes the Cargo-family `elseif`. That `end` is the line right after `			return BankService.devPopLid(target, second)` and its `		end)`:
```lua
	elseif op == "Mode" then
		-- [cycle 14, M5a] A pure read: the fixed server mode, why, and ShipRegistry's berth state;
		-- with two numbers (x, z), the live ShipRegistry.inSafeZone at (x, 0, z) instead.
		return callDev(op, function(): string
			if type(first) == "number" and type(second) == "number" then
				local point = Vector3.new(first :: number, 0, second :: number)
				return "inSafe=" .. tostring(ShipRegistry.inSafeZone(point))
			end
			return string.format(
				"mode=%s reason=%s %s",
				tostring(ReplicatedStorage:GetAttribute("ServerMode")),
				tostring(ReplicatedStorage:GetAttribute("ServerModeReason")),
				ShipRegistry.devState()
			)
		end)
```
  - READS: Balance.Server.OpenSeaEnabled, Balance.Dev.StudioServerMode, Balance.World.BerthCount, `ServerStorage.DevServerMode` (Studio only), `game.PrivateServerId`, `game.PrivateServerOwnerId`.
  - EDGE CASES:
    - the freeze handler writes only when the value differs, so it cannot loop;
    - Team Test counts as a live server (`IsStudio()` false), so it runs as a Harbor with `reason=Disabled`;
    - DevServerMode is read before any service init, so every spawn-time state (ClimbPrompt OwnerOnly, the berth, the practice ship) matches the mode. Set it only in Edit, before start_stop_play.
  - INTERACTION: every service keeps reading the mode through `ShipRegistry.serverMode()`, which now returns the cached boot mode.

- **ShipController** (luau-scripter).
  - CURRENTLY: `publishMotion` writes Speed and HeadingDeg (ShipController.luau:105-109). `OPEN_SEA_MODE` (:19) and `state.isPlayerShip` (:32) already exist.
  - CHANGE: the header's "Writes" list gains `[cycle 14] InSafeZone (player ships, OpenSea only)`. `publishMotion` becomes:
```lua
local function publishMotion(state: ShipState)
	local velocity = state.hullRoot.AssemblyLinearVelocity
	state.ship:SetAttribute("Speed", (velocity * HORIZONTAL).Magnitude)
	state.ship:SetAttribute("HeadingDeg", math.deg(state.heading))
	-- [cycle 14, M5a] Open sea only: whether a player ship's HullRoot is inside a SafeZone. The
	-- HUD's cannon filter reads it; CannonService checks ShipRegistry.inSafeZone itself, fresh.
	if state.isPlayerShip and ShipRegistry.serverMode() == OPEN_SEA_MODE then
		state.ship:SetAttribute("InSafeZone", ShipRegistry.inSafeZone(state.hullRoot.Position))
	end
end
```
  - READS: the cached mode and the SafeZone tag, through ShipRegistry.
  - EDGE CASES:
    - attach calls publishMotion, so the attribute exists from the spawn;
    - AI ships and Harbor ships never get it;
    - the cost is one GetTagged per player ship at 5 Hz.
  - INTERACTION: HudController reads InSafeZone.

- **CannonService** (luau-scripter).
  - CURRENTLY: `inSparring` gates CannonPrompt (:152) and Fire (:208). The M5 hook is a comment (:211).
  - CHANGE:
    - add `local OPEN_SEA_MODE = "OpenSea"` after HORIZONTAL. After `inSparring`, add:
```lua
-- [cycle 14, M5a] The cannon zone. Harbor mode: SparringWaters (M2, unchanged). OpenSea mode: the
-- HullRoot outside every SafeZone-tagged Part, so no cannon fires from the harbor's safe water.
-- A Protected shooter may fire and the hit decides (M5c).
local function inCannonZone(ship: Model): boolean
	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then
		return inSparring(ship)
	end
	local hullRoot = findPart(ship, "HullRoot")
	return hullRoot ~= nil and not ShipRegistry.inSafeZone(hullRoot.Position)
end
```
    - `if not inSparring(ship) then` becomes `if not inCannonZone(ship) then` (onCannonPrompt), and `if not inSparring(state.ship) then` becomes `if not inCannonZone(state.ship) then` (Fire);
    - delete the `-- [M5] not in a SafeZone; …` comment line (:211);
    - the header, the onCannonPrompt comment and the Fire comment (:198, "inside SparringWaters") say "the cannon zone" where they said SparringWaters.
  - READS: ShipRegistry.serverMode and inSafeZone.
  - EDGE CASES:
    - the Harbor path is exactly `inSparring`;
    - an open-sea ball damages only an AI ship (HullService rule 3, unchanged), and an open-sea server has none, so an open-sea shot hits only the map.
  - INTERACTION: the prompt filter (HudController) follows the same zone.

- **AiShipService** (luau-scripter).
  - CURRENTLY: init's deferred thread spawns `Ai.MaxShips` practice ships in every mode (:658-665). `HARBOR_MODE` exists (:32).
  - CHANGE: the header adds `[cycle 14] Harbor mode only: an open-sea server spawns no practice ship.` The deferred thread becomes:
```lua
	-- After every init: the practice ships spawn in a deferred thread. [cycle 14, M5a] Harbor mode
	-- only: an open-sea server has no practice ship (the fight chain belongs to a harbor).
	task.defer(function()
		if ShipRegistry.serverMode() ~= HARBOR_MODE then
			return
		end
		for _ = 1, Balance.Ai.MaxShips do
			if spawnShip(nil) == nil then
				warn("AiShipService: the practice ship did not spawn")
			end
		end
	end)
```
  - EDGE CASES: `scheduleRespawn` (:345-350) and `respawnAtDuelPoint` run only after an AI ship existed, so an open-sea server never spawns one later.

- **HudController** (luau-scripter). 0 new top-level locals (headroom stays +33).
  - CURRENTLY: the InSparringOnly filter reads `_cannon.inSparring` (:1409), which `refreshInSparring` computes from Balance.Sparring (:1787-1803).
  - CHANGE:
    - a. `CANNON`: after `	InSparringOnlyAttribute = "InSparringOnly",` add:
```lua
	-- [cycle 14, M5a] The open-sea cannon zone: anywhere your ship's InSafeZone reads false.
	ServerModeAttribute = "ServerMode",
	OpenSeaMode = "OpenSea",
	InSafeZoneAttribute = "InSafeZone",
```
    - b. `CannonHud`: `	inSparring: boolean, -- your ship inside SparringWaters (the InSparringOnly filter, GateArrow)` becomes:
```lua
	inSparring: boolean, -- your ship inside SparringWaters (the GateArrow and the compass)
	-- [cycle 14] The InSparringOnly filter's zone: inSparring in Harbor mode, else your ship's
	-- InSafeZone == false.
	fireZone: boolean,
```
      and `_cannon` gains `fireZone = false,` after `	inSparring = false,`.
    - c. :1409: `and not _cannon.inSparring then` becomes `and not _cannon.fireZone then`. :975 keeps `inSparring`.
    - d. `refreshInSparring` becomes:
```lua
local function refreshInSparring()
	local ship = _ownShip
	local hullRoot = if ship then hullRootOf(ship) else nil
	local inSparring = false
	if hullRoot then
		local sparring = Balance.Sparring
		local offset = (hullRoot.Position - sparring.Center) * CANNON.Flat
		inSparring = offset.Magnitude <= sparring.RadiusStuds
	end
	-- [cycle 14, M5a] In OpenSea the cannon zone is anywhere outside every SafeZone (ShipController's
	-- InSafeZone, false only once written); in Harbor it stays SparringWaters.
	local mode = ReplicatedStorage:GetAttribute(CANNON.ServerModeAttribute)
	local fireZone = if mode == CANNON.OpenSeaMode
		then ship ~= nil and ship:GetAttribute(CANNON.InSafeZoneAttribute) == false
		else inSparring
	if inSparring ~= _cannon.inSparring or fireZone ~= _cannon.fireZone then
		_cannon.inSparring = inSparring
		_cannon.fireZone = fireZone
		refreshCompass()
		refilterAll()
	end
end
```
  - EDGE CASES:
    - in Harbor, `fireZone == inSparring` on every frame, so the filter and the compass see the same edges as before;
    - InSafeZone lags up to 0.2 s. The filter is cosmetic, and the server checks fresh.
  - INTERACTION: GuideView and GuideRules are untouched. After FightComplete the fight chain never runs, so the guide never reads the cannon zone.

**Cycle 13** (Post-Charts LOW batch, C-HYBRID).
>>>>>>> REPLACE

### P55 — Progression Arc: M5 sliced
<<<<<<< FIND
- **M5 OpenSea:** outposts, isles, other crews, and the steal layer on unbanked cargo.
  - Friends routing is a hard requirement (brief section 3): friends who follow each other land in one harbor. It uses a MemoryStore harbor registry, an `IsFriendsWith` check and a party `TeleportAsync` of up to 4 berths.
  - Why: a solo reserved harbor would otherwise split friends up.
=======
- **M5 OpenSea** (sliced in cycle 14): outposts, isles, other crews, and the steal layer on unbanked cargo. Each slice escalates, and M5a-M5f keep every live server a Harbor:
  - **M5a foundations** (cycle 14, dark): Pier2 and Pier3 with Berth5-8, the harbor's safe-water apron, the server mode fixed at boot, and the open-sea cannon zone. A live player sees two empty piers and buoys a ship can sail through.
  - **M5b harbors and friends** (dark on live servers): friends routing, the voyage choice at a VoyageBoard, and the lock-keeping teleport handoff.
  - **M5c steal:** grab one chest, get shielded, let go, salvage. This is the first time another ship can take something, and the rage budget is one chest per shield.
  - **M5d crews:** sail one ship together and split the bank.
  - **M5e the open sea proper:** outposts with banks, two more isles, the wide water.
  - **M5f depth:** renown, Golden Tide, Convoy Day, cannon types.
  - **M5g live:** the switch turns on in a build staged only to the Private stage; Aiden's live friends test runs there; live_publish only after it passes.
  - Friends routing is a hard requirement (brief section 3): friends who follow each other land together.
    - It lands in M5b and is proven in Studio there with fakes.
    - It is proven live in M5g on the Private stage, before any public server runs the open sea.
    - Why: a solo reserved harbor would otherwise split friends up.
>>>>>>> REPLACE

### P56 — Build Order: M5a, and the remaining slices
<<<<<<< FIND
- **M5 "Open Sea"** (B-sized):
  - Build MatchmakingService (`ReservedServerAccessCode` teleports), CrewService (`CrewShipId`) and StealService.
  - World changes:
    - the OpenSea zones, with IsleNorth/IsleEast tier tops at 1/2/3 and OpenSeaCamera;
    - the enlarged water with 4 seabed tiles and 8 edge walls, and `World.OpenSeaBounds` 200 studs inside them (the south uses the arm cap, 240 studs);
    - Pier2 (Berth5-6) and Pier3 (Berth7-8), with gangplanks shifted 0.5 stud toward the pier;
    - the ShoreStep resizes to x ±(118..140) and the wider BankZone.
  - Set `World.BerthCount = 8`, `World.BerthOrder = {1,2,5,6,7,8,3,4}` and `Ai.MaxShips = 2`.
  - **Friends routing is a hard requirement** (brief section 3):
    - a MemoryStore harbor registry (user Id → reserved access code, with an expiry);
    - an `IsFriendsWith` check on follow or join;
    - a party `TeleportAsync` into one harbor (up to 4 berths);
    - graduated players may visit a friend's harbor, and paid private servers keep friends together;
    - the reviewer is told that MemoryStore is a new store module (the rules say PlayerData is the only one).
  - Needs the published universe (10767863521, confirmed in step 0d), multi-client tests, and Aiden's server-size setting (#9).
=======
- **M5a "Open Sea foundations" (cycle 14, TYPE B; Workspace +85, 1 new script, 0 remotes, no schema change)**
  - The Studio MCP is used on the HOLD FAST session, studio c87ff585-7e00-4d85-a79e-58f6e67942be. It is Team Create, and it is also the Private stage at v158.
  - **Terms:**
    - `P` is the seed `{"tutorialComplete":true,"fightComplete":true}`;
    - `hull` is `workspace.Ships["Ship_<UserId>"].HullRoot`;
    - the Sea snippet, the Cannon prompt read, the force-hold, the Fire snippet, the ball watcher and the pin read are in "Open Sea foundations walkthrough (M5a, cycle 14)".
  - **Render gate.** Every play session passes cycle 13's render gate first (Post-Charts LOW batch, "The render gate"). Start the display hold before any idle timeout.
  - **Dev attributes.**
    - Session H runs with no Dev attribute: Harbor, `reason=StudioDefault`.
    - Session O and call O run with `DevServerMode = "OpenSea"` and `DevSeedJson = P`, set in Edit before start_stop_play and cleared after play stops.
    - Never set DevServerMode while a session runs: the mode is read once at boot.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **D0, the start state** (execute_luau, Edit, read-only):
       ```lua
       local CS = game:GetService("CollectionService")
       local SS = game:GetService("ServerStorage")
       local parts, prompts = 0, 0
       for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then parts += 1 end end
       for _, root in { workspace:FindFirstChild("Map"), SS } do
       	if root then for _, d in root:GetDescendants() do if d:IsA("ProximityPrompt") then prompts += 1 end end end
       end
       local dev = 0
       for _, k in { "DevSeedJson", "DevDataMode", "DevStoreTag", "DevDayOffset", "DevServerMode" } do if SS:GetAttribute(k) ~= nil then dev += 1 end end
       local function n(tag) return #CS:GetTagged(tag) end
       return string.format("parts=%d prompts=%d | Berth=%d Gangplank=%d Interactable=%d SafeZone=%d BankZone=%d Buoy=%d CameraPoint=%d | dev=%d helpers=%s",
       	parts, prompts, n("Berth"), n("Gangplank"), n("Interactable"), n("SafeZone"), n("BankZone"), n("Buoy"), n("CameraPoint"),
       	dev, tostring(SS:FindFirstChild("AgentHelpers") ~= nil))
       ```
       - Expect `parts=221 prompts=24 | Berth=4 Gangplank=4 Interactable=17 SafeZone=0 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`.
       - Also expect 38 scripts and 7 remotes from the Game Master's step-3 script listing.
     - b. Two repo checks:
       - `git diff --stat 72b5312 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
       - `gamemaster/releases/.schema-snapshot.json` reads version 2, hash 36631f4f719c5d56.
     - c. HudController compiles with loadstring plus 33 extra top-level locals (+34 fails), as in cycle 13. A lower figure is a note for the scripter, not a stop.
  - **Steps 1 and 2 run in parallel;** neither depends on the other. Until both land, a boot warns (8 berths expected, 4 tagged), so nobody starts play before step 3.
  1. **world-builder** (Edit). Build per World Layout ("HarborCove and Shore additions [M5a, cycle 14]" and the Shore block), in this order:
     - Pier2 and Pier3;
     - Berth5-8, with their four rewrites each;
     - LampPost5-8;
     - BeachUnderPier2/3;
     - the six ShoreStep resizes;
     - ShoreStubWest1..3 / East1..3;
     - HarborSafeZone;
     - the 16 buoy CanCollide writes.

     Set CanTouch false on every new part. The new unions are clones, so there is no union fallback to report.
     - The report reads:
       - `TOTAL PART COUNT: 306 / 320`;
       - `ZONES BUILT: HarborCove (+77), Shore (+8), BuoyCourse (16 property writes)`;
       - `TAGGED OBJECTS:` Berth 8, Gangplank 8, Interactable 21, SafeZone 1, BankZone 1;
       - `SPAWN:` HarborSpawn unchanged.
     - The zone audit lists Berth5..8.Bollard under `buried` by design, and HarborSafeZone beside BankZone as a functional volume.
     - Verify with **W1** (execute_luau, Edit, read-only):
       ```lua
       local CS = game:GetService("CollectionService")
       local cove, shore = workspace.Map.HarborCove, workspace.Map.Shore
       local out = {}
       local parts = 0
       for _, d in workspace:GetDescendants() do if d:IsA("BasePart") and not d:IsA("Terrain") then parts += 1 end end
       table.insert(out, "parts=" .. parts)
       local function n(tag) return #CS:GetTagged(tag) end
       table.insert(out, string.format("Berth=%d Gangplank=%d Interactable=%d SafeZone=%d BankZone=%d Buoy=%d CameraPoint=%d",
       	n("Berth"), n("Gangplank"), n("Interactable"), n("SafeZone"), n("BankZone"), n("Buoy"), n("CameraPoint")))
       local want = { Vector3.new(-25, 0, 200), Vector3.new(25, 0, 200), Vector3.new(-25, 0, 110), Vector3.new(25, 0, 110),
       	Vector3.new(55, 0, 200), Vector3.new(105, 0, 200), Vector3.new(-55, 0, 200), Vector3.new(-105, 0, 200) }
       local bad = {}
       for i = 1, 8 do
       	local b = cove:FindFirstChild("Berth" .. i)
       	local pivot = b and b:FindFirstChild("ShipPivot")
       	local bollard = b and b:FindFirstChild("Bollard")
       	local plank = b and b:FindFirstChild("Gangplank")
       	local board = b and b:FindFirstChild("BerthSign") and b.BerthSign:FindFirstChild("Board")
       	local gui = board and board:FindFirstChild("BerthGui")
       	local label = gui and gui:FindFirstChild("BerthLabel")
       	local ok = pivot ~= nil and (pivot.Position - want[i]).Magnitude < 0.01
       		and bollard ~= nil and bollard:GetAttribute("BerthIndex") == i and CS:HasTag(bollard, "Berth") and CS:HasTag(bollard, "Interactable")
       		and plank ~= nil and plank:GetAttribute("BerthIndex") == i and plank.CollisionGroup == "Gangplanks"
       		and label ~= nil and label.Text == tostring(i)
       	if not ok then table.insert(bad, "Berth" .. i) end
       end
       table.insert(out, "berths=" .. (if #bad == 0 then "ok" else table.concat(bad, ",")))
       local colliding = 0
       for _, d in workspace.Map.BuoyCourse:GetDescendants() do
       	if d:IsA("BasePart") and d.CanCollide and (d.Name == "Float" or d.Name == "Lamp") then colliding += 1 end
       end
       table.insert(out, "courseBuoysColliding=" .. colliding)
       local z = cove:FindFirstChild("HarborSafeZone")
       table.insert(out, "safe=" .. tostring(z ~= nil and z.Size == Vector3.new(520, 200, 560) and (z.Position - Vector3.new(0, 52, 120)).Magnitude < 0.01
       	and not z.CanCollide and not z.CanQuery and not z.CanTouch and z.Anchored and z.Transparency == 1
       	and CS:HasTag(z, "SafeZone") and not CS:HasTag(z, "BankZone")))
       local steps = {}
       for _, side in { "West", "East" } do
       	for k = 1, 3 do
       		local s, stub = shore:FindFirstChild("ShoreStep" .. side .. k), shore:FindFirstChild("ShoreStub" .. side .. k)
       		table.insert(steps, string.format("%s%d=%s/%s", side, k,
       			if s then string.format("%.0f,%.0f", s.Position.X, s.Size.X) else "-",
       			if stub then string.format("%.0f,%.0f", stub.Position.X, stub.Size.X) else "-"))
       	end
       end
       table.insert(out, "steps " .. table.concat(steps, " "))
       local params = OverlapParams.new()
       local blocked = {}
       for i = 1, 8 do
       	local berth = cove:FindFirstChild("Berth" .. i)
       	local pivot = berth and berth:FindFirstChild("ShipPivot")
       	if not (berth and pivot and pivot:IsA("BasePart")) then
       		table.insert(blocked, i .. ":missing")
       		continue
       	end
       	local p = pivot.Position
       	local zTop, zBottom = p.Z + 36, -620
       	for _, part in workspace:GetPartBoundsInBox(CFrame.new(p.X, -2.5, (zTop + zBottom) / 2), Vector3.new(24, 21, zTop - zBottom), params) do
       		if part.CanCollide and part.CollisionGroup ~= "Gangplanks" and not part:IsDescendantOf(berth) and not part:IsA("Terrain") then
       			table.insert(blocked, i .. ":" .. part:GetFullName())
       		end
       	end
       end
       table.insert(out, "lanes=" .. (if #blocked == 0 then "clear" else table.concat(blocked, ",")))
       return table.concat(out, " | ")
       ```
       - Expect `parts=306 | Berth=8 Gangplank=8 Interactable=21 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | berths=ok | courseBuoysColliding=0 | safe=true | steps West1=-130,20/-40,4 West2=-130,20/-40,4 West3=-130,20/-40,4 East1=130,20/40,4 East2=130,20/40,4 East3=130,20/40,4 | lanes=clear`.
       - The sweep box is the ship footprint: x ±12 around the pivot, y -13..8, from the rudder (pivot z +36) north to z -620.
       - A blocked lane names the part. Move nothing and report it as HIGH for the architect. `N:missing` is a world-builder miss.
  2. **luau-scripter**, in this order (Script Modifications, "Cycle 14"): Balance → MatchmakingRules (new) → ShipRegistry → Main → ShipController → CannonService → AiShipService → HudController. Verify:
     - **M1, the pure mode table** (Edit, on a clone, because the Edit VM caches modules):
       ```lua
       local m = require(game:GetService("ServerScriptService").Services.MatchmakingRules:Clone())
       local cases = {
       	{ { isStudio = true, devMode = "OpenSea", studioDefault = "Harbor", openSeaEnabled = false }, "OpenSea", "StudioAttribute" },
       	{ { isStudio = true, devMode = "Harbor", studioDefault = "OpenSea", openSeaEnabled = false }, "Harbor", "StudioAttribute" },
       	{ { isStudio = true, studioDefault = "Harbor", openSeaEnabled = true }, "Harbor", "StudioDefault" },
       	{ { isStudio = true, devMode = "Sea", studioDefault = "Harbor", openSeaEnabled = true }, "Harbor", "StudioInvalid" },
       	{ { isStudio = true, studioDefault = 7, openSeaEnabled = false }, "Harbor", "StudioInvalid" },
       	{ { isStudio = false, privateServerId = "", privateServerOwnerId = 0, openSeaEnabled = false }, "Harbor", "Disabled" },
       	{ { isStudio = false, devMode = "OpenSea", privateServerId = "", privateServerOwnerId = 0, openSeaEnabled = false }, "Harbor", "Disabled" },
       	{ { isStudio = false, privateServerId = "abc", privateServerOwnerId = 0, openSeaEnabled = true }, "Harbor", "Reserved" },
       	{ { isStudio = false, privateServerId = "abc", privateServerOwnerId = 0, openSeaEnabled = false }, "Harbor", "Reserved" },
       	{ { isStudio = false, privateServerId = "vip", privateServerOwnerId = 42, openSeaEnabled = false }, "Harbor", "Disabled" },
       	{ { isStudio = false, privateServerId = "vip", privateServerOwnerId = 42, openSeaEnabled = true }, "OpenSea", "Vip" },
       	{ { isStudio = false, privateServerId = "", privateServerOwnerId = 0, openSeaEnabled = true }, "OpenSea", "Public" },
       	{ { isStudio = false, privateServerId = 5, privateServerOwnerId = "x", openSeaEnabled = true }, "OpenSea", "Public" },
       	{ { isStudio = false, privateServerId = "", privateServerOwnerId = 0, openSeaEnabled = "true" }, "Harbor", "Disabled" },
       }
       local failed = {}
       for i, c in cases do
       	local mode, reason = m.modeFor(c[1])
       	if mode ~= c[2] or reason ~= c[3] then table.insert(failed, string.format("%d: %s/%s", i, tostring(mode), tostring(reason))) end
       end
       return #failed .. " failed " .. table.concat(failed, "; ")
       ```
       Expect `0 failed `.
     - **M2, the Balance rows** (Edit, on a clone):
       ```lua
       local Shared = game:GetService("ReplicatedStorage").Shared:Clone()
       local B = require(Shared.Config.Balance)
       local w, b = B.World, B.World.OpenSeaBounds
       local out = string.format("count=%d harbor=%s open=%s bounds=%d,%d,%d,%d enabled=%s studio=%s default=%s old=%s",
       	w.BerthCount, table.concat(w.HarborBerthOrder, ","), table.concat(w.OpenSeaBerthOrder, ","), b.MinX, b.MaxX, b.MinZ, b.MaxZ,
       	tostring(B.Server.OpenSeaEnabled), tostring(B.Dev.StudioServerMode), tostring(w.DefaultServerMode), tostring((w :: any).BerthOrder))
       Shared:Destroy()
       return out
       ```
       Expect `count=8 harbor=1,2,3,4 open=1,2,5,6,7,8,3,4 bounds=-560,560,-900,360 enabled=false studio=Harbor default=Harbor old=nil`.
     - Every changed Source compiles: `loadstring(source)` returns a function, which is never called. HudController also compiles with loadstring plus 33 extra top-level locals.
     - `stylua --check` is clean on the 8 files.
     - script_grep, each pattern on its own:
       - `OpenSeaEnabled = false`: exactly once, in Balance; `OpenSeaEnabled` is read only in Main;
       - `DevServerMode`: only in Main, plus comments;
       - `BerthOrder`: only as `HarborBerthOrder` / `OpenSeaBerthOrder`, in Balance and ShipRegistry;
       - `"InSafeZone"`: written only in ShipController (HudController reads it through CANNON);
       - `inSafeZone%(`: only in ShipRegistry (the definition), ShipController, CannonService and Main (the Mode op);
       - `_bootMode`: only in ShipRegistry;
       - `MemoryStoreService`, `TeleportService`, `MarketplaceService` and `IsFriendsWith`: no hit;
       - `wait%(`, `spawn%(`, `loadstring` and `TODO`: no new hit.
     - Every byte-identical script matches its mirror length, PlayerSchema, PlayerData and BankService above all.
     - The kid-safety greps show 0 hits outside comments.
     - The scripter starts no play session.
  3. **Game Master:** mirror and mirror-gate (pre-review).
     - Expect 39 scripts, including the new file `gamemaster/src-mirror/ServerScriptService/Services/MatchmakingRules.luau`.
     - Expect PASS, with no S0-S3, no R1-R3 (no remote changed) and no F1.
     - `git diff --stat 72b5312 -- gamemaster/src-mirror/ServerScriptService/Services/PlayerSchema.luau` prints nothing.
     - Re-run W1: the same line.
     - Pass the reviewer `schema-guard: clean against v2 36631f4f719c5d56; PlayerSchema byte-identical`.
  4. **luau-reviewer.** Focus:
     - **No new store module in M5a.** MemoryStore arrives in M5b with HarborRegistry, the second store module, and its sign-off happens then.
     - **MatchmakingRules:**
       - it is pure: no require, no engine call, no yield;
       - it matches the table in modeFor's comment;
       - a live server can never reach OpenSea while `openSeaEnabled` is not exactly true, and never reads `devMode`;
       - malformed facts fall to Harbor, or to Public only when enabled.
     - **Main:**
       - the require and step 4 run before any service init;
       - DevServerMode is read only under `IsStudio()`;
       - the freeze handler writes only on a difference, so it cannot loop;
       - Respawn's berth is validated (number, not NaN or ±inf, whole, 1..BerthCount) before the despawn, with an explicit cast after the type guard;
       - Mode is a pure read, with or without coordinates.
     - **ShipRegistry:**
       - `_bootMode` is set once, at the top of init, and serverMode returns it from then on;
       - `devState` is Studio-only;
       - `inSafeZone` reads tagged Parts only;
       - the init warns cover both orders;
       - there is no `berthOrder` export.
     - **Harbor behaviour unchanged:**
       - ShipRegistry fills {1,2,3,4} and honours a sink respawn's held berth;
       - CannonService's Harbor path is `inSparring`;
       - ShipController writes no InSafeZone in Harbor;
       - AiShipService's Harbor spawn is unchanged;
       - HudController's `fireZone` equals `inSparring` in Harbor.
     - **The live-safety rule:** `Balance.Server.OpenSeaEnabled` is false (decisions.md, cycle 14). Every later reviewer re-greps it. It must be false before M5g, and true only in an M5g-or-later build staged to a Private universe.
     - **Kid safety:**
       - no damage path is added: an open-sea ball damages only an AI ship, and an open-sea server has none;
       - no text, TextBox, product, random item or trade.
  4b. **Game Master: sessions H and O** (after the reviewer's PASS). Install the helpers and verify that `ServerStorage.AgentHelpers` holds both modules.
     - **Session H** (no Dev attribute; render gate; Memory store; about 15 rounds):
       - H1, 5 s after join: `ServerStorage.DevHooks:Invoke("Mode")` reads `mode=Harbor reason=StudioDefault order=1,2,3,4 berths=8 safeZones=1 aiShips=1 playerShips=1`.
       - H2, from the pier: `Invoke("Respawn", "<name>", 5)` reads `Ship_<UserId> berth=1`, because berth 5 is not in the Harbor order.
       - H3: the Sea snippet reads `mode=Harbor reason=StudioDefault berth=1 … inSafe=nil … ai=1 climbOwnerOnly=true`, with hp at max.
       - H4: `get_console_output` shows no `ShipRegistry:` warn and no error.
       - Stop play and confirm Edit.
     - **Session O** (in Edit: `DevServerMode = "OpenSea"` and `DevSeedJson = P`; render gate; Memory store; about 35 rounds):
       - O1: `Invoke("Mode")` reads `mode=OpenSea reason=StudioAttribute order=1,2,5,6,7,8,3,4 berths=8 safeZones=1 aiShips=0 playerShips=1`.
       - O2, 10 s after join: the Sea snippet reads `berth=1 … inSafe=true … atCannon=false … ballsFired=0 ai=0 climbOwnerOnly=false`, with hp at max.
       - O3, from the pier, not aboard:
         - `Invoke("Respawn", "<name>", 5)` → `Ship_<UserId> berth=5`. Within 1 s the Sea snippet reads `pos=55,200 inSafe=true`;
         - `Invoke("Respawn", "<name>", 8)` → `… berth=8`, with `pos=-105,200`;
         - `Invoke("Respawn", "<name>", 9)` and `Invoke("Respawn", "<name>", 0.5)` → `bad berth`, and the ship is unchanged;
         - `Invoke("Respawn", "<name>", 1)` → `… berth=1`.
       - O4, through the live ShipRegistry. A `require` from execute_luau would be a separate module instance, so the drill uses DevHooks:
         - `Invoke("Mode", x, z)` reads `inSafe=true` at (0,200), (0,-150) and (259,-159);
         - it reads `inSafe=false` at (0,-170), (-25,-300) and (-360,-360).
       - O5, the cannon zone at the berth. Before O5, arm the ball watcher (Server). Then, aboard, run `AgentControl.teleport("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-5.5, 8, -5)))`, the CannonPort1 stand point. This is a reported transport.
         - a. The Cannon prompt read shows `CannonPort1=false` and all four `=false` (the HUD filter: safe water). Run the force-hold. After 2 s the Sea snippet reads `atCannon=false`: the server refused, through `CannonService.inCannonZone`.
         - b. On the Server, move the apron away: `workspace.Map.HarborCove.HarborSafeZone.CFrame = CFrame.new(0, 52, 5000)` (play datamodel only).
           - Within 1 s: `inSafe=false`, and the prompt read shows `CannonPort1=true` (the filter follows InSafeZone).
           - Hold the prompt with InputHoldBegin/End and no force: `atCannon=true`, then `loaded=true` within 2 s. Note `ballsFired`.
           - Fire (the Fire snippet): the next Sea snippet read shows `ballsFired` up by 1. `loaded` reads false only if the read comes within `Cannon.ReloadSeconds` (3 s), so it is not the check.
         - c. Move the apron back to `CFrame.new(0, 52, 120)`.
           - Within 1 s: `inSafe=true`.
           - Wait 3.5 s (`Cannon.ReloadSeconds` is 3): `loaded=true`. Note `ballsFired`.
           - Fire: after 1 s, `loaded=true` and `ballsFired` unchanged. The server refused a Fire inside safe water.
         - d. LeaveCannon (the Fire snippet with `LeaveCannon`): `atCannon=false`.
       - O6 (Server): `game.ReplicatedStorage:SetAttribute("ServerMode", "Harbor")`, `task.wait(0.2)`, then read it: `OpenSea`. The console shows exactly one `Main: ServerMode is fixed at boot; restoring OpenSea`. `Invoke("Mode")` still reads `order=1,2,5,6,7,8,3,4`.
       - O7: every Sea snippet read shows hp at max, and the Fight snippet's `explosions=0`.
       - Stop play; confirm Edit; clear `DevServerMode` and `DevSeedJson`.
     - A miss is HIGH: for the luau-scripter in O1-O2 and O4-O6; for the world-builder on a berth pivot (O3) or a zone read (O4).
  5. **ui-designer** (CLAUDE.md step 4b): a read-only judgement. M5a changes no ScreenGui, button, label or text; HudController changes one filter expression. Expect `UI DESIGNED: 0` and no issue.
  6. **roblox-playtester**, with the Tags table and these expectations:
     - **Test 1:** 39 scripts. `ServerScriptService.Services.MatchmakingRules` is a ModuleScript with `--!strict` and substance.
     - **Test 3:** 7 remotes, unchanged.
     - **Test 4:**
       - 306 Workspace parts;
       - `HarborCove.Pier2` and `Pier3` hold 6 PierSections each;
       - the Berth5-8 pivots match the World Layout table;
       - HarborSafeZone's size, position and flags;
       - 0 colliding course-buoy parts;
       - the ShoreStep and ShoreStub sizes;
       - 1 SpawnLocation, unchanged.
     - **Test 6:**
       - tags Berth 8, Gangplank 8, Interactable 21, SafeZone 1, BankZone 1, Buoy 9 and CameraPoint 5;
       - Balance holds BerthCount 8, both berth orders, `Server.OpenSeaEnabled == false` and `Dev.StudioServerMode == "Harbor"`, and has no `World.BerthOrder`.
     - **Test 8:** with no Dev attribute, the server boots clean: `ServerMode` Harbor, `ServerModeReason` StudioDefault, and no `ShipRegistry:` warn.
  7. **computer-player**, two calls, each after the render gate:
     - a. **Call H,** the unseeded M1 + Fight regression: cycle 13's call 3 without its L8-L11 block and ladder log.
       - It proves the course with non-colliding buoys, and the Harbor cannon rule.
       - The quality gate needs `Level completed: yes` with `CourseComplete == true` and `ShipsSunk >= 1`.
       - Every `steer … gate` result reads `recoveries=0`. After any call whose result reads `recoveries` above 0, the computer-player runs the pin read (Server) at once and reports its output. A course-buoy name in it is HIGH for the world-builder; any other name goes to the architect as a note.
     - b. **Call O,** "Open Sea foundations walkthrough (M5a, cycle 14)", verbatim.
       - The Game Master sets `DevServerMode = "OpenSea"` and `DevSeedJson = P` in Edit first, and clears both after `PLAY SESSION STOPPED: yes`.
       - The quality gate needs `Level completed: yes` with the proof read.
     - Treasure Part A and Charts Part A do not run: no cargo, bank, chart or guide code changed. A code or world change made after a drill re-runs that drill first.
  8. **Game Master:**
     - **Pre-flight additions:**
       - re-run D0: `parts=306 prompts=28 | Berth=8 Gangplank=8 Interactable=21 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false` (dev includes DevServerMode);
       - W1 reads `lanes=clear` and `courseBuoysColliding=0`;
       - mirror-gate PASS with no S0-S3;
       - the grep finds `OpenSeaEnabled = false` in Balance.
     - **After STAGED:** run `node T-Interactive/pipeline/foreman.mjs schema-snapshot --stage-version <n> --staged-commit <the cycle-14 mirror commit>`. For an unchanged hash it may write nothing; say so.
     - **Buglist:** no change (M5a folds no bug).
     - **next_planned:**
       - Drop these rows whole:
         - the "M5 Open Sea: StealService with releasePart, …" row;
         - the "M5: per-isle charts (…); the Chart chest as stealable cargo." row. It is folded into M5e and M5f, and Chart chests are personal, so never stealable;
         - the "M5: AI patrol avoidance (bug #29) …" row, folded into M5f.
       - In the "From the M2 Build Order …" row, "per-player practice ships (M5)" becomes "per-player practice ships (Harbor mode only; never on an open-sea server)".
       - Add six rows, in order:
         - "M5b Harbors and friends (friends routing, Aiden's hard requirement; dark on live servers until M5g: while Server.OpenSeaEnabled is not true outside Studio, the three remotes refuse after the rate limit, route returns Stay, and no MemoryStore, teleport or friends call is made): MatchmakingRules.route (pure decision table), MatchmakingService, TeleportPort (the only TeleportService caller; a recording Studio fake with failure injection), FriendsPort (IsFriendsWithAsync; a Studio fake from an Edit-only DevFriendsJson), HarborRegistry (MemoryStore hash map HoldFastHarbors_v1, one u_<userId> key per player in a harbor, behind a Memory adapter; the second store module, with reviewer sign-off and a decisions.md entry), PlayerData.beginHandoff/endHandoff (the lock is kept across a teleport), Voyage_Request / Harbor_FriendHint / Harbor_Join with full validation, derived graduation, a VoyageBoard with a one-time icon intro, and a CrewGui voyage and friends panel. Proof: the route table drill, fake-port and handoff drills, and the Harbor regression. Write M5g's step-by-step live script with each step's proving read, and at staging file it under waiting_on_aiden."
         - "M5c Steal (Studio synthetic rivals, both sides): StealRules (pure) + StealService keyed by a thief key; CargoService.grabFromRack (victim fields, originUserId kept as the victim's, the stow-anchor reset); ShipRegistry.releasePart; the shield at the first grab; value-conserving salvage (BankService.salvage); the thief's bank writing doubloons and stats.robberies only; the let-go rule, with StealService.letGo before CargoService.clear in Main's leave; a cargo-only splash; personal chests never stealable; ship-level Protected with the open-sea bank decrement; HullService rules 2-3 for player-vs-player hits outside SafeZones (no PvP sink credit); StealPrompt checks (aboard the victim's deck, a server raycast, MaxActivationDistance 6, the SafeZone margin); a NotOwnShip prompt filter; DevHooks SpawnRival / RaidMe / RivalLetGo / RivalBank / RivalCarrier, Studio only, with the both-sides proof in the Steal rules."
         - "M5d Crews: CrewService.shipFor / canCommand replacing the owner checks (about 35 call sites); pick-from-list invites; the captain banks, with the split rounding rule (floor per member, remainder to the captain, unwritable members skipped with a notice); the crew-hop lock; a ShipId player attribute for the three clients that hard-code Ship_<UserId>; crews in OpenSea and for graduated players only. A two-client StudioTestService / Party Simulator probe only with Aiden's OK."
         - "M5e Open-sea world and load: the water and wall expansion (existing walls tagged HarborWall and destroyed at boot on open-sea servers; 4 FillBlocks, 4 seabed tiles, 8 walls); OpenSeaBounds back to {±1800, -2800} with a 200-stud boot assert; OutpostEast/West with LandingId-scoped bank volumes and their own SafeZone aprons (zone blocks written first); IsleNorth/IsleEast with per-isle ChestSpawn pools (IsleId) and landings or an explicit swim-only decision; OpenSeaCamera; Charts.BeaconMaxStuds by mode; the Shipwright and Charts open-sea decision; a DevHooks GhostFleet load drill whose Stats become the evidence for gate #9."
         - "M5f Depth and live-ops: Content.RenownTiers (derived from stats.valueBanked) and the badge; TideEvents (Golden Tide on spawn chests only, with Bank.MaxPayout re-derived; Convoy Day AI merchants capped at the isle rate, and the Ai.MaxShips decision); CannonTypes (loadout.cannonType); per-isle charts; AI patrol avoidance (#29)."
         - "M5g Live enablement (Aiden's gates), in order: a reviewed change sets Server.OpenSeaEnabled true in a build staged only to the Private stage; Aiden runs the live multi-account friends and teleport test there (party join, a friend's harbor, a graduated visit, an ungraduated follow, a failed teleport, the lock handoff on HoldFastPlayer_v1) and sets Max Players; a fail reverts the flag in the next build. Going public (live_publish) only after a pass."
     - **decisions.md:**
       - M5 is sliced M5a-M5g, and M5a is dark foundations.
       - No public server runs the open sea before friends routing passes Aiden's live test. `Server.OpenSeaEnabled` is false in every build before M5g. M5g sets it true only in a Private-stage build, where Aiden tests, and live_publish needs that pass. Every reviewer greps the flag.
       - M5b's routing code is dark on live servers while the flag is off.
       - The server mode is fixed at boot and cached by ShipRegistry. Studio reaches the open sea through the Edit-only DevServerMode; there is no runtime mode switch.
       - The harbor's SafeZone is the separate HarborSafeZone apron; the BankZone keeps its box and tag.
       - Course buoys no longer collide (this reverses cycle 4's "buoy pins stay by design").
       - Each mode has its own berth order.
       - OpenSeaBounds equals HarborBounds until M5e.
       - An open-sea server has no practice ship.
       - The shore steps narrow and gain stubs.
       - Later-slice design fixed now: routing on join, and the lock kept across a teleport (M5b); graduation derived, never stored (M5b); one registry key per player in a harbor (M5b); the steal economy decisions, including originUserId kept as the victim's (M5c).
       - Rejected: listed in this report's DECISION SUMMARY.
     - **waiting_on_aiden:** add the cycle-14 entry (WAITING ON AIDEN).
     - **ROLLBACK line:** "git revert --no-edit 716aa20..<last cycle-14 commit>. This reverts every cycle-14 commit; 716aa20, the cycle-13 v158 record, stays. In Studio (Edit):
       - destroy HarborCove.Pier2, Pier3, Berth5-8, LampPost5-8 and HarborSafeZone, and Shore.BeachUnderPier2, BeachUnderPier3 and ShoreStubWest1-3/East1-3 (85 parts);
       - restore ShoreStepWest/East1..3 to Size (100,51|50|49,4) at (∓90, -22.5|-23|-23.5, 242|238|234);
       - set CanCollide true on the 16 course-buoy Float and Lamp parts;
       - destroy ServerScriptService.Services.MatchmakingRules, and re-sync the 7 changed scripts from the reverted mirror.

       No data step: no schema, saved-field or Content change. Restoring v158 in Version History also reverts the team's working place (HOLD FAST); that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
  - **M5b** Harbors and friends (dark on live servers): friends routing with Studio fakes, the lock-keeping handoff, derived graduation, the VoyageBoard.
  - **M5c** Steal, proven from both sides against Studio synthetic rivals.
  - **M5d** Crews.
  - **M5e** The open-sea world (outposts, isles, walls, water) and the load drill for gate #9.
  - **M5f** Renown, tides, Convoy Day, cannon types, per-isle charts, patrol avoidance.
  - **M5g** Live enablement: `OpenSeaEnabled` on in a Private-stage build, Aiden's live friends test and the server size there, then live_publish only after a pass.
>>>>>>> REPLACE

### P57 — Part Budget: Shore row
<<<<<<< FIND
| Shore [M1] | 30 | Seabed 1, shore steps 6, beach 4, cove arms 2 x 4, edge walls 4, boulders 6, ShoreCamera 1 |
=======
| Shore [M1; cycle 14 +8] | 38 | Seabed 1, shore steps 6 (x ±(120..140) from cycle 14), beach 4, cove arms 2 x 4, edge walls 4, boulders 6, ShoreCamera 1; [cycle 14] BeachUnderPier2/3 2, ShoreStubWest1-3/East1-3 6 |
>>>>>>> REPLACE

### P58 — Part Budget: loose objects
<<<<<<< FIND
| Runtime loose objects at peak | 288 | rack chests 10 ships x 6 x 2 = 120, carried 16 x 2 = 32, floating loot 20 x 2 = 40, isle chests 6 x 2 = 12, cannonballs 24, hole patches 10 x 6 = 60 |
=======
| Runtime loose objects at peak | 312 | rack chests 10 ships x 6 x 2 = 120, carried 16 x 2 = 32, floating loot 20 x 2 = 40, isle chests 18 x 2 = 36 (cycle 14 correction: 6 live chests per isle pool on 3 isles at M5e; 12 before), cannonballs 24, hole patches 10 x 6 = 60 |
>>>>>>> REPLACE

### P59 — Part Budget: HarborCove additions
<<<<<<< FIND
| HarborCove additions [M3 5, M4 1, cycle 12 2, M5 78, M6 5] | 91 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; ChartBoard (Board, Frame) [cycle 12]; Pier2 39 (6 sections 18, Berth5-6 14, 2 lamps 6, BeachUnderPier2 1) + Pier3 39 (the same, Berth7-8); ShopStall |
=======
| HarborCove additions [M3 5, M4 1, cycle 12 2, M5a 77, M6 5] | 90 | FigureheadDisplay (Plinth, PlinthTrim, 3 figureheads); BankZone; ChartBoard (Board, Frame) [cycle 12]; [cycle 14, M5a] Pier2 38 (6 sections 18, Berth5-6 14, LampPost5-6 6) + Pier3 38 (the same, with Berth7-8 and LampPost7-8) + HarborSafeZone 1 (BeachUnderPier2/3 moved to the Shore row); ShopStall |
>>>>>>> REPLACE

### P60 — Part Budget: walls and seabed
<<<<<<< FIND
| Seabed tiles and edge walls [M5] | 7 | 4 seabed tiles replace 1 (+3); 8 edge walls replace 4 (+4) |
=======
| Seabed tiles and edge walls [M5e] | 12 | cycle 14 re-spec: the existing Seabed and 4 edge walls stay, so Harbor servers keep them. M5e adds 4 new seabed tiles and 8 new open-sea walls (+12). The 3 HarborWall-tagged walls are destroyed at boot on open-sea servers only |
>>>>>>> REPLACE

### P61 — Part Budget: reserve
<<<<<<< FIND
| Reserve | 246 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (252 before cycle 12's ChartBoard and DigSpots; 254 before cycle 11's IsleLanding; 257 before cycle 9's SparringWaters) |
=======
| Reserve | 210 | live-ops rows, box-spec drift in the voxel-kit task, world-piece union fallbacks (246 before cycle 14's re-spec: Shore +8, HarborCove additions −1, isle chests +24, walls +5; 252 before cycle 12's ChartBoard and DigSpots; 254 before cycle 11's IsleLanding; 257 before cycle 9's SparringWaters) |
>>>>>>> REPLACE

### P62 — Part Budget: total line
<<<<<<< FIND
The total is 2800 of the 2800 budget, including the 246 reserve. The hard limit is 3000. Generated meshes: 0.
=======
The total is 2800 of the 2800 budget, including the 210 reserve (246 before cycle 14). The hard limit is 3000. Generated meshes: 0. Per-player practice ships are Harbor-mode only: 8 more in the open sea would add about 1,432 and break the hard limit.
>>>>>>> REPLACE

### P63 — Part Budget: M5a slice
<<<<<<< FIND
**Post-Charts LOW batch slice (cycle 13):**
=======
**M5a slice (cycle 14):**
- **Workspace in Edit:** 306 BaseParts: 221, plus Pier2 38, Pier3 38, HarborSafeZone 1, BeachUnderPier2/3 2 and ShoreStub 6. The world-builder reports `TOTAL PART COUNT: 306 / 320`.
- **ServerStorage:** unchanged. Sloop 179, LootModels 6, ShipParts 6, ProjectileParts 2.
- **Runtime peak:**
  - a harbor with four berths: 306 + 4 × (180 + 12 + 2) + 179 + 24 + 4 × 6 + 4 + 12 + 40 = 1,365;
  - the Studio-only open sea with eight berths and no AI: 306 + 8 × 194 + 24 + 8 × 6 + 12 + 40 = 1,982 of 2,800.
- The 2,800 total holds, with the reserve at 210.

**Post-Charts LOW batch slice (cycle 13):**
>>>>>>> REPLACE

### P64 — Walkthrough preamble: cycle 14
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 13 (Post-Charts LOW batch).**
=======
## PLAY-TEST WALKTHROUGH
**Cycle 14 (M5a Open Sea foundations).** The quality gate runs, in the order Build Order "M5a Open Sea foundations (cycle 14)" gives:
- the Game Master's D0, W1, M1 and M2 (Edit);
- sessions H and O;
- computer-player call H: the unseeded M1 + Fight regression, which proves the course with non-colliding buoys (`recoveries=0` on every gate steer);
- computer-player call O: "Open Sea foundations walkthrough (M5a, cycle 14)", at the end of this section.

The cycle's goal and proof are call O's. Treasure Part A and Charts Part A do not run.

**Cycle 13 (Post-Charts LOW batch).**
>>>>>>> REPLACE

### P65 — The M5a walkthrough, and the Risk Areas additions
<<<<<<< FIND
## Risk Areas
- **HIGH: walking on a moving deck (re-decided in cycle 4, bug #14).**
=======
### Open Sea foundations walkthrough (M5a, cycle 14)
**Goal:** on an open-sea server (in Studio, `ServerStorage.DevServerMode = "OpenSea"`), sail your ship out of the harbor's safe water and fire a cannon. Inside the safe water the cannon stays closed.

**Proof** (the Sea snippet, Server). In one read taken within 2 s of step 7:
- `mode=OpenSea` (Main writes it);
- your ship's `inSafe=false` (ShipController writes it);
- `atCannon=true`;
- `ballsFired` is at least 1 more than in the step-6 read. The ServerStorage attribute `DrillBalls` counts every ball ProjectileService parents to Workspace.Projectiles, and an open-sea server has no AI ship, so every ball is yours.
- `loaded=false` corroborates the shot only if the read lands within `Cannon.ReloadSeconds` (3 s). It is not required.

**Setup** (Game Master, before the call):
- the helpers are installed;
- in Edit, `DevServerMode = "OpenSea"` and `DevSeedJson = {"tutorialComplete":true,"fightComplete":true}`;
- the render gate has passed;
- right after join, before step 1, whoever started the session runs the ball watcher (Server) once;
- the round budget is 40 and the wall clock 35 min.

**Controls:**
- E for prompts: BoardPrompt, HelmPrompt, CannonPrompt;
- the helm buttons under `PlayerGui.ShipHud` (SailUp among them), and `AnchorButton`;
- `LeaveHelmButton` or Space;
- F or `PlayerGui.ShipHud.CannonPanel.FireButton`, and `LeaveCannonButton`;
- the steering chunk, a designed test transport, with `MODE = "isle"`. After FightComplete the compass points at Treasure Isle.

**Hazards per zone:**
- `Workspace.Map.HarborCove`: none.
- `Workspace.Map.BuoyCourse`: from cycle 14 the buoys do not stop ships, so sailing through one is expected.
- The open water: the out-of-bounds turn at z -900. The walkthrough's route never reaches it.
- Falling into the water is harmless: climb your ladder (ClimbPrompt).

**Steps:**
1. Spawn at `Workspace.Map.HarborCove.HarborSpawn`. Expect the Sea snippet `mode=OpenSea reason=StudioAttribute berth=1 … inSafe=true anchorDown=true sail=0 … atCannon=false … ballsFired=0 ai=0 climbOwnerOnly=false`, with hp at max.
2. Walk the Berth1 gangplank (or use the Berth1 BoardPrompt), then take the helm with the HelmPrompt (E). Expect `AtHelm == true`.
3. Run the Cannon prompt read (Client). Expect all four `=false`: the HUD filter hides the cannons in safe water.
4. Sail out:
   - Press AnchorButton. Wait until the Sea snippet reads `anchorDown=false` (`Anchor.RaiseSeconds`).
   - Press the SailUp helm button once. Expect `sail=1`.
   - Run the steering chunk with `MODE = "isle"`. Call it again on `timeout`, and run the Sea snippet after each call.
   - Stop when the snippet reads `inSafe=false` with z below -180 (the apron ends at z -160). Press AnchorButton and wait for `speed` below 1.
5. Run the Cannon prompt read again. Expect all four `=true`.
6. Take the cannon:
   - Leave the helm with LeaveHelmButton, following the Controls retry rule (#46).
   - Walk to CannonPort1's stand point with character_navigation: ship-local (-5.5, 8, -5) through `hull.CFrame:PointToWorldSpace`.
   - Press E on `Workspace.Ships.Ship_<UserId>.CannonPort1`'s CannonPrompt. Expect `atCannon=true`, then `loaded=true` within 2 s. Note `ballsFired`.
7. Press F, or click FireButton. Within 2 s, the Sea snippet must read `ballsFired` above its step-6 value, with `atCannon=true`, `inSafe=false`, and your ship's `shipHp` and hp unchanged. This is the proof.
8. Click LeaveCannonButton. Stop play (`start_stop_play`, `is_start: false`) and confirm Edit.

**Abort if** the build is broken, not the player:
- `mode` is not OpenSea at step 1 (a setup error: report it to the Game Master);
- an `Ai_` ship exists;
- `inSafe` still reads nil 5 s after step 1 (the writer is missing);
- the ship stays at `speed=0` for 20 s with `anchorDown=false` and `sail` at 1 or more;
- the helm or the CannonPrompt is refused with the cue shown.

Ball watcher (Server; play datamodel only; Studio drills only; idempotent):
```lua
local SS = game:GetService("ServerStorage")
if SS:GetAttribute("DrillBalls") == nil then
	SS:SetAttribute("DrillBalls", 0)
	workspace.Projectiles.ChildAdded:Connect(function()
		SS:SetAttribute("DrillBalls", (SS:GetAttribute("DrillBalls") or 0) + 1)
	end)
end
return "watching " .. tostring(SS:GetAttribute("DrillBalls"))
```
A ball lives about 0.65 s at pitch 0 (about 0.45 s of flight, plus `Cannon.ImpactHoldSeconds` 0.2), so a live count of Workspace.Projectiles cannot prove a shot. The watcher's count can.

Sea snippet (Server):
```lua
local RS = game:GetService("ReplicatedStorage")
local SS = game:GetService("ServerStorage")
local p = game:GetService("Players"):GetPlayers()[1]
local ships = workspace:FindFirstChild("Ships")
local ship = ships and ships:FindFirstChild("Ship_" .. p.UserId)
local ai = 0
if ships then for _, s in ships:GetChildren() do if string.sub(s.Name, 1, 3) == "Ai_" then ai += 1 end end end
local hum = p.Character and p.Character:FindFirstChildOfClass("Humanoid")
local seat = hum and hum.SeatPart
local loaded = if seat and seat.Name == "CannonSeat" and seat.Parent then tostring(seat.Parent:GetAttribute("Loaded")) else "-"
local ladder = ship and ship:FindFirstChild("LadderPort")
local climb = ladder and ladder:FindFirstChild("ClimbPrompt")
local pos = if ship then string.format("%.0f,%.0f", ship.HullRoot.Position.X, ship.HullRoot.Position.Z) else "-"
return string.format("mode=%s reason=%s berth=%s pos=%s inSafe=%s anchorDown=%s sail=%s speed=%.1f atCannon=%s loaded=%s ballsFired=%d ai=%d climbOwnerOnly=%s shipHp=%s hp=%s/%s",
	tostring(RS:GetAttribute("ServerMode")), tostring(RS:GetAttribute("ServerModeReason")),
	tostring(ship and ship:GetAttribute("BerthIndex")), pos, tostring(ship and ship:GetAttribute("InSafeZone")),
	tostring(ship and ship:GetAttribute("AnchorDown")), tostring(ship and ship:GetAttribute("SailNotch")),
	(ship and ship:GetAttribute("Speed")) or 0, tostring(p:GetAttribute("AtCannon") == true), loaded,
	SS:GetAttribute("DrillBalls") or 0, ai, tostring(climb and climb:GetAttribute("OwnerOnly")),
	tostring(ship and ship:GetAttribute("HullHealth")), if hum then tostring(hum.Health) else "-", if hum then tostring(hum.MaxHealth) else "-")
```
`atCannon` prints `p:GetAttribute("AtCannon") == true`. AtCannon is nil until the first claim: CannonService writes it only in onClaim and onRelease (CannonService.luau:112, :126).

Cannon prompt read (Client):
```lua
local lp = game:GetService("Players").LocalPlayer
local ship = workspace.Ships:FindFirstChild("Ship_" .. lp.UserId)
if not ship then return "no ship" end
local out = {}
for _, d in ship:GetDescendants() do
	if d:IsA("ProximityPrompt") and d.Name == "CannonPrompt" then
		local m = d:FindFirstAncestorWhichIsA("Model")
		table.insert(out, (if m then m.Name else "?") .. "=" .. tostring(d.Enabled))
	end
end
table.sort(out)
return table.concat(out, " ")
```

Force-hold (Client; Game Master drill O5a only). It overrides the cosmetic filter on this client, as an exploiter could, so that the server's refusal is what gets tested:
```lua
local lp = game:GetService("Players").LocalPlayer
local prompt
for _, d in workspace.Ships["Ship_" .. lp.UserId].CannonPort1:GetDescendants() do
	if d:IsA("ProximityPrompt") and d.Name == "CannonPrompt" then prompt = d end
end
local was = prompt.Enabled
prompt.Enabled = true
prompt:InputHoldBegin()
task.wait(prompt.HoldDuration + 0.1)
prompt:InputHoldEnd()
return "was=" .. tostring(was)
```

Fire snippet (Client; the path FireButton uses). Replace `Fire` with `LeaveCannon` to leave:
```lua
local RS = game:GetService("ReplicatedStorage")
RS.Remotes.Cannon_Command:FireServer(require(RS.Shared.Config.Content).CannonCommandIndex.Fire)
return "sent"
```

Pin read (Server; call H, after any steer result with `recoveries` above 0):
```lua
local h = workspace.Ships["Ship_" .. game.Players:GetPlayers()[1].UserId].HullRoot
local t = {}
for _, p in workspace:GetPartBoundsInRadius(h.Position, 30) do
	if p.CanCollide and not p:IsDescendantOf(h.Parent) and not p:IsA("Terrain") then table.insert(t, p:GetFullName()) end
end
return table.concat(t, ",")
```

Call H is the M1 walkthrough, then the Fight walkthrough, unseeded, with no Dev attribute. Its proof is `CourseComplete == true`, then `ShipsSunk >= 1`.
- Every `steer … gate` result reads `recoveries=0`.
- On any recovery, the computer-player runs the pin read at once. A course-buoy name in its output is HIGH for the world-builder; any other name goes to the architect as a note.

## Risk Areas
- **HIGH [cycle 14]: the open sea going public before friends routing is proven live.**
  - Mitigation:
    - `Balance.Server.OpenSeaEnabled = false` keeps every live server a Harbor, and `MatchmakingRules.modeFor` returns Harbor unless the flag is exactly true (drill M1);
    - M5b's routing code is dark on live servers while the flag is off;
    - the reviewer greps the flag every cycle: false before M5g, and true only in an M5g-or-later build staged to a Private universe;
    - decisions.md records the rule;
    - only M5g flips it, in a Private-stage build, where Aiden runs the live test. live_publish needs that pass, and a fail reverts the flag.
  - Going public stays live_publish.
- **MEDIUM [cycle 14]: a DevServerMode left set.**
  - Main reads it only under `IsStudio()`, and modeFor ignores it on a live server (M1 row 7).
  - D0's `dev=0` is a pre-flight check, so a stale attribute never ships in a Path B publish.
- **MEDIUM [cycle 14]: server size while the open sea is off.**
  - Every server is a Harbor, with 4 berths. A 5th player gets HarborFull and no ship.
  - The cycle-14 WAITING ON AIDEN entry asks for Max Players of 4 or less before any public launch. With the open sea on, 8 is recommended.
- **MEDIUM [cycle 14]: fewer shore exits.**
  - The steps shrink from 100-stud to 20-stud fronts. The stubs beside Pier1 and the ReturnButton cover a swimmer.
  - The M1 overboard step climbs the ship's ladder, so the tutorial is unaffected.
  - Watch call H; a need for more stubs goes to next_planned.
- **LOW [cycle 14]: buoys no longer collide.**
  - This reverses cycle 4's pin-by-design. The GateTriggers still count gates, and raycasts still see the buoys.
  - Proof: call H, with `recoveries=0` and the pin read on any recovery.
- **LOW [cycle 14]: the Studio-only open sea is incomplete by design.**
  - It has no practice ship, and the Shipwright and Charts refuse outside Harbor mode, as built.
  - An unseeded player there cannot finish the fight chain. M5b routes ungraduated players to a harbor, and the open-sea drills use seed P. M5e decides the Shipwright and Charts.
- **LOW [cycle 14]: Pier2/3 in a harbor.**
  - A kid who walks onto an empty pier gets the guide trail drawn straight to Pier1's shore end (GuideTrailRules knows only Pier1).
  - It is reachable only by choice, through the beach. A Pier2/3 entry row can come with a later guide touch.
- **LOW [cycle 14]: the InSafeZone lag.**
  - The HUD filter follows a 5 Hz attribute, and CannonService checks fresh.
  - A prompt may show or hide 0.2 s late at the apron edge, and the server refuses a Fire inside.
- **HIGH: walking on a moving deck (re-decided in cycle 4, bug #14).**
>>>>>>> REPLACE

### P66 — Risk Areas: the sink rule stays
<<<<<<< FIND
It is recorded as M4 kindness in decisions.md, and M5 floats cargo on an OpenSea sink.
=======
It is recorded as M4 kindness in decisions.md. [cycle 14] It stays the rule in every mode. Floating a sunk rack would make sinking the best way to steal, so that variant is a later, separately reviewed decision (`Steal.SinkFloatsCargo`, false).
>>>>>>> REPLACE

### P67 — Mobile Checklist and WAITING ON AIDEN
<<<<<<< FIND
  - Workspace holds 221 parts in Edit.

## WAITING ON AIDEN
- None (cycle 13, Post-Charts LOW batch). Nothing in the batch
=======
  - Workspace holds 221 parts in Edit.

- [x] M5a (cycle 14):
  - No button is added. Open-sea cannons use the existing CannonPrompt (a tap, or the ActionButton) and FireButton.
  - Harbor swimmers leave by the shore steps at x ±(120..140), the stubs at x ±(38..42), their ship's ladder, or the ReturnButton.
  - Workspace holds 306 parts in Edit, and 1,365 at the four-berth harbor peak.

## WAITING ON AIDEN
Cycle 14 (M5a) raises one entry:
- { "gate": "studio_ui", "ask": "Server size, an addendum to #9 (no action while HOLD FAST stays Private): until the open sea is switched on for the public (after your live friends test in M5g), every server is a harbor with 4 berths, so Game Settings > Places > Max Players must be 4 or less before any public launch, or a 5th player gets no ship; once the open sea is on, 8 (one ship per berth) is the recommendation, and more only when crews can seat the extra players. A survey's read-only Studio read showed Players.MaxPlayers 60.", "since": "2026-09-30" }

For Aiden's information (not a gate yet):
- The live multi-account friends and teleport test is M5g's gate. It runs on the Private stage in a build with the open-sea switch on, and only a pass lets live_publish be asked.
  - The M5b cycle writes a step-by-step script. Each step names the read that proves it: `ServerMode`/`ServerModeReason` on the destination, the player's `DataState`, the PeekStore lock owner and save count, and the `Ui_Notify` after a failed teleport.
  - The Game Master files it when M5b is staged.
  - It needs a second, friended account with access to the Private place.
- M5d (crews) proposes a two-client StudioTestService / Party Simulator probe. It changes the one-client testing rule, so it runs only if you say yes.

Cycle 14 needs no other gate:
- nothing is sold, priced, random-for-money or tradeable;
- no universe or Studio menu action is needed;
- staging uses the existing Path B flow (Aiden's Alt+P).

Cycle 13 (Post-Charts LOW batch) raised none. Nothing in the batch
>>>>>>> REPLACE

### P68 — Gate #9 note
<<<<<<< FIND
- #9 (studio_ui). Its 16 players / 8 ships still holds: Pier1-3 give 8 berths, and 8 ships fit the budget with the accepted unions.
=======
- #9 (studio_ui). Its 16 players / 8 ships still holds: Pier1-3 give 8 berths, and 8 ships fit the budget with the accepted unions. Cycle 14 adds the addendum entry above:
  - until the open sea is on for the public, every server is a 4-berth harbor, so Max Players must be 4 or less before any public launch;
  - with the open sea on, 8 is recommended;
  - 16 only once crews can seat the extra players;
  - M5e's GhostFleet drill gives the load evidence.
>>>>>>> REPLACE

### P69 — Sources
<<<<<<< FIND
Sources:
- Cycle 9 (TYPE B re-check, 2026-09-26):
=======
Sources:
- Cycle 14 (TYPE B re-check and M5 facts, 2026-09-30):
  - [Teleport between places (Roblox docs)](https://create.roblox.com/docs/projects/teleport)
  - [Memory stores (Roblox docs)](https://create.roblox.com/docs/cloud-services/memory-stores)
  - [Sea of Pirates](https://www.roblox.com/games/128963148353888/Sea-of-Pirates)
  - [Tradelands](https://www.roblox.com/games/198116126/Tradelands)
  - [Ship. (AGE OF STEEL)](https://www.roblox.com/games/72782079601798/Ship)
  - [Jailbreak Cargo Ship (Fandom)](https://jailbreak.fandom.com/wiki/Cargo_Ship)
- Cycle 9 (TYPE B re-check, 2026-09-26):
>>>>>>> REPLACE

### P70 — Files read
<<<<<<< FIND
Files read (cycle 9):
=======
Files read (cycle 14):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md (header, changelog 13, Service Architecture, Scripts Detail M5 and CannonService/HullService, Data Flow, Config, Player Data, Monetization, World Layout (Shore, HarborCove, OpenSea), Tags, Connection Point, Script Modifications head, Progression Arc, Build Order cycle 13 and M5, Part Budget, the M1 walkthrough hazards and steering chunk, Risk Areas, Mobile Checklist, WAITING ON AIDEN, Sources)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\state.json
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\stylua.toml
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\ (Main, Balance, ShipRegistry, ShipController, CannonService, AiShipService, ShipMath, ProjectileService, CargoService clear/pickup; HudController and PlayerData in part; greps across all for AtCannon, originUserId, AnchorDown)
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md

Files read (cycle 9):
>>>>>>> REPLACE

### P71 — Tags: Interactable zone text
<<<<<<< FIND
HarborCove Bollards (4, +4 at M5)
=======
HarborCove Bollards (8 from cycle 14: Berth1-8; 4 before)
>>>>>>> REPLACE

### P72 — M1 walkthrough hazard: swimmer exits
<<<<<<< FIND
swim to `Workspace.Map.Shore.ShoreStepWest3` or `ShoreStepEast3` (top 1 above the water, at x ±(40..140), z 232..236), or use the ReturnButton.
=======
swim to `Workspace.Map.Shore.ShoreStubWest3` or `ShoreStubEast3` (top 1 above the water, at x ±(38..42), z 232..236; from cycle 14, beside Pier1's berths), or `ShoreStepWest3` / `ShoreStepEast3` (x ±(120..140) from cycle 14; x ±(40..140) before), or use the ReturnButton.
>>>>>>> REPLACE

### P73 — M1 walkthrough hazard: buoys no longer pin
<<<<<<< FIND
- `Workspace.Map.BuoyCourse`: open water. Hitting a cove arm or a buoy stops the ship; steer away.
  - A ship steering at the next gate's centre from near a passed gate can pin its bow (20 wide) on that gate's buoy. In round 2 it pinned on Gate2 BuoyRight (-10,0,-200) on the way to Gate3.
  - `Speed` then reads 0 with the sails set, and the steering chunk turns away after 2 s. This is not a bug.
=======
- `Workspace.Map.BuoyCourse`: open water. Hitting a cove arm stops the ship; steer away.
  - [cycle 14] Course buoys no longer collide, so sailing through one is expected. Before cycle 14, a ship steering at the next gate's centre from near a passed gate could pin its bow (20 wide) on that gate's buoy (round 2: Gate2 BuoyRight (-10,0,-200), on the way to Gate3).
  - A pin can now happen only on a cove arm or the pier. `Speed` then reads 0 with the sails set, and the steering chunk turns away after 2 s.
  - Every gate-mode steer result should read `recoveries=0`. On a recovery, run the pin read (Open Sea foundations walkthrough). A course-buoy name in it is HIGH for the world-builder.
>>>>>>> REPLACE

### P74 — Risk Areas: the course pin line
<<<<<<< FIND
A passed gate's buoy can pin the bow; the chunk turns away after 2 s.
=======
Before cycle 14 a passed gate's buoy could pin the bow. From cycle 14 the course buoys do not collide, so only the pier or an arm can pin, and the chunk still turns away after 2 s.
>>>>>>> REPLACE

### P75 — Build Order Hold row: the reserve figure
<<<<<<< FIND
×8 at peak, from the 246 reserve (252 before cycle 12's ChartBoard and DigSpots));
=======
×8 at peak, from the 210 reserve (246 before cycle 14; 252 before cycle 12's ChartBoard and DigSpots));
>>>>>>> REPLACE

=== DECISION SUMMARY ===
**The slice: M5a "Open Sea foundations", dark.**

Every live server stays a Harbor (`Server.OpenSeaEnabled = false`). The open sea can be reached only in Studio, through the Edit-only `ServerStorage.DevServerMode`. Main reads it once at boot through the new pure `MatchmakingRules.modeFor`, and ShipRegistry caches the result. M5a adds:
- Pier2 and Pier3 with Berth5-8, cloned from Pier1's box-checked pieces;
- the separate `HarborSafeZone` apron (x ±260, z -160..400);
- narrower shore steps plus six stubs;
- non-colliding course buoys;
- one berth order per mode;
- the open-sea cannon zone: ShipRegistry.inSafeZone, CannonService.inCannonZone, the InSafeZone attribute, and the HudController filter;
- no practice ship on an open-sea server;
- OpenSeaBounds held at HarborBounds until M5e;
- DevHooks `Mode` (with optional x, z for the live inSafeZone), and `Respawn` with a berth index.

In numbers: 85 parts (306 in Workspace), 1 new script (39), 0 remotes, and PlayerSchema byte-identical.

**How it is proven,** all solo:
- D0, W1 (with a guarded lane sweep), and the pure M1/M2 drills on clones;
- session H (Harbor: mode, berth order, no warns);
- session O (open sea): the mode, berths 5 and 8, live inSafeZone reads through DevHooks, the prompt and Fire refused and then allowed by moving the apron (counted by a durable ball watcher), and the mode freeze;
- computer-player call H (the M1 + Fight regression, `recoveries=0`, and the pin read on any recovery);
- computer-player call O (sail out of safe water and fire; the proof is `ballsFired` up by 1 or more with `atCannon=true` and `inSafe=false`).

**The build that stages** keeps M1-M4 and Charts working for a solo player.

**Friends routing** lands in M5b, the next slice. M5b is dark on live servers: its three remotes refuse, route returns Stay, and it makes no MemoryStore, teleport or friends call. It is proven in Studio there with a pure route table and fakes for teleports, friends and the registry, plus handoff drills. It is proven live in M5g by Aiden's multi-account test on the Private stage.

**The rule, in M5g order:**
1. A reviewed change sets `OpenSeaEnabled` true in a build staged only to the Private stage. roblox-publisher's pre-flight refuses a non-Private stage universe.
2. Aiden runs the live test there.
3. live_publish can be asked only after a pass, and a fail reverts the flag.

Every reviewer greps the flag: false before M5g, and true only in a Private-staged M5g-or-later build. No public player meets the open sea before friends routing is proven live.

**Later slices, in order** (one next_planned row each):
- **M5b** Harbors and friends (dark on live servers).
- **M5c** Steal, proven from both sides with Studio synthetic rivals.
- **M5d** Crews.
- **M5e** The open-sea world and the load drill for #9.
- **M5f** Renown, tides, cannon types, per-isle charts, patrol avoidance.
- **M5g** Live enablement: the flag on in a Private-stage build, then Aiden's live test and the server size, then live_publish only after a pass.

**Rejected survey proposals, with reasons:**
- **Survey 1: an OpenSea sink floats the rack, in M5a.** It would make sinking the best way to steal (survey 3, HIGH #8). The M4 hold and restore stays in every mode; `Steal.SinkFloatsCargo` stays false pending a separate review.
- **Survey 1: releasePart and the pure CombatRules/StealRules in M5a.** Deferred to M5c. With no caller in M5a they would be dead code, and the rules must be judged against their real call sites.
- **Survey 1: payout rounding, the MaxPayout assert and the graduation write in BankService.credit, in M5a.** Deferred:
  - graduation is derived and never written (M5b), so no writer changes;
  - rounding lands with the modifiers that need it (M5c/M5f).
- **Survey 1: the SafeZone tag on the HarborCove BankZone.** Rejected for the separate apron (survey 4 HIGH #3):
  - cannon reach is about 198 studs, and the BankZone ends at the cove mouth;
  - growing the BankZone would widen banking and the harbor-moored board.
- **Survey 1: knockback through a client impulse.** Rejected: the splash is cargo-only. Any avatar push would be Aiden's questionnaire gate (#6/#7).
- **Survey 1 / survey 3: keep `originUserId` as the "current owner" (the thief) after a grab.** Rejected: CargoService's victim-only float (:329) and clear's floating sweep (:1012) key on it. The grab keeps it as the victim's, and `stolenFromUserId` plus the holder carry the rest.
- **Survey 2: routing as the first slice (S1).** Rejected as the order, not the content:
  - it needs the mode resolver and berth order first;
  - its PlayerData handoff deserves its own focused review;
  - it lands as M5b, the very next slice.
- **Survey 2: drop `Dev.StudioServerMode`.** Kept as the fallback, matching the DevDataMode pattern.
- **Survey 2: `Balance.World.OpenSeaEnabled`.** Renamed `Balance.Server.OpenSeaEnabled`, beside `OpenSeaMaxShips`.
- **Survey 2 / survey 1: "the switch flips only after the live test".** Amended per verifier 1. With the switch off, no live open-sea server exists, so the live test could not exercise open-sea routing. The switch goes on first in a Private-stage build, and live_publish waits for the pass.
- **Survey 3: the whole steal layer as slice 1.** Too big for one cycle, and it needs the mode and world foundations first. Its decisions are adopted as M5c design now (Steal rules, Config).
- **Survey 3: a runtime `SetServerMode` DevHook.** Rejected:
  - ClimbPrompt OwnerOnly, the berth and the practice ship are fixed at spawn and boot, so a mid-session flip leaves stale state;
  - the Edit attribute is read once at boot instead.
- **Survey 3: the VoyageBoard and intro in slice 1.** Moved to M5b, with the voyage choice they serve.
- **Survey 4: shore steps with no replacement exits.** Amended: six 4-stud stubs at x ±(38..42) keep a harbor swimmer's way out beside Pier1.
- **Survey 4: OpenSeaCamera in slice 1.** Deferred to M5e, when the OpenSea folder exists.
- **Survey 2: a StudioTestService / Party Simulator multi-client probe.** Deferred to M5d, and only with Aiden's OK: it changes a hard testing constraint. It is now listed for Aiden's information.
- **Survey 1: raise MaxPayout to 3600.** Deferred to M5f: Golden Tide's row decides it, and the tide applies to spawn chests only.

**Verifier findings (20), each checked against the files:**
1. HIGH, the live rule was unsatisfiable. **Accepted.** The ordered M5g gate is in P9, P22, P33, P54 Balance, P55, P56 (reviewer, decisions, next_planned, M5g lines), P65 and P67. One correction: Foreman's stage guard covers only Path A, and HOLD FAST stages by Path B (Alt+P). So the Private guarantee cited is roblox-publisher's pre-flight "stage universe still Private" (CLAUDE.md) and HOLD FAST being Private.
2. and 13. HIGH, the racy `balls` count. **Accepted and merged:**
   - verified: ProjectileService.luau:92-93 destroys a ball `Cannon.ImpactHoldSeconds` after impact;
   - one idempotent `ServerStorage.DrillBalls` watcher replaces both proposals;
   - `loaded` is also dropped from the required proof, because `Cannon.ReloadSeconds` is 3 (Balance.luau:406) and a separate read can land after the reload. O5c's durable negative check is `ballsFired` unchanged.
3. MEDIUM, M5b's dark rule. **Accepted** (P22, P24 as check 2 of each row, P56 M5b row).
4. MEDIUM, the rollback range. **Accepted:** `716aa20..<last cycle-14 commit>`.
5. LOW, stale buoy-pin lines. **Accepted:** P73 (M1 hazards, lines 10105-10107) and P74 (Risk Areas). P72 also fixes the stale x ±(40..140) swimmer exit in the same hazards block (line 10099).
6. LOW, the mode not strictly fixed. **Accepted:** ShipRegistry caches `_bootMode` at the top of init. Main.server.luau:120-168 confirms step 4 runs before `ShipRegistry.init()`, the first init. ShipRegistry headroom becomes 54 → 59.
7. LOW, the strict narrowing in devRespawn. **Accepted,** written as an explicit `berth :: number` after the type guard.
8. LOW, a StyLua line over 100 columns. **Accepted** (stylua.toml: column_width 100, tabs). The Main warn line (about 104 columns) is also shortened, and the new CannonHud comment is split.
9. LOW, the dead `ShipRegistry.berthOrder` export. **Accepted:** removed.
10. LOW, the stolen-chest ownership semantics. **Accepted:** originUserId stays the victim's (CargoService.luau:329, :1012; no other script reads it), letGo runs before clear in Main's leave, and the thief's bank credits doubloons and robberies only.
11. LOW, the registry key shape. **Accepted:** one `u_<userId>` key per player in a harbor.
12. HIGH, `atCannon` nil before the first claim. **Accepted and verified:** CannonService.luau:112 and :126 are the only writers. The snippet prints `== true`.
14. MEDIUM, call H's buoy check was unobservable. **Accepted:** `recoveries=0` is expected (architecture.md:10080 prints it), and a pin read follows any recovery. The computer-player runs the read itself, so no mid-call hand-off is needed.
15. MEDIUM, the steal proof from both sides. **Accepted** as M5c design (P27, next_planned). How the splash search admits the Studio dummy is left to the M5c cycle.
16. LOW, O4 used a separate module instance. **Accepted:** `Invoke("Mode", x, z)` reads the live ShipRegistry.
17. LOW, W1 threw on a missing berth. **Accepted:** the loop is guarded and reports `N:missing`.
18. LOW, the anchor-then-sail order in call O. **Accepted.** The Sea snippet gains `anchorDown` and `sail`; the ship attributes are AnchorDown and SailNotch (ShipRegistry.luau:217-219).
19. LOW, the MemoryStore isolation claim was uncited. **Accepted:** Memory stores docs cited (P22, P69, Sources).
20. LOW, half-filed Aiden items. **Accepted:** M5b writes the live script with a proving read per step, and the M5d probe is listed for Aiden.

No verifier finding is rejected.

**Not verified by the architect** (no Studio access): the survey Studio reads (MaxPlayers 60, the wall and water extents, SafeZone 0 in Edit, the Sloop prompt LOS, 16/16 colliding course-buoy parts). Each one the design depends on is proved again by D0, W1 or a session-O drill before it matters.

=== WAITING ON AIDEN ===
- { "gate": "studio_ui", "ask": "Server size, an addendum to #9 (no action while HOLD FAST stays Private): until the open sea is switched on for the public (after your live friends test in M5g), every server is a harbor with 4 berths, so Game Settings > Places > Max Players must be 4 or less before any public launch, or a 5th player gets no ship; once the open sea is on, 8 (one ship per berth) is the recommendation, and more only when crews can seat the extra players. A survey's read-only Studio read showed Players.MaxPlayers 60.", "since": "2026-09-30" }

Sources:
- [Teleport between places (Roblox docs)](https://create.roblox.com/docs/projects/teleport)
- [Memory stores (Roblox docs)](https://create.roblox.com/docs/cloud-services/memory-stores)
- [Sea of Pirates](https://www.roblox.com/games/128963148353888/Sea-of-Pirates)
- [Tradelands](https://www.roblox.com/games/198116126/Tradelands)
- [Ship. (AGE OF STEEL)](https://www.roblox.com/games/72782079601798/Ship)
- [Jailbreak Cargo Ship (Fandom)](https://jailbreak.fandom.com/wiki/Cargo_Ship)

PATCHES COMPLETE