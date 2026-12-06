=== SCRIPTER REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-scripter-fixes2.md
Architecture: gamemaster/architecture.md (read: DeckFollow in Scripts Detail, lines 604-613; Deck rows of Config (Balance), lines 834-838; walkthrough step 6 deck test, line 2030; Under-way walk chunk, lines 1929-1967)
Mode: B targeted fixes
Task: Fix bug #9 [HIGH]: DeckFollow freezes MoveTo walking on a deck and holds landing characters above it. Change nothing else.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- game.StarterPlayer.StarterPlayerScripts.DeckFollow (LocalScript, 120 -> 225 lines) — #9, all 4 fix points. (1) Walking now means MoveDirection input OR an active walk-to. The walk-to is tracked from Humanoid WalkToPoint/WalkToPart changes and ended by MoveToFinished. (2) The lock is taken only while the character is standing and has settled vertically on the deck. (3) Drift is measured and corrected in deck-local X/Z only. Height and vertical velocity stay with physics. (4) The MaxSnapStuds re-lock, the ship-keyed lock, RespectCanCollide, the raycast, deckOf, characterParts and onCharacterAdded's filter are unchanged. [rewrite]
- game.ReplicatedStorage.Shared.Config.Balance (ModuleScript, 149 -> 153 lines) — added 2 Deck rows, each with a one-line comment: `WalkToArriveStuds = 1.5` (the walk-to arrival radius) and `SettledSpeed = 1` (studs/s relative to the deck). The five existing Deck rows and every other line are unchanged. [surgical]
  (Line counts are newline-terminated mirror lines. Studio `Source:split("\n")` gives one more: 121 -> 226 and 150 -> 154.)

REMOTES:
- None (no remote added, changed or removed; remote-audit still sees handlers 2, callers 2)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None. One Edit-mode probe built DeckFollowProbeRig and DeckFollowProbeTarget with the parent left nil, then destroyed both in the same chunk. They were never in the DataModel. The probe established that `Humanoid:MoveTo(worldPoint, part)` stores WalkToPoint in the part's space. Its output was `WalkToPoint=(-5,0,6)` and `part.CFrame * WalkToPoint = (10,0,5)`, the world point sent. Repeating the call with the same arguments fired the change signal again (count 2 -> 3).

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #9 [HIGH] game.StarterPlayer.StarterPlayerScripts.DeckFollow — what changed in step() and its helpers:
  - Fix 1, walking includes walk-to:
    - `watchHumanoid` connects `GetPropertyChangedSignal("WalkToPoint")`, `("WalkToPart")` and `MoveToFinished` once per Humanoid. It is called from step(). `unwatchHumanoid` disconnects them on CharacterAdded and before rebinding to a new Humanoid.
    - `walkToActive` is true when all of these hold: the last change is under `MOVE_TO_TIMEOUT_SECONDS = 8` old, and MoveToFinished has not fired since. The 8 is the engine's MoveTo window, a named constant because it is not a tunable.
    - It also needs one of: the goal is more than `Deck.WalkToArriveStuds` away horizontally, or the goal is inside that radius and the root still moves across the deck at `Deck.SettledSpeed` or more.
    - The goal is `WalkToPart.CFrame * WalkToPoint` when WalkToPart is set, otherwise WalkToPoint.
    - Why the inside-radius clause: it stops the lock pinning a character 1.5 studs short of a goal the engine would reach more closely. Without it, ClickToMove could stall at every waypoint.
    - A MoveToFinished that arrives in the same PreSimulation frame as a new goal is ignored. ClickToMove issues its next waypoint from that same event, so without this guard the new walk could be marked finished at once. `_frame` counts PreSimulation steps for this check.
  - Fix 2, settled before locking: the lock is cleared, and step() returns, unless both of these hold:
    - `humanoid:GetState()` is in `STANDING_STATES` (Running, RunningNoPhysics, Landed). This whitelist also excludes Freefall, Jumping, FallingDown and Seated, plus Climbing, Swimming and Ragdoll.
    - `|rootVelocity.Y - deckVelocity.Y| < Deck.SettledSpeed`, where `deckVelocity = hullRoot:GetVelocityAtPosition(root.Position)`.
  - Fix 3, horizontal only:
    - `current = hullRoot.CFrame:ToObjectSpace(root.CFrame)`.
    - `drift = Vector2.new(offset.X - current.X, offset.Z - current.Z).Magnitude`.
    - The snap is `root.CFrame = hullRoot.CFrame * CFrame.new(offset.X, current.Y, offset.Z) * offset.Rotation`. X, Z and heading come from the lock; the deck-local Y comes from physics.
    - Then `root.AssemblyLinearVelocity = Vector3.new(deckVelocity.X, rootVelocity.Y, deckVelocity.Z)`.
    - "The deck's" velocity is now taken at the character's position with GetVelocityAtPosition, not HullRoot's centre-of-mass velocity. It is the same value on a ship that is not rotating, and it adds the turn and rock term on one that is.
  - Fix 4, unchanged: the MaxSnapStuds re-lock (now also horizontal), `_lockShip` keyed by ship, `RespectCanCollide = true`, the ray, deckOf, characterParts, FollowMode "Engine" and the header's ownership note. The MoveDirection test now runs before the raycast. It still clears the lock and returns, so the outcome is the same.
  — VERIFIED:
  - Before writing, the Studio Source matched the reviewed mirror exactly (djb2 258613238, 4300 bytes).
  - The new Source was built in a scratch copy of the mirror and passed StyLua, Selene and the full Foreman gate there.
  - One execute_luau call assembled 2 chunks, split at the deckOf / onWalkToChanged boundary. It checked the hash before setting Source and returned `WRITTEN bytes=9369 lines=226 djb2=2367785938`, byte-identical to the gate-checked file.
  - script_read: lines 1-10 start with `--!strict` and the new header; lines 195-226 end with `RunService.PreSimulation:Connect(step)` and a trailing newline.
  - The old lines `local expected = hullRoot.CFrame * offset`, `root.CFrame = expected` and `root.AssemblyLinearVelocity = hullRoot.AssemblyLinearVelocity` are gone.
- #9 support, game.ReplicatedStorage.Shared.Config.Balance — one multi_edit, applied after the Studio Source matched the mirror (djb2 2465862010). — VERIFIED:
  - Studio djb2 3112910418, 3709 bytes, identical to the gate-checked scratch file.
  - Lines 92-103 show the 7 Deck rows.
  - A `require` of a Clone in Edit loads and is frozen. It returns `FollowMode=IdleLock Drift=0.05 MaxSnap=3 Ray=8 Idle=0.1 WalkToArrive=1.5 Settled=1`.
  - `script_grep "Balance%.Deck"`: only DeckFollow reads the section.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1 (DeckFollow: 226 split lines, the same as sent, with a matching hash; Balance: 154 split lines with a matching hash. `--!strict` is line 1 of both.)
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1) (no remotes touched; remote-audit: handlers 2, callers 2, 0 findings)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (script_grep "ProcessReceipt": no matches; M1 sells nothing)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3) (no remote handler touched. The new listeners are engine signals on the local Humanoid and take no network input.)
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (M1 has no DataStore)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2) (new tunables are in Balance.Deck. The only new literals are the engine's 8 s MoveTo window, a named constant, and the Humanoid state whitelist.)
- [x] Instances proved with search_game_tree / inspect_instance (no instances created. execute_luau confirmed DeckFollow is a LocalScript under StarterPlayer.StarterPlayerScripts and Balance is a ModuleScript.)
- [x] Local Foreman mirror-gate: PASSED on scratchpad/hfc-deck, which is gamemaster/src-mirror (mirrored 2026-09-25T15:22:04Z) plus the two changed files, run 2026-09-25T16:15Z. 16 files: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0; blocking 0. No line in either file is over 100 columns.
- [ ] get_console_output clean
  One error line, from my own probe chunk: `SignalBehavior is not a valid member of Workspace` (Script 'AssistantCommand', line 2). It is not from a game script; details under ISSUES #2. My writes added no lines.
- [ ] Strict type check
  No luau-analyze or luau-lsp exists on this machine, and Studio's Script Analysis is not reachable through the MCP. StyLua and Selene parse the file cleanly. Every new expression uses a typed engine API (GetState, GetVelocityAtPosition, CFrame.Rotation, WalkToPart as `BasePart?` narrowed by `if`). The play session's first boot shows any strict error.
- [ ] Runtime behaviour of #9
  I cannot play-test. These checks remain for roblox-playtester / computer-player:
  (a) With the ship moored, a server `Humanoid:MoveTo(target, HullRoot)` on the main deck moves the character several studs in 3 s. Before this fix it moved 0.08.
  (b) After landing on the main deck, the root settles at ship-local Y about 8.6, not 10.6.
  (c) Walkthrough step 6 deck test: stand still 10 s under way right after the Under-way walk. The deck-local change stays under 1.0 stud.
  (d) Every Under-way walk leg reports `ok`. That shows the lock does not pin the character inside the 1.5-stud arrival radius.
  (e) After a keyboard (WASD) walk on deck, standing still still holds position (the step 6 drift test done after a WASD walk).
  (f) character_navigation to HelmPedestal on the moored ship now arrives.

ISSUES:
#1 [LOW]: Architecture does not yet describe the new Deck rows or the horizontal-only lock
Location: gamemaster/architecture.md lines 604-613 (DeckFollow) and 834-838 (Config (Balance) Deck rows)
Expected: the spec and Config table match the code.   Actual: Config lists 5 Deck rows, and the code now reads 7 (`Deck.WalkToArriveStuds = 1.5`, `Deck.SettledSpeed = 1`). Step 3 of the DeckFollow spec still says `root.CFrame = expected` and `AssemblyLinearVelocity = deck.AssemblyLinearVelocity`, with idle meaning MoveDirection only.
Impact: none for players. A future rebuild from the blueprint would bring bug #9 back.
Fix: architect — add the 2 Deck rows to the Config table (both read by DeckFollow) and rewrite the DeckFollow step 3 bullets. The new rules: idle = no input and no active walk-to; lock only while standing and settled; correct deck-local X/Z only, keep Y and vertical velocity.

#2 [LOW]: One error line in the Edit output log from a probe chunk (informational)
Location: Studio output log, Script 'AssistantCommand' line 2
Expected: no errors.   Actual: `SignalBehavior is not a valid member of Workspace "Workspace"`. My first probe chunk read `workspace.SignalBehavior`, which plugin security cannot read. The chunk stopped on its first line, so it created nothing.
Impact: none. It is not a game script.
Fix: Game Master — optionally add a gotcha to luau-notes: "`workspace.SignalBehavior` cannot be read at plugin security", next to the Lighting.Technology note.

#3 [LOW]: The walk-to tracking relies on two engine behaviours that only a play session can confirm
Location: StarterPlayer.StarterPlayerScripts.DeckFollow, onWalkToChanged / onMoveToFinished / walkToActive
Expected: (i) WalkToPoint/WalkToPart replicate to the owning client on a server MoveTo; the Game Master's diagnostic observed this. (ii) The engine leaves them unchanged when a walk finishes, and keyboard input does not reset them.
Actual: not verifiable in Edit mode. If the engine reset them to a far point at the end of a walk, the lock could stay off for up to 8 s afterwards. MoveToFinished firing on the client shortens this to 0. Runtime checks (c) and (e) would catch it.
Impact: at worst, up to 8 s of the engine's slow slide after a walk ends. That is the pre-IdleLock behaviour, not the freeze.
Fix: roblox-playtester / computer-player — run checks (c) and (e). If (c) fails, read `Humanoid.WalkToPoint` and `WalkToPart` on the Client datamodel right after the walk, then return the result to luau-scripter.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 378 lines
READY FOR REVIEW
