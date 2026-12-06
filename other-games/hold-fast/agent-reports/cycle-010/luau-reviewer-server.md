=== REVIEW REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/luau-reviewer-server.md
Architecture: gamemaster/architecture.md (M3 Customize revision, 7412 lines)
Task: code review round 1 of cycle 10 (M3 Customize), SERVER INTEGRATION scope
Scope: MEDIUM — 5 scripts read in full from Studio (LoadoutService 243, ShipwrightService 221, Main 396, TutorialService 340, ShipRegistry 727 = 1927 lines); 4 read as a full diff against a3358e8 with every hunk read in Studio context (CourseService 150-296, HullService 1-30 and 370-470, Balance 465-535 plus the RemoteCooldowns hunk, Content 100-150 and 415-464 plus the M3 block); 14 integration points checked. Out of scope: PlayerData/PlayerSchema/DevHooks internals (the data-safety reviewer; PlayerData read only as the API these scripts call) and every client script (the client reviewer; ShipwrightController read only for the Shipwright_Equip payload and its ShipwrightOpen confirm).
Completeness: every in-scope script read to its last line or as a complete diff in context. All 9 in-scope Sources in Studio are byte- and djb2-identical to mirror f2dec81 and to the scripter's reported hashes (Main 3228384725, LoadoutService 1600612905, ShipwrightService 3003265852, ShipRegistry 267867862, TutorialService 3978811714, CourseService 2203948255, HullService 1841482088, Balance 1963061823, Content 559305530). Every one starts with --!strict.
Play session: none (get_studio_state: Edit only). I read the Edit datamodel only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-prereview.json: 31 files, blocking 0, findings []. The groups were remote-audit 0 (4 handlers, 4 callers), exploit-lint 0, content-lint 0, schema-guard 0 (dataSchemaFile = src-mirror/ServerScriptService/Services/PlayerSchema.luau), Selene 0 and StyLua 0. The mirror is from this cycle (manifest at 2026-09-28T02:51:52Z, placeVersion 59).

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place. script_grep finds 0 hits each for ProcessReceipt, MarketplaceService, PromptProductPurchase and PurchaseFinished. An equip writes only profile.loadout[slot.Field] (ShipwrightService:149-151) and never an owned set.
- ProcessReceipt count: 0, because no products are sold.
- PolicyService: not applicable. There are no paid random items and no trading: 0 hits for PolicyService and for math.random. Every option row has PriceDoubloons = 0, and a require-time assert enforces it (Content:404).
- Free text between players: none. There are 0 TextBox instances in the DataModel (execute_luau count) and 0 TextBox hits in any script. The Shipwright is pick-from-list by index only, and no row uses a Decal or a Texture (ServerStorage holds 0 of either).
- Client-supplied amount/reward/position/outcome: none. Shipwright_Equip takes (slotIndex, optionIndex), two integers range-checked into server tables. The server chooses the row, the parts and their placement (the hull frame).
- The cycle-9 content greps still find 0: TakeDamage, the `.Health` and `.MaxHealth` writes, BreakJoints, Explosion, and `Instance.new("Fire")`. The only HumanoidStateType.Dead hits are the as-built GetState() reads at HelmService:127 and SeatStation:114. Loadout rows use animals, a star, a wave and plain colours only.

VERIFIED CORRECT:
- Security:
  - Shipwright_Equip, onEquip at ShipwrightService:99-159, runs the nine Data Flow checks in the spec's order:
    1. RateLimiter.allow(player, "Shipwright_Equip") at line 100, before any read of the payload.
    2. Both values have typeof "number" (103). NaN fails `x ~= x` and a fraction fails `x % 1 ~= 0` (106-111); ±inf gives `inf % 1 = NaN`, so it is refused too. The slot must be in 1..#LoadoutSlots (112) and the option in 1..#LoadoutOptions[slot.Id] (116-119).
    3. BoardingService.getCharacter passes, which includes Health > 0 (BoardingService:101-112), and SeatPart == nil (121-124).
    4. The server's own _openAt[player] exists, and a fresh 3-D distance to it is at most Shipwright.MaxDistance 14 (125-131). The attribute is never trusted.
    5. ShipRegistry.serverMode() == "Harbor" (132).
    6. PlayerData.canWrite (135): resolved, writable, not releasing, and DataState Ready (PlayerData:1072-1079).
    7. PlayerData.isOwned(profile, slot, row) (138-141). The rule at PlayerData:178-188 is the slot default, or price 0, or the owned set.
    8. Equipping the equipped option is a no-op (142-144).
    9. The player's own ship (getShip) is not Sinking (145-148).

    The effect is one non-yielding PlayerData.update that writes only loadout[slot.Field]. Then exactly one pcall(LoadoutService.applySlot, ship, slot.Id, row.Id) runs (155), skipped when there is no ship, because spawnFor step 7 applies it at the respawn. Nothing is granted and no owned set is written.
  - ShipwrightPrompt Triggered (60-73): the RateLimiter "ShipwrightPrompt" key (0.5 s), then the guard with SeatPart nil, then BoardingService.inReach(root, holder, MaxActivationDistance). Only then does it set _openAt and ShipwrightOpen = true.
  - In Studio, exactly 2 prompts bind: the Counter at (-55.5, 6.5, 290) and the Plinth at (-47, 5.5, 305), which carries ShipwrightTab "Figurehead". Both are anchored Parts with 8 / hold 0 / LOS false. They sit 17.3 studs apart, more than MaxDistance.
  - The close poll (163-180) runs at CheckHz 4. It closes when the player has left, the guard fails (death included), or the root is more than 14 studs away. clear (183-185) calls close, which writes ShipwrightOpen false while the player is still in Players.
  - ShipwrightOpen has one writer, ShipwrightService:50; script_grep finds no other SetAttribute of it. The client only reads it and tests the current value, so a re-trigger that writes true over true still confirms (ShipwrightController mirror lines 547-548 and 593-594).
  - Direction is right. The client fires `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)` (ShipwrightController:392 in Studio) with the same two indexes the handler reads. No server script calls FireServer, and no LocalScript connects OnServerEvent.
  - DevHooks is created only under RunService:IsStudio() (Main:380-389), as a ServerStorage BindableFunction that no client can reach. It is absent in Edit: ServerStorage holds only ShipTemplates, ProjectileParts and ShipParts, with no attributes and no AgentHelpers or VoxelKit.
  - Rejoin answers "busy" on DataState Loading or _devBusy, and Respawn answers "busy" on _devBusy or while the player is occupied. runDevOp (297-305) clears _devBusy after the pcall'd body.
- Data (integration only):
  - The PlayerData.update call sites are exactly the Player Data writer list:
    - ShipwrightService:149, for the loadout;
    - TutorialService saveFlag (79-91), for tutorialComplete (265-267) and fightComplete (228-230), both written `= true` only;
    - HullService:418-424, `stats.shipsSunk += 1` once per sink credit, inside the as-built `player.Parent == Players and within SinkCreditSeconds` guard.
  - Each call is pcall'd and never yields. An Unsaved, Failed or Newer session makes update return false, and nothing is written.
  - PracticeHits and ShipsSunk are set to 0 on every start (TutorialService:296-297) and never read from the profile, so SankPractice always needs a real sink.
- Memory and lifecycle:
  - join (Main:213-217) is spawnFor (template look, no wait), then CourseService.reset, then task.spawn(joinData).
  - joinData (181-210) runs in this order:
    1. pcall(PlayerData.load). On a throw it warns, calls failSession and continues as outcome "Failed".
    2. It returns on "Left" or when the player has gone.
    3. getProgress, which is nil after Failed.
    4. start(player, progress) through a safeCall closure.
    5. restoreComplete, only when tutorialComplete.
    6. LoadoutService.apply on the live ship in pcall, skipped while Sinking.
    7. One Heartbeat, then markReady if the player is still in the game.

    A failed load, thrown or resolved, starts a fresh tutorial and ends Unsaved. No equip can land before markReady, because canWrite needs DataState Ready.
  - leave (221-239) runs RateLimiter.clear, then the as-built clears with ShipwrightService.clear right after TutorialService.clear, then despawn. The release comes last: in task.spawn, or inline when awaited.
  - _joined and _characterAdded stay in onPlayerAdded and onPlayerRemoving (242-265). A Rejoin therefore keeps both and re-binds the current character (devRejoin 309-325).
  - The init order (145-157) is exactly Main step 6: ShipRegistry, PlayerData, ShipController, Boarding, Helm, Hull, Cannon, Projectile, Course, Tutorial, Loadout, Shipwright, AiShip.
  - The require graph has no cycle:
    - PlayerData requires PlayerSchema, Balance and Content only.
    - LoadoutService requires Content, VoxelParts, PlayerData and ShipRegistry.
    - ShipwrightService requires Balance, Content, Boarding, Loadout, PlayerData, RateLimiter and ShipRegistry.
    - ShipRegistry still requires only Balance, Content and VoxelParts.
    - TutorialService and HullService gain PlayerData only.
  - ShipRegistry step 7 (404-415) runs each onShipPreparing listener in pcall. The clone is still anchored and unparented at that point, after applyHullPhysics and before PivotTo. An error warns and the spawn goes on, so a sinkDespawn respawn always gets its ship. spawnAi (442-530) never touches _preparingListeners, so Ai_1 gets no loadout.
  - LoadoutService, applyFigurehead (113-137) and applyFlag (139-174), works in this order:
    - resolveSource requires a Model holding a UnionOperation before anything changes;
    - cloneAtHull pivots the clone to hullRoot.CFrame;
    - the old Figurehead or Emblem is destroyed, and its RootWeld goes with it;
    - adoptPart and clone:Destroy run in the same synchronous call chain;
    - FigureheadId or FlagId is written last.

    A missing source warns once and leaves the slot untouched. A flag without an emblem (Crew) recolours MastFlag and removes any old Emblem.
  - adoptPart (ShipRegistry:546-592) sets the Ships group, Massless, and CanTouch/CanCollide/CanQuery false. It adds a RootWeld to HullRoot parented to the part, sets Anchored to match HullRoot, and re-asserts SetNetworkOwner(nil) on a live ship.
  - Studio facts behind that path:
    - The template's Figurehead is a direct child of Sloop, a CanCollide-false union, so FindFirstChild finds it and the swap never leaves two.
    - All five ShipParts unions are weld-free UnionOperations: Anchored, CanCollide/CanQuery/CanTouch false, group Default.
    - Each Model's WorldPivot is (300,0,0), which is the template HullRoot CFrame.
    - The template has 175 parts, 170 RootWelds and 4 Motor6Ds. Workspace has 164 parts.
  - Nothing flings a live ship:
    - The adopted union is Massless and non-colliding, like the template part it replaces, so mass, centre of mass and contacts do not change.
    - M2 already runs the same adoptPart path live on HolePatches. It ran on the practice ship under way at patrol speed (its first hit opens a hole), and on a floating player ship with a seated gunner, with no fling in cycle 9's walkthroughs.
    - While a character is seated, ship and character are one server-owned assembly (HelmService:89-93), which is exactly what adoptPart re-asserts.
    - The scripter's D3 shows the result: parts 176, RootWelds 171, Motor6Ds 4, owner server, unanchored.
  - TutorialService:
    - The ShipwrightReady task.delay(ReadyToastDelaySeconds 4) exists only in the live FightComplete branch (232-236), guarded by `player.Parent == Players`.
    - The restore branch of start (298-309) sets TutorialStep 9 (#TutorialSteps + 1) and FightStep 6 or 1. It sends no Ui_Notify and never calls onFightComplete.
    - A new player still gets TutorialStep 1, TutorialComplete false, FightStep 0 and FightComplete false (310-313).
    - The M1 and M2 check tables and the tick functions are unchanged apart from the two saveFlag calls and the toast (diff against a3358e8).
  - CourseService.restoreComplete (268-273) sets _courseStart to nil, CourseGate to #CourseGates, CourseComplete to true and CourseTimeSeconds to 0, with no notify. checkShip's course-done branch (206-213) then points the bearing up the lane, then at Sparring, only while the fight chain runs.
  - Before the load resolves, every server reader of the progress attributes is nil-safe: AiShipService:167, CannonService:149 and 276, CourseService:152-156, and HullService:439 and 552.
  - The tables stay bounded:
    - _openAt is cleared by clear and by the poll;
    - _promptConnections holds 2 entries;
    - TutorialService's _states and _warnedPlayers are cleared in clear;
    - RateLimiter.clear runs in leave.
- Cross-system:
  - Studio holds exactly 5 RemoteEvents: Helm_Command, Ship_ReturnRequest, Ui_Notify, Cannon_Command and Shipwright_Equip. There is no Shipwright_Buy; its two hits are comments, at Main:105 and ShipwrightService:5.
  - Main's REQUIRED_REMOTES (64-65) names Shipwright_Equip.
  - R1 matched the StyLua-wrapped `Remotes.Shipwright_Equip.OnServerEvent:Connect(` at ShipwrightService:212. The scripter's LOW #2 (record the wrapped spelling) stays with the architect.
  - Balance matches the spec:
    - RemoteCooldowns Shipwright_Equip 0.2 and ShipwrightPrompt 0.5 (Balance:59-60);
    - the Shipwright table (476-500): all 12 keys and values, including the four PreviewViews;
    - Data (509-523) and Dev (526-529);
    - the file is deep-frozen.
  - Content matches the spec (307-417):
    - LoadoutSlots: 4 rows with the spec's Id, Field, OwnedSet, Default and Icon.
    - Option rows: HullStripes 4, SailPatterns 3, Figureheads 3 and Flags 3, with the spec's Ids, DisplayNames, hex values and EmblemIds.
    - LoadoutOptions and LoadoutSlotIndex.
    - Messages 15 ShipwrightReady and 16 NotSaved, with the spec's words (211-212).
    - Require-time asserts (384-417): the default is in the options, Ids are unique across the slots, colours are hex, the price is 0, and every map key has a slot.
    - The file is deep-frozen.
  - Every Figureheads Id and every Flags EmblemId has its model in ServerStorage.ShipParts.
- Conventions:
  - --!strict is on line 1 of all 9 files.
  - task.* only. UPPER_SNAKE constants and _leading private state.
  - Every tunable is in Balance. EXPECTED_PROMPTS = 2 is a world count, not a tunable.
  - Every init is idempotent (_initialized), and every module is frozen.
- Not confirmed (a static read cannot see these; each has the check that would):
  1. The saved shipsSunk credit after a real practice sink. Check: computer-player call 3, step-6 `ServerStorage.DevHooks:Invoke("Session", "<name>")` (Build Order M3 7g) must read `"shipsSunk":1`. This is the scripter's LOW #3.
  2. A live loadout apply on a player ship under way with a seated helmsman. This is reachable only when a load waits, for example a held lock.
     - Check, a Game Master D7 variant: with D3's Dolphin/Star look stored, run SeedLock 0 and then Rejoin.
     - In the 25 s Loading window, from the Client datamodel, take the helm (HelmPrompt InputHoldBegin/End), then fire Helm_Command AnchorToggle and SailUp twice.
     - Across the Ready edge, sample in the Server datamodel each Heartbeat for 1 s: HullRoot.AssemblyLinearVelocity.Magnitude and the ship's Speed attribute.
     - Expect no sample below 0.8 × the pre-edge value, Humanoid.SeatPart still HelmSeat, FigureheadId "Dolphin", one Emblem, parts 176, RootWelds 171, and HullRoot:GetNetworkOwner() == nil.
     - If it fails, it becomes a luau-scripter fix: move adoptPart's `part.Anchored = hullRoot.Anchored` loop (ShipRegistry:583-585) above `inst.Parent = ship` (582), so no anchored part ever joins a live assembly, even within one frame.
  3. The D2b client reads after part B: TutorialPanel hidden and PlayerGui.ShipwrightBeacon.Enabled true on a `{"fightComplete":true}` restore. These are the client reviewer's scope and the Game Master's re-run. Every server read in D2b passes.
  4. That a kid sees the emblem and figurehead correctly on a ship under way. That is for the ui-designer's captures and computer-player Part A.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
