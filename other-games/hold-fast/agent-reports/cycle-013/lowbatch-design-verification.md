# Cycle 13 design verification, round 1 (workflow wf_c975e7d0-ed4)

The architect revision folded these findings (roblox-architect.md DECISION SUMMARY).

## executability: NEEDS FIXES (13 issues)
1. [MEDIUM] In L35 (step 4b, L5 snippet) replace
`local gui = game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")`
with
`local lp = game:GetService("Players").LocalPlayer`
`local gui = lp and lp:FindFirstChild("PlayerGui")`
and change "and the same loop on the Server" to "and the same snippet on the Server (it prints no open= there)".: L35 step 4b, L5 (#31): the Shipwright read is to be run on the Client "and the same loop on the Server", but the snippet does `game:GetService("Players").LocalPlayer:FindFirstChild("PlayerGui")`. On the Server, LocalPlayer is nil, so the chunk errors (attempt to index nil) and never prints the expected `Counter=true Plinth=true`.
   FIX: Guard LocalPlayer so that one snippet runs in both datamodels. On the Server it then prints only the prompt list.
2. [MEDIUM] In L35 L7a replace "move 20 studs further south and read again" with "move 20 studs further north (−Z), to (−380, 9, −780), away from the hull, and read again (ChestSpawn4 at z −790 stays 10 studs away, outside PickupPrompt's reach of 8)".: L35 step 7a, L7a: the fallback "If ReturnButton is not visible there, move 20 studs further south" points the wrong way. The document's south is +Z: IsleMoorPoint (-380,0,-630) is "43 studs south of the jetty head (z -673)". Tier3's centre is z -760, and the moored hull sits near z -630 (±80). Moving south therefore moves the kid toward the ship, which lowers the distance below Boarding.ReturnMinDistance (60) instead of raising it. I checked live: IsleTier3 is centred at (-380,-760) with its top at Y 6, and ChestSpawn4 is at (-380,6.5,-790).
   FIX: Send the kid north (−Z), away from the hull, and name the point.
3. [MEDIUM] In L35 step 7b, after "on the Memory store." add: "Before the call, the Game Master installs the helpers again (`node scripts/build-install.mjs`, run through execute_luau Edit) and verifies that `ServerStorage.AgentHelpers` holds both modules. After the call reports `PLAY SESSION STOPPED: yes`, it confirms Edit and runs `scripts/Uninstall.luau`.": L35 step 7a (session P) ends with "Stop play, confirm Edit, clear DevSeedJson, and uninstall the helpers". Step 7b then calls the computer-player, whose transport needs `ServerStorage.AgentHelpers.GameStateBridge` (CLAUDE.md step 6: install the helpers before the call). No line re-installs them before call 3 or removes them afterwards, before step 8's pre-flight check ("no AgentHelpers").
   FIX: Add an install line and an uninstall line around call 3.
4. [MEDIUM] In L44 append ` -- #36-1` … ` -- #36-5` to the five #36 rows, in order; the fourth row keeps its comment as ` -- #36-4: a refused berth Board is never cued`. In L35 step 2 L1 replace "rows #36-1, #36-2, #36-4, #36-5, R1a and R1b fail; that proves the rows bite" with "exactly 7 rows fail: #36-1, #36-2, #36-4, #36-5, R1a, R1b and R1e (#36-3, R1c, R1d and R1f pass on both). The Game Master takes the pre-change clone in step 0, before the scripter edits: an unparented clone of Shared.GuideRules with Config.Balance and Config.Content beside it.": L35 step 2, L1 says: "On the pre-change GuideRules (the mirror), rows #36-1, #36-2, #36-4, #36-5, R1a and R1b fail". There are two problems. (a) The five #36 rows added in L44 carry no `#36-n` labels, so nobody can match the names. (b) The failing set is incomplete. R1e (`inWater=true, returnShown=true, nearIsle=false`, FindChest) also fails on the old code, because old rule 6 returns worldCue(nearLadder), which is World:LadderPort, and not Button:ReturnButton. I simulated all 11 rows against the mirror's GuideRules: the new code passes all 11, and the old code fails 7 (#36-1, -2, -4, -5, R1a, R1b, R1e). The step also never says how to load the pre-change module once the scripter has edited it.
   FIX: Label the rows, correct the expected failing set, and say where the pre-change clone comes from.
5. [LOW] Replace it with: "validate() on a GuideRules clone whose sibling Config.Balance clone has the line `IsleNearStuds = 400,` removed from its Source (string.gsub on the clone's Source; Balance is frozen, so the key cannot be removed at run time) names `Balance.Guide.IsleNearStuds is missing`.": L35 step 2, L1: "validate() on a Balance clone with Guide.IsleNearStuds removed names IsleNearStuds". Balance deep-freezes its tables (Balance.luau:20, table.freeze), so the key cannot be removed at run time, and the step gives no method.
   FIX: Say how the key is removed.
6. [LOW] In L35 step 0a replace "Record n; the surveys counted 25." with "Record n (24 in the read-only pre-build read of 2026-09-29).": L35 step 0a: the L0 expectation says "Record n; the surveys counted 25". The live Edit read today (2026-09-29, studio c87ff585) returned prompts=24, with every other field exactly as expected: parts=221, notEOnePerButton=0, chest scaled=true wrapped=true size=8 text="", glyph scaled=false size=48 constraint=false stroke=3, dev=0, helpers=false.
   FIX: Correct the baseline number.
7. [LOW] In L26 replace "Four plain finds, one match each." with "Five plain finds, one match each.": L26, GuideRules entry: the text says "Four plain finds, one match each", but it lists CHANGE 1 to CHANGE 5, five finds. Each of the five occurs once in the mirror (GuideRules.luau lines 64, 223, 462, 406, 492).
   FIX: Correct the count.
8. [LOW] In L7 replace "seed `S` in step 4, seed `P` in step 7a" with "seed `S` in step 4b, seed `P` in step 7a".: L7, the Notes for the Game Master: "seed `S` in step 4". Session S is Build Order step 4b.
   FIX: Say step 4b.
9. [LOW] In L35 step 6, Test 8, append: "On the Server, `PhysicsService:CollisionGroupsAreCollidable("AiShips", g)` is false for g = Ships, Characters and LocalCharacter (the #29 proof; Main.server.luau:58-61).": L70 (#29 Risk row) claims: "Proof that it stays cosmetic: Test 8 reads PhysicsService:CollisionGroupsAreCollidable("AiShips", g) as false". No Test 8 in the document contains that read; the only reads are Characters/Ships, Cannonballs and SinkingShips. L35 step 6's Test 8 delta does not add it either, so the playtester cannot run the proof. The code does support the claim: Main.server.luau:58-63 lists AiShips as non-collidable with Ships, AiShips, Characters, LocalCharacter, Gangplanks and SinkingShips.
   FIX: Add the read to the cycle-13 Test 8 delta.
10. [LOW] Replace it with: "from the Tooling row that names #39, drop the clause 'fix the steering chunk's isle/home coast between calls (#39); '".: L35 step 8 (next_planned): "drop \"(#39)\" from the Tooling row". The state.json row 152 reads "Tooling: fix the steering chunk's isle/home coast between calls (#39); make the padded…". Dropping only "(#39)" leaves the finished task in place. There are also three rows that start with "Tooling" (152, 156, 158).
   FIX: Drop the whole clause from the row that names #39.
11. [LOW] Replace "#43 and #40's doc sync (L3);" with "#43 (L3); on #40's existing FIXED line, append 'doc sync cycle 13 (L3)';". Replace "#36 and R1 (L1 rows, L7);" with "#36 (L1 rows, L7); R1 has no buglist row: record it as a new FIXED line '- [x] R1 (cycle-11 U residual): rescue cue after a reset ashore — fixed cycle 13 (L1 R1a-R1f, L7)'.": L35 step 8 (Buglist): "To FIXED: #43 and #40's doc sync" and "#36 and R1". #40 is already under FIXED (buglist.md:38, fixed cycle 12), and R1 has no buglist row; it lives only in next_planned rows 151 and 161. So the Game Master has to guess how to record both.
   FIX: Spell out both entries.
12. [LOW] New patch after L26 (FIND occurs once): FIND `That gives "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡";` REPLACE `That gives "🏝 Treasure Isle" and "🧰 Chart chest · 150 🟡" (superseded in cycle 13, bug #42: WORTH_FORMAT "Chest worth %d 🟡"; Script Modifications, "Cycle 13");`: After the patches, the cycle-12 ChartService spec in Script Modifications (orig ~5874-5875; patched lines 5975-5976) still describes the VALUE_SEPARATOR build and "🧰 Chart chest · 150 🟡" in present tense. It has no superseded marker. The reviewer, who diffs ChartService, could read it as the current contract. Line 897 (the cycle-12 changelog) is historical and fine.
   FIX: Add a superseded note.
13. [LOW] In L35 write `AgentControl.teleport("<name>", Vector3.new(6, 7.5, 222))` and `AgentControl.teleport("<name>", Vector3.new(-52, 5, 290))`. In Climb A2 write `AgentControl.teleport("<name>", hull.CFrame:PointToWorldSpace(Vector3.new(-35, 0, 0)))`, where hull = `Workspace.Ships.Ship_<UserId>.HullRoot`.: L35 drills call AgentControl.teleport without the player argument (L2, L5, and the map step: "`AgentControl.teleport` to (6, 7.5, 222)"). The signature is `Control.teleport(playerName, target)` (scripts/AgentControl.luau:121). L6's Climb A2 also says "teleport to the ship-local point (−35, 0, 0)" without the PointToWorldSpace conversion that A1 spells out.
   FIX: Write the calls in full.

Verified:
- Saved the complete draft to C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/c13design/patches-draft.md; the parser saw 'PATCHES COMPLETE' (true), 72 headings, 72 FIND and 72 REPLACE markers.
- Apply script C:/Users/aiden/AppData/Local/Temp/claude/C--Users-aiden-Documents-Claude-Projects-LifeIsRoblox/23e9367c-4995-436e-9371-0fac0dbbbc4c/scratchpad/c13design/apply-draft.mjs applied L1-L72 in order to a scratch copy (architecture.orig.md, 11835 lines, LF). Every FIND occurred exactly once in the original and once at apply time, in ascending file position. The count of FINDs with 0 or 2+ matches is none. The output is architecture.c13.md (12555 lines).
- Partial-line FINDs (L2, L5, L6, L9, L11, L13, L14, L16, L17, L23, L24, L27, L33, L58, L59, L66, L72) were checked in context. Each resulting line reads coherently, and the PART BUDGET parentheses balance.
- Patched document: the header '# Hold Fast — Architecture Document' and HOOK:, ORIGINALITY CHECK: PASS, CONTENT LABEL TARGET: Minimal, KITS USED: and PART BUDGET: 2800 (under 5000) each occur once. The PLAY-TEST WALKTHROUGH is present, and the trailer 'ARCHITECTURE COMPLETE' is the last line. There are 238 code fences (even, all closed) and 0 markdown table cell-count mismatches (the new Config row has 5 cells like its table).
- #40 leftovers: the patched document has no Glyph TextScaled-true, UITextSizeConstraint-on-Glyph or 2 px stroke statement left. The remaining UITextSizeConstraint lines are other labels (FireLabel, guide text, CargoLabel, NameLabel, DoubloonLabel).
- Live Studio (Edit, read-only, c87ff585) matches expectations: parts=221, 38 scripts, 7 remotes, notEOnePerButton=0, ChestLabel TextScaled true / TextWrapped true / TextSize 8 / Text '', Glyph TextScaled false / TextSize 48 / no constraint / GlyphStroke 3, no Dev attributes, no AgentHelpers. #Source matches the mirror bytes for Balance 30378, GuideRules 34114, GuideView 65268, ChartService 21060, ShipwrightController 32562, ShipVisuals 23616 and ChartController 3740.
- TextService at 18 px GothamBold: '🧰 Chest worth 150 🟡' = 172x18 (fits ChestLabel's 180x42.5 px AbsoluteSize); '🧰 Chart chest worth 150 🟡' = 220; the old copy = 176.
- HarborSpawn (0,4.5,232) is flat 942.0 from IsleMoorPoint, and the isle's farthest corner is 201.0. ShipwrightPrompts sit at HarbormasterHut.Counter and FigureheadPlinth.Plinth (reach 8), and the Counter is 3.8 from (-52,5,290). The Board is at (9.75,7.75,222) with ChartPrompt reach 8. LadderPort and LadderStarboard carry ClimbPrompt, and BailHatch carries BailPrompt (reach 10). ShipwrightGui.Panel.SlotTabs.CloseButton and ShipHud.HelmPanel.LeaveHelmButton exist.
- Every plain find in L26 occurs once in the mirror at the cited lines: Balance:298, GuideRules:64/223/462/406/492, GuideView:1232, ShipwrightController:170/759/777, ShipVisuals:75/223, ChartController:3. ChartService VALUE_SEPARATOR and VALUE_SUFFIX appear only at 59-60 and 222. `\tclearPreview()` has two matches (495 and 767), but the patch scopes it to closePanel (767). Every close path calls closePanel (CloseButton.Activated, ShipwrightOpen, AtHelm/AtCannon, CharacterRemoving, the refused-open delay).
- GuideView's added line has root, flatDistance (:453) and Balance (:108) in scope past the :1218 guard, and adds no top-level local. The local counts 109→112, 94→95 and 81→80 match the added and removed declarations.
- Simulated the 11 new M2-check rows against the mirror's GuideRules logic and the W/B defaults: all 11 give the expected cue with the new code, and the 28 existing treasure rows are unchanged (nearIsle nil reads as near). TreasureSteps guides are Isle, Anchor, Chest, Stow, Home, Bank.
- Steering chunk L40: lp, hull and Balance are in scope. The sign atan2(l.X, -l.Z) matches ShipMath/ShipRegistry (bearing and heading from atan2(x, -z)), so rel > 0 selects RudderRight.
- ShipVisuals names the pips Pip1..PipN with N = ceil(60/20) = 3, so the L8 expectation of Pip1..Pip3 = 4/PipCorner is right. The loop bound #pips:GetChildren() is unaffected by a UICorner under a pip.
- TutorialService:309-312 sets TreasureStep and TreasureComplete in the same tick (L52). HudController keeps the last Text when it hides ActionButton (1558-1564). _guideActive hides the finder (1613-1617), and ReturnButton is hidden while Carrying (1811). ChestSpawns sit 29.7-30 studs from Tier3's centre, outside PickupPrompt's reach of 8.
- Remaining ambiguities outside the issues list: the L35 step 1 'every tag count unchanged' has no baseline numbers (the world-builder reads its own before and after). The L43 'spar chunk (its Only if … Speed below 1 branch)' is the walkthrough branch at Fight step 1 (~10176), not code in the chunk.

## correctness-safety: NEEDS FIXES (9 issues)
1. [MEDIUM] L8, in **Decided against**, after `- NearCameraStuds 11 (#28, above);` add:
  - a DropButton cue for a carrier whose ship is out of stow range (cycle-11 r2 reviewer #1's open question). CargoService Stow check 9 (`Cargo.MaxStowFromPickupStuds` 250, flat from the pickup) refuses with no message, so a carrier cued aboard a harbor ship reaches a StowPrompt that refuses. Aboard, the cycle-11 HoldHatch cue already did this; #36 adds the off-ship leg. A Drop cue needs a GuideButtons row (a Content change) and a snapshot field. Reachable only by a sink or respawn while ashore carrying, or a ~700-stud swim with a chest. Goes to next_planned;

L70, append a row:
- **LOW [M4, accepted cycle 13]: a carrier whose ship is out of stow range (#36 residual).** After a sink respawn at the berth while ashore carrying, rule 6 now cues the harbor ship (Gangplank or Ladder, about 940 studs away), where it gave Wait before. There, Stow check 9 refuses without a message. DropButton ends the carry. Fix in next_planned: a GuideButtons `DropButton` row, a snapshot `stowReachable`, and a Ui_Notify on a check-9 refusal.

L35 step 8, **next_planned**, add:
- "Guide: cue DropButton for a carrier whose ship is beyond Cargo.MaxStowFromPickupStuds of the pickup (GuideButtons row, snapshot field, CargoService notify on Stow check 9); cycle 13 #36 residual.": #36 leaves the cycle-11 reviewer's open question undecided. luau-reviewer-client-r2.md #1 asked the architect to decide what the guide does for a carrier whose ship is beyond `Cargo.MaxStowFromPickupStuds` (250) of the pickup. Neither the patch list nor the decision summary mentions it. The new cues (rows #36-1, #36-2, #36-3, #36-5) send a carrier off the ship to the ladder, the gangplank or a berth Board. At the harbor, CargoService Stow check 9 then refuses the stow without any message (CargoService.luau:359-367, :506-507; the HullRoot at a berth is about 1,000 studs from any isle ChestSpawn). There is one reachable case: the ship sinks and respawns at Berth1 while the kid is ashore on the isle carrying a chest. The new code then cues World:Gangplank or World:LadderPort about 940 studs away, where the old code gave Wait. ReturnButton stays hidden while carrying (HudController:1807-1810). The kid is sent on the very 900-stud swim the R1 text says never happens, to a stow that cannot succeed. Aboard, the HoldHatch cue already did this before cycle 13; #36 adds the off-ship leg. Cueing Drop instead needs a GuideButtons row: Content.GuideButtons has no DropButton (Content.luau:341), and the batch allows no Content change.
   FIX: Record the decision explicitly and route the proper fix to next_planned. Do not leave it silent. The patch adds one bullet to L8 "Decided against", one Risk row after L70's #36-free rows, and one next_planned line in L35 step 8.
2. [MEDIUM] L35 step 2, script_grep, replace:
       - `Chest worth` appears once in ChartService;
       - `VALUE_SEPARATOR` appears nowhere;
with:
       - `Chest worth` appears twice in ChartService (the WORTH_FORMAT constant and the renderBoard comment) and nowhere else;
       - `VALUE_SEPARATOR` and `VALUE_SUFFIX` appear nowhere in ChartService. CargoService keeps its own (CargoService.luau:49, :322; byte-identical);: Two of L35 step 2's script_grep pass lines fail against correct code:
(a) "`VALUE_SEPARATOR` appears nowhere" is false after the change. CargoService.luau:49 and :322 keep their own VALUE_SEPARATOR, which is correct: CargoService must stay byte-identical. A literal reading either fails the verification or pushes a scripter into editing CargoService.
(b) "`Chest worth` appears once in ChartService" is also false. The patched ChartService has 2 hits: the WORTH_FORMAT constant, and the renderBoard comment L26 itself asks for (`"🧰 Chest worth 150 🟡"`).
   FIX: Scope the first grep to ChartService, and count 2 hits for the second.
3. [LOW] L35 step 0b, replace:
`git diff --stat 720c09b -- gamemaster/src-mirror` prints nothing.
with:
`git diff --stat 720c09b -- gamemaster/src-mirror ':(exclude)gamemaster/src-mirror/.mirror-manifest.json'` prints nothing (mirror 12b, 111cfb2, changed only the manifest's `at` timestamp).: L35 step 0b expects `git diff --stat 720c09b -- gamemaster/src-mirror` to print nothing. It prints ` gamemaster/src-mirror/.mirror-manifest.json | 2 +-`, because mirror 12b (111cfb2) rewrote the manifest's `at` timestamp (04:46 to 12:47). Every script is identical. The Game Master's first check would read as a miss.
   FIX: Exclude the manifest from the diff, or diff against 111cfb2 (mirror 12b).
4. [LOW] L8 "Local headroom": `ShipwrightController 109 → 112, ShipVisuals 94 → 95` -> `ShipwrightController 112 → 115, ShipVisuals 96 → 97`; `HudController is untouched (+33)` -> `HudController is untouched (+37)`.
L26 Local headroom: `ShipwrightController: 109 → 112.` -> `ShipwrightController: 112 → 115 (+88 → +85).`; `ShipVisuals: 94 → 95.` -> `ShipVisuals: 96 → 97 (+104 → +103).`; `HudController: untouched (+33).` -> `HudController: untouched (+37).`; also `**ShipwrightController** (luau-scripter; #31). Top-level locals go 109 → 112.` -> `112 → 115.` and `**ShipVisuals** (luau-scripter; #30). Top-level locals go 94 → 95.` -> `96 → 97.`
L35 step 0c: `HudController: +33 compiles.` -> `HudController: +37 compiles, +38 fails.`: Two local-count baselines are wrong. I measured them read-only in Studio: loadstring with N extra top-level locals inserted after line 1, the cycle-8 method that gives GuideView 191/200.
- ShipwrightController: +88 compiles and +89 fails, so it uses 112 today, not 109. With #31's 3 locals it uses 115 (headroom 85).
- ShipVisuals: +104 compiles, so it uses 96, not 94. With #30 it uses 97 (headroom 103).
- HudController has +37 headroom, not +33. The plan's "+33 compiles" still passes.
Other figures confirmed: ChartService 81 to 80 (headroom 119 to 120), GuideRules +110, GuideView +9 both before and after the patch. A scripter who re-measures will report mismatches.
   FIX: Correct the numbers in L8, L26 and L70.
5. [LOW] L26 GuideView CHANGE code becomes:
```lua
		_treasure.update(s, ship)
		-- [cycle 13 R1] Far from the isle (a reset ashore respawns you at HarborSpawn), rule 6 cues the rescue.
		s.nearIsle = flatDistance(root.Position, Balance.Landing.IsleMoorPoint)
			<= Balance.Guide.IsleNearStuds
	end
end
```
L26 ShipwrightController hideShipwrightPrompts loop body becomes:
```lua
	for _, descendant in map:GetDescendants() do
		if
			descendant:IsA("ProximityPrompt")
			and descendant.Name == PROMPT_NAME
			and descendant.Enabled
		then
			descendant.Enabled = false
			table.insert(_hiddenPrompts, descendant)
		end
	end
```
L35 step 4, GuideView focus: `exactly one added line (plus its comment)` -> `exactly one added statement (two lines as StyLua wraps it, plus its comment)`. In L35 step 2, add: `stylua --check` on the six changed scripts is clean.: Two of the new code lines exceed StyLua's column_width 100 (gamemaster/stylua.toml, tabs counted as 4). mirror-gate would then raise F1 findings (low severity, not blocking, but avoidable).
- GuideView: `\t\ts.nearIsle = flatDistance(root.Position, Balance.Landing.IsleMoorPoint) <= Balance.Guide.IsleNearStuds` is 110 columns.
- ShipwrightController: `\t\tif descendant:IsA("ProximityPrompt") and descendant.Name == PROMPT_NAME and descendant.Enabled then` is 107 columns.
StyLua would also split the GuideView line, so L35 step 4's "exactly one added line" would no longer be literally true.
   FIX: Give the code in StyLua's wrapped form, and have the scripter run `stylua --check` on the patched files.
6. [LOW] L35 step 2 L1, replace:
`On the pre-change GuideRules (the mirror), rows #36-1, #36-2, #36-4, #36-5, R1a and R1b fail; that proves the rows bite.`
with:
`On the pre-change GuideRules (the mirror), exactly 7 rows fail: #36-1, #36-2, #36-4, #36-5 (Wait, Wait, Button:ActionButton, Wait), R1a and R1b (Wait) and R1e (World:LadderPort). That proves the rows bite; #36-3, R1c, R1d and R1f pass on both.`: L35 step 2 (L1) says that on the pre-change GuideRules, rows #36-1, #36-2, #36-4, #36-5, R1a and R1b fail. I ran all 39 treasure rows in Studio against the live GuideRules and against the in-memory patch (loadstring, nothing written). The patch returns 0 failed. The live code fails 7 rows: those 6, plus R1e (it returns World:LadderPort, and the row expects Button:ReturnButton). A strict check of "exactly these rows fail" would mis-read.
   FIX: List R1e too.
7. [LOW] New patch (Script Modifications, Charts ChartService), FIND:
`    - it sets _boardPrompt.ObjectText = bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX` ("Chart chest · 150 🟡"), so the fixed value also shows in the prompt UI at phone size;`
REPLACE: the same line, followed by:
`    - [cycle 13, bug #42] Superseded: both writes now use `valueText = string.format(WORTH_FORMAT, bonus.Value)` with `WORTH_FORMAT = "Chest worth %d 🟡"`, giving "🧰 Chest worth 150 🟡" and "Chest worth 150 🟡" (Script Modifications, "Cycle 13"). Never restore the "· 150 🟡" price shape.`: The #42 copy sync misses the live ChartService spec in the Charts Script Modifications. architecture.md:5661-5662 still says ChestLabel.Text = `CHEST_GLYPH .. " " .. bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX` ("🧰 Chart chest · 150 🟡") and gives the same ObjectText. After cycle 13 that contradicts the code, and a rebuild from the architecture (the RECOVERY rule) would bring the price-shaped copy back. The "12 sites synced" count does not include these two lines. Lines 890 and 8875 are cycle-12 history and can stay.
   FIX: Add a superseded note to the two lines.
8. [LOW] L26 ShipwrightController CHANGE 3, first bullet, replace with:
  - in closePanel, replace `\tclearPreview()` + newline + `\trefreshBeacon()` + newline + `end` (plain find, one match; `\tclearPreview()` alone also matches rebuildPreview at :494) with `\tclearPreview()` + newline + `\trestoreShipwrightPrompts()` + newline + `\trefreshBeacon()` + newline + `end`;: L26 ShipwrightController CHANGE 3 says "in closePanel, after `\tclearPreview()`, add". That line occurs twice in ShipwrightController: rebuildPreview (:494) and closePanel (:767). A plain find, the method every other CHANGE uses, is ambiguous. The multi-line anchor `\tclearPreview()\n\trefreshBeacon()\nend` is unique; I confirmed this in Studio.
   FIX: Use the unique anchor.
9. [LOW] L35 step 0a: `Record n; the surveys counted 25.` -> `Record n; a read-only run on 2026-09-29 read 24 (Map + ServerStorage: Ashore 1, Bail 1, Bank 1, Board 5, Cannon 4, Chart 1, Climb 2, Dig 4, Helm 1, Repair 1, Shipwright 2, Stow 1).`: L0's note says "Record n; the surveys counted 25". Running L0 as written today (read-only) returns prompts=24 over Map and ServerStorage (12 in Workspace), notEOnePerButton=0, parts=221, and the other expected fields. The expect line takes `<n>`, so this is not a miss, but the 25 reference will make the Game Master look for a missing prompt.
   FIX: State the measured baseline.

Verified:
- GuideRules #36 and R1 blocks: applied in memory to the live Source by the patch's plain finds (each matches once), then loadstring and run in Studio Edit (nothing written). All 39 treasure rows (28 existing + 5 #36 + 6 R1) return 0 failed. The pre-change code fails 7 of them (see issue). validate() names only 'Balance.Guide.IsleNearStuds is missing' until Balance gains the key.
- The GuideRules replacement matches luau-reviewer-client-r2.md #1 exactly, plus the separate R1 branch. `nearIsle == false` keeps nil as 'near', so the 28 existing rows are unchanged. The R1 branch is reachable only when not carrying (carrying remaps to Stow). GuideRules headroom stays +110.
- GuideView: _snapshot is typed GuideRules.Snapshot (GuideView.luau:327). `root` is non-nil after the guard (:1213-1217). flatDistance (:453) and Balance (:108) are top-level. The 3-line find is unique. The patched source compiles, with headroom +9 before and after (191/200).
- Distances: HarborSpawn (0,4.5,232) is 942 flat from Landing.IsleMoorPoint (-380,0,-630). TreasureIsle's 54 parts reach 201 at most. ReturnMinDistance is 60, so the Tier3 centre (-380,9,-760) shows ReturnButton on the isle.
- HudController hides ReturnButton while Carrying (:1807-1810), so resolveOffShip never cues a rescue for a carrier. The finder is hidden while `_guideActive` (:1616). GuideView's s.moored includes MooredAt == Harbor (:952-955), which matches BoardingService's berth Board acceptance (BoardingService.luau:397-403).
- ShipwrightPrompts (Counter, Plinth) carry no OwnerOnly, AfterTutorial, cargo or AfterTreasure attributes (only ShipwrightTab). HudController.considerPrompt therefore never tracks them, and no server script writes their Enabled. Every close path runs closePanel. ShipwrightGui ResetOnSpawn is false, so _hiddenPrompts survives a respawn. The patched source compiles.
- ShipVisuals: 3 pips (Ai 60 / Damage 20). The UICorner under a pip does not change the #pips:GetChildren() loop bound. The patched source compiles.
- ChartService: string.format('Chest worth %d 🟡', 150) gives 'Chest worth 150 🟡'. Headroom goes 119 to 120 (81 to 80 locals). Content Chart Value is 150 (a whole number). No new code point (🧰 and 🟡 are proven).
- ChestLabel today: TextScaled true, TextWrapped true, TextSize 8, AbsoluteSize 180x42.5 (SurfaceGui 50 px/stud). TextService at 18 px GothamBold: '🧰 Chest worth 150 🟡' = 172x18, '🧰 Chart chest worth 150 🟡' = 220 (so dropping 'Chart' is needed), and even the old copy = 176.
- ChartBeacon.Glyph today: TextScaled false, TextSize 48, no UITextSizeConstraint, GlyphStroke 3 px. This matches the #40 doc sync.
- L0 read-only run: parts=221, notEOnePerButton=0, dev=0, helpers=false. Every E prompt uses Exclusivity OnePerButton, which supports #33.
- #33 geometry from ServerStorage.ShipTemplates.Sloop: BailHatch (0,5.5,10) is 6.96 from (0,8,3.5), with reach 10. HoleSlot2/5 (±10.25,3,4) are 11.42 away, with RepairPrompt reach 12. Slots 1/3/4/6 are 19.2-20.1 away. The aft CannonSeats (±5.5,5.5,9) are 8.17 away, with reach 8. HudController mirrors nearestShownPrompt (:1551-1564).
- L40 steering sign: atan2(l.X, -l.Z) in the hull frame equals bearing minus heading. That matches ShipMath's atan2(dx,-dz) and wanted()'s rel>0 meaning RudderRight. `lp`, `hull` and `Balance` are in scope at the insertion point.
- L52: TutorialService.luau:309-312 sets TreasureStep = nextStep and TreasureComplete in the same tick. L6: Berth1 ShipPivot (-25,0,200) looks -Z, so ship-local (-15,0,0) is open water to the west. A solo player gets Berth1 (BerthOrder {1,2,3,4}).
- All single-line FIND anchors I spot-checked occur exactly once in architecture.md (including '## Script Modifications' :5360, 'M5 "Open Sea"' :9029, 'Charts slice' :9089, the empty-handed row :10095, and 'Round budget 123' :11299). Balance.luau has 'TreasureEnabled = true,' exactly once (:298).
- No new remote, schema or Content change. PlayerSchema, CargoService, HudController and BoardingService stay untouched. The kid-safety copy is 'worth' with no urgency, odds or price shape. No TextBox. No new glyph.

## tests-experience: NEEDS FIXES (14 issues)
1. [MEDIUM] ### L42 (replace the REPLACE body)
<<<<<<< FIND
   - Expect `AboardShipId` set and `TutorialStep=8`.
=======
   - Expect `AboardShipId` set and `TutorialStep=8`. If `CourseComplete` already read true (step 6's note), expect `TutorialStep=9` instead: the climb completes steps 8 and 9 in one tick (cycles 11 and 12, call 3). That is not a miss.
   - After each climb attempt, read get_console_output (bug #32; from cycle 12's call-3 block), and read `ServerStorage:GetAttribute("C13ClimbLog")` in a run that armed the ladder observer.
     - An accepted climb adds no `BoardingService: ClimbPrompt refused` line.
     - A refused one adds exactly one line, `BoardingService: ClimbPrompt refused (<gate>) for <name>`: copy it into Issues.
     - A refusal with no line means the prompt never triggered on the server.
>>>>>>> REPLACE: M1 step 9's pass line still reads `Expect AboardShipId set and TutorialStep=8`. L42 inserts its text after that line, and L43 (step 10) says that when CourseComplete fired early, "the climb in step 9 takes TutorialStep from 7 to 9 at once". Cycle 11 and cycle 12 call 3 both saw exactly that (regression report: `aboard="Ship_45671162" TS=9`). The cycle-13 call-3 block says "A miss of a step's pass line is a HIGH finding", so a correct run reports a false HIGH at step 9.
   FIX: Rewrite the step-9 expectation inside L42 so it accepts TutorialStep 9 when CourseComplete already read true.
2. [MEDIUM] ### L68 (inside the Call 3, cycle 13 block)
<<<<<<< FIND
  - The ladder observer (Server; bug #32). Expect `armed 2`. Re-arm it after a sink respawn, if a later climb needs it:
=======
  - The ladder observer (bug #32). In call 3 the computer-player arms the CLIENT variant below: the Server variant is the Game Master's, in L6 only (computer-player.md rule 4; like the Fight recorder, a call-3 log writes one client-only attribute). Client variant: the same loop over `LadderPort`/`LadderStarboard` of `Workspace.Ships.Ship_<LocalPlayer.UserId>`, with `add` writing `lp.PlayerGui.ShipHud:SetAttribute("C13ClimbLog", ...)` and hooks `PromptButtonHoldBegan`, `PromptButtonHoldEnded` and `Triggered` (no player argument on the client). Classify a refusal from the client log plus the console:
    - client `triggered` + a `refused (<gate>)` line: a server gate (MEDIUM, luau-scripter);
    - client `triggered` + no line + not aboard: the server never ran the handler (engine drop after a server-side move);
    - hold events with no client `triggered`, or no events: the input was dropped.
    Server variant (Game Master, L6). Expect `armed 2`. Re-arm it after a sink respawn, if a later climb needs it:
>>>>>>> REPLACE
Also, in L68's "M1 step 9 (#32)" bullet and in L42, read `ShipHud:GetAttribute("C13ClimbLog")` (Client) instead of `ServerStorage:GetAttribute("C13ClimbLog")`.: L68 has computer-player call 3 arm a SERVER-side ladder observer. It connects to the ship's ClimbPrompts and writes `ServerStorage:SetAttribute("C13ClimbLog")`. computer-player.md rule 4 says: "You never edit scripts, instances, attributes or leaderstats through execute_luau". The only precedent the block cites is the Fight recorder, and that one is Client-only: it writes the LocalPlayer attribute M2Log (architecture 9953-9957). So this is a new class of server-side write by a read-only agent, and the lens forbids that. The Game Master's own L6 use of the same observer in session P is fine.
   FIX: In call 3, replace the Server observer with a Client observer: the same hooks on the local ship's ClimbPrompts, writing a ShipHud attribute like the LeaveHelm log, so it matches the Fight-recorder exception. The server side is already covered by BoardingService's Studio-only refusal line, which fires at all 8 gates. Keep the Server observer for the Game Master's L6 only.
3. [MEDIUM] ### L35 step 4b, first bullet (append after "The round budget is about 45.")
       - **Render gate.** Before any read, start the display hold (STUDIO.md, SetThreadExecutionState) and run the Render snippet (PLAY-TEST WALKTHROUGH, Guide checks, "Render check first"): RenderStepped > 0 per second. Repeat it in the same round as every `bounds=` and every capture. With RenderStepped 0, a `bounds=0x0` or a white capture is VOID (a test-environment note; the hold cannot wake a monitor that is off, see waiting_on_aiden #28), never a HIGH. Stop there and log a `studio_ui` ask only if it stays 0 after one click on the Studio title bar.
### L35 step 7a: add the same Render gate line.
### L68: under "It adds the following:", add first: "- **Render check first** (Guide checks), and again before L8's Pip read. With RenderStepped 0, L8 reads `capture missed`, not LOW."
### L54: change "`0x0` while `beacon=true` and on screen is #40's signature ... and a HIGH finding." to "`0x0` while `beacon=true`, on screen and with RenderStepped > 0 in the same round is #40's signature, and a HIGH finding. With RenderStepped 0 it is void.": None of the cycle-13 play sessions (session S in step 4b, session P in step 7a, call 3) starts with a render-awake precondition, and the Game Master's display hold is not mentioned. L3a, L3b and L58/L59 grade `bounds=0x0` as HIGH ("#40 is back"). A sleeping renderer also leaves TextBounds at 0x0, and so does a monitor that is off: state.json waiting_on_aiden #28, resolved 2026-09-29 ("Studio does not paint while it is off"). The display also turns off after 15 min idle (state.json 2026-09-27 entry; STUDIO.md:148). Aiden is not at the machine, so a false HIGH would reopen #40, and the captures for the ui-designer would come back white.
   FIX: Add a render gate at the start of 4b and 7a, and before L3/L8 reads: the walkthrough's existing "Render check first" (RenderStepped > 0, architecture 9480). Start the display hold (SetThreadExecutionState, STUDIO.md) before each session. Make every `bounds=0x0` verdict conditional on RenderStepped > 0 in the same round.
4. [MEDIUM] ### L35 step 0 (add after d.)
       - e. **L1 bite proof, before any change** (Edit, unparented clones of the live, pre-change Shared.GuideRules with Config beside them). Run the M2 checks with L44's 11 cycle-13 rows. Expect exactly 7 fails: `treasure 29`, `treasure 30`, `treasure 32`, `treasure 33`, `treasure 34`, `treasure 35`, `treasure 38` (#36-1, #36-2, #36-4, #36-5, R1a, R1b, R1e), and no other failure. Rows 31 (#36-3), 36 (R1c), 37 (R1d) and 39 (R1f) already pass.
### L35 step 2, L1 (replace the third sub-bullet)
<<<<<<< FIND
         - On the pre-change GuideRules (the mirror), rows #36-1, #36-2, #36-4, #36-5, R1a and R1b fail; that proves the rows bite.
=======
         - Step 0e already proved that the rows bite (7 fails on the pre-change code). After the change the same run reads `0 failed`.
>>>>>>> REPLACE: L1's bite proof is wrong in two ways.
(a) The list of rows that must fail on pre-change code omits R1e. On the as-built GuideRules, R1e (inWater, returnShown, nearIsle=false) resolves to FLOW_CHEST → `worldCue(s.nearLadder)` = "World:LadderPort", not "Button:ReturnButton". So 7 rows fail on the old code, not 6. The Game Master would log a mismatch against a correct change.
(b) It runs "on the pre-change GuideRules (the mirror)" after the scripter has edited Studio. The old module then exists only as a mirror file, so running it means building a new ModuleScript from file text.
Worked by hand against GuideRules.luau:405-407 and :492-502 and the W/B snapshots at architecture 10026-10065: old code fails #36-1 (Wait), #36-2 (Wait), #36-4 (ActionButton), #36-5 (Wait), R1a (Wait), R1b (Wait) and R1e (LadderPort). It passes #36-3, R1c, R1d and R1f. The new code passes all 11.
   FIX: Move the bite check to step 0, before any change. Run the patched M2 checks (with L44's 11 rows) against unparented clones of the LIVE GuideRules, as the check block already does. Expect exactly seven failures, named by index.
5. [LOW] ### L35 step 0b
<<<<<<< FIND
       - b. `git diff --stat 720c09b -- gamemaster/src-mirror` prints nothing.
=======
       - b. `git diff --stat 720c09b -- gamemaster/src-mirror ':!gamemaster/src-mirror/.mirror-manifest.json'` prints nothing. Mirror 12b (111cfb2) changed only the manifest's `at` timestamp.
>>>>>>> REPLACE: Step 0b expects `git diff --stat 720c09b -- gamemaster/src-mirror` to print nothing. On the current HEAD it prints `gamemaster/src-mirror/.mirror-manifest.json | 2 +-`: mirror 12b (111cfb2) rewrote the manifest's `at` timestamp. The start-state check fails on a correct tree.
   FIX: Exclude the manifest, or diff against the mirror-12b commit.
6. [LOW] ### L35 step 2, script_grep
<<<<<<< FIND
         - `Chest worth` appears once in ChartService;
=======
         - `Chest worth` appears exactly twice, both in ChartService (`WORTH_FORMAT` and the renderBoard comment), and in no other script;
>>>>>>> REPLACE: Step 2's check "`Chest worth` appears once in ChartService" is wrong. The new renderBoard comment from Script Modifications ChartService CHANGE (`-- Today's chart on the board: "🏝 Treasure Isle" / "🧰 Chest worth 150 🟡", ...`) also contains "Chest worth". script_grep therefore returns 2 lines on a correct change.
   FIX: Expect two ChartService hits, and none elsewhere.
7. [LOW] ### L35 step 0a
<<<<<<< FIND
         - Expect `parts=221 prompts=<n> notEOnePerButton=0 | chest scaled=true wrapped=true size=8 text="" | glyph scaled=false size=48 constraint=false stroke=3 | dev=0 helpers=false`. Record n; the surveys counted 25.
=======
         - Expect `parts=221 prompts=24 notEOnePerButton=0 | chest scaled=true wrapped=true size=8 text="" | glyph scaled=false size=48 constraint=false stroke=3 | dev=0 helpers=false` (read-only review read, 2026-09-29: 12 prompts in Map, 12 in ServerStorage).
>>>>>>> REPLACE: L0 says "Record n; the surveys counted 25". Running L0's own loops read-only in Studio today (Map + ServerStorage) gives 24 prompts: 12 in Workspace.Map and 12 in ServerStorage, including ProjectileParts.HolePatch.RepairPrompt, all E and OnePerButton. Every other expected value in L0 matched exactly (parts=221, chest scaled=true wrapped=true size=8 text="", glyph scaled=false size=48 constraint=false stroke=3, dev=0, helpers=false).
   FIX: State 24.
8. [LOW] ### L35 step 8, #32
<<<<<<< FIND
           - if L6 and call 3 board every climb, close it as "not reproduced across 8 climbs with diagnostics and the observer armed; a refused line reopens it";
           - if a refusal shows hold events with no `triggered`, close it as a harness artifact.
=======
           - if L6 and call 3 board every climb, close it as "not reproduced across <N> climbs with diagnostics (cycle 12: 4; cycle 13: L6 2 + call 3 <k>), the observer armed; a refused line reopens it", with N counted from the reports;
           - if a refusal shows hold events with no `triggered`, close it as a harness artifact ONLY if that climb came right after an AgentControl teleport/moveTo, every client-moved climb in call 3 boarded, and the refusal's recorded server and client root distances to the ladder differ by more than 1 stud. Otherwise keep it open as LOW with the log.
>>>>>>> REPLACE: #32's close rules in step 8 have two problems.
(a) "not reproduced across 8 climbs": cycle 12 had 4, L6 has 2, and the cycle-13 call 3 is only required to climb once (M1 step 9). That makes 7, and the number would be written into the buglist as fact.
(b) "hold events with no `triggered` … close it as a harness artifact" also matches an engine-side drop of the trigger after a server/client position split. A lagging real kid could produce the same signature. It should be called an artifact only when the refusal followed a server-side AgentControl move and client-moved climbs all board.
   FIX: Count the climbs actually run, and tighten the artifact rule.
9. [LOW] ### L35 step 7a, L6
<<<<<<< FIND
           - Pass: 2 of 2 board, and each log shows `holdBegan`, `holdEnded` and `triggered` for your name.
=======
           - Pass: 2 of 2 board (AboardShipId set within 2 s), and each log shows `holdBegan` and `triggered` for your name. Record `holdEnded` and its order, but do not grade them.
>>>>>>> REPLACE: L6's pass line requires each Server log to show `holdBegan`, `holdEnded` and `triggered`. What decides a climb is `triggered` plus AboardShipId. After a completed hold the server-side PromptButtonHoldEnded may arrive before or after Triggered, or not be logged before the 2 s read, so a correct climb could be graded a miss.
   FIX: Make holdEnded informative, not a pass condition.
10. [LOW] ### L35 step 7a, L7 d
<<<<<<< FIND
           - d. #36 on the real path: Treasure Part A steps 5-7. Go ashore and pick up a chest. At the jetty head (−378.5, 7.5, −680), GuideCue reads "Button:ActionButton" and ActionButton reads "⚓ Board". Click it: `aboard=Ship_<UserId> carrying=true`.
=======
           - d. #36 non-regression on the real path (the away-from-isle cases are proven by rows 29-33): Treasure Part A steps 5-7. Go ashore and pick up a chest. Within 2 s of `carrying=true`, on land, GuideCue reads "World:IsleLanding" (the rewritten rule-6 branch). At the jetty head (−378.5, 7.5, −680), GuideCue reads "Button:ActionButton" and ActionButton reads "⚓ Board". Click it: `aboard=Ship_<UserId> carrying=true`.
>>>>>>> REPLACE: L7d is labelled "#36 on the real path", but its only pass line (GuideCue Button:ActionButton plus "⚓ Board" at the jetty head, while moored at the isle) also passes on the pre-change code: old treasurePromptServes served any BoardPrompt to a carrier. It proves the isle clause did not regress. It does not read the rewritten rule-6 branch, which is the new `FLOW_STOW and carrying and not inWater and mooredAt == Isle` → World:IsleLanding.
   FIX: Relabel it, and add the carrier-on-land read after the pickup.
11. [LOW] ### L49
<<<<<<< FIND
        - "Man cannon": the arrival landed inside an aft CannonSeat's reach. Run one more Under-way walk leg to (0, 8, 3.5) and read again.
=======
        - "Man cannon": the arrival landed inside an aft CannonSeat's reach (8.17 studs from the stand point, reach 8). Run ONE more Under-way walk leg to (0, 8, 3.5) and read again. If it still reads "Man cannon", report that read with the arrival position and go on to step 5's reads (not a failure).
>>>>>>> REPLACE: L49's "Man cannon" branch ("Run one more Under-way walk leg to (0, 8, 3.5) and read again") has no retry cap. From the template (read-only), the aft CannonSeats are 8.17 from (0, 8, 3.5) against a reach of 8, a 0.17-stud margin, and the walk accepts an arrival within 2 studs. Repeated arrivals inside the seat's reach are likely, and each retry eats the bail window: cycle 12's call 3 lost it by stalling.
   FIX: Cap the retry at one, then report and go on.
12. [LOW] ### L35 step 8, Buglist To FIXED
<<<<<<< FIND
           - #33, "engine exclusivity, documented; step 9.3 three-way read" (L9);
=======
           - #33, "engine exclusivity, documented; step 9.3 three-way read" (L9). It closes on the doc change even when L9 reports "not reached". Record which read call 3 saw, and BailPrompt.Enabled if a "Patch hole" read happened. Only a "Bail water" click whose `water` does not drop reopens it (MEDIUM, luau-scripter).
>>>>>>> REPLACE: Step 8 moves #33 to FIXED on "L9". L49 itself expects that the ship may sink before any bail read ("Cycles 9-12 never reached it"), and the closure rests on the doc change and engine exclusivity, not on a Bail click. The rule does not say how #33 closes when L9 saw no read at the stand point.
   FIX: State the close condition explicitly.
13. [LOW] ### new patch (Script Modifications, Charts ChartService)
<<<<<<< FIND
    - it sets `_boardPrompt.ObjectText = bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX` ("Chart chest · 150 🟡"), so the fixed value also shows in the prompt UI at phone size;
=======
    - it sets `_boardPrompt.ObjectText = bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX` ("Chart chest · 150 🟡"), so the fixed value also shows in the prompt UI at phone size. [Superseded in cycle 13, bug #42: both writes use `string.format(WORTH_FORMAT, bonus.Value)`, "Chest worth 150 🟡"; see Script Modifications, "Cycle 13".]
>>>>>>> REPLACE
### new patch (Charts Controls)
<<<<<<< FIND
- **E** triggers the nearest shown prompt: "<map glyph> Take map" (tap),
=======
- **E** triggers the prompt the engine shows (one E prompt at a time, Exclusivity OnePerButton; cycle 13, bug #33): "<map glyph> Take map" (tap),
>>>>>>> REPLACE: The Charts Script Modifications spec at architecture 5661-5662 still describes ChartService building the copy with `bonus.DisplayName .. VALUE_SEPARATOR .. bonus.Value .. VALUE_SUFFIX` ("Chart chest · 150 🟡"). The patch list neither updates nor supersedes it. The reviewer diffs against the Script Modifications, and step 2 greps that `VALUE_SEPARATOR` appears nowhere, so the document contradicts the cycle-13 code. Also, the Charts Controls line (~10890) still says "E triggers the nearest shown prompt", the same misstatement L45 fixes for the Fight.
   FIX: Mark both lines as superseded by cycle 13.
14. [LOW] ### L7
<<<<<<< FIND
    - the Game Master runs L-drills L0-L7 in two play sessions: seed `S` in step 4, seed `P` in step 7a. The computer-player's call 3 carries L8-L11. The Treasure and Charts Part A runs happen only if an L-drill misses;
=======
    - the Game Master runs L0-L1 in Edit (steps 0 and 2) and L2-L7 in two play sessions: seed `S` in step 4b (after the reviewer's PASS), seed `P` in step 7a. The computer-player's call 3 carries L8-L11. The Treasure and Charts Part A runs happen only if an L-drill misses;
>>>>>>> REPLACE: L7 (Notes for the Game Master) says "seed `S` in step 4". The Build Order runs session S in step 4b, after the reviewer's PASS. A Game Master following the notes could start session S before the review.
   FIX: Say 4b.

Verified:
- Studio c87ff585 in Edit mode; every Studio read was read-only (execute_luau Edit only). No play session started, no instance created, no DataStore call, no repo or git write.
- 65 of the patch list's single-line FIND strings (L1-L72 sample, every copy/constraint/renderer/Controls/Beacon/C5b/Risk/Mobile/WAITING site) occur exactly once in gamemaster/architecture.md (grep -cF = 1 each).
- L0 expectations match live Edit today: parts=221 (222 incl. Terrain), notEOnePerButton=0, ChestLabel TextScaled=true TextWrapped=true TextSize=8 Text="" AbsoluteSize 180x42.5, Glyph TextScaled=false TextSize=48 no UITextSizeConstraint GlyphStroke 3, dev=0, AgentHelpers absent. The prompt count is 24, not 25.
- TextService:GetTextSize("🧰 Chest worth 150 🟡", 18, GothamBold) = 172x18, which fits the 180-px ChestLabel (#41/#42 sizing claim holds).
- Every ProximityPrompt in Map and ServerStorage (incl. BailPrompt reach 10 and RepairPrompt reach 12) is E and Exclusivity OnePerButton. HudController only mirrors PromptShown prompts (nearestShownPrompt over _shownPrompts), so #33's 'engine picks one E prompt' explanation holds. BailPrompt carries WhenLeaking, so L49's BailPrompt.Enabled read correctly separates the two causes.
- Bail stand point (0,8,3.5): BailHatch 6.96 studs, aft CannonSeats 8.17 (reach 8), hole slots (±10.2,3,4) ~11.4 (reach 12), from the Sloop template.
- #36/R1 rows simulated by hand against GuideRules.luau:397-503 and the B/W snapshots at architecture 10026-10065. All 11 new rows pass on the proposed code, and the 28 existing rows stay unchanged (nil nearIsle reads as near). Pre-change code fails rows 29,30,32,33,34,35,38 (R1e included).
- GuideView: buildSnapshot's treasure branch is `elseif s.treasure then _treasure.update(s, ship) end`, after the root/hullRoot nil guard, so root is non-nil for the nearIsle line. The own ship is PersistentPerPlayer (streaming on), so the hull is present at HarborSpawn, 942 studs flat from IsleMoorPoint (-380,0,-630).
- HudController returnButtonWanted (distance > ReturnMinDistance 60) plus the Heartbeat hide while Carrying or under the Shipwright confirm that returnShown is true at HarborSpawn after a reset and false for a carrier. GuideView's s.moored includes MooredAt Harbor, matching BoardingService's berth-Board rule (MooredMaxDistance or landingOf Harbor), so treasurePromptServes' `s.moored or mooredAt==Isle` is right.
- ShipwrightPrompts (Counter, Plinth) carry no HudController filter attributes and have HoldDuration 0. No server script writes their Enabled. The L5 stand point (-52,5,290) is 3.81 from the Counter (reach 8). Seed S gives tDone=true, so the open is not refused. Every close path runs closePanel (CloseButton, ShipwrightOpen, AtHelm/AtCannon, CharacterRemoving, refused-open confirm).
- ShipVisuals refreshPips: #pips:GetChildren() counts PlankPips' own children (pips plus PipLayout), so a UICorner under a pip leaves the bound unchanged. Pips are Pip1..Pip3 (MaxHealth 60 / Damage 20), matching L8's expected read.
- Steering chunk L40 sign check: ShipMath.forward = (sin h, 0, -cos h) and relDeg is positive clockwise. Hull-local bow is -Z (HelmPedestal local z=27), so atan2(l.X, -l.Z) has CourseService's NextGateRelDeg sign. hull, lp and Balance are in scope at the patched line.
- TutorialService:309-312 sets TreasureStep = #TreasureSteps+1 (7), then TreasureComplete in the same tick, and delays ShipwrightReady. L52's timing anchor is correct.
- #38 is already fixed in the architecture (Part A step 1 arms the recorder; step 10 expects banked=C; step 14 uses C). #39 is already fixed (chunk furls on timeout and re-raises; MODE comment). Closing both as 'fixed cycle 12' is correct.
- Rate limits: Helm_Command 0.15 s does not fit #46's 0.4 s first-click miss, so the diagnostic-only treatment is justified.
- Kid safety and copy: 'Chest worth 150 🟡' adds no new glyph, no urgency, odds or reveal. The only UI target cued by R1 is the existing ReturnButton (Scale 0.16x0.13). No TextBox, no new button, no FOMO.
- Round budgets are plausible against cycle 12 call 3 (64 action rounds / ~95 with reads of 123, 25 min). 132 rounds / 85 min for call 3 and ~45 per Game Master session are sensible.
- The mirror's #Source basis: GuideRules mirror file is 34,114 bytes as stated. `git diff --stat 720c09b -- gamemaster/src-mirror` currently prints only the .mirror-manifest.json timestamp line.
