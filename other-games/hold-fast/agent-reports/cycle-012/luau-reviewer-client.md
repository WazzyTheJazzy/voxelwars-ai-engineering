=== REVIEW REPORT ===
Cycle: 12
Studio: c87ff585-7e00-4d85-a79e-58f6e67942be (place "HOLD FAST", placeId 111785691949117)
Report path: gamemaster/reports/cycle-012/luau-reviewer-client.md
Architecture: gamemaster/architecture.md (Charts, cycle 12: Build Order "Charts (cycle 12)" step 4 reviewer focus "Client"; Script Modifications "Cycle 12" HudController, ChartController and Local headroom; Scripts Detail ChartController; UI Brief "Charts UI" and "Glyphs"; Balance.Charts)
Task: code review round 1 of cycle 12 (Charts), CLIENT scope: StarterGui.ShipHud.HudController (AfterTreasure and ForChartSpot filters, the TreasureComplete and ChartSpot edges, the DigSpot/ChartBoard tag scans), StarterPlayer.StarterPlayerScripts.ChartController (new) and the Edit BillboardGui StarterGui.ChartBeacon; diffed against a8accf9, mirror 12a = 720c09b.
Scope: MEDIUM — 2 scripts read (ChartController in full, 91 lines; HudController 909 of 1996 lines: 1-110 header and locals, 350-600 CARGO and _cargo through promptAllows, 1380-1830 the filter machinery, ActionButton, prompt signals and onPlayerAttribute, 1900-1996 wiring and tail; the other 1087 lines are byte-identical to the reviewed a8accf9 file per `git diff a8accf9 720c09b`), 12 integration points checked; out of scope: the server half (ChartService logic, BankService.grantChart, CargoService.stowChart, CourseService, Main, Balance/Content rows beyond the keys the client reads). The server reviewer covers those; I read ChartService only for the attribute contract and its prompt writes.
Completeness: every in-scope script read to its last line, counts matched (Studio djb2 = mirror 12a: HudController 1996 L / 70943 B / 82097749; ChartController 91 L / 3740 B / 3441446615; 38 LuaSourceContainers)
Play session: none (get_studio_state: Edit only); Edit read only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- Mirror 12a (38 scripts), all gates 0 findings. Nothing to judge. Selene's if_same_then_else (L1) is the reason for the ChartSpot fold; it is judged under VERIFIED CORRECT.

ISSUES: 1 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 1)

#1 [LOW]: The architecture still names the unfolded ChartSpot branch, so the drill note's string search misses it
Location: gamemaster/architecture.md:5847 and :10903 (the code is StarterGui.ShipHud.HudController:1762-1763, mirror: StarterGui/ShipHud/HudController.client.luau:1762)
Expected: the doc names the branch the code has.   Actual: the scripter folded ChartSpot into the CrewShipId branch (Selene if_same_then_else, L1 high, the same fold cycle 11 made for CompassTarget at HudController:1631). The spec at :5847 and the drill note at :10903 still quote `elseif name == CARGO.ChartSpotAttribute then refilterAll()`, which does not exist verbatim. The note at :10903 also places the ForChartSpot rule in `_cargo.filtered`; the rule is in `_cargo.promptAllows` (HudController:570-573), and `_cargo.filtered` only tracks the prompt (:522).
Impact: none at run time. A Game Master following the C7/C11 routing note string-finds nothing, and may misroute a transport gap as a missing branch.
Fix: architect (the Game Master files it) — replace the two doc lines below; no code change.
Current text (architecture.md:5847):
```
    - a new branch `elseif name == CARGO.ChartSpotAttribute then refilterAll() -- [cycle 12] the ForChartSpot edge`.
```
Replacement text:
```
    - the ForChartSpot edge: `elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then refilterAll() -- [cycle 12] ChartSpot: the ForChartSpot edge` (folded into the CrewShipId branch, because Selene's if_same_then_else rejects a second branch with the same body, as cycle 11 did for CompassTarget).
```
Current text (architecture.md:10903):
```
    - Before routing anything to the luau-scripter, script_read HudController's ChartSpot branch (`elseif name == CARGO.ChartSpotAttribute then refilterAll()`) and the ForChartSpot rule in `_cargo.filtered`. Route only a defect found there.
```
Replacement text:
```
    - Before routing anything to the luau-scripter, script_read HudController's ChartSpot edge (`elseif name == "CrewShipId" or name == CARGO.ChartSpotAttribute then`) and the ForChartSpot rule in `_cargo.promptAllows` (tracked through `_cargo.filtered`). Route only a defect found there.
```

KID SAFETY:
- Paid grants: no purchases in place (script_grep MarketplaceService 0, PurchaseFinished 0).
- ProcessReceipt count: 0, no products sold.
- PolicyService: not applicable, no paid random or trading (the chart chest is a fixed Content row, earned, and the X marks a known spot: no reveal, odds or rarity cue in either client script).
- Free text between players: none; TextBox count 0 place-wide (execute_luau over game:GetDescendants()). No new ScreenGui, button or text input; ChartBeacon shows only the glyph ChartController writes.
- Client-supplied amount/reward/position/outcome: none. Neither script adds a remote fire: script_grep FireServer shows HudController's four unchanged sites (Cargo_Drop, Helm_Command, Cannon_Command, Ship_ReturnRequest) and ShipwrightController's two; InvokeServer 0; ChartController has no Remotes reference. The take and the dig are server-bound ProximityPrompts. The client only hides prompts and draws a beacon.
- Glyph rule: the new string literals are MAP_GLYPH = "🗺" (bytes F0 9F 97 BA, U+1F5FA only, no U+FE0F; the other code points on ChartController:16 are in the comment) and X_GLYPH = "X" (ASCII). HudController's cycle-12 lines hold no non-ASCII code point. No U+1FA99, U+1FA9C, U+2715 or U+2717. U+1F5FA is Unicode 7.0, far below Emoji 13.0, and has text presentation by default, like 🏝 U+1F3DD, which rendered in the cycle-11 W check. The capture is still the gate: see Not confirmed and runtime check R1.

VERIFIED CORRECT:
- Security:
  - ChartController (StarterPlayerScripts, runs once per session) reads only ChartState, ChartPoint and DataState. It never references a ProximityPrompt, Remotes, FireServer or InvokeServer.
  - Its only world write is one client Attachment `ChartBeaconPoint` under workspace.Terrain, found or made once (beaconPoint, :33-43; script_grep: the name exists only at :15). 0 parts.
  - HudController's filters only hide:
    - applyFilter (:1450-1460) re-enables only prompts in `_hiddenPrompts`, which only it fills.
    - No server script writes a prompt's Enabled. The only server Enabled writes are CargoService:171 and :293, both chest BillboardGuis. ChartService's bindBoard and bindMounds (ChartService.luau:415-471) set HoldDuration, MaxActivationDistance and RequiresLineOfSight only.
    - On the client, HudController:1454 and :1458 are the only prompt Enabled writers.
  - The filters are cosmetic. ChartService refuses on its own: the dig takes the closure spotId, never an attribute (ChartService.luau:274-288), and the take checks the profile, never TreasureComplete (:250-253).
- Data: no DataStore, schema or save path in either script; the client never writes an attribute.
- Memory and lifecycle:
  - ShipHud, ChartBeacon, ShipwrightGui and OwnShipMarker all have ResetOnSpawn false (read in Edit). HudController and ChartController therefore run once per session, and every top-level Connect is made once:
    - ChartController has 1 connection (AttributeChanged).
    - HudController adds 2 GetInstanceAddedSignal connections, made once in the wiring block.
  - Streamed prompts do not leak:
    - watchPrompt keeps one AncestryChanged connection per tracked prompt, and forgetPrompt (:1462-1470) disconnects it and clears `_trackedPrompts`, `_hiddenPrompts` and `_shownPrompts` when a DigPrompt or ChartPrompt streams out.
    - A re-streamed prompt is a new instance with the server's Enabled true. The tag signal rescans it, and PromptShown filters it as the fallback.
  - The tag loop connects before it scans GetTagged (:1946-1951), so no tagged instance falls between the two; a double scan is harmless because watchPrompt is idempotent.
  - No per-frame work was added:
    - promptAllows runs only on edges (refilterAll), on scans and on PromptShown, and allocates nothing;
    - ChartController allocates one Vector3 per ChartPoint or ChartState change;
    - onHeartbeat is unchanged.
- Nil-safety and ordering:
  - The ForChartSpot rule hides the dig prompts while ChartSpot is nil (before ChartService's first refresh) or "".
  - AfterTreasure uses `~= true`, so a nil TreasureComplete (before TutorialService.start) hides the take prompt.
  - ChartController guards ChartPoint with typeof == "Vector3", and a nil ChartPoint hides the X. The stroke is nil-guarded.
  - ChartService sets ChartSpot and ChartPoint before ChartState (ChartService.luau:170-174). ChartController also listens to ChartPoint, so replication order cannot strand the X.
- Cross-system:
  - Attribute names match ChartService's constants exactly: STATE_ATTRIBUTE "ChartState", SPOT_ATTRIBUTE "ChartSpot" and POINT_ATTRIBUTE "ChartPoint" (ChartService.luau:40-42). The states "" / "Open" / "Held" / "Done" are at :50-53. ChartPoint = mound.Position or nil (:171). This closes the scripter's issue #1.
  - DataState values are Loading / Ready / Unsaved (PlayerData.luau:915, 961, 963, 974). ChartController's conditions follow the spec: Open needs Ready; Held needs "not Loading".
  - TreasureComplete is written by TutorialService (:312 live, :386-392 at start), and its change now runs refilterAll (HudController:1741).
  - Edit instances, read in Studio:
    - four DigSpot-tagged UnionOperations (DigSpot1..4 in the Folder TreasureIsle.DigSpots), each with DigSpotId DigN and a DigPrompt with ForChartSpot = DigN, no OwnerOnly and no AfterTreasure;
    - one ChartBoard-tagged Part, HarborCove.ChartBoard.Board, in a Model with ModelStreamingMode Atomic. Its ChartPrompt has AfterTreasure = true, ActionText "🗺 Take map" and no OwnerOnly.
  - The tag strings in CARGO ("DigSpot", "ChartBoard") equal ChartService's CHART_BOARD_TAG and DIG_SPOT_TAG (:29-30).
  - Balance.Charts has every key ChartController reads (Balance.luau:620-632): XColorHex "FF3B6B", BeaconSizePx 56, BeaconMaxStuds 2000, BoardBeaconPosition (10, 14, 222) and XLiftStuds 4.
  - The X uses ChartPoint (a replicated Vector3), never the mound part. With the Attachment under Terrain, it shows at the isle about 1100 studs out, past the 1024-stud streaming radius. ChartService's boot check (:499-526) proves that MaxDistance 2000 covers every HarborBounds corner plus the camera zoom.
  - ChartBeacon in Edit: Enabled false, ResetOnSpawn false, AlwaysOnTop true, LightInfluence 0, Size {0,56},{0,56}, and MaxDistance and Adornee at their defaults (set at run time).
  - Glyph in Edit: GothamBold, TextScaled, TextColor3 ffffff, Text "", TextStrokeTransparency 1.
  - GlyphStroke: 23262a, 2 px, Enabled false.
  - This matches UI Brief "Charts UI" exactly.
  - Byte-unchanged: GuideView 181630877, GuideTrail 2405616272, GuideRules 709520287 and GuideTrailRules 590110417 (Studio djb2 = manifest 12a). None of the four appears in `git diff --stat a8accf9 720c09b`, and neither do the two UIAnimations or ShipwrightController.
- Conventions:
  - Both scripts have `--!strict` on line 1, and the new code has no deprecated wait, spawn or delay (it is event-driven only).
  - Every name and state is a constant, and every tunable comes from Balance.Charts. Instance.new sets Name, then Parent.
  - HudController adds 0 declared top-level locals: 163 `local` lines at a8accf9 and at 720c09b. The loadstring headroom test, read-only in Edit, compiles +0, +10 and +33 extra top-level locals. +34 fails with "Out of local registers when trying to allocate tagged: exceeded limit 200" at the new loop's `tagged` (Source line 1948), so the peak is 167, exactly the architecture's figure.
  - Judgement on the fold at HudController:1762-1763: correct. The behaviour is identical to the spec's separate branch (each name is tested only here in the chain), it is the cycle-11 CompassTarget precedent (:1631), and it keeps Selene L1 clean. Only the doc lags (issue #1).
  - ChartController compiles with loadstring. The assert-plus-IsA refinements (:25, :27) follow the house pattern (HudController:89, :94). The scripter's issue #3, no automated --!strict check, is accepted on the hand review: no analyzer exists in the repo (pipeline/bin holds rojo, selene and stylua only), and a type error never changes behaviour.
- Not confirmed:
  - Runtime behaviour in play (no session is mine to start).
  - Whether a tagged DigSpot's DigPrompt is already parented when InstanceAdded fires on stream-in. If not, PromptShown hides it within one frame, and only for a player already within 6 studs, which the ~1024-stud stream-in distance makes unlikely.
  - The step-0a glyph capture of 🗺 and ⛏ (gamemaster-step0.md: the capture has not run, and c12-glyph-check.png is a stale frame).
  - All three are covered by runtime checks R1-R8 below.

RUNTIME CHECKS FOR THE GAME MASTER (once Studio renders again; Client reads unless noted):
- R1. The step-0a capture: 🗺 U+1F5FA and ⛏ U+26CF in GothamBold at 40 px, each alone and with U+FE0F, plus 📜.
  - If 🗺 draws a box, that is a MEDIUM for the luau-scripter, a one-line swap at StarterPlayer.StarterPlayerScripts.ChartController:16 to the first fallback that renders, together with Content Messages ChartReady (scripter A) and the ChartPrompt ActionText (world-builder):
    `local MAP_GLYPH = "🗺️" -- the Build Order step-0a capture's choice (🗺, 🗺️ or 📜, or "" when none renders)` (U+1F5FA U+FE0F),
    or `local MAP_GLYPH = "📜" -- ...`,
    or `local MAP_GLYPH = "" -- ...` (the beacon then stays hidden while Open, by design).
  - Remove the CoreGui test labels (GM_GlyphTest) after the capture.
- R2. Unseeded kid at join:
  - `ChartBoard.Board.ChartPrompt.Enabled == false` on the Client and `true` on the Server;
  - `PlayerGui.ChartBeacon.Enabled == false`;
  - `#workspace.Terrain:GetChildren()` holds exactly one `ChartBeaconPoint`;
  - `ChartBeacon.MaxDistance == 2000`, and `ChartBeacon.Adornee` is that Attachment.
- R3. Seed S, after DataState Ready and ChartState "Open":
  - ChartBeacon.Enabled true, Glyph.Text == MAP_GLYPH, Glyph.TextColor3:ToHex() == "ffffff", GlyphStroke.Enabled false;
  - ChartBeaconPoint.Position == (10, 14, 222);
  - ChartPrompt.Enabled true (TreasureComplete true).
- R4. Take the map (ChartPrompt InputHoldBegin/End):
  - ChartState "Held" and ChartSpot "DigN", with ChartPoint equal to the Server's DigSpotN.Position;
  - Glyph.Text "X", TextColor3 "ff3b6b", GlyphStroke.Enabled true;
  - ChartBeaconPoint.Position == ChartPoint + (0, 4, 0).
- R5. Teleport to (-380, 9, -710) and wait 3 s:
  - on the Client, only `DigSpots.DigSpotN.DigPrompt.Enabled` (N = ChartSpot) is true, and the other three are false;
  - on the Server, all four stay true.
- R6. Streaming: teleport back to HarborSpawn, wait 5 s, return to the isle, wait 3 s, and repeat R5 on the re-streamed instances (the same result, and no ActionButton flash of another spot's "⛏ Dig").
- R7. After the dig:
  - ChartState "Done", ChartSpot "", ChartPoint nil;
  - ChartBeacon.Enabled false, and all four DigPrompts false on the Client.
  - After a DevHooks Rejoin (DataState Loading), ChartBeacon.Enabled is false.
- R8. Console over the whole run:
  - no "ChartController:" assert and no "Infinite yield" on ChartBeacon;
  - no new HudController error line.

WAITING ON AIDEN:
- None

FIX ORDER: n/a (the one LOW is a doc edit with no code change; it does not block)

VERDICT: PASS
