=== EXPERIENCE REPORT ===
Run: voxelwars polish round, Slice 7, gear REVISION 2 Build Order step 2: the Knight card clip files (experience-designer, Mode build, repo only)
Studio: d00f28cd-e798-4731-8693-3571b0af2a91 (place "VoxelWars", placeId 102398406188704). I listed Studio at the start and at the end, and the id did not change. My Studio calls were read-only: `list_roblox_studios` twice and `script_grep` twice. No writes, no play session, no lock, no capture, no window focus.
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-gear-cardclip.md. My harness forbids writing report files, so this message is the report for the Game Master to file there.
Architecture: T-Interactive/games/voxelwars/architecture-gear.md (REVISION 2: section 3 "Card clip", Config row CardClips, Build Order step 2)
Mode: build

SUMMARY:
- **Files written.** `Class_Knight_Card` now exists as files: `art/anim/card-clips.json` (one clip) and `art/anim/AnimationDataCard.luau`.
  - The clip was made by `author_clips.py`, `export_clips.py` and `clips_to_luau.mjs --module AnimationDataCard`, then formatted with StyLua.
  - The five left-arm values are exactly the ones `make_gear` / `make_atlas` baked in memory for the approved Gate G strip (the same as R2's): frame 0 and 38 (0.22, 0.42, -0.88); 7 (0.20, 0.50, -0.84); 13 (0.18, 0.55, -0.82); 31 (0.20, 0.48, -0.85).
- **The other five joints are unchanged.** In AnimationDataCard, every track except the Left Shoulder is text-identical to `Class_Knight` in AnimationData.
- **Frozen files are byte-identical** to git HEAD (sha1 before and after).
- **`make_gear.py` now reads card-clips.json** and stops if the CardClips clip is missing. Its full rerun left `world/42` and both gear sheets byte-identical.
- **The strip from the file is not pixel-identical** to the approved strip.
  - Frame 0 is within 7/255 on 1,716 edge pixels.
  - The other frames move edges by under a pixel, from the export's standard key thinning (#1).
  - Re-rendering from the in-memory bake reproduced the approved strip exactly, so the renderer itself is deterministic.

FILES WRITTEN (path, bytes, sha1). All paths are under T-Interactive/games/voxelwars/.
- art/anim/card-clips.json 7036 ba35a1cd9c519b3ef36afc6a5b150881f1bad903
  - New file. Format vw-anim-1 with keys format, fps, source and clips. The clips table holds Class_Knight_Card only.
  - Deterministic: no timestamp, and a second export gave the same sha1.
- art/anim/AnimationDataCard.luau 10872 181e10778626b62d53b446341c58832e9f094362
  - New file. It starts with `--!strict` and holds exactly one clip.
  - Version "eefe9b726c43" is the first 12 hex digits of the sha256 of card-clips.json.
  - The StyLua check is clean, and Selene reports 0 errors and 0 parse errors.
- art/gear/knight-card-strip-file.png 872932 8511f9402f3754a58ac75bc81e21f2bd1701849c (pixel sha1 47ad1211ff216c2fa85703a787b8d8817b255584). New file.
- tools/anim/author_clips.py 53169 0fd7a7e86e9d059ff2adee5cc4727a0aa73325e6
  - Adds VW_ANIM_CARD=1, with `CARD_CLIPS`, `class_tables`, `card_table` and `card_main`. This mode builds the rig in memory, bakes the card clip plus a rebake of Class_Knight, and never saves a .blend (it refuses to run if a .blend is open).
  - All code is added after `def main()`, so `make_gear` / `make_atlas`'s `author_namespace` reads exactly the same source as before.
- tools/anim/export_clips.py 14254 95ff2206b5641860d6af647671bd14bbf46f8e23
  - VW_ANIM_CARD=1 runs `export_card()` and writes only card-clips.json. `export()` is untouched and never runs in this mode.
  - The card clip goes through export()'s own sampling, axes and thinning (reduce_strict at 0.6° / 0.012 stud). The export also writes a proof line, `CARD EXPORT {...}`.
- tools/anim/clips_to_luau.mjs 3801 100eff3b689e6e01c068714a280db504118c9753
  - Adds `--module <Name>`. Only the header comment changes.
  - Without the flag the output is byte-identical to before (sha1 54de55f8 before and after). Through StyLua it still reproduces AnimationData.luau b9d2c830.
- tools/models/make_gear.py 337051 d0aa56cdfdc699b10755c76ccdf17e8098449636
  - `load_card_file` (the stop rule), `track_at`, `file_clip_basis`.
  - `Poser._file_action`: VW_Class_Knight_Card is now keyed every frame from the file, using AnimationPlayer's own interpolation (CFrame:Lerp). The recipe bake is renamed VW_Class_Knight_Card__bake.
  - `Poser.set_action` snapshots the bones when the file clip goes on and restores them when it comes off, so no later clip sees a trace of it.
  - Check 15 gains `fileVsBake` and `animationDataCard`.
  - `card_strip(out=, clip=)` plus `VW_GEAR_STRIP_OUT`.
  - New `VW_GEAR_NEW_SHEETS` guard: by default the run stops (exit 4) before writing anything if a sheet would differ from the sha1 in uploaded-gear.json.
- art/gear/gear-checks.json f5907775352f1ef5fec8dc5569120e60162d8853. Rewritten by the run. Against HEAD only these keys differ: 15_card_clip (new fields), 5_sweep (per-class timings only), log and seconds.

EXPORT PROOF (`CARD EXPORT` line, export_clips.py):
- rebakeEqualsClipsJson: true. Class_Knight rebaked from author_clips' table exports to exactly the tracks clips.json holds.
- untouchedJoints: RootJoint, Neck, Right Shoulder, Right Hip and Left Hip are all identical to clips.json Class_Knight. armDiffers: true.
- Thinning: the worst error, interpolated as AnimationPlayer does, is 0.6018° and 0.0115 stud (tolerance 0.6° + rounding, and 0.012).
- Keys per track: RootJoint 25, Neck 14, Right Shoulder 27, Left Shoulder 18, Right Hip 25, Left Hip 25.
- Stop rule (scratch control run): the real file parses. A file missing the clip stops with "parse: art/anim/card-clips.json misses the CardClips clip(s) ['Class_Knight_Card']". A missing file stops with "...is missing (Build Order step 2...)".

FROZEN CHECK:
- `git diff --stat` on art/blender, art/anim/clips.json, AnimationData.luau/.rbxmx and src-mirror AnimationData shows no changes.
- sha1 before = after = HEAD:

| File | sha1 |
|---|---|
| vw_anim.blend | e4761494b949111a5e587528af12f902300d4178 |
| clips.json | 1c74b864db1e25844b1176daa2e76d21d27426d0 |
| art/anim/AnimationData.luau and the src-mirror copy | b9d2c8308cde0389752f6fbc54d40bf8f13a41ea |
| AnimationData.rbxmx | 8b2c5a90897eda242b6df6df2b31b7ec0582c1bb |

- make_gear check 1: 42 files, 0 changed, 0 added.
- Also unchanged against HEAD: atlas-v5.png 173fcbf8, uploaded-gear.json da24241d, knight-card-strip.png 7812b09b.

STRIP COMPARISON (scratch script driving make_gear's own Poser, Stage and card_strip; S 1.0, 24 samples, EEVEE; frames 0, 6, 12, 18, 24, 30, 36, 42):
- **Approved strip:** file sha1 7812b09b4e24fca839486ad1aadffaa966779d1b, pixel sha1 3ebefb1225c968051d1023bad8c513205dd10567. The task called 7812b09b the pixel sha1; it is the file sha1 (#2).
- **Determinism control:** re-rendering from the bake gives pixel sha1 3ebefb12…, identical to the approved strip, 0 pixels differ.
- **File strip vs approved:** not identical. 76,197 pixels differ in total, 9,276 by more than 8/255 and 826 by more than 32/255, with a mean of 0.19/255. Every difference is on an edge (I looked at the ×8 diff image).

| Frame | Max diff (/255) | Pixels differing |
|---|---|---|
| F0 | 7 | 1,716 |
| F6 | 55 | |
| F12 | 21 | |
| F18 | 64 | |
| F24 | 53 | |
| F30 | 11 | |
| F36 | 54 | |
| F42 | 21 | |

- **Pose, file vs bake:** frame 0 differs by 0.00012 stud (4-decimal rounding). The worst frame is 0.0314 (frame 9, Right Arm), within check 15's 0.05.
- I looked at the file strip in full: the same low shield guard, the same lunge, and the shield face reads on every frame.
- **Check 12 on frame 0 of the file clip:** card 0.924 (needs 0.55), lineup 0.922, front 0.910. PASS, unchanged.
- **Knight UVs:** 0 of 943 Knight faces change card-facing between the file view and the bake view. The Knight layout matches the manifest (113.04 px/stud, 43 charts).

MAKE_GEAR R2 RERUN (`VW_GEAR_NO_RENDER=1`, full sweep at below-normal priority, 2347 s):
- **Inputs:** CardClips {'Knight': 'Class_Knight_Card'}, taken from the R2 Config constant because the mirror's MetaConfig has no CardClips yet.
- **Sheets:** "meshes and sheets unchanged since the manifest: not rewritten".
  - Sheet 1: pixel d39b117df3d32b27d5c8518bbcc6e27293b62259, file ef57546e.
  - Sheet 2: pixel 617ff3032f75a1c1e72543b10150d56a2915ac21, file 5269a4f5.
  - Both are unchanged against HEAD and uploaded-gear.json.
- **world/42_file_gear.luau** was rewritten with ids {1: 84294943038494, 2: 123761534607124}: sha1 530a0a63aa3ac0a58a4bf871c61f13568ba9dbe7, identical to HEAD.
- **Also identical to HEAD:** gear-manifest.json 5e407198, gear.blend 598748f3, gear-2.fbx 5fd1485b, atlas-v5.png 173fcbf8.
- **Check 15:** PASS.
  - rebake 0, other parts 0, left arm 1.202, keys [0, 7, 13, 31, 38].
  - card-clips.json holds exactly the CardClips clips.
  - File vs bake: frame 0 0.000115, max 0.0314.
  - AnimationDataCard: clips [Class_Knight_Card], strict, version eefe9b726c43 matching the sha256, no name clash with AnimationData.
- **Summary is the same as HEAD:** 14 of 16 checks pass; check 5 (sweep) and check 14 (read at 30) fail as before.
  - Every class's sweep result equals HEAD apart from timings. The Knight is still 1724 strict / 60 loose and Tank 1393 / 57, so the file clip changed no sweep number.

BUILT:
- ScreenGuis: none. Elements: 0. FX templates: 0. Templates edited: none (repo only).
- Mobile check: n/a. Console clean: n/a (no Studio session).

PRINCIPLES CHECK:
- 1 World first: PASS. The pose is on the card's own rig, with no panel.
- 2 Show, don't tell: PASS. The low shield guard keeps the shield face on the card (check 12 card 0.924).
- 3 Every action answers back: PASS for this scope. The card clip loops the same guard, gather and lunge; the gear clipping in dances is R2 #1, unchanged.
- 4 One clear goal: PASS. No UI change.
- 5 The fair is alive: PASS. Out of scope.
- 6 Players' words: PASS. No player text; clip names are engine-side only.
- 7 Phone first: RISK, unchanged. Check 14 still fails for Brawler, Scout and Medic (R2 #2).
- 8 Calm, kind and honest: PASS. No gold, glow or scary pose. The free Knight gear stays distinct from the paid look (check 9).
- 9 Test hooks never shape the UI: PASS. Stable names: the Class_Knight_Card clip, the AnimationDataCard module and the CardClips key.

HANDOFF:
- art/anim/AnimationDataCard.luau (build): 1 element (the module), 1 moment (the Knight card loop), 2 open questions.
- **Module:**
  - Create a ModuleScript at `ReplicatedStorage.Shared.AnimationDataCard` whose Source is `T-Interactive/games/voxelwars/art/anim/AnimationDataCard.luau` verbatim (10,872 bytes, sha1 181e1077…, Version "eefe9b726c43").
  - It is one small MCP Source write, far under the 200,000-character limit. It is generated: never edit it by hand.
  - To regenerate: run the VW_ANIM_CARD command in author_clips.py's header, then clips_to_luau, then StyLua.
- **Format (identical to AnimationData):**
  - `return { Version: string, Fps = 30, Clips = { Class_Knight_Card = { Length = 1.6, Loop = true, Tracks = { [joint] = { T = {seconds}, Q = {{w, x, y, z}}, P = {{x, y, z}}? } }, Events = {} } } }`
  - Joints: RootJoint, Neck, "Right Shoulder", "Left Shoulder", "Right Hip", "Left Hip". P is present only on RootJoint and the two hips.
- **How AnimationPlayer reads it** (StarterPlayer.StarterPlayerScripts.Controllers.AnimationPlayer, mirror lines 192-216 and 231-249):
  - For each `name, raw in AnimationData.Clips`, every key becomes `CFrame.new(p[1] or 0, p[2] or 0, p[3] or 0, q[2], q[3], q[4], q[1])`. Note that w goes last.
  - It stores `tracks[joint] = { T = track.T, F = frames }` and `CLIPS[name] = { Length, Loop, Events, Tracks }`.
  - `trackAt` clamps at both ends and otherwise uses `frames[lo]:Lerp(frames[hi], α)`.
- **The R2 merge (Build Order step 3.5):**
  1. Move that loop body into a local `prepare(name, raw)`.
  2. After the AnimationData loop, if `Theme.Polish.Enabled` and `Shared:FindFirstChild("AnimationDataCard")`, `pcall(require, …)` it.
  3. Run `prepare` for each clip whose name is not already in CLIPS. A duplicate gets one `warn` and is skipped.
  4. Card clips have no Config row and are never cued, so the `ROWS` filter does not apply to them.
  - With Polish off the module is never required.
- **Class_Knight_Card <- MetaConfig `CardClips = { Knight = "Class_Knight_Card" }`**, through `MetaUI.renderClass3D` and `Icon3D.MountRig(…, cardClip, …)`: the Knight's class card loops the low shield guard | motion: the clip itself, 1.6 s loop | sound none | fx none.
- **Proof still to run (scripter's, after step 3): NOT RUN here.** It needs a play session. Command: the C125 Cards reading in `t125Begin { final = true }` / `check C125`, expecting the Knight card's `AnimationPlayer.BaseClip(rig)` to be "Class_Knight_Card" and every other card's "Class_<Id>". Control: mounting the Knight card with clip nil gives "Class_Knight", and the check fails.
- **Open question 1:** keep the thinned export or make card clips lossless (#1).
- **Open question 2:** whether `make_atlas` should switch to the file (#3).

ISSUES:
#1 [LOW]: The strip from the file is not pixel-identical to the approved strip
Location: art/gear/knight-card-strip-file.png vs art/gear/knight-card-strip.png
Expected: the same pixels. Actual:
- F0 differs by at most 7/255 on 1,716 edge pixels (pose 0.00012 stud, 4-decimal rounding).
- Other frames differ by up to 64/255 along edges, sub-pixel shifts (pose at most 0.031 stud). This comes from the export's 0.6° / 0.012 stud thinning, which every Class_ clip in AnimationData also carries.
- The renderer itself is deterministic: the bake re-render is identical.
Impact: none visible at card size; the pose is the one Aiden approved, within the pipeline's standard tolerance.
Fix: architect — accept it (my recommendation, because it keeps one export rule for all clips), or rule that card clips export lossless, keeping every frame. That makes the module about 3 times larger and the strip identical within rounding, and experience-designer re-exports.

#2 [LOW]: 7812b09b is the approved strip's file sha1, not its pixel sha1
Location: experience-designer-gear-r2-fix.md, Stills list
Expected: pixel sha1. Actual: file sha1 7812b09b4e24fca839486ad1aadffaa966779d1b; the pixel sha1 is 3ebefb1225c968051d1023bad8c513205dd10567.
Impact: a future comparison could check the wrong number.
Fix: Game Master — record both values.

#3 [LOW]: make_atlas.py VW_ATLAS_GEAR=1 still poses the Knight from the in-memory recipe bake
Location: tools/models/make_atlas.py:506-534 (bake_card_clips, unchanged)
Expected: the file clip. Actual: the bake, which differs on frame 0 by 0.00012 stud.
Impact: none now. atlas-v5 is uploaded and frozen, so I neither edited nor reran make_atlas.
Fix: experience-designer — switch make_atlas to `Poser` / `load_card_file` on the next atlas re-render that is allowed to happen.

#4 [LOW]: CardClips, AnimationDataCard and the merge are not in Studio or the mirror
Location: Studio `script_grep` for "CardClips" and "AnimationDataCard": no matches. The mirror's MetaConfig.luau has no CardClips.
Expected: Build Order step 3. Actual: not done yet, so make_gear used the R2 Config constant.
Fix: luau-scripter — step 3 parts 2-6 as in HANDOFF, then re-mirror. make_gear will then read CardClips from MetaConfig.

#5 [LOW]: My harness forbids report files
Location: reports/v1/experience-designer-gear-cardclip.md
Fix: Game Master — file this message there.

WAITING ON AIDEN:
- None

READY FOR REVIEW