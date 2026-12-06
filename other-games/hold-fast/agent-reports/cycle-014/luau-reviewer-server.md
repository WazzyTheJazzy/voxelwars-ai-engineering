=== REVIEW REPORT ===
Cycle: 14
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-014/luau-reviewer-server.md
Architecture: gamemaster/architecture.md (Script Modifications "Cycle 14", lines 5840-6291; Build Order M5a step 4 focus, lines 10701-10729)
Task: TYPE B "M5 Open Sea", slice M5a Open Sea foundations: server side and the live-safety rule (MatchmakingRules NEW, Main, ShipRegistry, ShipController, CannonService, AiShipService, Balance), first review.
Scope: MEDIUM — 7 scripts read in full (3,614 lines: Main 546, ShipRegistry 788, ShipController 458, CannonService 427, AiShipService 673, Balance 660, MatchmakingRules 62), 11 integration points checked (ShipMath.inBox, HullService.applyHit, ProjectileService.impact/spawn, BoardingService berth binding + onBoardPrompt + its serverMode gate, HudController.promptAllowed for Berth5-8, ShipwrightService/ChartService serverMode gates, the Remotes folder and all 6 OnServerEvent sites, the SafeZone and Berth tags on the world, ServerStorage/ReplicatedStorage Edit attributes, Players.MaxPlayers); out of scope: HudController logic (the parallel reviewer's), and the 30 byte-identical scripts (`git diff --stat 72b5312 19a3f42` touches only these 7 plus HudController and the manifest).
Completeness: every in-scope script read to its last line, counts matched. Studio equals mirror 14a for all 7 plus ShipMath, HullService, ProjectileService, RateLimiter, PlayerSchema and PlayerData: byte lengths equal and a 32-bit polynomial hash of each Source computed in Studio (execute_luau, Edit) equals the same hash over the mirror file.
Play session: none (get_studio_state: Edit only).

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Judged as a whole: agreed. remote-audit {"handlers":6,"callers":6} matches Studio (6 OnServerEvent sites, 7 RemoteEvents in ReplicatedStorage.Remotes, REQUIRED_REMOTES untouched in the Main diff; no remote added or changed). exploit-lint 0 over 39 files matches: 0 hits for loadstring, ProcessReceipt, PurchaseFinished, MarketplaceService, PolicyService, TODO; no DataStore code in the change set. schema-guard 0 matches: PlayerSchema and PlayerData are byte-identical to 72b5312 (diff stat and hash). selene 0 / stylua 0 consistent with the code read (strict headers, no deprecated API). The gate report on disk (gamemaster/reports/last-gate.json, at 08:12:47Z, after the 08:11:59Z mirror) carries 0 findings and 0 blocking.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: modeFor's comment says "StudioInvalid" means Harbor; an invalid DevServerMode actually falls to Dev.StudioServerMode
Location: ServerScriptService.Services.MatchmakingRules:27-29   (mirror: ServerScriptService/Services/MatchmakingRules.luau:28)
Expected: the comment table matches modeFor (Build Order M5a step 4: "it matches the table in modeFor's comment").   Actual: with isStudio true, devMode "Sea" and studioDefault "OpenSea", modeFor returns ("OpenSea", "StudioInvalid") (line 44 returns `fallback`, which is the valid default). The comment reads as if every "StudioInvalid" is a Harbor. Confirmed by running modeFor in Edit (reviewer row 20: OpenSea/StudioInvalid). The code and Main's warn ("...is invalid; using <mode>") are right; only the comment is off. Studio only: the live branch is untouched.
Impact: none at runtime. A future reader (M5b route work, drills) could assume a typo in DevServerMode always yields a Harbor.
Fix: luau-scripter — on the next touch of MatchmakingRules, replace the three comment lines below (comment only; each line under 100 columns). Optional in the same touch: Balance.luau:650 `-- DevServerMode attribute. Live servers never read them.` becomes `-- DevServerMode attribute. Live servers never act on them.` (Main passes Dev.StudioServerMode into modeFor on every server; modeFor ignores it off Studio).
Current code:
```lua
-- The server mode and why.
-- Studio: DevServerMode ("StudioAttribute"), else Dev.StudioServerMode ("StudioDefault"), else
-- Harbor ("StudioInvalid").
```
Replacement code (complete block, paste as-is):
```lua
-- The server mode and why.
-- Studio: a valid DevServerMode ("StudioAttribute"); no DevServerMode: Dev.StudioServerMode
-- ("StudioDefault"). An invalid DevServerMode falls to a valid Dev.StudioServerMode, and an
-- invalid Dev.StudioServerMode to Harbor (both "StudioInvalid").
```

KID SAFETY:
- Paid grants: no purchases in place (0 hits for MarketplaceService, ProcessReceipt, PurchaseFinished; Shipwright_Buy spends in-game doubloons only and is byte-identical).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable, no paid random item or trading anywhere (0 PolicyService hits; nothing random or tradeable added).
- Free text between players: none; the game tree holds no TextBox (the only TextBox is Studio's own RobloxPluginGuiService.MaterialPicker search bar, not game content) and 0 scripts reference TextBox.
- Client-supplied amount/reward/position/outcome: none; the one handler whose path changed (Cannon_Command, Fire) still takes only an index into Content.CannonCommands, and the new cannon zone is computed from the server's own HullRoot position. No damage path added: HullService.applyHit (byte-identical, rule 3 at :509-512) lands a player's ball only on an AI ship, and an open-sea server spawns none (AiShipService:661-664), so an open-sea ball can only hit the map.

VERIFIED CORRECT:
- Security:
  - Live-safety rule: `OpenSeaEnabled = false` appears exactly once, in Balance (Balance.luau:506); `OpenSeaEnabled` is read only by Main (:136) and compared only in MatchmakingRules (:48, `~= true`).
  - MatchmakingRules is pure: no require, no game/GetService/task call, no yield; returns a frozen table. Its live branch (isStudio not exactly true) reaches "OpenSea" only after `facts.openSeaEnabled ~= true` fails, and never reads devMode. Ran modeFor on the live module in Edit (require of the original, no clone): the architecture's 14 M1 rows plus 8 adversarial rows (isStudio "true" or nil with devMode "OpenSea"; openSeaEnabled nil or 1; owner id as a string; an empty facts table; NaN devMode; invalid devMode with an OpenSea default): 22 cases, 0 failed. Malformed facts fall to Harbor, or to Public only when enabled.
  - Main reads DevServerMode only under `isStudio` (:133) and passes nil otherwise, so a stray Edit attribute is ignored twice on a live server. Current Edit state is clean: ServerStorage and ReplicatedStorage carry no attributes; no DevHooks and no AgentHelpers in ServerStorage.
  - DevHooks stays unreachable from clients: a BindableFunction created only under RunService:IsStudio() (Main:531-540). Respawn validates the berth before the despawn (Main:403-412: type, NaN via `index ~= index`, ±inf via `index % 1` = NaN, whole, 1..BerthCount, explicit `berth :: number` after the guard). Mode is a pure read with or without coordinates (Main:512-526; `first :: number` / `second :: number` only after type checks; ShipRegistry.devState errors outside Studio, :771-773).
  - CannonService: onCannonPrompt (:165) and Fire (:221) both call inCannonZone; every other guard (rate limit, owner, Sinking, TutorialComplete, seat/occupant, reach, Carrying) unchanged. The InSafeZone attribute is server-written only (ShipController:111-113) and the server never trusts it: CannonService recomputes ShipRegistry.inSafeZone fresh.
- Data: no DataStore, MemoryStore, TeleportService or IsFriendsWith code in the change set (0 hits each); PlayerSchema and PlayerData byte-identical; no new store module (MemoryStore arrives in M5b).
- Memory and lifecycle:
  - Freeze handler (Main:144-149): one connection for the server's life, writes only when the value differs, so its own write re-fires once and stops (Deferred or Immediate). Only Main writes ServerMode (script_grep: every other hit is a read).
  - Boot order: MatchmakingRules require and step 4 run at Main:129-149, before step 5 (remotes), before every service require (:177-194) and before ShipRegistry.init (:196, the first init). Step 4 has no yield (GetAttribute, SetAttribute, a pure require).
  - ShipRegistry: `_bootMode` is set once, as init's first statement (:290); serverMode returns it from then on (:90-96); only Main calls ShipRegistry.init. No new player-keyed table or connection anywhere in the change set.
- Cross-system:
  - Harbor unchanged: HarborBerthOrder {1,2,3,4} equals the old BerthOrder; spawnFor's preferred-berth branch now requires `table.find(order, preferredBerth)` (:384), and a sink respawn's held berth came from the same fixed-mode order, so it is honoured; CannonService's Harbor path is exactly `inSparring(ship)` (:96-98); ShipController writes InSafeZone only for player ships in OpenSea (:111); AiShipService's Harbor spawn loop is unchanged behind a Harbor-mode return (:662-664), and scheduleRespawn / respawnAtDuelPoint run only after an AI ship existed.
  - No `berthOrder` export (local only; used by spawnFor :381 and devState :775). `BerthOrder` survives only as HarborBerthOrder / OpenSeaBerthOrder in Balance and ShipRegistry. BerthCount (8) is read only by ShipRegistry.init and Main's Respawn check.
  - inSafeZone reads SafeZone-tagged BaseParts only (:760-767) through ShipMath.inBox (part-local box test). The world has exactly one: Workspace.Map.HarborCove.HarborSafeZone, 520x200x560 at (0,52,120), unrotated, CanCollide/CanQuery/CanTouch false, Transparency 1; it covers all 8 berth pivots (z 110-200) and not Sparring (-360,0,-360). Berth1-8 are tagged with BerthIndex 1-8 and each has a ShipPivot, so init's order, pivot, count and SafeZone warns all stay silent.
  - Berth5-8 in Harbor: their BoardPrompts carry OwnerOnly true, and HudController.promptAllowed (:1435-1441) shows a berth prompt only for your own ship's BerthIndex; BoardingService.onBoardPrompt refuses a berth that is not your ship's. So the new empty berths show no prompt in a harbor.
  - Other serverMode readers (BoardingService:394, ShipwrightService:128/214, ChartService:224/262) are byte-identical and now read the cached boot mode; in Harbor they behave as before.
- Conventions: all 7 files `--!strict`; `task.*` only (no bare wait/spawn/delay hits); descriptive names; every new tunable in Balance (World orders, Server.OpenSeaEnabled, Dev.StudioServerMode); top-level locals Main 66 lines (67 names), ShipRegistry 59, CannonService 43, ShipController 27, AiShipService 67, MatchmakingRules 4, all far under 200.
- Not confirmed:
  - Runtime boot: that H4 shows no `ShipRegistry:` warn and that Mode reads `mode=Harbor reason=StudioDefault order=1,2,3,4 berths=8 safeZones=1 aiShips=1 playerShips=1`. Sessions H and O (Build Order 4b) prove it; O also proves `inSafe=true` at the berth, `aiShips=0` and `climbOwnerOnly=false`.
  - PrivateServerId / PrivateServerOwnerId on a real VIP or reserved server; unobservable in Studio (reads "" / 0 here). While OpenSeaEnabled is false every live outcome is Harbor anyway, so this matters only at M5g's Private-stage test.
  - Method note: one earlier Edit chunk required an unparented clone of Balance to read Sparring.Center / RadiusStuds, then destroyed the clone. It was never parented and changed nothing in the place; every other audit was a pure read.
  - Game Master housekeeping (not a code issue): session O sets ServerStorage.DevServerMode in Edit; clear it before any Alt+P. A live server ignores it, but it should not ship as residue.
  - Already raised by the architect, corroborated here: Players.MaxPlayers reads 60 while a Harbor spawns at most 4 player ships (spawnFor sends HarborFull to a 5th and returns nil). Pre-existing, unchanged by this cycle; the architecture's studio_ui addendum to #9 covers it.

WAITING ON AIDEN:
- None new from this review. The architect's cycle-14 studio_ui entry (Max Players <= 4 before any public launch while every server is a Harbor) stands and is corroborated above.

FIX ORDER: n/a (#1 is a comment-only LOW for the next touch)

VERDICT: PASS
