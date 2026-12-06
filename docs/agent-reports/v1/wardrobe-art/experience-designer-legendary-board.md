=== EXPERIENCE REPORT ===
Run: voxelwars Release 2 "Wardrobe" Legendary effects, round 3: Lantern Drift finished on the exported Ember Lantern Crown
Studio: none (board; offline Blender renders only)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/experience-designer-legendary-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md; Part B Slices 10-11 of C:/Users/aiden/.claude/plans/typed-imagining-dragon.md; reports/v1/wardrobe-art/legendary-fx-brief.md, mythic-fx-spec.md, f0-spec.md, w0-spec.md
Mode: board

SUMMARY: All four Legendary effects are now rendered on their real items. Lantern Drift is measured on the exported W1_Hat_EmberLanternCrown, passes the same Legendary rules (full 5.32, quiet 1.9; 0.86 studs above the hat's top, 1.25 head widths; 4-6 visible particles in every frame with the effect on) and has the same media set as the other three, beside Flame Halo (Ember Spiral).
- The caps are unchanged: the worst mix is still all-Mythic.
- Mythic and F0 are proven unchanged.
- Gilded Gleam, Firefeathers and Static Crackle are byte-identical: their textures, frames, board media, manifest rows, rule results and envelopes all match the previous round.

ROUND 3 (the Game Master's four steps):
1. Host:
   - Copied into art/kit/fx/legendary/hosts/, cmp-equal to their sources:
     - art/kit/wear/hats/items/W1_Hat_EmberLanternCrown.fbx and .png;
     - the new wearables manifest, as wear-hats-manifest-0004.json.
   - hosts-manifest.json has a new entry pointing at the per-item files. On import the piece size is 1.9077 × 0.8376 × 1.9077 with its centre at (0, 0.1412, 0), 0.000 off the manifest. The meshes are the base and `_Glow`.
   - The older wear-hats.fbx (22:14) that Gilded Gleam renders from is untouched.
   - Measured on the model:
     - the crown's top is 0.56 above the seat;
     - the four lanterns stand at the corners (about ±0.81, ±0.81);
     - their glass runs 0.05-0.32 above the seat, and the ember cores sit at 0.17.
   - Attachments re-set from those measurements:
     - Leg_Lanterns (0, 0.45, 0) → (0, 0.4, 0);
     - Leg_Glass (0, 0.2, 0) → (0, 0.17, 0), at the ember-core height;
     - Leg_Light (0, 0.75, 0) → (0, 0.62, 0), just over the crown.
   - The provisional envelope is gone: PROVISIONAL_HOSTS is {} and pendingHosts is [].
2. `make_fx_tex --legendary all` rerun: everything passes.
   - legendaryRules PASS, 0 faults; caps A and B PASS (the "wide" rule still FAILS in both directions, as before).
   - Tuning to land inside the hat envelope (0.7-1.05 above, 1.15-1.65 heads) on the real crown:
     - lanterns: size peak 0.5 → 0.8, speed 0.55-0.75 → 0.45-0.65, Accel Y 0.08 → 0.06;
     - glass winks: speed 1.4-1.8 → 3.0-3.4, SpreadAngle 180 → 85, Drag 3 → 2.5.
     The first measured pass came out at 1.16 heads, on the floor.
   - The accent is unchanged: Fx_Glow, 1.85 studs = 0.44 of Ember Spiral's 4.2 plume, with LightEmission 0.35 against the plume's 0.5.
3. Rendered with `render_fx_board --legendary Legendary_EmberLantern` (renderer unchanged). The media set matches the other three:
   - a clip (60 KB H.264) beside Ember Spiral's;
   - the loop strip over Ember Spiral's loop;
   - the A strip and the views;
   - the phone's 844×390 frame and its 3× zoom;
   - the 30-stud Legendary-against-Mythic pair;
   - the match frame and visible-particle counts.
4. Board, spec section 11 and this report updated (details below).

BOARD: (board only)
- File: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/legendary-board/index.html (same path; the Game Master republishes from it)   Frames: 230 rendered (4 items × 15 stills + a 42-frame clip, plus 2 for the tier row); 42 media files, 2.67 MB in all, the largest 122 KB (a Mythic loop copy); Legendary MP4s 57-67 KB (H.264); the 12 approved Mythic files copied byte for byte (cmp-equal to mythic-board/img)   Directions: single
- Lantern Drift block:
  - "picture pending" and the provisional numbers are removed.
  - It now has the clip pair beside Ember Spiral, its loop over Ember Spiral's loop, the A strip, the views, the phone frame and its 3× zoom, the 30-stud pair, a "Does it read?" line and the match frame.
  - Numbers line: 0.9 studs above the crown, 1.25 head widths (the crown itself is 1.27); particles 5.3 / 1.9 full and quiet, 2.7 / 1.0 low-end; 4-6 visible a frame in the loop and 4 in the views.
- The size and particles table row is now "0.9 above the crown, 1.25 heads wide | 5.3 / 1.9 | 0.48, 0.45, 0.44 | 4-6".
- The architect's re-measure question is removed. F capture item 3 now says to check in Studio that the lanterns rise from among the four lanterns and the glass winks land near them.
- Page checks:
  - Checked at 375 px in an iframe: no page-level horizontal scroll (356 of 371 px), 38 image elements (34 files) decode, 8 clips.
  - Every `src` resolves, and no file in img/ is unused.
  - `<title>Wardrobe Legendary Effects</title>`, dark only, Google Fonts only, no script.
  - The check file was moved out of the board folder to the scratchpad.
- Unchanged: the top (the offline note, "What you said", "Since the first draft", "What you are approving", "The tier at a glance"), the tier row, the other three blocks, the textures, the caps, what stays the same, and the open questions 1-4.

VISIBLE EFFECT PARTICLES A FRAME (counted by the renderer; "no effect" frames are 0 by design):
- Gilded Gleam: loop 5, 6, 5, 6, 5, 5; A strip 5, 5, 5; views 5, 5, 4; phone frame 6; match (quiet, two wearers) 2.
- Lantern Drift: loop 5, 4, 6, 4, 5, 4; A strip 5, 6, 5; views 4, 4, 4; phone frame 4; match 2.
- Firefeathers: loop 5, 5, 3, 5, 5, 5; A strip 5, 3, 5; views 4, 4, 3; phone frame 5; match 2.
- Static Crackle: loop 6, 5, 4, 6, 6, 6; A strip 6, 4, 6; views 4, 4, 3; phone frame 6; match 2.
- Tier row, the Legendary frame: 4.
- The match frames are the quiet tier (at most 2 live a wearer), so they show 2 between the two near wearers.

"DOES IT READ?" (honest, on the phone's own pixels from 30 studs):
- Gilded Gleam: yes, as a small effect. The crown is lit gold with sparkles over it.
- Lantern Drift: as a small effect. The crown wears a warm glow with a lantern light or two over it. At that size the lanterns read as warm lights rather than lantern shapes, and warm amber on the hub's warm walls is low contrast.
- Firefeathers: as a small effect. A warm flare and a feather at the lower cape; orange on the orange cape is the hardest contrast.
- Static Crackle: as a small effect. The bolt glows pale blue and a spark shows.
- All four read clearly up close and at 15 studs. In Lantern Drift's views the little lit lanterns lift off the crown, and when walking they drift away behind. Each Mythic counterpart is plainly bigger at 30 studs, on the board side by side.

DIRECTIONS: (board only)
- Single: the real choices are each effect, the LOD rule and the names.

CHOICES FOR AIDEN: (board only)
- Each Legendary effect: yes | what to change (Gilded Gleam, Lantern Drift, Firefeathers, Static Crackle).
- Legendary LOD: the same rule and ranking as Mythic (proposed) | Legendary full on everyone. The latter fails: match fighting 81.7 (A) and 87.7 (B) of 80, and B's hub 124.5 of 120.
- Names: keep | rename.

LIVE PARTICLES AND ENVELOPES (low-end halves every rate):
- Gilded Gleam:
  - full 5.87, quiet 1.7; low-end 2.93 / 0.85;
  - 0.73 above the hat's top, 1.60 heads;
  - share of Mythic: height 0.40, width 0.58, particles 0.49.
- Lantern Drift (measured on the built crown):
  - full 5.32, quiet 1.9; low-end 2.66 / 0.95;
  - 0.86 above the hat's top (the hat's top is 0.56 above the seat), 1.88 studs = 1.25 heads;
  - share: 0.48, 0.45, 0.44.
- Firefeathers:
  - full 5.95, quiet 1.91; low-end 2.97 / 0.95;
  - nothing above the shoulders, 1.32 out, 3.49 down;
  - share: 0, 0.58, 0.50.
- Static Crackle:
  - full 5.92, quiet 1.5; low-end 2.96 / 0.75;
  - 0.54 above the shoulders, 1.38 out, 2.85 down;
  - share: 0.46, 0.61, 0.49.
- Flashes a second: Gleam 2.5, Lantern winks 1.2, Phoenix sparks 1.5, Static sparks 2.8 (all ≤ 3).
- Rule faults: 0.
- New textures: 6 × 2 looks (Fx_Gleam, Fx_SkyLantern, Fx_Feather, Fx_Arc, Fx_Glow, Fx_Sheen), byte-identical to the previous round. 960 KB uncompressed per look; files 59 KB (A) and 183 KB (B). F0's Fx_Spark and Fx_Mote are reused; no Mythic texture is reused.

CAPS (check_caps_tiers; the worst mix of Mythic and Legendary wearers; Ember Spiral at 12.87 / 4.12 and Firefeathers at 5.95 / 1.91 stand in). All unchanged by Lantern Drift, which is lighter than Firefeathers:
- Chosen rule, F0 direction A:
  - hub floor 108.22 / 120 (low-end 39.18 / 60);
  - dressing room 66.87 (33.45);
  - match fighting 70.24 / 80 (22.12 / 40);
  - match win 67.0 (24.0).
  All PASS.
- Chosen rule, F0 direction B:
  - hub floor 117.22 (39.18);
  - dressing room 70.87 (34.45);
  - match fighting 76.24 (24.12);
  - match win 74.0 (25.0).
  All PASS.
- These equal the Mythic-only numbers: the worst mix is still all-Mythic.
- "Wide" rule:
  - A: hub floor 115.54 PASS, match fighting 81.7 FAIL;
  - B: hub floor 124.54 FAIL, match fighting 87.7 FAIL.
- 8-player match, everyone Legendary:
  - under the chosen rule: 65.82 (A) and 71.82 (B), 3.82 live in effects, which fits 80;
  - no LOD (all 8 in full, 47.6 live): 109.6 (A) and 115.6 (B), over;
  - everyone Mythic with no LOD: 164.96 and 170.96.

RULES CHOSEN:
- Legendary LOD: the Mythic rule and one shared ranking:
  - hub: full on you and the nearest wearer, quiet on the rest in view;
  - match: quiet on you and the nearest wearer, off beyond;
  - off beyond 60 studs;
  - paused for the WinFx and the dressing room.
- The quiet tier keeps the accent and a trickle of the signature particles (≤ 2 live).
- One effect a player: Mythic over Legendary, then the hat over the cape.
- Why:
  - a Legendary is lighter than a Mythic at every tier, so mixing never raises the worst case;
  - it is one helper and one rule;
  - the step stays visible in matches.

UNCHANGED, PROVED THIS ROUND:
- Mythic:
  - A scratch `--mythic all` rerun on the final code: mythic-checks.json rules, caps, envelope and summary equal; all 16 textures equal; the effect rows equal.
  - Baselines: the Mythic files 43/43, the Mythic board 30/30, the approved q frames 4/4.
- F0:
  - A scratch rerun: 50/50 texture sha1s, effect rows and checks equal; seam, capsA, capsB and rules PASS.
  - Baselines: the F0 files 55/55, the F0 board 57/57.
  - legendary_main reports "f0AndMythicTextures: UNCHANGED, mythicChecks: UNCHANGED".
- Gilded Gleam, Firefeathers and Static Crackle:
  - Legendary files: 21 of 24 are byte-identical, including all 12 textures and the contact sheet. The three that changed are hosts-manifest.json, legendary-manifest.json and legendary-checks.json.
  - Inside those three, the other three effects' rows, rule results and envelopes are equal to the previous round's, compared by JSON.
  - Frames: all 193 rendered frame and record files are byte-identical. That covers the three effects' frames, the tier row and board-legendary-all.json.
  - Board: 35 of 36 previous files are byte-identical; only index.html changed.
- Tools:
  - render_fx_board.py is byte-identical to its pre-run copy.
  - make_fx_tex.py differs only in the Lantern row and the PROVISIONAL_HOSTS line (17 lines). It compiles. The final `--legendary all` run (00:27:03) and the render (00:27:38-58) both postdate the last code edit (00:27:00).
- Spec: everything before section 11 is byte-identical, including Aiden's approval note at the top of mythic-fx-spec.md.

SPEC: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/mythic-fx-spec.md. Only section 11's Lantern lines changed, and the approval note is unchanged:
- 11.1: "Render pending" is replaced by "rendered on the built crown".
- 11.2 results row: 0.86 above, 1.25 heads; 0.48, 0.45, 0.44; loop 4-6, views 4, phone 4.
- 11.5 Lantern block: the "render pending" heading is gone. It gains a note of what was measured on the model, and its attachment and emitter tables and summary line are regenerated from legendary-manifest.json. The generator reproduces Gilded Gleam's existing rows exactly.
- 11.6 item 3: the Studio check of where the lanterns and winks start.
- 11.7: the re-measure question (old item 5) is removed.

PRINCIPLES CHECK:
- 1 World first: PASS — every effect lives on its hat or cape; no panel is added.
- 2 Show, don't tell: PASS — each effect is its item's theme: a gold sheen and a shine on metal, little lit lanterns lifting off the lantern crown, a phoenix shedding feathers, static on a storm cape. The tier row shows Epic, Legendary and Mythic on one character, and every item sits beside its Mythic counterpart.
- 3 Every action answers back: RISK — the equip chimes are suggestions without ids, and the Game Master verifies audio.
- 4 One clear goal: PASS — no text is added, and the quiet tier in matches is light.
- 5 The fair is alive: PASS — Legendary wearers carry visible small motion (3-6 particles in every frame, Lantern Drift 4-6) within the same caps.
- 6 Players' words: PASS — the names are player words, and numbers stay on the board and in the spec.
- 7 Phone first: RISK — the board reads at 375 px (checked). Each effect reads as a small effect at 30 studs on the phone's own frame, but this is unproven in Studio. Lantern Drift's warm-on-warm and Firefeathers' orange-on-orange are the weakest contrasts.
- 8 Calm, kind and honest: PASS — each effect is fixed to its item, there are at most 2.8 flashes a second (each a single calm flash; Lantern winks 1.2), and nothing is scary.
- 9 Test hooks never shape the UI: PASS — no UI is built. The tiers run off the RateFull, RateQuiet and Role attributes and stable attachment Names (Leg_Band, Leg_Sheen, Leg_Points, Leg_Light, Leg_Lanterns, Leg_Glass, Leg_Glow, Leg_Rows, Leg_Tips, Leg_Bolt, Leg_Edges, Leg_Collar).

HANDOFF:
- none (board)

ISSUES:
- #1 [LOW]: Lantern Drift is warm on warm at 30 studs
  - Location: Legendary_EmberLantern, the board's phone frame and 3× zoom.
  - Expected: reads at 30 studs. Actual: it reads as a small warm glow with a lantern light or two. The lanterns are lights, not shapes, at that size, and amber on the hub's warm walls is low contrast. Up close and at 15 studs the lanterns read clearly.
  - Impact: from across the hub, Lantern Drift is the quietest of the four.
  - Fix: experience-designer at the F captures. If needed, raise the glow's LightEmission toward 0.4 (its limit under the plume's 0.5), or lift the lanterns' peak size toward 0.9 while the width stays under 1.65 heads.
- #2 [LOW]: Firefeathers has the weakest contrast on its own cape
  - Location: Legendary_Phoenix, the board's phone frames.
  - Expected: reads at 30 studs. Actual: it reads as a small warm flare; orange on the orange cape.
  - Fix: experience-designer at the F captures. If needed, raise the hem glow's LightEmission toward 0.25 (its limit), or tint the feathers a touch more gold.
- #3 [LOW]: The visible count does not subtract particles hidden behind the body
  - Location: render_fx_board.count_visible.
  - Expected: what the eye sees. Actual: it counts particles at least 20% opaque and on screen, so one hidden behind the head or the cape still counts.
  - Fix: experience-designer at the F captures — count by eye in Studio.
- #4 [LOW]: Particle behaviour assumed before Studio
  - Assumed:
    - the flat sheen ring's VelocityPerpendicular orientation from a tiny speed;
    - the "Back" emission and its SpreadAngle axes on a hinged row;
    - point emission;
    - F0's Size scale;
    - that Lantern Drift's fast, high-drag glass winks stop near the lanterns as simulated.
  - Fix: experience-designer at the F captures (spec 11.6).
- #5 [LOW]: Large regenerable files sit beside the art
  - Location: art/kit/fx/legendary/board/ (42 MB of PNG frames) and hosts/ (4.7 MB of copies, now including the Lantern FBX 53 KB and PNG 242 KB).
  - Fix: Game Master. Commit:
    - the two tools;
    - art/kit/fx/legendary/{crisp,soft,legendary-*.json,legendary-contact.png};
    - hosts/hosts-manifest.json;
    - the board folder (2.67 MB).
    Leave legendary/board/ and the host copies uncommitted: they regenerate from art/kit/wear/.
  - Nothing was committed or stashed.

WAITING ON AIDEN:
- None of the formal gates (questionnaire, pricing, spending, studio_ui). The board's three answers (each Legendary effect, the Legendary LOD rule, the names) are his design gate, listed under CHOICES FOR AIDEN.

READY FOR REVIEW
