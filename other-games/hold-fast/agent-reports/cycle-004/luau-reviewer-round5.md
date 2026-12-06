=== REVIEW REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-reviewer-round5.md
Architecture: gamemaster/architecture.md
Task: Round 5 of cycle 4, the M1 fix round for bugs #14 (CRITICAL), #10 (HIGH), #11 (MEDIUM) and #13 (LOW). Changed: Balance, Main, BoardingService, HelmService, ShipController, DeckFollow, two ShipHud properties, plus the world-builder's collision groups and HelmSeat flags.
Scope: MEDIUM — 6 scripts read in full (1874 lines: Balance 164, Main 158, BoardingService 484, HelmService 412, ShipController 365, DeckFollow 291), 11 integration points checked. Out of scope:
- the 10 unchanged scripts. Their Studio djb2 equals both the 16:28:09Z pre-round snapshot and the 18:30:00Z manifest. Only their call sites into the changed APIs were read (TutorialService 55-164, CourseService:158, the Speed readers in HudController and ShipVisuals);
- ServerStorage.AgentHelpers (GameStateBridge, AgentControl): Studio-only play-test tooling, not game code. It must be removed before step 8.
Completeness: every in-scope script was read to its last line, and the counts match.
- The Studio djb2 of all 16 game scripts equals the 18:30:00Z mirror manifest, so the mirror line numbers cited here are Studio Source lines. HelmService 86-176 was re-read from Studio with script_read.
- Each changed script was diffed against the pre-round snapshot. DeckFollow was diffed against the round-4 PASS file itself (9369 B, djb2 2367785938, the hash the round-4 report records). No changed line went unseen.
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: A hand-back that fails after the helm-exit placement is silent
Location: ServerScriptService.Services.HelmService:90-104 and :154-157   (mirror: ServerScriptService/Services/HelmService.luau:90, :156)
Expected: every way the helm exit can fail leaves one console line (the spec says "Warn once").
Actual: after PivotTo and the velocity write, handBackNow's CanSetNetworkOwnership guard or the pcall'd SetNetworkOwner can fail, and nothing is logged.
Impact: none expected. At that point every guard already holds unless something anchors the character. But since this round, a character left server-owned is in Characters, which never collides with Ships on the server. It would sink through the quarterdeck while its player's input does nothing, and no log line would say why.
Fix: luau-scripter — at the next touch of HelmService, make handBackNow return whether it handed back, and warn in tryHelmExit when a placed character was not handed back. handBack's task.defer and the other two calls ignore the result.
Current code:
```lua
local function handBackNow(player: Player)
	local character = player.Parent and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		player.Parent
		and root
		and root:IsA("BasePart")
		and root.Parent
		and root:IsDescendantOf(workspace)
		and root.AssemblyRootPart == root
		and root:CanSetNetworkOwnership()
	then
		pcall(root.SetNetworkOwner, root, player)
	end
end
```
```lua
	parts.character:PivotTo(exitCFrame)
	root.AssemblyLinearVelocity = hullRoot:GetVelocityAtPosition(exitCFrame.Position)
	handBackNow(player)
	return "done"
```
Replacement code (complete function or block, paste as-is):
```lua
local function handBackNow(player: Player): boolean
	local character = player.Parent and player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if
		player.Parent
		and root
		and root:IsA("BasePart")
		and root.Parent
		and root:IsDescendantOf(workspace)
		and root.AssemblyRootPart == root
		and root:CanSetNetworkOwnership()
	then
		local handedBack = pcall(root.SetNetworkOwner, root, player)
		return handedBack
	end
	return false
end
```
```lua
	parts.character:PivotTo(exitCFrame)
	root.AssemblyLinearVelocity = hullRoot:GetVelocityAtPosition(exitCFrame.Position)
	if not handBackNow(player) then
		-- Still server-owned; Characters never collide with Ships here, so it would sink.
		warn("HelmService: the helm exit for " .. player.Name .. " placed, not handed back")
	end
	return "done"
```

#2 [LOW]: The helm-exit spec says "proceed only once all of these hold", but as built only two guards wait (the scripter's LOW #1)
Location: gamemaster/architecture.md:609-631 (HelmService, helm exit, step 1); code at ServerScriptService.Services.HelmService:130-151
Expected (literal spec): wait for every guard, then time out with a warning and a guarded hand-back.
Actual:
- The exit waits only while `humanoid.SeatPart ~= nil or root.AssemblyRootPart ~= root` (:149).
- It ends at once, unplaced and silent, when any of these holds: the player left, the same Humanoid re-claimed this helm, the character guard fails, the Humanoid is not the one that sat, the state is Dead, or the character is outside Workspace (:131-142).
- If the ship or its HullRoot is gone, it runs a guarded hand-back and ends (:144-146).
Judgement: acceptable; no code change. None of these terminal conditions can clear again inside the 0.5 s window. A departed player, a Dead or health-0 Humanoid, a replaced Humanoid and a removed character stay that way, and a re-claimed Humanoid must stay server-owned. Waiting would only turn each case into a spurious "timed out" warning after 0.5 s, followed by a handBackNow that does nothing or is not needed (a respawned character already belongs to its player). The spec's own line 631 ("Not placed: death, CharacterRemoving, respawn, PlayerRemoving, ship despawn and the refused-Sit undo") is met.
Impact: none for players. The risk is that a later scripter "fixes" the code to match the literal wording.
Fix: architect — reword step 1 as two sets: (a) wait while `humanoid.SeatPart ~= nil` or `root.AssemblyRootPart ~= root`; (b) end at once, unplaced and without a warning, when the player left, the guard fails, the Humanoid is not the one that sat or is Dead, the character is out of Workspace, or the same Humanoid re-claimed this helm. A gone ship or HullRoot hands back under the guard and ends. No code change.

KID SAFETY:
- Paid grants: no purchases in place. The mirror grep (byte-identical to Studio) finds 0 `ProcessReceipt`, 0 `PurchaseFinished` and 0 `Prompt*Purchase`.
- ProcessReceipt count: 0, no products sold (Studio script_grep "ProcessReceipt": no matches).
- PolicyService: not applicable. M1 has no paid random items and no trading.
- Free text between players: none. No TextBox in the place: an execute_luau scan of game:GetDescendants finds 0. The changed scripts touch no UI text.
- Client-supplied amount/reward/position/outcome: none. Only two remotes are client-fired, and both are unchanged:
  - Helm_Command(commandIndex: unknown) takes an integer index into Content.HelmCommands, range-checked (HelmService:303-313);
  - Ship_ReturnRequest() takes nothing.
  The new collision, aboard and exit code takes no client input at all.

VERIFIED CORRECT:
- Security (point 1: does anything on the server still depend on character-ship contact?): nothing does.
  - The mirror grep finds no Touched, GetPartsInPart, GetPartBoundsIn*, Raycast, Spherecast, Blockcast, Shapecast or GetTouchingParts in any server file.
  - The only raycast is DeckFollow:180, on the client. It uses the default RaycastParams group, which still collides with Ships.
  - Every server test is geometric: AboardVolume inBox (BoardingService:136-140), distance in inReach (:117-127), and the HullRoot-in-gate test (CourseService:158).
  - Seating is Seat:Sit, and HelmSeat is CanTouch false.
- Security (point 1: can the server simulate a character in Characters over a ship?): only while the character is server-owned, from Sit to hand-back.
  - While welded, the character is part of the ship's assembly, so it has nothing to collide with.
  - In the success path, placement (:154-155) and SetNetworkOwner(player) (:156 → :102) run in one resumption with no yield. No physics step ever sees a free, server-owned character.
  - A free, server-owned window could exist only if SeatPart outlived its SeatWeld: during the "wait" frames the placement then overwrites any sink, and at the timeout the root is handed back unplaced. The engine clears the two together (see Not confirmed 7). The other case is #1's silent failure.
  - boardTo (BoardingService:179-192) moves a client-owned character, which the server never simulates. Its owner lands it in LocalCharacter, which collides with Ships.
- Security (the collision matrix in the Edit place):
  - Groups: Default, Ships, Gangplanks, Characters, LocalCharacter.
  - Non-collidable pairs: exactly Ships/Ships, Gangplanks/Ships and Characters/Ships. LocalCharacter collides with every group.
  - All 158 Sloop BaseParts are in Ships.
  - A client can regroup its own parts only locally; the server keeps Characters. So no client can push, stop or block a hull on the server, and a local "noclip" is no new capability.
- Security (point 2: the helm exit never hands the ship to a client):
  - handBackNow requires `root.AssemblyRootPart == root` (:99). The template HullRoot has RootPriority 127, so a welded character never heads the ship's assembly.
  - The timeout (:169) and the ship-gone path (:145) call the same guarded function.
  - The warning fires once per failed exit (:170), never once per retry.
- Security (point 3: can isAboard's lead and grace be abused?): not beyond what a client already has.
  - A standing character's position is client-authoritative, so anyone can already stand their copy inside their own AboardVolume.
  - The grace adds at most Boarding.AboardGraceSeconds after a real positive read, and never below the waterline (:166). The record is per player and per ship, and unbindShip and clear drop it.
  - The lead point cannot reach a swimmer. The template AboardVolume spans ship-local y 5..21, HullRoot rides at sea level (y 0), and the lead is the deck velocity, which is horizontal.
  - CourseService credits only the owner, for their own hull inside a gate out at sea (z ≤ 0), where "off the ship" means in the water.
  - The scripter's LOW #2 (a player on the pier behind a departing stern reads aboard for up to ~1.6 s) is accepted, with no fix. Its only effects:
    - AboardShipId lingers;
    - StopWhenEmpty's 5 s timer starts up to 1.6 s late;
    - Ship_ReturnRequest refuses for up to 1.6 s (it also needs 60 studs of distance or 15 s in the water).
    No reward depends on isAboard in M1.
- Security (point 6): no remote was added. There are 3 RemoteEvents (Helm_Command, Ship_ReturnRequest, Ui_Notify), and RateLimiter is unchanged. `RateLimiter.allow` is still the first statement of all five entry points: HelmPrompt :247, Helm_Command :304, BoardPrompt :278, ClimbPrompt :310, Ship_ReturnRequest :337. The handler bodies are unchanged except that inReach now tolerates lag, and it runs after the rate limit.
- Data: M1 has no DataStore and no profile (Main's header), so there is nothing to save. Balance gains exactly three commented rows (diff): Helm.ExitRetrySeconds 0.5, Boarding.LagLeadSeconds 0.6 and Boarding.AboardGraceSeconds 1. The table is still deep-frozen, and each new row has one reader (HelmService:166, BoardingService:111, BoardingService:165).
- Memory and lifecycle (point 2: races in the helm exit), each checked against tryHelmExit:
  - Re-claim during the window: the same Humanoid at this helm ends the exit (:131). onHelmPrompt refuses a re-claim while SeatPart or Occupant is still set (:257).
  - Death: the exit sees Health 0 or Dead and ends (:134-141). Death at the helm itself never starts an exit, because onHelmsmanGone now releases the claim before unseating (:222-233), so onOccupantChanged:280 finds no claim.
  - Respawn or CharacterRemoving: the Humanoid is not the one that sat, or the character is out of Workspace, so the exit ends. The new character is owned by its player.
  - PlayerRemoving: `player.Parent ~= Players` ends the exit (:131). HelmService.clear finds no claim, because releaseHelm already cleared it.
  - Ship despawn: a guarded hand-back runs (:144-146). unbindShip finds no claim.
  - The thread ends within Helm.ExitRetrySeconds plus one Heartbeat and holds no connection.
- Memory and lifecycle (point 2: the placement math, checked against the template):
  - The Quarterdeck part spans y 5..8, x -10..10, z 18..32, so its top is at y 8. The root goes to y 8 + HipHeight + root.Size.Y/2 (plus Left Leg on R6), which is the standing root height on both rigs.
  - `CFrame.new(offset)` keeps HullRoot's rotation. HullRoot's LookVector is -Z, which is the bow, so the character faces the bow.
  - The velocity is `HullRoot:GetVelocityAtPosition(exit)`, which includes the turn.
  - No collidable part lies in the column x 1..5, y 8..14, z 20..31. That column covers the owner's view up to 8.4 studs forward at 22 studs/s.
  - The exit point is inside AboardVolume, so isAboard reads true at once.
  - HelmSeat is CanCollide, CanQuery and CanTouch false and Massless in the template.
- Memory and lifecycle (the new tables):
  - Main `_characterAdded[player]` is disconnected in onPlayerRemoving (:139-143). onPlayerAdded returns early for a player already gone (:121), so no connection is ever orphaned.
  - BoardingService `_characterConnections[character]`:
    - bindCharacter is idempotent (:214);
    - the entry is dropped when the character leaves the DataModel or is destroyed (:222-229), and in clear (:457-460).
  - `_aboardGrace[player]`:
    - dropped in clear (:456) and, per ship, in unbindShip (:445-449);
    - a refresh reuses the record (:156-157), so countAboard, which runs every Heartbeat, allocates nothing.
- Memory and lifecycle (point 5, DeckFollow):
  - No loop: assertLocalGroup writes only when the value differs (:226-228). A replicated server write causes one local write, then one no-op. The client's write never replicates, so the server never answers it.
  - No leak:
    - per-part connections are dropped on DescendantRemoving (:245-255), or all at once on the next CharacterAdded (:270, :257-266);
    - an old character's parts are held at most until the next spawn;
    - the LocalScript lives once per session in StarterPlayerScripts.
  - The local collision is set in onCharacterAdded, so it applies in every FollowMode.
  - The IdleLock is unchanged. A diff against the round-4 PASS file shows only the header comment, the constant at :32, the block at :221-276 and one call at :279. Everything from `local DOWN` to the end of `step` is byte-identical.
- Cross-system:
  - Main's groups and pairs (:17-29) match the architecture (452-454) and the Edit place.
  - BoardingService.bindCharacter is defined once and called only by Main (:113, :117), under pcall.
  - Every Balance key read exists: Helm.ExitOffset, Helm.ExitRetrySeconds, Boarding.LagLeadSeconds, Boarding.AboardGraceSeconds, Prompts.ServerSlackStuds, World.SeaLevelY, Tutorial.OverboardY.
  - The inReach callers are unchanged: HelmService:260 (HelmPedestal, unanchored, so the lead applies), BoardingService:294 (Bollard, anchored, so root only) and BoardingService:328 (ladder, lead).
  - The isAboard callers keep the same signature: CourseService:158, TutorialService:69, ShipController:165 (through countAboard), BoardingService:243 and :358.
  - The Speed readers accept a measured magnitude of 0 or more: HudController:219 rounds it, ShipVisuals:136 clamps it at 0, and TutorialService reads it at :107 and :122. A pinned or anchored hull's rocking adds only about 0.07 studs/s.
  - ShipHud:
    - SailColumn is at (0.72,0.20), size (0.11,0.42), clear of AnchorButton (x 0.86);
    - ReturnButton is at (0.41,0.46), size (0.18,0.13), ending above ActionButton (y 0.62).
    Both match the UI Brief.
  - Exactly six scripts changed since 16:28:09Z.
- Conventions:
  - `--!strict` is line 1 of all six scripts.
  - Only task.defer and Heartbeat:Wait are used (no wait, spawn or delay).
  - Constants are UPPER_SNAKE (CHARACTERS_COLLISION_GROUP, LOCAL_CHARACTER_COLLISION_GROUP, LEAVE_HELM_ID). HORIZONTAL is an axis mask, not a tunable.
  - Every tunable lives in Balance, and the public functions are typed.
  - The gate reports Selene and StyLua clean.
- Not confirmed (runtime; roblox-playtester and computer-player):
  1. Boot:
     - Server: every part of each character is in Characters, including accessory handles that load later.
     - Client snippet: the local character shows `group=LocalCharacter` and keeps it after appearance loading.
  2. Helm exit, by LeaveHelm and by Space, moored and under way:
     - within 0.5 s the root is at ship-local ≈(3, 8+standHeight, 29.5);
     - the root's ship-local Y stays at 8 or more for 2 s on both Server and Client, so it does not sink through the quarterdeck;
     - charOwner = player and HullRoot owner = nil;
     - no "timed out" line (nor, after #1, "not handed back").
  3. The bug #14 regression checks in walkthrough steps 6 and 8: a steady hull under a player standing near the stern, and AboardShipId never "" under way.
  4. Bug #13: a ship pinned on a buoy reads Speed ≈ 0.
  5. WalkUnderWay credit: TutorialService (unchanged) sums the server copy's ship-local movement. After leaving the helm under way, that sum therefore includes the 3-stud placement plus one jump from the server frame to the client-reported copy (about speed × 0.3-0.4 s, ~4.5 studs at 12). Measure how much real walking completes step 5. It is a tuning note for the architect only if it matters.
  6. Strict typing: the scripter could not run luau-analyze. Open Script Analysis once. Strict errors are static and do not change runtime.
  7. Confirm that Humanoid.SeatPart and the SeatWeld clear in the same step. This is the only way a server-owned character could drop through a deck on the server.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. Two LOW items, neither blocking: #1 at luau-scripter's next touch of HelmService, #2 at the architect's next revision.

VERDICT: PASS
