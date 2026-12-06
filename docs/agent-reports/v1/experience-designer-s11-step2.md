=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, build step 2 (templates; offline half: the generator and the chunk, not run in Studio)
Studio: none (offline run; no Roblox Studio tool was called. The Game Master runs 43f, then 48, after the separate in-play re-check)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s11-step2.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md
Mode: build

SUMMARY: The 34 effect templates Aiden picked are now one generated chunk, world/43f_file_fx.luau. It builds 10 textured trails, 6 kill bursts, 5 auras, 5 win effects and 8 Mythic and Legendary item effects under ServerStorage.KitArt.Fx, all on the 37 uploaded textures (no stand-in). world/48 gains E6, which proves the folder, each template's contract and every texture id in Studio. Offline the generator is byte-stable over 3 runs and reads its own chunk back value by value (2,930 values, and it catches 8 of 8 planted faults). Both chunks pass StyLua and Selene and fit one execute_luau call. Nothing was run in Studio and nothing was committed.

BUILT:
- ScreenGuis: none   Elements: 0   FX templates: 34 (generated; not yet in Studio)   Templates edited: none
- Mobile check: not run (no GUI in this step)   Console clean: n/a (no Studio)
- Templates per slot: DropTrail 10, KillFx 6, Aura 5, WinFx 5, ItemFx 8 (Mythic 4: FlameHalo, PrismHalo, Starfall, Void; Legendary 4: Crown, EmberLantern, Phoenix, Thunder).
- Inside them: 100 Attachments, 80 ParticleEmitters, 10 Trails, 1 Beam, 0 BaseParts. Textures: 37 used, 37 uploaded, all 37 used, 0 stand-ins.
- Plan digest (sha1 of the 34 KitDigests in key order): a70d19dcfe1616f2194a6b4fe0826f7bb6622650. roblox_props() taken from make_fx_tex.py by ast, sha1 ab2712bf39b263285ec5bf130cb784d677b1b879.

FILES WRITTEN (paths under T-Interactive/games/voxelwars/; all LF, UTF-8 without BOM, 0 CR bytes)
- tools/kit/make_fx_filing.py (new, 82,529 bytes). Plain Python, run as `python -I tools/kit/make_fx_filing.py --file | --check`.
  - It reads fx-manifest.json and capsMix (the mix: look B soft, KillFx B, Aura A, ribbon-only trails with Trail_Void's A star stream, WinFx AB), mythic-manifest.json with mythic/hosts-r2, legendary-manifest.json with legendary/hosts-r2, and uploaded-fx.json. It takes each id from `textures[key].id` and does not rewrite the record.
  - It takes roblox_props() and the tables it needs (TRAIL_WIDTH, TRAIL_WIDTH_SCALE, TRAIL_ALPHA, GLOW_STEP, F0_MIX, MYTHIC_TWINKLE, LEGENDARY_FLASH, MAX_BURST, MAX_FLASH_HZ) from make_fx_tex.py's source text by ast, without importing it (it needs Blender's numpy). That keeps the spec's "one source" for every ParticleEmitter property.
  - It refuses (exit 2, writes nothing) on any of these:
    - capsMix rows or budgets that are not the manifest's, or rows that are not the spec's 21 rows plus 5 upgraded trails and 8 ItemFx;
    - an upload whose tier, file, fileSha1, pixelSha1 or size is not the frozen manifest's, a shared id, a used texture with no id, or an id no template uses;
    - an unmapped look key;
    - a budget the emitters do not add up to (CosFx.TemplateLive's sums, within 0.011);
    - an Emit or an effect over 40, or a flash rate over 3;
    - a Card count other than 1 on KillFx, Aura and WinFx (0 elsewhere), or a Mythic template without exactly one Animated emitter (none below Mythic);
    - LightEmission over the rarity's glow step;
    - a trail whose TextureLength is not 4 x its rarity width, or whose Lifetime is not its rarity's;
    - a hosts-r2 frame that is not the manifest's.
  - Every run then reads the rendered chunk back the way its Luau builder does, and refuses on any value that is not the plan's.
  - `--allow-standins` (a test hook) makes a template with a missing id a stand-in (Theme.Fx.Cos.StandInTexture). `--art`, `--uploaded` and `--world` are test hooks, and a `--file` run with them also needs `--world`.
- world/43f_file_fx.luau (new, generated: 43,227 bytes, 819 lines, djb2 3691308283; 773 bytes under the 44,000-byte one-call limit).
  - It asserts the place guard and Studio Edit, then builds the 34 Folders outside the DataModel, 6 between two task.wait().
  - It replaces ServerStorage.KitArt.Fx with one parent write (idempotent). A foreign child of the old folder is kept and listed, and E6 flags it.
  - It writes only ServerStorage. It reads ReplicatedStorage only to count stray copies, and it returns one summary line.
  - Its data rows are `name=value` words parsed by a hand-written builder, compact enough to fit one call. The builder sets every ParticleEmitter property on every emitter, from the row or from DEFAULTS (each field's commonest value).
- world/48_kit_verify.luau (modified: 43,235 bytes, 1,165 lines, djb2 1519807522; 765 bytes under the limit). The diff holds only these hunks:
  - the header (E6 and the JSON);
  - the generated FX KEYS block between its markers (34 rows "<slot> <anchor> <emitters> <Animated> <trail width> <first 12 of KitDigest>", and the 37 ids);
  - the E6 reading (fxFaults, fxLayout, fxCopies);
  - its controls, the readings and the result.
  - The WEAR KEYS block and E1-E5 are byte-unchanged, and make_filing's --check still passes.
- world/README.md (modified): the order line (Slice 11: 43f, then 48), E6 in the 48 entry, and a 43f entry with its rollback.
- reports/v1/experience-designer-s11-step2.md (this report).
- Scratch only (not in the repo): C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11step2\ holds the following.
  - The generator's source and builder: make_fx_filing.src.py, builder.luau, assemble.py.
  - The 48 patch: patch_48.py, e6_functions.luau.
  - The proofs: proof_ids.py, proof_roundtrip.py, frame0.py.
  - The scratch worlds w1-w4, and the run0-run2 sha1 lists.

COUNTS
- Templates: 34 = DropTrail 10 + KillFx 6 + Aura 5 + WinFx 5 + ItemFx 8.
- Emitters: 80 (F0 54: KillFx 24, Aura 10, WinFx 19, Trail_Void stream 1; items 26: Mythic 14, Legendary 12). Attachments: 100. Trails 10, Beams 1, BaseParts 0.
- Texture uses: Fx_Spark 20, Fx_Ring 9, Fx_Confetti 6, Fx_Star 6, Fx_AuraRing 5, Fx_Leaf 4, Fx_Mote 4, Fx_Puff 4, Fx_Glow 3, Fx_StarRing 2, Fx_Streak 2, and every other key 1. 37 keys in all, which is exactly the 37 uploads.
- Card emitters: 16 (one on each KillFx, Aura and WinFx).
- Animated emitters: 8 (one on each Mythic template).
- Flash emitters: 8 (the Thunderclap bolt and the 7 item twinkles).
- Shape-carrying emitters: 31. Aspect: 1 (the bolt).
- Budgets equal the spec's Budgets table:
  - KillFx Poof 13/7, Confetti 17/9, Leaves 16/8, Pumpkin 17/8, Thunder 18/10, Star 18/10;
  - Aura 8/3.01 (Ember 8/3);
  - WinFx Confetti 22/10, Fireworks 24/15, Gold 23/11, Beam 21/11, Starfall 21/11;
  - Trail_Void 3/0, the other trails 0;
  - Mythic 12.87/4.12/6.44/2.06, 12.2/3.6/6.1/1.8, 11.4/3.72/5.7/1.86, 11.5/3.95/5.75/1.98;
  - Legendary 5.87/1.7/2.93/0.85, 5.32/1.9/2.66/0.95, 5.95/1.91/2.97/0.95, 5.92/1.5/2.96/0.75.

COMMANDS RUN (from T-Interactive/games/voxelwars; V = ../../pipeline/vendor; BL = "C:\Program Files\Blender Foundation\Blender 5.1\blender.exe")
1. `python -I tools/kit/make_fx_filing.py --file`: the 34 templates, the round trip ("templates 34, attachments 100, emitters 80, trails 10, beams 1, values 2930"), both files written, exit 0.
2. `$V/stylua.exe world/48_kit_verify.luau` (formats the hand-written E6 only; the generated block is unchanged by StyLua, which was checked by diff).
3. Determinism: `--file` twice more. 43f e8095ddbb56334d6adaab3a65862d64be417813a and 48 cc97b8b7e0b532d4ba1fd0ea8f6aff10d6c47d72 are identical across 3 runs.
4. `python -I tools/kit/make_fx_filing.py --check`: "43f matches", "48's FX KEYS block matches (34 templates, 37 texture ids)", "check ok", exit 0.
5. `$V/stylua.exe --check world/43f_file_fx.luau world/48_kit_verify.luau`: exit 0. `$V/selene.exe world/43f_file_fx.luau world/48_kit_verify.luau`: 0 errors, 0 warnings, 0 parse errors. The repo's stylua.toml and selene.toml were used.
6. `python -I scratch/proof_ids.py <game>` (independent of the generator; reads the chunks as text):
   - 43f IDS == uploaded-fx.json and 48 EXPECTED_FX_TEXTURE == uploaded-fx.json, 37 of 37;
   - the ids are unique positive integers under 2^53;
   - 37 texture keys are used, all uploaded, and every upload is used (unused: none; used but not uploaded: none);
   - 34 templates, per slot as above;
   - 48's 34 keys and slots equal 43f's, and StandIn=true appears 0 times.
7. `python -I scratch/proof_roundtrip.py <game>`: the round trip catches 8 of 8 planted faults:
   - a swapped SpreadAngle;
   - a changed default;
   - a lost Card;
   - a changed attachment tilt;
   - a changed budget;
   - a changed trail WidthScale;
   - a changed uploaded id;
   - a changed beam fade key.
8. Refusals against scratch copies:
   - a missing Fx_Bolt id gives exit 2 ("Fx_KillFx_Thunder: no uploaded id for Fx_Bolt");
   - a wrong fileSha1 gives exit 2;
   - an extra upload no template uses gives exit 2;
   - `--file --uploaded` without `--world` gives a usage error.
   - `--allow-standins` on the missing-id copy writes 1 stand-in (Fx_KillFx_Thunder, StandIn=true) into scratch, and its round trip is clean.
   - A drifted 43f in scratch gives "check FAILED", exit 1.
   - The real files' sha1s are unchanged by these runs.
9. `python -I tools/kit/make_filing.py --family wear --check`: "check ok", exit 0 (48's WEAR KEYS block and markers are intact).
10. `"$BL" --factory-startup --background --python tools/kit/make_fx_tex.py -- --frozen all`:
    - mythic 73, legendary 70 and f0 83 files UNCHANGED, exit 0;
    - git shows no change under art/, src-mirror/ or any script.
11. frame0.py (scratch, for the Card choice): frame 0's alpha cover of each soft book. Spark 8.5% against 31% at its peak, Puff 18.6%, Bolt 21.4%, Confetti 21.6%, Leaf 21.8%, Star 31.6%, Coin 43.4%, sprites 18-37%.

STUDIO STEPS FOR THE GAME MASTER (in this order, Edit only, after the in-play re-check has stopped play and DevPlayLock is nil)
0. Offline first: `python -I tools/kit/make_fx_filing.py --check` must print "check ok".
1. execute_luau, datamodel Edit: the whole of world/43f_file_fx.luau (one call: 43,227 bytes, djb2 3691308283). Expected return, exactly:
   `filed 34 (DropTrail 10, KillFx 6, Aura 5, WinFx 5, ItemFx 8), stand-ins 0, attachments 100, emitters 80, trails 10, beams 1, baseparts 0, textures 37 of 37 ids, replaced 0, kept 0 (none), ReplicatedStorage copies 0, plan a70d19dcfe1616f2194a6b4fe0826f7bb6622650`
   ("replaced 0" when KitArt.Fx is absent or empty today; a rerun gives the same line with "replaced 34").
2. Spot checks (inspect_instance):
   - ServerStorage.KitArt.Fx has 34 Folder children.
   - Fx_Trail_Void.Trail_Void: Texture rbxassetid://109111180943749, TextureLength 8.8, Lifetime 0.8. TrailA is at (0, 1.1, 0.5).
   - Fx_KillFx_Thunder.Bolt_1.Fx_Bolt: Enabled false; attributes EmitCount 1, EmitAt "0", LowCount 1, Card true, Flash 1, Aspect 0.3.
   - Fx_Mythic_Starfall.Mythic_Radiant: Orientation (-6, 180, 0), attribute Parent "Row3".
3. execute_luau, datamodel Edit: the whole of world/48_kit_verify.luau (one call: 43,235 bytes, djb2 1519807522). Expected:
   - `pass` true;
   - `E6 = { pass = true, templates = 34, standIns = 0, copies = 0, final = false, problems = [] }`;
   - controls E6Burst, E6Texture, E6Card, E6Part, E6Digest and E6Copy are all true;
   - E1-E5 and their controls read as on the last run (this step changes none of them).
   - Note: from now on 48 fails until 43f has run (E6 "no KitArt.Fx", and the E6 controls false because they need the real Fx_KillFx_Thunder). The order is 43f, then 48.
4. Optional idempotency proof: 43f again ("replaced 34"), then 48 again (same result).
5. No script changed, so the mirror is unchanged. Commit tools/kit/make_fx_filing.py, world/43f_file_fx.luau, world/48_kit_verify.luau, world/README.md and this report.
   - Rollback in Studio: `ServerStorage.KitArt.Fx:Destroy()` (nothing reads it while Theme.KitArt is off).
   - Rollback in the repo: revert that commit.

SPEC: none (the accepted spec is the Architecture path)

PRINCIPLES CHECK:
- 1 World first: PASS. Every template is an in-world effect: the ground ring and rising column at the kill spot, the ring and motes at the feet, the ribbon behind the runner, the crown, beam, confetti or fireworks on the winner, and the item effects on the hat or cape parts. No panel was added.
- 2 Show, don't tell: PASS. Each row is its approved picture: 37 painted textures and the emitter plans from the frozen manifests, unchanged. Card art is frame 0 of each effect's own signature texture (decision 13), chosen by frame cover so the card shows the object (Fireworks is the one faint card, issue #6).
- 3 Every action answers back: RISK. Kills, wins, wearing and running answer with motion and light (KillFx 13-18 live, WinFx 21-24, auras 8, items 5.3-12.9). There is still no sound: decision 16 waits for verified ids.
- 4 One clear goal: PASS. This step adds no goal text or instruction strip.
- 5 The fair is alive: PASS. The auras, star stream and item effects carry the budgets the town quotas were proven on (hub 108.22 of 120), so a crowd stays lit.
- 6 Players' words: PASS. No player copy is written. Names are kept on the rows and in Meta, not in the templates.
- 7 Phone first: RISK. Every template carries LowCount or LowRate, or the item × 0.5 rule, for the low-end half, and the per-row budgets equal the frozen ones. But the 8-player match texture bound (160.7 MB against 150, R1) is still unmeasured, and the emission-volume difference (issue #1) is unseen until the F captures.
- 8 Calm, kind and honest: PASS.
  - Every Emit is 40 or less (the largest is 14), and every effect's live total is 40 or less (the largest is 24).
  - FxFlashes is at most 2.8 a second (Static Crackle); Thunderclap is 1 flash per play.
  - The textures hold no gore, and no paid path, odds or timer is touched.
- 9 Test hooks never shape the UI: PASS. E6 and the generator read the templates by attributes and names. Nothing visible exists for a test.

HANDOFF:
- inline (build step 2; no Handoff out: was given): 34 templates, 0 moments wired here, 5 open questions (issues #1-#4 and #7)
- Fx_<Id> Folder <- KitArt.Init copies ServerStorage.KitArt.Fx to ReplicatedStorage.Assets.Fx.Cos while KitAssets.Enabled() : attributes are as follows | motion n/a | sound none (decision 16) | fx Assets.Fx.Cos.Fx_<Id>
  - KitKey = Name, KitFamily "Fx", KitSlot (DropTrail | KillFx | Aura | WinFx | ItemFx), KitStandIn false, and KitDigest (sha1 of the plan: texture keys, not ids).
  - FxSource is the manifest key (Kill_*, Win_*, Aura_*, Trail_*, Mythic_*, Legendary_*). FxAnchor is Spot | Feet | Trail | Item.
  - FxLive, FxQuiet, FxLow, FxLowQuiet and FxSeconds, plus FxFlashes (an extra: the most flashes in any one second of one play at full).
- Names <- every script that clones from a template : what is named how | motion n/a | sound none | fx n/a
  - An emitter, trail or beam is named after its texture key (Fx_Ring, Trail_Leaves, Beam_Light).
  - F0 attachments are <Texture>_<n> in manifest emitter order (Ring_1, Puff_2, ...); item attachments keep the manifests' names (Mythic_Orbit, Leg_Band, ...).
  - The children are only Attachments (direct children), ParticleEmitters (each under an Attachment, Enabled false), one Trail or one Beam.
- Frames <- CosmeticFx / WardrobeStage placing a template : each anchor's frame | motion n/a | sound none | fx n/a
  - Spot: the ground point, +Y up.
  - Feet: the feet, so on the root put each attachment at Position - (0, Theme.Fx.Cos.RootAboveFeet, 0).
  - Trail: the HumanoidRootPart.
  - Item: the named host part (attribute Parent: Shell or Row1..Row5).
  - Positions keep the manifests' x and z. Only Win_Fireworks has them (its 3 rockets and 3 bursts stand apart, as on the board); the spec's "(0, y, 0)" holds for every other row.
- Emitter attributes <- CosmeticFx (rates, bursts, LOD) : each slot's set | motion n/a | sound none | fx n/a
  - KillFx and WinFx are one-shots: EmitCount, EmitAt ("0", "0;0.15", "0.25;0.9" ...) and LowCount, with property Rate 0.
  - Aura and Trail_Void's stream are loops: Rate (= the Rate property) and LowRate.
  - ItemFx: RateFull (= the Rate property), RateQuiet (0 = off on quiet) and Role (Body | Accent | Signature | Detail).
- CosFx.TemplateLive <- CosFx (budgets) : the sums the Fx* numbers equal (within 0.011, proven offline) | motion n/a | sound none | fx n/a
  - Full = Σ (Rate or RateFull) × Lifetime.Max + Σ EmitCount × #EmitAt.
  - Quiet = loops at Rate (F0 rows carry no RateQuiet; Aura A's full equals its quiet), items at RateQuiet.
  - Low = LowRate, or RateFull × 0.5, + LowCount × #EmitAt.
  - LowQuiet = LowRate, or RateQuiet × 0.5.
  - FxSeconds: a one-shot's last emit plus its longest lifetime (Win_Beam 2.6). For loops, trails and items it is the longest lifetime, the time to age out after Enabled = false; the contract defined only one-shots.
- Card = true <- CosFx.CardImage (frame 0, tinted with the emitter's first colour) : the 16 Card emitters | motion n/a | sound none | fx n/a
  - Aura: Ember AuraRing #FF8A3A; Fireflies Mote #FFE27A; Frost Snow #FFFFFF; Leaves Leaf #E07A2E; Void AuraRing #B58CFF.
  - KillFx: Confetti Confetti #FF5A5A; Leaves Leaf #E07A2E; Poof Puff #FFFFFF; Pumpkin Puff #FF8A2A; Star Star #FFD25A; Thunder Bolt #BFF2FF.
  - WinFx: Beam Star #FFFFFF; Confetti Confetti #FF5A5A; Fireworks Spark #FF5A8A (its first burst); Gold Coin #FFFFFF; Starfall StarRing #FFE9A8.
- Animated = true <- CosFx.Validate : the 8 Animated emitters | motion n/a | sound none | fx n/a
  - The Mythic rows: Aura_Void AuraRing, KillFx_Star StarRing, WinFx_Starfall StarRing, Trail_Void Star.
  - The Mythic items' Signature emitters: FlameHalo Streak, PrismHalo Shard, Starfall Meteor, Void Streak.
  - None below Mythic. This is my reading of "each Mythic has exactly one", issue #7.
- Flash and Shape attributes <- nobody yet (Flash for CosFx.Validate) : extras on the emitters | motion n/a | sound none | fx n/a
  - Flash = 1 on the Thunderclap bolt (one flash per Emit) and on the 7 item twinkle or flare emitters (one flash per particle; their RateFull sums to each item's FxFlashes).
  - Shape and ShapeSize on 31 F0 emitters, and Aspect 0.3 on the bolt: the board's emission volumes and card aspect, read by nobody yet (issues #1 and #4).
- Trail <- Wear.AttachTrail (clone TrailA, TrailB and the Trail; never clone Stream) : the ribbon as built | motion n/a | sound none | fx n/a
  - TrailA is at (0, +W/2, 0.5) and TrailB at (0, -W/2, 0.5). W is 1.6 for Common and Uncommon, 1.8 Rare, 2.0 Epic, 2.2 Legendary and Mythic.
  - The Trail is named after its texture key. It runs from TrailA (Attachment0) to TrailB (Attachment1), with these properties:
    - the uploaded Texture, Wrap, TextureLength 4W, Lifetime by rarity (0.5/0.5/0.6/0.7/0.8/0.8);
    - WidthScale (0, 1) (1, 0.55) and Transparency (0, 0) (0.6, 0.2) (1, 1);
    - Color white, LightEmission per row, FaceCamera, MinLength 0.1, Enabled true.
  - Trail_Void also has Stream (0, 0, 0.5) with attribute Stream = true and Fx_Star (Rate 6, LowRate 0, Animated). That is CosmeticFx's client-only stream.
- Beam_Light <- CosmeticFx WinFx play : the light column, hidden at rest | motion: fade over FadeSeconds | sound none | fx Fx_WinFx_Beam
  - BeamBase (0, 0, 0) and BeamTop (0, 40, 0). Width0 3, Width1 1.5, LightEmission 0.8, FaceCamera, Wrap, TextureLength 8, TextureSpeed 0, Color white.
  - At rest it has Transparency 1 and Enabled false, plus attributes Fade (NumberSequence (0, 1) (0.08, 0.25) (0.6, 0.35) (1, 1)) and FadeSeconds 2.6.
  - To play it: enable it, then each Heartbeat set Transparency to one value, Fade at t / 2.6, the same along the whole beam (issue #3).
- Item attachments <- CosmeticFx item dress and orbit : the frames as built | motion: the orbit loop | sound none | fx Fx_Mythic_* and Fx_Legendary_*
  - Position = hosts-r2 partLocalPos, and Orientation (0, 180, 0) undoes the Slice 10 half turn. Mythic_Radiant is (-6, 180, 0): Meteor's Bottom tilt is baked in.
  - Each orbit attachment carries OrbitR, OrbitDegs, OrbitPlane ("XZ" / "XY") and Tilt:
    - FlameHalo Mythic_Orbit 1 / 120 / XZ / 80;
    - PrismHalo Mythic_Orbit 1 / 65 / XZ / 32;
    - Void Mythic_Orbit 1.5 / -50 / XY / 0;
    - Crown Leg_Band 0.86 / 140 / XZ / 0 (its orbit "is the idea").
- KitArt.fxFaults <- KitArt.Validate : what to allow | motion n/a | sound none | fx n/a
  - The templates meet the spec's contract as written. Allow these extra attributes: FxFlashes, Flash, Shape, ShapeSize, Aspect, Stream, and on the Beam Fade and FadeSeconds.
- CosFx.Validate <- CosFx : what already holds | motion n/a | sound none | fx n/a
  - LightEmission is at or under the glow step: the 54 F0 emitters by rarity, and the items by tier (Legendary at most 0.8, Mythic at most 1).
  - Each of the 8 Mythic templates has exactly one Animated emitter.
  - Every EmitCount is 40 or less, and FxLive is 40 or less (the largest is 24).
  - FxFlashes is 3 or less, and the trail width and length rules hold.
- KillFx placing <- CosmeticFx one-shot : see issue #2 before writing it | motion n/a | sound none | fx Fx_KillFx_*

ISSUES:
#1 [MEDIUM]: Emission volumes from the board are not drawn by Attachment emitters
Location: world/43f_file_fx.luau, the 31 F0 emitters with attribute Shape (Aura motes and snow, confetti, leaves, sparks, the WinFx showers)
Expected: what the board showed. render_fx_board spawned these particles in volumes: a sphere of 0.4-2.4 studs, a disc up to 8, a ring of 3.8, cylinders up to 4.4 x 5.   Actual: as far as I know, a ParticleEmitter on an Attachment emits from the attachment's point (Shape takes its size from a parent part), and roblox_props, the spec's one source, has no Shape row. So the templates emit from points: the Fireflies motes leave from one spot at the feet, not from a 4.4-stud cylinder round the body.
Impact: auras and win showers may look thinner and more clumped than the frames Aiden approved.
Fix: architect / Game Master: judge it at F captures 3-4 against the board. The data is kept on each emitter (Shape, ShapeSize), so a lever needs no regeneration. The lever is a client-made invisible anchor part sized ShapeSize with the emitter's Shape for the few rows that need it (Aura_Fireflies, Aura_Frost, Win_Confetti, Win_Starfall), or accept points.

#2 [MEDIUM]: The KillFx holder in the spec nests Attachments under an Attachment
Location: roblox-architect-slice11-vfx.md "Client: CosmeticFx", One-shots: "an Attachment CosFx_Kill_<n> under workspace.Terrain ... with the template's emitter Attachments cloned under it"
Expected: each emitter sits at the spot plus its template Position.   Actual: as I understand the engine, an Attachment gets a world position only under a BasePart or Terrain, so attachments cloned under another Attachment would not draw.
Impact: KillFx could play nothing while every server-side check passes.
Fix: luau-scripter: clone each template Attachment directly under workspace.Terrain, named CosFx_Kill_<n>_<name>, with CFrame = CFrame.new(spot) * template.CFrame. Destroy them together at FxSeconds + 0.2. Prove it in C134 KillClient, and have the architect amend the line.

#3 [LOW]: Win_Beam's Transparency is a time curve, not a length curve
Location: spec Template contract "Win_Beam ... Transparency (0, 1) (0.08, 0.25) (0.6, 0.35) (1, 1), for 2.6 s"; fx-manifest beams.Win_Beam; render_fx_board.beam()
Expected: the board's beam, one transparency along the whole column that rises to 0.25 by 0.2 s and fades out by 2.6 s.   Actual: read literally, the line would set Beam.Transparency, which varies along the beam's length.
Impact: a literal wiring would show a beam that is clear at its foot and fades up its length, and never fades out.
Fix: luau-scripter: play the Fade attribute over FadeSeconds as in HANDOFF. The template ships hidden (Transparency 1, Enabled false).

#4 [LOW]: Thunderclap's bolt aspect 0.3 has no exact Roblox property
Location: Fx_KillFx_Thunder.Bolt_1.Fx_Bolt (attribute Aspect 0.3)
Expected: the board's bolt card, 0.3 as wide as it is tall (F capture 2: "a tall card that flashes once").   Actual: the card is square at Size 10. Squash's curve is not documented, so no value was guessed.
Impact: the bolt may read wider than on the board.
Fix: Game Master at F capture 2. The lever is a Squash NumberSequence on that emitter, one generator row, with no texture or frozen-tier change (the R2 SizeScale precedent).

#5 [LOW]: Both chunks sit just under the one-call transport limit
Location: world/43f_file_fx.luau (43,227 bytes), world/48_kit_verify.luau (43,235 bytes); the limit is 44,000
Expected: room for a few more rows.   Actual: 773 and 765 bytes spare.
Impact: a Slice 12 row or two would push either chunk onto the 49 route. The generator prints the parts when that happens.
Fix: Game Master / architect: when Slice 12 adds rows, move E6 to its own read-only chunk (48f), or let 43f go by the 49 route.

#6 [LOW]: Fireworks' card is a faint frame
Location: Fx_WinFx_Fireworks Spark_4 (Card), frame 0 of Fx_Spark (8.5% alpha cover against 31% at frame 6)
Expected: a card that reads at a glance.   Actual: the row has only spark emitters, and decision 13 fixes frame 0.
Impact: the Fireworks card in the dressing room is a small dot until Slice 12's atlas cells arrive.
Fix: architect (Slice 12): an atlas cell Cos_WinFx_Fireworks, or a CardFrame attribute (frame 6) read by CosFx.CardImage.

#7 [LOW]: Animated on the Mythic item effects is my reading
Location: Fx_Mythic_* Signature emitters (Animated = true); the spec's "each Mythic has exactly one with Animated = true"
Expected: one rule that CosFx.Validate and these templates share.   Actual: the F0 rule (check_rules) covers Mythic-rarity rows. I also marked each Mythic item's signature emitter (the orbit or meteor element), and none on Legendary.
Impact: none if Validate applies the rule to rows only. If it applies it to every Mythic template, this already passes.
Fix: luau-scripter: apply "one Animated on each Mythic, none below" to KitSlot ~= "ItemFx" rows by rarity and to ItemFx by Tier; both pass as built.

Not done (optional, step 1 issue #2): the `--hosts-r2 mythic|legendary` check mode in make_fx_tex.py. It was skipped because it would grow a Blender-only, frozen-tier tool in this step. The scratch derive_hosts_r2.py from step 1 still proves both hosts-r2 files.

WAITING ON AIDEN:
- None new.
- Still open, and unchanged by this step:
  - studio_ui: the Slice 11 session (about 90 minutes, display awake);
  - studio_ui: the save after review;
  - studio_ui: the F review page, with its three Mythic calls and the crowd limits;
  - live_publish: ask 53, widened to the three new Equipped fields;
  - pricing: Slice 12's pool table, F0 questions 4 and 5.

READY FOR REVIEW
