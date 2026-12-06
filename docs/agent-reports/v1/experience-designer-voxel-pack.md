=== EXPERIENCE REPORT ===
Run: VoxelWars one-shot, round voxel3d, slice 3, the animation pack (game root T-Interactive/games/voxelwars/)
Studio: 697783ba-308a-4d95-ac88-71b8acf1d997 (place "VoxelWars", placeId 102398406188704); reads only, no writes (Studio was in the scripter's play session, I read one value there)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-voxel-pack.md
Architecture: T-Interactive/games/voxelwars/ui/CONTRACT-voxel3d.md section 9
Mode: build

SUMMARY: All 34 clips in section 9 are authored, exported and checked on frame strips. The 36 existing clips are byte-identical. AnimationData is 371 KB, under the 450 KB limit, so it doesn't need splitting. Nothing is installed or wired, and I have only read these as still frames, so timing in motion and the layer masks are untested.

DATA:
- Path: C:\Users\aiden\Documents\Claude\Projects\LifeIsRoblox\T-Interactive\games\voxelwars\art\anim\AnimationData.luau
- Version: ac61bd2f7e1c. The numbers below this line are for 73f2a2b189cf, the first version of this report; see KEEPER PROPS AND THE APPLE and LAST CLIP PASS for what changed.
- 70 clips, 371,010 bytes (was 36 clips, 192,837 bytes); 5,556 keys (was 2,771). StyLua clean; Selene 0 errors, 0 warnings.
- The stricter reducer at the same tolerances as Cut_ and Class_ (0.6 degrees, 0.012 stud).

OLD CLIPS BYTE-IDENTICAL:
- 36 of 36 identical, compared as clip text in AnimationData.luau and as data in clips.json. That is the old 20 plus the 16 Cut_ and Class_ clips.
- `python tools/anim/check_pack.py <saved clips.json>` repeats the data check. PROBLEMS: 0.

REAL TIMINGS, READ FROM THE SOURCE:
- **Swords have no cooldown, so "up to the sword cooldown" has no number to fit.** Items gives swords Damage only. Interact fires once per click with no gap, and the server allows 12 attacks a second (0.083 s). What limits damage is HitInvulnerability, 0.45 s. Bots swing every 0.6 s. Every sword is the same.
- Damage lands on the click, one network hop later, so hit frames sit early: 0.13 to 0.2 s.
- Mining: Hardness / tool Speed. Hand 0.2 to 3.0 s (Obsidian 12), picks Speed 2, 4, 6. Hardness 0 breaks instantly with no mining state.
- Placing: Input.PlaceRepeat 0.16 s while held. The old BlockPlace (0.2 s) is longer than that; these two are not.
- Eating: Remote.EatGap 0.8 s, and the heal happens on the request.
- Bow: Cooldown 3 s, BowDrawSlack 0.15 s. There is no separate draw time: the old BowDraw is stretched to fill the cooldown.
- Knockback: 38 studs/s out, 26 up, gravity 196.2 (read in the running place), so about 0.27 s in the air on flat ground.
- VoidDepth 45 studs is about 0.68 s of falling from level with the arena base. SpawnLift 3 studs is about 0.17 s. EndScreenTime 6 s.

CLIP TABLE. UPPER = RootJoint, Neck, both shoulders. R-UP = RootJoint, Neck, Right Shoulder. L-UP = RootJoint, Neck, Left Shoulder. ALL = every joint. A clip's data holds only the joints in its mask.
| Clip | Length s | Loop | Layer | Mask | Holds last | Key moment | Fits inside |
|---|---|---|---|---|---|---|---|
| Swing_1 | 0.40 | no | Action | UPPER | no | hit 0.13, down-right | 0.45 HitInvulnerability, 0.6 bot swing |
| Swing_2 | 0.40 | no | Action | UPPER | no | hit 0.13, up-left | same |
| Swing_3 | 0.40 | no | Action | UPPER | no | hit 0.17, overhead | same |
| Swing_Heavy | 0.43 | no | Action | UPPER | no | hit 0.20, a cross from the hips | same |
| Land_Soft | 0.27 | no | React | UPPER | no | dip at 0.07 | landing; legs keep running |
| Land_Hard | 0.60 | no | React | ALL | no | fold at 0.07 | cancel if he moves |
| Stumble_Back | 0.60 | no | React | ALL | no | rock back 0.07, feet planted 0.17 and 0.30 | knockback |
| Tumble_Air | 0.80 | yes | React | ALL | no | rocks, doesn't flip | stops on landing; flat-ground air time about 0.27 |
| Void_Flail | 0.60 | yes | React | ALL | no | windmill and pedal | stops at death; about 0.68+ of falling |
| Mine_New | 0.40 | yes | Action | R-UP | no | first hit 0.13 | stops with the break |
| Place_Right | 0.13 | no | Action | R-UP | no | block set 0.07 | 0.16 PlaceRepeat |
| Place_Left | 0.13 | no | Action | L-UP | no | block set 0.07 | 0.16 PlaceRepeat |
| Eat_Steak | 0.80 | no | Action | R-UP | no | bites 0.20, 0.57 | 0.8 EatGap |
| Eat_Apple | 0.80 | no | Action | R-UP | no | crunches 0.17, 0.47 | 0.8 EatGap |
| Bow_Release_New | 0.30 | no | Action | UPPER | no, Next = Bow_Draw_New | release on frame 1 | 0.30 + 2.53 = 2.83 of the 2.85 available |
| Bow_Draw_New | 2.53 | no | Action | UPPER | yes | reach 0.2, full draw 2.2 | same |
| Respawn_Pop | 0.50 | no | Action | ALL | no | spring 0.13, lands 0.27 | cancel if he moves |
| Win_Dance1 | 2.00 | yes | Action | ALL | no | fist-pump strut | 6 end screen |
| Win_Dance2 | 2.00 | yes | Action | ALL | no | hot feet, then a shake-off | 6 end screen |
| Win_Dance3 | 2.40 | yes | Action | ALL | no | flex, hop, full turn | 6 end screen |
| Lose_Slump | 1.60 | no | Action | ALL | yes | breath out, small head shake | 6 end screen |
| Kill_Flex | 0.80 | no | React | L-UP | no | left fist up 0.23 | right arm and legs stay in the fight |
| Idle_LookAround | 2.60 | no | Base | ALL | no, Next = Idle | | ends on Idle |
| Idle_Stretch | 3.00 | no | Base | ALL | no, Next = Idle | | ends on Idle |
| Idle_TapFoot | 2.40 | no | Base | ALL | no, Next = Idle | | ends on Idle |
| Idle_Scratch | 2.20 | no | Base | UPPER | no, Next = Idle | | ends on Idle |
| Portal_Dive | 0.90 | no | Action | ALL | yes | launch 0.3, flat out 0.7 | |
| Keeper_Wave | 1.20 | no | Action | R-UP | no | three waves | |
| Keeper_Beckon | 1.20 | no | Action | R-UP | no | two draws | |
| Keeper_Nod | 0.70 | no | Action | RootJoint, Neck | no | two nods | |
| Keeper_Shrug | 1.10 | no | Action | UPPER | no | | |
| Keeper_CountCoins | 3.00 | yes | Base | UPPER | no | a coin every 0.4 s, looks up at 2.1 | |
| Keeper_Polish | 3.00 | yes | Base | UPPER | no | rubs, breathes on it at 1.93 | |
| Keeper_Hammer | 2.40 | yes | Base | UPPER | no | two taps, heavy blow 0.83, inspects | |

Fades: Swings 0.04 in, 0.08 out, as the old Swing. Other Action and React clips can copy the old row closest to them.

COMBO: Swing_1, 2 and 3 start and end within 1.8 degrees of HoldSword's arm, with the chest square, and fade out to the Hold layer. So any order, or stopping after any of them, starts and ends on the same pose.

CHECK_PACK: lengths against the budgets above, no leg tracks on upper-body clips, loops close, and all four idles start and end at 0.0 degrees from Idle's first frame on the joints Idle moves.

WIRING NOTES FOR THE SCRIPTER (each is visual only; nothing here changes a remote, a gate or a server result):
1. **Rows and the switch.** Add ClipRows for all 34 behind Theme.Voxel3D.Enabled. AnimationPlayer builds CFrames for any clip with a row, even with the switch off (line 124), so unconditional rows would cost a switched-off server 2,785 keys.
2. **Cue list.** Append to Anim.Clips, never reorder. The cued clips are 4 swings, 2 place, 2 eat, Bow_Release_New, Stumble_Back, Kill_Flex and Respawn_Pop: 12, for 32 of the 63 indexes CueEncodeBase 64 allows.

| Trigger | Today's code | Clip |
|---|---|---|
| Melee with Sword or Knife held | Interact localAction("Swing"), AnimCue Attack | Next of Swing_1, 2, 3. Back to 1 after 0.7 s with no swing |
| Melee bare-handed or with a Tool | same | Swing_Heavy |
| BreakStart | AnimMining, Interact.IsBreaking, updateMining | Mine_New in place of BlockMine |
| Place ok | localAction("BlockPlace"), AnimCue | Place_Right and Place_Left in turn |
| UseItem ok | localAction("Eat"), AnimCue | Eat_Steak or Eat_Apple by item |
| Shoot ok or miss | localAction("BowRelease"), AnimCue | Bow_Release_New, then Bow_Draw_New |
| Landing | new, on the InAir change in airClip | Land_Soft or Land_Hard by peak fall speed. A jump lands at about 41 studs/s. I suggest nothing under 25, Land_Hard over 70 (about 12 studs) |
| Melee knockback | Combat_Knockback, MatchEvents Damage | Stumble_Back in place of HitFlinch. Keep HitFlinch for NoKnockback modes |
| Airborne 0.1 s after knockback | new | Tumble_Air, stop on landing |
| Falling with no floor below, under the arena base | new | Void_Flail, stop on death |
| Spawn into a match | CharacterService.Spawn | Respawn_Pop |
| Kill | MatchEvents Death, on killer | Kill_Flex |
| Victory or Defeated moment | MatchEnded, Rewards | Win_Dance1, 2 or 3 at random; Lose_Slump |
| Hub, standing idle 8 to 15 s, nothing held, local rig | new | One of the Idle_ clips at random, on Base. Moving cancels it, because updateBase changes clip |
| Entering the portal | new; MetaUI opens ModePicker at Portal | Portal_Dive, when he actually goes through. Turn him to face it first |
| Keeper standing | AnimIdle at LobbyService:365, ShopService:76 | By role: Shop Keeper_CountCoins, Upgrades Keeper_Hammer, Locker Keeper_Polish. Match shopkeeper: Keeper_CountCoins |
| Player walks up to a keeper | PromptShown, MetaUI:1332, beside LookAt | Keeper_Wave. Keeper_Beckon if he's still there and hasn't opened it. 8 s minimum between them per keeper |
| Purchase at a keeper | panel result | Keeper_Nod on success, Keeper_Shrug on failure |

Things in today's code that will catch you out:
3. **Spam.** A swing restarted before its hit frame never shows a hit. At 8 or more clicks a second that is every swing. In AnimationPlayer, ignore a new swing until the current one has played 0.2 s. Only the clip waits; the attack remote still fires on every click.
4. **Prediction.** onCue dedupes by clip name. If the client predicts Swing_2 and the server cues Swing_1, he swings twice. Dedupe swings as a group, and do the same for Place_ and Eat_. CueMinGap is per clip too, so cycling names slips past it; give the swings a shared gap.
5. **Bridging.** onCue fills PlaceTimes only for "BlockPlace". Other players' Sneak depends on it, so Place_Right and Place_Left must feed it too.
6. **Eating the last one.** CombatService takes the item before it fires UseItem, so AnimationCues can see an empty slot when the stack runs out. Carry the item id in the event, or default to Eat_Steak.
7. **Bow.** rateFor and updateHold both name "BowDraw". Both need Bow_Draw_New. At Cooldown 3 s the rate is 1 if it computes Length / (Cooldown - Slack - 0.3).
8. **First shot.** Selecting the bow doesn't start a draw, so the first shot jumps from HoldBow to full draw in the 0.03 s fade. It may be worth starting Bow_Draw_New when the bow is selected.
9. **Holding the last frame.** advance only holds for good on the Death layer; any other HoldLast lets go after BowDrawSlack. Lose_Slump and Portal_Dive need a row flag for this, or the Death layer and a stop.
10. **Full-body clips over movement.** Land_Hard, Respawn_Pop and the dances replace the legs. Fade them out once speed passes WalkThreshold, or his feet will slide.
11. **Direction.** Stumble_Back assumes the blow comes from the front. A hit from behind looks wrong, so check facing against the knockback, and use HitFlinch when it comes from behind.
12. **Held item.** Attacking with a Tool plays Swing_Heavy; that fist-shaped arc hasn't been seen with a tool in hand.
13. **Portal_Dive's body.** It moves the rig 3.4 studs ahead of the HumanoidRootPart, and the collision capsule stays behind.

CHECKED ON STRIPS, READ FRAME BY FRAME (art/anim/):
- strip-combat.png: the 4 swings from the front and from behind, then Land_Soft, Land_Hard, Stumble_Back, Tumble_Air, Void_Flail.
- strip-actions.png: Mine_New from the front and behind, Place_Right and Place_Left, both Eat clips, both Bow clips, Respawn_Pop.
- strip-wins.png: the 3 dances, Lose_Slump, Kill_Flex, the 4 idles, Portal_Dive.
- strip-keepers.png: all 7 behind the measured counter, and the loops and three one-shots with the real props.
- Reading them caught: Portal_Dive going through the floor (a real bug in my new body channel, fixed), Swing_3's arm going round the side, Swing_Heavy folding at the waist, keepers bowed so far only their hair showed, hands not meeting on Keeper_Polish and Keeper_Hammer, Keeper_Beckon's arm across his face.

STILL STIFF OR WEAK (my honest read):
- **None of it has been seen moving or in the game.** Strips show poses. Snap, weight and how the crossfades land are judgement calls until someone plays them.
- **Swing_1 and Swing_2 read through the arm and chest more than the blade.** The saved grip keeps the blade 45 degrees back toward the shoulder, so it can't lead a cut. On Swing_1's wind-up and Swing_2's finish it points out past his head. Swing_3 is the cleanest: blade behind his head, then over. The new voxel grip row isn't in Studio yet and I drew the old grip. If it differs much, tell me and I'll re-check; a blade closer to square with the arm would make all three stronger.
- **A running swing has a small pop.** The Action layer replaces RootJoint, so Run's 8 degree lean goes upright for the swing. Same for mining, placing and eating.
- **Land_Soft is quiet by design.** It's 1 px of torso drop with arms out; the legs stay straight because they belong to the run.
- **Win_Dance3's flex is limited by the rig.** With no elbows it reads as arms up in a V with the chest out. The hunch and the spin read better.
- **Bow draw is small.** A rigid arm can't bend, so the chest turn does the pulling and the hand stops about 3 px short of his chin. The release snap reads better than the draw.
- **Idle_TapFoot is the weakest idle.** I raised the tap twice, and it's still only clear up close.
- **Keepers hold nothing (props now made: see KEEPER PROPS AND THE APPLE).** Keeper_Hammer is a pounding fist and Keeper_Polish is hands rubbing together until someone welds a prop on. There's no hammer in Assets.Models that I know of. The small hand motions will just read as fidgeting from far away.
- **Tumble_Air rocks instead of flipping,** because flat-ground air time is too short to finish a flip. It may look tame on a long fall.
- **The strips show one skin, no held voxel models and no cape.** I didn't check first person.

FILES (under T-Interactive/games/voxelwars/):
- New: tools/anim/pack_clips.py (the 34 clips), tools/anim/render_pack_strips.py, tools/anim/check_pack.py, art/anim/strip-combat.png, strip-actions.png, strip-wins.png, strip-keepers.png
- Changed: tools/anim/author_clips.py (a "body" channel, an arm twist, loads the pack), tools/anim/export_clips.py (new prefixes, per-clip joints), art/anim/clips.json, art/anim/AnimationData.luau, art/blender/vw_anim.blend, art/blender/README.md
- Not touched: PropClipData.luau, src-mirror, any script Source. Nothing committed.

REGENERATE (from T-Interactive/games/voxelwars/):
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/author_clips.py --python tools/anim/export_clips.py
node tools/anim/clips_to_luau.mjs art/anim/clips.json > art/anim/AnimationData.luau
../../pipeline/vendor/stylua.exe --config-path stylua.toml art/anim/AnimationData.luau
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/anim/render_pack_strips.py

SPEC: none

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 0   Templates edited: none (this run makes clip data)
- Mobile check: not applicable   Console clean: not applicable, nothing ran in Studio

PRINCIPLES CHECK:
- 1 World first: PASS — the keepers, the portal jump and the hub idles put life in the world, not in a panel
- 2 Show, don't tell: PASS — the clips carry meaning without words, and the keeper props are ready to weld
- 3 Every action answers back: PASS — swing, mine, place, eat, bow, land, knockback and respawn each get a motion; sound is not part of this pass
- 4 One clear goal: PASS — not affected
- 5 The fair is alive: PASS — bored players and working keepers in the hub, once wired
- 6 Players' words: PASS — no text changed
- 7 Phone first: RISK — small motions (Idle_TapFoot, keeper hands) may not read at phone size; not seen on a phone
- 8 Calm, kind and honest: PASS — Lose_Slump is tired rather than humiliating, and the dances are original (not copied from a known emote, by design; I did not search)
- 9 Test hooks never shape the UI: PASS — clips are data; DebugState and rows are untouched

HANDOFF:
- art/anim/AnimationData.luau, Version ac61bd2f7e1c: 34 new clips, 0 elements, 0 open questions beyond the notes above
- Every clip <- the trigger in the wiring table : layer and mask from the clip table | motion: the clip itself | sound none | fx none

ISSUES:
- #1 [MEDIUM]: No sword cooldown exists to fit the combo to
  Location: ui/CONTRACT-voxel3d.md section 9, Shared/Items
  Expected: "each up to the sword cooldown"   Actual: swords carry Damage only; clicks are limited by 12 attacks a second, damage by HitInvulnerability 0.45 s
  Impact: a fast clicker restarts a swing before it lands, unless the clip waits as in note 3
  Fix: luau-scripter — wiring note 3, visual only; no timing rule changes
- #2 [LOW]: The old BlockPlace (0.2 s) is longer than PlaceRepeat (0.16 s)
  Location: art/anim/AnimationData.luau BlockPlace
  Expected: a clip fits its action   Actual: it restarts while bridging. It stays as it is for the switch-off path; the new Place_ clips fit
  Impact: none with the switch on
  Fix: none

KEEPER PROPS AND THE APPLE (art/models/batch-6.fbx, 4 meshes, 2,712 tris; art/models/contact-sheet-6.png):
- **AnimationData changed: install Version 44bc2fc4e4c5, not 73f2a2b189cf.** Studio is still on f63cefbae977, so nothing needs undoing. You didn't ask for this, but props needed it. I measured Maple's and Bram's counters: near edge 2.3 studs ahead of the feet, top 3.2 studs. All three keeper loops had the hands below that top, so a customer would never have seen them or anything in them. Only Keeper_CountCoins, Keeper_Polish and Keeper_Hammer changed: 67 of 70 clips are text-identical to the last version, and the old 36 are still byte-identical. 370,695 bytes. StyLua clean, Selene 0 errors, check_pack PROBLEMS: 0.
- Keeper_Hammer also changed how it reads. A hammer pointing away from him is just a grey square from the customer's side, so it's now held across him and the head comes down in front of him, by the left hand.

GRIPS. Weld.Part0 = the arm, Part1 = the prop, C0 = this, C1 = identity, so prop.CFrame = Arm.CFrame * C0. Unscaled, so no HeldScale. The filing chunk leaves props Anchored, so clear that on the clone.
| Prop | Clip | Arm | Size (studs) | Tris | C0 |
|---|---|---|---|---|---|
| Prop_Hammer | Keeper_Hammer | Right Arm | 0.75 x 2.625 x 1.125 | 400 | CFrame.new(-0.6144, -1.2739, 0, -0.5736, -0.8192, 0, 0.8192, -0.5736, 0, 0, 0, 1) |
| Prop_Rag | Keeper_Polish | Right Arm | 1.125 x 1.125 x 1.5 | 344 | CFrame.new(0, -0.9375, 0, -1, 0, 0, 0, 1, 0, 0, 0, -1) |
| Prop_Coin | Keeper_CountCoins | Right Arm | 1.125 x 0.375 x 1.125 | 224 | CFrame.new(0, -1.5138, -0.3411, -1, 0, 0, 0, -0.5736, -0.8192, 0, -0.8192, 0.5736) |
| Prop_Coin, optional second | Keeper_Polish | Left Arm | same | same | the same CFrame |
- The same grips are in art/models/manifest.json, under each prop's "grip".
- The optional coin is my suggestion: without it the rag polishes an empty left hand, and with it he lifts a coin and breathes on it. It's a second clone of Prop_Coin. strip-keepers.png shows Keeper_Polish both ways.
- How they were checked: strip-keepers.png places the real meshes from these same grip numbers, through each clip, against the measured counter. All 8 corners of each prop match between the CFrame and the strip's placement, to within 0.0001 stud. That proves the numbers agree with each other and with the filing chunk's half-turn. They have not been welded in Studio.
- Leave the props on for Keeper_Wave, Keeper_Beckon, Keeper_Nod and Keeper_Shrug. I read Wave with the hammer, Beckon with the coin and Shrug with the rag, and they hold up. At Idle's arm pose a prop drops below the counter, which is fine.

APPLE: same size (2.8 x 3.0 x 2.8) and identical re-imported bounds. The body is unchanged. The soft two-tone spot is now 5 voxels of one colour on the front shoulder. Side by side at 64 px, the old cell's cloud is gone and the new one is a compact block. It still looks slightly chipped at 3/4, because the voxel steps show. At 32 px it's one pale dot, which is all it needs to be. It left batch 1 for batch 6.

PALETTE AND FROZEN CHECKS:
- No new colours: 741 cells, 0 new, id still 109967565793613, and voxel_palette.png is byte-identical. No upload.
- FROZEN CHECK: 662 v1 cells, 0 differ; 93 imported meshes, 0 differ. The apple left the digest list, and the finished helm joined it.
- Batches 1-5 against the files before this pass: 93 meshes, 695,448 UV values, 0 differ; vertices and polygons the same. The only change is that Item_GoldenApple left batch 1.

ATLAS: only Item_GoldenApple's cell changed (pixel diff inside x 467-484, y 151-169), so I uploaded it. **New id 116928376938864** replaces 127599674769680, and PreloadAsync in Edit returned Success. ui/CONTRACT-voxel3d.md section 8 still names the old id, and IconRects.Atlas needs the new one. art/uploaded-voxel.json and content/assets.json are updated.

FOR YOU TO DO: import art/models/batch-6.fbx and run world/41_file_models.luau (4 new rows, Selene: only the place guard's one-argument assert). I didn't run either. The scripter installs AnimationData 44bc2fc4e4c5, sets the atlas id and adds the welds.

STILL WEAK:
- Prop_Rag is more a stiff folded napkin than a soft cloth. The red stripe stops it reading as paper. It only reads while it moves.
- Prop_Coin is oversized on purpose (1.1 studs, wider than the fist) so it reads across a counter. There's one coin, so it stays in his hand: the clip slides it across and back rather than counting a pile.
- Bram's anvil is 4 studs to his left with its top at 4.75 studs, out of reach, so the hammer lands on the counter. Standing him at the anvil would need a new strike height.
- I found no counter-named part within 7 studs of Juniper, and I didn't check what stands around the match shopkeeper. If they have no counter, their props sit in the open air, which should read fine but I haven't seen it.
- None of this has been seen in the game.

REGENERATE, in addition to the commands above:
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_voxels.py
"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/render_batch6_sheet.py
VW_ATLAS_ONLY=Item_GoldenApple "C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python tools/models/make_atlas.py
python tools/models/atlas_proof.py

LAST ATLAS CELLS: DONE, ATLAS GROWN TO 1024 x 1024. **New id 130037767510864** replaces 116928376938864, and PreloadAsync in Edit returned Success.
- art/icons/atlas-v4.png: 154 cells, 546 KB on disk. art/icons/icons-v4.json and art/icons/atlas-v4-proof.png are updated. 1024 x 1024 is about 2 MB more in texture memory than 1024 x 512, assuming the same uncompressed 4 bytes a pixel; I didn't measure it in the game.
- Pixel diff against the previous file (`python tools/models/atlas_diff.py <saved atlas-v4.png> <saved icons-v4.json>`): 123 of 123 saved cells pixel-identical at the same position, 0 rows moved, 0 pixels outside the 31 new cells differ, 0 new cells empty, 0 stray pixels.
- The 5 free cells in the old grid took the first 5 keys; the other 26 start at y 512. 102 free cells remain.
- Cubes: as BlockCube.BuildTextured draws them: the colour map in textures/v2/512 on every face, GrassTop and TNTTop on the top, the Leaves and Bed tints, Barrier a plain cube at half alpha. Same camera, light and framing as the other cells. They are the files Theme.Voxel3D.BlockColorMaps' ids point to, confirmed through art/uploaded-fidelity.json.
- The 15 keys come from their voxel models.

ROWS FOR Shared/IconRects.luau, Rects:
Item_Clay = { 704, 448 },
Item_Glass = { 768, 448 },
Item_EndStone = { 832, 448 },
Item_Obsidian = { 896, 448 },
Item_Cobble = { 960, 448 },
Item_IronSword = { 0, 512 },
Item_DiamondSword = { 64, 512 },
Item_IronPickaxe = { 128, 512 },
Item_DiamondPickaxe = { 192, 512 },
Item_DiamondShovel = { 256, 512 },
Item_DiamondArmor = { 320, 512 },
Item_Knife = { 384, 512 },
Item_Gun = { 448, 512 },
Cos_Cape_Starter = { 512, 512 },
Cos_Title_Starter = { 576, 512 },
Item_Grass = { 640, 512 },
Item_Dirt = { 704, 512 },
Item_Stone = { 768, 512 },
Item_Sand = { 832, 512 },
Item_Gravel = { 896, 512 },
Item_Snow = { 960, 512 },
Item_Planks = { 0, 576 },
Item_Brick = { 64, 576 },
Item_Quartz = { 128, 576 },
Item_Leaves = { 192, 576 },
Item_Log = { 256, 576 },
Item_Bed = { 320, 576 },
Item_Chest = { 384, 576 },
Item_Bedrock = { 448, 576 },
Item_TNT = { 512, 576 },
Item_Barrier = { 576, 576 },

Then the scripter can remove the 15 Theme.Icons pixel rows while the switch is on, which closes issue #2. Until those rows go, the 15 keys keep showing pixel art. IconRects.Atlas needs the new id, and ui/CONTRACT-voxel3d.md section 8 still names an older one. make_atlas.py keeps these positions fixed and stops if IconRects ever disagrees.

READ ON THE PROOF:
- All 31 read as what they are, at the same size as their neighbours.
- Item_Log reads close to Item_Planks: BlockCube puts the bark on every face, including the top, so there's no end grain.
- Item_Bed is a red block, not a bed, because that's how the world draws it. Mode_BedWars has the real bed.
- Item_Barrier is a plain half-transparent grey cube, so it depends on what's behind it.
- Item_Leaves is opaque; the world's 0.1 transparency is left out, because it adds nothing at icon size.
- Seen only on the proof, not in the game's UI.

REGENERATE: VW_ATLAS_ONLY=<keys> make_atlas.py as above, then python tools/models/atlas_proof.py. A full make_atlas.py should rebuild all 154 from v3, but I only ran the VW_ATLAS_ONLY path this time.

LAST CLIP PASS (the scripter's slice 3 ADDENDUM):
- art/anim/AnimationData.luau: **Version ac61bd2f7e1c**, 371,419 bytes. art/anim/AnimationData.rbxmx: bytes 371419, djb2 3229973538 (the script's own output; the file itself is 371,631 bytes). StyLua clean, Selene 0 errors.
- Changed: Swing_1, Swing_2, Swing_3, Keeper_Beckon. 66 of 70 clips are text-identical to 44bc2fc4e4c5, and the old 36 are byte-identical. Lengths and hit frames are unchanged (0.13, 0.13, 0.17 s), and the three swings start and end 1.8 degrees from HoldSword's arm, as before. check_pack PROBLEMS: 0.
- **What my strips got wrong:** Config.Inventory.HeldGripsVoxel.Sword has the same numbers as the old grip, so the angle was right. The sword wasn't. The real Item_IronSword at HeldScale 0.75 is shorter and flat: 1.8 x 2.1 studs, 0.3 thick. My stand-in was a thick bar that showed from every side, and the real blade is a sliver when seen edge on. strip-combat.png now holds the real mesh at the real weld, from the front, straight behind and both sides behind.
- A limit from the grip: the tip is always about 10.6 px from the right shoulder, 80 degrees off the arm. A raised arm therefore points the blade back at his own head, and a blade in front of him is hidden from behind.

SWING_2, re-keyed: the wind-up is unchanged. At the hit the arm is level, out to his right, not up by his head, and the blade rises up and left over his shoulder ahead of the hand. It shows its flat from all four views, and it's now the clearest of the three from straight behind. Honest limit: it finishes angled in toward his head, with the tip about 1 px outside the head's side box. It can't cut further left without going through him. In my probe no part of the blade enters the head on any swing frame.

SWING_1, changed, though the scripter found it good: from straight behind at the hit, only the pommel showed, which is the same fault as Swing_2. The arm path is the same, with a twist that turns the blade's flat to the camera, and it now shows at his right side from every view. The cost is that it ends pointing up beside the arm, not down along the cut. The scripter passed the earlier version, so it's worth his look.

SWING_3, one key changed: at 0.07 s the blade passed through his face, so it now swings out to his right on the way up. The rest reads as the scripter found it. Left alone: from straight behind at the hit, the blade is hidden, because a chop goes forward. The overhead wind-up is what reads from there.

TOOLS: use Swing_3 (Anim.Voxel.ToolSwing), noted, no change for it. They get the 0.07 s change too. I didn't render a pick through it.

KEEPER_BECKON, re-keyed: the arm rises out to the side, never low and forward, and rocks back toward him twice. The hand is up by his head on both draws and the hammer stands upright above it. An arm twist was needed for that; without it a raised arm hung the hammer head down. strip-keepers.png has it with the hammer and with the coin. Weak spots: a rigid arm can't curl, so the arm rocks as a whole, and it may still read partly as a raised-hammer greeting. On Maple the coin turns edge on at the top. I didn't render it with the rag.

STILL NOT SEEN: none of this has been seen moving or in the game. Each of these clips rolls the arm about its own axis quickly, which a square arm hides but its shading may not.

WAITING ON AIDEN:
- None (he judges the feel in his hands)

READY FOR REVIEW
