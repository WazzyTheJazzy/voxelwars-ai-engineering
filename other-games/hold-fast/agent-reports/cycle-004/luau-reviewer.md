=== REVIEW REPORT ===
Cycle: 4
Studio: be87d6ba-5fed-4ac1-bb26-b39699f84a8d (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-004/luau-reviewer.md
Architecture: gamemaster/architecture.md
Task: First review of the whole Hold Fast M1 "Sail" build: 15 new scripts (3,473 lines), server/shared pass A and client pass B.
Scope: FULL — 15 scripts read in full (3,473 lines), 15 integration points checked; out of scope: world geometry, lighting and UI visuals (world-builder, ui-designer), and runtime physics (roblox-playtester, computer-player)
Completeness: every in-scope script read to its last line. I read the mirror files: all 15 byte counts in .mirror-manifest.json (2026-09-25T14:20:37Z) equal the Studio inventory, and each Studio line count is the mirror count + 1 (trailing newline). Cited lines were re-read in Studio with script_read (HelmService 34-122, ShipRegistry 185-227).
Play session: none (get_studio_state: Edit only)

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Nothing to judge. last-gate.json (2026-09-25T14:21:11Z) covers 15 files with 0 blocking and 0 findings: remote-audit 0 {handlers 2, callers 2}, exploit-lint 0, content-lint 0, schema-guard skipped (no data module in M1), selene 0, stylua 0. The fixes below do not touch a remote, a DataStore or a product.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 2, LOW 1)

#1 [MEDIUM]: A helm claim can outlive the helmsman's character (reset or respawn while seated)
Location: ServerScriptService.Services.HelmService:36-39 and 98-120   (mirror: ServerScriptService/Services/HelmService.luau:36, :98)
Expected: the helm claim (`_helmsman`, ship `Helmsman`, player `AtHelm`) ends whenever the helmsman stops sitting, including a reset or a respawn while seated. Scripts Detail HelmService says "when the occupant leaves, it clears both attributes", and Risk Areas lists a missing character as HIGH.   Actual: the claim ends only through HelmSeat's Occupant signal (lines 158-166) or PlayerRemoving. A static read cannot confirm that the engine clears `Seat.Occupant` when a seated Humanoid dies or when a respawn destroys its character.
Impact: suppose the engine does not clear it. After a reset at the helm, the respawned player keeps `AtHelm = true`. HudController keeps HelmPanel visible and keeps W/A/S/D/C/R bound at High priority with Sink (HudController:277-296), so the new character cannot walk with the keyboard. `onHelmPrompt` also refuses forever because `_helmsman[ship] ~= nil` (line 139). The course, and with it `CourseComplete`, becomes unreachable for that player, and resetting from the Roblox menu is a normal thing for a child to do.
Fix: luau-scripter — add `_helmWatch` beside `_helmHumanoid` (block 1). Then replace `claimHelm` and `releaseHelm` with block 2. The order changes to `stopHelmWatch`, then `releaseHelm`, then `claimHelm`, because `claimHelm` now calls `releaseHelm`. The two call sites (lines 147 and 177) keep the same signature. To verify: take the helm, reset the character (Server `Humanoid.Health = 0`), and after the respawn expect `AtHelm=false`, ship `Helmsman=0`, `HelmSeat.Occupant=nil`, W walking the new character, and the HelmPrompt seating it again.
Current code (lines 36-39):
```lua
local _helmsman: { [Model]: Player } = {}
local _helmHumanoid: { [Model]: Humanoid } = {}
local _shipConnections: { [Model]: { RBXScriptConnection } } = {}
local _initialized = false
```
Replacement code (block 1, paste as-is):
```lua
local _helmsman: { [Model]: Player } = {}
local _helmHumanoid: { [Model]: Humanoid } = {}
-- The helmsman's Humanoid.Died and Player.CharacterRemoving connections, per ship.
local _helmWatch: { [Model]: { RBXScriptConnection } } = {}
local _shipConnections: { [Model]: { RBXScriptConnection } } = {}
local _initialized = false
```
Current code (lines 98-120):
```lua
-- Record the helmsman and set both attributes.
local function claimHelm(ship: Model, player: Player, humanoid: Humanoid)
	_helmsman[ship] = player
	_helmHumanoid[ship] = humanoid
	ship:SetAttribute("Helmsman", player.UserId)
	player:SetAttribute("AtHelm", true)
end

-- Forget the helmsman of a ship, clear both attributes and hand the character back.
local function releaseHelm(ship: Model)
	local player = _helmsman[ship]
	_helmsman[ship] = nil
	_helmHumanoid[ship] = nil
	if ship.Parent then
		ship:SetAttribute("Helmsman", 0)
	end
	if player then
		if player.Parent then
			player:SetAttribute("AtHelm", false)
		end
		handBack(player)
	end
end
```
Replacement code (block 2, paste as-is):
```lua
-- Stop watching the helmsman's character for a ship.
local function stopHelmWatch(ship: Model)
	local watch = _helmWatch[ship]
	if watch then
		for _, connection in watch do
			connection:Disconnect()
		end
		_helmWatch[ship] = nil
	end
end

-- Forget the helmsman of a ship, clear both attributes and hand the character back.
local function releaseHelm(ship: Model)
	stopHelmWatch(ship)
	local player = _helmsman[ship]
	_helmsman[ship] = nil
	_helmHumanoid[ship] = nil
	if ship.Parent then
		ship:SetAttribute("Helmsman", 0)
	end
	if player then
		if player.Parent then
			player:SetAttribute("AtHelm", false)
		end
		handBack(player)
	end
end

-- Record the helmsman and set both attributes. The claim also ends when the helmsman's
-- character dies or is removed while seated (reset, respawn), so a stale claim can never keep
-- AtHelm true or lock the owner out of their own helm.
local function claimHelm(ship: Model, player: Player, humanoid: Humanoid)
	stopHelmWatch(ship)
	_helmsman[ship] = player
	_helmHumanoid[ship] = humanoid
	ship:SetAttribute("Helmsman", player.UserId)
	player:SetAttribute("AtHelm", true)
	local function onHelmsmanGone()
		if _helmHumanoid[ship] ~= humanoid then
			return
		end
		local seat = findSeat(ship, "HelmSeat")
		if seat and seat.Occupant == humanoid then
			unseat(seat)
		end
		releaseHelm(ship)
	end
	_helmWatch[ship] = {
		humanoid.Died:Connect(onHelmsmanGone),
		player.CharacterRemoving:Connect(onHelmsmanGone),
	}
end
```

#2 [MEDIUM]: handBack can hand the whole ship to the client if the character is still welded to it
Location: ServerScriptService.Services.HelmService:79-96   (mirror: ServerScriptService/Services/HelmService.luau:79)
Expected: after the helm, only the character goes back to its player and HullRoot stays server-owned. Risk Areas rates "a seated player takes network ownership" HIGH, and the walkthrough aborts if `HullRoot:GetNetworkOwner()` returns a Player.   Actual: `root:SetNetworkOwner(player)` acts on the root's whole assembly. The guard checks `CanSetNetworkOwnership()` but not that the root heads its own assembly. While a SeatWeld still joins the character to the ship, that assembly is the ship, and HullRoot (RootPriority 127) is its root. The normal paths are safe: Occupant clears only after the weld is gone, and PlayerRemoving destroys the ship before the deferred call runs. The claim-undo at lines 150-155, however, calls `releaseHelm` and so `handBack` on a character that `Sit` may already have welded, if Occupant is set later than that deferred check. A static read cannot confirm that ordering. The architecture also reuses this hand-back for the M2 CannonSeat and the sinking unseat.
Impact: if it ever fires while the character is welded, the client owns the ship's physics. An exploiter could then move the hull through every GateTrigger (CourseComplete without sailing) and, from M5, ram or fling other ships. One extra condition makes this impossible instead of unlikely.
Fix: luau-scripter — replace `handBack` with the block below, which adds `root.AssemblyRootPart == root` to the guard. If the root is still welded, the call is skipped, and the Occupant signal calls `releaseHelm` again once the weld is gone. To verify: walkthrough step 3 (`owner=nil` after the Sit) and step 6 (`charOwner=<player>` and `owner=nil` within 2 s of LeaveHelm) must both still read the same.
Current code:
```lua
-- The SeatWeld made the character server-owned; give the root back to its player once the weld is
-- gone, or their input stops moving it and DeckFollow's writes are ignored.
local function handBack(player: Player)
	task.defer(function()
		local character = player.Parent and player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if
			player.Parent
			and root
			and root:IsA("BasePart")
			and root.Parent
			and root:IsDescendantOf(workspace)
			and root:CanSetNetworkOwnership()
		then
			pcall(root.SetNetworkOwner, root, player)
		end
	end)
end
```
Replacement code (complete function, paste as-is):
```lua
-- The SeatWeld made the character server-owned; give the root back to its player once the weld is
-- gone, or their input stops moving it and DeckFollow's writes are ignored. SetNetworkOwner acts
-- on a whole assembly, so the root must head its own: a character still welded to the ship would
-- hand the ship itself to the client.
local function handBack(player: Player)
	task.defer(function()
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
	end)
end
```

#3 [LOW]: A player who joins a full harbor never gets a ship, even after a berth frees
Location: ServerScriptService.Services.ShipRegistry:223-226 and ServerScriptService.Main:95-103   (mirror: ServerScriptService/Services/ShipRegistry.luau:223)
Expected: every player in an M1 server can reach the course. The architecture assumes solo harbor servers ("Harbor servers are solo, so only Berth1 is used live").   Actual: nothing caps M1 servers. The place has `Players.MaxPlayers = 60` and 4 berths, and `spawnFor` runs only on PlayerAdded. A 5th player gets the HarborFull toast, no ship, and `TutorialStep` stuck at 1, and nothing retries when a berth frees up.
Impact: this shows only when more than 4 people share a staged test server. There is no exploit and no leak.
Fix: architect — decide in the next TYPE C, no code change now. Either cap M1 servers at `Balance.World.BerthCount` players (Game Settings Max Players, a studio_ui action), or let ShipRegistry re-run `spawnFor` for shipless players when a ship despawns.

KID SAFETY:
- Paid grants: no purchases in place (no MarketplaceService, no PromptProductPurchase, no "PurchaseFinished" in any script)
- ProcessReceipt count: 0, no products sold (script_grep "ProcessReceipt": no matches)
- PolicyService: not applicable, no paid random items and no trading in M1
- Free text between players: no TextBox anywhere in the place. The only player-visible names are NamePlate.NameGui.NameLabel = `player.DisplayName`, set by the server (ShipRegistry:262-267); toasts are Content.Messages rows with a numeric arg only
- Client-supplied amount/reward/position/outcome: none. Helm_Command takes an integer index 1..7 into Content.HelmCommands, Ship_ReturnRequest takes nothing (extra arguments dropped at BoardingService:376), and the only teleport goes to the server attachment HullRoot.BoardPoint

VERIFIED CORRECT:
- Security:
  - Helm_Command (HelmService:185-229), in this order: RateLimiter "Helm_Command" (0.15 s); typeof number; NaN and integer check; range 1..#HelmCommands; character guard; a nil SeatPart is rejected before any lookup; the ship comes from shipOf(SeatPart); SeatPart must be that ship's HelmSeat with Occupant == humanoid; `_helmsman[ship] == player` and ship Helmsman == UserId; Sinking is refused. ShipController's handlers enforce the state bounds (SailUp below the max notch, SailDown above 0, rudder within ±RudderNotchMax, AnchorToggle ignored while anchorBusyUntil > now).
  - Ship_ReturnRequest (BoardingService:246-284): 1 s rate limit, plus a 20 s per-player cooldown that is set only on a successful board. It then checks: own ship, guard, not Sinking, not aboard, and a long swim (the server's own `_inWaterSeconds`) or more than 60 studs away.
  - The three prompt triggers follow the architecture's shape (rate limit, guard, ownership, state) and add a server reach re-check at MaxActivationDistance + 6:
    - BoardPrompt (BoardingService:187-216): the ship's BerthIndex must equal the bollard's, and the hull must be within 30 studs of its ShipPivot.
    - ClimbPrompt (BoardingService:219-242): the player must not be seated, only the owner may climb in Harbor, and the root must be below HullRoot Y + 5, so it cannot be used from the pier.
    - HelmPrompt (HelmService:122-156): the owner only, with the seat empty, unclaimed and the player not seated.
  - Direction: FireServer only in HudController (lines 260 and 621); OnServerEvent only in HelmService and BoardingService; Ui_Notify has no OnServerEvent; no server script calls FireServer. The ReplicatedStorage modules are pure data or maths, with nothing sensitive.
  - The win signal can be earned only legitimately:
    - `CourseComplete` is written in exactly one place (CourseService:166).
    - It is written only when HullRoot lies inside the next GateTrigger, in order, and `isAboard(owner, ship)` is true (line 158).
    - HullRoot is server-owned: SetNetworkOwner(nil) at ShipRegistry:317 after the unanchor assert, re-asserted after every Sit at HelmService:149/168/178.
    - The hull moves only from notch state that validated Helm_Commands set.
    - Clients cannot write replicated attributes.
- Data: M1 has no DataStore and no MarketplaceService call anywhere, so no pcall, BindToClose, SCHEMA_VERSION or ledger is needed. The Main header states this, and schema-guard is correctly skipped.
- Memory and lifecycle:
  - Player tables are cleared from Main.onPlayerRemoving (105-114), in the order Tutorial, Course, Helm, Boarding, then despawn: RateLimiter._lastCall, BoardingService `_lastReturn`/`_inWaterSeconds`/`_warnedPlayers`, CourseService `_courseStart`, TutorialService `_states`/`_warnedPlayers`, ShipRegistry `_shipByPlayer` (through release) and Main `_joined`.
  - Ship tables are cleared by the despawn listeners that `release` runs from despawn, abortSpawn and Destroying (release is idempotent): ShipController `_states`, the Boarding and Helm `_shipConnections`, `_helmsman`/`_helmHumanoid`, CourseService `_lastPublish`/`_warnedShips`, and ShipRegistry's maps and Destroying connection.
  - No setup can stack: every init() has `_initialized`, bindShip and bindBerth are guarded, spawnFor returns an existing ship, and onPlayerAdded is guarded by `_joined`.
  - Each server loop body runs in pcall with one warn line per player or ship (ShipController:222, BoardingService:176, CourseService:201, TutorialService:168).
  - Client: HudController drops its own-ship connections on a switch, drops the per-ship DescendantAdded watch on Ship tag removal, and drops prompt AncestryChanged connections in forgetPrompt. ShipVisuals disconnects each ship binding on unbind and clears buoy state. ShipHud and OwnShipMarker have ResetOnSpawn false, and StarterPlayerScripts run once, so lifetime connections do not stack.
  - spawnFor order: tag and attributes → name plate → collision group, density and Massless → PivotTo → PersistentPerPlayer before parenting → parent → AddPersistentPlayer → unanchor → anyAnchored assert → SetNetworkOwner(nil) → listeners (attach, bind, bind). All of it runs in one server frame with no yield, so physics never steps on an unconstrained hull.
- Cross-system:
  - Remotes and payload shapes match on both sides. Main asserts the 3 remotes, and ReplicatedStorage.Remotes holds exactly Helm_Command, Ship_ReturnRequest and Ui_Notify.
  - Every Ui_Notify firer uses a Content.MessageIndex id that exists, and the client range-checks the index.
  - Checked in Edit:
    - 4 Berth-tagged Bollards with BerthIndex 1..4 and BoardPrompt OwnerOnly=true.
    - Berth1..4.ShipPivot at (∓25,0,200) and (∓25,0,110), all facing -Z.
    - 4 CourseGate GateTriggers with GateIndex 1..4 and IsFinish only on FinishGate. Each is 100x30x16 at Y 10, which covers HullRoot Y 0.
    - 8 Buoy Models with GateIndex, a Float union and a Lamp Part, so setColor is safe.
    - The Gangplanks and their trims are in collision group Gangplanks.
    - Lighthouse.LighthouseLamp.BeamAttachment and FinishGate.FlagLeft/FlagRight.Flag.BurstAttachment exist; the Lighthouse is Persistent, and the buoys and flags are Atomic.
  - The Sloop template:
    - PrimaryPart is HullRoot (RootPriority 127, and the pivot equals HullRoot).
    - 158 BaseParts, all Anchored, and 157 WeldConstraints.
    - HullRoot holds DriveAttachment, BoardPoint (0,8.5,5) and WakeAttachment (0,0,37).
    - HelmSeat is a Seat with CanTouch false.
    - HelmPrompt and both ClimbPrompts have OwnerOnly=true and RequiresLineOfSight false.
    - NamePlate.NameGui.NameLabel exists, and the sails and anchors store the spawn state.
    - AnchorDropped and AnchorRaised are unions that only setTransparency touches; Lamp and MastFlag are Parts.
  - Balance: all 45 direct key paths and every key read through the aliases (shipProps, deckConfig, ui, course, boarding, ShipMath's ship) resolve.
  - Content: every TutorialSteps.Check has a TutorialService check, every HelmCommands row has a ShipController handler or is LeaveHelm, every Button resolves to a TextButton under HelmPanel, and all 8 gauge pips have a Fill.
  - Main connects PlayerAdded and then loops over the existing players (116-120). The clients WaitForChild everything the server creates.
  - Each attribute has exactly one live writer after the ShipRegistry seed.
- Conventions: all 15 scripts have `--!strict` on line 1. Only task.* is used (no wait, spawn or delay). Instance.new always sets Parent last (ShipController.attach, Main, the ShipVisuals emitters). Public APIs are typed, and the remotes are named Domain_Action. Every tunable comes from Balance. No script is named Script, LocalScript or ModuleScript, and ServerStorage holds no AgentHelpers and no VoxelKit.
- Deviations judged (INTERFACE CONTRACT):
  - Pass A:
    - (1) Spawn listeners registered in Main's init order: ACCEPTED. The order is the same as step 12, it removes a require cycle, and a failing listener aborts the spawn through `release`.
    - (2) Heading from the ShipPivot LookVector: ACCEPTED. All four pivots face -Z (0 rad).
    - (3) InWater is also true while Swimming: ACCEPTED. It widens only a rescue and tutorial signal, and nothing credits it.
    - (4) Balance prompt values written at bind: ACCEPTED. They equal the template's values.
    - (5) The owner keeps a HelmSeat that filled after an undone claim, and anyone else is ejected: ACCEPTED.
    - The unbuilt M2+ hooks: ACCEPTED.
  - Pass B:
    - (1) OwnShipMarker is a StarterGui BillboardGui: ACCEPTED. HudController waits for it in PlayerGui.
    - (2) ActionButton and ReturnButton hidden while AtHelm: ACCEPTED.
    - (3) CompassBar shown only while aboard, and GateArrow hidden after the finish: ACCEPTED.
    - (4) The "s/8" counter: ACCEPTED.
    - (5) Fill-only pips: ACCEPTED.
    - (6) The bob phase: ACCEPTED (cosmetic, client only).
    - (7) DeckFollow re-locks at MaxSnapStuds or more: ACCEPTED ("never teleport far").
    - (8) The colour literals and SpreadAngle held as UPPER_SNAKE constants: ACCEPTED. They are the architecture's own ShipVisuals values, not Balance rows.
- Not confirmed (runtime, for roblox-playtester / computer-player):
  - Seat:Sit sets Occupant before the deferred claim check, `owner=nil` after the Sit, and charOwner after LeaveHelm: walkthrough steps 3 and 6.
  - Seat behaviour on a reset at the helm: the #1 verification.
  - AssemblyMass is 4,900..5,500 (Edit measured 5,192.6): step 1.
  - `InputHoldBegin`/`InputHoldEnd` from the ActionButton work on Default-style prompts: steps 3 and 9 by button click.
  - The server sees the Humanoid Swimming state, so InWater turns true within 3 s: step 8.
  - The DeckFollow drift stays under 1 stud in 10 s: step 6.
  - ContextActionService High priority sinks the default W/A/S/D while seated: step 4 with keys.
  - The client prompt filter hides other berths' BoardPrompts and other ships' Helm/Climb prompts: needs a two-player session.
  - PersistentPerPlayer ships arrive whole (Atomic) for non-owners: two-player session, ShipVisuals sails on the other ship.

WAITING ON AIDEN:
- None

FIX ORDER: #1 and #2 in one HelmService edit. Their blocks do not overlap: #2 replaces handBack (79-96), #1 replaces 36-39 and 98-120, and #1's releaseHelm calls the #2 handBack unchanged by name. Then the Game Master re-mirrors and re-runs mirror-gate, and I re-review HelmService (FOCUSED). #3 waits for the architect's next TYPE C.

VERDICT: NEEDS FIXES
