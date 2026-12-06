=== REVIEW REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2, revision 2 re-review (PREPARED, NOT APPLIED)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-reviewer-feel-fix2-r2.md (returned as text; the Game Master files it)
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (FEEL spec, C153), plus:
- Aiden's "Quick, then sharpens" (2026-11-15);
- luau-scripter-feel-fix2-prep.md: "## Revision 2" and section 8 (the veil check);
- my review luau-reviewer-feel-fix2.md.
Task: re-review revision 2. It builds on my proposed-B and adds:
- a per-texture phase machine;
- seconds floors with a frame guard;
- new Theme rows and WardrobeRules checks.
Scope: FOCUSED.
- WardrobeStage was checked by the exact diff from proposed-B (429 lines, which I reviewed in full in round 1), plus a full read of the rewritten region :930-1209 and TryOnPiece :1700-1780.
- Theme and WardrobeRules were checked by their diffs against orig/, plus a read of WardrobeRules :210-245.
- 9 integration points checked: WardrobeProbe motionDone and its bound; live readers of the removed SettleFrames; the WardrobeRules requirers and the harness controls; the Theme switch block; section 8's 15 logs (exp/s1-3.json) against the code; gate_replay.mjs against stepPending; and my 4 proposed-B blocks.
- Out of scope: the 144 unchanged scripts.
Completeness: every in-scope script was read to its last line, and the counts matched.
- cmp: feel-fix2/base-B equals my proposed-B. The diff file reproduces exactly from proposed-B to new/.
- All 3 new/ files match the stated bytes, djb2 and lines: 80986/1710031355/2175, 33824/3729675930/956 and 73349/1375553533/2196. They end in `return <Name>` and start with `--!strict`.
Play session: none (Edit only).
- One read-only read-back at 21:05:10Z: scripts=147, digest=470214779, DevPlayLock nil.
- The 3 targets equal orig/: 79983/1504418537/2162, 32616/3917665966/932 and 56143/3216035792/1798.

FOREMAN FINDINGS: 0 received: MIRROR GATE PASSED
- I re-ran the checks on revision 2's gate/new (only the 3 targets differ from src-mirror):
  - mirror-gate: PASS, totals clean, 147.
  - StyLua 2.5.2 `--check`: clean on all 3.
  - Selene 0.29.0: 0/0/0.
  - replay.mjs: REPLAY OK (22 edits, and the whole alternate).
  - digest.mjs: 3499304362, then 679775813, then 2238731630, as stated.
- I ran the same checks with each of my proposed files below (proposed-C, proposed-D): PASS 147, StyLua clean, Selene 0/0/0.

ISSUES: 2 (CRITICAL 0, HIGH 0, MEDIUM 1, LOW 1)

#1 [MEDIUM]: A texture download that outlasts the meshes ends in "idle", and the gate swaps at once, before the renderer's own phase, which is the grey shell
Location: game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage, revision 2's new/WardrobeStage.luau, stepPending :1114-1118 (with nextPhase :1073-1085 and meshesIn :1143-1152). Mirror after apply: StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau.
Expected: "early" holds a texture's download (one asked for while a mesh is on its way) out of the count. The renderer's own phase follows a finished download by about one tick, as it follows the meshes.
- Section 8.3's strip 3 shows the follow: TrapperHat's texture and mesh both finished at frame 16, and its renderer phase started at 19, the same 3-frame tick StrawSunHat had.
- So the gate must allow a settle after the download, as it does after the meshes.
Actual: the settle (SettleSeconds and MinFrames) counts only from the last read that found a mesh on its way.
- early → idle happens when the download finishes. `idle` and done is ready.
- When a texture download ends later than the meshes plus the settle, no time is allowed for the renderer's request:
  - the floor has passed and meshesIn is true;
  - so the swap comes on the download's last read;
  - and the renderer's first phase comes about 3-4 frames later.
- This is not in section 8's logs, where TrapperHat's download ended on the same frame as its meshes.
- But it is plausible: a texture sheet bigger than its meshes, or a first room visit before the join preload has finished.
Proof (review-fix2\r2\synth.mjs): TrapperHat's shape with the download 10 frames longer than the meshes (meshes Loading 2-12, texture 2-22, renderer phase 25-38, 42 fps):
- revision 2 swaps at frame 22 (524 ms), texture idle, inside the grey gap;
- with this fix it swaps at frame 38 (905 ms), texture firstPhase.
- review-fix2\r2\gate_replay_fix.mjs replays all 15 of section 8's logs with and without the fix: **no replayed swap changes**.
Impact: on a first try-on whose texture download outlasts its meshes, the piece can be drawn untextured for about one texture phase (0.1-0.3 s). That is the round-1 complaint Aiden's rule is meant to end. This is exactly the area of the scripter's own #R2-1.
Fix: luau-scripter — treat a texture's "early" download as one of the meshes' downloads: while it is early, and on the read that finds it in, set MeshBusyAt and MeshBusyFrame, so the settle runs from there. The cost is at most SettleSeconds (or MinFrames) more, only for pieces with an early phase, and always within the cap.
- Byte-exact: C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\review-fix2\r2\blocks-r2.json (`proposedC`, 1 block; `proposedD` adds #2).
- Proven Source: review-fix2\r2\proposed-C\WardrobeStage.luau, **73743 bytes, djb2 954484070, 2204 lines**, `return WardrobeStage` last, `--!strict` first, LF only. The digest after all 3 steps is **4126011485**.
Current code (stepPending, :1114-1118):
```lua
			local waitingNow = FETCH_WAITING[status] == true
			local state = nextPhase(pending.TexState[id] or TEX_IDLE, waitingNow, meshWaiting)
			pending.TexState[id] = state
			pending.SawWaiting = pending.SawWaiting or waitingNow
			texReady = texReady and (state == TEX_DONE or (state == TEX_IDLE and not waitingNow))
```
Replacement code (paste as-is):
```lua
			local waitingNow = FETCH_WAITING[status] == true
			local was = pending.TexState[id] or TEX_IDLE
			local state = nextPhase(was, waitingNow, meshWaiting)
			pending.TexState[id] = state
			pending.SawWaiting = pending.SawWaiting or waitingNow
			if was == TEX_EARLY then
				-- Review fix2-r2 #1: a texture fetched beside the meshes counts as one of their downloads, so the
				-- meshes' settle runs again from the read that finds it in: the renderer's own phase follows it as it
				-- follows the meshes, however long after them it ends.
				pending.MeshBusyAt = now
				pending.MeshBusyFrame = renderFrames
			end
			texReady = texReady and (state == TEX_DONE or (state == TEX_IDLE and not waitingNow))
```
Why it is safe:
- meshesIn reads MeshBusyAt and MeshBusyFrame after this loop (:1143), in the same Heartbeat.
- meshWaiting is untouched, so a mesh still decides "early" as before.
- Debug keeps its shape; MeshBusyAt and MeshBusyFrame are not shown.

#2 [LOW]: warmGear leaves a replaced look's gear textures in TexState, so Debug's textures, phases and rule can carry stale entries
Location: WardrobeStage new/, warmGear :973-978
Expected: TexState holds the Folder's current textures (TexIds), each keeping its phase.
Actual: new ids are added, but ids of gear that was destroyed stay.
- The gate is safe: texReady loops over TexIds only.
- But loadReading's `phased` (rule), `textures` and the trail's `phases` loop over all of TexState.
- The common path leaves the stale entries "idle": a superseding outfit warms the old held look's gear, then Wardrobe's SetMatchLook replaces it in the same frame.
- A look change after a read could leave one "loading" or "early". That breaks the re-check's reading "textures each firstPhase or idle", which is a false fail.
Impact: Debug evidence only. No effect on the swap.
Fix: luau-scripter — rebuild TexState from TexIds in warmGear, keeping each kept id's phase.
- Byte-exact: blocks-r2.json `proposedD`, block 2 after block 1.
- Proven Source with #1: review-fix2\r2\proposed-D\WardrobeStage.luau, **73945 bytes, djb2 2372827079, 2206 lines**. The digest after all 3 steps is **2384208247**.
Current code (warmGear, :973-978):
```lua
	pending.MeshIds, pending.TexIds = contentKinds(warm)
	for _, id in pending.TexIds do
		if not pending.TexState[id] then
			pending.TexState[id] = TEX_IDLE
		end
	end
```
Replacement code (paste as-is):
```lua
	pending.MeshIds, pending.TexIds = contentKinds(warm)
	-- Review fix2-r2 #2: only the Folder's textures now, each keeping its phase, so a replaced look's gear leaves no
	-- entry in Debug's textures, phases or rule.
	local states: { [string]: string } = {}
	for _, id in pending.TexIds do
		states[id] = pending.TexState[id] or TEX_IDLE
	end
	pending.TexState = states
```

KID SAFETY:
- Paid grants: only in ProcessReceipt at ServerScriptService.Server.Services.ReceiptService. No purchase code is touched.
- ProcessReceipt count: 1, at ServerScriptService.Server.Services.ReceiptService (unchanged since my round-1 grep).
- PolicyService: not applicable. No paid random or trading path is touched.
- Free text between players: none. No TextBox, remote or text path is in the 3 files or my blocks.
- Client-supplied amount/reward/position/outcome: none. No remote, handler or fire is added or changed. All of it is client display.

VERIFIED CORRECT:
- Live safety (by reading and diff):
  - Theme's switch block (lines 1-40) is identical, and its change is confined to Wardrobe.WearFeel.Load (:1479-1496).
  - Only WardrobeStage, WardrobeRules and WardrobeProbe read the Load rows. The room loads only under Theme.Wardrobe.Enabled (IS_STUDIO), and WardrobeProbe only under Config.IsStudio.
  - No code anywhere reads SettleFrames: grep over the 147-file gate mirror found none.
  - The LIVE PROOF (47) agrees.
- My round-1 #1 and #2 still hold after the rewrite. Each proposed-B new_string occurs exactly once in revision 2:
  - **#2:** TryOnPiece's `lookNow` and `lookChange`.
  - **#1a:** the pending is registered before warmGear.
  - **#1b:** stepPending hands the copy to s.Spent, marks piecesReady and gearReady, then calls putOn (:1159-1179).
  - **#1c:** Leave sweeps stray TryOnWarm Folders.
- The phase machine against section 8 (exp/s1-3.json):
  - gate_replay.mjs faithfully models stepPending's rule: drawnAt, the floor, meshesIn, nextPhase and texReady. My base run reproduces the scripter's gate-replay.txt line for line.
  - Every replayed swap falls after the copy is drawn with a texture (Red's grey ends before 291 ms; PumpkinHat is soft at 509 ms). That is "quick, then sharpens".
- **#R2-1 ("early" rests on TrapperHat against StrawSunHat): the inference is sound for what the logs show.**
  - Both hats are in the same strip, and their later texture phases run on identical frames and ms (19-32, 36-51; 452, 765, 858, 1217 ms).
  - Only TrapperHat's texture also read Loading in frames 2-16, alongside its mesh. That is a download of a texture the join had not fetched (section 8.2: no shared ids).
  - The same alignment recurs across pieces: Frost and Patchwork at 2585/2844/2916/3127/3223/3463 ms; Autumn and Red at 2858/3142; PumpkinHat and BoleteCap at 2901/3111. So texture phases run on a renderer-wide tick of about 3-4 frames (95-120 ms), not per piece.
  - That supports MinSeconds 0.15 (at least one tick) and the MinFrames 6 guard (if the tick is frame-based).
  - **The one hole is #1 above.** The prep's sentence "The 'early' state makes the rule independent of the gap's length" is not accurate: the settle covers the gap, and with #1 it also covers a download that ends late.
- Stall and swap-twice (judged hardest):
  - Every state leaves on its first non-waiting read (loading → firstPhase, early → idle). firstPhase is sticky, and texReady reads only current TexIds.
  - Failure, TimedOut and Error count as done. A read stuck Loading or None, or a mesh that keeps flickering (each restarting the settle), ends at `timedOut` (MaxSeconds from TapAt, never reset). So nothing stalls short of, or beyond, the cap.
  - A pending leaves s.Pending before putOn and the immediate path never stores one, so no swap happens twice.
  - With the display asleep, DrawnAt stays nil, so it swaps at the cap ("cap"). The spent copy lives MaxSeconds.
  - C133's motionDone bound (1.2 + 0.5 + 0.1 s, plus TRY_WAIT 0.4 s head start) still covers it.
- Supersede, warmGear, Apply and Leave with the new fields:
  - A superseding tap builds a fresh TexState (idleStates of the template), MeshIds and TexIds, and clears DrawnAt, MeshBusy and SawWaiting. The held look's gear is then added by warmGear.
  - warmGear recomputes MeshIds and TexIds from the Folder, keeps the piece's phases, and resets WarmFrame and DrawnAt, so both floors count again from the gear's first draw. It deliberately keeps MeshBusy and the tap's cap.
  - Apply and Leave are unchanged: the new fields are plain data with no instance references.
  - stepSpent destroys after SettleSeconds and MinFrames, or MaxSeconds. Its afterSwap `meshWaiting` reads `Reading.meshIds` (the pending's list) and is boolean either way.
- Strict typing (by hand):
  - `local meshIds: { string }, texIds: { string } = {}, {}`, then a multiple assignment from `contentKinds`.
  - `pending.MeshIds, pending.TexIds = contentKinds(warm)` (field targets).
  - `math.round`; `if`-expressions in table fields.
  - The `busyAt == nil or busyFrame == nil or (now - busyAt ...)` chain refines both locals, as round 1's `busy == nil or ...` did.
  - `local floor = load[field]` (any) in WardrobeRules.
  - My blocks add only `local was` (string) and `local states: { [string]: string }`.
  - Script Analysis after apply remains the scripter's #R2-3.
- WardrobeRules:
  - The new rows pass: MinSeconds and SettleSeconds are in [0, MaxSeconds), and MinFrames is an integer of at least 1.
  - Both harness controls compare with `>=` (FeelHarness `#slow >= 1`; WardrobeHarness CONTROL_PROBLEMS_MIN 2), so they still fail as designed.
  - `rules_model.mjs` RULES MODEL OK matches the code as read.
- Conventions:
  - task.* only (no new task call); no deprecated API.
  - New tunables are Theme rows. TEX_* and RULE_* are named constants, and MS_PER_SECOND is a unit.
  - All logic runs on Heartbeat; RenderStepped only counts frames.
- Not confirmed (needs frames; roblox-playtester):
  - The room strips with the Icon3D grid live, which the hub check could not include.
  - Correct the diagnosis in #R2-1's Fix line, because SettleSeconds only matters after a mesh (or, with #1, an early download) was on its way:
    - a grey frame with `rule resident` and no mesh or early read in the trail means raise **MinSeconds**;
    - with a mesh or early read in the trail, raise **SettleSeconds**;
    - with `rule firstPhase`, the scripter's "count two phases" lever stands.
  - drawnMs and drawnFrames at another frame rate (#R2-2).
  - C133 13/13, C104, C130 8/8 and C125, still open from round 1.

WAITING ON AIDEN:
- None new. His "Quick, then sharpens" choice is recorded in the prep. The Studio save after the apply and the display-awake request are the Game Master's.

FIX ORDER:
1. #1: proposed-C, the minimum for PASS. Or #1 with #2: proposed-D, recommended, since the lists are regenerated either way; blocks-r2.json `proposedD`, in order.
2. luau-scripter regenerates edits/WardrobeStage.json, WardrobeStage.whole.json and summary.json:
   - proposed-C: WardrobeStage after 73743/954484070/2204, digest after all 3 = 4126011485;
   - proposed-D: 73945/2372827079/2206, digest after all 3 = 2384208247;
   - Theme and WardrobeRules are unchanged (step digests 3499304362 and 679775813).
3. Re-run replay, StyLua, Selene, the scratch mirror-gate, the LIVE PROOF and gate_replay. The replay should be unchanged, as my run shows.
4. Re-review for byte equality.
5. Apply in the prep's order (Theme, WardrobeRules, WardrobeStage), then the R2.7 re-check with the corrected grey-frame diagnosis.

VERDICT: NEEDS FIXES
