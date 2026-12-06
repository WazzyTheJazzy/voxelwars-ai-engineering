=== CYCLE 18 PATCHES ===

### P1 — Header echo and cycle-18 summary
<<<<<<< FIND
Cycle: 17 | Studio: 65a174e4-3cc7-4d74-a5f4-3691a4e4eda8 (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-017/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5c Steal" (cycle 17), plus bug #55's fix.
=======
Cycle: 18 | Studio: 0ea5a4f3-07ad-4595-a0f9-bf19b33eabea (place "HOLD FAST", placeId 111785691949117) | Report path: gamemaster/reports/cycle-018/roblox-architect.md
Architecture: gamemaster/architecture.md | Task: TYPE B "M5 Open Sea", slice "M5c2 Splash and chase" (cycle 18). This revision makes the victim's counterplay build-ready as slice **M5c2**. It is written against the cycle-17 mirror at a4da3e6 (47 scripts, 11 remotes), which is staged as v210 (2026-10-07; roblox-publisher verify IDENTICAL). The schema baseline is v2 36631f4f719c5d56.

M5c2 stays dark on live servers. While `Balance.Server.OpenSeaEnabled` is false, every live server is a Harbor. On a Harbor server:
- Crew_Splash is rate-limited and then dropped: its handler returns at `_live` and writes nothing.
- Steal_State is never sent.
- StealView returns before any wait, connection, bind or GUI write, and its three GuiObjects stay hidden.
- Every M4 stow, bank and sink path behaves exactly as today. The new CargoService tests are reached only by stolen items.

M5c2 adds:
- Remotes 12 and 13:
  - `Crew_Splash`: client → server, no payload.
  - `Steal_State`: server → one client. It carries the owner's shield deadline, Protected, voyages left and chase uid.
- StealService:
  - the splash search (first victim only, with a lead-point second try) and the owner-only push;
  - the respawn grace;
  - the ProtectedVoyages and ProtectedShot toasts;
  - the Studio RivalCarrier dummy, built before its grab.
- StealRules: `splashMiss`, `stowTravelOk` and `targetGraced`.
- CargoService:
  - `grabbedAt`, on stolen items only, and the stolen-stow travel floor;
  - `stolenCarriedFrom` and `splashLetGo`;
  - an OpenSea sink that sends stolen rack chests home as held data;
  - the Studio-only `devSynthItem` and `devSynthHold`.
- `HullService.devSink` (Studio only).
- Main: two remotes and three DevHooks ops.
- Config: `Balance.Splash` (7 rows), four Steal rows, three Dev rows, Messages 44-45 and `Content.StealHints`.
- The new `StarterPlayerScripts.StealView` and three GuiObjects: `ShipHud.SplashButton`, `ShipHud.ShieldBadge` and `StarterGui.ChaseMarker`.

Two decisions:
- A shield bought with a second account is accepted.
- Bug #61 is not folded in, because it is visible on Harbor.

Counts: 0 parts; 48 scripts (1 new, 7 changed); 13 remotes; no schema change. The decisions are in the changelog, "Cycle 18 (M5c2 Splash and chase, TYPE B)".

Cycle 17's revision: TYPE B "M5 Open Sea", slice "M5c Steal" (cycle 17), plus bug #55's fix.
>>>>>>> REPLACE

### P2 — Changelog list in the header
<<<<<<< FIND
M5b2 Party routing (cycle 16) and M5c1 Steal (cycle 17) are in the changelog.
=======
M5b2 Party routing (cycle 16), M5c1 Steal (cycle 17) and M5c2 Splash and chase (cycle 18) are in the changelog.
>>>>>>> REPLACE

### P3 — Slice line
<<<<<<< FIND
Slice: M5c1 Steal (cycle 17; TYPE B "M5 Open Sea"; code, config and docs only, no world or template change; dark on live servers)
=======
Slice: M5c2 Splash and chase (cycle 18; TYPE B "M5 Open Sea"; code, config, GUI and docs only, no world or template change; dark on live servers)
>>>>>>> REPLACE

### P4 — Originality source
<<<<<<< FIND
Originality source: online. Cycle 17 ran the brief TYPE B re-check on 2026-10-07 (a web search plus the Cargo Pirates game page) and adds one row: Cargo Pirates [BETA], a team round game.
=======
Originality source: online. Cycle 18 ran the brief TYPE B re-check on 2026-10-08: a web search plus the Classic Pirates game page, which shows no active servers. It adds one row, Classic Pirates. M5c2 builds the counterplay to the steal that the hook names. It is dark on live servers and changes no title, icon, keyword or zone layout. Cycle 17 ran the brief TYPE B re-check on 2026-10-07 (a web search plus the Cargo Pirates game page) and adds one row: Cargo Pirates [BETA], a team round game.
>>>>>>> REPLACE

### P5 — Part budget marker
<<<<<<< FIND
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 16; D0 parts=306). Cycle 17 (M5c1) adds 0 parts in Workspace and 0 in ServerStorage.
=======
PART BUDGET: 2800 (hard limit 3000; actual before this cycle 306 in Workspace (state.json stats.total_parts 306 after cycle 17; D0 parts=306). Cycle 18 (M5c2) adds 0 parts in Workspace and 0 in ServerStorage. The new GuiObjects are 0 parts. The Studio-only RivalCarrier dummy is built at run time, in drills only, one at a time: an R15 of about 15 parts, or a 1-part fallback rig. Cycle 17 (M5c1) adds 0 parts in Workspace and 0 in ServerStorage.
>>>>>>> REPLACE

### P6 — Notes for the Game Master: cycle 18
<<<<<<< FIND
  - **At step 8** the Game Master moves #55 to FIXED, replaces the M5c next_planned row with M5c2, and annotates #7 and #6.
- **Decisions recorded.**
=======
  - **At step 8** the Game Master moves #55 to FIXED, replaces the M5c next_planned row with M5c2, and annotates #7 and #6.
- **Cycle 18 (M5c2 Splash and chase)** (Build Order, "M5c2 Splash and chase (cycle 18)"):
  - **Stage.** v210 (cycle 17) is the current stage. Cycle 18 is staged by a new Path B publish, which roblox-publisher asks for at step 8.
  - **World.** 0 parts anywhere, and the template does not change. The world-builder is not called.
  - **Scripts.** 48 in total:
    - 1 new: `StarterPlayerScripts.StealView`;
    - 7 changed: Balance, Content, StealRules, CargoService, HullService, StealService and Main;
    - byte-identical: PlayerSchema, PlayerData, BankService, ShipRegistry, RateLimiter, HudController, GuideView and ShipHud.UIAnimations.
  - **Remotes and GUI.** 13 remotes (+Crew_Splash, +Steal_State). Three new GuiObjects, all hidden in Edit.
  - **Data.** No schema change.
  - **The Game Master:**
    - runs D0, S1, S1c18, S2c18, the glyph step and the template and clearance reads in Edit;
    - runs the two step-4b capture sessions (U1, U2) for the ui-designer;
    - runs sessions H (Harbor parity), P (Protected view) and SP (splash, chase, floor, sink, grace).
  - **computer-player** runs call H, call T and call SC.
  - **At step 8** the Game Master:
    - removes the M5c2 next_planned row and amends M5d, M5f and M5g;
    - annotates #6 and #35;
    - records the decisions.
- **Decisions recorded.**
>>>>>>> REPLACE

### P7 — Changelog: Cycle 18 section
<<<<<<< FIND
## Cycle 17 (M5c Steal, TYPE B)
This is the fourth slice of M5 "Open Sea".
=======
## Cycle 18 (M5c2 Splash and chase, TYPE B)
This is the fifth slice of M5 "Open Sea". M5c1 passed the quality gate in cycle 17 and is STAGED as v210 (Path B; roblox-publisher verify IDENTICAL; rollback v196). The cycle-17 mirror at a4da3e6 is identical to v210. The slice is next_planned[0], the M5c2 row.

**Sources.** Four surveys were checked against this document, the mirror at a4da3e6, luau-notes and the Roblox docs:
- the server spec against the as-built code;
- platform and testability;
- exploits, privacy and kid safety;
- experience and UI.

A verifier round then checked the draft against the place. Each of its findings is accepted or rejected in the cycle report's decision summary.

The architect has no Studio access. Studio facts are marked "(survey read)" or "(verifier read)", and step 0 measures them again.

**Scope.** Everything in the M5c2 row is built this cycle, and each part has a solo proof. The proofs use local Play, Studio DevHooks rivals, the RivalCarrier dummy, pure tables, the helpers and computer-player. Nothing moves to a later slice.

Two items are added:
- a far-rival drill spawn ("farstarboard", 120 studs abeam);
- an OpenSea sink that sends stolen rack chests home (the exploit survey's K1).

Bug #61 is not folded in, because any fix for it changes the live Harbor HUD. A real two-client splash is L14 of the M5g live script, and it is never quality-gate evidence.

**The rules** (open-sea servers only):
- **Splash** (`Crew_Splash`, no payload). The checks run in this order, all silent:
  1. the rate limit;
  2. `_live`;
  3. the cooldown;
  4. the character guard (alive and not seated);
  5. the caller is outside the grown zone;
  6. the search.
  - **The cooldown.** A press refused for the cooldown never extends it. Every press that passes the cooldown check is charged `Splash.CooldownSeconds − Splash.ServerCooldownSlackSeconds` (4 − 0.5) on the server, hit or miss. The client's own gate stays at the full 4 s, so network jitter never refuses a press the client allowed, and mashing never locks a kid out.
  - **The search.** Each candidate is a carry of a chest whose first victim is the caller (`stolenFromUserId == caller.UserId`; crew means the owner alone until M5d).
    - Candidates come from `CargoService.stolenCarriedFrom` (the real carriers) and, in Studio only, from StealService's own `_rivalCarrier`.
    - `StealRules.splashMiss` judges each candidate from the server's copy of the caller's root and LookVector:
      - the carrier is outside the grown zone;
      - the chest was grabbed at least `Splash.TargetImmunitySeconds` (4 s) ago, measured from `grabbedAt`;
      - the flat distance is at most `Splash.Range` (10);
      - the carrier is inside `Splash.ConeDeg`. That is 120, the full angle, so 60° each side.
    - A candidate that misses on range or cone is judged once more at the lead points. This is inStealReach's rule ("the root or its lead point"; bug #14): each root plus its deck's velocity × `Boarding.LagLeadSeconds`. A victim on a moving deck is then not refused because the server's copy of a root lags. A Studio dummy has no lead.
    - The nearest candidate that passes is chosen.
  - **The let-go** runs in the same frame, with no yield, through the r4 rule (`CargoService.splashLetGo`, which calls letGoCarried). The dummy uses `devSynthLetGo`.
  - **No avatar effect.** Only the chest's weld, pivot and holder change. A real carrier's WalkSpeed returns to the default (endCarry). The burst is client-only particles.
- **Chase uid.** It is the uid of the carry nearest the victim that the same candidate builder finds. Only `carried` counts: a racked chest is answered by its StealPrompt, and a floating chest has its LootBeacon and its toast. A robbed robber never sees the chase, because the key is the first victim.
- **Owner-only delivery: `Steal_State`, the 13th remote.**
  - StealService's Heartbeat (`Steal.CheckHz`, OpenSea only) computes each player's own `(shieldUntil, protected, voyagesLeft, chaseUid)`. It calls `FireClient(player, …)` only on a change, and once at the first tick.
  - `protected` is true only for a writable profile with voyages left, so a loading veteran never sees a badge flash. The server's fail-closed rule is unchanged.
  - The payload is numbers and one boolean, with 0 meaning "none". It names no one.
  - Why not an attribute: it would reach every client.
  - Why not `Ui_Notify`: HudController turns every index into a toast, and CrewController reads any `Ui_Notify` as a voyage answer.
- **Respawn grace** (`Steal.RespawnGraceSeconds` 60). It lives in server memory, keyed by owner.
  - **Armed** by `ShipRegistry.onShipRespawned`, which fires on sink respawns only and is bound after `_live`.
  - **Started** the first tick the respawned HullRoot is outside the grown zone, so a berth respawn never spends it.
  - **While it runs:**
    - the ship takes no player hit (`refused grace`);
    - it shows no StealPrompt, and RaidMe answers `refused protected`;
    - a graced carrier's carry is unanswerable (defence in depth).
  - **It ends** at the owner's own grab, or when the owner's own cannonball touches a player ship. So a graced player never deals hits while immune, and nobody's "shots do nothing".
  - It has no UI this cycle; L14 decides.
- **Stolen-stow travel floor.**
  - `grabbedAt` (os.clock) exists only on stolen items. stampStolen sets it at every grab (re-grabs too), and it is cleared with the stolen fields (releaseStolen and the reclaim).
  - withinStowRange gains one guarded test. It refuses while `elapsed × MAX_TRAVEL_SPEED < flatDistance − Steal.StowTravelSlackStuds`.
    - `MAX_TRAVEL_SPEED` = max(Ship.SailSpeeds) + CharacterWalkSpeed × CarrySpeedFactor = 22 + 12.8 = 34.8 studs/s. That is the fastest an honest body moves (walking on a sailing deck), so an honest kid is never refused.
    - The slack is 16.
  - The floor is 0.69 s at the 40-stud abeam rival, 2.99 s at the 120-stud drill rival and 6.7 s at 250 studs.
  - A refusal is silent. The chest stays carried and answerable. stowSlot is byte-identical.
- **Sink.** At an OpenSea sink's despawn, a stolen chest on the sinking rack becomes held data and lets go at once through letGoInClear: back to its first victim's rack (ChestBack), else it floats outboard of the victim's ship (ChestFloating), else it is lost (the existing held-chest rule).
  - This avoids letGoTarget's drop ray under a sinking hull.
  - The victim's cannon answer can no longer deliver stolen cargo to the thief's berth.
  - Own chests keep the M4 hold.
  - A non-sink despawn (DevHooks Respawn) is unchanged, so cycle 17's TH11 still holds.
- **Toasts** (Messages 44-45; no names):
  - **ProtectedVoyages** "Protected voyages left: {arg} 🛡️". It is sent when the count is first known in a session (`Steal.VoyagesToastDelaySeconds`, 12 s later, after the join toasts), and after each decrease that leaves it above 0 (4 s later, behind Banked). A scheduled toast carries a token, so a Rejoin's `clear` cancels it. BankService stays untouched.
  - **ProtectedShot** "Protected ships can't hit or be hit 🛡️". It goes to the shooter only, only on `refused shooter`, and at most once per `Steal.ProtectedShotToastSeconds` (30). It is never sent because of the target's state, which would reveal who is new.
- **Hint.** While you are Protected, StealView writes `Content.StealHints.EndsProtection` into a shown StealPrompt's ObjectText, on your client only. The server's ObjectText stays "", and the ActionButton keeps "🧰 Grab".
- **A shield bought with a second account is ACCEPTED** (decided).
  - The shield is defensive and moves no value. Fix round 1 already stops laundering and salvage redirection.
  - Ending the shield at a return would punish a real victim who wins his chest back, because a second thief could rob him at once.
  - It stays safe only while `stats.robberies` and `timesRobbed` never feed a tier, renown, reward or board. M5f must hold that, and M5g analytics watches for repeated robberies by the same account pair.

**Live-safety contract.** For each touched Harbor path, the reviewer proves "unchanged" as follows.
1. **CargoService stow.**
   - stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank and onDrop are byte-identical (mirror diff).
   - withinStowRange differs only by two added comment lines, `local grabbedAt = item.grabbedAt`, and the guarded `if grabbedAt ~= nil and not StealRules.stowTravelOk(...) then return false end` block before its unchanged return.
   - A field write matching `item%.grabbedAt%s*=` has exactly 3 sites: stampStolen (`os.clock()`), releaseStolen (nil) and the reclaim (nil). newItem's constructor adds the field `grabbedAt = nil,`. Only stampStolen writes a value, and only grabFromRack (OpenSea) and devSynthGrab (Studio) reach it.
   - Proof: session H's H4 PeekStore delta and computer-player call T (the M4 stow).
2. **CargoService despawn.** onShipDespawning's owner-present loop gains one branch, which needs `isSinking(ship) and item.stolenFromUserId ~= nil`. Harbor never holds a stolen item.
   - Proof: H6 (a Harbor non-sink despawn holds and restores the rack). The Harbor sink case is proven by the reviewer's diff, because SinkOwn answers `dark` on Harbor.
3. **HullService.** applyHit is byte-identical. `devSink` is a new module field that errors outside Studio. Proof: the mirror diff.
4. **StealService.init's Harbor return.**
   - The only new statements above `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then return end` are two config asserts and the `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)` line.
   - onSplash's first two statements are `if not RateLimiter.allow(player, SPLASH_KEY) then return end` and `if not _live then return end`.
   - Every other bind (onShipRespawned, and the Heartbeat with pushStates) stays below the return.
   - Proof: session H's H2 (50 junk fires: no console line, `dark`, no Steal_State event).
5. **Main.** REQUIRED_REMOTES has 13 names, and the DevHooks branch is Studio-only. Proof: playtester Test 8 boots clean.
6. **The new remotes on Harbor.**
   - Crew_Splash is handled as in point 4. The only state a Harbor press writes is RateLimiter's own timestamp, which `RateLimiter.clear` drops on leave.
   - Steal_State has no server handler, as with Harbor_FriendList and Ui_Notify. H2 records what 50 client fires do.
7. **StealView fails closed.**
   - Its first statements wait for `game.Loaded`, then return unless `ServerMode == "OpenSea"`. That comes before any WaitForChild, Connect, BindAction or property write.
   - The Edit state is SplashButton.Visible false, ShieldBadge.Visible false, and ChaseMarker.Enabled false with no Adornee.
   - ShipHud.UIAnimations (byte-identical) wires SplashButton's hover and PressScale on every client. That is cosmetic and invisible while the button is hidden.
   - Proof: H1's StealView read (`bound=false`, `uid=nil`, `hints=[]`, everything hidden), H3 (F does nothing), and no StealView console line.

**Privacy and data.**
- **Delivery.**
  - There is one `Steal_State:FireClient(player, …)` call site. Its payload comes from that player's own key: `_shieldUntil[player.UserId]`, the player's own profile, and `carriesFrom(player.UserId)`.
  - There is no FireAllClients and no new attribute.
  - The chase uid is the victim's own chest. The client resolves it to a chest Base that every client can already see.
- **PlayerSchema** is byte-identical. All new state is server memory: grabbedAt, the grace, the cooldowns, the sent views, the toast tokens and the dummy. No new `PlayerData.update` writer exists. ProtectedVoyages reads the existing `stats.protectedVoyagesLeft`.

**Counts:**
- 0 parts.
- 48 scripts: StealView is new. Balance, Content, StealRules, CargoService, HullService, StealService and Main change.
- 13 remotes.
- Balance:
  - the `Splash` table (7 rows) and `RemoteCooldowns.Crew_Splash`;
  - Steal rows: RespawnGraceSeconds, StowTravelSlackStuds, ProtectedShotToastSeconds and VoyagesToastDelaySeconds;
  - Dev rows: RivalCarrierOffset, RivalCarrierRayStuds and RivalFarAbeamStuds (120).
- Content: Messages 44-45 and the `StealHints` table.
- No schema change.

**Proof:**
- In Edit: D0, cycle 17's S1 (unchanged), S1c18 and S2c18.
- The step-4b capture sessions U1 and U2.
- Sessions H, P and SP.
- computer-player calls H, T and SC.
- mirror-gate PASS: R1 sees StealView fire Crew_Splash, and there are no S0-S3 findings.

**Survey proposals not taken.** The reasons are in the cycle report's decision summary.
- the remote name `Steal_View`, or Crew_Splash used in both directions;
- ending the shield at a return (`_shieldUid`, `onStolenHome`);
- a symmetric grace that blocks the graced shooter, and the onSinking, onShipSpawned and RivalRespawn triggers;
- a grace field in the payload, and a grace badge;
- an unanchored, server-owned dummy;
- a line-of-sight ray, and Range + ServerSlackStuds (the lead-point second try replaces them);
- ConeDeg as a half-angle;
- a 12.8 travel cap, or a slack of 40 or 64;
- a Studio warp op;
- ProtectedVoyages sent from BankService;
- ProtectedShot for the target's state;
- the hint through ActionText;
- a marker on racked or held chests;
- AddPersistentPlayer;
- a list of chase uids;
- folding in #61.

## Cycle 17 (M5c Steal, TYPE B)
This is the fourth slice of M5 "Open Sea".
>>>>>>> REPLACE

### P8 — Originality table row
<<<<<<< FIND
not one central cargo island per round |

Also checked:
=======
not one central cargo island per round |
| Classic Pirates (web search and game page 2026-10-08; no active servers; no visit count shown) | Sink ships and raid forts for gold, then bank it before someone sinks you and takes it all; creatures and cursed enemies; unlock ships and weapons | Sinking never takes cargo, and there is no sink credit. One chest moves at a time, by a hold prompt, under a shield and a pair lock. Banked doubloons and the ship are never lost, new players are Protected, and the victim gets a chest back with a splash | No "Pirates", "Sink", "Raid" or "feared". The icon is one voxel sloop with racked chests | A solo harbor and buoy course first, then outposts with banks; no forts, no creatures |

Also checked:
>>>>>>> REPLACE

### P9 — Originality verdict
<<<<<<< FIND
and its metadata and place structure share nothing with ours.
=======
and its metadata and place structure share nothing with ours. The cycle-18 re-check adds Classic Pirates. The verdict stands: its loss surface is everything you carry when you are sunk, while ours never moves cargo by sinking, and a raided chest can come back.
>>>>>>> REPLACE

### P10 — Content Label: the splash is built
<<<<<<< FIND
  - The splash is decided: cargo-only, with no avatar push. It moves to M5c2 (Data Flow, Crew_Splash).
=======
  - [cycle 18, M5c2; dark until M5g] The splash is cargo-only, with no avatar effect.
    - The server changes only the chest's weld, pivot and holder.
    - The burst is client-side particles only: no Explosion, impulse, velocity, Health write or state change.
    - The chase marker is a gold 🧰 disc that only the robbed player sees. It shows no name and leaves no lingering mark.
    - The Studio RivalCarrier dummy is anchored, non-colliding, nameless and drill-only.
>>>>>>> REPLACE

### P11 — Service tree: HullService
<<<<<<< FIND
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking; [cycle 17] rules 2-3 through StealService's PvP decider (OpenSea only)
=======
    HullService             (ModuleScript) [M2]  health, holes, water, repair, bail, sinking; [cycle 17] rules 2-3 through StealService's PvP decider (OpenSea only); [cycle 18] the Studio-only devSink
>>>>>>> REPLACE

### P12 — Service tree: CargoService
<<<<<<< FIND
[r3] letGoUnanswerable, the Studio synthetic carry; writes Carrying, CargoCount, CargoValue
=======
[r3] letGoUnanswerable, the Studio synthetic carry; [cycle 18, M5c2] grabbedAt and the stolen-stow travel floor, stolenCarriedFrom, splashLetGo, the OpenSea sink let-go of stolen rack chests, Studio devSynthItem/devSynthHold; writes Carrying, CargoCount, CargoValue
>>>>>>> REPLACE

### P13 — Service tree: StealRules
<<<<<<< FIND
    StealRules              (ModuleScript) [cycle 17, M5c1]  pure: grabRefusal, holdOk, hitAllowed, shipOpen, isProtected, payoutPercent, thiefPayout, salvageOf, bankSplit, tierOf (0 until M5f)
=======
    StealRules              (ModuleScript) [cycle 17, M5c1]  pure: grabRefusal, holdOk, hitAllowed (+targetGraced, cycle 18), shipOpen, isProtected, payoutPercent, thiefPayout, salvageOf, bankSplit, tierOf (0 until M5f); [cycle 18] splashMiss, stowTravelOk
>>>>>>> REPLACE

### P14 — Service tree: StealService
<<<<<<< FIND
    StealService            (ModuleScript) [cycle 17, M5c1]  OpenSea only: the runtime StealPrompt on RackBase.StealPoint, the grab checks and server hold timing, the shield and Protected (server memory), the pair lock, the PvP decider, the let-go on a landed hit; Studio-only DevHooks rivals; [M5c2] the splash
=======
    StealService            (ModuleScript) [cycle 17, M5c1]  OpenSea only: the runtime StealPrompt on RackBase.StealPoint, the grab checks and server hold timing, the shield and Protected (server memory), the pair lock, the PvP decider, the let-go on a landed hit; Studio-only DevHooks rivals; [cycle 18, M5c2] Crew_Splash (connected on every server, refused unless _live), the first-victim splash search, the owner-only Steal_State push, the respawn grace, ProtectedVoyages/ProtectedShot, the Studio RivalCarrier
>>>>>>> REPLACE

### P15 — Service tree: remotes
<<<<<<< FIND
    Crew_Splash             (RemoteEvent) [M5c2]  not created in cycle 17 (R1: created in the same build as its handler)
=======
    Crew_Splash             (RemoteEvent) [cycle 18, M5c2]  fired only by StealView (SplashButton, key F); StealService's handler is connected on every server
    Steal_State             (RemoteEvent) [cycle 18, M5c2]  server -> client only (FireClient to the one player, StealService); no OnServerEvent handler
>>>>>>> REPLACE

### P16 — Service tree: ShipHud elements
<<<<<<< FIND
    DropButton              (TextButton) [M4]  drops a carried chest (the ReturnButton slot)
=======
    DropButton              (TextButton) [M4]  drops a carried chest (the ReturnButton slot)
    SplashButton            (TextButton, Visible false) [cycle 18]  the splash (LeaveHelmButton slot); StealView is its only gameplay writer (UIAnimations adds hover and PressScale)
    ShieldBadge             (Frame, Visible false) [cycle 18]  your Protected count and raid shield; StealView only
>>>>>>> REPLACE

### P17 — Service tree: ChaseMarker
<<<<<<< FIND
  VoyageBeacon              (BillboardGui, ResetOnSpawn false, Enabled false) [cycle 15]  the "⛵" landmark over the VoyageBoard (session-scoped intro); driven by CrewController; 0 parts
=======
  VoyageBeacon              (BillboardGui, ResetOnSpawn false, Enabled false) [cycle 15]  the "⛵" landmark over the VoyageBoard (session-scoped intro); driven by CrewController; 0 parts
  ChaseMarker               (BillboardGui, ResetOnSpawn false, Enabled false) [cycle 18]  the gold 🧰 disc over your raided chest while it is carried; adorned only by StealView on the victim's client; 0 parts
>>>>>>> REPLACE

### P18 — Service tree: StealView
<<<<<<< FIND
  ChartController           (LocalScript) [cycle 12]  drives ChartBeacon from ChartState, ChartPoint and DataState; no remote, never a prompt
=======
  ChartController           (LocalScript) [cycle 12]  drives ChartBeacon from ChartState, ChartPoint and DataState; no remote, never a prompt
  StealView                 (LocalScript) [cycle 18, M5c2]  fails closed unless ServerMode is "OpenSea": Steal_State, SplashButton (+F), ShieldBadge, ChaseMarker, the local StealPrompt hint, the client-only burst
>>>>>>> REPLACE

### P19 — Scripts Detail: StealService and StealView
<<<<<<< FIND
  - The full code is in Script Modifications, "Cycle 17". The splash is M5c2.
=======
  - The full code is in Script Modifications, "Cycle 17".
  - [cycle 18, M5c2] The splash, the owner-only Steal_State push, the respawn grace and the Studio RivalCarrier are in Script Modifications, "Cycle 18".
- **StealView** [cycle 18, M5c2] (LocalScript, StarterPlayer.StarterPlayerScripts.StealView).
  - Purpose: the steal layer's client half: SplashButton and key F, ShieldBadge, ChaseMarker, the local hint and the burst.
  - Depends on: Remotes.Crew_Splash and Steal_State, Balance (Splash, Steal.ShieldSeconds, Cargo.CarryOffset, Ui), Content.StealHints, the Chest tag, and the chest Base attributes Uid and Holder.
  - It fails closed outside OpenSea and until the first valid Steal_State. It never touches HudController's elements.
  - The full code is in Script Modifications, "Cycle 18", V1.
>>>>>>> REPLACE

### P20 — Data Flow: Crew_Splash and Steal_State rows
<<<<<<< FIND
| Crew_Splash [M5c2; moved from M5c in cycle 17] | RemoteEvent | client -> server | none | rate limit; `Splash.CooldownSeconds`; ServerMode OpenSea; character guard passes; caller and target outside every SafeZone. The server finds the nearest character within `Splash.Range` and `Splash.ConeDeg` of the caller's facing that carries a chest whose first victim (`stolenFromUserId`; cycle 17 fix round 1) is in the caller's crew, is not in the caller's crew, and is past `Splash.TargetImmunitySeconds` | the chest pops out under the let-go rule (Steal rules), and a client-only water burst plays. No avatar push and no damage (cycle 14 decision; any knockback would be Aiden's questionnaire gate) |
=======
| Crew_Splash [cycle 18, M5c2] | RemoteEvent | client -> server | none; every argument is ignored. Only StealView fires it (SplashButton.Activated, the F action) | In order, silent: 1) `RateLimiter.allow(player, "Crew_Splash")` (0.3), connected on EVERY server before StealService.init's Harbor return 2) `if not _live then return end` (a Harbor server stops here) 3) `os.clock() < _splashReadyAt[player]` refuses (`refused cooldown`) without extending it 4) charge `_splashReadyAt = now + Splash.CooldownSeconds − Splash.ServerCooldownSlackSeconds` (3.5 s), so every press from here pays, hit or miss 5) the character guard: alive and `SeatPart == nil` 6) the caller's root is outside every SafeZone grown by `Steal.SafeZoneMarginStuds` 7) the search. Candidates are carries whose chest's first victim is the caller (`stolenFromUserId == player.UserId`; crew = the owner alone until M5d): real carriers from `CargoService.stolenCarriedFrom`, plus, under `RunService:IsStudio()` only, StealService's `_rivalCarrier`. Each is judged by `StealRules.splashMiss`: the carrier root outside the grown zone; `os.clock() − grabbedAt ≥ Splash.TargetImmunitySeconds`; flat distance ≤ `Splash.Range`; inside `Splash.ConeDeg` (the full angle) of the server's copy of the caller root's LookVector. A range or cone miss is judged once more at the lead points (each root plus its deck's velocity × `Boarding.LagLeadSeconds`; the dummy has none). The nearest that passes wins. Nothing passes → `refused <nearest miss or none>` | In the same frame, with no yield: `CargoService.splashLetGo(carrier, uid, player.UserId)` re-checks the carry and its first victim, then runs letGoCarried (r4). The dummy uses `devSynthLetGo(key)`. releaseStolen sends the chest home (ChestBack, else ChestFloating; ChestSlipped to a real carrier). The caller's client plays a particle burst. No avatar is moved, pushed or damaged |
| Steal_State [cycle 18, M5c2] | RemoteEvent | server -> client | server sends `shieldUntil: number` (your own shield deadline in GetServerTimeNow seconds; 0 = none), `protected: boolean` (true only for a writable profile with voyages left), `voyagesLeft: number` (whole; 0 while unknown), `chaseUid: number` (the nearest carried chest whose first victim is you; 0 = none) | There is no OnServerEvent handler (the Harbor_FriendList pattern). StealService fires it only on an open-sea server, only with FireClient to that player, from its Heartbeat, on a change (and at the first tick). StealView checks each field (finite numbers, whole and ≥ 0, and a boolean); a malformed push hides everything | StealView: SplashButton, ShieldBadge, ChaseMarker and the hint |
>>>>>>> REPLACE

### P21 — Data Flow: cycle-18 pushes
<<<<<<< FIND
  - Later pushes:
    - `CrewShipId` [M5d];
    - [M5c2] the chase uid (to the chest's first victim, `stolenFromUserId`, never to a robbed robber; cycle 17 fix round 1), and the owner's own shield and Protected state, each delivered to that one player only. A replicated attribute would tell every client who was robbed and who is new.
=======
  - Cycle 18 (M5c2) pushes:
    - `Steal_State` goes to the one player it concerns: the shield deadline, Protected, voyages left and the chase uid. It is sent only on a change. The chase uid follows `stolenFromUserId`, never a robbed robber.
    - `Ui_Notify` gains ProtectedVoyages (44, arg = the count) and ProtectedShot (45, to the shooter only).
    - No attribute is added. The grace, `grabbedAt`, the cooldowns, the toast tokens and the dummy stay in server memory.
  - Later pushes:
    - `CrewShipId` [M5d].
>>>>>>> REPLACE

### P22 — Steal rules: Protected delivery
<<<<<<< FIND
There is no attribute; M5c2 delivers it to the owner.
=======
There is no attribute. From cycle 18, `Steal_State` delivers it to the owner only (shown only while the profile is writable).
>>>>>>> REPLACE

### P23 — Steal rules: the marker line
<<<<<<< FIND
  - The chest marker and the splash are M5c2.
=======
  - The chase marker and the splash are built in cycle 18 ("Splash and chase", below).
>>>>>>> REPLACE

### P24 — Steal rules: the splash let-go path
<<<<<<< FIND
  - from M5c2, the splash.
=======
  - [cycle 18] the splash: `CargoService.splashLetGo` (the r4 rule) for a real carrier, `devSynthLetGo` for the Studio dummy;
  - [cycle 18] an OpenSea sink of the thief's ship, for every stolen chest on its rack. The chest goes as held data through letGoInClear ("a sink").
>>>>>>> REPLACE

### P25 — Steal rules: stowed and sink
<<<<<<< FIND
- **Stowed by the thief:** the chest stays stolen on the thief's rack until it is banked. A sink holds the chest with its fields and restores it, and the thief's leave sends it back to the victim.
=======
- **Stowed by the thief:** the chest stays stolen on the thief's rack until it is banked. The thief's leave sends it back to the victim. [cycle 18] So does an OpenSea sink of the thief's ship: back on the victim's rack, else floating outboard of the victim's ship, else lost when the victim has no ship. A non-sink despawn (DevHooks Respawn) still holds the chest and restores it with its fields.
>>>>>>> REPLACE

### P26 — Steal rules: sink exception
<<<<<<< FIND
  - A sink keeps the rack in every mode (the M4 hold and restore).
=======
  - A sink keeps the rack in every mode (the M4 hold and restore). [cycle 18] The exception: on an OpenSea sink, a stolen chest on the sinking rack lets go to its first victim. Harbor never holds one.
>>>>>>> REPLACE

### P27 — Steal rules: synthetic victim note
<<<<<<< FIND
The RivalCarrier dummy comes with the splash in M5c2.
=======
[cycle 18] The RivalCarrier dummy (RaidMe "carry") is the splash and chase target in Studio.
>>>>>>> REPLACE

### P28 — Steal rules: the Splash and chase block
<<<<<<< FIND
  - personal chests. The Gift and Chart chests are marked `personal` at placeOnRack (stowGift, stowChart), because a claimed daily reward must never be lost.

## Config (Balance)
=======
  - personal chests. The Gift and Chart chests are marked `personal` at placeOnRack (stowGift, stowChart), because a claimed daily reward must never be lost.
- **Splash and chase [cycle 18, M5c2]** (open-sea servers only; Data Flow gives the order):
  - **The splash** is the victim's answer to a carry.
    - Only the chest's first victim can splash it, within 10 studs flat, inside a 120° cone of his facing, and at least 4 s after its grab. A range or cone miss gets a second try at the lead points.
    - The cooldown is 4 s on the client and 3.5 s on the server, per evaluated press.
    - Safe water (grown by 40) shelters neither side's splash.
    - It never checks the target's Protected state, shield or grace. Those protect ships and racks, never a stolen carry.
    - A rack chest is never splashable, because the search reads carries only.
  - **The chase** delivers to the first victim only the uid of the nearest carry of his chest. StealView adorns the ChaseMarker to that chest's Base on his client. A robbed robber sees no chase.
  - **The respawn grace** (`Steal.RespawnGraceSeconds` 60; server memory, keyed by owner):
    - a sink respawn arms it;
    - it starts when the ship first leaves the grown zone;
    - it blocks player hits on that ship (`refused grace`) and the ship's StealPrompt;
    - it ends at the owner's own grab or own cannon contact with a player ship.
  - **The stolen-stow travel floor:** `elapsed × 34.8 ≥ flatDistance − Steal.StowTravelSlackStuds`, on stolen items only (`grabbedAt`).
  - **Studio proof:**
    - `RaidMe(name, "carry")`: the RivalCarrier, built before the grab, holds your chest on the rival deck;
    - `SpawnRival(name, 0, "farstarboard")`: the rival spawns at `Dev.RivalFarAbeamStuds` (120);
    - `SinkOwn(name)`;
    - `GraceStart(name, "own"|"rival")` and `GraceEnd(name, "own"|"rival")`;
    - the Steal read gains `graceArmed`, `own/rival.graceLeft`, `splash`, `view`, `carrier`, `cargo.carrying.since` and `cargo.synth[].since`.

## Config (Balance)
>>>>>>> REPLACE

### P29 — Balance: Crew_Splash cooldown row
<<<<<<< FIND
| RemoteCooldowns.Crew_Splash [M5c2] | number | 0.3 | RateLimiter (StealService) | not added in cycle 17 |
=======
| RemoteCooldowns.Crew_Splash [cycle 18, M5c2] | number | 0.3 | RateLimiter (StealService.onSplash, the first call, on every server) | A spam guard only. The game's gap is Splash.CooldownSeconds, charged per evaluated press |
>>>>>>> REPLACE

### P30 — Balance: new Steal rows
<<<<<<< FIND
| Steal.ProtectionToastDelaySeconds / CheckHz [cycle 17] | number | 4 / 4 | StealService, BankService | ProtectionOver waits Ui.ToastSeconds + 1 behind GrabbedChest or Banked. The prompt, Protected and pair-lock refresh, and the carry check (r3), run 4 times a second |
=======
| Steal.ProtectionToastDelaySeconds / CheckHz [cycle 17] | number | 4 / 4 | StealService, BankService | ProtectionOver waits Ui.ToastSeconds + 1 behind GrabbedChest or Banked. The prompt, Protected and pair-lock refresh, and the carry check (r3), run 4 times a second. [cycle 18] The same tick pushes Steal_State and starts graces |
| Steal.RespawnGraceSeconds [cycle 18] | number | 60 | StealService | After a sink, the respawned ship takes no player hit and cannot be robbed for 60 s from the moment it first leaves the grown zone. That is enough to sail 1,300 studs from a camper. The owner's own grab or cannon contact ends it early |
| Steal.StowTravelSlackStuds [cycle 18] | number | 16 | CargoService.withinStowRange (StealRules.stowTravelOk), StealService (boot assert 0 ≤ x < Cargo.MaxStowFromPickupStuds) | The stolen stow needs `elapsed × 34.8 ≥ distance − 16`. 34.8 = max(Ship.SailSpeeds) + CharacterWalkSpeed × CarrySpeedFactor is the fastest a body moves, so an honest kid is never refused. The floor is 0.69 s at 40 studs, 2.99 s at 120 and 6.7 s at 250 |
| Steal.ProtectedShotToastSeconds [cycle 18] | number | 30 | StealService | At most one ProtectedShot per shooter per 30 s. pvpAllowed runs once per ball contact |
| Steal.VoyagesToastDelaySeconds [cycle 18] | number | 12 | StealService | The session's first ProtectedVoyages waits past GiftChest (4 s) and ChartReady (8 s) + Ui.ToastSeconds + 1 |
>>>>>>> REPLACE

### P31 — Balance: Splash table
<<<<<<< FIND
| Splash.Range / ConeDeg / CooldownSeconds / TargetImmunitySeconds [M5c2] | number | 10 / 60 / 4 / 4 | StealService | Cargo-only: a carrier of a chest stolen from your crew ship lets it go. There is no avatar push (cycle 14 decision; KnockbackSpeed is dropped). Not added in cycle 17 |
=======
| Splash.Range / ConeDeg / CooldownSeconds / TargetImmunitySeconds [cycle 18, M5c2] | number | 10 / 120 / 4 / 4 | StealService (StealRules.splashMiss), StealView (cooldown fill, ReadyRing) | Cargo-only: a carry of a chest whose first victim is you lets it go. ConeDeg is the FULL angle (60° each side), which is forgiving for kids on phones, whose characters face their last move. The immunity runs from the chest's grabbedAt. A refused cooldown press never extends the cooldown. There is no avatar push (cycle 14 decision) |
| Splash.ServerCooldownSlackSeconds [cycle 18] | number | 0.5 | StealService (boot assert 0 ≤ x < CooldownSeconds) | The server charges CooldownSeconds − 0.5. The client gates at the full 4 s, so jitter between two presses never refuses one the client allowed |
| Splash.ChaseMarkerMaxStuds / ViewHz [cycle 18] | number | 1000 / 10 | StealView | The marker's MaxDistance sits inside StreamingTargetRadius 1024. StealView redraws the fill, bar, marker and ring 10 times a second |
>>>>>>> REPLACE

### P32 — Balance: Dev rows
<<<<<<< FIND
SpawnRival refuses when a colliding part fills the hull box at the spawn spot |
=======
SpawnRival refuses when a colliding part fills the hull box at the spawn spot |
| Dev.RivalCarrierOffset / RivalCarrierRayStuds / RivalFarAbeamStuds [cycle 18] | CFrame / number / number | CFrame.new(-4, 12, 2) / 12 / 120 | StealService.dev (placeCarrier, devSpawnRival) | Studio only. The RivalCarrier stands on the rival deck (top Y 5, HullRoot-local) below rival-local (-4, 12, 2), found by a 12-stud down ray (Include the rival). That is 6 studs aft of the carrier stand point (-4, 8, -4). "farstarboard" spawns 120 abeam (x 95 from Berth 3; verifier read clear). The travel floor there is 2.99 s. Starboard 150+ hits EastArmLedge, starboard 160 hits EastArmRock, and port 100+ hits WestArmLedge/WestArmRock, so "farport" answers `refused blocked` at Berth 3 |
>>>>>>> REPLACE

### P33 — Content: Messages 44-45 and StealHints
<<<<<<< FIND
    - There is no timer, taunt or "robbed by".
=======
    - There is no timer, taunt or "robbed by".
  44. ProtectedVoyages "Protected voyages left: {arg} 🛡️" [cycle 18, M5c2] (StealService; the owner; arg = protectedVoyagesLeft).
      - It is sent when the count is first known in a session (Steal.VoyagesToastDelaySeconds later), and after each decrease that leaves it above 0 (ProtectionToastDelaySeconds later).
      - It is never sent at 0.
  45. ProtectedShot "Protected ships can't hit or be hit 🛡️" [cycle 18] (StealService). It goes to the shooter only, only when his own protection refused the hit, and at most once per Steal.ProtectedShotToastSeconds.
  - [cycle 18] Rows 44-45 are appended.
    - The glyph is step 0e's choice: 🛡️, else 🛡, else ⭐. S2c18 measures both rows against 338 px.
    - `Content.StealHints = { EndsProtection = "Ends your protection 🛡️" }` is client hint text, which StealView writes locally.
    - No row names a player.
>>>>>>> REPLACE

### P34 — UI Brief: the M5c2 UI
<<<<<<< FIND
- **M5c1 steal UI (cycle 17).** No GuiObject is added and no ScreenGui changes, so there is no ui-designer step.
=======
- **M5c2 splash and chase UI (cycle 18).** The luau-scripter builds these in Edit, hidden.
  - StealView is their only gameplay writer, and it does nothing outside OpenSea.
  - ShipHud.UIAnimations (byte-identical; DescendantAdded) also wires SplashButton's hover tint and its `PressScale` UIScale on every client. That is cosmetic and invisible while hidden. A press briefly scales the button to Ui.ButtonPressScale.
  - The ui-designer polishes the look only, and edits no UIAnimations script.
  - There is no TextBox and no name anywhere. HudController and GuideView are untouched.
  ```
  ShipHud.SplashButton  TextButton Text "", AutoButtonColor false, Pos (0.86,0.44) Size (0.12,0.13), Visible false, BackgroundColor3 #23262A, ZIndex 2
    Corner        UICorner CornerRadius (0.2,0)
    MinTouchSize  UISizeConstraint MinSize (44,44)
    CooldownFill  Frame AnchorPoint (0,1) Pos (0,1) Size (1,1), BackgroundColor3 #2E8BC0, Active false, ZIndex 1   (full = ready)
      Corner      UICorner (0.2,0)
    SplashLabel   TextLabel "🌊 Splash" Size (1,1), BackgroundTransparency 1, ZIndex 2, GothamBold, TextColor3 #FFFFFF, TextScaled
      TextLimits  UITextSizeConstraint MinTextSize 14 MaxTextSize 28
    KeyLabel      TextLabel "F" Pos (0.74,0.04) Size (0.22,0.32), BackgroundTransparency 1, ZIndex 3, Visible false, GothamBold, TextColor3 #FFFFFF, TextScaled   (shown only with a keyboard)
    ReadyRing     Frame Size (1,1), BackgroundTransparency 1, Active false, Visible false, ZIndex 3
      Corner      UICorner (0.2,0)
      ReadyStroke UIStroke Color #FFB43B Thickness 3 ApplyStrokeMode Border
  ShipHud.ShieldBadge   Frame Pos (0.71,0.075) Size (0.085,0.05), Active false, Visible false, BackgroundColor3 #23262A, BackgroundTransparency 0.35   (under DoubloonLabel; x 0.71..0.795)
    Corner        UICorner (0.3,0)
    Glyph         TextLabel "<step-0e glyph: 🛡️ | 🛡 | ⭐>" Size (0.45,1), BackgroundTransparency 1, TextScaled
    CountLabel    TextLabel "" Pos (0.45,0) Size (0.55,1), BackgroundTransparency 1, GothamBold, TextColor3 #FFFFFF, TextScaled   (the voyages left while Protected)
      TextLimits  UITextSizeConstraint MinTextSize 14
    ShieldFill    Frame AnchorPoint (0,1) Pos (0,1) Size (1,0.12), BackgroundColor3 #FFB43B, Active false, Visible false   (drains with the raid shield; no digits)
  StarterGui.ChaseMarker  BillboardGui ResetOnSpawn false, Enabled false, Adornee nil, AlwaysOnTop true, Size {0,56},{0,56}, StudsOffset (0,4,0), LightInfluence 0   (StealView sets MaxDistance = Splash.ChaseMarkerMaxStuds)
    Disc          Frame Size (1,1), BackgroundColor3 #FFD24A   (the disc carries the gold: colour emoji ignore TextColor3, #57)
      Corner      UICorner (0.5,0)
      DiscStroke  UIStroke Color #23262A Thickness 2
    Glyph         TextLabel "🧰" Pos (0.15,0.15) Size (0.7,0.7), BackgroundTransparency 1, TextScaled false, TextSize 32   (the cycle-12 TextScaled lesson)
  ```
  - **SplashButton** shows only while all of these hold:
    - a chase uid is non-zero;
    - the humanoid is alive and not seated;
    - you are not AtHelm or AtCannon;
    - ShipwrightGui, CrewGui and VoyageCurtain are all disabled.

    So it never shares its slot with LeaveHelmButton or LeaveCannonButton.
    - At 844x390 it is 101x51 px, and MinTouchSize keeps it at least 44x44 px.
    - The F action ("HoldFastSplash", ContextActionService) is bound only while the button shows. F is the cannon's Fire key, and the button never shows at a cannon.
    - A press fires Crew_Splash with nothing, starts the local 4 s cooldown and plays a client-only water burst. The client never fires during its own cooldown.
    - A hit is told by the existing ChestBack and ChestFloating toasts. A miss shows no toast.
    - ReadyRing is a cosmetic "in range and facing" cue. It measures to the carrier (the chest's Base × CarryOffset⁻¹).
  - **ShieldBadge** shows while you are Protected (CountLabel = the voyages left) or shielded (ShieldFill drains from the deadline). The respawn grace gets no badge this cycle.
  - **ChaseMarker** is adorned to the Chest-tagged Base whose `Uid` equals the chase uid, while its `Holder` is "carried". It hides when the Base is not streamed in, or when the chest is let go, stowed or banked.
  - **The hint:** while you are Protected, a shown StealPrompt's ObjectText reads `Content.StealHints.EndsProtection` on your client only.
  - **The ui-designer pass** (step 4b) covers these three trees only. It works from the Game Master's step-4b captures (sessions U1 and U2) and judges 844x390 by arithmetic in Edit: Scale × 844/390 plus TextService widths. There is no device emulation. It checks:
    - 44 px;
    - no overlap with CargoLabel, HullGauge, DoubloonLabel or the Toast;
    - the glyph's contrast on its plate;
    - the 🧰 on the gold disc. MCP screen_capture omits BillboardGuis, so the ChaseMarker is judged from the capture-studio.ps1 PNG.

    It never changes Text or Visible, and never edits UIAnimations. Bug #61 is not part of this pass.
- **M5c1 steal UI (cycle 17).** No GuiObject is added and no ScreenGui changes, so there is no ui-designer step.
>>>>>>> REPLACE

### P35 — UI Brief: deferred list is built
<<<<<<< FIND
  - **Deferred to M5c2:**
=======
  - **Deferred to M5c2; built in cycle 18** (see "M5c2 splash and chase UI (cycle 18)" above; the two toasts are Messages 44 and 45):
>>>>>>> REPLACE

### P36 — Signature moment 3: marker line
<<<<<<< FIND
     - there is no avatar push and no red marker. M5c2 adds a gold 🧰 marker over the carried chest and a cargo-only splash.
=======
     - there is no avatar push and no red marker. From cycle 18, the victim alone sees a gold 🧰 disc over the carried chest, and can splash it back (moment 9).
>>>>>>> REPLACE

### P37 — Signature moment 9: the splash
<<<<<<< FIND
     - the VoyageBoard template (world-builder).

## Connection Point
=======
     - the VoyageBoard template (world-builder).

9. **The splash [cycle 18, M5c2; live from M5g].**
   - **Trigger:** you are within 10 studs of the player carrying your chest, facing them, more than 4 s after the grab. You tap "🌊 Splash" (or press F).
   - **What happens:**
     - a burst of water-blue particles plays on your screen;
     - the chest slips from the carrier's hands back onto your rack ("Your chest is back on your ship! 🧰"), or it floats for you;
     - the carrier sees "The chest slipped away 🌊" and does not move;
     - the gold disc goes out.
   - **Aftermath:** your shield keeps running, so the raid cost you nothing.
   - **Built by:** StealService and CargoService (scripter), and StealView (scripter; the look is the ui-designer's).

## Connection Point
>>>>>>> REPLACE

### P38 — Script Modifications: Cycle 18 block
<<<<<<< FIND
## Script Modifications
**Cycle 17** (M5c1 Steal, TYPE B).
=======
## Script Modifications
**Cycle 18** (M5c2 Splash and chase, TYPE B). CURRENTLY = the cycle-17 mirror at a4da3e6 (47 scripts, 11 remotes; staged as v210). Anchors are quoted from that mirror. The cycle-17 section follows, from the next bold "Cycle 17" line.
- **Order:**
  1. In Edit, create `ReplicatedStorage.Remotes.Crew_Splash` and `Steal_State` (RemoteEvent; idempotent; luau-notes' remote chunk).
  2. Balance (B1-B4) and Content (N1-N3).
  3. StealRules (R1-R5).
  4. CargoService (C1-C13).
  5. HullService (H1).
  6. StealService (S1-S21).
  7. Main (M1-M3).
  8. The GuiObjects (UI Brief, "M5c2 splash and chase UI"), with the names given there.
  9. StealView (V1).

  CargoService and StealService take more than three edits each, so the scripter rewrites each whole Source from the mirror, chunked at function boundaries. Every line not named here stays byte-identical. StyLua is the formatter of record.
- **Byte-identical:** PlayerSchema, PlayerData, BankService, ShipRegistry, RateLimiter, HudController, GuideView, GuideTrail, ShipHud.UIAnimations, ShipVisuals, CrewController and every other script not named here.
- **Headroom.** The "Before" column is a survey read with the cycle-8 padding method. The "After" column is an estimate. The reviewer re-measures, and anything below +30 stops the build.

  | Script | Before | After |
  |---|---|---|
  | StealService | +115 | ≈ +78 (37 new top-level locals) |
  | CargoService | +98 | ≈ +97 (MAX_TRAVEL_SPEED) |
  | StealRules | +196 | ≈ +195 (MIN_FLAT) |
  | HullService | +137 | +137 (devSink is a module field) |
  | Main | +127 (one survey read +125) | unchanged |
  | Balance | +195 | +195 |
  | Content | +172 (one survey read +163) | ≈ +171 (StealHints) |
  | HudController | +33 (one survey read +37) | +33 (byte-identical) |
  | GuideView | +9 | +9 (byte-identical) |

  StealView is new, with about 66 top-level locals.

- **B1. Balance header.** After `-- [cycle 17, M5c1] Steal, NewPlayer, RemoteCooldowns.StealPrompt and the Dev rival rows.` add:
  ```lua
  -- [cycle 18, M5c2] Splash, RemoteCooldowns.Crew_Splash, four Steal rows and three Dev rows.
  ```
- **B2. RemoteCooldowns.** After the `StealPrompt = 1.6, -- [cycle 17] …` line add:
```lua
	Crew_Splash = 0.3, -- [cycle 18] a spam guard only; the game's gap is Splash.CooldownSeconds
```
- **B3. Steal and Splash.**
  - After `		CheckHz = 4, -- the prompt, Protected and pair-lock refresh, and the carry check (r3)` add:
```lua
		RespawnGraceSeconds = 60, -- [cycle 18] after a sink, from the first moment the ship is outside the grown zone
		StowTravelSlackStuds = 16, -- [cycle 18] a stolen stow needs elapsed x 34.8 >= distance - this
		ProtectedShotToastSeconds = 30, -- [cycle 18] at most one ProtectedShot per shooter this often
		VoyagesToastDelaySeconds = 12, -- [cycle 18] the session's first ProtectedVoyages waits past the join toasts
```
  - After the `NewPlayer = { … },` table (its closing `	},`) and before `	-- [M3] Studio only, used when ServerStorage has no DevDataMode, …` add:
```lua
	-- [cycle 18, M5c2] The splash (StealService, StealRules.splashMiss) and its client view (StealView). Read
	-- only on an open-sea server; every live server stays a Harbor until M5g.
	Splash = {
		Range = 10, -- flat studs from your root to the carrier's root
		ConeDeg = 120, -- the FULL cone: 60 degrees each side of your facing
		CooldownSeconds = 4, -- per evaluated press, hit or miss; a press refused for it never extends it
		ServerCooldownSlackSeconds = 0.5, -- the server charges CooldownSeconds minus this (jitter never refuses a client-allowed press)
		TargetImmunitySeconds = 4, -- a chest grabbed less than this long ago (grabbedAt) cannot be splashed
		ChaseMarkerMaxStuds = 1000, -- the ChaseMarker's MaxDistance (inside StreamingTargetRadius 1024)
		ViewHz = 10, -- StealView's redraw: the cooldown fill, the shield bar, the marker and the ring
	},
```
- **B4. Dev.** After `		RivalClearanceOffset = CFrame.new(0, 4, 0), -- the box centre, pivot-local` add:
```lua
		RivalCarrierOffset = CFrame.new(-4, 12, 2), -- [cycle 18] RaidMe "carry": the dummy's spot (rival HullRoot-local); a down ray finds the deck
		RivalCarrierRayStuds = 12, -- [cycle 18] that down ray's length
		RivalFarAbeamStuds = 120, -- [cycle 18] SpawnRival "farstarboard" (the travel-floor drill; port 100+ and starboard 150+ hit the cove arms at Berth 3)
```
- **N1. Content header.** After `-- Cycle 17 (M5c1, steal): 7 Messages rows (Raided .. ProtectionOver).` add:
  ```lua
  -- Cycle 18 (M5c2, splash and chase): 2 Messages rows (ProtectedVoyages, ProtectedShot) and StealHints.
  ```
- **N2. Messages.** After `	{ Id = "ProtectionOver", Text = "Your protection is over. Bank often! 🟡" },` add the rows below. Step 0e may replace 🛡️ with 🛡 or ⭐. Whatever it chooses applies in N2, N3 and ShieldBadge.Glyph.
```lua
	-- [cycle 18, M5c2] StealService; the owner only; no names.
	{ Id = "ProtectedVoyages", Text = "Protected voyages left: {arg} 🛡️" },
	{ Id = "ProtectedShot", Text = "Protected ships can't hit or be hit 🛡️" },
```
- **N3. StealHints.** Before `local Content = {` add the table below. Inside the Content table, after `	Voyages = Voyages, -- [cycle 15, M5b]`, add `	StealHints = StealHints, -- [cycle 18, M5c2]`.
```lua
-- [cycle 18, M5c2] Client-only hint text: StealView writes it into a shown StealPrompt's ObjectText on that
-- client only. No names.
local StealHints: { [string]: string } = {
	EndsProtection = "Ends your protection 🛡️",
}
```
- **R1. StealRules header.** After line 4 (`-- each row on a clone in Edit. StealService, CargoService and BankService use it.`) add:
```lua
-- [cycle 18, M5c2] splashMiss (one splash candidate: zone, immunity, range, cone) and stowTravelOk (the stolen
-- stow's travel-time floor); hitAllowed also refuses a graced target (targetGraced).
```
- **R2.** After `local PERCENT_SQUARED = 10000` add:
  ```lua
  local MIN_FLAT = 0.001 -- [cycle 18] studs: a flat vector shorter than this has no direction
  ```
- **R3. HitFacts.**
  - After `	targetProtected: boolean,` add:
    ```lua
    	targetGraced: boolean?, -- [cycle 18] the target's owner is in his respawn grace (nil = no)
    ```
  - After the ShipFacts type add:
```lua
-- [cycle 18, M5c2] One splash candidate, all from the server's copies.
export type SplashTarget = {
	callerPos: Vector3, -- the caller's HumanoidRootPart (or its lead point)
	callerLook: Vector3, -- that root's LookVector (the remote carries nothing)
	targetPos: Vector3, -- the carrier's root (a real carrier, or the Studio RivalCarrier), or its lead point
	targetInZone: boolean, -- the carrier's root is inside a SafeZone grown by Steal.SafeZoneMarginStuds
	sinceGrab: number, -- os.clock() - the chest's grabbedAt
}
```
- **R4. hitAllowed.** Replace `		and not f.targetProtected` with:
```lua
		and not f.targetProtected
		and not f.targetGraced -- [cycle 18]
```
- **R5.** Before `return table.freeze(StealRules)` add:
```lua
-- [cycle 18, M5c2] One splash candidate: nil when the splash lands on it, else the first miss: "zone" (the
-- carrier is in safe water), "immune" (grabbed less than immunitySeconds ago), "range" (flat distance over
-- range) or "cone" (coneDeg is the FULL angle, half each side of the caller's flat facing). Flat (X, Z)
-- vectors throughout; a target closer than MIN_FLAT is in the cone.
function StealRules.splashMiss(
	t: SplashTarget,
	range: number,
	coneDeg: number,
	immunitySeconds: number
): string?
	if t.targetInZone then
		return "zone"
	elseif t.sinceGrab < immunitySeconds then
		return "immune"
	end
	local offset = Vector3.new(t.targetPos.X - t.callerPos.X, 0, t.targetPos.Z - t.callerPos.Z)
	local distance = offset.Magnitude
	if distance > range then
		return "range"
	elseif distance < MIN_FLAT then
		return nil
	end
	local look = Vector3.new(t.callerLook.X, 0, t.callerLook.Z)
	if look.Magnitude < MIN_FLAT or look.Unit:Dot(offset.Unit) < math.cos(math.rad(coneDeg / 2)) then
		return "cone"
	end
	return nil
end

-- [cycle 18, M5c2] The stolen stow's travel-time floor: a body moves at most maxSpeed studs a second (the
-- top sail speed plus a carrier's walk on that deck), so a stow distance studs from the grab point needs
-- elapsed x maxSpeed >= distance - slack. slack covers where the thief stood on each deck.
function StealRules.stowTravelOk(
	distance: number,
	elapsed: number,
	slack: number,
	maxSpeed: number
): boolean
	return elapsed * maxSpeed >= distance - slack
end
```
- **C1. CargoService header.** After `-- letGoInClear. Studio only: devSynthStow racks a synthetic carry on its rival (DevHooks RaidMe "stow").` add:
```lua
-- [cycle 18, M5c2] grabbedAt (os.clock) lives only on stolen items: set by stampStolen at every grab, cleared
-- with the stolen fields. withinStowRange adds the stolen stow's travel-time floor (StealRules.stowTravelOk),
-- reached only when grabbedAt is set. stolenCarriedFrom and splashLetGo serve StealService's splash and
-- chase; an OpenSea sink lets a stolen rack chest go home as held data instead of holding it. Studio only:
-- devSynthItem, devSynthHold (the RivalCarrier).
```
- **C2.** After `local FULL_PERCENT = 100 -- [cycle 17] the payout percent of a chest stolen from a peer` add:
```lua
-- [cycle 18, M5c2] The fastest a body travels: the top sail speed plus a carrier's walk on that deck
-- (22 + 16 x 0.8 = 34.8 studs/s). The stolen stow's floor divides distance by it (StealRules.stowTravelOk).
local MAX_TRAVEL_SPEED = math.max(table.unpack(Balance.Ship.SailSpeeds))
	+ StarterPlayer.CharacterWalkSpeed * Balance.Cargo.CarrySpeedFactor
```
- **C3. CargoItem.** After `	payoutPercent: number?, -- StealRules.payoutPercent, re-stamped at every grab (this thief, this rack owner)` add:
  ```lua
  	grabbedAt: number?, -- [cycle 18] os.clock() at the last grab; non-nil exactly while stolenFromUserId is (stampStolen sets it)
  ```
- **C4.** After the `Watch` type add:
```lua
-- [cycle 18, M5c2] One real carry of a stolen chest (stolenCarriedFrom).
export type StolenCarry = { carrier: Player, uid: number, grabbedAt: number }
```
- **C5. newItem.** After `		payoutPercent = nil,` add `		grabbedAt = nil,`.
- **C6. withinStowRange.** Keep its 3 comment lines. Replace the function with the code below. The old return is the last statement, unchanged.
```lua
-- [cycle 18, M5c2] A stolen chest (grabbedAt set, only by stampStolen) also waits out its travel-time floor.
-- Harbor never sets grabbedAt, so a Harbor stow never reaches the test.
local function withinStowRange(ship: Model, item: CargoItem): boolean
	local pickupPos = item.pickupPos
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	if pickupPos == nil or hullRoot == nil then
		return false
	end
	local grabbedAt = item.grabbedAt
	if
		grabbedAt ~= nil
		and not StealRules.stowTravelOk(
			((hullRoot.Position - pickupPos) * HORIZONTAL).Magnitude,
			os.clock() - grabbedAt,
			Balance.Steal.StowTravelSlackStuds,
			MAX_TRAVEL_SPEED
		)
	then
		return false
	end
	return ((hullRoot.Position - pickupPos) * HORIZONTAL).Magnitude
		<= Balance.Cargo.MaxStowFromPickupStuds
end
```
- **C7. stampStolen.** After `	item.pickupPos = if hullRoot then hullRoot.Position * HORIZONTAL else nil` add:
  ```lua
  	item.grabbedAt = os.clock() -- [cycle 18] every grab, a re-grab too (the travel floor, the splash immunity)
  ```
- **C8. releaseStolen.** After its `	item.payoutPercent = nil` (one tab) add:
  ```lua
  	item.grabbedAt = nil -- [cycle 18]
  ```
- **C9. grabFromRack's reclaim branch.** After `		item.payoutPercent = nil` (two tabs) add:
  ```lua
  		item.grabbedAt = nil -- [cycle 18]
  ```
- **C10. onShipDespawning.** Replace the owner-present branch, from `	if owner and owner.Parent == Players then` through `		_held[owner] = held`, with the code below.
```lua
	if owner and owner.Parent == Players then
		local held = _held[owner] or {}
		local sinking = isSinking(ship) -- [cycle 18] a sink never carries a stolen chest home
		for _, item in items do
			item.model = nil
			setHolder(item, HOLDER_HELD)
			if sinking and item.stolenFromUserId ~= nil then
				-- [cycle 18, M5c2] as held data: home to its first victim's rack (ChestBack), else outboard of
				-- the victim's ship (ChestFloating), else lost (no victim ship). Never the drop ray under a
				-- sinking hull. Harbor never holds a stolen item.
				letGoInClear(item, "a sink")
			else
				table.insert(held, item)
			end
		end
		_held[owner] = held
```
- **C11.** After the `CargoService.letGoUnanswerable` function add:
```lua
-- [cycle 18, M5c2] StealService's splash search and chase (OpenSea only): every real carry of a chest whose
-- first victim is victimKey. A read of _carried only: never a rack, a float, a held list or a synthetic carry.
function CargoService.stolenCarriedFrom(victimKey: number): { StolenCarry }
	local list: { StolenCarry } = {}
	for carrier, item in _carried do
		local grabbedAt = item.grabbedAt
		if item.stolenFromUserId == victimKey and grabbedAt ~= nil then
			table.insert(list, { carrier = carrier, uid = item.uid, grabbedAt = grabbedAt })
		end
	end
	return list
end

-- [cycle 18, M5c2] The splash's let-go of a real carrier's chest, in the search's frame. It re-checks that this
-- carrier still holds this uid and that its first victim is victimKey, then runs letGoCarried (the r4 rule).
-- "back", "floated", "lost", or "none" (nothing changed).
function CargoService.splashLetGo(carrier: Player, uid: number, victimKey: number): string
	local item = _carried[carrier]
	if item == nil or item.uid ~= uid or item.stolenFromUserId ~= victimKey then
		return "none"
	end
	if not letGoCarried(carrier, item) then
		return "lost"
	end
	if item.holder == HOLDER_RACK then
		return "back"
	elseif item.holder == HOLDER_FLOATING then
		return "floated"
	end
	return "lost"
end
```
- **C12. devStealState.**
  - Before its `return {` add `	local carriedAt = if carried then carried.grabbedAt else nil`.
  - In the `carrying` table, after `				percent = carried.payoutPercent,`, add:
    ```lua
    				since = if carriedAt then math.floor((os.clock() - carriedAt) * 10) / 10 else nil, -- [cycle 18]
    ```
  - In each synth row, after `			stolenFrom = item.stolenFromUserId, -- [fix round 1] …`, add:
    ```lua
    			since = if item.grabbedAt then math.floor((os.clock() - item.grabbedAt) * 10) / 10 else nil, -- [cycle 18]
    ```
- **C13.** After the `CargoService.devSynthLetGo` function add:
```lua
-- [cycle 18] Studio only (StealService's RivalCarrier): the synthetic carry of a rival key, or nil. Read only.
function CargoService.devSynthItem(thiefKey: number): CargoItem?
	if not RunService:IsStudio() then
		error("CargoService.devSynthItem is Studio only")
	end
	return _synthCarried[thiefKey]
end

-- [cycle 18] Studio only (RaidMe "carry"): the synthetic carry moves into the RivalCarrier's hands. The old weld
-- goes first, so the pivot moves the chest alone; then a new CarryWeld to holder, at holder x Cargo.CarryOffset.
-- False, with nothing changed, without a carry or a chest.
function CargoService.devSynthHold(thiefKey: number, holder: BasePart): boolean
	if not RunService:IsStudio() then
		error("CargoService.devSynthHold is Studio only")
	end
	local item = _synthCarried[thiefKey]
	local model = if item then item.model else nil
	local base = if item then baseOf(item) else nil
	if item == nil or model == nil or base == nil then
		return false
	end
	destroyChild(base, CARRY_WELD_NAME)
	model:PivotTo(holder.CFrame * Balance.Cargo.CarryOffset)
	local weld = Instance.new("WeldConstraint")
	weld.Name = CARRY_WELD_NAME
	weld.Part0 = holder
	weld.Part1 = base
	weld.Parent = base
	return true
end
```
- **H1. HullService.**
  - After the header line `-- PracticeHits, no ShipsSunk.` add:
    ```lua
    -- [cycle 18, M5c2] devSink (Studio only): StealService's DevHooks SinkOwn.
    ```
  - Before `function HullService.init()` add:
```lua
-- [cycle 18, M5c2] Studio only (StealService's DevHooks SinkOwn): the sink exactly as health 0 starts it
-- (beginSinking; the settle, then sinkDespawn and the respawn at the held berth). "sinking=true", or "none".
function HullService.devSink(ship: Model): string
	if not RunService:IsStudio() then
		error("HullService.devSink is Studio only")
	end
	local state = _states[ship]
	if state == nil or state.sinking then
		return "none"
	end
	beginSinking(state)
	return "sinking=true"
end
```
- **S1. StealService header.** After `-- Main requires it.` add:
```lua
-- [cycle 18, M5c2] Splash and chase: Crew_Splash is connected on every server before init's Harbor return
-- (the rate limit, then _live, then the cooldown, the character, the zone and the first-victim search over
-- CargoService's real carries plus the Studio RivalCarrier); the owner-only Steal_State push (FireClient,
-- numbers only, on a change); the respawn grace (server memory: armed by onShipRespawned, started outside the
-- grown zone, ended by the owner's grab or own cannon contact); ProtectedVoyages and ProtectedShot; Studio
-- ops RaidMe "carry", SpawnRival "farport"/"farstarboard", SinkOwn, GraceStart and GraceEnd.
```
- **S2. Constants.** After `local RIVAL_TARGET = "rival"` add:
```lua
local SPLASH_KEY = "Crew_Splash" -- [cycle 18] the RateLimiter key (Balance.RemoteCooldowns.Crew_Splash)
local CARRY_MODE = "carry" -- [cycle 18] RaidMe's other mode: the RivalCarrier holds the chest
local CARRIER_NAME = "RivalCarrier" -- [cycle 18] Studio only: the dummy's Model name, in Workspace
local HUMANOID_ROOT_NAME = "HumanoidRootPart"
local FAR_PORT_SIDE = "farport" -- [cycle 18] SpawnRival at Dev.RivalFarAbeamStuds
local FAR_STARBOARD_SIDE = "farstarboard"
local GRABBED_PREFIX = "grabbed " -- [cycle 18] devRaidMe's success reply starts with this
```
- **S3. Types.** After `type Rival = { key: number, ship: Model, tier: number }` add:
```lua
type Carry = { uid: number, root: BasePart, grabbedAt: number, carrier: Player?, key: number? } -- [cycle 18]
type View = { shieldUntil: number, protected: boolean, left: number, chase: number } -- [cycle 18] one push
type Carrier = { key: number, model: Model, root: BasePart, rig: string } -- [cycle 18] Studio only
```
- **S4. Remotes.** Replace the table with:
```lua
local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
	Crew_Splash = remoteEvent("Crew_Splash"), -- [cycle 18] connected in init on every server
	Steal_State = remoteEvent("Steal_State"), -- [cycle 18] server -> one client (FireClient only)
}
```
- **S5. State.** After `local _accumulator = 0` (the top-level declaration) add:
```lua
-- [cycle 18, M5c2] Server memory only, never an attribute.
local _graceArmed: { [number]: boolean } = {} -- owner UserId -> respawned after a sink; starts outside the grown zone
local _graceUntil: { [number]: number } = {} -- owner key -> the grace deadline (GetServerTimeNow seconds)
local _splashReadyAt: { [Player]: number } = {} -- os.clock() before which a press is refused (never extended)
local _lastSplash: { [Player]: string } = {} -- the last splash outcome (DevHooks Steal reads it)
local _sent: { [Player]: View } = {} -- the last Steal_State pushed to that player
local _toldVoyages: { [Player]: number } = {} -- the count the last ProtectedVoyages named
local _voyagesPending: { [Player]: {} } = {} -- the token of the scheduled ProtectedVoyages (clear cancels it)
local _shotToldAt: { [Player]: number } = {} -- os.clock() of the last ProtectedShot
local _rivalCarrier: Carrier? = nil -- Studio only: written only by placeCarrier (RaidMe "carry")
local _warnedPush = false -- one warning for the Steal_State push
```
- **S6.** After `isShipProtected` add:
```lua
-- [cycle 18, M5c2] The respawn grace (keyed by owner): a graced ship takes no player hit and shows no
-- StealPrompt, and a graced carrier's carry is unanswerable. It ends at its deadline, at the owner's grab and
-- at the owner's own cannon contact with a player ship.
local function graced(key: number): boolean
	return (_graceUntil[key] or 0) > serverNow()
end

local function endGrace(key: number)
	_graceUntil[key] = nil
	_graceArmed[key] = nil
end

-- [cycle 18] Protected or graced: what the grab, the StealPrompt and RaidMe test on the target side.
local function isShipGuarded(ship: Model): boolean
	return isShipProtected(ship) or graced(ownerKeyOf(ship))
end

-- [cycle 18] The owner's own view of protection: Protected only for a writable profile with voyages left, and
-- the voyages left (0 while the session cannot write). The server's fail-closed rule (isPlayerProtected,
-- isShipGuarded) is unchanged; this decides only what the badge, the hint and ProtectedVoyages show.
local function protectionOf(player: Player): (boolean, number)
	local profile = if PlayerData.canWrite(player) then PlayerData.get(player) else nil
	if profile == nil then
		return false, 0
	end
	local left = profile.stats.protectedVoyagesLeft
	return StealRules.isProtected(true, left), left
end

-- [cycle 18] Studio only in effect (_rivalCarrier is set only there): the RivalCarrier goes.
local function dropCarrier()
	local carrier = _rivalCarrier
	_rivalCarrier = nil
	if carrier then
		carrier.model:Destroy()
	end
end

local function flatDistance(a: Vector3, b: Vector3): number
	return Vector3.new(a.X - b.X, 0, a.Z - b.Z).Magnitude
end
```
- **S7. grabFacts.** In grabFacts, replace `		protected = isShipProtected(ship),` with:
  ```lua
  		protected = isShipGuarded(ship), -- [cycle 18] Protected or graced
  ```
- **S8. onGrab.** After `	_holds[thief] = nil` add:
  ```lua
  	endGrace(thief.UserId) -- [cycle 18] a grab ends your own grace: a carrier is never graced
  ```
- **S9. refreshShip.** Replace `	local open = shipOpen(entry, protected)` with:
  ```lua
  	local open = shipOpen(entry, protected or graced(ownerKeyOf(ship))) -- [cycle 18]
  ```
- **S10. unbindShip.** Replace the rival branch (`	if isRivalShip(ship) then` … `	end`) with the code below. devSpawnRival clears `_rival` before it despawns the previous rival, so the drop keys on the dummy's own key.
```lua
	if isRivalShip(ship) then
		_rival = nil
	end
	local carrier = _rivalCarrier -- [cycle 18] its rival goes, by any path (SpawnRival clears _rival first)
	if carrier ~= nil and carrier.key == ownerKeyOf(ship) then
		dropCarrier()
	end
```
- **S11.** Replace `pvpAllowed`, with its two comment lines, with:
```lua
-- [cycle 18] ProtectedShot: the shooter only, only when his own protection refused the hit (never the
-- target's state), at most once per Steal.ProtectedShotToastSeconds.
local function tellProtectedShot(shooter: Player)
	local clock = os.clock()
	local last = _shotToldAt[shooter]
	if last == nil or clock - last >= Balance.Steal.ProtectedShotToastSeconds then
		_shotToldAt[shooter] = clock
		notify(shooter, "ProtectedShot")
	end
end

-- HullService's PvP decider (rules 2-3). StealRules.hitAllowed decides; the verdict is kept for the
-- Studio Steal read only. [cycle 18] Your own ball on a player ship ends your grace first; a graced target
-- takes no hit.
local function pvpAllowed(ship: Model, shooter: Player, firingShip: Model): boolean
	endGrace(shooter.UserId)
	local hullRoot = findPart(ship, HULL_ROOT_NAME)
	local firingRoot = findPart(firingShip, HULL_ROOT_NAME) -- [r2] the shooter's own ship
	if hullRoot == nil or firingRoot == nil then
		_lastPvp = "refused nohull"
		return false
	end
	local facts: StealRules.HitFacts = {
		mode = ShipRegistry.serverMode(),
		targetInZone = inGrownZone(hullRoot.Position),
		shooterInZone = inGrownZone(firingRoot.Position), -- [r2] no shelter for a harbor-mouth camper
		shooterProtected = isPlayerProtected(shooter),
		targetProtected = isShipProtected(ship),
		targetGraced = graced(ownerKeyOf(ship)), -- [cycle 18]
	}
	local allowed = StealRules.hitAllowed(facts)
	_lastPvp = if allowed
		then "allowed"
		elseif facts.mode ~= OPEN_SEA_MODE then "refused mode"
		elseif facts.targetInZone then "refused zone"
		elseif facts.shooterInZone then "refused shooterzone"
		elseif facts.shooterProtected then "refused shooter"
		elseif facts.targetProtected then "refused target"
		else "refused grace"
	if _lastPvp == "refused shooter" then
		tellProtectedShot(shooter)
	end
	return allowed
end
```
- **S12. carryUnanswerable.** Replace `		or isPlayerProtected(carrier)` with:
```lua
		or isPlayerProtected(carrier)
		or graced(carrier.UserId) -- [cycle 18] defence in depth: a grab already ended it
```
- **S13.** After `carryUnanswerable` add:
```lua
-- [cycle 18, M5c2] Every carry of a chest whose first victim is victimKey: real carriers from CargoService (a
-- read of its carries; never a Workspace scan), plus, in Studio only, the RivalCarrier's chest.
local function carriesFrom(victimKey: number): { Carry }
	local list: { Carry } = {}
	for _, carry in CargoService.stolenCarriedFrom(victimKey) do
		local parts = BoardingService.getCharacter(carry.carrier)
		if parts then
			table.insert(list, {
				uid = carry.uid,
				root = parts.root,
				grabbedAt = carry.grabbedAt,
				carrier = carry.carrier,
				key = nil,
			})
		end
	end
	local dummy = _rivalCarrier
	if dummy ~= nil and RunService:IsStudio() then
		local item = CargoService.devSynthItem(dummy.key)
		local grabbedAt = if item then item.grabbedAt else nil
		if
			item ~= nil
			and grabbedAt ~= nil
			and item.stolenFromUserId == victimKey
			and dummy.root:IsDescendantOf(workspace)
		then
			table.insert(list, {
				uid = item.uid,
				root = dummy.root,
				grabbedAt = grabbedAt,
				carrier = nil,
				key = dummy.key,
			})
		end
	end
	return list
end

-- [cycle 18] A client-owned root's server copy trails a moving deck (bug #14): the root plus its deck's
-- velocity x Boarding.LagLeadSeconds (inStealReach's rule). The root itself for no player (the Studio dummy) or
-- a player aboard nothing.
local function splashLead(player: Player?, root: BasePart): Vector3
	local aboard = if player then player:GetAttribute("AboardShipId") else nil
	local deck = if type(aboard) == "string" and aboard ~= "" then ShipRegistry.getShipById(aboard) else nil
	local hullRoot = if deck then findPart(deck, HULL_ROOT_NAME) else nil
	return if hullRoot
		then root.Position + hullRoot:GetVelocityAtPosition(root.Position) * Balance.Boarding.LagLeadSeconds
		else root.Position
end

-- [cycle 18, M5c2] Crew_Splash (Data Flow). The client sends nothing; every argument is ignored. In order, all
-- silent: the rate limit, _live, the cooldown (a refused press never extends it; every later press is
-- charged, hit or miss), the character guard, the caller outside the grown zone, then the search: the nearest
-- carry of a chest whose first victim is the caller that StealRules.splashMiss passes, from the server's copy
-- of the caller's root and facing (a range or cone miss is judged once more at the lead points). Then, in the
-- same frame, that chest lets go home. No avatar is touched.
local function onSplash(player: Player)
	if not RateLimiter.allow(player, SPLASH_KEY) then
		return
	end
	if not _live then
		return
	end
	local clock = os.clock()
	if clock < (_splashReadyAt[player] or 0) then
		_lastSplash[player] = "refused cooldown"
		return
	end
	local splash = Balance.Splash
	_splashReadyAt[player] = clock + splash.CooldownSeconds - splash.ServerCooldownSlackSeconds
	local parts = BoardingService.getCharacter(player)
	if parts == nil or parts.humanoid.SeatPart ~= nil then
		_lastSplash[player] = "refused character"
		return
	end
	local callerRoot = parts.root
	local callerPos = callerRoot.Position
	if inGrownZone(callerPos) then
		_lastSplash[player] = "refused zone"
		return
	end
	local best: Carry? = nil
	local bestDistance = math.huge
	local nearestMiss: string? = nil
	local nearestMissDistance = math.huge
	for _, carry in carriesFrom(player.UserId) do
		local targetPos = carry.root.Position
		local facts: StealRules.SplashTarget = {
			callerPos = callerPos,
			callerLook = callerRoot.CFrame.LookVector,
			targetPos = targetPos,
			targetInZone = inGrownZone(targetPos),
			sinceGrab = clock - carry.grabbedAt,
		}
		local miss = StealRules.splashMiss(
			facts,
			splash.Range,
			splash.ConeDeg,
			splash.TargetImmunitySeconds
		)
		if miss == "range" or miss == "cone" then
			facts.callerPos = splashLead(player, callerRoot)
			facts.targetPos = splashLead(carry.carrier, carry.root)
			if
				StealRules.splashMiss(
					facts,
					splash.Range,
					splash.ConeDeg,
					splash.TargetImmunitySeconds
				) == nil
			then
				miss = nil
			end
		end
		local distance = flatDistance(callerPos, targetPos)
		if miss == nil then
			if distance < bestDistance then
				best = carry
				bestDistance = distance
			end
		elseif distance < nearestMissDistance then
			nearestMiss = miss
			nearestMissDistance = distance
		end
	end
	if best == nil then
		_lastSplash[player] = "refused " .. (nearestMiss or "none")
		return
	end
	local carrier = best.carrier
	local key = best.key
	local result = "none"
	if carrier ~= nil then
		result = CargoService.splashLetGo(carrier, best.uid, player.UserId)
	elseif key ~= nil and RunService:IsStudio() then
		result = CargoService.devSynthLetGo(key) -- the empty-handed dummy stays until its rival goes
	end
	_lastSplash[player] = "splashed uid=" .. tostring(best.uid) .. " result=" .. result
end

-- [cycle 18, M5c2] One victim's chase uid: the carry nearest the victim's root, else 0. A chest on a rack,
-- floating or banked is never chased: the StealPrompt, the LootBeacon and the toasts lead there.
local function chaseUidFor(player: Player): number
	local parts = BoardingService.getCharacter(player)
	local origin = if parts then parts.root.Position else nil
	local bestUid, bestDistance = 0, math.huge
	for _, carry in carriesFrom(player.UserId) do
		local distance = if origin then flatDistance(origin, carry.root.Position) else 0
		if distance < bestDistance then
			bestUid = carry.uid
			bestDistance = distance
		end
	end
	return bestUid
end

-- [cycle 18] ProtectedVoyages: when the count is first known this session, and after each decrease that
-- leaves it above 0. Never at 0: ProtectionOver covers that. A clear (leave or Rejoin) drops the token, so a
-- toast scheduled in an earlier session never fires.
local function tellVoyages(player: Player, token: {})
	if _voyagesPending[player] ~= token then
		return
	end
	_voyagesPending[player] = nil
	if player.Parent ~= Players or not _live then
		return
	end
	local protected, left = protectionOf(player)
	if protected and left > 0 and _toldVoyages[player] ~= left then
		_toldVoyages[player] = left
		notify(player, "ProtectedVoyages", left)
	end
end

-- [cycle 18, M5c2] The owner-only push: each player's own shield deadline, Protected, voyages left and chase
-- uid, to that player only (FireClient), only on a change. A replicated attribute would tell every client
-- who was robbed and who is new.
local function pushStates()
	local steal = Balance.Steal
	for _, player in Players:GetPlayers() do
		local protected, left = protectionOf(player)
		local view: View = {
			shieldUntil = _shieldUntil[player.UserId] or 0,
			protected = protected,
			left = left,
			chase = chaseUidFor(player),
		}
		local sent = _sent[player]
		if
			sent == nil
			or sent.shieldUntil ~= view.shieldUntil
			or sent.protected ~= view.protected
			or sent.left ~= view.left
			or sent.chase ~= view.chase
		then
			_sent[player] = view
			Remotes.Steal_State:FireClient(player, view.shieldUntil, view.protected, view.left, view.chase)
		end
		if
			protected
			and left > 0
			and _toldVoyages[player] ~= left
			and _voyagesPending[player] == nil
		then
			local token = {}
			_voyagesPending[player] = token
			task.delay(
				if _toldVoyages[player] == nil
					then steal.VoyagesToastDelaySeconds
					else steal.ProtectionToastDelaySeconds,
				tellVoyages,
				player,
				token
			)
		end
	end
end

-- [cycle 18] An armed grace starts the first tick the respawned ship's HullRoot is outside the grown zone;
-- expired graces go.
local function refreshGraces()
	for key in _graceArmed do
		local owner = Players:GetPlayerByUserId(key)
		local ship = if owner then ShipRegistry.getShip(owner) else nil
		local root = if ship then findPart(ship, HULL_ROOT_NAME) else nil
		if owner == nil then
			_graceArmed[key] = nil
		elseif
			ship ~= nil
			and root ~= nil
			and ship:GetAttribute("Sinking") ~= true
			and not inGrownZone(root.Position)
		then
			_graceArmed[key] = nil
			_graceUntil[key] = serverNow() + Balance.Steal.RespawnGraceSeconds
		end
	end
	for key, untilAt in _graceUntil do
		if serverNow() >= untilAt then
			_graceUntil[key] = nil
		end
	end
end

-- [cycle 18] ShipRegistry.onShipRespawned: sink respawns only (bound after _live).
local function onRespawned(owner: Player, _ship: Model)
	_graceUntil[owner.UserId] = nil
	_graceArmed[owner.UserId] = true
end
```
- **S14. onHeartbeat.**
  - In onHeartbeat, after `	_accumulator = 0`, add:
    ```lua
    	refreshGraces() -- [cycle 18] before the refresh: a graced ship shows no prompt this tick
    ```
  - After the `_holds` sweep, at the end of the function, add:
```lua
	local pushOk, pushErr = pcall(pushStates) -- [cycle 18] after the shield sweep
	if not pushOk and not _warnedPush then
		_warnedPush = true -- one line per server
		warn("StealService: the Steal_State push failed: " .. tostring(pushErr))
	end
```
- **S15. StealService.clear.** After `	_lastResult[player] = nil` add:
```lua
	_splashReadyAt[player] = nil -- [cycle 18]
	_lastSplash[player] = nil
	_sent[player] = nil
	_toldVoyages[player] = nil
	_voyagesPending[player] = nil -- a scheduled toast finds no token and stays silent
	_shotToldAt[player] = nil
	endGrace(player.UserId)
```
- **S16. devSpawnRival.** Replace `	local sign = if side == PORT_SIDE then -1 else 1`, `	local _, yaw, _ = ownRoot.CFrame:ToOrientation()` and the two-line `	local spot =` statement with:
```lua
	local far = side == FAR_PORT_SIDE or side == FAR_STARBOARD_SIDE -- [cycle 18] the travel-floor drill
	local sign = if side == PORT_SIDE or side == FAR_PORT_SIDE then -1 else 1
	local abeam = if far then Balance.Dev.RivalFarAbeamStuds else Balance.Dev.RivalAbeamStuds
	local _, yaw, _ = ownRoot.CFrame:ToOrientation()
	local spot = ownRoot.CFrame:PointToWorldSpace(Vector3.new(sign * abeam, 0, 0))
```
- **S17. RaidMe "carry".**
  - In devRaidMe, replace `		protected = isShipProtected(ship),` with:
    ```lua
    		protected = isShipGuarded(ship), -- [cycle 18]
    ```
    devRaidMe is otherwise unchanged.
  - Before devRaidMe, add buildCarrier and placeCarrier. After devRaidMe, add devRaidCarry.
```lua
-- [cycle 18, M5c2] Studio only (RaidMe "carry"): the RivalCarrier is built BEFORE the grab, because the R15 build
-- yields (it loads the default body) and the chest's grabbedAt must start at the grab. An R15 from a blank
-- HumanoidDescription, else a 1-part rig. Every part is Anchored with CanCollide, CanTouch and CanQuery false,
-- and the state machine is off, so it can never push an avatar; no name or health shows.
local function buildCarrier(): (Model, string)
	local built, made = pcall(function(): Model
		return Players:CreateHumanoidModelFromDescriptionAsync(
			Instance.new("HumanoidDescription"),
			Enum.HumanoidRigType.R15
		)
	end)
	local rig = "R15"
	local model: Model
	if
		built
		and typeof(made) == "Instance"
		and made:IsA("Model")
		and findPart(made, HUMANOID_ROOT_NAME) ~= nil
		and made:FindFirstChildOfClass("Humanoid") ~= nil
	then
		model = made
	else
		if built and typeof(made) == "Instance" then
			made:Destroy()
		end
		rig = "min"
		model = Instance.new("Model")
		local rootPart = Instance.new("Part")
		rootPart.Name = HUMANOID_ROOT_NAME
		rootPart.Size = Vector3.new(2, 2, 1)
		rootPart.Parent = model
		local fallbackHumanoid = Instance.new("Humanoid")
		fallbackHumanoid.RequiresNeck = false -- no Head: it must never enter Dead
		fallbackHumanoid.BreakJointsOnDeath = false
		fallbackHumanoid.Parent = model
		model.PrimaryPart = rootPart
	end
	model.Name = CARRIER_NAME
	local humanoid = model:FindFirstChildOfClass("Humanoid") :: Humanoid
	humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	humanoid.EvaluateStateMachine = false -- nothing re-enables collision on the anchored dummy
	for _, part in model:GetDescendants() do
		if part:IsA("BasePart") then
			part.Anchored = true
			part.CanCollide = false
			part.CanTouch = false
			part.CanQuery = false
		end
	end
	return model, rig
end

-- [cycle 18] Studio only, no yield: the old RivalCarrier goes (it holds nothing, because the grab needed an empty
-- synthetic carry). The new one stands on the rival deck below Dev.RivalCarrierOffset (a down ray, Include the
-- rival) and takes the synthetic carry into its hands (CargoService.devSynthHold). Only _rivalCarrier admits
-- it to the splash and the chase.
local function placeCarrier(rival: Rival, model: Model, rig: string): string
	dropCarrier()
	local rivalRoot = findPart(rival.ship, HULL_ROOT_NAME)
	local root = findPart(model, HUMANOID_ROOT_NAME)
	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if rivalRoot == nil or root == nil or humanoid == nil then
		model:Destroy()
		return " carrier=none"
	end
	local spot = rivalRoot.CFrame * Balance.Dev.RivalCarrierOffset
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = { rival.ship }
	local hit = workspace:Raycast(
		spot.Position,
		Vector3.new(0, -Balance.Dev.RivalCarrierRayStuds, 0),
		params
	)
	local floorY = if hit then hit.Position.Y else rivalRoot.Position.Y
	local _, yaw, _ = rivalRoot.CFrame:ToOrientation()
	model:PivotTo(
		CFrame.new(spot.Position.X, floorY + humanoid.HipHeight + root.Size.Y / 2, spot.Position.Z)
			* CFrame.fromOrientation(0, yaw, 0)
	)
	model.Parent = workspace
	if not CargoService.devSynthHold(rival.key, root) then
		model:Destroy()
		return " carrier=none"
	end
	_rivalCarrier = { key = rival.key, model = model, root = root, rig = rig }
	return " carrier=" .. CARRIER_NAME .. " rig=" .. rig
end
```
```lua
-- [cycle 18, M5c2] Studio only: RaidMe "carry". The rig is built first (it yields), then devRaidMe's grab under
-- every target-side rule, then, in the grab's frame, placeCarrier. A refused grab destroys the rig and leaves any
-- existing RivalCarrier alone.
local function devRaidCarry(player: Player): string
	local model, rig = buildCarrier()
	local reply = devRaidMe(player, nil)
	local rival = _rival
	if rival == nil or string.sub(reply, 1, #GRABBED_PREFIX) ~= GRABBED_PREFIX then
		model:Destroy()
		return reply
	end
	return reply .. placeCarrier(rival, model, rig)
end
```
- **S18.** After `devHitOwn` add:
```lua
-- [cycle 18] Studio only: your own ship sinks exactly as at health 0 (HullService.devSink).
local function devSinkOwn(player: Player): string
	local own = ShipRegistry.getShip(player)
	return if own then HullService.devSink(own) else "none"
end

-- [cycle 18] Studio only: GraceStart / GraceEnd on your ship ("own") or the rival ("rival"). The reply rounds
-- the time left up, so a fresh grace reads graceLeft=60.
local function devGrace(player: Player, target: unknown, start: boolean): string
	local rival = _rival
	local key = if target == RIVAL_TARGET then (if rival then rival.key else nil) else player.UserId
	local ship = if target == RIVAL_TARGET
		then (if rival then rival.ship else nil)
		else ShipRegistry.getShip(player)
	if key == nil then
		return "none"
	end
	if start then
		_graceArmed[key] = nil
		_graceUntil[key] = serverNow() + Balance.Steal.RespawnGraceSeconds
	else
		endGrace(key)
	end
	local entry = if ship then _ships[ship] else nil
	if entry then
		refreshShip(entry)
	end
	return "graceLeft=" .. tostring(math.max(0, math.ceil((_graceUntil[key] or 0) - serverNow())))
end
```
- **S19. Reads.**
  - In shipView, after `		shieldLeft = math.max(0, math.floor(shieldUntilOf(ship) - serverNow())),` add:
    ```lua
    		graceLeft = math.max(0, math.floor((_graceUntil[ownerKeyOf(ship)] or 0) - serverNow())), -- [cycle 18]
    ```
  - In devRead, after `	local rival = _rival` add `	local carrier = _rivalCarrier` and `	local sent = _sent[player]`.
  - In devRead, after `		cargo = CargoService.devStealState(player),` add:
```lua
		graceArmed = _graceArmed[player.UserId] == true, -- [cycle 18]
		splash = {
			last = _lastSplash[player] or "",
			readyIn = math.max(0, math.ceil(((_splashReadyAt[player] or 0) - os.clock()) * 10) / 10),
		},
		view = if sent
			then {
				shieldLeft = math.max(0, math.floor(sent.shieldUntil - serverNow())),
				protected = sent.protected,
				left = sent.left,
				chase = sent.chase,
			}
			else nil,
		carrier = if carrier
			then {
				name = carrier.model.Name,
				rig = carrier.rig,
				standing = carrier.model:IsDescendantOf(workspace),
				holding = CargoService.devSynthItem(carrier.key) ~= nil,
			}
			else nil,
```
- **S20. StealService.dev.**
  - Replace the two comment lines above `function StealService.dev` with:
```lua
-- Studio DevHooks only (Main): SpawnRival ([cycle 18] side "farport"/"farstarboard"), RaidMe ([fix round 1]
-- optionally "stow"; [cycle 18] or "carry"), RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal, StealRay,
-- [cycle 18] SinkOwn, GraceStart and GraceEnd.
```
  - Replace `		return devRaidMe(player, first) -- [fix round 1] first: nil, or "stow"` with:
```lua
		-- [fix round 1] first: nil, or "stow"; [cycle 18] or "carry" (the rig is built before the grab)
		return if first == CARRY_MODE then devRaidCarry(player) else devRaidMe(player, first)
```
  - In the same if-chain, after the `StealRay` branch and before `	return "unknown op"`, add:
```lua
	elseif op == "SinkOwn" then
		return devSinkOwn(player)
	elseif op == "GraceStart" then
		return devGrace(player, first, true)
	elseif op == "GraceEnd" then
		return devGrace(player, first, false)
```
- **S21. StealService.init.**
  - After the smallest-chest assert, and before `	if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then`, add:
```lua
	assert(
		steal.StowTravelSlackStuds >= 0
			and steal.StowTravelSlackStuds < Balance.Cargo.MaxStowFromPickupStuds,
		"StealService: Steal.StowTravelSlackStuds must be in 0..Cargo.MaxStowFromPickupStuds"
	)
	local splash = Balance.Splash
	assert(
		splash.Range > 0
			and splash.ConeDeg > 0
			and splash.ConeDeg <= 360
			and splash.ServerCooldownSlackSeconds >= 0
			and splash.ServerCooldownSlackSeconds < splash.CooldownSeconds,
		"StealService: Splash.Range > 0, ConeDeg in 1..360, and 0 <= ServerCooldownSlackSeconds < CooldownSeconds"
	)
	-- [cycle 18, M5c2] On EVERY server, before the Harbor return: a Harbor server rate-limits Crew_Splash and
	-- drops it at `_live` (nothing queues unhandled, nothing is written).
	Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)
```
  - After `	ShipRegistry.onShipDespawning(unbindShip)` add:
    ```lua
    	ShipRegistry.onShipRespawned(onRespawned) -- [cycle 18] the respawn grace (sink respawns only)
    ```
- **M1. Main header.** After `-- RivalLetGo, RivalBank, ShieldEnd, HitOwn, Steal and StealRay.` add:
  ```lua
  -- [cycle 18, M5c2] Remotes Crew_Splash and Steal_State; DevHooks SinkOwn, GraceStart and GraceEnd (StealService.dev).
  ```
- **M2. REQUIRED_REMOTES.**
  - After `	"Harbor_FriendList",` add:
```lua
	"Crew_Splash", -- [cycle 18, M5c2] StealService connects it on every server (rate limit, then _live)
	"Steal_State", -- [cycle 18, M5c2] server -> one client (StealService FireClient; no handler)
```
  - Replace the comment line `-- Harbor_Join and Harbor_FriendList) must exist before any service binds.` with:
    ```lua
    -- Harbor_Join and Harbor_FriendList, and [cycle 18] Crew_Splash and Steal_State) must exist before any service binds.
    ```
- **M3. DevHooks.**
  - After `		or op == "StealRay"` add:
```lua
		or op == "SinkOwn" -- [cycle 18, M5c2]
		or op == "GraceStart"
		or op == "GraceEnd"
```
  - After the branch comment line `		-- resolves the player by name first.` add:
    ```lua
    		-- [cycle 18, M5c2] SinkOwn, GraceStart and GraceEnd; RaidMe also takes "carry".
    ```
- **V1. StarterPlayer.StarterPlayerScripts.StealView** (LocalScript, new):
```lua
--!strict
-- StealView [cycle 18, M5c2]: the steal layer's client half on an open-sea server (UI Brief, "M5c2 splash
-- and chase UI"). Visual and input only; the server decides every splash, shield and chase.
-- - Dark gate: it waits for game.Loaded and returns before any wait, connection, bind or GUI write unless
--   ReplicatedStorage.ServerMode is "OpenSea" (fixed at boot by Main). Until the first valid Steal_State, and
--   after a malformed one, everything stays hidden (fail closed).
-- - Steal_State (server -> this client only): shieldUntil (0 = none), protected, voyages left, chase uid.
-- - SplashButton and key F: fires Crew_Splash with no payload, at most once per Splash.CooldownSeconds, and
--   plays a client-only water burst. ReadyRing is a cosmetic "in range and facing" cue.
-- - ShieldBadge: Protected (voyages left) and the raid shield (a draining bar, no digits).
-- - ChaseMarker: adorned to the chased chest's Base (Chest tag, Uid attribute) while it is carried.
-- - Hint: while you are Protected, a shown StealPrompt's ObjectText reads Content.StealHints.EndsProtection
--   on this client only (a local write never replicates).
-- Nothing here moves, damages or pushes any avatar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local OPEN_SEA_MODE = "OpenSea"
local SERVER_MODE_ATTRIBUTE = "ServerMode"

-- 1. The dark gate.
if not game:IsLoaded() then
	game.Loaded:Wait()
end
if ReplicatedStorage:GetAttribute(SERVER_MODE_ATTRIBUTE) ~= OPEN_SEA_MODE then
	return
end

local CollectionService = game:GetService("CollectionService")
local ContextActionService = game:GetService("ContextActionService")
local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local function waitFor(parent: Instance, name: string, className: string): Instance
	local child = parent:WaitForChild(name)
	assert(child:IsA(className), "StealView: " .. child:GetFullName() .. " is not a " .. className)
	return child
end

local remotesFolder = ReplicatedStorage:WaitForChild("Remotes")
local Remotes = {
	Crew_Splash = waitFor(remotesFolder, "Crew_Splash", "RemoteEvent") :: RemoteEvent,
	Steal_State = waitFor(remotesFolder, "Steal_State", "RemoteEvent") :: RemoteEvent,
}
local Balance =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Balance"))
local Content =
	require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"):WaitForChild("Content"))

local CHEST_TAG = "Chest"
local UID_ATTRIBUTE = "Uid"
local HOLDER_ATTRIBUTE = "Holder"
local HOLDER_CARRIED = "carried"
local STEAL_PROMPT_NAME = "StealPrompt"
local AT_HELM_ATTRIBUTE = "AtHelm"
local AT_CANNON_ATTRIBUTE = "AtCannon"
local SPLASH_ACTION = "HoldFastSplash"
local SPLASH_KEY = Enum.KeyCode.F -- the cannon's Fire key; the button never shows at a cannon
local FX_ATTACHMENT_NAME = "StealSplashFx"
local BURST_NAME = "Burst"
local SPLASH_COLOR = Color3.fromRGB(120, 200, 255) -- water blue: no glow, no reward look
local BURST_SPREAD_DEG = 45
local BLOCKING_GUI_NAMES = { "ShipwrightGui", "CrewGui", "VoyageCurtain" }
local MIN_FLAT = 0.001 -- studs: a flat vector shorter than this has no direction (StealRules' rule)
local NO_HINT = ""
local CARRY_INVERSE = Balance.Cargo.CarryOffset:Inverse() -- a carried chest sits at root x CarryOffset

type View = { shieldUntil: number, protected: boolean, left: number, chase: number }

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer:WaitForChild("PlayerGui")
local shipHud = waitFor(playerGui, "ShipHud", "ScreenGui") :: ScreenGui
local splashButton = waitFor(shipHud, "SplashButton", "TextButton") :: TextButton
local cooldownFill = waitFor(splashButton, "CooldownFill", "Frame") :: Frame
local keyLabel = waitFor(splashButton, "KeyLabel", "TextLabel") :: TextLabel
local readyRing = waitFor(splashButton, "ReadyRing", "Frame") :: Frame
local shieldBadge = waitFor(shipHud, "ShieldBadge", "Frame") :: Frame
local badgeCount = waitFor(shieldBadge, "CountLabel", "TextLabel") :: TextLabel
local shieldFill = waitFor(shieldBadge, "ShieldFill", "Frame") :: Frame
local chaseMarker = waitFor(playerGui, "ChaseMarker", "BillboardGui") :: BillboardGui
chaseMarker.MaxDistance = Balance.Splash.ChaseMarkerMaxStuds

local _view: View? = nil -- the last valid Steal_State; nil = fail closed
local _readyAt = 0 -- os.clock() before which a press does nothing (the local cooldown)
local _bound = false
local _shownSteal: { [ProximityPrompt]: boolean } = {}
local _chaseBase: BasePart? = nil
local _fx: Attachment? = nil
local _accumulator = 0

local function isWhole(value: unknown): boolean
	return typeof(value) == "number"
		and value == value
		and value >= 0
		and value < math.huge
		and value % 1 == 0
end

local function humanoidOf(): Humanoid?
	local character = localPlayer.Character
	return if character then character:FindFirstChildOfClass("Humanoid") else nil
end

local function rootOf(): BasePart?
	local character = localPlayer.Character
	local root = if character then character:FindFirstChild("HumanoidRootPart") else nil
	return if root and root:IsA("BasePart") then root else nil
end

local function blockedByPanel(): boolean
	for _, name in BLOCKING_GUI_NAMES do
		local gui = playerGui:FindFirstChild(name)
		if gui and gui:IsA("ScreenGui") and gui.Enabled then
			return true
		end
	end
	return false
end

-- A cosmetic mirror of StealRules.splashMiss's range and cone, measured to the carrier (the chest's holder
-- root, recovered from the carry pose); the server decides.
local function lined(root: BasePart, chest: BasePart): boolean
	local holder = (chest.CFrame * CARRY_INVERSE).Position
	local offset = Vector3.new(holder.X - root.Position.X, 0, holder.Z - root.Position.Z)
	local distance = offset.Magnitude
	if distance > Balance.Splash.Range then
		return false
	elseif distance < MIN_FLAT then
		return true
	end
	local look = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	return look.Magnitude >= MIN_FLAT
		and look.Unit:Dot(offset.Unit) >= math.cos(math.rad(Balance.Splash.ConeDeg / 2))
end

local function findChaseBase(uid: number): BasePart?
	local current = _chaseBase
	if current and current:IsDescendantOf(workspace) and current:GetAttribute(UID_ATTRIBUTE) == uid then
		return current
	end
	for _, tagged in CollectionService:GetTagged(CHEST_TAG) do
		if tagged:IsA("BasePart") and tagged:GetAttribute(UID_ATTRIBUTE) == uid then
			return tagged
		end
	end
	return nil -- not streamed in, or gone
end

local function burstEmitter(): ParticleEmitter
	local attachment = _fx
	if attachment == nil or attachment.Parent == nil then
		attachment = Instance.new("Attachment")
		attachment.Name = FX_ATTACHMENT_NAME
		attachment.Parent = workspace.Terrain
		_fx = attachment
	end
	local existing = (attachment :: Attachment):FindFirstChild(BURST_NAME)
	if existing and existing:IsA("ParticleEmitter") then
		return existing
	end
	local burst = Instance.new("ParticleEmitter")
	burst.Name = BURST_NAME
	burst.Enabled = false
	burst.Color = ColorSequence.new(SPLASH_COLOR)
	burst.Lifetime = NumberRange.new(Balance.Ui.EffectSeconds)
	burst.Speed = NumberRange.new(Balance.Ui.EffectSpeed)
	burst.SpreadAngle = Vector2.new(BURST_SPREAD_DEG, BURST_SPREAD_DEG)
	burst.Parent = attachment
	return burst
end

local function press()
	if not splashButton.Visible or os.clock() < _readyAt then
		return -- never during the local cooldown, so mashing never reaches the server
	end
	_readyAt = os.clock() + Balance.Splash.CooldownSeconds
	Remotes.Crew_Splash:FireServer()
	local root = rootOf()
	if root then
		local emitter = burstEmitter()
		local attachment = _fx
		if attachment then
			attachment.WorldPosition = root.Position + root.CFrame.LookVector * (Balance.Splash.Range / 2)
		end
		emitter:Emit(Balance.Ui.SplashCount)
	end
end

local function onSplashAction(
	_name: string,
	state: Enum.UserInputState,
	_input: InputObject
): Enum.ContextActionResult
	if state == Enum.UserInputState.Begin then
		press()
		return Enum.ContextActionResult.Sink
	end
	return Enum.ContextActionResult.Pass
end

local function refreshMarker()
	local view = _view
	local base = if view and view.chase ~= 0 then findChaseBase(view.chase) else nil
	if base and base:GetAttribute(HOLDER_ATTRIBUTE) ~= HOLDER_CARRIED then
		base = nil -- let go, stowed or banked: no longer chased
	end
	_chaseBase = base
	if chaseMarker.Adornee ~= base then
		chaseMarker.Adornee = base
	end
	local enabled = base ~= nil
	if chaseMarker.Enabled ~= enabled then
		chaseMarker.Enabled = enabled
	end
end

local function refreshSplash()
	local view = _view
	local humanoid = humanoidOf()
	local visible = view ~= nil
		and view.chase ~= 0
		and humanoid ~= nil
		and humanoid.Health > 0
		and humanoid.SeatPart == nil
		and localPlayer:GetAttribute(AT_HELM_ATTRIBUTE) ~= true
		and localPlayer:GetAttribute(AT_CANNON_ATTRIBUTE) ~= true
		and not blockedByPanel()
	if splashButton.Visible ~= visible then
		splashButton.Visible = visible
	end
	if visible ~= _bound then
		_bound = visible
		if visible then
			ContextActionService:BindAction(SPLASH_ACTION, onSplashAction, false, SPLASH_KEY)
		else
			ContextActionService:UnbindAction(SPLASH_ACTION)
		end
	end
	if not visible then
		return
	end
	local keyboard = UserInputService.KeyboardEnabled
	if keyLabel.Visible ~= keyboard then
		keyLabel.Visible = keyboard
	end
	local fill = math.clamp(1 - (_readyAt - os.clock()) / Balance.Splash.CooldownSeconds, 0, 1)
	cooldownFill.Size = UDim2.fromScale(1, fill)
	local root = rootOf()
	local base = _chaseBase
	local ready = fill >= 1 and root ~= nil and base ~= nil and lined(root, base)
	if readyRing.Visible ~= ready then
		readyRing.Visible = ready
	end
end

local function refreshBadge()
	local view = _view
	local shieldLeft = if view then view.shieldUntil - workspace:GetServerTimeNow() else 0
	local protected = view ~= nil and view.protected
	local shielded = shieldLeft > 0
	local visible = protected or shielded
	if shieldBadge.Visible ~= visible then
		shieldBadge.Visible = visible
	end
	if not visible then
		return
	end
	local count = if view and protected and view.left > 0 then tostring(view.left) else ""
	if badgeCount.Text ~= count then
		badgeCount.Text = count
	end
	if shieldFill.Visible ~= shielded then
		shieldFill.Visible = shielded
	end
	if shielded then
		local scale = math.clamp(shieldLeft / Balance.Steal.ShieldSeconds, 0, 1)
		shieldFill.Size = UDim2.fromScale(scale, shieldFill.Size.Y.Scale)
	end
end

local function refreshAll()
	refreshMarker() -- first: refreshSplash's ReadyRing reads _chaseBase
	refreshSplash()
	refreshBadge()
end

local function applyHint(prompt: ProximityPrompt)
	local view = _view
	local text = if view ~= nil and view.protected then Content.StealHints.EndsProtection else NO_HINT
	if prompt.ObjectText ~= text then
		prompt.ObjectText = text -- this client only; the server's ObjectText stays ""
	end
end

local function refreshHints()
	for prompt in _shownSteal do
		if prompt.Parent == nil then
			_shownSteal[prompt] = nil
		else
			applyHint(prompt)
		end
	end
end

local function onStealState(shieldUntil: unknown, protected: unknown, left: unknown, chase: unknown)
	if
		typeof(shieldUntil) == "number"
		and shieldUntil == shieldUntil
		and shieldUntil >= 0
		and shieldUntil < math.huge
		and typeof(protected) == "boolean"
		and isWhole(left)
		and isWhole(chase)
	then
		_view = {
			shieldUntil = shieldUntil,
			protected = protected,
			left = left :: number,
			chase = chase :: number,
		}
	else
		_view = nil -- malformed: everything off
	end
	refreshHints()
	refreshAll()
end

local function onHeartbeat(dt: number)
	_accumulator += dt
	if _accumulator < 1 / Balance.Splash.ViewHz then
		return
	end
	_accumulator = 0
	refreshAll()
end

Remotes.Steal_State.OnClientEvent:Connect(onStealState)
ProximityPromptService.PromptShown:Connect(function(prompt: ProximityPrompt)
	if prompt.Name == STEAL_PROMPT_NAME then
		_shownSteal[prompt] = true
		applyHint(prompt)
	end
end)
ProximityPromptService.PromptHidden:Connect(function(prompt: ProximityPrompt)
	_shownSteal[prompt] = nil
end)
splashButton.Activated:Connect(press)
RunService.Heartbeat:Connect(onHeartbeat)
refreshAll()
```

**Cycle 17** (M5c1 Steal, TYPE B).
>>>>>>> REPLACE

### P39 — Progression Arc
<<<<<<< FIND
  - **M5c2 splash and chase:** the victim's counterplay: a cargo-only splash, a private chase marker and a shield badge. It escalates the game with the first answer to a raid that is not a cannon.
=======
  - **M5c2 splash and chase** (cycle 18, dark on live servers): the victim's counterplay. It adds a cargo-only splash, a private chase marker, a shield badge, and a respawn grace against campers. It escalates the game with the first answer to a raid that is not a cannon, and it makes a raid cost nothing when it is answered.
>>>>>>> REPLACE

### P40 — Build Order: M5c2 Splash and chase (cycle 18)
<<<<<<< FIND
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
=======
- **M5c2 Splash and chase (cycle 18)** (TYPE B slice; 0 parts, 1 new script, 2 new remotes, no schema change)
  - The Studio MCP is used on the HOLD FAST session, studio 0ea5a4f3-07ad-4595-a0f9-bf19b33eabea (Team Create; also the Private stage).
  - **Terms.** These carry over verbatim from Build Order "M5c Steal (cycle 17)": DH, seeds (G, GV, GP), apron moves, Berth 3, Pier respawn, stand point, Steal hold, Prompt read, Face, Steal census, Toast log arm and read, cannon controls, the render gates and the helpers rule. New and changed terms:
    - **The Steal read** gains:
      - `graceArmed`;
      - `own.graceLeft` and `rival.graceLeft`;
      - `splash.last` and `splash.readyIn` (seconds);
      - `view.shieldLeft`, `view.protected`, `view.left` and `view.chase`: the last Steal_State pushed to you;
      - `carrier.name`, `carrier.rig`, `carrier.standing` and `carrier.holding`;
      - `cargo.carrying.since` and `cargo.synth[].since` (seconds since the grab).
    - **New ops:**
      - 'RaidMe carry' = `DH("RaidMe", "<name>", "carry")` → `grabbed uid=<u> type=<T> slot=<s> shieldLeft=300 carrier=RivalCarrier rig=R15`. `rig=min` is accepted with a note. The rig is built before the grab, so the grab's clock starts as the reply returns.
      - 'SpawnRival (farstarboard)' = `DH("SpawnRival", "<name>", 0, "farstarboard")` (120 abeam). "farport" answers `refused blocked` at Berth 3.
      - 'SinkOwn' = `DH("SinkOwn", "<name>")` → `sinking=true`.
      - 'GraceStart rival' / 'GraceEnd rival' = `DH("GraceStart"|"GraceEnd", "<name>", "rival")` → `graceLeft=60` / `graceLeft=0`.
    - **Toast log indices** add 44 ProtectedVoyages and 45 ProtectedShot.
    - **Carrier stand point:** rival-local (-4, 8, -4), 6 studs from the dummy's spot (-4, *, 2). Reach it with `AgentControl.teleport`, a reported transport, then wait 2 s.
    - **TurnTo** (Client; a reported transport that turns your own root to face the dummy's spot):
      ```lua
      local SHIP = "Rival_1"
      local hrp = game.Players.LocalPlayer.Character.HumanoidRootPart
      local t = workspace.Ships[SHIP].HullRoot.CFrame:PointToWorldSpace(Vector3.new(-4, 0, 2))
      hrp.CFrame = CFrame.lookAt(hrp.Position, Vector3.new(t.X, hrp.Position.Y, t.Z))
      task.wait(0.3)
      local d = (t - hrp.Position) * Vector3.new(1, 0, 1)
      return string.format("dist=%.1f dot=%.2f", d.Magnitude, hrp.CFrame.LookVector:Dot(d.Unit))
      ```
      Expect dist ≤ 10 and dot ≥ 0.50. From the carrier stand point, expect dist 5.5..6.5 and dot ≥ 0.99.
    - **StealView read** (Client):
      ```lua
      local pg = game.Players.LocalPlayer.PlayerGui
      local sb, b, cm = pg.ShipHud.SplashButton, pg.ShipHud.ShieldBadge, pg.ChaseMarker
      local ad = cm.Adornee
      local hints = {}
      for _, p in workspace.Ships:GetDescendants() do
      	if p:IsA("ProximityPrompt") and p.Name == "StealPrompt" then hints[#hints + 1] = p:FindFirstAncestorOfClass("Model").Name .. "=" .. p.ObjectText end
      end
      local bound = next(game:GetService("ContextActionService"):GetBoundActionInfo("HoldFastSplash")) ~= nil
      return string.format("splash=%s fill=%.2f ready=%s key=%s bound=%s badge=%s count=%s fillOn=%s shield=%.2f chase=%s uid=%s hints=[%s]",
      	tostring(sb.Visible), sb.CooldownFill.Size.Y.Scale, tostring(sb.ReadyRing.Visible), tostring(sb.KeyLabel.Visible), tostring(bound),
      	tostring(b.Visible), b.CountLabel.Text, tostring(b.ShieldFill.Visible), b.ShieldFill.Size.X.Scale,
      	tostring(cm.Enabled), ad and tostring(ad:GetAttribute("Uid")) or "nil", table.concat(hints, ","))
      ```
    - **State spy** (Client; the Toast-log pattern):
      ```lua
      local lp = game.Players.LocalPlayer
      lp:SetAttribute("M18State", "")
      game.ReplicatedStorage.Remotes.Steal_State.OnClientEvent:Connect(function(s, p, l, c)
      	lp:SetAttribute("M18State", (lp:GetAttribute("M18State") or "") .. string.format("[%.3f|%s|%s|%s]", tonumber(s) or -1, tostring(p), tostring(l), tostring(c)))
      end)
      return "state armed"
      ```
    - **Census** (Server; it extends cycle 17's Steal census):
      ```lua
      local s, p, a, pa = 0, 0, 0, 0
      for _, d in workspace:GetDescendants() do if d.Name == "StealPrompt" then s += 1 elseif d.Name == "StealPoint" then p += 1 end end
      for _, m in workspace.Ships:GetChildren() do if m:GetAttribute("Protected") ~= nil or m:GetAttribute("ShieldUntil") ~= nil then a += 1 end end
      for _, pl in game.Players:GetPlayers() do for k in pl:GetAttributes() do if k:match("^Chase") or k:match("^Shield") or k:match("^Protected") or k:match("^Grace") then pa += 1 end end end
      return string.format("steal=%d point=%d attrs=%d playerAttrs=%d carrier=%s", s, p, a, pa, tostring(workspace:FindFirstChild("RivalCarrier") ~= nil))
      ```
    - **Push read** (Server):
      ```lua
      local P = game.Players:FindFirstChild("<name>")
      local hrp, hum = P.Character.HumanoidRootPart, P.Character:FindFirstChildOfClass("Humanoid")
      local d = workspace:FindFirstChild("RivalCarrier")
      local dr, dh = d and d:FindFirstChild("HumanoidRootPart"), d and d:FindFirstChildOfClass("Humanoid")
      return string.format("me=%.2f,%.2f,%.2f v=%.2f hp=%d dummy=%s dhp=%s", hrp.Position.X, hrp.Position.Y, hrp.Position.Z, hrp.AssemblyLinearVelocity.Magnitude, hum.Health,
      	dr and string.format("%.3f,%.3f,%.3f", dr.Position.X, dr.Position.Y, dr.Position.Z) or "nil", dh and tostring(dh.Health) or "nil")
      ```
    - **Dummy read** (Server):
      ```lua
      local d = workspace.RivalCarrier
      local h = d:FindFirstChildOfClass("Humanoid")
      local n, a, c, t = 0, 0, 0, 0
      for _, x in d:GetDescendants() do if x:IsA("BasePart") then n += 1 if x.Anchored then a += 1 end if x.CanCollide then c += 1 end if x.CanTouch then t += 1 end end end
      return string.format("parent=%s display=%s health=%s state=%s anchored=%d/%d collide=%d touch=%d", d.Parent.Name, h.DisplayDistanceType.Name, h.HealthDisplayType.Name, tostring(h.EvaluateStateMachine), a, n, c, t)
      ```
    - **Hint read** (Client; it never calls InputHoldBegin):
      ```lua
      local SHIP = "Rival_1"
      local lp = game:GetService("Players").LocalPlayer
      local ship = workspace.Ships:FindFirstChild(SHIP)
      local rack = ship and ship:FindFirstChild("RackBase")
      local point = rack and rack:FindFirstChild("StealPoint")
      local prompt = point and point:FindFirstChild("StealPrompt")
      if not prompt then return "no prompt" end
      local root = lp.Character and lp.Character:FindFirstChild("HumanoidRootPart")
      local cam = workspace.CurrentCamera
      local was = cam.CameraType
      if root then
      	cam.CameraType = Enum.CameraType.Scriptable
      	cam.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 5, 0) - (point.WorldPosition - root.Position).Unit * 6, point.WorldPosition)
      end
      task.wait(1.3)
      local text = prompt.ObjectText
      cam.CameraType = was
      return "hint=" .. text
      ```
    - **Cam on dummy** (Client; after it, the capture; then Client `workspace.CurrentCamera.CameraType = Enum.CameraType.Custom`):
      ```lua
      local d = workspace:WaitForChild("RivalCarrier", 5)
      local cam = workspace.CurrentCamera
      cam.CameraType = Enum.CameraType.Scriptable
      local p = d:GetPivot().Position
      cam.CFrame = CFrame.lookAt(p + Vector3.new(10, 6, 10), p + Vector3.new(0, 3, 0))
      task.wait(0.5)
      return "cam on dummy"
      ```
    - **SplashButton click** = user_mouse_input, left click, instance path `LocalPlayer.PlayerGui.ShipHud.SplashButton`. The fallback is ClientUiQuery's `center` for SplashButton.
  - **Render gate, every hold, read, click, key and capture.** Re-run the Render snippet (expect RenderStepped > 0) in the same round as:
    - every prompt hold;
    - every SplashButton click and F press;
    - every StealView read, Hint read and Prompt read used as evidence;
    - every capture-studio.ps1 run.

    With 0, that row is VOID, never a FAIL.
  0. **Game Master** (Edit reads and the repo, before any build step):
     - a. **D0:** expect `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`. The listing shows 47 scripts and 11 remotes.
     - b. **Repo:**
       - `git diff --stat a4da3e6 -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing;
       - the schema snapshot reads v2 36631f4f719c5d56.
     - c. **Headroom:** the cycle-8 padding method, against the "Cycle 18" table (Script Modifications).
     - d. **script_grep:** 0 hits each for `Crew_Splash`, `Steal_State`, `StealView`, `grabbedAt`, `RivalCarrier`, `ChaseMarker`, `SplashButton` and `ShieldBadge`. Balance has `OpenSeaEnabled = false`.
     - e. **Glyph** (before any string ships):
       1. The TextService width screen, read-only: at 40 px in GothamBold and GothamMedium, a 20 px width means a box. Measure "🛡", "🛡️" and "⭐", plus the controls "🪙" (a box) and "🧰" (good).
       2. The cycle-11 capture: a CoreGui `GM_GlyphTest`, never saved, with 80×80 cells on three fills (#23262A, the Toast fill, RGB 20,20,20). Run `T-Interactive/tools/capture-studio.ps1 -OutPath gamemaster/reports/cycle-018/c18-glyph-check.png`. Then destroy `GM_GlyphTest` and read back testGui=false.
       3. A chroma pixel count per cell, plus the glyph-to-fill contrast.

       Choose "🛡️" when both shield forms draw, else "🛡", else "⭐". With contrast under 3:1, the ui-designer lightens the badge plate. The choice applies to N2, N3 and ShieldBadge.Glyph. This proves desktop only; L14 records phones.
     - f. **Template and place reads:**
       - List every CanCollide part of `ServerStorage.ShipTemplates.Sloop` whose HullRoot-local X/Z box contains (-4, 2), (-4, -4) or (-4, -9). Expect hull voxels with tops ≤ 5 (deck top 5) and no CanCollide part with any extent in y 5..12. MainYard (top about 39), the sails and AboardVolume (CanCollide false) are expected.
       - Read `StarterPlayer.CharacterWalkSpeed` → 16.
       - Read StreamingEnabled and StreamingTargetRadius with inspect_instance on Workspace → true / 1024. execute_luau cannot read the radius.
       - The far-rival clearance (Edit):
         ```lua
         local p = OverlapParams.new() p.FilterType = Enum.RaycastFilterType.Exclude p.FilterDescendantsInstances = { workspace.Terrain }
         local CS, hits = game:GetService("CollectionService"), {}
         for _, part in workspace:GetPartBoundsInBox(CFrame.new(95, 4, 110), Vector3.new(20, 12, 64), p) do
         	if part.CanCollide and not CS:HasTag(part, "SafeZone") and not CS:HasTag(part, "BankZone") then hits[#hits + 1] = part:GetFullName() end
         end
         return #hits == 0 and "clear" or table.concat(hits, ",")
         ```
         Expect `clear`. Anything else stops the build, and the architect re-picks RivalFarAbeamStuds.
  1. **world-builder:** not called. There is no world or template change.
  2. **luau-scripter**, in the Script Modifications order ("Cycle 18"). It builds the remotes and GuiObjects in Edit as the UI Brief specifies. Verify in Edit:
     - **S1** (cycle 17's pure rows, the unchanged chunk): `0 failed `.
     - **S1c18** (on a clone):
       ```lua
       local R = require(game:GetService("ServerScriptService").Services.StealRules:Clone())
       local failed = {}
       local function check(name, got, want) if got ~= want then table.insert(failed, name .. "=" .. tostring(got)) end end
       local function at(deg, dist) local r = math.rad(deg) return Vector3.new(dist * math.sin(r), 0, -dist * math.cos(r)) end
       local B = { callerPos = Vector3.zero, callerLook = Vector3.new(0, 0, -1), targetPos = Vector3.new(0, 0, -6), targetInZone = false, sinceGrab = 5 }
       local function miss(t) local c = table.clone(B) for k, v in t do c[k] = v end return R.splashMiss(c, 10, 120, 4) end
       check("ok", miss({}), nil) check("range10", miss({ targetPos = Vector3.new(0, 0, -10) }), nil) check("range10.1", miss({ targetPos = Vector3.new(0, 0, -10.1) }), "range")
       check("cone59.9", miss({ targetPos = at(59.9, 6) }), nil) check("cone60.1", miss({ targetPos = at(60.1, 6) }), "cone") check("behind", miss({ targetPos = Vector3.new(0, 0, 6) }), "cone")
       check("onTop", miss({ targetPos = Vector3.new(0, 3, 0) }), nil) check("high", miss({ targetPos = Vector3.new(0, 50, -6) }), nil) check("lookDown", miss({ callerLook = Vector3.new(0, -1, 0) }), "cone")
       check("immune3.9", miss({ sinceGrab = 3.9 }), "immune") check("immune4.1", miss({ sinceGrab = 4.1 }), nil)
       check("zoneFirst", miss({ targetInZone = true, sinceGrab = 0 }), "zone") check("immuneBeforeRange", miss({ sinceGrab = 1, targetPos = Vector3.new(0, 0, -50) }), "immune")
       check("t40short", R.stowTravelOk(40, 0.68, 16, 34.8), false) check("t40", R.stowTravelOk(40, 0.7, 16, 34.8), true) check("tNear", R.stowTravelOk(10, 0, 16, 34.8), true)
       check("t120short", R.stowTravelOk(120, 2.98, 16, 34.8), false) check("t120", R.stowTravelOk(120, 3.0, 16, 34.8), true)
       local H = { mode = "OpenSea", targetInZone = false, shooterInZone = false, shooterProtected = false, targetProtected = false }
       local function hit(t) local c = table.clone(H) for k, v in t do c[k] = v end return R.hitAllowed(c) end
       check("hitOk", hit({}), true) check("hitGraced", hit({ targetGraced = true }), false) check("hitNotGraced", hit({ targetGraced = false }), true)
       return #failed .. " failed " .. table.concat(failed, "; ")
       ```
       Expect `0 failed `.
     - **S2c18** (on clones):
       ```lua
       local RS = game:GetService("ReplicatedStorage")
       local B = require(RS.Shared.Config.Balance:Clone())
       local C = require(RS.Shared.Config.Content:Clone())
       local TS = game:GetService("TextService")
       local out = {}
       for _, id in { "ProtectedVoyages", "ProtectedShot" } do
       	local i = C.MessageIndex[id]
       	local text = (C.Messages[i] and C.Messages[i].Text or "?"):gsub("{arg}", "3")
       	table.insert(out, string.format("%s=%s/%d", id, tostring(i), math.ceil(TS:GetTextSize(text, 14, Enum.Font.GothamBold, Vector2.new(2000, 100)).X)))
       end
       local s, p, d = B.Steal, B.Splash, B.Dev
       return string.format("%s hint=%s | splash=%s/%s/%s/%s/%s/%s/%s cooldown=%s steal=%s/%s/%s/%s dev=%s/%s/%s speed=%.1f open=%s", table.concat(out, " "), C.StealHints.EndsProtection,
       	p.Range, p.ConeDeg, p.CooldownSeconds, p.ServerCooldownSlackSeconds, p.TargetImmunitySeconds, p.ChaseMarkerMaxStuds, p.ViewHz, tostring(B.RemoteCooldowns.Crew_Splash),
       	s.RespawnGraceSeconds, s.StowTravelSlackStuds, s.ProtectedShotToastSeconds, s.VoyagesToastDelaySeconds, tostring(d.RivalCarrierOffset.Position), d.RivalCarrierRayStuds, d.RivalFarAbeamStuds,
       	math.max(table.unpack(B.Ship.SailSpeeds)) + game:GetService("StarterPlayer").CharacterWalkSpeed * B.Cargo.CarrySpeedFactor, tostring(B.Server.OpenSeaEnabled))
       ```
       Expect:
       - `ProtectedVoyages=44/<w> ProtectedShot=45/<w>`, with both widths ≤ 338;
       - `hint=Ends your protection 🛡️` (or step 0e's glyph);
       - `| splash=10/120/4/0.5/4/1000/10 cooldown=0.3 steal=60/16/30/12 dev=-4, 12, 2/12/120 speed=34.8 open=false`.
     - **Compile:** the 8 Sources compile. The listing shows 48 scripts and 13 remotes. D0 is unchanged.
  3. **luau-reviewer**, with the Foreman findings. Focus:
     - **Live safety:** each of the seven points of the changelog's contract, checked against the mirror diff.
     - **Order:** onSplash's statements match Data Flow, with the rate limit first and `_live` second.
     - **Exploits:**
       - No client value reaches the splash. The handler takes `player` only, and facing and positions are the server's copies. The lead point reads only the AboardShipId attribute (server-written) and the server's hull velocity.
       - The search keys on `stolenFromUserId == victimKey` (never `~= nil`) and never scans Workspace, tags or Humanoids.
       - No `task.wait`, `WaitForChild` or `PlayerData.update` sits between the search and the let-go.
       - Every negative-key or dummy path is behind `RunService:IsStudio()`: buildCarrier, placeCarrier and devRaidCarry (through StealService.dev), devSynthItem, devSynthHold, devSinkOwn, devGrace, HullService.devSink, and carriesFrom's dummy branch.
       - **Reviewer-only:** S12's `graced(carrier)` term. No solo drill can grab twice from one rival key inside the 900 s pair lock.
     - **Kid safety:**
       - In every changed file and in StealView there is no `Explosion`, `ApplyImpulse`, `AssemblyLinearVelocity =`, `AssemblyAngularVelocity`, `BodyVelocity`, `BodyForce`, `LinearVelocity`, `VectorForce`, `AlignPosition`, `TakeDamage`, `.Health =`, `BreakJoints`, `ChangeState`, `PlatformStand` or `.Sit =`.
       - No `PivotTo` touches a player's character. placeCarrier's PivotTo moves the Studio dummy only.
       - stowInto, floatItem and devSynthHold destroy CarryWeld before PivotTo.
       - Toasts name nobody, and there is no TextBox.
     - **Privacy:**
       - `Steal_State:FireClient(` has exactly 1 site. Its argument is the loop's player, and the payload comes from that player's own key.
       - There is no `FireAllClients` and no `SetAttribute` in the diff.
       - ProtectedShot is sent only on `refused shooter`.
     - **Data:** the `PlayerData.update` sites are unchanged, and PlayerSchema's diff is empty.
     - **Value:**
       - A splash moves a chest only through releaseStolen (letGoCarried or devSynthLetGo).
       - The sink branch runs only with `isSinking(ship) and item.stolenFromUserId ~= nil`, and it sets `item.model = nil` and holder "held" before letGoInClear.
       - `item%.grabbedAt%s*=` has the 3 field-write sites listed in the contract, plus newItem's constructor field.
     - **Headroom:** every script stays ≥ +30. HudController, GuideView and ShipHud.UIAnimations are byte-identical.
  4. **ui-designer** (step 4b). First, the Game Master runs two short capture sessions without helpers, then stops play and clears the Dev attributes:
     - **U1** (Edit: DevServerMode = "OpenSea", DevSeedJson = G): 8 s after join, the StealView read shows `badge=true count=3`. Run screen_capture.
     - **U2** (DevSeedJson = GV):
       - from HarborSpawn (not aboard), run `DH("Respawn", "<name>", 3)`, then apron away, `DH("GiveChest", "<name>", "Gilded", 1)`, SpawnRival (port) and 'RaidMe carry';
       - pass the render gate;
       - run screen_capture (SplashButton and ShieldBadge);
       - run Cam on dummy, then `capture-studio.ps1 -OutPath gamemaster/reports/cycle-018/c18-chase-marker-4b.png`.

     The ui-designer gets the image paths and reports `UI DESIGNED: 3` (SplashButton, ShieldBadge, ChaseMarker) within the UI Brief's scope. Bug #61 is not in this pass.
     - 4b'. Mirror and `mirror-gate`: PASS. R1 sees StealView fire Crew_Splash. Steal_State has no handler, so there is nothing to audit. No S0-S3.
  5. **roblox-playtester expectations:**
     - Test 1: 48 scripts. StealView is at `StarterPlayer.StarterPlayerScripts`, `--!strict`, over 8 KB.
     - Test 2: StealService is over 30 KB. StealRules also exports splashMiss and stowTravelOk. There is no `wait(`, `spawn(`, `loadstring` or `TODO`.
     - Test 3: 13 remotes.
       - Crew_Splash: the handler is StealService, and the only client sender is StealView.
       - Steal_State: FireClient in StealService only; OnClientEvent in StealView only; no OnServerEvent.
       - Main's REQUIRED_REMOTES lists both.
     - Test 4: 306 Workspace parts, Sloop 179, and no new tag. D0 reads prompts=29.
     - Test 5:
       - The three new trees match the UI Brief: names (Corner, MinTouchSize, TextLimits, ReadyStroke, DiscStroke), Scale sizes, MinTouchSize 44x44, KeyLabel TextColor3 #FFFFFF, and no TextBox.
       - In Edit, SplashButton.Visible, ShieldBadge.Visible and ChaseMarker.Enabled are false, and the Adornee is nil.
       - Every other ScreenGui matches the cycle-17 mirror.
     - Test 6: the config reads match S2c18. Content.Messages 44-45 are ProtectedVoyages and ProtectedShot. `Server.OpenSeaEnabled` is false.
     - Test 7: the reviewer's greps.
     - Test 8: a Harbor boot (no DevServerMode) has no error and no `StealService:` or `StealView` line. After 10 s the census reads `steal=0 point=0 attrs=0 playerAttrs=0 carrier=false`.
  6. **Game Master drill sessions** (Memory store; the helpers are installed; arm the Toast log at the start of each session):
     - **Session H, Harbor parity** (Edit: DevSeedJson = G, no DevServerMode). Arm the state spy.
       - **H1**, 8 s after join:
         - `DH("Steal", "<name>")` → `dark`;
         - the census → `steal=0 point=0 attrs=0 playerAttrs=0 carrier=false`;
         - the StealView read → `splash=false fill=1.00 ready=false key=false bound=false badge=false count= fillOn=false shield=1.00 chase=false uid=nil hints=[]` (the Edit values; a `PressScale` UIScale under SplashButton is expected);
         - after 10 s, M18State reads "".
       - **H2**, the refusal:
         - Client `local r = game.ReplicatedStorage.Remotes.Crew_Splash for i = 1, 50 do r:FireServer(i, "x", Vector3.new(1, 2, 3)) task.wait(0.02) end return "sent 50"` → `sent 50`. Then:
           - get_console_output has no new line (no "invocation queue", no StealService);
           - `DH("Steal", "<name>")` → `dark`;
           - M18State reads "", and the census is unchanged.
         - Then Client `local r = game.ReplicatedStorage.Remotes.Steal_State for i = 1, 50 do r:FireServer(1) task.wait(0.02) end return "sent 50"`. Record any console line. A queue warning is a precedent note (Ui_Notify and Harbor_FriendList behave the same), not a FAIL.
       - **H3:** press F three times (`user_keyboard_input`). The StealView read is unchanged, and there is no toast.
       - **H4**, bank parity (cycle 17's H2, verbatim):
         - GiveChest Small 1 and Captain 2 → `given` twice;
         - SaveNow, then PeekStore A;
         - at the hatch stand point, Face and hold the BankPrompt;
         - the toasts contain 18 and no 44 or 45, and Doubloons reads 300;
         - SaveNow, then PeekStore B. B − A is exactly doubloons +200, valueBanked +200, chestsBanked +2 and voyagesBanked +1, with protectedVoyagesLeft 3 unchanged.
       - **H5:** the console shows no StealService or StealView line.
       - **H6**, despawn parity:
         - `DH("GiveChest", "<name>", "Small", 1)` → `given`;
         - Pier respawn → `Ship_<UserId> berth=3`;
         - within 3 s, `DH("Cargo", "<name>")` shows exactly one rack row, typeId Small at slot 1 (held and restored, M4), and the toasts contain 22.
       - A miss in H is HIGH, for the luau-scripter.
     - **Session P, the Protected view** (Edit: DevServerMode = "OpenSea", DevSeedJson = G):
       - **P1**, 8 s after join:
         - the Steal read: `own.protected=true` and `view.protected=true view.left=3 view.chase=0 view.shieldLeft=0`;
         - the StealView read: `splash=false bound=false badge=true count=3 fillOn=false chase=false`;
         - within 20 s of join, the toasts contain 44.
       - **P2:**
         - Pier respawn, then apron away;
         - SpawnRival (port) → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`;
         - teleport to the stand point and wait 2 s;
         - the Hint read → `hint=Ends your protection 🛡️` (step 0e's glyph), and the Server read of `workspace.Ships.Rival_1.RackBase.StealPoint.StealPrompt.ObjectText` → "".
       - **P3:** the Steal hold (Rival_1) → grabbed. The toasts contain 41, then 43 within 6 s. Within 1 s: `view.protected=false view.left=0`, and the StealView read shows `badge=false`.
       - **P4:** Client Cargo_Drop on the rival deck → `Carrying=false`, `cargo.floatingFor["-1001"]=1`, and the toasts contain 42.
       - **P5**, ProtectedShot:
         - `DH("Rejoin", "<name>", GP)` → `started`. Within 20 s the toasts contain a new 44;
         - Pier respawn, then SpawnRival (port);
         - teleport to own-local (-5.5, 8, -5); Face CannonPort1's seat; force-hold → AtCannon=true; wait 1.5 s;
         - Fire (AimDown and up to 3 shots, 3.5 s apart, as V5) until `pvp=refused shooter`. The toasts contain exactly one 45;
         - one more Fire 3.5 s later that reaches the hull → still `refused shooter`, and still exactly one 45;
         - LeaveCannon.
       - **P6**, a protected bank:
         - GiveChest Small 1 → `given`; apron back;
         - at the hatch stand point, Face and hold the BankPrompt → the toasts contain 18, then 44 within 6 s;
         - `view.left=2`, and the StealView read shows `count=2`.
       - **P7:** the console shows no error.
     - **Session SP, splash and chase** (Edit: DevServerMode = "OpenSea", DevSeedJson = GV):
       - **SP0:** arm the state spy. Pier respawn, then apron away. `DH("GiveChest", "<name>", "Gilded", 1)` → `given`. SpawnRival (port) → `rival=Rival_1 key=-1001 …`.
       - **SP1**, marker, button and badge:
         - 'RaidMe carry' → `grabbed uid=<u1> type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15`;
         - within 1 s:
           - the toasts contain 37;
           - the Steal read: `own.cargo=0`, `own.shieldLeft` 295..300, `view.chase=<u1>`, `view.shieldLeft` 295..300, `view.protected=false`, `carrier.rig=R15 standing=true holding=true`;
           - the census: `attrs=0 playerAttrs=0 carrier=true`;
           - the StealView read: `splash=true fill=1.00 key=true bound=true badge=true count= fillOn=true shield≥0.98 chase=true uid=<u1>`;
         - 1 s after the carry, the Dummy read → `parent=Workspace display=None health=AlwaysOff state=false anchored=<n>/<n> collide=0 touch=0`;
         - run Cam on dummy, then `capture-studio.ps1 -OutPath gamemaster/reports/cycle-018/c18-chase-marker.png`, then restore the camera. Expect the gold 🧰 disc above the chest and no name.
       - **SP1b**, the guards:
         - teleport to own-local (-5.5, 8, -5); Face `own.CannonPort1.CannonSeat`; force-hold → AtCannon=true;
         - the StealView read shows `splash=false bound=false chase=true`;
         - Client `game.ReplicatedStorage.Remotes.Crew_Splash:FireServer()` → `splash.last="refused character"`;
         - LeaveCannon → within 1 s, `splash=true bound=true`;
         - apron back; wait 4 s; Client FireServer → `splash.last="refused zone"`; apron away.
       - **SP2**, a miss and the cooldown. Start at least 4 s after SP1b's last press, and at least 4.5 s after SP1's RaidMe (`synth[1].since` ≥ 4):
         - teleport to own-local (0, 8, 6) and wait 2 s;
         - press F (`user_keyboard_input`);
         - within 1 s: `splash.last="refused range"`, `splash.readyIn` 2.5..3.5, the StealView read shows `fill<0.50`, `view.chase=<u1>`, and there is no 38;
         - 0.5-1.5 s after the F press, Client `game.ReplicatedStorage.Remotes.Crew_Splash:FireServer()` (a reported transport) → `splash.last="refused cooldown"`, and `readyIn` is not above the previous read;
         - wait 4.5 s → `fill=1.00`.
       - **SP3**, immunity:
         - `DH("RivalLetGo", "<name>")` → `back slot=1`. The toasts contain 38. `own.cargo=1`, `view.chase=0`, `carrier.holding=false`, and the StealView read shows `splash=false chase=false bound=false`;
         - `DH("ShieldEnd", "<name>", "own")` → `shield=0`;
         - SpawnRival (port) → `rival=Rival_2 key=-1002 …`. The Steal read has no `carrier` key, and the census reads `carrier=false`;
         - teleport to Rival_2's carrier stand point; TurnTo (`Rival_2`) → dist 5.5..6.5, dot ≥ 0.99;
         - arm the press (Client): `local r = game.ReplicatedStorage.Remotes.Crew_Splash assert(workspace:FindFirstChild("RivalCarrier") == nil) task.spawn(function() local t0 = os.clock() repeat task.wait(0.05) until workspace:FindFirstChild("RivalCarrier") or os.clock() - t0 > 20 r:FireServer() end) return "armed"`;
         - 'RaidMe carry' → `grabbed uid=<u2> … carrier=RivalCarrier`;
         - within 1 s: `splash.last="refused immune"`. If it reads `splashed …` and `synth[1].since` was ≥ 4 at the press, the row is VOID. Re-run from SpawnRival.
       - **SP4**, the splash:
         - wait until 4.5 s after SP3's press;
         - TurnTo (`Rival_2`); the StealView read shows `ready=true`;
         - Push read A;
         - SplashButton click;
         - within 1 s:
           - `splash.last="splashed uid=<u2> result=back slot=1"`, `own.cargo=1`, `view.chase=0`, `carrier.holding=false`;
           - after the last 37, the toasts contain 38;
           - the StealView read shows `splash=false chase=false bound=false badge=true fillOn=true` (the shield stays: the decision);
           - Client `local a = workspace.Terrain:FindFirstChild("StealSplashFx") return a ~= nil and a:FindFirstChild("Burst") ~= nil` → `true`;
         - Push read B: `dummy` equal to A's to 3 decimals, `dhp=100` (with `rig=min`, the position alone is the proof), `me` within 0.5 studs of A, `v<0.5`, `hp=100`.
       - **SP5**, the robbed robber:
         - teleport to Rival_2's stand point (3, 8, -13); the Steal hold (Rival_2) → `cargo.carrying.stolenFrom=-1002`;
         - teleport to own-local (0, 8, 6), wait 2 s, then Client Cargo_Drop → `own.cargo=2`;
         - ShieldEnd own;
         - SpawnRival (port) → `rival=Rival_3 key=-1003 …`;
         - 'RaidMe carry' → `grabbed uid=<u3> type=Gilded slot=2 … carrier=RivalCarrier`;
         - within 1 s: the toasts contain 37, `cargo.synth[1].stolenFrom=-1002`, `view.chase=0`, `view.shieldLeft` 295..300, and the StealView read shows `splash=false chase=false badge=true`;
         - teleport to Rival_3's carrier stand point; TurnTo (`Rival_3`); wait 4.5 s; Client FireServer → `splash.last="refused none"`.
       - **SP6**, the travel floor:
         - SpawnRival (farstarboard) → `rival=Rival_4 key=-1004 tier=0 cargo=2 value=550 inSafe=false`;
         - teleport to Rival_4's stand point and wait 2 s;
         - run one Client chunk: the Steal hold (`Rival_4`) without its last line (the `return`), followed by:
           ```lua
           local t0 = os.clock()
           task.wait(0.3)
           lp.Character.HumanoidRootPart.CFrame = workspace.Ships["Ship_" .. lp.UserId].HullRoot.CFrame * CFrame.new(0, 8, 6) -- the exploit stand-in (reported)
           task.wait(1.0)
           local aboard = lp:GetAttribute("AboardShipId")
           game.ReplicatedStorage.Remotes.Cargo_Drop:FireServer()
           task.wait(0.3)
           return string.format("carrying=%s aboard=%s t=%.1f", tostring(lp:GetAttribute("Carrying")), tostring(aboard), os.clock() - t0)
           ```
         - expect `carrying=true`, `aboard` equal to your ship's ShipId (not ""), and `t<2.0`. That is inside the 2.99 s floor, aboard your own deck, so the floor is the refusal. With `aboard=""` the row is VOID: carry on, and the floor then rests on S1c18's `t*` rows and the reviewer;
         - the Steal read: `cargo.carrying.stolenFrom=-1004`, `own.cargo=1`;
         - when `cargo.carrying.since` ≥ 4, Client Cargo_Drop from the same spot → within 1 s `Carrying=false`, `own.cargo=2`, and a `cargo.rack` row with `stolenFrom=-1004`.
       - **SP7**, the sink and grace arming:
         - apron back;
         - 'SinkOwn' → `sinking=true`;
         - within 20 s: `own.sinking=false`, `own.cargo=1`, and `cargo.rack` is exactly one row, `slot=1 typeId=Gilded` with no `stolenFrom`;
         - `cargo.floatingFor` has no "-1004" key: a synthetic victim has no ship, so the held let-go is lost, the documented LOW;
         - the toasts contain 22; `graceArmed=true`; `own.graceLeft=0`.
       - **SP8**, the grace starts outside and ends at your cannon:
         - apron away → within 0.5 s `graceArmed=false` and `own.graceLeft` 55..60;
         - `DH("RaidMe", "<name>")` → `refused protected`;
         - SpawnRival (port) → `rival=Rival_5 key=-1005 …`;
         - teleport to own-local (-5.5, 8, -5); Face; force-hold → AtCannon=true; wait 1.5 s;
         - Fire (AimDown and up to 3 shots) until one reaches → `pvp=allowed`, `rival.hull=80`, `own.graceLeft=0`.
       - **SP9**, a graced target:
         - 'GraceStart rival' → `graceLeft=60`. Within 0.5 s, `rival.prompt=false`;
         - Fire (3.5 s gaps) until a shot reaches → `pvp=refused grace`, `rival.hull=80`, and no 45;
         - 'GraceEnd rival' → `graceLeft=0`. Within 0.5 s, `rival.prompt=true`;
         - Fire → `pvp=allowed`, `rival.hull=60`;
         - LeaveCannon.
       - **SP10:**
         - the console shows no error;
         - the census reads `attrs=0 playerAttrs=0`;
         - Client `return game.Players.LocalPlayer:GetAttribute("M18State")`: no entry equals the one before it, and the log holds an entry ending `|<u1>]` and a later entry ending `|0]`.
       - A miss in SP1-SP9 is HIGH, for the luau-scripter. SP1's capture is judged by the Game Master and the ui-designer.
  7. **computer-player calls:**
     - call H: the unseeded M1 + Fight regression in Harbor mode (no Dev attribute). It also checks that the console shows no StealService or StealView line;
     - call T: Part A of the Treasure walkthrough (M4), in Harbor mode. This is the M4 stow regression for withinStowRange;
     - call SC: "Splash and chase walkthrough (M5c2, cycle 18)", at the end of PLAY-TEST WALKTHROUGH.
  8. **Step-8 lists:**
     - **buglist:** #61 stays open, annotated "(cycle 18: not folded; any fix changes the live Harbor HUD; next Harbor-visible slot)". Add any new finding.
     - **next_planned:**
       - remove the M5c2 row;
       - amend M5d: "[cycle 18] the splash, the chase and Steal_State key on the first victim alone (StealService.carriesFrom). M5d makes them first-victim crew tests (a crewmate may splash and see the marker). The badge's Protected and voyages become the crew's, and the respawn grace becomes per ship";
       - amend M5f: "robberies and timesRobbed never feed a tier, renown, reward or board (cycle 18 alt-shield decision)";
       - amend M5g: "[cycle 18] L14 has its splash step. L0's M5c2 precondition is met once cycle 18 is staged. Analytics watch for repeated robberies by one account pair (the accepted alt shield)".
     - **decisions.md:**
       - Steal_State as the owner-only channel (FireClient; numbers only; on change; Protected shown only when writable);
       - Crew_Splash connected on every server before the Harbor return;
       - the first-victim splash: a 120° full cone, a 10-stud range with a lead-point second try, a 4 s client / 3.5 s server cooldown, and 4 s immunity;
       - the alt shield ACCEPTED, with the tier invariant;
       - the grace: armed at a sink respawn, started outside the zone, ended by your grab or cannon, never immune while attacking;
       - the travel floor: 34.8 studs/s with a slack of 16;
       - an OpenSea sink sends stolen rack chests home as held data;
       - the anchored RivalCarrier, built before its grab;
       - the far drill rival at 120 starboard;
       - #61 not folded.
     - **waiting_on_aiden** (never remove an entry):
       - annotate #6: "(cycle 18: the splash is built, cargo-only: no avatar push, damage or knockback; still not needed)";
       - annotate #35: "(cycle 18: L14 gains the splash step; L0's M5c2 precondition is met once cycle 18 is staged)";
       - merge roblox-publisher's WAITING ON AIDEN entry (the cycle-18 Path B publish).
     - **ROLLBACK line:** "git revert --no-edit a4da3e6..<last cycle-18 commit>. This reverts every cycle-18 commit after a4da3e6, which holds the cycle-17 STAGED v210 record. In Studio (Edit):
       - delete StarterPlayer.StarterPlayerScripts.StealView, StarterGui.ChaseMarker, StarterGui.ShipHud.SplashButton, StarterGui.ShipHud.ShieldBadge, ReplicatedStorage.Remotes.Crew_Splash and ReplicatedStorage.Remotes.Steal_State;
       - re-sync Balance, Content, StealRules, CargoService, HullService, StealService and Main from the reverted mirror.

       No part, tag or attribute was created. There is no data step: no schema change and no new saved write. v210 is the stage's rollback target. Restoring a version in Version History also reverts the team's working place (HOLD FAST), so that restore is Aiden's call."
- **M5b-M5g** (the rest of "Open Sea", sliced in cycle 14; one line each, and the next_planned rows above give each slice's scope):
>>>>>>> REPLACE

### P41 — Build Order list: M5c2 line
<<<<<<< FIND
  - **M5c2** Splash and chase: Crew_Splash, the RivalCarrier dummy, StealView (marker, splash button, shield badge), the owner-only shield and Protected delivery, and a PvP respawn grace.
=======
  - **M5c2** Splash and chase (cycle 18, dark on live servers): Crew_Splash, the RivalCarrier dummy, StealView (marker, splash button, shield badge), the owner-only Steal_State, the PvP respawn grace, the stolen-stow travel floor, and an OpenSea sink that sends stolen rack chests home (above).
>>>>>>> REPLACE

### P42 — Part Budget: M5c2 slice
<<<<<<< FIND
**M5c1 slice (cycle 17):**
=======
**M5c2 slice (cycle 18):**
- **Workspace in Edit:** 306 BaseParts, unchanged. The world-builder is not called.
- **ServerStorage:** unchanged.
- **Runtime:**
  - SplashButton, ShieldBadge, ChaseMarker and the burst Attachment are GUI or client-only: 0 parts.
  - The Studio-only RivalCarrier (an R15 of about 15 parts, or a 1-part rig) exists one at a time, in drills only. It is never in Edit or live.
- The 2,800 total holds, and the reserve stays at 208.

**M5c1 slice (cycle 17):**
>>>>>>> REPLACE

### P43 — Walkthrough: cycle-18 quality-gate order
<<<<<<< FIND
## PLAY-TEST WALKTHROUGH
**Cycle 17 (M5c1 Steal).** The quality gate runs in the order given by Build Order "M5c Steal (cycle 17)":
=======
## PLAY-TEST WALKTHROUGH
**Cycle 18 (M5c2 Splash and chase).** The quality gate runs in the order given by Build Order "M5c2 Splash and chase (cycle 18)":
- the Game Master's D0, S1, S1c18, S2c18, the glyph step and the clearance read (Edit);
- the step-4b capture sessions U1 and U2;
- sessions H (Harbor parity), P (Protected view) and SP (splash, chase, floor, sink, grace);
- computer-player call H (the unseeded M1 + Fight regression, Harbor), call T (Treasure Part A, Harbor) and call SC ("Splash and chase walkthrough (M5c2, cycle 18)");
- mirror-gate PASS, with PlayerSchema byte-identical.

The cycle's goal and proof come from call SC. Within 2 s of its splash:
- `Workspace.Ships.Ship_<UserId>.CargoCount == 1`;
- the Steal read's `splash.last` starts with `splashed uid=` and contains `result=back`.

Only L14 of "The M5g live script" proves a real two-client splash.

**Cycle 17 (M5c1 Steal).** The quality gate runs in the order given by Build Order "M5c Steal (cycle 17)":
>>>>>>> REPLACE

### P44 — Walkthrough: Splash and chase (M5c2, cycle 18)
<<<<<<< FIND
### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
=======
### Splash and chase walkthrough (M5c2, cycle 18)
**Goal:** a rival carrier walks off with your chest. Go after it and splash it back to your ship.

**Proof** (Server). Within 2 s of step 8's splash:
- `Workspace.Ships.Ship_<UserId>` has `CargoCount == 1` (CargoService);
- `DH("Steal", "<name>")` shows `splash.last` starting with `splashed uid=` and containing `result=back`, and `view.chase=0`.

**Setup** (by the Game Master, before the call):
- The helpers are installed.
- In Edit, `DevServerMode = "OpenSea"` and `DevSeedJson = GV`. No other Dev attribute is set.
- The render gate has passed.
- The round budget is 30 and the wall clock is 25 min. The computer-player starts and stops the session.
- It is given these Terms verbatim from Build Order "M5c2 Splash and chase (cycle 18)": the Steal read, the apron moves, Pier respawn, the carrier stand point, TurnTo, the StealView read, the SplashButton click, and the Toast log arm and read.
- Its DevHooks calls are Respawn, GiveChest, SpawnRival, RaidMe and Steal, each with the player name first.

**Controls:**
- character_navigation on decks and in the water;
- E for ClimbPrompt;
- F, or a left click on `LocalPlayer.PlayerGui.ShipHud.SplashButton` (user_mouse_input);
- Space to jump overboard.

**Hazards per zone:**
- `Workspace.Map.HarborCove`: the water around Berth 3. Swimming is expected, and there is no damage.
- `Workspace.Ships.Rival_1`: none.
- `Workspace.RivalCarrier`: it does not collide, so you can walk through it. That is expected.

**Steps:**
1. Spawn at `Workspace.Map.HarborCove.HarborSpawn`. Eight seconds after join, the Steal read shows `mode=OpenSea`, `own.protected=false` and no `rival` key, and `DataState == "Ready"`. Run the Toast log arm.
2. From the pier, not aboard, run `DH("Respawn", "<name>", 3)` → `Ship_<UserId> berth=3`. Move the apron away (Server).
3. `DH("GiveChest", "<name>", "Gilded", 1)` → `given`. Your ship reads `CargoCount == 1`.
4. `DH("SpawnRival", "<name>", 0, "port")` → `rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`.
5. `DH("RaidMe", "<name>", "carry")` → `grabbed uid=<u> type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15` (`rig=min` is accepted; report it). Within 1 s:
   - the toasts contain 37;
   - `CargoCount == 0`;
   - the StealView read shows `splash=true chase=true uid=<u> badge=true`.
6. Board your ship:
   - character_navigation over `Workspace.Map.HarborCove.Berth3.Gangplank` to own-local (6, 8, 0);
   - walk to own-local (-9, 8, 0) and jump;
   - navigate to `Workspace.Ships.Rival_1.LadderStarboard` and press E.

   Within 3 s the Steal read shows `onRival=true`.
7. Navigate to rival-local (-4, 8, -9), then to (-4, 8, -4). Convert each with `Rival_1.HullRoot.CFrame:PointToWorldSpace`. The StealView read shows `ready=true`. If not, run TurnTo (`Rival_1`) once (reported) and read again.
8. At least 4 s after step 5, click `LocalPlayer.PlayerGui.ShipHud.SplashButton`, or press F.
9. Within 1 s:
   - the toasts contain 38;
   - the proof reads hold;
   - the StealView read shows `splash=false chase=false`.
10. Stop play (`start_stop_play`, `is_start: false`) and confirm Edit.

**Abort if** the build is broken, not the player:
- step 1 shows `mode=Harbor` or `dark`;
- step 5's reply lacks `carrier=RivalCarrier`;
- SplashButton never shows within 2 s of step 5;
- `splash.last` reads `refused cone` or `refused range` after two TurnTo attempts (report the read);
- any console error names StealView, StealService or CargoService.

### The M5g live script (Aiden; Private stage; filed at M5b staging, run at M5g)
>>>>>>> REPLACE

### P45 — M5g live script L14: the splash step
<<<<<<< FIND
  - **Record:** any moment when a prompt showed but the grab did nothing, and the time from release to the carry.
=======
  - **Record:** any moment when a prompt showed but the grab did nothing, and the time from release to the carry.
  - **The splash (cycle 18, M5c2).** While B carries a chest grabbed from A (more than 4 s after the grab, outside safe water), A comes within 10 studs, faces B, and taps "🌊 Splash" (F on a keyboard). Repeat it once with both on sailing decks.
    - PASS:
      - the chest returns to A's rack ("Your chest is back on your ship! 🧰"), and B sees "The chest slipped away 🌊";
      - B's avatar does not move, fall or lose health;
      - only A saw the gold 🧰 disc over the chest, and B's screen shows none;
      - A's 🛡 badge showed during the shield;
      - no name appears anywhere.
    - **Record:**
      - the distance, and how many taps missed (on moving decks too);
      - any phone that drew the shield glyph as a box (the fallback is ⭐);
      - whether a sunk player understood the respawn grace without a badge.
>>>>>>> REPLACE

### P46 — Risk Areas: cycle-18 entries
<<<<<<< FIND
## Risk Areas
- **HIGH [cycle 17]: any steal surface on a live Harbor server.**
=======
## Risk Areas
- **HIGH [cycle 18]: a splash, a push or new UI on a live Harbor server.**
  - Mitigations:
    - Crew_Splash's handler is rate-limited and returns at `_live` before writing anything;
    - Steal_State is sent only from the OpenSea Heartbeat;
    - StealView returns before any wait, connection, bind or write unless ServerMode is "OpenSea";
    - the new GuiObjects are hidden in Edit (UIAnimations' PressScale is invisible while hidden);
    - the CargoService floor is reached only with `grabbedAt`, and the sink branch only for stolen items.
  - Proof: session H (H1-H6), playtester Test 8, computer-player calls H and T, and the reviewer's seven-point contract.
- **HIGH [cycle 18]: the owner-only state leaking to other clients.**
  - Mitigations:
    - one `FireClient(player, …)` site, with the payload from that player's own key;
    - no attribute and no FireAllClients;
    - the chase uid goes only to the chest's first victim;
    - ProtectedShot only for the shooter's own protection.
  - Proof: the census's `playerAttrs=0` and the reviewer's grep. Solo Play cannot show a second client, so L14 records it.
- **MEDIUM [cycle 18]: a splash moving an avatar.**
  - Mitigations:
    - the splash changes only the chest;
    - CarryWeld is destroyed before every PivotTo;
    - the burst is client particles only;
    - the kid-safety grep list.
  - Proof: SP4's Push read (the dummy root does not move, so the weld order holds; your root and Health are unchanged) and L14.
- **LOW [cycle 18]: a teleporting first victim can splash,** because character positions are client-reported. The value only goes home to its owner, and the cooldown and immunity bound it. Accepted.
- **LOW [cycle 18]: the lead-point second try** lets a victim on a sailing deck splash a carrier up to about 13 studs from the server's raw copy, in the direction of travel. That is intended: it matches what the victim's own screen shows. A moving-deck splash is L14 evidence only.
- **LOW [cycle 18]: Steal_State has no server handler,** so a client's FireServer queues unhandled. This is the same as Ui_Notify and Harbor_FriendList. H2 records the console. Accepted.
- **LOW [cycle 18]: the ChaseMarker hides beyond streaming.** StreamingTargetRadius is 1024 and MaxDistance is 1000, and carries stay within 250 of the grab. Accepted, with no AddPersistentPlayer.
- **LOW [cycle 18]: CrewController reads any Ui_Notify as a voyage answer.** A ProtectedVoyages toast 12 s after join can clear a pending client send flag. The server's voyage checks still hold.
- **LOW [cycle 18]: the RivalCarrier is anchored,** so it shows no physics push. The weld-order check and the greps carry the proof, and L14 checks real avatars.
- **LOW [cycle 18]: a floated stolen chest's prompt carries a replicated `ForUserId`.** This predates cycle 18; the splash makes it more frequent. Accepted, because the chest is visible in the world anyway.
- **LOW [cycle 18]: a sunk owner idling in the harbor keeps his armed grace until he leaves the zone.** This is intended (a safe exit). It ends at his first grab or cannon contact.
- **HIGH [cycle 17]: any steal surface on a live Harbor server.**
>>>>>>> REPLACE

### P47 — Risk Areas: PvP harassment residual
<<<<<<< FIND
  - Residual: there is no respawn grace yet. A camper outside the band can sink an unprotected ship again as it leaves the zone. A grace (`Steal.RespawnGraceSeconds`) is required in M5c2. The M5g live gate opens only after M5c2 passes the quality gate (L0; #35).
=======
  - [cycle 18] The respawn grace is built. For 60 s from the moment a respawned ship leaves the grown zone, it takes no player hit and cannot be robbed. It ends early only at the owner's own grab or cannon contact. Proof: SP7-SP9 and the S1c18 `hitGraced` row. The M5g live gate opens only after cycle 18 passes the quality gate and is staged (L0; #35).
>>>>>>> REPLACE

### P48 — Risk Areas: the travel floor
<<<<<<< FIND
  - Accepted while dark. M5c2 adds a stow travel-time floor for stolen chests before M5g.
=======
  - [cycle 18] The stolen stow's travel-time floor is built (`elapsed × 34.8 ≥ distance − 16`). A teleporter waits up to 6.7 s on his own deck while his carry is still answerable, and an honest kid is never refused. Proof: SP6 and the S1c18 `t*` rows.
>>>>>>> REPLACE

### P49 — Risk Areas: the alt shield decision
<<<<<<< FIND
  - M5c2 decides it before the M5g gate. One candidate: a let-go that sends a chest back to the owner it was grabbed from ends the shield that grab started.
  - Proof today: the reviewer's walk only.
=======
  - [cycle 18] Decided: ACCEPTED.
    - No value moves.
    - Ending the shield at a return would punish a real victim who splashed his chest back.
    - Invariant: robberies and timesRobbed never feed a tier, renown, reward or board (M5f).
    - M5g analytics watches for repeated robberies by the same account pair. Revisit at M5d.
  - Proof: SP4 (the shield survives the splash) and the reviewer's walk.
>>>>>>> REPLACE

### P50 — Risk Areas: rage budget line
<<<<<<< FIND
  - the chest marker (there is no revenge marker) and the splash come in M5c2;
=======
  - [cycle 18] the victim-only chest marker (there is no revenge marker), the splash, the shield badge and the respawn grace; and an OpenSea sink of the thief's ship sends stolen rack chests home;
>>>>>>> REPLACE

### P51 — Mobile Checklist and WAITING ON AIDEN (cycle 18)
<<<<<<< FIND
  - Workspace holds 306 parts in Edit, unchanged.

## WAITING ON AIDEN
Cycle 17 (M5c1) raises no new entry:
=======
  - Workspace holds 306 parts in Edit, unchanged.

- [x] M5c2 (cycle 18):
  - The splash has a touch path. SplashButton is 0.12 × 0.13 of the screen (101x51 px at 844x390), with a 44x44 MinTouchSize (UIAnimations' press scale shrinks it briefly during a tap). It is clear of the jump zone and both CoreGui corners.
  - F is the keyboard path.
  - ShieldBadge and ChaseMarker are not interactive. The hint rides the engine prompt on every device.
  - Workspace holds 306 parts in Edit, unchanged.

## WAITING ON AIDEN
Cycle 18 (M5c2) raises no new entry:
- Nothing is sold, priced, random-for-money or tradeable, and nothing is spent.
- The splash is cargo-only and needs no questionnaire change, so #6 stays "not needed".
- Everything is dark on every live server. Staging uses the usual Path B publish, which roblox-publisher raises at step 8.

At step 8 the Game Master annotates #6 and #35 (Build Order M5c2, step 8). It never removes an entry.

Cycle 17 (M5c1) raises no new entry:
>>>>>>> REPLACE

### P52 — Sources: cycle 18
<<<<<<< FIND
Sources:
- Cycle 17 (TYPE B re-check, 2026-10-07):
=======
Sources:
- Cycle 18 (TYPE B re-check and M5c2 facts, 2026-10-08):
  - [Classic Pirates](https://www.roblox.com/games/101707017576090) (game page via web search: "Sink ships. Raid islands. Steal gold. Become feared."; no active servers)
  - [Cargo Pirates (BETA)](https://www.roblox.com/games/2992586197) (re-found by the same search)
  - [Pilfering Pirates: A Beginner's guide (Sportskeeda)](https://sportskeeda.com/roblox-news/pilfering-pirates-a-beginner-s-guide) (same search; a team round game)
  - [Players.CreateHumanoidModelFromDescriptionAsync (Roblox docs)](https://create.roblox.com/docs/en-us/reference/engine/classes/Players) (survey read)
  - Survey reads: [RemoteEvent](https://create.roblox.com/docs/reference/engine/classes/RemoteEvent), [network ownership](https://create.roblox.com/docs/physics/network-ownership), [BillboardGui](https://create.roblox.com/docs/reference/engine/classes/BillboardGui), [streaming](https://create.roblox.com/docs/workspace/streaming), [ParticleEmitter](https://create.roblox.com/docs/reference/engine/classes/ParticleEmitter)
- Cycle 17 (TYPE B re-check, 2026-10-07):
>>>>>>> REPLACE

### P53 — Files read: cycle 18
<<<<<<< FIND
Files read (cycle 17):
- Round 1:
=======
Files read (cycle 18):
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\architecture.md: the header and notes, changelog 17, Originality, Content Label, the Service tree, Scripts Detail (StealService), Data Flow (rows, pushes, Steal rules), the Config Steal/Splash/Dev rows, Content Messages 1-43, the UI Brief (M5c1), Signature Moments, the Script Modifications head, Progression Arc, Build Order M5c (Terms, steps 0-3), Part Budget, PLAY-TEST WALKTHROUGH (cycle-17 order, M5g L14), Risk Areas, Mobile Checklist, WAITING ON AIDEN and Sources.
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\gamemaster\src-mirror\ (a4da3e6):
  - read whole: StealService, StealRules, UIAnimations (ShipHud);
  - read in part: CargoService (header, types, state, withinStowRange, stowInto, floatItem, stampStolen, releaseStolen, letGoInClear, letGoCarried, stowSlot, placeOnDeath, onCarrierDown, onPickup, onStowPrompt, onDrop, onShipDespawning, onShipPreparing, grabFromRack, letGoFromShip, letGoUnanswerable, clear, the dev functions), ShipRegistry (release, listeners, scheduleRespawn, sinkDespawn, getShipById, releasePart, inSafeZoneGrown, devDespawnRival), HullService (header, beginSinking), Balance (RemoteCooldowns, Ui, Steal, NewPlayer, Dev), Content (header, Messages, the Content table), Main (header, REQUIRED_REMOTES comment, the DevHooks steal branch), BoardingService (CharacterParts, getCharacter, isAboard, standingOn).
- C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\.claude\agents\luau-notes.md (cycle 17 read; conventions unchanged).

Files read (cycle 17):
- Round 1:
>>>>>>> REPLACE

=== DECISION SUMMARY ===

**Scope.** Every part of the M5c2 next_planned row is built in cycle 18, and each has a solo proof:
- Crew_Splash and the first-victim search;
- the RivalCarrier;
- the Splash rows;
- StealView with SplashButton, ShieldBadge and ChaseMarker;
- the owner-only Steal_State;
- the hint;
- ProtectedVoyages and ProtectedShot;
- the respawn grace;
- the ui-designer pass;
- the stolen-stow travel floor;
- the L14 splash step.

Two items are added:
- **An OpenSea sink sends stolen rack chests home** (exploit survey K1). The chests go as held data, so they are never placed by a drop ray under a sinking hull.
- **The far drill rival** ("farstarboard", 120 studs abeam).

Nothing moves to a later slice. A real two-client splash stays Aiden's L14 and is never gate evidence.

**Decisions:**
- **Shield bought with an alt: ACCEPTED.** It moves no value, and ending it at a return would punish a victim who splashes his chest back. M5f invariant: robberies and timesRobbed never feed rewards. M5g analytics watch for repeats.
- **#61 is not folded in.** Every fix changes the live Harbor HUD and would break the Harbor "nothing changed" proof.
- **Owner-only channel:** `Steal_State`, a server→client RemoteEvent using FireClient. It carries numbers and one boolean and is sent on a change. It is the only owner-only path: attributes replicate to every client, and Ui_Notify toasts every index.
- **PlayerSchema** is byte-identical.

**Verifier findings accepted** (checked against the mirror):
- **#1 and #28, far rival blocked:** fixed with RivalFarAbeamStuds = 120 on the "farstarboard" side, a floor of 2.99 s, and the step-0f clearance read. I chose #28's 120 over #1's 140, because 140 is 10 studs from where EastArmLedge starts (150).
- **#2 and #29, stale dummy:** confirmed at StealService:585-588, where devSpawnRival clears `_rival` before devDespawnRival. unbindShip now drops the dummy when the dummy's key equals the despawning ship's owner key, so every despawn path is covered. The extra drop in devSpawnRival is not needed, because despawn listeners run inside devDespawnRival (ShipRegistry:880-888, release:181).
- **#3 and #34, SP6 attribution:** the chunk returns aboard and elapsed time; `aboard=""` makes the row VOID.
- **#4 and #31, Hint read:** given in full. The Steal hold's lines 1-14 end inside an open `if`.
- **#5 and #30:** devGrace now rounds up (ceil).
- **#6, #7, #25 and #32, SP2 and SP3 timing:** SP2 waits at least 4.5 s after the RaidMe and fires the second press 0.5-1.5 s later. SP3 uses a press armed before the RaidMe, plus `synth[].since`.
- **#8 and #19, the R15 yield eats immunity:** the rig is now built before the grab. A new devRaidCarry wraps an unchanged devRaidMe, which is simpler than splitting devRaidMe.
- **#9:** KeyLabel TextColor3 is #FFFFFF.
- **#10, #27 and #43:** the brief now records that ShipHud.UIAnimations wires SplashButton (hover and PressScale) on every client. UIAnimations stays byte-identical and the ui-designer may not edit it. Rejected parts: changing its header to "10 buttons" (it would change a live script for a comment) and UiSkipAnim (it would lose free press feedback).
- **#11:** exact comment anchors are given for M2, M3 and S20.
- **#12 and #24:** the contract's diff and grep wording now matches C6 and counts field writes.
- **#13:** the constraints are named (Corner, MinTouchSize, TextLimits, ReadyStroke, DiscStroke).
- **#14 and #41:** the deck top is 5. The clearance check is a collidable band at y 5..12. The radius is read with inspect_instance.
- **#15:** accepted as a precedent risk. H2 now fires Steal_State 50 times and records the console.
- **#16 and #39:** a Cam-on-dummy Term is added, and the render gate is extended to clicks, F, reads and captures.
- **#17, lag on moving decks:** accepted as a second try at the lead points (inStealReach's rule; Boarding.LagLeadSeconds), only after a range or cone miss. ReadyRing measures to the carrier through CarryOffset⁻¹. This replaces the draft's "Range + ServerSlackStuds is moot" rejection.
- **#18:** Splash.ServerCooldownSlackSeconds = 0.5 is added, with an assert. readyIn reads 2.5..3.5.
- **#20:** resolved by the restructure. dropCarrier now runs only in placeCarrier, after a successful grab.
- **#21:** the fallback rig sets RequiresNeck false and BreakJointsOnDeath false. With rig=min, the dummy's position is the proof.
- **#22:** the view shows Protected only for a writable profile, while the server's fail-closed rule is unchanged.
- **#23:** ProtectedVoyages uses a per-schedule token that `clear` drops.
- **#26:** the proof cites step 8.
- **#33:** EvaluateStateMachine is false, and the Dummy read runs 1 s after the carry.
- **#35:** the step-4b capture sessions U1 and U2 need no helpers, and the ui-designer judges 844x390 by arithmetic.
- **#36:** SP1b proves the AtCannon hide and unbind, `refused character` and `refused zone`. SP2 uses F.
- **#37:** H6 adds Harbor despawn parity. The Harbor sink case is a reviewer diff.
- **#38:** clicks use `LocalPlayer.PlayerGui.ShipHud.SplashButton`.
- **#40:** SP10 asserts the spy log. The spy now logs the raw shieldUntil (%.3f), so two different pushes never print alike.
- **#42:** the tolerances are loosened and FindFirstChild is used.

**Verifier finding not taken as proposed:**
- **#44, a GraceStart-own carry drill:** it cannot run. A second grab from the same rival key is pair-locked for 900 s, and SP7 needs SP6's stowed chest. S12's `graced(carrier)` term is marked reviewer-only in step 3 instead.

**Architect's own change:**
- **The sink branch now goes through held data.** It sets `model = nil` and holder "held", then calls letGoInClear, instead of letting the chest go from the rack. The reason: releaseStolen's letGoTarget drop ray may not hit a hull in the SinkingShips collision group, so a stolen chest could float on the seabed. The held path is deterministic: back to the victim's rack, else outboard of the victim's ship, else lost.
- SP7's expectation changes to match. Rival_4 is a synthetic victim with no ship, so its chest is lost (the documented LOW), not floated.

**Survey proposals rejected:**
- **Remote name and channel:**
  - `Steal_View` became `Steal_State`, which names the payload.
  - Crew_Splash in both directions would mix directions on one remote and muddle R1 and review.
  - Ui_Notify cannot carry state: HudController toasts every index, and CrewController treats it as a voyage answer.
  - Player or PlayerGui attributes read as public and rely on replication rules the reviewer cannot grep.
- **Shield ends at a return** (`_shieldUid`, `onStolenHome`): replaced by the ACCEPT decision.
- **Grace triggers** (onSinking + onShipSpawned + RivalRespawn): onShipRespawned has a solo trigger through SinkOwn (`HullService.devSink`), and `GraceStart rival` covers the target side.
- **A symmetric grace:** an attacker must not be immune, and a kid whose shots "do nothing" is confused. Your own cannon contact ends your grace instead.
- **A grace field in the payload and a grace badge:** there is no grace UI this cycle, and 🛡 would misstate what a grace blocks. L14 decides.
- **An unanchored, server-owned dummy:** an anchored, non-colliding one is deterministic, and its root staying still still proves the weld-before-pivot order.
- **A line-of-sight ray:** the 10-stud range makes it moot, and positions are client-reported. "Range + ServerSlackStuds" was replaced by the lead-point try.
- **ConeDeg as a half-angle:** ConeDeg is the full angle (120), so the number has one meaning.
- **A travel cap of 12.8 with a slack of 16, 40 or 64:** the cap is 34.8, the true maximum body speed, so an honest kid is never refused. The slack is 16.
- **A Studio warp op:** a client-side root write in the drill chunk is the honest exploit stand-in.
- **ProtectedVoyages from BankService:** BankService stays untouched, and the Heartbeat sees the decrease.
- **ProtectedShot for the target's state:** it would reveal who is new.
- **The hint through ActionText:** it would desync HudController's ActionButton mirror. ObjectText is drawn by the engine prompt.
- **A marker on racked or held chests:** the StealPrompt answers a racked chest.
- **A list of chase uids:** one target serves both the button and the marker.
- **AddPersistentPlayer:** the marker hides beyond 1000 studs, which is inside the 1024 radius.
- **Folding #61** (survey 2's one-expression fix), **and survey 4's ProtectedShot copy change:** #61 is deferred, and the copy is kept.

**Survey facts accepted:**
- Crew_Splash is connected before the Harbor return (rate limit, then `_live`).
- REQUIRED_REMOTES has 13 entries.
- A refused press never extends the cooldown.
- `grabbedAt` exists only on stolen items, and stowSlot stays byte-identical.
- CreateHumanoidModelFromDescriptionAsync builds the dummy, with a fallback rig.
- Billboards are captured with capture-studio.ps1.
- The glyph width pre-check comes before the capture.
- The Turn term rotates the root, not the camera.
- The touch minimum is 44.
- StealView's dark gate follows CrewController's pattern.
- HudController and GuideView get 0 lines.

**Studio facts not re-measured by me** (step 0 re-measures them):
- headroom;
- StreamingTargetRadius;
- CharacterWalkSpeed 16;
- the deck clearance and the far-rival clearance (verifier reads);
- the glyph widths.

=== WAITING ON AIDEN ===
- None

The Game Master annotates the existing entries #6 and #35 at step 8 (Build Order M5c2, step 8). roblox-publisher raises its usual Path B publish entry.

Sources:
- [Classic Pirates](https://www.roblox.com/games/101707017576090)
- [Cargo Pirates (BETA)](https://www.roblox.com/games/2992586197)
- [Pilfering Pirates: A Beginner's guide](https://sportskeeda.com/roblox-news/pilfering-pirates-a-beginner-s-guide)
- [Players (Roblox docs)](https://create.roblox.com/docs/en-us/reference/engine/classes/Players)

PATCHES COMPLETE