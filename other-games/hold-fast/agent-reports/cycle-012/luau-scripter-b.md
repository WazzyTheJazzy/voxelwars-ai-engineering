=== SCRIPTER REPORT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/luau-scripter-b.md
Architecture: gamemaster/architecture.md (commit 01564ac, Charts cycle 12; read with the Read tool: Script Modifications "Cycle 12" HudController/ChartController blocks and Local headroom, Scripts Detail ChartController, UI Brief "Charts UI" and "Glyphs", Config Balance Charts and Messages 25-30, Build Order "Charts (cycle 12)" step 2 items 4-5 and its Verify list)
Mode: E cross-cutting (client half of the Charts feature; scripter B, Build Order Charts step 2 items 4 and 5)
Task: StarterGui.ChartBeacon (Edit BillboardGui with Glyph), HudController (AfterTreasure and ForChartSpot filters, 0 new top-level locals), then the new ChartController LocalScript; Edit only, no play session.

Method: HudController was edited from its confirmed base (Studio djb2 2244499255 = the a8accf9 mirror file, 1964 lines, 69207 bytes). The new file was built locally, checked with StyLua --check and Selene (gamemaster/stylua.toml and selene.toml, the vendored binaries Foreman uses), and replay-verified as 8 exact-string hunks against the base. Then it was applied in ONE atomic multi_edit, and the Studio djb2 equals the checked local file's. ChartController was written the same way (local file, StyLua-formatted, Selene-clean) and created with one multi_edit. No server script, Balance, Content, Main or remote was touched; they are scripter A's.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.ChartController (LocalScript, 91 lines, 3740 bytes, djb2 3441446615; RunContext Legacy, Enabled) — the chart beacon. PlayerGui.ChartBeacon is adorned to a client Attachment `ChartBeaconPoint` under workspace.Terrain (0 parts).
  - While ChartState is "Open" and DataState is "Ready", it shows the map glyph over Balance.Charts.BoardBeaconPosition, in the Edit white, with the stroke off.
  - While ChartState is "Held" and DataState is not "Loading", with a Vector3 ChartPoint, it shows "X" at ChartPoint + (0, Charts.XLiftStuds, 0), in #FF3B6B, with the UIStroke on.
  - Otherwise it hides.
  - It reads ChartState, ChartPoint and DataState; it fires no remote and never touches a prompt.
  - `MAP_GLYPH = "🗺"` (bytes F0 9F 97 BA, U+1F5FA, no U+FE0F), PROVISIONAL per the Task until the Game Master's step-0a capture.
  - Deviations from the Script Modifications text, behaviour identical:
    - the Attachment is found or made by `local function beaconPoint(): Attachment` (ShipwrightController.client.luau:337-348, the pattern the spec names) instead of reassigning an `Instance?` local and casting `(point :: Attachment)` three times. This is strict-safe without casts;
    - the three attribute names are constants (CHART_STATE_ATTRIBUTE, CHART_POINT_ATTRIBUTE, DATA_STATE_ATTRIBUTE) instead of repeated literals;
    - StyLua's line breaks on the Balance require and on two long conditions.

SCRIPTS MODIFIED:
- StarterGui.ShipHud.HudController (LocalScript, 1964 -> 1996 lines; 69207 -> 70943 bytes; djb2 2244499255 -> 82097749; top-level `local` lines 163 -> 163, peak 166 -> 167) — Charts prompt filters [surgical: one atomic 8-hunk multi_edit]
  - Header: "- Cycle 12: the AfterTreasure and ForChartSpot prompt filters, and the DigSpot/ChartBoard tag scans (constants in CARGO)." (wrapped over 2 comment lines).
  - `CARGO`, after ForUserIdAttribute: the spec's 2-line comment, then AfterTreasureAttribute, ForChartSpotAttribute, ChartSpotAttribute, DigSpotTag and ChartBoardTag.
  - `_cargo.filtered` adds `or ...AfterTreasureAttribute ~= nil or ...ForChartSpotAttribute ~= nil`, and its comment now says "M4 or [cycle 12] Charts".
  - `_cargo.promptAllows`, before the final `return true`: the spec's block, verbatim.
  - onPlayerAttribute:
    - the TreasureComplete branch adds `refilterAll() -- [cycle 12] the AfterTreasure edge` after `refreshTutorial()`.
    - The ChartSpot edge: `elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then refilterAll() -- [cycle 12] ChartSpot: the ForChartSpot edge`.
    - Deviation: the spec asks for a separate `elseif name == CARGO.ChartSpotAttribute then refilterAll()` branch. Selene reports that as error[if_same_then_else] (L1, high), because its block equals the CrewShipId branch. So the condition was folded into that branch, as cycle 11 did for the CompassTarget branch. The behaviour is identical.
  - Wiring, right after the SHIP_TAG removed-signal line: the spec's comment and inline `for _, tag in { CARGO.DigSpotTag, CARGO.ChartBoardTag }` loop. It connects each tag's InstanceAdded to scanPrompts and scans what is already tagged. There is no new top-level local.

REMOTES:
- None (no remote added, changed or newly fired; Remotes stay at 7). ChartController fires nothing. HudController's only FireServer calls are the four it already had (Cargo_Drop, Helm_Command, Cannon_Command, Ship_ReturnRequest), unchanged. The 6 new Ui_Notify rows (Content Messages 25-30) render through the existing onUiNotify by index; none of them uses a token.

INTERFACE CONTRACT: (modes C and E; "- N/A" otherwise)
- Attributes (the client only reads them):
  - Player `ChartState` (string: "", "Open", "Held", "Done") set by ServerScriptService.Services.ChartService, read by ChartController (and by CourseService, part A).
  - Player `ChartSpot` (string: "" or a DigSpotId) set by ChartService, read by HudController (the ForChartSpot filter; its change runs refilterAll).
  - Player `ChartPoint` (Vector3 or nil) set by ChartService, read by ChartController.
  - Player `DataState` (string) set by PlayerData, read by ChartController.
  - Player `TreasureComplete` (bool) set by TutorialService, read by HudController (AfterTreasure; its change now also runs refilterAll).
  - Prompt `AfterTreasure` (true, on Workspace.Map.HarborCove.ChartBoard.Board.ChartPrompt) and `ForChartSpot` (string = the mound's DigSpotId, on each DigSpots.DigSpotN.DigPrompt), set in Edit by the world-builder and read by HudController. Read back: ChartBoard 1 (Board, ChartPrompt AfterTreasure=true) and DigSpot 4 (Dig1..Dig4, each DigPrompt ForChartSpot = its DigSpotId).
  - Tags `ChartBoard` and `DigSpot` (world-builder), scanned by HudController.
- Config keys (read by ChartController; confirmed in Balance.Source and by a fresh-clone require after scripter A's write):
  - Balance.Charts.BeaconMaxStuds = 2000;
  - Balance.Charts.BeaconSizePx = 56;
  - Balance.Charts.XLiftStuds = 4;
  - Balance.Charts.BoardBeaconPosition = Vector3.new(10, 14, 222);
  - Balance.Charts.XColorHex = "FF3B6B".
  - Content: Messages 25-30 read back (fresh clone: 30 Messages; ChartReady is index 25, and its only non-ASCII code point is U+1F5FA, the same glyph as MAP_GLYPH).
- Authority: the server owns the map, the spot, the point, the claim and the chest. The client only shows or hides a beacon and filters prompts cosmetically (ChartService refuses on its own). The client grants nothing.

INSTANCES CREATED: (non-script instances; "- None" if none)
- StarterGui.ChartBeacon (BillboardGui) — Enabled false, ResetOnSpawn false, AlwaysOnTop true, LightInfluence 0, Size {0,56},{0,56}. MaxDistance and Adornee are left at their defaults (inf, nil); ChartController sets both at run time.
- StarterGui.ChartBeacon.Glyph (TextLabel) — Size {1,0},{1,0}, BackgroundTransparency 1, GothamBold, TextScaled true, TextColor3 #FFFFFF, Text "", TextStrokeTransparency 1 (never set).
- StarterGui.ChartBeacon.Glyph.GlyphStroke (UIStroke) — Color #23262A, Thickness 2, Enabled false, ApplyStrokeMode Contextual. The name is mine (the brief names none); ChartController finds it by class.
- The UITextSizeConstraint (MinTextSize 14) and the stroke styling are the ui-designer's (UI Brief, "Charts UI"). They were not added here.

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED: (mode B; "- N/A" otherwise)
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1.
  - HudController: Studio 1996 lines, 70943 B, djb2 82097749, the same as the StyLua/Selene-checked local file (replay of the 8 hunks on the base gave the identical file). The last 57 lines were read back with script_read.
  - ChartController: Studio 91 lines, 3740 B, djb2 3441446615, the same as the local file. It was read back in full with script_read.
  - Both have `--!strict` on line 1, and both compile with loadstring.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1).
  - No remote was added. REQUIRED_REMOTES and the 7 RemoteEvents are unchanged (listed after the writes).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0.
  - No MarketplaceService anywhere in the place (script_grep 0).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3).
  - N/A client-side: no remote handler was added, and the new code sends nothing.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = N/A.
  - These scripts make no DataStore calls.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
  - The tunables are Balance.Charts; the names and states are named constants.
- [x] Instances proved with search_game_tree / inspect_instance.
  - search_game_tree shows StarterGui.ChartBeacon (BillboardGui), .Glyph (TextLabel), .Glyph.GlyphStroke (UIStroke) and StarterPlayer.StarterPlayerScripts.ChartController (LocalScript).
  - Every property above was read back.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES).
  - No line comes from this work.
  - The log holds "PlayerData: mode Memory" (informational) and "StreamingTargetRadius/StreamingMinRadius/SignalBehavior is not a valid member of Workspace" errors from 'AssistantCommand' chunks that are not mine; none of my chunks reads those properties.
- [x] Step 2 Verify, HudController locals:
  - top-level `local` lines are 163 before and 163 after (0 new);
  - loadstring(Source with 10 extra top-level locals after line 1) compiles;
  - binary search: +33 compiles and +34 fails ("Out of local registers ... exceeded limit 200"), so the peak is 167, exactly the architecture's figure (166 -> 167 from the inline tag loop).
- [x] Step 2 Verify, the guide scripts are unchanged (Studio djb2, before my first write and after my last):
  - GuideView 181630877 (1940 L, 65268 B);
  - GuideRules 709520287 (935 L, 34114 B);
  - GuideTrail 2405616272 (1671 L, 56860 B);
  - GuideTrailRules 590110417.
  - Each equals the a8accf9 mirror manifest (mirror 11d).
- [x] Step 2 Verify, kid-safety greps: place-wide script_grep, each on its own, when this report was written. Scripter A's scripts were still in progress, so the Game Master's Test 7 re-run is authoritative.
  - ProcessReceipt, MarketplaceService, PromptProductPurchase, PolicyService, TextBox, loadstring and MemoryStoreService: 0 hits each.
  - Decal: 2 hits and Texture: 1 hit, all in Content comments (lines 87 and 486).
  - rare, legendary, lucky, odds and mystery: 0 hits each.
  - spin: 2 hits, both the lighthouse (ShipVisuals:555 and Balance LighthouseSpinDegPerSec), not Content.
  - Health greps: TakeDamage, BreakJoints, Explosion, `.Health =`, `.MaxHealth =`, `Instance.new("Fire")` and ChangeState all 0. HumanoidStateType.Dead appears only as GetState reads in the byte-identical HelmService and SeatStation.
  - My two scripts, scanned for those tokens plus Tool, Backpack, bare wait(/spawn(/delay(, TODO, FIXME, robux, tomorrow, hurry and "don't miss": 0 hits. The scan's `_G` hits are the substring of MAP_GLYPH and X_GLYPH, false positives.
- [x] StyLua --check and Selene (the Foreman configs and vendored binaries) on both final files: 0 diffs, 0 errors, 0 warnings (F1, L1 and L2 clean).
- [x] ChartController unit harness (Edit; the Studio Source run through loadstring and setfenv against unparented fakes: a Folder player with a ChartBeacon clone, a Part as Terrain, and a stub Balance with the architecture's Charts values). It gave:
  - init: Size 56x56, MaxDistance 2000, Adornee ChartBeaconPoint;
  - no attributes: hidden. Open+Loading: hidden;
  - Open+Ready: shown, "🗺", #FFFFFF, stroke off, point (10, 14, 222);
  - Open+Unsaved: hidden;
  - Held with point (-389, 6.75, -717): shown, "X", #FF3B6B, stroke on, point (-389, 10.75, -717);
  - Held+Unsaved: shown. Held+Loading: hidden. Held with no point: hidden. Done: hidden;
  - Open again: "🗺", white, stroke off. "": hidden;
  - exactly 1 Attachment made.
  - All fakes were destroyed.
- [x] HudController filter harness: CARGO, `_cargo.filtered` and `_cargo.promptAllows` were extracted from the Studio Source, compiled, and run against unparented ProximityPrompts. They gave:
  - filtered: take true, dig true, plain false;
  - fresh kid: take hidden, digs hidden;
  - TreasureComplete: take shown;
  - ChartSpot "": digs hidden;
  - ChartSpot "Dig1": only Dig1 shown. "Dig3": only Dig3 shown;
  - the plain prompt is shown throughout.
- [x] Final re-read of scripter A's config, after A wrote Balance and Content: every Balance key ChartController uses exists (list under INTERFACE CONTRACT). HudController's Charts changes read no Balance or Content key.
- [ ] ChartService's attribute names ("ChartState", "ChartSpot", "ChartPoint") are not confirmed against its code.
  - When this report was written, ServerScriptService.Services.ChartService did not exist yet (script_grep "ChartPoint" finds only ChartController).
  - The names used are the architecture's ChartService constants STATE_ATTRIBUTE, SPOT_ATTRIBUTE and POINT_ATTRIBUTE (ISSUES #1).
- [ ] Strict type check.
  - No Luau analyzer exists on this machine, and the MCP exposes no Script Analysis. The code was reviewed by hand for --!strict: assert/IsA refinements, a typed Attachment function, and typeof refinement on ChartPoint.
- [ ] Runtime behaviour in play (the beacon, the X, the prompt filters under streaming).
  - My contract forbids a play session. The Game Master's step-3 runtime checks, the step-4b captures and drills C1-C15 cover it.
- Drill C0 (Config, pure) is scripter A's Balance/Content deliverable; I did not run it.

ISSUES:
#1 [LOW]: ChartService's attribute contract was not yet readable when this report was written
Location: ServerScriptService.Services.ChartService (scripter A, not yet written)
Expected: ChartService writes player attributes named exactly "ChartState" ("", "Open", "Held", "Done"), "ChartSpot" ("" or a DigSpotId) and "ChartPoint" (Vector3 or nil).   Actual: unverified; the client uses exactly these names (HudController CARGO.ChartSpotAttribute; ChartController's CHART_STATE_ATTRIBUTE and CHART_POINT_ATTRIBUTE).
Impact: a name mismatch would leave the dig prompts hidden and the beacon off, so a kid could not dig.
Fix: luau-reviewer / Game Master — script_grep "ChartState", "ChartSpot" and "ChartPoint" once A reports, and confirm the literals match.

#2 [LOW]: MAP_GLYPH is provisional until the step-0a capture
Location: StarterPlayer.StarterPlayerScripts.ChartController:16 (`local MAP_GLYPH = "🗺"`)
Expected: the first of 🗺, 🗺️ and 📜 that renders in GothamBold (or "").   Actual: 🗺 U+1F5FA, per the Task, because Studio cannot render yet.
Impact: an unrendered glyph would show an empty box over the board.
Fix: Game Master — capture after the Studio restart. If another glyph is chosen, luau-scripter changes this one line together with Content Messages ChartReady (A's) and the ChartPrompt ActionText (world-builder's). With "", the beacon stays hidden while Open, by design.

#3 [LOW]: No automated --!strict type check for the two client scripts
Location: StarterGui.ShipHud.HudController, StarterPlayer.StarterPlayerScripts.ChartController
Expected: a Luau type-check pass.   Actual: loadstring compile, Selene and a hand review only. Balance.Charts exists now, so Script Analysis should find no unknown key.
Impact: none at run time (types never change behaviour).
Fix: luau-reviewer — read Script Analysis for both scripts, or accept the hand review.

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 2087 lines
READY FOR REVIEW
