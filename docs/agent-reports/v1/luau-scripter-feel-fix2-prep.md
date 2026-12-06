=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2 (Wardrobe), R2-S10-FEEL fix round 2 (PREP ONLY: prepared and proved offline, NOT applied to Studio)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704, Team Create)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-feel-fix2-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (FEEL spec, C153), luau-scripter-feel-fix1-prep.md, luau-reviewer-feel-fix1.md, luau-reviewer-feel-fix1-r2.md, roblox-playtester-feel-fix1-recheck.md, wardrobe-art/feel-fix1/ (the Beanie, Phoenix and match-look Tank first-tap sheets)
Mode: B targeted fixes (prepare only; nothing applied to Studio or the repo)
Task: R2-FEEL-SWAP (HIGH), R2-FEEL-WAIT (MEDIUM), R2-FEEL-BACKTOMINE (MEDIUM), and the fix round 2 re-check plan

## Revision 3 (the re-review's proposed-D: luau-reviewer-feel-fix2-r2.md #1 and #2)

Offline only: no Studio call. Revision 2 is kept in `feel-fix2/rev2/` (`new/`, `edits/`, `summary.json`, `replay.txt`, `digest.txt`, `live-proof.txt`, `gate-replay.txt`, `rules-model.txt`, `write_new_r2.py`, `gate_replay.mjs`).

**What changed: WardrobeStage only, taken byte for byte from the re-review's proposed-D.**
- **The copy:** `new/WardrobeStage.luau` is a copy of `review-fix2\r2\proposed-D\WardrobeStage.luau`. `cmp` passes, and the live proof checks it again.
- **Theme and WardrobeRules** are revision 2's, byte-equal (`cmp` with `rev2/new/`).
- **Fix #1 [MEDIUM], `stepPending`:** every read of a texture whose phase *was* `early` re-arms `MeshBusyAt` and `MeshBusyFrame`.
  - A download beside the meshes now counts as one of their downloads.
  - So the meshes' `SettleSeconds` runs again from the read that finds it in, and the renderer's own phase is waited for however long the download outlasts the meshes.
- **Fix #2 [LOW], `warmGear`:** `TexState` is rebuilt from the Folder's textures only, each keeping its phase. A replaced look's gear leaves no stale entry in Debug's `textures`, `phases` or `rule`.
- **Diff from revision 2:** 2 hunks, 38 lines (`calc/r3-WardrobeStage.diff`). They are the 2 blocks of `blocks-r2.json` `proposedD`, each in the file exactly once.

**Read-backs and apply** (Studio = orig/: `scripts=147 digest=470214779`; the re-review read it at 21:05:10Z):

| Step | Script | Before (bytes / djb2 / lines) | After | Edits (`edits/`) | Digest after the step |
|---|---|---|---|---|---|
| 1 | Theme | 79983 / 1504418537 / 2162 | 80986 / 1710031355 / 2175 (unchanged from revision 2) | 1 | **3499304362** |
| 2 | WardrobeRules | 32616 / 3917665966 / 932 | 33824 / 3729675930 / 956 (unchanged from revision 2) | 2 | **679775813** |
| 3 | WardrobeStage | 56143 / 3216035792 / 1798 | **73945 / 2372827079 / 2206** (= proposed-D) | 22 surgical, or `WardrobeStage.whole.json` (1 whole-Source edit, the same result) | **2384208247** |

- The digest after all 3 steps is **2384208247**. That is the re-review's figure, verified by `calc/digest.mjs` over the mirror manifest (base 470214779, then 3499304362, 679775813, 2384208247).
- `calc/readback-hash.luau`'s note now reads 2384208247.
- Revision 2's digest was 2238731630, proposed-B's 1903650589, and revision 1's 1498287842.
- **Order and edges are unchanged.** Theme comes before WardrobeStage (a hard edge: the Load rows). The rollback order is WardrobeStage, WardrobeRules, Theme.
- The step-3 edits run against orig/ (the mirror), so they apply in one pass from Studio's current state.

**Proofs (all re-run on revision 3):**
- **Replay** (`calc/replay.mjs`): **REPLAY OK**. All 3 lists rebuild new/ byte for byte, and so does the whole alternate. Every old_string is unique at its turn (WardrobeStage 22 edits).
- **StyLua 2.5.2** `--check`: clean on all 3.
- **Selene 0.29.0:** 0 errors, 0 warnings, 0 parse errors. The planted control still gives 1 error and 1 warning.
- **Scratch mirror-gate on gate/new:** PASS, totals clean, 147. schema-guard reads version 3 / ac396a5502ad4479, unchanged. Its control (a planted `loadstring`) fails with E3 CRIT.
- **LIVE PROOF OK (49 checks).** Revision 2's 47, plus 2 new:
  - the 2 proposed-D blocks each occur once;
  - `new/WardrobeStage.luau` equals proposed-D.
  - Still checked: the 4 proposed-B blocks each occur once; every `LOAD.<row>` read exists in Theme; nothing reads `SettleFrames`.
- **gate_replay** (`calc/gate_replay.mjs`, now modelling the re-arm; `--rev2` turns it off):
  - **Section 8's 15 logs give the same swaps as revision 2,** line for line (`gate-replay.txt` equals `rev2/gate-replay.txt`). This confirms the re-review's finding.
  - **The `--rev2` model reproduces revision 2's file,** so the change is the re-arm alone.
- **Synthetic case for #1** (`calc/rearm_case.mjs`, `exp/synthetic/s9.json`, `calc/rearm-case.txt`):
  - the case, at 42 fps: meshes Loading at frames 2-10; the texture's download Loading at 2-25; the renderer's phase Loading at 29-40;
  - **revision 2** swaps `resident` at frame 26, before the renderer's phase: the grey shell #1 describes;
  - **revision 3** swaps `firstPhase` at frame 41 (976 ms), within the 1.2 s cap.

**#R2-1's grey-frame diagnosis, corrected** (R2.8 is edited to match; the re-check plan R2.7 points there):
- **a grey frame with `rule resident` and no mesh or early read in the trail:** raise **MinSeconds** (Theme);
- **a grey frame with a mesh or early read in the trail:** raise **SettleSeconds** (Theme);
- **a grey frame with `rule firstPhase`:** count two phases for that texture (code).

**Unchanged:** the R2.7 re-check expectations, the Theme rows and their reasons (R2.2), Debug's fields (R2.6), the issues #R2-2 and #R2-3, and the reviewer's (a)-(d) notes.

SCRIPTS MODIFIED (revision 3, prepared, NOT applied):
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2162 -> 2175 lines; 79983/1504418537 -> 80986/1710031355) [surgical, 1 edit; as revision 2]
- game.ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 932 -> 956 lines; 32616/3917665966 -> 33824/3729675930) [surgical, 2 edits; as revision 2]
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript, 1798 -> 2206 lines; 56143/3216035792 -> 73945/2372827079, = proposed-D) [22 edits, or the whole alternate]

REMOTES: None. SCHEMA MODULE: N/A (version 3 unchanged). WAITING ON AIDEN: None new. After apply, the Game Master files the usual Studio save and the display-awake request for the strips.

READY FOR REVIEW

## Revision 2 (Aiden's "quick, then sharpens"; the reviewer's proposed-B kept)

Offline only: no Studio call, no play session, no write. Revision 1 is kept in `feel-fix2/rev1/` (`new/`, `edits/`, `summary.json`, `replay.txt`, `digest.txt`, `live-proof.txt`, `write_new.py`).

**What changed, in short**
- **Base:** WardrobeStage starts from the reviewer's proven `review-fix2\proposed-B\WardrobeStage.luau` (66308 / 2802254436 / 2033).
  - Its 4 blocks are still in the result byte for byte, each exactly once: review fix2 #2 `lookChange`; #1a the pending registered before `warmGear`; #1b the copy handed to `s.Spent` before `putOn`; #1c Leave's sweep of stray `TryOnWarm` Folders.
  - Checked against `blocks.json` `proposedB` by the builder and again by the live proof.
- **The gate: Aiden's rule (2026-11-15).** On a first try-on, the swap comes once:
  - the piece's meshes are in;
  - each texture has finished its first phase (or was never asked for).
  - So the texture is drawn from the swap frame, perhaps soft for a moment, and sharpens during the drop and sparkle. It is never blank or a grey shell.
  - All floors are now **seconds**, so the rule holds at any frame rate.
  - **Unchanged:** the sound still plays at the tap, and a piece that settled earlier in the visit still swaps at the tap.
- **Theme rows** (`Wardrobe.WearFeel.Load`):
  - `MinSeconds 0.15` and `SettleSeconds 0.15` are new;
  - `MinFrames` 3 → 6, now a low-frame-rate guard on both floors;
  - `SettleFrames` is removed;
  - `MaxSeconds 1.2`, `VeilTransparency 0.99` and `WarmName` are unchanged.
- **WardrobeRules:** `wearFeelProblems` checks the new rows in the same guard style.
- **Debug().load:**
  - `last` gains `rule` (`firstPhase`, `resident`, `cap` or `cached`), `drawnMs`, `textures` (each texture's phase at the swap) and `meshIds`;
  - trail entries and afterSwap entries change shape;
  - `load` shows `minSeconds` and `settleSeconds` in place of `settleFrames`.

### R2.1 The swap rule (WardrobeStage `stepPending`, :1097; `nextPhase`, :1073)

Each Heartbeat, for a waiting try-on (`TryOnPiece` → `warmPiece`, unchanged):

1. **The copy's first drawn frame.** `DrawnAt` is the clock at the first Heartbeat after RenderStepped has run since the copy was parented, or since its gear was added (`warmGear` resets it).
2. **Floor.** It holds when `now - DrawnAt >= MinSeconds` and `renderFrames - WarmFrame >= MinFrames`.
3. **Meshes in.** No mesh id reads Loading or None now. Also, `SettleSeconds` and `MinFrames` drawn frames have passed since the last read that found a mesh on its way.
   - Failure, TimedOut and Error count as done, so the gate never stalls on them; the cap still holds.
4. **Textures.** Each texture id has a phase (`nextPhase`), changed by every read:
   - **idle + a Loading or None read:** goes **early** if a mesh is on its way now. That is a download beside the meshes, not the renderer's own request. Otherwise it goes **loading**.
   - **early + done:** back to **idle**, because the renderer's own phase can still come.
   - **loading + done:** goes **firstPhase** and stays there, whatever later phases bring.
   - A texture is ready when it is **firstPhase**, or **idle** and done now (never asked for).
5. **Swap** when 2, 3 and 4 all hold, or at **MaxSeconds** after the tap (`cap`).
   - Debug's `rule` is `firstPhase` if any texture finished a phase, else `resident`. The immediate path is `cached`.
   - With the display asleep nothing is drawn, so `DrawnAt` stays nil and only the cap swaps, as before.

**Why "early" exists** (section 8's own logs):
- TrapperHat's texture went Loading at drawn frame 2, together with its mesh, back to Success at 16, then Loading again at 19-31.
- StrawSunHat, in the same strip, had no frame-2 texture phase; its first phase was 19-31.
- Counting the frame-2 phase would have swapped TrapperHat in the 3-frame gap (16-18) before the texture's draw phase. That is the grey shell.
- The meshes' settle covers that gap: the measured texture request came 73-93 ms after the meshes, and the settle is 150 ms. The "early" state makes the rule independent of the gap's length.

**What the rule does on the veil check's logs.** The rule was replayed offline on `exp/s1-3.json`, one read per sample, at 42 fps (`calc/gate_replay.mjs` → `calc/gate-replay.txt`):

| Copy (strip, how it appeared) | Rule | Swap after the copy appeared | What the frames showed at that time |
|---|---|---|---|
| StrawSunHat (3, veiled at t0) | firstPhase | 769 ms (drawn frame 32) | (veiled; its fresh copy was crisp at the reveal) |
| TrapperHat (3, veiled at t0) | firstPhase | 769 ms (32) | (veiled; crisp at the flip) |
| Void (1, veiled at t0) | resident | 432 ms (18) | (veiled; crisp at the reveal) |
| Emerald (1, veiled at t0) | resident | 192 ms (8) | (veiled; crisp at the flip) |
| Knight (2, drawn at t0) | firstPhase | 697 ms (29) | — |
| Thunder (1, cold at the reveal) | resident | 568 ms (23) | drawn and textured from about +445 ms |
| Red (2, cold) | firstPhase | 291 ms (12) | red (textured) at +258 ms; grey at +111 |
| PumpkinHat (3, cold) | firstPhase | 509 ms (21) | textured, soft, at +442 ms; sharp at +724 |
| BoleteCap (3, far, then near) | firstPhase | 389 ms (16) | low detail until about +442 |
| Autumn (2, preload) | firstPhase | 263 ms (11) | soft at +111, sharp by +450 |
| Champion (2, far, then near) | firstPhase | 830 ms (35) | soft at +111, sharp by +258-450 |

- **Every replayed swap lands after the copy is drawn with its texture.** Each cold copy's frames are textured by its replayed swap time, at worst soft, and never grey or blank (Red's grey frames end before 291 ms). That is "quick, then sharpens".
- **The replayed swaps fall at 0.19-0.83 s,** which is Aiden's "about 0.4-0.8 s" on never-seen pieces.
- **Frost and Patchwork are excluded on purpose.** They were hidden by LocalTransparencyModifier and Transparency 1, which never asked for their textures, so they replay "resident" yet were grey at the reveal. The room never hides a copy that way; it uses the 0.99 veil.
- **Limits:** this is a replay of hub logs at 8 and 5 studs, not the room. The room strips stay the proof (reviewer's (d)).

### R2.2 The new Theme rows (`ReplicatedStorage.Shared.Theme`, `Wardrobe.WearFeel.Load`, :1479-1497)

```lua
			Load = {
				MaxSeconds = 1.2,
				MinSeconds = 0.15,
				SettleSeconds = 0.15,
				MinFrames = 6,
				VeilTransparency = 0.99,
				WarmName = "TryOnWarm",
			},
```

| Row | Value | From section 8.4 |
|---|---|---|
| `MinSeconds` | 0.15 | The latest first request after a copy appeared was drawn frame 5, 119 ms after it was parented (Champion), about 95 ms after its first drawn frame. The floor runs from the first drawn frame, so 150 ms leaves about 55 ms of margin |
| `SettleSeconds` | 0.15 | A texture was asked for 73-93 ms after its meshes came in (TrapperHat, StrawSunHat, Knight, PumpkinHat). The spent copy also stays this long after the swap |
| `MinFrames` | 6 | **Kept on purpose.** It is the lower bound on drawn frames for both floors and for the spent copy. The gaps were measured at 42 fps only: 4-5 frames. If they scale with frames rather than time, a slow client (for example 20 fps, 50 ms a frame) would pass 150 ms in 3 frames. 6 = frame 5 + 1, the reviewer's (c) rule. At 42-60 fps the seconds floors are the longer ones, so it costs nothing there |
| `MaxSeconds` | 1.2 (unchanged) | Now only the longest *first* texture phase matters. In the replay that ended at 0.83 s (Champion) and 0.77 s (the veiled hats). 1.2 leaves 0.37 s for a slower network or machine; a timed-out swap is recorded as `cap` |
| `SettleFrames` | removed | Its jobs are now `SettleSeconds` (after the last mesh read) and `MinFrames`. The live proof checks that no code reads it |

**Cost:**
- a resident piece's first tap in a visit swaps after the floor: 0.15 s, or 6 frames if longer;
- a cold piece swaps once its first texture phase ends: 0.2-0.85 s in the replay;
- a re-tap in the visit swaps at the tap (`cached`, unchanged);
- an outfit sent through the wait by review #2's `lookChange` is usually resident: about 0.15 s, against about 50 ms in revision 1.

### R2.3 WardrobeRules (`wearFeelProblems`, :215-241)

**What it checks:**
- `MinSeconds` and `SettleSeconds`: each a number from 0 to below `MaxSeconds`. A missing one stalls the room's frame step; one at the cap makes every first tap wait the cap.
- `MinFrames`: a whole number from 1.
- `VeilTransparency` in (0, 1), and `WarmName` a name, as in revision 1.
- `MaxSeconds > 0`, as in round 1.

**Model** (`calc/rules_model.mjs`, a line-for-line JS copy; `rules-model.txt`): **RULES MODEL OK**.
- The new rows give 0 problems.
- Round 1's `{ MaxSeconds = 0.5 }` gives 5.
- Revision 1's rows give 2 (no seconds rows).
- Each single bad row gives exactly 1: MinSeconds at the cap, SettleSeconds below 0, MinFrames 0 or 2.5, veil 1, empty WarmName.

**The harness controls still fail as designed:**
- FeelHarness's C153 Choice control (a deep copy with `Cape.RowGapSeconds 0.2`) carries the new Load rows, so it gains no problem and loses none; it still reports at least 1.
- WardrobeHarness C133 Rows' control is unchanged in kind.

### R2.4 Read-backs and apply order

**Studio = orig/** (19:12:01Z, 19:51:18Z; the reviewer's read at 20:17:48Z): `scripts=147 digest=470214779`.

| Step | Script | Before (bytes / djb2 / lines) | After | Edits | Digest after the step |
|---|---|---|---|---|---|
| 1 | Theme | 79983 / 1504418537 / 2162 | **80986 / 1710031355 / 2175** | 1 | 3499304362 |
| 2 | WardrobeRules | 32616 / 3917665966 / 932 | **33824 / 3729675930 / 956** | 2 | 679775813 |
| 3 | WardrobeStage | 56143 / 3216035792 / 1798 | **73349 / 1375553533 / 2196** | 22, or `WardrobeStage.whole.json` (1 whole-Source edit, the same result) | **2238731630** |

- **Hard edge:** Theme comes before WardrobeStage, which reads `MinSeconds`, `SettleSeconds` and `MinFrames`.
- **Rollback order:** WardrobeStage, WardrobeRules, Theme. The old WardrobeStage reads only `MaxSeconds`.
- **Read-back chunk:** `calc/readback-hash.luau`, its note updated to 2238731630.
- Revision 1's after-digest was 1498287842; proposed-B's, by the reviewer, 1903650589.

**Proofs (all re-run on revision 2):**
- `calc/replay.mjs`: **REPLAY OK**. All 3 lists and the whole alternate rebuild new/ byte for byte, and every old_string is unique at its turn.
- **StyLua 2.5.2** `--check`: clean on all 3.
- **Selene 0.29.0:** 0 errors, 0 warnings, 0 parse errors. One shadowing warning (WardrobeRules' `seconds`) was found and fixed by naming the local `floor`.
- **Scratch mirror-gate on gate/new:** PASS, totals clean, 147, and schema version 3 / ac396a5502ad4479 unchanged. Its control (a planted `loadstring` in WardrobeStage) fails with E3 CRIT.
- **LIVE PROOF OK (47 checks).** Revision 1's 44, plus 3 new:
  - every `LOAD.<row>` WardrobeStage reads exists in Theme's Load block;
  - no code reads `SettleFrames`;
  - each proposed-B block occurs exactly once.
  - The Theme changes are confined to lines 1479-1496, inside `Wardrobe.WearFeel.Load`.
- `calc/gate_replay.mjs` (R2.1) and `calc/rules_model.mjs` (R2.3).

### R2.5 The exact diff from proposed-B (WardrobeStage; `calc/r2-from-proposedB-WardrobeStage.diff`)

```diff
--- proposed-B/WardrobeStage.luau
+++ new/WardrobeStage.luau
@@ -18,11 +18,14 @@
 	  Apply(slot, id?, motion?)   one slot on the clone at once; nil or "" is the default look, or nothing. motion:
 	                              TryOn(slot) after it (R2-S10-FEEL). It drops a TryOnPiece still waiting for the slot
 	  TryOnPiece(slot, id, sparkle, rarity?)  a card's try-on (FEEL fix rounds 1-2): the old piece stays until the new
-	                              one can be drawn. From the tap a veiled copy of it (WearFeel.Load.VeilTransparency:
-	                              drawn, not seen) sits in place on the stage, so the renderer fetches what it draws with
-	                              then; the swap waits until that copy has been drawn Load.MinFrames frames and its
-	                              content ids have read Success for Load.SettleFrames drawn frames, at most Load.
-	                              MaxSeconds after the tap. Then the swap, Sparkle(slot, rarity) when sparkle, and
+	                              one can be drawn whole. From the tap a veiled copy of it (WearFeel.Load.
+	                              VeilTransparency: drawn, not seen) sits in place on the stage, so the renderer fetches
+	                              what it draws with then. Revision 2, Aiden's "quick, then sharpens": the swap waits
+	                              until the copy has been drawn for Load.MinSeconds, its meshes read Success with Load.
+	                              SettleSeconds since the last one on its way, and each texture has finished its first
+	                              phase or was never asked for (it may sharpen after), at most Load.MaxSeconds after the
+	                              tap; each floor also lasts Load.MinFrames drawn frames. Then the swap, Sparkle(slot,
+	                              rarity) when sparkle, and
 	                              TryOn(slot) start in one frame. A piece that settled this visit, or a slot with no kit
 	                              template, swaps at once. The last tap wins: a later call or Apply on the slot drops the
 	                              wait and its copy, so nothing stacks
@@ -43,13 +46,14 @@
 	                              new one stay within Budgets.RoomParticles, else it is refused (false); none under
 	                              reduced motion
 	  Model(), Clone(), SetFlexListener(fn?), Debug()  Debug().load: the try-ons still waiting by slot, the veiled
-	                              copies alive, and the last swap's wait, drawn frames and fetch reads (at the tap, each
-	                              change while it waited, at the swap and after it), frames and Unix ms
+	                              copies alive, and the last swap's rule (firstPhase, resident, cap or cached), wait,
+	                              drawn time and frames, each texture's phase, and fetch reads (at the tap, each change
+	                              while it waited, at the swap and after it), frames and Unix ms
 	Studio only: _SetBreak(name, on) for a check's control (NoCut, CameraTurns, LapInPlace, KeepStage, WorldLight, and
 	SparkleAnyRarity: every rarity takes WearSparkle's box).
 	Everything per frame runs on Heartbeat, never RenderStepped, so the room keeps working while the display sleeps. The one
-	RenderStepped connection only counts drawn frames for a try-on's wait: with the display asleep none are drawn, and a
-	waiting try-on swaps at Load.MaxSeconds.
+	RenderStepped connection only counts drawn frames for a try-on's wait (when its copy was first drawn, and the
+	MinFrames floors): with the display asleep none are drawn, and a waiting try-on swaps at Load.MaxSeconds.
 ]]
 
 local ContentProvider = game:GetService("ContentProvider")
@@ -101,6 +105,21 @@
 }
 local GEAR = META.ClassGear -- nil with Theme.Polish off: no class gear to draw veiled
 local GEAR_FOLDER = "Gear" -- in a veiled copy's Folder: the held class look's gear (fix round 2)
+-- Revision 2: a texture's phase while its piece waits. Early: asked for while a mesh was still on its way (a
+-- download beside the meshes, not yet the renderer's own request); idle: no phase counted yet; loading: a phase the
+-- renderer asked for once the meshes were in; firstPhase: that phase finished, so the texture draws, perhaps soft,
+-- and sharpens in its later phases after the swap.
+local TEX_IDLE = "idle"
+local TEX_EARLY = "early"
+local TEX_LOADING = "loading"
+local TEX_DONE = "firstPhase"
+-- Which rule swapped a try-on, for Debug: a texture finished its first phase, none was asked for, the cap, or the
+-- piece had settled earlier this visit.
+local RULE_FIRST_PHASE = TEX_DONE
+local RULE_RESIDENT = "resident"
+local RULE_CAP = "cap"
+local RULE_CACHED = "cached"
+local MS_PER_SECOND = 1000
 -- Shared.Wear's Options.Context values: the room's preview, and its "In a match as" look (Slice 10 decision 13).
 local WEAR_CONTEXT_ROOM = "Room"
 local WEAR_CONTEXT_MATCH = "Match"
@@ -136,11 +155,12 @@
 }
 -- A card's try-on waiting until its piece can be drawn (FEEL fix rounds 1-2). Warm: the veiled copy's Folder on the
 -- stage (the piece, and with a held look its class gear), drawn since the tap; nil when it swaps at once. Ids: the
--- content ids Warm draws with, read each Heartbeat. WarmFrame: renderFrames when Warm last changed; BusyFrame:
--- renderFrames at the last read that found an id still on its way (nil: none yet). HeldLook: a class match look asked
--- for while an outfit waits, put on with it at the swap (SetMatchLook); GearFor: the class whose gear Warm holds.
--- Trail (each changed read, by drawn frames since the tap), LastRead, FetchAtTap and the tap's clock, frames and Unix
--- ms are for Debug.
+-- content ids Warm draws with; MeshIds and TexIds the same by kind, read each Heartbeat (revision 2), with TexState
+-- each texture's phase. WarmFrame: renderFrames when Warm last changed; DrawnAt: the clock at the first Heartbeat after
+-- Warm was next drawn (nil: not yet). MeshBusyAt and MeshBusyFrame: the clock and renderFrames at the last read that
+-- found a mesh on its way (nil: none yet); SawWaiting: any read found an id on its way. HeldLook: a class match look
+-- asked for while an outfit waits, put on with it at the swap (SetMatchLook); GearFor: the class whose gear Warm holds.
+-- Trail (each changed read), LastRead, FetchAtTap and the tap's clock, frames and Unix ms are for Debug.
 type Pending = {
 	Slot: string,
 	Id: string,
@@ -150,8 +170,14 @@
 	Warm: Folder?,
 	GearFor: string?,
 	Ids: { string },
+	MeshIds: { string },
+	TexIds: { string },
+	TexState: { [string]: string },
 	WarmFrame: number,
-	BusyFrame: number?,
+	DrawnAt: number?,
+	MeshBusyAt: number?,
+	MeshBusyFrame: number?,
+	SawWaiting: boolean,
 	Trail: { { [string]: any } },
 	LastRead: string,
 	FetchAtTap: { [string]: number },
@@ -160,8 +186,9 @@
 	TapRender: number,
 	TapUnix: number,
 }
--- A veiled copy after its swap (fix round 2): kept Load.SettleFrames drawn frames more, so what it fetched stays in use
--- while the worn piece is first drawn; each changed read of its ids meanwhile goes to the swap's reading (afterSwap).
+-- A veiled copy after its swap (fix round 2): kept Load.SettleSeconds and Load.MinFrames drawn frames more (revision
+-- 2), so what it fetched stays in use while the worn piece is first drawn; each changed read of its ids meanwhile goes
+-- to the swap's reading (afterSwap).
 type Spent = {
 	Warm: Folder,
 	Ids: { string },
@@ -798,14 +825,51 @@
 	return ids
 end
 
+-- Revision 2: the same ids by kind, since the swap rule reads a mesh and a texture differently.
+local function contentKinds(root: Instance): ({ string }, { string })
+	local meshes: { string } = {}
+	local textures: { string } = {}
+	local function add(list: { string }, id: string)
+		if id ~= "" and not table.find(list, id) then
+			table.insert(list, id)
+		end
+	end
+	for _, inst in root:GetDescendants() do
+		if inst:IsA("MeshPart") then
+			add(meshes, inst.MeshId)
+			add(textures, inst.TextureID)
+		elseif inst:IsA("Decal") then
+			add(textures, inst.Texture)
+		elseif inst:IsA("SpecialMesh") then
+			add(meshes, inst.MeshId)
+			add(textures, inst.TextureId)
+		end
+	end
+	return meshes, textures
+end
+
+-- Each texture id idle: no phase counted yet.
+local function idleStates(ids: { string }): { [string]: string }
+	local states: { [string]: string } = {}
+	for _, id in ids do
+		states[id] = TEX_IDLE
+	end
+	return states
+end
+
+-- One id's ContentProvider fetch status now, by name ("Error" when the read fails).
+local function statusOf(id: string): string
+	local ok, name = pcall(function(): string
+		return ContentProvider:GetAssetFetchStatus(id).Name
+	end)
+	return if ok then name else "Error"
+end
+
 -- Each id's ContentProvider fetch status now, counted by status name.
 local function fetchCounts(ids: { string }): { [string]: number }
 	local counts: { [string]: number } = {}
 	for _, id in ids do
-		local ok, name = pcall(function(): string
-			return ContentProvider:GetAssetFetchStatus(id).Name
-		end)
-		local key = if ok then name else "Error"
+		local key = statusOf(id)
 		counts[key] = (counts[key] or 0) + 1
 	end
 	return counts
@@ -906,7 +970,14 @@
 	folder.Parent = warm
 	pending.GearFor = classId
 	pending.Ids = contentIds(warm)
+	pending.MeshIds, pending.TexIds = contentKinds(warm)
+	for _, id in pending.TexIds do
+		if not pending.TexState[id] then
+			pending.TexState[id] = TEX_IDLE
+		end
+	end
 	pending.WarmFrame = renderFrames
+	pending.DrawnAt = nil -- the floor counts again from the gear's first drawn frame
 end
 
 -- A dropped try-on takes its veiled copy with it.
@@ -949,10 +1020,12 @@
 	WardrobeStage.TryOn(slot)
 end
 
--- Debug's reading of a swap (fix rounds 1-2). drawnFrames: frames drawn with the veiled copy (since its gear, when an
--- outfit's look added it) before the swap; sawWaiting: a read found an id still on its way, so the renderer asked for
--- more than the join's preload had; trail: each changed read while it waited, by drawn frames since the tap;
--- afterSwap: the same after the swap, by drawn frames since it, while the copy stays (stepSpent).
+-- Debug's reading of a swap (fix rounds 1-2). rule (revision 2): firstPhase (a texture finished its first phase),
+-- resident (none was asked for), cap, or cached. drawnFrames and drawnMs: drawn with the veiled copy (since its gear,
+-- when an outfit's look added it) before the swap; sawWaiting: a read found an id on its way, so the renderer asked
+-- for more than the join's preload had; textures: each texture's phase at the swap; meshIds: for stepSpent; trail:
+-- each changed read while it waited (ms and drawn frames since the tap, meshes, textures, phases); afterSwap: the
+-- changed reads after the swap while the copy stays (stepSpent).
 local function loadReading(
 	pending: Pending,
 	cached: boolean,
@@ -960,15 +1033,28 @@
 	waited: number,
 	atSwap: { [string]: number }
 ): { [string]: any }
+	local phased = false
+	for _, state in pending.TexState do
+		phased = phased or state == TEX_DONE
+	end
+	local drawnAt = pending.DrawnAt
 	return {
 		slot = pending.Slot,
 		id = pending.Id,
+		rule = if cached
+			then RULE_CACHED
+			elseif timedOut then RULE_CAP
+			elseif phased then RULE_FIRST_PHASE
+			else RULE_RESIDENT,
 		cached = cached,
 		waited = waited,
 		timedOut = timedOut,
 		drawnFrames = renderFrames - pending.WarmFrame,
-		sawWaiting = pending.BusyFrame ~= nil,
+		drawnMs = if drawnAt then math.round((os.clock() - drawnAt) * MS_PER_SECOND) else nil,
+		sawWaiting = pending.SawWaiting,
 		gear = pending.GearFor,
+		textures = table.clone(pending.TexState),
+		meshIds = pending.MeshIds,
 		trail = pending.Trail,
 		fetchAtTap = table.clone(pending.FetchAtTap),
 		fetchAtSwap = atSwap,
@@ -982,26 +1068,89 @@
 	}
 end
 
--- Each Heartbeat while the room is open: a waiting try-on swaps once its veiled copy has been drawn LOAD.MinFrames
--- frames and every id it draws with has read Success (or failed for good) for LOAD.SettleFrames drawn frames since the
--- last read that found one still on its way; or once LOAD.MaxSeconds have passed since the tap, whichever comes first.
+-- One texture's phase after a read (revision 2): a request while a mesh is on its way is a download (early), and
+-- the phase that counts is one the renderer asks for once the meshes are in; firstPhase stays, whatever comes next.
+local function nextPhase(state: string, waiting: boolean, meshWaiting: boolean): string
+	if waiting then
+		if state == TEX_IDLE then
+			return if meshWaiting then TEX_EARLY else TEX_LOADING
+		end
+		return state
+	elseif state == TEX_EARLY then
+		return TEX_IDLE -- the download is in: the renderer's own phase may still come
+	elseif state == TEX_LOADING then
+		return TEX_DONE
+	end
+	return state
+end
+
+-- Each Heartbeat while the room is open (revision 2, Aiden's "quick, then sharpens"): a waiting try-on swaps once its
+-- veiled copy can be drawn whole, which is when all of these hold:
+-- * the copy has been drawn, LOAD.MinSeconds and LOAD.MinFrames drawn frames ago or more (in the veil check the
+--   renderer's request showed by drawn frame 5, 119 ms);
+-- * every mesh reads done (Success, or failed for good), with LOAD.SettleSeconds and LOAD.MinFrames drawn frames since
+--   the last read that found one on its way (a texture was asked for up to 93 ms after its meshes);
+-- * every texture has finished one phase asked for once the meshes were in (firstPhase: it draws, perhaps soft, and
+--   sharpens in its later phases after the swap), or is idle and done now (resident: never asked for).
+-- Or once LOAD.MaxSeconds have passed since the tap (cap). With the display asleep no frame is drawn, so only the cap.
 -- A settled piece (and its gear) swaps at the tap for the rest of the visit. Its copy stays a little longer (stepSpent).
 local function stepPending(s: Session, now: number)
 	for slot, pending in s.Pending do
+		if not pending.DrawnAt and renderFrames > pending.WarmFrame then
+			pending.DrawnAt = now
+		end
+		local meshCounts = fetchCounts(pending.MeshIds)
+		local meshWaiting = waitingIn(meshCounts)
+		if meshWaiting then
+			pending.MeshBusyAt = now
+			pending.MeshBusyFrame = renderFrames
+			pending.SawWaiting = true
+		end
+		local texReady = true
+		local texCounts: { [string]: number } = {}
+		for _, id in pending.TexIds do
+			local status = statusOf(id)
+			texCounts[status] = (texCounts[status] or 0) + 1
+			local waitingNow = FETCH_WAITING[status] == true
+			local state = nextPhase(pending.TexState[id] or TEX_IDLE, waitingNow, meshWaiting)
+			pending.TexState[id] = state
+			pending.SawWaiting = pending.SawWaiting or waitingNow
+			texReady = texReady and (state == TEX_DONE or (state == TEX_IDLE and not waitingNow))
+		end
 		local counts = fetchCounts(pending.Ids)
 		local read = readText(counts)
-		local waiting = waitingIn(counts)
-		if waiting then
-			pending.BusyFrame = renderFrames
-		end
-		if read ~= pending.LastRead then
-			pending.LastRead = read
-			table.insert(pending.Trail, { frame = renderFrames - pending.TapRender, read = read })
+		local phases: { [string]: number } = {}
+		for _, state in pending.TexState do
+			phases[state] = (phases[state] or 0) + 1
+		end
+		local meshRead, texRead, phaseRead =
+			readText(meshCounts), readText(texCounts), readText(phases)
+		local line = meshRead .. " | " .. texRead .. " | " .. phaseRead
+		if line ~= pending.LastRead then
+			pending.LastRead = line
+			table.insert(pending.Trail, {
+				ms = math.round((now - pending.TapAt) * MS_PER_SECOND),
+				frame = renderFrames - pending.TapRender,
+				meshes = meshRead,
+				textures = texRead,
+				phases = phaseRead,
+			})
 		end
-		local busy = pending.BusyFrame
-		local ready = not waiting
+		local drawnAt = pending.DrawnAt
+		local floorPassed = drawnAt ~= nil
+			and now - drawnAt >= LOAD.MinSeconds
 			and renderFrames - pending.WarmFrame >= LOAD.MinFrames
-			and (busy == nil or renderFrames - busy >= LOAD.SettleFrames)
+		local busyAt, busyFrame = pending.MeshBusyAt, pending.MeshBusyFrame
+		local meshesIn = not meshWaiting
+			and (
+				busyAt == nil
+				or busyFrame == nil
+				or (
+					now - busyAt >= LOAD.SettleSeconds
+					and renderFrames - busyFrame >= LOAD.MinFrames
+				)
+			)
+		local ready = floorPassed and meshesIn and texReady
 		local timedOut = not ready and now - pending.TapAt >= LOAD.MaxSeconds
 		if ready or timedOut then
 			s.Pending[slot] = nil
@@ -1032,24 +1181,26 @@
 	end
 end
 
--- After its swap a veiled copy stays LOAD.SettleFrames drawn frames (LOAD.MaxSeconds when none are drawn), and each
--- changed read of its ids goes to the swap's reading: one still on its way there means the worn piece asked for what
--- its copy had not.
+-- After its swap a veiled copy stays LOAD.SettleSeconds and LOAD.MinFrames drawn frames (LOAD.MaxSeconds when none
+-- are drawn), and each changed read of its ids goes to the swap's reading, with whether a mesh was on its way again:
+-- a texture's later phase there is the sharpening Aiden chose (revision 2), and a mesh is not expected.
 local function stepSpent(s: Session, now: number)
 	for index = #s.Spent, 1, -1 do
 		local spent = s.Spent[index]
 		local read = readText(fetchCounts(spent.Ids))
 		if read ~= spent.LastRead then
 			spent.LastRead = read
-			table.insert(
-				spent.Reading.afterSwap,
-				{ frame = renderFrames - spent.SwapRender, read = read }
-			)
+			local meshIds = spent.Reading.meshIds
+			table.insert(spent.Reading.afterSwap, {
+				ms = math.round((now - spent.SwapAt) * MS_PER_SECOND),
+				frame = renderFrames - spent.SwapRender,
+				read = read,
+				meshWaiting = type(meshIds) == "table" and waitingIn(fetchCounts(meshIds)),
+			})
 		end
-		if
-			renderFrames - spent.SwapRender >= LOAD.SettleFrames
-			or now - spent.SwapAt >= LOAD.MaxSeconds
-		then
+		local settled = now - spent.SwapAt >= LOAD.SettleSeconds
+			and renderFrames - spent.SwapRender >= LOAD.MinFrames
+		if settled or now - spent.SwapAt >= LOAD.MaxSeconds then
 			spent.Warm:Destroy()
 			table.remove(s.Spent, index)
 		end
@@ -1282,7 +1433,7 @@
 	end
 end
 
--- Fix round 2: drawn frames, counted only while the room is open (a try-on's wait).
+-- Fix round 2: drawn frames, counted only while the room is open (a try-on's wait: its first drawn frame and floors).
 local function countRender()
 	renderFrames += 1
 end
@@ -1549,9 +1700,10 @@
 end
 
 -- FEEL fix rounds 1-2 (F3 #1, R2-FEEL-SWAP): a card's try-on. The old piece stays until the new one can be drawn:
--- from the tap its veiled copy is drawn in place (warmPiece), and stepPending swaps once that copy has settled, never
--- later than WearFeel.Load.MaxSeconds after the tap; then the swap, its sparkle and its motion start in one frame. A
--- piece that settled this visit (an outfit tried under a class look: with that class's gear too), or a slot with no kit
+-- from the tap its veiled copy is drawn in place (warmPiece), and stepPending swaps once that copy can be drawn whole
+-- (revision 2: meshes in, each texture's first phase done), never later than WearFeel.Load.MaxSeconds after the tap;
+-- then the swap, its sparkle and its motion start in one frame. A piece that settled this visit (an outfit tried
+-- under a class look: with that class's gear too), or a slot with no kit
 -- template, swaps at once. The last tap wins: this call, or an Apply on the slot, drops any earlier wait for it and its
 -- copy. A second tap on the piece already waiting keeps that wait, so it swaps once.
 function WardrobeStage.TryOnPiece(slot: string, id: string, sparkle: boolean, rarity: string?)
@@ -1568,6 +1720,10 @@
 	dropWarm(waiting)
 	local template = if Wear.WornName(slot) then Wear.Template(id) else nil
 	local ids = if template then contentIds(template) else {}
+	local meshIds: { string }, texIds: { string } = {}, {}
+	if template then
+		meshIds, texIds = contentKinds(template) -- the veiled copy is the template's clone: the same ids
+	end
 	local heldLook = if waiting then waiting.HeldLook else nil -- a superseded outfit's held look carries over
 	local pending: Pending = {
 		Slot = slot,
@@ -1578,8 +1734,14 @@
 		Warm = nil,
 		GearFor = nil,
 		Ids = ids,
+		MeshIds = meshIds,
+		TexIds = texIds,
+		TexState = idleStates(texIds),
 		WarmFrame = renderFrames,
-		BusyFrame = nil,
+		DrawnAt = nil,
+		MeshBusyAt = nil,
+		MeshBusyFrame = nil,
+		SawWaiting = false,
 		Trail = {},
 		LastRead = "",
 		FetchAtTap = fetchCounts(ids),
@@ -2013,8 +2175,9 @@
 			warmCopies = warmCopies,
 			last = if lastLoad then table.clone(lastLoad) else nil,
 			maxSeconds = LOAD.MaxSeconds,
+			minSeconds = LOAD.MinSeconds,
+			settleSeconds = LOAD.SettleSeconds,
 			minFrames = LOAD.MinFrames,
-			settleFrames = LOAD.SettleFrames,
 			frame = frameCount,
 			renderFrame = renderFrames,
 		},
```

From revision 1, Theme changes only the Load block and its comment (`calc/r2-Theme.diff`), and WardrobeRules only the Load checks (`calc/r2-WardrobeRules.diff`). Both are shown in R2.2 and R2.3.

### R2.6 Debug().load, exactly what changed (WardrobeProbe reads only `load.busy`, unchanged)

**`load`:**
- `minSeconds` and `settleSeconds` are added;
- `settleFrames` is removed;
- `waiting`, `busy`, `warmCopies`, `last`, `maxSeconds`, `minFrames`, `frame` and `renderFrame` are unchanged.

**`load.last` adds:**
- `rule`;
- `drawnMs`: ms from the copy's first drawn frame to the swap;
- `textures`: `{ [textureId] = "idle" | "early" | "loading" | "firstPhase" }` at the swap;
- `meshIds`.

**`load.last` keeps:** `slot`, `id`, `cached`, `waited`, `timedOut`, `drawnFrames`, `sawWaiting` (now true when any mesh or texture read was Loading or None), `gear`, `fetchAtTap`, `fetchAtSwap`, `tapFrame`, `swapFrame`, `tapRender`, `swapRender`, `tapUnix` and `swapUnix`.

**`trail` entries** are now `{ ms, frame, meshes, textures, phases }`:
- `ms` and `frame` count since the tap;
- `meshes` and `textures` are status counts such as `"Loading6"` and `"Success1"`;
- `phases` are counts such as `"loading1"`.

**`afterSwap` entries** are now `{ ms, frame, read, meshWaiting }`.

### R2.7 The re-check plan, changed to the new rule (section 5 otherwise stands; the reviewer's (a)-(d) still apply)

- **Read-back after apply:** `scripts=147 digest=2238731630`.
- **First taps** (Beanie, Phoenix, Plaid Cloak, Gambeson, Stargazer, Prism, and the Tank under the match look), read from `state.load.last`:
  - `timedOut` false, `rule` `firstPhase` or `resident` (not `cap`);
  - `waited` about 0.15-0.85 s;
  - `drawnMs` 150 or more and `drawnFrames` 6 or more;
  - `textures` each `firstPhase` or `idle`, never `loading` or `early`;
  - `sawWaiting` true when the trail shows Loading;
  - the trail shows meshes Loading → Success first, then textures Loading → Success with phases `loading1` → `firstPhase1`;
  - every `afterSwap` entry has `meshWaiting` false. Texture Loading reads there are allowed: that is the sharpening.
- **Strips** (each a first tap in a fresh session):
  - every frame from `tapUnix` to `swapUnix` shows the old state (old piece or bare slot, the hair as it was, no sparks, no motion);
  - the first frame at or after `swapUnix`, allowing about one frame, shows the new piece **drawn and textured: never blank, never a grey or untextured shell**;
  - its texture may be **slightly soft** at first and **sharp within about 0.3-0.8 s**, while the drop or unroll and the sparkle play.
  - **Beanie:** knit ribbing visible from the swap frame (soft is fine), the hat lifted, the hair hidden in the same frame.
  - **Phoenix:** folded rows in the swap frame.
  - **Tank under the match look:** the Tank outfit (textured, perhaps soft) and the Tank gear in the swap frame, `last.gear` "Tank".
- **Second tap in the same visit:** `rule` `cached`, `waited` 0.
- **With the display asleep** (RenderStepped 0): every first tap reads `rule` `cap` at 1.2 s. That is expected, not a failure: the strips need the display (reviewer's (a)).
- **Regressions** as in section 5:
  - C153 7/7, with step 5's `metaGrant { wear = { Head = "" } }` reset;
  - C133 13/13: `motionDone`'s bound is 1.2 + 0.5 + 0.1 s, unchanged;
  - C152 10/10, C104, C130 8/8, C50 and C51;
  - Test 7 scene 1;
  - #3's Back-to-mine steps (section 4).
- **The reviewer's (b):** veil invisibility was shown in section 8. The room strips should still show nothing round the clone before each swap.

### R2.8 Issues (revision 2)

#R2-1 [MEDIUM]: The "early" rule (a download beside the meshes is not the draw phase) rests on one pair of logs
Location: WardrobeStage `nextPhase` (:1073)
Expected: a texture is drawable once a phase it entered after its meshes came in has ended.   Actual: inferred from TrapperHat against StrawSunHat (section 8.3). The cold reveals (Red, PumpkinHat, BoleteCap, Champion) all fit it.
Impact: if a texture's first post-mesh phase is not the drawable one, a swap could show a grey shell for that phase's length (about 0.1-0.3 s).
Fix: roblox-playtester — the room strips decide (corrected in revision 3, from the re-review):
- a grey frame with `rule resident` and no mesh or early read in the trail: raise `MinSeconds` (Theme);
- a grey frame with a mesh or early read in the trail: raise `SettleSeconds` (Theme);
- a grey frame with `rule firstPhase`: count two phases for that texture (code).
- Revision 3's re-arm (review fix2-r2 #1) already covers an early download that outlasts the meshes' settle.

#R2-2 [LOW]: The gaps were measured at one frame rate (42 fps)
Location: Theme `Load.MinSeconds`, `SettleSeconds`, `MinFrames`
Expected: floors that hold at any frame rate.   Actual: whether the 66-119 ms gaps are time- or frame-based is not known. Both floors therefore apply (seconds and frames), so either way is covered, at the cost of up to 6 frames at very low fps.
Impact: a slightly longer first tap on slow clients.
Fix: Game Master — read `drawnMs` and `drawnFrames` in the re-check (and, before live, on a low-end device).

#R2-3 [LOW]: Strict mode is unproven until Script Analysis after apply (as revision 1's #3)
Location: the 3 Sources
Expected: 0 strict errors.   Actual: read by hand. The new forms are a multiple assignment from a function, `if`-expressions, `math.round` and `string?` locals.
Impact: a warning, not a runtime fault.
Fix: luau-scripter — after apply, read Script Analysis on the 3 and fix anything it names.

SCRIPTS MODIFIED (revision 2, prepared, NOT applied):
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2162 -> 2175 lines; 79983/1504418537 -> 80986/1710031355) — the Load rows above [surgical, 1 edit]
- game.ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 932 -> 956 lines; 32616/3917665966 -> 33824/3729675930) — the Load checks above; the header's Wearable line (R2-S10-RULESDOC) [surgical, 2 edits]
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript, 1798 -> 2196 lines; 56143/3216035792 -> 73349/1375553533) — proposed-B plus revision 2's gate [22 edits, or the whole alternate]

REMOTES: None. SCHEMA MODULE: N/A (version 3 unchanged). WAITING ON AIDEN: None new (his choice of "quick, then sharpens" is recorded here). After apply, the usual Studio save and the display-awake request for the strips are the Game Master's.

READY FOR REVIEW

## In short

- **Nothing was applied.** Studio was used for read-only Edit reads and one play session of about 9 minutes. There was no multi_edit, no Source write, no save and no publish. Studio still reads `scripts=147 digest=470214779` (19:51:18Z), with the 3 targets equal to orig/.
- **The render experiments did not run.** The Client read RenderStepped 0 and a 1x1 viewport three times, while Studio was the foreground window and not minimised, so the display was asleep. I followed the rule: no render experiments, no input, nothing woken. I ran only reads that need no frame. They gave two facts that shape the design (section 1).
- **#1 R2-FEEL-SWAP (HIGH), the design.** The wait no longer depends on the template's download. It now waits until the piece can be drawn:
  - **From the tap, a veiled copy of the piece is drawn in place on the stage.** Every visible part is at `Load.VeilTransparency = 0.99`, so the copy is drawn but not seen. Under a held class look, that class's gear is drawn the same way.
  - **So the renderer asks for the piece's content at the tap, not at the swap.**
  - **The swap waits** until that copy has been drawn `MinFrames = 3` frames and every content id it draws with has read Success for `SettleFrames = 2` drawn frames since the last read that found one still on its way. The cap is `MaxSeconds = 1.2`.
  - **Then the swap, the sparkle and the motion start in one frame,** with the outfit and its class gear together. The last tap still wins.
  - **What each swap records:** `Debug().load.last` keeps the full read trail, so the strips can decide every open question.
- **#2 R2-FEEL-WAIT (MEDIUM).**
  - **Measured:** `ContentProvider:PreloadAsync` gave no answer while no frame was drawn, even for content whose every id already read Success. Instances went 37 s without an answer, and plain id strings about 20 s.
  - **So:** its answer comes on the engine's frame schedule. It is not a "this piece is ready" signal. Most likely the 0.33-0.42 s waits were PreloadAsync's own latency, not the piece's (an inference: section 3).
  - **The gate no longer calls PreloadAsync.** A piece the renderer already has swaps after 3 drawn frames (about 50-67 ms). A piece that settled earlier in the visit swaps at the tap.
- **#3 R2-FEEL-BACKTOMINE (MEDIUM): an existing harness path is enough, so no harness change.**
  - KitHarness `kitBegin` then `kitGemPath` buys `ClassKit_Knight` through `ClassKitService._TestBuy`. That is a Studio-only, Gems-only buy: no Robux, no prompt, no ProcessReceipt.
  - So the Squire's Gambeson is owned, and Back to mine shows on its card.
  - `metaGrant { wear = { Outfit = Tank outfit, Class = "Tank" } }` sets up the player's own outfit and class.
  - `kitEnd` restores the profile from the snapshot.
  - The steps are in section 4.
- **3 scripts prepared, all modified:**

  | Script | Before | After | Edits |
  |---|---|---|---|
  | Theme | 79983 / 1504418537 / 2162 | 80636 / 2645669465 / 2171 | 1 |
  | WardrobeRules | 32616 / 3917665966 / 932 | 33499 / 235335135 / 950 | 2 |
  | WardrobeStage | 56143 / 3216035792 / 1798 | 65360 / 2655188090 / 2019 | 23, or the whole-Source alternate |

  - The digest after all 3 steps is 1498287842; the base is 470214779.
  - Wardrobe, WardrobeProbe and every C153 mark are unchanged.
- **Proof:**
  - The replay rebuilds new/ byte for byte from orig/ plus edits/, and the whole alternate does too.
  - StyLua 2.5.2 `--check` is clean, and Selene 0.29.0 gives 0/0/0. Its planted control gives 1 error and 1 warning.
  - The scratch mirror-gate on gate/new passes: totals clean, 147 files. Its planted control (a `loadstring` in WardrobeStage) fails with E3 CRIT.
  - LIVE PROOF OK, 44 checks.
- **Read before apply (ISSUES #1).** Two things are reasoned, not measured, because the display slept:
  - whether a part at 0.99 is drawn and fetched like an opaque one;
  - whether GetAssetFetchStatus shows the renderer's own requests.
  - The experiment chunks are ready (section 6). They take 5 minutes with the display on, and they decide whether to apply as is.

## 1. The Studio session (rules: read-only Edit, one short play session, runtime-only Client chunks)

| When (UTC) | What | Reading |
|---|---|---|
| 19:11:40 | PowerShell user32 GetForegroundWindow | "VoxelWars - Roblox Studio" (pid 6700), not iconic; no game process (Battle.net and Steam launchers only) |
| 19:12:01 | Edit read-back (`feel-fix1/calc/readback-hash.luau`) | `scripts=147 digest=470214779 DevPlayLock=nil`; the 10 fix-1 rows equal the mirror |
| about 19:18 | DevPlayLock claimed `fx2-prep 1794770280`, then start_stop_play | Server and Client up, `ProfileLoaded` true |
| 1794770294419 | Client: 1 s of RenderStepped and Heartbeat | **render 0**, heartbeat 60, viewport **1x1**, CameraType Custom, 38 Wearables, RequestQueueSize 0 |
| 14:18:21-05:00 | foreground again | still Studio, not minimised. The display is asleep (memory note: viewport 1x1 and render 0 mean the screen slept) |
| 1794770306666 / 1794770701702 | render re-checks | 0 in 1.5 s; 0 in 1 s, viewport 1x1 |

**Skipped (as the rule says):**
- the PrintWindow strips;
- the hide-mode comparison (LocalTransparencyModifier, Transparency 1 and 0.99, off-screen, far, occluded);
- every "is it drawn" fact.
- The chunks are in `feel-fix2/exp/` (section 6).

**Frame-free readings** (raw in `feel-fix2/exp/x-results.txt`):
- **X3a.** A timing chunk that started with a cold PreloadAsync never returned. The MCP answered "Request timeout" about 5.8 min later. It creates nothing, and nothing was left.
- **Fetch status with no frames** (1794770654484): Cape_Thunder Success 16, Cape_Void Success 20, Outfit_Brawler_ScrappersGi Success 10, and Head_Beanie Success 2.
  - The Beanie was never touched by my chunks: the join preload (ChestCutscene.Preload) had already fetched every template.
  - So R2-FEEL-SWAP and R2-FEEL-WAIT are not about the download at all.
- **X3b. PreloadAsync on content already Success, no frames drawn:**
  - `{ Head_Beanie's MeshPart }` gave no answer in 37.0 s. It started at 1794770664736 and was still running at 1794770701702, with Heartbeat at 60 per second and the queue at 0.
  - Cape_PlaidCloak's 7 id strings, one Head_StargazerHat MeshId and one Cape_Phoenix TextureID gave no answer in about 20 s.
- **X4. Copies parented with no frames.** Cape_Phoenix, the Tank outfit and the Knight Helm were cloned under the Client camera for 2 s, about 120 Heartbeats. Every MeshId and TextureID read Success on every Heartbeat (mS7tS7, mS5tS5, mS1tS1).
  - With frames, the round 1 re-check read `fetchAtSwap` Loading 7 / Success 1 (Phoenix) and Loading 5 / Success 1 (Tank) right after a tap. Then the only new drawn copy was the selected card's Icon3D viewport, which mounts at the tap.
  - So, most likely, the Loading reads come from drawing, not from creating instances (the contrast between the two sessions; not yet seen in one session with frames).
- **Console.** No game error, and no "No asset content representation" line. The re-check session, which drew frames, logged that line 3 times each for 85397430223604 and 85871465903650. This is consistent with the renderer asking for its own texture representation when it first draws a piece.
- **One Studio warning, twice:** "Assistant plugin version changed from 5fbaca9 to ef6b1b3. This may cause instability when using Assistant or the MCP server. Please restart Roblox Studio" (ISSUES #5).
- **Ending:**
  - play stopped, and get_studio_state shows Edit only;
  - DevPlayLock was mine and is now nil (19:27:13Z);
  - 0 `Fx2Lab_` instances;
  - the read-back at 19:51:18Z is unchanged.

## 2. #1 R2-FEEL-SWAP: the design, and what proves it

**Why round 1 still flashed.**
- Round 1 waited on PreloadAsync of the template. That template sits in ReplicatedStorage, is never drawn, and was already fetched at join.
- The worn copy is first drawn at the swap. Only then does the renderer ask for what it draws with: mesh representations (the Loading 7 / 5 reads) and texture representations (the representation-fallback lines).
- So the swap frame showed a missing piece. For the Beanie, the mesh appeared 0.17 s later and the texture 0.35-0.65 s later.
- Pieces the renderer already had swapped clean: Stargazer was drawn at +0.022 s and Plaid at +0.044 s. A new instance of resident content is drawn in its first frame.

**The fix: move the renderer's first draw to the tap, out of sight, and wait on what it reports.** All of it is in WardrobeStage, on the card path only.

1. **`TryOnPiece` (:1548) builds the veiled copy (`warmPiece`, :862).**
   - It is a clone of the tapped piece's kit template in a Folder `Load.WarmName` ("TryOnWarm") under the stage model, not the clone.
   - Its Handle sits on the clone's Head (a hat) or Torso (a cape, an outfit), so it is drawn at the size and distance of the worn piece: the same automatic mesh detail and texture. All 166 kit MeshParts are RenderFidelity Automatic, read in Studio.
   - **`veil` (:842)** sets every visible part to `max(t, 0.99)`. The Handle Parts stay at 1, as all 38 are, read in Studio. A decal gets no less than the veil. The copy is anchored, and touches, collides with and shadows nothing.
   - It has no joint to the clone and is not named like a worn piece. So:
     - no AnimationPlayer scan, CapeJoint search, CharacterSkin hat check or ClassGear hat check sees it;
     - no Wear.Remove or Wear.Worn sees it;
     - the probes do not see it: C133 reads `clone:FindFirstChild(WornName)`.
2. **Under a held class look,** `SetMatchLook` (:1760) and a superseding tap add that class's gear to the same Folder (`warmGear`, :880). The gear uses `ClassGear.Pieces` and ClassGear's seat math (part × Offset × PivotOffset⁻¹), from `Assets.Gear.<class>`. The wait's drawn frames count again from there.
3. **The wait (`stepPending`, :989, each Heartbeat) reads `GetAssetFetchStatus` for every content id in the Folder.** The piece swaps when all of these hold:
   - no id reads Loading or None;
   - the copy has been drawn at least `MinFrames` frames;
   - `SettleFrames` drawn frames have passed since the last read that found one Loading or None.
   - It also swaps when `MaxSeconds` have passed since the tap.
   - Drawn frames are counted by one RenderStepped connection made in Enter and broken in Leave. All the logic stays on Heartbeat.
   - With the display asleep no frame is drawn, so only the cap swaps. The room keeps working.
4. **The swap is round 1's `putOn`, unchanged.** It sets Dress, wears the piece (or applies the held look with the outfit, so outfit and gear go in one frame), starts the Sparkle and starts TryOn, all in one Heartbeat.
   - The veiled copy then stays `SettleFrames` drawn frames more (`stepSpent`, :1036), so what it fetched stays in use while the worn piece is first drawn.
   - Any changed read in that time is recorded as `afterSwap`.
5. **The last tap wins, nothing stacks, nothing leaks:**
   - there is one record per slot, and a new tap or an Apply on the slot drops the record and destroys its Folder (`dropWarm`);
   - a second tap on the waiting piece keeps the wait;
   - Leave (:1417) destroys every Folder, waiting and spent, clears `piecesReady` and `gearReady`, and disconnects the counter;
   - no thread is started any more (round 1's PreloadAsync thread is gone).
6. **Per-visit cache.** A piece that settled (not timed out) swaps at the tap for the rest of the visit. An outfit tried under a class look counts as settled only if that class's gear settled too. The cache clears on Leave, since nothing keeps the pieces drawn after it.

**What each requirement maps to:**

| Requirement | Where |
|---|---|
| Every frame from the tap to the draw shows the old state (old piece, the hair, no sparks, no motion) | `s.Dress` keeps the old id until `putOn`; every re-wear in the meantime (hat-off chips, SetMatchLook) re-wears the old piece; Sparkle and TryOn are only in `putOn`; the veiled copy is not seen |
| The frame the old piece goes is the frame the new one is drawn and textured | the swap waits until the renderer has drawn the same content at the same size and reported it Success, and a resident piece's new instance is drawn in its first frame (round 1 strips) |
| Motion and sparkle start then | unchanged `putOn` order |
| Capped, last tap wins | `MaxSeconds = 1.2` (below); `dropWarm` on supersede and Apply |
| Under the match look, outfit and gear in one frame | HeldLook (round 1) plus the gear drawn veiled (round 2) |

**`MaxSeconds = 1.2`, proposed.**
- In the round 1 re-check, the slowest render-side load was the Beanie's texture. It showed between swap +0.35 and +0.65 s, which is 0.71-1.01 s after its tap.
- 1.2 covers that with a margin. The cap only bounds a failure, since a normal wait ends on the reads.
- If the strips show no wait near it, it can come down.

**What it records (`Debug().load`, WardrobeProbe "State"):**
- `waiting`, `busy` (unchanged: motionDone reads it), and new `warmCopies`, `minFrames`, `settleFrames` and `renderFrame`.
- **`last`, unchanged:** `slot`, `id`, `cached`, `waited`, `timedOut`, `fetchAtTap`, `fetchAtSwap`, `tapFrame`, `swapFrame`, `tapUnix`, `swapUnix`.
- **`last`, new:**
  - `drawnFrames`;
  - `sawWaiting`: the renderer asked for more than the join preload had;
  - `gear`: the class drawn veiled;
  - `trail`: `{ frame, read }` for each changed read, by drawn frames since the tap, for example `"Loading7 Success1"`;
  - `afterSwap`: the same after the swap;
  - `tapRender` and `swapRender`.
- **`last`, removed:** `statuses` (PreloadAsync's answers; PreloadAsync is gone). No script reads it; only the playtester read it by hand.

**How the strip reads it:**
- **A clean swap:** the frame at swap +1 frame shows the piece drawn and textured. `sawWaiting` tells whether the renderer had to fetch.
- **Diagnosis of a blank or untextured frame at the swap:**
  - `sawWaiting` false and the trail all Success: the veil was not drawn (or not fetched). Lever: a lower `VeilTransparency` (a Theme row), or an opaque copy hidden by occlusion (code).
  - `afterSwap` has a Loading read: the worn piece asked for something its copy had not, for example another level of detail. Lever: an exact seat (Wear's placement) or a larger `SettleFrames`.
  - The trail is Success, yet the texture is late: fetch status does not track the texture's draw. Lever: a larger `MinFrames`.
  - `timedOut` true: read the trail.

## 3. #2 R2-FEEL-WAIT: why, and the fix

**Measured:** PreloadAsync on content whose every id already read Success did not answer while no frame was drawn. Instances got no answer in 37.0 s; id strings, mesh and texture, none in about 20 s.

**Measured in round 1's re-check** (with frames): first taps waited 0.33-0.42 s (Beanie 0.358, Stargazer 0.332, Plaid 0.419) or 0.04-0.05 s, all with `fetchAtTap` all Success.

**Inference** (not proven, because no frames were drawn today):
- PreloadAsync answers on the engine's per-frame content schedule. So its latency is that queue's, not this piece's readiness.
- At a card tap, the same tap also mounts the selected card's Icon3D (`Icon3D.Mount` → `loadModel`, its own PreloadAsync of a viewport clone). A chip's first open fills the grid.
- Which queued item the long waits sat behind is not identified.

**The fix (with #1):**
- The gate no longer calls PreloadAsync. It reads `GetAssetFetchStatus`, which answers at once (X4), on each Heartbeat.
- A piece the renderer already has swaps after `MinFrames = 3` drawn frames: 50 ms at 60 fps, 67 ms at 45 fps. These are the 1-3 frames the plan expected.
- A piece settled earlier in the visit swaps at the tap.
- **Re-check reading:** with `sawWaiting` false, expect `waited` at or below about 0.1 s and `drawnFrames` = 3.

## 4. #3 R2-FEEL-BACKTOMINE: an existing Studio-only harness path (no addition)

**Why no outfit was owned:**
- `metaGrant { cosmetics }` skips ProductOnly rows, and all 8 outfits are ProductOnly.
- WardrobeRules.ActionCase gives `Secondary = BackToMine` only for an owned row being tried on.

**The existing path:**
- `kitBegin` → `kitGemPath` gives the player `Outfit_Knight_SquiresGambeson` (and the Knight class):
  - `ClassKit_Knight.Owns = { Outfit_Knight_SquiresGambeson, Title_Squire }`;
  - the buy is `ClassKitService._TestBuy`, which asserts `Config.IsStudio`;
  - it pays 1000 test Gems, set by kitBegin;
  - no Robux, no MarketplaceService prompt, no ProcessReceipt.
- **Never reachable live:**
  - ServerStorage never replicates;
  - HarnessCall's `invoke` asserts Studio;
  - `kitEnd` restores the snapshot.

**Steps** (Server chunks call `game:GetService("ServerStorage").VoxelTest.HarnessCall:Invoke(name, args)`):

1. **Server `kitBegin`, in the hub.** Expect `ok = true`, `gems = 1000` and `devBundleSale = true`.
   - It snapshots, forgets the Kit ids and the Knight and Tank classes, and turns DevKitSale and DevBundleSale on.
   - It refuses during a C151 run.
2. **Server `kitGemPath`.** Expect `ok = true`.
   - It also starts and stops a 1-bot Duels match for its "inmatch" refusal. Wait for the player back in the hub (`Mode` attribute nil, at most 15 s) before going on.
   - Expect `Owned.Cosmetics.Outfit_Knight_SquiresGambeson` true. Its mark result is C150's and changes nothing else.
3. **Server `metaGrant { wear = { Outfit = "Outfit_Tank_BulwarkBrigandine", Class = "Tank" } }`.** Expect `ok = true`.
   - This is the existing `Set Equipped.<slot>` with no ownership check.
   - Expect the player attribute `EquippedClass` = "Tank", and `Cos_Outfit` = the Tank outfit.
4. **Client, real clicks.** Open the room at the Locker (E), then `LookTab` (if shown), then `Sections.OutfitChip`, then `StageControls.MatchLookToggle`.
   - Expect the label "In a match as Tank", and the clone in the Tank outfit with the Tank gear.
5. **Click `CardGrid.ItemCard_Outfit_Knight_SquiresGambeson`.** It is owned: no Lock, and the Secondary button reads "Back to mine".
   - Strip it as a first tap (section 5).
   - After the swap: the Gambeson with the Knight gear, and the label "In a match as Knight".
   - State: `tryOns.Outfit` = Gambeson, `stage.matchLook` = "Knight", `load.last.gear` = "Knight".
6. **Click `ActionBar.SecondaryButton` (Back to mine).** This is round 1's block K: `Apply(Outfit, Tank)` then `SetMatchLook(classForLook())`.
   - The Tank outfit and the Tank gear in the same frame (strip it), and the label "In a match as Tank".
   - State: no Outfit in `tryOns`, `stage.matchLook` = "Tank", `load.waiting` empty, `load.warmCopies` 0.
   - No frame shows a body without an outfit under gear, or a Gambeson under Tank gear.
7. **Inside the wait (opportunistic).** Close and reopen the room (a new visit clears the cache), tap the Gambeson, then press Back to mine before the swap. This is possible only if the first tap's wait is long enough to reach by hand.
   - Expect the wait dropped at once: `load.waiting` empty, the copy destroyed, `warmCopies` 0 within a frame or two.
   - The stage shows Tank with Tank gear, and the Gambeson is never drawn.
8. **Take off (block J, sanity).** Tap the worn Tank card ("Take off"), then press it.
   - Expect `Cos_Outfit` "", the label "In a match as Tank" (EquippedClass), and base clothes with the Tank gear.
9. **Server `kitEnd`.** Expect `ok = true` and `restore.ok = true`. DevKitSale and DevBundleSale are nil, and the Tank wear, the class and the Knight Kit buy are all reverted.
   - Do steps 1-9 after `t153End` (both snapshot the profile, and metaGrant refuses a second snapshot).

**Ruling applied, not a bug:** a worn class outfit does not show under another class's match look (Aiden: class outfits show only in their own class's matches). Step 3 sets the class to Tank so that the player's own outfit is visible in step 6.

## 5. #4 The fix round 2 re-check plan

**Session.**
- A fresh play session: every piece is cold for the renderer, and the room's cache is per visit.
- **Before play:**
  - foreground is Studio, with no game process;
  - DevPlayLock is free (claim it);
  - after apply, the read-back gives `scripts=147 digest=1498287842` (`feel-fix2/calc/readback-hash.luau`).
- **In play:** Client RenderStepped of at least 30 per second in 1 s. Under that, or with a 1x1 viewport, run only the frame-free marks and ask for the display.

**C153 7/7** (the architect's walkthrough steps 3-11, as in round 1; each control runs first and must fail):

1. **Server `t153Begin`.** Expect `ok = true`, locked a chest Head row, and the character in Cape_Starfall.
2. **Flap.** `C153FlapArm`, then the real sprints, then `C153Flap`. Expect live = 2.
3. **Open the room, then LookTab, HeadChip and `ItemCard_Head_Beanie`, by real clicks.** This is the Beanie first-tap strip, below.
   - Read State: `load.last.id` Head_Beanie, `timedOut` false, `cached` false, `drawnFrames` at least 3, `trail`, `sawWaiting`, `fetchAtSwap` all Success, and `afterSwap` empty or all Success.
   - Then `load.warmCopies` 0.
   - `Debug().tryOn.active` is true from the swap. Read it within `waited` + 0.4 s, and expect false 0.25 s after the swap.
4. **Click `ActionBar.MainButton`.** Expect Server `Cos_Head` = Head_Beanie within 1.5 s.
5. **NEW (re-check #7):** reset the Head before Played, because Played needs the Head slot unworn.
   - Server `HarnessCall:Invoke("metaGrant", { wear = { Head = "" } })`. Expect `ok = true` and `Cos_Head` "".
6. **CapeChip, then `ItemCard_Cape_Phoenix`.** This is the Phoenix strip (the Back shot). Read State as in step 3.
7. **Client `C153Played`.** Unchanged expectations; the sounds still play at the tap. Then `C153Sparkle` and `C153Motion`.
   - These use `Apply`, never the wait, so they are unchanged.
8. **`C153RowsStart`, then `C153Rows`.** Unchanged.
9. **Close, then `C153Stands`.** Unchanged.
10. **Server `check { id = "C153" }`.** Expect pass true, `FeelMarks 7`, and `controls=7/7 failed as expected`.
    - C153 Choice's `ValidateRows()` = 0 now also covers MinFrames, SettleFrames, VeilTransparency and WarmName. Its control still gives at least 1 problem.
11. **Server `t153End`.** Expect restored true and differences [].

**Frame strips.**
- Use F3's PrintWindow strip (`feel-fix2/exp/strip.ps1` is a copy). Frames are named by Unix ms, the same clock as `tapUnix` and `swapUnix`.
- Each is a first tap in this session. Read `WardrobeProbe.Run:Invoke("State")` right after each.

**For every strip:**
- Every frame from `tapUnix` to `swapUnix` shows the old state: the old piece or the bare slot, the hair as it was, no sparks, no motion.
- The first frame at or after `swapUnix` (allow about one frame) shows the new piece drawn and textured, in its motion's first pose, with its sparks starting.
- No later frame shows it missing or untextured.
- No frame shows sparks round an empty slot.

| Tap | Before the swap | At the swap and after |
|---|---|---|
| Beanie (Head, Common) | the bare head with its dark hair, no sparks | the hat already textured, with knit ribbing (not the smooth red shell of round 1's +0.17-0.35 s frames), lifted about 2.4 rig pixels, hair hidden in the same frame; cream four-point stars; seated by +0.25-0.35 s |
| Phoenix (Cape, Legendary, Back shot) | the Starfall cape | the Phoenix drawn with its rows folded in the swap frame (never a bare back: round 1's +0.042 s), then unrolling; orange sparks |
| Plaid Cloak (Cape) | the previous cape | the cloak with rows folded, unrolling by +0.14-0.3 s; cream sparks |
| Gambeson (Outfit, look off) | the base clothes | the Gambeson drawn, legs lifted at +0.1 s, settled by +0.4 s |
| Stargazer (Head, Epic) | the previous hat | the hat drawn high at the swap, with pink sparks about the Beanie's size for about 1 s |
| Prism Halo (Head, Mythic) | the previous hat | the halo drawn lifted, with gradient sparks |
| Tank outfit under the match look | Knight look on and the Gambeson drawn first, then a tap on `ItemCard_Outfit_Tank_BulwarkBrigandine` (client DevKitSale): every frame the Gambeson with the Knight gear | the swap frame: the Tank outfit and the Tank gear together, never base clothes under the Tank pauldrons (round 1's +0.004 and +0.094 s); `load.last.gear` = "Tank", label "In a match as Tank" |

**Reads for each strip, from `state.load.last`:**
- `id`, `cached` (false on a first tap), `waited`, `timedOut` (must be false), `drawnFrames`, `sawWaiting`, `trail`, `fetchAtTap`, `fetchAtSwap`, `afterSwap`, `gear`, `tapUnix`, `swapUnix`, `tapRender`, `swapRender`.
- Also `state.load.warmCopies`: 0 a few frames after the swap.

**#2's numbers.**
- When `sawWaiting` is false, `waited` should be at or below about 0.1 s and `drawnFrames` = 3.
- When true, `waited` should match the trail's last Loading or None frame plus 2 drawn frames.
- A second tap of the same piece in the same visit reads `cached` true and `waited` 0.

**Hat-off case (opportunistic).**
- A cold first tap may now wait long enough to reach the Hair chip by hand.
- If it does: no burst round a bare head, and the hat stays off on Hair and Eyes and comes back on Head (round 1's block B).

**Regressions:**
- **C153 7/7:** above.
- **C133 13/13:** TryOn, KitOnly and Parity read after `motionDone`, whose bound is now `Load.MaxSeconds + Motion.MaxSeconds + 0.1` = 1.8 s.
- **C152 10/10.**
- **C104.**
- **C130 8/8.**
- **C50 and C51.**
- **Test 7 scene 1:** the room peak is at most 150 MB with real try-ons. The veiled copy shares the worn piece's content, and the gear adds at most one gear sheet.
- **Not in this list:** C125 9/9 stays with computer-player, as open from round 1.
- **Also #3's steps 1-9** (section 4), after `t153End`.

## 6. Pre-apply veil check (recommended, about 5 minutes, same rules as today, display on)

- **Ready in `feel-fix2/exp/`:**
  - `strip1.luau`: capes Thunder (cold), Emerald (flip_veil), Frost (flip_ltm), Patchwork (flip_t1) and Void (veil_fresh);
  - `strip2.luau`: Autumn (preload), Banner (behind the camera), Champion (far, same ray), Knight (occluded) and Red (cold);
  - `strip3.luau`: hats PumpkinHat (cold), TrapperHat (flip_veil), StrawSunHat (veil_fresh), Nightcap (flip_ltm) and BoleteCap (far).
  - None of these is a re-check piece.
- **What each chunk does:**
  - It is runtime only and requires no game module.
  - It clones Assets.Wearables templates under the Client camera 12 studs (hats 7) ahead in the hub.
  - It keeps a copy in the test's way for 2.5 s, then reveals the piece. That is a flip of the copy, or a fresh clone with the copy destroyed 0.1 s later.
  - It logs each id's fetch status on every RenderStepped, as transitions, plus GraphicsTexture and GraphicsMeshParts memory steps.
  - It destroys everything and returns JSON with `revealUnix` and each test's `screen` point.
- **How to run it:**
  - Read the Client's `workspace.CurrentCamera.ViewportSize` as VW x VH.
  - Run `& "<scratch>\feel-fix2\exp\strip.ps1" -Dir "<scratch>\feel-fix2\exp\raw" -Prefix s1 -Seconds 9 -VW <VW> -VH <VH> -CW <VW> -CH <VH> -OutW 1600` in the background (PrintWindow, no input). Create `raw\` first.
  - At once, run `exp/strip1.luau` (Client). Then do the same for s2 and s3.
- **How to decide:**
  - **veil_fresh drawn and textured in the first frame after `revealUnix`, while cold shows a blank or untextured frame:** the veil works, so apply as prepared.
  - **Both clean:** the hub does not reproduce it, so the test is inconclusive. Apply, and judge by the room strips.
  - **veil_fresh blank or untextured like cold:** do not apply. Send back with strip2's "occluded" and "far" results; the next lever is an opaque copy hidden by occlusion.
  - **Also read** whether veil_fresh's log left Success during its 2.5 s. That tells whether the gate's signal (`sawWaiting`) works.

## 7. How to apply (after review; publish-safe at every step)

**Before step 1:**
- Re-list the studio_id; confirm Edit, DevPlayLock nil and no game in front.
- Run `calc/readback-hash.luau`. Expect `scripts=147 digest=470214779`, with the 3 rows equal to `summary.json` applyOrder[].before.
- Stop on any difference (Team Create can drop edits).

**Steps.** One `multi_edit` (`datamodel_type` Edit) per script, from `edits/<Name>.json`. After each, read back bytes, djb2, lines and the last line, and stop on any mismatch.

| Step | Script | Read-back after | Digest after step | Edits | Why here |
|---|---|---|---|---|---|
| 1 | Theme | 80636 / 2645669465 / 2171 | 1906210301 | 1 | **Hard edge:** the new WardrobeStage reads `Load.MinFrames`, `SettleFrames`, `VeilTransparency` and `WarmName`, and missing rows would stall its frame step. Data rows only |
| 2 | WardrobeRules | 33499 / 235335135 / 950 | 1533509691 | 2 | Its new checks read the new rows. Never required live |
| 3 | WardrobeStage | 65360 / 2655188090 / 2019 | 1498287842 | 23 (or `WardrobeStage.whole.json`: 1 whole-Source edit, the same result) | Needs step 1. Wardrobe and WardrobeProbe are unchanged and call only functions both versions have |

**After apply:**
- Run `calc/readback-hash.luau` again. Expect digest 1498287842.
- Read get_console_output, then Script Analysis (strict) on the 3 (ISSUES #3).
- Re-mirror and run mirror-gate: expect PASS, 147.

**Every prefix is publish-safe:**
- no step changes a live path (LIVE PROOF);
- the only ordering hazard is Studio-only (a new WardrobeStage over an old Theme), and the order prevents it.

**Rollback:**
- Re-apply `orig/<Name>.luau` whole, in the order WardrobeStage, WardrobeRules, Theme.
- The old WardrobeStage reads only `Load.MaxSeconds`, which both Themes have.

## Live safety

**LIVE PROOF OK (44 checks)** (`calc/live_proof.mjs`, output in `calc/live-proof.txt`). It checks:
- **Theme:**
  - the switch block (lines 1-40) is byte-identical: `IS_STUDIO` once, `KIT_ART_ENABLED = IS_STUDIO` once, `KIT_ART_ENABLED = true` never, `WARDROBE_ENABLED = IS_STUDIO` once, `WARDROBE_ENABLED = true` never, before and after;
  - every `Enabled = <SWITCH>` row is unchanged;
  - every changed line (1479-1492) is inside `Wardrobe.WearFeel.Load`.
- **Who loads the changed code** (over the 147-file mirror with new/ in place):
  - WardrobeStage is required only by Wardrobe and WardrobeProbe;
  - Wardrobe only by MetaUI, and only `if Theme.Wardrobe.Enabled`;
  - WardrobeProbe only by MetaUI, and only `if Config.IsStudio`;
  - WardrobeRules only by FeelHarness, Wardrobe, WardrobeHarness, WardrobeLayout, WardrobeProbe and WardrobeStage;
  - `WearFeel.Load` is read in code only by WardrobeProbe, WardrobeRules and WardrobeStage;
  - `WardrobeRules.ValidateRows` is called only by FeelHarness and WardrobeHarness (ServerStorage.VoxelTest).
- **WardrobeStage:**
  - its require lines are unchanged;
  - it has exactly one RenderStepped connection, made in Enter and broken in Leave;
  - Leave destroys every veiled copy and clears the caches.
- **No new tokens:** no `FireServer`, `InvokeServer`, `Net.`, `DataStore`, `MarketplaceService`, `ProcessReceipt`, prompt, `Cos_` write or `_G` in the 3 files.
- **The Studio-only counts in WardrobeStage are unchanged.**
- **All 3 files:** `--!strict` on line 1, LF only, no `wait(`/`spawn(`/`delay(` outside `task.`, no `loadstring`, and they end with `return <Name>`.

## Files

Scratch root: `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\feel-fix2\`
- **`orig/`:** Theme, WardrobeRules and WardrobeStage from src-mirror at 63635147, equal to Studio (19:12:01Z and 19:51:18Z).
- **`new/`:** the 3 new Sources.
- **`edits/`:** `Theme.json`, `WardrobeRules.json`, `WardrobeStage.json` and `WardrobeStage.whole.json`; each list has `target` and `datamodel_type: "Edit"`, and every old_string occurs exactly once at its turn. Also `edits/summary.json`, which the replay reads.
- **`summary.json`:** applyOrder (target, list, whole, before and after bytes/djb2/lines, lastLine, digest after each step, why), the base, `digestAfterAll3` 1498287842, rollback order, and the build command line.
- **`calc/`:**
  - `write_new.py`: orig → new by unique replacements, followed by StyLua on WardrobeStage;
  - `make_edits.py`: the multi_edit lists;
  - `replay.mjs` → `replay.txt`: REPLAY OK;
  - `digest.mjs` → `digest.txt`;
  - `live_proof.mjs` → `live-proof.txt`;
  - `readback-hash.luau`: read-only, 3 targets;
  - the 3 `.diff` files.
- **`lint/`:** `stylua.toml` and `selene.toml` (round 1's), `new/` as linted, `ctl/` (the Selene control), and `exp/` (the experiment chunks, parse-checked).
- **`gate/`:** `base`, `new` and `ctl` copies; `gate-preview-base.txt/.json`, `gate-preview-new.txt/.json` and `gate-control.txt`.
- **`exp/`:** `warm-strip.luau` (the template), `gen.mjs`, `strip1.luau`, `strip2.luau`, `strip3.luau`, `preload-timing.luau`, `timing.luau`, `strip.ps1` (F3's, UTF-8 with BOM) and `x-results.txt` (today's raw readings).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED: (prepared, NOT applied; read-back = bytes / djb2 / lines)
- game.ReplicatedStorage.Shared.Theme (ModuleScript, 2162 -> 2171 lines; 79983/1504418537 -> 80636/2645669465) — `Wardrobe.WearFeel.Load` = `{ MaxSeconds = 1.2 (was 0.5), MinFrames = 3, SettleFrames = 2, VeilTransparency = 0.99, WarmName = "TryOnWarm" }`, and its comment rewritten [surgical, 1 edit]
- game.ReplicatedStorage.Shared.WardrobeRules (ModuleScript, 932 -> 950 lines; 32616/3917665966 -> 33499/235335135) — `wearFeelProblems` checks the new rows: MinFrames a whole number from 1, SettleFrames a whole number from 0, VeilTransparency in (0, 1), WarmName a name. The header's `Wearable` line is corrected (R2-S10-RULESDOC: "Outfit only while Theme.KitArt is on") [surgical, 2 edits]
- game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage (ModuleScript, 1798 -> 2019 lines; 56143/3216035792 -> 65360/2655188090) — the try-on wait: the veiled copy, read gate, gear warm, per-visit cache, `stepSpent`, the drawn-frame counter, the `Debug().load` fields; PreloadAsync removed (`pieceContent`, `startLoad`, `piecesLoaded`, `FETCH_SUCCESS` gone) [surgical, 23 edits; or the whole-Source alternate]

REMOTES:
- None (no remote, handler or fire added or changed)

INTERFACE CONTRACT:
- **Attributes:** none new.
- **Config keys:**
  - `Theme.Wardrobe.WearFeel.Load.MaxSeconds = 1.2`;
  - `.MinFrames = 3`;
  - `.SettleFrames = 2`;
  - `.VeilTransparency = 0.99`;
  - `.WarmName = "TryOnWarm"`.
- **Instances at run time** (client only, under `workspace.CurrentCamera.Wardrobe`):
  - one Folder `TryOnWarm` per waiting try-on, holding a veiled template copy and, for an outfit under a held look, a Folder `Gear`;
  - each is destroyed `SettleFrames` drawn frames after its swap, or on supersede, Apply or Leave.
- **Public API:**
  - unchanged signatures: `TryOnPiece`, `Apply`, `SetMatchLook`, `Debug`;
  - `Debug().load` adds `warmCopies`, `minFrames`, `settleFrames` and `renderFrame`;
  - `load.last` adds `drawnFrames`, `sawWaiting`, `gear`, `trail`, `afterSwap`, `tapRender` and `swapRender`, and drops `statuses`.
- **WardrobeProbe and C153:** every mark, control and evidence shape is unchanged.
  - WardrobeProbe reads only `load.busy`, whose meaning is unchanged.
  - `motionDone`'s bound grows with `Load.MaxSeconds`, to 1.8 s.
- **Authority:** unchanged. All of it is client display; a try-on still sends 0 Locker_Equip.

INSTANCES CREATED:
- None in the place. The play session's runtime copies (X4: three `Fx2Lab_` models under the Client camera for 2 s) were destroyed, and 0 were left. DevPlayLock was set and cleared.

ASSETS USED:
- None (no new id; the veiled copies use the tapped piece's own template content)

SCHEMA MODULE: N/A (no saved-data change; schema-guard on gate/new reads version 3, hash ac396a5502ad4479, unchanged)

FIXES APPLIED: (prepared, not applied)
- #1 R2-FEEL-SWAP [HIGH] WardrobeStage `TryOnPiece`/`warmPiece`/`warmGear`/`veil`/`stepPending`/`stepSpent`/`SetMatchLook`/`Apply`/`Leave`/`Debug`; Theme `Load` rows; WardrobeRules row checks — the swap waits until the renderer has drawn the piece veiled in place (and the held look's gear); cap 1.2 s; last tap wins — VERIFIED (offline): replay byte-equal, StyLua and Selene clean, gate PASS, LIVE PROOF OK. The render assumptions are open; the pre-apply check (section 6) and the strips (section 5) prove them
- #2 R2-FEEL-WAIT [MEDIUM] WardrobeStage — PreloadAsync removed from the gate. A resident piece swaps after 3 drawn frames, and a piece settled this visit at the tap — VERIFIED (offline): PreloadAsync's frame-bound answer was measured in Studio (X3b, 37 s and 20 s with no answer); the new timing is to be read in the re-check
- #3 R2-FEEL-BACKTOMINE [MEDIUM] none needed — the existing kitBegin / kitGemPath / metaGrant wear / kitEnd path; steps in section 4 — VERIFIED (code read): `ClassKit_Knight.Owns`, `_TestBuy` asserts IsStudio, `Set Equipped.Class` passes StatsService's validOp, `setAttributes` writes EquippedClass
- R2-S10-RULESDOC [LOW] WardrobeRules header comment — the next-WardrobeRules-edit fix the buglist asked for — VERIFIED: diff

VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was written to Studio (prepare-only). Instead:
  - every list and the whole alternate replay to new/ byte for byte (`calc/replay.mjs`);
  - every old_string is unique at its turn;
  - `--!strict` on line 1, LF only, and `return <Name>` last on all 3;
  - Studio still equals orig/ (19:51:18Z).
- [x] Remote cross-reference: no remote touched (R1 n/a); remote-audit 0 findings on gate/new
- [x] Purchase-finished handlers are UI-only (R2); no purchase code touched; ProcessReceipt assignments in place: 1 (unchanged)
- [x] Every handler: none added or changed (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 3, unchanged on the gate
- [x] No magic numbers outside Theme:
  - the new tunables are the 5 `Load` rows;
  - the code's literals are the Transparency bound 1 ("not drawn"), counters from 0, the existing rig part names "Head" and "Torso", and the Folder name constant `GEAR_FOLDER`;
  - no loadstring (E3), no permission flag (E2).
- [x] Instances proved: none left in Studio (0 `Fx2Lab_`); DevPlayLock nil; get_studio_state Edit only
- [x] get_console_output clean of game errors. It shows 2 identical Studio lines about the Assistant plugin version (ISSUES #5).
  - StyLua 2.5.2 `--check` is clean on all 3.
  - Selene 0.29.0 gives 0/0/0 (the control: 1 error, 1 warning).
  - Scratch mirror-gate on gate/new: PASS, totals clean, 147 (the control: E3 CRIT).
- [ ] Strict type check: not run (no luau-analyze here). Read by hand (ISSUES #3)
- [ ] The render facts behind #1: not measured, because the display was asleep (ISSUES #1)

ISSUES:
#1 [MEDIUM]: The veil's two render assumptions are unproven (the display slept)
Location: WardrobeStage `veil`/`warmPiece`/`stepPending`; Theme `Load.VeilTransparency`, `MinFrames`
Expected: a part at Transparency 0.99 is drawn, and fetched, like an opaque one at the same size; GetAssetFetchStatus shows the renderer's own requests (Loading, then Success), so `sawWaiting` and the trail are true signals.   Actual: unmeasured. The supporting facts:
- with no frames, a parented copy never left Success (X4), and no representation-fallback line was logged;
- with frames (round 1), Loading appeared right after a new drawn copy;
- resident content swapped clean in round 1's strips.
Impact: if either fails, a first tap can still show a blank or an untextured frame at the swap; R2-FEEL-SWAP stays open.
Fix: Game Master — run section 6 (5 minutes, display on) before apply. If veil_fresh blanks like cold, send back to luau-scripter: the next lever is an opaque copy hidden by occlusion (strip2's "occluded" result decides). After apply, the strips and `load.last` decide (section 2's diagnosis).

#2 [LOW]: MinFrames 3, SettleFrames 2 and MaxSeconds 1.2 are reasoned from round 1's numbers, not measured
Location: Theme `Wardrobe.WearFeel.Load`
Expected: the smallest wait that covers the renderer.   Actual: MinFrames allows for a render a frame behind the simulation; the cap covers the Beanie's 0.71-1.01 s texture.
Impact: a wait too short leaves a flash, and one too long delays first taps.
Fix: Game Master — read `trail` (the drawn frame of the first Loading read) and `afterSwap` in the re-check; each is a Theme row change.

#3 [LOW]: Strict mode is unproven until Script Analysis after apply
Location: the 3 Sources
Expected: 0 strict errors.   Actual: no analyzer here.
- The new code uses forms already in these files: IsA refinement in an `and` chain, `if`-expressions, `{ [string]: any }` Debug rows.
- Optional fields are read through locals (`dropWarm`, `stepPending`), never through refined field paths.
Impact: a warning, not a runtime fault.
Fix: luau-scripter, after apply — read Script Analysis on the 3 and fix anything it names in the same sitting.

#4 [LOW]: Comments in two unchanged files still describe round 1's wait
Location: Wardrobe :31 and :1061 ("meshes and textures have loaded"); WardrobeProbe :64 ("statuses") and :239-242
Expected: "can be drawn" and "fetch reads".   Actual: round 1's wording, left to keep this round to 3 scripts.
Impact: none (comments).
Fix: luau-scripter — at the next edit of each file.

#5 [LOW]: Studio warns that the Assistant plugin version changed, and suggests a restart
Location: console, twice: "Assistant plugin version changed from 5fbaca9 to ef6b1b3. This may cause instability when using Assistant or the MCP server."
Expected: none.   Actual: logged during this session.
Impact: possible MCP instability. This session's one MCP timeout was the PreloadAsync hang, not this.
Fix: Game Master — note it. If MCP calls start failing, a Studio restart (Aiden's) clears it.

#6 [LOW]: PreloadAsync never answers while the display sleeps (test tooling)
Location: any code or chunk that waits on ContentProvider:PreloadAsync (round 1's gate, Icon3D.loadModel, ChestCutscene.Preload)
Expected: an answer for content already loaded.   Actual: none in 37 s (instances) and about 20 s (id strings); a chunk doing it timed out the MCP after about 5.8 min.
Impact: no player impact, since a sleeping display shows nothing. For tests: never PreloadAsync in a chunk while RenderStepped is 0.
Fix: Game Master — add it to the run notes (R2-2a-RUNSHEET). Round 2's gate no longer depends on it.

WAITING ON AIDEN:
- None new from this prep (nothing applied, uploaded, spent or published). After apply, the place needs the usual Studio save (studio_ui), which the Game Master files.
- The render experiments and the re-check strips need his display awake: the Game Master asks when he is at the machine.

TOTAL: 3 scripts prepared (3 modified, 0 created), 5140 lines after the change; none applied
READY FOR REVIEW

## 8. Veil check (2026-11-15)

**Verdict: do not apply as prepared.**
- **The veil itself works:**
  - both veil_fresh tests were drawn and textured in the first captured frame after the reveal, while every cold test was blank or untextured for 0.15-0.45 s;
  - in the warm windows nothing shows.
- **The gate's frame rows are too short for what the logs show** (the reviewer's condition (c)):
  - **a texture's first request came up to drawn frame 5** after its copy appeared, against `MinFrames = 3`;
  - **between a texture's loading phases there were 4 drawn frames all Success,** against `SettleFrames = 2`.
  - As prepared, the gate would swap before the texture is asked for, or between its phases. That is the untextured or blurry frame again.
- **Fix before apply (Theme rows only; new/ and edits/ unchanged as asked):**

  | Row | Prepared | Proposed |
  |---|---|---|
  | `MinFrames` | 3 | 6 at the measured 42 fps; **8** to hold at 60 fps |
  | `SettleFrames` | 2 | **7** |
  | `MaxSeconds` | 1.2 | **1.6** |

  - A seconds-based floor (code) would hold at any frame rate. Section 8.4 has the numbers.

### 8.1 The session

- **Preconditions:** Studio in front, not minimised, no game process (PowerShell, 20:17:44Z). DevPlayLock was free; claimed `fx2-veil 1794773920` at 20:18:40Z.
- **One play session, 20:18:45-20:22:25Z (about 4 min).** In it: Client RenderStepped 46/s, viewport 2554x1153, FOV 70, and the character's head 12.4 studs from the camera.
- **Not opened:** the Locker, the room, a chest reveal, an Icon3D surface.
- **Rules kept:** only the 3 runtime chunks (`exp/strip1-3.luau`) and PrintWindow strips (`exp/strip.ps1`, UTF-8 BOM kept), with no other input.
- **One strip was discarded.** The first strip-1 capture started before its chunk and missed the reveal. Its 127 frames are in `exp/raw-discard/`, and its chunk never ran, so no piece had been drawn.
- **Distances.** The pieces sat **8 studs** (capes) and **5 studs** (hats) ahead, not section 6's 12 and 7, so that they were in front of the character (12.4 studs away).
- **End:**
  - Client `Fx2Lab_` count 0 before the stop;
  - play stopped, and get_studio_state shows Edit only;
  - 0 `Fx2Lab_` in Edit;
  - DevPlayLock nil (20:22:35Z).
  - No Source write, multi_edit or save. The replay of new/ and edits/ is still byte-equal.

### 8.2 The reviewer's conditions

| Condition | Result |
|---|---|
| **(a)** fps ≥ 30, viewport > 1x1, strips before any Locker, room or reveal, no `wornBefore` | **pass:** fps 41.7, 42.0 and 42.2; viewport 2554x1153 each; nothing else opened; `wornBefore` false on all 15 tests. One extra fact: no two of the 15 templates share a mesh or texture id (Edit read) |
| **(b)** nothing at a veiled test's point in the 2.5 s warm window | **pass, by eye and by measure (below)** |
| **(c)** MinFrames from veil_fresh's and cold's logs | **fails as prepared:** frame 5 → MinFrames 6 at 42 fps (8 at 60 fps). SettleFrames is also short (section 8.4) |
| **(d)** the hub is not the stage's distance | noted: veil_fresh clean here is necessary, not sufficient, and the room strips after apply stay the proof |

**(b), measured.** `exp/regiondiff.ps1`: each warm frame against the frame before t0, over each test's box, sampling every other pixel.

| Box (strip) | Warm window: mean change | Pixels > 6 levels | Pixels > 12 | Largest |
|---|---|---|---|---|
| Emerald flip_veil (1) | **+1.27 levels** from t0+37 ms | 2.1 % | 0.0 % | 14 |
| Void veil_fresh (1) | **+1.37** from t0+543 ms (after its meshes loaded) | 1.0-1.2 % | 0.0 % | 12 |
| TrapperHat flip_veil (3) | **+1.11-1.17** from about t0+610 ms (none at t0+182 ms) | 2.6-3.0 % | 0.0-0.1 % | 14-20 |
| Controls in the same frames: Thunder cold, Patchwork T=1, PumpkinHat cold, Nightcap LTM | 0.00-0.76 | 0.0-1.7 % | 0.0 % | 9-20 |

- **What that means:**
  - The veil is a uniform shift of about 1.3 levels out of 255 (0.5 %), with no pixel beyond the JPEG and animation noise of the control boxes.
  - Its outline appears only at 25× gain (`veil-4`). No ghost or glow shows at 1:1 in any warm frame (`veil-2`, `veil-3`).
  - The Neon `_Glow` rows on Emerald and Void add nothing measurable.
- **Not measurable:** StrawSunHat (veil_fresh, strip 3) sits over the idling character, so its box is mixed with that animation. By eye, nothing shows in its warm frames (`veil-1`, row 4).
- **If the Game Master wants the shift lower:** VeilTransparency nearer 1 (for example 0.995) is the lever. That value is untested: whether the renderer still loads at it is unknown.

### 8.3 Per strip and per way of hiding

- **How to read the tables:**
  - **Frames:** `exp/raw/<strip>-<unix ms>.jpg`. Times are from the reveal (`revealUnix`: s1 1794773995468, s2 1794774055100, s3 1794774116652).
  - **Fetch reads** are per RenderStepped sample, as "m" (meshes) and "t" (texture) with the frame number. The copy is parented just before frame 1, and the reveal falls at frame 105 (s1, s2) or 106 (s3).
  - **"Blank"** means nothing drawn, or an untextured shell, in the first frame after the reveal.

**Strip 1 (capes, 8 studs; t0 20:19:52.948Z)**

| Test | Mode | Blank at the reveal? | Frames | Fetch reads |
|---|---|---|---|---|
| Thunder | cold | **yes:** nothing drawn at +65, +163, +253; drawn and textured at +445 | `s1-1794773995533`, `…631`, `…721`, `…913` | m L8 at frame 107 (+2 after the reveal) → S at 122 (+418 ms); t S throughout |
| Emerald | flip_veil | **no:** drawn and textured at +65 | `s1-1794773995533` | never non-Success |
| Frost | flip_ltm | **yes (untextured):** a grey shell from +65 to +253; texture at +445, sharp by +1282 | `…533` to `…913`, `s1-1794773996750` | m L9 at 2 → S at 12 (while hidden); t L only after the flip: 107-117, 121-129, 134-143 |
| Patchwork | flip_t1 | **yes (untextured):** grey to +253, blurry at +445, sharp by +1282 | as Frost | as Frost (m at t0; t only after the flip) |
| Void | veil_fresh | **no:** the fresh copy drawn and textured at +65, crisp | `…533` | m L10 at 2 → S at 12 (while veiled); t never non-Success; nothing after the reveal |

**Strip 2 (capes, 8 studs; t0 20:20:52.593Z)**

| Test | Mode | Blank at the reveal? | Frames | Fetch reads |
|---|---|---|---|---|
| Autumn | preload (PreloadAsync on the template: 50 ms, Success 12) | **no blank, but blurry** at +38 and +111; sharp by +450 | `s2-1794774055138`, `…211`, `…358`, `…550` | m S throughout; t L at 109 (+4) → 116, L 120 → 132 |
| Banner | behind the camera | **no:** textured at +38 | `…138` | m L 2 → S 13 (from behind the camera); t never non-Success |
| Champion | far (same ray, 35×) | **no blank, but blurry** at +38 and +111; sharp by +258-450 | `…138`-`…550` | m L 2 → S 13; t L at 110 (+5) → 140, L 144 → 167 (1.47 s after the reveal) |
| Knight | occluded (a 3×4 block) | not a clean test: the cape's lower rows showed below the block during the warm window, so it was drawn. Textured at the reveal | `s2-1794774052678` (+85 ms after t0), `…138` | m L 2 → S 13; t L 16 → 29, L 33 → 45 (during the warm window) |
| Red | cold | **yes (untextured):** a grey shell at +38 and +111, red from +258 | `…138`, `…211`, `…358` | m S throughout; t L at 107 (+2) → 117, L 120 → 132, L 136 → 148 |

**Strip 3 (hats, 5 studs; t0 20:21:54.127Z)**

| Test | Mode | Blank at the reveal? | Frames | Fetch reads |
|---|---|---|---|---|
| PumpkinHat | cold | **yes:** nothing at +71, +175, +260; blurry at +442; sharp at +724 | `s3-1794774116723`, `…827`, `…912`, `…7094`, `…7376` | m L at 108 (+2) → 118; t L 122 → 127, L 131 → 148 |
| TrapperHat | flip_veil | **no:** textured at +71 | `…723` | m and t L at 2 → 16; t L 19 → 32, L 36 → 51 (all while veiled); nothing after the flip |
| StrawSunHat | veil_fresh | **no:** the fresh copy drawn and textured at +71, crisp | `…723` | m L 2 → 16; t L 19 → 32, L 36 → 51 (while veiled); nothing after the reveal |
| Nightcap | flip_ltm | no: textured at +71 (the one LTM exception) | `…723` | m L 2 → 16; t never non-Success |
| BoleteCap | far | **no blank, low detail** until about +442 | `…723`-`…7094` | m L 2 → 16; t L at 111 (+5) → 122, L 126 → 131 |

**What the three strips show:**
- **A copy drawn through the veil (0.99) gets its meshes and its texture.** The texture comes in two phases. A fresh copy made afterwards is drawn crisp in its first frame. This is the design's mechanism, and it holds here.
- **The other ways do not:**
  - LocalTransparencyModifier 1 and Transparency 1 load the meshes only;
  - a copy behind the camera, a far copy, or PreloadAsync loads the meshes and at most a low-detail texture, so the reveal is blurry for 0.25-0.45 s.
- **GetAssetFetchStatus does show the renderer's own requests** (the reviewer's second open assumption): Loading appeared only for drawn or newly made copies.
- **"No Loading seen" is not proof of resident content.** Emerald (flip_veil) never read non-Success and was still drawn crisp. Whatever it needed came within one sample.

### 8.4 Calibration for (c), and what the gate would have done

**First non-Success read after a copy appears**, in drawn frames, where frame 1 is the first RenderStepped after parenting:

| Case | First non-Success read | Tests |
|---|---|---|
| Meshes not resident | frame 2 (48 ms) | all 12 such copies |
| Mesh resident, texture not | frame 4 or 5 (91-119 ms) | Autumn +4 (91 ms), Champion +5 (119 ms), BoleteCap +5 (115 ms); Red +2 |
| The same copy's texture after its meshes finish | 3 frames after the mesh's Success (73 ms) | TrapperHat, StrawSunHat, Knight |
| As above | 4 frames (93 ms) | PumpkinHat |

**Longest all-Success window between two Loading phases of one id:** 4 frames (93-99 ms). Seen in StrawSunHat (32-35), TrapperHat, Knight (29-32), Red (132-135), PumpkinHat (127-130), BoleteCap, Champion, Frost and Patchwork.

**The prepared gate (MinFrames 3, SettleFrames 2) replayed on StrawSunHat's veil log:**
- Its meshes are Success from frame 16, so it swaps at frame 17.
- The texture's first request comes at frame 19. So the worn hat would have been drawn without its texture.
- In the room, the join preload can leave meshes resident with textures cold (the Autumn case). There the first texture request comes at frame 4-5, after MinFrames 3.

**Proposed Theme rows** (gaps measured at 42 fps; they look time-based, 66-119 ms, so they scale with fps):

| Row | Proposed | Why |
|---|---|---|
| `MinFrames` | **6** by (c)'s rule at 42 fps (frame 5 + 1); **8** to cover 119 ms at 60 fps | the latest first request |
| `SettleFrames` | **7** | covers the 99 ms gap at 60 fps plus a frame |
| `MaxSeconds` | **1.6** | every measured texture sequence would settle: the longest, Champion's, ended 1.47 s after its copy was first drawn; StrawSunHat's veiled one at 1.22 s |

- **Cost:**
  - a resident piece's first tap waits 8 drawn frames (133 ms at 60 fps);
  - a cold texture waits for all its phases, about 1.0-1.5 s, with the sound at the tap.
- **Alternatives for the next revision** (they are code, with the reviewer's #1 and #2):
  - floors and settle in seconds (for example MinSeconds 0.13, SettleSeconds 0.12), which hold above 60 fps (a Roblox FPS cap can be 144 or 240);
  - or swap once each texture has finished its first Loading→Success cycle. That is about 0.4-0.8 s, accepting a blurry-to-sharp step after the swap, which the round-1 complaint (untextured) did not cover.
- **The architect or Game Master chooses** between waiting for crisp and showing earlier.
- **Memory:** GraphicsTexture rose 0.1-0.25 MB per loaded texture (it read 106.6-108.0 MB in the session), far under the 150 MB cap.

### 8.5 Files

**Contact sheets, `T-Interactive/games/voxelwars/reports/v1/wardrobe-art/feel-fix2-veil/`:**
- `veil-1-cold-vs-veilfresh.jpg`: the deciding crops, Thunder and PumpkinHat cold against Void and StrawSunHat veil_fresh, from the last warm frame to about +445 ms;
- `veil-2-strip1-capes.jpg`, `veil-3-strip3-hats.jpg` and `veil-5-strip2-capes.jpg`: full strips, before t0, the warm window, and +38 ms to +2 s;
- `veil-4-strip1-warm-diff-x25.jpg`: the warm window's difference at 25× gain;
- `veil-6-other-modes.jpg`: Red cold (untextured), Autumn preload (blurry) and BoleteCap far (low detail).

**Scratch, `C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\feel-fix2\exp\`:**
- `raw\` (382 frames: s1 129, s2 124, s3 129), `raw-discard\`, `s1.json`, `s2.json`, `s3.json` (each chunk's returned JSON);
- `sheets\` (all crops);
- tools: `regiondiff.ps1`, `zoom.ps1`, `sheet.ps1`, `list.mjs`, `pick.mjs` (the .ps1 files are UTF-8 with BOM);
- `gen.mjs` (DIST 8 and 5), `warm-strip.luau` (the occluder now 3×4).
