=== REVIEW REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/luau-reviewer-client.md
Architecture: gamemaster/architecture.md (M3 Customize revision, 7412 lines)
Task: code review round 1 of cycle 10 (M3 Customize), CLIENT scope: new ShipwrightController plus the ShipwrightGui and ShipwrightBeacon trees; the M3 diffs of HudController and ShipVisuals against a3358e8.
Scope: MEDIUM — 3 scripts read to their last line (2766 lines). ShipwrightController (648) was read in full. HudController (1490) and ShipVisuals (628) were read as the full diff against a3358e8, with every hunk in context plus the functions each hunk calls or is called by (HudController 36-104, 330-350, 425-530, 1105-1125, 1225-1330, 1380-1490; ShipVisuals 470-490, 606-628). 12 integration points checked. Out of scope: the data core (PlayerSchema, PlayerData) and the server integration (Main, ShipwrightService, LoadoutService, TutorialService), which have their own reviewers; I read them here only where the client depends on them. GuideView, GuideTrail, DeckFollow and ShipHud.UIAnimations are unchanged (their djb2 equals the baseline).
Completeness: every in-scope script read to its last line, counts matched (648/648, 1490/1490, 628/628). Studio's djb2 equals the f2dec81 mirror for all three (2810557282, 3819560233, 1779550398), so mirror line numbers are Source lines.
Play session: none (get_studio_state: Edit only); Edit read only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-prereview.json: 31 files, blocking 0, findings []. remote-audit, exploit-lint, content-lint, schema-guard, selene and stylua are all 0. Nothing to judge.

SCRIPTER ISSUES (luau-scripter-b.md), judged:
- #1 client-made PreviewCamera — ACCEPT.
  - Camera instances do not replicate, and the scripter saw the infinite yield.
  - previewCameraOf (ShipwrightController:95-104) reuses a Camera if one is present, else creates one (Instance.new, Name, then Parent). aimPreviewCamera sets it as CurrentCamera (375-377).
  - The Edit Camera stays as the brief's template and does no harm. The brief text (arch 3843) should say the client makes it: issue #3.
- #2 deferred-signal restore test and ShipVisuals' new `_dataStateEvents` — ACCEPT.
  - Server order at join: `DataState = "Loading"` (PlayerData:760), then the Loadout attributes, then TutorialService.start / CourseService.restoreComplete, then one Heartbeat, then markReady (Main:181-209, PlayerData:796-805).
  - A restore that arrives in its own batch reads "Loading", so there is no burst and no hold.
  - A restore that shares a batch with Ready queues the DataState handler before the task.defer check, so the counter moved: no burst, and the hold is released before render.
  - A live edge moves no counter.
  - The test is also correct under Immediate signals.
  - ShipVisuals has 94 top-level local declarations (93 before), far below Luau's 200. The "no new top-level local" rule protects HudController and GuideView, not this file. The architect should record it: issue #3.
- #3 "✕" renders as a missing-glyph box — ACCEPT as LOW for the ui-designer: issue #4.
- #4 withdraw on an equipped-tile tap — ACCEPT.
  - It sends nothing, which matches "does nothing" on the wire.
  - It withdraws only an unsent pick (ShipwrightController:440-446), so the slot's latest intent is the look it already has. A pick already sent is left to the server's answer and the snap-back.
  - Record it: issue #3.
- #5 strip superset — ACCEPT; it is safer.
  - BaseScript matters: a LocalScript cloned under PlayerGui would run.
  - A Sound would play.
  - Constraint is inert.
  - Record it: issue #3.
- #6 ui-designer hooks — ACCEPT.
  - `Selected` is written only on the four Edit-built tabs (478), as a client-local attribute.
  - PreviewViews are Balance rows.
  - The UI Brief already gives both to the ui-designer at step 5. No issue here.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 3)

#1 [MEDIUM]: HudController's first tutorial refresh skips the load gate, so a returning kid can see 5/5 (or 8/8) for 3 s at join
Location: StarterGui.ShipHud.HudController:1459   (mirror: StarterGui/ShipHud/HudController.client.luau:1459)
Expected: arch 1473 and the step-4 Client list: "a restored kid never sees 8/8 or 5/5 flash at join". When the data is loaded and no chain is running, TutorialPanel stays hidden.
Actual:
- The DataState branch (1283-1296) applies the gate only when DataState changes.
- The initial refresh at 1459 calls refreshTutorial() directly.
- If DataState already reads "Ready" when line 1442 connects AttributeChanged, no DataState change ever arrives. refreshTutorial then runs refreshFightRow (460-489), which shows the last fight row "5/5" and hides it only after Ui.ToastSeconds (3 s).
- Timing: the server marks Ready one load plus one Heartbeat after PlayerAdded (Main:181-209; +0.3 s in Memory mode). The HUD exists only after the character spawns and its require/WaitForChild chain (42-103) resolves, which on a phone join is routinely later.
- Existing checks miss this path:
  - the scripter's flash check (P7, 0 of 100 frames) ran on a DevHooks Rejoin, where the HUD was already running and the DataState branch decided;
  - walkthrough Part A step 1 reads at 5 s, after a 3 s flash has ended.
Impact:
- Every returning kid who finished the fight, the M3 audience, can see "🏁 Sink the practice ship 5/5" for 3 s on every join. That is exactly the flash the load gate exists to stop.
- A kid who has finished only the tutorial correctly gets their fight row, 1/5.
Fix: luau-scripter — replace the initial `refreshTutorial()` with a call to the DataState branch, so the first state goes through the same gate. This adds no top-level local; onPlayerAttribute is already a local above this point, at 1259.
Current code:
```lua
refreshTutorial()
refreshHelm()
refreshCannonPanel()
```
Replacement code (complete block, paste as-is):
```lua
-- [M3] The load gate decides the first state too: when the data finished loading before this
-- script connected AttributeChanged (a slow join), no DataState change will arrive, and a plain
-- refreshTutorial() would show a restored kid 8/8 or 5/5 for Ui.ToastSeconds.
onPlayerAttribute("DataState")
refreshHelm()
refreshCannonPanel()
```
Verification (Game Master, play session):
1. In Edit, set `ServerStorage.DevSeedJson = '{"tutorialComplete":true,"fightComplete":true}'`.
2. Start play, then at once run a Client sampler with execute_luau (Client). It loops 40 times, 0.1 s apart (`task.wait(0.1)`), and records `ShipHud.TutorialPanel.Visible`, `StepCounter.Text` and the player's DataState.
3. Read the result. After the fix, Visible must stay false throughout. Before the fix, any Visible = true with "5/5" reproduces the bug.

Studio's local join may start the HUD before Ready, so a clean Studio sample does not clear the unfixed line; the fix stands on the static path.

#2 [LOW]: TutorialPanel is Visible in Edit, so its static "⚓→ Board your ship 1/8" can render until HudController:104 runs
Location: StarterGui.ShipHud.TutorialPanel (Visible = true in Edit); StarterGui.ShipHud.HudController:104
Expected: arch 1472, "hidden while the player is not loaded: at start".   Actual: the hide runs after the require and WaitForChild chain (lines 42-103). The ScreenGui renders from the moment it is in PlayerGui.
Impact: at most the frames of that chain, usually under the join loading screen.
Fix: luau-scripter — in Edit, `game.StarterGui.ShipHud.TutorialPanel.Visible = false`. Keep line 104; refreshTutorial still shows the panel whenever a step applies. D1's "1/8 at Ready" read is unaffected.

#3 [LOW]: Record the as-built client refinements in the blueprint
Location: gamemaster/architecture.md 2125 (ShipVisuals M3), 2586-2618 (ShipwrightController Sending/Preview/Beacon), 3843 (UI Brief ShipPreview), 1471-1474 (HudController load gate)
Expected: the blueprint describes the code the next reviewer checks against.   Actual: five correct deviations are unrecorded:
- (a) PreviewCamera is made on the client, because Cameras do not replicate.
- (b) The restore test is "no DataState change handled between the flag's handler and a task.defer after it". It is used in ShipVisuals, with one new top-level local `_dataStateEvents` (94 total), and in ShipwrightController's beacon hold.
- (c) A tap on the equipped tile withdraws that slot's unsent pick.
- (d) The strip list adds Constraint, Sound and BaseScript.
- (e) After #1, HudController's first refresh runs the DataState branch.
Impact: a later cycle reviews against stale text and "fixes" correct code back.
Fix: architect — amend those lines (text only), after #1 lands.

#4 [LOW]: CloseButton "✕" has no glyph in GothamBold
Location: StarterGui.ShipwrightGui.Panel.SlotTabs.CloseButton (Text "✕", Font GothamBold)
Expected: a readable close mark.   Actual: the scripter's captures show a missing-glyph box. ✓ and 💾 render.
Impact: the close tab is recognisable only by its place. A kid can still walk away: the server closes the panel at 14 studs and the client follows.
Fix: ui-designer — at step 5, use a plain "X" (or a font that has U+2715), and check ★ (Star) and 〰 (Wave) on the Flag tiles in the same capture. No script reads CloseButton.Text.

KID SAFETY:
- Paid grants: no purchases in place. Place-wide script_grep finds 0 hits each for PurchaseFinished, ProcessReceipt and MarketplaceService, and no Shipwright_Buy remote exists.
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable. There are no paid random items and no trading. Every M3 row has PriceDoubloons 0, and the client never reads a price, currency, lock or random tile.
- Free text between players: no TextBox. The place-wide instance scan finds 0 in Workspace, StarterGui, StarterPlayer, ReplicatedStorage, ServerStorage, ReplicatedFirst and StarterPack, and script_grep "TextBox" finds 0. The Shipwright is pick-from-list tiles only. Decal and Texture: 0.
- Client-supplied amount/reward/position/outcome: none. ShipwrightController:392 sends only (slotIndex, optionIndex), both loop integers over Content. ShipwrightService:99-120 re-checks the type, integer, range, open record, distance, mode, writability, ownership and Sinking. HudController's remotes are unchanged.

VERIFIED CORRECT:
- Security:
  - The only M3 send is `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)` (ShipwrightController:392), written by the leaf name as R1 expects.
  - The indices come from the loops at 623 and 489 and are captured per tile at 512-514.
  - The server handler at ShipwrightService:212 takes `(player, slotIndex: unknown, optionIndex: unknown)` with the RateLimiter first (100).
  - Direction is right: all 4 FireServer sites are LocalScripts, and all 4 OnServerEvent sites are server modules.
  - The check and EquippedRing follow Loadout<SlotId> only (188-194). The client never decides ownership.
  - Tiles are dimmed and Interactable is false unless DataState is "Ready" (182, 195-198). onTilePressed refuses unless the panel is open and the data is Ready (431). A trigger at the helm or a cannon is ignored (563-568).
- Data: no client DataStore call. StatusIcon shows exactly while DataState is "Unsaved" (183).
- Memory and lifecycle:
  - Connections: ShipwrightGui and ShipwrightBeacon are ResetOnSpawn false, and the controller runs once per session. It makes 5 session connections (637-641) and 4 tab connections on the Edit-built tabs (627). Tile Activated connections are destroyed with their tiles on every tab switch (481). There is no Heartbeat or RenderStepped connection and no per-frame allocation.
  - Timers: every timer is token-guarded:
    - open confirm (547);
    - preview (358);
    - pending (394);
    - beacon (244, 250);
    - sender (413, with _senderScheduled).
  - Close: closePanel (522-531) is idempotent. It bumps both tokens and destroys the clone. It runs on:
    - CloseButton (637);
    - ShipwrightOpen false (594);
    - AtHelm or AtCannon true (597-600);
    - CharacterRemoving (640);
    - a refused open (547-551).
  - Preview rebuild: only while the panel is open:
    - on open (543);
    - on the own ship's InstanceAdded (615-619), through schedulePreview, which returns while closed (353);
    - on a Loadout change (585).
    One rebuild is pending at most (token 356-361).
  - The preview clone:
    - the tags come off it and every descendant before it is parented (296-302);
    - it is named PreviewShip, with OwnerUserId and ShipId nil (303-305);
    - every instance of the ten stripped classes is destroyed (306-310);
    - only then is it parented (345).
  - The Sloop template holds ProximityPrompt 8, SurfaceGui 1, PointLight 1, Motor6D 4, WeldConstraint 170 and 8 Interactable tags; all of them are removed. ShipVisuals' client Wake and Bubbles are ParticleEmitters and go too.
  - Beacon: it needs all of Ready, FightComplete, panel closed, never opened, all defaults and not held (221-231). A live FightComplete holds it for ReadyToastDelaySeconds (250-255); a restore is released in the same batch (244-249).
  - Sending:
    - pacing: at most one FireServer per SendGapSeconds 0.35 (410-418), against the server's 0.2 s cooldown;
    - one latest pick per slot (448-461);
    - an unconfirmed pick snaps back after PendingSeconds (394-400);
    - DataState leaving Ready drops the queue (603-605).
  - HudController locals: +2 top-level locals (`_shipwright` 345, `dataLoaded` 348), 161 lines starting with `local` (159 before). GuideView is unchanged (djb2 4214399705, same as baseline).
  - HudController buttons: ActionButton (1119) and ReturnButton (1320) gain `and not _shipwright.open`.
  - GuideLayer.Visible has one writer, HudController (1482). GuideView and GuideTrail never write it, and its Edit value is true.
  - TutorialPanel is hidden at start (104), in refreshTutorial while not loaded (492-495), and on an edge back to Loading (1287-1289).
  - The Shipwright watcher is one task.spawn after the wiring and before `task.defer(startGuide, hud)` (1470-1489).
  - ShipVisuals:
    - onCourseComplete (477-488) bursts only from task.defer, with no DataState change handled since and DataState Ready or Unsaved;
    - the counter is one connection (615-617);
    - a restore always lands before markReady, so it never bursts in either batch shape;
    - a live finish does burst (scripter P8/P9).
- Cross-system:
  - Balance.Shipwright holds every key the controller reads (Balance:476-498).
  - Content.LoadoutSlots, LoadoutOptions and LoadoutSlotIndex exist and are deep-frozen.
  - Both ShipwrightPrompts (Counter and Plinth) are inspected: ActionText "🎨 Shipwright", HoldDuration 0, MaxActivationDistance 8. Only the Plinth has ShipwrightTab = "Figurehead".
  - ShipwrightOpen's only writer is ShipwrightService.setOpen (48).
  - The Remotes folder holds 5 RemoteEvents and no Shipwright_Buy.
  - The ShipwrightGui tree matches the UI Brief:
    - ScreenGui: Enabled false, ResetOnSpawn false, IgnoreGuiInset true, DisplayOrder 5;
    - Panel (0.31,0.27) (0.48,0.69);
    - ShipPreview (1,0.45) with Active false;
    - four tabs plus CloseButton at (0.2,1);
    - OptionTemplate with Swatch, Glyph, NameLabel (+TextSizeLimit), Check, Dim (#23262A at 0.5, z4), EquippedRing (#FFB43B, 3 px) and PendingRing, all Active false;
    - StatusIcon.
  - The ShipwrightBeacon tree matches too: a BillboardGui (56x56 offset, AlwaysOnTop, LightInfluence 0) with BeaconGlyph "🎨" and a UICorner Disc.
  - ShipHud.UIAnimations is scoped to ShipHud, so it never wires the Shipwright tiles.
- Conventions:
  - `--!strict` is line 1 of all three scripts, and only task.* is used.
  - Instance.new sets Name and properties before Parent (100-102, 211-214).
  - Constants are UPPER_SNAKE, and every tunable is in Balance.Shipwright.
  - No tile BackgroundColor3 is written; the only BackgroundColor3 write is the Swatch's (499).
- M1/M2 client paths for a new player are unchanged apart from the gate:
  - TutorialPanel shows 1/8 once DataState is Ready (DataState branch → refreshTutorial);
  - a live FightComplete shows 5/5 and hides after 3 s;
  - a live CourseComplete bursts (scripter P1 and P9).
- Not confirmed:
  - #1's timing in Studio (the sampler under #1 shows it);
  - the ✕, ★ and 〰 glyphs and the four preview framings (ui-designer captures, step 5).

WAITING ON AIDEN:
- None

FIX ORDER: #1, then #2 (independent). #3 comes after #1 lands, because it records #1. #4 is for the ui-designer at step 5.

VERDICT: NEEDS FIXES
