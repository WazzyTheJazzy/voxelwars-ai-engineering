=== REVIEW REPORT ===
Cycle: voxelwars Part A, Q1-3 stuck-bot fix, review round 1 (read-only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). list_roblox_studios was re-run and the id is unchanged.
Report path: none given. The workflow harness forbids report files, so this structured output is the report. Suggested filing: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-q1-3.md (Game Master).
Architecture: T-Interactive/games/voxelwars/architecture.md (BotNav contract at :176-179, Config.Bots rows at :540-560)
Task: review the Q1-3 fix (displacement stuck rule, jump then sidestep) as shipping LIVE code. The live half (BotNav, Config) exists only as the scratch copy in q13/prepared and is not in Studio yet. The Studio half is the BotHarness changes: C129 and the Q1-4 stop fallback.
Scope: MEDIUM. I read 7 scripts in full, 1839 lines:
- BotNav before (mirror, 356 lines) and after (prepared, 428 lines)
- Brains.BedWars 250, Brains.Common 211, Brains.Hub 253, Brains.MurderMystery 207, Bots.Bot 134
I read BotHarness through its complete diff against the mirror (hunks at 29-33, 60, 102, 876-883 and 2317-2868), plus 324-355, 455-512, 855-905 and 2860-2982. I read the prepared Config through its complete diff (1004-1008) plus the Bots block (960-1030).
I checked 16 integration points: Spleef 50-100, TNTRun 50-83, Training.walkHome 455-475, Commands.Idle 98-112, BotService tick loop 355-375 and SetCommand/CloneRig/Release, VoxelService.Get 142-145, Grid.ToCell/Center/Key, CharacterRig.FeetY, Participant.Character/Root/Humanoid, MatchService.Close (ClearArena), handlers.start :457-512, every BotNav.MoveTo/Stop/PathTo caller (grep), and every brain.Stuck reader.
Out of scope: the unchanged rest of BotHarness and of the place. Both equal the mirror at 0d2103cb, which was reviewed before.
Completeness: every in-scope script was read to its last line and the counts match.
- Studio, djb2 over Source: BotNav 11216/1596598976, Brains.BedWars 6961/1385134985, Config 73646/3294962679, Bot 3686/2916948947, Common 6281/410149201, Hub 9385/2467958210, MurderMystery 6123/277734396. All equal the mirror manifest (at 2026-11-09T22:14:12Z).
- BotHarness in Studio is 94297 bytes, djb2 3048699337, 2982 pieces by split("\n"). It is byte-equal to the scratch BotHarness.luau that I diffed.
- 127 scripts. No DevPlayLock in Workspace, ServerStorage or ReplicatedStorage.
- Prepared BotNav.luau is 14138 bytes, djb2 728484723. Prepared Config.luau is 73875 bytes, djb2 3121900471. Both match the scripter report.
- Line 1 is --!strict and the last line is the module's return in all three files.
Play session: none. get_studio_state shows Edit only. I started nothing.

FOREMAN FINDINGS: none received: gate not run yet this cycle
- I ran Selene and StyLua myself with the game's own configs (T-Interactive/pipeline/vendor binaries; T-Interactive/games/voxelwars/selene.toml std roblox; stylua.toml column 100, tabs) on the prepared BotNav and Config and on Studio's BotHarness (via its byte-equal scratch copy).
- Selene: 0 errors, 0 warnings, 0 parse errors. StyLua --check: clean on all three. The replacement code in #1 also passes both in scratch.
- Expect L0-L2 and F1 clean on this change. The Game Master's mirror-gate run is still required.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 2)

#1 [MEDIUM]: The sidestep checks only the landing cell, so it can walk a stuck bot over a hole into the void
Location: ServerScriptService.Server.Bots.BotNav (prepared, not yet in Studio):67-94 `sidestepTarget`, and ReplicatedStorage.Shared.Config (prepared):1007 `StuckSidestepStuds`. Scratch: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q13\prepared\BotNav.luau and Config.luau. (mirror after the write: ServerScriptService/Server/Bots/BotNav.luau:67, ReplicatedStorage/Shared/Config.luau:1007)
Expected: what this task requires and what the module's own comment promises: a sidestep never takes a bot over air. That covers Sky Wars and Bed Wars bridges and island edges, TNT Run and Spleef.
Actual:
- The target is `position + across * 4`, measured from wherever the root happens to be. The code checks only the cell under that point and the cells above it.
- Blocks are 3 studs (Grid.ToCell = floor(p/3)). With the root at offset o inside its cell, the point lands two cells away when o >= 2 (stepping +) or o < 1 (stepping -). That is one root position in three.
- On a diagonal way, `across` is diagonal and the point lands in a corner cell.
- The cell in between is never read. So a solid / air / solid row passes the check: a dug Spleef hole, a TNT Run trail, two 1-wide bridges one cell apart, or a notch in an island edge.
Impact: a bot that has been stuck for about 1.8 s (three verdicts: two jumps, then the sidestep) walks over the hole and falls. In Sky Wars, Bed Wars, TNT Run and Spleef that is a death or an elimination. It is rare, but the "never steps off into the void" guarantee does not hold as written.
Fix: luau-scripter, before writing either file to Studio:
- Replace sidestepTarget with the grid-aligned version below. It steps whole blocks along the axis most square to the way, checks every block it crosses, aims at the centre of the last block, and never steps when the bot is not standing on a block.
- In Config, rename StuckSidestepStuds to StuckSidestepCells = 1. BotNav is its only reader; the harness never reads it.
Current code:
```lua
--[[
	A point StuckSidestepStuds beside the bot, square to its way to `pos`, over a block with CLEAR_CELLS free cells
	above it: the side it stepped to last first, then the other. Nil when neither side is standable (a one-block
	bridge, an island edge, the hub, which has no blocks), so a bot never steps off into the void.
]]
local function sidestepTarget(bot: Bot, position: Vector3, pos: Vector3): Vector3?
	local feet = CharacterRig.FeetY(Participant.Character(bot))
	if not feet then
		return nil
	end
	local way = Vector3.new(pos.X - position.X, 0, pos.Z - position.Z)
	local across = Vector3.new(-way.Z, 0, way.X).Unit
	local side: number = bot.Brain.SidestepSide or 1
	for _ = 1, 2 do
		local to = position + across * (side * BOTS.StuckSidestepStuds)
		local ground = Grid.ToCell(Vector3.new(to.X, feet - FEET_PROBE, to.Z))
		local standable = VoxelService.Get(ground) ~= nil
		for up = 1, CLEAR_CELLS do
			standable = standable and VoxelService.Get(ground + Vector3.yAxis * up) == nil
		end
		if standable then
			bot.Brain.SidestepSide = side
			return to
		end
		side = -side
	end
	return nil
end
```
```lua
		StuckSidestepStuds = 4, -- how far a sidestep goes, square to the bot's way
```
Replacement code (complete block, paste as-is in place of the block above; StyLua and Selene clean with the game configs):
```lua
-- A block a bot can stand on: a voxel record in `cell` with CLEAR_CELLS free cells above it.
local function standable(cell: Vector3): boolean
	if VoxelService.Get(cell) == nil then
		return false
	end
	for up = 1, CLEAR_CELLS do
		if VoxelService.Get(cell + Vector3.yAxis * up) ~= nil then
			return false
		end
	end
	return true
end

--[[
	Where a stuck bot steps aside: StuckSidestepCells whole blocks along the grid axis most square to its way to `pos`,
	to the centre of the last one, when it stands on a block and every block the step crosses is standable. The side
	it stepped to last is tried first, then the other. Nil when neither side is (a one-block bridge, an island edge, a
	hole on the way, the hub, which has no blocks, or the bot is in the air), so a bot never steps over air.
]]
local function sidestepTarget(bot: Bot, position: Vector3, pos: Vector3): Vector3?
	local feet = CharacterRig.FeetY(Participant.Character(bot))
	if not feet then
		return nil
	end
	local floor = Grid.ToCell(Vector3.new(position.X, feet - FEET_PROBE, position.Z))
	if VoxelService.Get(floor) == nil then
		return nil
	end
	local across = if math.abs(pos.X - position.X) >= math.abs(pos.Z - position.Z)
		then Vector3.zAxis
		else Vector3.xAxis
	local side: number = bot.Brain.SidestepSide or 1
	for _ = 1, 2 do
		local clear = true
		for step = 1, BOTS.StuckSidestepCells do
			if not standable(floor + across * (side * step)) then
				clear = false
				break
			end
		end
		if clear then
			bot.Brain.SidestepSide = side
			return BotNav.StandPos(floor + across * (side * BOTS.StuckSidestepCells))
		end
		side = -side
	end
	return nil
end
```
```lua
		StuckSidestepCells = 1, -- whole blocks a sidestep goes, across the bot's way
```
Verification note: the C129 "wall" fixture (12 s bound) proves the step clears a one-column wall. If "wall" does not reach in time, change StuckSidestepCells to 2; that is a Config row, not a code change.

#2 [LOW]: The architecture contract still describes the velocity rule and Bots.StuckSpeed
Location: T-Interactive/games/voxelwars/architecture.md:178 and :552-554
Expected: code is reviewed against the contract, and the playtester's Test 6 (config wiring) reads this table.   Actual: the fix removes Bots.StuckSpeed and adds four rows the table does not list.
Impact: no player impact. A playtester manifest built from the table would look for a Config key that is gone.
Fix: architect (the Game Master files the amendment as before), in the same build as the BotNav write:
Current code:
```text
  - Stuck detection: moving but horizontal speed below `StuckSpeed` for `StuckSeconds` → `Humanoid.Jump = true`.
| Bots.StuckSpeed | number | 1.5 | BotNav.MoveTo | studs/s below which a moving bot counts as stuck |
```
Replacement code:
```text
  - Stuck detection (Q1-3): short of the goal (over `ArriveDistance`) and under `StuckMoveStuds` across the ground in `StuckSeconds` → `Humanoid.Jump = true`. A gap in MoveTo calls over `StuckSeconds`, or `Stop`, restarts the window. After `StuckJumps` jumps that did not free it, it sidesteps `StuckSidestepCells` blocks along the grid axis square to its way, for `StuckSidestepSeconds`, only over blocks with two free cells above them; with none, it jumps again.
| Bots.StuckMoveStuds | number | 1 | BotNav.MoveTo | flat studs a walking bot covers in StuckSeconds; a root pressed still can read 3 studs/s of velocity (Q1-3) |
| Bots.StuckJumps | number | 2 | MoveTo | jumps before a sidestep |
| Bots.StuckSidestepCells | number | 1 | MoveTo | blocks a sidestep goes, each one checked standable |
| Bots.StuckSidestepSeconds | number | 0.6 | MoveTo | how long a sidestep walks before the goal again |
```

#3 [LOW]: Brains.BedWars collect never reads brain.Stuck, so a wide obstacle that cannot be jumped still holds a bot for the whole match
Location: ServerScriptService.Server.Bots.Brains.BedWars:89-104 (mirror: ServerScriptService/Server/Bots/Brains/BedWars.luau:89)
Expected: the residual of Q1-3 has a way out.
Actual:
- Against an obstacle two blocks tall (JumpHeight 4.3, architecture.md:553) and wider than the sidestep, the bot loops: jump, jump, sidestep to the same remembered side, slide back along the face, repeat.
- MoveTo sets brain.Stuck after 4 s, but Collect never reads it.
- Only a player-built wall on the bot's own island causes this. The observed case, a one-block bed, is freed by the jump.
Impact: unlikely, and the old code behaved the same. Not blocking.
Fix: luau-scripter, at the next touch of Brains.BedWars: after a timeout, Collect goes round by a computed path.
Current code:
```lua
local function collect(bot: Bot, match: any, team: any)
	local gen = homeGenerator(match, team)
	local iron = Participant.GetAttribute(bot, "Iron")
	if typeof(iron) == "number" and iron >= TUNING.WoolIronCost * TUNING.WoolPurchases then
		setPhase(bot.Brain, "Buy")
		return
	end
	if gen then
		local root = Participant.Root(bot)
		if root and BotNav.FlatDistance(root.Position, gen.Pos) > GENERATOR_REACH then
			BotNav.MoveTo(bot, gen.Pos)
		else
			BotNav.Stop(bot)
		end
	end
end
```
Replacement code (complete function, paste as-is):
```lua
local function collect(bot: Bot, match: any, team: any)
	local gen = homeGenerator(match, team)
	local iron = Participant.GetAttribute(bot, "Iron")
	if typeof(iron) == "number" and iron >= TUNING.WoolIronCost * TUNING.WoolPurchases then
		setPhase(bot.Brain, "Buy")
		return
	end
	if gen then
		local brain = bot.Brain
		local root = Participant.Root(bot)
		if root and BotNav.FlatDistance(root.Position, gen.Pos) > GENERATOR_REACH then
			if brain.Stuck then
				-- MoveTo could not get it there in MoveTimeoutSeconds: go round by a path.
				brain.Stuck = false
				brain.CollectByPath = true
			end
			if brain.CollectByPath then
				BotNav.PathTo(bot, gen.Pos)
			else
				BotNav.MoveTo(bot, gen.Pos)
			end
		else
			brain.CollectByPath = nil
			BotNav.Stop(bot)
		end
	end
end
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74, which this change does not touch. PassService's PromptGamePassPurchaseFinished handler runs on the server and re-checks ownership. The change touches no purchase path.
- ProcessReceipt count: 1 at ServerScriptService.Server.Services.ReceiptService:74.
- PolicyService: gated at ServerScriptService.Server.Services.PolicyGate:33, untouched. The change adds no paid random or trading path.
- Free text between players: none. The only TextBox in the DataModel is a Studio plugin GUI (RobloxPluginGuiService.MaterialPicker). The change adds no UI.
- Client-supplied amount/reward/position/outcome: none. The change adds no remote. HarnessCall is a ServerStorage BindableFunction behind assertStudio.

VERIFIED CORRECT:
- Security:
  - No remote was added or changed. BotNav and the brains are server ModuleScripts under ServerScriptService.
  - BotHarness invoke() calls assertStudio before every handler.
  - t129Stuck whitelists rule (live, velocity) and fixture (pressed, spawn, wall), and reads seed, gap and lateral through tonumber.
  - The Q1-4 fallback (BotHarness:876-883) closes only MatchService.GetMatch(Players:GetPlayers()[1]), the same player handlers.start takes at :468. It does so only when no matchId was passed and the last harness match is missing or Closed. An explicit matchId keeps its old path. It cannot close a match the harness player is not in.
- Data: no DataStore, schema or receipt code in the change.
- Memory and lifecycle:
  - All new state is per-bot bot.Brain fields: StuckFrom, StuckSince, StuckJumps, MoveCalledAt, SidestepTo, SidestepUntil, SidestepSide. Bot.LoadCharacter wipes them (Brain = {}, Bot.luau:100) and they go with the bot on Release. No module-level per-bot table, no Connect in BotNav.
  - Stop clears StuckFrom and SidestepTo (prepared :183-184). A goal change clears SidestepTo and Stuck (:149-154). Arrival clears StuckFrom (:109-111). A gap in MoveTo calls over StuckSeconds restarts the window (:113-115).
  - Every bot ticks every 0.2 s from one loop (BotService:366-375), so such a gap means the brain really paused or did something else. That fixes the "resumed jumps early" case.
  - The window is deliberately not reset on a goal change. Common.Fight (:111) and the MurderMystery flee (:180) pass a new goal every tick, which is why the old SlowSince reset never let those bots jump. Measuring displacement regardless of the goal is correct.
  - Harness cleanup: t129Stuck disconnects both connections in its body and again in a pcall'd cleanup. MatchService.Close runs VoxelService.ClearArena, which removes the "wall" Wool, then the bot is released. t129Rule destroys both stand-ins of every case, error or not.
- Deliberate standing never trips the rule:
  - Hub pauses with no MoveTo (PauseMin 3), and its arrival and stuck paths call Stop (Hub:129, 149, 167, 222).
  - Fight only Faces inside 0.6 x AttackRange (Common:110-114). The MurderMystery shooter Stops every tick (:127). Spleef, BedWars and Commands Stop while standing.
  - BridgeStep Stops before placing and otherwise walks inside ArriveDistance 2 of the centre, which takes the arrived branch.
- Slow bots are not judged stuck. The slowest bot walk is BridgeWalkSpeed 8, which covers 4.8 studs per window; only under 1.67 studs/s is a bot stuck. Knockback moves the root.
- brain.Stuck is unchanged: prepared :166-172 is line-for-line the old :97-102. Its readers keep their semantics: Hub :138-223, MurderMystery :50-56, BedWars :158-160, TNTRun :66-74.
- No NaN: unstick returns before sidestepTarget whenever the flat distance is within ArriveDistance, so `way` is never zero.
- No yield and no raycast: VoxelService.Get is a table lookup (VoxelService:142-145). Even with #1, a sidestep verdict costs at most 2 x StuckSidestepCells x (1 + CLEAR_CELLS) lookups.
- Cross-system:
  - Bots.StuckSpeed's only live reader is BotNav:87. script_grep finds Config:1004, BotNav:87, and the harness's own local copy T129_LEGACY_STUCK_SPEED.
  - The prepared Config diff is exactly lines 1004-1008.
  - Every BOTS key the prepared BotNav reads exists in the prepared Config. PathAgentHeight 5 over BLOCK 3 gives CLEAR_CELLS 2.
  - SetCommand(bot, nil) hands the bot to BedWars.Tick (BotService:328-334). Commands.Idle calls Stop only once (:106-109), so it does not fight the velocity control's humanoid:MoveTo.
  - Participant.IsBot accepts the t129Rule stand-in table (IsBot = true).
- Conventions:
  - --!strict on line 1 in all three files. New tunables are Config.Bots rows. Harness constants are UPPER_SNAKE locals. task.* only.
  - StyLua and Selene are clean as listed under FOREMAN FINDINGS. All prepared BotNav hunks lie in lines 33 and 67-184; lines 185-428 are byte-identical to the mirror.
- C129 fails closed:
  - On the old BotNav, "pressed" gets no live jump (3.1 is at or above 1.5), and "resumed" jumps at about 1.4 s, before notBefore at about 1.9 s.
  - controlHeld requires the stand-in's read-back velocity to be at least 1.5, so a physics read of 0 fails the check rather than passing it.
  - The physical control must be t129Runs[1] and must not reach. Live runs must reach, and "pressed" must run at least once. Nothing passes unless the control first reproduced the stuck state.
- Not confirmed (static read; luau-scripter's proof session, after the C129 control on the old BotNav):
  - The jump frees "pressed" and "spawn" within 6 s.
  - "wall" reaches within 12 s with a one-cell sidestep.
  - The physical velocity control reproduces (scripter #2).
  - C10 on seeds 7 and 11 plus three more seeds.
  - C08, C09, C17, C128, C124, C127, C18, reset, C19.
  - C16 with H("stop", {}) closing the queue Duels (Q1-4).
  - A 60 s look at a queued Bed Wars, with no bot falling after a sidestep.
  - Fights in C08/C09 without jump spam: chasing bots now jump when pressed, which the old goal reset prevented.
  - Live hub bots jumping at props (expected; watch it in a hub look).
  - The console in play.

WAITING ON AIDEN:
- None. Nothing new. The live_publish entry the Game Master already carries still applies, because Q1-3 is open in live v53. It is a bot-behaviour bug, not an exploit.

FIX ORDER:
1. Run the C129 control on Studio's current (old) BotNav, run sheet steps 1-4. #1 does not touch it: the control uses the harness's copied rule.
2. Write Config with StuckSidestepCells (#1) first, then BotNav with #1's sidestepTarget, in one Edit session.
3. #2, the contract amendment, before the playtester.
4. The full proof list.
5. Mirror and mirror-gate, then re-review of the written Sources (bytes, djb2).
6. #3 at the next touch of Brains.BedWars (not blocking).

VERDICT: NEEDS FIXES
