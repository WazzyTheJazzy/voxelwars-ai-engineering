# F0 experience spec: textured trails and the KillFx, Aura and WinFx slots

Release 2 "Wardrobe", Part B Slice 11. Written 2026-11-10 by experience-designer (board mode) for the architect, who turns it into
the Slice 11 blueprint after Aiden's pick on the F0 board (`reports/v1/wardrobe-art/f0-board/index.html`).

Every number here comes from `tools/kit/make_fx_tex.py` (`art/kit/fx/fx-manifest.json`, `fx-checks.json`); the storyboard frames
come from `tools/kit/render_fx_board.py`. They are pre-Studio approximations: section 9 lists what the F Studio captures must prove.

## 1. What the player gets

- **Trails that are pictures, not smears.** Ten trails, each a textured ribbon (leaves, sparks, emeralds, flame, a strip of night,
  bubbles, snow, petals, starlight, a storm bolt) that widens and lasts longer as rarity rises. Sparks stops being the thinnest
  trail (buglist V8).
- **A kill that answers back.** A short effect where the bot or player fell, seen by everyone within 120 studs, playful or heroic,
  never cruel.
- **Something to show off in the hub.** An aura round your feet (and, in direction B, up your body) while you stand in the hub and
  in the dressing room. Never in a match.
- **A win that feels like one.** A two-to-three-second effect on the winner: confetti, fireworks, a coin fountain, a beam of
  light or a crown of stars.
- **One rule for rarity.** No glow below Epic; glow rises through Epic, Legendary and Mythic; a Mythic always has one thing that
  keeps moving (a turning ring, a twinkle stream, a turning star crown).

No voxel or pixel art anywhere: on 2026-11-10 Aiden asked for custom Blender models instead of voxel hats and accessories, so the
first draft's blocky direction was dropped and both directions are crafted, non-voxel looks.

## 2. Aiden's choices (four independent rows; he may mix)

| Row | A "Crisp Cut" | B "Glow Forge" |
|---|---|---|
| Look | Clean stylised shapes: flat colour bands, hard anti-aliased edges, a 2 px ink line on solid sprites, no halos | Soft painterly glow: gradients, noise, a halo of the sprite's own colour on glow sprites |
| KillFx tone | Playful pop: bursts out from the body and falls, 0.9-1.5 s | Heroic burst: a ring runs along the ground, then a column rises, 0.9-1.5 s |
| Aura loudness | Quiet: a ground ring and up to 6 motes, on everyone in view | Full body: ring, up to 9 rising motes and a glow behind you; full on you and the 2 nearest players, quiet beyond |
| Trail shape | Ribbon only (the Mythic adds its 3-particle twinkle stream) | Ribbon plus 2-4 particles from Rare up |

Trade-offs: A reads better on the bright grass and the warm hall floor (both grounds are bright: the captures' medians are
#9BE362 grass, #94D2EE sky, #F4AC4A floor) and costs less (match 67 of 80); its Epic-and-up glow has less to work with. B looks
more expensive and dramatic but loses contrast on bright grounds, covers some of the outfit with the full-body aura, and runs near
the caps (hub 117 of 120).

## 3. The moments, with timings

| Moment | When | What the player sees | How long |
|---|---|---|---|
| Trail | Always on while worn (hub and match); the slot text says "follows you as you drop into a match" | A ribbon from the root's back: Width 1.6 (Common, Uncommon), 1.8 (Rare), 2.0 (Epic), 2.2 (Legendary, Mythic) studs | Lifetime 0.5 / 0.6 / 0.7 / 0.8 s by the same steps; after you stop, the ribbon ages out in that time |
| KillFx | The kill (MatchEvents "Death"), at the victim's position; sent by the server to every client within 120 studs | Frames 0, 0.12, 0.3, 0.6, 1.0 s on the board; the victim plays Death, the killer Kill_Flex | 0.9-1.5 s by item |
| Aura | While the wearer stands in the hub, and on the dressing-room clone | A loop: ring at the feet, motes or leaves or snow or embers or stars | Loops; each ring particle fades in and out over 4 s, so it breathes |
| WinFx | The match win, on the winner; also previewed on the dressing-room clone | Frames 0, 0.3, 0.8, 1.4, 2.2 s on the board; the winner dances (Win_Dance1) | 1.8-3.0 s by item |
| Dressing room | Trying a KillFx or WinFx card (the room from Aiden's dressing-room pick A, the warm room) | The effect plays once on the stage clone or a stage dummy; an aura loops; the clone walks in place on the Trail tab so the ribbon draws | Replays on each tap |

## 4. Feedback for every action

| Action | Sound (suggestion) | Motion | VFX | Number |
|---|---|---|---|---|
| A kill | A: soft pop with a paper flutter (0.3 s). B: low warm whump with a rising chime (0.5 s). Thunderclap: a short rumble, never a sharp crack. 3D from the spot, same 120-stud reach, rate-limited with the effect | Killer: Kill_Flex (exists) | The equipped KillFx | The kill feed line (exists) |
| A win | A short item sparkle under the existing Victory stinger: confetti pop, three soft firework thumps, coin jingle, choir swell (beam), chimes (starfall); under 1 s each | Win_Dance (exists) | The equipped WinFx | Existing win screen |
| Wearing an aura in the dressing room | Optional tiny shimmer on equip (0.4 s) | `pop` on the Wear button | The aura on the clone | none |
| Wearing a trail | Optional soft whoosh when the drop starts (0.4 s) | Clone walks in place on the Trail tab | The ribbon | none |
| Previewing a KillFx / WinFx card | The slot's sound once | none | The effect once on the stage | none |

Sound keys to propose (the Game Master verifies Roblox-authored library ids before any reach Config.Audio): `FxKillPop`,
`FxKillBurst`, `FxKillThunder`, `FxWinConfetti`, `FxWinFireworks`, `FxWinCoins`, `FxWinBeam`, `FxWinStars`, `FxAuraOn`,
`FxTrailDrop`. One family of soft, warm sounds; no ticking, no slot-machine sounds.

## 5. Rarity steps (same in both)

| Rarity | Glow (LightEmission ceiling) | Trail width / lifetime | Extra |
|---|---|---|---|
| Common | 0 | 1.6 studs / 0.5 s | |
| Uncommon | 0 | 1.6 / 0.5 | |
| Rare | 0 | 1.8 / 0.6 | |
| Epic | 0.5 | 2.0 / 0.7 | |
| Legendary | 0.8 | 2.2 / 0.8 | |
| Mythic | 1.0 | 2.2 / 0.8 | exactly one animated element |

Glow is a layer on top of a solid body, never the whole effect: additive light washes out on both bright grounds, and it turns a dark
body see-through (Void's ribbon has LightEmission 0 for that reason; its glow is the twinkle stream). `check_rules()` fails any
emitter over its step, any Mythic without exactly one animated element, and any lower item with one.

## 6. Rules the code must keep (same in both)

- **KillFx reach and rate.** The server sends a KillFx only to clients within 120 studs of the kill. Proposed limits: a killer's
  KillFx at most once every 0.5 s; each client plays at most 2 at once and drops the rest; no new KillFx once the WinFx starts (the
  match is over). The kill feed still shows every kill.
- **Aura.** Hub and dressing room only; LockedToPart so it follows you. Direction B's LOD: full tier on you and the 2 nearest
  players, quiet tier (ring and a third of the motes) for everyone else; on the low-end path every aura is quiet.
- **Low-end path** (saved graphics level at or below Theme.Fx.LowQualityLevel 3): bursts halved, aura rates cut to a third, trail
  particles off (the ribbon stays), body glows off.
- **Game limits.** No Emit over 40 sprites and no effect over 40 live (Theme.Fx.MaxBurstSprites); nothing flashes more than 3 times
  a second (Theme.Fx.MaxFlashesPerSecond): Thunderclap's bolt is lit 0.15 s once, the motes breathe at 0.5 Hz.
- **Trails.** Every textured trail: Color white (the texture carries colour; Color and Color2 stay the Locker swatch), FaceCamera,
  WidthScale 1 to 0.55, Transparency 0 to 0.2 at 60% to 1, TextureMode Wrap, TextureLength = 4 x Width (the 512 x 128 texture stays
  square in the world), attachments at plus and minus Width / 2 (today 0.8 for all).
- **Glows behind the body.** B's body glow uses ZOffset -2.5 so it sits behind the character, not through it; the Starfall crown
  faces the camera round the head with ZOffset -1.2 (a flat ring above the head is a thin line from a player's camera).
- **Safety.** No blood, no gore, no shattering or skulls; KillFx stays playful or heroic; nothing copies a known game, film or brand
  effect. Fits a Minimal label and the 16+ audience alike.

## 7. VFX kit

Textures per look (A `art/kit/fx/crisp/`, B `art/kit/fx/soft/`), 25 each:

| Kind | Keys | Size, layout |
|---|---|---|
| Trails | Trail_Leaves, Trail_Sparks, Trail_Emerald, Trail_Ember, Trail_Void, Trail_Bubbles, Trail_Snow, Trail_Petals, Trail_Starlight, Trail_Storm | 512 x 128, Wrap |
| Particle books | Fx_Puff, Fx_Confetti, Fx_Leaf, Fx_Spark, Fx_Mote, Fx_Ring, Fx_Star, Fx_Bolt, Fx_Coin, Fx_Wisp | 512 x 512, Grid4x4 (16 frames) |
| Sprites | Fx_AuraRing, Fx_StarRing, Fx_Snow, Fx_Seed | 128 x 128, None |
| Beam | Beam_Light (Win_Beam) | 512 x 128, Wrap |

Files: A 492 KB, B 1,098 KB in all; 13.0 MB of memory per look before Roblox compresses it, against the 150 MB GraphicsTexture
budget a scene has. Tinted textures are white or cream so one book serves several items (confetti: three emitters, one colour
each, since a particle has one Color sequence).

Emitter plans: `EFFECTS` in `tools/kit/make_fx_tex.py` (and `fx-manifest.json`): per emitter its texture, Rate, Lifetime, burst and
emit times, shape, direction and spread, speed, acceleration, drag, Size and Transparency sequences, Color, LightEmission,
orientation (facing the camera or flat on the ground), RotSpeed, flipbook mode and rate, ZOffset, Squash, quiet and low-end rates.

Live particles at the worst moment (Rate x longest Lifetime + every burst):

| Slot | A (each item) | B (each item) |
|---|---|---|
| Trail particles | 0; Void 3 | 0 (Common, Uncommon); Sparks 2, Blossom 2, Emerald 3, Starlight 3, Ember 3, Storm 3, Void 4 |
| KillFx | Poof 14, Confetti Pop 18, Leaf Pile 16, Pumpkin Pop 19, Thunderclap 16, Starburst 17 | 13, 17, 16, 17, 18, 18 |
| Aura (full / quiet / low-end) | every aura 8 / 8 / 3 | Fireflies, Leaf Swirl, Frost Ring 12 / 5 / 3; Hearth Glow, Void Ring 11 / 5 / 3 |
| WinFx (same in both) | Confetti Shower 22, Fireworks 24, Gold Rush 23, Victory Beam 21 (+ the Beam), Starfall Crown 21 | same |

## 8. Scene caps (check_caps, both PASS)

Caps: 120 live in the hub, 80 in a match, half of each on a low-end device. These are cosmetic particles; the hub's world effects
keep their own budget (MetaConfig HubWorldFx `ParticleCap = 250`), which is an open question for the architect (section 11).

| Scene | A | B |
|---|---|---|
| Hub | 3 x 8 + 3 x 8 + 6 trails x 3 + KillFx 19 + WinFx 24 = **109** / 120; low-end 42 / 60 | 3 x 12 + 3 x 5 + 6 x 4 + 18 + 24 = **117** / 120; low-end 43 / 60 |
| Match, fighting | 2 KillFx x 19 + 8 trails x 3 = 62 | 2 x 18 + 8 x 4 = 68 |
| Match, the win | 1 KillFx 19 + WinFx 24 + trails 24 = **67** / 80; low-end 24 / 40 | 18 + 24 + 32 = **74** / 80; low-end 25 / 40 |

Assumptions changed at F0, each with its reason in the tool's docstring: the grounds (sampled from the captures), trails counted in
the hub (`CosmeticService.Dress` attaches the DropTrail there too, lines 401-402), B's aura LOD (3 full of 6 in view; C134), only
the deciding kill overlapping the WinFx, the burst cap 40 from Theme.Fx, and the Wrap seam gate made exact (the recipe repainted
half a texture along must match itself rolled by half, within one 8-bit level; the old step ratio flagged a petal edge on the wrap column as a seam and
missed a real one in Storm).

## 9. What the F Studio captures must prove

1. Particle Size scale (the board draws Size as the card width in studs); adjust the Size rows if Roblox draws it larger.
2. Thunderclap's bolt as a tall card (Squash, about 0.3 wide for 1 tall) and a single flash.
3. Loop books with FlipbookStartRandom do not move in step; OneShot books end with the particle.
4. LightEmission 0.5-1 over the grass and the warm floor: the solid body still reads.
5. Trails: Width from the attachments, WidthScale and Transparency sequences, square Wrap texels, and Sparks readable at 30 studs
   on a phone (V8).
6. ZOffset -2.5 puts B's body glow behind the character; the Starfall crown sits behind the head.
7. C134: hub at most 120 with 6 auras and the previews, an 8-player match at most 80, half on the low-end path; KillFx only within
   120 studs; no aura in a match; B's aura LOD.
8. Playtester Test 7: GraphicsTexture within 150 MB with the dressing room open and in an 8-player match.

## 10. Proposed rows for the P pool table

| Id | Name | Slot | Rarity | Crates | Set | Status |
|---|---|---|---|---|---|---|
| Trail_Leaves | Falling Leaves | DropTrail | Uncommon | Wood | Autumn | upgraded |
| Trail_Sparks | Sparks | DropTrail | Rare | Wood+Gem | - | upgraded |
| Trail_Emerald | Emerald Dust | DropTrail | Epic | Gem | Emerald | upgraded |
| Trail_Ember | Ember | DropTrail | Legendary | Gem | Ember | upgraded |
| Trail_Void | Void | DropTrail | Mythic | Gem | Void | upgraded |
| Trail_Bubbles | Soap Bubbles | DropTrail | Common | Wood | - | new |
| Trail_Snow | Snow Flurry | DropTrail | Uncommon | Wood | Frost | new |
| Trail_Petals | Blossom | DropTrail | Rare | Wood+Gem | - | new |
| Trail_Starlight | Starlight | DropTrail | Epic | Gem | Star | new |
| Trail_Storm | Storm | DropTrail | Legendary | Gem | Storm | new |
| Kill_Poof | Poof | KillFx | Common | Wood | - | new |
| Kill_Confetti | Confetti Pop | KillFx | Uncommon | Wood | - | new |
| Kill_Leaves | Leaf Pile | KillFx | Rare | Wood+Gem | Autumn | new |
| Kill_Pumpkin | Pumpkin Pop | KillFx | Epic | Gem | Autumn | new |
| Kill_Thunder | Thunderclap | KillFx | Legendary | Gem | Storm | new |
| Kill_Star | Starburst | KillFx | Mythic | Gem | Star | new |
| Aura_Fireflies | Fireflies | Aura | Uncommon | Wood | - | new |
| Aura_Leaves | Leaf Swirl | Aura | Rare | Wood+Gem | Autumn | new |
| Aura_Frost | Frost Ring | Aura | Epic | Gem | Frost | new |
| Aura_Ember | Hearth Glow | Aura | Legendary | Gem | Ember | new |
| Aura_Void | Void Ring | Aura | Mythic | Gem | Void | new |
| Win_Confetti | Confetti Shower | WinFx | Uncommon | Wood | - | new |
| Win_Fireworks | Fireworks | WinFx | Rare | Wood+Gem | - | new |
| Win_Gold | Gold Rush | WinFx | Epic | Gem | - | new |
| Win_Beam | Victory Beam | WinFx | Legendary | Gem | - | new |
| Win_Starfall | Starfall Crown | WinFx | Mythic | Gem | Star | new |

21 new rows: the Wood crate gains 10, the Gem crate 15 (4 sit in both). Leaf Pile, Pumpkin Pop and Thunderclap pair with the
kill messages Leaf Rake, Pumpkin Pie and Thunder.

## 11. Open questions

For Aiden (on the board):
1. Which look, A Crisp Cut or B Glow Forge; and A, B or a mix for KillFx tone, aura loudness and trail particles?
2. Trail width rising with rarity (1.6 to 2.2 studs) or one width for all?
3. Should a KillFx play on bot kills too (bots never count toward saved Kills)?
4. Is 21 new effect rows the right size for the P table; should Snow Flurry wait for a winter season row?
5. Any of these as a season or Robux set (Void, Star, Storm), or all through crates and the Shop? (pricing gate)

For the architect:
6. Is the hub's 120 cap for cosmetic particles only, beside HubWorldFx's 250, or a shared budget? (This spec assumes cosmetic only.)
7. Where the KillFx rate limit and the "at most 2 at once" live (server per killer, client per receiver), and the remote's shape
   (an index into the KillFx rows plus a position the server computed, never a client position).
