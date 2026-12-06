=== SCRIPTER REPORT ===
Cycle: VoxelWars Release 2, R2-S10-FEEL, build step A4 (code)
Studio: 0b1ae3b9-4bb5-465e-8a05-25b5131dc1da (place "VoxelWars", placeId 102398406188704)
Report path: T-Interactive/games/voxelwars/reports/v1/luau-scripter-feel-a4-prep.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-wardrobe-feel.md (decisions 1-15, Parts 1-3, Script Modifications, Config, Checks C153, Build Order A4), with A2's reports/v1/experience-designer-feel-audio.md and ui/audio-kit-wear.json, and A3's reports/v1/experience-designer-feel-art.md
Mode: E cross-cutting (offline prepare only; nothing applied to Studio or the repo)
Task: Write all of A4 (Theme, Config, MetaConfig, WardrobeRules, Wear, AnimationPlayer, WardrobeStage, Wardrobe, ChestCutscene, AudioCharacters, AudioAlternates, the new FeelHarness and the MetaHarness, WardrobeProbe, CutsceneProbe and AudioProbe changes), fold in A3's issues #1-#3 and #5 and A2's issue #1, plus the coordinator's FlatOff/FlatDefault readings; apply nothing. Revision 2: the fixes from reports/v1/luau-reviewer-feel-a4.md (VERDICT: NEEDS FIXES).

## Revision 2 (luau-reviewer-feel-a4.md #1-#6)

Offline, as before. Studio was read only in Edit (04:41:35Z) and is unchanged: 146 scripts, digest 3715567137, DevPlayLock absent, FeelHarness absent. Every fix uses the reviewer's replacement code as written; no change was forced. Revision 1 is kept at `feel-a4/rev1/` (`new/`, `edits/`), and the revision 1 -> 2 diffs are in `feel-a4/calc/rev2/<Name>.rev2.diff`.

**What changed, exactly**
- **#1 [MEDIUM] The sparkle box is measured at rest.**
  - WardrobeStage gains `TryOn(slot) -> boolean`. It plays the worn piece's motion, except for an empty slot, under reduced motion, or for an outfit under the match look.
  - `Apply(slot, id?, motion?)` now ends with `if motion == true then WardrobeStage.TryOn(slot) end`, so C153 Motion's `Apply(slot, id, true)` is unchanged.
  - Wardrobe.onCard now runs `Apply(slot, row.Id)` at rest, then `Sparkle(slot, row.Rarity)`, then `WardrobeStage.TryOn(slot)`, all in the same handler before the frame renders, so R10 holds.
  - The header lines are the reviewer's.
  - Apply order: WardrobeStage (step 8) before Wardrobe (step 9) is now a hard Studio edge, and the order already has it.
- **#2 [MEDIUM] RoomTone now loops** (Game Master: keep the row).
  - Wardrobe requires AudioMix (`if Theme.Polish.Enabled`, which the room always has) and adds `roomBed`, `startRoomBed()` and `stopRoomBed()`.
  - The open's `Sfx.Play(SOUNDS.Room)` becomes `startRoomBed()`: a Loop row plays as `AudioMix.NewLong(SOUNDS.Room, AudioMix.VoiceFolder())`, so it loops and keeps its voice.
  - `finish()`'s `Sfx.FadeOut` becomes `stopRoomBed()`: the long fades over RoomFadeSeconds through `AudioMix.Fade` and is destroyed in the fade's done, which is AudioWorld's stopLoop and AudioMusic's fadeOut pattern. NewLong's own Destroying hook clears `longs` and `fades`.
  - A one-shot row, or no AudioMix, falls back to Sfx as before.
  - **How it stops cleanly in each case named:** every way out reaches `finish()`, the only writer of `roomState = "Closed"`.
    - Close (button, Q, panel, source): `closeWithWipe` -> Cover -> `finish`.
    - Torn down mid-open: `cut` failing -> `closeNow("error")` -> `finish`. A close while Opening is instant -> `closeNow` -> `finish`, and `stopRoomBed` is a no-op (the Sfx fade) if the bed never started.
    - Player leaves: the character's Died, CharacterRemoving or CharacterAdded -> `Close("died")` -> `closeNow` -> `finish`. A Mode -> `Close("match")` -> `finish`. Leaving the game destroys the client with its Sound.
    - A reopen during a fade starts a new bed, and the old one finishes its fade and is destroyed.
- **#3 [LOW] ChestCutscene loads Shared.Wear lazily.**
  - The module-level `local Wear = require(...)` is gone.
  - `kitTemplateOf` now returns nil at `not KitAssets.Enabled()` before it requires Wear, so a live client loads what it did before (AnimationPlayer's rule).
  - The comment above it is updated.
- **#4 [LOW] C153RowsStart always reports.** AudioProbe runs `runFeelRows` under pcall. On an error it removes `SoundService.AudioProbeFeel` and sets `feelRows = { done = true, ok = false, why = "C153Rows stopped: ...", control = { failed = false } }`.
- **#5 [LOW] Every C153 reading restores its Studio overrides on any stop.**
  - The successful paths already reset each override inline right after its step, and every early return comes before any override is set. The pcall branch covers a stop part way, so the reset now happens whichever way the reading ends.
  - CutsceneProbe `C153Stands`: under pcall; on an error, `api.Close`, `ChestCutscene._SetStands(nil)`, `KitAssets._SetEnabled(nil)`, `UIKit._SetReduced(false)` and `api.SetProbe(false, nil)`.
  - AudioProbe `C153Flap`: under pcall; on an error, `AudioMix._Break("FlapEverySprint", false)` and `KitAssets._SetEnabled(nil)`.
  - WardrobeProbe `run()`: on an error in any `C153*` reading, `UIKit._SetReduced(false)`, `_Break("GenericTryOnSound", false)`, `WardrobeStage._SetBreak("SparkleAnyRarity", false)` and `SetMatchLook(nil)`, each guarded.
- **#6 (note) Dropping TryOn or Wear means adjusting Played.** The C153 block's header comment in WardrobeProbe now says: C153Played counts the carried TryOn and Wear rows (its control, Title_Rookie and Main), so if Aiden's F3 review drops either row (decision 12), Played's wants must be adjusted in that same step or Played false-fails.
  - The same holds for this report's check plan. Dropping RoomTone or any other carried row needs nothing: AudioAlternates and C153 Rows list only filed rows.

**Regenerated:** edits/ (17 lists), the `.whole.json` alternates (now 6: Wardrobe, at 9 edits, and WardrobeProbe, at 8, join AnimationPlayer, WardrobeStage, ChestCutscene and AudioCharacters), summary.json, the replay, StyLua, Selene, the calc/*.diff and the scratch mirror-gate preview.
- Replay: all 17 lists and all 6 alternates rebuild new/ byte for byte.
- StyLua `--check` is clean, and Selene gives 0/0/0.
- mirror-gate on gate/new (all 17 files equal to new/): PASS, totals clean, 147 files.
- Config and AudioAlternates are unchanged since revision 1, so the C3 control still stands.

**Revision 2 hashes** (the other 11 scripts are unchanged from revision 1):

| Script | Rev 1 bytes / djb2 / lines | Rev 2 bytes / djb2 / lines | Edits |
|---|---|---|---|
| WardrobeStage | 45426 / 2064822343 / 1513 | 45989 / 2358312132 / 1522 | 8 (+ whole) |
| Wardrobe | 60161 / 4151659297 / 2073 | 61476 / 1367710974 / 2110 | 9 (+ whole) |
| ChestCutscene | 63454 / 2940308144 / 1989 | 63651 / 3059311740 / 1991 | 15 (+ whole) |
| WardrobeProbe | 102487 / 3068968992 / 3035 | 103071 / 3246902850 / 3047 | 8 (+ whole) |
| CutsceneProbe | 90102 / 2144277301 / 2744 | 90499 / 3163070399 / 2758 | 3 |
| AudioProbe | 63219 / 2472636651 / 1909 | 63794 / 535400182 / 1933 | 4 |

**Added to the F1 check plan:**
- **The RoomTone loop** (reviewer, not confirmed): open the room for 40 s or more, then run a Client chunk that reads `game.SoundService.AudioVoices.RoomTone`. Expect Looped true, IsPlaying true and TimePosition advancing past 36 s. After a close, expect it gone within RoomFadeSeconds.
- **The sparkle at rest**: a real click on Cape_Phoenix. `WardrobeStage.Debug().sparkles[1].bounds` should equal the cape's rest `GetBoundingBox` size after the motion, within 0.01.
- **C153 Flap with the walkthrough's input** (reviewer note): LeftControl is a tap that starts a sprint, so the second press in step 4 is a no-op, not a start inside the Gap. Expect `live = 2` and `gapped = 0`; the mark judges `live == 2` only.

## In short (revision 1; revision 2's changes are above)

- **Nothing was applied.** Studio was used read-only: `get_studio_state`, and two hash chunks. No multi_edit, no Source write, no play session, and DevPlayLock was not touched.
  - Part of the run, Studio was in another session's play test, so the work was done against src-mirror at 9f5912b5.
  - Once Edit came back (04:01Z), Studio equalled the mirror: 146 of 146 scripts, and one digest over the sorted path, class, bytes and djb2 lines (3715567137) on both sides.
- **runC51 reads no end-frame yaw.** C51's expectations do not move (section below). C50 samples only before LidOpen, so it does not see the stands either. A3 asks to re-run both after apply; they are in the check plan.
- **17 scripts are prepared:** 16 modified and 1 new (`ServerStorage.VoxelTest.FeelHarness`). The script count goes from 146 to 147.
- **What was folded in:**
  - A3 #1 HIGH: a kit cape reveals at `FaceDegrees.KitCape = 180`.
  - A3 #2 MEDIUM: the stand rises on the chest's centre line.
  - A3 #3 LOW: the mannequin's feet sit at `Rig.Parts.Torso.Center.Y * PxStuds`.
  - A3 #5 LOW: `RevealStands` is added to SAVED_ASSETS.
  - A2 #1: C153 Rows uses a parented Sound and judges IsLoaded and TimeLength, with a BAD_ID control that must fail.
  - The coordinator's addition: WardrobeProbe `FlatOff` and `FlatDefault`.
- **Every sound Id comes from A2's kit**, spliced by `calc/splice_audio.mjs` so no Id is typed by hand.
  - 12 picks go in Config and 24 alternates in AudioAlternates. All 36 are in content/assets.json "verified".
- **No new switch line.** world/48 E2's three strings occur once each in the new Theme, as before.
- **Live is unchanged at every step of the apply order** (gating proof below). Everything new runs behind `KitAssets.Enabled()`, `Theme.KitArt.Enabled` or `Theme.Wardrobe.Enabled`, or only inside the room, which is required only while the room is on.
- **Gate preview** (mirror-gate on a scratch copy with the 17 files): PASS, totals clean, 147 files. The base copy is also PASS, with 146 files.
  - The C3 control (two new ids removed from "verified") flags both ids, at Config.luau:2313 and AudioAlternates.luau:663.
  - StyLua 2.5.2 and Selene 0.29.0 are clean, and the planted Selene control shows 1 error and 2 warnings, so the linter is live.
- **Edit lists replay byte for byte.** `calc/replay.mjs` is a Node replay that is independent of the Python builder. Every list rebuilds new/ exactly, and every old_string is unique at its turn.

## Files

Scratch root: `C:/Users/aiden/AppData/Local/Temp/claude/d484e2d0261e8c84/4ea8ef1c-fa61-4962-8ab1-cd1b133fce43/scratchpad/feel-a4/`
- **`new/`:** the 17 full new Sources, `<Name>.luau`. FeelHarness.luau is the new ModuleScript for `game.ServerStorage.VoxelTest.FeelHarness`.
- **`edits/`:** one multi_edit list per script, `<Name>.json`, each with `target` and `datamodel_type: "Edit"`.
  - FeelHarness.json also carries `className: "ModuleScript"`, and its one edit has an empty old_string (multi_edit creates the script).
  - Scripts with 8 or more edits also get a whole-Source alternate, `<Name>.whole.json`: one edit, the whole of orig to the whole of new. These are AnimationPlayer, WardrobeStage, Wardrobe, ChestCutscene, AudioCharacters and WardrobeProbe (Wardrobe and WardrobeProbe joined at revision 2).
- **`rev1/`:** revision 1's `new/` and `edits/`. `calc/rev2/` holds the revision 1 -> 2 diffs.
  - `summary.json` gives the apply order and the bytes, djb2 and lines before and after.
- **`orig/`:** the 16 starting Sources. They equal src-mirror and Studio.
- **`calc/`:**
  - `make_edits.py`: the builder (diff hunks to unique edits).
  - `replay.mjs`: the independent replay, with `replay.txt` its output and `summary.txt`.
  - `<Name>.diff` for all 16 modified scripts.
  - `splice_audio.mjs` (Config and AudioAlternates rows from the kit) and `edit_audiochar.py`.
  - `studio-proof.txt`.
  - `selene-ctl/`: the planted Selene control.
- **`gate/`:** the scratch copies `base`, `new`, `ctl-c3` and `ctl-c1`.
  - `gate-preview-base.txt/.json` and `gate-preview-new.txt/.json`.
  - `gate-control-c3.txt` and `gate-control-c1.txt`.

## runC51: no end-frame yaw (the spec's question)

`CutsceneProbe.runC51` (CutsceneProbe.luau:418-458 in the mirror) runs the eight ways out through `exitRows`.
- **What it reads:**
  - `restoreState()`: CameraType, Subject, Fov, the camera's child names, HUD, panels, CratesVisible, touch, ControlsFrozen, RootAnchored, the wallet hold, RevealShown, Playing, StageParented, the ChestWipe and the preview rig count.
  - `tookOver()` and `endFrameShows()` (NiceButton and ItemName visible).
  - The 2D fallback.
- **Where it seeks:** only to MID_SECONDS 0.6 and THROW_SECONDS / 2 (0.25). The Skip row jumps to End through `api.Skip()`.
- **It never reads the item's or a stand's pivot, so C51 needs no edit.**
- **What FEEL changes under it:** with KitArt on, the Wood/Rare preview item can be a kit Head or Cape row.
  - Then the Skip row now builds a stand at LidOpen and parents it under the stage model at RarityPop.
  - `api.Close()` destroys it through `s.Temp`.
  - `restoreState` lists only the camera's own children, and the stand is a grandchild under the stage model. So `difference` stays empty.
- **C50:** its SAMPLE_TIMES all fall before LidOpen (2.19 < 2.2). The stand is built at LidOpen and parented at RarityPop. `_Snapshot` prints a stand line only once it is parented. FaceDegrees.KitCape is read only from ItemRise (2.6). So every C50 digest is unchanged.

## SCRIPTS CREATED:
- game.ServerStorage.VoxelTest.FeelHarness (ModuleScript, 507 lines; 17185 bytes; djb2 3145856503) — C153 (7 marks, FeelMarks), and t153Begin / t153End; loaded by MetaHarness the way WearHarness is

## SCRIPTS MODIFIED: (prepared, NOT applied; lines = newlines + 1)
- **game.ReplicatedStorage.Shared.Theme** (ModuleScript, 2075 -> 2146 lines; 75876 -> 78933 bytes; djb2 2136451213 -> 2271486791) [surgical, 2 edits]
  - `Wardrobe.WearFeel` (:1456), after Budgets:
    - Sounds: Material, Rare, RareFrom and KitSlots.
    - Sparkle: Template, HolderName, From, Counts, CountRange, LowEndShare, Pad, and Gradient `{ Mythic = true }`.
    - Motion: JointName, MaxSeconds, Hat, Cape and Outfit with Order.
  - `Cutscene.Effects.Item.FaceDegrees.KitCape = 180` (:1825; A3 #1).
  - `Cutscene.Effects.Stands` (:1836): Folder, Models, MannequinBase, AnchorName, Name, MannequinGear and Turn `motion(2.4, Sine, InOut)`.
  - The switch lines (:24-28, :710) are untouched.
- **game.ReplicatedStorage.Shared.Config** (ModuleScript, 2485 -> 2611 lines; 80217 -> 83247 bytes; djb2 2457352561 -> 2672721054) [surgical, 2 edits]
  - `Audio.Character.FlapRow = "CapeFlap"` and `FlapMinSpeed = 8` (:2161).
  - After the `Config.Audio = {...}` literal, still inside `if theme.Polish.Enabled` (:2306 onward):
    - `if theme.KitArt.Enabled then` WearCloth, WearMetal, WearRare and CapeFlap.
    - `if theme.Wardrobe.Enabled then` the 8 carried room rows.
  - The values are the kit's: the Id, Volume, Speed, Group, Space, RollMin/RollMax, Self2D, Gap, Jitter, Loop and StopAfter of each row.
- **game.ReplicatedStorage.Shared.MetaConfig** (ModuleScript, 3412 -> 3424 lines; 116082 -> 116600 bytes; djb2 366558251 -> 2384904828) [surgical, 1 edit] — `Meta.Wardrobe.WearMaterial` (the 7 Metal ids) and `WearMaterialDefault = "Cloth"`, next to MannequinCape (:1361).
- **game.ReplicatedStorage.Shared.KitAssets** (ModuleScript, 292 -> 301 lines; 9768 -> 9848 bytes; djb2 4118523330 -> 3841979406) [surgical, 1 edit] — `"RevealStands"` joins SAVED_ASSETS (A3 #5). Only `ValidateRows` reads the list.
- **game.ReplicatedStorage.Shared.WardrobeRules** (ModuleScript, 717 -> 923 lines; 24139 -> 32153 bytes; djb2 1877051182 -> 3239116446) [surgical, 4 edits]
  - New functions: `WearMaterial`, `TryOnSounds`, `WearSounds`, `SparkleFor(row, anyRarity?)` (:347-412) and `_SetWearMaterial` (Studio only).
  - New table: `SparkleKinds`.
  - `ValidateRows` adds `wearFeelProblems` (:108). It checks:
    - each material against Sounds.Material;
    - RareFrom and Sparkle.From against Meta.Rarities;
    - each Count against CountRange;
    - Pad > 1 and LowEndShare in (0, 1];
    - the names;
    - JointName: empty, or a name already used by Anim.Joints, CapeJoint, HatSpin or the CapeRow prefix;
    - Hat, Cape (RowCount − 1) × gap + duration, and Outfit max(Order) × gap + duration, each against MaxSeconds.
  - Never errors on a nil or unknown row.
- **game.ReplicatedStorage.Shared.Wear** (ModuleScript, 719 -> 747 lines; 24890 -> 25870 bytes; djb2 194694614 -> 1486922534) [surgical, 2 edits] — `slice10Problems` checks Theme.Cutscene.Effects.Stands: its names, Turn.Duration > 0, and MannequinGear a boolean. The header line is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer** (ModuleScript, 2232 -> 2469 lines; 75530 -> 84039 bytes; djb2 602696350 -> 1921171574) [surgical, 11 edits; or AnimationPlayer.whole.json]
  - `TryOn(model, slot)` (:2294), `DebugTryOn(model)` (:2386) and `applyTryOn` (:1445), which runs before applyWear inside `if KIT_ON`.
  - **Head and Outfit:** each WeldConstraint from a rig part to the piece becomes a Motor6D `TryOnJoint`. C0 is identity and C1 is `part1:ToObjectSpace(part0)`, so the identity Transform is exactly the weld pose. The motor is parented before the weld is destroyed.
  - **Cape:** a per-row `wear.Fold` added inside applyCapeRows' Angles, with the same sign as the hem.
  - **HatSpin** is composed with the lift (`CFrame.new(0, TryOnLift, 0) * fromAxisAngle`).
  - **First pose and end:** the first pose is written synchronously. At the end every motor and fold is written once at rest. The motors stay.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeStage** (ModuleScript, 1391 -> 1522 lines; 41215 -> 45989 bytes; djb2 2138928853 -> 2358312132) [surgical, 8 edits; or WardrobeStage.whole.json]
  - `TryOn(slot) -> boolean` (revision 2): AnimationPlayer.TryOn on the worn piece, except for an empty slot, under reduced motion, or for an outfit under the match look.
  - `Apply(slot, id?, motion?)` calls TryOn after wearing when `motion`.
  - `Sparkle(slot, rarity?) -> boolean` (:1356):
    - **Room kind:** today's code.
    - **Wear kind:** the `WearSparkle` emitter cloned into an anchored `WearSparkleBox` holder. The holder is the worn box × Pad, under the stage, in s.Temp, and destroyed after SparkleSeconds.
    - **Budget:** the live bursts' counts plus the new one ≤ RoomParticles, else refused.
    - **Break `SparkleAnyRarity`** forces the Wear kind.
  - `Debug()` gains `sparkles` and `tryOn`.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.Wardrobe** (ModuleScript, 2068 -> 2110 lines; 59533 -> 61476 bytes; djb2 2358489954 -> 1367710974) [surgical, 9 edits; or Wardrobe.whole.json]
  - `onCard` calls `Apply(slot, row.Id)` at rest, then `Sparkle(slot, row.Rarity)`, then `WardrobeStage.TryOn(slot)` (revision 2), and plays `TryOnSounds(row)`. Break `GenericTryOnSound` plays 2a's Sounds.TryOn instead.
  - Revision 2: the room bed (Sounds.Room, a Loop row) plays as an AudioMix long through `startRoomBed()` and `stopRoomBed()` (fade, then destroy) instead of Sfx.Play and Sfx.FadeOut.
  - `wearOne` and `wearAll` call `WearSounds(COS.Rows[id])` (:433, :482).
  - `Debug().flatCards` is added for the FlatOff/FlatDefault readings.
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.ChestCutscene** (ModuleScript, 1674 -> 1991 lines; 51070 -> 63651 bytes; djb2 1586398650 -> 3059311740) [surgical, 15 edits; or ChestCutscene.whole.json]
  - **Kit detection:** `kitTemplateOf` returns nil at `not KitAssets.Enabled()`, and otherwise requires Shared.Wear on first use (revision 2: no module-level require, so live clients do not load it). It returns the kit template only when the rising item is `Wear.Template(row.Id)`. `faceFor` gives a kit cape KitCape (180).
  - **Build at LidOpen:** `buildStand` (:600), unparented, in s.Temp.
    - It is scaled by `item:GetScale() / kit:GetScale()` and placed with Wear.Attach inverted:
      - Head: `Handle * scaled(AttachOffset)⁻¹`;
      - Cape: `Handle * scaled(C1) * scaled(C0)⁻¹`;
      - Outfit: the class mannequin's Torso on the Handle.
    - The mannequin is `RigPreview.Clone(Look, ClassId)`, with its base Anchor at `torso * (0, -Torso.Center.Y * PxStuds, 0)` (A3 #3).
  - **Place at RarityPop:** `placeStand` (:1056), which also runs during a skip.
    - Rest is `itemRest * Rel`.
    - Rise is `top(Rest) - Mouth.Y`.
    - Slide is `Anchor_Chest.Z - Rest.Z` (A3 #2).
    - Both are 0 under Still.
  - **Each frame:** `updateStand` (:1338). In updateItem, on a stand row the sway eases out with Settle, and both turn once together from End about the vertical through Rest.
  - **Preload** adds RevealStands, with KitAssets on only.
  - **Debug and Studio tools:** `Debug().Stand` (`standDebug` :1796), a stand line in `_Snapshot` once parented, and `_SetStands(on?)` (:1983, Studio only).
- **game.StarterPlayer.StarterPlayerScripts.Controllers.AudioCharacters** (ModuleScript, 471 -> 520 lines; 13223 -> 15248 bytes; djb2 1867755404 -> 280110240) [surgical, 12 edits; or AudioCharacters.whole.json]
  - New fields and functions: `Tracked.Sprinting`, `KitCape(model)` (:222) and `FlapDue(was, now, kitCape, quiet)` (:229).
  - In stepOne, after the MinSpeed return: `sprinting = Grounded and Stance Sprint and speed ≥ FlapMinSpeed`. On its rising edge, if FlapDue, it plays `CHAR.FlapRow` (:335).
  - Every early return sets `Sprinting = false`.
  - New requires: KitAssets and Theme. Neither creates a cycle.
- **game.ReplicatedStorage.Shared.AudioAlternates** (ModuleScript, 606 -> 734 lines; 16709 -> 20405 bytes; djb2 1425941363 -> 1608661554) [surgical, 3 edits]
  - The 12 notes `{ Short, Seconds, Alts }`, from the kit's audioAlternates block.
  - A "Wardrobe" section listing only the keys `Config.Audio.Rows` holds, so the sound board and MeasureStart never name a row AudioMix lacks.
  - It now requires Config (Studio-only module).
- **game.ServerStorage.VoxelTest.MetaHarness** (ModuleScript, 4236 -> 4250 lines; 135267 -> 135788 bytes; djb2 3180326428 -> 448044665) [surgical, 2 edits] — it loads FeelHarness after WearHarness, with the same pcall-and-warn pattern (:4229). The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.WardrobeProbe** (ModuleScript, 2421 -> 3047 lines; 81972 -> 103071 bytes; djb2 541958523 -> 3246902850) [surgical, 8 edits; or WardrobeProbe.whole.json]
  - New readings: `C153Played` (:2482), `C153Sparkle` (:2607), `C153Motion` (:2788), `FlatOff` and `FlatDefault` (:2955).
  - `motionDone()` (:241) is called in C133TryOn, C133KitOnly and C133Parity before they read the clone. It is bounded by MaxSeconds + 0.1.
  - Revision 2: `run()` resets the C153 overrides when a C153 reading stops part way. The C153 header comment carries the TryOn/Wear note (review #6).
  - The header is updated.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.CutsceneProbe** (ModuleScript, 2531 -> 2758 lines; 83143 -> 90499 bytes; djb2 29578712 -> 3163070399) [surgical, 3 edits] — the `C153Stands` reading (`runC153Stands` :2415), its dispatch line (revision 2: under pcall, resetting its overrides on an error) and the header.
- **game.StarterPlayer.StarterPlayerScripts.Controllers.AudioProbe** (ModuleScript, 1668 -> 1933 lines; 54186 -> 63794 bytes; djb2 1420211510 -> 535400182) [surgical, 4 edits]
  - New readings: `C153RowsStart` and `C153Rows` (`runFeelRows` :1275), `C153FlapArm`, and `C153Flap` (`runC153Flap` :1400).
  - Revision 2: C153RowsStart reports done with a why on an error, and C153Flap resets its overrides on an error.
  - New requires: KitAssets and Theme. The header is updated.
- **Why surgical lists, not rewrites, for the big files** (the E3 and flat-cards precedent):
  - a whole-Source execute_luau write of 50-135 KB would take 10-30 chunks;
  - every list is replay-proven byte for byte;
  - each edit is anchored on a unique string, and the read-back hash is the gate.
  - For the six files with 8 or more edits, the `.whole.json` alternate is one multi_edit that replaces the full Source, with the same read-back hash.

## Gating and live safety (decision 14)

| Script | Live (KitArt and room off) | Studio |
|---|---|---|
| Theme | new data rows only; KitCape is read only for a kit item; switch lines unchanged (E2 counts: 1/1/1, the Release 2 line 0) | rows read by the room, the cutscene and the animator |
| Config | FEEL rows `if theme.KitArt.Enabled`, room rows `if theme.Wardrobe.Enabled`: absent, so nothing preloads or plays them. FlapRow and FlapMinSpeed are inert data | 12 rows; C104 loads them |
| MetaConfig, KitAssets, Wear, WardrobeRules | data, the SAVED_ASSETS list (ValidateRows only), a Validate row check that passes with the rows present, new functions only the room calls | room and harness |
| AnimationPlayer | `KIT_ON` false: applyTryOn is never called, TryOn returns false, and applyCapeRows and applySpin are not reached. `TRY_ON` reads a Theme row that exists live | try-on motions on the room's clone only |
| WardrobeStage, Wardrobe, WardrobeProbe, CutsceneProbe, AudioProbe, AudioAlternates | never required (room: `if Theme.Wardrobe.Enabled`; probes: `Config.IsStudio`; AudioAlternates: the board and the probe, Studio only) | as designed |
| ChestCutscene | `Wear.Template` is nil, so kitTemplateOf is nil: `ItemFace` = today's `rad(FaceDegrees[slot] or Default)`, no stand, Preload skips RevealStands, `Debug().Stand` is nil, and updateStand returns at once. The item's pose is the same expression as before | stands and the kit-cape face |
| AudioCharacters | FlapDue's first term is `KitAssets.Enabled()`, so it is always false. The added per-step work is a comparison and a field write; `KitCape(model)` (one FindFirstChild) runs only on a sprint's rising edge, and plays nothing | the flap |
| FeelHarness, MetaHarness | ServerStorage.VoxelTest only, loaded under `Config.IsStudio` | C153 |

The switch-off readings stay on the release preflight's boot list, as the architecture says: no FEEL or room rows, FlapDue false, and no stand built.

## How to apply (after review; publish-safe at every step)

Use one multi_edit per script, `datamodel_type: "Edit"`, with `edits/<Name>.json` (or `<Name>.whole.json`) in this order. After each one, read back bytes, djb2 and lines and the last line, and stop if they differ.

| Step | Script | Read-back bytes / djb2 / lines | Must precede |
|---|---|---|---|
| 1 | Theme | 78933 / 2271486791 / 2146 | AnimationPlayer (reads `Wardrobe.WearFeel.Motion` at load, live too), ChestCutscene (`Effects.Stands`), WardrobeRules, Wear |
| 2 | Config | 83247 / 2672721054 / 2611 | AudioCharacters (compares `CHAR.FlapMinSpeed` every step, live too), AudioAlternates |
| 3 | MetaConfig | 116600 / 2384904828 / 3424 | WardrobeRules |
| 4 | KitAssets | 9848 / 3841979406 / 301 | (order-free) |
| 5 | WardrobeRules | 32153 / 3239116446 / 923 | WardrobeStage, Wardrobe, the probes, FeelHarness |
| 6 | Wear | 25870 / 1486922534 / 747 | ChestCutscene, FeelHarness |
| 7 | AnimationPlayer | 84039 / 1921171574 / 2469 | WardrobeStage, WardrobeProbe |
| 8 | WardrobeStage | 45989 / 2358312132 / 1522 | Wardrobe (hard since revision 2: onCard calls `WardrobeStage.TryOn`) |
| 9 | Wardrobe | 61476 / 1367710974 / 2110 | WardrobeProbe |
| 10 | ChestCutscene | 63651 / 3059311740 / 1991 | CutsceneProbe |
| 11 | AudioCharacters | 15248 / 280110240 / 520 | AudioProbe |
| 12 | AudioAlternates | 20405 / 1608661554 / 734 | |
| 13 | FeelHarness (create, ModuleScript) | 17185 / 3145856503 / 507 | MetaHarness |
| 14 | MetaHarness | 135788 / 448044665 / 4250 | |
| 15 | WardrobeProbe | 103071 / 3246902850 / 3047 | |
| 16 | CutsceneProbe | 90499 / 3163070399 / 2758 | |
| 17 | AudioProbe | 63794 / 535400182 / 1933 | |

- **The two live-path hazards are the ordering edges in rows 1 and 2.**
  - AnimationPlayer before Theme would index nil at load on a live client.
  - AudioCharacters before Config would compare a number with nil on every step.
  - In this order, every prefix publishes no live change. Every other module the later steps touch is room-only, Studio-only, or reads its new rows only inside a function a gated path calls.
- **Apply all 17 in one sitting before any play.** Between steps a Studio-only reader could meet an older neighbour (for example WardrobeProbe calling `DebugTryOn`); live never does.
- **Before step 1:** re-list `studio_id`, re-prove the 16 starting hashes against `summary.json` "before" (Team Create; memory team-create-drop-loses-edits), and check that `ServerStorage.VoxelTest.FeelHarness` is absent.
- **Then:**
  - get_console_output;
  - Script Analysis (strict) on all 17;
  - re-mirror and mirror-gate: expect PASS, 147 scripts, C1 and C3 clean, S2 quiet.

## C153 check plan (F1 session; every mark's control runs first and must fail)

Precondition: Ask F1's foreground check (no game, RenderStepped > 0, Edit, DevPlayLock nil); AgentHelpers installed.

1. **Server `t153Begin`.**
   - It refuses, changing nothing, unless it is in the hub, the character is alive, no session is open, and a chest Head row other than Head_Beanie is unowned (G1).
   - Expect `ok = true`, `locked = <id>` (the architecture expects Head_FlameHalo today), `granted = { Head_Beanie }`, and `wear = { Cape = Cape_Starfall, Head = "" }`.
2. **Client `AudioProbe.Run:Invoke("C153FlapArm")`.** This is new: it marks the AudioMix log before the sprints.
3. **Walkthrough step 4** (real W and LeftControl input), then **Client `C153Flap`**, sent as clientEvidence.
   - Control first: `AudioMix._Break("FlapEverySprint", true)` makes the no-cape fixture true; it is reset.
   - Pure fixtures: rising edge true; held, no cape, a voxel (keyless) cape, quiet, and `KitAssets._SetEnabled(false)` all false.
   - KitCape: a kit Model true; a keyless Model and a Part false.
   - Live: exactly 2 CapeFlap entries since the arm, from the local character, What "2D" (own, Self2D); the second sprint start inside the Gap shows as `gapped`.
4. **Walkthrough steps 5-7** (open the room, Beanie, Wear, Phoenix by real clicks).
5. **Client `WardrobeProbe` readings, each sent as clientEvidence:**
   - **`C153Played`.** Control first: `Wardrobe._Break("GenericTryOnSound", true)` on the Beanie gives TryOn +1 and WearCloth 0. Then:
     - Beanie: WearCloth +1, nothing else;
     - the locked row: its material +1, and WearRare +1 iff its rank ≥ Epic (from MetaConfig's rows, not from WardrobeRules);
     - Phoenix: WearCloth +1 and WearRare +1;
     - Title_Rookie: TryOn +1 only;
     - Main on the Beanie: Equip, Wear and WearCloth +1, and Cos_Head = Head_Beanie within 1.5 s.
     - Note (review #6): Played's control, Title_Rookie and Main count the carried TryOn and Wear rows. If Aiden's F3 review drops either row, adjust Played's wants in that same step.
   - **`C153Sparkle`** (room on the Head chip, stage-level). Control first: `WardrobeStage._SetBreak("SparkleAnyRarity", true)` gives the Beanie a Wear box. Then:
     - Beanie: one Room burst of 12 (6 low-end) and no WearSparkleBox;
     - Phoenix: Wear, 12 (6), every keypoint FFB02E, box ≥ the cape's bounding box × 1.15 − 0.01;
     - PrismHalo: Wear, 14 (7), the Mythic gradient's keypoints;
     - a frame of Beanie bursts until refused: total ≤ 24, and total + the next > 24;
     - `UIKit._SetReduced(true)`: no burst.
     - Each step waits out SparkleSeconds + 0.15 first.
   - **`C153Motion`** (Head chip, stage-level `Apply(slot, id, true)` and `DebugTryOn`). Control first: `UIKit._SetReduced(true)` gives no new try-on and no lift. Then:
     - **Beanie:** the same frame is active with count + 1 and every lift 0.15 ± 0.005. It ends inactive with lifts 0 and `Worn.Head.Handle` = AttachOffset ± 0.001.
     - **Starfall:** the first frame has every fold 36 ± 0.5. In every sample, folds do not decrease from Row1 to Row5 and stay within 3° of the formula at the pose's own elapsed. It ends inactive with all folds 0.
     - **Gambeson (match look off):** the first frame has every lift 0.2. One sample in (0.08, 0.15) has torso < arm and legs at 0.2. It ends inactive with lifts 0 and `Worn.Outfit.Handle` = identity ± 0.001.
     - **Match look on (Knight):** no new try-on.
6. **Client `AudioProbe.Run:Invoke("C153RowsStart")`**, then poll `C153Rows` until `done` (about 40 s at most: load, then MeasureStart's measure per row; the display must be awake), sent as clientEvidence.
   - Control: the `ControlBadId` fixture (BAD_ID) loads in the same parented batch and must read not loaded.
   - For each of the 4 FEEL rows, and each carried row Config files:
     - the Group and Space;
     - IsLoaded and TimeLength > 0;
     - heard `min(TimeLength / Speed, StopAfter)` within 0.5-1.6 × W0's length (RoomTone exempt);
     - onset ≤ 0.08 s and peak × Volume ≥ 10.
7. **Close the room (walkthrough step 9), then Client `CutsceneProbe.Run:Invoke("C153Stands")`**, sent as clientEvidence.
   - Control first: `ChestCutscene._SetStands(false)` gives no stand at 4.3; it is reset.
   - **Head_Crown:**
     - 3.0: built, not parented;
     - 3.81: parented, top ≤ mouth + 0.05;
     - 4.3: anchorError ≤ 0.01, yaw 0 ± 1, bottom below the mouth;
     - 5.5: yaw and itemYaw 180 ± 3, anchorError ≤ 0.01;
     - 7.2 and 7.7: yaw 0 ± 1 and equal.
   - **Cape_Starfall:** hanger, anchorError ≤ 0.01, backDot > 0.
   - **Gambeson:** mannequin, anchorError ≤ 0.01, gearAdded > 0, band = Knight `Look.Torso`.
   - **Title_Rookie:** no stand, and it sways (4.3 against 5.5 ≥ 1°).
   - **`KitAssets._SetEnabled(false)` with the Crown:** no stand (reset).
   - **`UIKit._SetReduced(true)`:** at 3.81 Rise and Slide are 0 and the yaw is 0; at 5.5 the yaw is 0 (reset).
8. **Server `check { id = "C153" }`.**
   - Choice runs here. Its controls come first:
     - `WardrobeRules._SetWearMaterial({})` makes Head_Crown give `{ WearCloth, WearRare }` (reset nil);
     - a deep-copied Theme.Wardrobe with Cape.RowGapSeconds 0.2 gives ≥ 1 ValidateRows problem.
   - Then the fixture table (TryOn 7, Wear 2, SparkleFor 4) and `ValidateRows()` = `Wear.Validate()` = 0.
   - Played also needs server Cos_Head = Head_Beanie, and the probe's `locked` must equal t153Begin's.
   - Expect pass true, `FeelMarks` = 7, `controls=7/7 failed as expected`.
9. **Server `t153End`.** Expect `ok = true` and `restored = true` (Owned and Equipped equal t153Begin's copy).
10. **Re-runs:**
    - C133 13/13: TryOn, KitOnly and Parity now wait for the motion.
    - C152 10/10.
    - C104: it loads the 12 new rows.
    - C50 and C51: A3 #1 (expected unchanged, see above).
    - C130 8/8 and C125 9/9.
11. **Test 7 scene 1 A/B** (playtester-s10-e3 #2, the coordinator's addition): Client `WardrobeProbe.Run:Invoke("FlatOff")` (returns `flatCards = false`), the measure, then `FlatDefault` (returns `flatCards` = the Theme row, true). These use the room's own module through the probe's deps.
12. **Stop play.** In Edit: no WardrobeClone, CutsceneStand, WearSparkleBox or AgentHelpers left.

## Spec decisions I made (flag any to the reviewer)

1. **`rig.TryOn` is kept with `Active = false`** after a motion ends, instead of being cleared. `DebugTryOn` then reports the last try-on.
   - `DebugTryOn` adds `limbs`, `count` and `total`.
   - Its `elapsed` is the elapsed of the pose last written, not the call time. That makes the formula check exact: at 288°/s, one frame of skew would be 4.6°, past the ±3° tolerance.
2. **`SparkleFor(row, anyRarity?)`** carries the `SparkleAnyRarity` break, and `WardrobeRules.SparkleKinds` names the two kinds.
   - Which rarities sparkle in their gradient is a Theme row, `WearFeel.Sparkle.Gradient = { Mythic = true }`, not a literal.
   - `Sparkle` returns a boolean, so the budget mark can see a refusal.
3. **The sparkle budget is the sum of the live bursts' real counts**, as the spec says. On a low-end client a Room burst is 6, so up to 4 fit where 2 did before.
4. **AudioAlternates' Wardrobe section lists only the keys Config holds**, so dropping a carried row (decision 12) never leaves the board or MeasureStart a key without a row.
5. **C153 Rows is split into `C153RowsStart` / `C153Rows`** (the C104Start/C104Client pattern), because loading and measuring 12 rows takes longer than one Client chunk should. `C153FlapArm` is new, so "since t153Begin" is a log mark the client can hold.
6. **`AudioCharacters.KitCape(model)` is public** for the voxel-cape fixture.
7. **`t153Begin` also sets `Equipped.Head = ""`** through metaGrant's wear, so Played's Wear of the Beanie changes something. Its locked row skips Head_Beanie, because t153Begin grants it.
8. **The stand Models are renamed `Stands.Name` ("CutsceneStand")** for all three kinds; `Debug().Stand.kind` carries the slot.
9. **The mannequin's gear is not preloaded** (R5's lever, probe-only in Release 2).

## REMOTES:
- None (no remote, handler or fire added or changed; the harness path is the existing HarnessCall)

## INTERFACE CONTRACT:
- Attributes: `FeelMarks` (number) on ServerStorage.VoxelTest, set by FeelHarness and read by the walkthrough. No new game attribute.
  - The probes read the existing `Cos_Head`, the `Stance` attribute, KitKey, `TeamColor` and `GearAdded`.
- Config keys:
  - Theme.Wardrobe.WearFeel:
    - `Sounds = { Material = { Cloth = "WearCloth", Metal = "WearMetal" }, Rare = "WearRare", RareFrom = "Epic", KitSlots = { Head, Cape, Outfit } }`;
    - `Sparkle = { Template = "WearSparkle", HolderName = "WearSparkleBox", From = "Epic", Counts = { Epic = 10, Legendary = 12, Mythic = 14 }, CountRange = { 8, 14 }, LowEndShare = 0.5, Pad = 1.15, Gradient = { Mythic = true } }`;
    - `Motion = { JointName = "TryOnJoint", MaxSeconds = 0.5, Hat = { LiftStuds = 0.15, Motion = (0.18, Back, Out) }, Cape = { FoldDegrees = 36, RowGapSeconds = 0.06, Motion = (0.25, Quad, Out) }, Outfit = { LiftStuds = 0.2, GapSeconds = 0.075, Order = { Torso 0, arms 1, legs 2 }, Motion = (0.3, Quad, Out) } }`.
  - Theme.Cutscene.Effects:
    - `Stands = { Folder = "RevealStands", Models = { Head = "HeadStand", Cape = "CapeHanger" }, MannequinBase = "MannequinBase", AnchorName = "Anchor", Name = "CutsceneStand", MannequinGear = true, Turn = (2.4, Sine, InOut) }`;
    - `Item.FaceDegrees.KitCape = 180`.
  - Config.Audio.Character: `FlapRow = "CapeFlap"`, `FlapMinSpeed = 8`.
  - Config.Audio.Rows: the 12 rows (gated), with the kit's values.
  - Meta.Wardrobe: `WearMaterial` (7 Metal rows), `WearMaterialDefault = "Cloth"`.
- Authority: all display, on the client. The server owns ownership, Equipped (Locker_Equip, unchanged) and the roll. A try-on still sends 0 Locker_Equip.

## INSTANCES CREATED:
- None (A3 built Assets.RevealStands and Assets.Fx.WearSparkle; this step only reads them)
- At run time in Studio, the code creates:
  - TryOnJoint motors on the room's clone;
  - WearSparkleBox holders under the stage, destroyed after 2 s;
  - the CutsceneStand under the Vault stage, destroyed by Stop.

## ASSETS USED:
- **Config picks** (Config.luau:2312-2427):
  - rbxassetid://9113822732 WearCloth
  - rbxassetid://9125616884 WearMetal
  - rbxassetid://9114301515 WearRare
  - rbxassetid://9113819689 CapeFlap
  - rbxassetid://9113656909 WardrobeOpen
  - rbxassetid://9120890881 WardrobeClose
  - rbxassetid://9113821869 TryOn
  - rbxassetid://9126073064 Wear
  - rbxassetid://9113823745 TakeOff
  - rbxassetid://9120917609 TurnTick
  - rbxassetid://9119703221 Swish
  - rbxassetid://9112780212 RoomTone
- **AudioAlternates:** the 24 alternates in ui/audio-kit-wear.json.
- **Verification:** all 36 are ProSoundEffects Creator Store uploads, verified by A2 and already in content/assets.json "verified". No new entry is needed.
  - The gate preview's C3 is clean, and the C3 control flags removed ids, so the gate does see them.
  - C1 scans `*productId|*assetId* = <digits>` fields, which these string Ids are not. A planted `rbxassetid://0` is caught by C3 instead (gate-control-c1.txt).

SCHEMA MODULE: N/A (no saved-data change; schema-guard reads version 3, hash ac396a5502ad4479, unchanged)

## FIXES APPLIED: (folded in; prepared, not applied)
- **A3 #1** [HIGH] ChestCutscene `faceFor` and Theme `FaceDegrees.KitCape = 180`: a kit cape faces 180, while a voxel cape (live) keeps Cape 0.
  - VERIFIED (offline): replay; C153 Stands' cape mark (backDot > 0) proves it in play.
- **A3 #2** [MEDIUM] ChestCutscene `placeStand` and `updateStand`: Slide = Anchor_Chest.Z − Rest.Z (the FxBase marker's Z) and Rise, both eased by Item.Settle, and 0 under Still.
  - VERIFIED (offline): replay; the F1 stills check it.
- **A3 #3** [LOW] `buildMannequin`: the base at `torso * (0, −Rig.Parts.Torso.Center.Y × PxStuds, 0)`, which is 3.375, not RootCenterY.
  - VERIFIED (offline): replay.
- **A3 #5** [LOW] KitAssets SAVED_ASSETS gains "RevealStands".
  - VERIFIED (offline): replay.
- **A2 #1** [MEDIUM] AudioProbe `runFeelRows`: the Sounds are parented under SoundService, the check judges IsLoaded and TimeLength > 0, and the BAD_ID control must read not loaded.
  - VERIFIED (offline): replay.
- **Coordinator** (playtester-s10-e3 #2): WardrobeProbe `FlatOff` and `FlatDefault` through `deps.Wardrobe._SetFlatCards`, in RoomOff/RoomOn's shape, returning `flatCards`.
  - VERIFIED (offline): replay.
- **A3 #4** (run ui/34 after ui/07) is a chunk-header note for the Game Master, as asked. A missing WearSparkle template warns once, and Sparkle returns false.
- **Review #1 [MEDIUM]** (revision 2): `WardrobeStage.TryOn(slot)`; onCard runs Apply at rest, then Sparkle, then TryOn. VERIFIED (offline): replay; rev2 diffs.
- **Review #2 [MEDIUM]** (revision 2): RoomTone plays as an AudioMix long (`startRoomBed`, `stopRoomBed`), reached from every close through `finish()`. VERIFIED (offline): replay.
- **Review #3 [LOW]** (revision 2): ChestCutscene requires Shared.Wear lazily, only with KitAssets on. VERIFIED (offline): replay; no module-level Wear left.
- **Review #4 [LOW]** (revision 2): C153RowsStart reports done with a why on an error. VERIFIED (offline): replay.
- **Review #5 [LOW]** (revision 2): C153Stands, C153Flap and WardrobeProbe's C153 readings reset their overrides on any stop. VERIFIED (offline): replay.
- **Review #6** (note, revision 2): the WardrobeProbe C153 comment and this report carry the TryOn/Wear note.

## VERIFICATION:
- [ ] Every script read back after writing; line counts match; --!strict on line 1
  Nothing was written to Studio (prepare-only). Instead:
  - the 17 lists and the 6 whole-Source alternates replay to new/ byte for byte (`calc/replay.mjs`, Node; re-run at revision 2);
  - every file has `--!strict` on line 1, LF only, and `return <Module>` as its last line.
- [x] Remote cross-reference: no remote touched (R1 n/a); remote-audit 0 findings
- [x] Purchase-finished handlers are UI-only (R2); no purchase code touched; ProcessReceipt assignments in place: 1 (ReceiptService, unchanged)
- [x] Every handler: none added or changed (E5, R3 n/a)
- [x] No DataStore code touched (E4 n/a); SCHEMA_VERSION = 3, unchanged in the schema-guard preview
- [x] No magic numbers outside config:
  - every tunable is a Theme, Config or MetaConfig row;
  - the probes' tolerances are test values in their C153 tables, as C152's are;
  - no loadstring (E3), no permission flag (E2), no `wait(`/`spawn(`/`delay(`, no TODO, no `_G`.
- [x] Instances proved: none created. Studio read-only:
  - 146 of 146 Sources equal the manifest (digest 3715567137 on both sides, 04:01:45Z);
  - the 16 targets equal orig/;
  - FeelHarness is absent;
  - A3's RevealStands (8/9/3 parts, Anchor PrimaryParts) and Fx.WearSparkle (Spark, Box) were read.
- [ ] get_console_output: not run (nothing was written to Studio)
  - StyLua 2.5.2 `--check` is clean on all 17 with the game's stylua.toml.
  - Selene 0.29.0 gives 0 findings, and its planted control gives 1 error and 2 warnings.
  - mirror-gate on gate/new: PASS, totals clean, 147 files.
- [ ] Strict type check: not run (no luau-analyze on this machine). Types were read by hand, and two refinements were rewritten into the codebase's proven forms:
  - an if-expression IsA in AnimationPlayer.TryOn;
  - an array of pairs in FeelHarness.keptFaults.
  - Script Analysis must be read after apply.

## ISSUES:

#1 [LOW]: Strict mode is unproven until Script Analysis after apply
- **Location:** all 17 new Sources.
- **Expected:** 0 strict errors.
- **Actual:** there is no Luau analyzer here. Read by hand: the narrowing patterns follow code that already passes in these files, and `any` is used for the cross-module rows.
- **Impact:** a strict warning, not a runtime fault (non-strict code still runs).
- **Fix:** luau-scripter, after apply. Read Script Analysis on the 17 and fix anything it names in the same sitting, before any play.

#2 [LOW]: C153 Rows' onset and loudness need the display awake
- **Location:** AudioProbe `runFeelRows` (uses measureOne's RenderStepped).
- **Expected:** a reading in any state.
- **Actual:** with the display asleep, RenderStepped is 0, so the onset is nil and the mark fails (memory studio-render-needs-display-on).
- **Impact:** a false fail, never a false pass.
- **Fix:** Game Master: run C153Rows only after F1's RenderStepped > 0 check, as MeasureStart already is.

#3 [LOW]: The C133 readings slow down by up to 0.2 s per card tap
- **Location:** WardrobeProbe C133TryOn, C133KitOnly (about 38 taps) and C133Parity (`motionDone`).
- **Expected:** reads after the motion.
- **Actual:** bounded by MaxSeconds + 0.1 after the existing 0.4 s TRY_WAIT. C133KitOnly may take up to about 4 s longer.
- **Impact:** walkthrough time only.
- **Fix:** none needed.

#4 [LOW]: The class mannequin's head can reach the top of Cam_End's free band (A3 #6)
- **Location:** ChestCutscene buildStand, Outfit row (probe-only in Release 2).
- **Expected:** the reveal's text band clear.
- **Actual:** not changed here; the spec fits the outfit, not the rig.
- **Impact:** none in Release 2 (no chest rolls an outfit).
- **Fix:** architect, when outfits join a pool (A3's suggestion).

#5 [LOW]: Studio was in another session's play test for part of this run
- **Location:** studio 0b1ae3b9.
- **Expected:** a quiet Edit place.
- **Actual:** the work was done against the mirror. Studio was proved equal to it once Edit returned (04:01Z).
- **Impact:** none if nothing changes before apply.
- **Fix:** Game Master: re-prove the 16 starting hashes against `edits/summary.json` immediately before step 1.

## WAITING ON AIDEN:
- None new. The F1 session, the F2 save and the F3 feel review are already filed by the architecture. Nothing here uploads, spends, prices or publishes.

TOTAL: 17 scripts prepared (16 modified, 1 created), 31993 lines after the change (revision 2); none applied
READY FOR REVIEW
