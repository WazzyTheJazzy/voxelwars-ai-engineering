=== SCRIPTER REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/luau-scripter-a.md
Architecture: gamemaster/architecture.md (M3 Customize revision, 06fa3ae)
Mode: A full build
Task: M3 server and data scripts, Build Order M3 step 2 items 1-3 (Balance/Content rows, Remotes.Shipwright_Equip, PlayerSchema, PlayerData, ShipRegistry step 7, LoadoutService, ShipwrightService, TutorialService, CourseService, HullService, Main with join/leave and the Studio-only DevHooks)

How I worked: I wrote each file locally from the committed mirror, which matched Studio byte for byte at the start. Each file passed StyLua (gamemaster/stylua.toml) and Selene (roblox std) before it went to Studio. After each write, the Studio Source's djb2 was checked against the local file. Line counts below use the mirror manifest's convention (Source:split("\n"), so one more than the number of newline characters).

SCRIPTS CREATED:
- ServerScriptService.Services.PlayerSchema (ModuleScript, 85 lines, 1751 B, djb2 1106714082). The saved shape only: `local SCHEMA_VERSION = 1`, DEFAULTS (v1 with fightComplete), an empty MIGRATIONS table, the Profile/Loadout/Stats types. Deep-frozen, one header comment.
- ServerScriptService.Services.PlayerData (ModuleScript, 1327 lines, 41700 B, djb2 4081096581). The only store reader and writer:
  - store mode chosen in init (live always DataStore; Studio uses Memory unless DevDataMode is exactly "Store" with a valid DevStoreTag, and it never opens HoldFastPlayer_v1);
  - lazy GetDataStore inside resolveStore, and a JSON-copy `_localStore` with the UpdateAsync contract;
  - withRetry with a deadline, the close deadline and one budget read;
  - a per-load lockId (SESSION_ID..":"..GUID) and the five load outcomes in an xpcall'd body;
  - held-lock polling with a take-over after 25 s of the lock first seen held;
  - leave or supersede mid-load goes through unlockTransform;
  - save, release and closeAll per spec, and an autosave with the milestone save;
  - reconcile per field, and isOwned/update/get/getLoadout/getProgress/canWrite/markReady/failSession;
  - the Studio-only dev(op): Seed, SeedLock, FailNext, SaveNow, PeekStore, Session;
  - the DataState and Loadout<SlotId> attributes.
- ServerScriptService.Services.LoadoutService (ModuleScript, 243 lines, 8699 B, djb2 1600612905). Handles apply and applySlot for stripe, sails, figurehead and flag emblem:
  - the source is resolved before the old part is destroyed;
  - the swap goes through ShipRegistry.adoptPart in the same frame;
  - it writes FigureheadId and FlagId;
  - init registers ShipRegistry.onShipPreparing and warns about missing ShipParts.
- ServerScriptService.Services.ShipwrightService (ModuleScript, 221 lines, 7075 B, djb2 3003265852). Binds the 2 ShipwrightPrompts (8 studs, hold 0, no LOS), keeps `_openAt`, runs the close poll at 4 Hz, and is the only writer of ShipwrightOpen. It runs Shipwright_Equip's nine ordered checks, then one PlayerData.update and one pcall'd applySlot. clear() writes ShipwrightOpen false.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 469 -> 535 lines, 24405 B, djb2 1963061823). Adds:
  - RemoteCooldowns.Shipwright_Equip 0.2 and ShipwrightPrompt 0.5;
  - the Shipwright table (MaxDistance 14, PromptMaxDistance 8, CheckHz 4, OpenConfirmSeconds 1, SendGapSeconds 0.35, PendingSeconds 1.5, PreviewRefreshSeconds 0.25, ReadyToastDelaySeconds 4, BeaconPosition (-55.5,24,290), BeaconMaxStuds 1200, PreviewFieldOfView 40, PreviewViews ×4);
  - the Data table (StoreName, StudioStoreSuffix, RetryAttempts 3, RetryBaseSeconds 1, AutosaveSeconds 120, LockStaleSeconds 300, LockWaitSeconds 25, LockPollSeconds 2, CloseBudgetSeconds 25, BudgetWaitSeconds 5, with both invariants commented);
  - Dev.StudioDataMode "Memory" and Dev.StudioStoreTag "main";
  - the PreviewView type. The Cannon comment now reads M5. [surgical]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 314 -> 464 lines, 15682 B, djb2 559305530). Adds:
  - LoadoutSlots (4 rows), HullStripes, SailPatterns, Figureheads and Flags (4/3/3/3 rows, all PriceDoubloons 0);
  - LoadoutOptions and LoadoutSlotIndex;
  - Messages 15 ShipwrightReady and 16 NotSaved;
  - the LoadoutSlot and LoadoutOption types;
  - require-time asserts: default in options, Ids unique across slots, hex colours, price 0, every map key has a slot. [surgical]
- ServerScriptService.Main (Script, 204 -> 396 lines, 16652 B, djb2 3228384725):
  - REQUIRED_REMOTES gains Shipwright_Equip;
  - the new init order puts PlayerData second, and LoadoutService and ShipwrightService before AiShipService;
  - join(player) spawns, resets the course, then task.spawn(joinData). joinData runs pcall(load), failSession on a throw, start(progress), restoreComplete, apply on the live ship unless Sinking, one Heartbeat, then markReady;
  - leave(player, awaitRelease) clears (ShipwrightService.clear after TutorialService.clear), despawns, then releases last;
  - `_joined` and the CharacterAdded binding stay in onPlayerAdded/onPlayerRemoving;
  - Studio-only ServerStorage.DevHooks (BindableFunction) offers Rejoin, Respawn (both guarded by `_devBusy` and pcall), SeedLock, FailNext, PeekStore, SaveNow and Session. [rewrite of section 6 onward; header surgical]
- ServerScriptService.Services.ShipRegistry (ModuleScript, 705 -> 727 lines, 24716 B, djb2 267867862). Adds onShipPreparing(listener) and the PreparingListener type. spawnFor step 7 runs each listener in pcall and warns on error, so a spawn is never aborted. spawnAi is untouched and never calls it. It requires nothing new. [surgical]
- ServerScriptService.Services.TutorialService (ModuleScript, 294 -> 340 lines, 11633 B, djb2 3978811714):
  - start(player, progress?) restores TutorialStep 9 / FightStep 6 or 1 with no Ui_Notify;
  - PracticeHits and ShipsSunk are always 0 at start;
  - saveFlag writes tutorialComplete and fightComplete through pcall(PlayerData.update), true only;
  - a live FightComplete sends Ui_Notify(ShipwrightReady) after Shipwright.ReadyToastDelaySeconds. [surgical]
- ServerScriptService.Services.CourseService (ModuleScript, 285 -> 296 lines, 9805 B, djb2 2203948255). New restoreComplete(player): CourseGate = #CourseGates, CourseComplete true, CourseTimeSeconds 0, no toast. [surgical]
- ServerScriptService.Services.HullService (ModuleScript, 729 -> 741 lines, 23910 B, djb2 1841482088). Requires PlayerData. Each practice-sink credit also runs pcall(PlayerData.update, stats.shipsSunk += 1). [surgical]

REMOTES:
- Shipwright_Equip (RemoteEvent, client->server, payload: slotIndex: number (1..#Content.LoadoutSlots), optionIndex: number (1..#Content.LoadoutOptions[slot.Id])) fired by StarterGui.ShipwrightGui.ShipwrightController (part B; `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)` at line 329, Enabled=false until the Game Master integrates it), handled by ServerScriptService.Services.ShipwrightService
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex, arg?) fired by: SERVER-ONLY (a server push with no OnServerEvent handler; it gains ShipwrightReady 15 from TutorialService and NotSaved 16 from PlayerData), handled by the client HUD
- No Shipwright_Buy instance, handler or stub. The existing Helm_Command, Ship_ReturnRequest and Cannon_Command are unchanged.

INTERFACE CONTRACT: (modes C and E; "- N/A" otherwise)
- N/A

INSTANCES CREATED: (non-script instances; "- None" if none)
- ReplicatedStorage.Remotes.Shipwright_Equip (RemoteEvent). Proved with inspect_instance; Remotes now holds 5 and Shipwright_Buy is nil.
- ServerStorage.DevHooks (BindableFunction). Created only at run time by Main in Studio play sessions; confirmed absent in Edit after each stop.
- ServerStorage attribute PlayerDataMode (string). Set only at run time by PlayerData.init; absent in Edit.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau
The line above is the mirror path of ServerScriptService.Services.PlayerSchema, so it can go into gamemaster/foreman.json dataSchemaFile unchanged.

FIXES APPLIED: (mode B; "- N/A" otherwise)
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - All 11 files' Studio djb2 and bytes equal the local files (see SCRIPTS). A single pass reads `scripts=31 strict=31`: my 4 new scripts plus B's ShipwrightController, with VoxelKit excluded.
  - Clone-require compile checks passed for Balance, Content (asserts pass: msgs=16 slots=4 opts=4/3/3/3), PlayerSchema and PlayerData.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - Shipwright_Equip handler (slotIndex, optionIndex) matches B's `FireServer(slotIndex, optionIndex)`.
  - `script_grep "Remotes%.Shipwright_Equip%.OnServerEvent:Connect%("` returns ShipwrightService line 197. StyLua wraps the function onto the next line (#2).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - Equip: RateLimiter first on the raw payload, then typeof/NaN/integer/range, the character guard with SeatPart nil, the fresh distance to `_openAt` (14), Harbor, canWrite, isOwned, the no-op, not Sinking.
  - The ShipwrightPrompt Triggered handler: rate limit, guard, inReach.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  - Every call is `pcall(store.UpdateAsync, store, key, transform)` inside withRetry. `script_grep "%:UpdateAsync"` returns 0 hits.
  - GetDataStore appears once, inside resolveStore (PlayerData line 406), and never at module scope.
  - `script_grep "SCHEMA_VERSION%s*=%s*%d"` returns only PlayerSchema line 3, `local SCHEMA_VERSION = 1`.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
- [x] Instances proved with search_game_tree / inspect_instance
- [x] get_console_output clean
  - The drill session printed only the intended warns: the Memory mode line, 3 FailNext tries plus the Failed line (D5), "lock missing or taken" (D6), "release refused" ×3 (D7, D8, D8b), "took over a held lock" (D7) and "malformed lock" (D8b).
  - The re-boot session printed only the mode line. No script error in either session.
- [x] Foreman gates, simulated on a scratch copy of my tree plus a one-line stand-in for B's caller: remote-audit 0 (4 handlers, 4 callers), exploit-lint 0, content-lint 0, schema-guard 0 (version 1, no S0/S1), Selene 0, StyLua 0. MIRROR GATE PASSED, 31 files. gamemaster/src-mirror was not touched.
- [x] Boot (play session, Memory mode, no Dev attribute set): within 5 s, ServerStorage PlayerDataMode="Memory" and DevHooks is a BindableFunction. The player reads DataState="Ready", TutorialStep=1 and LoadoutHullStripe="HarborBlue". Ai_1 reads FigureheadId=nil, FlagId=nil, Emblem absent, 175 parts. Client RenderStepped = 31/s.
- [x] D1. Fresh start:
  - `mode=Memory data=Ready tutStep=1 tut=false fight=false`, loadout HarborBlue/Canvas/Gull/Crew, `parts=175 welds=170 figId=nil owner=server`, health 100/100;
  - Shipwright_Equip is a RemoteEvent, Shipwright_Buy nil, Ai_1 has no FigureheadId and no Emblem;
  - Client: TutorialPanel.Visible=true, StepCounter "1/8". PASS.
- [x] D2a. Rejoin with `{"tutorialComplete":true,"fightComplete":false}` returns "started":
  - `data=Ready tutStep=9 tut=true fightStep=1 fight=false course=true gate=4 sunkAttr=0` at +0.1 s;
  - Client: TutorialPanel "1/5", GuideCue World:Gangplank, ShipwrightBeacon.Enabled=false. PASS.
- [ ] D2b. Rejoin with `{"fightComplete":true}` returns "started"
  The server reads and the GuideCue and Toast reads pass. The TutorialPanel and beacon reads wait on part B's client work (#1):
  - Server: `data=Ready tutStep=9 tut=true fightStep=6 fight=true course=true gate=4 sunkAttr=0` at +0.1 s. PASS;
  - Client 1 s later: GuideCue Off and Toast hidden (PASS);
  - TutorialPanel still Visible at "5/5", and ShipwrightBeacon.Enabled=false. Both are B's: HudController is still the cycle-9 build (djb2 3436891385), and ShipwrightController has Enabled=false.
- [x] D3. Persistence on the Memory store:
  - Rejoin with the loadout seed returns "started": `data=Ready`, CoralRed/Sunset/Dolphin/Star, `port=d9534f stbd=d9534f sail/half/furled=f6b38a flagColor=2e6fb5 figId=Dolphin flagId=Star fig=UnionOperation@0.00,4.50,-34.50 size=4,5,5 weld=true figs=1 emblem=0.00,42.50,0.00 emblems=1 parts=176 welds=171 motors=4 owner=server`;
  - Respawn returns "Ship_45671162": a new instance at the same berth (1->1), same look, `parts=176 welds=171 owner=server`, unanchored (spawnFor step 7);
  - Session lockId noted: `923696c4-…:6bf61d7e-…`;
  - Rejoin with no seed: Ready at +0.1 s, same look, `tut=true fight=true`;
  - PeekStore: hullPaint CoralRed, sails Sunset, figurehead Dolphin, flag Star, tutorialComplete and fightComplete true. `_lock.id = 923696c4-…:d06fcfc7-…`, which equals the new Session lockId, differs from the noted one, and starts with a GUID. PASS.
- [x] D4. Client FireServer of (9,1), (1,99), (1.5,1), ("1",1), (0/0,1) and (1,3), 0.5 s apart, with the panel never opened: loadout before = after = CoralRed/Sunset/Dolphin/Star. PASS.
- [x] D5. FailNext 3 returns "failing next 3"; Rejoin returns "started":
  - at +3.1 s: `data=Unsaved`, loadout HarborBlue/Canvas/Gull/Crew, port 2e6fb5, figId nil;
  - Session `writable=false outcome=Failed`, and SaveNow returns "refused";
  - PeekStore still holds D3's look with tutorialComplete and fightComplete true, and `_lock=nil`;
  - a second Rejoin reads Ready with CoralRed/Sunset/Dolphin/Star, `tut=true fight=true`. PASS.
- [x] D6. SeedLock -1 returns "unlocked"; SaveNow returns "refused", and the player reads `data=Unsaved`. PeekStore has `_lock=nil` and the D3 look. Rejoin reads Ready at +0.1 s, and PeekStore's `_lock.id` equals the Session lockId. PASS.
- [x] D7. SeedLock 0 returns "locked"; Rejoin returns "started":
  - `+5s=Loading +20s=Loading`, Ready at +25.4 s;
  - console: "release refused … lock missing or taken", then "took over a held lock";
  - PeekStore `_lock.id` is the session's lockId, not "dev-foreign". PASS.
- [x] D8. SeedLock 400 returns "locked"; Rejoin reads Ready at +0.1 s, and PeekStore's lock equals the Session lockId. PASS.
- [x] D8b. SeedLock -2 returns "junked"; Rejoin:
  - console: "release refused", then "malformed lock … taken as stale";
  - Ready at +0.1 s;
  - PeekStore `_lock` is a table whose id equals the Session lockId. PASS.
- [x] Shipwright end to end (Client transport: `prompt:InputHoldBegin/End` at the Counter; character pivoted by the client):
  - opening: root 4.1 studs from the Counter, `open=true`;
  - equips (1,3), (2,2), (3,3) and (4,3) give KelpGreen/Sky/Turtle/Wave, and the ship reads `port=3e8e5e sail=7fc4ec flagColor=3e8e5e figId=Turtle fig@0,4.00,-34.50 size 4,4,5 unanchored group=Ships emblem@0,42.50,0 parts=176 welds=171 owner=server`;
  - (4,1) Crew removes the emblem: `parts=175 welds=170`. The repeat (4,1) is a no-op;
  - at the far point (-30,7,290), `open=false` and (1,1) is refused. Health reads 100/100.
- [x] Live saves:
  - forcing the last tutorial step: TutorialComplete in 0.27 s, and PeekStore shows tutorialComplete=true within one autosave tick (`dirty=false`);
  - forcing the last fight step: FightComplete in 0.27 s, and PeekStore shows fightComplete=true;
  - the client heard Ui_Notify ShipwrightReady at +4.00 s after the FightComplete edge. A restore sends no toast.
- [x] Re-boot after the final Main and LoadoutService edits:
  - Ready at +0.0 s, mode Memory;
  - `Invoke(42)` and `Invoke("Nope")` both return "unknown op";
  - Rejoin with a Turtle/Wave seed reads `parts=176 welds=171 owner=server`, and Ai_1 has no FigureheadId and no Emblem.
- [x] The M2 checks (Fight walkthrough chunk, Server datamodel) return `0 failed`. The GuideRules check returns `0 failed`.
- [x] Kid-safety greps (script_grep, one pattern each):
  - 0 hits for ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, TextBox, loadstring, MemoryStoreService, Explosion, `Instance%.new%(%s*["']Fire["']`, TakeDamage, `%.Health%s*[%-%+%*/]?=[^=]`, `%.MaxHealth%s*[%-%+%*/]?=[^=]`, BreakJoints and `ChangeState%(Enum%.HumanoidStateType%.Dead`;
  - comment-only hits: Shipwright_Buy (Main line 105, ShipwrightService line 5), Decal (Content lines 80 and 327), Texture (Content line 80).
- [x] PlayerData.update call sites: ShipwrightService (loadout), TutorialService (via saveFlag: tutorialComplete, fightComplete) and HullService (stats.shipsSunk), matching the Player Data writer list.
- [x] ServerStorage in Edit after both play sessions: no attributes (no DevSeedJson, DevDataMode, DevStoreTag or PlayerDataMode) and no DevHooks. Studio stays in Edit. The real store was never opened: Memory mode, and no GetDataStore call ran.

ISSUES:
#1 [LOW]: D2b's TutorialPanel and beacon reads wait on part B's client work
Location: StarterGui.ShipHud.HudController; StarterGui.ShipwrightGui.ShipwrightController
Expected: after Rejoin `{"fightComplete":true}`, TutorialPanel hidden and PlayerGui.ShipwrightBeacon.Enabled=true.   Actual: TutorialPanel visible at "5/5", beacon off. HudController is still the cycle-9 build (djb2 3436891385), and ShipwrightController is Enabled=false by plan. Every server read in D2b passes.
Impact: until B's DataState gate and the controller are integrated, a restored kid sees "5/5" at join and gets no beacon.
Fix: Game Master — after integrating part B, re-run D2's client reads (no server change is needed).

#2 [LOW]: the Shipwright_Equip connect line is wrapped by StyLua
Location: ServerScriptService.Services.ShipwrightService:197
Expected: the architecture writes the handler as one line, `Remotes.Shipwright_Equip.OnServerEvent:Connect(function(player: Player, slotIndex: unknown, optionIndex: unknown)`.   Actual: `Remotes.Shipwright_Equip.OnServerEvent:Connect(` with the function on the next line. That line runs past 100 columns, so StyLua (F1) wraps it.
Impact: none. The task's exact string `Remotes.Shipwright_Equip.OnServerEvent:Connect(` holds, the R1 and R3 regexes allow the whitespace, and the gate simulation is clean.
Fix: architect — record the wrapped form as the accepted spelling; no code change.

#3 [LOW]: HullService's saved sink credit was not exercised live
Location: ServerScriptService.Services.HullService beginSinking (pcall(PlayerData.update, … stats.shipsSunk += 1))
Expected: the Session read shows `"shipsSunk":1` after a real practice sink.   Actual: not run in my sessions; it needs a real sink. The code path is a pcall'd in-memory update like TutorialService's, which was proven live.
Impact: none known.
Fix: Game Master — computer-player call 3's step-6 `Invoke("Session", name)` read (Build Order M3 step 7g) covers it.

WAITING ON AIDEN:
- None

TOTAL: 11 scripts, 5375 lines
READY FOR REVIEW

=== FIX ROUND 1 ===
Source: gamemaster/reports/cycle-010/luau-reviewer-data.md, LOW #1. The data-core review had already passed, and the server-integration review passed with 0 issues.
Mode: B targeted fixes (Edit only; no play session started)

SCRIPTS MODIFIED:
- ServerScriptService.Main (Script, 396 -> 399 lines, 16652 -> 16707 B, djb2 3228384725 -> 2610664347). In devRejoin, right after `leave(player, true)`, added `if player.Parent ~= Players then return "left" end`, so a player who leaves during the awaited release is never re-joined. [surgical]

FIXES APPLIED:
- #1 [LOW] ServerScriptService.Main devRejoin — added the left-player guard after `leave(player, true)`. VERIFIED:
  - the Studio base djb2 was 3228384725, asserted before the write;
  - one plain `find` edit was made, with the anchor checked as unique;
  - the result is 16707 B, 399 lines, djb2 2610664347, equal to the local file;
  - StyLua --check and Selene are both clean on it;
  - `loadstring(Source)` compiles to a function, which was not run;
  - `script_read` of lines 309-314 shows `leave(player, true)` at 310, the guard at 311-313 and `local character = player.Character` at 314;
  - the tail (lines 394-398) is intact, and line 1 reads `--!strict`.
  - Scripter B then started its client play check. A read-only look at the Server datamodel shows the session runs this build (djb2 2610664347). I made no DevHooks call and did not stop play.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
- [x] No other script changed; the other 10 djb2 values in the report above stand.
- [x] StyLua and Selene clean; loadstring compiles
- [ ] Play-session re-check of Rejoin
  Not run. This round is Edit-only while scripter B's play check runs. The guard only returns early when the player has already left.

ISSUES:
- None

WAITING ON AIDEN:
- None

TOTAL: 1 script, 399 lines
READY FOR REVIEW
