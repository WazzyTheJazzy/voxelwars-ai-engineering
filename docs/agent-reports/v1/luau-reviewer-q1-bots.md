<!-- Filed by the Game Master from workflow wf_e400ad93-3dd (2026-11-09). Findings were LOW only, so no skeptic pass ran. -->

=== REVIEW REPORT ===
Cycle: voxelwars Part A (bots fix Q1), review round 1 (read-only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I re-ran list_roblox_studios and the id is unchanged.
Report path: none was given in the prompt. I wrote no file, because this run's harness forbids report files. This structured output is the report.
Architecture: inline (the approved plan, Part A, in the task text), checked against T-Interactive/games/voxelwars/architecture.md (the bots and queue contract, lines 140-160, 440-456, 515-525, 585-590, 685-690)
Task: Q1. Queued matches launched with no bots. The fix adds BotService.LaunchFill, makes QueueService.launch ask it for seats, sets Config.Bots.FillInStudio to true and FillAfterSeconds to 8, adds C17 LAUNCH_CASES and adds C128. This is round 1, a code review of a PARTIAL scripter run: the post-fix play proof is still NOT RUN.
Scope: FOCUSED.
- Read in full in Studio: 2 scripts, QueueService (276 lines) and BotService (568 lines).
- Read in ranges in Studio:
  - Config: header 1-80 and the Bots table plus MinPlayersFor at 930-1045, of 2364 lines.
  - BotHarness: 1-330, 700-900, 1255-1320 and 2100-2375 (the tail).
  - GearHarness: 30-34 and 1188-1216.
- Full diffs of the four after-state copies against the mirror at 738120b4. The scratchpad copies (scratchpad\q1\*.luau) match Studio exactly in bytes and djb2, so every changed hunk is covered.
- 12 integration points checked:
  - MatchService Start, Close and LeaveMatch
  - BotService Acquire, Release and tickBot
  - BotHarness C16, C19, setFill, reset and invoke
  - GearHarness t125Match
  - TrainingProbe runHub and runFailedEntry
  - TrainingHarness t74After
  - WorldHarness wQueueWatch and wStatueServer
  - the MetaUI "Bots fill in" copy
- Out of scope:
  - The rest of Config and BotHarness. They are unchanged, and their hashes prove they equal the mirror apart from the diff hunks.
  - The other 121 scripts. The Game Master verified them equal to the mirror at 738120b4.
  - PolicyGate, ReceiptService and PassService. This change does not touch them.
Completeness:
- QueueService and BotService were read to their last line (`return QueueService` at 276, `return BotService` at 568). Studio's split count is one higher (277 and 569) because of the trailing newline.
- Config and BotHarness were read as FOCUSED ranges plus a complete diff. The BotHarness tail, `return BotHarness` at line 2375, was seen.
- Studio read-back:

| Script | Bytes | djb2 | Lines |
|---|---|---|---|
| BotService | 17896 | 4127709360 | 568 |
| QueueService | 7830 | 3123707923 | 276 |
| Config | 73646 | 3294962679 | 2364 |
| BotHarness | 73201 | 2269092426 | 2375 |
| GearHarness | 50796 | 3588414466 | unchanged |
| TrainingProbe | 93630 | 2282731930 | unchanged |

  All four changed scripts match the scripter report. GearHarness and TrainingProbe are unchanged. TrainingProbe lives at StarterPlayer.StarterPlayerScripts.Controllers.TrainingProbe, not under VoxelTest.
- All six have `--!strict` on line 1.
Play session: none. get_studio_state shows Edit only, and I started no session. No DevPlayLock exists on Workspace, ServerStorage or ReplicatedStorage (attribute and child both nil). I made no writes. Every execute_luau chunk was a read.

FOREMAN FINDINGS: none received: gate not run yet this cycle.
- No gate pattern is expected to match this change:
  - no remote handler was added (R1-R3 key on OnServerEvent/OnServerInvoke, remote-audit.mjs:13-20)
  - no DataStore call, loadstring, permission flag, or product, pass or asset id was added (E1-E5, C1-C3)
  - the schema module StatsService is untouched (S0-S3)
- I ran the vendored tools with games/voxelwars/stylua.toml and selene.toml on the four hash-identical after copies. `stylua --check` is clean on all four. Selene reports 0 errors, 0 warnings and 0 parse errors (L1, L2 and F1 clean).
- The Game Master still runs the mirror and mirror-gate, and sends any finding back.

ISSUES: 4 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 4)

#1 [LOW]: t128Queue does not clean up when its wait times out or the run throws
Location: game.ServerStorage.VoxelTest.BotHarness:2166-2216 (mirror at 738120b4: not yet present)
Expected: every C128 run leaves nothing behind: no match running, overrides restored, hub override cleared. This is the run rule "Leave nothing temporary".
Actual:
- Only the success path closes the match. If waitFor(T128_LAUNCH_WAIT) ends before MatchStarted (an arena build longer than StartWaitSeconds 15), the queue launch has already taken the player out of the queue. The later match then runs with the player and 3 bots. QueueService.Leave(p) does nothing, and the arena is never added to harnessArenas, so C19 cannot see it.
- If any line between SetOverrides(case.overrides) and SetOverrides(saved) throws, invoke's pcall (BotHarness:2337) returns the error, but the case overrides stay set. For the race case that is fillEnabled = true, fillAfter = 15.
Impact: Studio test hygiene only, and unlikely: the control runs launched at 10.24 s and 10.32 s. A stray Bed Wars match or a leftover fillAfter = 15 would skew the checks that run after it, up to H("reset").
Fix: luau-scripter. At its next touch of BotHarness (optional before the post-fix C128 run), replace the block below. The run goes inside a pcall, and a launch that missed the wait is closed too.
Current code:
```lua
	-- This run's own snapshot values: no check reads earlier Bed Wars ones (C16 reads Duels).
	lobbySeen[T128_MODE] = nil
	local from = #startedMatches
	local joinedAt = os.clock()
	QueueService.Join(p, T128_MODE)
	row.queued = QueueService.GetQueue(p)
	local match: any = nil
	waitFor(T128_LAUNCH_WAIT, function()
		for i = from + 1, #startedMatches do
			local m = startedMatches[i]
			if m.Mode.Id == T128_MODE and table.find(m.Players, p) ~= nil then
				match = m
				return true
			end
		end
		return false
	end)
	row.launchedAfter = round(os.clock() - joinedAt)
	row.found = match ~= nil
	local queueBotsMax = 0
	for n in lobbySeen[T128_MODE] or {} do
		queueBotsMax = math.max(queueBotsMax, n)
	end
	row.queueBotsMax = queueBotsMax
	if match then
		row.matchId = match.Id
		row.source = match.Source
		row.botCount = match.BotCount
		row.realCount = match.StartRealCount
		row.inMatch = MatchService.GetMatch(p) == match
		table.insert(harnessArenas, match.Arena.Folder)
		local bots: { Bot } = {}
		for _, member in match.Players do
			if Participant.IsBot(member) then
				table.insert(bots, member)
			end
		end
		MatchService.Close(match)
		for _, bot in bots do
			BotService.Release(bot)
		end
	end
	QueueService.Leave(p)
	row.backInHub = t128InHub(p)
	BotService.SetOverrides(saved)
	if hubBots then
		BotService.SetHubBotsOverride(nil)
	end
	row.activeAfter = BotService.ActiveCount()
	t128Runs[case.name .. (if hubBots then "+hub" .. hubBots else "")] = row
	return { ok = true, row = row }
```
Replacement code (paste as-is):
```lua
	-- The run is protected: whatever it throws, the queue, the match, the overrides and the hub bots are put back.
	local ran, err = pcall(function()
		-- This run's own snapshot values: no check reads earlier Bed Wars ones (C16 reads Duels).
		lobbySeen[T128_MODE] = nil
		local from = #startedMatches
		local joinedAt = os.clock()
		QueueService.Join(p, T128_MODE)
		row.queued = QueueService.GetQueue(p)
		local match: any = nil
		waitFor(T128_LAUNCH_WAIT, function()
			for i = from + 1, #startedMatches do
				local m = startedMatches[i]
				if m.Mode.Id == T128_MODE and table.find(m.Players, p) ~= nil then
					match = m
					return true
				end
			end
			return false
		end)
		row.launchedAfter = round(os.clock() - joinedAt)
		row.found = match ~= nil
		local queueBotsMax = 0
		for n in lobbySeen[T128_MODE] or {} do
			queueBotsMax = math.max(queueBotsMax, n)
		end
		row.queueBotsMax = queueBotsMax
		if match then
			row.matchId = match.Id
			row.source = match.Source
			row.botCount = match.BotCount
			row.realCount = match.StartRealCount
			row.inMatch = MatchService.GetMatch(p) == match
		end
		-- A launch that missed the wait (still loading) already holds the player: close it too.
		local stray: any = if match then nil else MatchService.GetMatch(p)
		local toClose: any = match or (if stray and stray.Mode.Id == T128_MODE then stray else nil)
		row.strayClosed = match == nil and toClose ~= nil
		if toClose then
			table.insert(harnessArenas, toClose.Arena.Folder)
			local bots: { Bot } = {}
			for _, member in toClose.Players do
				if Participant.IsBot(member) then
					table.insert(bots, member)
				end
			end
			MatchService.Close(toClose)
			for _, bot in bots do
				BotService.Release(bot)
			end
		end
	end)
	if not ran then
		row.error = tostring(err)
	end
	QueueService.Leave(p)
	row.backInHub = t128InHub(p)
	BotService.SetOverrides(saved)
	if hubBots then
		BotService.SetHubBotsOverride(nil)
	end
	row.activeAfter = BotService.ActiveCount()
	t128Runs[case.name .. (if hubBots then "+hub" .. hubBots else "")] = row
	return { ok = ran, row = row, error = row.error }
```

#2 [LOW]: Hub bots count as taken seats in the fill clamp, so a busy live server can starve a queue (this is not new: LaunchFill inherits it from FillCount)
Location: game.ServerScriptService.Server.Services.BotService:207-223 (mirror: BotService.luau:206-222)
Expected: a queue's fill should see the room Acquire can really make. Acquire evicts hub bots for a match (BotService:148-158).
Actual:
- FillCount, and so LaunchFill, clamps by `free = MaxBotsPerServer - ActiveCount()`.
- ActiveCount counts hub bots (pooledCount, :88-96). They are live-only: MetaConfig HubBots Enabled true, InStudio false, Count 2, KeepFreeForFill 6.
- Hub bots are never released when free seats drop; only Acquire evicts them. On a live server holding 14 match bots plus 2 hub bots, a lone Bed Wars player gets FillCount free = 0, so count 1 < min 2. He waits until a match ends, although Acquire would hand him both hub seats.
- This is the scripter's ISSUE #2. I agree with it, and with the point that it is outside the approved plan.
Impact: a rare stuck or short-handed queue on a busy live server. The change does not make it worse: LaunchFill re-clamps at launch.
Fix: architect decides (outside Part A). If approved, luau-scripter adds fillFree and FillCount uses it. UpdateHubBots keeps ActiveCount for KeepFreeForFill. Every C17 row keeps its value, because the stub path adds no hub count.
Current code:
```lua
local function fillOn(): boolean
	if overrides.fillEnabled ~= nil then
		return overrides.fillEnabled
	end
	return BOTS.FillEnabled and (not Config.IsStudio or BOTS.FillInStudio)
end

--[[
	How many bot seats a queue holding `realCount` players should have after
	waiting `waited` seconds, given `current` promised seats. Pure apart from
	ActiveCount. A real joiner takes a bot's seat (the MaxPlayers clamp).
]]
function BotService.FillCount(mode: any, realCount: number, waited: number, current: number): number
	if realCount <= 0 then
		return 0
	end
	local free = BOTS.MaxBotsPerServer - BotService.ActiveCount()
```
Replacement code (paste as-is):
```lua
local function fillOn(): boolean
	if overrides.fillEnabled ~= nil then
		return overrides.fillEnabled
	end
	return BOTS.FillEnabled and (not Config.IsStudio or BOTS.FillInStudio)
end

-- Server seats a queue may fill. Hub bots give their seats to a real match first (Acquire evicts
-- them), so they count as free here; the harness stub stands for every bot.
local function fillFree(): number
	if overrides.activeCountStub then
		return BOTS.MaxBotsPerServer - overrides.activeCountStub
	end
	local hubCount = 0
	for _ in hubBots do
		hubCount += 1
	end
	return BOTS.MaxBotsPerServer - pooledCount() + hubCount
end

--[[
	How many bot seats a queue holding `realCount` players should have after
	waiting `waited` seconds, given `current` promised seats. Pure apart from
	the server's bot count. A real joiner takes a bot's seat (the MaxPlayers clamp).
]]
function BotService.FillCount(mode: any, realCount: number, waited: number, current: number): number
	if realCount <= 0 then
		return 0
	end
	local free = fillFree()
```

#3 [LOW]: GearHarness comments still call a Studio queue Bed Wars "botless"
Location: game.ServerStorage.VoxelTest.GearHarness:32-33, 1192, 1214 (the mirror lines are the same; the script is unchanged)
Expected: the comments describe the path t125Match now takes.   Actual: with FillInStudio true, a Studio statue or PLAY Bed Wars launches with FillTo - 1 = 3 bots (LaunchFill). t125Match therefore takes transport "queue" and runs the control on the match's own bot @1. "Botless" now happens only under H("setFill", { enabled = false }). This is the scripter's ISSUE #3.
Impact: a reader of the run sheet expects the "queue player, then harness Bed Wars" path that slices 6-7 proved.
Fix: luau-scripter, at the next touch of GearHarness, with these comment-only edits.
Current code:
```lua
	               the Workspace part counts. Control: bot @1 dressed. A botless statue queue Bed Wars (Studio's
	               solo queue) has its player judged first; a harness Bed Wars start then carries the rest
		-- A botless queue Bed Wars (Studio's solo queue) cannot run the control, so the fallback below takes it.
	-- The control needs a bot: a botless queue match (Studio's solo queue) takes the harness fallback too.
```
Replacement code (paste each line over its original):
```lua
	               the Workspace part counts. Control: bot @1 dressed. A statue queue Bed Wars carries FillTo bots
	               since Q1 and runs it all; a botless one (setFill { enabled = false }) has its player judged
	               first; a harness Bed Wars start then carries the rest
		-- A botless queue Bed Wars (setFill { enabled = false }) cannot run the control: the fallback below takes it.
	-- The control needs a bot: a botless queue match (setFill { enabled = false }) takes the harness fallback too.
```

#4 [LOW]: The architecture contract still describes the old fill rules
Location: T-Interactive/games/voxelwars/architecture.md:449, 520, 522, 588, 688
Expected: the contract matches the approved Part A.
Actual: these lines are stale:
- 449: `bots = BotService.Acquire(min(q.Bots, MaxPlayers - #picked), mode.Id)`
- 520: FillInStudio false, "the harness turns fill on explicitly"
- 522: FillAfterSeconds 15
- 588: "Studio solo flow ... with no fill (min 1)"
- 688: C17 expects `{passed = 9, failed = 0}` (FillAfterSeconds 15)

C128 is not in the walkthrough.
Impact: the next reviewer or playtester judges against stale numbers.
Fix: the architect, through the Game Master's TYPE C amendment, updates these lines:
- 449: `seats = BotService.LaunchFill(mode, #picked, q.Bots)`, then `Acquire(min(seats, MaxPlayers - #picked))`
- 520: FillInStudio true
- 522: FillAfterSeconds 8, a game-feel tunable; launch fills through LaunchFill
- 588: Studio queues fill to FillTo; use setFill { enabled = false } for a solo match
- 688: C17 wants fill 9/0 and launch 10/0

It also adds the C128 run sheet (t128Queue default, t128Queue race, check C128). This is a document only.
Current code: (document lines as quoted above)
Replacement code: (document text as listed in Fix)

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService:74. PassService connects PromptGamePassPurchaseFinished on the server and re-checks ownership (PassService:8, :225, :294). That is not a client grant, and this change does not touch it.
- ProcessReceipt count: 1, at ReceiptService:74. The other hits are comments (MetaUI:1263, :1275; Net:24; ReceiptService:5).
- PolicyService: not touched by this change. PolicyGate exists (ServerScriptService.Server.Services.PolicyGate:33 calls GetPolicyInfoForPlayerAsync) and was not re-reviewed this cycle.
- Free text between players: no game TextBox. The only TextBox in the tree is Studio's own RobloxPluginGuiService.MaterialPicker.
- Client-supplied amount, reward, position or outcome: none. Queue_Request (QueueService:234-252) takes an action string compare and a modeId (type string, at most ModeIdMaxLength, looked up in modeById). LaunchFill's inputs are server state only: the mode table, #picked and q.Bots.

VERIFIED CORRECT:
- Security:
  - The Queue_Request handler is unchanged. It has a per-player QueueActionGap rate limit (:237-240), type and length checks on modeId, and Join refuses unknown modes and players already in a match (:145-149). lastQueueAction is cleared in PlayerRemoving (:254-258).
  - The change adds no remote and no client input. Bots stay server Participants with network ownership claimed by the server (BotService:288-292, :325-327).
- Data: no DataStore call was added or touched. The schema module (StatsService) is untouched. Bots still never touch DataStore.
- Memory and lifecycle, QueueService.launch (:107-139):
  - It acquires exactly once: `Acquire(math.min(seats, mode.MaxPlayers - #picked), mode.Id)` (:116).
  - The put-back path (:117-129) still releases every acquired bot, puts the players back at the head of the queue and clears EndsAt.
  - The success path resets EndsAt, Bots and WaitingSince, and task.spawns MatchService.Start with Source "queue".
  - No yield was added to update or launch: LaunchFill → FillCount → ActiveCount → pooledCount is a pure iteration over Participant.ActiveBots.
- Memory and lifecycle, when MatchService.Start fails (mirror MatchService.luau:663-746, 804-858; hash-equal to Studio per the Game Master):
  - Start registers every participant in playerMatch before Build runs.
  - If Build fails, Close → LeaveMatch → the releaseBot hook releases each bot.
  - A bot that never reaches a match is released by tickBot after OrphanReleaseSeconds 10 (BotService:300-307).
  - So no bot leaks and no Acquire happens twice. Release is idempotent (:188).
- LaunchFill (BotService:250-252) is `FillCount(mode, realCount, math.huge, current)`. This reuses every clamp, so nothing is duplicated:
  - realCount <= 0 gives 0
  - fill off gives the StudioQueueBots branch or 0
  - FillTo - real, clamped to [0, MaxBotsPerMatch]
  - max with current
  - min with MaxPlayers - real
  - min with free seats
  - never negative
- LaunchFill honours both harness overrides: fillEnabled (through fillOn, :207-212) and activeCountStub (through ActiveCount, :98-103). With waited = math.huge, `waited >= fillAfter` holds for every finite override.
- FillCount itself, and so the lone-player rule, is unchanged. Live MinPlayers is 2, so a lone player still waits FillAfterSeconds (now 8) for FillCount's seats, then the 10 s countdown.
- A real joiner still takes a bot's seat through the MaxPlayers clamp, on both the update path and the launch path. Example: Duels with 1 promised bot and a 2nd real player gives FillCount 0 and LaunchFill 0.
- The live race is fixed: Bed Wars with 2 real players gives FillCount 2 at 8 s, before the 10 s countdown ends, and LaunchFill(BedWars, 2, 0) = 2 at launch anyway.
- Cross-system:
  - LaunchFill has one game caller, QueueService:115 (script_grep). C17 calls it through pcall (BotHarness:831).
  - The Config keys exist: FillInStudio (Config:944), FillAfterSeconds (:948), StudioQueueBots 0 (:945), FillTo (:949-956), MaxBotsPerMatch 6 and MaxBotsPerServer 16 (:957-958).
  - No client reads FillAfterSeconds (grep). The lobby copy "Bots fill in" (MetaUI, WorldProbe) carries no number.
  - C128 is in CHECK_IDS (BotHarness:95), cleared at Init (:2358-2360), unique in the place (script_grep), and its arena goes into harnessArenas, so C19 (:1262-1290) would see a leak.
- C17 LAUNCH_CASES (BotHarness:783-794): I traced all 10 expected values through FillCount, and all are correct.

| Case | Calculation | Result |
|---|---|---|
| BedWars, real 2 | 4 - 2 | 2 |
| BedWars, real 1 | 4 - 1 | 3 |
| Duels, real 1 | 2 - 1 | 1 |
| Duels, real 2 | MaxPlayers clamp 2 - 2 | 0 |
| MurderMystery, real 1 | 5 - 1 | 4 |
| SkyWars, real 7, current 3 | top-up 0 (FillTo 4 < 7 real); max with current gives 3; MaxPlayers clamp 8 - 7 | 1 |
| BedWars, real 1, active 15 | free 16 - 15 | 1 |
| BedWars, real 0 | realCount rule | 0 |
| BedWars, real 2, fillAfter 15 | math.huge >= 15 | 2 |
| BedWars, real 1, fill off | Studio, StudioQueueBots 0 | 0 |

  C17 passes only when fill is 9/0 and launch is 10/0, and its evidence names both counts plus each failing launch row (:1287-1318). The overrides are saved and restored around both tables (:804, :850).
- C128 controls are genuine:
  - On the old code, default got 0 because fillOn was false (FillInStudio false) and StudioQueueBots is 0.
  - On the old code, race got 0 because fillAfter 15 is longer than the 10 s countdown and launch took q.Bots = 0. The recorded failures (bots=0, launches at 10.24 s and 10.32 s) match this trace.
  - On the new code, default gets 3: fill at 8 s, then LaunchFill(1, 3). Race gets 3 from LaunchFill(1, 0). Race keeps queueBotsMax at 0 because q.Bots resets to 0 at launch before Broadcast fires LobbySnapshot (QueueService:135, :270).
  - Race isolates the QueueService change, and default isolates the Config change.
  - The success path closes the match (Close → LeaveMatch sends the player to the hub and releases the bots), releases the bots again (idempotent), leaves the queue, restores the overrides and clears the hub override (BotHarness:2190-2213). The transport is named in each row (:2161).
- FillInStudio true and the other harness checks:
  - TrainingProbe runHub leaves the Duels queue at about 4.2 s (SETTLE 0.4, Training_Enter gap, SETTLE*2). That is before the 8 s fill and the 10 s launch.
  - C74's t74After reads and leaves the queue (TrainingHarness:2221-2237). A dwell of 10 s or more already launched a match before the fix.
  - WorldHarness wQueueWatch only samples GetQueue, and wStatueServer counts real queued players only.
  - C08-C10 use harness starts, and C16 sets its own fill (fillAfter 3, realMinimums), with LaunchFill(Duels, 1, 1) = 1.
  - t125Match changes path (see Not confirmed).
- Conventions:
  - all four changed scripts have `--!strict` on line 1
  - task.* only
  - every tunable is in Config
  - public API names are PascalCase (LaunchFill sits next to FillCount)
  - StyLua --check is clean and Selene gives 0/0/0 with the game configs
  - the comments explain the Q1 reasoning
- Not confirmed (runtime; the static read cannot show it):
  - The scripter's ISSUE #1 stays open: nothing has run on the new code. It is a run step, not a code defect, so it is not in ISSUES. The Q1 change is not accepted, and the quality gate stays shut, until luau-scripter, the Game Master or roblox-playtester runs it with no game in front and a DevPlayLock set:
    - H("check", { id = "C17" }) wants fill 9/0 and launch 10/0.
    - H("t128Queue", { case = "default" }), then H("t128Queue", { case = "race" }), then H("check", { id = "C128" }) want bots=3 in both, source=queue and inMatch=true. Race also wants queueBotsMax=0.
    - H("t128Queue", { case = "default", hubBots = 2 }) is the hub reading (expected bots 3, activeBefore 2).
    - Then C16 with setFill (fillAfter 3, realMinimums true) and H("setFill", { reset = true }).
  - t125Match must be run, because it now takes the never-run "queue" path with 3 Bed Wars bots on full brains (not idle):
    - its control needs bot @1's character alive, and its death step needs the player's bed alive
    - the Bed Wars match ends by itself through EndWhenNoRealPlayers once the Duels start pulls the player out
    - if it proves flaky, run it under H("setFill", { enabled = false }) to keep the proven path
  - Then C08, C09, C10, C127, C63, C74, C18, H("reset"), C19, and get_console_output, as in the scripter's run sheet.
  - Live behaviour with two real clients (two real players in Bed Wars get 2 bots at launch) cannot be proven solo. The C128 race case is its Studio stand-in.

WAITING ON AIDEN:
- live_publish: this changes live queue code (BotService, QueueService, Config.Bots; Polish is off on live v53). Every mode will launch with bots up to FillTo, and a lone player's bot seats show after 8 s instead of 15 s. It reaches players only on his next publish, after the regression run above passes.

FIX ORDER:
- No order is blocking; all four are LOW, for the next touch.
- #1 before the post-fix C128 run, if BotHarness is touched again (optional).
- #2 only after the architect approves it.
- #3 and #4 at their next touch.

VERDICT: PASS
