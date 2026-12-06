=== SCRIPTER REPORT ===
Cycle: 9
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-009/luau-scripter-b.md
Architecture: gamemaster/architecture.md (M2 Fight revision, commit 489167c, unchanged since part A)
Mode: E cross-cutting (M2 Fight, Build Order step 3, PART B: the client side)
Task: M2 Fight part B. Built ShipHud.CannonPanel and ShipHud.HullGauge in Edit, then HudController, GuideRules, GuideView, GuideTrailRules, GuideTrail, ShipVisuals and DeckFollow, in the architecture's order.

SCRIPTS CREATED:
- None (part B modified 7 existing scripts; the 26-script tree is complete)

SCRIPTS MODIFIED:
- game.StarterGui.ShipHud.HudController (LocalScript, 898 -> 1403 lines; djb2 4103206372 -> 2033050257; 29213 -> 46528 bytes) [surgical, 21 hash-gated hunks]
  - CANNON (frozen constants) and `_cannon` (state) sit above showToast, with fightRunning().
  - CannonPanel wiring:
    - Buttons and A/D/W/S/F binds (ContextActionService, High priority, sinking) fire `Remotes.Cannon_Command:FireServer(commandIndex)`, an index into Content.CannonCommands.
    - Aim repeats every Ui.AimRepeatSeconds while held (InputBegan/InputEnded for mouse and touch). FIRE and LeaveCannon fire once per press. Space stays the engine's jump.
    - The binds exist only while AtCannon, and CharacterRemoving unbinds them.
  - Gauges: YawMarker, PitchMarker and ReloadFill follow the seated cannon (left is left on screen). The fill uses LoadSeconds after sitting and ReloadSeconds after a shot. It is full only while Loaded.
  - HullGauge follows HullHealth, MaxHealth and WaterLevel.
  - Prompt filters: AfterTutorial, WhenLeaking and InSparringOnly (conditionsAllow inside promptAllowed). considerPrompt watches any flagged prompt. Refilters run on the TutorialComplete, leaking and in-sparring edges.
  - The {fightsteps} token and the FightStepDone pulse. A FightStepDone toast never overwrites a fresh one.
  - TutorialPanel shows fight rows (Icon, Hint, n/5; hidden ToastSeconds after FightComplete).
  - GateArrow shows while CourseComplete is not true, or while the fight runs and the ship is outside SparringWaters.
  - ActionButton and ReturnButton hide at a cannon. ReturnButton also hides while the ship is Sinking. refreshMarker hides the finder while the ship is Sinking.
  - GuideDeps gains `getActionPrompt` (with its field in the type).
- game.ReplicatedStorage.Shared.GuideRules (ModuleScript, 553 -> 774 lines; djb2 2602603599 -> 2985113534; 19577 -> 27556 bytes) [surgical, 11 hunks]
  - Snapshot gains the fight fields. FLOWS gains Spar, Cannon and Fire. REQUIRED_GUIDE_KEYS gains FightEnabled, AimYawToleranceDeg and AimPitchToleranceDeg.
  - resolve's fight branch, `if s.complete then return resolveFight(s) end`:
    - rule 6 is resolveAtCannon;
    - actionOnTarget gates the ActionButton cue;
    - the target is World:cannonTarget.
  - commandCue falls back to CannonCommands.
  - New aimCoach and cannonSide.
  - validate adds the FightSteps flow check, a Command and CannonCommand on one row, and the CannonCommand index/Button check.
- game.StarterGui.ShipHud.GuideView (ModuleScript, 1548 -> 1785 lines; djb2 376303810 -> 4214399705; 50357 -> 59496 bytes) [surgical, 21 hunks]
  - Exactly two new top-level locals, `FIGHT` (frozen constants) and `_fight` (state and helpers), for 189 in all.
  - Fight snapshot:
    - inSparring, sinking and atCannon;
    - the nearest AiShip;
    - cannonTarget through GuideRules.cannonSide from a flat offset (the duel side while Duel targets you);
    - actionOnTarget through deps.getActionPrompt;
    - loaded, wrongCannon, and aimHint through lazily loaded CannonMath (pcall require, warn once, false on a miss).
  - SparringBuoy is the gate target (the lane exit while z > LaneExitZ), and the aft cannons are ship targets at their seat centres.
  - KeyCap reads CannonCommands. GuideChain is "Fight" or "Tutorial", and GuideStep = FightStep in the fight.
- game.ReplicatedStorage.Shared.GuideTrailRules (ModuleScript, 887 -> 959 lines; djb2 3144010475 -> 590110417; 30054 -> 33422 bytes) [surgical, 3 hash-gated writes: 3144010475 -> 1855197656 (spec, 8 hunks) -> 2978390011 (deck-edge fix, 7 hunks) -> 590110417 (comment, 1 hunk)]
  - As specified:
    - the cannon stand point at CannonStandStuds from the seat toward midships;
    - KEY_TYPES and POSITIVE_KEYS gain CannonStandStuds;
    - inboardAwayFrom, so a cannon's Z-travel detour always takes the inboard side.
  - Deck-edge fix, which enforces the spec's "No via ever leaves the deck" (ISSUES #2):
    - detour gains `deckEdge` (passed only for a cannon);
    - an X-travel cannon detour keeps the ordinary side and its other-side fallback;
    - a side whose vias leave the deck does not count as clear;
    - a via past the deck edge is never inserted.
- game.StarterGui.ShipHud.GuideTrail (ModuleScript, 1658 -> 1671 lines; djb2 952763621 -> 2405616272; 56326 -> 56860 bytes) [surgical, 4 hunks]
  - SnapshotView gains `fight`, and the tilt is never eligible in the fight chain. TiltSteps {1,2} is unchanged.
  - ensureShape skips an ObstacleNames part the ship lacks. A part that is present but unreadable, or outside the hull, still leaves the shape incomplete.
- game.StarterPlayer.StarterPlayerScripts.ShipVisuals (LocalScript, 310 -> 610 lines; djb2 197502950 -> 3211889445; 11089 -> 22509 bytes) [surgical, 9 hunks]
  - Bubbles at HullRoot.BubblesAttachment while Sinking, and a LocalTransparencyModifier fade over the last Ui.SinkFadeSeconds of Sink.Seconds.
  - The practice ship (OwnerUserId 0) gets a PracticeGui BillboardGui on MastFlag:
    - fromOffset(160,44), StudsOffset (0,6,0), MaxDistance 400, AlwaysOnTop false, LightInfluence 0;
    - "Practice Ship" label, MinTextSize 14;
    - ceil(MaxHealth/Damage) plank pips, with ceil(HullHealth/Damage) lit;
    - confetti once when it sinks, and no late confetti for a ship streamed in mid-settle.
  - Puff, splash and chips come from each ball's first position and its Impact attribute. They use pooled Terrain attachments and no remote.
  - The SparringBuoy lamp is amber for FightStep 1-2.
  - Everything is soft and cartoon: no fire, flash, smoke column or blast look.
- game.StarterPlayer.StarterPlayerScripts.DeckFollow (LocalScript, 291 -> 300 lines; djb2 1453872251 -> 379552847; 11802 -> 12389 bytes) [surgical, 3 hunks]
  - The spec's change: the lock clears on a Sinking ship.
  - Implementation detail of that "lock clears on a Sinking ship" item, and the fix for part A ISSUES #2: `rayParams.CollisionGroup = LOCAL_CHARACTER_COLLISION_GROUP` ("LocalCharacter").
    - The down-ray now finds only decks this character can stand on.
    - It never locks onto a practice ship's deck (AiShips) sweeping through your hull, or onto a settling hull (SinkingShips).
- Unchanged in part B, djb2 read in Studio:
  - Shared: CannonMath 3783585277, Config.Balance 951464604, Config.Content 1835774481, ShipMath 1792200756, VoxelParts 3777051255.
  - ServerScriptService: Main 2715002520, AiShipService 2183183207, BoardingService 2835931115, CannonService 1701242066, CourseService 923457331, HelmService 1578973336, HullService 3033376296, ProjectileService 1927583660, RateLimiter 2139290368, SeatStation 615391593, ShipController 1283141074, ShipRegistry 3677139778, TutorialService 164186520.
  - StarterGui.ShipHud.UIAnimations 3772548571.

REMOTES:
- Cannon_Command (RemoteEvent, client->server, payload: commandIndex: number, a row index into Content.CannonCommands) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.CannonService. It is new in M2. Part B ships the caller, so R1 is cleared.
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number into Content.HelmCommands) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.HelmService (unchanged).
- Ship_ReturnRequest (RemoteEvent, client->server, payload: none) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.BoardingService (unchanged).
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: any?) fired by the server services, handled by StarterGui.ShipHud.HudController (unchanged).

INTERFACE CONTRACT:
- Attributes (the client only reads them; each has one server writer):
  - Player AtCannon (boolean): CannonService / SeatStation. Read by HudController and GuideView.
  - Player TutorialComplete (boolean): TutorialService. Read by HudController and GuideView.
  - Player FightStep (number, 1..5): TutorialService. Read by HudController, GuideView and ShipVisuals.
  - Player FightComplete (boolean): TutorialService. Read by HudController and GuideView.
  - Ship HullHealth and MaxHealth (number), WaterLevel (number, 0..1 in 0.01 steps) and Sinking (boolean): HullService. Read by HudController, GuideView (Sinking), ShipVisuals and DeckFollow (Sinking).
  - Cannon Model Loaded (boolean), AimYawDeg and AimPitchDeg (number): CannonService. Read by HudController and GuideView.
  - AI ship AiState (string) and DuelTargetUserId (number): AiShipService. Read by GuideView.
  - Ball Impact ("Water", "Hull" or "World"): ProjectileService. Read by ShipVisuals.
  - Prompt AfterTutorial, WhenLeaking, InSparringOnly and OwnerOnly (boolean): the Sloop template. Read by HudController.
  - GuideLayer GuideChain ("Fight" or "Tutorial"; removed when Off): GuideView. Read by the playtester and computer-player.
- Config keys read (all set in part A):
  - Balance.Ui: AimRepeatSeconds = 0.15, SinkBubbleRate = 30, SinkFadeSeconds = 2, PuffCount = 8, SplashCount = 20, ChipCount = 12, ConfettiCount = 40, EffectSeconds = 1, EffectSpeed = 10, ToastSeconds = 3.
  - Balance.Guide: FightEnabled = true, AimYawToleranceDeg = 8, AimPitchToleranceDeg = 2.
  - Balance.Guide.Trail: CannonStandStuds = 4, MaxVertices = 14, ObstaclePadStuds = 2.
  - Balance.Cannon: YawLimitDeg = 24, PitchMinDeg = -5, PitchMaxDeg = 12, LoadSeconds = 1, ReloadSeconds = 3, Damage = 20, BallSpeed = 160, BallGravity = 60, AimLiftStuds = 2.
  - Balance.Sparring: Center = (-360,0,-360), RadiusStuds = 150.
  - Balance.Sink.Seconds = 8.
- Authority:
  - The client sends only a CannonCommands index, and fireCannonCommand does nothing unless AtCannon. The server re-checks everything (rate limit, seat, loaded, zone).
  - The server owns aim, fire, balls, hits, health, water, sinking, the fight steps and all motion. The prompt filters are cosmetic, and every server handler refuses on its own.
  - Nothing on the client writes Humanoid Health or MaxHealth. There is no Explosion or Fire object.

INSTANCES CREATED:
- StarterGui.ShipHud.CannonPanel (Frame): Pos (0,0), Size (1,1), BackgroundTransparency 1, Visible false, Active false, ClipsDescendants false. It has 45 descendants, and its buttons are cloned from HelmPanel.SailColumn.SailUpButton's style: #6B3F22, TextSizeLimit 14-40, MinTouchSize 44x44, UICorner 12, UIStroke 2 #5A3A22. Inside it:
  - PitchColumn (Frame): Pos (0.72,0.20), Size (0.11,0.42).
    - AimUpButton "▲": (1,0.36) at (0,0).
    - PitchGauge (Frame, #3A3F45, UICorner 8): (1,0.20) at (0,0.40). It holds PitchMarker (Frame, AnchorPoint 0.5, #FFD27A).
    - AimDownButton "▼": (1,0.36) at (0,0.64).
  - AimRow (Frame): Pos (0.27,0.78), Size (0.46,0.18).
    - YawGauge: (1,0.25) at (0,0). It holds YawMarker.
    - AimLeftButton "◀": (0.45,0.70) at (0,0.30).
    - AimRightButton "▶": (0.45,0.70) at (0.55,0.30).
  - FireButton: Text "", Pos (0.86,0.27), Size (0.12,0.14). The unused TextSizeLimit was removed.
    - ReloadFill (Frame, #A8743F): AnchorPoint (0,1), Pos (0,1), Size (1,0), ZIndex 1, its own UICorner 12.
    - FireLabel (TextLabel "FIRE"): Size (1,1), BackgroundTransparency 1, ZIndex 2, TextScaled, TextSizeLimit MinTextSize 14.
  - LeaveCannonButton "⤵": Pos (0.86,0.44), Size (0.12,0.12).
- StarterGui.ShipHud.HullGauge (Frame): Pos (0.84,0.125), Size (0.14,0.06), Visible false, Active false, BackgroundTransparency 1. It has 10 descendants:
  - HullBar (1,0.45) at (0,0), holding HullFill #A8743F.
  - WaterBar (1,0.45) at (0,0.55), holding WaterFill #2E6FB5.
  - Each bar is #3A3F45 with UICorner 4 and UIStroke 1 #23262A. There are no icon cells, no red and no flashing.
- Runtime only (client, never saved; the architecture puts them outside the part budget):
  - PracticeGui on the practice ship's MastFlag;
  - Bubbles emitters under each ship's BubblesAttachment;
  - the Confetti emitter on the practice MastFlag;
  - the Terrain attachments FxPuff, FxSplash and FxChips with their emitters.

ASSETS USED:
- None. The ParticleEmitters use the engine default texture, and there is no rbxassetid in any script (script_grep 0).

SCHEMA MODULE: N/A (M2 is session-only; no DataStore, script_grep "DataStore" 0)

FIXES APPLIED: (part A's ISSUES, closed by part B)
- #1 [HIGH] R1: Cannon_Command had no client caller. HudController.fireCannonCommand now fires it from the CannonPanel buttons and binds.
  - VERIFIED: script_grep shows `Remotes.Cannon_Command:FireServer(commandIndex)` at HudController line 567. The scratch mirror gate's remote-audit reads handlers 3, callers 3, 0 findings.
  - In play, a FireButton click spawned a Cannonball (FromShipId Ship_45671162) on the server.
- #2 [MEDIUM] DeckFollow could lock onto the practice ship's deck. The down-ray now runs in the LocalCharacter collision group, and the lock clears on Sinking.
  - VERIFIED statically: Studio hash 379552847 matches the reviewed file, and the new text is present.
  - Not exercised in play: that needs an AI hull sweeping through yours (ISSUES #3).
- #4 [LOW] The interim GuideView warnings for the missing cannon buttons are gone.
  - VERIFIED: the client LogService read 0 warnings in sessions 1 and 2, against 6 in part A. Session 3's client log was not read. The only client error lines were the MCP mouse tool's own 2 lines in session 2 (see VERIFICATION).

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write was hash-gated:
    - the old djb2 was checked first;
    - every hunk had to be present and unique (plain string.find);
    - the result's djb2 and byte count had to match the local reviewed file;
    - loadstring had to compile before `Source =`.
  - Each write read back djb2, bytes and lines, and all 7 matched. One gated write refused on my own mistyped byte count and wrote nothing; the retry with the generated value passed.
  - A full sweep reads 26 LuaSourceContainers, all at the expected djb2, all `--!strict`, all compiling.
  - The tails of HudController (1390-1403) and GuideView (1775-1785) were read with script_read.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  - Scratch Foreman mirror gate over the final 26-file tree: remote-audit 0 (3 handlers, 3 callers), exploit-lint 0, content-lint 0, schema-guard skipped, selene 0 (exit 0), stylua 0 dirty. MIRROR GATE PASSED.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (script_grep 0; nothing is sold)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - Part B adds no server handler. CannonService's handler, from part A, is unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - script_grep "loadstring" finds 0 in game code (the compile checks run only in execute_luau).
  - The named file constants are presentation or structure, not tunables:
    - CANNON.MarkerTravel 0.9 and UnloadedMaxFill 0.95;
    - ShipVisuals' art hexes and the PracticeGui sizes from the UI Brief;
    - GuideTrailRules' DECK_EDGE_BAND_STUDS 2 (the spec's "s × (deckHalfX + 2)").
- [x] Instances proved with search_game_tree / inspect_instance
  - Proved with execute_luau checks on the UI tree, 0 failed:
    - all 16 frames and buttons are at the brief's Scale Position and Size, with 0 offsets;
    - ClipsDescendants is false on every element and on every ancestor of the 14 GuideButtons targets;
    - the glyphs, FireLabel ZIndex 2 over ReloadFill 1 with MinTextSize 14, and the ReloadFill anchor;
    - every cannon, marker and fill name is unique under ShipHud;
    - every CannonCommands Button and GuideButtons Id resolves to a GuiButton;
    - there is 0 TextBox in StarterGui.
  - Touch sizes at 844x390: AimUp and AimDown 93x59, AimLeft and AimRight 175x49, FireButton 101x55, LeaveCannonButton 101x47. Every one is at least 46.8 px (0.12 of the height).
- [x] Edit checks on unparented clones of ReplicatedStorage.Shared:
  - the GuideRules check: `0 failed`, and GuideRules.validate() is empty;
  - the GuideTrailRules check: `0 failed`, and GuideTrailRules.validate() is empty;
  - the M2 checks (Fight walkthrough chunk, run after the final GuideTrailRules): `0 failed`, with route Feet>CannonPort2A>BoardPoint 13.02 and validate R=0 T=0.
- [x] Local-count compiles (the extra locals are inserted after line 1):
  - GuideView +11 compiles and +12 fails ("Out of local registers"), so GuideView holds exactly 189.
  - HudController +10 compiles. It has headroom to +38.
- [x] Kid-safety greps (script_grep, each pattern alone), 0 hits each:
  - `Explosion`
  - `Instance%.new%(%s*["']Fire["']`
  - `TakeDamage`
  - `%.Health%s*[%-%+%*/]?=[^=]`
  - `%.MaxHealth%s*[%-%+%*/]?=[^=]`
  - `BreakJoints`
  - `ChangeState%(Enum%.HumanoidStateType%.Dead`
  - Also 0 each for TextBox, ProcessReceipt, DataStore, rbxassetid, TODO and deprecated `spawn(`. The `wait(` hits are all event `:Wait()` calls.
- [x] Cannon trail sweep (the playtester's sweep, run in advance on a clone):
  - Setup: every whole-stud deck foot × {HelmPedestal, Capstan, BoardPoint, JumpPort, JumpStarboard, the two aft stand points} over the four cannon boxes, 8358 routes.
  - Results: 0 vias with |x| > 10, 0 routes over MaxVertices (max 10 of 14), 0 errors.
  - Pad crossings remain because the capstan and fore-cannon pads overlap (ISSUES #1).
- [x] Play session 1 (boot and M1 regression):
  - Client RenderStepped counted first: 24 in 1.05 s.
  - Boot is clean: server and client LogService both 0 warnings and 0 errors.
  - Ai_1: AiState Patrol, OwnerUserId 0, network owner nil, 0 prompts, 0 Interactable, SailFull #E8483B, 60/60.
  - The player (not finished) has TutorialStep 1 and FightStep 0.
  - All four CannonPrompts and the BailPrompt are Enabled false on the client. HelmPrompt and both ClimbPrompts are Enabled true, so M1 is unchanged.
  - The guide reads Chain Tutorial, cue World:Gangplank, trail Shown, route Feet>Gangplank, 34 studs, 7 chevrons drawn.
- [x] Play session 2 (tilt timing and the cannon harness):
  - Tilt: the trail showed at DistributedGameTime 0.63. GuideTrailTilt was "Tilted" at 1.71, 1.08 s after the character (from 15 deg). That is within 3 s.
  - Test harness only: the server set CourseComplete and TutorialComplete, which made FightStep 1. The ship was pivoted to (-330,0,-300) and the character to the deck. FightStep then went to 3 by itself, and Ai_1 went to Approach.
  - At step 3 the guide read Chain Fight, Step 3, flow Cannon, cue Button:ActionButton ("Man cannon"). TutorialPanel read "Man a cannon 3/5". The GateArrow was hidden in the zone.
  - A user_mouse_input click on ActionButton seated the player at CannonPort2.CannonSeat. The result:
    - AtCannon true, FightStep 4, Loaded true;
    - CannonPanel visible; HelmPanel, ActionButton and ReturnButton hidden; HullGauge visible at 1.00 and 0.00;
    - ReloadFill 1.000, and 5 ContextActionService binds;
    - guide cue Button:AimRightButton with KeyCap D, and TutorialPanel "Aim and fire 4/5".
  - A user_mouse_input click on CannonPanel.FireButton reached the server: a Cannonball appeared in Workspace.Projectiles with FromShipId Ship_45671162 at the muzzle. Then:
    - Loaded went false and then true again;
    - the client made FxPuff and FxSplash (a water hit);
    - 0 Explosion and 0 Fire objects in Workspace;
    - the Humanoid read 100/100.
  - Holding AimRightButton 0.7 s set AimYawDeg -18, and it stayed -18 0.6 s after release. YawMarker moved to x 0.837, and the cue became AimLeftButton with KeyCap A.
  - A LeaveCannonButton click gave AtCannon false and SeatPart nil. CannonPanel and HullGauge hid, the binds went to 0, ActionButton returned, and the cue went back to ActionButton.
  - Server logs: 0 warnings, 0 errors.
  - The client showed 0 warnings and 2 error lines, both from the MCP tool itself: "[sabuiltin_Assistant ... TestAutomationUtils] VirtualInput::SendMousePosition ... hits CoreGUI". No game script wrote them.
- [x] Play session 3 (visuals):
  - Ai_1's MastFlag.PracticeGui: size {0,160},{0,44}, offset (0,6,0), MaxDistance 400, AlwaysOnTop false, "Practice Ship", 3 of 3 pips lit.
  - Bubbles exist on both ships, disabled while afloat.
  - At FightStep 1 the SparringBuoy lamp read #FFB43B (amber), and the guide read Chain Fight, flow Spar, TutorialPanel "Sail to the practice buoy 1/5".
- [x] Play stopped after every session; get_studio_state reads Edit.
  - Edit is back to Workspace Camera/Map/Terrain (159 BaseParts excluding Terrain), ServerStorage ShipTemplates/M2TemplateBackup/ProjectileParts, and 4 Remotes.
  - No probe attribute or FX attachment is left in Edit.
- [x] get_console_output clean of game-code output (2 lines, both from the MCP tool)
  - The only lines are the 2 MCP VirtualInput lines above, from the mouse tool's own moves. They do not come from game code, and there is nothing to fix in the place.

ISSUES:
#1 [MEDIUM]: The playtester's "no segment through a padded cannon box" cannot hold for routes from the bow
Location: ReplicatedStorage.Shared.GuideTrailRules.shipRoute; architecture M2 checks, playtester sweep note; World Layout (Capstan x ±2, z -14..-10; fore cannons x ±(4.5..9.5), z -10..-8; measured in the Sloop template, and they match)
Expected: 0 segments through a padded cannon box.
Actual: 1900 of 8358 sweep routes touch a pad.
- Cause: the capstan and the fore cannons are 2.5 studs apart, and each has a 2-stud pad. The padded boxes overlap by 1.5 studs, and at z -12..-8 their union covers the whole deck width. Any route from forward of the capstan to aft must cross a pad, and CapstanB (±4, -8) itself sits inside a fore cannon's pad.
- Where the 1900 come from: 1803 start forward of z -12, 53 start in the capstan and cannon band, and 44 start elsewhere. The 44 include Feet>RampFoot legs that graze an aft cannon's pad, because the cycle-7 rule drops a via within ViaReachStuds of the feet. I did not break the 44 down further.
- Through the cannon itself (unpadded): 2 routes. From feet (±2,-11), squeezed between the capstan and a fore cannon, to a jump point, the CapstanA>GapInner leg clips the cannon's corner for 0.05 of a segment.
- 0 vias leave the deck and 0 routes exceed MaxVertices.
Impact: the trail's chevron wings pass within the 2-stud clearance of a fore cannon on bow routes. In 2 corner cases they clip a cannon corner by a fraction of a stud. It is cosmetic, and the route still reaches its target. The playtester's sweep, as written, will report it.
Fix: architect. Restate the sweep criterion as "no segment through the cannon part itself; no via off the deck". Or give the cannons a smaller pad (a per-obstacle pad row), or move the capstan or the fore cannons 1.5 studs apart. The 2 corner clips can then be closed with one more deck-edge detour pass on a segment that crosses the part itself.

#2 [LOW]: Spec contradiction resolved in GuideTrailRules (X-travel cannon detours)
Location: ReplicatedStorage.Shared.GuideTrailRules.detour / inboardAwayFrom; architecture "GuideTrailRules M2 (cycle 9)" and the Balance row for ObstacleNames
Expected (spec text): "A detour along X keeps the ordinary rule … The other-side fallback is off … No via ever leaves the deck."
Actual: the literal rule broke the spec's own invariant.
- For an X-travel detour toward the rail, the ordinary far corner sits at x = ±11.5, off the deck. The sweep found 183 routes with such a via.
- It also sent some routes back through the cannon. For example, (0,10) to CannonPort2 went Feet>CannonPort2A>CannonPort2B(-11.5,12)>CannonPort2.
- What changed, following the reading most consistent with the invariant, the playtester's |x| ≤ 10 sweep and the Balance row ("its detour always takes the inboard side"):
  - For a cannon only (`deckEdge` passed), an X-travel detour keeps the ordinary side and its other-side fallback.
  - A side with an off-deck via does not count as clear.
  - An off-deck corner is never inserted.
- Z-travel detours are unchanged: always inboard, with no fallback.
- The M1 rows, the swim rows and the pinned M2 row (Feet>CannonPort2A>BoardPoint 13.0) are unchanged, because the change is gated on deckEdge, which only cannons pass.
- Sweep after the change: 0 off-deck vias, and 2 routes through a cannon part (ISSUES #1).
Impact: none bad. Routes near the aft cannons are now shorter and stay on deck.
Fix: architect. Confirm the reading and amend the GuideTrailRules M2 bullets ("the other-side fallback is off" applies to Z-travel only).

#3 [LOW]: Two runtime paths are not exercised by part B's sessions
Location: StarterPlayer.StarterPlayerScripts.DeckFollow (Sinking clear, LocalCharacter ray) and ShipVisuals (sink bubbles, fade, confetti, chips)
Expected: seen in play.   Actual: they need a sinking ship or an AI hull sweeping through yours. Neither happened in these short sessions. Part A's session proved the server side of sinking.
Impact: unknown until the Fight walkthrough runs. The code compiles, and Selene and StyLua are clean.
Fix: computer-player and roblox-playtester. The Fight walkthrough steps 4-7 cover sinking and the confetti capture. Watch for the character dropping clear of a Sinking hull, and for no lock onto Ai_1's deck.

#4 [LOW]: CannonPanel and HullGauge carry programmer styling
Location: StarterGui.ShipHud.CannonPanel, StarterGui.ShipHud.HullGauge
Expected: styled like HelmPanel by ui-designer (UI Brief).
Actual: the buttons are cloned from HelmPanel's style (GothamSSm Bold, #6B3F22, UICorner 12, UIStroke). Three choices are mine, all within the brief's palette and all open to the ui-designer's change: ReloadFill #A8743F, the markers #FFD27A, and the bars with UICorner 4 and UIStroke 1.
Impact: none on function. The ui-designer checks them at 1651x1153 and 844x390 (the Build Order's step for ui-designer).
Fix: ui-designer, visual properties only. The script-owned Visible, Position and Size stay as they are. FireLabel's "FIRE" is static Edit text.

WAITING ON AIDEN:
- None

TOTAL: 26 scripts, 13891 lines (Studio split-line count; 13865 by wc -l). Part B changed 7 scripts, now 7502 lines.
READY FOR REVIEW
