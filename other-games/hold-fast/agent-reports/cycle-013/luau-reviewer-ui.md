=== REVIEW REPORT ===
Cycle: 13
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-013/luau-reviewer-ui.md
Architecture: gamemaster/architecture.md
Task: Cycle 13 "Post-Charts LOW batch" (TYPE C), first review of the client/copy half: ShipwrightController #31, ShipVisuals #30, ChartService #42, ChartController comments, the Game Master's ChestLabel writes (#41), and kid safety across the batch.
Scope: FOCUSED — 2 scripts read in full (ShipwrightController 931 lines, ChartController 90 lines), 2 read by changed range plus header, callers and tail (ChartService 1-75, 150-260, 560-575; ShipVisuals 1-100, 160-340, 620-633), 11 integration points checked; out of scope: Balance, GuideRules and GuideView (the parallel reviewer), and every script this batch left byte-identical.
Completeness: every in-scope script or range read to its last line. Studio byte counts equal the fresh mirror 13a (manifest at 2026-09-29T17:59:15Z): ShipwrightController 33542, ShipVisuals 23862, ChartController 3786, ChartService 21120, HudController 70943, ShipwrightService 11635. Tails seen: `refreshBeacon()` :931, `refresh()` :90, `return table.freeze(ChartService)` :575, `task.spawn(watchLighthouse)` :633.
Play session: none (get_studio_state: Edit only). I read the Edit datamodel only.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- gate-prereview.json: 38 files, blocking 0, findings []. schema-guard is clean against v2, and PlayerSchema is byte-identical. Nothing to judge.

ISSUES: 0 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 0)

KID SAFETY:
- Paid grants: no purchases in the place. script_grep `MarketplaceService`, `PurchaseFinished` and `ProcessReceipt` each find 0 hits.
- ProcessReceipt count: 0, and no products are sold.
- PolicyService: not applicable. There are no paid random items and no trading. `PolicyService` has 0 hits, and ChartService's header reads "Nothing here is sold, random or tradeable" (ChartService:9).
- Free text between players: none. search_game_tree finds no TextBox in the game. The only hit is RobloxPluginGuiService.MaterialPicker, which is Studio's own plugin UI.
- Client-supplied amount/reward/position/outcome: none. The batch adds no remote, no FireServer and no handler, and it changes no payload. ShipwrightController still sends only (slotIndex, optionIndex) at :556 and :669, both unchanged.
- Copy (#42): the text is "🧰 Chest worth 150 🟡" on the board and "Chest worth 150 🟡" in the ObjectText. It is a statement of value. It has no "Buy", no sale, no timer, no urgency, no odds and no reveal, and no longer has the Shipwright's "· N 🟡" / "🟡 N" price shape (compare ShipwrightController :60-63).
  - Glyph rule: WORTH_FORMAT's only non-ASCII code point is U+1F7E1, and CHEST_GLYPH is U+1F9F0. Both are proven, and U+00B7 has left the string. No new glyph.
  - ShipwrightController and ShipVisuals add no text at all.

VERIFIED CORRECT:
- Security:
  - #31's hide and restore are client-local. ShipwrightController is a LocalScript (RunContext Legacy) under StarterGui, so it runs in PlayerGui. Its writes to `ProximityPrompt.Enabled` (:775, :784) never replicate, and the server-side prompts stay Enabled, so ShipwrightService's Triggered path is unchanged.
  - No server script writes a ShipwrightPrompt's Enabled. A place-wide script_grep for `%.Enabled =` finds only CargoService's beacon on the server. The mirror grep of ShipwrightService for `Enabled` finds 0 hits; its only write is the player attribute ShipwrightOpen (:58).
  - HudController's filter never tracks a ShipwrightPrompt:
    - considerPrompt (:1484-1497) watches only prompts that carry OwnerOnly, AfterTutorial, WhenLeaking or InSparringOnly, or a `_cargo.filtered` attribute (:514-523: WhenCarrying, WhenBankable, WhenAshore, WhenMooredAt, WhenEmptyHanded, ForUserId, AfterTreasure, ForChartSpot).
    - In Studio the Counter's prompt has attributes {} and the Plinth's has {ShipwrightTab=Figurehead}, so neither is tracked.
    - applyFilter (:1450-1460) re-enables only prompts in its own `_hiddenPrompts`, which is a separate table in a separate script.
  - ChartService (#42) is display only. The server writes the text from Content (DailyCharts rows 0-3 all name BonusTypeId "Chart", Value 150). No client input reaches it.
- Data: untouched. No DataStore, PlayerData or schema line changed in the four scripts; PlayerSchema is byte-identical (gate).
- Memory and lifecycle:
  - Every close path runs closePanel (:790-801), which calls restoreShipwrightPrompts at :799:
    - CloseButton (:920);
    - ShipwrightOpen turning not-true while open (:865-868). This includes the server's distance close at Balance.Shipwright.MaxDistance 14;
    - AtHelm or AtCannon turning true while open (:869-872);
    - CharacterRemoving (:924);
    - the refused-open confirm after OpenConfirmSeconds 1 (:818-822).
    - No other script writes ShipwrightGui.Enabled. HudController only follows it (:1975-1994).
  - Nothing can hide twice without a restore in between. `_open` is set true only in openPanel, behind the `if _open then return` guard (:804-806), and false only in closePanel, which always restores and `table.clear`s (:787). A second open therefore never double-records, and a close with nothing hidden is a no-op. `_hiddenPrompts` holds at most 2 entries, and they are released on every close.
  - The restore gives back only what the open hid. The hide records a prompt only if it is named PROMPT_NAME and currently Enabled (:770-777), so a prompt that was already disabled is never touched.
  - Respawn cannot strand a prompt. ShipwrightGui.ResetOnSpawn = false (Studio read), so the controller and its `_hiddenPrompts` survive a respawn. CharacterRemoving closes and restores in any case.
  - Streaming cannot leave a prompt disabled for the session. A stream-in creates a fresh instance whose Enabled comes from the server (true). The client-local false dies with the old instance, and the old reference is dropped at the next close.
    - In practice a stream-out while the panel is open is not reachable. The Counter (-55.5, 6.5, 290) and the Plinth (-47, 5.5, 305) are 17.3 studs apart, and the server closes the panel at 14 studs from the triggered prompt.
  - ShipVisuals (#30):
    - The UICorner `PipCorner` (CornerRadius PIP_CORNER = UDim.new(0, 4), :76-77) is created and parented to newPip (:226-229) before `newPip.Parent = pips` (:230).
    - refreshPips (:209-239) is the only pip creation path. Its callers are watchShip → refreshPractice (:322-326), on HullHealth/MaxHealth changes and on the first bind.
    - The loop bound `math.max(count, #pips:GetChildren())` (:213) is unchanged. It counts PlankPips' direct children (the Pip frames plus PipLayout), and a UICorner under a pip is a grandchild.
    - A destroyed pip takes its corner with it. The 4 px radius matches every HelmPanel SailGauge and RudderGauge pip (Studio read: UICorner r = 0, 4).
- Cross-system:
  - ChartService (#42):
    - WORTH_FORMAT is "Chest worth %s 🟡" (:60).
    - `local valueText = string.format(WORTH_FORMAT, tostring(bonus.Value))` (:222). `%s` over a string never raises an error, even for a fractional Value.
    - ChestLabel.Text (:224) and ChartPrompt.ObjectText (:225) both take that valueText, and IsleLabel (:223) is unchanged.
    - The mirror diff 720c09b..68f58a8 has exactly three hunks here: the constant, the comment and :222. No other copy changed.
    - ChestLabel's only writer is ChartService (script_grep `ChestLabel`), and no script writes its TextScaled, TextWrapped or TextSize.
  - The Game Master's #41 Edit writes hold on Workspace.Map.HarborCove.ChartBoard.Board.ChartGui.ChestLabel (read-only execute_luau):
    - TextScaled false, TextWrapped false, TextSize 18, Font GothamBold, Text "", TextTruncate None, TextXAlignment Center, no UITextSizeConstraint;
    - AbsoluteSize 180 x 42.5 (Board 4 studs at 50 PixelsPerStud, label 0.9 wide);
    - TextService:GetTextSize("🧰 Chest worth 150 🟡", 18, Enum.Font.GothamBold) is 172 x 18, which fits the 180 px width.
  - ActionButton after close. HudController's ActionButton mirrors `_shownPrompts` through PromptShown and PromptHidden (:1589-1600), and nearestShownPrompt drops disabled prompts (:1535). While the panel is open it stays hidden through `_shipwright.open` (:1558). After the restore, the engine's PromptShown puts the Counter prompt back into `_shownPrompts`, so the button re-mirrors "🎨 Shipwright".
  - Hiding both ShipwrightPrompts brings no other prompt forward. The nearest other prompt is ChartPrompt, about 94 studs from the Counter and about 100 from the Plinth. The berth BoardPrompts are 108 studs or more away. A player can be at most 14 (the server close) plus 10 (the largest reach) = 24 studs from either Shipwright prompt, so no other billboard can show behind the panel.
  - ChartController comments (:3, :7) now match the code: ShipwrightController's beaconPoint() (:340-351) and `beacon.Adornee = beaconPoint()` (:928), and the two writers of prompt Enabled.
- Conventions:
  - All four scripts keep `--!strict` on line 1.
  - The batch adds no `wait(`, `spawn(` or `delay(`. It adds no two-argument Instance.new: the UICorner's Parent is set last.
  - Names are descriptive (`_hiddenPrompts`, `hideShipwrightPrompts`, `restoreShipwrightPrompts`, `PIP_CORNER`, `PipCorner`, `WORTH_FORMAT`). The typed table is `{ ProximityPrompt }`, and `descendant` is narrowed by IsA before its insert.
  - PIP_CORNER follows the file's existing UI-constant pattern beside PIP_FILL, as the architecture specifies. WORTH_FORMAT is a display string.
  - The code matches the architecture's Script Modifications "Cycle 13" blocks (lines 5609-5708) character for character.
- Not confirmed (runtime, for roblox-playtester or the Game Master's 4b and call 3, behind the render gate):
  - (a) Open the panel at the Counter. Expect no "[E] 🎨 Shipwright" billboard behind it, from either the Counter or the Plinth; take a capture with RenderStepped > 0.
  - (b) Press CloseButton while standing within 8 studs of the Counter. Within 1 s, expect `PlayerGui.ShipHud.ActionButton.Visible == true` and Text "🎨 Shipwright", and both ShipwrightPrompts reading Enabled == true on the Client. Repeat after the server's distance close (walk more than 14 studs away) and after a reset while the panel is open.
  - (c) L2's client read: expect ChestLabel `TextBounds` X ≤ 180 and Y = 18 (one line).
  - (d) A note, not a defect. The architecture's streaming edge case says the stale entry "is skipped by the Parent check". A streamed-out prompt keeps its own Parent (the detached Counter part), so it can pass the check and receive a harmless `Enabled = true` on the detached instance. The outcome the architecture wants (no prompt left disabled) holds either way.

WAITING ON AIDEN:
- None

FIX ORDER: n/a

VERDICT: PASS
