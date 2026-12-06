=== SCRIPTER REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-scripter-fix1.md
Architecture: gamemaster/architecture.md (amended after review round 1: Ai.EntryTimeoutSeconds = 30 and the Approach carrot rule; the GuideTrailRules M2 inboard-detour text and the playtester sweep text)
Mode: B targeted fixes
Task: FIX round 1 from the three cycle-9 reviews: client #1 and #2 (HudController), core #1 and #2 (AiShipService, Balance), integration #1 (HelmService, SeatStation). Nothing else changes.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- game.StarterGui.ShipHud.HudController (LocalScript, 1403 -> 1431 lines; djb2 2033050257 -> 3436891385; 46528 -> 47741 bytes) — client #1: wireCannonButtons replaced (a hold also ends on the pressing InputObject's own End/Cancel, wherever the release lands); client #2: promptAllowed replaced (no flagged prompt shows while the ship it serves is Sinking, berth prompts included) and the Sinking branch of onOwnShipAttribute now also runs refilterAll [surgical, 6 hash-gated hunks]
- game.ServerScriptService.Services.AiShipService (ModuleScript, 633 -> 643 lines; djb2 2183183207 -> 3557725570; 22457 -> 22799 bytes) — core #1: clear() leaves a Sinking AI in AiState Sinking with its halted notches and only drops DuelTargetUserId and Provoked; core #2: the approach drops E once `now - state.approachStartedAt > ai.EntryTimeoutSeconds` [surgical, 2 hunks]
- game.ReplicatedStorage.Shared.Config.Balance (ModuleScript, 454 -> 457 lines; djb2 951464604 -> 2614760724; 19892 -> 20112 bytes) — core #2: `Ai.EntryTimeoutSeconds = 30` with the reviewer's two-line comment, after ApproachTimeoutSeconds [surgical, 1 hunk]
- game.ServerScriptService.Services.HelmService (ModuleScript, 456 -> 465 lines; djb2 1578973336 -> 4167994719; 15584 -> 15966 bytes) — integration #1: tryHelmExit hands back (never places) once the weld is gone on a Sinking ship; onOccupantChanged hands an ejected occupant back before unseat [surgical, 2 hunks]
- game.ServerScriptService.Services.SeatStation (ModuleScript, 387 -> 392 lines; djb2 615391593 -> 3797410757; 12836 -> 13064 bytes) — integration #1: onOccupantChanged hands an ejected occupant back before destroySeatWeld [surgical, 1 hunk]
- Unchanged, djb2 read in Studio: CannonMath 3783585277, Config.Content 1835774481, GuideRules 2985113534, GuideTrailRules 590110417, ShipMath 1792200756, VoxelParts 3777051255, Main 2715002520, BoardingService 2835931115, CannonService 1701242066, CourseService 923457331, HullService 3033376296, ProjectileService 1927583660, RateLimiter 2139290368, ShipController 1283141074, ShipRegistry 3677139778, TutorialService 164186520, GuideTrail 2405616272, GuideView 4214399705, UIAnimations 3772548571, DeckFollow 379552847, ShipVisuals 3211889445.

REMOTES:
- Cannon_Command (RemoteEvent, client->server, payload: commandIndex: number into Content.CannonCommands) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.CannonService (unchanged)
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number into Content.HelmCommands) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.HelmService (handler unchanged)
- Ship_ReturnRequest (RemoteEvent, client->server, payload: none) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.BoardingService (unchanged)
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: any?) fired by the server services, handled by StarterGui.ShipHud.HudController (unchanged)

INTERFACE CONTRACT:
- N/A (mode B)

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (M2 is session-only; no DataStore)

FIXES APPLIED:
- How: every replacement block was taken verbatim from the review reports' ```lua fences by a script (no hand copying); each "current" block had to occur exactly once in the reviewed tree. The one block the integration review gave without a "current" (SeatStation) was derived from its replacement minus the five added lines, and matched once. StyLua clean and Selene 0 before any write; each write hash-gated (old djb2, unique hunks, result djb2 and bytes, loadstring) and read back.
- #1 [MEDIUM] (client) StarterGui.ShipHud.HudController — wireCannonButtons replaced as written — VERIFIED: Studio djb2 3436891385 equals the reviewed file; in play (below), a press on AimLeftButton dragged to HullGauge and released there: the pressing InputObject's Changed reported End at (1502,120), off the button, and AimYawDeg read 21 / 21 / 21 at release, +1 s and +2 s (it stopped; the limit is 24).
- #2 [MEDIUM] (client) StarterGui.ShipHud.HudController — promptAllowed replaced and refilterAll added to the Sinking branch, as written — VERIFIED: djb2 as above; in play, own-ship prompts Enabled 7 of 8 before, 0 of 8 and ActionButton hidden 0.06 s after Sinking = true, 7 of 8 again after it went back to false.
- #1 [LOW] (core) ServerScriptService.Services.AiShipService.clear — replaced as written — VERIFIED: djb2 3557725570; read back; compiles. Not exercised in play (needs the duel target to leave during the practice ship's settle).
- #2 [LOW] (core) Balance.Ai.EntryTimeoutSeconds = 30 and the approach block — pasted as written. `state.approachStartedAt` exists: a field of AiState (line 53), 0 at spawn (325), set to `now` in startApproach (279) where Approach begins; approach() already had `now` and `ai = Balance.Ai` in scope — VERIFIED: script_read AiShipService 453-466 shows the new condition; the Edit Balance clone reads EntryTimeoutSeconds = 30, deep-frozen. The timeout firing itself was not observed (ISSUES #1).
- #1 [LOW] (integration) HelmService tryHelmExit and onOccupantChanged, SeatStation onOccupantChanged — pasted as written — VERIFIED: djb2 4167994719 and 3797410757; script_read HelmService 155-162 shows the Sinking branch after the weld wait; `handBack` and `handBackNow` are defined above their callers in both files. Not exercised in play (needs a sink with a helmsman, or an ejected occupant).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 — all 5 writes returned the expected djb2/bytes/lines; a full sweep reads 26 LuaSourceContainers at the expected djb2, all --!strict, all compiling; script_read of the changed regions (AiShipService 453-466, HelmService 155-162) and the HudController tail (1418-1431).
- [x] Remote cross-reference (R1) — scratch Foreman mirror gate over the fixed 26-file tree: remote-audit 0 (3 handlers, 3 callers), exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0 dirty: MIRROR GATE PASSED (report in scratch only; the repo's gamemaster/ is untouched).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3) — no handler changed.
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = N/A (no DataStore)
- [x] No magic numbers outside Balance (the new 30 s is Balance.Ai.EntryTimeoutSeconds); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved — no instance created or changed this round; Edit Workspace is Camera/Map/Terrain with no probe attribute left.
- [x] Checks on unparented clones of ReplicatedStorage.Shared (Edit, after the writes): GuideRules check `0 failed` with validate() empty; GuideTrailRules check `0 failed` with validate() empty; M2 checks `0 failed` (Feet>CannonPort2A>BoardPoint 13.02, validate R=0 T=0).
- [x] Local ceilings: GuideView +11 compiles, +12 fails (189 top-level locals); HudController +10 compiles (headroom still +38: the new locals are inside closures).
- [x] Kid-safety greps, each pattern alone over every script, 0 hits each: `Explosion`, `Instance%.new%(%s*["']Fire["']`, `TakeDamage`, `%.Health%s*[%-%+%*/]?=[^=]`, `%.MaxHealth%s*[%-%+%*/]?=[^=]`, `BreakJoints`, `ChangeState%(Enum%.HumanoidStateType%.Dead`.
- [x] Play session (one, ~234 s):
  - Client RenderStepped 31 in 1.02 s. Boot clean: server 0 warnings / 0 errors; client 0 warnings / 0 errors at boot. Ai_1: AiState Patrol, OwnerUserId 0, network owner nil, 0 prompts, 0 Interactable, SailFull #E8483B, 60/60. The player: TutorialStep 1, FightStep 0; guide Chain Tutorial, World:Gangplank, trail Shown, Tilted.
  - Harness (test only): the server set CourseComplete and TutorialComplete, pivoted the ship to (-330,0,-300) and the character to the deck; FightStep went to 3; an ActionButton click seated the player at CannonStarboard2 (AtCannon true, Loaded true, CannonPanel and HullGauge shown).
  - Fix #1 exercised: mouseButtonDown on AimLeftButton, moveTo HullGauge, mouseButtonUp there. A probe on the pressing InputObject logged Begin at the press and End at (1502,120) over HullGauge; AimYawDeg 21 at release, 21 at +1 s, 21 at +2 s. An earlier AimRight drag-off read -21 / -21 / -21. See ISSUES #3 for what this environment can and cannot show.
  - Fix #2 exercised (harness: the server set only the ship's Sinking attribute; HullService's sink path was not run): own-ship prompts Enabled 7 of 8 before, 0 of 8 at 0.06 s after the edge with ActionButton, ReturnButton and the ship finder hidden; after the harness reset Sinking to false, 7 of 8 again and ActionButton back ("Man cannon").
  - Server: 0 warnings and 0 errors through the session; Humanoid 100/100; 0 Explosion and 0 Fire objects.
  - Client: 0 warnings; 3 error lines, all from the MCP mouse tool itself ("[sabuiltin_Assistant ... TestAutomationUtils] VirtualInput::SendMousePosition ... hits CoreGUI"), none from game code.
  - Play stopped; get_studio_state reads Edit.
- [x] get_console_output clean of game-code output (the 3 MCP VirtualInput lines only)

ISSUES:
#1 [LOW]: One approach still ended at the exact duel point, the 90 s respawn's signature
Location: ServerScriptService.Services.AiShipService (approach; respawnAtDuelPoint)
Expected: with Ai.EntryTimeoutSeconds = 30, the hull heads for P after 30 s and arrives by sailing (it anchors within Ai.ArriveStuds of P).   Actual: the session's first approach (it began with the harness at about dgt 20, while I ran the cannon tests) was next read at dgt 137.7 in Duel at ship-local (-70.0, -0.1) with 60/60, exactly the duel point, which is where respawnAtDuelPoint places it; a sailed arrival stops up to 40 studs short (the second approach reached Duel at (-52, 34)). So the 90 s timeout likely fired despite the entry timeout. The second approach, sampled every 5 s after a bare Ai_1:Destroy and the 15 s respawn, went Patrol -> Approach -> Duel in 20 s by sailing, so the entry timeout was not needed and its firing was not observed.
Impact: possibly the same wait (up to 90 s) and the lost hits core #2 describes, in some approaches. Not conclusive from one read.
Fix: roblox-playtester / computer-player — Fight walkthrough step 2 already reads `state=Duel` within 100 s; also read the practice ship's ship-local position at Duel (exactly (-70, 0) means the respawn path). luau-reviewer (core) judges whether the entry-timeout reasoning ("P is always reachable") holds; no code change from me without a new fix item.

#2 [LOW]: The practice ship's approach passed through the player's hull
Location: ServerScriptService.Services.AiShipService (approach side step); collision groups AiShips x Ships (non-colliding by design)
Expected: the side step keeps the AI off the target's centre line (Ai.KeepAwayStuds + Ai.SideStepMarginStuds).   Actual: in the 5 s samples of the second approach the AI's HullRoot read ship-local (24,-51), then (-4, 1), inside our hull footprint, then (-52, 34) at Duel. It crossed our ship on its way to the duel side.
Impact: cosmetic (no collision, no damage); the DeckFollow LocalCharacter ray fix means a standing player is not carried off by it (part A #2). A child sees a ship sail through theirs.
Fix: architect / luau-reviewer (core) — judge against the Approach spec; not in this fix round's list, so unchanged.

#3 [LOW]: Client #1's original failure does not reproduce under the MCP's virtual mouse
Location: StarterGui.ShipHud.HudController.wireCannonButtons
Expected: a release off the button reaches only the pressing InputObject (the reviewer's engine behaviour on touch).   Actual: with user_mouse_input the button's own InputEnded also fired for the release over HullGauge (a probe logged AimLeft.InputEnded at 1.53 s alongside UIS.InputEnded at (1502,120)), so the old code would also have stopped here. The run proves the new path's signal (the pressing InputObject's Changed reports End at the off-button point) and that aiming stops; it cannot prove the old bug on a real touch screen.
Impact: none known; the fix is in and its trigger fires.
Fix: none needed; noted for the reviewer's re-check.

WAITING ON AIDEN:
- None

TOTAL: 26 scripts, 13946 lines (Studio split-line count; 13920 by wc -l); this round changed 5 scripts (+55 lines).
READY FOR REVIEW
