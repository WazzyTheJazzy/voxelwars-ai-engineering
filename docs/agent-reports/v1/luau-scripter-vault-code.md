=== SCRIPTER REPORT ===
Cycle: voxelwars polish round, the premium Vault, build step 5 (code)
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-vault-code.md. I did not write this file. Please file this message there verbatim, as the prompt allows.
Architecture: T-Interactive/games/voxelwars/architecture-vault.md (sections 2, 3, 4 and 7, Script Modifications, Config, Data Flow, Build Order step 5) and architecture-town.md
Mode: E cross-cutting
Task: the Vault's code, in Script Modifications order: MetaConfig rows, HubDress hides, the HubWorldFx Point kind and MakeEmitter, the new HubShowpieces, ClientMain, WorldProbe, WorldHarness C123 and the C115/C117 updates, the DressControls Hides fixtures, C114's CrateDisplay read, and T67's comment edits in MetaConfig and WorldProbe.

READ THIS FIRST
- **The code is written and in Studio.** Studio matches my scratch tree byte for byte: 122 scripts, combined djb2 119807029. That tree passed the full mirror-gate at 2026-11-07T02:49:43Z with 0 findings (remote-audit, exploit-lint, content-lint, schema-guard, Selene, StyLua). The repo mirror is not updated; mirroring it is yours.
- **C123 passes: VaultMarks 7 of 7.**
  - Hidden is proven on the real kept chests.
  - Placed, Idle, Near, Answer, Rest and FX are proven on stand-ins. The stand-ins were built at run time in a play session, at the design's positions, with the contract names.
  - Each mark's control failed first.
- **Regression:**
  - Pass: C114 (Polish-off boot), C115, C116, C117, C118, C119 (play and Edit), C34, C43, C48, C121.
  - Not run: C120 and C122. Neither reads anything I changed; the reasons are under ISSUES.
- **Nothing temporary is left.**
  - Theme is restored byte for byte (42331 bytes, djb2 4249479984).
  - Map is 2011 parts as saved, with no TownLayout. MapTown is 1527 parts in 16 zones, untouched.
  - No stand-in, no DevPlayLock, no WorldBaseline or C114Edit attribute, no _ScripterVerify folder.
  - Studio is in Edit. Nothing was saved, published or committed.
- **No remote, product, price or text channel was added.**
  - The Gem greets only when PaidRandomAllowed is true; a missing crate row counts as paid random, so it fails closed.
  - HubShowpieces has no roll or purchase listener.
  - With Polish off nothing new loads: every MetaConfig row sits inside `if Theme.Polish.Enabled`, ClientMain requires HubShowpieces only inside the Polish block, and HubDress runs only under Polish.

SCRIPTS CREATED:
- StarterPlayer.StarterPlayerScripts.Controllers.HubShowpieces (ModuleScript, 731 lines, 21541 bytes, djb2 2102689453) — section 3 in full:
  - States: Dormant, Idle (breath), Near (eases on PromptShown and PromptHidden), Answer (knock, puff, ChestRattle, 1.2 s cooldown).
  - The policy gate, failing closed.
  - Pauses on Mode, the cutscene attribute and _SetPaused; the low-end path; reduced motion.
  - Write thresholds (0.01 degrees, 0.005).
  - Binding by Workspace.Map DescendantAdded, deferred so a model arrives whole. A model still missing a part after BindGraceSeconds gets one warning. Models are forgotten on DescendantRemoving.
  - Debug(), Costs(clear?), and the Studio-only _SetPaused, _SetLowEnd and _SetReduced.
  - It is the one writer of each showpiece's Lid and Crest CFrame, Spill_Pane Transparency and Spill light.
  - Puffs are made with HubWorldFx.MakeEmitter on each Mouth.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.MetaConfig (ModuleScript, 2240 -> 2442 lines; 74381 -> 82520 bytes; djb2 1699226232 -> 4191582694) [surgical, 4 hunks]. All of it is inside the Polish block:
  - Layout: Hides and HideRefuseClasses.
  - Effects.Points: Range 45, MaxSources 24, LowEndSources 0, 4 Anchors rows, and the rows Glint, MotesWood, MotesGem and WellDust.
  - Glow.Lights.Vault_Well_Light = { LowEnd = false, Wobble = false }.
  - World.Showpieces, with every section 3 number.
  - T67: the Chandelier_Iron_Pane comment replaced exactly.
- ServerScriptService.Server.Services.HubDress (ModuleScript, 782 -> 924 lines; 26323 -> 31047 bytes; 2658494950 -> 3315634697) [surgical, 10 hunks]:
  - checkTown validates Hides as section 2 specifies: missing, dropped, outside a Layout zone, wrong class, or reaching a HideRefuseClasses instance. Missing HideRefuseClasses is a problem too.
  - runTown runs hideAll after the Adds and before dressing.
  - Report().Layout.hidden is set, including 0 on the skipped path. CheckLayout stats gain `hides`.
  - New HubDress.Hide(target, refuseClasses) for C119's copies.
  - Header doc updated.
- StarterPlayer.StarterPlayerScripts.Controllers.HubWorldFx (ModuleScript, 547 -> 585 lines; 17438 -> 19181 bytes; 3039601068 -> 1653947536) [surgical, 10 hunks]:
  - New kind "Point", matched after the banner test, first pattern wins.
  - choose() uses Points.Range for points; limitOf("Point") is MaxSources or LowEndSources.
  - HubWorldFx.MakeEmitter is exported. Header doc updated.
- StarterPlayer.StarterPlayerScripts.ClientMain (LocalScript, 161 -> 165 lines; 5490 -> 5692 bytes; 1327164102 -> 2911753171) [surgical] — requires and Inits HubShowpieces inside the Polish block, after HubWorldFx.
- StarterPlayer.StarterPlayerScripts.Controllers.WorldProbe (ModuleScript, 1459 -> 2698 lines; 49702 -> 89454 bytes; 4292519972 -> 3222612816) [surgical, 22 hunks over 3 writes]:
  - T67 comment replaced exactly.
  - Point rows in EMITTER_NAMES and ROWS. sourcesMark counts Point and checks each point's emitters against its row.
  - "VaultFx" sub-marks (C117) and "Vault" commands: Start, Stop, Idle, Near, Answer, Rest, FX.
  - A per-frame sampler, started by the player attribute WorldProbeVault ("<cmd>:<n>").
  - An undo stack, so a mark that throws still puts back what it changed.
  - The Cost command reports showpiecesMs; LowEnd and Pause also drive HubShowpieces; State includes showpieces; the Client aggregator also returns `passed`.
  - facePrompt was added after session 1 (see FIXES APPLIED).
- ServerStorage.VoxelTest.WorldHarness (ModuleScript, 1837 -> 2467 lines; 62606 -> 83477 bytes; 2964116197 -> 2044757897) [surgical, 10 hunks]:
  - C123's server marks Hidden and Placed, each with its control.
  - Commands t123Begin, t123Policy {allowed} (sets only the test player's attribute; nil restores it), t123Rest, t123Fx, t123Tally, t123End and wPoints.
  - The VaultMarks attribute; "C123" added to CHECK_IDS; CHECKS.C123.
  - C115: a check that Report().Layout.hidden equals the baseline's `hidden`, else the live count under the Hides.
  - C117: a note with the server's count of point anchors.
  - C119: a note on the Hides fixtures.
- ServerStorage.VoxelTest.DressControls (ModuleScript, 256 -> 557 lines; 8041 -> 18266 bytes; 1159715091 -> 992165624) [surgical, 6 hunks]:
  - The Hides fixtures, on copies outside the DataModel. CheckLayout on a fixture map gives: correct (ok, hides 1), prompt (refused), missing, not listed, light (wrong class).
  - The correct hide is applied, with the contract and placements unchanged.
  - The prompt hide is refused and changes nothing.
  - A copy of each real Hides target is hidden.
- ServerStorage.VoxelTest.MapPrint (ModuleScript, 509 -> 563 lines; 16404 -> 18151 bytes; 4259118150 -> 1581442001) [surgical, 2 hunks] — MapPrint.Looks(map, tag), the dependency-free CrateDisplay read that C114's Edit side and its Polish-off side both use. This departs from the architecture; see ISSUES #3.
- ServerStorage.VoxelTest.MetaHarness (ModuleScript, 4143 -> 4163 lines; 131724 -> 132501 bytes; 204237150 -> 4130687603) [surgical, 4 hunks] — command c114Looks, C114's switch-off reading through MapPrint.Looks.
- Line counts above are newline counts; Studio's split gives one more.

REMOTES:
- None. No remote, payload or handler was added or changed (remote-audit: 0 handlers changed).
- Test-only, no remote:
  - Server to client: the player attribute WorldProbeVault, written by t123 commands only.
  - Client to server: the Game Master's existing clientEvidence bridge (C123Client).

INTERFACE CONTRACT:
- Attributes:
  - Workspace.Map TownLayout (boolean): HubDress writes it; HubShowpieces reads it.
  - Player PaidRandomAllowed (boolean): PolicyGate writes it, and t123Policy in Studio tests; HubShowpieces reads it.
  - Player Mode and CutsceneHidden: read by HubShowpieces.
  - Player WorldProbeVault (string): WorldHarness writes it; WorldProbe reads it.
  - ServerStorage.VoxelTest VaultMarks (number): WorldHarness writes it.
- Config keys:
  - Meta.Hub.World.Layout: Hides = { CrateStage.CrateDisplay_Wood, CrateStage.CrateDisplay_Gem }; HideRefuseClasses = { ProximityPrompt, ClickDetector, SpawnLocation, Seat, VehicleSeat }.
  - Effects.Points: Range 45, MaxSources 24, LowEndSources 0, Anchors (4 rows), Glint, MotesWood, MotesGem, WellDust.
  - Glow.Lights.Vault_Well_Light.
  - World.Showpieces:
    - Station "Crates", IdleRange 60, EvalSeconds 0.25, BindGraceSeconds 2.
    - NearInSeconds 0.35, NearOutSeconds 0.6, AnswerCooldownSeconds 1.2.
    - Answer {0.12, 0.2, 6, 0.23}; Easing (5 rows); AnswerSound "ChestRattle".
    - ReducedRestDegrees 2, WriteDegrees 0.01, WriteValue 0.005.
    - Parts; Models.Chest_Vault_Wood and Chest_Vault_Gem.
- Authority: the server owns the hides, the PaidRandomAllowed attribute and all solidity. The client writes only its own copies of the showpieces' Lid, Crest, pane and Spill properties.

INSTANCES CREATED:
- None persist. Temporary instances, all removed and proven absent in Edit:
  - Edit only: ServerStorage._ScripterVerify, a clone-require folder destroyed in the same chunk.
  - Edit only: the attributes ServerStorage DevPlayLock "vault-code-scripter 1794018799", VoxelTest WorldBaseline (43382 characters) and VoxelTest C114Edit.
  - Play only, sessions 1 and 2: Workspace.Map.CrateStage.Building.Interior._ScripterStandIns, 44 instances and 17 parts. It was built on the Server and went with the session; the Edit check found 0 stand-ins.

ASSETS USED:
- None. The particles use rbxasset://textures/particles/sparkles_main.dds, an engine texture. The stand-in WellShaft had no texture; the shaft id is yours to upload.

SCHEMA MODULE: N/A. No player-data change (StatsService SCHEMA_VERSION 3).

CHECKS
| Mark / check | Result | Evidence |
|---|---|---|
| C123 Hidden | PROVEN | Real kept chests: 14 parts at Transparency 1 with CastShadow, CanCollide, CanQuery and CanTouch false; both Glow lights off. HubDress reported 14 and the baseline 14. Control: Wood.Body set to 0 failed on that part alone. |
| C123 Placed | PROVEN ON STAND-INS | fails []. Control: Wood lifted 0.5 gave "stands 0.500 over its plinth". |
| C123 Idle | PROVEN ON STAND-INS | Wood 0.000 to 3.000 degrees, period 3.199 s. Gem 0.000 to 3.499 degrees, 3.802 s; crest turned 144.3 degrees. Pane and light within 0.005 of the angle. The lid's middle rose 0.093 and 0.117 studs (Hinge sign). Control (paused): 9 fails. |
| C123 Near | PROVEN ON STAND-INS | Real walk-up: both near in 0.31 s. PaidRandomAllowed off (server): the Gem back in 0.54 s, the Wood stayed. Back on: the Gem near in 0.31 s. Prompt off: both back in 0.43 and 0.54 s; on again: near in 0.31 s. Control: "no Near with the prompt off". |
| C123 Answer | PROVEN ON STAND-INS | Two real E presses 0.4 s apart: 1 answer each, the Gem's knock 0.080 s after the Wood's, peaks 14.86 and 14.98, 22 puff particles, ChestRattle played once, CratesPanel shown, cooldown proven by the player's own second press. Control: paused, 0 answers. The panel was closed with a real click on TitleBar.CloseButton. |
| C123 Rest | PROVEN ON STAND-INS | Mode and the cutscene: at rest within a Heartbeat, 0 writes in 2 s. Low-end: at rest, 0 writes, 0 Vault point emitters. Reduced motion: 2.00 degrees still, lit, crest still. All came back. Control: 259 writes in 2 s. |
| C123 FX | PROVEN ON STAND-INS | 16 of 16 points on (map 16), expected 115.2 of 250. A lid glint moved 0.55 to 0.57 studs. WellShaft on. Well Glow on in the hub, off in a Mode, on again. 0 points from (58, 207, 12) or (0, 207, 40). Control (low-end): 0 of 16. |
| C123 | PROVEN ON STAND-INS | "C123Server clean \| C123Client clean \| VaultMarks 7 of 7 \| hidden 14 parts, HubDress 14, wanted 14 (baseline); controls failed: Hidden 1, Placed 1 \| client marks passed: Answer,FX,Idle,Near,Rest" |
| C114 | PROVEN | Polish-off boot, Theme TEMP false then restored. Polish false, Hub.World nil, no TownLayout. c114Looks: 14 parts, 2 lights, hash 3984195770, equal to Edit line for line. Map zones 17 of 17 equal to Edit (RUNTIME excused); MapPrint.Sources 31 of 31 equal. WorldHarness absent. Client: no WorldProbe.Run, 0 Vault emitters, old chests visible (6 and 8 parts) at their saved pivots, clock 16.2. Console: 3 ready lines. |
| C115 | PROVEN | 157 saved items, 157 live; 16 of 16 zones dressed; "the Hides hid 14 parts"; controls clean. |
| C116 | PROVEN | Server clean. Client 4 marks: hub 72 of 72 on (with the stand-in Vault_Well_Light; census 71 plus 1), low-end 18, match 0, back 72; 49 values each. |
| C117 | PROVEN | Sources: Point 16, each with its row's emitters; Fire 5 tagged, 5 AmbFire; Banners 20. FogPick: the town's day picks none. Client 11 marks. Forge door: hub 10 emitters (130.1), low-end 10 (65.05), off 0, back 10, so no Vault point there and today's values are kept. Leaves 2; wobble 1.5 peaks a second, 7.8%; fire loop 1 from inside the forge (ISSUES #5). VaultFx: hub 16 of 16 (115.2), low-end 0, off 0, back 16. |
| Point kind | PROVEN ON STAND-INS | Registered 16. Caps: low-end 0 on (LowEndSources 0, LowEndRate 0); Range 45 keeps them off from the Forge door. |
| C118 | PROVEN | Server: 1836 parts against an aim of 3500 (17 stand-in parts included), MapTown empty. Client, in the Vault with both chests animating: HubShowpieces 0.076 and 0.071 ms; the three modules together 0.21 and 0.20 ms; paused 0. Frames 38.9 ms (26 fps in this window). Not a phone measurement. |
| C119 | PROVEN | Play: server clean. Edit, with a fresh Config clone: 17 of 17 zones. The 5 Hides fixtures gave the right reason each; the correct fixture hid 2 parts; the real rows' copies hid 6 + 8 = 14. |
| Edit dry run | PROVEN | CheckLayout(saved map, MapTown, fresh Layout): ok, 0 problems, hides 2. |
| C34 | PROVEN | map parts 1836, spawn dot 1.00, town, failed [] |
| C43 | PROVEN | lampShadows 6, others 72 (3 new shadowless lights), failed [] |
| C48 | PROVEN | big roll at 4.59 s (reveal 4.30 s), failed [] |
| C121 | PROVEN | 1830 walks, 179 open; forced and planted controls OK. 2 bots for 240 s: 26 walks, stuck 0. |
| C120 | NOT RUN | ISSUES #2 |
| C122 | NOT RUN | ISSUES #2 |

RE-RUN AFTER THE REAL MODELS ARE PLACED (Game Master)
1. **Edit baseline.** The WorldBaseline chunk needs a new field, `hidden` = the BaseParts under Layout.Hides in the saved map (14). C115 and Hidden then compare against the Edit reading; without the field they compare against the live count. Build it with the fresh Config/MetaConfig/Theme clone, and read C119Edit with the same clone (bug T68).
2. **C123 in play:**
   - t123Begin.
   - Walk to (66, ·, 79), then Client `Run:Invoke("Vault","Idle")`.
   - Walk to (72, ·, 79).
   - t123Policy {allowed = false}, wait 1 s, then {allowed = true}, wait 1 s.
   - Client `Vault Near`.
   - Real E (twice inside 1.2 s, or once), then Client `Vault Answer`, then close the panel.
   - t123Rest, wait about 15 s.
   - t123Fx, wait about 9 s.
   - Bridge: Client `Run:Invoke("Client","C123Client","vault",5)`, then Server `clientEvidence {id="C123Client", json}`.
   - t123End; VaultMarks should be 7; `check C123`.
3. **What real models can break** (stand-ins cannot prove these):
   - Placed: the front test uses the pivot's +Z; the box bottom must be at 205 ± 0.05 and centred within 0.1; the Lock and hasp count in the box.
   - Placed: the WorldHarness constants. The well is at (86, 79) ± 2.6 for ShaftTop, and nothing new may stand above y 221.5 in the well's column.
   - Idle: the Hinge sign (the lid's middle must rise).
   - Idle: the Crest must spin about its own CFrame Y.
   - FX: a FxGlint_ Attachment must sit on a Lid.
   - FX: VAULT_POINTS 16 against the real anchors.
4. **Regression on the real models:**
   - C117 Sources with expect.Point = the MapTown count (wPoints in play gives it).
   - C116 with the census plus Vault_Well_Light = 1 (72).
   - C118 cost with MeshParts.
   - C34 parts, about 1828.
   - C43.
   - C114 again: MapTown gains 17 parts in both readings.
   - C121, after world-builder's verifyTown, because of the real Collision_Body.
   - C120 and C122.
5. **The output must have no `[HubShowpieces] … lacks` line.**

FIXES APPLIED:
- Not a fix list; one test-code fix of my own, found in session 1:
  - What failed: the FX mark's glint leg, run right after Rest. Rest's local Mode flip turns the view away, the engine hides an off-screen prompt, and Near never came.
  - Fix: WorldProbe's facePrompt turns the view to the prompt, as triggerMark does, and is used in the Near, Answer and FX legs. It is test code only.
  - VERIFIED: in session 2, after Rest, near was false; FX then passed with the glint moved 0.573. Read-back: 89454 bytes, djb2 3222612816, matching the gated tree.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Each file matched its gated scratch file by bytes and djb2 with `--!strict` first and its return last; the full set is 122 rows, combined 119807029, equal in Studio and the tree.
- [x] Remote cross-reference (R1): no remote added; remote-audit 0.
- [x] Purchase-finished handlers untouched (R2); ProcessReceipt assignments in place: 1, untouched (ReceiptService).
- [x] Every handler (E5, R3): no remote handler added; the test handlers are BindableFunction Studio-only commands.
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3.
- [x] No magic numbers outside MetaConfig in game code. The test thresholds are named constants in WorldProbe and WorldHarness, as before. No loadstring (E3); no permission flag (E2).
- [x] Instances proved: stand-ins read in play; the Edit read-back shows 0 stand-ins, 0 temp folders, no lock and no test attributes; Map 2011 parts; MapTown 1527 parts in 16 zones.
- [ ] get_console_output clean in every session
  Checked at session 1's start and in session 3: the three ready lines and nothing else, with no [HubDress] or [HubShowpieces] line. The later output of sessions 1 and 2 had rolled out of the log before I read it.

ISSUES:
#1 [LOW]: Client marks count toward VaultMarks only after the bridge
Location: ServerStorage.VoxelTest.WorldHarness vaultTally; walkthrough steps 2-6
Expected (walkthrough text): VaultMarks 3, 4, 5, 6 after each step.   Actual: it stays at 2 until C123Client evidence is bridged, then t123Tally, t123End or check C123 counts 7.
Impact: none on players. No remote may carry client marks to the server.
Fix: architect / Game Master — the walkthrough should say "bridge, then t123Tally" wherever it reads VaultMarks. t123Tally exists for that.

#2 [MEDIUM]: C120 and C122 not run this cycle
Location: the regression list
Expected: both pass in the town.   Actual: not run. C122 is a full ten-visit walk with real presses, and C120 needs statue stand-ins and presses; I put the budget into C123, C114 and C115-C121.
Why the risk is low: no code they read changed (ModeStatues, MetaUI, InteriorFade, LobbyService and QueueService are untouched). HubShowpieces only adds listeners on the Crates prompt, and the Crates panel opening on a real E is proven by the Answer mark.
Impact: unproven regressions.
Fix: Game Master — run C120 and C122 in the run after the real models are placed (step 4 above).

#3 [LOW]: MapPrint changed, though the architecture lists it as unchanged
Location: ServerStorage.VoxelTest.MapPrint.Looks
Expected: no MapPrint change.   Actual: one read-only function added. C114's Edit side cannot require MetaHarness, which requires the server services and Net (luau-notes), so the shared read had to live in the dependency-free MapPrint. No contract line changed.
Impact: none.
Fix: luau-reviewer — judge it.

#4 [LOW]: Additions beyond the architecture's config table and API
Location: MetaConfig Showpieces; HubDress
Expected: the listed keys only.   Actual:
- New keys: Easing (5 rows), BindGraceSeconds, WriteDegrees, WriteValue. These are the tunables section 3's prose names but its config table does not list.
- New API: HubDress.Hide(target, refuseClasses), so C119 can apply a hide on copies. It shares hideRefusal and hideAll with the town path.
- New constant: HubDress HIDE_SWITCHES, a list of engine classes that also covers Fire, Smoke and Sparkles. It replaced one IsA branch per class because Selene flags identical branches (if_same_then_else).
Impact: none.
Fix: luau-reviewer / architect — confirm.

#5 [LOW]: C117's "Fire" mark needs the camera within 36 studs of a fire
Location: C117Client at "the Forge door"
Expected: 1 fire loop.   Actual: 0 loops from (58, 202, 12) and (66, 202, 12); 1 loop from inside the forge at (80, 202, 16). AmbFire's RollMax is 36. This is about where the check stands, not the code.
Impact: none on players.
Fix: Game Master — write C117's exact stand point into the procedure, inside the forge.

#6 [LOW]: Placed reads "front" as the pivot's +Z, and the centring slack is tight
Location: WorldHarness placedRead
Expected: the architecture's "Front LookVector · (-1, 0, 0) ≥ 0.99".   Actual: a Roblox LookVector is -Z, so I test the pivot's +Z (the model front). With yaw 270 that points to -X.
- My stand-in read exactly 0.100 off its middle, the slack edge, because its Lock sticks out.
Impact: a real chest whose import turns the pivot, or whose hasp off-centres its box, fails Placed.
Fix: Game Master — read Placed on the real models. world-builder / experience-designer fix the pivot or placement if it fails; luau-scripter changes the test only if the architect changes the rule.

#7 [LOW]: T67's HubLighting comment edit still waits
Location: StarterPlayer.StarterPlayerScripts.Controllers.HubLighting:20-21
Expected: the reviewer's replacement.   Actual: not applied; I was told to leave it for HubLighting's next touch.
Impact: none.
Fix: luau-scripter, at the next HubLighting change.

WAITING ON AIDEN:
- None new. Gate V, the Import 3D and the Vault look are already filed from the architecture. The MCP cannot save, so this code exists only in the open Studio session until you or Team Create saves it. This adds to that existing save step, not a new gate.

TOTAL: 10 scripts (1 created, 9 modified); about 2,400 new lines (the new module is 731)
READY FOR REVIEW
