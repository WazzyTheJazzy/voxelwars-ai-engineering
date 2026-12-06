=== REVIEW REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/luau-reviewer-data.md
Architecture: gamemaster/architecture.md (M3 Customize revision, 7412 lines)
Task: review round 1 of cycle 10 (M3 Customize), DATA CORE scope: PlayerSchema, PlayerData, Main's joinData/join/leave/DevHooks, and every PlayerData.update call site
Scope: MEDIUM (the data slice of a FULL cycle; HIGH-risk content: the first DataStore, the schema, lifecycle and close) — 3 scripts read in full (PlayerSchema 85, PlayerData 1327, Main 396 = 1808 lines), 10 integration points checked: TutorialService.saveFlag/tickFight/tickPlayer/start, HullService.beginSinking credit, ShipwrightService.onEquip data gate, Balance.Data/Dev, Content.LoadoutSlots/MessageIndex.NotSaved, ShipRegistry.spawnFor departed-player guard, CourseService.reset/restoreComplete, LoadoutService.apply call from joinData, the kid-safety greps, ServerStorage in Edit. Out of scope: Shipwright_Equip's nine checks, LoadoutService, ShipRegistry step 7 and the client (the integration and client reviewers own those)
Completeness: every in-scope script read to its last line, counts matched (Studio Source:split = 85/1327/396; mirror bytes 1751/41700/16652 equal Studio's; script_read of PlayerData 822-871 and 1300-1327 matches the mirror line for line)
Play session: none (get_studio_state: Edit only; Edit read only, nothing started)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- 31 scripts; remote-audit 0 (4 handlers, 4 callers), exploit-lint 0, content-lint 0, selene 0, stylua 0, blocking 0 (gamemaster/reports/cycle-010/gate-prereview.json: findings []).
- schema-guard: S0/S1 only (no snapshot). It reads PlayerSchema (version 1, hash da333170be26db25, previous null). S2/S3 stay inert until a snapshot step exists, so the hand diff is below: PlayerSchema is new this cycle (absent at a3358e8) and matches the architecture's Schema v1 field by field.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: DevHooks Rejoin carries on after the player left during the awaited release
Location: ServerScriptService.Main:309-314   (mirror: ServerScriptService/Main.server.luau:309)
Expected: a simulated rejoin stops when the Player is gone, as a real one would.   Actual: after `leave(player, true)` returns, devRejoin always re-binds, seeds and calls `join(player)`, even if Studio's Stop removed the player while the release was awaited. Nothing breaks: `ShipRegistry.spawnFor` returns nil for `player.Parent == nil` (ShipRegistry:326), and the load's first `isAbandoned` check turns it into Left with an unlock. But it still costs one acquire write and one unlock on the store (in Store mode, the Studio store), and it seeds a departed player's key. Studio only.
Impact: none for players. In Part B, a Stop during a Rejoin can leave an extra lock write in the Studio store; if the single best-effort unlock also fails, the next Play waits 25 s.
Fix: luau-scripter — return early right after `leave(player, true)` when the player has left. Do it the next time Main is touched; it does not block.
Current code:
```lua
local function devRejoin(player: Player, seedJson: unknown): string
	leave(player, true)
	local character = player.Character
```
Replacement code (complete block, paste as-is):
```lua
local function devRejoin(player: Player, seedJson: unknown): string
	leave(player, true)
	if player.Parent ~= Players then
		return "left" -- the player left during the awaited release: nothing to rejoin
	end
	local character = player.Character
```

KID SAFETY:
- Paid grants: no purchases in the place (script_grep MarketplaceService 0, PurchaseFinished 0). M3 writes only loadout (ShipwrightService:149), progress flags (TutorialService:229, :266) and stats.shipsSunk (HullService:422). No owned set, currency or ledger is written.
- ProcessReceipt count: 0, no products sold (script_grep ProcessReceipt 0).
- PolicyService: not applicable. There are no paid random items and no trading (script_grep PolicyService 0; every M3 row is free).
- Free text between players: no TextBox in the game. The only TextBox in the Edit tree is RobloxPluginGuiService.MaterialPicker, Studio's own plugin UI. DevHooks is a BindableFunction in ServerStorage, which no client can reach.
- Client-supplied amount/reward/position/outcome: none reaches the data core. No remote reaches PlayerData. update's three callers pass fixed mutators (true-only flags, `+= 1`, and a server-validated `row.Id`). Shipwright_Equip takes two indices; the integration reviewer owns its checks.

VERIFIED CORRECT:
- Security:
  - PlayerData is reached only by server modules and by Main's DevHooks. `PlayerData.dev` errors unless `RunService:IsStudio()` (PlayerData:1243-1245), and DevHooks is created only under IsStudio (Main:380-389, stale copy destroyed first).
  - onDevInvoke type-checks op and names: `findPlayer`, and "unknown op" for anything else (Main:341-378). The `_devBusy` flag is set and cleared around a pcall'd body (Main:297-305). Rejoin is refused while DataState is "Loading" (Main:355-357); Respawn is refused while seated, AtHelm, AtCannon or aboard (Main:284-295).
  - Edit tree now: ServerStorage has no attributes (no DevDataMode, DevStoreTag, DevSeedJson or PlayerDataMode), no DevHooks and no AgentHelpers.
- Data: the five load outcomes (acquire transform PlayerData:540-625, loadBody 628-753):
  - New only when `old == nil`. It is the only path that writes DEFAULTS (564-570). A Studio seed there becomes Loaded (557-562), and the seed is read only under IsStudio (645-655).
  - Corrupt (non-table) is Failed, nil (572-575). A missing, non-finite, <1 or fractional SCHEMA_VERSION is Failed, nil (577-582). Newer is nil plus a reconciled copy for display (583-590).
  - Our own well-formed lock skips the Held test and is Loaded. A foreign fresh lock is Held, nil, unless it is the take-over id (591-601). A malformed lock is taken as stale (602-604).
  - A missing MIGRATIONS[v] is Failed, nil, so the loop always makes progress (607-616). Loaded reconciles, deep-copies and stamps `_lock = { id = session.lockId, at = now }` (617-623).
  - Every run resets all seven result fields at its top (547-553).
- Data: sessions and saves:
  - Failed and Newer are never written. resolveFailed and Newer set writable false (520-526, 741-744). failSession's newSession has writable false (454-473, 787-793). The save transform's first check refuses anything not writable or not New/Loaded (833-838). Autosave and release gate on writable (892-895, 945).
  - Lock ids are per load: `_sessionId .. ":" .. GUID` at every newSession (459). `_sessionId` is a per-server GUID made in init (1273), never JobId.
  - Held loop (679-717): the clock restarts on a new foreign id (704-708). The take-over is armed only after LockWaitSeconds, and applies only to the id first seen (709-711, 594). Polls every LockPollSeconds with an isAbandoned check after every yield (693, 712-715).
  - Mid-load exit and post-Failed unlock both use makeUnlockTransform (476-489), which only clears our own well-formed lockId from a shallow clone. It runs once, best effort, and is skipped when no store resolved (493-502). Callers: leaveLoad (511-518), Failed with hadError (747-749), every attempt errored (696-699), and a thrown body (769-771). No path uses the save transform there.
  - Save transform (831-851): writes only if `old` is a table with a well-formed lock whose id equals session.lockId, so nil, foreign and malformed locks are all "lost". It writes a deep copy of a snapshot taken before the call, with a refreshed lock, or `_lock = nil` on release. The caller acts on the last run's saveOutcome only after withRetry succeeded (855-869). A withRetry failure returns "failed" and never trusts a stale outcome. "lost" warns on release, is silent while releasing, and otherwise marks the session lost (Unsaved, one toast).
  - Release (918-967): increments `_releasing[userId]` first. The body runs in xpcall, then decrements (nil at 0) and drops the session only if it is still ours. A loading session gets `leaving = true` and a wait within CloseBudgetSeconds. A second call waits for releaseDone. It sets `releasing = true` before its one immediate final save, never waits for a running autosave, and returns once that save resolves.
  - A load first waits, up to CloseBudgetSeconds, for this user's same-server releases (631-641). That covers a quick rejoin: task.spawn(release) raises `_releasing` synchronously inside PlayerRemoving (Main:237), before any new PlayerAdded.
  - closeAll (970-992): sets `_closing` and the deadline, and returns at once in Memory mode. It collects first, then spawns releases (a synchronous drop cannot disturb the iteration). It polls until both `_sessions` and `_releasing` are empty, or warns "release cut by close" at CloseBudgetSeconds (25 of Roblox's 30 s). withRetry, waitWithin and waitFor all read `_closeDeadline` dynamically (357-363), so releases that PlayerRemoving started before the close are cut too.
  - Autosave (881-904): 1 s tick. Skipped while closing. One save per session: resolved, writable, not releasing, not saving. lastSaveAt is stamped when the save starts, and `saving` is cleared even if the save throws (873-879).
  - Milestones set lastSaveAt = -math.huge (1027-1032). devSaveNow returns "busy" while saving or releasing and holds `saving` for its run (1170-1197). The budget wait runs at most once per withRetry run, before the first attempt, and there is no wait after the last attempt (384-409).
- Data: transforms, stores and copies:
  - Every transform is non-yielding and side-effect free: acquire, save, unlock, seed and lock touch no Instance, attribute or remote and never warn. reconcile returns its warnings, and callers warn them once after UpdateAsync (720, 1013). Every writing transform returns `value, { userId }` (570, 623, 485, 850, 1118, 1158).
  - Every store call is `pcall(store.UpdateAsync, store, key, transform)` with the literal pcall in the same statement (498, 687, 853, 1122, 1162). GetAsync is in pcall (1213), and GetDataStore is lazy and pcall'd inside resolveStore (435).
  - Module scope makes no DataStore call: only the Ui_Notify lookup (113-115). DataStoreService appears only in PlayerData (script_grep "DataStore": PlayerData only).
  - `_localStore` (334-351): task.wait, decode, one transform run, store only a non-nil result as JSON, task.wait, as spec'd.
  - Deep copies in and out: get and getLoadout deep-copy (1037-1052). update deep-copies a draft, and reconcile builds a new table that shares nothing with it (996-1017). The acquire keeps `result.profile` and the stored value as separate copies (567-568, 619-622). DEFAULTS is deep-frozen (PlayerSchema:39-47, 80-84).
  - reconcile works per field (226-286): numbers become finite, ≥0 and floored, with a warning; booleans are type-checked; the two sets keep every string=true key, unknown ids included; receipts keep string→finite; unknown keys are kept; `_lock` is dropped and SCHEMA_VERSION set; an unknown or unowned loadout slot resets that slot only. isOwned applies the default/price-0/owned-set rule (178-188).
- Data: Studio isolation, now that Studio API access is on:
  - A live server is always DataStore mode on `Data.StoreName` and never reads a Dev attribute (1275-1277).
  - Studio uses the real store only for DevDataMode exactly "Store", with a string tag of 20 characters or fewer matching `^[%w_]+$`. The name is `HoldFastPlayer_v1_Studio_<tag>` (at most 45 characters). Any other value means Memory, with a warning (1278-1309).
  - resolveStore refuses the launch name in Studio and names over 50 characters (425-434).
  - Local Play, Run and local server+clients therefore can never open HoldFastPlayer_v1.
- Data: schema and writers:
  - PlayerSchema: `local SCHEMA_VERSION = 1` (line 4) is the only `SCHEMA_VERSION = <digit>` text in the mirror; PlayerData:100 copies the constant. DEFAULTS matches architecture "Player Data" Schema v1 exactly (doubloons, both flags, graduated, the loadout with cannonType, owned sets, 7 stats with protectedVoyagesLeft 3, login fields, receipts). MIGRATIONS is empty, and the file has a one-line header.
  - init asserts DEFAULTS.loadout equals each LoadoutSlots Default (1316-1321). Balance.Data and Dev hold every key PlayerData reads, with both invariants commented (Balance:504-508).
  - Writer list: the `PlayerData%.update` grep finds exactly ShipwrightService:149 (loadout only), TutorialService:80 via saveFlag at :229 and :266 (true only, never back), and HullService:419-423 (`stats.shipsSunk += 1`), which matches the Player Data writer list.
  - No shipsSunk double count: beginSinking runs once per ship (`state.sinking` guard, HullService:386-389), and `_hitters[ship]` is keyed by Player, so each hitter gets one credit. Saves write whole snapshots (idempotent under retries), never increments. The ShipsSunk and PracticeHits attributes are always 0 at start and never seeded from the profile (TutorialService start).
- Memory and lifecycle:
  - `_sessions` is dropped by release (964-966) and by leaveLoad (514-516). `_releasing` is removed at 0. `_devBusy` is cleared after every op. The single Heartbeat connection and BindToClose live for the module's lifetime; init is idempotent (1269-1272).
  - Main: `_joined` and `_characterAdded` are cleared in onPlayerRemoving (257-265), and a Rejoin keeps both and re-binds the character (310-314).
- Cross-system:
  - joinData (Main:181-210) runs pcall(load); on a throw it calls failSession and continues as Failed. It returns on Left or a departed player, then starts the tutorial with `progress` through a closure, calls restoreComplete, applies the loadout unless the ship is Sinking, waits one Heartbeat, then calls markReady.
  - join (213-217) spawns first, then resets the course, then task.spawns joinData. load sets the session and "Loading" before its first yield (756-760).
  - leave (221-239) clears the services with ShipwrightService.clear after TutorialService.clear, despawns, then releases last: inline when awaited, task.spawn otherwise.
  - Require graph: PlayerData requires only PlayerSchema, Balance and Content (35-37), and ShipRegistry does not require PlayerData.
  - ShipwrightService gates on canWrite (Ready, writable, not releasing), then get and isOwned, before update (135-149).
- Conventions:
  - `--!strict` on line 1 of all 31 scripts. task.* only. Named constants for the outcomes, states and attribute names. Every tunable is in Balance.Data/Dev; the tag and name limits are named structural constants from the spec.
  - Instance.new then Parent (DevHooks: Main:385-388). PascalCase modules, camelCase locals, `_leading` privates.
- Not confirmed (static read; each needs a runtime step):
  - The live sink credit (scripter issue #3). Game Master, Server datamodel, in the Fight regression (Build Order M3 step 7g) or any session with a real practice sink:
    ```lua
    local p = game:GetService("Players"):GetPlayers()[1]
    return game:GetService("ServerStorage").DevHooks:Invoke("Session", p.Name)
    ```
    Run it before the sink (note `shipsSunk` = n) and again after the "Practice ship sunk!" toast. Expect exactly n+1, never n+2. Then `Invoke("SaveNow", p.Name)` returns "saved" (a write, Game Master only), and `Invoke("PeekStore", p.UserId)` shows `"shipsSunk":n+1`.
  - Part B, the Studio Store mode:
    - The boot console must show `PlayerData: mode DataStore (store HoldFastPlayer_v1_Studio_<tag>)` and never `(store HoldFastPlayer_v1)`.
    - After Stop, there must be no "release cut by close" and no "release refused".
    - Session 2 must reach Ready within about 3 s. A Ready near 25 s with "took over a held lock" means Studio's Stop cut the BindToClose release (the architecture's LOW risk).
    - A DataStore queue warning, or a few seconds of Loading on a same-key rejoin, is the engine's per-key write pacing, not a defect.
  - Team Test is the one Studio path that can write the launch store. Its server has `IsStudio() == false`, so it is a live server by construction and writes `HoldFastPlayer_v1` in universe 10767863521. No code can tell a Team Test server from the Private stage server. Nothing else in Studio can write it: raw DataStoreService calls typed into Edit (command bar or an agent's execute_luau) bypass PlayerData, so they are a process rule, not a code path. With Studio API access now on, keep the rule "no Team Test on HOLD FAST, and no DataStoreService calls in execute_luau except the Game Master's read-only probe" (Risk Areas, MEDIUM Studio writes).
  - A release whose first UpdateAsync commits `_lock = nil` but loses its reply retries, finds no lock and warns "release refused" although the save landed. The warning is benign and the data is intact, which the spec accepts. If it shows up in live logs next to a correct PeekStore, it is not a bug.
  - Invariant 2 (Balance:506-508) measures the 25 s from the new server's first Held read. If the old server notices an abrupt disconnect late, the take-over can land inside the old release's retry window. That release is then refused: at most one autosave window of changes is lost, never overwritten. In M3 that is only a loadout change. Architect: re-weigh it before M4 puts doubloons in the profile (next_planned, no code change now).

WAITING ON AIDEN:
- None

FIX ORDER: n/a (#1 is LOW: at the scripter's next touch of Main)

VERDICT: PASS
