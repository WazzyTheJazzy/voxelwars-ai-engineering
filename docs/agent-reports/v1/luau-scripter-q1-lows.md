<!-- Filed by the Game Master from workflow wf_2fee8186-4d6 (2026-11-09); the agent could not write report files. -->

=== SCRIPTER REPORT ===
Cycle: voxelwars Part A (bots fix Q1), round 1 LOWs
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I ran list_roblox_studios again and the id has not changed. Studio is in Edit, with 127 scripts before and after.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-q1-lows.md. My harness does not allow report files, so this message is the report for the Game Master to file.
Architecture: N/A. The prompt had no Architecture line. This is Mode B test-code work and the prompt gave exact fix specs.
Mode: B targeted fixes
Task: two LOW test-code fixes from review round 1: BotHarness t128Queue clean-up, and the GearHarness comments about the botless queue.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- game.ServerStorage.VoxelTest.BotHarness (ModuleScript, 2376 -> 2413 lines; 73201 -> 74919 bytes; djb2 2269092426 -> 3388822562) — fix #1: t128Queue clean-up and the error branch in C128 [surgical, one atomic multi_edit with 3 edits]
- game.ServerStorage.VoxelTest.GearHarness (ModuleScript, 1507 -> 1511 lines; 50796 -> 51138 bytes; djb2 3588414466 -> 836970960) — fix #3: comments only [surgical, one atomic multi_edit with 3 edits]

REMOTES:
- None

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A

FIXES APPLIED:
- #1 [LOW] ServerStorage.VoxelTest.BotHarness t128Queue (lines 2135-2252) and C128 (lines 2264-2268).
  - The run is inside a pcall. A launch that missed the wait is closed too (`stray`, `toClose`, `row.strayClosed` as specified).
  - After the pcalls: `row.error` is set, then `QueueService.Leave`, `backInHub`, `SetOverrides(saved)`, the hub override is cleared, then `activeAfter` and the stored row. It returns `{ ok, row, error }`.
  - C128 gained `elseif row.error ~= nil then want(false, "error " .. tostring(row.error))`. Its non-error branch is byte-identical.
  - VERIFIED: Studio Source is 74919 bytes, djb2 3388822562, 2413 lines, equal to the formatted copy. script_read 2135-2270 shows the new handler and C128. The last lines (2404-2413) end `return BotHarness`. Line 1 is `--!strict`.
  - I changed five things from the spec as written:
    1. **Two pcalls, not one.** The spec put the close inside the run's pcall. A throw after the launch but before the close (Join, GetQueue, waitFor, round) would then skip the close and leave the match open. The close now runs in its own pcall after the run, whatever the run did.
    2. **Both overrides are set inside the run's pcall.** `SetHubBotsOverride` calls `UpdateHubBots`, which can throw (the hub loop itself runs it under pcall, "brain error Hub"). Outside the pcall, that throw would have escaped with both overrides set. `saved` is now read before `SetHubBotsOverride`. `GetOverrides` is unaffected by it (it only writes `hubBotsOverride`), so the order of effects is unchanged.
    3. **A late launch gets a grace wait before it is closed.** It waits up to `HARNESS.StartWaitSeconds` (an existing Config key) for `State == "Closed"` or `"Ended"`, or for its MatchStarted, then records `row.strayState`. Closing a match while it is still inside `MatchService.Start` lets Start carry on: it sets State back to "Spawning"/"Playing" and builds into a destroyed arena folder. It also fires a late MatchStarted whose Players still holds the player, and a later run's predicate would pick that match up.
    4. **`ok = row.error == nil`**, which means both pcalls succeeded. `row.error` joins both errors with "; ", and a clean-up failure is prefixed "clean-up: ".
    5. **The error is an `elseif` branch in C128, not one more `want`.** After an early throw, `queueBotsMax`, `launchedAfter`, `activeBefore` and `hubBots` are nil, and the evidence `string.format("%d")` would throw on nil. That would crash C128 instead of failing it.
- #3 [LOW] ServerStorage.VoxelTest.GearHarness, lines 32-35, 1194-1196 and 1217-1218, comments only.
  - New wording: since Q1 a Studio queue Bed Wars carries its FillTo bots (3), keeps transport "queue" and runs the control on its own bot @1. It is botless only under `setFill { enabled = false }`, and then it takes the harness fallback.
  - VERIFIED: Studio Source is 51138 bytes, djb2 836970960, 1511 lines, equal to the formatted copy. The last lines (1502-1511) end `return GearHarness`. A diff of the lines that are not `--` comments shows changes only inside the header's `--[[ ]]` block, so no code changed.

The new t128Queue (Studio lines 2135-2252, as read back):
```lua
handlers.t128Queue = function(args)
	local case = nil
	for _, row in T128_CASES do
		if row.name == args.case then
			case = row
		end
	end
	if not case then
		return { ok = false, error = "case is default or race" }
	end
	local p = Players:GetPlayers()[1]
	if not p then
		return { ok = false, error = "no player" }
	end
	QueueService.Leave(p)
	if MatchService.GetMatch(p) then
		MatchService.LeaveMatch(p)
	end
	t128InHub(p)
	local hubBots = if type(args.hubBots) == "number"
		then math.max(0, math.floor(args.hubBots))
		else nil
	local saved = BotService.GetOverrides()
	local row: { [string]: any } = {
		case = case.name,
		transport = 'QueueService.Join(player, "BedWars") on the server',
		judged = hubBots == nil,
	}
	local match: any = nil
	-- Both overrides are set inside the run: SetHubBotsOverride runs UpdateHubBots, which can throw.
	local ran, err = pcall(function()
		if hubBots then
			BotService.SetHubBotsOverride(hubBots)
		end
		BotService.SetOverrides(case.overrides)
		row.hubBots = #BotService.HubBots()
		row.activeBefore = BotService.ActiveCount()
		-- This run's own snapshot values: no check reads earlier Bed Wars ones (C16 reads Duels).
		lobbySeen[T128_MODE] = nil
		local from = #startedMatches
		local joinedAt = os.clock()
		QueueService.Join(p, T128_MODE)
		row.queued = QueueService.GetQueue(p)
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
	end)
	-- The clean-up runs whatever the run did. With no stray nothing yields from the read below to
	-- QueueService.Leave, so a launch cannot slip between them; a player with a stray is out of the queue.
	local cleaned, cleanErr = pcall(function()
		local stray: any = if match then nil else MatchService.GetMatch(p)
		local toClose: any = match or (if stray and stray.Mode.Id == T128_MODE then stray else nil)
		row.strayClosed = match == nil and toClose ~= nil
		if not toClose then
			return
		end
		if row.strayClosed then
			-- Still inside MatchService.Start, which carries on over a Close: let it finish starting first.
			waitFor(HARNESS.StartWaitSeconds, function()
				return toClose.State == "Closed"
					or toClose.State == "Ended"
					or table.find(startedMatches, toClose) ~= nil
			end)
			row.strayState = toClose.State
		end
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
	end)
	local errors: { string } = {}
	if not ran then
		table.insert(errors, tostring(err))
	end
	if not cleaned then
		table.insert(errors, "clean-up: " .. tostring(cleanErr))
	end
	if #errors > 0 then
		row.error = table.concat(errors, "; ")
	end
	QueueService.Leave(p)
	row.backInHub = t128InHub(p)
	BotService.SetOverrides(saved)
	if hubBots then
		BotService.SetHubBotsOverride(nil)
	end
	row.activeAfter = BotService.ActiveCount()
	t128Runs[case.name .. (if hubBots then "+hub" .. hubBots else "")] = row
	return { ok = row.error == nil, row = row, error = row.error }
end
```

Static trace (read only, no play):
- **Success.**
  - The run finds the match through its MatchStarted and fills the row; `ran` is true.
  - In the clean-up, `stray` is nil and `toClose` is the match, so `strayClosed` is false. `MatchService.Close` runs: State becomes "Closed", `LeaveMatch(p)` sets `playerMatch[p]` to nil and sends the player to the lobby, `matches[slot]` is cleared and the arena folder is destroyed. The bots are released; Release is idempotent.
  - `QueueService.Leave(p)` does nothing, because the launch already dequeued p.
  - `SetOverrides(saved)` runs and the hub override is cleared. No error, so ok is true and C128 judges the row as before. No match is left.
- **Timeout, no launch.**
  - `match` is nil and `GetMatch(p)` is nil, so `toClose` is nil.
  - Nothing yields from that read to `QueueService.Leave(p)`, so the queue loop cannot launch p in between. p is dequeued.
  - Both overrides are restored. `row.found` is false, so C128 fails with "no Bed Wars match launched". No match is left.
- **Timeout, launched but still starting.**
  - `QueueService.launch` dequeues p and `task.spawn(MatchService.Start)` sets `playerMatch[p]` before Start first yields; `Acquire` and `newBot` do not yield. So `GetMatch(p)` is the Bed Wars stray and `strayClosed` is true.
  - The clean-up waits up to 15 s for the stray to finish starting, records `strayState`, then closes it and releases its bots.
  - Leave does nothing, the overrides are restored, and C128 fails on `found`. No match is left (but see ISSUES #1).
- **Throw in the run.**
  - `ran` is false and `match` keeps whatever the run had set.
  - The clean-up closes the match or any Bed Wars stray. If there is neither, p is dequeued with no yield in between.
  - `SetOverrides(saved)` restores the overrides whether or not the case overrides had been applied. `SetHubBotsOverride(nil)` assigns nil before it calls `UpdateHubBots`, so the hub override is restored even if that call throws again. In that case the dispatcher's pcall returns ok false and the row is not stored, so C128 fails with "not run".
  - Otherwise `row.error` is set, ok is false, and C128 fails with "error ...". No match is left.
- **Throw in the clean-up.**
  - Only `MatchService.Close` or `Release` themselves can throw here. `cleaned` is false and `row.error` starts "clean-up:".
  - Leave and both restores still run outside both pcalls, and C128 fails. This is the one case where a match may stay open, and the row says so.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1. Before the writes, all six hashes matched the prompt: BotHarness, GearHarness, BotService, QueueService and Config, plus TrainingProbe at 93630 / 2282731930, equal to mirror 738120b4. After the writes, BotService, QueueService, Config and TrainingProbe are unchanged.
- [x] Remote cross-reference: no remotes touched (Studio-only harness behind a BindableFunction) (R1)
- [x] Purchase-finished handlers: none touched (R2); ProcessReceipt assignments in place: unchanged, not touched
- [x] Every handler: no remote handlers touched (E5, R3)
- [x] Every DataStore write: none in these files (E4); SCHEMA_VERSION = N/A
- [x] No magic numbers: the grace wait reuses `HARNESS.StartWaitSeconds` (Config.Bots.Harness); no loadstring (E3); no permission flag false (E2)
- [x] Instances proved: none created; the script count is 127 before and after.
- [x] StyLua 2.5.2 `--check` with T-Interactive/games/voxelwars/stylua.toml is clean on both new copies. Selene 0.29.0 with voxelwars/selene.toml reports 0 errors, 0 warnings, 0 parse errors (it was also 0/0 before).
- [x] get_console_output: no line from these writes. It holds one earlier error from another session's command, which my calls did not make. It read `TrainingProbe is not a valid member of Folder "ServerStorage.VoxelTest"` (Script 'AssistantCommand', Line 14). TrainingProbe lives under StarterPlayer.StarterPlayerScripts.Controllers.
- [ ] Luau strict type check
  No luau-analyze on this machine and no play session. The new code uses only `any` locals and existing typed APIs. Studio Script Analysis is the place to confirm it.

CHECKS:
- C128 runs (t128Queue default and race) and the GearHarness t125Match run: NOT RUN, because this run allows no play session. The Game Master runs every play proof later.
- Static: syntax by StyLua and Selene; hashes and read-backs as above.

ISSUES:
#1 [LOW]: MatchService.Start has no cancel for a Close in the middle of a start
Location: ServerScriptService.Server.Services.MatchService, Start (after mode.Build and SpawnAll)
Expected: a Close during "Loading"/"Spawning" stops the start.   Actual: Start sets State to "Spawning"/"Playing" and fires MatchStarted on the closed match.
Impact: harness-only today. t128Queue closes a stray in the middle of its start only if Start runs longer than T128_LAUNCH_WAIT plus StartWaitSeconds (about 40 s). `row.strayState` = "Loading" or "Spawning" shows when that happened. I know of no live path that closes a loading match.
Fix: luau-scripter, in a later cycle and only if strayState ever shows it: a `State == "Closed"` guard after Build and SpawnAll in MatchService.Start. That is live code, frozen in this run.

WAITING ON AIDEN:
- None

Files in C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1:
- New formatted copies, equal to Studio: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1\BotHarness.luau and C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1\GearHarness.luau
- The before copies for rollback: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1\BotHarness.pre-lows.luau (73201 / 2269092426) and C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1\GearHarness.pre-lows.luau (50796 / 3588414466)
- The applied edits, proven to turn the before copy into the new one; swap old and new to revert: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1\BotHarness.lows.edits.json and C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\94fadc9d-5e59-47b4-a9aa-58fbfa912076\scratchpad\q1\GearHarness.lows.edits.json

Nothing was saved, published or committed, and no play session or computer use was used. Studio holds no temporary instances.

TOTAL: 2 scripts, 3924 lines
READY FOR REVIEW