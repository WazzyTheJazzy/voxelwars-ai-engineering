=== SCRIPTER REPORT ===
Cycle: 18
Studio: 0ea5a4f3-07ad-4595-a0f9-bf19b33eabea (place "HOLD FAST", placeId 111785691949117; Team Create; also the Private stage, currently v210)
Report path: gamemaster/reports/cycle-018/luau-scripter.md
Architecture: gamemaster/architecture.md (24,469 lines, commit 1d002b9; changelog "## Cycle 18" 1434-1578, "Steal rules [M5c]" 5027, Remotes rows Crew_Splash/Steal_State 4904-4905, UI Brief "M5c2 splash and chase UI" 6986, Script Modifications "Cycle 18" 7296-8713, Build Order "M5c2 Splash and chase (cycle 18)" 19982, step 2 20147-20193, step 3 20194-20217)
Mode: E cross-cutting (TYPE B slice M5c2: 1 new LocalScript, 7 changed scripts, 2 new remotes, 3 new GuiObject trees; dark on live servers)
Task: Build Order step 2 — apply Script Modifications "Cycle 18" in its order (remotes → Balance, Content → StealRules → CargoService → HullService → StealService → Main → GuiObjects → StealView) against mirror 17b, verified with S1, S1c18, S2c18, compile and headroom, format, the listing, D0, lengths, the GUI read-back and the step-3 greps.

Method:
- Precondition: Studio was proved equal to mirror 17b before any write: 47/47 scripts by path, class, bytes and djb2 against gamemaster/src-mirror/.mirror-manifest.json (`PARITY equal=47`), `remotes=11 helpers=false`.
- Build: a Node splice script (scratch c18/build.mjs) took mirror 17b and applied B1-B4, N1-N3, R1-R5, C1-C13, H1, S1-S21, M1-M3 and V1. Every code block was lifted from architecture.md by its fence line number (the markdown list indent stripped, nothing retyped); inline one-line additions (C5, C12a, S19b) were taken from the doc's backticked text with its real tabs. 67 anchor operations ran, each anchor asserted exactly once in the file or in the scope the doc names (grabFacts vs devRaidMe for `protected = isShipProtected(ship),`, releaseStolen vs grabFromRack for the payoutPercent lines, onHeartbeat, StealService.clear, StealService.dev, StealService.init, devStealState, devRead, shipView, HitFacts, ShipFacts). S20c's three elseif branches land inside StealService.dev's if-chain, directly after `return devRay(player)` and before the chain's `end` (the build asserts `return devGrace(player, first, false)` / `end` / `return "unknown op"`). Layout decisions where the doc says "before X"/"after the function": one blank line on each side of an inserted top-level block; buildCarrier and placeCarrier sit directly above devRaidMe's header comment (after STOW_MODE), devRaidCarry directly after devRaidMe.
- Cross-check: the 8 built Sources are byte-identical to the design verifier's round-3 scratch build (scratch c18design/r3/src) for 7 of 8 files; StealRules differs only by one comment line in splashMiss's header, where my build carries the final architecture.md text (R3's Q-patch: "… is in the cone (facing unread); otherwise a NaN position …").
- Format and check: StyLua 2.5.2 `--check` (T-Interactive/pipeline/vendor/stylua.exe, gamemaster/stylua.toml) on the 8 files: exit 0, nothing to reformat (the spec is printed the way StyLua prints it). Selene 0.29.0 (gamemaster/selene.toml, run from gamemaster/): `0 errors 0 warnings 0 parse errors`. Full Foreman mirror-gate on a scratch copy of the whole 48-script tree (mirror 17b + the 8 files, with foreman.json, selene.toml, stylua.toml and releases/.schema-snapshot.json): PASSED, 0 findings (verbatim under VERIFICATION). The repo was not touched (`git status` shows only the Game Master's own pre-existing changes, plus this report).
- Write: each changed script was written with one `.Source` assignment through execute_luau (Edit). The change set was sent as line hunks (base line numbers, zero context) staged in the plugin VM (`_G.__c18`, removed afterwards; nothing saved in the place), each staging call proved on arrival by byte length and FNV-1a of its hunk text. The apply step first required the live Source to equal mirror 17b (length + djb2), rebuilt the Source, required length + FNV-1a + djb2 to equal the local StyLua-checked file and `loadstring` to compile it, and only then assigned `.Source` once. StealView was created the same way (Instance.new("LocalScript"), Name, Source, then Parent). CargoService (17 hunks) and StealService (34 hunks, 3 staging calls) are whole-Source assignments of the full rebuilt text.
- Prove: every write returned its own read-back equal to the local file; a whole-place parity read afterwards equals the scratch gated tree 48/48, and a second whole-place read at the end of the run still hashes to the same row set (rowsDjb2=3394785726 in Studio and on the scratch rows file).

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.StealView (LocalScript, 360 lines; 12485 bytes; FNV-1a 1884994481, djb2 700835823) — V1 verbatim: the steal layer's client half. Waits for game.Loaded and returns before any WaitForChild, connection, bind or GUI write unless ReplicatedStorage.ServerMode is "OpenSea"; then Steal_State (validated: finite whole numbers ≥ 0 and a boolean, malformed = everything hidden), SplashButton + F (ContextActionService "HoldFastSplash", bound only while the button shows; local 4 s cooldown; Crew_Splash with no payload; client-only water-burst ParticleEmitter), ReadyRing (cosmetic range/cone mirror), ShieldBadge (Protected count, draining shield bar), ChaseMarker (adorned to the Chest-tagged Base whose Uid is the chase uid while Holder is "carried"), and the local StealPrompt ObjectText hint. Moves, damages or pushes no avatar.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 752 -> 772 lines; 37834 -> 39666 bytes; FNV-1a 2287187505, djb2 1688087207) — B1 header line; B2 `RemoteCooldowns.Crew_Splash = 0.3`; B3 four Steal rows after CheckHz and the `Splash` table after NewPlayer; B4 three Dev rows after RivalClearanceOffset. `Server.OpenSeaEnabled = false` unchanged. [surgical: 5 insert hunks, one Source assignment]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 823 -> 834 lines; 28848 -> 29449 bytes; FNV-1a 3466337327, djb2 4257584893) — N1 header line; N2 Messages 44 ProtectedVoyages and 45 ProtectedShot (with their comment) after ProtectionOver; N3 `StealHints` table above `local Content = {` and `StealHints = StealHints` after `Voyages = Voyages`. Glyph per step 0e: "🛡️" (U+1F6E1 U+FE0F) in both messages and EndsProtection. [surgical: 4 insert hunks]
- ServerScriptService.Services.StealRules (ModuleScript, 217 -> 276 lines; 6339 -> 9004 bytes; FNV-1a 2010609627, djb2 2934831967) — R1 header; R2 MIN_FLAT; R3 HitFacts.targetGraced and the SplashTarget type after ShipFacts; R4 hitAllowed also refuses targetGraced; R5 splashMiss and stowTravelOk before the return. grabRefusal, bankSplit, shipOpen byte-identical. [surgical: 6 insert hunks]
- ServerScriptService.Services.CargoService (ModuleScript, 1694 -> 1801 lines; 59644 -> 64644 bytes; FNV-1a 1807397951, djb2 1452482249) — C1-C13 in spec order: header; MAX_TRAVEL_SPEED; CargoItem.grabbedAt; StolenCarry type; newItem `grabbedAt = nil,`; withinStowRange's guarded travel floor; stampStolen sets grabbedAt; releaseStolen and the grabFromRack reclaim clear it; onShipDespawning's owner-present loop lets a stolen item on a sinking ship go through letGoInClear(item, "a sink"); stolenCarriedFrom and splashLetGo after letGoUnanswerable; devStealState `since` fields; devSynthItem and devSynthHold after devSynthLetGo. stowSlot (28 lines), onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank, onDrop, letGoTarget, letGoInClear, letGoCarried, clear, letGoUnanswerable, devSynthLetGo, devSynthGrab and init are byte-identical to mirror 17b. [rewrite: one whole-Source assignment, 17 hunks]
- ServerScriptService.Services.HullService (ModuleScript, 761 -> 776 lines; 25221 -> 25787 bytes; FNV-1a 3315788104, djb2 3434481530) — H1: header line; HullService.devSink (Studio only, errors outside Studio) before init. applyHit (87 lines), beginSinking, setPvpDecider and init byte-identical. [surgical: 2 insert hunks]
- ServerScriptService.Services.StealService (ModuleScript, 864 -> 1425 lines; 30156 -> 52673 bytes; FNV-1a 3578810036, djb2 2408715700) — S1-S21 in spec order: header; constants; Carry/View/Carrier types; Remotes table (+Crew_Splash, +Steal_State); server-memory state; graced/endGrace/isShipGuarded/protectionOf/dropCarrier/flatDistance after isShipProtected; grabFacts uses isShipGuarded; onGrab ends the thief's grace; refreshShip closes a graced ship; unbindShip drops a RivalCarrier of the despawning key; tellProtectedShot + pvpAllowed (ends the shooter's grace, targetGraced, "refused grace", ProtectedShot only on "refused shooter"); carryUnanswerable's graced term; carriesFrom, splashLead, onSplash, chaseUidFor, tellVoyages, pushStates, refreshGraces, onRespawned after carryUnanswerable; onHeartbeat calls refreshGraces first and pushStates (pcall, one warning) last; clear drops the new per-player tables and the grace; devSpawnRival "farport"/"farstarboard"; devRaidMe uses isShipGuarded; buildCarrier/placeCarrier/devRaidCarry; devSinkOwn/devGrace; Steal read fields; dev ops; init's two asserts, `local splash`, the Crew_Splash connect above the Harbor return and onShipRespawned after onShipDespawning. makePrompt, bindShip, onHit, isPlayerProtected, isShipProtected, devShieldEnd and devHitOwn byte-identical. [rewrite: one whole-Source assignment, 34 hunks staged in 3 calls]
- ServerScriptService.Main (Script, 653 -> 660 lines; 28974 -> 29504 bytes; FNV-1a 3113318562, djb2 2615511116) — M1 header line; M2 REQUIRED_REMOTES gains Crew_Splash and Steal_State (13 names) and the comment line is replaced; M3 DevHooks accepts SinkOwn, GraceStart, GraceEnd, with the branch comment. [surgical: 5 hunks]
- Line counts are newline counts (the mirror manifest's `lines` is this + 1).

REMOTES:
- Crew_Splash (RemoteEvent, client->server, payload: none; every argument is ignored) fired by StarterPlayer.StarterPlayerScripts.StealView (press(): SplashButton.Activated and the F action, never during its 4 s local cooldown), handled by ServerScriptService.Services.StealService (onSplash; connected in init on every server before the Harbor return; order: RateLimiter.allow(player, "Crew_Splash") → `_live` → cooldown (refusal never extends it) → charge 3.5 s → character (alive, SeatPart nil) → caller outside the grown zone → first-victim search over CargoService.stolenCarriedFrom plus the Studio-only RivalCarrier → StealRules.splashMiss, with a lead-point second try on range/cone → in the same frame CargoService.splashLetGo or, Studio only, devSynthLetGo; all refusals silent).
- Steal_State (RemoteEvent, server->client, payload: shieldUntil: number (GetServerTimeNow s, 0 = none), protected: boolean, voyagesLeft: number (whole), chaseUid: number (whole, 0 = none)) fired by ServerScriptService.Services.StealService (pushStates, `Remotes.Steal_State:FireClient(player, …)` to that player only, on a change and at the first tick, OpenSea only), handled by StarterPlayer.StarterPlayerScripts.StealView (onStealState). No OnServerEvent handler anywhere (the Harbor_FriendList pattern), so remote-audit has nothing to audit on it.
- Ui_Notify (existing RemoteEvent, server->client, payload: messageIndex: number, arg: number?) gains rows 44 ProtectedVoyages (arg = voyages left) and 45 ProtectedShot, fired by ServerScriptService.Services.StealService (tellVoyages, tellProtectedShot; OpenSea only), handled by StarterGui.ShipHud.HudController (toast; its `#Content.Messages` range check grows with the table; HudController byte-identical).

INTERFACE CONTRACT:
- Attributes: none added or written by the diff (`SetAttribute` in added lines: 0). Read only:
  - ServerMode (string, ReplicatedStorage; writer Main) read by StealView's dark gate.
  - AboardShipId (string, Player; server-written, existing) read by StealService.splashLead.
  - Uid (number) and Holder (string) on Chest-tagged Bases (writer CargoService, existing) read by StealView.
  - AtHelm, AtCannon (boolean, Player; existing writers) read by StealView.
  - Sinking (boolean, ship; writer HullService) read by StealService.refreshGraces.
  - StealPrompt.ObjectText is written by StealView on the local client only (the server's stays "").
- Config keys:
  - Balance.Splash = { Range 10, ConeDeg 120, CooldownSeconds 4, ServerCooldownSlackSeconds 0.5, TargetImmunitySeconds 4, ChaseMarkerMaxStuds 1000, ViewHz 10 }
  - Balance.RemoteCooldowns.Crew_Splash = 0.3
  - Balance.Steal.RespawnGraceSeconds = 60, StowTravelSlackStuds = 16, ProtectedShotToastSeconds = 30, VoyagesToastDelaySeconds = 12
  - Balance.Dev.RivalCarrierOffset = CFrame.new(-4, 12, 2), RivalCarrierRayStuds = 12, RivalFarAbeamStuds = 120
  - Content.Messages[44] ProtectedVoyages "Protected voyages left: {arg} 🛡️", [45] ProtectedShot "Protected ships can't hit or be hit 🛡️"; Content.StealHints.EndsProtection "Ends your protection 🛡️"
  - Balance.Server.OpenSeaEnabled = false (unchanged)
  - Read existing: Balance.Boarding.LagLeadSeconds, Steal.SafeZoneMarginStuds/ShieldSeconds/CheckHz/ProtectionToastDelaySeconds, Cargo.CarryOffset/CarrySpeedFactor/MaxStowFromPickupStuds, Ship.SailSpeeds, Ui.EffectSeconds/EffectSpeed/SplashCount, StarterPlayer.CharacterWalkSpeed (16).
- Module API added: StealRules.splashMiss, StealRules.stowTravelOk, type SplashTarget, HitFacts.targetGraced; CargoService.stolenCarriedFrom, splashLetGo, devSynthItem, devSynthHold, type StolenCarry; HullService.devSink; StealService.dev ops SinkOwn, GraceStart, GraceEnd, RaidMe "carry", SpawnRival side "farport"/"farstarboard"; Main DevHooks routes the three new ops.
- Authority: the server owns every splash decision (caller and carrier positions and facing are the server's copies; the remote carries nothing), the candidate set (first victim only, `stolenFromUserId == victimKey`, real carries from CargoService's own table, never a Workspace/tag/Humanoid scan), the cooldown charge, the let-go placement (releaseStolen only, through letGoCarried's r4 rule or devSynthLetGo), the shield deadline, Protected (fail-closed rule unchanged; the owner's view is only what the badge/hint/toast shows), the chase uid, the respawn grace (arm, start, end), the stolen-stow travel floor, and the OpenSea sink let-go. The client's ReadyRing, cooldown fill, badge and marker are cosmetic.

INSTANCES CREATED:
- ReplicatedStorage.Remotes.Crew_Splash (RemoteEvent) — the splash request (client -> server).
- ReplicatedStorage.Remotes.Steal_State (RemoteEvent) — the owner-only state push (server -> one client).
- StarterGui.ShipHud.SplashButton (TextButton, Visible false) with Corner (UICorner), MinTouchSize (UISizeConstraint 44x44), CooldownFill (Frame) + Corner, SplashLabel (TextLabel "🌊 Splash") + TextLimits (UITextSizeConstraint 14..28), KeyLabel (TextLabel "F", Visible false), ReadyRing (Frame, Visible false) + Corner + ReadyStroke (UIStroke) — 11 instances.
- StarterGui.ShipHud.ShieldBadge (Frame, Visible false) with Corner (UICorner), Glyph (TextLabel "🛡️"), CountLabel (TextLabel "") + TextLimits (UITextSizeConstraint min 14), ShieldFill (Frame, Visible false) + Corner + MinBar (UISizeConstraint 0x4) — 8 instances.
- StarterGui.ChaseMarker (BillboardGui, Enabled false, Adornee nil) with Disc (Frame) + Corner + DiscStroke (UIStroke), Glyph (TextLabel "🧰", TextScaled false, TextSize 32) — 5 instances.
- No part, tag, Player/ship attribute, Dev attribute or world change. RivalCarrier, StealSplashFx and the StealPrompt hint exist only at run time (Studio drills / an OpenSea client).

ASSETS USED:
- None (the glyphs are text: U+1F6E1 U+FE0F, U+1F30A, U+1F9F0; no rbxassetid)

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write returned its own read-back, equal to the local StyLua-checked file:
    ```
    WROTE ReplicatedStorage.Shared.Config.Balance len=39666 fnv=2287187505 djb2=1688087207 lines=772 first=--!strict class=ModuleScript
    WROTE ReplicatedStorage.Shared.Config.Content len=29449 fnv=3466337327 djb2=4257584893 lines=834 first=--!strict class=ModuleScript path=ReplicatedStorage.Shared.Config.Content
    StealRules: staged 1/1 ok len=2665 fnv=3745906688 hunks=6 | WROTE ServerScriptService.Services.StealRules len=9004 fnv=2010609627 djb2=2934831967 lines=276 first=--!strict class=ModuleScript path=ServerScriptService.Services.StealRules
    CargoService: staged 1/1 ok len=5028 fnv=3958992957 hunks=17 | WROTE ServerScriptService.Services.CargoService len=64644 fnv=1807397951 djb2=1452482249 lines=1801 first=--!strict class=ModuleScript path=ServerScriptService.Services.CargoService
    HullService: staged 1/1 ok len=566 fnv=952705099 hunks=2 | WROTE ServerScriptService.Services.HullService len=25787 fnv=3315788104 djb2=3434481530 lines=776 first=--!strict class=ModuleScript path=ServerScriptService.Services.HullService
    StealService: staged 1/3 ok len=11064 fnv=3183161190 hunks=18
    StealService: staged 2/3 ok len=11009 fnv=1913434962 hunks=17
    StealService: staged 3/3 ok len=985 fnv=241888771 hunks=3 | WROTE ServerScriptService.Services.StealService len=52673 fnv=3578810036 djb2=2408715700 lines=1425 first=--!strict class=ModuleScript path=ServerScriptService.Services.StealService
    Main: staged 1/1 ok len=605 fnv=2649223183 hunks=5 | WROTE ServerScriptService.Main len=29504 fnv=3113318562 djb2=2615511116 lines=660 first=--!strict class=Script path=ServerScriptService.Main
    StealView: staged 1/2 ok len=11018 fnv=2053525058 hunks=2
    StealView: staged 2/2 ok len=1467 fnv=3508373488 hunks=1 | WROTE StarterPlayer.StarterPlayerScripts.StealView len=12485 fnv=1884994481 djb2=700835823 lines=360 first=--!strict class=LocalScript path=StarterPlayer.StarterPlayerScripts.StealView
    ```
    (Balance and Content were staged with `Balance: staged 1/1 ok len=1832 fnv=4144640934 hunks=5` and `Content: staged 1/1 ok len=601 fnv=183723732 hunks=4`.)
  - script_read tails: StealService 1398-1425 end `ShipRegistry.onShipDespawning(unbindShip)` / `ShipRegistry.onShipRespawned(onRespawned) -- [cycle 18] …` / `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / `` / `return table.freeze(StealService)`, with line 1400 `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)` directly above 1401 `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then`; CargoService 1793-1801 end `RunService.Heartbeat:Connect(onHeartbeat)` / `end` / `` / `return table.freeze(CargoService)`; StealView line 1 `--!strict`, lines 348-360 end `splashButton.Activated:Connect(press)` / `RunService.Heartbeat:Connect(onHeartbeat)` / `refreshAll()`.
  - Whole-place listing after the writes: `48 scripts; remotes=13 helpers=false stagingLeftover=0 _G.__c18=nil`; `STUDIO == SCRATCH TREE: 48/48`; 40 rows equal mirror 17b, the 8 rows above are the only changes. End-of-run re-read: `48 scripts; remotes=13 rowsDjb2=3394785726 helpers=false G=nil/nil`, equal to the scratch rows hash `3394785726`.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - Plain scan of every Source: `Crew_Splash:FireServer( -> 1 [StealView:185]`, `Crew_Splash.OnServerEvent -> 1 [StealService:1400]`, `Steal_State:FireClient( -> 1 [StealService:757]`, `Steal_State.OnClientEvent -> 1 [StealView:348]`, `Steal_State.OnServerEvent -> 0`.
  - Scratch gate remote-audit: `{"handlers":10,"callers":10,"purchaseRegions":0}`, 0 findings (9/9 on mirror 17b; Crew_Splash adds one handler and one caller).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  - `ProcessReceipt -> 0`, `InvokeClient -> 0` over every Source. Nothing is sold.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - onSplash's first lines: `if not RateLimiter.allow(player, SPLASH_KEY) then` / `return` / `end` / `if not _live then` / `return` / `end`. It takes `player` only (no client argument to type-check); positions and facing are the server's copies; existence and state checks follow (cooldown, character, zone, first-victim candidates, splashMiss, splashLetGo's re-check of carrier/uid/victim). In onSplash: `task.` 0, `WaitForChild` 0, `PlayerData` 0, `GetTagged` 0 — no yield or profile call between the search and the let-go. carriesFrom and stolenCarriedFrom each key on `stolenFromUserId == victimKey` (1 each); carriesFrom has 0 `GetTagged`, `GetDescendants` or `workspace:` scans.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2
  - No DataStore or PlayerData code touched; PlayerSchema `2245|389928830` and PlayerData `57582|119306000` byte-identical. `PlayerData.update(` sites over every Source are the pre-existing 12 (BankService 145/182/208/221/378/405/447/473, PlayerData 1194/1636/1655, ShipwrightService 157) plus the pre-existing `pcall(PlayerData.update, …)` forms in TutorialService:87 and HullService:424; `PlayerData.update` in added lines: 0. Scratch schema-guard: version 2, hash 36631f4f719c5d56, equal to the snapshot, 0 findings.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - Every new tunable is a Balance row (above); the new constants in the scripts are names, keys and the spec's own UI constants (StealView's SPLASH_COLOR, BURST_SPREAD_DEG, MIN_FLAT; StealRules' MIN_FLAT). Every Source: `loadstring -> 0`, `TODO -> 0`, `FIXME -> 0`, `[^%.%w_:]wait%( -> 0`, `^%s*wait%( -> 0`, `[^%.%w_:]spawn%( -> 0`, `^%s*spawn%( -> 0`, `[^%.%w_:]delay%( -> 0`, `^%s*delay%( -> 0`. `OpenSeaEnabled = false -> 1 [Balance:518]`.
- [x] Instances proved with search_game_tree / inspect_instance
  - search_game_tree: `ReplicatedStorage.Remotes.Crew_Splash (RemoteEvent)`, `ReplicatedStorage.Remotes.Steal_State (RemoteEvent)`; `StarterGui.ChaseMarker (BillboardGui)`, `StarterGui.ShipHud.SplashButton (TextButton)`, `StarterGui.ShipHud.ShieldBadge (Frame)`. inspect_instance StarterGui.ChaseMarker: `Enabled false`, `ResetOnSpawn false`, `AlwaysOnTop true`, `Size {0, 56}, {0, 56}`, `StudsOffset 0, 4, 0`, `LightInfluence 0`, children Disc (Frame) and Glyph (TextLabel), 4 descendants.
  - The three GuiObject trees read back (execute_luau, verbatim):
    ```
    StarterGui.ShipHud.SplashButton [TextButton] Visible=false Pos=(0.86,0|0.44,0) Size=(0.12,0|0.13,0) Anchor=(0,0) Z=2 Active=true BG=#23262A/0 Text="" {} Font=Legacy TextColor3=#1B2A35 TextScaled=false TextSize=8 AutoButtonColor=false
      StarterGui.ShipHud.SplashButton.Corner [UICorner] CornerRadius=(0.20000000298023224,0)
      StarterGui.ShipHud.SplashButton.MinTouchSize [UISizeConstraint] MinSize=44x44
      StarterGui.ShipHud.SplashButton.CooldownFill [Frame] Visible=true Pos=(0,0|1,0) Size=(1,0|1,0) Anchor=(0,1) Z=1 Active=false BG=#2E8BC0/0
      StarterGui.ShipHud.SplashButton.CooldownFill.Corner [UICorner] CornerRadius=(0.20000000298023224,0)
      StarterGui.ShipHud.SplashButton.SplashLabel [TextLabel] Visible=true Pos=(0,0|0,0) Size=(1,0|1,0) Anchor=(0,0) Z=2 Active=false BG=#A3A2A5/1 Text="🌊 Splash" {U+1F30A U+0020 U+0053 U+0070 U+006C U+0061 U+0073 U+0068} Font=GothamBold TextColor3=#FFFFFF TextScaled=true TextSize=8
      StarterGui.ShipHud.SplashButton.SplashLabel.TextLimits [UITextSizeConstraint] MinTextSize=14 MaxTextSize=28
      StarterGui.ShipHud.SplashButton.KeyLabel [TextLabel] Visible=false Pos=(0.74,0|0.04,0) Size=(0.22,0|0.32,0) Anchor=(0,0) Z=3 Active=false BG=#A3A2A5/1 Text="F" {U+0046} Font=GothamBold TextColor3=#FFFFFF TextScaled=true TextSize=8
      StarterGui.ShipHud.SplashButton.ReadyRing [Frame] Visible=false Pos=(0,0|0,0) Size=(1,0|1,0) Anchor=(0,0) Z=3 Active=false BG=#A3A2A5/1
      StarterGui.ShipHud.SplashButton.ReadyRing.Corner [UICorner] CornerRadius=(0.20000000298023224,0)
      StarterGui.ShipHud.SplashButton.ReadyRing.ReadyStroke [UIStroke] Color=#FFB43B Thickness=3 Mode=Border
    StarterGui.ShipHud.ShieldBadge [Frame] Visible=false Pos=(0.71,0|0.075,0) Size=(0.085,0|0.05,0) Anchor=(0,0) Z=1 Active=false BG=#23262A/0.35
      StarterGui.ShipHud.ShieldBadge.Corner [UICorner] CornerRadius=(0.30000001192092896,0)
      StarterGui.ShipHud.ShieldBadge.Glyph [TextLabel] Visible=true Pos=(0,0|0,0) Size=(0.45,0|1,0) Anchor=(0,0) Z=1 Active=false BG=#A3A2A5/1 Text="🛡️" {U+1F6E1 U+FE0F} Font=Legacy TextColor3=#1B2A35 TextScaled=true TextSize=8
      StarterGui.ShipHud.ShieldBadge.CountLabel [TextLabel] Visible=true Pos=(0.45,0|0,0) Size=(0.55,0|1,0) Anchor=(0,0) Z=1 Active=false BG=#A3A2A5/1 Text="" {} Font=GothamBold TextColor3=#FFFFFF TextScaled=true TextSize=8
      StarterGui.ShipHud.ShieldBadge.CountLabel.TextLimits [UITextSizeConstraint] MinTextSize=14 MaxTextSize=100
      StarterGui.ShipHud.ShieldBadge.ShieldFill [Frame] Visible=false Pos=(0,0|1,0) Size=(1,0|0.22,0) Anchor=(0,1) Z=1 Active=false BG=#FFB43B/0
      StarterGui.ShipHud.ShieldBadge.ShieldFill.Corner [UICorner] CornerRadius=(0.5,0)
      StarterGui.ShipHud.ShieldBadge.ShieldFill.MinBar [UISizeConstraint] MinSize=0x4
    StarterGui.ChaseMarker [BillboardGui] Enabled=false Adornee=nil ResetOnSpawn=false AlwaysOnTop=true Size=(0,56|0,56) StudsOffset=0, 4, 0 LightInfluence=0 MaxDistance=inf
      StarterGui.ChaseMarker.Disc [Frame] Visible=true Pos=(0,0|0,0) Size=(1,0|1,0) Anchor=(0,0) Z=1 Active=false BG=#FFD24A/0
      StarterGui.ChaseMarker.Disc.Corner [UICorner] CornerRadius=(0.5,0)
      StarterGui.ChaseMarker.Disc.DiscStroke [UIStroke] Color=#23262A Thickness=2 Mode=Contextual
      StarterGui.ChaseMarker.Glyph [TextLabel] Visible=true Pos=(0.15,0|0.15,0) Size=(0.7,0|0.7,0) Anchor=(0,0) Z=1 Active=false BG=#A3A2A5/1 Text="🧰" {U+1F9F0} Font=Legacy TextColor3=#1B2A35 TextScaled=false TextSize=32
    TextBox in the three trees: 0
    ```
    Names, classes, Scale sizes and colours as the UI Brief gives them; SplashButton, KeyLabel, ReadyRing, ShieldBadge and ShieldFill Visible false; ChaseMarker Enabled false, Adornee nil; MinTouchSize 44x44; KeyLabel TextColor3 #FFFFFF. (ChaseMarker.MaxDistance is set to Splash.ChaseMarkerMaxStuds by StealView at run time, as specified.)
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  - No line from this cycle's writes. The log holds only earlier lines: a Studio play trace (`PlayerData: mode Memory …`, `[HF-M5] Boot mode=Harbor …`, `[HF-M5] Join …`, `[HF-M5] Hint …`), `Partydude896 joined live editing session.` (see ISSUES #3), and seven `StreamingMinRadius/StreamingTargetRadius is not a valid member of Workspace` errors from earlier `AssistantCommand` chunks (the Game Master's step-0f reads); none of my chunks named those properties.
  - get_studio_state: `Current Studio Mode: Edit; Available DataModels: Edit`. No play session was started.
- [x] S1 (cycle 17's chunk verbatim, on a StealRules:Clone()): `0 failed `
- [x] S1c18 (verbatim, on a clone): `0 failed `
- [x] S2c18 (verbatim, on clones): `ProtectedVoyages=44/176 ProtectedShot=45/231 hint=Ends your protection 🛡️ | splash=10/120/4/0.5/4/1000/10 cooldown=0.3 steal=60/16/30/12 dev=-4, 12, 2/12/120 speed=34.8 open=false` — indices 44 and 45, both widths ≤ 338, the hint carries step 0e's glyph, and the tail equals the expected line exactly.
- [x] Compile and headroom (loadstring, never called; `local _padN = nil` lines after line 1, binary search), verbatim:
  ```
  Balance compile=true max=+195 (+196 fails: [string "--!strict..."]:296: Out of local registers when trying to allocate Balance: exceeded limit 200)
  Content compile=true max=+163 (+164 fails: [string "--!strict..."]:916: Out of local registers when trying to allocate text: exceeded limit 200)
  StealRules compile=true max=+195 (+196 fails: [string "--!strict..."]:270: Out of local registers when trying to allocate StealRules: exceeded limit 200)
  CargoService compile=true max=+97 (+98 fails: [string "--!strict..."]:1183: Out of local registers when trying to allocate placeOnRack: exceeded limit 200)
  HullService compile=true max=+137 (+138 fails: [string "--!strict..."]:618: Out of local registers when trying to allocate onHeartbeat: exceeded limit 200)
  StealService compile=true max=+78 (+79 fails: [string "--!strict..."]:1384: Out of local registers when trying to allocate devRay: exceeded limit 200)
  Main compile=true max=+125 (+126 fails: [string "--!strict..."]:776: Out of local registers when trying to allocate devHooks: exceeded limit 200)
  StealView compile=true max=+134 (+135 fails: [string "--!strict..."]:474: Out of local registers when trying to allocate onHeartbeat: exceeded limit 200)
  ```
  Every figure equals the verifier's figures and the spec's estimates (StealService +78, CargoService +97, StealRules +195, HullService +137, Main +125, Balance +195, Content +163, StealView +134); all ≥ +30. HudController, GuideView and ShipHud.UIAnimations are byte-identical (76174/336758148, 65488/1545637056, 2336/3772548571), so their headroom is unchanged.
- [x] Format:
  - `stylua --check` (2.5.2, gamemaster/stylua.toml) on the 8 files: exit 0.
  - selene 0.29.0 (gamemaster/selene.toml) on the 8 files: `0 errors 0 warnings 0 parse errors`.
  - Full Foreman mirror-gate on the scratch 48-script tree (byte-equal to Studio by the parity rows):
    ```
    remote-audit     0 finding(s)   {"handlers":10,"callers":10,"purchaseRegions":0}
    exploit-lint     0 finding(s)   {"files":48}
    content-lint     0 finding(s)   {"files":48}
    schema-guard     0 finding(s)   {"version":2,"hash":"36631f4f719c5d56","previous":{"version":2,"hash":"36631f4f719c5d56",…}}
    selene           0 finding(s)   {"exit":0,"findings":0}
    stylua           0 finding(s)   {"exit":0,"dirty":0}
    totals: clean
    blocking (critical/high): 0
    MIRROR GATE PASSED — 48 mirrored script(s)
    ```
- [x] The listing: 48 scripts, 13 remotes (`48 scripts; remotes=13 helpers=false`); the 13 remotes are Cannon_Command, Cargo_Drop, Crew_Splash, Harbor_FriendHint, Harbor_FriendList, Harbor_Join, Helm_Command, Ship_ReturnRequest, Shipwright_Buy, Shipwright_Equip, Steal_State, Ui_Notify, Voyage_Request (all RemoteEvent). Main's REQUIRED_REMOTES has 13 entries.
- [x] D0 unchanged (cycle 14's chunk with the 10-name dev list): `parts=306 prompts=29 | Berth=8 Gangplank=8 Interactable=22 SafeZone=1 BankZone=1 Buoy=9 CameraPoint=5 | dev=0 helpers=false`; ReplicatedStorage and ServerStorage attributes 0.
- [x] Lengths: the 40 untouched scripts carry mirror 17b's bytes and djb2 (row-for-row equal), among them PlayerSchema 2245/389928830, PlayerData 57582/119306000, BankService 21501/3222490212, ShipRegistry 31912/216684619, RateLimiter 1124/2139290368, BoardingService 27479/4253042577, HudController 76174/336758148, GuideView 65488/1545637056, GuideTrail 56860/2405616272, ShipHud.UIAnimations 2336/3772548571, ShipVisuals 23862/2734292569, CrewController 25283/1358134308.
- [x] Reviewer-focus greps (Build Order step 3):
  - Kid-safety API list over the 8 changed/new Sources: `Explosion 0`, `ApplyImpulse 0`, `AssemblyLinearVelocity = 0`, `AssemblyAngularVelocity 0`, `BodyVelocity 0`, `BodyForce 0`, `LinearVelocity 0`, `VectorForce 0`, `AlignPosition 0`, `TakeDamage 0`, `.Health = 0`, `ChangeState 0`, `PlatformStand 0`, `.Sit = 0`, `TextBox 0`; `BreakJoints -> 1 [StealService:1023]`, which is `fallbackHumanoid.BreakJointsOnDeath = false` on the Studio-only fallback dummy (a property that keeps the dummy whole, not a BreakJoints call).
  - `PivotTo` in the 8 Sources: 12 lines; the new ones are StealService:1067 (placeCarrier: `model:PivotTo(` on the RivalCarrier dummy only, Studio only) and CargoService:1663 (devSynthHold: the chest model, after `destroyChild(base, CARRY_WELD_NAME)`); StealView:123 is a comment; the other 9 CargoService sites are pre-existing chest moves (stowInto and floatItem unchanged, each destroying CarryWeld before PivotTo as before). No PivotTo touches a player's character.
  - `Steal_State:FireClient( -> 1 [StealService:757]` (inside pushStates' `for _, player in Players:GetPlayers()` loop; arguments `player, view.shieldUntil, view.protected, view.left, view.chase`, from `_shieldUntil[player.UserId]`, protectionOf(player) and chaseUidFor(player)).
  - In the diff (added lines of the 8 files, 1153 lines): `SetAttribute 0`, `FireAllClients 0`, `task.wait 0`, `PlayerData.update 0`, `Instance.new("TextBox") 0`; `WaitForChild 5`, all in StealView after its dark gate (StealView:37, 42, 48, 50, 73; the gate is `game.Loaded:Wait()` at 23 and the non-OpenSea `return` at 26). `FireAllClients -> 0` over every Source.
  - ProtectedShot: `notify(shooter, "ProtectedShot")` only in tellProtectedShot, called only under `if _lastPvp == "refused shooter" then`.
  - grabbedAt write sites (`item%.grabbedAt%s*=` over every Source): `3 [CargoService:559 (stampStolen, os.clock()), CargoService:615 (releaseStolen, nil), CargoService:1332 (grabFromRack reclaim, nil)]`, plus newItem's constructor field `grabbedAt = nil,` at CargoService:303.
  - withinStowRange's added lines are exactly `local grabbedAt = item.grabbedAt` and the guarded `if grabbedAt ~= nil and not StealRules.stowTravelOk(…) then return false end` block, plus its two new comment lines above the header; its old lines and return are unchanged.
  - StealService.init: the only new statements above `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then` are the two asserts, `local splash = Balance.Splash` and `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)` (with its 2 comment lines); the only new statement below is `ShipRegistry.onShipRespawned(onRespawned)`, after `_live = true`. pushStates and refreshGraces run only from onHeartbeat, which is connected only after `_live`.
  - Studio guards: CargoService.devSynthItem, CargoService.devSynthHold, HullService.devSink and StealService.dev each start with `if not RunService:IsStudio() then error(…)`; buildCarrier (called at StealService:1162), placeCarrier (1169), devRaidCarry (1330), devSinkOwn (1345) and devGrace (1347, 1349) are reached only through StealService.dev; carriesFrom's dummy branch is `if dummy ~= nil and RunService:IsStudio() then`; onSplash's dummy let-go is `elseif key ~= nil and RunService:IsStudio() then`; `_rivalCarrier` is written only at StealService:207 (dropCarrier, nil) and 1076 (placeCarrier).
  - Byte-identical function bodies vs mirror 17b: CargoService stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank, onDrop, letGoTarget, letGoInClear, letGoCarried, clear, letGoUnanswerable, devSynthLetGo, devSynthGrab, init; HullService applyHit, beginSinking, setPvpDecider, init; StealService makePrompt, bindShip, onHit, isPlayerProtected, isShipProtected, devShieldEnd, devHitOwn; StealRules grabRefusal, bankSplit, shipOpen.
- [x] Live safety: Crew_Splash runs RateLimiter first and returns at `not _live` on a Harbor server; Steal_State is fired only from pushStates (bound after `_live`); StealService.init still returns on a Harbor server before any other bind; StealView returns before any wait, connection, bind or GUI write outside OpenSea; CargoService.stowSlot is byte-identical; Balance.Server.OpenSeaEnabled stays false; every negative-key or dummy path is behind RunService:IsStudio(); nothing moves, damages or knocks back an avatar.
- [x] No play session started; only Edit-datamodel reads, loadstring compiles, clone-based S chunks and my own writes; nothing saved or published (the MCP cannot).

ISSUES:
#1 [LOW]: 110 added lines wider than 100 columns, kept verbatim from the spec
Location: added lines in Balance (12), Content (2), StealRules (9), CargoService (19), HullService (2), StealService (55), Main (3), StealView (8) — trailing comments, comment lines and long assert strings (e.g. Main's M1 header, StealService's Splash assert message, Balance's ServerCooldownSlackSeconds row)
Expected: 100 columns where possible.   Actual: verbatim from Script Modifications "Cycle 18" (the task says apply verbatim; StyLua never reflows comments or strings, so F1 and Selene are clean; the verifier's tree carries the same lines).
Impact: none.
Fix: luau-reviewer — accept, or name lines to wrap.

#2 [LOW]: GuiObject properties the UI Brief does not name were left at engine defaults
Location: the 11 GuiObjects in StarterGui.ShipHud.SplashButton, StarterGui.ShipHud.ShieldBadge and StarterGui.ChaseMarker
Expected: house look (the other ShipHud elements use BorderSizePixel 0).   Actual: BorderSizePixel 1 on all 11 (not drawn: each has a UICorner or BackgroundTransparency 1); Font Legacy on ShieldBadge.Glyph and ChaseMarker.Glyph (emoji only; the brief names no font); DiscStroke ApplyStrokeMode Contextual (a Frame's Contextual stroke is its border).
Impact: none visible; all trees are hidden in Edit and on every live (Harbor) server.
Fix: ui-designer — step 4b, if the look calls for it (visual properties only).

#3 [LOW]: the console shows another Team Create participant in the session
Location: Studio output log: `Partydude896 joined live editing session.` (time not shown; it sits after an earlier play trace and before the step-0f AssistantCommand errors)
Expected: n/a   Actual: a collaborator can edit this Team Create session. My end-of-run whole-place read still equals the gated 48-script tree (rowsDjb2=3394785726).
Impact: none found; any later edit by another participant would show up in the mirror dump.
Fix: Game Master — re-prove parity (the step-4 mirror dump's hashes against these rows) before review.

#4 [LOW]: Studio now holds the cycle-18 build (dark)
Location: the HOLD FAST Team Create session (also the stage place, v210)
Expected: n/a   Actual: the 8 scripts, 2 remotes and 3 GUI trees are in the shared session; any Alt+P from now on stages cycle 18.
Impact: none on live players while Balance.Server.OpenSeaEnabled is false: every live server is a Harbor, Crew_Splash is rate-limited and dropped at `_live`, Steal_State is never sent, StealView returns at its dark gate, and the three trees stay hidden.
Fix: Game Master — carry this into the step-8 stage request.

WAITING ON AIDEN:
- None

TOTAL: 8 scripts (1 created, 7 modified), 6904 lines
READY FOR REVIEW
