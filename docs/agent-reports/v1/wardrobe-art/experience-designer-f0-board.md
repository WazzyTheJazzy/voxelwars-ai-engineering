=== EXPERIENCE REPORT ===
Run: voxelwars Release 2 "Wardrobe" F0 storyboard (textured trails and the KillFx, Aura and WinFx slots)
Studio: none (board)
Report path: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/experience-designer-f0-board.md
Architecture: T-Interactive/games/voxelwars/architecture.md, plus Part B of C:/Users/aiden/.claude/plans/typed-imagining-dragon.md (Slice 11 and "Rules and budgets") and section 2b-2d of C:/Users/aiden/.claude/plans/published-i-am-testing-rippling-moon.md
Mode: board

SUMMARY: Aiden gets a phone-readable F0 board. It covers 10 textured trails (5 upgraded, 5 new) and proposes 6 KillFx, 5 Auras and 5 WinFx. Each one is played on the game's own rig in timed frames, in two non-voxel directions: A "Crisp Cut" and B "Glow Forge". Every number comes from make_fx_tex.py, and all of its checks PASS: seam, caps A, caps B and rules. Mid-run, Aiden said "no voxel", so the first draft's blocky direction was dropped and replaced with crisp stylised shapes. What hurts most today: trails are flat smears that fade to nothing (Sparks is the thinnest, V8), and the KillFx, Aura and WinFx slots do not exist yet.

BOARD: (board only)
- File: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/f0-board/index.html   Frames: 185 rendered (in 55 strips plus a hero; 56 JPEGs in img/, 3.9 MB in all, the largest 236 KB)   Directions: A and B
- Page rules: it starts with <title>Wardrobe F0 Storyboard</title> and the viewport-fit meta, and has no html, head or body tags. The page is dark only (color-scheme dark, tokens on :root), uses Google Fonts only (Fredoka, Inter) and has no script. At 375 px there is no page-level horizontal scroll: strips scroll inside their own boxes, and wide tables sit in overflow boxes. 56 of 56 images load. It still has to be published as an Artifact (the Game Master's job).
- What you are choosing: four independent rows (look, KillFx tone, aura loudness, trail shape), each with an A and a B option. They can be mixed.
- Hero: A beside B at the same moment: Void trail running, Starburst KillFx at 0.3 s, Void Ring aura.
- Direction cards: A and B, each with a pitch, its trade-off and its cap headroom. A note says why there is no blocky look (Aiden's 2026-11-10 "no voxel") and that the dressing room he picked (A, the warm room) is where auras and trails get previewed.
- Trails: a table of width and lifetime by rarity, then a "Today" strip (the 5 flat ribbons, V8). Each of the 10 trails has an A strip and a B strip, each "running" then "stopped 0.3 s", with a caption.
- KillFx: 6 effects × A (playful pop) and B (heroic burst). Each has 5 frames (0, 0.12, 0.3, 0.6, 1 s): the bot plays Death and the Knight killer plays Kill_Flex. Captions give what the player sees and how long.
- Aura: 5 effects × A (quiet) and B (full body), 3 loop frames each, in the hub's warm hall on a Forager.
- WinFx: 5 effects, the same plan in both directions with the look changing. 5 frames each (0, 0.3, 0.8, 1.4, 2.2 s) on a dancing Knight.
- Textures: both looks' swatches over grass and the hall floor, plus a table with size and layout, file KB for A and B, and uncompressed memory (13.0 MB per look).
- Every-effect tables: per slot, each effect's emitters (texture, burst or rate, lifetime, glow), live particles for A and B (with B's quiet tier) and the low-end figure. There is also a trail-particles table.
- Scene caps: hub and match for A and B, with the sums from check_caps, the low-end sums and PASS, plus the assumptions.
- Same in both: slot rules, rarity steps, solid body under glow, texture formats, Theme.Fx limits, safety.
- Proposed P-table rows (26 rows: 21 new, 5 upgraded), sound idea per slot (a suggestion only), what the F Studio captures must prove (8 items), open questions (5).

DIRECTIONS: (board only)
- A "Crisp Cut": clean stylised shapes (flat colour bands, hard anti-aliased edges, inked solid sprites, no halos). KillFx is a playful pop that bursts out and falls. The aura is a quiet ground ring with a few motes, on everyone. Trails are the ribbon only (the Mythic adds its twinkle stream). Trade-off: less magic at Epic and up because glow has less to work with. It is the cheapest (hub 109/120, match 67/80) and reads best on the bright grass and the warm floor.
- B "Glow Forge": soft painterly glow (gradients, noise, haloed sparks). KillFx is a heroic burst: a ring along the ground, then a rising column. The aura is full body (a column of motes, a glow behind you), in full on you and the 2 nearest players and quiet beyond. Trails shed 2-4 particles from Rare up. Trade-off: soft edges lose contrast on both bright grounds, the full-body aura covers some of the outfit, and it runs near the caps (hub 117/120, match 74/80).

CHOICES FOR AIDEN: (board only)
- Look: A Crisp Cut (clean stylised shapes) | B Glow Forge (soft painterly glow)
- KillFx tone: A a playful pop that bursts out and falls | B a heroic burst, a ground ring then a rising column
- Aura loudness: A quiet ring and motes on everyone | B full body with LOD (full on you and the 2 nearest)
- Trail shape: A ribbon only (Mythic adds its stream) | B ribbon plus 2-4 particles from Rare up
- Trail width by rarity (1.6 to 2.2 studs; today all 1.6): keep rising | one width for all
- KillFx on bot kills: yes | no

ROWS ADDED: (requested by the Task)
- TEXTURES: the skeleton's single TEXTURES list is now three rosters, each painted in both looks (crisp and soft), 50 PNGs in all.
  - TRAILS, 10 rows, each 512 x 128 Wrap with TextureLength 4 x Width:
    - Rewritten from the skeleton: Trail_Leaves (Uncommon) and Trail_Sparks (Rare, the V8 fix: core, dark rim, glints).
    - Added: Trail_Emerald (Epic), Trail_Ember (Legendary), Trail_Void (Mythic), Trail_Bubbles (Common, new), Trail_Snow (Uncommon, new), Trail_Petals "Blossom" (Rare, new), Trail_Starlight (Epic, new), Trail_Storm (Legendary, new).
  - PARTICLES, 14 rows (512 x 512 Grid4x4, or 128 sprites): Fx_Puff, Fx_Confetti, Fx_Leaf, Fx_Spark, Fx_Mote, Fx_Ring, Fx_AuraRing (sprite), Fx_Star, Fx_StarRing (sprite), Fx_Bolt, Fx_Snow (sprite), Fx_Coin, Fx_Seed (sprite), Fx_Wisp.
  - BEAMS, 1 row: Beam_Light (for Win_Beam).
  - Retired: the skeleton's Fx_EmberPuff sample. Its soot phase read as dirt on the hall floor; Fx_Puff tinted replaces it.
  - Also new: TRAIL_WIDTH, TRAIL_WIDTH_SCALE, TRAIL_ALPHA, TODAY and BEAM_USES.
- EFFECTS, 35 rows. They replace the skeleton's Kill_EmberPuff row and its empty Trail_Sparks row:
  - KillFx A and B (6 + 6): Kill_Poof, Kill_Confetti, Kill_Leaves, Kill_Pumpkin, Kill_Thunder, Kill_Star.
  - Aura A and B (5 + 5): Aura_Fireflies, Aura_Leaves, Aura_Frost, Aura_Ember, Aura_Void.
  - WinFx AB (5): Win_Confetti, Win_Fireworks, Win_Gold, Win_Beam, Win_Starfall.
  - Trail particles: A Trail_Void; B Trail_Sparks, Trail_Petals, Trail_Emerald, Trail_Starlight, Trail_Ember, Trail_Storm, Trail_Void.
- check_caps(direction) now counts these scenes:
  - hub = 3 full auras + 3 quiet auras + 6 trails + a KillFx + a WinFx
  - match = the larger of (2 KillFx + 8 trails) and (1 KillFx + a WinFx + 8 trails)
  - low-end = the low rates and bursts, with every aura quiet
- check_rules() is new. It checks the glow step per rarity, bursts and effects at most 40 live, no flash over 3 a second, and that Mythic, and only Mythic, has exactly one animated element.
- Assumptions changed, with reasons (written in the docstring):
  - GROUNDS are now the medians of the captures.
  - HUB_TRAILS = 6.
  - HUB_AURAS_FULL = 3.
  - KILLS_WITH_WIN = 1.
  - MAX_BURST = 40.
  - GLOW_STEP is new.
  - The Wrap seam gate is now exact. Rule: repaint the texture shifted half a texture along; it must equal itself rolled by half, within 1 level in 8 bits. The old step ratio is still reported. It had flagged a petal edge as a seam, and it passed a real seam in Storm's branches, which the new gate caught and which was then fixed.
- Final make_fx_tex.py check summary: `FX 50 textures; {'seam': 'PASS', 'capsA': 'PASS', 'capsB': 'PASS', 'rules': 'PASS'}`.
  - seam: 22 Wrap textures, worst roll difference 1 level.
  - caps A: hub 109/120, low-end 42.1/60; match 67/80 (fight 62), low-end 24/40.
  - caps B: hub 117/120, low-end 43.1/60; match 74/80 (fight 68), low-end 25/40.
  - rules: 0 faults.

SPEC: C:/Users/aiden/Documents/Claude/Projects/LifeIsRoblox/T-Interactive/games/voxelwars/reports/v1/wardrobe-art/f0-spec.md

PRINCIPLES CHECK:
- 1 World first: PASS — every effect lives on the character, at the kill spot or on the dressing-room clone. No panel is added; previews play on the stage, not in a list.
- 2 Show, don't tell: PASS — each item is its picture (a leaf trail shows leaves), and rarity shows through glow, width, lifetime and the Mythic's moving element. The board shows every effect on the rig, never a name alone.
- 3 Every action answers back: RISK — kill and win get motion and VFX on top of the existing feed and Victory stinger. The per-item sounds are suggestions with proposed keys only: no ids yet, and the Game Master must verify Roblox-authored audio.
- 4 One clear goal: PASS — nothing here adds on-screen text or competes with the goal chip; effects are short (at most 3 s), and auras stay at the feet in A.
- 5 The fair is alive: PASS — auras and trails put small motion on every player in the hub. Rings breathe at 0.5 Hz, and the LOD keeps it alive without crowding.
- 6 Players' words: PASS — item names are player words (Confetti Pop, Hearth Glow, Starfall Crown). Seconds and particle counts appear only on Aiden's board and the spec, never in game UI.
- 7 Phone first: RISK — the board reads at 375 px (checked). But effect readability on a phone at match distance is unproven until the F captures, especially B's soft glow on the bright grass and Sparks at 30 studs (V8). The low-end path halves everything.
- 8 Calm, kind and honest: PASS — Thunderclap flashes exactly once and nothing strobes. No blood, gore, skulls or shattering; KillFx is playful or heroic. Per-item odds come from the P table, and nothing is a countdown.
- 9 Test hooks never shape the UI: PASS — no UI is built. C134 reads live counts and ranges from emitters and the server, and the board's Names are the cosmetic row Ids.

HANDOFF:
- none (board)

ISSUES:
- #1 [MEDIUM]: Particle Size scale is unproven
  - Location: EFFECTS size keys (tools/kit/make_fx_tex.py); every board frame.
  - Expected: the Size values give the drawn sizes. Actual: the board draws Size as the card's width in studs, which is a pre-Studio assumption.
  - Impact: if Roblox draws particles larger or smaller, every effect's scale and the caps' feel shift.
  - Fix: experience-designer (F build) — capture one burst beside a 2-stud part in Studio and rescale the Size rows before tuning anything else.
- #2 [MEDIUM]: Hub cap scope is ambiguous
  - Location: MetaConfig HubWorldFx Effects.ParticleCap = 250 vs Part B's hub 120.
  - Expected: one stated budget. Actual: this board treats 120 as cosmetic-only, beside the world's 250.
  - Impact: if the budget is shared, B's hub (117) does not fit.
  - Fix: architect — state in the Slice 11 blueprint whether 120 is cosmetic-only.
- #3 [LOW]: Textured trails need attachments at ±Width/2 and new sequences
  - Location: CosmeticService.attachTrail (CosmeticService.luau 240-266; today ±0.8, WidthScale 1→0, Transparency 0.2→1, Color = row colours).
  - Expected: the F0 trail rules (Width by rarity, WidthScale 1→0.55, Transparency 0→0.2→1, Color white, Texture, TextureMode Wrap, TextureLength 4 x Width, LightEmission).
  - Actual: the flat-ribbon code.
  - Impact: without them the textures squeeze into slivers.
  - Fix: luau-scripter (Slice 11, after the pick) — move the trail build into Shared.Wear with these row fields.
- #4 [LOW]: art/kit/fx/board holds 45 MB of PNG frames and strips that can be regenerated
  - Location: art/kit/fx/board/.
  - Expected: a commit carries only what is needed. Actual: board PNGs sit beside the 1.7 MB of textures, manifest and checks.
  - Impact: repo bloat if committed wholesale.
  - Fix: Game Master — commit tools/kit/*.py, art/kit/fx/{crisp,soft,fx-*.json,fx-contact.png} and the board folder (3.9 MB of JPEG); git-ignore art/kit/fx/board/ or leave it uncommitted.
- #5 [LOW]: The KillFx rate limit and reach need a home
  - Location: Slice 11 KillFx remote (not yet designed).
  - Expected: the server sends to clients within 120 studs, at most one KillFx a killer every 0.5 s; each client plays at most 2 and none after the WinFx; the client receives a row index and a server-computed position.
  - Actual: only proposed here.
  - Impact: without the limits, the match cap (80) is not guaranteed.
  - Fix: architect — specify it in the blueprint; luau-scripter builds it.

WAITING ON AIDEN:
- pricing: whether any effect set (Void, Star, Storm) becomes a season or Robux set, or all stay crate and Shop items (board open question 5). The F0 pick itself is the board's design gate: four rows, A or B each.

READY FOR REVIEW
