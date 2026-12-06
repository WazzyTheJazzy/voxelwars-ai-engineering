=== TEST REPORT ===
Cycle: 14
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-014/computer-player-o.md
Architecture: gamemaster/architecture.md
Task: computer-player call O (Build Order "M5a Open Sea foundations (cycle 14)" step 7b): play "Open Sea foundations walkthrough (M5a, cycle 14)" verbatim on an open-sea server (DevServerMode = "OpenSea", DevSeedJson tutorialComplete + fightComplete), Local Play only.
Walkthrough: sail my ship out of the harbor's safe water and fire a cannon; win signal = one Server Sea snippet read: mode=OpenSea, own ship inSafe=false, atCannon=true, ballsFired at least +1 over the step-6 read, shipHp and hp unchanged.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Sea snippet (Server), one read after step 7: `mode=OpenSea`, `inSafe=false`, `atCannon=true`, `ballsFired` >= step-6 value + 1, `shipHp` and `hp` unchanged (`loaded=false` corroborates only).
- Observed, step-6 baseline (Server, round 22, after E on the CannonPrompt, `task.wait(2)` before the read): `mode=OpenSea reason=StudioAttribute berth=1 pos=-333,-588 inSafe=false anchorDown=true sail=0 speed=0.0 atCannon=true loaded=true ballsFired=0 ai=0 climbOwnerOnly=false shipHp=100 hp=100/100 | seat=Workspace.Ships.Ship_45671162.CannonPort2.CannonSeat`
- Observed, step 7 (Server, round 23, the call straight after the F key press, no wait): `mode=OpenSea reason=StudioAttribute berth=1 pos=-333,-588 inSafe=false anchorDown=true sail=0 speed=0.0 atCannon=true loaded=false ballsFired=1 ai=0 climbOwnerOnly=false shipHp=100 hp=100/100`
- Match: yes. mode=OpenSea, inSafe=false, atCannon=true, ballsFired 0 -> 1, shipHp 100 -> 100, hp 100/100 -> 100/100. `loaded=false` also read, so the read fell inside the 3 s reload window; the F-to-read gap was one MCP call and was not timed to the second, so "within 2 s" is not proven to the second.
- Two caveats on the route, both in Issue 1: the cannon fired was CannonPort2 (aft port), not the walkthrough's CannonPort1, because the E at CannonPort1's stand point took me ashore; and the ship sat anchored inside Treasure Isle's mooring range (`MooredAt=Isle`) at (-333, -588), not merely outside the harbor's safe water.
- Game responded: the ball counter ticked (DrillBalls 0 -> 1, watcher connection on Workspace.Projectiles), `loaded` true -> false, no damage to the ship or to me; LeaveCannonButton released the seat (`atCannon=false`, SeatPart nil, deck-local (-3.97, 8.66, 8.97)).
- Pre-session state: fresh (Edit ServerStorage attributes `DevSeedJson` and `DevServerMode` only, no `DrillBalls`; round-1 Sea read `ballsFired=0 atCannon=false`; console `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`).

Step-by-step expectations (walkthrough steps 1 to 8):
- Render snippet (Client, right after join): `renderSteppedPerSecond=37`. Ball watcher (Server): `watching 0`.
- Step 1 (Server): `mode=OpenSea reason=StudioAttribute berth=1 pos=-25,200 inSafe=true anchorDown=true sail=0 speed=0.0 atCannon=false loaded=- ballsFired=0 ai=0 climbOwnerOnly=false shipHp=100 hp=100/100 | player=Partydude896 uid=45671162 rootPos=(0.0, 8.6, 232.0) ships=Ship_45671162 TutorialComplete=true FightComplete=true`. PASS on every expected value; `inSafe` was non-nil at once (no writer-missing abort).
- Step 2: gangplank (-11.30, 8.64, 200.57), deck-local (1.20, 8.63, 4.41) with `AboardShipId=Ship_45671162`, helm approach by two navigation calls (Issue 2), E held 0.9 s: `AtHelm=true seat=Workspace.Ships.Ship_45671162.HelmSeat Helmsman=45671162 owner=nil`. PASS.
- Step 3 (Client, safe water): `CannonPort1=false CannonPort2=false CannonStarboard1=false CannonStarboard2=false`. PASS (all four false).
- Step 4: AnchorButton -> `anchorDown=false` (3 s read); SailUpButton -> `sail=1 speed=8.67` (3 s read, hull already at z 186); steering call (below); Sea read after: `pos=-333,-588 inSafe=false anchorDown=false sail=0 speed=0.0`; AnchorButton -> `anchorDown=true speed=0.01 inSafe=false pos=-333,-588`. PASS on `inSafe=false` with z far below -180 (z -588; the z -900 turn was never near).
- Step 5 (Client, open water): `CannonPort1=true CannonPort2=true CannonStarboard1=true CannonStarboard2=true`. PASS (all four true).
- Step 6: LeaveHelmButton first click -> `AtHelm=false seat=nil` at 0.5 s, deck-local (2.99, 11.56, 29.53), no retry needed. The stand-point walk and the CannonPrompt E: MISS at CannonPort1, then PASS at CannonPort2 (`atCannon=true`, `loaded=true` inside 2 s). See Issue 1.
- Step 7: F -> proof read above. PASS.
- Step 8: LeaveCannonButton -> `atCannon=false`; play stopped; `get_studio_state` = Edit. PASS.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0.0, 8.6, 232.0) -> (-11.30, 8.64, 200.57), 33.4 studs, Success). Also Success onto the moored deck (deck-local (1.20, 8.63, 4.41)) and to (3, 11, 21). `Path Blocked` twice: the moored-berth helm approach (3, 11, 24) (partial to deck-local (2.12, 10.84, 15.38)), and the CannonPort1 stand point with the ship anchored at sea (partial to deck-local (-2.70, 8.63, 7.11)); the Under-way walk chunk covered the second.
- user_keyboard_input: WORKS (round 2: (-11.30, 8.64, 200.57) -> (-11.33, 7.64, 194.27), 6.4 studs, W held 1 s). Used for E (holds 0.9 s at the helm, 0.3 s at the cannon) and F.
- Mode used: BOTH. Navigation for the pier and the moored deck; keyboard for E and F; mouse (HUD buttons by instance path) for AnchorButton, SailUpButton, LeaveHelmButton, LeaveCannonButton; designed transports for the sea leg and the deck walks.
- `# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH`
- Rounds spent on movement diagnosis: 2 (plus 2 stuck-recovery rounds for the two Path Blocked returns).
- AgentControl fallbacks: - None (no moveTo, no teleport, no resetCharacter, no setWalkSpeed).
- Designed transports and instruments used (each reported):
  - Steering chunk, `MODE = "isle"`, one call (round 10), verbatim from the architecture with only MODE / UNTIL_GATE / SECONDS as parameters. It writes the Client attribute `SteerRun` on the local player.
  - Under-way walk chunk (Client), three calls: leg (-5.5, 8, -5) twice (rounds 16 and 20), leg (-5.5, 8, 5) once (round 21). Neither ran alongside a steering call.
  - Ball watcher (Server; the only write beyond input and transports): ServerStorage attribute `DrillBalls` plus one ChildAdded connection on Workspace.Projectiles; stopping play discarded both.
  - Render snippet, Sea snippet, Cannon prompt read (Client), and read-only diagnostic reads (below). No prompt `InputHoldBegin`, no force-hold, no Fire snippet (F key used). No Dev attribute or Edit property was changed.
- Diagnostic reads only, after the step-6 miss: a Server read of every ProximityPrompt on the ship (path, ActionText, reach, attributes, local position), the bridge snapshot, and a Client read of ActionButton text and CannonPrompt / AshorePrompt Enabled; plus `Grep` of `gamemaster/src-mirror` for "Go ashore" and HudController's filters.

ROUTE TAKEN:
- Planned: HarborSpawn -> Berth1 gangplank -> deck -> helm -> anchor up, sail 1 -> steering chunk (isle) -> inSafe=false with z below -180 -> anchor -> CannonPort1 stand point -> E -> F -> LeaveCannon.
- Actual:
  - HarborCove, rounds 1-9: spawn (0.0, 8.6, 232.0), gangplank, deck, helm (E), prompt read (4 of 4 false), anchor, sail 1.
  - Open sea, round 10: one steering call, 46 s, `recoveries=0`. The call timed out at dist 90 from `Landing.IsleMoorPoint`, furled, and the hull coasted into Treasure Isle's landing range: ship attributes `MooredAt="Isle"`, `LandingInRange="Isle"`, hull (-332.7, 0.0, -587.8), heading 318.8.
  - Rounds 11-16: anchor, prompt read (4 of 4 true), LeaveHelm, stand-point world position (-340.20, 7.92, -587.94), navigation Path Blocked, Walk chunk `leg1 ok` at deck-local (-5.32, 8.64, -4.23).
  - Round 17 (MISS): E at CannonPort1's stand point -> "Go ashore": `AboardShipId=""`, root (-380.0, 7.6, -697.0) on Treasure Isle (TreasureStep 3), `atCannon=false`, no seat.
  - Rounds 18-21 (recovery, escalating): navigation to the isle Bollard (-382.5, 6, -680) and E on `Workspace.Map.TreasureIsle.IsleLanding.Bollard.BoardPrompt` -> aboard again at deck-local (0.03, 8.63, 4.99), still `MooredAt=Isle anchorDown=true`; Walk chunk back to (-5.5, 8, -5) confirmed the cause without pressing E (ActionButton "👣 Go ashore", `Ashore=true CannonPort1=true CannonPort2=true CannonStarboard1=true CannonStarboard2=true`); then a different cannon: Walk chunk to CannonPort2's stand point (-5.5, 8, 5), arrival (-5.46, 8.64, 4.09), ActionButton "Man cannon".
  - Rounds 22-24: E (`atCannon=true loaded=true`), F (`ballsFired=1`), LeaveCannonButton, stop.
- Zones INCOMPLETE: none. Nothing time-boxed.

STEERING RESULTS (every `steer` call):
1. Step 4, isle: `steer isle: timeout (furled; call again) after 46 s, presses=18, recoveries=0, close=0 dist=90, CourseGate=4 CourseComplete=true NextGateRelDeg=-5.7 RudderNotch=0 Speed=11.9`
- 1 of 1 calls read `recoveries=0`; the pin read was not needed and not run. I did not call it again: the Sea read after it already showed `inSafe=false` at z -588.
- Scale note: from z 186 the 46 s call plus the furled coast covered about 830 studs (to (-333, -588)), against the walkthrough's stop line of z -180. The hull did not stop at -180 because the chunk only stops at `Landing.ArriveStuds`.

ROUND BUDGET:
- Rounds used: about 26 of 40 (24 action rounds after the join reads) | wall clock: about 15 of 35 min (estimate; the play start was not stamped, the last stamps were 05:35:14 mid-session and 05:36:52 at stop) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 2 (two Path Blocked navigations) / 1 (the step-6 miss, rounds 17-21, about 5 rounds)

DEATHS: 0 total
- Humanoid.Health read 100/100 at every check; the ship's `HullHealth` 100 throughout; `explosions` and Ai ships none (`ai=0`, `ships=Ship_45671162`).

WHAT WORKED:
- Open-sea mode: `mode=OpenSea reason=StudioAttribute`, Berth1, no `Ai_` ship for the whole session, `inSafe` written from the first read (true at the berth, false at sea), `climbOwnerOnly=false`.
- HarborCove spawn, gangplank navigation, boarding, the helm (E), and the HUD buttons (AnchorButton, SailUpButton, LeaveHelmButton, LeaveCannonButton) by instance path; LeaveHelmButton worked on the first click.
- The cosmetic cannon HUD filter: 4 of 4 CannonPrompts false in safe water, 4 of 4 true in open water, exactly as the walkthrough expects.
- ShipController's `InSafeZone` flipped false once the hull left the apron, and the CannonService claim / fire / release path worked from the server's view: atCannon, loaded true -> false, ball counted by ProjectileService, no damage.
- The isle round trip: "Go ashore" (HoldHatch.AshorePrompt) landed me at the isle in one press, and the isle BoardPrompt put me back on the deck at (0.03, 8.63, 4.99) with `AboardShipId` set.
- Steering chunk: 1 of 1 call at `recoveries=0`, out of the berth lane and away from the buoys with no pin.
- Render 37 per second at join; both captures drew the 3D world.
- Console clean of game errors; `recentErrors=0` in the last bridge snapshot.

BUGS FOUND:
- Issue 1 (HIGH): E at CannonPort1's stand point takes the player ashore instead of manning the cannon when the ship is moored at a landing in open water. The goal was still reached (via CannonPort2).
- Issue 2 (LOW): two Path Blocked navigations (a walkthrough transport note).

Issues Found:
#1 [HIGH]: "Go ashore" pre-empts CannonPort1's CannonPrompt at its stand point when the ship is moored at the isle (step 6 missed its own expectation)
Location: `Workspace.Ships.Ship_<UserId>.HoldHatch.AshorePrompt` (ProximityPrompt "👣 Go ashore", key E, reach 8, Exclusivity OnePerButton, attributes OwnerOnly and WhenAshore, at hull-local (0, 5.5, -7)) against `Workspace.Ships.Ship_<UserId>.CannonPort1.CannonSeat.CannonPrompt` (hull-local (-5.5, 5.5, -9), reach 8). Walkthrough step 4 (steering chunk `MODE = "isle"`, 45 s call) and step 6 (stand point ship-local (-5.5, 8, -5)).
Expected: E at CannonPort1's stand point sets `atCannon=true` and then `loaded=true`.
Actual: after the isle-mode steering call the hull sat at (-333, -588) with `MooredAt=Isle LandingInRange=Isle` and `anchorDown=true`. At the stand point (arrival deck-local (-5.32, 8.64, -4.23), about 5.7 studs from the cannon seat and 6.6 from the hatch) E fired the Ashore prompt: `AboardShipId=""`, root (-380.0, 7.6, -697.0) on the isle, `atCannon=false`, `ballsFired=0`, SeatPart nil. Re-checked without pressing: at the same point the ActionButton read "👣 Go ashore" with `Ashore=true CannonPort1=true` (both prompts enabled on the client); at CannonPort2's stand point (-5.46, 8.64, 4.09), 13.4 studs from the hatch, it read "Man cannon" and E claimed the seat. The engine's OnePerButton pick was not the nearer seat, so a one-stud shift of the stand point is not a reliable cure. Not tested: whether raising the anchor (clearing MooredAt) cures it.
Impact: in open water, once the fight is done and the ship is anchored inside a landing's range, the two forward cannons (Port1, Starboard1; both about 6 studs from the hatch) cannot be manned by E; the press sends the player to the isle mid-sea instead. The aft cannons (Port2, Starboard2) are unaffected, and nothing changes at the berth (the cannons are hidden in safe water). The walkthrough's own route triggers it because the steering chunk's `isle` mode steers at the isle mooring point and its 45 s call plus the furled coast ran the hull into the landing range, about 400 studs past the walkthrough's "z below -180" stop line.
Fix: architect - decide the rule (a) keep the hatch prompts (Ashore, Stow, Bank) 8 or more studs from the Port1 and Starboard1 cannon seats (world-builder moves HoldHatch), or (b) hide AshorePrompt on the client and refuse it on the server while a cannon prompt is in reach or while `InSparringOnly` cannons are enabled (luau-scripter, HudController `promptAllows` plus BoardingService); and edit walkthrough step 4 to run the steering chunk with `SECONDS = 25` (or stop on the Sea read reaching z -180) so the hull stays out of the isle's mooring range, and step 6 to name CannonPort2's stand point (-5.5, 8, 5) as the alternative when `MooredAt=Isle`.

#2 [LOW]: character_navigation returns Path Blocked on the walkthrough's moored-berth helm approach and on the at-sea cannon stand point (a transport note)
Location: ship-local (3, 11, 24) on `Workspace.Ships.Ship_<UserId>` (moored at Berth1); ship-local (-5.5, 8, -5) with the ship anchored at sea
Expected: the M1-style approach point (3, 11, 24) navigates through the ramp opening; step 6's stand point is reached "with character_navigation".
Actual: (3, 11, 24) -> `Path Blocked`, partial to deck-local (2.12, 10.84, 15.38); a second call to (3, 11, 21) -> Success at (2.98, 11.64, 20.23), "Take helm" showing, E worked. The at-sea stand point -> `Path Blocked`, partial to deck-local (-2.70, 8.63, 7.11); the Under-way walk chunk `leg1 ok`, arrival (-5.32, 8.64, -4.23). Same at-sea behavior as call H.
Impact: none for a player. The test costs 1 or 2 rounds per approach.
Fix: architect - in this walkthrough, name (3, 11, 21) as the helm approach and the Under-way walk chunk (one leg to (-5.5, 8, -5)) as the step-6 transport for an anchored hull at sea.

Console: clean of game errors. Non-game noise only: two `[Roblox][sabuiltin_Assistant ... TestAutomationUtils] VirtualInput::SendMousePosition: position (279.9, 120.6) / (428.1, 153.8) hits CoreGUI` lines (Studio's automation UI, after the first mouse clicks). One play-start line `PlayerData: mode Memory (in-memory store, Studio only; nothing persists)`. No BoardingService, HelmService, CannonService, ShipController or Main warning at any read (rounds 0, 17 and 24); `recentErrors=0` in the round-18 and round-24 snapshots. One argument-validation error of my own first `screen_capture` call (missing `capture_id`), not a game error.
Screenshots: 2 taken (ScreenCapture_1 at the Berth1 pier with "Board" and the tutorial pill; ScreenCapture_2 at sea with Treasure Isle ahead and "Man cannon" offered), 0 timed out; the 3D world drew in both (Render 37 per second).
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes

PLAY SESSION STOPPED: yes (`start_stop_play is_start false`; `get_studio_state` reads `Current Studio Mode: Edit`, `Available DataModels: Edit`; Edit ServerStorage attributes still exactly `DevServerMode = "OpenSea"` and `DevSeedJson = {"tutorialComplete":true,"fightComplete":true}`, left for the Game Master to clear; `AgentHelpers` present; I changed no Dev attribute or Edit property)
