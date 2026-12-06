=== SCRIPTER REPORT ===
Cycle: 15
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117; Team Create)
Report path: gamemaster/reports/cycle-015/luau-scripter.md
Architecture: gamemaster/architecture.md
Mode: E cross-cutting
Task: TYPE B "M5 Open Sea" slice M5b Harbors and friends, Build Order step 2: Script Modifications "Cycle 15" in the given order, the 4 RemoteEvents, CrewGui/VoyageCurtain/VoyageBeacon and CrewController, then Main and HudController; dark on live servers.

SCRIPTS CREATED:
- ServerScriptService.Services.HarborRegistry (ModuleScript, 901 lines) — the second store module: MemoryStore hash map HoldFastHarbors_v1 (live, resolved lazily in pcall, never at module scope) behind a Studio Memory adapter; s_/h_/u_ values with exact-shape, v == 1 and freshness readers; scaled token bucket; every adapter call pcall(adapter.X, adapter, ...) inside a bounded retry; atomic cancelling claim transform; boot/refresh/joined/left/close; Studio devSeed/devExpire/devUnits/devCodeFor/dev (peek, member, race, throttle, clock, bucket).
- ServerScriptService.Services.TeleportPort (ModuleScript, 232 lines) — the only file naming TeleportService: ReserveServerAsync, TeleportAsync (ReservedServerAccessCode for a harbor), one TeleportInitFailed connection; Studio recording fake (Succeed | Throw | FailInit:<Name>) that records code=ok|bad|- and never the code; devScript/devRecord.
- ServerScriptService.Services.FriendsPort (ModuleScript, 111 lines) — the only file naming IsFriendsWith: IsFriendsWithAsync in pcall (error = no), per-pair cache for Friends.CacheSeconds, Studio fake from the DevFriendsJson ids, devCalls.
- ServerScriptService.Services.MatchmakingService (ModuleScript, 1195 lines) — route on join, the three client remotes, Harbor_FriendList, the VoyageBoard clone and VoyagePrompt, the handoff runner (runVoyage/attempt/onFailed/finish, retries, watchdog), derived Graduated, evidence lines [HF-M5], Studio dev ops (Voyage, VoyageFake, NextJoinFacts, FriendHint, Registry).
- StarterGui.CrewGui.CrewController (LocalScript, 732 lines) — dark gate first (game.Loaded, VoyagesLive ~= true returns), curtain on Handoff, hint on each DataState edge to Ready and on a stale panel open (Studio: DevFriendNames only, no friends/thumbnail web call), range-checked Harbor_FriendList and Friend<index> tiles, panel open/close, two-tap sends, badges, beacon.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 660 -> 712 lines) — header line; RemoteCooldowns Voyage_Request 2, Harbor_FriendHint 30, Harbor_Join 2, VoyagePrompt 0.5; Graduation, Voyage, Teleport, Harbors, Friends tables exactly as specified; Server.OpenSeaEnabled stays false [surgical, 3 hunks]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 751 -> 811 lines) — Messages rows 31-35 (BankFirst, MoorFirst, FriendHarborGone, VoyageFailed, NotSavingVoyage); type Voyage; Voyages (OpenSea 🌊 from Harbor, graduation; Harbor 🏠 from OpenSea); Voyages asserts (one row per FromMode, non-empty strings, boolean NeedsGraduation) inside the existing asserts block; Content.Voyages and VoyageIndex; header line [surgical, 7 hunks]
- ServerScriptService.Services.MatchmakingRules (ModuleScript, 63 -> 219 lines) — header line 4 as specified; voyagesLive, graduated, route, needsFollowFacts, cleanHint, teleportRetry and Route inserted before the return, spec text verbatim; modeFor byte-identical [surgical, 2 hunks]
- ServerScriptService.Services.PlayerData (ModuleScript, 1613 -> 1739 lines) — additions only as listed: Session.handoff, newSession handoff = nil, HANDOFF table, the onHeartbeat/update/canWrite/devSaveNow handoff conditions, devSession handoff field, unfreeze/beginHandoff/endHandoff/isClosing after canWrite, devHandoff after devUpdateProbe, dev "Handoff" op; load, makeAcquireTransform, runSave, saveTransform, releaseBody, closeAll, markLost untouched [surgical, 12 hunks]
- ServerScriptService.Services.CargoService (ModuleScript, 1113 -> 1137 lines) — CargoService.hasAny after isCarrying, nothing else [surgical, 1 hunk]
- ServerScriptService.Main (Script, 546 -> 625 lines) — header lines; REQUIRED_REMOTES +4; DEV_VOYAGES_DARK_ATTRIBUTE, VOYAGES_LIVE_ATTRIBUTE; step 4b voyagesLive + fixed VoyagesLive attribute; MatchmakingService require and init after ShipwrightService; joinData split into finishJoin (old lines 246-272 byte for byte plus the leading Parent guard and `and not skipGift`) and joinData (loadStart, pcall onJoin, finishJoin); leave gains MatchmakingService.clear; devRejoin gains PlayerData.endHandoff; onDevInvoke gains Voyage/VoyageFake/NextJoinFacts/FriendHint/Registry/Handoff [surgical, 13 hunks, whole Source hash-verified]
- StarterGui.ShipHud.HudController (LocalScript, 2011 -> 2022 lines) — 0 new top-level locals: CARGO.VoyageBoardTag, the stream-in scan gains it, _shipwright.crew, onShipwrightEnabled ORs CrewGui.Enabled, CrewGui wiring inside the bottom task.spawn, header line [surgical, 6 hunks]
- Every changed or new Source was built locally from the mirror copy, formatted and checked, pushed, then proved in Studio by length and FNV-1a hash equal to the local file (12/12 equal).

REMOTES:
- Voyage_Request (RemoteEvent, client->server, payload: destinationIndex: number, an index into Content.Voyages) fired by StarterGui.CrewGui.CrewController (`Remotes.Voyage_Request:FireServer(Content.VoyageIndex[row.Id])`, GoButton second tap), handled by ServerScriptService.Services.MatchmakingService
- Harbor_FriendHint (RemoteEvent, client->server, payload: ids: {number}, at most Harbors.MaxHintIds) fired by StarterGui.CrewGui.CrewController (`Remotes.Harbor_FriendHint:FireServer(ids)`, DataState edge to Ready and stale panel open), handled by ServerScriptService.Services.MatchmakingService
- Harbor_Join (RemoteEvent, client->server, payload: friendIndex: number, listVersion: number) fired by StarterGui.CrewGui.CrewController (`Remotes.Harbor_Join:FireServer(index, listVersion)`, friend tile second tap), handled by ServerScriptService.Services.MatchmakingService
- Harbor_FriendList (RemoteEvent, server->client, payload: listVersion: number, {{userId: number, freeBerths: number}}) fired by ServerScriptService.Services.MatchmakingService (FireClient to the one player), handled by StarterGui.CrewGui.CrewController (OnClientEvent, range-checked); no OnServerEvent handler exists
- Ui_Notify (existing RemoteEvent, server->client, payload: messageIndex) also fired by MatchmakingService for rows 31-35; CrewController listens only to free its one-send-in-flight lock

INTERFACE CONTRACT:
- Attributes: ReplicatedStorage.VoyagesLive (boolean) set by Main (boot-fixed, restored on change), read by CrewController
- Attributes: ReplicatedStorage.DevFriendNames (string JSON [{id,name}], Studio and lit only) set by MatchmakingService, read by CrewController
- Attributes: Player Graduated (boolean, derived, never saved; only while lit) set by MatchmakingService, read by CrewController
- Attributes: Player VoyageOpen (boolean; only while lit) set by MatchmakingService, read by CrewController
- Attributes: Player Handoff ("Sailing" | nil) set by PlayerData only (HANDOFF.Attribute), read by CrewController (curtain) and MatchmakingService (dev read only)
- Attributes read: ServerStorage DevVoyagesDark (Main, Studio only); DevRouteOnJoin, DevFriendsJson, DevHarborId, DevTeleportScript (MatchmakingService, lit Studio only); prompt AfterTreasure (cleared on an OpenSea server's clone)
- Config keys: Balance.RemoteCooldowns.Voyage_Request = 2, Harbor_FriendHint = 30, Harbor_Join = 2, VoyagePrompt = 0.5
- Config keys: Balance.Graduation.MinBankedVoyages = 1
- Config keys: Balance.Voyage = PromptMaxDistance 8, MaxDistance 14, CheckHz 4, OpenConfirmSeconds 1, ConfirmSeconds 3, HandoffSaveWaitSeconds 10, HandoffTimeoutSeconds 45, CurtainMaxSeconds 50, FailCooldownSeconds 10, MaxPerSession 10, JoinFactsSeconds 5, HintWaitSeconds 5, BeaconPosition (21, 15, 252), BeaconMaxStuds 400, BeaconSizePx 56
- Config keys: Balance.Teleport = MaxAttempts 3, RetryBackoffSeconds 2, FloodedBackoffSeconds 5, FakeInitDelaySeconds 1
- Config keys: Balance.Harbors = MapName "HoldFastHarbors_v1", RefreshSeconds 60, ExpirySeconds 180, FreshSeconds 90, ClaimSeconds 60, BootFindSeconds 30, BaseUnitsPerMinute 40, UnitsPerPlayerPerMinute 80, MaxHintIds 20, RetryAttempts 2, RetryBaseSeconds 1, CloseSeconds 5
- Config keys: Balance.Friends.CacheSeconds = 60; Balance.Server.OpenSeaEnabled = false (unchanged)
- Config keys reused, no new key: Balance.Ui.MarkerBobScale and Ui.BuoyBobPeriodSeconds for the curtain ship bob
- Authority: the server owns the route, every voyage decision (index, mode, graduation, distance, cargo, mooring, saving, cooldown, cap), friendship (verified server-side), the list and its version, berth claims, access codes (server memory only: never an attribute, payload, print, dev string or teleport data), teleport retries, and the handoff lock.

INSTANCES CREATED:
- ReplicatedStorage.Remotes.Voyage_Request (RemoteEvent) — voyage send
- ReplicatedStorage.Remotes.Harbor_FriendHint (RemoteEvent) — friends hint
- ReplicatedStorage.Remotes.Harbor_Join (RemoteEvent) — join a friend's harbor
- ReplicatedStorage.Remotes.Harbor_FriendList (RemoteEvent) — the verified list, server -> client
- StarterGui.CrewGui (ScreenGui; ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 5) with VoyagePanel { Header { HeaderIcon ⛵, StatusIcon 💾❌ (+TextSizeLimit), CloseButton "X" }, VoyageRow { GoButton { Glyph, NameLabel (+TextSizeLimit Min 14), Badge, Dim, ConfirmRing (+amber UIStroke) }, StayButton { Glyph ⚓, NameLabel "Stay" (+TextSizeLimit) } }, FriendsRow (Visible false) { FriendsIcon 👥, FriendsList (ScrollingFrame X, CanvasSize (1,0,1,0), bar 6; UIListLayout Horizontal, Padding 0) { FriendTemplate (Visible false, Size 0.25x1) { Headshot (+UIAspectRatioConstraint 1), Fallback 👤, NameLabel (TextSize 14, not scaled, not wrapped, AtEnd), Berths, Dim, ConfirmRing (+amber UIStroke) } } } } — all Scale, per the UI Brief
- StarterGui.VoyageCurtain (ScreenGui; ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 20) with Backdrop (#1E3A5F, Active), ShipGlyph ⛵ (RelativeYY, TextSize 64), WaveGlyph 🌊🌊🌊 (TextSize 40)
- StarterGui.VoyageBeacon (BillboardGui; ResetOnSpawn false, AlwaysOnTop, 56x56 offset, LightInfluence 0, Enabled false) with Glyph ⛵ (TextSize 48, not scaled)
- Nothing in Workspace or ServerStorage.WorldTemplates (the world-builder's template was present, untouched: Board.VoyagePrompt with AfterTreasure true).

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  All 12 changed/new Sources equal the local files by byte length and FNV-1a hash (Balance d5e7204c, Content f6b2a216, MatchmakingRules 1bf67712, PlayerData da2848f9, CargoService 8aedc250, HarborRegistry 31736b9f, TeleportPort e04cc363, FriendsPort 8154e341, MatchmakingService a1b8f4e8, CrewController 4f2c8e60, Main f92da352, HudController 6c043dd1); every one compiles with loadstring (never called); script_read of the last 20 lines of MatchmakingService (ends `return table.freeze(MatchmakingService)`) and PlayerData (ends `return table.freeze(PlayerData)`). 44 scripts in the place (39 + 5).
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  Handlers written literally `Remotes.Voyage_Request.OnServerEvent:Connect(function(player: Player, destinationIndex: unknown)`, `Remotes.Harbor_FriendHint.OnServerEvent:Connect(function(player: Player, ids: unknown)`, `Remotes.Harbor_Join.OnServerEvent:Connect(` (StyLua wrapped only the parameter list); callers literal `Remotes.<Name>:FireServer(`. Scratch mirror gate: remote-audit handlers 9 / callers 9, 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  No PurchaseFinished, PromptProductPurchase or ProcessReceipt anywhere (M6 not built).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  Each of the three handlers runs exactly two statements first: `RateLimiter.allow(player, VOYAGE.<Key>)` on the raw payload, then `if not _live then return end`; then whole/range checks, the row/list existence, and canVoyage in the Data Flow order. VoyagePrompt: rate limit, character guard, inReach.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  No new DataStore write (the handoff reuses runSave). HarborRegistry: every call `pcall(map.X, map, ...)` / `pcall(adapter.X, adapter, ...)` inside call()'s bounded retry; script_grep `:SetAsync%(`, `:UpdateAsync%(`, `:RemoveAsync%(` 0 hits anywhere. PlayerSchema untouched (still v2; byte-identical).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  Local non-tunables are named and commented: HarborRegistry BUCKET_PERIOD_SECONDS 60 ("per minute"), VOYAGE.GatherPollSeconds 0.25 (the spec's poll), CrewController ONLINE_FRIENDS_MAX 200 (engine max) and HINT_SLACK_SECONDS 1 (the spec's "+ 1 s"); tiles-per-view comes from FriendTemplate's Edit width.
- [x] Instances proved with search_game_tree / inspect_instance
  Remotes listing shows 11 RemoteEvents; search_game_tree of StarterGui.CrewGui shows the full tree and the CrewController LocalScript; VoyageCurtain/VoyageBeacon listed with Enabled=false; no TextBox under StarterGui (0); CrewGui/VoyageCurtain/VoyageBeacon Enabled false.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  Only pre-existing lines (an earlier session's PlayerData mode line, Assistant VirtualInput notices, an earlier helper-uninstall "Parent property is locked" trio); nothing from these writes.
- [x] V1 route table on a MatchmakingRules:Clone(): `0 failed `; V2 other pure tables: `0 failed `; V3 on a Shared:Clone(): `cool=2,30,2,0.5 voyage=8,14,4,1,3,10,45,50,10,10,5,5 teleport=3,2,5,1 harbors=HoldFastHarbors_v1,60,180,90,60,30,40,80,20 friends=60 grad=1 enabled=false voyages=OpenSea:Harbor:true,Harbor:OpenSea:false messages=35 idx=31,32,33,34,35` (exact); clones destroyed.
- [x] Headroom (loadstring, `local _padN = nil` after line 1): PlayerData +80 compiles (+81 fails), Main +126 compiles (+127 fails), HudController +33 compiles (+34 fails), exactly the figures the spec expects.
- [x] Format: `stylua --check` (vendored, gamemaster/stylua.toml) clean on the 12 files in the scratch dir, which equal the Studio Sources by hash. Full Foreman mirror-gate on a scratch copy of mirror 14b with the 12 files: PASS, 44 scripts, 0 findings (remote-audit, exploit-lint, content-lint, schema-guard v2 36631f4f719c5d56, selene 0, stylua 0).
- [x] script_grep list, each pattern alone: `OpenSeaEnabled = false` 1 hit (Balance); `Server%.OpenSeaEnabled` code hits only Main (139, 159; the rest are comments); `TeleportService` and `ReservedServerAccessCode` only TeleportPort; `MemoryStoreService` only HarborRegistry; `IsFriendsWith` only FriendsPort; `GetFriendsOnline` and `GetUserThumbnail` only CrewController; `SetTeleportData`, `GetJoinData`, `TeleportData` 0; `"DevVoyagesDark"` only Main; `"DevRouteOnJoin"`, `"DevFriendsJson"`, `"DevHarborId"`, `"DevTeleportScript"` only MatchmakingService; every Dev GetAttribute under `if _live and _isStudio` (MatchmakingService) or `if isStudio` (Main); `SetAttribute%(HANDOFF` only PlayerData; `print%(` 2 hits, both new (HarborRegistry `print(TRACE_PREFIX .. line)`, MatchmakingService `print(VOYAGE.Trace .. string.format(format, ...))`, prefix "[HF-M5] ", printed only while live); `graduated%s*=[^=]` exactly PlayerSchema DEFAULTS, MatchmakingService `graduated = graduatedOf(player)`, the Voyage dev literal `graduated=%s`, Balance's MinBankedVoyages comment; `[%w_%]]%.graduated%f[^%w_(]` only `facts.graduated` in MatchmakingRules.route; `profile%.graduated`, `draft%.graduated`, `%)%.graduated` 0; `draft%.` no new hit; `PlayerData%.update` one new hit, the spec's devHandoff "probe" inside PlayerData (Studio only); `[^%.%w]spawn%(`, `loadstring`, `TODO` 0; `[^%.%w]wait%(` one new hit, CrewController's spec-mandated `game.Loaded:Wait()` (the grep ignores case, so it matches `:Wait(`; HudController has the same existing line), no global wait(; `TextBox` 0; ProcessReceipt, PurchaseFinished, FilterString, PromptProductPurchase 0.
- [x] Byte-identical: PlayerSchema 2245 b62e90f2, BankService 18395 a6b1ebfd, BoardingService 26904 4dd3086c, ShipRegistry 27390 3b89bb0, the mirror 14b values. Diffs against 8aab75b: PlayerData changes only the two named lines (update comment, devSaveNow busy test), everything else additions; Main's finishJoin equals old lines 246-272 except `and not skipGift`; HudController changes only `_shipwright` and the tag loop; MatchmakingRules only header line 4.
- [x] No play session started; nothing saved or published (the MCP cannot).

ISSUES:
#1 [LOW]: Choices the spec left open, for the reviewer to confirm
Location: ServerScriptService.Services.MatchmakingService, HarborRegistry; StarterGui.CrewGui.CrewController
Expected: behaviour exactly as Script Modifications "Cycle 15"   Actual: as written, plus these readings: (a) finish takes an optional tag, so a final teleport failure records refused=Failed while the Unfreeze line prints the TeleportResult name; (b) a hand made stale after its announce also withdraws that harbor (the spec names only the unclaim case); (c) the bucket is charged per try, and dev `bucket:<n>` restarts the refill minute so a drill value holds; (d) readers require the exact field count (s_ 4, h_ 4, u_ 3); the claim transform treats a stale h_ as malformed and cancels; unclaim keeps h_.at; (e) the Memory adapter never deletes an expired entry on read (a dev clock move must not destroy it); (f) Harbor_Join with no list records refused=Version; (g) the seeded refresher also re-Sets s_ for DevFriendsJson "harbors" entries other than this server's own DevHarborId; (h) CrewController frees its one-send lock on the next panel open while Handoff is nil, so a send refused in silence never locks the tiles for the session; (i) a DevFriendsJson row with a psid must carry code and a whole free in 0..4, else the value warns once and counts as empty.
Impact: none known; each keeps the fail-closed and no-code rules
Fix: luau-reviewer — confirm or name the change; luau-scripter applies it

#2 [LOW]: UI carries scripter defaults only
Location: StarterGui.CrewGui, StarterGui.VoyageCurtain, StarterGui.VoyageBeacon
Expected: styled per UI Brief   Actual: structure, sizes, glyphs and script-owned properties per the Brief; plain GothamBold #F2EBDD text, #4A5058 buttons, panel #3A3F45 at 0.2, no UICorner/UIStroke on the panel
Impact: readable but plain until step 4b
Fix: ui-designer — style per the UI Brief (and CrewGui.UIAnimations with a weak-keyed wired table)

WAITING ON AIDEN:
- None

TOTAL: 12 scripts (5 created, 7 modified), 10436 lines
READY FOR REVIEW
