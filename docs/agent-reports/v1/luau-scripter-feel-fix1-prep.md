=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, R2-S10-FEEL fix round 1 (prepare only)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-feel-fix1-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md, with the findings in reports/v1/experience-designer-feel-f3.md (PUNCH LIST #1-#10, HANDOFF sound table) and reports/v1/roblox-playtester-feel-f1.md, and the Game Master decision "FEEL fix round 1" (last entry of state.json "decisions")
Mode: E cross-cutting (offline prepare only; nothing applied to Studio or the repo)
Task: Write the fix-round-1 set (#1 load-before-swap, #2 hat and outfit motion rows, #3 sparkle size and neutral room burst, #4 mannequin heading plus a C153 Stands heading test, #5 sound rows and the C153 Rows rules, #8 if small); apply nothing.

## Revision 4 (luau-reviewer-feel-fix1-r2.md: one MEDIUM, pre-existing)

Offline, as before; Studio was not used in this revision. Revision 3 is kept in `feel-fix1/rev3/` (`new/`, `edits/`, `summary.json`, `replay.txt`), and the revision 3 -> 4 diff is `calc/rev4-Wardrobe.diff`.

**What changed, exactly**
- **Re-review #1 [MEDIUM]: under the match look, Back to mine and Take off on the Outfit kept the last tried class's look.** This dates from Slice 10, and revision 3's new re-check item exposed it.
- **The fix:** Wardrobe takes the reviewer's 2 blocks byte-exact from `review-fix1/proposed-r2/blocks.json`.
  - Block J, `takeOff`, and block K, `backToMine`: after the `Apply`, when the look is on and the slot is the Outfit, the code calls `WardrobeStage.SetMatchLook(classForLook())`. So the look follows the outfit now shown.
- **Proof:** each block's current text occurred exactly once. The result equals `review-fix1/proposed-r2/Wardrobe.luau` byte for byte: 62155 bytes, djb2 1429411323, 2116 lines.
- **Wardrobe's list is now 5 edits** (3 before).
- **With an outfit still loading,** Back to mine runs `Apply` (which puts on the held look and drops the wait), then `SetMatchLook` with the player's own class. No wait is left, so both happen in one frame: no flash, and the player's own outfit shows under their own class look. The stage and the toggle label then agree.
- **Unchanged:** the other 9 scripts, the ui/34 chunk and the kit json.
- **The apply order is unchanged,** and Wardrobe stays step 6.
  - `SetMatchLook` exists in both the old and the new WardrobeStage, so no new edge.
  - Wardrobe is never required live (MetaUI requires it only if `Theme.Wardrobe.Enabled`).

**Regenerated:**
- **Files:** edits/ (10 lists; Wardrobe 5 edits; the WardrobeStage and CutsceneProbe `.whole.json` alternates), `summary.json`, the replay, StyLua, Selene, the live proof, the calc diffs and the scratch mirror-gate.
- **Replay:** all 10 lists and both alternates rebuild new/ byte for byte. Wardrobe rebuilds to 62155/1429411323/2116.
- **Lint:** StyLua `--check` is clean on all 10, and Selene gives 0/0/0.
- **Live proof:** LIVE PROOF OK, 39 checks.
- **Scratch mirror-gate:** on gate/new it passes, totals clean, 147 files; exactly 10 files differ from base.
- **The after-digest is 470214779 for all 10 steps,** recomputed from the mirror manifest and new/. It matches the reviewer's figure. The base is still 1303513499.

| Script | Before (Studio = mirror) | Rev 3 | Rev 4 | Edits |
|---|---|---|---|---|
| Wardrobe | 61476 / 1367710974 / 2110 | 61883 / 3406460607 / 2110 | 62155 / 1429411323 / 2116 | 5 |

**Re-check plan, corrected wording** (re-review "Not confirmed"; the revision 3 items below are edited to match):
- **Match-look strip:**
  - **Start with a Knight outfit drawn on the clone.** Wear the Gambeson, or try it on and wait for its swap. Otherwise the state before the tap is, correctly, a bare body under the Knight gear.
  - **Then tap `Outfit_Tank_BulwarkBrigandine`** (client DevKitSale).
  - **Expect a short wait.** It is ProductOnly with Crates NONE, but ChestCutscene.Preload preloads every Cosmetics row, so once the join preload is done expect a 1-3 frame wait:
    - read `load.last.waited`;
    - expect `fetchAtTap` all Success.
    - A strip at about 11 captures a second may never sample the wait. That is not a failure.
  - **Every frame captured before the swap** shows the Gambeson with the Knight gear, never a bare body under gear.
  - **The swap frame** shows the Tank outfit and the Tank's gear together.
- **Back to mine** (with the look on, after the Tank try-on, inside the wait or after it): the player's own outfit under the player's own class look. The stage and the "In a match as <class>" label name the same class. Take off on the Outfit behaves the same.
- **Hat-off case (first review #2):** accepted by code read (block B's guard: `putOn` skips the sparkle for a Head piece while `hatOff`).
  - Once the join preload is done, the 1-3 frame wait is too short to reach the Hair chip by hand or by computer-player, and no probe command taps and changes chip in one frame.
  - To see it run, test it in a cold session before the join preload finishes.

## Revision 3 (luau-reviewer-feel-fix1.md: NEEDS FIXES, live safety holds)

Offline, as before. The only Studio use was the read-only read-back chunk, now with 10 targets, at 17:22:50Z. Studio is unchanged: `scripts=147 digest=1303513499`, DevPlayLock nil, and every target equals orig/ (WardrobeRules 32153/3239116446/923, the mirror's). Revision 2 is kept in `feel-fix1/rev2/` (`new/`, `edits/`, `summary.json`, `replay.txt`); the revision 2 -> 3 diff is `calc/rev3-WardrobeStage.diff`.

**What changed, exactly**
- **Review #1 [MEDIUM] with #2, #3 and #4: WardrobeStage takes the reviewer's blocks A-I byte-exact** from `review-fix1/proposed/blocks.json`, applied in order. Each block's current text occurred exactly once at its turn.
  - The result equals `review-fix1/proposed/WardrobeStage.luau` byte for byte: 56143 bytes, djb2 3216035792, 1798 lines.
  - **#1, the match look waits with its outfit.** While a card's outfit is loading, `SetMatchLook(classId)` stores a class look as the record's `HeldLook` and returns. The old outfit and its gear stay, so the slot is never empty.
    - The swap (`putOn`) puts the held look on with the new outfit, in the same frame, before Sparkle and TryOn.
    - An `Apply` that drops the wait (Back to mine, Take off, a tap on the worn card, redress) puts the held look on at once.
    - A later card on the slot carries the held look over.
    - Turning the look off still goes on at once.
    - The shared code is the new `applyMatchLook`, which is SetMatchLook's old body.
  - **#2: no burst round a bare head.** `putOn` skips the sparkle for a Head piece while the Hair or Eyes chip has the hat off.
  - **#3: a piece with nothing to fetch is cached,** so its next try-on swaps at the tap.
  - **#4: `Debug().load.last.fetchAtTap`** records each MeshId and TextureID's fetch status at the tap, beside `fetchAtSwap`.
  - **`putOn` now takes the record:** `putOn(s, pending)`.
- **Review #5 [LOW], taken now (Game Master decision): WardrobeRules joins this round as a 10th script.** It takes the review's `rules-block.json` at the end of `wearFeelProblems`, which adds two checks:
  - `WearFeel.Load.MaxSeconds is not above 0`;
  - `WearFeel.Sparkle.RoomColor is not a Color3`.
  - The result equals `review-fix1/proposed/WardrobeRules.luau` byte for byte: 32616 bytes, djb2 3917665966, 932 lines; 1 edit.
  - This supersedes spec decision 7 below. As the review showed, a missing `MaxSeconds` would stall the room's frame step, not shorten the wait.
- **No other script changes.** Wardrobe keeps its prepared Source. The ui/34 chunk and the kit json are unchanged.

**Where WardrobeRules goes in the order, and why: step 4, after Theme, Config and AudioAlternates, and before WardrobeStage.**
- **It must come after Theme.** Its new checks read `WearFeel.Load` and `Sparkle.RoomColor`. Applied before Theme, a harness that ran ValidateRows in between would report 2 false problems (FeelHarness Choice, WardrobeHarness C133 Rows).
- **It is publish-safe at any step.**
  - It is never required on a live client or server: its only requirers are WardrobeStage, Wardrobe, WardrobeLayout (room modules; MetaUI requires Wardrobe only if `Theme.Wardrobe.Enabled`), WardrobeProbe (`Config.IsStudio`) and the VoxelTest harnesses.
  - `ValidateRows` is called only by FeelHarness and WardrobeHarness.
  - The live proof now checks this requirer list over the mirror and new/.
- **No hard edge ties it to WardrobeStage,** which never calls ValidateRows. It goes before WardrobeStage so the room's rules and its stage land together.
- **The other steps shift by one,** and the ui/34 chunk becomes step 11. The hard edges are unchanged:
  - Theme before WardrobeStage and WardrobeProbe;
  - WardrobeStage before Wardrobe and WardrobeProbe;
  - ChestCutscene before CutsceneProbe;
  - Config before AudioProbe.

**What the fix keeps** (the review's reading, which I checked in the Source):
- The stage-level paths never have a pending outfit: C153 Motion's `SetMatchLook` then `Apply`, C153 Sparkle, and redress. So no C153 reading changes.
- TryOn still returns false for an outfit under the match look, because the held look is on before TryOn.
- The sparkle's box is still the piece at rest.
- Leave drops a held look with its record.

**Regenerated:**
- **Files:** edits/ (10 lists, now including `WardrobeRules.json`; the `WardrobeStage.whole.json` and `CutsceneProbe.whole.json` alternates), `orig/WardrobeRules.luau` (from the mirror, equal to Studio), `summary.json`, `calc/readback-hash.luau` (10 targets), the replay, StyLua, Selene, the live proof, the calc diffs, and the scratch mirror-gate.
- **Replay:** all 10 lists and both alternates rebuild new/ byte for byte (WardrobeStage 14 edits, WardrobeRules 1).
- **Lint:** StyLua `--check` is clean on all 10, and Selene gives 0/0/0.
- **Live proof:** LIVE PROOF OK, 39 checks. New in revision 3: the WardrobeRules requirers, MetaUI's Wardrobe gate, and that WardrobeRules grows only by the review's 463 bytes.
- **Scratch mirror-gate:** on gate/new (10 files changed against base) it passes, totals clean, 147 files. The C3 control still flags the two new picks (Config.luau:2333 and :2393).

**Revision 3 hashes** (the other 8 scripts are unchanged from revision 2):

| Script | Before (Studio = mirror) | Rev 2 | Rev 3 | Edits |
|---|---|---|---|---|
| WardrobeRules (new to the round) | 32153 / 3239116446 / 923 | - | 32616 / 3917665966 / 932 | 1 |
| WardrobeStage | 45989 / 2358312132 / 1522 | 54237 / 3726545327 / 1756 | 56143 / 3216035792 / 1798 | 14 (+ whole) |

- **The digest after all 10 steps is 1204095944** (revision 2's 9-step digest was 2864819929). The base is still 1303513499.
- The apply table below carries the revision 3 order and read-backs.

**Added to the re-check plan:**
- **Match-look strip (review #1; wording corrected in revision 4).** Open the room with "In a match as" on (Knight). Start with a Knight outfit drawn on the clone (wear the Gambeson, or try it on and wait for its swap). Then tap `Outfit_Tank_BulwarkBrigandine` (client DevKitSale):
  - once the join preload is done, expect a 1-3 frame wait, with `load.last.waited` small and `fetchAtTap` all Success; an 11 fps strip may never sample the wait;
  - every frame captured before the swap shows the Gambeson with the Knight gear, never a bare body under gear;
  - the frame at the swap shows the Tank outfit and the Tank's gear together;
  - read `state.load.last` (`id`, `timedOut`, `waited`, `fetchAtTap`, `fetchAtSwap`) and `state.matchLook` (Wardrobe.Debug).
  - Back to mine (revision 4's blocks J and K; Take off the same): the player's own outfit under the player's own class look, with the stage and the label agreeing.
- **fetchAtTap.** Read it with every `load.last`:
  - all Success: the join preload already had the piece, so the gate only adds frames;
  - any Loading or None: the gate really fetched it.
  - Then, with the strip: a blank after the swap while `fetchAtSwap` is all Success is render-side (ISSUES #1's warm-copy lever), whatever `waited` reads.
- **Hat-off case (review #2; corrected in revision 4).** Accepted by code read: block B's guard skips the sparkle for a Head piece while `hatOff`. To see it run, test it in a cold session before the join preload finishes; once the preload is done, the 1-3 frame wait is too short to reach the Hair chip.
- **C153 Choice.** It now also runs the two new ValidateRows checks: `ValidateRows()` = 0 with the new Theme. The control (a deep copy with Cape.RowGapSeconds 0.2) still gives at least 1 problem; the copy carries Load and RoomColor.
- **WardrobeHarness C133 Rows.** `ValidateRows()` = 0, and its control still gives problems.

## Revision 2 (Game Master decision on ISSUES #2: kit hats face front)

Offline, as before. The only Studio use was one more read-only Edit chunk (`calc/headstand-geometry.luau`), which creates and changes nothing. Revision 1 is kept in `feel-fix1/rev1/` (`new/`, `edits/`, `summary.json`, `replay.txt`), and the revision 1 -> 2 diffs are `calc/rev2-<Name>.diff`.

**What changed, exactly**
- **Theme:** `Cutscene.Effects.Item.FaceDegrees.KitHead = 0`, beside KitOutfit. The comment now names both. A won kit hat, on its head form, shows its worn front at rest and after its turn.
- **ChestCutscene:** comments only (the header, the `faceFor` comment and the `_SetBreak` comment now name KitHead). The code is unchanged: `faceFor` already reads `faces["Kit" .. row.Slot]`.
- **CutsceneProbe** (C153 Stands):
  - **New row:** `C153_STANDS.Helm = "Head_KnightHelm"`. It is a kit hat with a front, in the Wood and Gem pools, with a kit template; its AttachOffset is CFrame (0, 0.75, 0).
  - **Control** (`KitFaceDefault`, as before): the Gambeson and the Knight Helm are both read at 4.3, and both must read `frontDot <= 0.5`. `control.heading` now also carries `helmStarted` and `helmFrontDot`.
  - **Real path:** the Helm is read at 4.3 and 7.2. It must be kind Head with `anchorError <= 0.01`, and `frontDot > 0.5` at both times (`fail("helm heading")`).
  - **Evidence:** `real.helm` carries `{ rest = <stand reading>, heading = { rest, still } }`.
  - For the Head stand, `frontDot` reads the HeadStand Anchor's -Z axis, which is the head's (and the worn hat's) front, because the stand is placed at Handle x AttachOffset^-1 and the hats' AttachOffset has no rotation.
- **`control.failed` for C153 Stands** = the no-stand control AND the heading control (Gambeson and Helm). There are still 7 marks and 7 controls.
- **Unchanged:** the other 6 scripts, the ui/34 chunk and the kit json.

**The Crown's marks do not change** (confirmed from the code; Head_Crown now rests at face 0 instead of 180):
- **Built at 3.0:** kind and parented, independent of the heading.
- **Rise at 3.81** (top <= mouth + 0.05): the stand only turns about the vertical, which keeps every Y. So `top`, `Rise` (5.027 at both faces, geometry below) and the pose's Y at 3.81 are the same.
- **Rest at 4.3:**
  - anchorError compares the anchor with Handle x HandleRel, and both turn together;
  - yaw is `yawBetween(Rest, pivot)`, relative to the new Rest;
  - `bottom < mouth` is a Y extent.
- **Half at 5.5 and the stills:** yaw and itemYaw are relative to Rest and itemRest.
- **Reduced:** rise 0, slide 0 and yaw 0 are relative.
- **Kit off:** no stand.
- Only the Crown's (unjudged) `frontDot` flips sign, from about -0.9 to about +0.9.
- **C50 and C51 are unaffected,** as for KitOutfit:
  - C50 samples only before LidOpen, and `faceFor` is read at LidOpen;
  - C51 reads no yaw.
  - In C51 a kit hat preview's stand changes heading, but `restoreState` reads only the camera's children.

**The head form still clears the chest front at face 0** (confirmed by geometry, `calc/headstand-geometry.txt`):
- **A3 #2's slide is face-independent at its start.** `placeStand` sets `Slide = Anchor_Chest.Z - Rest.Z`, so the rise starts at `Rest.Z + Slide = Anchor_Chest.Z`, the chest's centre line, whatever the face.
- **The stand is symmetric.** Every HeadStand part (Anchor, HeadForm, Trim_1..3, Neck, Collar, Post) is centred on the Anchor's vertical axis (x = z = 0, read in Studio). So the 180-degree flip turns the stand onto itself.
- **What does move is the rest point:** by 2 x s x h.z, where h is the Handle's offset from the hat's bounding-box centre.
  - The largest moves are Captain's Tricorn 0.57 and Beanie 0.49.
  - Knight Helm moves 0.05, Crown 0.01.
- **The replay:** a read-only chunk replays fitItem, buildStand, placeStand and updateStand for all 17 kit hats against the Gem chest's Body (front face z 1.1, A3's number), at face 180 and face 0.
  - It checks every HeadStand corner below the Body's top: over 41 rise samples, and at rest through 24 steps of the turn.
  - **Result:** 0.000 protrusion at face 0 for every hat during the rise and at rest, and the same at 180.
  - **Exceptions:**
    - Acorn Cap: 0.011 studs during the rise at both faces. It already existed at 180; it is not a chest item and is too small to see.
    - Champion Hat: 0.001 at 180 only.
  - **Model check:** the same replay without the slide gives the Crown 0.475 at 180, against A3's measured "up to 0.43" before the slide fix, so the model tracks the real scene.
- **Not modelled:** the outfit mannequin at face 0 (RigPreview builds it at run time). Its rise is checked on the #4 strip, as listed in the re-check plan.

**Regenerated:** edits/ (9 lists; `CutsceneProbe.whole.json` and `WardrobeStage.whole.json`), `summary.json`, the replay, StyLua, Selene, the live proof, the calc diffs and the scratch mirror-gate.
- Replay: all 9 lists and both alternates rebuild new/ byte for byte.
- StyLua `--check` is clean, and Selene gives 0/0/0.
- Live proof: LIVE PROOF OK.
  - `faceFor(Head, kit false) = 180` as before. KitHead is read only for a kit item, and `kitTemplateOf` is nil with KitAssets off.
  - `faceFor(Head, kit) = 0` (was 180), and 180 again under `KitFaceDefault`.
  - The modelled table equals Theme's FaceDegrees row.
- mirror-gate on gate/new: PASS, totals clean, 147.
- The C3 control still flags the two new picks (Config.luau:2333 and :2393).

**Revision 2 hashes** (the other 6 scripts are unchanged from revision 1):

| Script | Rev 1 bytes / djb2 / lines | Rev 2 bytes / djb2 / lines | Edits |
|---|---|---|---|
| Theme | 79915 / 690236930 / 2160 | 79983 / 1504418537 / 2162 | 5 |
| ChestCutscene | 64878 / 3977906001 / 2006 | 64969 / 79070710 / 2007 | 5 |
| CutsceneProbe | 92009 / 2134951589 / 2796 | 93362 / 617572837 / 2829 | 8 (+ whole) |

- The digest after all 9 steps is now **2864819929** (was 2911320380). The base is still 1303513499.
- The apply order, the hard edges and the ui/34 step are unchanged. The table below carries the revision 2 read-backs.

**Added to the re-check plan:**
- **C153 Stands:** `control.heading.failed` true with `helmFrontDot` about -0.9. `real.helm.heading` rest and still about +0.9.
- **Strip, Knight Helm reveal:** at 4.3 and 7.0 s, the helm's front (the visor or face opening) toward the camera, and its back at 5.5 s. Nothing pokes through the chest front during 3.8-4.3 s.
- **Strip, Crown:** it should look as before (symmetric), with its head form's rise again clear of the chest front.

## In short (revision 1; revision 2's changes are above)

- **Nothing was applied.** Studio was used read-only in Edit: `list_roblox_studios` and four `execute_luau` reads. No `multi_edit`, no Source write, no play session; DevPlayLock was read (nil) and not touched. No repo file changed except this report.
- **Studio equals the mirror.** One read-only chunk hashed all 147 LuaSourceContainers (16:23:20Z). The digest over the sorted `path|class|bytes|djb2` lines is 1303513499 in Studio and in src-mirror at ced2fa21. The 9 scripts this round changes match byte for byte (table below, "before").
- **9 scripts are prepared, all modified, none new** (the count stays 147; revision 3 adds WardrobeRules, making 10). Also 2 repo files, prepared in scratch only: the chunk `ui/34-wear-sparkle.luau` and `ui/audio-kit-wear.json`.
- **What each fix does:**
  - **#1 (HIGH):** a card's try-on now keeps the old piece until the new piece's kit template has loaded. The load is PreloadAsync on that one template's MeshParts, at most `Theme.Wardrobe.WearFeel.Load.MaxSeconds = 0.5`. Then the swap, its sparkle and its motion start in one Heartbeat. The last tap wins, nothing stacks, and no thread is kept. `Debug().load` records what a frame strip needs to prove it.
  - **#2:** Theme rows: Hat 0.45 studs over 0.25 s Quad Out; Outfit 0.35 studs, 0.075 s apart, 0.25 s Quad Out. C153 Motion's done-times move with them.
  - **#3:** ui/34 gives the spark a size peak of 0.5 and a life of 0.8-1.2 s. The below-Epic room burst is tinted `WearFeel.Sparkle.RoomColor` (#FFF6E6, cream), and C153 Sparkle checks that tint.
  - **#4:** cause found and fixed. Kit templates are built in the rig's own frame, so they show their worn front at face 0. `FaceDegrees` had only `KitCape`, so a kit outfit fell to `Default = 180` and showed its back. The fix:
    - a new row `KitOutfit = 0`, read through a general `Kit<Slot>` lookup;
    - C153 Stands gains a heading test at 4.3 and 7.2 s;
    - the test has a control, `ChestCutscene._SetBreak("KitFaceDefault")`, which brings back the old heading and must fail.
  - **#5:** Config:
    - WearRare -> 9126071452 at 0.3;
    - TakeOff -> 9113820124 at 0.2;
    - Swish at 0.4.
    - AudioAlternates and the kit json are reordered to match; each old pick is now an alternate.
    - C153 Rows no longer judges Wear on onset (its loudness still is), and judges a loop row on Loop and length only. BAD_ID stays the control.
  - **#8:** not applied. Nothing on the try-on path moves the camera, and the F3 hat strip's background does not move (evidence below). The movement F3 saw is the clone's head.
- **Checks:**
  - Replay: every list and both `.whole.json` alternates rebuild new/ byte for byte.
  - StyLua 2.5.2 `--check` is clean, and Selene 0.29.0 gives 0/0/0; the planted Selene control gives 1 error and 2 warnings.
  - Scratch mirror-gate on 147 files: PASS, totals clean. The C3 control (the two new picks removed from "verified") flags them at Config.luau:2333 and :2393.
  - The offline live proof prints LIVE PROOF OK.
- **Risk to read before apply:**
  - ISSUES #1: the load gate may not cover a render-side delay. The kit templates were very likely preloaded at join already.
  - (ISSUES #2, kit hats facing away, is fixed in revision 2 above.)

## Files

Scratch root: `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/feel-fix1/`
- **`new/`:** the 9 full new Sources, `<Name>.luau`. `new/ui/34-wear-sparkle.luau` and `new/ui/audio-kit-wear.json` are the 2 repo files, prepared.
- **`orig/`:** the 9 starting Sources and the 2 repo files. They equal src-mirror (ced2fa21) and Studio.
- **`edits/`:** one multi_edit list per script, `<Name>.json`, each with `target` and `datamodel_type: "Edit"`.
  - `WardrobeStage.whole.json` (13 edits) and `CutsceneProbe.whole.json` (7 edits) are one-edit, whole-Source alternates with the same read-back.
  - Non-ASCII: only WardrobeStage's new section rule (U+2500), as in the existing rules. Escape it to `\u2500` if the transport needs ASCII.
  - `edits/summary.json` is what the replay reads.
- **`summary.json`:** the apply order with each step's target, list, read-back (bytes / djb2 / lines / last line) and why it is ordered there.
  - It also holds the ui/34 chunk step with its expected return, the two repo files' before and after hashes, the base digest, and the digest after all 9 steps (revision 2: 2864819929).
- **`rev1/`:** revision 1's `new/`, `edits/`, `summary.json` and `replay.txt`; `calc/rev2-<Name>.diff` are the revision 1 -> 2 diffs.
- **`calc/`:**
  - `headstand-geometry.luau` and `headstand-geometry.txt` (revision 2): the head form against the chest front, at faces 180 and 0.
  - `make_edits.py`: the builder.
  - `replay.mjs`: an independent Node replay, with its output in `replay.txt`.
  - `<Name>.diff` for all 9 scripts, plus `34-wear-sparkle.diff` and `audio-kit-wear.diff`.
  - `edit_kit_json.py`: the kit json edit. Python json round-trips the file byte for byte, which it asserts.
  - `live_proof.mjs` with its output in `live-proof.txt`.
  - `studio-proof.txt`: the read-only Studio readings.
  - `readback-hash.luau`: a read-only Edit chunk for the apply's before and after checks.
- **`gate/`:**
  - the scratch copies `base`, `new` and `ctl-c3`;
  - `gate-preview-base.txt/.json` and `gate-preview-new.txt/.json`;
  - `gate-control-c3.txt`.
- **`lint/`:** the StyLua and Selene runs (`final/` is new/ as linted) and the Selene control.

## SCRIPTS CREATED:
- None

## SCRIPTS MODIFIED: (prepared, NOT applied; lines = newlines + 1; read-back = bytes / djb2 / lines)
- **game.ReplicatedStorage.Shared.Theme** (ModuleScript, 2146 -> 2162 lines; 78933/2271486791 -> 79983/1504418537, revision 2) [surgical, 5 edits]
  - `Wardrobe.WearFeel.Sparkle.RoomColor = hex("#FFF6E6")` (:1477).
  - New `Wardrobe.WearFeel.Load = { MaxSeconds = 0.5 }` (:1483).
  - Motion rows (:1491-1512):
    - Hat `LiftStuds 0.45`, `motion(0.25, Quad, Out)`;
    - Outfit `LiftStuds 0.35`, `motion(0.25, Quad, Out)`;
    - Cape and MaxSeconds unchanged.
  - `Cutscene.Effects.Item.FaceDegrees.KitHead = 0` (revision 2) and `KitOutfit = 0`. Its comment now says what the Kit rows mean.
  - The switch block (lines 1-40) is byte-identical (live proof).
- **game.ReplicatedStorage.Shared.Config** (ModuleScript, 2611 -> 2613 lines; 83247/2672721054 -> 83455/1787620792) [surgical, 4 edits]
  - WearRare `Id = "rbxassetid://9126071452"` (:2333), Volume stays 0.3.
  - TakeOff `Id = "rbxassetid://9113820124"`, `Volume = 0.2` (:2393).
  - Swish `Volume = 0.4` (:2413).
  - A 2-line comment in the FEEL block.
  - Every changed line is inside the existing `if theme.KitArt.Enabled` and `if theme.Wardrobe.Enabled` gates (live proof).
- **game.ReplicatedStorage.Shared.AudioAlternates** (ModuleScript, 734 -> 736 lines; 20405/1608661554 -> 20624/2118973194) [surgical, 3 edits]
  - **WearRare:** Short and Seconds are now the new pick's (Bell Tone Burst 4, 0.872 s). Alts are 9116394545, then the old pick 9114301515.
  - **TakeOff:** Short and Seconds are now Cloth Flap 20's (0.613 s). Alts are the old pick 9113823745, then 9113822269 and 9113823265.
  - **The section list:** unchanged. It still lists only the rows Config holds.
- **game.ReplicatedStorage.Shared.WardrobeRules** (ModuleScript, 923 -> 932 lines; 32153/3239116446 -> 32616/3917665966, revision 3) [surgical, 1 edit] — review #5: `wearFeelProblems` checks `WearFeel.Load.MaxSeconds > 0` and `Sparkle.RoomColor` is a Color3
- **game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage** (ModuleScript, 1522 -> 1798 lines; 45989/2358312132 -> 56143/3216035792, revision 3) [surgical, 14 edits; or WardrobeStage.whole.json]
  - Revision 3: the review's blocks A-I. The match look is held for a loading outfit (`HeldLook`, `applyMatchLook`), there is no burst under the hat-off chips, a piece with nothing to fetch is cached, and `fetchAtTap` is recorded. `putOn(s, pending)`.
  - **New `TryOnPiece(slot, id, sparkle, rarity?)`** (:1326):
    - **Same piece already waiting:** a second tap on it keeps that wait.
    - **Kit piece not yet loaded:** a kit slot whose `Wear.Template(id)` exists and has not loaded this session gets a `Pending` record. `startLoad` runs PreloadAsync on that template's MeshParts, SurfaceAppearances, decals and SpecialMeshes only, on its own thread.
    - **Otherwise** (a piece already loaded, a non-kit slot, or no template) it swaps at once, as before.
  - **Swap timing:** `stepPending` (:853) runs first in each Heartbeat step. A record swaps when PreloadAsync has answered or when `LOAD.MaxSeconds` has passed since the tap.
  - **`putOn`** (:791) is the swap. It sets Dress, then `wearSlot`, then `Sparkle` (when asked), then `TryOn`, in that order. So review #1's rest box and R10's first pose hold.
  - **Supersede and clean-up:**
    - `Apply` (:1308) clears the slot's record first, so Back to mine, Wear and redress drop a wait.
    - `Leave` clears every record.
    - The load thread ends when PreloadAsync answers and only writes its own record. A piece whose every answer was Success is cached for the session (`piecesLoaded`).
  - **Room-kind sparkle:** emitters are tinted `ColorSequence.new(WearFeel.Sparkle.RoomColor)` (:1638), and the burst's Debug colour is now set.
  - **`Debug().load`** (:1737) = `{ waiting = { [slot] = id }, busy, maxSeconds, frame, last }`.
    - `last` = `{ slot, id, cached, waited, timedOut, statuses (PreloadAsync answers by AssetFetchStatus), fetchAtSwap (GetAssetFetchStatus of each MeshId/TextureID at the swap), tapFrame, swapFrame, tapUnix, swapUnix }`.
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe** (ModuleScript, 2110 -> 2116 lines; 61476/1367710974 -> 62155/1429411323, revision 4) [surgical, 5 edits]
  - Revision 4: `takeOff` and `backToMine` ask `SetMatchLook(classForLook())` after their Apply on the Outfit while the look is on (re-review #1).
  - `onCard`'s Apply, Sparkle and TryOn become one `WardrobeStage.TryOnPiece(slot, row.Id, KIT_SLOTS[slot] == true, row.Rarity)` (:1056).
  - The card state, tray, sounds, render and Bump still answer at the tap.
  - `Debug().load = stage.load`, so WardrobeProbe's existing "State" reading carries it.
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene** (ModuleScript, 1991 -> 2007 lines; 63651/3059311740 -> 64969/79070710, revision 2) [surgical, 5 edits]
  - `faceFor` (:543) is `math.rad(kitDegrees or faces[row.Slot] or faces.Default)`, where `kitDegrees` is `faces["Kit" .. row.Slot]` for a kit piece, unless the `KitFaceDefault` break is set.
  - `standDebug` adds `frontDot = -backDot`: the anchor part's front toward Cam_End, which for an outfit is the mannequin's Torso (:1829).
  - New `ChestCutscene._SetBreak(name, on)` (:2000), Studio only (assert `Config.IsStudio`), with a module `breaks` table.
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe** (ModuleScript, 3047 -> 3058 lines; 103071/3246902850 -> 103999/2223426169) [surgical, 4 edits]
  - `motionDone` (:244) also waits while `WardrobeStage.Debug().load.busy`, bounded by `Load.MaxSeconds + Motion.MaxSeconds + 0.1`. WardrobeStage is required on first use, as AnimationPlayer is.
  - C153: `HeadDoneAt 0.35` (was 0.28) and `OutfitDoneAt 0.5` (was 0.55). The lifts are read from Theme, so 0.45 and 0.35 follow on their own.
  - C153Sparkle adds "Beanie not neutral": the Beanie's burst colour must be RoomColor on every keypoint (:2646).
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe** (ModuleScript, 2758 -> 2829 lines; 90499/3163070399 -> 93362/617572837, revision 2) [surgical, 8 edits; or CutsceneProbe.whole.json]
  - Revision 2: the heading test and its control also read Head_KnightHelm (see Revision 2 above).
  - **Heading control:** C153Stands runs it right after the existing one (:2432). With `_SetBreak("KitFaceDefault", true)` the Gambeson at 4.3 must read `frontDot <= FrontMin` (0.5).
  - **Real path:** the Gambeson is also read at 7.2, and both 4.3 and 7.2 must read `frontDot > 0.5` (`fail("outfit heading")`, :2535).
  - **Control result:** `control.failed` = (no stand under `_SetStands(false)`) AND (the heading control failed). The heading's own reading is in `control.heading`, and `real.outfitHeading = { rest, still }`.
  - **Error path:** it also resets `KitFaceDefault`.
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe** (ModuleScript, 1933 -> 1963 lines; 63794/535400182 -> 64815/2781021250) [surgical, 5 edits]
  - `FeelWant` gains `Layered?` and `Loop?`. Wear is `Layered = true`, and RoomTone is `Loop = true`.
  - A Loop row is judged on `row.Loop == true` plus the existing load check (IsLoaded and TimeLength > 0), then `continue`: no heard length, no measure (:1379).
  - A Layered row's onset is recorded with `onsetJudged = false` and not judged; its loudness is (:1399).
  - The header is updated. BAD_ID is unchanged.

**Prepared repo files (the Game Master copies them in with the commit after apply):**
- **`ui/34-wear-sparkle.luau`** (4612/1992473568 -> 5088/1721696648)
  - `Lifetime 0.8-1.2` and the Size keypoint `0.3 -> 0.5`; count, colour, shape and everything else are unchanged.
  - The header gains a fix-round note, and the read-back adds `Size peak`.
  - It stays idempotent: it replaces only its own `WearSparkle` child.
- **`ui/audio-kit-wear.json`** (27270/1569198240 -> 29657/3882694616)
  - Rows: WearRare and TakeOff picks swapped with each old pick moved into the alternates; TakeOff volume 0.2; Swish volume 0.4. heardSeconds and heardRatio are recomputed (both 1.2).
  - The `audioAlternates` block is set equal to Shared.AudioAlternates.
  - Each changed or decided row gets an `f3` note with F3's measured numbers, and `fieldNotes.f3` describes that field.
  - A top-level `fixRound1` note records the decision.

## The design of #1, and what proves it

- **Where the wait lives.** In WardrobeStage, on the card path only: `TryOnPiece`.
  - `Apply(slot, id, motion?)` stays synchronous, so C153 Motion's same-frame readings, the open, Wear, Back to mine and the match look are unchanged.
  - The old piece stays because `s.Dress[slot]` keeps the old id until the swap. Anything that re-wears the slot in the meantime (hat off on Hair and Eyes, `SetMatchLook`) re-wears the old piece, never an unloaded new one.
- **What is loaded.** Only the tapped piece's kit template. Its MeshParts carry the mesh and the texture: every template read has MeshParts with TextureID and no SurfaceAppearance.
  - No chip-wide preload, so the 150 MB room cap meets only what the try-on would load anyway.
- **Last tap wins, no stacking, no leak.**
  - One record per slot. A new tap or an Apply on the slot drops the old record.
  - `stepPending` swaps a record once and removes it before it swaps.
  - The load thread cannot be cancelled. It ends when PreloadAsync answers and writes only into its own record, so a dropped record never swaps.
  - Leave clears the map, and its Heartbeat stops.
- **Reduced motion and the match look.**
  - Under reduced motion the swap still waits for the load, then Sparkle and TryOn return false: the piece appears at rest, never a cut to empty air.
  - Under the match look, TryOn returns false for an outfit, as before. `SetMatchLook` after the tap re-wears the old outfit until the swap.
- **The sounds still play at the tap.** The card answers the press at once (principle 3), and C153 Played's 0.15 s TapWait still counts them.
  - The material clink can therefore lead the drawn piece by the load time, at most 0.5 s. I left this as is; see spec decision 1 below.
- **How a test proves it.**
  - Client `WardrobeProbe.Run:Invoke("State")` returns `state.load.last` for the last swap. Its fields:
    - `tapUnix` and `swapUnix`: Unix ms, the same clock as the PrintWindow strip's frame names;
    - `waited`, `timedOut`;
    - `statuses` (PreloadAsync's answers) and `fetchAtSwap` (each MeshId and TextureID's fetch status at the swap);
    - `tapFrame` and `swapFrame`: Heartbeat frames.
  - On a strip:
    - every frame from tapUnix to swapUnix shows the old state;
    - the first frame at or after swapUnix plus about 2 frames shows the new piece, already lifted or folded.
  - If that still fails with `waited` near 0 and `fetchAtSwap` all Success, the delay is render-side, not fetch-side (ISSUES #1).

## #4: why the mannequin showed its back

- **The measurement.** A3 measured the cape at face 0 with the rig back's dot toward Cam_End at −0.916. So at face 0 a kit template's worn front faces the camera.
- **Why it applies to kit templates.**
  - `fitItem` sets the item's pivot to its bounding box, which takes the Handle's orientation.
  - An outfit's Handle is the Torso (`Wear.placement`: identity), and the mannequin is placed Torso = Handle.
- **The cause.** `FaceDegrees` has no Outfit row, so a kit outfit took `Default = 180`, the voxel convention ("a filed mesh shows its back at 0"). That turned the outfit and its mannequin away.
- **Not the kit-cape 180 rule.** The review suspected it reaching the Outfit slot, but the old code read KitCape only for `row.Slot == "Cape"`.
- **The fix.** `KitOutfit = 0`, read through the general `Kit<Slot>` lookup, and (revision 2) `KitHead = 0` for kit hats. Kit capes keep 180.

## #8: no camera re-fit to delay

- **The code.** On the tap path, `onCard` calls the stage's try-on and then `render()`. `render` never calls `SetFree`, `SetChip`, `SetShot`, `PullIn` or `Zoom`, the only callers of `aimCamera`. The shot boxes are fixed Theme boxes, not the clone's bounds.
- **The F3 hat strip** (scratchpad f3/raw/hat):
  - the first raw frame (−2.03 s) and the last (+2.41 s) have the same framing;
  - in the 0.04 s and 0.12 s frames the candles, beams and curtain are at the same pixels.
  - What changes is the clone's head: it turns toward the camera at 0.04-0.12 s and is back by 0.2 s.
- **What I did not change.** I did not add a delay to camera eases: it would make a chip change after a tap lag by up to 0.5 s.
- **The head turn's cause is not identified** (ISSUES #4).

## Gating and live safety (decision 14)

| Script | Live (KitArt and room off) | Studio |
|---|---|---|
| Theme | new data rows only. The switch block (lines 1-40) is byte-identical, and the E2 strings occur 1/1/0/1 as before (live proof). The live readers of the changed rows are AnimationPlayer (`TRY_ON`, used only with KIT_ON) and ChestCutscene (`FaceDegrees`, kit rows only for a kit item) | as designed |
| Config | the 3 changed rows sit inside `if theme.KitArt.Enabled` (WearRare) and `if theme.Wardrobe.Enabled` (TakeOff, Swish), so they are absent live. Everything before and after the FEEL block is identical (live proof) | new picks and volumes |
| ChestCutscene | `kitTemplateOf` is nil with KitAssets off, so `faceFor(row, false)` = `rad(faces[slot] or Default)`, exactly as before. The live proof evaluates both expressions for every slot row. `breaks` is empty and `_SetBreak` asserts IsStudio. `frontDot` is set only in `standDebug` for a built stand, and none is built live | KitOutfit 0, the heading test |
| WardrobeStage, Wardrobe | never required live: MetaUI requires Wardrobe only `if Theme.Wardrobe.Enabled`, and only Wardrobe and the probes require WardrobeStage | the load gate, the tint |
| AudioAlternates | required only by AudioProbe (`Config.IsStudio`) and SoundBoard (TrainingPanel's Sounds tab, `IS_STUDIO`) | notes only |
| WardrobeProbe, CutsceneProbe, AudioProbe | required only under `Config.IsStudio` (MetaUI :2737 and :2763, Audio :30) | the C153 changes |
| ui/34 chunk | asserts GameId, PlaceId, IsStudio and not running. It writes only `Assets.Fx.WearSparkle`, which only WardrobeStage's Wear kind reads (room only). It is replicated live but inert, as before | larger, longer sparks |

## How to apply (after review; publish-safe at every step)

**Before step 1:**
- Re-list `studio_id`.
- Confirm Edit, DevPlayLock nil, and no game in front.
- Run `calc/readback-hash.luau` (read-only, 10 targets). Expect `scripts=147 digest=1303513499` and every row equal to `summary.json` applyOrder[].before. Team Create can drop edits, so stop on any difference (memory team-create-drop-loses-edits).

**Steps 1-10 (revision 3):** one `multi_edit` per script (`datamodel_type: "Edit"`) with `edits/<Name>.json`. After each, read back bytes, djb2, lines and the last line, and stop on any mismatch.

| Step | Script | Read-back after | Must precede, and why |
|---|---|---|---|
| 1 | Theme | 79983 / 1504418537 / 2162 | WardrobeRules and WardrobeStage, which read `WearFeel.Load` and `Sparkle.RoomColor`; WardrobeProbe |
| 2 | Config | 83455 / 1787620792 / 2613 | AudioAlternates, AudioProbe |
| 3 | AudioAlternates | 20624 / 2118973194 / 736 | |
| 4 | WardrobeRules | 32616 / 3917665966 / 932 | (after Theme; never required live; before WardrobeStage so the room lands together) |
| 5 | WardrobeStage | 56143 / 3216035792 / 1798 | Wardrobe (hard: `onCard` calls `TryOnPiece`), WardrobeProbe |
| 6 | Wardrobe | 62155 / 1429411323 / 2116 | |
| 7 | ChestCutscene | 64969 / 79070710 / 2007 | CutsceneProbe (hard: `_SetBreak`) |
| 8 | WardrobeProbe | 103999 / 2223426169 / 3058 | |
| 9 | CutsceneProbe | 93362 / 617572837 / 2829 | |
| 10 | AudioProbe | 64815 / 2781021250 / 1963 | |

**Step 11, the ui/34 chunk:**
- Run `new/ui/34-wear-sparkle.luau` with `execute_luau`, Edit, not running.
- Expect a return starting `WearSparkle 1 emitter (Shape Box/Surface/Outward, Lifetime 0.8-1.2, Size peak 0.50, Speed 1.0-2.5, Drag 3, Enabled false, Rate 0, EmitCount 12`.
- It is data only, so its place in the order is free; run it in the same sitting, after the scripts.
- Re-run it after any future ui/07-fx.luau run, because 07 destroys and rebuilds Assets.Fx.

**After apply:**
- Run `calc/readback-hash.luau` again. Expect digest 470214779 (revision 4, all 10 steps) and every row equal to .after.
- Read get_console_output, then Script Analysis (strict) on the 10.
- Re-mirror and run mirror-gate: expect PASS, 147, and C1, C3 and S2 quiet.
- The Game Master copies `new/ui/34-wear-sparkle.luau` and `new/ui/audio-kit-wear.json` into `T-Interactive/games/voxelwars/ui/` with the mirror commit.

**Why every prefix is publish-safe:**
- No step changes a live path (the table above).
- The only ordering hazards are Studio-only: a new Wardrobe over an old WardrobeStage, and a new CutsceneProbe over an old ChestCutscene. The order prevents both.
- Apply all 9 and the chunk in one sitting before any play.

**Rollback:**
- Re-apply `orig/<Name>.luau` per script (the same read-back, against .before).
- `ui/34`: run the committed chunk again (orig).

## Re-check plan (F1-style session; Ask F1's foreground and RenderStepped > 0 checks first; a fresh play session, so no piece is cached)

**C153 7/7.** Each control runs first and must fail.
1. Server `t153Begin` (unchanged).
2. Client `C153FlapArm`, the walkthrough's sprints, then `C153Flap` (unchanged; live = 2).
3. Open the room, then the Beanie, Main and Phoenix by real clicks (walkthrough steps 5-7). Step 6 changes: expect `State.load.last.id = Head_Beanie` with `timedOut false`. `Debug().tryOn.active` is now true from the swap, not the click, so read it within 0.5 s, and false within 0.25 s after the swap.
4. **`C153Played`:** unchanged expectations. Sounds still play at the tap.
5. **`C153Sparkle`:** as before, and the Beanie's Room burst colour is `fff6e6,fff6e6`; a "Beanie not neutral" fail means the tint is missing. Phoenix Wear 12 FFB02E box; Prism 14 with the gradient; budget; reduced.
6. **`C153Motion`:**
   - Beanie: the same frame is active with count + 1 and every lift 0.45 ± 0.005. By 0.35 it is inactive, with lifts 0 and seated (AttachOffset ± 0.001).
   - Starfall: unchanged.
   - Gambeson (match look off): the first frame is 0.35 everywhere. A sample in (0.08, 0.15) has torso < arm and legs at 0.35. By 0.5 it is inactive at identity.
   - Match look on: no motion.
   - Control: reduced motion gives no lift.
7. **`C153RowsStart` / `C153Rows`.** Expect `ok = true`; the control (BAD_ID) reads not loaded.
   - The rows that changed:
     - WearRare 9126071452: onset about 0.044-0.065 and loudness about 36-38;
     - TakeOff 9113820124: onset about 0.043 and loudness about 49.7;
     - Swish: loudness about 10.6-11.0 at 0.4 (thin margin, ISSUES #5);
     - Wear: `onsetJudged false`, onset recorded at about 0.13-0.15, loudness about 24-25;
     - RoomTone: `loop true`, no onset and no loudness.
   - Heard lengths are 1.2 for WearRare and TakeOff.
   - The other 7 rows read as in F1 and F3.
8. Close, then **`C153Stands`:**
   - **Heading control:** `control.heading.failed` true. Under `KitFaceDefault` the Gambeson and (revision 2) the Knight Helm both read frontDot about -0.9.
   - **Existing control:** no stand under `_SetStands(false)`.
   - **Real path:** `real.outfitHeading` and (revision 2) `real.helm.heading`, rest and still, all about +0.9 (> 0.5).
   - Crown, cape (`backDot` about 0.93), gear, band, title sway, kit-off and reduced as in F1.
9. **Server `check C153`:** pass true, FeelMarks 7, `controls=7/7 failed as expected`.
10. **`t153End`:** restored true.

**Re-runs:**
- **C133 13/13.** TryOn, KitOnly and Parity: `motionDone` now waits for loads too, up to about 0.6 s more per first tap.
- **C152 10/10.**
- **C104:** it loads the two new picks.
- **C50 and C51:**
  - C50: every sample is before LidOpen, and `faceFor` is read at LidOpen.
  - C51: reads no yaw.
- **C130 8/8.**
- **C125 9/9** (computer-player).
- **Test 7 scene 1:** room peak at most 150 MB with real try-ons.

**Frame strips** (F3's PrintWindow tools, with frames named by Unix ms). Read `State.load.last` after each strip. What each still must show:

**#1, on first taps of the Beanie, Plaid Cloak, Gambeson (client DevKitSale), Stargazer and Prism Halo:**
- Every frame from the tap to `swapUnix` shows the old state, a bare head or the previous piece, and no sparks.
- The first frame at or after `swapUnix` plus about 34 ms shows the new piece:
  - the hat floating about 2.4 rig pixels above the head;
  - the cape's rows folded;
  - the outfit lifted.
- No frame shows sparks round a slot with no piece drawn.
- `load.last`: `timedOut` false, `statuses` all Success, `fetchAtSwap` all Success; record `waited`.

**#2:**
- Beanie: a visible gap between the brim and the head at swap + 0.04-0.10 s; seated by + 0.25 s; no frame dips into the head.
- Gambeson: the legs visibly lifted at + 0.1 s; settled by + 0.4 s.

**#3:**
- Beanie (Common): cream or white four-point stars, no gold.
- Stargazer (Epic): pink sparks about as large as the Beanie's stars, round the hat, for about 1 s.
- Phoenix (Legendary) in the Back shot: orange sparks outside the cape's outline between + 0.1 and + 0.6 s.
- Prism (Mythic): gradient sparks.
- A Common next to a Legendary must read the Legendary as the special one.

**#4 (reveal, CutsceneProbe Hold/Seek):**
- Gambeson at 4.3 and 7.0 s: the face, buttons and belt, and the Knight shield toward the camera; its back at 5.5 s.
- 3.8-4.3 s: nothing through the chest's front (R4, now at face 0).

**#8 (optional):** in the hat strip, log the clone's Neck Motor6D Transform and its playing clip per frame to name the head turn.

## Spec decisions I made (flag any to the reviewer)

1. **Sounds stay at the tap; only the swap, sparkle and motion wait.** The GM's text names those three, and principle 3 wants the press answered at once. C153 Played's TapWait also depends on it. If the clink should land with the drop, the sound list would move into `putOn`, and Played would wait for `load.busy` false.
2. **A second tap on the piece already loading keeps the first wait.** "Last tap wins" still holds for a different piece or an Apply.
3. **The cache is per client session and only for an all-Success load.** A failed or timed-out load waits again next time, up to the cap.
4. **Kit<Slot> is a general lookup** (`faces["Kit" .. row.Slot]`). KitCape keeps its value, and a later KitHead is one row. The control break `KitFaceDefault` skips every Kit row; the Gambeson and (revision 2) the Knight Helm use it.
5. **The heading threshold is 0.5** (60 degrees), a probe test value like `MouthSlack`. Expected readings are about ±0.92.
6. **The room tint lives in `WearFeel.Sparkle.RoomColor`, not in 2a's `Wardrobe.Sparkle` row,** so all of FEEL's sparkle rows sit together. Its colour is #FFF6E6, the cream already used by `Voxel3D.LightColor`.
7. **(Superseded in revision 3.)** `Load` was left out of `WardrobeRules.ValidateRows`. The review showed that a missing `MaxSeconds` would stall the frame step, so WardrobeRules now checks `Load.MaxSeconds` and `Sparkle.RoomColor`.
8. **The optional cape side-sparks (#3) are not done.** Box-surface emission is spread by face area, so most sparks come from the cape's two big faces. Emitting from its sides needs two side holders or another shape. That is not small, and the larger, longer sparks may already be enough. The Phoenix strip decides.

## REMOTES:
- None (no remote, handler or fire added or changed)

## INTERFACE CONTRACT:
- **Attributes:** none new. The probes read the existing `Cos_Head`, KitKey and TeamColor.
- **Config keys:**
  - `Theme.Wardrobe.WearFeel.Sparkle.RoomColor = #FFF6E6`;
  - `Theme.Wardrobe.WearFeel.Load.MaxSeconds = 0.5`;
  - `Theme.Wardrobe.WearFeel.Motion.Hat = { LiftStuds = 0.45, Motion = (0.25, Quad, Out) }`;
  - `Theme.Wardrobe.WearFeel.Motion.Outfit.LiftStuds = 0.35` and `.Motion = (0.25, Quad, Out)`;
  - `Theme.Cutscene.Effects.Item.FaceDegrees.KitOutfit = 0`;
  - `Config.Audio.Rows.WearRare.Id = rbxassetid://9126071452`;
  - `Config.Audio.Rows.TakeOff.Id = rbxassetid://9113820124`, `.Volume = 0.2`;
  - `Config.Audio.Rows.Swish.Volume = 0.4`.
- **New public functions:**
  - `WardrobeStage.TryOnPiece(slot, id, sparkle, rarity?)`;
  - `WardrobeStage.Debug().load`;
  - `ChestCutscene._SetBreak(name, on)` (Studio).
- **Authority:** unchanged. All of it is client display; a try-on still sends 0 Locker_Equip.

## INSTANCES CREATED:
- None. At run time the room creates no new instance kind; the try-on load creates none.

## ASSETS USED:
- **Config picks, changed:**
  - rbxassetid://9126071452 for WearRare: Synth Sparkle Tone High Pitch Bell Tone Burst 4, ProSoundEffects;
  - rbxassetid://9113820124 for TakeOff: Cloth Flap 20, ProSoundEffects (also CapeFlap's alternate 2).
- **Alternates, moved:** rbxassetid://9114301515 (WearRare) and rbxassetid://9113823745 (TakeOff).
- **All four** are already in content/assets.json "verified" (checked). The scratch gate's C3 is clean, and the C3 control flags the two picks when they are removed.
- **Particle texture:** unchanged (`rbxasset://textures/particles/sparkles_main.dds`, engine).

SCHEMA MODULE: N/A (no saved-data change; schema-guard reads version 3, hash ac396a5502ad4479, unchanged in the preview)

## FIXES APPLIED: (prepared, not applied)
- #1 [HIGH] WardrobeStage `TryOnPiece`/`stepPending`/`putOn`, Wardrobe `onCard`, WardrobeProbe `motionDone` — load-before-swap with a 0.5 s cap, last tap wins — VERIFIED (offline): replay; Selene and StyLua; the strip check above proves it in play
- #2 [MEDIUM] Theme Motion.Hat and Motion.Outfit; WardrobeProbe HeadDoneAt and OutfitDoneAt — VERIFIED (offline): replay; ValidateRows' MaxSeconds rule holds (Hat 0.25, Outfit 2 × 0.075 + 0.25 = 0.40, both ≤ 0.5)
- #3 [MEDIUM] ui/34 (Size 0.5, Lifetime 0.8-1.2); Theme RoomColor; WardrobeStage Room-kind tint; WardrobeProbe C153Sparkle colour check — VERIFIED (offline): chunk parses (Selene 0/0/0); replay
- #4 [MEDIUM] Theme KitOutfit; ChestCutscene `faceFor`, `frontDot`, `_SetBreak`; CutsceneProbe heading test and control — VERIFIED (offline): replay; the live proof's faceFor table
- #5 [MEDIUM] Config rows; AudioAlternates; ui/audio-kit-wear.json; AudioProbe Rows rules — VERIFIED (offline): replay; json round-trip; C3 control
- #8 [LOW] not applied: no camera re-fit exists on the try-on path (evidence above)

## VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was written to Studio (prepare-only). Instead:
  - the 9 lists and 2 whole-Source alternates replay to new/ byte for byte (`calc/replay.mjs`);
  - every old_string is unique at its turn;
  - every file has `--!strict` on line 1, LF only, and `return <Module>` last.
- [x] Remote cross-reference: no remote touched (R1 n/a); remote-audit 0 findings
- [x] Purchase-finished handlers are UI-only (R2); no purchase code touched; ProcessReceipt assignments in place: 1 (unchanged)
- [x] Every handler: none added or changed (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 3, unchanged in the preview
- [x] No magic numbers outside config:
  - the new tunables are Theme and Config rows;
  - the probes' tolerances are C153 test values;
  - no loadstring, permission flag, `wait(`/`spawn(`/`delay(`, TODO or `_G`.
- [x] Instances: none created. Studio was read-only: 147 of 147 Sources equal the mirror (digest 1303513499 on both sides), and the 9 targets equal orig/.
- [ ] get_console_output: not run (nothing was written)
  - StyLua 2.5.2 `--check` is clean on all 9.
  - Selene 0.29.0 gives 0/0/0 (the control gives 1 error and 2 warnings).
  - Scratch mirror-gate on gate/new: PASS, totals clean, 147.
- [ ] Strict type check: not run (no luau-analyze here). Read by hand; Script Analysis must be read after apply (ISSUES #6).

## ISSUES:

#1 [MEDIUM]: The load gate may not cover a render-side delay
- **Location:** WardrobeStage `TryOnPiece` (F3 #1).
- **Expected:** the piece is drawn in the swap frame.
- **Actual:** unproven.
  - Rewards.Init spawns `ChestCutscene.Preload`, which PreloadAsyncs every item template at join. For a kit Head or Cape row, that template is the Wearables template. So F3's pieces may already have been fetched, and its 0.1-0.35 s blank may be render-side.
  - ChestCutscene's own comment says "a big mesh first shown mid-shot arrives late, even preloaded", which is why it keeps `CutsceneWarm` copies.
  - If so, PreloadAsync answers at once and the swap still flashes empty.
- **Impact:** #1 not fixed, and the hat drop still unseen.
- **Fix:** Game Master. Read `State.load.last` with the strip.
  - If `waited` is about 0.1-0.35 s, the gate works.
  - If `waited` is about 0 with `fetchAtSwap` all Success and the strip still blanks, the next lever is a warm copy:
    - park a clone of the tapped piece out of shot during the wait, under the stage floor, as CutsceneWarm does;
    - swap after it has existed for a frame or two;
    - destroy it at the swap.
  - That warm copy would be a new architect and GM decision.

#2 [MEDIUM] (FIXED in revision 2: KitHead = 0, the Knight Helm heading test, geometry checked): Kit hats show the camera their back in the reveal, the same cause as #4
- **Location:** Theme `FaceDegrees` (no KitHead row); ChestCutscene `faceFor`.
- **Expected:** a won hat's front, and its head form's, toward Cam_End at 4.3 and 7.0 s.
- **Actual:**
  - Every kit hat's AttachOffset is CFrame (0, 0.75, 0) with no rotation (read in Studio), so its worn front is −Z like the outfit's.
  - At Default 180 it faces away.
  - The Crown is symmetric, so F3 could not see it. Head_KnightHelm (Crates = Wood and Gem) has a front.
- **Impact:** with KitArt on, a won Knight Helm turns its back to the camera at rest and after its turn.
- **Fix:** Game Master or architect decision. It is one Theme row, `KitHead = 0,` after `KitOutfit = 0,`, with no code change.
  - Re-check C153 Stands' Crown marks (all yaw-relative or rotation-invariant, so expected unchanged).
  - Re-check a Knight Helm reveal still at 4.3 and 7.0, and the head form's rise against the chest front (A3 #2's slide now at face 0).
  - Revision 2 did all three: the Crown's marks are unchanged by construction, the Helm is tested, and the head form clears the chest front at face 0 for every kit hat.

#3 [LOW]: The movement F3 read as a camera re-fit (#8) is the clone's head turning
- **Location:** F3 hat strip, 0.04-0.12 s.
- **Expected:** a still clone during the drop.
- **Actual:** the head yaws toward the camera and back within about 0.2 s. The cause is not identified: possibly an idle-variety clip, or something at the try-on's rescan.
- **Impact:** a small distraction during the drop.
- **Fix:** Game Master or luau-scripter. Log the clone's Neck Transform and the playing clip per frame in the next hat strip, then decide.

#4 [LOW]: TakeOff's new pick is also CapeFlap's alternate 2
- **Location:** AudioAlternates CapeFlap.Alts[2], Config TakeOff.
- **Expected:** distinct sounds per row.
- **Actual:** if CapeFlap is ever swapped to its alternate 2, the take-off whump and the cape flap would be the same file.
- **Impact:** none today.
- **Fix:** Game Master at Ask F3. Note it if CapeFlap is redone.

#5 [LOW]: Swish passes loudness by about 5%
- **Location:** Config Swish Volume 0.4 (C153 Rows `C153_LOUD` 10).
- **Expected:** a margin.
- **Actual:** F3 read 10.56-10.95 against 10, and reads varied by 2%.
- **Impact:** a possible C153 Rows false fail on a low read.
- **Fix:** Game Master. Accept, or set 0.42 at F3 if a re-read lands under 10.

#6 [LOW]: Strict mode is unproven until Script Analysis after apply
- **Location:** the 9 Sources.
- **Expected:** 0 strict errors.
- **Actual:** no analyzer here.
  - The new code follows forms that already pass in these files (AudioProbe's PreloadAsync callback form, if-expression narrowing, `{ [string]: any }` Debug rows).
  - The template refinement in `TryOnPiece` uses `if template and ... then`.
- **Impact:** a warning, not a runtime fault.
- **Fix:** luau-scripter, after apply. Read Script Analysis on the 9 and fix anything it names in the same sitting.

## WAITING ON AIDEN:
- None new from this prep (nothing applied, uploaded, spent or published). After apply, the place needs a Studio save as in F2 (studio_ui), which the Game Master files. The kit hats' new heading (revision 2) joins the F3 stills.

TOTAL: 10 scripts prepared (10 modified, 0 created), 20214 lines after the change (revision 4), plus 2 repo files (ui/34 chunk, audio kit json); none applied
READY FOR REVIEW
