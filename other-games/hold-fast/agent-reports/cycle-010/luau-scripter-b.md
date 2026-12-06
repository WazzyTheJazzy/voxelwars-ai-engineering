=== SCRIPTER REPORT ===
Cycle: 10
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-010/luau-scripter-b.md
Architecture: gamemaster/architecture.md (M3 Customize revision, commit 06fa3ae)
Mode: A full build (part B, client side; phases 1 and 2)
Task: the M3 client, Build Order M3 step 2 item 4.
- ShipwrightGui and ShipwrightBeacon, built in Edit.
- ShipwrightController.
- The M3 changes to HudController and ShipVisuals.
- The phase-2 cross-check against part A's code, then the play-session checks.

Scratch folder for every file named below: C:\Users\aiden\AppData\Local\Temp\claude\C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox\23e9367c-4995-436e-9371-0fac0dbbbc4c\scratchpad\c10b\
Each Studio Source below is byte-identical to its scratch copy: ShipwrightController.client.luau, HudController.client.luau and ShipVisuals.client.luau.

SCRIPTS CREATED:
- StarterGui.ShipwrightGui.ShipwrightController (LocalScript, 648 lines, Enabled = true, djb2 2810557282) — wires ShipwrightGui and ShipwrightBeacon.
  - Open: on the local ShipwrightPrompt trigger, on the prompt's ShipwrightTab, else on the last tab. It closes again if ShipwrightOpen is not true within Shipwright.OpenConfirmSeconds.
  - Close: CloseButton, ShipwrightOpen turning false, AtHelm or AtCannon turning true, or CharacterRemoving. Close destroys the preview clone.
  - Tiles: rebuilt per tab from Content.LoadoutOptions. The check and EquippedRing follow Loadout<SlotId> only.
  - Sending: the picks are paced to at most one `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)` per SendGapSeconds. An unconfirmed pick snaps back after PendingSeconds.
  - Dimming: Interactable false plus Dim unless DataState is Ready. StatusIcon shows while DataState is Unsaved.
  - Preview: a stripped clone of your own ship, rebuilt only while the panel is open, with one rebuild pending at most.
  - Beacon: the five conditions, plus the ReadyToastDelaySeconds hold after a live FightComplete.
  - Phase 2 changed two things (see ISSUES #1 and #2):
    - the preview Camera is made on the client;
    - the live-versus-restored FightComplete test now works under deferred signals.

SCRIPTS MODIFIED:
- StarterGui.ShipHud.HudController (LocalScript, 1431 -> 1490 lines, djb2 3436891385 -> 3819560233) [rewrite: 9 exact-string edits, uniqueness-checked; the djb2 equals the phase-1 prepared file]. What changed:
  - The DataState load gate:
    - TutorialPanel is hidden at start and on refreshTutorial's first line;
    - the as-built "keep the first step's static text" return now hides it too;
    - onPlayerAttribute gains a DataState branch. When the data is not loaded it hides the panel and returns. When it is loaded, it calls refreshTutorial only while a chain runs, hides the panel otherwise, then calls refreshCompass.
  - The Shipwright watcher: a task.spawn after the wiring, before the final `task.defer(startGuide, hud)`. It follows ShipwrightGui.Enabled into `_shipwright.open` and sets GuideLayer.Visible.
  - The ActionButton and ReturnButton rules gain `and not _shipwright.open`.
  - It adds exactly 2 top-level locals: `_shipwright` and `dataLoaded`. 161 lines start with `local` (the cap is 161).
- StarterPlayer.StarterPlayerScripts.ShipVisuals (LocalScript, 610 -> 628 lines, djb2 3211889445 -> 1779550398) [rewrite: phase-1 edits, then 6 exact-string edits in phase 2, final djb2 equal to scratch]. What changed:
  - A CourseComplete restored at join never bursts the finish flags; a live finish still does.
  - The check runs in task.defer after the signal batch. It bursts only if no DataState change was handled since the CourseComplete handler ran and DataState reads "Ready" or "Unsaved".
  - It adds 1 top-level local, `_dataStateEvents`, and 1 DataState connection. The spec said "no new top-level local"; ISSUES #2 gives the reason. 94 lines start with `local`, far below the 200 limit.

REMOTES:
- Shipwright_Equip (RemoteEvent, client->server, payload: slotIndex: number (1..#Content.LoadoutSlots), optionIndex: number (1..#Content.LoadoutOptions[slot.Id])) fired by StarterGui.ShipwrightGui.ShipwrightController (`Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)`, with `Remotes` a local table keyed by the leaf name), handled by ServerScriptService.Services.ShipwrightService (line 212: `Remotes.Shipwright_Equip.OnServerEvent:Connect(` then `function(player: Player, slotIndex: unknown, optionIndex: unknown)` on line 213). The payload shape matches. A play session proved it end to end (VERIFICATION, P4).

INTERFACE CONTRACT:
- N/A (mode A). What the client relies on was cross-checked against part A's code in Studio, and every name matches:
  - `DataState`: PlayerData:760/802/804/815 writes "Loading", "Ready" and "Unsaved".
  - `Loadout` .. slot.Id: PlayerData:85/450.
  - `ShipwrightOpen`: ShipwrightService:24, its only writer.
  - `FightComplete`: TutorialService.
  - `ShipwrightTab = "Figurehead"`: on Workspace.Map.HarborCove.FigureheadDisplay.FigureheadPlinth.Plinth.ShipwrightPrompt. The Counter's prompt has no ShipwrightTab.
  - Prompts are named `ShipwrightPrompt`.
  - Balance.Shipwright: OpenConfirmSeconds, SendGapSeconds, PendingSeconds, PreviewRefreshSeconds, ReadyToastDelaySeconds, BeaconPosition, BeaconMaxStuds, PreviewFieldOfView, PreviewViews.
  - Content: LoadoutSlots, LoadoutOptions, LoadoutSlotIndex.
- The client writes one attribute: `Selected` (boolean, client-local) on each SlotTabs tab button, true on the tab shown. It is the hook for the ui-designer's selected-tab styling.

INSTANCES CREATED:
- StarterGui.ShipwrightGui (ScreenGui) — ResetOnSpawn false, IgnoreGuiInset true, Enabled false, DisplayOrder 5, ZIndexBehavior Sibling.
- StarterGui.ShipwrightGui.Panel (Frame) — Pos (0.31,0.27), Size (0.48,0.69), #3A3F45 at 0.2.
- StarterGui.ShipwrightGui.Panel.ShipPreview (ViewportFrame) — Pos (0,0), Size (1,0.45), Active false.
- StarterGui.ShipwrightGui.Panel.ShipPreview.PreviewCamera (Camera) — built in Edit per the brief. Cameras do not replicate, so the controller makes the client's own PreviewCamera at run time and sets it as CurrentCamera.
- StarterGui.ShipwrightGui.Panel.SlotTabs (Frame) — Pos (0,0.47), Size (1,0.20), with TabLayout (UIListLayout: Horizontal, LayoutOrder).
- StarterGui.ShipwrightGui.Panel.SlotTabs.HullStripe / SailPattern / Figurehead / Flag (TextButton) — Size (0.2,1), LayoutOrder 1-4, Text 🎨 ⛵ 🐬 🚩.
- StarterGui.ShipwrightGui.Panel.SlotTabs.CloseButton (TextButton) — Size (0.2,1), "✕", LayoutOrder 5.
- StarterGui.ShipwrightGui.Panel.Options (Frame) — Pos (0,0.70), Size (1,0.26), with OptionLayout (UIListLayout: Horizontal, LayoutOrder, centred).
- StarterGui.ShipwrightGui.Panel.Options.OptionTemplate (TextButton) — Size (0.25,1), Visible false, Text "". Children:
  - Swatch (Frame, z1);
  - Glyph (TextLabel, z2);
  - NameLabel (TextLabel, z2), with a UITextSizeConstraint named TextSizeLimit, MinTextSize 14;
  - Check (TextLabel "✓", Pos (0.68,0), Size (0.32,0.32), Visible false, z3);
  - Dim (Frame, #23262A at 0.5, Active false, Visible false, z4);
  - EquippedRing (Frame, Active false, Visible false, z5), holding a UIStroke named RingStroke (Border, #FFB43B, 3 px);
  - PendingRing (Frame, same), holding a UIStroke named RingStroke (Border, #F2EBDD, 3 px).
  - The tile itself holds no UIStroke. That one is the ui-designer's.
- StarterGui.ShipwrightGui.Panel.StatusIcon (TextLabel) — "💾✕", Pos (0.02,0.02), Size (0.12,0.12), Visible false.
- StarterGui.ShipwrightBeacon (BillboardGui) — ResetOnSpawn false, AlwaysOnTop true, Size fromOffset(56,56), LightInfluence 0, Enabled false. Its BeaconGlyph is a TextLabel "🎨", Size (1,1), on a disc (a UICorner named Disc, CornerRadius 0.5).
- Run time only, client-local:
  - Workspace.Terrain.ShipwrightBeaconPoint (Attachment at (-55.5, 24, 290), the beacon's Adornee; MaxDistance 1200);
  - PlayerGui.ShipwrightGui.Panel.ShipPreview.PreviewCamera (the client's Camera).

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - Every write checks the base djb2 before any edit, applies uniqueness-checked plain-find edits, and refuses to write unless the result's djb2 equals the scratch file.
  - Read back after writing:
    - HudController 3819560233 (1490 lines);
    - ShipVisuals 1779550398 (628 lines);
    - ShipwrightController 2810557282 (648 lines).
  - Line 1 is `--!strict` and the last 10 lines match in each. Each compiles with loadstring, and HudController and ShipVisuals also compile with +10 extra top-level locals. HudController's headroom is +36.
  - Baselines untouched: GuideView 4214399705, GuideRules 2985113534, GuideTrail 2405616272, UIAnimations (ShipHud) 3772548571.
  - Studio holds 32 LuaSourceContainers, all --!strict: the 31 game scripts plus the Game Master's build-time ServerStorage.VoxelKit.VoxelBuilder.
- [x] Remote cross-reference (R1): ShipwrightController fires `Remotes.Shipwright_Equip:FireServer(slotIndex, optionIndex)`, and ShipwrightService:212 handles `(player, slotIndex: unknown, optionIndex: unknown)`. The shapes match. There are 5 remotes and no Shipwright_Buy.
- [x] Purchase-finished handlers are UI-only (R2): none exist. ProcessReceipt assignments in place: 0 (place-wide script_grep).
- [ ] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  - Not applicable: this part writes no server handler (ShipwrightService is part A's, and its handler starts with RateLimiter.allow). The client sends two integers from its own loops.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4): the three client scripts make no DataStore call. SCHEMA_VERSION = N/A (part A's PlayerSchema, v1).
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - Kid-safety greps on the three scripts each return 0: ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, Shipwright_Buy, TextBox, Decal, Texture, loadstring, MemoryStoreService, TakeDamage, BreakJoints, TODO, FIXME.
  - The only `wait(` is `task.wait`.
  - There are 0 TextBox instances in the whole place.
  - The controller never writes a tile's BackgroundColor3; its only BackgroundColor3 write is the Swatch.
- [x] StyLua `--check` and Selene (the gamemaster configs, std roblox) return 0 findings on all three final sources.
- [x] Instances proved with search_game_tree / inspect_instance: the whole ShipwrightGui and ShipwrightBeacon trees, with every property above read back.
- [x] Play-session checks. Four sessions, Memory mode, local Play only, no Dev attribute set, real store never opened. Transports, all reported: character_navigation; Client `prompt:InputHoldBegin/End` for the prompts; user_mouse_input on GUI instance paths for taps; the Server DevHooks Rejoin and FailNext.
  - P1 clean boot:
    - mode Memory, DevHooks present, `data=Ready tutStep=1`, loadout HarborBlue/Canvas/Gull/Crew;
    - Ai_1 has no FigureheadId, no FlagId and no Emblem;
    - Client RenderStepped is 31/s. TutorialPanel shows "1/8" at Ready, and the beacon is off;
    - HullStripe tiles are built with the check on HarborBlue, the tabs carry `Selected`, and the beacon is adorned at (-55.5,24,290) with MaxDistance 1200.
  - P2 open at the Counter: `open=true`.
    - Client: ShipwrightGui enabled; ActionButton, ReturnButton and GuideLayer hidden; TutorialPanel kept; beacon off;
    - HarborBlue shows the check and the EquippedRing;
    - the preview is `PreviewShip`: 0 tags on it and every descendant, OwnerUserId nil, ShipId nil, 0 prompts, 0 GUIs, 0 joints, 175 parts, pivot (0,0,0);
    - no instance tagged Ship sits under PlayerGui;
    - the capture shows the port side in the panel.
  - P3 tiles for all 4 tabs:
    - Stripes: 4 colour swatches.
    - Sails: Canvas f2ebdd, Sky 7fc4ec, Sunset f6b38a.
    - Figureheads: glyphs 🐦 🐬 🐢 with no swatch.
    - Flags: Plain 🚩 on 2e6fb5, Star ★ on 2e6fb5, Wave 〰 on 3e8e5e.
    - Every tile has its DisplayName, and the selected-tab attribute follows the tab.
  - P4 taps equip through the remote (server reads):
    - CoralRed: `stripe=CoralRed port=d9534f stbd=d9534f` within 0.8 s;
    - then Sunset, Dolphin and Star, each on its own tab;
    - final: `stripe=CoralRed sails=Sunset figure=Dolphin flag=Star`, `sail=f6b38a half=f6b38a furled=f6b38a`, `fig=UnionOperation@0.00,4.50,-34.50 size=4,5,5 weld=true figs=1`, `emblem=0.00,42.50,0.00 emblems=1`, `parts=176 welds=171 motors=4 owner=server`, health 100/100;
    - on the client the check moved to each new tile with no pending ring left;
    - the preview redrew each change: stripe d9534f, SailFull f6b38a (Transparency 0, SailHalf 1), Figurehead and Emblem at their ship-local points, camera per tab;
    - captures: Sunset sail, Star emblem, Dolphin at the bow.
  - P5 close:
    - CloseButton: panel shut, clone destroyed, ActionButton "🎨 Shipwright" and GuideLayer back;
    - reopening at the Counter kept the last tab (Flag);
    - walking to (-30,4,290): the server set `open=false` and the client closed, destroying the clone.
  - P6 the Plinth opens the Figurehead tab, with the check and ring on Dolphin and a preview.
    - The first Plinth try fired nothing: it was issued in the same instant navigation returned. The retry fired both Triggered and PromptTriggered, so this was transport timing.
  - P7 drill D2 client reads, fresh session:
    - D2a Rejoin `{"tutorialComplete":true,"fightComplete":false}`: Ready at +0.3 s, `tutStep=9 fightStep=1 fight=false course=true gate=4 sunk=0`. Client +1 s: TutorialPanel "1/5", GuideCue World:Gangplank, beacon off. PASS.
    - D2b Rejoin `{"fightComplete":true}`: Ready at +0.3 s, `fightStep=6 fight=true course=true gate=4 sunk=0`. Client +1 s: TutorialPanel hidden, GuideCue Off, Toast hidden, beacon on in the same frame as DataState Ready (log 22.07). PASS.
    - Flash check on a further no-seed Rejoin: a RenderStepped and Heartbeat sampler over 100 frames saw TutorialPanel.Visible true in 0 of them. No 5/5 flash.
  - P8 the restored CourseComplete does not burst. The FinishGate is streamed in at the harbor, and after both restores `Burst` is still absent.
  - P9 live edges still work. Test transport: server SetAttribute of FightComplete and CourseComplete false, then true.
    - The beacon turned on 4.03 s after the live FightComplete;
    - the live 5/5 showed and hid after 3.0 s;
    - the live CourseComplete created and emitted `Burst`.
  - P10 Unsaved (DevHooks FailNext 3, then Rejoin): `data=Unsaved` at +3.2 s.
    - On opening: every tile Dim and Interactable false, StatusIcon visible, beacon off;
    - a KelpGreen click changed nothing (`stripe=HarborBlue port=2e6fb5`);
    - a recovery Rejoin set `open=false`: the panel closed, the clone was destroyed, and StatusIcon hid.
  - The console showed no script error in any session. Its only lines were PlayerData's intended FailNext warns and Studio's "VirtualInput ... hits CoreGUI" notes: the mouse-move path crosses the chat corner, not the panel, which spans x 512..1304 and y 253..1049 on 1651x1153.
- [x] End state: Studio in Edit; ServerStorage has no attributes and no DevHooks; ShipwrightGui and ShipwrightBeacon Enabled false in Edit.

ISSUES:
#1 [MEDIUM]: The Edit-built PreviewCamera never reaches PlayerGui (fixed this cycle)
Location: StarterGui.ShipwrightGui.Panel.ShipPreview.PreviewCamera; ShipwrightController
Expected: the UI Brief's "child Camera PreviewCamera = its CurrentCamera" reaches the client   Actual: Camera instances do not replicate. The first play session showed an infinite yield on `ShipPreview:WaitForChild("PreviewCamera")`, and the controller never finished loading.
Impact: before the fix, no panel, no tiles and no beacon.
Fix: luau-scripter (done). The controller uses a PreviewCamera if one is present and otherwise makes the client's own, then sets CurrentCamera. The Edit Camera stays, per the brief.
#2 [MEDIUM]: Under deferred signals, a restored flag already reads DataState "Ready" in its own handler (fixed this cycle)
Location: ShipwrightController.onFightComplete; ShipVisuals.onCourseComplete
Expected: the spec's test "turns true while the client already reads DataState Ready or Unsaved" tells a live edge from a restore   Actual: the restore and the Ready edge land in one signal batch, so each handler read "Ready". The first D2b read held the beacon 4.4 s, and the phase-1 ShipVisuals guard would have burst the far flags, which are streamed in at the harbor.
Impact: before the fix, a returning kid waited 4 s for the beacon and could see a stray finish burst at join.
Fix: luau-scripter (done). Both scripts count DataState changes. The decision is taken after the batch: a DataState change handled right behind the flag means a restore.
- ShipwrightController holds the beacon at once and releases it in task.defer.
- ShipVisuals bursts only from task.defer.
- This adds one top-level local to ShipVisuals, `_dataStateEvents`, against the spec's "no new top-level local". The architect should record this. HudController needs no change: its DataState branch runs last in the batch and decides the final state.
#3 [LOW]: CloseButton's "✕" renders as a missing-glyph box
Location: StarterGui.ShipwrightGui.Panel.SlotTabs.CloseButton (GothamBold)
Expected: a visible close mark   Actual: GothamBold has no U+2715, so the captures show a tofu box. The ✓ and 💾 glyphs render.
Impact: the close tab is recognisable only by its position.
Fix: ui-designer — a font that has ✕, or a plain "X", in the step-5 styling.
#4 [LOW]: A tap on the equipped tile withdraws that slot's pick if the pick is still unsent
Location: ShipwrightController.onTilePressed
Expected: "does nothing"   Actual: it fires nothing and drops an unsent pick of that slot, so the slot's latest pick is the look it already has.
Impact: this only matters within the 0.35 s send gap.
Fix: luau-reviewer — accept, or drop the 4-line branch.
#5 [LOW]: The preview strip list is a superset of the brief's
Location: ShipwrightController.STRIPPED_CLASSES
Expected: ProximityPrompt, BillboardGui, SurfaceGui, ParticleEmitter, Light, JointInstance, WeldConstraint   Actual: those, plus Constraint, Sound and BaseScript.
Impact: none.
Fix: luau-reviewer — accept.
#6 [LOW]: The selected-tab look and the preview framings are left to the ui-designer
Location: SlotTabs.<SlotId> attribute `Selected`; Balance.Shipwright.PreviewViews
Expected: the ui-designer styles the selected tab and tunes the views   Actual: the attribute is set. In the captures, the Flag view is close and edge-on and the SailPattern view crops the hull.
Impact: cosmetic.
Fix: ui-designer — step 5.

WAITING ON AIDEN:
- None

FIX ROUND 1 (luau-reviewer-client.md: #1 and #2; #3 is the architect's, #4 the ui-designer's):
- #1 [MEDIUM] StarterGui.ShipHud.HudController — FIXED. The startup `refreshTutorial()` is replaced by the reviewer's exact block, so the first state goes through the load gate:
  ```lua
  -- [M3] The load gate decides the first state too: when the data finished loading before this
  -- script connected AttributeChanged (a slow join), no DataState change will arrive, and a plain
  -- refreshTutorial() would show a restored kid 8/8 or 5/5 for Ui.ToastSeconds.
  onPlayerAttribute("DataState")
  refreshHelm()
  refreshCannonPanel()
  ```
  - [surgical: one exact-string edit on `\nrefreshTutorial()\nrefreshHelm()\nrefreshCannonPanel()\n`, uniqueness-checked, written only if the result's djb2 equals scratch.]
  - VERIFIED:
    - djb2 3819560233 before and 199740849 after, equal to scratch HudController.client.luau;
    - 1490 -> 1493 lines, line 1 `--!strict`, the last 10 lines unchanged, the block read back at lines 1459-1465;
    - loadstring OK, and OK with +10 extra top-level locals;
    - 161 lines start with `local`, against 159 in the cycle-9 base: still exactly 2 new top-level locals (`_shipwright`, `dataLoaded`);
    - StyLua `--check` and Selene both return 0.
- #2 [LOW] StarterGui.ShipHud.TutorialPanel — FIXED. Visible is set false in Edit. Line 104's hide stays, and refreshTutorial still shows the panel whenever a step applies.
  - VERIFIED: Edit read `TutorialPanel.Visible=false`.
- The reviewer's runtime check (local Play, Memory mode):
  1. In Edit, `ServerStorage.DevSeedJson = '{"tutorialComplete":true,"fightComplete":true}'`.
  2. Start play, then at once a Client sampler: 40 reads, 0.1 s apart.
     - Result: `visibleTrue=0`. Every sample read `Visible=false`, StepCounter "1/8" (the untouched static text) and DataState Ready.
     - DataState already read Ready at the first sample, so this is the static path the reviewer named.
     - Server: `data=Ready tutStep=9 tut=true fightStep=6 fight=true course=true`. Client: GuideCue Off, beacon on.
  3. Stop play, clear DevSeedJson in Edit. ServerStorage has 0 attributes and no DevHooks.
  - Fresh player (no seed, a new session): 20 samples read `Visible=true`, "1/8", "Board your ship" and DataState Ready. Server: `data=Ready tutStep=1 tut=false fight=false`, beacon off. PASS.
  - The console showed only the PlayerData Memory-mode line. There was no script error.
- The kid-safety greps on HudController each return 0: ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, Shipwright_Buy, TextBox, Decal, Texture, loadstring, MemoryStoreService, TakeDamage, BreakJoints, TODO, FIXME. The only `wait(` is `task.wait`.
- Main was not touched; scripter A owns it. No play session ran before the fix was written.
- End state:
  - Studio in Edit, with no ServerStorage attributes and no DevHooks;
  - HudController 199740849, ShipwrightController 2810557282, ShipVisuals 1779550398;
  - unchanged baselines: GuideView 4214399705, GuideRules 2985113534, GuideTrail 2405616272, UIAnimations 3772548571.

PREVIEW VIEWS (the ui-designer's two framing findings; Balance only):
- Script modified: ReplicatedStorage.Shared.Config.Balance (ModuleScript, 535 -> 536 lines, djb2 1963061823 -> 3372350651). Only the Shipwright.PreviewViews block changed, through uniqueness-checked plain-find edits in two writes:
  - Write 1 applied the proposals as given (djb2 3154666225).
  - Write 2, after the live captures, set the final values plus one comment line.
- Final values:
  - `SailPattern = { From = Vector3.new(34, 16, 95), LookAt = Vector3.new(0, 14, 0) }`. The ui-designer proposed From (34,16,-95).
  - `Flag = { From = Vector3.new(11, 43.5, -2), LookAt = Vector3.new(0, 42.5, -0.5) }`. The ui-designer proposed From (-24,44,-3), LookAt (0,43,0).
  - HullStripe, Figurehead and PreviewFieldOfView (40) are unchanged.
- The comment above PreviewViews gains: "SailPattern and Flag view the lit +Z and +X faces (ShipPreview's light travels along (-1, -1, -1)), so their colours read true."
- Why the proposals were adjusted (captured live):
  - The proposals framed the whole sail and hull, and the flag with its emblem. Both looked at the unlit faces, though. ShipPreview's LightDirection is (-1,-1,-1), so only the +X, +Y and +Z faces are lit.
  - The Canvas sail read grey, not cream, and the blue flag read navy.
  - The proposed flag view also left the flag small, about 110 px of a 792x358 preview.
  - Mirroring each camera to the lit side fixes the colours. For the flag, it also moves in from 24 to 11 studs, about 8° off the face normal. MastFlag is 2x3x5 at (0,42.5,-0.5), so its face normal is ±X. The Star emblem is 4x3x4.
  - Candidates were tried on the client's preview camera in play, as a test transport, before any Balance write.
- VERIFIED:
  - Write 2 read back djb2 3372350651, 536 lines, line 1 `--!strict`, ending `return deepFreeze(Balance)`.
  - loadstring plus a pcall run: every level is frozen (Balance, Shipwright, PreviewViews, and the Flag and SailPattern rows), and PreviewFieldOfView reads 40.
  - StyLua `--check` and Selene return 0 on the edited block, checked in its exact nesting with a snippet in scratch (views-snippet.luau). Only numeric literals and one comment line changed.
  - Live, in a fresh play session through the real code path: the prompt opened the panel at the Counter, the Star tile was tapped (Memory store, session only), and the Flag tab's camera read (11,43.5,-2), FOV 40, emblem at (0,42.5,0).
    - The capture shows the flag face-on in true blue, with the gold Star emblem large and clear.
    - The SailPattern tab's camera read (34,16,95). The capture shows the whole sail in true Canvas cream plus the whole hull, bow to stern and keel to masthead.
- Captures:
  - gamemaster/reports/cycle-010/ui-c10-preview-flag.png
  - gamemaster/reports/cycle-010/ui-c10-preview-sail.png
  - Rejected candidates stay in scratch: flag-candA.png and sail-candA.png. The first pass of the two report PNGs, at the proposed values, was overwritten by the final captures.
- Nothing else was touched. Unchanged:
  - StarterGui.ShipwrightGui.UIAnimations 3828292967;
  - HudController 199740849;
  - ShipwrightController 2810557282;
  - ShipVisuals 1779550398.
- The console showed only the Memory-mode line and Studio's "VirtualInput ... hits CoreGUI" transport notes (the mouse path crosses the chat corner). No script error.
- End state: play stopped, Studio in Edit (get_studio_state), 0 ServerStorage attributes, no DevHooks.

TOTAL: 4 scripts, 3305 lines (ShipwrightController 648 new; HudController 1493, ShipVisuals 628 and Balance 536 modified)
READY FOR REVIEW
