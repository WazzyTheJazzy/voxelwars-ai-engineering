=== SCRIPTER REPORT ===
Cycle: 13
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-013/luau-scripter.md
Architecture: gamemaster/architecture.md
Mode: E cross-cutting (R1 runs through Balance, GuideRules and GuideView; #36, #42, #31 and #30 are single-script fixes, each applied with Mode D discipline: existing lines byte-identical, surgical plain-string edits)
Task: TYPE C "Post-Charts LOW batch" (cycle 13), Build Order step 2: Script Modifications "Cycle 13", in the order Balance, GuideRules, GuideView, ChartService, ShipwrightController, ShipVisuals, ChartController.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 643 -> 647 lines, 30378 -> 30673 bytes). Adds `Guide.IsleNearStuds = 400` and its three-line comment right after `TreasureEnabled = true,` (:298). The key is at :302. [surgical]
- ReplicatedStorage.Shared.GuideRules (ModuleScript, 934 -> 954 lines, 34114 -> 35283 bytes). #36 and R1 [surgical, 5 plain finds, one match each]:
  - Snapshot type `nearIsle: boolean?` (:66);
  - REQUIRED_GUIDE_KEYS `"IsleNearStuds"` (:226);
  - the rule-2b V1 comment reword (:474-475);
  - treasurePromptServes: a BoardPrompt serves a carrier only while `s.moored or s.mooredAt == LANDING_ISLE` (:409-419);
  - rule 6 (:506-522): the R1 branch `if s.returnShown and s.nearIsle == false then return buttonCue(RETURN_BUTTON)` sits before the ladder/Wait line. A carrier on land gets IsleLanding only while moored at the isle (`not s.inWater`); every other carrier falls through to resolveOffShip.
  - 0 new top-level locals.
- StarterGui.ShipHud.GuideView (ModuleScript, 1939 -> 1943 lines, 65268 -> 65488 bytes). Exactly one added statement in buildSnapshot's treasure branch, after `_treasure.update(s, ship)`: `s.nearIsle = flatDistance(root.Position, Balance.Landing.IsleMoorPoint) <= Balance.Guide.IsleNearStuds`. It is two lines as StyLua wraps it, plus a two-line comment (:1233-1236). `root` is narrowed non-nil by the guard at :1218. 0 new top-level locals. [surgical]
- ServerScriptService.Services.ChartService (ModuleScript, 575 -> 575 lines, 21060 -> 21120 bytes). #42 [surgical]:
  - VALUE_SEPARATOR and VALUE_SUFFIX become `WORTH_FORMAT = "Chest worth %s 🟡"` with its comment (:59-60);
  - renderBoard's comment reads "🧰 Chest worth 150 🟡" (:197-198);
  - `local valueText = string.format(WORTH_FORMAT, tostring(bonus.Value))` (:222). ChestLabel and ObjectText both still take `valueText` (:224-225, unchanged).
  - Top-level locals 81 -> 80.
- StarterGui.ShipwrightGui.ShipwrightController (LocalScript, 898 -> 931 lines, 32562 -> 33542 bytes). #31 [surgical, 5 plain finds, one match each]:
  - header line 8 reworded to two lines (CHANGE 4);
  - `_hiddenPrompts: { ProximityPrompt }` after `_dataStateEvents` (:173);
  - hideShipwrightPrompts and restoreShipwrightPrompts directly above closePanel (:762-788);
  - closePanel calls `restoreShipwrightPrompts()` between clearPreview and refreshBeacon (:799);
  - openPanel calls `hideShipwrightPrompts()` right after `screenGui.Enabled = true` (:810).
  - Top-level locals 112 -> 115.
- StarterPlayer.StarterPlayerScripts.ShipVisuals (LocalScript, 627 -> 633 lines, 23616 -> 23862 bytes). #30 [surgical]:
  - `PIP_CORNER = UDim.new(0, 4)` after PIP_FILL (:76-77);
  - refreshPips creates a UICorner named `PipCorner` and parents it to newPip before newPip is parented to pips (:226-230). The loop bound `#pips:GetChildren()` is unchanged.
  - Top-level locals 96 -> 97.
- StarterPlayer.StarterPlayerScripts.ChartController (LocalScript, 90 -> 90 lines, 3740 -> 3786 bytes). Comment only: line 3 now reads "the ShipwrightController pattern: beaconPoint() and its beacon.Adornee wiring", and line 7 reads "never touches a prompt's Enabled (HudController and ShipwrightController write it)". [surgical]

REMOTES:
- None. No remote was added, removed or touched: Remotes stays at 7 and REQUIRED_REMOTES is unchanged. No handler or payload changed.

INTERFACE CONTRACT:
- Attributes: none new, and none written.
- Guide snapshot field: `nearIsle (boolean?)`. GuideView.buildSnapshot is its only writer, in the treasure branch only. GuideRules.resolveTreasure rule 6 is its only reader and tests `s.nearIsle == false`, so nil reads as near.
- Config keys:
  - Balance.Guide.IsleNearStuds = 400 (read by GuideView; named by GuideRules.validate through REQUIRED_GUIDE_KEYS);
  - Balance.Landing.IsleMoorPoint = (-380, 0, -630), existing and read only.
- Authority:
  - Every change is client-side presentation or a server-written display string.
  - BoardingService still decides every board.
  - ShipwrightService still decides ShipwrightOpen.
  - ChartService writes ChestLabel.Text and ChartPrompt.ObjectText from Content.TreasureTypes on the server.
  - The ShipwrightPrompt hide and restore is client-local (a LocalScript write that never replicates). Only the prompts this panel disabled are re-enabled. No server script writes a ShipwrightPrompt's Enabled (ShipwrightService has no `Enabled`), and HudController's filter never tracks them: both prompts carry only `ShipwrightTab`, none of the OwnerOnly, cannon or cargo filter attributes, as inspected in Studio.

INSTANCES CREATED:
- None. Nothing was written in Workspace; the two ShipwrightPrompts were only read. The `PipCorner` UICorners are created at run time by ShipVisuals, client-side, one per new pip.

ASSETS USED:
- None

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged, byte-identical, SCHEMA_VERSION 2)

FIXES APPLIED:
- N/A. This is mode E; each bug's change is under SCRIPTS MODIFIED and its proof under VERIFICATION.
  - #36 and R1: GuideRules and GuideView.
  - #42: ChartService.
  - #31: ShipwrightController.
  - #30: ShipVisuals.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each write was proved before the next by `#Source`, the split-line count and an FNV-1a-32 hash.
  - After the last write, all 38 scripts were re-hashed in Studio and diffed against the expected set with `diff`: "ALL 38 MATCH". The 7 edited scripts equal my local edited copies (a second, independent polynomial hash also matches for all 7). The 31 untouched scripts equal their mirror files byte for byte. Among them are PlayerSchema (2245), HudController (70943), CourseService, BoardingService, HelmService, HullService, TutorialService, CargoService, BankService, GuideTrail, GuideTrailRules, both UIAnimations, Content and Main.
  - script_read tails: Balance :638-647 ends `return deepFreeze(Balance)`, GuideRules ends `return table.freeze(GuideRules)`, GuideView ends `return table.freeze(GuideView)`, ChartService ends `return table.freeze(ChartService)`, ShipwrightController ends `refreshBeacon()`, ShipVisuals ends `task.spawn(watchLighthouse)` and ChartController ends `refresh()`.
  - All 7 start with `--!strict`.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1). This is unchanged, since no remote, FireServer or handler was touched (the added-lines scan finds no FireServer or InvokeServer).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0 (the kid-safety scan counts 0 ProcessReceipt and 0 MarketplaceService across 38 scripts)
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler was added or changed.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 2 (PlayerSchema byte-identical; no DataStore code touched)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  - The 400 lives in Balance.Guide.IsleNearStuds.
  - PIP_CORNER (4 px) follows the existing ShipVisuals UI-constant pattern beside PIP_FILL, as the architecture specifies.
  - WORTH_FORMAT is a display-string constant.
  - script_grep `loadstring`: 0 hits.
- [x] Instances proved with search_game_tree / inspect_instance. No instances were created. An execute_luau read of the two ShipwrightPrompts found both Enabled, with attributes {} (Counter) and {ShipwrightTab=Figurehead} (Plinth). ReplicatedStorage still holds exactly one `Shared`, so no clone leaked.
- [x] get_console_output clean. Nothing in the log comes from this run's writes or checks. The log holds only older lines: PlayerData Memory mode, an AgentControl fallback line, and AssistantCommand probe errors about SignalBehavior, Streaming* and TreasureIsle.CFrame, none of which my chunks reference. Every chunk I ran returned without error.
- [x] L1, the pure guide proof (Edit, fresh `Shared:Clone()` after the edits):
  - The M2 checks with the 11 cycle-13 rows (l1-bite.luau verbatim, plus a validate readout): `0 failed`, with `GuideRules.validate()=0` and `GuideTrailRules.validate()=0`. The clone's Balance holds `IsleNearStuds = 400,`.
  - The GuideRules check, with its first line replaced by the clone line and `local R = require(Shared.GuideRules)`: `0 failed`, `validate()=0`.
  - Step 0e had 7 failures on the old code (treasure 29, 30, 32, 33, 34, 35 and 38); all 7 now pass, and rows 31, 36, 37 and 39 still pass.
- [x] The missing-key check, on a second fresh clone: the gsub `"\n%s*IsleNearStuds = 400,"` matched once (30673 -> 30650 bytes), and `require(Shared.GuideRules).validate()` returned exactly one line, `Balance.Guide.IsleNearStuds is missing`. Both clones were destroyed inside their own chunks, and the live Balance is untouched (30673 bytes, key present).
- [x] Local counts (loadstring with N extra top-level locals after line 1; largest N that compiles, and the error at N+1). Every value matches Script Modifications:
  - GuideView +9, +10 fails "Out of local registers ... exceeded limit 200": 191/200, unchanged;
  - GuideRules +110, unchanged;
  - ChartService +120 (from +119; 81 -> 80);
  - ShipwrightController +85 (from +88; 112 -> 115);
  - ShipVisuals +103 (from +104; 96 -> 97);
  - HudController +33, untouched;
  - ChartController +176;
  - Balance +195.
- [x] `stylua --check` with gamemaster/stylua.toml (T-Interactive/pipeline/vendor/stylua.exe 2.5.2): exit 0 on the 7 touched sources. The checked files, in the scratch dir `c13build/new/`, are byte-identical to Studio by length and two hashes. Selene (std roblox, the pipeline's vendor selene.exe) also exits 0 on the same 7 files, with no output.
- [x] script_grep list:
  - `Chest worth`: exactly 2 hits, both in ChartService (WORTH_FORMAT :60 and the renderBoard comment :197), and none in any other script.
  - `VALUE_SEPARATOR` and `VALUE_SUFFIX`: hits only in CargoService (its own :46/:47/:294 by grep numbering, byte-identical) and none in ChartService.
  - `PipCorner`: 1 hit, in ShipVisuals.
  - `hideShipwrightPrompts`: 2 hits (definition and the openPanel call). `restoreShipwrightPrompts`: 2 hits (definition and the closePanel call).
  - `nearIsle`: in GuideRules (type, the REQUIRED_GUIDE_KEYS comment, rule 6) and GuideView. The other case-insensitive hits are the pre-existing `NearIsle` check in Content, TutorialService and a Balance comment, all untouched.
  - `wait%(`, `spawn%(`, `loadstring` and `TODO` have no new hits. Every `wait(`/`spawn(` hit is task.* / Heartbeat:Wait / *Respawn names in untouched code. Across the 7 files the counts are orig -> new: wait( 0 -> 0, spawn( 4 -> 4 (task.spawn), loadstring 0 -> 0, TODO 0 -> 0.
- [x] Kid-safety greps, over all 38 scripts, case-insensitive, split into comment and code: 0 code hits each for ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, TextBox, Decal, Texture, loadstring, MemoryStoreService, Explosion, `Instance.new("Fire")`, TakeDamage, `.Health =`, `.MaxHealth =`, and in Content rare, legendary, lucky, odds, mystery and spin.
  - The only comment hits are pre-existing Content comments (:98 "never a Decal or a Texture", :522 "never decals").
  - My 82 added lines contain none of these tokens.
  - The new copy "Chest worth 150 🟡" has no urgency, odds or reveal wording, adds no TextBox and no new glyph (🧰 and 🟡 are already proven; U+00B7 leaves the chart string).
- [x] No play session was started (get_studio_state: Edit only). Workspace was not written; step 1's ChestLabel property writes are the world-builder's.

ISSUES:
#1 [LOW]: The architecture's "a missing Guide key switches the guide Off" is not what the code does at run time
Location: gamemaster/architecture.md, Script Modifications "Cycle 13", Balance EDGE CASES (line ~5503); StarterGui.ShipHud.GuideView GuideView.refresh (:1766-1770)
Expected: A missing `Guide.IsleNearStuds` turns the guide Off at run time.   Actual: No script calls `GuideRules.validate()` at run time (script and mirror grep: only the check blocks call it). A missing key would make the pcall'd rebuild throw on `<= nil`; `warnOnce("rebuild", …)` would fire, and the guide would keep its last cue. This is the same pre-existing behaviour as for every other Guide key the view compares.
Impact: None today; the key exists and validate() names it in the checks. It only matters if a future edit drops a Guide key.
Fix: architect — reword the edge case to "validate() names it in the checks; at run time GuideView's pcall'd refresh warns once". Or, in a later cycle, have GuideView call validate() at start and stay Off on a non-empty list. Nothing is needed this cycle.

WAITING ON AIDEN:
- None

TOTAL: 7 scripts (0 created, 7 modified), 5773 lines in the modified set; the place still holds 38 scripts
READY FOR REVIEW
