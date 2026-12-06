=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, fix round 1 review (R2-S12-REVEAL + R2-S12-C134ROWS), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-s12-fix1.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (Checks: C135 marks 1 and 9; decision 8; ChestCutscene notes) and reports/v1/roblox-architect-slice11-vfx.md (C134 Rows)
Task: review the two prepared, not yet applied, test-only changes (LootProbe C135Reveal for R2-S12-REVEAL, FxHarness rowsMark for R2-S12-C134ROWS) and decide PASS or NEEDS FIXES
Scope: FOCUSED — 2 changed scripts (new LootProbe 1153 lines: header 1-200 and the whole C135Reveal section 640-1153 read; new FxHarness 1230 lines: 1-80, 240-446 and 1185-1230 read), 16 integration points checked; out of scope: LootProbe 200-640 and the rest of FxHarness, which are byte-identical to the reviewed a5af3223 sources (my diff -u of orig against new equals the scripter's fix1.diff exactly), and every other script (unchanged)
Completeness: every changed hunk and both tails read (`return LootProbe` line 1152, `return FxHarness` line 1229); orig files cmp-equal to the mirror; new files reproduce 42066 B / djb2 198821416 and 40339 B / djb2 1455563822; the place digest reproduces 3143621453 from the manifest and 2611656116 with the two rows replaced
Play session: running per the Game Master (computer-player under DevPlayLock), not started by me; no Studio call made, the review is from files only

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- On the scratch copy with both new files: 155 scripts. remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (v3, hash unchanged), selene 0, stylua 0 (gate-copy-output.txt). The live gate on a5af3223 was also all 0.
- I re-ran two linters on both new files with the voxelwars configs: StyLua --check (pipeline/vendor/stylua.exe) exits 0, and Selene gives 0 errors, 0 warnings, 0 parse errors. There are no CR bytes.

ISSUES: 3 (CRITICAL 0, HIGH 0, MEDIUM 0, LOW 3)

#1 [LOW]: the per-roll baseline no longer sees a leftover inside ChestCutscene's stage cache
Location: StarterPlayer.StarterPlayerScripts.Controllers.LootProbe:1042-1059 (the real loop of c135Reveal), plus a new helper after framesDifference (746-757)   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/LootProbe.luau:1042)
Expected: mark 9 holds that nothing of an effect reveal shows before the lid. The old single per-chest baseline also caught, by accident, anything an earlier roll left on the stage, though the bloom lines confounded that catch. The scripter's report says such a leftover "is caught the same way".
Actual:
- baselineOf takes each roll's baseline straight after the previous roll. So a leftover in ChestCutscene's cached stage Model (s.Cache.Model) appears in both the baseline and the roll: in the census, chest and rig lines. The snapshot comparison cannot see it.
- closedClean cannot see it either. Stop's resetStage unparents the cache (ChestCutscene.luau 375), and fxInstances scans only Terrain and the camera.
- `early` still catches the kinds of leftover that exist today: a CosFx_Kill_ holder on Terrain, a CosmeticFx room preview, the wisp once the cache is back under the camera, and an early FxSlot.
- Today's teardown has no path that leaves anything in the cache. Every effect piece sits on an s.Temp host or on Terrain, and ClearPreview clears CosmeticFx. So this is coverage for a future regression, not a fault now.
Impact: suppose a later change parents an effect piece straight into s.Cache.Model. It would then show before the lid in every later reveal (player-visible), and C135 would still read 12.
Fix: luau-scripter — hold each roll's NoFxReveal baseline against its chest's first baseline of the reading, leaving out RewardFx's session lines. Frames before the lid do not depend on the row (C50 proves this per crate). This is optional in this apply, which would then need a focused re-read of the hunk; otherwise it waits for the next touch of LootProbe.
Current code:
```lua
	local fails: { string } = {}
	local cases: { [string]: any } = {}
	for _, case in REVEAL_CASES do
		local baseline, carried = baselineOf(api, case)
		if not baseline then
			table.insert(
				fails,
				case.Id .. ": no baseline (the stage, the chest or the character is missing)"
			)
			continue
		end
		local caseFails, facts = revealCase(api, case, baseline)
		facts.carried = carried
		cases[case.Id] = facts
		for _, line in caseFails do
			table.insert(fails, line)
		end
	end
```
Replacement code (insert the helper straight after framesDifference, then paste the loop over the current code):
```lua
-- A run's frames without RewardFx's session lines (RewardBloom and RewardGrade outlive every reveal: see baselineOf).
local function withoutPulse(frames: { string }): { string }
	local out: { string } = {}
	for index, frame in frames do
		local kept: { string } = {}
		for _, line in string.split(frame, "\n") do
			if string.sub(line, 1, 6) ~= "bloom " and string.sub(line, 1, 11) ~= "pulsegrade " then
				table.insert(kept, line)
			end
		end
		out[index] = table.concat(kept, "\n")
	end
	return out
end
```
```lua
	local fails: { string } = {}
	local cases: { [string]: any } = {}
	-- Frames before the lid do not depend on the row (C50), so a chest's baselines in one reading are equal but for
	-- RewardFx's session lines. A difference is something an earlier roll left in ChestCutscene's stage cache, which
	-- closedClean cannot see once Stop has unparented it.
	local firstBaselines: { [string]: { string } } = {}
	for _, case in REVEAL_CASES do
		local baseline, carried = baselineOf(api, case)
		if not baseline then
			table.insert(
				fails,
				case.Id .. ": no baseline (the stage, the chest or the character is missing)"
			)
			continue
		end
		local scene = withoutPulse(baseline)
		local first = firstBaselines[case.Crate]
		if not first then
			firstBaselines[case.Crate] = scene
		else
			local left = framesDifference(first, scene)
			if left ~= "none" then
				table.insert(
					fails,
					string.format(
						"%s: its baseline differs from the chest's first, left by an earlier roll %s",
						case.Id,
						left
					)
				)
			end
		end
		local caseFails, facts = revealCase(api, case, baseline)
		facts.carried = carried
		cases[case.Id] = facts
		for _, line in caseFails do
			table.insert(fails, line)
		end
	end
```
Run StyLua on the file after pasting.

#2 [LOW]: RewardFx.ClearPulse leaves the pulse's tweens running (the scripter's issue #1; I agree, LOW)
Location: StarterPlayer.StarterPlayerScripts.Controllers.RewardFx:129-131 and 157-200   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/RewardFx.luau:129)
Expected: a cleared pulse stays at 0.
Actual: ClearPulse zeroes and disables RewardBloom and RewardGrade and bumps pulseToken, but a Rise tween still in play lifts Intensity and Brightness back to the peak on the next frames. Enabled stays false. The token check then skips the Fall, so the value holds until the next Stop.
Impact:
- Nothing shows before the lid, because both effects stay disabled.
- The next pulse (at Stage, after the lid) starts from the carried value instead of 0. This happens only when a reveal is closed or replaced within 0.12 s of its Stage cue.
- It is the root of R2-S12-REVEAL, which this round neutralises in the probe.
Fix: luau-scripter — keep the pulse's tweens and Cancel them in ClearPulse and before each new pulse. This is game code, so it needs its own round, not this test-only one. After it, C50's and C135's entry readings read 0.
Current code (129-131):
```lua
local bloom: BloomEffect? = nil
local grade: ColorCorrectionEffect? = nil
local pulseToken = 0
```
Replacement code (129-131):
```lua
local bloom: BloomEffect? = nil
local grade: ColorCorrectionEffect? = nil
local pulseToken = 0
local pulseTweens: { Tween } = {} -- the pulse's Rise or Fall in play, so ClearPulse can stop them

local function stopPulseTweens()
	for _, tween in pulseTweens do
		tween:Cancel()
	end
	table.clear(pulseTweens)
end

local function playPulseTween(target: Instance, info: TweenInfo, goal: { [string]: any })
	local tween = TweenService:Create(target, info, goal)
	table.insert(pulseTweens, tween)
	tween:Play()
end
```
Current code (157-200):
```lua
-- A short rise and fall of bloom and brightness, which counts as a flash. A nil or zero peak does
-- nothing.
function RewardFx.PostPulse(peak: number?)
	local camera = workspace.CurrentCamera
	if not peak or peak <= 0 or not camera or RewardFx.IsReducedMotion() or not takeFlash() then
		return
	end
	local tokens = FX.PostPulse
	local currentBloom, currentGrade = postEffects(camera)
	pulseToken += 1
	local token = pulseToken
	currentBloom.Enabled = true
	currentGrade.Enabled = true
	TweenService:Create(currentBloom, tokens.Rise.Info, { Intensity = peak }):Play()
	TweenService:Create(currentGrade, tokens.Rise.Info, {
		Brightness = peak * tokens.BrightnessShare,
	}):Play()
	task.delay(tokens.Rise.Duration, function()
		if token ~= pulseToken then
			return
		end
		TweenService:Create(currentBloom, tokens.Fall.Info, { Intensity = 0 }):Play()
		TweenService:Create(currentGrade, tokens.Fall.Info, { Brightness = 0 }):Play()
		task.delay(tokens.Fall.Duration, function()
			if token == pulseToken then
				currentBloom.Enabled = false
				currentGrade.Enabled = false
			end
		end)
	end)
end

-- Ends a pulse at once, for a shot that is over.
function RewardFx.ClearPulse()
	pulseToken += 1
	if bloom then
		bloom.Intensity = 0
		bloom.Enabled = false
	end
	if grade then
		grade.Brightness = 0
		grade.Enabled = false
	end
end
```
Replacement code (157-200):
```lua
-- A short rise and fall of bloom and brightness, which counts as a flash. A nil or zero peak does
-- nothing.
function RewardFx.PostPulse(peak: number?)
	local camera = workspace.CurrentCamera
	if not peak or peak <= 0 or not camera or RewardFx.IsReducedMotion() or not takeFlash() then
		return
	end
	local tokens = FX.PostPulse
	local currentBloom, currentGrade = postEffects(camera)
	pulseToken += 1
	local token = pulseToken
	stopPulseTweens()
	currentBloom.Enabled = true
	currentGrade.Enabled = true
	playPulseTween(currentBloom, tokens.Rise.Info, { Intensity = peak })
	playPulseTween(currentGrade, tokens.Rise.Info, { Brightness = peak * tokens.BrightnessShare })
	task.delay(tokens.Rise.Duration, function()
		if token ~= pulseToken then
			return
		end
		stopPulseTweens()
		playPulseTween(currentBloom, tokens.Fall.Info, { Intensity = 0 })
		playPulseTween(currentGrade, tokens.Fall.Info, { Brightness = 0 })
		task.delay(tokens.Fall.Duration, function()
			if token == pulseToken then
				table.clear(pulseTweens)
				currentBloom.Enabled = false
				currentGrade.Enabled = false
			end
		end)
	end)
end

-- Ends a pulse at once, for a shot that is over: its tweens stop first, so none lifts the values again.
function RewardFx.ClearPulse()
	pulseToken += 1
	stopPulseTweens()
	if bloom then
		bloom.Intensity = 0
		bloom.Enabled = false
	end
	if grade then
		grade.Brightness = 0
		grade.Enabled = false
	end
end
```

#3 [LOW]: CutsceneProbe.runC50 opens its first case without a Close (the scripter's issue #2; I agree, LOW)
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe:192-194   (mirror: src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/CutsceneProbe.luau:192)
Expected: every C50 case starts with no reveal current, as LootProbe.preview does.
Actual: a reveal still current (a real one on its 30 s hold) makes the first case's Preview replace it. Rewards.startReveal then passes replacedCutscene, so the cutscene runs Instant with CutAt 0 (ChestCutscene 1756), and Torch1 has already fired at 0.15 s. That is part 2's "Wood Common:dup at 0.15s: cues Cut,Torch1 <> cues Cut": the baseline is the Instant first case. A Close there is safe: closeReveal only queues a toast for a missed roll (Rewards flushMissedRolls 1024-1045) and starts no reveal.
Impact: a false C50 mismatch right after real opens. The reruns pass.
Fix: luau-scripter — call api.Close() before api.SetProbe(true, nil) in runC50's case loop. Do it on the next touch of CutsceneProbe.
Current code:
```lua
		for _, entry in cases do
			api.SetProbe(true, nil)
			if not api.Preview(crateId, entry.Rarity, entry.Duplicate, entry.Item) then
```
Replacement code:
```lua
		for _, entry in cases do
			api.Close() -- a reveal still current would make this Preview Instant (CutAt 0)
			api.SetProbe(true, nil)
			if not api.Preview(crateId, entry.Rarity, entry.Duplicate, entry.Item) then
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService (line 82). In the mirror grep, PurchaseFinished appears only in the server's PassService and ReceiptService. This change touches no purchase path.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService:82.
- PolicyService: gated in ServerScriptService.Server.Services.PolicyGate (GetPolicyInfoForPlayerAsync; paidRandom only when ArePaidRandomItemsRestricted == false, so a missing answer counts as restricted). C135 mark 6 Policy passed in part 1. This change touches no policy path.
- Free text between players: none. No script creates a TextBox (mirror grep), and the playtester found none in ItemsSheet or HubPanels (Test 5). This change adds no UI.
- Client-supplied amount/reward/position/outcome: none. No remote or handler is touched (remote-audit 0). LootProbe sends nothing, and its reveals are previews.

VERIFIED CORRECT:
- Root cause (R2-S12-REVEAL), read from source:
  - RewardFx.postEffects (133-155) makes RewardBloom and RewardGrade once, under the camera, and never removes them.
  - PostPulse (159-187) runs from the Stage cue (ChestCutscene 1197, at 2.3 s, after LidOpen at 2.2 s) and starts 0.12 s Rise tweens.
  - ClearPulse (190-200) runs from Stop (1900). It zeroes, disables and bumps the token, but leaves the tweens running.
  - _Snapshot writes both lines in every frame (2182-2192).
  - ChestCutscene.Stop returns at once when there is no scene (1857-1860), and closeReveal never calls it without a current reveal. So the first preview of a reading reads what frames did to the effects after the previous reading. Every later preview follows a synchronous Stop and reads 0.000.
  - No frame runs inside a reading. Rewards' Preview and Close and ChestCutscene's begin, Stop and _Seek do not yield, and closedClean exits on its first test (the playtester read "town resumed in 0.00007 s").
  - This predicts the old code exactly (orig 967-997). The Gem baseline is the reading's first preview and the Wood baseline its second. All four Gem rolls, Thunder included, differ at all five frames, because both lines are in every frame. Wood equals its own baseline.
  - Run 2 is fully explained: the pulses near the end of run 1 lifted the values after it returned.
  - Two things corroborate it: feel-f1's C50 first run (bloom false 0.500 <> bloom false 0.000), and CutsceneProbe.restoreState, which already leaves RewardBloom and RewardGrade out of its list (CutsceneProbe 248).
- Root cause, what is inferred and what is not visible:
  - Run 1 is inferred, as the scripter says. It needs a camera without the two objects before the reading, for example because a real reveal tapped past Stage never pulses (stageRarity 1193-1195). Had step 6 played out, it would have left "false 0.000", and run 1 would still be unexplained.
  - The new build settles that either way: every comparison is now symmetric, and every fail names its first differing line.
  - A small correction: the entry peak depends on takeFlash (3 flashes per real second, and each Gem preview past the lid takes two: LidBurst's Flash and the pulse). In a fast reading, the last pulse allowed may be an early one, 0.5 for Thunder rather than 0.7. Any non-zero peak with Enabled false confirms the mechanism.
  - Nothing is player-visible before the lid. PostPulse is the only writer of Enabled = true, and it runs only at Stage.
- Root cause, other snapshot lines: none can differ between a baseline and its roll.
  - NoFxReveal is read only in fxSlotOf (768), which only the lidOpen cue calls (1055). The last pre-lid seek is at 2.178 s.
  - Every other line is a function of the clock and of state that Start and Stop rebuild: the clock; the cue, sound and clip logs; camera and fov (the cut sets Scriptable; the shot comes from fitShot); the census; the chest parts (a fresh clone); the rig pivot; torches and plates (reset by resetStage); lockglow; the per-scene grade; stand; item.
  - rng is used only by launchCubes, at Stage. The lazy fxModules are read only by effect code.
- Mark strength:
  - The baseline and the roll differ only in the NoFxReveal flag. Both follow a Stop of a NoFxReveal pre-lid run of the same crate, rarity and id, with no frame between. So any snapshot-visible pre-lid change by the effect reveal fails with its first line named: stage census, rig or chest.
  - Some leaks fail through `early` even where _Snapshot does not look: Terrain KillFx holders, CosmeticFx room previews (previews and roomEntries), the wisp anywhere under the camera, and an early FxSlot read.
  - Cross-row independence with the effect path on stays with C50, which holds one row of each effect slot per crate against the crate's first case and is in the Slice 12 rerun list.
  - Cross-roll leftovers are covered by closedClean and by the next roll's `early`. The remaining gap is issue #1.
- Control:
  - NoFxReveal runs over all five rolls at RarityPop + 0.3. control.failed is made == 0, and made starts at -1, so a control that never ran cannot pass.
  - It runs before the real loop. The entry record before it runs under the break and is not part of the real path.
  - LootHarness clientMark (1038-1052) takes e.ok and e.control.failed, and ok = control.failed and #fails == 0. real gains only entry and cases[id].carried, so the shape LootHarness reads is unchanged.
- Run cost:
  - The new reading does 23 previews (2 entry, 5 control, 10 baseline, 5 rolls, 1 stand) and 85 pre-lid snapshots. On top come the unchanged roll samples (Thunder and Poof 27 each, Beam 37, Ember 1, Storm 2) and 6 RarityPop seeks, all in one call that never yields.
  - C50 already runs a bigger synchronous block in the same Client: 52 previews and 520 snapshots, each with an overlay signature and a digest (runC50 184-223). It passed three times in part 2 with no timeout. So this reading stays well inside the script timeout and the execute_luau call.
- C134 Rows:
  - C134 exists only with Theme.KitArt on (FxHarness.Init 1212). SLICE12_LOOT runs under the same switch and sets row.Crates = pool and row.InIndex = nil for all 21 rows (MetaConfig 2250-2301). So the removed condition can never hold again.
  - The 21 failures were 8 shown plus 13 more (FailList shows 8). All were "row <id>", and no other kind fits in that count.
  - C135 mark 1 holds the column. poolsMark (LootHarness 1058-1150) checks each approved row's Rarity and sameSet(row.Crates, chests), that every other row is in no chest, that all 73 rows exist, and InIndex ~= false for newIds.
  - My offline cross-check: all 21 ids are in APPROVED_POOLS with FxHarness ROWS' rarity, and none is in LIVE_V620_ROWS, so all 21 are among the 37 newIds.
  - Mark 11 Sources also rejects a SLICE11_FX row with Crates NONE, and mark 1 passed in part 1.
  - C134 still checks Slot, Name, Rarity, Set, ItemFx, Slots, Order, templates, budgets, Validate, KitArt.Validate and the client Order. Its control, the Validate fixture with at least 3 problems, is computed first and is unchanged.
  - Nothing Slice 11-specific is left unchecked. Slice 11 decision 4 always meant "no chest, not in the Index" to end in Slice 12.
- The scripter's issue #3 is already done: roblox-architect-slice12-loot.md line 651 records the move of the column to C135 mark 1 (Game Master note 2026-11-18). No action left.
- Security and guards:
  - LootProbe.Init's assert(Config.IsStudio) is unchanged, and MetaUI spawns LootProbe only under Config.IsStudio and Theme.KitArt.Enabled (MetaUI 3089).
  - Every test entry used asserts Config.IsStudio: ChestCutscene _Seek 2100, _Snapshot 2120 and _SetBreak 2226, and Rewards _TestApi 1619.
  - FxHarness.Init's assert of Config.IsStudio and VoxelTest is unchanged (1206-1209).
  - No switch line, game script, remote or require is added. Both files stay Studio-only and inert in a published build.
- Data: nothing touched; schema v3 is unchanged (schema-guard 0).
- Memory and lifecycle:
  - baselineOf restores NoFxReveal to false on every path, and closes after each run and on failure.
  - run() still resets every override through resetAll after an error.
  - No connection or instance is added. preview() still Closes before every Preview, so no C135Reveal preview runs Instant.
- Cross-system: firstDifference is an exact copy of CutsceneProbe 149-157, and framesDifference wraps it. The new fail lines read as "<id>: the frame at 0.22 s differs from the baseline: <baseline line> <> <roll line>".
- Conventions: --!strict is line 1 in both files; LF only; StyLua and Selene clean; the new functions are typed with descriptive names; only test constants are used (PRE_SHARES, AT_POP).
- Not confirmed (run-time, roblox-playtester after the apply):
  - In Edit, the digest reads 2611656116 over 155 scripts.
  - In one play session, run C135Reveal twice. Both runs should read ok true and control.failed true, with every case's carried at "none". The second run's real.entry should name a "bloom false <peak> <> bloom false 0.000" line: that is the confirming reading.
  - check C135 should read LootMarks 12.
  - check C134 should read "Rows 21 rows, 8 items, 34 templates, budgets, 0 problems | control problems 5" and FxMarks 12.
  - Time the C135Reveal Invoke (os.clock around it) for the record.

WAITING ON AIDEN:
- None

FIX ORDER: n/a. The verdict is PASS and the two prepared files can be applied as they are. #1 may ride this apply only with a focused re-read of that hunk; otherwise #1 (LootProbe), #2 (RewardFx, game code, in its own round) and #3 (CutsceneProbe) wait for the next touch of those scripts.

VERDICT: PASS
