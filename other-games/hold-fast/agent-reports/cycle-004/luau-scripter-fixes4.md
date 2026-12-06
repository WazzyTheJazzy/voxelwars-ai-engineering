=== SCRIPTER REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-scripter-fixes4.md
Architecture: gamemaster/architecture.md (cycle-4 revision; read in passes: "Cycle 4" 210-240, Service Architecture 328-720, Data Flow and Config 837-996, UI Brief 1548-1575, Script Modifications "Cycle 4" 1602-1632)
Mode: B targeted fixes (M1 fix round, step 2: bugs #14 CRITICAL, #10 HIGH, #11 MEDIUM, #13 LOW), implementing Script Modifications "Cycle 4"
Task: Balance rows; Main collision groups and character hook; BoardingService bindCharacter, lag-tolerant isAboard and inReach; HelmService three-step deferred helm exit; ShipController measured Speed; DeckFollow local collision; SailColumn and ReturnButton moved.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 156 -> 163 lines). Added three rows, typed like their neighbours (plain numbers with a comment line): Helm.ExitRetrySeconds = 0.5, Boarding.LagLeadSeconds = 0.6 and Boarding.AboardGraceSeconds = 1. Every existing row is unchanged. [surgical, multi_edit, 2 edits]
- ServerScriptService.Main (Script, 120 -> 157 lines):
  - Registers Ships, Gangplanks, Characters and LocalCharacter idempotently. It checks IsCollisionGroupRegistered first and wraps RegisterCollisionGroup in pcall.
  - Sets three pairs non-collidable: Ships/Gangplanks, Ships/Ships, and the new Characters/Ships.
  - onPlayerAdded connects player.CharacterAdded to BoardingService.bindCharacter (under pcall), binds a character that already exists, then runs the existing spawnFor, reset and start calls.
  - The connection is kept per player in `_characterAdded` and disconnected in PlayerRemoving.
  - onPlayerAdded also returns early for a player who has already left (`player.Parent ~= Players`), so a late `task.spawn` can never leave a connection that nothing drops.
  [rewrite, whole Source in one execute_luau]
- ServerScriptService.Services.BoardingService (ModuleScript, 382 -> 483 lines):
  - New `leadPoint(position, deckPart)` = `position + deckPart:GetVelocityAtPosition(position) * Boarding.LagLeadSeconds`.
  - `inReach` passes when the root or its lead point is within `maxDistance + Prompts.ServerSlackStuds`. An Anchored holder (the bollards) tests the root only, so it is unchanged.
  - `isAboard` works in three steps:
    1. The seated rule is first and unchanged.
    2. Standing: `ShipMath.inBox(AboardVolume, root)` or `inBox(AboardVolume, leadPoint(root, HullRoot))`.
    3. Any true result records `(ship, now)` per player. It reuses the record table, because countAboard runs every Heartbeat. A false result still returns true for that ship while `now - at <= Boarding.AboardGraceSeconds` and root Y >= `World.SeaLevelY + Tutorial.OverboardY`. There is no grace in the water.
  - New `bindCharacter(character)` sets `CollisionGroup = "Characters"` on every BasePart now and on each one added later (DescendantAdded). Its connections, per character, are dropped when the character leaves the DataModel (AncestryChanged), on Destroying, and in `clear(player)`.
  - `clear(player)` also drops the grace record.
  - `unbindShip` drops every grace record that points at the despawned ship.
  - getCharacter, countAboard, boardTo, the aboard loop, the prompt handlers and Ship_ReturnRequest are byte-identical.
  [rewrite: one execute_luau that applied 6 unique plain-find replacements to the read Source and assigned the whole Source once, after a hash check that Studio still held the Source I had read]
- ServerScriptService.Services.HelmService (ModuleScript, 376 -> 411 lines), bug #10. The unreviewed synchronous `placeAtHelmExit` and its call are gone (Studio grep finds 0 hits). They are replaced by the spec's single deferred thread:
  - `releaseHelm(ship, true)`, called only from onOccupantChanged when the claimed helmsman leaves the seat, calls `beginHelmExit(ship, player, humanoid)`.
  - That is one `task.defer`: one `tryHelmExit` now, then one per `RunService.Heartbeat:Wait()`, until `Balance.Helm.ExitRetrySeconds` has passed.
  - `tryHelmExit` returns:
    - "wait" while `humanoid.SeatPart ~= nil` or `root.AssemblyRootPart ~= root` (the SeatWeld still joins the character to the ship);
    - "done" with no placement when the player has left (`Parent ~= Players`), the same Humanoid has been claimed at this helm again, the character guard fails, the Humanoid is not the one that sat, the state is Dead, or the character is not in Workspace;
    - "done" after a guarded hand-back only when the ship or its HullRoot is gone;
    - otherwise it places and hands back in the same step (see below) and returns "done".
  - Placing uses `exit = HullRoot.CFrame * CFrame.new(Helm.ExitOffset + Vector3.new(0, standHeight, 0))`, then `character:PivotTo(exit)`, then `root.AssemblyLinearVelocity = HullRoot:GetVelocityAtPosition(exit.Position)`, then `handBackNow(player)`.
  - standHeight is placeAtHelmExit's math, moved into `standHeightOf`: HipHeight + root.Size.Y / 2, plus the Left Leg height on R6.
  - On timeout it calls `handBackNow` only, which acts only if the root heads its own assembly, so no placement happens and the ship is never handed to a client. It warns once: one line per failed exit, never one per retry.
  - `handBackNow` holds the round-1 guards verbatim (player.Parent, root.Parent, IsDescendantOf(workspace), `root.AssemblyRootPart == root`, CanSetNetworkOwnership, pcall(SetNetworkOwner)). The exit calls it directly, with no nested task.defer.
  - `handBack` is now `task.defer(handBackNow, player)`. Every other release still uses it: death, CharacterRemoving, PlayerRemoving (clear), ship despawn (unbindShip) and the refused-Sit undo. None of these place the character.
  - Kept: `_helmWatch`, stopHelmWatch, and claimHelm's Died and CharacterRemoving handler, which releases the claim before emptying the seat, as built and as the spec says.
  - onHelmPrompt, onHelmCommand (including its rate limit and validation), bindShip, unbindShip, clear and init are unchanged apart from two comments.
  [rewrite, whole Source in 3 execute_luau chunks]
- ServerScriptService.Services.ShipController (ModuleScript, 360 -> 364 lines), bug #13. publishMotion now writes `Speed = (HullRoot.AssemblyLinearVelocity * HORIZONTAL).Magnitude`, where `HORIZONTAL = Vector3.new(1, 0, 1)`. It still publishes at Ship.AttributeHz and at attach. Motion, the commanded `state.speed` and the MotionMode warning are unchanged. [surgical, multi_edit, 2 edits]
- StarterPlayer.StarterPlayerScripts.DeckFollow (LocalScript, 225 -> 290 lines), the bug #14 local collision block:
  - `watchLocalGroup(character)` sets `CollisionGroup = "LocalCharacter"` on every BasePart of the local character and watches DescendantAdded and DescendantRemoving.
  - Each part re-asserts the group on `GetPropertyChangedSignal("CollisionGroup")`. It writes only when the value differs, so there is no loop.
  - Connections are per part in `_groupConnections`, plus the character's own two. They are all dropped on the next CharacterAdded, and a removed part drops its own.
  - onCharacterAdded calls it first. It already runs at once for a character that exists at load, and it runs in every FollowMode.
  - The IdleLock is untouched. The text from `local DOWN` to the end of `step` is byte-identical to the round-4 reviewed file (djb2 2367785938 before the edit; 7365 identical bytes compared).
  - The header comment now describes both jobs.
  [surgical: one execute_luau with 4 unique plain-find insertions after a hash check, then one multi_edit with 2 edits that tidied the IsA refinement]

UI instance properties (no script change, because HudController never sets either position; Studio grep finds no UDim2 in it):
- StarterGui.ShipHud.HelmPanel.SailColumn: Position (0.02,0.20) -> (0.72,0.20). Size stays (0.11,0.42).
- StarterGui.ShipHud.ReturnButton: Position (0.02,0.12) -> (0.41,0.46), Size (0.16,0.12) -> (0.18,0.13).
- Both now sit outside the two CoreGui corners (x < 0.30 with y < 0.45, and x > 0.80 with y < 0.12). SailColumn spans x 0.72-0.83, clear of AnchorButton at x 0.86. ReturnButton spans y 0.46-0.59, above ActionButton at y 0.62. UIAnimations reads no Position, so its hover and press effects are unaffected.

REMOTES:
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number, a row index into Content.HelmCommands) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.HelmService. The handler is unchanged: RateLimiter first, typeof, integer, range, character guard, SeatPart, seat and claim state. LeaveHelm still only destroys the SeatWeld; the Occupant handler runs the helm exit.
- Ship_ReturnRequest (RemoteEvent, client->server, payload: none) fired by StarterGui.ShipHud.HudController (ReturnButton), handled by ServerScriptService.Services.BoardingService. The handler is unchanged. It now sees the lag-tolerant isAboard.
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number, arg: number?) fired by BoardingService and HelmService, handled by StarterGui.ShipHud.HudController. Unchanged.
- No remote was added or removed.

INTERFACE CONTRACT:
- N/A (mode B). The contract is the spec's:
  - collision groups Characters (server, every character part) and LocalCharacter (each client, its own character only);
  - Characters/Ships non-collidable;
  - LocalCharacter keeps every default, so it collides with Ships.

INSTANCES CREATED:
- None. Main registers the collision groups at runtime. They already exist in the Edit place (the world-builder's work): Default, Ships, Gangplanks, Characters, LocalCharacter; non-collidable Ships/Ships, Gangplanks/Ships and Characters/Ships. Two existing GuiObjects had properties changed (above).

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #14 [CRITICAL] Main, BoardingService, DeckFollow, Balance. On the server, character parts join Characters, which never collides with Ships. Each client keeps its own character in LocalCharacter, which does collide with Ships. isAboard and inReach test the lead point, and a positive aboard read holds for Boarding.AboardGraceSeconds while the root is above the water line.
  VERIFIED: the Studio Sources match the gate-checked scratch files byte for byte (Main 6612 B, djb2 3163133240; BoardingService 16436 B, djb2 942229552; DeckFollow 11802 B, djb2 1453872251; Balance 4343 B, djb2 3629055775). A clone of Balance requires to ExitRetrySeconds=0.5, LagLeadSeconds=0.6 and AboardGraceSeconds=1, and the table is frozen. script_grep finds bindCharacter defined in BoardingService and called only from Main. The collision groups and pairs were read from PhysicsService in Edit.
- #10 [HIGH] HelmService. The three-step helm exit runs in one deferred thread, and the synchronous placeAtHelmExit is removed.
  VERIFIED: the Studio Source matches the scratch file (13792 B, djb2 2380419147, 411 lines). script_read of lines 396-412 ends with `return table.freeze(HelmService)`. script_grep "placeAtHelmExit" finds 0 hits.
- #13 [LOW] ShipController. Speed is measured.
  VERIFIED: the Studio Source matches scratch (11970 B, djb2 2830935710).
- #11 [MEDIUM] ShipHud. SailColumn and ReturnButton are moved.
  VERIFIED: an execute_luau read-back gives SailColumn pos {0.72,0},{0.2,0} size {0.11,0},{0.42,0}. inspect_instance on ReturnButton gives Position {0.41,0},{0.46,0} and Size {0.18,0},{0.13,0}.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Each of the six Studio Sources has the same byte count and djb2 as its gate-checked scratch file. HelmService was written in three chunks, with the length checked between chunks. The tails were read with script_read (HelmService, BoardingService) or execute_luau (DeckFollow). loadstring compiles all six, and line 1 is `--!strict` in each. The 10 unchanged game scripts still have their mirror digests.
- [x] Remote cross-reference: every client fire has a server handler with the same payload, and every handler has a caller (R1). No remote changed; the local remote-audit reports handlers 2, callers 2, 0 findings.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (script_grep "ProcessReceipt": no matches)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler changed. The prompt handlers keep RateLimiter first, then the character guard, then inReach (now lag-tolerant).
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (M1 has no DataStore code)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The only new literals are the collision group names (named constants) and `HORIZONTAL = Vector3.new(1, 0, 1)`, which is an axis mask, not a tunable.
- [x] Instances proved with search_game_tree / inspect_instance: inspect_instance on ReturnButton, an execute_luau read-back of SailColumn, and PhysicsService groups and pairs read in Edit.
- [x] get_console_output clean: 1 line, from my own read-only probe (`SignalBehavior is not a valid member of Workspace`, Script 'AssistantCommand'), not from game code. A throwaway probe Part, never parented and then destroyed, showed that setting an unregistered CollisionGroup name does not throw.
- [x] Local Foreman mirror-gate PASSED on a scratch copy of gamemaster/src-mirror (the 2026-09-25T16:28:09Z mirror) with the six changed files swapped in. The swapped files are byte-identical to Studio now. Results over 16 files: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0; blocking 0. StyLua --check and Selene also ran on the six files directly, and no line is over 100 columns.
- [ ] Type check under --!strict
  There is no luau-analyze on this machine, and Script Analysis is not reachable through the MCP. loadstring compiles all six. The new code uses only typed engine API and the IsA-then-annotate pattern the reviewed code already uses (`local part: BasePart = instance`). The first play boot shows any runtime error.
- [ ] Runtime behaviour
  I started no play session, because the world-builder is working in Edit in parallel and a play session would block its Edit calls. Checks for roblox-playtester and computer-player:
  1. Boot: no Main, BoardingService or HelmService error. On the Server, every part of each character has CollisionGroup "Characters". On the Client, every part of the local character has "LocalCharacter" and keeps it.
  2. Bug #14 regression: SailNotch 0 and anchor up, or StopWhenEmpty engaged, with the player standing near the stern for 10 s. HullRoot moves under 1 stud. With the ship under way at 12 studs/s, AboardShipId never reads "" while the player stands anywhere on deck.
  3. Bug #10: under way, press LeaveHelmButton, then Space. Within Helm.ExitRetrySeconds the root is at ship-local about (3, 8+standHeight, 29.5); a moored exit lands at the same point with relative speed under 1 stud/s; charOwner = player and HullRoot owner = nil; AtHelm false, Helmsman 0; and no "helm exit ... timed out" warning. Death or LoadCharacter at the helm never places at the exit.
  4. Bug #13: a ship pinned on a buoy with sails set reads Speed about 0, and the HUD shows "Speed 0".
  5. Bug #11: at 1651x1153 the SailUpButton and ReturnButton are clickable and not under the chat window.
- Note: Studio still holds ServerStorage.AgentHelpers (GameStateBridge, AgentControl), the Game Master's play-test helpers. I did not touch them. They must be removed before staging.

ISSUES:
#1 [LOW]: Helm exit guards split into "end now" and "wait"; the spec lists them as one set
Location: ServerScriptService.Services.HelmService, tryHelmExit
Expected: the spec's step 1 reads "proceed only once all of these hold", and a timeout warns once.   Actual: only `SeatPart ~= nil` and `root.AssemblyRootPart ~= root` wait for the next Heartbeat. These end the exit at once, with no placement and no warning: a player who left, a failed character guard, a replaced Humanoid, the Dead state, a character out of Workspace, or the same Humanoid re-claimed at this helm. A ship or HullRoot that is gone ends it with a guarded hand-back only. No placement ever happens in a case the spec excludes.
Impact: none for players. A death or respawn during the 0.5 s window no longer produces a spurious "timed out" warning.
Fix: architect — confirm the reading, or name any guard that should wait instead.

#2 [LOW]: The lead point can briefly count a player just aft of a departing ship as aboard
Location: ServerScriptService.Services.BoardingService, isAboard and standingAboard
Expected: per spec, either point inside AboardVolume counts.   Actual: at 12 studs/s the lead point is 7.2 studs ahead (13.2 at 22). A player who steps off the stern onto the pier can read aboard for up to about 0.6 s, plus the 1 s grace. This is the spec's accepted trade-off. It never applies in the water, which is the grace's own rule, and a stopped ship makes both points one.
Impact: AboardShipId and StopWhenEmpty can lag the real exit by at most about 1.6 s. No gameplay effect in M1.
Fix: none needed; noted for the reviewer.

WAITING ON AIDEN:
- None

TOTAL: 6 scripts, 1868 lines
READY FOR REVIEW
