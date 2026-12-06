=== TEST REPORT ===
Cycle: 18
Studio: d88416d3-2b7a-4711-bc30-418385938fed (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-018/computer-player-sc.md
Architecture: gamemaster/architecture.md
Task: call SC, Build Order "M5c2 Splash and chase (cycle 18)" step 7, fix-round-1 re-run on the fixed build. A Studio rival carrier walks off with your chest; go after it, climb aboard the rival and splash the chest back.
Walkthrough: "Splash and chase walkthrough (M5c2, cycle 18)" (architecture.md line 23736). Win signal: Workspace.Ships.Ship_<UserId> CargoCount == 1, and DH("Steal") splash.last starts "splashed uid=" and contains "result=back" with view.chase=0, within 2 s of step 8's splash.

Level completed: yes

GOAL VERIFICATION:
- Win signal (Walkthrough): Workspace.Ships.Ship_45671162 CargoCount == 1; DH("Steal","Partydude896") splash.last = "splashed uid=<u> result=back ..." and view.chase = 0; both within 2 s of the splash.
- Observed (Server, round 19, after the SplashButton click; a read-only Server watcher polled DH("Steal") every frame and stamped the first change of splash.last, then read again 1.01 s later):
  - first change: `t=196356.57 last="splashed uid=7 result=back slot=1" cargo=1 view.chase=7 holding=false` (view.chase still 7 here: the Steal_State push had not landed yet).
  - +1.01 s: `t=196357.57 (+1.01) last="splashed uid=7 result=back slot=1" cargo=1 view.chase=0 holding=false`.
  - Ship attribute at that read: CargoCount = 1 (it was 0 after the grab, see below). A later Server read (clock 196389.70, about 33 s on) agrees: `Ship_45671162 CargoCount=1 CargoValue=400`.
  - Full Steal read about 6.6 s after the click (clock 196363.19), verbatim fragments: `"cargo":{"floatingFor":[],"synth":[],"rack":[{"personal":false,"typeId":"Gilded","slot":1}]}`, `"own":{"protected":false,"cargo":1,"hull":100,...,"value":400,...}`, `"splash":{"readyIn":0,"last":"splashed uid=7 result=back slot=1"}`, `"view":{"shieldLeft":140,"protected":false,"left":0,"chase":0}`, `"carrier":{"holding":false,"standing":true,"name":"RivalCarrier","rig":"R15"}`, `"onRival":true`.
- Match: yes (CargoCount == 1; splash.last starts "splashed uid=" and contains "result=back"; view.chase=0, all inside the 2 s window).
- Game responded: yes. The chest went back to rack slot 1 (value 400), the carrier let go (holding=false), toasts read `37,38` (Raided, ChestBack), the Steal_State log ended `[1791495725.532|false|0|7][1791495725.532|false|0|0]` (chase 7, then 0), the SplashButton hid (splash=false) and the ChaseMarker turned off (chase=false). The HUD showed "1/6 - 400" in the screenshot.
- Pre-session state: fresh (before any action: own.cargo 0, own.protected false, no rival key, splash.last "", DataState Ready, mode OpenSea).

Step-by-step evidence (walkthrough steps 1-10):
- Step 1 (gameTime 8.59 at the arm, read at about 9 s): `"mode":"OpenSea"`, `own.protected=false`, no `rival` key, `DataState=Ready`. Render gate first: `renderSteppedPerSecond=26`; the Toast log arm (`toasts armed, run 1`) and the State spy (`state armed`) ran in that same first Client chunk, before any DH call. ServerMode attribute `OpenSea`, `ServerModeReason=StudioAttribute`.
- Step 2: from the pier deck (-1.92, 7.64, 111.44) (no AgentControl), `Respawn=Ship_45671162 berth=3`, HullRoot (-25, 0, 110); apron away `CFrame.new(0, 52, 5000)` (read back 0, 52, 5000).
- Step 3: `GiveChest=given`; ship CargoCount 0 -> 1.
- Step 4: `SpawnRival=rival=Rival_1 key=-1001 tier=0 cargo=2 value=550 inSafe=false`; Rival_1 HullRoot (-64.99, 0, 110).
- Step 5: `RaidMe=grabbed uid=7 type=Gilded slot=1 shieldLeft=300 carrier=RivalCarrier rig=R15 (call 0.04s)` (rig=R15, not min). Within 1 s: toasts `37` at +0.07 s (client watcher stamp 196203.76 vs reply 196203.69); CargoCount 0 at +0.6 s; StealView read (watcher, +0.61 s after the toast, 20 RenderStepped frames in the window): `splash=true fill=1.00 ready=false key=true bound=true badge=true count= fillOn=true shield=1.00 chase=true uid=7 hints=[Rival_1=]`. Server Steal read at +0.62 s: `view.chase=7`, `carrier.holding=true standing=true rig=R15`, `cargo.synth[0] stolenFrom=45671162 holder=carried`.
- Step 6: pier -> Berth3.Gangplank -> own deck (own-local (6.75, 8.64, 0.07), `aboard=Ship_45671162`) -> port rail -> jump overboard (A + Space, 1.8 s) -> water (-48.85, -1.15, 108.74). Climb 1: character_navigation to `Workspace.Ships.Rival_1.LadderStarboard` left me on the ladder's top ledge at (-53.23, 7.66, 109.59), rival-local (11.79, 7.63, -0.34), `aboard=""`, `onRival=false`, 8.7 studs from the ClimbPrompt (MaxActivationDistance 8): bug #62 reproduced. E held 0.7 s there did nothing (`onRival=false`). Recovery as the walkthrough says: D held 0.8 s dropped me into the water, character_navigation to (-50.5, -1, 110) ended at (-48.27, -1.25, 109.85) (5.7 from the prompt), E held 0.7 s -> Server read 1 s later: `pos=-65.07,8.68,114.93 rivalLocal=0.00,8.64,4.99 aboard= inWater=false onRival=true`. Two climbs, so the "after two climbs" abort did not fire.
- Step 7: character_navigation to rival-local (-4, 8, -9) = world (-69.09, 8.6, 100.95), then (-4, 8, -4) = world (-69.09, 8.6, 105.95) (converted with Rival_1.HullRoot.CFrame:PointToWorldSpace; the hull is tilted about 0.7 degrees: HullRoot orientation (-0.34, 0, 0.69)). Landed at rival-local (-4.04, 8.64, -5.35). The StealView read: `ready=true` with no TurnTo needed (dist=7.4 dot=0.93). `splash=true fill=1.00 ready=true key=true bound=true badge=true fillOn=true shield=0.56 chase=true uid=7 hints=[Rival_1=]`.
- Step 8: about 130 s after step 5 (needs >= 4 s). Render snippet re-run in the same round as the click: `renderSteppedPerSecond=33` (the previous StealView-read chunk read 27). Click: user_mouse_input moveTo `LocalPlayer.PlayerGui.ShipHud.SplashButton`, then a left mouseButtonClick -> `Success`. SplashButton: visible, AbsolutePosition (1420, 449), size 198x150. The press registered at os.clock 196356.57 (Server watcher). No F press, no fallback needed.
- Step 9: see GOAL VERIFICATION. Toasts `37,38`. A StealView read after the splash (clock about 196390, Render 27 in the same chunk): `splash=false fill=0.05 ready=false key=true bound=false badge=true count= fillOn=true shield=0.38 chase=false uid=nil hints=[Rival_1=]`.
- Step 10: `start_stop_play false` -> `Game Stopped`; get_studio_state -> `Current Studio Mode: Edit / Available DataModels: Edit`.

MOVEMENT AUDIT:
- character_navigation: WORKS (round 1: (0, 8.6, 232) -> (-2.00, 7.60, 106.80), 126.0 studs)
- user_keyboard_input: WORKS (round 2: W held 1 s: (-2.00, 7.60, 106.80) -> (-2.20, -1.10, 91.10), 15.7 studs horizontally; the avatar walked off the pier's end into the water, harmless)
- Mode used: BOTH (`# TRANSPORT: navigation=WORKS keyboard=WORKS -> BOTH`). character_navigation for every deck, pier, gangplank, water and rival-deck leg; keys for the rail jump (A + Space), the ledge drop (D), E (ClimbPrompt, twice) and the audit; user_mouse_input for the SplashButton.
- Rounds spent on movement diagnosis: 5 (2 audit rounds, 3 for the ladder-ledge recovery; the two "Path Blocked" legs on my own deck cost 2 more, counted under stuck recovery below).
- AgentControl fallbacks: - None. No moveTo, teleport, resetCharacter or setWalkSpeed; the console has no [AgentControl] line. Every leg was walked or swum.

ROUTE TAKEN:
- Planned: HarborSpawn -> Pier1 (-2, 7.5, 106) -> DH Respawn berth 3 -> apron away -> GiveChest -> SpawnRival (port) -> RaidMe carry -> Pier -> Berth3.Gangplank -> own deck (6, 8, 0) -> port rail (-9, 8, 0), jump -> Rival_1.LadderStarboard, E -> rival-local (-4, 8, -9) -> (-4, 8, -4) -> SplashButton click -> proofs.
- Actual (HarborCove only, no zone time-boxed, every step done in order):
  - rounds 1-2: spawn, step 1 reads, render gate, arm, movement audit (fell off the pier end in round 2).
  - rounds 3-6: back on the pier, Respawn berth 3 and apron away, GiveChest and SpawnRival, watcher arm and RaidMe carry.
  - rounds 7-9: gangplank to own deck, rail, jump (see note 1: two "Path Blocked" returns).
  - rounds 10-14: ladder climb 1 (ledge, bug #62), drop, water point, climb 2 (E) -> onRival=true.
  - rounds 15-16: rival-local (-4, 8, -9) then (-4, 8, -4), StealView ready=true.
  - rounds 17-19: watchers armed, Render 33, click, proofs.
  - rounds 20-22: post-splash reads, screenshot, stop.

ROUND BUDGET:
- Rounds used: about 22/30 | wall clock: about 5.5 min of 25 (Edit pre-flight os.time 1791495301 to stop-confirm os.time 1791495627 = 326 s) | time-boxed: no
- Lost to deaths / stuck recovery / progress stalls: 0 / 5 / 0

DEATHS: 0 total
- Health 100/100 at every read; isAlive never false. Falling off the pier end (round 2), the rail jump and the ledge drop were harmless.

WHAT WORKED:
- The whole splash-and-chase loop on the fixed build: RaidMe carry (rig=R15, carrier=RivalCarrier), toast 37, CargoCount 1 -> 0, the client's SplashButton, ChaseMarker (chase=true uid=7) and ShieldBadge all up within 0.7 s of the grab; the Steal_State push (`...|7]`) and later `...|0]`.
- Bug #63's fix holds in play: SpawnRival (port) answered Rival_1 normally (no `refused blocked`). The RivalCarrier is in DevNoCollide; I walked to rival-local (-4, 8, -5) beside the dummy's spot without being pushed (position after the splash (-68.90, 8.70, 104.60), hp 100/100, state Running).
- ClimbPrompt: E from the water at 5.7 studs put me aboard (`onRival=true`) in one press.
- StealView's `ready=true` came from the natural facing after navigating (no TurnTo, no teleport).
- user_mouse_input on `LocalPlayer.PlayerGui.ShipHud.SplashButton` pressed the button (server `splashed uid=7 result=back slot=1`), 33 render frames per second that round.
- The census after the splash: `steal=1 point=2 attrs=0 playerAttrs=0 carrier=true` (`carrier=true` is expected, the dummy still stands; my client-set test attributes did not show as playerAttrs).
- recentErrors 0 (GameStateBridge) at the proof and at the end.

BUGS FOUND:
- Issue #1 (known bug #62, reproduced; no new bug).

Issues Found:
#1 [LOW]: Bug #62 reproduced: walking into Rival_1.LadderStarboard leaves you on the top ledge, out of ClimbPrompt reach (already filed; not new)
Location: Workspace.Ships.Rival_1.LadderStarboard (TrussPart, centre (-54.0, -1.09, 110.0)) and its child ClimbPrompt (MaxActivationDistance 8, HoldDuration 0.3, KeyboardKeyCode E, Enabled true)
Expected: character_navigation to the ladder and E puts you aboard (onRival=true within 3 s).
Actual: the navigation climbed the truss to (-53.23, 7.66, 109.59), rival-local (11.79, 7.63, -0.34), `aboard=""`, `onRival=false`, 8.7 studs from the prompt. E held 0.7 s did nothing (`onRival=false`). Dropping into the water (D 0.8 s), moving to (-50.5, -1, 110) (ended 5.7 from the prompt) and pressing E gave `onRival=true` at rival-local (0.00, 8.64, 4.99).
Impact: the natural move (walk into the ladder) strands the player on a ledge; it cost 3 rounds here and 3 in cycle 17. The walkthrough's recovery works. No effect on the splash.
Fix: world-builder or luau-scripter (as bug #62 already says) - make the entry unambiguous (prompt reach covering the truss top, or a non-climbable truss).

Notes (no game finding):
1. character_navigation returned `Path Blocked` twice on my own deck. Leg 1 (to (-19, 8.6, 110)): the avatar had already arrived at own-local (6.75, 8.64, 0.07), 0.7 studs from the target, `aboard=Ship_45671162`. Leg 2 (to (-33.5, 8.6, 110)): it stopped at own-local (-1.25, 8.64, 0.44), 8 studs along a 15-stud leg, short of the rail. A different point (-32, 8.6, 108.5) returned Success. No console line; I treat it as a navigation-tool quirk near the rail line.
2. Console (get_console_output, whole, round 21): the four boot/join lines, then one `[Roblox][sabuiltin_Assistant... TestAutomationUtils] VirtualInput::SendMousePosition: position (318.6, 168.0) hits CoreGUI.` with a TestAutomationUtils stack (lines 286 and 164). It came from the SplashButton click (the same line the Game Master's SPR run logged, test-environment note 2). The click still worked. No game error; no line names StealView, StealService or CargoService; no [AgentControl] line.
3. Timing not stamped: the toast 38 and the post-splash StealView read were first read about 6.8 s and about 27 s after the click (MCP turnaround), not within 1 s; the log has no per-toast time. What was stamped inside the window: the Server's `splash.last`, CargoCount and `view.chase` (above). The step-9 "toasts contain 38" and "splash=false chase=false" lines are therefore proven as end states, and the 1 s timing for them is unsampled here (SPR measured +0.17 s and +0.62 s).
4. Step 5's StealView read and the 37 stamp came from a one-shot Client watcher (client-local attribute `M18Watch1`); step 8's frame counter was a client-local attribute `SCFrames` and the splash timing came from a read-only Server watcher (`_G.SCW`, polling DH("Steal")). No Instance, attribute or leaderstat was written (Server side).
5. Step 7: navigation stopped at rival-local z -5.35 instead of -4 (1.35 short); the StealView read was ready=true (dist 7.4, dot 0.93) anyway.
6. The Render gate read 26, 33, 27 and 27 in the four same-round chunks; the window never read at or below 15, so studio-front2.ps1 was not run. Nothing is VOID.
7. The keyboard audit's W key walks off the pier end: the walkthrough's pier point near (-2, 7.5, 106) is about 15 studs from the end at this camera heading.
8. DH calls used: Respawn, GiveChest, SpawnRival, RaidMe and Steal only (player name first). No Dev attribute was changed; Studio Edit after the stop read `ssAttrs=[DevSeedJson,DevServerMode]` (both still set, for the Game Master to clear), HarborSafeZone back at (0, 52, 120), `rivalCarrier=false`.

Console: clean (no game error or warning; one harmless Studio-tooling line at round 21, note 2)
Screenshots: 2 taken (round 1 pier view with the Gold-coin HUD; round 21 aboard Rival_1 with the "1/6 - 400" cargo label and the shield badge, after the splash), 0 timed out
WAITING ON AIDEN:
- None
AgentHelpers still installed: yes

PLAY SESSION STOPPED: yes
