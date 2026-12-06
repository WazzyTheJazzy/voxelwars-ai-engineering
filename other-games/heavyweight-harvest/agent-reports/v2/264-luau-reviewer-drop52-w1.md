=== REVIEW REPORT ===
Cycle: giant-pumpkin v2, Drop 5.2 "the player's feel", release R-A, the W1 review (lit lens; GM decision 94). Live is v867 (Drop 5.1), whose scripts equal the committed mirror at a33f84a.
Studio: 243a5d40-e977-4672-8c47-bb1fe08dd8d9 (place "Heavyweight Harvest", placeId 94361761899405)
Report path: T-Interactive/games/giant-pumpkin/reports/v2/264-luau-reviewer-drop52-w1.md
Architecture: T-Interactive/games/giant-pumpkin/reports/v2/260-roblox-architect-drop52-feel.md (sections 3.1-3.4, 4.1, 4.2, 5, 6.4) and GM decision 94 in architecture-v2-drop5.md (ruling 1)
Task: W1a (Balance and Content: the DROP52 switch, B1's lit Prop rows, eight attribute names), W1b (SeasonService and GrowerBeds: F1's FaceFit branch) and W1c (PropLife: B1's walk, hop and sit), all installed in Studio, reviewed against release mirror a33f84a under the lit lens, plus ruling 1's look-ahead for W2.
Scope: MEDIUM — 2 scripts read in full (1,462 lines: PropLife 769, GrowerBeds 693) and 3 read as their complete diff against a33f84a plus the regions named below; 16 integration points checked (listed under Cross-system); out of scope: the 66 unchanged scripts (byte-identical to a33f84a, hashed in Studio) and the unions as world work (report 263; I checked only what the code reads from them).
Completeness: every in-scope script read to its last line, counts matched: PropLife 769 and GrowerBeds 693 split lines, equal to Studio's counts. Balance (1,232), Content (3,405) and SeasonService (1,592) were read as the complete diff (diff -u against a33f84a) plus Balance's header, switch (60-78), Fair rows (936-950) and Prop block (1170-1232), Content's header and whole Attributes block (1605-1954), and SeasonService's header (1-60), constants and NAME (108-170), lanternFace, faceAt, paint, buildPrize and renderPrize (560-780) and resolveRuntime and init (1505-1592). Every other line of those three is byte-identical to a33f84a. All five Studio sources equal the disk files under scripts-d52/src (bytes and djb2, read twice in Edit): Balance 61,475 / 3935371881, Content 127,950 / 4021546426, SeasonService 53,762 / 4035816530, GrowerBeds 26,036 / 153480837, PropLife 29,125 / 2940414349. The other 66 scripts equal a33f84a's manifest: 71 scripts, none extra, none missing.
Play session: none started by me. One ran during the review: world-builder 263's "after" session, about 18:05:41-18:07:40 UTC per its report. I read Edit only, before and after it, and re-hashed the five scripts after it (unchanged). Two script_grep calls made while it ran answered from another datamodel; I replaced them with greps of the hash-verified tree. Studio at the end: Edit, not running, DevPlayLock nil, no Dev* attribute anywhere.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Received as "clean". Both scripters ran mirror-gate on a scratch copy of a33f84a with their files swapped in: 0 findings in remote-audit, exploit-lint, content-lint, schema-guard (v4 hash caffd607e8eae291), selene and stylua. There is nothing to judge. Nothing in this change set should trip the GM's real run: no remote, handler, DataStore call, product or asset id, or schema change.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: Prop.SitReachStuds has no reader; its row and two comments still describe the retired 2-stud reach
Location: ReplicatedStorage.Shared.Config.Balance:1189-1192 and 1204-1205   (mirror: ReplicatedStorage/Shared/Config/Balance.luau:1189)
Expected: removed (260 section 6.4: "SitReachStuds removed (PropLife was its only reader)")   Actual: kept at 2 (261 #1, 262 #4). script_grep "SitReachStuds" finds Balance only. The comment at 1204-1205 says the row "stays while the shipped PropLife reads it", which stopped being true at W1c.
Impact: none at runtime; a dead tunable that reads as live config.
Fix: luau-scripter (W2's Balance chunk) — once script_grep "SitReachStuds" still finds Balance only, apply the two hunks below. After that, an undo of B1 needs the row back first: w1c-sit-undo.luau refuses without `SitReachStuds = ` in Balance (the 5.1 PropLife reads it), so W2's Balance undo must restore hunk 1 before w1c's undo runs.
Current code (hunk 1, lines 1189-1192):
```lua
		-- sitting (PropLife, A10): seated within SitReachStuds of the mark, the root held
		-- SitRootLiftStuds over it; a move stands up only after SitGraceSeconds; a walk that does
		-- not arrive within SitWalkSeconds gives up
		SitReachStuds = 2,
```
Replacement code (hunk 1, paste as-is):
```lua
		-- sitting (PropLife, A10; Drop 5.2 B1): the root held SitRootLiftStuds over the mark
		-- while it sits; a move stands up only after SitGraceSeconds; a walk to the seat's front
		-- that does not arrive within SitWalkSeconds gives up
```
Current code (hunk 2, lines 1204-1205):
```lua
		-- ground under its approach is walked onto (the Orchard's blankets). SitReachStuds (above)
		-- stays while the shipped PropLife reads it, and retires once B1's PropLife is in.
```
Replacement code (hunk 2, paste as-is):
```lua
		-- ground under its approach is walked onto (the Orchard's blankets).
```
Each find string occurs once in the current bytes. Applied to today's Balance (61,475 B, djb2 3935371881), the two hunks give 61,358 B, djb2 2141185681, 1,230 split lines, with no "SitReachStuds" left. Inside W2's chunk the GM predicts the combined result.

#2 [LOW]: stepWalk's comment credits WalkToPoint with catching click-to-move, but the move vector catches it
Location: StarterPlayer.StarterPlayerScripts.Client.PropLife:484-486   (mirror: StarterPlayer/StarterPlayerScripts/Client/PropLife.luau:484)
Expected: the comment says what each check catches   Actual: the comment reads "another walk (the humanoid's WalkToPoint off the aim: a click-to-move)". In the PlayerModule this place loads (Studio install version-7aaa6838d36c4448, PlayerModule.module), click-to-move and tap-to-move never call Humanoid:MoveTo. ClickToMove:OnRenderStepped sets the controller's moveVector to the pather's NextActionMoveDirection (ClickToMoveController.lua 1098), and ControlModule:GetMoveVector returns the active controller's moveVector (ControlModule.lua 175-180; BaseCharacterController.lua 45-47). So moveInput() is what lets the seat go. WalkToPoint catches another script's MoveTo: Season.walkWithin (Season:304) and ActionBubble's slot-tap walk (ActionBubble:1049). The code itself is right.
Impact: none at runtime. Whoever edits the walk next (A1 in W3) could read moveInput() as redundant and drop the real click-to-move cancel.
Fix: luau-scripter — fold this comment-only hunk into A1's PropLife hunk (W3), or apply it alone.
Current code:
```lua
-- Drop 5.2 (B1): every frame of the walk. A move input or another walk (the humanoid's
-- WalkToPoint off the aim: a click-to-move) lets the seat go; a jump or Prop.SitWalkSeconds
-- without arriving stops it; the arrival, or a stall near the mark, starts the hop.
```
Replacement code (paste as-is):
```lua
-- Drop 5.2 (B1): every frame of the walk. A move input (the keys, a stick, or the PlayerModule's
-- click- or tap-to-move, which steers through the same move vector) or another script's walk
-- (the humanoid's WalkToPoint off the aim: Season's walk to the bed, a tapped slot's walk) lets
-- the seat go; a jump or Prop.SitWalkSeconds without arriving stops it; the arrival, or a stall
-- near the mark, starts the hop.
```
The find string occurs once. Applied alone to today's PropLife (29,125 B, djb2 2940414349), it gives 29,279 B, djb2 3064387208, 771 split lines.

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Services.MonetizationService:385, byte-identical to a33f84a. W1 touches no purchase code. The only purchase-finished connection is the server's PromptGamePassPurchaseFinished (MonetizationService:386), unchanged.
- ProcessReceipt count: 1 at ServerScriptService.Services.MonetizationService:385
- PolicyService: not applicable, no paid random items or paid trading (MonetizationService:13 says no Robux path touches randomness), and W1 adds none.
- Free text between players: no TextBox anywhere in the place (an Edit scan of every descendant found 0). W1 adds no GUI. NPC lines stay fixed Content lines shown through TextChatService:DisplayBubble (FairLife), unchanged.
- Client-supplied amount/reward/position/outcome: none. W1 adds no remote, handler, FireServer or InvokeServer: Studio holds 15 RemoteEvents and 0 RemoteFunctions, as in a33f84a. PropLife is client presentation and fires nothing. The growers' giants are client-local. SeasonService's change sits inside buildPrize, fed by the profile's face index, which the unchanged Season_Face handler validates.

VERIFIED CORRECT:
- Security: no handler was added or changed. SeasonService's Season_Tend and Season_Face connections (1586-1587) and their handlers are byte-identical to a33f84a. B1 moves only the local character, which the client owns, so it decides nothing the server trusts. F1's Prize models are server-built from ServerStorage templates and the giants are client-local. There is no loadstring and no permission flag. Nothing sensitive was added to a ReplicatedStorage module: Content gains attribute names, Balance gains numbers and the switch.
- Switch (M0): Balance:74-76 reads `local DROP52_ENABLED = false` and `local DROP52_OPEN = DROP52_ENABLED or (RunService:IsStudio() and script:GetAttribute("DevD52Dark") ~= true)`.
  - It is DROP51's shape (64-66), evaluated once at module load on every VM. A live server short-circuits before the attribute read.
  - Fair.Drop52Enabled and Fair.Drop52Open sit at 946-947.
  - No other script reads Drop52Open, Drop52Enabled or DROP52: script_grep finds Balance only.
  - The Balance ModuleScript carries no attribute now.
  - The release write's find string `local DROP52_ENABLED = false` occurs exactly once (plain, case-sensitive find). `DROP52_ENABLED = false` also occurs once, and all 5 `DROP52_ENABLED` hits are the switch's own lines. On today's Balance the write would give 61,474 B, djb2 3953571646; W2 changes Balance, so R-B recomputes it.
  - Content.Attributes gains exactly the eight names, each value equal to its key. There is no duplicate key and no new duplicate value; the block's two duplicate values, "Coins" and "Heaviest", are older than 5.2.
- F1: SeasonService.buildPrize:665-688 and GrowerBeds.build:255-277 match 260 section 4.1's hunk line for line.
  - Old unions: a union without FaceFit (d4-31's, or after world/d52-01's undo) ends in exactly a33f84a's state: worn at plain.CFrame, the plain face destroyed, worn named Face and parented, and in GrowerBeds giant.face = worn. The only added work is one GetAttribute that returns nil.
  - Surface unions: the branch sets `worn.CFrame = model:GetPivot() * lantern.CFrame`. On the server the clone is unscaled at the template's pivot (Templates.Pumpkin: pivot and WorldPivot identity, PrimaryPart nil, scale 1, read in Edit). On the client it is pivoted to the bed and still unscaled. The union is parented before ScaleTo and PivotTo (server 689-690) and before setScale (client), so it scales and moves with the model.
  - FaceFill: the plain face becomes FaceFill, painted the row's prizePalette.body in SmoothPlastic, the same colour source each side's Body uses (server 658-659; client 242 and 262).
  - Server and client agree: every world/d52-01 union's box is 4.04 x 2.54 x 1.54 at (0, 2.75, -2.75), the plain face's own centre (read in Edit, all 12), so both sides place a lantern identically.
  - Fallback: lanternFace and lanternPiece return nil for a missing or non-BasePart union; faceAt and faceFor then return FACE_JACK, and the plain face is painted Neon as before. A FaceFit that is not exactly "Surface" takes the old swap.
  - No leak, no double FaceFill: renderPrize removes and rebuilds the whole model on a bed or face change (722-731) and only rescales otherwise. GrowerBeds.build destroys the old model first (222-225) and rebuilds only on a season or face change (489). FaceFill lives and dies with its model.
  - JackGlow: Season.onFace (Season:476-480) takes the direct child named Face of class BasePart. That is the surface union (a UnionOperation), centred where the old face was.
  - Nothing else reads a Prize's or a giant's Face. PumpkinLook paints Face on crop pumpkins only (GardenService, GuessService, StageService, PatchView, Podium, Regatta, TractorPull), never on a Prize or a giant. A Prize in Halloween week is 6 parts, as the SeasonService header now says.
  - World state: world/d52-01 is already applied. All 12 unions carry FaceFit "Surface", Neon #ffd35c, UsePartColor true, and CanCollide, CanQuery and CanTouch false; ServerStorage.Undo52 holds d4-31's twelve. So the Surface branch is the live path in Studio now, not inert (report 263, filed 18:11 UTC). Its "after" captures show the giants built by this code with FaceFill and no pits.
- B1: PropLife:311-553 match 260 section 4.2. Every seat kind is covered: the stacks, the benches (the Mill Pond's four seats share one union), the Hub picnics (a CanCollide-false host, which the ray ignores) and the Orchard blankets (walk-on). Every SitSpot's parent is a UnionOperation (21 of 21, Edit), so reach applies to all; 262's geometry table puts every aim on clear ground (read, not re-measured).
  - seatAim (404-441): the approach point is mark + look x (max(0, reach(host, look) - (mark - host).look) + SitApproachStuds), on the ground under it. The ground ray starts 3 studs up and runs 12 down, collidable only, excluding every character and ClientFx. Without a hit, it uses the root's height. A walk-on seat (mark minus ground at most SitWalkOnStuds) aims at the mark itself.
  - Only a press starts a sit (sit 457-482, called from use, activate and ActionBubble's focused offer). offer() (280-281) returns nil while _seat or _ride is set or a moment runs, so nobody is grabbed walking past and nobody presses twice. A press within SitHopFromStuds (flat) hops at once.
  - The walk's cancels (stepWalk 487-507):
    - a move input: ControlModule:GetMoveVector through FairPlay's controls() pattern. It covers keys and sticks, and click-to-move and tap-to-move too, because their pather steers through the same vector;
    - another script's MoveTo: WalkToPoint is no longer the aim;
    - a jump;
    - SitWalkSeconds 4.
    A move or another walk lets go with nothing moved. A jump or the timeout calls standUp, which stops the walk where it is with MoveTo(root.Position).
  - Jump and touch auto-jump (262 #6): the ControlModule writes Humanoid.Jump from the controller's and the touch jump button's state every render step at RenderPriority.Input (ControlModule.lua 123 and 512). FairClient's steps run after it, at Camera+1 (FairClient:524). So stepWalk reads only the player's jump request. The engine's auto-jump acts in the humanoid's physics step and is overwritten before PropLife reads Jump. Low risk by construction.
  - The hop (startHop 445-453; stepSeat 523-539): MoveTo(root.Position) ends the walk. Each frame the root is set to from:Lerp(pose, sineInOut(share)) + up x SitHopArcStuds x sin(pi x share), with zero linear and angular velocity, over SitHopSeconds + rise x SitHopPerStudSeconds. When share reaches 1, the same frame sets Sit, the hooks and the exact pose. hopFrame with along = nil is the ride's shipped expression (stepRide 659-662), so S3's hop arithmetic is unchanged.
  - The pin and the stand-up (541-552) are unchanged from a33f84a: Sit turning false, a jump, or MoveDirection after SitGraceSeconds stands the player up.
  - Respawn and death: stepSeat ends the seat when the root is gone, the fair closes, the current humanoid is not the seat's, or its Health is 0 or less. standUp then moves nothing for a dead or replaced character. A hop ended this way leaves the root where it is.
  - No root fight: offer() withholds Sit and Ride while either is active, ActionBubble activates only the focused offer (activateOffer 336, triggered 876), and Pat and Splash never move the root. FairPlay's game pin (pin 1084) runs after PropLife each frame and sets Sit itself, as it did with a33f84a's seat.
  - Per-frame cost: idle is one nil check. A walk frame is one cached controls lookup, one pcall closure, three property reads and Vector3 math. A hop or seat frame is one CFrame write and two velocity writes. The ray and the Players:GetPlayers() loop run once per press.
- Data: W1 has no DataStore call, no profile write and no new Player attribute. PlayerSchema is byte-identical (9,233 B, djb2 2713813554, in Studio), SCHEMA_VERSION 4.
- RULING 1 (W2 look-ahead): bests.regatta2 survives load, migrate, update and save, so the carry design stands and does not go back to the architect.
  - Load: makeAcquireTransform (PlayerData:590-686) runs MIGRATIONS, then reconcile (678). PlayerSchema's v3-to-v4 migration (255-267) replaces bests only when it is not a table.
  - Reconcile: reconcileTable sends bests to reconcileWholeMap (PlayerData:119-120, 279). That function keeps every non-empty string key whose value is a finite number, unknown ids included, clamped to max(0, floor(x)) (248-266).
  - Update: PlayerData.update commits a draft only when reconcile changes nothing (1087-1093). FairCardService writes single keys (draft.bests[gameId] = better, 913), never a new map.
  - Save: runSave writes a deep copy of the session profile (883, 903). So a dark R-A server keeps an R-B server's regatta2 untouched.
  - Constraint 1 for W2: every bests value must be a whole number of 0 or more. Otherwise update() refuses the whole recordResult draft (FairCardService:1067), losing the card, the punch, the pennant coins and the prize together. The carry's math.ceil keeps it whole.
  - Constraint 2 for W2: on the open path, every bests site must go through bestKeyOf, so bests.regatta is never written there. Today's sites are 424 (publishMarks), 909 and 913 (the kept and the better best), 941 (the result), 963 (announce) and devState 1163.
- Memory and lifecycle:
  - PropLife holds one _seat table, cleared by letGo on every exit (move, another walk, jump, timeout, the fair closing, respawn, death and the stand-up), plus one cached controls reference; the PlayerModule outlives respawns.
  - PropLife adds no connection, task, tween or yield.
  - GrowerBeds and SeasonService add no table, connection or loop. FaceFill is a child of a model that is destroyed on rebuild.
- Cross-system (16 integration points):
  - ClientState: find, root, humanoid, busy, setHook, prizeModel, fairOpen.
  - ActionBubble: offer activation, prompt triggers, and the slot-tap MoveTo.
  - FairClient: render order and priority.
  - Season: onFace and walkWithin.
  - FairPlay: controls() and the pin.
  - PumpkinLook's Face callers.
  - PlayerSchema, PlayerData, FairCardService's bests sites, MonetizationService.
  - The installed PlayerModule's ControlModule and ClickToMoveController.
  - The 12 unions and both Pumpkin templates; the 21 SitSpots; StarterPlayer's movement settings (AutoJumpEnabled true, DevComputerMovementMode and DevTouchMovementMode UserChoice).
  - Names: Content.Attributes.FaceFit (read at SeasonService:674 and GrowerBeds:259) and SitPhase (PropLife:159) exist. The unions' FaceFit is exactly "Surface" and their names are Content.LanternFaces' templateNames. All 13 Prop rows PropLife reads exist, and PropLife is the only reader of the nine new rows and SitWalkSeconds. NAME.FaceFill and FACE_FILL agree.
  - No seat model carries ShowWhen (d5-23), so no dressing swap parks a seat mid-sit.
- Conventions: --!strict is line 1 of all five scripts; task.* only (no wait, spawn or delay); new tunables are Balance rows; code constants are named (FACE_FIT_SURFACE, FACE_FILL, PHASE, SIT_RAY_*); the Seat type is typed; no Instance.new; StyLua and Selene are clean per both scripters.
- Install rules (3.4) and the scripters' issues:
  - Rules 3.4.1, 3.4.3, 3.4.5 and 3.4.6 held:
    - W1a landed first, in one non-yielding chunk.
    - Each hunk is lit by design or dark behind the switch, with bytes and djb2 recorded before and after; all of them equal Studio now.
    - Code went in first (W1b, 17:25-17:27 UTC), unions second (263).
    - No remote was added.
  - An early Alt+P now ships F1 complete (code and surface unions) and B1, both reviewed here. Undo52 travels in the place file; that is 263 #4, the GM's preflight call.
  - 261 #1 / 262 #4 (SitReachStuds kept): right for W1a. Removing it before W1c would have thrown in the shipped PropLife's sit (old line 304), against rule 3.4. It is stale now, which is issue #1.
  - 261 #2 (SitWalkSeconds 4 before W1c): moot; B1 reads it as 6.4's walk timeout.
  - 261 #3: a drill matter; 263's proof script covers it.
  - 262 #1 (shins through the front edge for about 0.1 s) and #2 (the far picnic leap): cosmetic, accepted for R-A as ruled. The same family: 262's table shows FieldBench SitSpot1 doing "hop 5.5 BedFence", a stall hop from beyond the Prize beds' fence, so the legs pass through the fence. The W4 captures should judge it with #1; the lever is SitHopArcStuds.
  - 262 #5 (SIT_RAY_UP_STUDS 3 and SIT_RAY_DOWN_STUDS 12 as locals): accepted. They set a probe's reach, beside the reviewed RIDE_RAY_* pair, and are not tunables.
  - 262 #6: judged under B1 above; D43 confirms.
  - 262 #3 and #7: drill design. D43.1 runs from open sides and seats one bench with real input, as ruled.
- Not confirmed (a static read cannot see these; each names the step that would):
  - D42.3 / D42.5: a seeded server Prize in Halloween week builds Body, Ribs, Face (FaceFit "Surface"), FaceFill (prizePalette.body, SmoothPlastic), Stem and Leaf, and JackGlow bursts at Face after a Season_Face change. Use face 4 (kitty), which no grower wears (263 #3).
  - D43.3 / D43.4: a move key and a jump mid-walk let the seat go and stop the walk. This also proves controls() resolves in this place. If it ever did not, moveInput() would read false and only a jump or the 4-second timeout would end a walk; FairPlay's controls() has the same dependency.
  - Click-to-move or tap-to-move mid-walk lets the seat go: a player clicks or taps the ground during a walk.
  - D43 under touch emulation: a blocked walk ends in the stall hop, not a jump cancel (262 #6).
  - A keyboard player who presses E while still holding W, beyond SitHopFromStuds, is let go on the next frame. That is 260 section 4.2's design ("the player is free"); blind play judges whether it reads as "Sit did nothing".
  - D43.2 (the stall hop behind Stack03), a walk-on blanket, a respawn and a death mid-walk and mid-hop, the fair closing mid-walk, a bench with real input, and the ride's D38 figures through hopFrame.

WAITING ON AIDEN:
- None (R-A's live_publish ask from report 260 stands as recorded)

FIX ORDER: n/a — LOW only. #1 rides W2's Balance chunk, and after it a B1 undo needs the row back first. #2 rides A1's PropLife hunk in W3, or goes in alone.

VERDICT: PASS

GAME MASTER (2026-10-26): PASS accepted.
- The mirror after this review: 71 scripts. Balance, Content, SeasonService, GrowerBeds and PropLife equal the reviewed bytes. Mirror-gate: 0 findings in all six gates; schema v4 hash caffd607e8eae291 unchanged.
- Ruling 1 (decision 94) is met: bests.regatta2 survives load, migrate, update and save through reconcileWholeMap. W2 carries the reviewer's two constraints:
  - every bests value is a whole number of 0 or more;
  - every open-path bests site goes through bestKeyOf.
- #1 goes into W2's Balance chunk. A B1 undo then needs the row back first.
- #2 goes into A1's PropLife hunk (W3).
- The "Not confirmed" list is the R-A drill list: D42.3 and D42.5 with face 4, D43's cancels and touch emulation, a bench, the stall hop, and D45.
