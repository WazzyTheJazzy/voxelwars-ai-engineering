=== REVIEW REPORT ===
Cycle: voxelwars Part A, Q1-3 stuck-bot fix, review round 2 (read-only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id has not changed.
Report path: none was given. The harness forbids report files, so this structured output is the report.
Architecture: T-Interactive/games/voxelwars/architecture.md (lines 170-182, 232-242 and 545-556 read)
Task: review the Q1-3 fix as LIVE code (Polish off). It covers BotNav's displacement stuck rule with jump-then-sidestep, the Config.Bots rows, the BedWars collect fallback on Brain.Stuck, and in BotHarness the C129 check and the Q1-4 stop fallback.
Scope: MEDIUM. The change rewrites a shared function that every brain uses. I read BotNav in full (449 lines) and Brains.BedWars in full (262). From Config I read lines 938-1030 (93 lines); segment hashes prove every other line equals the mirror at 0d2103cb. From BotHarness I read the changed hunks and the tail (29-33, 60, 96-103, 850-930, 2320-2982, about 780 lines); segment hashes prove the rest equals the mirror. 22 integration points checked. Out of scope: the unchanged BotHarness body and the other 123 scripts (byte-equal to 0d2103cb, reviewed in earlier rounds).
Completeness: every in-scope script was read to its last line, and the counts match. Studio holds BotNav 14666 bytes / djb2 2205971747 / 449 lines, Config 73946 / 2124031413 / 2368, BedWars 7260 / 3769280151 / 262 and BotHarness 94297 / 3048699337 / 2982, with 127 scripts. All four start with --!strict and all match the scripter's numbers.
- The before state is confirmed: the mirror files hash to 11216/1596598976, 73646/3294962679, 6961/1385134985 and 75080/3496638353.
- The line-hash diff against 0d2103cb leaves only these lines changed:
  - BotNav: 33, 67-159, 172, 176-186, 203-204.
  - BedWars: 97-111.
  - Config: 1004-1008.
  - BotHarness: 29-33, 60, 102, 869-889, 2323-2874.
Play session: none. get_studio_state shows Edit only. No DevPlayLock is set on Workspace, ServerStorage or ReplicatedStorage.

FOREMAN FINDINGS: none received: gate not run yet this cycle
- My own pre-check, on local copies byte-equal to Studio (scratchpad q13fix1/gatecheck/*.luau and q13/prepared/BotHarness.luau):
  - Selene with the game's selene.toml: 0 errors, 0 warnings, 0 parse errors.
  - StyLua --check with the game's stylua.toml: exit 0.
- No changed file contains any of these patterns: rbxassetid, loadstring, Permission = false, DataStore writes, OnServerEvent/OnServerInvoke/FireServer, ProcessReceipt, PurchaseFinished, productId, or wait(/spawn(/delay(.
- The schema module (StatsService) is untouched, so I expect no R, E, C, S, L or F finding.
- The Game Master still runs mirror + mirror-gate, and that result decides.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 2)

#1 [LOW]: The architecture contract still describes the velocity stuck rule and Config row Bots.StuckSpeed (carried from round 1, finding 2; the scripter may not write architecture.md)
Location: T-Interactive/games/voxelwars/architecture.md:178, :238, :552
Expected: the contract matches the shipped code. That code is ServerScriptService.Server.Bots.BotNav:116-157 (unstick, sidestepTarget), Config:1004-1008 and Brains.BedWars:99-113.   Actual: line 178 still says "moving but horizontal speed below `StuckSpeed`", and line 552 lists Bots.StuckSpeed, which no longer exists. The table has none of StuckMoveStuds, StuckJumps, StuckSidestepCells or StuckSidestepSeconds, and Collect (238) does not mention the PathTo fallback.
Impact: no player impact. A playtester manifest built from this table (Test 6, config wiring) would look for Bots.StuckSpeed and fail.
Fix: architect, through the Game Master (as with the Q1 amendment). Replace the lines below verbatim before the playtester's Test 6.
Current text:
```
  - Stuck detection: moving but horizontal speed below `StuckSpeed` for `StuckSeconds` → `Humanoid.Jump = true`.
| Bots.StuckSpeed | number | 1.5 | BotNav.MoveTo | studs/s below which a moving bot counts as stuck |
```
Replacement text:
```
  - Stuck detection (Q1-3): short of the goal (over `ArriveDistance`) and under `StuckMoveStuds` across the ground in `StuckSeconds` → `Humanoid.Jump = true`. A gap in MoveTo calls over `StuckSeconds`, or `Stop`, restarts the window. After `StuckJumps` jumps that did not free it, it sidesteps `StuckSidestepCells` blocks along the grid axis square to its way, for `StuckSidestepSeconds`, only over blocks with ceil(`PathAgentHeight` / BLOCK) free cells above them; with none, it jumps again.
| Bots.StuckMoveStuds | number | 1 | BotNav.MoveTo | flat studs a walking bot covers in StuckSeconds; a root pressed still can read 3 studs/s of velocity (Q1-3) |
| Bots.StuckJumps | number | 2 | MoveTo | jumps in a row before a sidestep |
| Bots.StuckSidestepCells | number | 1 | MoveTo | blocks a sidestep goes, each one checked standable |
| Bots.StuckSidestepSeconds | number | 0.6 | MoveTo | how long a sidestep walks before the goal again |
```
Then append to line 238 (Collect): ` When MoveTo flags Brain.Stuck (MoveTimeoutSeconds), it walks the rest by BotNav.PathTo (Brain.CollectByPath) until within GeneratorPickupRadius * 0.5.`

#2 [LOW]: The Q1-4 stop fallback picks "the player" by player order
Location: ServerStorage.VoxelTest.BotHarness:876-883   (mirror: ServerStorage/VoxelTest/BotHarness.luau, new hunk after :868)
Expected: with no matchId, the fallback can only close the one test player's own match.   Actual: it takes Players:GetPlayers()[1]. With two or more players in a Studio test server, that can be someone other than the tester, and MatchService.Close ends that whole match.
Impact: Studio-only (invoke asserts IsStudio, BotHarness:111-113 and :2938), so there is no live impact. C01's contract is one player, so a normal run is not affected.
Fix: luau-scripter. Apply the fallback only when the server holds exactly one player (paste the block below).
Current code:
```lua
	if not id and (not match or match.State == "Closed") then
		-- No open harness match (C16's queue Duels in walkthrough step 14): the player's own match.
		local player = Players:GetPlayers()[1]
		local own = if player then MatchService.GetMatch(player) else nil
		if own then
			match = own
		end
	end
```
Replacement code (complete block, paste as-is):
```lua
	if not id and (not match or match.State == "Closed") then
		-- No open harness match (C16's queue Duels, walkthrough step 14): the player's own match,
		-- only with exactly one player in the server (C01), so player order never picks another's.
		local players = Players:GetPlayers()
		local own = if #players == 1 then MatchService.GetMatch(players[1]) else nil
		if own then
			match = own
		end
	end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt, at ServerScriptService.Server.Services.ReceiptService:74 (ReceiptService.Process). PurchaseFinished appears only on the server: PassService:225/:294 re-checks ownership, and ReceiptService:12 is a comment. No client handler grants anything. This change touches none of it.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: PolicyGate at ServerScriptService.Server.Services.PolicyGate:33 is untouched. No paid random items or paid trading are in this change set.
- Free text between players: none. The only TextBox in the tree is RobloxPluginGuiService's MaterialPicker (Studio plugin UI, not the game).
- Client-supplied amount/reward/position/outcome: none. No remote or handler was added or changed. Bot movement is server-side and the client sends nothing to it.

VERIFIED CORRECT:
- Security:
  - No remote, handler, DataStore or purchase code changed.
  - The new HarnessCall commands are reachable only through invoke, which asserts IsStudio (BotHarness:2938, :2955).
  - Their inputs are checked:
    - rule must be "live" or "velocity" (2500-2503).
    - fixture must be a T129_BOUNDS key (2504-2508).
    - seed, gap and lateral go through tonumber with defaults (2509-2511).
- Data:
  - No DataStore code was touched.
  - The Config change is tuning rows only, not saved data.
  - The schema module (StatsService) is unchanged.
- Memory and lifecycle:
  - Every new per-bot field lives in bot.Brain, and Bot.LoadCharacter resets bot.Brain on every life (Bot:100). The fields are StuckFrom, StuckSince, StuckJumps, MoveCalledAt, SidestepTo, SidestepUntil, SidestepSide and CollectByPath.
  - No module-level table was added to BotNav or BedWars.
  - Stop clears StuckFrom and SidestepTo (BotNav:203-204). A goal change clears SidestepTo and Stuck (172-173).
  - t129Stuck disconnects its StateChanged and Heartbeat connections on both the normal and the error path (2638-2640, 2660-2662). It also closes its match, which clears the Wool wall with the arena, and releases its bot (2663-2664).
  - t129Rule destroys every stand-in rig, even after an error (2772-2776).
- Stuck rule, judged as LIVE code:
  - It cannot fire on a walking bot. At WalkSpeed 14 a bot covers 2.8 studs per 0.2 s tick, and at BridgeWalkSpeed 8 it covers 1.6, both over StuckMoveStuds 1, so the window resets (137-140).
  - Arriving within ArriveDistance clears the window (129-132).
  - A pause longer than StuckSeconds, or a Stop, restarts the window (133-136, 203). So no bot jumps the moment it resumes after any of these:
    - the Hub pause (Hub:114-116);
    - the Idle command (Commands:106-108);
    - the shooter and murderer Stops (MurderMystery:102, :127);
    - the Spleef Stops;
    - the Stop between BridgeStep placements (BotNav:308).
  - Common.Fight only calls Face within AttackRange*0.6 (Common:110-114), so a short-range melee stand never runs the rule.
  - Bot WalkSpeed comes only from SetSpeed (14 or 8) and CharacterService/LoadoutService (clamped at 13 or more). StanceService is players-only (StanceService:5-6).
  - Knockback moves the root more than 1 stud, which resets the window.
- Sidestep cannot cross air:
  - It runs only when the cell under the root is a voxel (92).
  - Every block stepped onto must be standable: a voxel record with CLEAR_CELLS = ceil(5/3) = 2 free cells above it (33, 68-78).
  - The walk from the root to StandPos(floor + across*k) keeps the along-way cell index, so it crosses only the floor cell and cells that were checked.
  - In each of these cases sidestepTarget returns nil and the bot only jumps:
    - a one-block bridge or an island edge;
    - a Spleef hole rim (the floor cell is air);
    - the hub (no voxel records);
    - TNT Run's barrier ring and the Duels Barrier walls (a voxel record above the cell, so it is not standable);
    - a bot in the air.
- Cost:
  - No yield and no raycast. FeetY reads the root and humanoid (CharacterRig:159-174).
  - VoxelService.Get(Vector3|string) is a lookup (VoxelService:142), called at most a few times per stuck window.
  - Each MoveTo adds only constant Vector3 math.
- Brain.Stuck:
  - The timeout block (BotNav:186-192) is identical to 0d2103cb.
  - These readers are unchanged: TNTRun:66/74, MurderMystery:50/56, Hub:138-223 and BedWars bridge :169.
  - BedWars collect now reads Brain.Stuck (100-104), switches to PathTo and clears CollectByPath within GENERATOR_REACH 2.25 (110-112). PathTo falls back to MoveTo when it has no path (BotNav:423-425), so the fallback can never leave the bot standing.
- Cross-system:
  - Every Config.Bots key the new code reads exists (Config:1004-1012).
  - script_grep finds no game-code reader of StuckSpeed or SlowSince; only the harness's copied legacy rule mentions them.
  - StuckSidestep* is read only by BotNav.
  - All 21 BotNav.MoveTo call sites were checked against the rule:
    - Training:468;
    - Commands:128/154/217/247;
    - Common:111;
    - BedWars:108/132/191;
    - SkyWars:71;
    - TNTRun:79;
    - Spleef:81/94;
    - MurderMystery:180;
    - Hub:194/228;
    - BotNav:268/300/305/329/422/424.
  - BotService.SetCommand(nil) hands the bot to its brain (BotService:263-267). CloneRig anchors the root and turns off collision (387-408).
  - MatchService.Close is a no-op on a Closed match (MatchService:843-846).
- C129 can genuinely fail:
  - t129Rule runs the live rule and a faithful copy of the old rule (t129LegacyStep 2437-2462, checked against old BotNav MoveTo) side by side on the same stand-ins.
  - controlHeld needs the copy NOT to jump on "pressed" with a read-back velocity of 1.5 or more (2758-2762), and every live case to meet its expectation and window (2749-2757).
  - Old code fails "pressed" (no jump) and "resumed" (a jump at about 1.4 s, before notBefore 1.9).
  - The new code jumps on "pressed" at about 0.6 s (within 1.0), on "resumed" at about 2.0 and on "stopped" at about 1.0.
- Conventions:
  - --!strict is line 1 of all four scripts, and they use task.* only.
  - The new tunables are Config.Bots rows. CLEAR_CELLS is derived from PathAgentHeight and BLOCK. Harness constants are UPPER_SNAKE.
  - Selene and StyLua are clean.
- Not confirmed (static read only; I started no play session):
  - The physical outcomes are unproven:
    - C129's t129Stuck runs;
    - C10 seed 7 and seed 11 plus more seeds;
    - C124 (Session B);
    - C128 default and race;
    - the C01-C19 regression with stop {};
    - a 60 s look at a queued Bed Wars;
    - a clean console in play.
    The run sheet is in the scripter's fix-round-1 ISSUES #1, owned by luau-scripter or roblox-playtester when no game is running.
  - The physical velocity control on "pressed" may not reproduce the stuck bot (scripter's LOW #2). C129 then fails closed and never passes falsely.
  - handlers.reset does not clear t129Runs. The velocity control must be the first t129Stuck call of a play session, or C129 fails closed until the next session.
  - One benign case: a Brain.Stuck left over from Buy or Bridge can make the next Collect start on PathTo. That costs one path compute and changes no outcome.

WAITING ON AIDEN:
- live_publish: carried over, no new entry. This LIVE bot code has passed static review only. The next publish should wait for the play proof listed under Not confirmed.

FIX ORDER: n/a. The two LOWs are independent. The Game Master should file #1 before the playtester's Test 6, and #2 can wait for the scripter's next touch of BotHarness.

VERDICT: PASS
