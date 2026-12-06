=== REVIEW REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-reviewer-round4.md
Architecture: gamemaster/architecture.md (DeckFollow spec lines 604-613, Deck rows 834-838, walkthrough step 6 deck test line 2030, Under-way walk chunk lines 1929-1967)
Task: Round 4, focused review of the bug #9 fix: the DeckFollow rewrite (121 -> 226 lines) and two new Balance.Deck rows (WalkToArriveStuds = 1.5, SettledSpeed = 1). The deliberate deviation from the DeckFollow spec belongs to the Game Master and is not judged here.
Scope: FOCUSED — 2 scripts read in full (380 lines: DeckFollow 226, Balance 154), 7 integration points checked (the Balance.Deck keys DeckFollow reads; VoxelParts.shipOf; HelmService.handBack root ownership; BoardingService.boardTo pivot and velocity write; the Under-way walk chunk's MoveTo(goal, part or hull); every MoveTo / WalkTo* user in the place; the Studio movement and streaming settings). Out of scope: the other 14 scripts, which are unchanged (the Studio djb2 of all 16 equals the 16:28:09Z manifest), and ServerStorage.AgentHelpers, which is Studio-only play-test tooling, not game code.
Completeness: every in-scope script read to its last line, counts matched. DeckFollow: Studio 226 lines, 9369 bytes, djb2 2367785938, identical to the mirror file and the manifest; lines 128-226 re-read from Studio with script_read, and the last line is `RunService.PreSimulation:Connect(step)`. Balance: Studio 154 lines, 3709 bytes, djb2 3112910418, identical to the mirror and the manifest.
Play session: none (get_studio_state shows Edit only). I read the Edit datamodel only; nothing was started and nothing was written.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- none to judge (16 mirrored scripts, 0 findings, 2026-09-25T16:28:09Z)

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in place. Studio script_grep finds 0 `PurchaseFinished`, 0 `Prompt%a*Purchase` and 0 `ProcessReceipt`. DeckFollow fires no remote and grants nothing.
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random or trading (0 `PolicyService` in Studio)
- Free text between players: no TextBox in the game. search_game_tree over the whole DataModel finds one TextBox, at RobloxPluginGuiService.MaterialPicker, which is Studio's own plugin UI and not part of the place. DeckFollow touches no UI.
- Client-supplied amount/reward/position/outcome: none. DeckFollow takes no network input and writes only the local character's root. The place's only two server handlers are HelmService:322 `Helm_Command(player, commandIndex: unknown)` and BoardingService:376 `Ship_ReturnRequest(player)`. Both are unchanged per the manifest hashes and take intent or an index only.

VERIFIED CORRECT:
- Security: DeckFollow is a client-only physics assist on `Players.LocalPlayer.Character`. It has no remote, no require beyond Balance and VoxelParts, no attribute write and no server contact. Its only writes are `root.CFrame` and `root.AssemblyLinearVelocity` on the local root (209-210). Its own player owns that root; after the helm, HelmService.handBack (HelmService:85-101) returns ownership. A snap is at most 3 studs (see below), so a tampered copy of this script gains nothing that a client does not already have over its own character.
- Data: not touched (no DataStore, no profile, no attribute writes). Balance gains two commented rows inside `Deck` (Balance:98-101). The table is still deep-frozen at return (Balance:153). A mirror-wide grep shows DeckFollow is the only reader of `Balance.Deck`.
- Memory and lifecycle: there are 5 Connect sites.
  - 3 per-Humanoid connections (123-125) sit in `_humanoidConnections`. unwatchHumanoid (104-112) disconnects them on every CharacterAdded (216) and before any rebind. The `_watchedHumanoid == humanoid` guard (116) makes the per-frame `watchHumanoid(humanoid)` (160) idempotent, so connections never stack.
  - 2 session-lifetime connections, CharacterAdded (220) and PreSimulation (225), belong to a StarterPlayerScripts LocalScript that runs once per session.
  - unwatchHumanoid also resets `_walkToChangedAt` and `_walkToFinished` (110-111), so a respawn never inherits a stale walk.
  - On respawn, onCharacterAdded (214-218) clears the lock, unwatches and rebuilds the ray filter. A character that already exists at load is handled at 221-224.
  - There is no player-keyed table, no yield and nothing to clean on leave.
- Walk-to logic:
  - The goal. `WalkToPart.CFrame * WalkToPoint` (140) is the part-space form: while WalkToPart is set, the Humanoid holds WalkToPoint relative to that part's position and rotation. The scripter's Edit probe reproduced this, and the Game Master's server `MoveTo(target, HullRoot)` moved the root 5.27 studs in 3 s. A destroyed WalkToPart still reads its last CFrame. A streamed-out one reads nil on the client, and the part-space point is then read as a world point. In both cases the only possible error is "active", which clears the lock and never writes.
  - A goal on another ship is computed from that ship's part, so it is equally correct. Nothing in the shipped game calls MoveTo or sets WalkTo*: Studio grep "WalkTo" hits DeckFollow and Balance only, and the mirror has no `:MoveTo(` in game code. Only test tooling ever sets a WalkToPart.
  - Stale timestamps. The window runs from the last WalkToPoint or WalkToPart change (133) and is as long as the engine's 8 s MoveTo timeout. unwatchHumanoid resets it. The Under-way walk chunk re-issues MoveTo at 6 s, inside the window (architecture 1955-1957).
  - The same-frame guard (98-102). `_frame` increments once per PreSimulation, before anything else in step (149), and onWalkToChanged stamps the same counter (92). A MoveToFinished that lands in the frame of a new goal is harmless whichever handler runs first:
    - If the finish runs first, the later change sets `_walkToFinished = false` again (93).
    - If the change runs first, the guard drops the finish.
    - If a finish is dropped wrongly (a goal reached in the frame it was set), the inside-radius clause catches it: within 1.5 studs and under 1 stud/s relative, walkToActive returns false (145) and the lock is taken.
  - Failure direction. I tried every mis-detection I could construct:
    - a finish that never reaches the client;
    - the engine stopping more than 1.5 studs short, or blocked, as against the MainMast in the Game Master's check;
    - a spurious WalkTo* change;
    - a WalkToPart that is destroyed or streamed out.
    Each one ends in "no lock" for at most 8 s. That is the engine's plain platform carry, the pre-IdleLock behaviour, and never the freeze. The freeze would need the client to walk a MoveTo whose WalkTo* change it never saw. The Game Master's 5.27-stud run shows that a server MoveTo's change does reach the client.
- Settled test and snap maths:
  - The order in step is: SeatPart and Air (161), the standing-state whitelist (165), input (169), ray (173), vertical settle (186), walk-to (190), then the lock (194-211). A falling, jumping, climbing, seated or still-landing root clears the lock before any write, and Y is never written. That removes the hover (the old Y snap mid-fall).
  - `current = hullRoot.CFrame:ToObjectSpace(root.CFrame)` (195) is hull⁻¹·root. Drift (202) is the in-plane distance in the deck's own X and Z.
  - The snap `hullRoot.CFrame * CFrame.new(offset.X, current.Y, offset.Z) * offset.Rotation` (209) is a translation, then a rotation, in hull space. It restores the locked X, Z and relative heading at the current deck-local height. When `current.Y == offset.Y` it equals the old `hullRoot.CFrame * offset`.
  - Velocity. `hullRoot:GetVelocityAtPosition(root.Position)` (184) is the hull assembly's world-space velocity at the root point, including the turn and rock terms. The write (210) takes world X and Z from the deck and world Y from the root. The relative horizontal velocity goes to 0 and the vertical stays with physics. Sign and frame are consistent, since every vector is in world space.
  - The deck heels up to about 4° (1° roll plus 3° bank), so deck-local X/Z and world X/Z differ by that angle. That mixes under 7% of a relative velocity that is already near zero, which is negligible.
  - A walk across QuarterdeckRamp, or a push down it, raises the vertical relative speed above SettledSpeed and clears the lock (186). The horizontal-only snap therefore never drives a root into a slope.
- No far teleport, and no fight with the platform carry:
  - A snap moves the root by more than 0.05 and less than 3 studs, horizontally only (203-210). A drift of 3 studs or more re-locks in place, and a new ship re-locks (196).
  - A server pivot onto the same deck (BoardingService:136-137) does one of three things. It drops the character, and Freefall clears the lock. It lands 3 or more studs away, which re-locks. At worst, it returns the player at most 3 studs to where they were standing idle.
  - Walking by input clears the lock at 169. Walking to a goal clears it at 190 while the goal is more than 1.5 studs away or the root is still moving across the deck. No CFrame or velocity write happens while the engine carries a walking character.
- Performance: per frame, idle on a deck, step costs:
  - one 8-stud raycast;
  - one ancestor walk in shipOf;
  - two FindFirstChild calls;
  - one GetVelocityAtPosition and one ToObjectSpace;
  - a few Vector2 and Vector3 values.
  walkToActive reads only two properties. The ray now runs after the input check, so a walking character costs no ray. Only the local character is processed.
- Cross-system:
  - Every Balance.Deck key DeckFollow reads exists in Studio's Balance (Balance:93-101): FollowMode (151), IdleMoveThreshold (169), GroundRayLength (173), SettledSpeed (145, 186), WalkToArriveStuds (142), MaxSnapStuds (203) and DriftToleranceStuds (206).
  - VoxelParts.shipOf (VoxelParts:58-67) is unchanged. deckOf nil-checks HullRoot.
  - Studio settings: DevComputerMovementMode and DevTouchMovementMode are UserChoice, the default PlayerModule is in use and StreamingEnabled is true. Real players can reach Click to Move, and DeckFollow covers it either way: the input check (169) if the PlayerModule drives it by move vector, the walk-to tracking if it uses Humanoid:MoveTo.
- Conventions:
  - `--!strict` is line 1 of both scripts, and there is no wait, spawn or delay.
  - Every tunable is in Balance.Deck. The one literal, 8, is a named engine constant with its reason (27-29).
  - Module state is typed and uses `_leading` names: `_lockShip: Model?`, `_lockOffset: CFrame?`, `_watchedHumanoid: Humanoid?`, `_humanoidConnections: { RBXScriptConnection }`. The UPPER_SNAKE constant `STANDING_STATES` is typed `{ [Enum.HumanoidStateType]: boolean }`.
  - Every function is annotated. The early-return nil checks (156, 179, 196) narrow the optionals for strict mode.
  - The Foreman gate is clean, including Selene and StyLua.
- Not confirmed (each needs a play session; for roblox-playtester / computer-player):
  (a) Under way (all runtime numbers so far are from a moored ship):
    - the step-6 deck test stays under 1.0 stud over 10 s;
    - every Under-way walk leg returns `ok` (scripter checks c, d).
  (b) After a WASD walk, and after a completed MoveTo, standing still holds (scripter check e). If the slide lasts several seconds after a walk ends, read Humanoid.WalkToPoint, WalkToPart and MoveToFinished on the Client. The only way the lock stays off is a WalkTo* change after the walk ended.
  (c) character_navigation to HelmPedestal on the moored ship arrives (scripter check f). The Under-way chunk's Part goal for HelmPedestal is the part's centre, inside the solid pedestal, so the engine never reaches it. The lock stays off until the engine's MoveTo timeout. That is expected, and step 7 seats the player anyway.
  (d) Click to Move: with `UserGameSettings.ComputerMovementMode = ClickToMove` on the Client, a click on a deck point of a moving ship walks there, and the character holds still after arrival.
  (e) Two older behaviours for the playtester to look at (neither is new; the old snap restored the full offset the same way):
    - A keyboard stop on a moving deck takes the lock on the first idle frame, before the humanoid has fully stopped against the deck. A snap of up to one frame of travel can follow (about 0.27 studs at WalkSpeed 16).
    - Each snap also restores the locked heading, which a shift-lock or first-person player may see as a one-frame twitch.
    Watch a WASD stop and a shift-lock idle while under way. If either is visible, it is a spec question for the architect (lock only below SettledSpeed horizontally; keep `current.Rotation`), not a defect of this change.
  (f) Strict analysis: Studio's Script Analysis window is not visible through the MCP. Runtime is unaffected either way.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

Note for the Game Master:
- ServerStorage.AgentHelpers (GameStateBridge, AgentControl) is installed in the place now. It is expected for step 6, but step 8 must remove it; it becomes HIGH at staging, not now.
- The architect's update to the DeckFollow spec and the Deck rows is already queued as the scripter's LOW #1.
- Bug #8's four Balance.Ui rows are still absent, because this round was scoped to change nothing else.

VERDICT: PASS
