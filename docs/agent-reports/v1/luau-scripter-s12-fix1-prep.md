=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), Slice 12 Loot, fix round 1 (R2-S12-REVEAL, plus R2-S12-C134ROWS added by the Game Master mid-run), PREP ONLY (offline), 2026-11-18
Studio: 0623995e-595d-4355-86ee-7c6ae74ca8c4 (place "VoxelWars", placeId 102398406188704). No Studio call was made in this run, not even a read.
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-s12-fix1-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice12-loot.md (C135 mark 9 in "## Checks", decision 8, the ChestCutscene notes on C50 and C51)
Mode: B targeted fixes (two test-only scripts, prepared offline; nothing applied)
Task: find why C135 mark 9 (LootProbe C135Reveal) fails and prepare the fix; also update C134 Rows (FxHarness rowsMark) to the Slice 12 sourcing.

ROOT CAUSE (R2-S12-REVEAL): (a), a probe artefact. The game behaves correctly.

1. The lines that differ. ChestCutscene._Snapshot writes two lines from state that lives for the whole session, so they carry over from one reveal to the next:
   - `bloom <Enabled> <Intensity>`, ChestCutscene.luau 2182-2185
   - `pulsegrade <Enabled> <Brightness>`, 2186-2192
   They read RewardFx's RewardBloom and RewardGrade on the camera.
   - RewardFx.postEffects (RewardFx.luau 133-155) makes the two objects on the first pulse of the session, parents them to the camera and never removes them. A frame from before the first pulse has neither line; every frame after it has both.
   - RewardFx.PostPulse (159-187) is called by the Stage cue (ChestCutscene.luau 1197, at 2.3 s, after LidOpen at 2.2 s). It starts a 0.12 s Rise tween towards the rarity's BloomPeak (Rare 0.2, Epic 0.35, Legendary 0.5, Mythic 0.7; Common and Uncommon have none). The Fall is behind a task.delay that checks pulseToken.
   - RewardFx.ClearPulse (190-200) runs from Stop (ChestCutscene.luau 1900). It sets Intensity and Brightness to 0 and Enabled to false and bumps the token, but it does not cancel the tweens.
   - So when a reveal is closed within 0.12 s of its Stage cue, as the probe does, the Rise tween runs on as soon as frames run. It lifts Intensity back to the peak (Brightness to peak x 0.15) while Enabled stays false. The token check then stops the Fall, so the value stays there until the next Stop zeroes it.
   - Inside one reading no frame runs (preview, seek and Close are synchronous), so every preview after the first reads `bloom false 0.000` and `pulsegrade false 0.000`.

2. Why only the Gem cases fail. Old LootProbe.c135Reveal (lines 967-978) took one baseline per chest, from the first case of each chest:
   - The Gem baseline (KillFx_Thunder) is the first preview of the reading, so it reads whatever the session had before the reading.
   - Every later preview follows a synchronous Close:
     - the Wood baseline,
     - all four Gem cases (Thunder included, which is why it failed against "its own" baseline),
     - the Wood case.
   - The Wood baseline and the Wood case both read `false 0.000`, so Poof passes.
   - The two lines are in every snapshot, so all five Gem pre-lid frames differ: 4 cases x 5 = 20 fails.
   - Both failing runs are deterministic, for these reasons:
     - Run 2. Run 1 ended with the Head_PrismHalo preview (Mythic): it was sought to RarityPop + 0.3, which passes Stage and pulses 0.7, then closed at once. The frames between the readings let the Rise tween finish. So run 2's Gem baseline read `bloom false 0.700` and `pulsegrade false 0.105` (or 0.5 / 0.075 if takeFlash's 3-a-second window refused that last pulse). Every later preview read 0.000. Fully explained.
     - Run 1. Step 6's real Gem reveal was the session's first. If it pulsed and played out, it left `false 0.000`, the same as the later previews. So run 1's failure says the camera held something else, most likely no RewardBloom or RewardGrade yet: stageRarity returns before PostPulse under a skip (ChestCutscene.luau 1193-1195), so a tapped-through reveal never pulses. The Gem baseline's own Stage pulse then created both objects, and every later frame has the two lines. The report does not record the camera before run 1, so this half is inferred, not read.

3. Weighing the other evidence.
   - feel-f1's C50 first run: `bloom false 0.500 <> bloom false 0.000` on its first case after earlier reveal work. This is the same carry-over, caught once before.
   - Part 2's C50 first run: `Wood Common:dup at 0.15s: cues Cut,Torch1 <> cues Cut`. This is a different line from the same class of fault (state left by an earlier reveal):
     - CutsceneProbe.runC50 (lines 193-194) calls api.Preview without api.Close() first. Its first case therefore replaced the playtester's last real reveal, still on its 30 s hold (RevealHoldSeconds).
     - Rewards.startReveal then passed `Instant` (replacedCutscene). ChestCutscene set CutAt = 0 (line 1756), so Torch1 (CutAt + Torch.FirstAt 0.1) had fired by 0.15 s. With CutAt 0.12 it fires at 0.22 s.
     - This cannot happen in C135Reveal: LootProbe.preview() calls api.Close() before every Preview (line 716), so no C135Reveal preview is ever Instant.
     - firstDifference prints only the first differing line, so any bloom difference further down that frame was hidden behind the cue line.
   - "No Gem pre-lid difference in any C50 run" fits too. C50 seeks only to 2.19 s, never reaches Stage and never pulses, so after its first Close all 52 cases read the same bloom state. That is also why C50 itself holds.
   - C123's Dormant Idle (camera left Scriptable by C50/C51) is another leftover, but not a mark 9 line. _Snapshot writes its camera line only after the cut, and there the camera is always Scriptable with its CFrame from the shot.
   - Every other snapshot line I checked depends only on the clock, the cue log or instances made fresh for each run:
     - clock, cues, sounds, clips,
     - camera and fov from fitShot,
     - the stage census (rig clone, chest clone, markers, dust; Temp, cubes and the stage are reset at Stop),
     - chest parts (PropClips from a fresh clone), rig pivot, torches, plates, lockglow, grade, item.
     None of them can differ between two previews that both follow a synchronous Close.

4. Not a real pre-lid leak (not (b)). Nothing of the effect exists, plays or is logged before LidOpen:
   - fxSlotOf is first read in the lidOpen cue (1054-1056). startFxReveal runs from rarityPop (1252-1254). updateFxReveal returns unless FxStarted (841). Stop clears previews only when FxSlot is set (1916). Debug().fx is nil without FxSlot (2045).
   - The bloom and grade lines are written only by RewardFx's pulse, never by the effect path.
   - They are disabled (Enabled false) at every pre-lid frame, so a player sees nothing.
   - Their value comes from the previous reveal, not from the won effect.

5. How sure:
   - High that these two lines are the cause. The code path is complete, it predicts exactly the observed pattern (Gem 20 fails, Wood passes, deterministic over two runs), and C50 has already caught the same lines once.
   - Moderate on run 1's exact entry state (inferred above).
   - No Studio read was made: an Edit-mode read cannot show run-time client camera state, so none would settle it.

6. The single reading that confirms it. In a play session, in the Client, after any C135Reveal once a frame has passed (no game module needed):
   ```lua
   local c = workspace.CurrentCamera
   local b, g = c:FindFirstChild("RewardBloom"), c:FindFirstChild("RewardGrade")
   return (if b then tostring(b.Enabled) .. " " .. b.Intensity else "no bloom") .. " | " .. (if g then tostring(g.Enabled) .. " " .. g.Brightness else "no grade")
   ```
   - Expected: `false 0.7 | false 0.105` (or `0.5 | 0.075`). Right after any probe Close in the same frame it reads `false 0 | false 0`.
   - With the new build, the second C135Reveal of a session reports the same thing itself, in `real.entry`: `at 0.22 s: bloom false 0.700 <> bloom false 0.000`. In a fresh session where nothing has pulsed yet, it reads "none".

ROOT CAUSE (R2-S12-C134ROWS): a stale test expectation. FxHarness rowsMark (lines 362-363) still demanded Slice 11's `#(row.Crates or {"?"}) == 0` and `row.InIndex == false`. MetaConfig's SLICE12_LOOT block (2250-2301, Theme.KitArt only, which is also the only state in which C134 exists) sets `row.Crates = pool; row.InIndex = nil` for all 21 rows. The reruns report counted exactly 21 Rows failures (8 shown + 13), all "row <id>", and no other kind.

THE FIX

- LootProbe (C135 mark 9), test code only:
  1. Each roll gets its own baseline (baselineOf): the same crate, rarity and id under NoFxReveal, taken straight before the roll. There are two pre-lid runs and the second is kept. The first is a settling run: its Stop puts the session state every reveal shares (bloom and grade above) into the state a Stop leaves. So the baseline and the roll both start from a Stop that came straight after frames short of the lid, and no roll depends on the rolls before it.
  2. Each differing frame now carries its first differing line, using a copy of CutsceneProbe's firstDifference: `<id>: the frame at 0.22 s differs from the baseline: <baseline line> <> <roll line>`.
  3. The control (NoFxReveal, nothing made at RarityPop + 0.3) now runs for all five rolls, not one per chest. It still runs first.
  4. New direct check: at every pre-lid frame of a roll, nothing of the effect reveal may exist: no Debug().fx, no KillFx holder on Terrain, no CosmeticFx room preview, no wisp. This replaces what a single shared baseline caught by accident (a leftover from an earlier roll) and also covers Terrain and CosmeticFx's tables, which _Snapshot does not see.
  5. New records, not fails: `real.entry` (what the previous reveal left; the confirming reading) and `cases[id].carried` (the settling run against the baseline).
- FxHarness (C134 Rows): the two Slice 11 conditions are removed, with a comment saying the column now belongs to C135 mark 1. C135 mark 1 (LootHarness poolsMark, 1058-1157) holds every pooled row's Crates against APPROVED_POOLS with sameSet, and InIndex for the 37 Slice 12 rows (newIds), which include these 21. It passed in this session. The other column checks (Slot, Name, Rarity, Set, ItemFx, Slots, Order, templates, budgets, Validate, client Order) and the control are byte-identical.
- I chose to move the column, not to copy the pools into FxHarness. A copy would be a third frozen copy of the P table (MetaConfig POOLS, LootHarness APPROVED_POOLS) that has to change with every one of Aiden's picks.
- Not touched: ChestCutscene, Rewards, RewardFx and every other game script; every Config.IsStudio guard (LootProbe.Init's assert, FxHarness's `Config.IsStudio and ServerStorage:FindFirstChild("VoxelTest")`); every switch line. Both files are Studio-only and stay publish-safe.

UNIFIED DIFF (full; also at scratchpad s12-fix1\fix1.diff)
```diff
--- a/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/LootProbe.luau
+++ b/src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/LootProbe.luau
@@ -34,15 +34,18 @@
 	                Copy.RewardsClaimed (t135Begin claims both Head tiers while fewer than all 15 are found), so that
 	                leg of the rule is always exercised
 	  "C135Reveal"  (mark 9) in the hub, on the hand-turned clock (Rewards._TestApi, ChestCutscene._Seek and _Snapshot):
-	                control ChestCutscene._SetBreak("NoFxReveal"): no effect instance at RarityPop + AT_POP; those runs are
-	                also each chest's baseline. Then KillFx_Thunder, WinFx_Beam, Aura_Ember and Trail_Storm (Gem) and
-	                KillFx_Poof (Wood): the frames before LidOpen equal the baseline; at RarityPop + AT_POP the effect is
-	                where decision 8 puts it (a KillFx holder within KILL_SLACK of the chest's base plus its template
-	                offset, a WinFx or Aura on the rig, the trail on the wisp with its template's texture and width, the
-	                wisp moving at least WISP_MOVE in WISP_GAP), the card from its v7 cell (or CosFx.CardImage when there
-	                is no cell); a KillFx or WinFx plays again at its ReplaySeconds; CosmeticFx's live sum within its cap
-	                at every SAMPLE_GAP; after the close no CosFx_ instance on Terrain or the stage, no wisp, room 0 and
-	                the town's scene back within CLOSE_WAIT. Head_PrismHalo keeps its stand and has no effect reveal
+	                control ChestCutscene._SetBreak("NoFxReveal"): no roll makes an effect instance at RarityPop + AT_POP.
+	                Then KillFx_Thunder, WinFx_Beam, Aura_Ember and Trail_Storm (Gem) and KillFx_Poof (Wood): the frames
+	                before LidOpen equal the roll's own NoFxReveal baseline, taken straight before it (baselineOf; fix
+	                round 1, R2-S12-REVEAL: one baseline per chest, taken first, read what the reveal before it had left
+	                on the camera), a differing frame named with its first differing line, and nothing of the effect
+	                reveal is there before the lid; at RarityPop + AT_POP the effect is where decision 8 puts it (a KillFx
+	                holder within KILL_SLACK of the chest's base plus its template offset, a WinFx or Aura on the rig,
+	                the trail on the wisp with its template's texture and width, the wisp moving at least WISP_MOVE in
+	                WISP_GAP), the card from its v7 cell (or CosFx.CardImage when there is no cell); a KillFx or WinFx
+	                plays again at its ReplaySeconds; CosmeticFx's live sum within its cap at every SAMPLE_GAP; after the
+	                close no CosFx_ instance on Terrain or the stage, no wisp, room 0 and the town's scene back within
+	                CLOSE_WAIT. Head_PrismHalo keeps its stand and has no effect reveal
 ]]
 
 local HttpService = game:GetService("HttpService")
@@ -715,14 +718,67 @@
 	return api.Preview(crateId, row.Rarity, false, id) == true
 end
 
--- The frames before the lid, as text.
-local function preLid(): { string }
+-- The frames before the lid, as text, and the most of an effect reveal any of them held: its slot read, a KillFx
+-- holder, a room preview or the wisp (0, since nothing reads the row before LidOpen).
+local function preLid(): ({ string }, number)
 	local frames: { string } = {}
+	local early = 0
 	for index, share in PRE_SHARES do
 		ChestCutscene._Seek(TIMES.LidOpen * share)
 		frames[index] = ChestCutscene._Snapshot()
+		early = math.max(early, revealMade() + (if ChestCutscene.Debug().fx then 1 else 0))
 	end
-	return frames
+	return frames, early
+end
+
+-- The first line two snapshots differ in, "a <> b", or "none" (CutsceneProbe's C50 reading).
+local function firstDifference(a: string, b: string): string
+	local linesA, linesB = string.split(a, "\n"), string.split(b, "\n")
+	for index = 1, math.max(#linesA, #linesB) do
+		if linesA[index] ~= linesB[index] then
+			return tostring(linesA[index]) .. " <> " .. tostring(linesB[index])
+		end
+	end
+	return "none"
+end
+
+-- The first frame two pre-lid runs differ in, with its first differing line, or "none".
+local function framesDifference(a: { string }, b: { string }): string
+	for index, share in PRE_SHARES do
+		if a[index] ~= b[index] then
+			return string.format(
+				"at %.2f s: %s",
+				TIMES.LidOpen * share,
+				firstDifference(a[index], b[index])
+			)
+		end
+	end
+	return "none"
+end
+
+-- A roll's own baseline: the same crate, rarity and id under NoFxReveal, straight before the roll, so no roll is held
+-- against a state another roll left. Two pre-lid runs, the second kept. The first settles what the last reveal left in
+-- state every reveal shares: RewardFx keeps RewardBloom and RewardGrade on the camera for the session (they are in
+-- every frame), and a pulse's tween can lift them back to its peak after Stop cleared them, until the next Stop clears
+-- them again. So the baseline and the roll each start from a Stop that came straight after frames short of the lid.
+-- carried: where the settling run differed from the baseline, as a record (it is not a fail).
+local function baselineOf(api: any, case: { Crate: string, Id: string }): ({ string }?, string)
+	ChestCutscene._SetBreak("NoFxReveal", true)
+	local runs: { { string } } = {}
+	for pass = 1, 2 do
+		if not preview(api, case.Crate, case.Id) then
+			break
+		end
+		runs[pass] = preLid()
+		api.Close()
+	end
+	ChestCutscene._SetBreak("NoFxReveal", false)
+	local settled, baseline = runs[1], runs[2]
+	if not settled or not baseline then
+		api.Close()
+		return nil, "none"
+	end
+	return baseline, framesDifference(settled, baseline)
 end
 
 -- The KillFx holders against the chest's base plus each template attachment's own offset: the worst error.
@@ -847,7 +903,7 @@
 		}
 end
 
--- One roll's reading, its frames before the lid held against its chest's baseline.
+-- One roll's reading, its frames before the lid held against its own baseline (baselineOf).
 local function revealCase(
 	api: any,
 	case: { Crate: string, Id: string },
@@ -861,18 +917,23 @@
 		api.Close()
 		return { id .. ": the reveal did not start" }, facts
 	end
-	for index, text in preLid() do
+	local frames, early = preLid()
+	for index, text in frames do
 		if text ~= baseline[index] then
 			table.insert(
 				fails,
 				string.format(
-					"%s: the frame at %.2f s differs from the baseline",
+					"%s: the frame at %.2f s differs from the baseline: %s",
 					id,
-					TIMES.LidOpen * PRE_SHARES[index]
+					TIMES.LidOpen * PRE_SHARES[index],
+					firstDifference(baseline[index], text)
 				)
 			)
 		end
 	end
+	if early > 0 then
+		table.insert(fails, string.format("%s: %d of its effect reveal before the lid", id, early))
+	end
 	-- The first seek past RarityPop is where the effect starts: its replays count from there.
 	local startedAt = TIMES.RarityPop + AT_POP
 	local seekAt = startedAt
@@ -964,13 +1025,13 @@
 		t.Close()
 	end
 	local api = t.Rewards._TestApi()
-	-- The control, and each chest's baseline: with NoFxReveal a won effect row rises as its card and plays nothing.
+	-- What the reveal before this reading left behind, as a record: the first roll's settling run against its baseline.
+	local _, entry = baselineOf(api, REVEAL_CASES[1])
+	-- The control: with NoFxReveal a won effect row rises as its card and plays nothing, for every roll.
 	ChestCutscene._SetBreak("NoFxReveal", true)
-	local baselines: { [string]: { string } } = {}
 	local made = -1
 	for _, case in REVEAL_CASES do
-		if not baselines[case.Crate] and preview(api, case.Crate, case.Id) then
-			baselines[case.Crate] = preLid()
+		if preview(api, case.Crate, case.Id) then
 			ChestCutscene._Seek(TIMES.RarityPop + AT_POP)
 			made = math.max(made, revealMade())
 			api.Close()
@@ -981,15 +1042,16 @@
 	local fails: { string } = {}
 	local cases: { [string]: any } = {}
 	for _, case in REVEAL_CASES do
-		local baseline = baselines[case.Crate]
+		local baseline, carried = baselineOf(api, case)
 		if not baseline then
 			table.insert(
 				fails,
-				case.Crate .. ": no baseline (the stage, the chest or the character is missing)"
+				case.Id .. ": no baseline (the stage, the chest or the character is missing)"
 			)
 			continue
 		end
 		local caseFails, facts = revealCase(api, case, baseline)
+		facts.carried = carried
 		cases[case.Id] = facts
 		for _, line in caseFails do
 			table.insert(fails, line)
@@ -1017,7 +1079,13 @@
 	return encode({
 		ok = control.failed and #fails == 0,
 		control = control,
-		real = { cases = cases, stand = stand, fails = fails, atlas = IconRects.Atlas },
+		real = {
+			cases = cases,
+			stand = stand,
+			fails = fails,
+			atlas = IconRects.Atlas,
+			entry = entry,
+		},
 	})
 end
 
--- a/src-mirror/ServerStorage/VoxelTest/FxHarness.luau
+++ b/src-mirror/ServerStorage/VoxelTest/FxHarness.luau
@@ -350,6 +350,9 @@
 		root:Destroy()
 	end
 	local fails: { string } = {}
+	-- Slice 12 (R2-S12-C134ROWS): Slice 11's "no chest, not in the Index" is gone. MetaConfig's SLICE12_LOOT pools all
+	-- 21 rows and lists them in the Index, and C135 mark 1 (LootHarness poolsMark) holds each row's Crates against
+	-- APPROVED_POOLS and its InIndex, so that column is checked there and not here.
 	for _, text in ROWS do
 		local w = split(text)
 		local row = COS.Rows[w[1]]
@@ -359,8 +362,6 @@
 			or row.Name ~= w[3]
 			or row.Rarity ~= w[4]
 			or (row.Set or "") ~= w[5]
-			or #(row.Crates or { "?" }) ~= 0
-			or row.InIndex ~= false
 		then
 			table.insert(fails, "row " .. w[1])
 		end
```

HOW THE MARKS WILL READ AFTER THE FIX (expected; not yet run)
- C135 mark 9:
  - real.entry is the record of the previous reveal's leftover: "none" in a fresh session, the bloom line after an earlier reading.
  - Control: the five NoFxReveal rolls at RarityPop + 0.3 make 0, so control.failed is true and made is 0.
  - Each roll: five frames equal to its own baseline, early 0, carried "none". carried can show a bloom line, as a record only, if closedClean ever yields a frame.
  - Every other fact is read as before.
  - So C135Reveal ok is true and LootMarks reads 12.
- The mark still fails on a real leak:
  - The baseline and the roll differ only in NoFxReveal, which only fxSlotOf reads, at LidOpen. That is after the last pre-lid seek (2.178 s).
  - So any effect started early on the stage or the rig changes the stage census line. It fails with that line named, for example `stage ...Attachment=7... <> stage ...Attachment=9...`.
  - An effect on Terrain, in CosmeticFx's room or on the wisp, or a slot read early, fails through `early`, even where _Snapshot does not look.
  - A leftover from an earlier roll is caught the same way, and by closedClean after each close.
- Cost: previews per reading go from 8 to 23 (2 entry + 5 control + 10 baseline + 5 rolls + 1 stand), all synchronous seeks.
- C134 Rows:
  - It should read `Rows 21 rows, 8 items, 34 templates, budgets, 0 problems | control problems 5` and pass.
  - Its control (the Validate fixture with 5 problems, which needs at least 3) is unchanged and still fails first.
  - So FxMarks reads 12 of 12. The chest and Index column is proved by C135 mark 1.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (prepared offline in the scratchpad; not applied in Studio)
- StarterPlayer.StarterPlayerScripts.Controllers.LootProbe (ModuleScript, 1085 -> 1153 lines) — C135Reveal: per-roll settled baseline, first differing line on each pre-lid fail, an early-effect check, the control over all five rolls, and the entry and carried records [rewrite of the C135Reveal section, 5 hunks]
- ServerStorage.VoxelTest.FxHarness (ModuleScript, 1229 -> 1230 lines) — rowsMark: Slice 11's no-chest and not-in-Index conditions removed; that column moves to C135 mark 1 [surgical]

SUMMARY NUMBERS (scratchpad s12-fix1\summary.json)
| Script | Class | Old bytes / djb2 | New bytes / djb2 |
|---|---|---|---|
| StarterPlayer.StarterPlayerScripts.Controllers.LootProbe | ModuleScript | 39153 / 2992131798 | 42066 / 198821416 |
| ServerStorage.VoxelTest.FxHarness | ModuleScript | 40090 / 2625555237 | 40339 / 1455563822 |
- Place digest: djb2 over the sorted `<dot path>|<className>|<bytes>|<djb2>` rows of all 155 scripts, joined with "\n".
  - My calculator reproduces 3143621453 from the unchanged src-mirror/.mirror-manifest.json, and again with the original LootProbe swapped back in.
  - Both old rows equal the mirror files.
  - Expected after the apply: 2611656116 (155 scripts, 2 rows changed).
- Files:
  - scratchpad s12-fix1\orig\ (LootProbe.luau, FxHarness.luau as in the mirror)
  - s12-fix1\new\ (the complete new files; LF, StyLua-formatted)
  - LootProbe.diff, FxHarness.diff, fix1.diff, summary.json, stylua-check.txt, selene.txt, gate-copy-output.txt
  - tools\digest.mjs, the calculator
  - Full path: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s12-fix1\

GATE RESULT (on a copy)
- Copy: the voxelwars foreman.json, selene.toml, stylua.toml, content\, releases\ and src-mirror\ copied to the scratchpad (s12-fix1\gate-copy\). Both new files were put in, and the copy's manifest rows set to the new bytes and hashes.
- Command: `node T-Interactive/pipeline/foreman.mjs mirror-gate <scratchpad>\s12-fix1\gate-copy`, exit 0.
- Result: MIRROR GATE PASSED, 155 scripts.
  - remote-audit 0 (handlers 28, callers 55)
  - exploit-lint 0, content-lint 0
  - schema-guard 0 (v3, hash unchanged)
  - selene 0, stylua 0
  - blocking 0
- Repo check: the gate wrote its last-gate.json inside the copy only, and `git status` shows the repo clean.
- Lint: StyLua --check (pipeline/vendor/stylua.exe, voxelwars stylua.toml) exits 0 on both files, and a deliberately broken copy exits 1, so the check is live. Selene (voxelwars selene.toml, std roblox) reports 0 errors, 0 warnings, 0 parse errors. No CR bytes.

REMOTES:
- None (no remote added, changed or handled)

INTERFACE CONTRACT:
- N/A

INSTANCES CREATED:
- None

ASSETS USED:
- None

SCHEMA MODULE: N/A (StatsService untouched; schema v3; src-mirror/ServerScriptService/Server/Services/StatsService.luau as in foreman.json)

FIXES APPLIED: (prepared offline; NOT applied in Studio)
- #1 [HIGH] R2-S12-REVEAL, StarterPlayer.StarterPlayerScripts.Controllers.LootProbe: each roll gets a settled NoFxReveal baseline of its own; fails name the first differing line; nothing of the effect reveal may exist before the lid; the control runs over all five rolls. VERIFIED (offline): full diff above; new\ file 42066 B / 198821416; StyLua and Selene clean; gate PASS on the copy.
- #2 [HIGH] R2-S12-C134ROWS, ServerStorage.VoxelTest.FxHarness: rowsMark drops the Slice 11 chest and Index conditions, and the column is held by C135 mark 1. VERIFIED (offline): diff above, old text absent and new comment present; 40339 B / 1455563822; StyLua and Selene clean; gate PASS on the copy.

VERIFICATION: (offline only; nothing was applied in Studio and no Studio call was made, read or write)
- [ ] Every script read back after writing in Studio
  Not applied: the Game Master applies new\ in Edit and checks bytes and djb2 per row and digest 2611656116. Offline: both new files start with --!strict and end with `return LootProbe` / `return FxHarness`, LF.
- [x] Remote cross-reference (R1): no remote touched
- [x] Purchase-finished handlers UI-only (R2): none touched; ProcessReceipt assignments unchanged (mirror-gate remote-audit 0)
- [x] Every handler rate-limited and validated (E5, R3): no handler touched
- [x] DataStore writes (E4): none touched; SCHEMA_VERSION = 3 (unchanged)
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2). Test code only: the only new values are the probe's existing PRE_SHARES and AT_POP.
- [ ] Instances proved with search_game_tree / inspect_instance
  No instance created; no Studio call in this run.
- [ ] get_console_output
  No Studio call in this run.
- [x] Offline: StyLua --check 0, Selene 0/0/0, mirror-gate PASS on a copy; digest calculator reproduces 3143621453 before computing 2611656116
- [x] Config.IsStudio guards and switch lines byte-identical (grep on old and new); the JSON shape LootHarness reads (ok, control.failed) is unchanged

ISSUES:
#1 [LOW]: RewardFx.ClearPulse leaves PostPulse's tweens running
Location: StarterPlayer.StarterPlayerScripts.Controllers.RewardFx, lines 159-200
Expected: a cleared pulse stays at 0.   Actual: closed within the 0.12 s Rise, RewardBloom and RewardGrade climb back to the peak while disabled, and the next pulse starts from that value.
Impact: none seen. In play it happens only if a reveal is closed or replaced within 0.12 s of its Stage cue. It is the root of R2-S12-REVEAL's carry-over, which this round neutralises in the probe.
Fix: luau-scripter — keep the Rise and Fall tweens and Cancel them in ClearPulse (game code, so not in this test-only round; C50 and C135 would then see 0 after every close).

#2 [LOW]: C50's first case can replace a reveal still on its hold
Location: StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe, runC50 lines 193-194
Expected: every C50 case starts with no reveal current.   Actual: there is no api.Close() before the first Preview. A real reveal on its 30 s hold makes that Preview Instant (CutAt 0), so the first case reads `cues Cut,Torch1` at 0.15 s. This is part 2's transient.
Impact: a false C50 mismatch right after real opens; the reruns pass.
Fix: luau-scripter — call api.Close() before api.SetProbe(true, nil) in runC50's loop, as LootProbe.preview does.

#3 [LOW]: Slice 12's spec did not move C134 Rows' chest and Index column
Location: roblox-architect-slice12-loot.md "Regressions to rerun" (C134 12 / 12); roblox-architect-slice11-vfx.md lines 106 and 325 (Crates NONE, InIndex false)
Expected: the Slice 12 spec names the C134 Rows change.   Actual: it expects 12 / 12 with the old column.
Impact: none after fix #2; a doc gap.
Fix: architect / Game Master — one line in the Slice 12 spec: "C134 Rows' chest and Index column moves to C135 mark 1".

WAITING ON AIDEN:
- None

TOTAL: 2 scripts, 2383 lines (LootProbe 1153, FxHarness 1230), prepared offline, nothing applied
READY FOR REVIEW
