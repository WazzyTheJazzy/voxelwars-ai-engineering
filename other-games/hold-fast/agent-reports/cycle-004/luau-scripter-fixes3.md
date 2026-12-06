=== SCRIPTER REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-scripter-fixes3.md
Architecture: gamemaster/architecture.md (HelmService spec at line 534, Sloop template 1284-1335, walkthrough step 6 at 2024-2030)
Mode: B targeted fixes
Task: fix bug #10 [HIGH]: every helm seat exit now places the character at Balance.Helm.ExitOffset with the deck's velocity before handBack; adds the Balance row Helm.ExitOffset.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ServerScriptService.Services.HelmService (ModuleScript, 327 -> 376 lines) — bug #10. New local placeAtHelmExit(ship, player, humanoid). releaseHelm(ship, leftSeat: boolean?) now reads the seated humanoid before it clears the claim and, only when leftSeat is true, calls placeAtHelmExit synchronously before handBack. onOccupantChanged (the seat emptied while a claim existed, which is where LeaveHelm, Space and the jump button all arrive) is the only caller that passes true. In onHelmsmanGone (Died, CharacterRemoving) releaseHelm now runs before unseat, so the Occupant change that unseat causes finds no claim and never places a dying or removed character. Nothing else changed: handBack, the guards, onHelmCommand, bindShip, unbindShip, clear and init are byte-identical. [rewrite: whole Source via execute_luau in 3 chunks, then 1 multi_edit for the R6 stand height]
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 153 -> 156 lines) — added Helm.ExitOffset = Vector3.new(3, 8, 29.5) plus a 2-line comment. This is the quarterdeck top (y 8) on the starboard side of HelmPedestal, which is the walkthrough's sidestep point. [surgical, multi_edit]

REMOTES:
- Helm_Command (RemoteEvent, client->server, payload: commandIndex: number, a row index into Content.HelmCommands) fired by StarterGui.ShipHud.HudController, handled by ServerScriptService.Services.HelmService. The handler is unchanged. Its LeaveHelm row still only calls unseat(seat), and the placement happens in the Occupant handler that follows.
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex: number) fired by HelmService.notify, handled by StarterGui.ShipHud.HudController. Unchanged.

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #10 [HIGH] ServerScriptService.Services.HelmService + ReplicatedStorage.Shared.Config.Balance — the helm exit now places the character. VERIFIED: see below.
  - What placeAtHelmExit does:
    - Builds exitCFrame = HullRoot.CFrame * CFrame.new(Balance.Helm.ExitOffset + Vector3.new(0, standHeight, 0)).
    - The HullRoot rotation is kept, so the character faces local -Z, the bow.
    - Calls character:PivotTo(exitCFrame), then sets root.AssemblyLinearVelocity = HullRoot:GetVelocityAtPosition(exitCFrame.Position). Same shape as BoardingService.boardTo.
  - Guards. It returns without moving anything unless all of these hold:
    - player.Parent == Players;
    - the ship is in Workspace and has HullRoot;
    - BoardingService.getCharacter(player) passes (character present, Health > 0, root present);
    - that character's Humanoid is the one that sat;
    - Humanoid.SeatPart == nil and GetState() ~= Dead;
    - the character is in Workspace;
    - root.AssemblyRootPart == root. The root must head its own assembly, so a leftover weld can never make PivotTo move the ship.
  - Which exits place the character:
    - Placed: every seat exit (LeaveHelm, Space, the mobile jump), moored or under way, so the helm exit is always the same point.
    - Not placed: death, CharacterRemoving, respawn, PlayerRemoving (HelmService.clear), ship despawn (unbindShip), and the refused-Sit undo in onHelmPrompt. All of these call releaseHelm(ship) without leftSeat.
    - The #1 path is closed twice:
      - onHelmsmanGone now clears the claim before it empties the seat, which covers both Immediate and Deferred signal order.
      - If the engine's own seat-clear on death or removal reaches onOccupantChanged first, the runtime guards refuse it: Health 0 or state Dead, a character out of Workspace, or a replaced Humanoid.
  - One addition beyond the Task's formula. On R15, standHeight = HipHeight + root.Size.Y / 2, exactly as specified. On R6, HipHeight is an offset over the legs, so the Left Leg height is added. The architecture says the avatar type is not pinned (line 702). Without this, an R6 character would be placed with its legs 2 studs inside the Quarterdeck.
  - Read-back:
    - HelmService: Studio Source digest 12251:127710650, 376 lines, `--!strict` on line 1. Identical to the gate-checked scratch file.
    - Balance: digest 3915:258789961, 156 lines, identical to scratch. Requiring a clone of it returns Helm.ExitOffset = 3, 8, 29.5 (Vector3), and the table is frozen.
    - The script_read tail ends with `return table.freeze(HelmService)`. placeAtHelmExit, releaseHelm and onHelmsmanGone were read back in full.
    - script_grep: releaseHelm(ship, true) appears only in onOccupantChanged; the four other calls have no leftSeat.
    - The other 14 game scripts have the same digests as the mirror dated 2026-09-25T16:28:09Z.
  - Exit-point geometry, checked against ServerStorage.ShipTemplates.Sloop in HullRoot space:
    - Floor under (3, 29.5): the Quarterdeck union, top 8.00.
    - No colliding part overlaps a character body box at x 1.5..4.5, y 8.05..13.5, z 28.9..30.1. This clears HelmPedestal (x -1..1, z 26..28), HelmSeat (x -1..1, y 8..9, z 28.5..30.5), the stern rails and SternLantern.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). Helm_Command's handler is unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A (no DataStore code in M1)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). The exit point is Balance.Helm.ExitOffset, and the stand height comes from the live Humanoid and rig.
- [x] Instances proved with search_game_tree / inspect_instance. No instances were created. The exit point was checked against the Sloop template's parts with execute_luau (see FIXES APPLIED).
- [x] get_console_output clean: 1 line, and it came from my own read-only probe (`SignalBehavior is not a valid member of Workspace`, Script 'AssistantCommand'). Nothing is from game code; no module error after either write.
- [x] Local Foreman mirror-gate PASSED, run 2026-09-25T17:22Z. Scope: a scratch copy of gamemaster/src-mirror (mirrored 2026-09-25T16:28:09Z) with the two changed files swapped in, byte-identical to Studio now. Results over 16 files: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0; blocking 0. StyLua --check and Selene also ran on both files directly, with 0 errors and 0 warnings. No line is over 100 columns.
- [ ] Type check under --!strict
  No luau-analyze exists on this machine, and Studio Script Analysis is not reachable through the MCP. StyLua and Selene parse the file cleanly. Every new expression uses typed engine API: Humanoid:GetState, RigType, HipHeight, AssemblyRootPart, Model:PivotTo, BasePart:GetVelocityAtPosition. The play session's first boot shows any strict error.
- [ ] Runtime behaviour. I cannot start a play session. Checks for the Game Master or computer-player, with the ship under way at 12 studs/s (SailNotch 1, AnchorDown false) and the player at the helm:
  1. Click LeaveHelmButton (Helm_Command LeaveHelm). Within 1 s, expect:
     - the root at ship-local ≈ (3, 11.6, 29.5): x 3±0.5, z 29.5±0.5, y = 8 + HipHeight + root half, which was 11.6 on the play-test avatar;
     - Humanoid state Running (or Landed, then Running), never a lasting Freefall, and SeatPart nil;
     - AtHelm=false and ship Helmsman=0;
     - AboardShipId = "Ship_<UserId>" at every read, never "";
     - charOwner = the player and HullRoot:GetNetworkOwner() = nil.
  2. Stand still 5 s after (1). The deck-local position moves < 1 stud, and AboardShipId stays set.
  3. Retake the helm (E at HelmPedestal; the exit is inside its 10-stud reach) and press Space. Expect the same results as (1) and (2).
  4. Moored or anchored (Speed ≈ 0): LeaveHelm puts the character at the same point, with no fling (root speed relative to the deck < 1 stud/s).
  5. Death at the helm (Server: Humanoid.Health = 0): the character is NOT moved to the exit, AtHelm=false, Helmsman=0, and it respawns at HarborSpawn. The same holds for player:LoadCharacter() at the helm: the new character appears at the spawn, not at the exit.
  6. Server console: no HelmService error or warning through 1-5.
  Server snippet (execute_luau, Server) for 1-4:
  `local p = game.Players:GetPlayers()[1]; local hr = workspace.Ships["Ship_" .. p.UserId].HullRoot; local root = p.Character.HumanoidRootPart; local l = hr.CFrame:PointToObjectSpace(root.Position); local o = root:GetNetworkOwner(); return string.format("local=(%.2f,%.2f,%.2f) state=%s aboard=%s atHelm=%s charOwner=%s hullOwner=%s speed=%.1f", l.X, l.Y, l.Z, p.Character.Humanoid:GetState().Name, tostring(p:GetAttribute("AboardShipId")), tostring(p:GetAttribute("AtHelm")), o and o.Name or "nil", tostring(hr:GetNetworkOwner()), hr.AssemblyLinearVelocity.Magnitude)`
- Note: Studio holds 18 scripts. The two beyond the 16 mirrored ones are ServerStorage.AgentHelpers.AgentControl and GameStateBridge, the Game Master's play-test helpers. I did not touch them. They must be removed before staging.

ISSUES:
#1 [LOW]: The architecture does not describe Helm.ExitOffset or the helm-exit placement
Location: gamemaster/architecture.md, Config (Balance) table (the Helm.PromptMaxDistance row, line 839) and the HelmService section (lines 544-553)
Expected: the Config table has a row `Helm.ExitOffset [M1] | Vector3 | (3, 8, 29.5) | HelmService | where every seat exit stands the character`, and the Occupant bullet says the character is placed there with the deck's velocity before the hand-back.   Actual: neither exists. The code and Balance now carry the row.
Impact: none for players. A later rebuild from the blueprint alone would lose the fix.
Fix: architect (through the Game Master) — add the row and the sentence.

#2 [LOW]: Walkthrough step 8's port-side legs now start by crossing the HelmSeat
Location: gamemaster/architecture.md, PLAY-TEST WALKTHROUGH step 8 (line 2034); Workspace.Ships.Ship_<UserId>.HelmSeat
Expected: the legs start from where LeaveHelm now leaves the character.   Actual: LeaveHelm always leaves the character at starboard (3, ~11.6, 29.5). Step 8's first leg, (-3, 11, 29.5), crosses behind the pedestal over HelmSeat: CanCollide true, 1 stud tall at x -1..1, y 8..9, z 28.5..30.5. It is CanTouch false, so it never seats anyone, and a 1-stud step is the same as the ramp steps, but it is a needless obstacle. Step 6's first leg (3, 11, 29.5) now completes at once, which is harmless.
Impact: the computer-player's step 8 walk may snag on the seat block. No player impact.
Fix: architect or the Game Master — run step 8 as `LEGS = { (3, 11, 24), (0, 8, 14), (-6, 8, 3) }` from the exit, and drop (3, 11, 29.5) from step 6's legs.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 532 lines
READY FOR REVIEW
