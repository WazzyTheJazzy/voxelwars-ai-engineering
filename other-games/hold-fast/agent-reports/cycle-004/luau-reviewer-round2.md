=== REVIEW REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-reviewer-round2.md
Architecture: gamemaster/architecture.md (read: Scripts Detail HelmService 534-555; Risk Areas 2066-2084)
Task: Re-review after the round-1 fixes #1 (stale helm claim after a reset) and #2 (handBack AssemblyRootPart guard) in ServerScriptService.Services.HelmService (294 -> 328 lines). Round-1 #3 was routed to the architect.
Scope: FOCUSED — 1 script read in full (HelmService, 328 lines), 5 integration points checked; out of scope: the other 14 scripts (unchanged, see Completeness) and runtime seat and physics behaviour (roblox-playtester, computer-player)
Completeness: HelmService read to its last line in Studio (1-170 and 170-328). Line 327 is `return table.freeze(HelmService)` and line 328 is the trailing newline, which matches the inventory count of 328. I hashed all 15 Studio scripts read-only in Edit, and every file equals .mirror-manifest.json (2026-09-25T14:51:54Z) in bytes and djb2; HelmService is 9874 bytes, 192908441. So the second Team Create editor the scripter noticed changed nothing in the code. The 14 other scripts still total 3,180 mirror lines, as in round 1 (3,473 - 293).
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Nothing to judge. last-gate.json (2026-09-25T14:52:20Z, mirror 14:51:54Z) covers 15 files with 0 blocking and 0 findings: remote-audit 0 {handlers 2, callers 2}, exploit-lint 0, content-lint 0, schema-guard skipped, selene 0, stylua 0. Studio equals that mirror byte for byte, so the gate result covers the code as it stands now.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: A player who joins a full harbor never gets a ship, even after a berth frees (carried from round-1 #3; a design question, unchanged)
Location: ServerScriptService.Services.ShipRegistry:223-226 and ServerScriptService.Main:95-103   (mirror: ServerScriptService/Services/ShipRegistry.luau:223)
Expected: every player in an M1 server can reach the course.   Actual: `Players.MaxPlayers = 60` and there are 4 berths. `spawnFor` runs only on PlayerAdded, so a 5th player gets the HarborFull toast and never a ship.
Impact: this shows only when more than 4 people share a staged test server. There is no exploit and no leak.
Fix: architect — decide in the next TYPE C, with no code change this cycle. The options: cap M1 servers at `Balance.World.BerthCount` players (Max Players is a Game Settings, studio_ui, action), or let ShipRegistry re-run `spawnFor` for shipless players when a ship despawns.

KID SAFETY:
- Paid grants: no purchases in place (script_grep "ProcessReceipt" and "PurchaseFinished": no matches)
- ProcessReceipt count: 0, no products sold
- PolicyService: not applicable, no paid random items and no trading in M1
- Free text between players: none. The only TextBox in the DataModel is RobloxPluginGuiService.MaterialPicker...SearchBar TextBox, which is Studio's own plugin UI and not part of the place.
- Client-supplied amount/reward/position/outcome: none. Helm_Command takes an integer index 1..#Content.HelmCommands (HelmService:219-231). Ship_ReturnRequest takes nothing (BoardingService is unchanged by hash). The new Died and CharacterRemoving listeners are engine signals and take no client input.

VERIFIED CORRECT:
- Round-1 fixes:
  - #1 is fixed as specified. `_helmWatch` is at 38-39. `stopHelmWatch` (103-112), `releaseHelm` (114-129, which calls `stopHelmWatch` first at 116) and `claimHelm` (131-154) match my round-1 block 2 line for line.
  - Every claim-ending path goes through `releaseHelm`, and so disconnects the watch:
    - Occupant nil (onOccupantChanged, 195-198);
    - LeaveHelm (`unseat` at 256, then the Occupant path);
    - PlayerRemoving (`clear`, 305-311, called from Main:111);
    - ship despawn (`unbindShip`, 300-302, registered through onShipDespawning at 321);
    - the undo after a refused Sit (onHelmPrompt defer, 184-189);
    - the new watch (onHelmsmanGone, 140-149).
    `claimHelm` also calls `stopHelmWatch` first (135).
  - The watch cannot outlive its claim. `_helmWatch[ship]` is set only at the end of `claimHelm`, after `_helmsman[ship]`, and cleared at the start of `releaseHelm`. So no watch ever exists without a claim, and unbindShip's `if _helmsman[ship]` guard (300) cannot leave one behind. Each ship has at most one watch, of 2 connections.
  - Definition order: findSeat 51, unseat 74, handBack 85, stopHelmWatch 104, releaseHelm 115, claimHelm 134, then the callers onHelmPrompt 156 and onOccupantChanged 192. Every local is defined above its first use, and onHelmsmanGone's upvalues (findSeat, unseat, releaseHelm) all come before claimHelm.
  - onHelmsmanGone cannot release twice or fight the Occupant signal. It returns unless `_helmHumanoid[ship]` is still the watched Humanoid (141). The orderings I traced:
    - (a) The Died handler runs first. unseat and releaseHelm clear `_helmHumanoid`, so the later Occupant=nil finds `expected == nil` (196) and does nothing.
    - (b) The engine clears Occupant first. onOccupantChanged releases and disconnects the watch. A queued Died or CharacterRemoving call, if it still runs, fails the guard at 141.
    - (c) Immediate signal mode, where the Occupant handler runs inside `unseat` at 146. The nested releaseHelm does the work. The outer call at 148 finds `_helmsman[ship] == nil`: it rewrites Helmsman=0 and skips both AtHelm and handBack. The result is one release and one handBack.
    - (d) Died, then CharacterRemoving at respawn. The second connection is already disconnected.
    - (e) The player leaves. Whichever of CharacterRemoving and HelmService.clear runs first releases the claim. The other matches nothing, and unbindShip's guard skips.
  - A re-claim after an undone Sit (onOccupantChanged 210-213) goes through claimHelm, so it installs a fresh watch. A dead Humanoid cannot claim through the prompt, because BoardingService.getCharacter requires Health > 0 (BoardingService:91). If a dead one is re-claimed through the Occupant path, CharacterRemoving releases it at respawn.
  - #2 is fixed as specified. handBack (81-101) is my block, with `root.AssemblyRootPart == root` at 95 between `IsDescendantOf(workspace)` and `CanSetNetworkOwnership()`. While the SeatWeld holds, the assembly root is HullRoot (RootPriority 127), so the hand-back is skipped. Each path that can skip it with the weld still present is followed by an Occupant signal: a release after the weld is gone, or the owner's re-claim at 210-213.
  - Nothing yields in stopHelmWatch, releaseHelm, claimHelm or onHelmsmanGone. handBack's only deferred call is guarded and wrapped in pcall. Disconnecting the running connection inside onHelmsmanGone is safe, and Disconnect on a Died connection that a Humanoid's Destroy already dropped does nothing.
- Security: the round-1 checks were re-read at their new line numbers and are unchanged.
  - Helm_Command (219-263), in order: RateLimiter "Helm_Command"; typeof number; NaN and integer check; range 1..#HelmCommands; the character guard; a nil SeatPart rejected before any lookup; the ship from ShipRegistry.getShipFromPart; SeatPart must be the HelmSeat with Occupant == humanoid; `_helmsman[ship] == player` and Helmsman == UserId; Sinking refused.
  - HelmPrompt (156-190): RateLimiter "HelmPrompt"; the character guard; owner only; the seat empty and unclaimed, with the player not seated; the server reach re-check.
  - setNetworkOwnerCheck runs after every Sit (183, 202, 212). OnServerEvent is connected only at 322, and Ui_Notify is fired only through notify (67-72).
- Data: M1 has no DataStore and no MarketplaceService call, and this pass changed neither.
- Memory and lifecycle:
  - `_helmWatch` is cleared with `_helmsman` and `_helmHumanoid` in releaseHelm on every path.
  - `_shipConnections` is cleared in unbindShip (292-299).
  - init is guarded by `_initialized` (313-317), and bindShip by `_shipConnections[ship]` (267).
  - The closures hold the ship, the Humanoid and the player only while the claim lives.
- Cross-system:
  - HelmService.init is called at Main:81. HelmService.clear runs at Main:111, before ShipRegistry.despawn (113).
  - AtHelm has one writer, HelmService (125, 139), and its readers are HudController and TutorialService, both unchanged.
  - No new Balance, Content or RateLimiter key. No remote was added or changed.
- Conventions: `--!strict` is on line 1 of all 15 scripts. The new code is typed (`_helmWatch: { [Model]: { RBXScriptConnection } }`), uses no deprecated API and adds no magic numbers. The new names are descriptive, and nothing sits under ServerStorage.AgentHelpers.
- Not confirmed (runtime, for roblox-playtester / computer-player):
  - The #1 behaviour. Take the helm, then set Humanoid.Health = 0 on the Server. After the respawn expect `AtHelm=false`, ship `Helmsman=0`, `HelmSeat.Occupant=nil`, W walking the new character, and the HelmPrompt seating it again. Repeat with `LoadCharacter` while seated (AgentControl.resetCharacter) to test the CharacterRemoving path, which has no death.
  - The #2 premise that a standing character's HumanoidRootPart heads its own assembly. During play, on the Server, `char.HumanoidRootPart.AssemblyRootPart == char.HumanoidRootPart` must be true while the character stands. Walkthrough step 6 (`charOwner=<player>` within 2 s of LeaveHelm) and step 3 (`owner=nil` after the Sit) must read as before. I expect true, because the engine's root choice favours the part named HumanoidRootPart, but a static read cannot prove it for every avatar. If it reads false, the hand-back is skipped and that character stays server-owned after the helm. The guard would then become "the assembly root lies inside the character"; send it back to me for that block.
  - The round-1 runtime items are unchanged: Sit and Occupant ordering, AssemblyMass, the prompt hold input, Swimming, DeckFollow drift, ContextActionService sinking the default keys, the prompt filter, and PersistentPerPlayer.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (#1 waits for the architect's next TYPE C)

VERDICT: PASS
