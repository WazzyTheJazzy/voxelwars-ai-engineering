=== REVIEW REPORT ===
Cycle: 18
Studio: UNREACHABLE (HOLD FAST Team Create server down for Roblox maintenance at 16:55 UTC; no mcp__Roblox_Studio__ call made). Reviewed from files only.
Report path: gamemaster/reports/cycle-018/luau-reviewer-harbor.md
Architecture: gamemaster/architecture.md (commit 1d002b9). Read: changelog "## Cycle 18" 1434-1578 and Build Order step 3 focus 20194-20217 in full. GUI tree spec read at 2296-2316 and 7011.
Task: Harbor-parity lens on M5c2 Splash and chase (dark on live). Covers the 8 new or changed scripts, StealView in full, kid safety, data, and the scripter's ISSUES #1.
Scope: MEDIUM (lens-limited). 8 scripts reviewed:
- StealView was read in full: 360 lines, the whole file.
- The 7 changed scripts were reviewed through the complete diff against mirror 17b: 1153 added and 13 removed lines, every hunk read. On top of that I did targeted reads of CargoService (isSinking, letGoInClear and stampStolen order, the stampStolen callers, the uid source, the Chest tag), StealService (local definition order, remoteEvent, `_live`, the init tail), HullService (RunService, beginSinking), Main (ServerMode at boot step 4, REQUIRED_REMOTES, the DevHooks IsStudio gate, the RateLimiter.clear leave), and ShipRegistry and BoardingService (the API names).
- Byte-identical, read in full: ShipHud.UIAnimations (62 lines). HudController was checked at its prompt filter, its PromptShown handler and its CAS binds.
- 14 integration points checked.
- Out of scope, for the other review lenses: the splash search, exploit and value rules on the OpenSea side beyond what touches Harbor, kid safety or data.
Completeness: StealView was read to line 360, which matches the file. For the 7 modified scripts, every diff hunk was read. Function bodies outside the hunks are byte-equal to mirror 17b: `git diff 9a51ede HEAD -- gamemaster/src-mirror` is empty, and 40 of 48 files are byte-identical (cmp).
Play session: none. Studio was unreachable, and I read nothing from Edit.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED. The scratch-tree run (48 scripts) reported remote-audit 0 (handlers 10, callers 10), exploit-lint 0, content-lint 0, schema-guard 0 (v2, hash 36631f4f719c5d56), selene 0 and stylua 0. Nothing to judge. The committed-mirror gate re-runs on mirror 18a.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

Scripter ISSUES #1 (110 added lines over 100 columns): ACCEPTED, no change.
- StyLua does not reflow comments or strings, and `stylua --check` and Selene are both clean (F1 and L2 are 0).
- Column width is not one of the conventions that gate (naming, --!strict, magic numbers, task.*).
- Wrapping would make the code differ from the spec text that the parity and grep proofs quote.

Scripter ISSUES #2-#4 are outside code review:
- #2 goes to the ui-designer at step 4b.
- #3: the Game Master re-proves mirror 18a hashes.
- #4 goes to the Game Master's stage request.

KID SAFETY:
- Paid grants: no purchases in the place. Grep for ProcessReceipt, PurchaseFinished, PromptProductPurchase, PromptGamePassPurchase and MarketplaceService finds 0 across all 48 scripts.
- ProcessReceipt count: 0. No products are sold.
- PolicyService: not applicable. There are no paid random items and no paid trading; the steal moves only in-game chests and no Robux.
- Free text between players: there is no TextBox anywhere in the 48 scripts (grep 0, including `Instance.new("TextBox")`). The new GUI trees are a TextButton, Frames, TextLabels and a BillboardGui. Messages 44-45 ("Protected voyages left: {arg} 🛡️", "Protected ships can't hit or be hit 🛡️") and StealHints.EndsProtection name nobody.
- Client-supplied amount/reward/position/outcome: none.
  - Crew_Splash: `onSplash(player: Player)` takes no payload and ignores every argument. Caller position and facing come from the server's own copy of the root. The lead point reads only AboardShipId, which the server writes, and the server's hull velocity.
  - Steal_State runs server to client only and has no server handler.
- Questionnaire #7 ("cannons only damage ships"):
  - The 8 changed or new Sources contain none of: Explosion, ApplyImpulse, `AssemblyLinearVelocity =`, AssemblyAngularVelocity, BodyVelocity, BodyForce, LinearVelocity, VectorForce, AlignPosition, TakeDamage, `.Health =`, ChangeState, PlatformStand, `.Sit =`.
  - BreakJoints has 1 hit, which is fine: `fallbackHumanoid.BreakJointsOnDeath = false` at StealService.luau:1023, a property on the Studio-only fallback dummy.
  - PivotTo:
    - The two new sites move the Studio RivalCarrier dummy (StealService:1067, reached only through StealService.dev, which errors outside Studio) and the chest model in devSynthHold (CargoService:1663, Studio-only, after `destroyChild(base, CARRY_WELD_NAME)`).
    - No PivotTo touches a character.
    - The StealView burst is a client-local ParticleEmitter on an Attachment under workspace.Terrain. It sets only WorldPosition and Emit, so it moves nothing.

VERIFIED CORRECT:
- Security / live-safety contract (7 points, against mirror 17b, `git show 9a51ede`, HEAD mirror equal):
  1. **CargoService stow.**
     - The hunks touch only the header, constants, the CargoItem type, newItem (`grabbedAt = nil,`), withinStowRange, stampStolen, releaseStolen, onShipDespawning, the grabFromRack reclaim, and the new functions stolenCarriedFrom, splashLetGo, devSynthItem, devSynthHold and devStealState.
     - stowSlot, onStowPrompt, stowInto, floatItem, placeOnDeath, takeForBank and onDrop have no hunk.
     - withinStowRange adds exactly 2 comment lines, `local grabbedAt = item.grabbedAt` and the guarded `if grabbedAt ~= nil and not StealRules.stowTravelOk(...) then return false end` block. Its return is unchanged.
     - `item.grabbedAt =` is written at 3 sites: stampStolen sets `os.clock()`, releaseStolen sets nil, and the grabFromRack reclaim sets nil. Plus the constructor field.
     - stampStolen is called only from grabFromRack (CargoService:1326, whose only caller is StealService:383 onGrab, an OpenSea-only prompt) and devSynthGrab (1603, which errors outside Studio).
     - So on Harbor grabbedAt is always nil and the stow is unchanged.
     - MAX_TRAVEL_SPEED evaluates at module scope on every server: `StarterPlayer` is a local at :40, SailSpeeds is {0,12,22} and CarrySpeedFactor is 0.8. This is a pure read, so the module loads cleanly.
  2. **CargoService despawn.**
     - onShipDespawning adds `local sinking = isSinking(ship)`, which is a side-effect-free attribute read (:173), and one branch that needs `sinking and item.stolenFromUserId ~= nil`.
     - On Harbor stolenFromUserId is never set, by the same caller proof as point 1, so every item takes the unchanged `table.insert(held, item)`.
     - letGoInClear (:667) is defined before onShipDespawning (:997).
  3. **HullService.** The only changes are one header line and the new `HullService.devSink`. It errors outside Studio, RunService is a local at :19, beginSinking is defined at :391 before it, and its only caller is StealService:1213 through `.dev`. applyHit has no hunk.
  4. **StealService.init's Harbor return.**
     - Above `if ShipRegistry.serverMode() ~= OPEN_SEA_MODE then return end` the only new statements are two asserts, `local splash = Balance.Splash` and `Remotes.Crew_Splash.OnServerEvent:Connect(onSplash)`.
     - Both asserts hold for the current Balance: StowTravelSlackStuds 16 is in 0..MaxStowFromPickupStuds 250, and Range 10 > 0, ConeDeg 120 is in 1..360, and slack 0.5 < 4. So no live boot can fail on them.
     - onSplash's first statements are `RateLimiter.allow(player, SPLASH_KEY)`, with RemoteCooldowns.Crew_Splash = 0.3, then `if not _live then return end`. `_live = true` is set only at :1410, below the return.
     - onShipRespawned(onRespawned) and the Heartbeat (refreshGraces, pushStates) are bound below the return.
     - Module scope adds `remoteEvent("Crew_Splash")` and `remoteEvent("Steal_State")`, which error if the remote is missing. StealService is required at Main:228, after the REQUIRED_REMOTES check at boot step 5.
  5. **Main.**
     - REQUIRED_REMOTES has 13 entries (11 + Crew_Splash + Steal_State).
     - The new DevHooks ops (SinkOwn, GraceStart, GraceEnd) sit in onDevInvoke, which is built only under `if RunService:IsStudio()` (:645). StealService.dev also errors outside Studio.
     - ServerMode is set at boot step 4 (:157), before PlayerAdded.
  6. **The new remotes on Harbor.** A Harbor press writes only RateLimiter's `_lastCall[player]["Crew_Splash"]`, which Main:351 `RateLimiter.clear(player)` drops on leave. `_lastSplash` and `_splashReadyAt` are written only after `_live`. `Steal_State:FireClient(` has exactly 1 site (StealService:757, inside pushStates). pushStates runs only from onHeartbeat, which is bound after `_live`, so Steal_State never fires on Harbor. There is no FireAllClients anywhere, and no `SetAttribute` among the added lines.
  7. **StealView fails closed.**
     - The first executable statements are `game:GetService("ReplicatedStorage")`, two constants, `game.Loaded:Wait()` and then `if ReplicatedStorage:GetAttribute("ServerMode") ~= "OpenSea" then return end`.
     - All 5 WaitForChild calls, the 4 Connects, BindAction and every property write (starting with `chaseMarker.MaxDistance`) come after the gate.
     - The Edit state is SplashButton.Visible false, ShieldBadge.Visible false, and ChaseMarker Enabled false with no Adornee. ResetOnSpawn is false; the scripter checked that with inspect_instance before the shutdown.
- **StealView logic (OpenSea).**
  - **Steal_State validation fails closed.** shieldUntil must be a finite number ≥ 0, protected a boolean, and left and chase whole numbers ≥ 0 (`isWhole`). Anything else sets `_view = nil`, and refreshHints followed by refreshAll then hide the button (which unbinds), the badge, the marker and the hint. The uid is always a positive integer (`_nextUid += 1`, CargoService:288).
  - **SplashButton and F.** The button is visible only when all of these hold: a valid view with chase ≠ 0, a living humanoid, SeatPart nil, AtHelm and AtCannon not true, and ShipwrightGui, CrewGui and VoyageCurtain not Enabled. BindAction and UnbindAction follow that visibility exactly (`_bound`).
  - **F does not clash with the cannon.** HudController binds the cannon keys with BindActionAtPriority High (:1248), above StealView's default priority, so F at a cannon always fires the cannon. No helm key uses F (Content:187-193).
  - **Client cooldown.** press() returns while the button is hidden or `os.clock() < _readyAt`. It sets `_readyAt = now + Splash.CooldownSeconds` (4 s, the full gap) before `FireServer()` with no payload. The server charges 3.5 s.
  - **ChaseMarker.** It is a BillboardGui in PlayerGui, so it is local to this client. It is adorned only to a BasePart tagged "Chest" (CargoService:350 tags the base) whose Uid equals the view's chase uid and whose Holder is "carried". Otherwise Adornee is nil and Enabled is false.
  - **The hint.** The ObjectText write is local and never replicates. The server's ObjectText stays "" (StealService:406), and the ActionText "🧰 Grab" is untouched. The hint is re-applied or cleared on every PromptShown and on every Steal_State for shown prompts. A hidden prompt's stale local text is invisible and is overwritten at its next show. StealPrompt uses the default style, so the CoreGui label follows the property change. No other client script writes ObjectText (grep).
  - **API names checked:** BindAction / UnbindAction / ContextActionResult, PromptShown / PromptHidden, ParticleEmitter:Emit, Attachment.WorldPosition, workspace:GetServerTimeNow, BillboardGui.MaxDistance, UserInputService.KeyboardEnabled.
  - **Balance keys checked:** Ui.SplashCount, EffectSeconds and EffectSpeed, Cargo.CarryOffset, Steal.ShieldSeconds, and Splash.*.
- **ShipHud.UIAnimations.**
  - It is byte-identical (2336 bytes / djb2 3772548571 in the scripter's rows; cmp equal here).
  - Its GuiButton scan wires SplashButton on every client, Harbor included. That creates a client-local UIScale "PressScale" if the button has none and connects MouseButton1Down/Up and MouseEnter/Leave tweens.
  - A non-visible GuiObject receives none of those inputs, the UIScale scales nothing while the button is hidden, and ShieldBadge is a Frame so it is not wired. Verdict: no live (Harbor) behaviour change.
  - Its header comment ("9 buttons") is now stale, but byte-identity is the contract, so leave it.
- **Data.**
  - The `PlayerData.update` call sites are identical: 20 in both trees, and the sorted line text matches exactly.
  - PlayerSchema, PlayerData and BankService are byte-identical.
  - The only new PlayerData use is the read-only `PlayerData.canWrite` / `PlayerData.get` in protectionOf.
  - All new state is server memory, and StealService.clear drops every new player-keyed table on leave: `_splashReadyAt`, `_lastSplash`, `_sent`, `_toldVoyages`, `_voyagesPending`, `_shotToldAt`, and endGrace for the UserId-keyed `_graceUntil` / `_graceArmed`.
- **Cross-system.**
  - Crew_Splash: StealView FireServer pairs with the StealService OnServerEvent handler (R1: callers 10 = handlers 10).
  - Steal_State: the payload `(number, boolean, number, number)` from StealService pushStates matches StealView onStealState.
  - The new APIs exist where they are called: ShipRegistry.onShipRespawned (:354), getShipById (:730), BoardingService.getCharacter (:126).
  - StealService locals are defined before use: serverNow :121, ownerKeyOf :134, isShipProtected :167, and graced / isShipGuarded after them.
- **Conventions.** All 8 files start with `--!strict`. Every timer uses task.*; the only waits are `task.delay` in pushStates and no `task.wait` was added. Every new tunable is in Balance (Splash, the Steal rows, the Dev rows, RemoteCooldowns.Crew_Splash). Remote names follow `Domain_Action`.
- **Headroom.** The scripter measured every changed script's headroom at +30 or more (StealView +134, StealService +78, CargoService +97). The Game Master re-measures StealView when Studio reopens.
- **Not confirmed** (static read only, Studio unreachable):
  - (a) Mirror 18a's hashes against this build tree: the Game Master's check when Studio reopens.
  - (b) That the cloud save v214 holds the 2 RemoteEvents and the 3 GUI trees. The fingerprint covers scripts only, and a missing remote would fail Main's boot assert. Playtester Test 8 (clean boot) proves it.
  - (c) The H1 / H2 / H3 Harbor sessions:
    - H1: StealView reads `bound=false`, `uid=nil`, `hints=[]`, with everything hidden.
    - H2: 50 junk Crew_Splash fires produce no console line and no Steal_State event.
    - H3: F does nothing on Harbor.
  - (d) That UIAnimations' PressScale on the hidden SplashButton shows nothing on a Harbor client: a U1/U2 capture.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS