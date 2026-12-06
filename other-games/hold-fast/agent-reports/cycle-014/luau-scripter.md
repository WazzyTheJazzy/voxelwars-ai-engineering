=== SCRIPTER REPORT ===
Cycle: 14
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117; Team Create)
Report path: gamemaster/reports/cycle-014/luau-scripter.md
Architecture: gamemaster/architecture.md (Script Modifications "Cycle 14", lines 5840-6291; Build Order M5a step 2, lines 10641-10694)
Mode: E cross-cutting
Task: TYPE B "M5 Open Sea", slice M5a Open Sea foundations, Build Order step 2: Balance, MatchmakingRules (new), ShipRegistry, Main, ShipController, CannonService, AiShipService and HudController exactly as Script Modifications "Cycle 14" gives them.

Method: every script was first proven equal to mirror 13b (djb2 over Source, all 38 match the manifest). The changes were built from those files in the scratch dir and checked there with StyLua 2.5.2 (vendored, gamemaster/stylua.toml) and Selene (roblox std). Then they went to Studio in spec order as atomic `multi_edit` string edits, never a full rewrite. After each write, Studio's Source was checked byte for byte: #Source and djb2 equal the checked local file. That check is stronger than reading back the last lines.

SCRIPTS CREATED:
- ServerScriptService.Services.MatchmakingRules (ModuleScript, 63 lines, 2264 bytes, djb2 1484940209): the pure server-mode rules; `modeFor(facts): (mode, reason)` is the spec text verbatim. No require, no engine call, no yield. Its only caller is Main.

SCRIPTS MODIFIED:
(Lines follow the mirror manifest's count, newlines + 1; bytes and djb2 in brackets. [surgical] means an atomic multi_edit whose result is hash-equal to the StyLua- and Selene-checked build.)
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 648 -> 661 lines) [30673 -> 31858 B, djb2 2299371406] [surgical]
  - OpenSeaBounds holds the HarborBounds values (-560/560/-900/360) under the spec's comment.
  - World: the DefaultServerMode fallback comment, BerthCount 8, HarborBerthOrder {1,2,3,4} and OpenSeaBerthOrder {1,2,5,6,7,8,3,4}. BerthOrder is removed.
  - `Server.OpenSeaEnabled = false`, with the spec's comment.
  - `Dev.StudioServerMode = "Harbor"`, and the reworded Dev comment.
  - The spec gave no exact header text, so the header gained these two lines: "[cycle 14, M5a] World.HarborBerthOrder and OpenSeaBerthOrder (BerthCount 8), the dark switch / Server.OpenSeaEnabled and Dev.StudioServerMode, which Main passes to MatchmakingRules.modeFor."
- ServerScriptService.Services.ShipRegistry (ModuleScript, 727 -> 789 lines) [24716 -> 27390 B, djb2 1455513012] [surgical, 13 edits], changes a-g as specified:
  - a. the header;
  - b. RunService, ShipMath and SAFE_ZONE_TAG;
  - c. `_bootMode`, serverMode() returning the cached boot mode, and a local berthOrder();
  - d. init sets `_bootMode` first, then warns on both fill orders (the shortened R2 warn lines), on the OpenSea order length and on a missing SafeZone;
  - e. the serverMode comment;
  - f. spawnFor uses `order = berthOrder()`, takes a preferred berth only when `table.find(order, preferredBerth)`, and loops over `order`;
  - g. inSafeZone(point) and the Studio-only devState().
  - The step-1 comment carries the spec's sentence, rewrapped to 4 lines to keep it within column 100.
  - No berthOrder export.
- ServerScriptService.Main (Script, 485 -> 547 lines) [20789 -> 23774 B, djb2 762315639; RunContext Legacy, Enabled true, unchanged] [surgical], changes a-e as specified:
  - a. two header lines;
  - b. DEV_SERVER_MODE_ATTRIBUTE and STUDIO_INVALID_REASON;
  - c. step 4: require MatchmakingRules, then modeFor (devMode is read only under IsStudio), the StudioInvalid warn, ServerMode and ServerModeReason, and the freeze handler, which writes only on a difference;
  - d. devRespawn(player, berth) validates the berth before the despawn, and the Respawn branch passes `second`;
  - e. the DevHooks `Mode` op, a pure read (mode, reason and devState; with x and z, `inSafe=`).
- ServerScriptService.Services.ShipController (ModuleScript, 454 -> 459 lines) [15459 -> 15869 B, djb2 2317948338] [surgical]
  - publishMotion writes InSafeZone for player ships in OpenSea mode only.
  - The header's "Writes" list names InSafeZone. It is 4 comment lines, rewrapped.
- ServerScriptService.Services.CannonService (ModuleScript, 416 -> 428 lines) [13820 -> 14346 B, djb2 199069362] [surgical]
  - OPEN_SEA_MODE and inCannonZone.
  - The prompt and Fire test inCannonZone.
  - The `-- [M5] not in a SafeZone; …` line is deleted.
  - Comments: :79-80 as specified; the onCannonPrompt and Fire comments say "the cannon zone".
  - The header now reads "only inside the cannon zone (inCannonZone: SparringWaters in Harbor mode, [cycle 14] outside every SafeZone in OpenSea mode)". The stale "(until M5's SafeZone rules replace the zone test)" is dropped.
- ServerScriptService.Services.AiShipService (ModuleScript, 669 -> 674 lines) [24296 -> 24556 B, djb2 1795792483] [surgical]
  - The header line "[cycle 14] Harbor mode only: an open-sea server spawns no practice ship."
  - The deferred spawn thread returns unless serverMode() is Harbor, with the spec's comment.
- StarterGui.ShipHud.HudController (LocalScript, 1996 -> 2011 lines) [70943 -> 71778 B, djb2 1397534550] [surgical], changes a-e as specified:
  - a. CANNON gains ServerModeAttribute, OpenSeaMode and InSafeZoneAttribute;
  - b. the CannonHud type gains fireZone (with the new inSparring comment), and `_cannon.fireZone = false`;
  - c. the InSparringOnly filter reads `_cannon.fireZone`; line 975 still reads inSparring;
  - d. refreshInSparring computes fireZone (its `mode` local is inside the function);
  - e. the comment at :1787-1788.
  - 0 new top-level locals.

REMOTES:
- None: no remote was added, removed or changed. ReplicatedStorage.Remotes still holds the same 7 RemoteEvents: Cannon_Command, Cargo_Drop, Helm_Command, Ship_ReturnRequest, Shipwright_Buy, Shipwright_Equip, Ui_Notify. REQUIRED_REMOTES is unchanged. The only new call surface is the DevHooks `Mode` op on a Studio-only BindableFunction, which no client can reach.

INTERFACE CONTRACT:
- Attributes:
  - ReplicatedStorage.ServerMode (string, "Harbor" | "OpenSea"):
    - set once by Main at boot step 4, from MatchmakingRules.modeFor; Main's freeze handler puts back any later write, with a warning;
    - read by ShipRegistry once, at init (cached in `_bootMode`), and by every service through ShipRegistry.serverMode();
    - read on the client by HudController (CANNON.ServerModeAttribute).
  - ReplicatedStorage.ServerModeReason (string: StudioAttribute | StudioDefault | StudioInvalid | Reserved | Disabled | Vip | Public): set once by Main, read by DevHooks Mode.
  - Ship attribute InSafeZone (boolean): set by ShipController.publishMotion (player ships, OpenSea mode only, at Ship.AttributeHz and at attach), read by HudController. It is never written in Harbor mode or on AI ships.
  - ServerStorage.DevServerMode (string, Edit-only; the Game Master sets it before start_stop_play): read by Main only under RunService:IsStudio(). No script writes it.
- Config keys:
  - Balance.World.BerthCount = 8
  - Balance.World.HarborBerthOrder = {1,2,3,4}
  - Balance.World.OpenSeaBerthOrder = {1,2,5,6,7,8,3,4}
  - Balance.World.BerthOrder = removed (M2 reads nil)
  - Balance.World.DefaultServerMode = "Harbor" (fallback only)
  - Balance.World.OpenSeaBounds = {MinX -560, MaxX 560, MinZ -900, MaxZ 360, ArmSpanX 260, OutsideArmsMaxZ 160}
  - Balance.Server.OpenSeaEnabled = false (exactly once; read only in Main)
  - Balance.Dev.StudioServerMode = "Harbor"
- Tags:
  - SafeZone (Parts; ShipRegistry.inSafeZone, through ShipMath.inBox);
  - Berth (unchanged use).
  - Read-only check today: 8 Berth-tagged Bollards (BerthIndex 1-8, each with a ShipPivot) and one SafeZone Part, Workspace.Map.HarborCove.HarborSafeZone. So ShipRegistry.init's new warns should stay silent at the next boot.
- DevHooks (Studio BindableFunction):
  - `Mode` returns "mode=<m> reason=<r> order=<…> berths=<n> safeZones=<n> aiShips=<n> playerShips=<n>";
  - `Mode, x, z` returns "inSafe=true|false";
  - `Respawn, <name>[, berth]` returns "Ship_<id>", "Ship_<id> berth=<n>", "bad berth" (non-number, NaN, ±inf, fractional, or outside 1..BerthCount; checked before any despawn), "none" or "busy".
- Authority:
  - The server alone decides the mode, once at boot. A live server never reads devMode, and stays a Harbor unless OpenSeaEnabled is exactly true.
  - The server decides the berth (the mode's order; a preferred berth only when it is in that order).
  - The server decides the cannon zone: CannonService re-checks inCannonZone fresh on CannonPrompt and on Fire. The HUD's fireZone filter is cosmetic.

INSTANCES CREATED:
- None (the only new instance is the ModuleScript under SCRIPTS CREATED; Workspace untouched)

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged, byte-identical, SCHEMA_VERSION = 2; no saved-shape change)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - All 8 were checked through execute_luau right after their write: #Source and djb2 equal the local build, line counts are as listed, and line 1 is `--!strict`.
  - I read the last 20 lines of the two key scripts with script_read: ShipRegistry 769-789 ends in `return table.freeze(ShipRegistry)`, and Main 527-547 ends in the PlayerAdded / GetPlayers loop.
  - The last line of every other script is its `return table.freeze(...)` / `return deepFreeze(Balance)` / HudController's `task.defer(startGuide, hud)`.
  - Every changed Source compiles with loadstring (only compiled, never called).
  - HudController compiles with 33 extra top-level locals and fails with 34 ("Out of local registers … exceeded limit 200"), so its headroom is unchanged at +33.
  - Top-level local counts from the files: Main 61->67, ShipRegistry 54->59, CannonService 41->43, ShipController 27, AiShipService 67, Balance 5, MatchmakingRules 4 (spec: about 6). HudController is unchanged, +0 (my line-start count reads 163 both before and after; the Game Master's measure is 164).
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - No remote or handler changed, and Studio holds 7 remotes. A client caller for DevHooks is not applicable: it is a Studio-only BindableFunction.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - script_grep for ProcessReceipt, MarketplaceService and PromptProductPurchase: no hit.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - No remote handler was added or changed.
  - The new dev input, Respawn's berth, is type-, NaN-, whole- and range-checked before the despawn.
  - The Mode op casts its numbers only after `type(...) == "number"`.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  - No DataStore code was touched: PlayerData, PlayerSchema and BankService are byte-identical.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The mode strings are named constants: HARBOR_MODE and OPEN_SEA_MODE, and CANNON.OpenSeaMode.
  - OpenSeaEnabled is a Balance key.
  - script_grep for loadstring: no hit.
- [x] Instances proved with search_game_tree / inspect_instance
  - Proved by an execute_luau walk instead: ServerScriptService.Services.MatchmakingRules is a ModuleScript, the only child of that name.
  - The full sweep reads 39 scripts, and every one matches: the 31 untouched ones equal mirror 13b byte for byte (PlayerSchema 2245 / 389928830, PlayerData 52207 / 957672032, BankService 18395 / 2776719459 among them), and the 8 changed ones equal the local builds.
  - No stray clone was left in the DataModel.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - No line from these writes, no compile error.
  - The log holds only older lines from other tools: the Assistant's VirtualInput notes, an AgentControl fallback line from an earlier play session, and AssistantCommand "StreamingMinRadius/StreamingTargetRadius is not a valid member" errors from someone else's execute_luau.
- [x] Build Order step 2 drills, in Edit on clones; both clones were destroyed:
  - M1 (the pure mode table on a MatchmakingRules:Clone()) returned `0 failed `.
  - M2 (the Balance rows on a ReplicatedStorage.Shared:Clone()) returned `count=8 harbor=1,2,3,4 open=1,2,5,6,7,8,3,4 bounds=-560,560,-900,360 enabled=false studio=Harbor default=Harbor old=nil`.
- [x] `stylua --check` on the 8 files (vendored stylua.exe 2.5.2, gamemaster/stylua.toml, run the way lint.mjs runs it): exit 0, clean. Selene (gamemaster/selene.toml, std roblox): 0 errors and 0 warnings on the 8 files. A deliberate unused-variable probe does produce a warning, so Selene was really linting.
- [x] script_grep, each pattern on its own (script_grep ignores case):
  - `OpenSeaEnabled = false`: 1 hit, Balance:499.
  - `OpenSeaEnabled`:
    - Balance: the definition and header comment line 6;
    - Main: line 130, the only read, plus a comment on line 122;
    - MatchmakingRules: the `openSeaEnabled` fact field and a comment, which the grep matches because it ignores case.
  - `DevServerMode`:
    - code only in Main: the constant (line 80) and a warn string (line 134);
    - comments in Balance (643, 647), Main (121) and MatchmakingRules (7, 23).
  - `BerthOrder`:
    - Balance: HarborBerthOrder / OpenSeaBerthOrder (90, 91) and the header comment;
    - ShipRegistry: the same two keys, plus its private berthOrder() local (the grep ignores case).
    - No `World.BerthOrder` anywhere.
  - `"InSafeZone"`: written only in ShipController:98. HudController:259 is the CANNON constant it reads through.
  - `inSafeZone%(`: ShipRegistry:700 (the definition), ShipController:98, CannonService:88 and Main:492 (the Mode op).
  - `_bootMode`: ShipRegistry only (73, 81, 82, 265).
  - MemoryStoreService, TeleportService, MarketplaceService and IsFriendsWith: no hit.
  - `wait%(` and `spawn%(`: only task.wait, :Wait(), task.spawn and names such as devRespawn, abortSpawn and scheduleRespawn. A local scan for a bare `wait(` / `spawn(` / `delay(` finds 0 before and 0 after.
  - loadstring and TODO: no hit.
- [x] Kid-safety greps:
  - script_grep for ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, TextBox, loadstring and MemoryStoreService: 0 hits.
  - Local scan of the whole post-change tree (the mirror plus the 8 builds, hash-proven equal to Studio): 0 code hits for those, Decal, Texture, Explosion, Instance.new("Fire"), TakeDamage, .Health/.MaxHealth assignment, BreakJoints, ChangeState Dead, and Content's rare/legendary/lucky/odds/mystery/spin. The comment-only hits (Decal 2, Texture 1) are pre-existing and unchanged.
- [x] No play session was started, and no save or publish (the MCP has no save or publish tool anyway): get_studio_state reads Edit, datamodels Edit only. Workspace was only read, never written.

ISSUES:
#1 [LOW]: conditionsAllow comment still describes InSparringOnly as SparringWaters
Location: StarterGui.ShipHud.HudController, the comment above `local function conditionsAllow` (Source lines 1404-1406; the function is at 1407)
Expected: "…InSparringOnly unless your ship is in the cannon zone (fireZone)"   Actual: "…InSparringOnly unless your ship is inside SparringWaters." It is true in Harbor mode and stale in OpenSea mode.
Impact: none for the player; comment only. Script Modifications' HudController list does not name this comment, so I left it byte-identical to keep the reviewer's diff against the spec exact.
Fix: architect: add it to the next comment batch (or the reviewer may ask for it now as a one-line comment edit).

WAITING ON AIDEN:
- None

TOTAL: 8 scripts (1 created, 7 modified; 39 in the place), 5632 lines
READY FOR REVIEW
