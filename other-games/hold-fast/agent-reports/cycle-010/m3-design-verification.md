=== M3 DESIGN VERIFICATION, ROUND 1 (on the architect's draft; folded by the revision) ===

## executability: NEEDS FIXES (12 issues)

1. [HIGH] P7: The FIND text occurs 0 times, so mechanical application stops at P7. Its first line is "  - `FigureheadDisplay` is a 14x3x6 plinth holding three figureheads: +5 parts (about +6 with meshes)." architecture.md line 152 actually reads "...holding three figurehead copies: +5 parts (about +6 with meshes)." The other 47 FINDs each occur exactly once, in order.
   FIX: Change the FIND to "  - `FigureheadDisplay` is a 14x3x6 plinth holding three figurehead copies: +5 parts (about +6 with meshes)." and the REPLACE to "...three figurehead copies: +5 parts. There are no meshes." With that change the FIND occurs exactly once, verified in scratch (architecture.patched-fixed.md).
2. [MEDIUM] P42 (Build Order M3 step 1b and playtester Test 4) with P35: The world-builder check `workspace:GetPartBoundsInBox(CFrame.new(-47,8.6,305), Vector3.new(16,7,8))` "returns exactly Plinth and the 3 display unions" can never pass. P35 and chunk m3a make the display unions CanQuery=false, and spatial queries skip CanQuery=false parts, so the query returns only Plinth. A read-only query in Studio today finds that box empty, and BeachMain's top is y 4, below the box. The world-builder, and later the playtester's Test 4, would report a failure on a correct build and trigger a rework loop.
   FIX: Expect the query to return exactly {FigureheadDisplay.FigureheadPlinth.Plinth}. Note that the display unions are CanQuery false and so cannot appear. Check the three unions by their own Position and Size instead (centres (-52,9.5,305), (-47,9.5,305) and (-42,9,305) ±0.05; sizes 4x5x5, 4x5x5 and 4x4x5).
3. [MEDIUM] P42 (step 7) / P45 (Part B): The walkthrough cannot run as one computer-player call under that agent's own rules. .claude/agents/computer-player.md says:
- it never edits an instance;
- it plays one bounded session;
- its round budget is at most 40, with a 30-minute wall-clock box.
The patch asks for:
- 70 rounds and 60 minutes;
- three play sessions (Part A, then Part B's Play, Stop and Play again);
- Edit-mode `ServerStorage:SetAttribute` in Part B step 1 (labelled Game Master) and step 7, which has no owner.
The `<run>` in the store tag `c10r<run>` is also never defined.
   FIX: Split step 7 into:
- (a) the Game Master checks Edit;
- (b) computer-player call 1, Part A (45 rounds, 30 min);
- (c) the Game Master sets DevDataMode="Store" and DevStoreTag="c10r1" (or the next unused tag) in Edit;
- (d) computer-player call 2, Part B steps 2-6, with the two play sessions explicitly allowed (25 rounds, 30 min);
- (e) the Game Master clears both attributes and confirms they are gone.
Mark Part B steps 1 and 7 "(Game Master, not the player)".
4. [MEDIUM] P26 (PlayerSchema) / P33 (Schema v1): Schema v1 lists `SCHEMA_VERSION: number = 1` as a profile field, so DEFAULTS carries it. A scripter would naturally write `SCHEMA_VERSION = 1` inside DEFAULTS. That breaks the patch's own rule "No other text in the file may read `SCHEMA_VERSION = <digit>`" and fails the step-2 verification. The guard exists because schema-guard S1 takes the first regex match, so a stale literal could hide a version bump.
   FIX: In the PlayerSchema block, add: "DEFAULTS.SCHEMA_VERSION is written `SCHEMA_VERSION = SCHEMA_VERSION` (the constant), never a digit literal."
5. [LOW] P18 (Main joinData step 3): The as-built `safeCall(label, callback, player)` (Main.server.luau) passes only `player`, so "Call `TutorialService.start(player, progress)` through safeCall" cannot pass `progress` as written. The scripter has to guess between changing safeCall and wrapping the call.
   FIX: Write it out: `safeCall("TutorialService.start", function(p) TutorialService.start(p, progress) end, player)`, and do the same for restoreComplete. Alternatively, say that safeCall becomes variadic.
6. [LOW] P26 (ShipwrightService, Remotes): remote-audit R1 matches a server handler by the leaf of `X.OnServerEvent:Connect`. The patch pins the client form, but not the server form. If ShipwrightService connects through a local alias (for example `equipRemote.OnServerEvent`), R1 reports a HIGH orphan handler.
   FIX: Add: "The handler is written `Remotes.Shipwright_Equip.OnServerEvent:Connect(function(player: Player, slotIndex: unknown, optionIndex: unknown)`, the as-built HelmService/CannonService form."
7. [LOW] P26 (ShipwrightController) / P32 / P38: The tile rule is ambiguous for Flags. It says to show "the Swatch colour (colour rows) or the Glyph (row.Icon)", but Flags rows have both Color and Icon, and Crew and Star share 2E6FB5, so a swatch alone cannot tell them apart. Separately, the UI Brief says the four tabs are "built in Edit, named by slot Id", while its Script-owned list includes "the tab and tile clones".
   FIX: State that a row with an Icon shows the Glyph (on a Swatch of Color when Color is present), and that the Swatch is used alone only for rows without an Icon. State that the tabs are built in Edit and only the option tiles are cloned at run time. Remove "tab" from the Script-owned clones.
8. [LOW] P18 / P26 (ShipwrightService.clear): `clear(player)` only drops `_openAt[player]`, so the player attribute ShipwrightOpen stays true. After a DevHooks Rejoin (for example Part A step 11's Recovery, taken right after opening the panel), the client keeps the panel open on a stale attribute that the server no longer backs.
   FIX: Make clear() also call `player:SetAttribute("ShipwrightOpen", false)` when the player is still in the game, or say that Main's leave() does this.
9. [LOW] P45 (walkthrough): The walkthrough never uses the Plinth prompt or the `ShipwrightTab = "Figurehead"` behaviour. The Plinth stand point (-47,4,312) is listed but no step uses it; Test 6 checks only that the attribute exists. Two expectations are also not covered by the Loadout snippet: step 6's "SailHalf and SailFurled read the same colour" and step 12's "Humanoid.Health equals MaxHealth at every read".
   FIX: Add a step (after step 9's close): navigate to (-47,4,312), press E, and expect ShipwrightGui.Enabled with the Figurehead tab selected and Options.Dolphin.Check visible, then close. Add hex("SailHalf"), hex("SailFurled") and the character's Health/MaxHealth to the snippet's output.
10. [LOW] P35 / P42 step 1b: Unlike m3a and m3b, step 1b has no chunk, and the world-builder must infer several things:
- whether DisplayGull, DisplayDolphin and DisplayTurtle are the renamed Model clones or the unions;
- that FigureheadPlinth and the three clones are parented under FigureheadDisplay;
- that FigureheadDisplay.WorldPivot must be set after its children are parented (the same new-Model gotcha P35 records for Gull);
- that Plinth and PlinthTrim need CanTouch=false set by hand, because VoxelBuilder parts mode leaves Part defaults (CanTouch true).
   FIX: State that the Model clones are renamed Display<Id> and the union inside keeps the name Figurehead. State the parenting of FigureheadPlinth and the three clones under FigureheadDisplay, and that WorldPivot is set last. Or add a short chunk m3c in the style of m3a.
11. [LOW] new patch (Balance, Cannon.Damage row): A stale M3 claim survives patching. The Balance row `Cannon.Damage / LoadSeconds / ReloadSeconds [M2]` (patched-doc line ~2758) still ends "M3's Standard CannonTypes row is seeded from these", although P32 defers CannonTypes to M5.
   FIX: Add a patch that replaces "M3's Standard CannonTypes row is seeded from these" with "M5's Standard CannonTypes row is seeded from these".
12. [LOW] P8: The new changelog heading "## Cycle 10 (M3 Customize, TYPE C)" disagrees with the task type the patch sets elsewhere (P2: "Task type: C-HYBRID"). The other changelog headings name the full type, for example "TYPE C-SYSTEMIC".
   FIX: Use "## Cycle 10 (M3 Customize, TYPE C-HYBRID)".

VERIFIED:
- The complete patch list is saved to C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/m3design/patches.md, with the harness's 2-space indent stripped. The parser found 48 patches (P1-P48) and the final "PATCHES COMPLETE" line.
- The apply script (scratch m3design/apply.mjs) patches a copy of gamemaster/architecture.md in order. Every FIND except P7 occurs exactly once (P7: 0). The outputs are architecture.patched.md, and architecture.patched-fixed.md with P7 corrected (7187 lines).
- Required markers in the patched document:
- header "# Hold Fast — Architecture Document" (the only H1);
- HOOK:, ORIGINALITY CHECK: PASS, CONTENT LABEL TARGET: Minimal and KITS USED: none;
- PART BUDGET: 2800 (under 5000);
- Feature: M3 Customize (cycle 10);
- trailer ARCHITECTURE COMPLETE.
- The Data Flow remotes table has a validation cell on every row, including the new Shipwright_Equip (9 ordered checks) and Shipwright_Buy [M4]. The World Layout keeps positions and dimensions in studs; FigureheadDisplay, Plinth and PlinthTrim have explicit extents.
- The PLAY-TEST WALKTHROUGH has "### Customize walkthrough (M3, cycle 10)" with a Goal, a Proof (the four Loadout attributes plus ship reads), a Server snippet, dev calls, controls, Part A, Part B and abort rules.
- Markdown structure (scratch check.mjs): 16 tables, every row matching its header's cell count (both backtick-aware and naive GFM splits), no unclosed code fences, and no new issues against the original.
- Studio HOLD FAST (c87ff585), read-only in Edit, confirms the patch's start state:
- Workspace holds 159 BaseParts;
- Interactable 12 in all (4 outside ServerStorage); Berth 4, Gangplank 4, CourseGate 4, Checkpoint 3, Goal 1, Buoy 9, CameraPoint 4;
- Remotes: Helm_Command, Ship_ReturnRequest, Ui_Notify, Cannon_Command;
- ServerStorage holds only ShipTemplates and ProjectileParts, with no attributes (no DevDataMode, DevStoreTag, VoxelKit or ShipParts).
- The Sloop template in Studio matches the patch's ship-frame numbers:
- HullRoot CFrame (300,0,0) with identity rotation, anchored; PrimaryPart = HullRoot; WorldPivot = HullRoot;
- Figurehead is a UnionOperation 4x5x5 at local (0,4.5,-34.5), UsePartColor false, group Ships, whose only child is a RootWeld;
- HullStripePort/HullStripeStarboard are 1x2x48 Parts at x -9.5/+9.5 (port is -X, so PreviewViews.HullStripe frames port);
- the sails face ±Z; MastFlag is 2x3x5 at (0,42.5,-0.5) and faces ±X.
- Snippet assumptions tested in Studio: Color3:ToHex() returns lowercase (d9534f), matching the walkthrough's hex values, and string.format("%d", 4.0000001) returns "4" without an error.
- World layout in Studio:
- Counter is at (-55.5,6.5,290), 1x3x8, CanCollide true;
- Sign has SignGui.SignLabel;
- the hut Floor top is y 5 over x -68..-52, open to the east, so the (-52,5,290) stand point is reachable;
- Crate2 is at z 295.5..298.5 (2.5 studs clear of PlinthTrim);
- the plinth footprint box touches only BeachMain (top y 4);
- HarborSpawn (0,4.5,232) is about 80 studs from the hut;
- the beacon at (-55.5,24,290) clears the Roof (top y 22) and is about 718 studs from Sparring.Center.
- ShipHud layout in Studio: TutorialPanel, Toast, CompassBar and HullGauge all sit above y 0.27, so they clear the Shipwright Panel. ActionButton and ReturnButton lie inside the panel area, and P23 hides them while it is open. OwnShipMarker, a BillboardGui already in StarterGui, is the precedent for ShipwrightBeacon.
- The voxel JSON bounding boxes match chunk m3b and P35:
- Dolphin (4,5,5) at (0,4.5,-34.5);
- Turtle (4,4,5) at (0,4,-34.5);
- Star and Wave (4,3,4) at (0,42.5,0);
- Plinth 14x3x6 at y 0..3; PlinthTrim 16x1x8.
`node src/hold-fast/check-specs.mjs` prints 134/134 ok, is read-only, and left the repo clean.
- VoxelBuilder API: decode(json), then build(model, {parent, pivot, mode="union"}). Union mode needs a parent in Workspace, sets UsePartColor false, sets the root WorldPivot = pivot (line 207) and no root PrimaryPart. This matches m3a.
- Every mirror line reference in the patch is correct:
- ShipRegistry.luau:393 (the step-7 placeholder);
- TutorialService.start at 259-268;
- CourseService 204-211 (the fightRunning branch) and 257-262 (reset);
- HudController 442-497 and 480 ("keep the first step's static text"), and 1236-1261 (onPlayerAttribute);
- ShipVisuals 469-473 (onCourseComplete);
- HullService.luau:414 (the ShipsSunk credit).
- Other as-built facts in the mirror:
- HudController has 159 lines starting with `local`; GuideView has 187, 189 with the two two-name locals, matching cycle 9;
- GuideView never writes GuideLayer.Visible, so HudController can own it;
- RateLimiter keys come from Balance.RemoteCooldowns, with a Default;
- BoardingService.getCharacter includes the alive check, and inReach(root, holder, maxDistance) exists;
- VoxelParts.setColor(BasePart, Color3) refuses unions;
- adoptPart welds, reparents, matches HullRoot's Anchored and re-asserts ownership;
- ServerMode is a ReplicatedStorage attribute (Balance.World.DefaultServerMode "Harbor"; ShipRegistry.serverMode());
- Content.MessageIndex exists and has 14 Messages;
- TutorialSteps has 8 rows, FightSteps 5 and CourseGates 4, so the restore values 9/6/4 are right.
- Foreman gates:
- the schema-guard S1 regex `SCHEMA_VERSION\s*=\s*(\d+)` rejects the typed form, as the patch says;
- the snapshot is written only by the stage/ship path (foreman.mjs:381), not by mirror-gate;
- foreman.json dataSchemaFile resolves relative to gamemaster/, so the "src-mirror/..." path is correct;
- the exploit-lint E4 regex matches only colon-call writes, so `pcall(store.UpdateAsync, store, ...)` passes and `function X:UpdateAsync(` would trip it;
- remote-audit R1 matches by leaf name, and R3's reward words do not match slotIndex or optionIndex.
- state.json (uncommitted) marks waiting_on_aiden #9 RESOLVED on 2026-09-27 (Studio API access on, and the read probe returned ok=true). The patch's decision to run Part B this cycle is consistent with it; the task's "access is OFF" input is stale.
- The kid-safety grep patterns (ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, Shipwright_Buy, TextBox, Decal, Texture, loadstring) all return 0 hits on the as-built 26-script mirror, so the baseline is clean.
- Budget arithmetic checks out: 164 + 176 + 175 + 24 + 6 + 4 = 549; 164 + 704 + 175 + 24 + 24 + 4 = 1,095; the UI Brief's sizes (tab 0.096x0.138, tile 0.12x0.18, about 81x54 and 101x70 px at 844x390) match the Frame math.
- Nothing in the repo or in Studio was modified, and no DataStore API was called. Scratch files are under .../scratchpad/m3design/: patches.md, apply.mjs, check.mjs, architecture.orig.md, architecture.patched.md and architecture.patched-fixed.md.

## correctness-data-safety: NEEDS FIXES (14 issues)

1. [HIGH] P26, ShipwrightController > Preview. Replace the bullet 'In the clone, destroy every ProximityPrompt, BillboardGui, SurfaceGui, ParticleEmitter and Light; ...' with:
- In the clone, **before it is parented anywhere** (a Clone() is parentless, so no tag signal fires yet):
  1. for the clone and every descendant: `for _, tag in inst:GetTags() do inst:RemoveTag(tag) end`. This drops the 'Ship', 'Interactable' and any other tag, so HudController.onShipAdded, ShipVisuals.bindShip and GuideView never see the preview;
  2. `clone.Name = "PreviewShip"`, then `clone:SetAttribute("OwnerUserId", nil)` and `clone:SetAttribute("ShipId", nil)`;
  3. destroy every ProximityPrompt, BillboardGui, SurfaceGui, ParticleEmitter, Light and JointInstance/WeldConstraint;
  4. show SailFull and hide SailHalf and SailFurled; `PivotTo(CFrame.identity)`; then parent it to ShipPreview.
Add to Build Order step 4 (reviewer, Client): 'the preview clone carries no tag and no OwnerUserId before it is parented'.
Add to walkthrough Part A step 4 (Client read): `HudController's own ship` is still `Workspace.Ships.Ship_<UserId>`: `CollectionService:GetTagged("Ship")` holds no instance under PlayerGui, and the ReturnButton/compass still track the real ship after CloseButton.: The preview clone hijacks the HUD's own-ship reference. P26 (ShipwrightController > Preview) clones Workspace.Ships.Ship_<UserId> into ShipPreview and strips only prompts, GUIs, emitters and lights. The clone keeps its CollectionService tags: the 'Ship' tag (added at spawn by setSpawnAttributes) and the 8 'Interactable' tags (confirmed in Studio on the template). It also keeps OwnerUserId. ShipPreview is under PlayerGui, which is inside the DataModel, so parenting the clone fires CollectionService's InstanceAdded('Ship'). HudController.onShipAdded (HudController.client.luau:1208-1216) then sees OwnerUserId == localPlayer.UserId and calls setOwnShip(clone). ShipVisuals.bindShip (line 593) binds it too. Every rebuild destroys the old clone, which fires onShipRemoved, and `_ownShip == instance` then calls setOwnShip(nil). After the first Shipwright open, the compass, gauges, OwnShipMarker, prompt filter and GuideView's getOwnShip all point at a preview model, or at nothing, until the real ship respawns.
   FIX: Before the clone is parented, remove every tag from the clone and all its descendants, and clear its ship attributes. Rename it so no `Ship_` lookup can match it. Add a playtester and reviewer check that `_ownShip` is still the real Workspace ship after the panel opens and closes.
2. [HIGH] P26, PlayerData > The save transform (autosave and release). Replace the first bullet with:
- If `old` is not a table, or `old._lock == nil`, or `old._lock.id ~= session.lockId`, return nil. Then mark the session lost: writable false, `DataState = "Unsaved"`, one NotSaved toast and a warning ('lock missing or taken'). A nil or foreign lock both mean another session has owned this key since our last write.
P26, PlayerData > Autosave, add: 'release first waits for a running save thread of the same session to finish (poll its `saving` flag each Heartbeat, within the release deadline), then runs its one final write.'
P33 Session lock, replace 'Every save and release first checks that the stored `_lock.id` is ours' with 'Every save and release writes only when the stored `_lock` exists and its id equals the session's lockId; a missing lock counts as taken.'
P42 step 4 (reviewer) data-safety bullet: add 'the save transform refuses a nil `_lock`'.
P45 Part A step 11: add a drill. Dev `SeedLock <UserId> -1` clears the stored lock (ageSeconds -1 means `_lock = nil`). Then wait for one autosave (or call Dev `Session`): expect `data=Unsaved` and PeekStore unchanged.: The save transform accepts a missing lock, so a stale session can overwrite newer data. P26 (PlayerData > The save transform) refuses only when 'old is a table whose _lock names another id'. When `old._lock` is nil, meaning another session has already released, or `old` is nil, the transform writes. Two concrete cases:
(a) Server A's release is retrying (1+2 s backoff, 5 s BudgetWait). Server B takes over after LockWaitSeconds, plays a short session and releases (`_lock = nil`). A's retry then lands, sees no lock, and writes A's stale profile over all of B's session.
(b) In one server, an autosave is still in flight when release writes `_lock = nil`. The autosave then passes the check, rewrites the profile it copied earlier, and re-sets `_lock` to ours. The next join then waits LockWaitSeconds, and release's final delta can be lost.
   FIX: A save or release may write only while the stored lock is present and is exactly this session's lock. Release must wait for any in-flight autosave of the same session before its final write.
3. [HIGH] P26, PlayerData:
- Replace the SESSION_ID bullet with: '**SESSION_ID** = `HttpService:GenerateGUID(false)` once per server (never `game.JobId`). Each load makes `session.lockId = SESSION_ID .. ":" .. HttpService:GenerateGUID(false)`. `_lock.id` is always a lockId, so two loads of one user in one server never share a lock.'
- In load(player), before setting DataState and the first acquire: 'if `_releasing[player.UserId]` is set (a release of this user started in this server and has not finished), wait on it: poll each Heartbeat, up to `Data.CloseBudgetSeconds`. `_releasing` is keyed by UserId, set when release starts and cleared when release returns.'
- Acquire transform: replace 'Otherwise → Loaded ... set `_lock` to ours' with 'Otherwise (no lock, a stale lock, or the take-over attempt) → Loaded ... set `_lock = { id = session.lockId, at = os.time() }`. A lock whose id starts with our SESSION_ID but is not this session's lockId is Held like any other.'
- P33: change `_lock: {id: string, at: number}?` to say 'id is the session's lockId (SESSION_ID .. ":" .. GUID)'.: The lock id is per server, so a same-server rejoin sees the old session's lock as its own. P26 defines SESSION_ID once per server. The acquire transform treats a lock with our id as 'Loaded' (ours). A player can leave and rejoin the same live server (a reconnect, or a follow or teleport into the same server) and get a new Player object. Their previous visit's release is still in flight, because Main task.spawns it last and it may be in backoff. The new load reads the pre-release value and takes the lock immediately. The old release then lands, writes the final profile and clears the lock. The new session's next autosave writes its stale copy over that, and with the current nil-lock rule nothing stops it. The previous visit's last changes are lost. DevHooks 'Rejoin' reaches the same path in Studio, so Part A cannot catch it.
   FIX: Give every load its own lock id. Make load wait for an in-flight release of the same UserId in this server before its first acquire.
4. [MEDIUM] P26, PlayerData > Leaving mid-load: 'After every yield, if `session.leaving` or `player.Parent ~= Players` or `_sessions[player] ~= session`: if this load holds the lock, clear it with one release write, drop the session if it is still ours, and return **Left**.'
P26, PlayerData > release(player): 'A loading session gets `leaving = true`, and release then waits (Heartbeat poll, within `Data.CloseBudgetSeconds`) until that load has returned. release returns only after the lock is cleared or the load resolved without one.'
P18 DevHooks 'Rejoin': 'refuses with "busy" while the player's DataState is "Loading"'. The walkthrough never rejoins mid-load, so this keeps the drills deterministic.: Rejoin or release during a Loading session. P26 'Leaving mid-load' checks only `player.Parent ~= Players`. release gives a loading session `leaving = true` and returns, and 'load finishes the job'. DevHooks 'Rejoin' (P18) calls `leave(player, true)` and then `join(player)` on the same Player, which stays parented. So the first load's check never fires. `leave` does not really wait, because release returned at once. join then starts a second load that overwrites the session entry, and the first load later resolves into it or publishes its attributes. In DataStore mode both loads use the same lock id: under HIGH-3's fix they block each other; without it they both succeed.
   FIX: A load must drop out when its own session is superseded or marked leaving, and an awaited release of a loading session must wait until that load returns.
5. [MEDIUM] P26, PlayerData > Store calls, add these bullets:
- 'A transform never yields and resets its outcome variables at the top of every run; only the last run's outcome is used. It must be callable more than once for one UpdateAsync.'
- 'In the acquire transform, `old.SCHEMA_VERSION` that is present but not a finite integer ≥ 1 → **Failed** (return nil). While migrating, a missing `MIGRATIONS[v]` → **Failed** (return nil). There is never a loop without progress.'
- 'A transform that throws is caught by the pcall around UpdateAsync, retried by withRetry, and ends as Failed. It never writes.'
- MemoryStore: 'UpdateAsync JSON-decodes the stored string, calls transform once, and stores `JSONEncode(result)` only when the result is non-nil.'
Also state withRetry precisely: '`Data.RetryAttempts` (3) attempts, waiting `RetryBaseSeconds × 2^(n-1)` after failed attempt n: 1 s, then 2 s. No wait after the last attempt.' The draft's '1, 2 and 4 s' implies a fourth wait.: The UpdateAsync transform contract is incomplete. DataStore UpdateAsync can run its transform more than once for one call (on a write conflict), and only the last run's return value is committed. P26 says the acquire transform 'decides the outcome' through upvalues but never says to reset them on each run. A stale outcome from an earlier run (for example 'New' after the first run saw nil) could then win.
The transform can also throw on input it does not guard:
- `old.SCHEMA_VERSION > SCHEMA_VERSION` errors when SCHEMA_VERSION is a string;
- 'migrate while below SCHEMA_VERSION' has no rule for a missing MIGRATIONS[v], which is either an error or an infinite loop.
The MemoryStore must reproduce the contract too.
   FIX: Spell out the transform rules.
6. [MEDIUM] P29 Balance: change `Data.RetryAttempts / RetryBaseSeconds / AutosaveSeconds / LockStaleSeconds / LockWaitSeconds` to `3 / 1 / 120 / 300 / 25`. Extend the notes: 'Invariant 2: LockWaitSeconds > BudgetWaitSeconds + RetryBaseSeconds × (2^(RetryAttempts-1) - 1) + RetryAttempts × 5 (25 > 5 + 3 + 15), so a take-over happens only after a departing server's release has had its full retry window.'
P45: Part A step 11, fresh foreign lock: '`data=Loading` at +5 s and at +20 s; `data=Ready` by +35 s'. Part B step 6: 'must read Ready by 35 s'. The abort rule: 'stays Loading for more than 40 s'.
P8 decision 6 and P46: say 25 s.: LockWaitSeconds (10) is shorter than a slow release. A departing server's release can take BudgetWaitSeconds (5) + 3 UpdateAsync calls + 1 + 2 s of backoff, often more than 10 s under throttling. The joining server then takes over a lock that is still being released. The HIGH-2 fix prevents the overwrite, but the old session's final save (its last equip, or from M4 a bank) is then refused and lost. The design says take-over is safe because 'Roblox keeps one account in one server'. That is true for play, but a release can still be in flight when the account is already in the new server.
   FIX: Size LockWaitSeconds above the worst-case release, and write that as an invariant.
7. [LOW] P26, LoadoutService > Figurehead, reorder the steps:
1. `local src = ShipParts.Figureheads:FindFirstChild(id)`; if it is nil, or it is not a Model holding a `Figurehead` UnionOperation, warn once and return. The ship is untouched.
2. `local m = src:Clone(); m:PivotTo(ship.HullRoot.CFrame)`.
3. `local old = ship:FindFirstChild("Figurehead"); if old then old:Destroy() end`.
4. `ShipRegistry.adoptPart(ship, m.Figurehead)` (same server frame as step 2).
5. `m:Destroy()`; `ship:SetAttribute("FigureheadId", id)`.
Flag: do the same. Resolve `ShipParts.FlagEmblems.<EmblemId>` before destroying the old Emblem, and on a missing emblem keep the old one and warn.: The figurehead swap destroys the old union before it checks that the new source exists. In P26 (LoadoutService > Figurehead), step 1 destroys the old Figurehead and step 2 only then looks up `ShipParts.Figureheads.<id>`, warning and stopping if it is nil. A missing or renamed ShipParts model therefore leaves a live ship with no figurehead: 174 parts and a FigureheadId that no longer matches. The walkthrough aborts on `parts` other than 175 or 176.
   FIX: Resolve and clone the source first, and destroy the old union only once the new one is ready.
8. [LOW] P26, ShipwrightService: '`clear(player)` sets `_openAt[player] = nil` and, if the player is still parented, `player:SetAttribute("ShipwrightOpen", false)`.' P18 Main's `leave` already calls ShipwrightService.clear, so DevHooks Rejoin inherits it.: ShipwrightService.clear leaves ShipwrightOpen true. P26 says 'clear(player) (PlayerRemoving) drops the entry' but does not reset the attribute. On a DevHooks 'Rejoin' the same Player stays in the game with `ShipwrightOpen = true` and no `_openAt`. The poll iterates `_openAt` only, so it never closes it. The client closes the panel only when the attribute turns false, and every equip then fails check 4 silently. Part A step 10 rejoins right after step 9's panel use.
   FIX: Make clear write the closed state as well.
9. [LOW] P29 Balance: `RemoteCooldowns.Shipwright_Equip` 0.3 → 0.2, with the note 'about 0.6 × SendGapSeconds, so a jittered pair still passes; at most 5 equips a second'. In P26 (ShipwrightController > Sending), replace 'That is longer than the server's 0.3 s gap, so no tap is silently dropped' with 'SendGapSeconds (0.35) is well above the server's 0.2 s gap, so network jitter never drops a paced send'.: The claim that no tap is ever silently dropped is false under network jitter. The client paces equips at SendGapSeconds 0.35, but RateLimiter measures the server-side os.clock gap between arrivals against 0.3. Two sends 0.35 s apart can arrive less than 0.3 s apart. The second is then refused silently and snaps back after PendingSeconds (1.5 s), so a kid's tap is lost. The pattern the Balance note for RepairPrompt/BailPrompt already solves (0.8 × the client gap) is not applied.
   FIX: Keep the server cooldown well under the client pacing.
10. [LOW] P26, ShipwrightService > init: 'connects `Remotes.Shipwright_Equip.OnServerEvent:Connect(function(player: Player, slotIndex: unknown, optionIndex: unknown) ... end)`, written exactly so. R1 matches the leaf `Shipwright_Equip` against ShipwrightController's `Remotes.Shipwright_Equip:FireServer(...)`, and the parameter names contain no R3 reward word.': The remote-audit R1 match depends on the server handler's exact form, which the patch never states. R1 compares the leaf name of the `X.OnServerEvent:Connect` expression with the client's `X:FireServer` expression. The patch fixes only the client line. A handler written `equipRemote.OnServerEvent:Connect(...)` has the leaf 'equipRemote', which no client fires, so R1 raises a HIGH blocking finding.
   FIX: Pin the server form, as CannonService does.
11. [LOW] P42 chunk m3a: after the `assert(not SS:FindFirstChild("ShipParts"), ...)` line, add `local old = workspace:FindFirstChild("ShipPartsBuild"); if old then old:Destroy() end`. Wrap each loop body as `local ok, m = pcall(VB.build, VB.decode(SS.VoxelKit[r[1]].Value), { parent = build, pivot = PIVOT, mode = "union" })`, and treat `not ok` as a problem entry. Step 1a retry text: 'destroy `ServerStorage.ShipParts` and `Workspace.ShipPartsBuild` if present, then run m3a again'.: Chunk m3a has no cleanup when it fails. It creates `workspace.ShipPartsBuild` and only destroys it at the end. If VB.build or UnionAsync throws, the build folder and any half-built unions stay in Workspace, which breaks the 164-part count. The step-1a retry ('destroy ServerStorage.ShipParts and run m3a again') never removes them.
   FIX: Clear leftovers at the start and make the build loop pcall-safe.
12. [LOW] P18 DevHooks: '"Respawn", playerName: refuses with "busy" unless the character's Humanoid.SeatPart is nil, `AtHelm` and `AtCannon` are not true, and `AboardShipId` is nil or empty. Otherwise it calls `ShipRegistry.despawn(player)`, then `ShipRegistry.spawnFor(player)`, and returns the new ship's name or "none".' Walkthrough Part A step 10 already runs it at the Counter, so it is unaffected.: DevHooks 'Respawn' despawns a ship without the cleanup Main's leave runs. P18's Respawn calls `ShipRegistry.despawn` and then `spawnFor`, but not the HelmService, CannonService, BoardingService or HullService clears that `leave` runs before the despawn. A Game Master who calls it while the player is at the helm, in a cannon seat or aboard leaves stale claims pointing at a destroyed ship.
   FIX: Guard the dev op.
13. [LOW] P26 PlayerData > isOwned and P8 decision 1: '`isOwned = row.Id == slot.Default or row.PriceDoubloons == 0 or profile[slot.OwnedSet][row.Id] == true`. A slot's default is always owned and never needs a set entry.': Default rows are not guaranteed to count as owned after M3. isOwned is `PriceDoubloons == 0 or profile[OwnedSet][Id] == true`, and reconcile never re-adds missing default keys to ownedCosmetics. If M4 prices a default row, or a stored profile lost a default key, reconcile would find the slot's Default unowned. It would then 'reset' the slot to that same unowned default, and the equip check would refuse the kid's own starting look.
   FIX: Make the slot default always owned.
14. [LOW] P48, the #9 bullet: '#9 (studio_ui): its DataStore half was resolved by Aiden on 2026-09-27 (Studio Access to API Services on; a read-only probe returned ok). The entry stays open for the open-sea server size (M5). Do not remove it. Before Part B step 1 the Game Master re-runs the read-only probe. If it returns error 7, Part B is skipped, and the report says the proof ran on the Memory store only.' Apply the same wording to P8 decision 12 and the WAITING ON AIDEN footer.: The #9 status is stated inconsistently. The computed task says Studio DataStore access is OFF (waiting #9). The uncommitted state.json says Aiden turned it on at 20:10 and marks that part 'RESOLVED'. P8 decision 12 and P48 say '#9 is resolved in state.json', but the same #9 entry also holds the open-sea server-size ask (M5), which is not resolved. CLAUDE.md forbids removing an entry Aiden has not fully resolved. P48's 'resolved' wording could lead the Game Master to drop #9 at step 7.
   FIX: Say that only the DataStore half is resolved, keep the entry, and re-check the switch before Part B.

VERIFIED:
- Studio (Edit, read-only) confirms the Sloop template: 175 BaseParts, 170 RootWelds and 4 Motor6Ds. Figurehead is a UnionOperation at ship-local (0,4.5,-34.5), size 4x5x5, with 1 child (its RootWeld). MastFlag is a Part at (0,42.5,-0.5) and is not motor-driven. HullStripePort (1x2x48) and SailFull are single Parts, so VoxelParts.setColor accepts them. Workspace holds 159 BaseParts; Interactable = 12; the Counter is at (-55.5,6.5,290), size 1x3x8, CanCollide true; ServerStorage has no ShipParts and no DevDataMode attribute; StreamingEnabled is on. The template carries 8 Interactable tags on descendants, and the 'Ship' tag is added at spawn.
- ShipRegistry.spawnFor: step 7 (line 393) runs after applyHullPhysics and before PivotTo and parenting, so an adopted union there is anchored, joins the Ships collision group, and makes no SetNetworkOwner call. goLive then unanchors every part and re-asserts server ownership. adoptPart's parent-then-unanchor in one frame, plus SetNetworkOwner(nil) on a live ship, keeps welds and ownership intact. A Massless, non-colliding figurehead or emblem does not change assembly mass, so a live swap cannot fling the ship. spawnAi never reaches step 7, so Ai_1 never gets a loadout.
- The require graph has no cycle: TutorialService requires HullService, HullService would add PlayerData, and PlayerData requires only PlayerSchema, Balance, Content and Remotes.
- schema-guard.mjs: S1 uses /SCHEMA_VERSION\s*=\s*(\d+)/ (first match), so the typed form `local SCHEMA_VERSION: number = 1` fails it, as the patch says. S2 and S3 need releases/.schema-snapshot.json, which only the publish/ship path writes (foreman.mjs:381); mirror-gate never writes it, so 'S0/S1 only (no snapshot)' is accurate. dataSchemaFile resolves relative to gamemaster/.
- exploit-lint E4 matches only the `name:UpdateAsync(` colon form. `pcall(store.UpdateAsync, store, ...)` and MemoryStore field functions never trigger it, and `function X:UpdateAsync(` would, as the patch warns.
- remote-audit R1 and R3: `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)` gives the leaf 'Shipwright_Equip'; the parameter names contain no REWARD_WORDS; no Shipwright_Buy handler exists, so there is no R1 orphan.
- The kid-safety greps on the current mirror (ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, Shipwright_Buy, TextBox, Decal, Texture, loadstring) all return 0 hits.
- Equip check 2: `x == x` and `x % 1 == 0` reject NaN and ±inf, because inf % 1 is NaN in Luau. The range check follows, and nothing is granted (loadout write only).
- TutorialService: moving start() after the load leaves `_states` nil, so no step or fight step can pass before the restore. CannonService (149, 276) and AiShipService.isValidTarget (167) gate on TutorialComplete, so nothing fires or duels during Loading. HullService line 414 credits each hitter once per beginSinking (guarded by state.sinking), so the saved stats.shipsSunk cannot double-count, and the ShipsSunk attribute stays unseeded.
- CourseService.checkShip: with a restored CourseGate = #gates, it takes the done branch, and fightRunning points the bearing up the lane and then at Sparring.Center (lines 204-211), so restoreComplete is sufficient. The ShipVisuals.onCourseComplete (469-473) and HudController refreshTutorial/refreshFightRow (436-497) line references match the mirror.
- FigureheadPlinth.json has exactly two boxes (Plinth 14x3x6, PlinthTrim 16x1x8), so parts mode adds 2 parts and the Workspace total of 164 holds. The Counter-to-Plinth distance is about 17.2 studs; the prompt reach of 8 covers the stand points.
- Data plan: defaults are written only on New; Failed and Newer are never written; corrupt data returns nil (no overwrite); retries are bounded; BindToClose waits at most 25 s and is a no-op in Memory mode; the store is resolved lazily in pcall; there is no memory fallback outside IsStudio; Studio Store mode uses a _Studio_<tag> store name. The lock gaps are listed as issues.

