=== REVIEW REPORT ===
Cycle: voxelwars polish round, slice 5 phase three (hub v3: the town), step 4 review, recheck after fixes
Studio: d70fd7fd-0520-4449-a02c-06da21e004b7 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-town-recheck.md
Architecture: T-Interactive/games/voxelwars/architecture-town.md (section 7 C121 row and walkthrough step 11 updated by the Game Master in 60b3e2b2)
Task: re-review the scripter's fixes #1-#6 from luau-reviewer-town.md (#7 skipped by decision) against my replacement code and the real Source, and look for anything the fixes broke
Scope: FOCUSED. I read the 4 fixed scripts' fix hunks in full: HubDress, WorldHarness, ModeStatues and MetaHarness, 191 lines added and 88 removed against 50bb8a54. I also read the rewritten functions whole in the mirror:
- HubDress: 341-380, 459-573, 617-667, 728-782.
- WorldHarness: 123-167, 312-348, 1215-1300, 1628-1652.
- ModeStatues: 474-507.
- MetaHarness: 176-190.
7 integration points checked:
- Main:144's pcall against runTown's new pcall;
- CHECKS.C121, which reads the run row;
- BotHarness handlers.check, which runs no prerequisite;
- callers of the removed HubDress.Expected/Placement (none);
- ModeStatues labelReach and statues;
- MetaHarness C43, which uses the shadow constants;
- the architecture's new step 11.
Out of scope: code no fix touched; the first review covered it.
Completeness: every fix hunk read to its end in the committed mirror (60b3e2b2). That mirror was dumped from Studio at 2026-11-06T17:05:33Z and write-mirror hash-checked it. Manifest djb2 values equal the scripter's Studio readback: HubDress 2658494950, WorldHarness 925948940, ModeStatues 3875585979, MetaHarness 204237150. GAP: a play session I did not start ran for my whole recheck. Edit was not available, and script_read reaches only the Client datamodel. I confirmed ModeStatues 488-507 in Studio, identical to the mirror. I did not re-read HubDress, WorldHarness or MetaHarness in Studio myself. To close the gap once Studio is back in Edit, the first review's djb2 chunk should print the four hashes above.
Play session: running per get_studio_state (Client and Server, Client focused), not started by me. I made no successful execute_luau call this recheck; one Edit attempt was refused because of play mode, and nothing changed.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED (121 scripts, 0 findings in every gate, 2026-11-06T17:05:33Z)

PREVIOUS ISSUES RECHECKED:
- #1 [MEDIUM] HubDress all-or-nothing checks: FIXED, matching my replacement.
  - attributeProbe/attributeProblem is at 352-365, right after droppedUnder (341-350).
  - stepOf tries every attribute on the probe (441-450).
  - checkTown checks:
    - AppliedAttribute (473-479);
    - non-string Drop and template paths (481-489, 498-499);
    - an Archivable and dropped template (502-511);
    - a zone listed twice (529-538);
    - a dropped Layout zone (542-546).
  - runTown runs checkTown under pcall and resolves Source by type (622-633).
  - The only differences are StyLua wraps and the remember() line removed under #5.
  - The apply order is unchanged (Drops 636, Moves 639, Adds 641-646, zones 647-656, attribute 658), and every check finishes before the first Destroy.
  - Slice 5 parity holds: Run → skipped → dressFromDress (670-726) is unchanged.
  - Scripter's controls each caught the planted error with the map unchanged (2130 → 2130 descendants): Attributes {["Bad Name"]=1}, "Plaza" listed twice, and a Drop of "Plaza".
- #2 [MEDIUM] C121 live run: FIXED, matching my replacement.
  - Header lines 25-26; TOWN_LIVE_SECONDS 240 with the new TOWN_LIVE_MIN_SECONDS 120; TOWN_LIVE_AT {17, 25} (126-131).
  - The placement is required (1223-1233); door crossings and entries are counted by transitions; the early break comes only after 120 s; crossers are required and entries reported.
  - The removed roomTrips field had no reader.
  - Scripter's two runs: placed {17, 25}, doorCrossers 2, 120 s, stuck 0, C121 PASS on fresh evidence.
  - The architecture's section 7 C121 row and step 11 now say 17/25 and pass no `at`.
- #3 [LOW] ModeStatues late attribute: FIXED (491-503); confirmed in Studio's Client datamodel.
- #4 [LOW] Layout.ShadowLights dead row: FIXED. C43 town PASS. My replacement left a nil-index gap, now LOW #2 below.
- #5 [LOW] HubDress.Expected dead API: FIXED. No Placement, `expected`, remember or Expected is left, and a repo grep finds 0 references. pathOf is still used (checkTown:553), and the header reads "LayoutApplied(), CheckLayout(...)".
- #6 [LOW] chest-on-plinth check: FIXED (WorldHarness 158-167, 315-348); find (:185) is defined before contractFails. C115 town PASS with the check.
- #7 [LOW] portal probe stand: not applied, by decision. It stays LOW #4 below.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: C121's evidence line prints the run's cap, not its length, and leaves out the town's door evidence (the scripter's new LOW)
Location: ServerStorage.VoxelTest.WorldHarness:1630-1650 (CHECKS.C121)   (mirror: T-Interactive/games/voxelwars/src-mirror/ServerStorage/VoxelTest/WorldHarness.luau:1640)
Expected: the time the run took, plus the placements, door crossers and room entries the Game Master's rule reports.   Actual: "2 bots for 240 s" while row.ranSeconds is 120; doorCrossers and roomEntries appear only in the raw C121Bots row.
Fix: luau-scripter — replace the block.
Current code:
```lua
	local bots = evidence.C121Bots
	if bots and bots.done and bots.counts then
		table.insert(
			notes,
			string.format(
				"%d bots for %d s: %d walks started; %d studs walked; stuck %d (%d on nothing the map holds); resyncs %d; nowhere %d; %d left",
				bots.bots,
				bots.seconds,
```
Replacement code:
```lua
	local bots = evidence.C121Bots
	if bots and bots.done and bots.counts then
		if bots.doorCrossers ~= nil then
			table.insert(
				notes,
				string.format(
					"placed %d; %d crossed a door; %d room entries (reported, not required)",
					#(bots.placed or {}),
					bots.doorCrossers,
					bots.roomEntries or 0
				)
			)
		end
		table.insert(
			notes,
			string.format(
				"%d bots for %d s: %d walks started; %d studs walked; stuck %d (%d on nothing the map holds); resyncs %d; nowhere %d; %d left",
				bots.bots,
				bots.ranSeconds or bots.seconds, -- the town's run can end before its cap; slice 5's runs all of it
```

#2 [LOW]: MetaHarness indexes a nil ShadowLights row if the row is ever removed (a gap in my own #4 replacement)
Location: ServerStorage.VoxelTest.MetaHarness:181-186   (mirror: .../ServerStorage/VoxelTest/MetaHarness.luau:181)
Expected: the "" / 0 fallback covers a missing row.   Actual: with Layout present but ShadowLights absent, TOWN_SHADOW_ROW is nil, and `.Prefix` throws when the module loads. Main:184-189 catches it as "meta harness failed to start", so every Meta check is lost. The row exists today, so this cannot happen now.
Fix: luau-scripter — change `then TOWN_WORLD.Layout.ShadowLights` to `then (TOWN_WORLD.Layout.ShadowLights or {})`.

#3 [LOW]: Walkthrough step 11 never produces C121Server, so C121 cannot pass from the walkthrough alone
Location: T-Interactive/games/voxelwars/architecture-town.md, PLAY-TEST WALKTHROUGH step 11; ServerStorage.VoxelTest.BotHarness:1295-1312 (handlers.check runs the check function only)
Expected: the walkthrough's "C121 PASS in ChecksPassed".   Actual: step 11 runs H("wHubBots") then H("check", {id = "C121"}). CHECKS.C121 (WorldHarness:1565) also needs C121Server, which only H("wHubWalks") writes (WorldHarness:883-886), and no step calls it. In a fresh session, C121 fails "no C121Server". The phase 2 and fix runs passed only because the scripter ran wHubWalks by hand. The old step 11 had the same gap.
Fix: Game Master (architecture text) — in step 11, run `H("wHubWalks")` (about 80 s; it yields) before `H("check", {id = "C121"})`, for example right after `H("wHubBots")` while the live run goes on.

#4 [LOW]: TrainingProbe's portal stand sits on the Dais_StepB/StepA edge (carried from the first review's #7; accepted)
Location: StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe:713   (mirror: .../Controllers/TrainingProbe.luau:713)
Expected: flat floor.   Actual: (0, -60) is the step junction, 6 studs inside a 10-stud prompt.
Fix: luau-scripter, only if TrainingProbe's portal step fails when frames return. Use the one-liner from the first review (PORTAL_TOWN_STAND = 9 for ArenaPortal in the town).

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. This round touched no purchase code.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:74 (unchanged since the first review's grep).
- PolicyService: gated at ServerScriptService.Server.Services.PolicyGate:31-52, fails closed; unchanged. The town adds no paid random item or trading.
- Free text between players: none. No TextBox in the place, and the fix round adds no text path.
- Client-supplied amount/reward/position/outcome: none. The fix diff of all four scripts adds no remote, handler, FireServer or Net.Get. attributeProbe is an unparented server-local Configuration, never in the DataModel.

VERIFIED CORRECT:
- Security: no remote or handler added or changed; TownLayout's one writer is still HubDress (runTown:658); every changed file is a Studio harness or a Polish-only controller.
- Data: no DataStore, profile or schema change (StatsService SCHEMA_VERSION 3).
- Atomicity: runTown can no longer throw from any Layout row error class the first review named:
  - bad attribute names or values, a bad AppliedAttribute, an un-Archivable or dropped template, a dropped or twice-listed zone, non-string paths;
  - and if checkTown itself throws, the pcall returns a skip reason, so the slice 5 dressing still runs (Run:736-751).
  - Main:144's pcall is now left for engine surprises only, which makes its comment true again.
- Memory and lifecycle:
  - ModeStatues adds one map-attribute connection in Init, behind `initialized`, so it never stacks.
  - The C121 trips table is local to the run's task.
  - No state is added to HubDress, and two module tables were removed.
- Cross-system:
  - CHECKS.C121 still reads every field it used (bots, counts, walked, stuckNotMap, left).
  - MetaHarness C43 uses TOWN_SHADOW_PREFIX/PER_BUILDING exactly as before, now from Layout.ShadowLights.
  - ModeStatues' handler uses labelReach (defined above Init) and the statues table.
  - The plinth paths match MapTown (Plinth_Wood/Plinth_Gem under CrateStage.Building.Interior, tops 205.000).
- Conventions: --!strict on line 1 and a return as the last line in all four (manifest lines 783/1835/551/4144 with the trailing newline); the new values are named constants or Config reads; StyLua and Selene are clean per the gate.
- Not confirmed:
  - Studio identity of the three server-side scripts (see Completeness GAP).
  - ModeStatues' late re-read: needs a client connected during HubDress.Run, which does not occur normally.
  - C121's 0 stuck can still trip if the bots meet head-on in an aisle; stuckNotMap would name it.
  - The frame checks the scripter lists as PENDING FRAMES (InteriorFade in practice, C122/C122Client, C80 walk, C82, C117Client, C118Client, C120 client marks, TrainingProbe's run) need a rendering play view.
  - The facade-camera observation from the first review stays a Gate L item.

WAITING ON AIDEN:
- None

FIX ORDER: #3 first: it is the Game Master's text, and it decides whether the computer-player's C121 can pass. Then #1 and #2 when the scripter next touches WorldHarness or MetaHarness; #4 only if it fails.

VERDICT: PASS
