=== EXPERIENCE REPORT ===
Run: VoxelWars Release 2 (Wardrobe), Slice 11 VFX, build step 1 (F0 tier freeze)
Studio: none (offline run; no Roblox Studio tool was called)
Report path: T-Interactive/games/voxelwars/reports/v1/experience-designer-s11-step1.md
Architecture: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md
Mode: build

SUMMARY: Aiden's F0 mix reruns with every number the spec states. The mix is look B soft textures, KillFx B, Aura A, ribbon-only trails (Trail_Void keeps its star stream) and WinFx AB. No number differed, so capsMix is written and the F0 tier is frozen as "f0" (83 files). Players get exactly the effects Aiden picked on the board, inside the particle caps at full and at the low-end half. The four Legendary hats and capes now have Slice 10 attachment frames (legendary/hosts-r2). They come from a rule that rebuilds the Mythic hosts-r2 file exactly. Nothing was committed, uploaded or touched in Studio.

BUILT:
- ScreenGuis: none (offline step)   Elements: 0   FX templates: 0   Templates edited: none
- Mobile check: not run (no GUI built in this step)   Console clean: n/a (no Studio)
- 1a: make_fx_tex.py gains `--mix`.
  - The scratch rerun reproduces art/kit/fx byte for byte: 50 textures, fx-manifest.json and fx-contact.png. Its fx-checks.json equals the root one apart from capsMix.
  - Every spec number is equal (table below).
  - capsMix is written into art/kit/fx/fx-checks.json, byte-equal to the scratch run's file.
- 1b: frozen.json gains tier "f0", which pins 83 files.
  - The F0 run and `--mix` refuse art/kit/fx (exit 3), and save_rgba refuses any pinned file.
  - `-- --frozen all` reports mythic 73, legendary 70 and f0 83 UNCHANGED (exit 0).
  - After the freeze, reruns into --out report "FROZEN f0: rerun manifest SAME, checks SAME".
- 1c: art/kit/fx/legendary/hosts-r2/hosts-manifest.json now exists for the 4 Legendary hosts.
  - It holds the piece, meshBoxes, hinged, spin, sameAsFrozenHost (all true) and attachments blocks, plus copies of the 8 committed item files.
  - The same derivation rebuilds the committed Mythic hosts-r2 manifest exactly (provenance fields aside).

NUMBERS CHECKED (spec value -> rerun value; all equal, nothing stopped)

F0 check_caps on the mix (the tool's own F0 rules: previews beside the hub, 1 KillFx at the win)
| Scene | Spec | Rerun |
|---|---|---|
| hub live | 108 (3x8 + 3x8 + 6x3 + 18 + 24) | 108.0 (same sum) |
| hub low-end | 43.06 (6x3.01 + 0 + 10 + 15) | 43.06 |
| match live (max of fight, win) | 66 | 66.0 |
| match low-end | 25 | 25.0 |
| fight live / low-end | 60 / 20 | 60.0 / 20.0 |
| win live / low-end | 66 (18 + 24 + 24) / 25 | 66.0 / 25.0 |

check_caps_mythic ("chosen") and check_caps_tiers ("chosen"), each on the mix
| Scene | Spec | Rerun mythic | Rerun tiers |
|---|---|---|---|
| hub floor | 108.22 / 39.18 | 108.22 / 39.18 | 108.22 / 39.18 |
| room | 65.87 / 34.45 | 65.87 / 34.45 | 65.87 / 34.45 |
| fight | 68.24 / 24.12 | 68.24 / 24.12 | 68.24 / 24.12 |
| win | 66 / 25 | 66.0 / 25.0 | 66.0 / 25.0 |
- Extra: Mythic's hubF0Sum reads 150.22 / 64.18 FAIL. It is info only: gating is false under the chosen rule, because the room pauses the town. It behaves as in the frozen Mythic checks (A 151.22, B 159.22). It is not a spec number.
- 8 players all Legendary under the rule: 63.82 of 80.

Slice 11 quotas (decision 10; Budgets "Scene sums under the Slice 11 quotas")
| Scene | Spec live / low | Rerun live / low |
|---|---|---|
| Hub (6 aura, 6 stream, 2 full, 4 quiet) | 108.22 / 39.18 | 108.22 / 39.18 PASS |
| Room (with sparkle 24) | 89.87 / 46.45 | 89.87 / 46.45 PASS |
| Room without the sparkle | 65.87 | 65.87 / 34.45 (info) |
| MatchFight (2 KillFx, 8 stream, 2 quiet) | 68.24 / 24.12 | 68.24 / 24.12 PASS |
| MatchWin (2 KillFx, WinFx) | 60.00 / 35.00 | 60.0 / 35.0 PASS |
| Win with the 8 streams left on | "84 of 80" | 84.0 FAIL (info: why streams pause) |
| Control: hub with Aura quota 12 | 156.22, FAIL as expected | 156.22 (low 57.24), FAILED AS EXPECTED |

Per-row live (low-end), against the Budgets "Per-row live particles" table
- Trail stream: Trail_Void 3 (0); the other 9 trails 0. Rerun equal.
- KillFx B: Poof 13 (7), Confetti 17 (9), Leaves 16 (8), Pumpkin 17 (8), Thunder 18 (10), Star 18 (10). Rerun equal.
- Aura A: every row 8, low 3.01 (Ember 3.0); full = quiet = 8. Rerun equal.
- WinFx AB: Confetti 22 (10), Fireworks 24 (15), Gold 23 (11), Beam 21 (11), Starfall 21 (11). Rerun equal.
- Mythic (frozen checks):
  - Ember Spiral 12.87 / 4.12 (6.44 / 2.06)
  - Prism Rays 12.2 / 3.6
  - Meteor Shower 11.4 / 3.72
  - Starwell 11.5 / 3.95

  Rerun equal; the Mythic rerun is SAME.
- Legendary: Gilded Gleam 5.87 / 1.7, Lantern Drift 5.32 / 1.9, Firefeathers 5.95 / 1.91, Static Crackle 5.92 / 1.5. Rerun equal.
- Worst per slot:
  - stream 3 (0)
  - KillFx 18 (10)
  - Aura 8 (3.01)
  - WinFx 24 (15)
  - item full 12.87 (6.44)
  - item quiet 4.12 (2.06)

  All equal (the capsMix quota units).

Rules, seam, kid-safety limits
- check_rules on the 17 chosen rows and the 10 trails: spec PASS, rerun PASS (faults []).
- seam (soft rows, rollMax 1): spec PASS, rerun PASS. All 11 soft rows (10 trails and Beam_Light) roll 0.
- Bursts and live: no Emit and no effect is over 40; the largest effect is Fireworks at 24. Thunderclap's bolt has flash 1. Static Crackle flashes 2.8/s and the most twinkles are 2.4/s (Meteor Shower). All are equal to the spec.

Texture memory (spec Budgets table; uncompressed RGBA8, 1 MB = 2^20)
| Family or scene | Spec | Rerun |
|---|---|---|
| F0 soft used / unused | 23 of 25; Fx_Wisp, Fx_Seed | 23; Fx_Seed, Fx_Wisp |
| F0 trails 512x128 | 10, 2,621,440, 2.50 | 10, 2,621,440, 2.5 |
| F0 books 512 | 9, 9,437,184, 9.00 | 9, 9,437,184, 9.0 |
| F0 sprites 128 | 3, 196,608, 0.19 | 3, 196,608, 0.1875 |
| F0 beam | 1, 262,144, 0.25 | 1, 262,144, 0.25 |
| Mythic soft | 8, 1,703,936, 1.63 | 8, 1,703,936, 1.625 |
| Legendary soft | 6, 983,040, 0.94 | 6, 983,040, 0.9375 |
| All Slice 11 | 37, 15,204,352, 14.50 (19.33 mips, about 4.8 compressed) | 37, 15,204,352, 14.5 / 19.3333 / 4.8333 |
| Hub load | 9.19, +12.25 | 9.1875, +12.25 |
| Room peak | 14.50, +19.33 | 14.5, +19.3333 |
| 8-player match | 14.375, +19.17; compressed estimate 146.3 | 14.375, +19.1667; compressed +4.79, giving 146.29 |
- Upper bounds (measured baseline + the mips add, my arithmetic): 107.17 + 12.25 = 119.42; 113.30 + 19.33 = 132.63; 141.5 + 19.17 = 160.67. They match the spec's 119.4 / 132.6 / 160.7.
- The uploads come to 37 (23 + 8 + 6), as the spec says.

Legendary hosts-r2 attachment frames (partLocalPos = (cx - x, y - cy, cz - z) on the Slice 10 part, Orientation (0, 180, 0) first)
| Host | Attachment | Part (kit mesh) | Spec pos | Frame pos | partLocalPos |
|---|---|---|---|---|---|
| W0B_Hat_Crown | Leg_Band | Shell (W0B_Hat_Crown) | 0, -0.08, 0 | 0, -0.08, 0 | 0, -0.3194, -0.0048 |
| | Leg_Sheen | Shell | 0, 0.1, 0 | 0, 0.1, 0 | 0, -0.1394, -0.0048 |
| | Leg_Points | Shell | 0, 0.5, 0 | 0, 0.5, 0 | 0, 0.2606, -0.0048 |
| W1_Hat_EmberLanternCrown | Leg_Lanterns | Shell | 0, 0.4, 0 | 0, 0.4, 0 | 0, 0.2588, 0 |
| | Leg_Glass | Shell | 0, 0.17, 0 | 0, 0.17, 0 | 0, 0.0288, 0 |
| | Leg_Light | Shell | 0, 0.62, 0 | 0, 0.62, 0 | 0, 0.4788, 0 |
| W0_Cape_Phoenix | Leg_Glow | Row5 | 0, -0.35, 0.15 | 0, -2.75, 0.4041 | 0, -0.0306, -0.0842 |
| | Leg_Rows | Row4 | 0, -0.2, 0.12 | 0, -2.0, 0.2965 | 0, 0.1436, -0.0546 |
| | Leg_Tips | Row5 | 0, -0.45, 0.1 | 0, -2.85, 0.3541 | 0, -0.1306, -0.0342 |
| W0_Cape_Thunder | Leg_Bolt | Row3 | 0, 0, 0.12 | 0, -1.2, 0.2287 | 0, 0.3157, -0.0464 |
| | Leg_Edges | Row4 | 0, 0, 0.1 | 0, -1.8, 0.2765 | 0, 0.3149, -0.0195 |
| | Leg_Collar | Row1 | 0, 0, 0.18 | 0, 0, 0.2 | 0, 0.3181, -0.1279 |
- sameAsFrozenHost is true for all 4 hosts and all 6 fields (offset, size, centre, tris, drape, spin), compared with art/kit/fx/legendary/hosts/hosts-manifest.json.
- Spec positions are read from the frozen legendary-manifest.json attachments.
- Wear manifests and items are the committed ones: art/kit/wear equals HEAD 5399ae6d, and the items are unchanged since 05014ec5.

PINNED (frozen.json tier "f0", sha1, 83 files; the 23 soft textures carry fx-manifest.json fileSha1, checked equal on disk)
```
81fbd1e7abb9370692e5d49351308a26bb65a610 art/kit/fx/fx-checks.json
d61c0a006a6fa70e70a031af03cedba4545416a8 art/kit/fx/fx-contact.png
372c7687671e908c9a6cc0ae8293328b37a7b882 art/kit/fx/fx-manifest.json
fbf138be8654bcfd3a5efdc74d9473a49e7e6a75 art/kit/fx/soft/beams/Beam_Light.png
c2beb55f1956662e146f2e13cab5526c22c7ef1b art/kit/fx/soft/flipbooks/Fx_AuraRing.png
fdf8dd9e37ed4c0be2df65eb7a809b29a2048e59 art/kit/fx/soft/flipbooks/Fx_Bolt.png
b9dae45ca1fd78add8211c82132e6d009dd8743f art/kit/fx/soft/flipbooks/Fx_Coin.png
a4657924558b1695ff9dad30ac8fcfe3560046f0 art/kit/fx/soft/flipbooks/Fx_Confetti.png
2e0bd055cd8050489c3a99b03b7d1c0652fcfdcc art/kit/fx/soft/flipbooks/Fx_Leaf.png
178c6b034444c383f6770bd372cfc4de0ecd580d art/kit/fx/soft/flipbooks/Fx_Mote.png
7b42b977f136d33122f05c308d8a9f10b519d4db art/kit/fx/soft/flipbooks/Fx_Puff.png
d23d0c64468065e817bb04b93d547035adeb6ae8 art/kit/fx/soft/flipbooks/Fx_Ring.png
478e5e4dad876c82669b0f7181e875b0eaf7fb3a art/kit/fx/soft/flipbooks/Fx_Snow.png
704e29e6f69e8e88379373cb85d534d5e241fe9a art/kit/fx/soft/flipbooks/Fx_Spark.png
6e834127d98b50813699a16f8ea40268801ac418 art/kit/fx/soft/flipbooks/Fx_Star.png
00c5d5616663d9f8c3792a7d800b794693eb966b art/kit/fx/soft/flipbooks/Fx_StarRing.png
488e32cbed13b78ba48106ac4c973e8836c63de8 art/kit/fx/soft/trails/Trail_Bubbles.png
fe1f708d70580abde9640baa68f474c2f89f4838 art/kit/fx/soft/trails/Trail_Ember.png
6338ac81d78e7ac54a5b4218282c4ae3e4eb30c2 art/kit/fx/soft/trails/Trail_Emerald.png
888b90ec37af45c70b9e7e64bccd97cb9e3cd6c6 art/kit/fx/soft/trails/Trail_Leaves.png
072639ef3068dfb08330a9b757f18561e342107f art/kit/fx/soft/trails/Trail_Petals.png
39c18e2b36947cb5565b43c6919de8da2ea60816 art/kit/fx/soft/trails/Trail_Snow.png
8340b2fc9fe380f56a1501e74138520300aa9f01 art/kit/fx/soft/trails/Trail_Sparks.png
99c54f2c7e84067e5b973e1f37736584eb3b77b1 art/kit/fx/soft/trails/Trail_Starlight.png
44176e43372d066935f19fe17c996517b5a9fd2e art/kit/fx/soft/trails/Trail_Storm.png
ac144c63e20d9755cf00568d05b1a8287f5b3e2e art/kit/fx/soft/trails/Trail_Void.png
c169583bc0afcfa2e7f253f4d553958aab4825fb reports/v1/wardrobe-art/f0-board/img/A-Aura_Ember.jpg
fe5022038e7f10e4dcea8b2d84ab6bf45c43f1dc reports/v1/wardrobe-art/f0-board/img/A-Aura_Fireflies.jpg
e969f48e70973d3ae5da612b2860c70a002e7929 reports/v1/wardrobe-art/f0-board/img/A-Aura_Frost.jpg
3bc4fe981b839b6d006d3e8c6636983dfdd5cd6f reports/v1/wardrobe-art/f0-board/img/A-Aura_Leaves.jpg
32c29a5ccde1ea4dc3f0b1dbf89369186c2140b5 reports/v1/wardrobe-art/f0-board/img/A-Aura_Void.jpg
c4edd7aaf80ee315b60906a781c8e85bf88e9a9c reports/v1/wardrobe-art/f0-board/img/A-Kill_Confetti.jpg
46bf13f0cc44801fdb01c712a3c6c5982b7e16b9 reports/v1/wardrobe-art/f0-board/img/A-Kill_Leaves.jpg
d87bb61042e9b09a03fbcf6d59948a0c074ba07a reports/v1/wardrobe-art/f0-board/img/A-Kill_Poof.jpg
5713716034653cb90fb1c2027c6d89dc23a7794d reports/v1/wardrobe-art/f0-board/img/A-Kill_Pumpkin.jpg
102f192e7eee3b9cc215bfe031d6d661f0034004 reports/v1/wardrobe-art/f0-board/img/A-Kill_Star.jpg
92b68388ebb52ad90c32888eb0ac93c2cdaa60f4 reports/v1/wardrobe-art/f0-board/img/A-Kill_Thunder.jpg
21b5b5c1406544f1e66aeb6ebda7dbb17515acb1 reports/v1/wardrobe-art/f0-board/img/A-Trail_Bubbles.jpg
9c291b3c011f97b4086ee45350dd406389b54164 reports/v1/wardrobe-art/f0-board/img/A-Trail_Ember.jpg
f8e25c04f297bce10070aa055dbd3490160418e9 reports/v1/wardrobe-art/f0-board/img/A-Trail_Emerald.jpg
9a88a73c27181139a999c2f2ee53bc3dbeb594c3 reports/v1/wardrobe-art/f0-board/img/A-Trail_Leaves.jpg
69d75b7e2fb7820fed8ac7f2f6cdce713c896259 reports/v1/wardrobe-art/f0-board/img/A-Trail_Petals.jpg
54b00221bcd467c3096a9cfa77c6380d02169801 reports/v1/wardrobe-art/f0-board/img/A-Trail_Snow.jpg
e4e8ecb7a0784a52240567a9bd0132fae4e6a44d reports/v1/wardrobe-art/f0-board/img/A-Trail_Sparks.jpg
ae98f0024ecea35f3df57fd5d9ae6b8bfcc412e5 reports/v1/wardrobe-art/f0-board/img/A-Trail_Starlight.jpg
582eabdc723c863d31f7e8c187f7fc69c9c6ef08 reports/v1/wardrobe-art/f0-board/img/A-Trail_Storm.jpg
e32c22f193347399789b6cd55d1cc14cbfec0be1 reports/v1/wardrobe-art/f0-board/img/A-Trail_Void.jpg
26f06243a9dcf5f8610129a72747fd828c72833c reports/v1/wardrobe-art/f0-board/img/A-Win_Beam.jpg
5167b527d63d5b2c4e1d9b8050cc5afb955ee13a reports/v1/wardrobe-art/f0-board/img/A-Win_Confetti.jpg
ef222c6202ebf0c36ef3a83d364552c7b2a2fe12 reports/v1/wardrobe-art/f0-board/img/A-Win_Fireworks.jpg
1dde062f0f3be7bda234b747b8167a79dbf17f8b reports/v1/wardrobe-art/f0-board/img/A-Win_Gold.jpg
6152b7572565e4264fa968fbde08d974566a24fc reports/v1/wardrobe-art/f0-board/img/A-Win_Starfall.jpg
82b27f420828120025b5b775b6be206c63f5f45e reports/v1/wardrobe-art/f0-board/img/A-textures.jpg
4d5744dffb8991a28d92fa3531e5e5a39824f5c1 reports/v1/wardrobe-art/f0-board/img/B-Aura_Ember.jpg
971cc4efa183bf0609bf0f21eaff2ecfb52e2ab1 reports/v1/wardrobe-art/f0-board/img/B-Aura_Fireflies.jpg
5182200dbc88d509b3b851775ef6f45124fde243 reports/v1/wardrobe-art/f0-board/img/B-Aura_Frost.jpg
908085e1cdddee51ddda83a31e44681805e0a6eb reports/v1/wardrobe-art/f0-board/img/B-Aura_Leaves.jpg
bffe1fe2ae37cb2194c026e03762ac89e77aa3e6 reports/v1/wardrobe-art/f0-board/img/B-Aura_Void.jpg
3870f12d357ef8fccdbb8bfacccb9e1809ffc1d3 reports/v1/wardrobe-art/f0-board/img/B-Kill_Confetti.jpg
8adc15bbe3edc75909c044e6efd71929ab3e5284 reports/v1/wardrobe-art/f0-board/img/B-Kill_Leaves.jpg
57408445a0faa1a9b0bbec3acf8dfdc3db0ecdc8 reports/v1/wardrobe-art/f0-board/img/B-Kill_Poof.jpg
449bf6767753f6329e379d41d6c5e14690ac0e95 reports/v1/wardrobe-art/f0-board/img/B-Kill_Pumpkin.jpg
3ace73db054313d384dd801a8defabb1bb9041ac reports/v1/wardrobe-art/f0-board/img/B-Kill_Star.jpg
719e856c22746b089d277d01722a8c167f92490b reports/v1/wardrobe-art/f0-board/img/B-Kill_Thunder.jpg
79ecb950b3190db3d801dd8f9d9d1e0074b6b920 reports/v1/wardrobe-art/f0-board/img/B-Trail_Bubbles.jpg
440b6248858b5bc05d7061f31f3408519d6c09bb reports/v1/wardrobe-art/f0-board/img/B-Trail_Ember.jpg
019284558b0c7e5c3837638e131f2ad15646268f reports/v1/wardrobe-art/f0-board/img/B-Trail_Emerald.jpg
a64a57820dab0a4be339b01f5d2682f07ea189d0 reports/v1/wardrobe-art/f0-board/img/B-Trail_Leaves.jpg
3b5ae7ac261b4a581e93ed54ff7fb8b7b82e0aa5 reports/v1/wardrobe-art/f0-board/img/B-Trail_Petals.jpg
37c428f8adb9be412e6dcc09d52e4617d6cd4d7d reports/v1/wardrobe-art/f0-board/img/B-Trail_Snow.jpg
ac819e397958918be7b08c4f7d9ce4a23058e18a reports/v1/wardrobe-art/f0-board/img/B-Trail_Sparks.jpg
af3726dbb8707187d760d95f9baf08bacf02c6ea reports/v1/wardrobe-art/f0-board/img/B-Trail_Starlight.jpg
71a1283f8fcc1fd4c9bb6500e0bf159ede3edfa9 reports/v1/wardrobe-art/f0-board/img/B-Trail_Storm.jpg
9917f034680389c09daf8950376df32f69c5b595 reports/v1/wardrobe-art/f0-board/img/B-Trail_Void.jpg
ff4a144da3ce9a30223638f942de5c58b8d36a45 reports/v1/wardrobe-art/f0-board/img/B-Win_Beam.jpg
0a68578a1ffa53bb8d2735c32984b542ccf5780e reports/v1/wardrobe-art/f0-board/img/B-Win_Confetti.jpg
65bd518ec8213aa93dad22a46fbcfefe4c0f1cad reports/v1/wardrobe-art/f0-board/img/B-Win_Fireworks.jpg
2fe70f0fd735198e84e05f2c235273ece2eb7e14 reports/v1/wardrobe-art/f0-board/img/B-Win_Gold.jpg
9183b349740a343c8e0944bc9589ee1d0684683d reports/v1/wardrobe-art/f0-board/img/B-Win_Starfall.jpg
541e573ccb4c5ca052abd07f98636e690431b2bc reports/v1/wardrobe-art/f0-board/img/B-textures.jpg
28336394c658d15032af80160e773dcc6e8d1e54 reports/v1/wardrobe-art/f0-board/img/hero.jpg
81f4066137959196a05a91edc8237c374f5e70c9 reports/v1/wardrobe-art/f0-board/img/today-trails.jpg
29bf30c65094aae7fe589fcb6a5e8d3a7f88444f reports/v1/wardrobe-art/f0-board/index.html
```
The record's other fields:
- approved: 2026-11-15
- words: the full state.json decisions[58] string that begins "2026-11-15 Aiden, F0 picks"
- relayedBy: the Game Master's state.json record
- board: https://claude.ai/artifact/XtnhBNVwyDAETsFdW19q6M
- decided: the six items. The two small rows are marked "(the Game Master's default, the row was not asked)", as the state line says.
- open: F0 questions 4 and 5, verbatim from f0-spec.md section 11
- out: art/kit/fx
- boardDir: reports/v1/wardrobe-art/f0-board
- mix
- rows
- notPinned: the crisp look and Fx_Seed / Fx_Wisp
- checks: a one-line capsMix summary

The mythic and legendary records are byte-unchanged; the script asserted the file prefix before writing.

FILES WRITTEN (all LF; paths under T-Interactive/games/voxelwars/)
- tools/kit/make_fx_tex.py (modified)
  - Added: F0_MIX, parse_mix, `--mix`, SLICE11_QUOTAS with check_quotas, mix_textures, caps_mix, print_mix, mix_main, pinned_paths and refuse_pinned.
  - Changed: effects_for and effect_rows also accept a mix, and check_rules takes optional rows.
  - The F0 run calls guard_frozen("f0"), writes capsMix for F0_MIX, and runs compare_frozen("f0") on a full rerun of the frozen mix.
  - The A and B outputs are unchanged: the Mythic and Legendary reruns are SAME.
- tools/kit/render_fx_board.py (modified, 2 lines plus docstring): the F0 run and `--only hero` call guard_board("f0"), as frozen.json's own "what" line promises for frozen boards. This goes beyond the literal task; without it a default board run would overwrite 57 pinned files.
- art/kit/fx/fx-checks.json: capsMix added, sha1 bca19ac9... changed to 81fbd1e7...
- art/kit/fx/frozen.json: tier "f0" added, sha1 d1bdc485... changed to 5f9efca2...
- art/kit/fx/legendary/hosts-r2/hosts-manifest.json (new, sha1 b121adbe957d8df4997e54818c57918cfefed769).
- 8 item copies in the same folder: W0B_Hat_Crown, W1_Hat_EmberLanternCrown, W0_Cape_Phoenix and W0_Cape_Thunder, each .fbx and .png.
  - They are byte-equal to art/kit/wear/*/items/, with sha1s recorded in the manifest "files" block.
  - This follows Mythic's A6 precedent: hosts-r2 holds its own copies and the "fbx"/"png" fields name them.
- reports/v1/experience-designer-s11-step1.md (this report)
- A before/after sha1 snapshot of art/kit/fx, both tools and the f0 board shows no other change. mythic/ and legendary/hosts/ are untouched.
- Git-ignored: tools/kit/__pycache__/make_fx_tex.cpython-313.pyc was refreshed by the Blender imports.
- Scratch (not in the repo): C:\Users\aiden\AppData\Local\Temp\claude\d484e2d0261e8c84\4ea8ef1c-fa61-4962-8ab1-cd1b133fce43\scratchpad\s11\
  - freeze_f0.py (1b) and derive_hosts_r2.py (1c)
  - pin_test.py
  - the reruns mythic-rerun, legendary-rerun, f0-mix, f0-mix-after and f0-plain-after, with their logs
  - before.sha1 and after.sha1

COMMANDS RUN
- Every command runs from T-Interactive/games/voxelwars.
- BL = "C:\Program Files\Blender Foundation\Blender 5.1\blender.exe". Every Blender call is `"$BL" --factory-startup --background --python <script> -- <args>`.
- SCR = the scratch folder above.
1. make_fx_tex.py `-- --mythic all --out $SCR/mythic-rerun`: "FROZEN mythic: rerun manifest SAME, checks SAME; pinned files UNCHANGED (73)", exit 0.
2. make_fx_tex.py `-- --legendary all --out $SCR/legendary-rerun`: SAME, SAME, UNCHANGED (70), exit 0.
3. make_fx_tex.py `-- --mix DropTrail=A,KillFx=B,Aura=A,WinFx=AB --out $SCR/f0-mix`: exit 0.
   - The 50 textures, fx-manifest.json and fx-contact.png are byte-equal to art/kit/fx.
   - fx-checks.json equals the root file apart from capsMix.
4. make_fx_tex.py `-- --mix DropTrail=A,KillFx=B,Aura=A,WinFx=AB` (into art/kit/fx, before the freeze): capsMix written, exit 0. `cmp` with $SCR/f0-mix/fx-checks.json is BYTE-EQUAL.
5. `python $SCR/freeze_f0.py`: tier f0, 83 files.
6. make_fx_tex.py `-- --frozen all`: mythic 73, legendary 70, f0 83 UNCHANGED, exit 0. It ran after step 5 and again at the end.
7. Refusals, all exit 3 with nothing written (the sha1 snapshot is unchanged):
   - make_fx_tex.py `--` (F0 run into art/kit/fx)
   - `-- --mix DropTrail=A,KillFx=B,Aura=A,WinFx=AB`
   - `... --out art/kit/fx/`
   - `-- --only Trail_Leaves --style soft`
   - `-- --mythic all`
   - `-- --legendary all`
   - render_fx_board.py `-- --dir B --draft`
   - render_fx_board.py `-- --only hero`
   - `$SCR/pin_test.py`: save_rgba onto soft/trails/Trail_Leaves.png
8. A bad mix: make_fx_tex.py `-- --mix DropTrail=A,KillFx=C,Aura=A --out $SCR/bad` exits 2 ("bad ['KillFx=C'], missing ['KillFx', 'WinFx']") and creates no folder.
9. After the freeze, make_fx_tex.py `-- --mix DropTrail=A,KillFx=B,Aura=A,WinFx=AB --out $SCR/f0-mix-after` and `-- --out $SCR/f0-plain-after` each report "FROZEN f0 (approved 2026-11-15): rerun manifest SAME, checks SAME; pinned files UNCHANGED (83)", exit 0.
10. `python $SCR/derive_hosts_r2.py`: "Mythic hosts-r2 rebuilt by the rule: IDENTICAL (provenance aside)" and the Legendary frames above. Then `python $SCR/derive_hosts_r2.py --write`, exit 0.

SPEC: none (this step writes no spec; the accepted spec is the Architecture path)

PRINCIPLES CHECK:
- 1 World first: PASS — The frozen plan puts every effect in the world and this step adds no panel. The ground ring and rising column play at the victim's spot. The ring and motes sit at the feet. The textured ribbon follows the runner, and the crown, beam or confetti fall on the winner.
- 2 Show, don't tell: PASS — Each slot is a painted picture plus motion: 23 soft textures, with 6 KillFx, 5 Aura, 5 WinFx and 10 trail plans. Card art reuses each effect's own texture (decision 13). No words were added.
- 3 Every action answers back: RISK — Kills and wins answer with motion and light (KillFx 13-18 live, WinFx 21-24). Slice 11 carries no sound (decision 16): FxKillBurst, FxWin* and FxAuraOn wait for verified ids on the FEEL audio step.
- 4 One clear goal: PASS — This step adds no goal text and no instruction strip.
- 5 The fair is alive: PASS — The town quota keeps the 6 nearest auras, 6 star streams and 6 item effects lit (2 full, 4 quiet) at 108.22 of 120. A crowd stays alive without breaking the cap.
- 6 Players' words: PASS — No player copy was written. The record uses the board's names (Thunderclap, Starfall Crown, Glow Forge).
- 7 Phone first: RISK — Every scene holds at the low-end half: hub 39.18/60, room 46.45/60, fight 24.12/40, win 35/40. But the 8-player match texture upper bound is 160.7 MB against 150 (finding #5 and R1; compressed estimate 146.3). It stays unmeasured until Test 7 scene 2.
- 8 Calm, kind and honest: PASS — Rules PASS on the chosen rows: no burst over 40, no effect over 40 live, one flash per Thunderclap bolt, Static Crackle 2.8/s and twinkles at most 2.4/s. No paid path, odds or countdown is touched.
- 9 Test hooks never shape the UI: PASS — Nothing visible was built. C134 reads the same tool numbers (capsMix) the templates will be generated from.

HANDOFF:
- none (offline build step 1: no Studio element, moment or handoff file)
- Inputs ready for build step 2 (make_fx_filing.py):
  - art/kit/fx/fx-checks.json capsMix: rows per slot, textures.used with fileSha1 (the 23 to upload), and the quota units for FxLive and FxLow.
  - fx-manifest.json emitter plans by key and directions.
  - mythic-manifest.json and mythic/hosts-r2 attachments.
  - legendary-manifest.json and legendary/hosts-r2 attachments (new).

ISSUES:
#1 [MEDIUM]: The pinned files of all three frozen tiers are untracked in git
Location: T-Interactive/games/voxelwars/art/kit/fx/ (git ls-files lists only mythic/hosts-r2/)
Expected: the files frozen.json pins (f0 83, mythic 73, legendary 70) are committed, so the freeze survives a clean checkout.   Actual: frozen.json, fx-checks.json, fx-manifest.json, soft/, mythic/ (apart from hosts-r2), legendary/ and the new legendary/hosts-r2/ are all "??". The F0 and Legendary board pages under reports/ are tracked.
Impact: a fresh clone or a cleanup would lose the approved textures and fail `--frozen all`, and the uploads (ask 61) would have no committed source to compare against.
Fix: Game Master — at step 1's commit, add art/kit/fx/ except the regenerable working frames. Those are art/kit/fx/board/, mythic/board/ and legendary/board/: about 130 MB of the 152 MB, which frozen.json says are not pinned. Then rerun `-- --frozen all`.

#2 [LOW]: The 1b and 1c derivations are scratch scripts, not repo tools
Location: the scratchpad's s11/freeze_f0.py and s11/derive_hosts_r2.py
Expected: a rerunnable proof.   Actual: The outputs are proven: `--frozen all` checks every pin, and the derivation rebuilds the committed Mythic hosts-r2 exactly. But the scripts live in the scratchpad, which a reboot can clear.
Impact: none for the player. A later re-derivation (for example a new Legendary host) would have to rewrite the script.
Fix: Game Master — accept as is, or have experience-designer fold derive_hosts_r2 into make_fx_tex.py as a `--hosts-r2 mythic|legendary` check mode in build step 2.

WAITING ON AIDEN:
- None new.
- Still open and unchanged: studio_ui ask 61 (the 37 effect texture uploads; nothing was uploaded) and the pricing ask that carries F0 questions 4 and 5, now also recorded under f0 "open".

READY FOR REVIEW
