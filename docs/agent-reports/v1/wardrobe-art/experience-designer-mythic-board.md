=== EXPERIENCE REPORT ===
Run: voxelwars Release 2 "Wardrobe" Mythic effects (one themed particle effect on each Mythic hat and cape), round 2 after the Game Master's review
Studio: none (board; offline Blender renders only)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/experience-designer-mythic-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md; Part B Slices 10-11 of C:/Users/aiden/.claude/plans/typed-imagining-dragon.md; reports/v1/wardrobe-art/f0-spec.md (effects slots, particle caps) and w0-spec.md (wearables, section 11)
Mode: board

SUMMARY: The rework is done within the same particle budgets. Each of the four Mythic effects now has one large, soft body that fills its space (1.6-1.9 live particles each); the small particles ride in and round it:
- Ember Spiral: a heat plume (a haze, not a fire);
- Prism Rays: a corona of split light;
- Meteor Shower: a band of night sky across the shoulders;
- Starwell: the well, its size kept.

Every envelope is now measured and gated in check_mythic_rules, and the "about a head and a half" captions are true:
- the hats reach 1.5-2.0 studs above the hat's top and 1.6-2.1 head widths wide;
- the capes rise 0.8-1.6 above the shoulders and 1.8-2.1 out from the spine (the arms end at 1.5).

The quiet tier keeps the body. The far shots are now a phone's own 844×390 frame from 30 studs. There, Prism Rays reads clearly, Ember Spiral and Starwell read, and Meteor Shower reads only partly. All checks PASS in both F0 directions, and F0 is untouched.

ROUND 2 CHANGES (the Game Master's six items):
1. Envelope.
   - New `mythic_envelope`: per emitter, 48 spawns × 6 ages in the rest pose. Each particle is drawn to where its texture's alpha times its opacity is at least 0.12, measured from the B-look files.
   - New `ENVELOPE` limits:
     - hat body: 1.45-2.3 studs above the hat's top, 1.5-2.2 head widths (the head is 1.5 studs); furthest particle at most 2.6 above and 3.4 heads wide;
     - cape body: 0.75-1.7 above the torso's top, 1.7-2.3 out from the spine; furthest particle at most 2.2 above and 3.0 out.
   - Results:
     - Ember Spiral: body 2.01 above, 1.58 heads; reach 2.07 above, 2.32 heads.
     - Prism Rays: body 1.53 above, 2.08 heads (the hat itself is 1.5); reach 1.55 above, 3.22 heads.
     - Meteor Shower: body 1.58 above the shoulders, 2.14 out; reach 2.75 out.
     - Starwell: body 0.76 above, 1.77 out.
     All PASS.
2. One body per effect, and check_mythic_rules gates it: exactly one, at least 3 studs, at most 2 live, quiet rate equal to its full rate.
   - Fx_HeatPlume (new, 256): a tall gold-to-peach haze with heat ripples and warm specks, no flame tongues. Rate 0.6 × 3.2 s, size 3.6-4.2, ZOffset -0.8.
   - Fx_Corona (new, 256): a wide soft ring coloured by radius, violet inside to rose outside, behind the head. Rate 0.45 × 4 s, size 3.3-3.8, ZOffset -1.
   - Fx_Nebula (new, 256): a wide, flat band of night sky behind the shoulders, its wings past the arms. Rate 0.45 × 4 s, size 4.8-5.3, ZOffset -0.6.
   - Starwell's Fx_Swirl: kept at its size (4.0-4.6), moved up 0.6 studs, arms a little longer.
   - The small particles grew where it reads better: embers 1.3, rays 1.25, meteors 1.3. They also reach further: the corkscrew widens, the meteors fan 32° from a radiant behind the head, and the rays fly further out.
   - Fx_HeatGlow is retired; its two files moved to the scratchpad.
3. Quiet tier: the body at its full rate, plus a trickle of the signature particle. Quiet totals: 4.12 / 3.6 / 3.72 / 3.95.
4. Far shot:
   - the phone's own frame: 844×390 at Roblox's default 70° vertical view from 30 studs (9.3 px a stud), beside two plain players;
   - the box around the players, enlarged 3× pixel for pixel (nearest, no new detail);
   - an honest "Does it read?" line per effect.
5. Originality:
   - no fire pillar or flame plume (the heat is a ripple haze with no tongues);
   - no light streaming up from the hat (the corona is a ring, coloured by radius, behind the head);
   - no cloud over the head (the band lies across the shoulders).
6. Re-checked:
   - Mythic rules PASS; caps A and B PASS.
   - F0 untouched: a scratch rerun gives 50/50 identical pixel and file sha1s, equal effect rows, and seam, capsA, capsB and rules PASS.
   - The 55/55 sha1 baseline still matches.
   - The F0 board is untouched.
   - All four effects were re-rendered, Prism Halo from the pinned copy; the board and the spec are rewritten.

Two simulator faults found and fixed while doing this (render_fx_board.py Mythic mode only; F0's simulator is untouched):
- Spawn times were randomly jittered. Roblox emits at a steady interval, and the jitter left 4 s gaps in slow body emitters. Now: a steady interval with one random phase per emitter.
- A Rotation range set together with RotSpeed was replaced by a random 0-360. The band and the plume were drawn at random tilts. roblox_props had the same slip and is fixed too.

BOARD: (board only)
- File: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/mythic-board/index.html   Frames: 228 rendered (per item: 15 stills plus a 42-frame clip; 29 media files, 1.80 MB in all, the largest 122 KB, MP4s 68-84 KB, H.264 High 4:2:0)   Directions: single (the look follows Aiden's F0 pick: every texture is drawn in both looks; the board shows B with an A strip per item)
- Page rules, as before:
  - `<title>Wardrobe Mythic Effects</title>`, dark only, tokens on :root, Google Fonts only, no script.
  - `<video autoplay loop muted playsinline>`.
  - Checked at 375 px in an iframe: no page-level horizontal scroll, strips scroll in their own boxes at 190 px, 25/25 images decode.
  - The Game Master still has to publish it as an Artifact.
- Top:
  - the offline note;
  - "What changed since round 1";
  - "What you are approving": each effect, the match rule, the two-Mythic rule, the names;
  - "How they show".
- Per item, a size line ("Size: … Particles: … Textures: …"), then:
  - the MP4;
  - the loop strip (6 frames, 0.4 s apart);
  - a look-A strip (3 frames);
  - views: no effect, hub front or back, hub 3/4, walking;
  - the phone frame and its 3× enlargement, with a "Does it read?" line;
  - the quiet-tier match frame.
- Ember Spiral (Brawler): the heat stands over the hat while the embers corkscrew through it. Phone read: yes. The embers and the glowing crown read at once; the heat is faint on the warm hall wall.
- Prism Rays (Medic): the corona shows as an arch of colour over the crown, with rays splaying out. Phone read: yes, the clearest of the four.
- Meteor Shower (Scout): the band of sky glows on both shoulders and stars fall out of it, down and past the cape. Phone read: partly. A violet glow on the shoulders and streaks on the cape show; it is the weakest, because the body hides the band's middle.
- Starwell (Knight): the well curls out beside the cape and above the shoulder, with the motes drawn in. Phone read: yes, a violet arc beside the cape.
- Then:
  - the eight new textures in both looks;
  - a size-and-particles table;
  - the caps table and why the rule changed;
  - what stays the same;
  - the open questions (4 for Aiden, 3 for the architect);
  - what the F captures must prove (11 items, overdraw now included).

DIRECTIONS: (board only)
- Single. The real choices are per effect (yes or change), the match rule and the two-Mythic rule. The look (A or B) is F0's choice, and every Mythic texture exists in both.

CHOICES FOR AIDEN: (board only)
- Each effect: yes | what to change (Ember Spiral, Prism Rays, Meteor Shower, Starwell).
- Matches: quiet tier, the body plus a trickle, on you and the nearest wearer, paused during the WinFx (proposed) | full tier, which needs the match cap raised to about 106.
- Two Mythic items at once: the hat's effect plays (proposed) | a "Show effect: hat / cape" switch in the dressing room.
- Names: keep them | rename.

ROWS ADDED: (the tools extended, not rewritten; F0 code paths unchanged)
- tools/kit/make_fx_tex.py, the "Mythic effects" section plus a `--mythic` branch in main():
  - MYTHIC_PARTICLES: 8 textures × 2 looks, under art/kit/fx/mythic/<crisp|soft>/flipbooks/:
    - Fx_HeatPlume, Fx_Corona, Fx_Nebula and Fx_Swirl (256 sprites);
    - Fx_Streak and Fx_Shard (Grid2x2 256);
    - Fx_Caustic and Fx_Meteor (128 sprites).
    1.63 MB uncompressed per look; files 138 KB (A) and 406 KB (B). F0's Fx_Spark, Fx_Star and Fx_Mote are reused by key.
  - MYTHIC: 4 effect rows with attachments and emitters, each emitter with a role of body, signature or detail.
  - MYTHIC_RULES: "likely" and "chosen".
  - Functions: mythic_live, content_fractions, mythic_envelope, check_mythic_rules (now with the body and envelope gates), check_caps_mythic (it calls F0's check_caps unchanged), roblox_props, mythic_main.
  - Outputs: mythic-manifest.json (each emitter as ParticleEmitter properties, plus the envelopes), mythic-checks.json (envelopes and content fractions included), mythic-contact.png.
- tools/kit/render_fx_board.py, the "Mythic mode" section plus a `--mythic` branch in main():
  - Hosts: FBX import, checked against the manifest box (0.000 off for all four), with cape rows hinged by make_wear.hinge's law.
  - MythicCast: a worn hat replaces the class's Head gear; the Prism `_Spin` mesh turns by time.
  - Wearer, MythicEmitter (orbit, LockedToPart, VelocityInheritance, a steady spawn interval) and MythicDraw (VelocityParallel cards).
  - The phone far shot: PHONE 844×390, PHONE_FOV 70, a 3× nearest crop.
  - make_mp4: a VSE image strip to FFMPEG H.264, headless.
- Hosts pinned in art/kit/fx/mythic/hosts/:
  - round 1 for Flame Halo, Starfall and Void;
  - W1_Hat_PrismHalo from the wearables run of 22:14, as wear-hats-r2.fbx, wear_hats_2-r2.png and wear-hats-manifest-r2.json;
  - hosts-manifest.json records each file's sha1 and source.

LIVE PARTICLES (per effect; low-end halves every rate; no bursts):
- Ember Spiral: full 12.87, quiet 4.12; low-end 6.44 / 2.06. One orbit loop. Twinkles 1.5/s.
- Prism Rays: full 12.2, quiet 3.6; low-end 6.1 / 1.8. One orbit loop. Twinkles 2.0/s.
- Meteor Shower: full 11.4, quiet 3.72; low-end 5.7 / 1.86. No loop. Twinkles 2.4/s.
- Starwell: full 11.5, quiet 3.95; low-end 5.75 / 1.98. One orbit loop.
- Budgets held: at most 13.5 full and 4.5 quiet; a body of at most 2 live and at least 3 studs; at most 1 loop; no flash over 3/s; LightEmission within the Mythic step (the dark well at 0). Faults: 0.

CAPS (check_caps_mythic; worst case of 6 wearers in view, all on Ember Spiral at 12.87 full / 4.12 quiet; caps 120 hub / 80 match, half on low-end):
- Chosen rule, F0 direction A:
  - hub floor 108.22 / 120 (low-end 39.18 / 60) PASS;
  - dressing room 66.87 (33.45) PASS;
  - match fighting 70.24 / 80 (22.12 / 40) PASS;
  - match win 67.0 (24.0) PASS, with Mythic paused.
- Chosen rule, F0 direction B:
  - hub floor 117.22 (39.18) PASS;
  - dressing room 70.87 (34.45) PASS;
  - match fighting 76.24 (24.12) PASS;
  - match win 74.0 (25.0) PASS.
- Information only: F0's own hub sum plus Mythic is 151.22 (A) and 159.22 (B). The dressing-room pause removes that case.
- The brief's likely rule FAILS:
  - A: hub 159.97, fighting 100.61, win 105.61;
  - B: 167.97, 106.61 and 112.61.
- F0's own checks: capsA PASS, capsB PASS, rules PASS.

F0 UNTOUCHED: yes.
- A scratch rerun of F0 mode on the final code reproduces all 50 textures with identical pixelSha1 and fileSha1, equal effect and trail rows, equal caps JSON, and seam, capsA, capsB and rules all PASS.
- All 55 F0 files on disk match the pre-run sha1 baseline.
- mythic_main re-proves fx-manifest.json's file sha1s on every run ("f0Textures: UNCHANGED").
- 0 files in the F0 board are newer than the start of this run.

RULES CHOSEN:
- Match: quiet tier on you and the nearest wearer within 60 studs, off beyond. Every Mythic effect pauses while a WinFx plays.
- Hub: full on you and the nearest wearer within 60 studs; quiet on the other wearers in view; off beyond 60.
- Dressing room: while it is open, auras and Mythic effects outside it pause; the clone plays yours in full.
- Two Mythic items: one effect a player, and the hat's wins. Two full effects would double that player's share of every cap; a hat's effect reads from every side; the cape keeps its glow and its own moving part.

PRISM HALO: rendered, from the pinned copy of W1_Hat_PrismHalo (the wearables run of 22:14). Its `_Spin` crystals turn at the recipe's 18 s a turn in the frames.

SPEC: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/mythic-fx-spec.md (rewritten for round 2: envelopes, body rows, the quiet tier, the new caps, the textures, the F capture list)

PRINCIPLES CHECK:
- 1 World first: PASS — every effect lives on the hat or cape in the world, and the dressing room plays it on the clone. No panel is added; the slot is one line on the item card.
- 2 Show, don't tell: PASS — each effect is its item's theme in pictures (the heat over a flame ring, light split by crystals, a starry sky the meteors fall from, stars drawn into a void). The board shows each on the real model, with and without its effect.
- 3 Every action answers back: RISK — wearing the item fades its body in and plays a themed equip chime. The sound keys are suggestions without ids, and the Game Master verifies Roblox-authored audio.
- 4 One clear goal: PASS — no on-screen text is added. Match effects are the quiet tier and pause for the WinFx.
- 5 The fair is alive: PASS — Mythic wearers carry large, slow, constant motion in the hub. The LOD keeps 6 wearers showing within the cosmetic cap.
- 6 Players' words: PASS — the slot is "Mythic effect" and the names are player words. Numbers appear only on Aiden's board and in the spec.
- 7 Phone first: RISK — the board reads at 375 px (checked). At 30 studs on a phone's own frame, Prism Rays reads clearly, Ember Spiral and Starwell read, and Meteor Shower only partly. Unproven until the F Studio captures.
- 8 Calm, kind and honest: PASS — each effect is fixed to its item (no random roll), there is no flashing (at most 2.4 twinkles a second), and nothing is scary. The bodies are see-through and sit behind the head or the body.
- 9 Test hooks never shape the UI: PASS — no UI is built. The tiers run off the emitter attributes RateFull, RateQuiet and Role and stable attachment Names (Mythic_Orbit, Mythic_Plume, Mythic_Corona, Mythic_Sky, Mythic_Well…).

HANDOFF:
- none (board)

ISSUES:
- #1 [MEDIUM]: Meteor Shower reads only partly from 30 studs
  - Location: Mythic_Starfall's Mythic_Sky body (Fx_Nebula), board phone frames.
  - Expected: it reads across the hub. Actual: on the phone frame, a violet glow on both shoulders and streaks on the cape. The body hides the middle of the band from straight behind.
  - Impact: the weakest of the four at a distance.
  - Fix: experience-designer at the F Studio captures — if it does not read, raise the band's LightEmission (0.35 toward 0.6) or its opacity (Transparency 0.22 toward 0.12). The envelope and the caps are unchanged.
- #2 [MEDIUM]: Ember Spiral's heat is faint on the warm hall
  - Location: Mythic_FlameHalo's heat plume body.
  - Expected: the heat reads at 30 studs. Actual: the embers and the crown read, but the gold-peach haze is faint on the #EFCE6F wall. It reads over the arena.
  - Fix: experience-designer at the F captures — raise the plume's LightEmission (0.5 toward 0.7) if needed.
- #3 [MEDIUM]: The hub cap depends on the dressing-room pause
  - Location: the spec, sections 6-7.
  - Without the pause, F0's hub sum plus Mythic is 151.2 (A) and 159.2 (B) of 120.
  - Fix: architect — confirm the pause, or raise the hub's cosmetic cap to about 160 (F0 open question 6).
- #4 [MEDIUM]: Full-tier effects do not fit in matches
  - Location: the likely rule.
  - It reaches 100.6-112.6 of 80, so matches get the quiet tier: the body stays and the small particles trickle.
  - Fix: Aiden (board question 2), then the architect.
- #5 [MEDIUM]: Overdraw from the large see-through bodies is unmeasured
  - Location: the four body emitters (3.3-5.3 studs, 1.6-1.9 live each).
  - Expected: 60 fps on a mid phone with 6 wearers. Actual: not measurable offline.
  - Fix: experience-designer at the F captures (spec section 9 item 8) — if it costs too much, shrink the bodies by 20% or lower their rate on the quiet tier.
- #6 [LOW]: Meteor Shower passes under the cape at a full run
  - The stars locked to Row3 fall under the lower rows when the hem swings 50° (match frame).
  - Fix: experience-designer at the F captures — move the radiant to Row4 or narrow the fan.
- #7 [LOW]: Particle behaviour assumed before Studio
  - Assumed: Attachment emitters emit from a point; VelocityParallel leads with the texture's top; LockedToPart follows a hinged row; the bodies' ZOffset sits behind without cutting through; F0's Size scale.
  - Fix: experience-designer (F build and captures) — property fixes only.
- #8 [LOW]: The hosts are pinned copies
  - Flame Halo's round-2 export moved its UV cell (same geometry). Prism Halo is its first build (22:14). The capes' Row1-Row5 export does not exist yet.
  - Fix: experience-designer — re-run `make_fx_tex --mythic all` and `render_fx_board --mythic all` on fresh copies when the W finals land.
- #9 [LOW]: Large regenerable files sit beside the art
  - Location: art/kit/fx/mythic/board/ (43 MB of PNG frames and strips) and hosts/ (9.4 MB of copies).
  - Fix: Game Master — commit the two tools, art/kit/fx/mythic/{crisp,soft,mythic-*.json,mythic-contact.png}, hosts/hosts-manifest.json and the board folder (1.8 MB). Leave mythic/board/ uncommitted or git-ignored. Nothing was committed or stashed.

WAITING ON AIDEN:
- None of the formal gates (questionnaire, pricing, spending, studio_ui). The board's four answers (each effect, the match rule, the two-Mythic rule, the names) are his design gate, listed under CHOICES FOR AIDEN.

READY FOR REVIEW
