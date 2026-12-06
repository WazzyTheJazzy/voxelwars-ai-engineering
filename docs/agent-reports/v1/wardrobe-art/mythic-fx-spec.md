# Mythic effects spec: one fixed effect on each Mythic hat and cape

Release 2 "Wardrobe", Part B Slices 10 and 11. Written 2026-11-10 by experience-designer (board mode) for the architect, who turns
it into the blueprint after Aiden's answers on the Mythic board (`reports/v1/wardrobe-art/mythic-board/index.html`).

**Approved by Aiden, 2026-11-10** (relayed by the main session): "Bigger works, I like the Mythic effects. Let's add weaker
effects for legendary items as well."
- The four effects are approved as on the published board (https://claude.ai/artifact/AWmSX2VAXRRM2W3mm9D8K4,
  round 2, the bigger size): Ember Spiral, Prism Rays, Meteor Shower, Starwell. Do not change them.
- He has not answered the match rule, the two-Mythic rule or the names. The proposals in section 2 stand until he does.
- Next: a Legendary tier of weaker effects (`legendary-fx-brief.md`).
- **The Legendary tier was approved on 2026-11-11 and is frozen too** (section 11). Both tiers are pinned by sha1 in
  `art/kit/fx/frozen.json`, and the tools refuse to write over them.

**Round 2 (the Game Master's review, same day).** Round 1's effects were too small and too quiet for Aiden's ask. Within the same
particle budgets, each effect now has:
- one large, soft **body** element (1.6 to 1.9 live particles) that fills the effect's space, with the small particles riding in
  and round it;
- a measured **envelope**, held by `check_mythic_rules`;
- a quiet tier that keeps the body and cuts the small particles to a trickle.

Two simulator faults were also fixed:
- Particles were spawned at random times; Roblox spawns them at a steady interval.
- A Rotation range set together with RotSpeed was dropped.

Every number here comes from `tools/kit/make_fx_tex.py --mythic all` (`art/kit/fx/mythic/mythic-manifest.json`,
`mythic-checks.json`). The frames come from `tools/kit/render_fx_board.py --mythic all`. They are offline Blender renders, not
Studio captures: section 9 lists what the F Studio captures must prove.

## 1. What the player gets

Aiden (2026-11-10): "For the special mythic items I want unique vfx effects that sit on the hats or cape that are tied to the theme
of the clothing (think tf2 unusuals)."

- **Each Mythic hat and cape has its own effect.** It is fixed to the item, never a random roll, and grows out of the item's own
  theme and palette.
- **It reads across the hub.** A hat's effect fills a space about 1.5-2 studs above the hat's top, and 1.5-2 head widths wide (the
  head is 1.5 studs). A cape's effect rises above the shoulders and reaches out past the arms.
- **The item stays readable.** The body sits behind the head or the body (ZOffset) and is see-through. The face, the hat and the
  cape read through it.
- **The player-facing name of the slot is "Mythic effect".** The item card says, for example, "Mythic effect: Ember Spiral".
- **The item's own moving part stays.** Flame cores pulse, the star trail shimmers, rifts breathe, crystals turn.

| Item | Effect | What you see | Live particles: full / quiet (low-end half) | Envelope (measured) |
|---|---|---|---|---|
| Flame Halo (`W0B_Hat_FlameHalo`) | **Ember Spiral** | A tall, soft column of heat shimmers over the ring of flame. It is a haze with faint ripples, not a fire. Embers lift off the flame tips in a slow corkscrew that widens as it climbs, and now and then a spark pops from a tip. | 12.87 / 4.12 (6.44 / 2.06) | Body: 2.01 studs above the hat's top, 2.37 wide (1.58 heads). Furthest ember: 2.07 above, 3.48 wide (2.32 heads). |
| Prism Halo (`W1_Hat_PrismHalo`) | **Prism Rays** | A wide, soft corona of split light rings the crown, violet inside to rose outside, like thin cloud round the moon. Thin rainbow rays leave the turning crystals and reach out past it. Glints flash on the crystals, and rainbow spots drift round the head. | 12.2 / 3.6 (6.1 / 1.8) | Body: 1.53 above the hat's top, 3.13 wide (2.08 heads; the hat itself is 1.5). Furthest ray: 1.55 above, 4.83 wide (3.22 heads). |
| Starfall Cape (`W0_Cape_Starfall`) | **Meteor Shower** | A wide band of night sky, a little Milky Way, lies across the shoulders behind the head, its wings reaching out past the arms. Shooting stars launch from it and fan out down and past the cape, dropping off the hem with their sparkle tails. A few stars twinkle over the shoulders. | 11.4 / 3.72 (5.7 / 1.86) | Body: 1.58 above the shoulders, 2.14 out from the spine (the arms end at 1.5). Furthest star: 2.75 out. |
| Void Cape (`W0_Cape_Void`) | **Starwell** | A slow well of night sky turns behind the cape, rising above the shoulders and out past the arms. Lavender motes drift in and are drawn into the middle of the cape, where the rifts breathe and a soft light glows. | 11.5 / 3.95 (5.75 / 1.98) | Body: 0.76 above the shoulders, 1.77 out from the spine. |

**Originality.** The idea comes from Aiden's reference: a constant, slow effect that sits on a rare item. The looks and the names do
not.
- Ember Spiral has no flame column and no fire plume. Its body is a see-through haze with heat ripples and no flame tongues. The
  only flame is the hat's own ring.
- Prism Rays has no circling rings or planets, and no rays of light streaming up from the hat. Its body is a corona, the coloured
  ring thin cloud makes round the moon, coloured by radius and set behind the head. Its rays split outward from our own crystals.
- Starwell has no vortex over the head. It is a pool of stars on the back of the cape.
- Meteor Shower has no cloud over the head. It is a band of sky across the shoulders, as the Starfall Cape's own shooting star
  suggests.
- Every name is new.

**Kid safety.**
- Warm, light, friendly palettes.
- Nothing scary: Starwell is a galaxy, not a dark hole.
- Nothing flashes more than 3 times a second: glints and sparkles at most 2.4 a second.
- Fits the Minimal label and the 16+ audience alike.

## 2. Aiden's choices (on the board)

1. **Each effect:** yes, or what to change.
2. **The match rule:** the effect shows in matches at its quiet tier (the body plus a trickle), on you and the nearest wearer within
   60 studs, and pauses while a WinFx plays. Full tier in matches does not fit the 80 cap: it would need about 106 (section 7).
3. **The two-Mythic rule:** one effect a player, and a Mythic hat's wins over a Mythic cape's. The alternative is a small
   "Show effect: hat / cape" switch on the dressing room's Mythic line.
4. **The names:** Ember Spiral, Prism Rays, Meteor Shower, Starwell.

The look follows Aiden's F0 pick. Every new texture is drawn in both of F0's looks, A "Crisp Cut" (`crisp/`) and B "Glow Forge"
(`soft/`). The board shows B, with a strip of A per item.

## 3. The moments

| Moment | What the player sees | Hears | How long |
|---|---|---|---|
| Wear a Mythic hat or cape (dressing room) | The clone wears it. The body fades in over about 1 s and the small particles start. It is never a burst. | A short themed equip sound (section 8) under the existing wear sound | 0.5 s sound, then the effect loops |
| Idle in the hub | The effect loops at its tier: full on you and the nearest wearer, quiet on the other wearers in view | Nothing; no looping sound | Loops; each body particle lives 3.2-4 s, so two always cross-fade |
| Walk or run | World-space particles trail a little: embers and rays stream behind, and sparkles fall behind the hem. Locked parts ride their part: the bodies, the meteors and the well swing with the head or the cape's rows. | - | - |
| Match | Quiet tier on you and the nearest wearer, off beyond. Every effect pauses while the WinFx plays. | - | - |
| Open the dressing room | Other players' auras and Mythic effects pause (they are behind the room's walls). Your clone plays yours in full. | - | While the room is open |

## 4. Attachments and emitters

**Frames.**
- **Hats.** Positions are in the seat frame: origin at the head-top centre, +Y up, -Z the character's front. This is the frame of
  `wear-hats.fbx`.
  - If Import 3D keeps the FBX origin as the MeshPart's pivot, use the seat-frame numbers.
  - If it centres the MeshPart on its box, use the "MeshPart-relative" column: the seat position minus the manifest's `centre`.
- **Capes.** Positions are row-local, on the hinged rows `<key>_Row1` to `_Row5`. Each row's origin is its hinge pivot, with the
  cape's axes at rest, so an attachment rides its row's swing.

**Emission.** An emitter on an Attachment is assumed to emit from a point. Every ring of spawns comes from the one moving attachment
(the orbit loop). "Tilt" is the attachment's orientation:
- `Bottom` tilt t: `Orientation = (-t, 0, 0)`, so -Y points down the row and out from the body.
- `Right` tilt t: the orbit loop adds `CFrame.Angles(0, 0, rad(t))`, which lifts the radial +X up by t degrees.

**Templates.** Size and Transparency are NumberSequence keys (time:value); Color is ColorSequence keys. Every emitter is in the
template with `Enabled = false`. The attributes `RateFull`, `RateQuiet` (0 = off on the quiet tier) and `Role` ("Body",
"Signature" or "Detail") drive the tiers. A body's quiet rate equals its full rate.

**The body element** (one per effect):
- at least 3 studs across, at most 2 live particles;
- long-lived (3.2-4 s) at a steady rate, so two cards always cross-fade;
- see-through (Transparency 0.22-0.45 at its peak);
- behind the head or the body (ZOffset -0.5 to -1.0), so the face, hat and cape read through it;
- LightEmission within the Mythic step: 0 for the dark well, 0.35 for the night band, 0.5-0.6 for the heat and the corona.

#### Mythic_FlameHalo: Ember Spiral on Flame Halo (`W0B_Hat_FlameHalo`)

| Attachment | Parent | Position (seat frame) | MeshPart-relative | Client loop |
|---|---|---|---|---|
| Mythic_Orbit | `W0B_Hat_FlameHalo` | (0, 0.75, 0) | (0.043, 0.2458, 0.0123) | orbit r 1, 120 deg/s, XZ plane; +X radial out |
| Mythic_Plume | `W0B_Hat_FlameHalo` | (0, 1.3, 0) | (0.043, 0.7958, 0.0123) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| heat plume (the body) on Mythic_Plume | Fx_HeatPlume | 0.6 / 0.6 | 3.2 | 0.12-0.2 | Top, (0, 0) | 0, 0 | 0:3.6 0.5:4 1:4.2 | 0:1 0.3:0.45 0.7:0.45 1:1 | #FFFFFF (painted) | 0.5 | yes, 0 | FacingCamera | None | -6-6, -4-4, -0.8 |
| embers (the signature) on Mythic_Orbit | Fx_Streak | 4.5 / 1 | 1.6-2.2 | 1-1.4 | Right tilt 80, (10, 10) | 0.6, 0.6 | 0:0.6 0.12:1.3 0.6:1.05 1:0.4 | 0:1 0.1:0 0.65:0.1 1:1 | 0:#FFF4D0 0.25:#FFB04A 0.55:#FF6A2A 1:#B8321A | 0.6 | no, 0.9 | VelocityParallel | Grid2x2 Loop 6 fps | 0, 0, 0 |
| sparks on Mythic_Orbit | Fx_Spark (F0) | 1.5 / off | 0.5-0.7 | 2-3 | Top, (40, 40) | -5, 1.2 | 0:0.35 0.25:0.8 1:0.2 | 0 | #FFE08A | 1 | no, 0.9 | FacingCamera | Grid4x4 OneShot | 0, 0, 0 |

Live particles: full 12.87, quiet 4.12; low-end 6.44 / 2.06. Envelope: body 2.01 studs above the hat's top, 2.37 wide (1.58 head
widths); the furthest ember 2.07 above, 3.48 wide (2.32 heads). Textures: new Fx_HeatPlume and Fx_Streak (512 KB uncompressed);
reused F0 Fx_Spark.

#### Mythic_PrismHalo: Prism Rays on Prism Halo (`W1_Hat_PrismHalo`)

- The recipe has the ring at R 1.0, with eight crystals standing on it up to about 0.66 above the seat.
- `<key>_Spin` turns the crystals once every 18 s.
- The attachments sit on the static hat MeshPart, not on the Spin part, so the rays sweep at their own 65 deg/s and catch every
  crystal.

| Attachment | Parent | Position (seat frame) | MeshPart-relative | Client loop |
|---|---|---|---|---|
| Mythic_Orbit | `W1_Hat_PrismHalo` | (0, 0.33, 0) | (0, 0.0072, 0) | orbit r 1, 65 deg/s, XZ plane; +X radial out |
| Mythic_Corona | `W1_Hat_PrismHalo` | (0, 0.65, 0) | (0, 0.3272, 0) | - |
| Mythic_Crown | `W1_Hat_PrismHalo` | (0, 0.6, 0) | (0, 0.2772, 0) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| corona (the body) on Mythic_Corona | Fx_Corona | 0.45 / 0.45 | 4 | 0 | Top, (0, 0) | 0, 0 | 0:3.3 0.5:3.6 1:3.8 | 0:1 0.3:0.45 0.7:0.45 1:1 | #FFFFFF (painted) | 0.6 | yes, 0 | FacingCamera | None | 0-360, 10-16, -1 |
| rays (the signature) on Mythic_Orbit | Fx_Shard | 3 / 1 | 1.4-1.8 | 1.3-1.7 | Right tilt 32, (12, 20) | 0.15, 0.75 | 0:0.25 0.15:1.25 0.7:1.1 1:0.35 | 0:1 0.15:0.05 0.75:0.25 1:1 | #FFFFFF (painted) | 0.7 | no, 0.9 | VelocityParallel | Grid2x2 OneShot | 0, 0, 0 |
| glints on Mythic_Orbit | Fx_Spark (F0) | 2 / off | 0.5-0.7 | 0.1-0.3 | Top, (180, 180) | 0, 0 | 0:0.3 0.3:0.85 1:0.2 | 0 | 0:#FFFFFF 1:#CDEBFF | 1 | no, 0.9 | FacingCamera | Grid4x4 OneShot | 0, 0, 0 |
| rainbow spots on Mythic_Crown | Fx_Caustic | 1.2 / off | 2.4-3 | 0.6-0.9 | Top, (180, 180) | 0.25, 0.6 | 0:0 0.2:0.85 0.8:0.75 1:0 | 0:1 0.2:0.3 0.8:0.45 1:1 | #FFFFFF (painted) | 0.6 | no, 0.9 | FacingCamera | None | 0-360, 60-120, 0 |

Live particles: full 12.2, quiet 3.6; low-end 6.1 / 1.8. Envelope: body 1.53 above the hat's top, 3.13 wide (2.08 head widths);
the furthest ray 1.55 above, 4.83 wide (3.22 heads). Textures: new Fx_Corona, Fx_Shard and Fx_Caustic (576 KB); reused F0 Fx_Spark.

#### Mythic_Starfall: Meteor Shower on Starfall Cape (`W0_Cape_Starfall`)

| Attachment | Parent | Position (row-local) | Client loop |
|---|---|---|---|
| Mythic_Sky | `W0_Cape_Starfall_Row1` | (0, 0.45, 0.35): above the collar, behind the neck | - |
| Mythic_Radiant | `W0_Cape_Starfall_Row3` | (0.1, 2.25, 0.4): behind the head, in the band | - |
| Mythic_Hem | `W0_Cape_Starfall_Row5` | (0, -0.62, 0.08): the hem | - |
| Mythic_Shoulders | `W0_Cape_Starfall_Row1` | (0, 0.05, 0.22): behind the shoulders | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| night sky (the body) on Mythic_Sky | Fx_Nebula | 0.45 / 0.45 | 4 | 0 | Top, (0, 0) | 0, 0 | 0:4.8 0.5:5.1 1:5.3 | 0:1 0.3:0.22 0.7:0.22 1:1 | #FFFFFF (painted) | 0.35 | yes, 0 | FacingCamera | None | -5-5, -3-3, -0.6 |
| shooting stars (the signature) on Mythic_Radiant | Fx_Meteor | 3 / 1.2 | 1.3-1.6 | 2.6-3.4 | Bottom tilt 6, (32, 6) | -1.2, 0 | 0:0.5 0.15:1.3 0.8:1.15 1:0.45 | 0:1 0.15:0 0.8:0.1 1:1 | 0:#FFFFFF 1:#E0D0FF | 1 | yes, 0 | VelocityParallel | None | 0, 0, 0 |
| hem sparkles on Mythic_Hem | Fx_Spark (F0) | 2.4 / off | 0.7-1 | 0.4-0.9 | Bottom, (80, 10) | -2.5, 0.5 | 0:0.2 0.3:0.6 1:0.12 | 0 | 0:#FFFFFF 1:#B26CFF | 1 | no, 0.6 | FacingCamera | Grid4x4 OneShot | 0, 0, 0 |
| shoulder twinkles on Mythic_Shoulders | Fx_Star (F0) | 1 / off | 1.8-2.4 | 0.45-0.7 | Top, (75, 25) | 0, 0.8 | 0:0 0.25:0.65 0.75:0.55 1:0 | 0:1 0.25:0.05 0.75:0.15 1:1 | #F6F2FF | 1 | yes, 0 | FacingCamera | Grid4x4 Loop 8 fps | 0, 0, 0 |

Live particles: full 11.4, quiet 3.72; low-end 5.7 / 1.86. Envelope: body 1.58 above the shoulders, 2.14 out from the spine (the arms
end at 1.5); the furthest star 2.75 out. Textures: new Fx_Nebula and Fx_Meteor (320 KB); reused F0 Fx_Spark and Fx_Star.

- **The band** (ZOffset -0.6) sits behind the head and the cape from a rear camera. Its wings show above the shoulders and past the
  arms.
- **The meteors** are locked to Row3. At idle and walking they run down and beside the cape. At a full run (hem 50 deg) the lower
  cape swings past the path of the stars falling at its middle.

#### Mythic_Void: Starwell on Void Cape (`W0_Cape_Void`)

| Attachment | Parent | Position (row-local) | Client loop |
|---|---|---|---|
| Mythic_Well | `W0_Cape_Void_Row3` | (0, 0.3, 0.42): the upper middle of the cape, 0.42 out | - |
| Mythic_Orbit | `W0_Cape_Void_Row3` | circle round (0, 0.3, 0.42) | orbit r 1.5, -50 deg/s, in the cape's plane (XY); +X radial out |
| Mythic_Core | `W0_Cape_Void_Row3` | (0, 0.3, 0.46) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| the well (the body) on Mythic_Well | Fx_Swirl | 0.5 / 0.5 | 4 | 0 | Top, (0, 0) | 0, 0 | 0:4 1:4.6 | 0:1 0.3:0.42 0.7:0.42 1:1 | #FFFFFF (painted) | 0 | yes, 0 | FacingCamera | None | 0-360, -22, -0.5 |
| drawn-in motes (the signature) on Mythic_Orbit | Fx_Streak | 5 / 1.3 | 1.3-1.5 | 0.95-1.05 | Left (inward), (8, 8) | 0, 0 | 0:0.25 0.2:0.7 0.85:0.45 1:0.1 | 0:1 0.15:0.05 0.8:0.2 1:1 | 0:#F4E8FF 0.5:#C89AFF 1:#7A4FD0 | 1 | no, 1 | VelocityParallel | Grid2x2 Loop 6 fps | 0, 0, 0 |
| the light in the rifts on Mythic_Core | Fx_Mote (F0) | 0.8 / off | 2.5 | 0 | Top, (0, 0) | 0, 0 | 0:0.6 0.5:1.1 1:0.6 | 0:1 0.4:0.55 0.6:0.55 1:1 | #C89AFF | 1 | yes, 0 | FacingCamera | Grid4x4 Loop 8 fps | 0, 0, 0.1 |

Live particles: full 11.5, quiet 3.95; low-end 5.75 / 1.98. Envelope: body 0.76 above the shoulders, 1.77 out from the spine.
Textures: new Fx_Swirl (256 KB) and Fx_Streak (shared with Ember Spiral); reused F0 Fx_Mote.

- The well keeps its round-1 size, as the Game Master asked. It moved up 0.6 studs and its arms reach a little further, so it
  rises above the shoulders.
- Its LightEmission is 0: it is a dark body, and additive light would turn it see-through (F0's rule).

## 5. Code items (client only; no remote, no server state, no data change beyond a row field)

1. **Row field.** Each Mythic wearable's cosmetic row gains `MythicFx = "<effect key>"`. A new Mythic item is a new row plus a
   template, with no new code.
2. **Templates** (experience-designer build mode, after Aiden's answers): `ReplicatedStorage.Assets.Fx.Mythic.<effect key>`.
   - A Folder of Attachments named as above.
   - Attributes on each Attachment: `Parent` ("Hat" or "Row1".."Row5"), and for the orbit `OrbitR`, `OrbitDegs`, `OrbitPlane`
     ("XZ" or "XY") and `Tilt`.
   - Each Attachment holds its ParticleEmitters (`Enabled = false`, with the `RateFull`, `RateQuiet` and `Role` attributes).
   - Textures come from the uploaded ids of `art/kit/fx/mythic/<look>/flipbooks/*.png` and F0's books.
3. **`Controllers.MythicFx`** (client):
   - **Dress.** When `Shared.Wear` dresses a character (hub, match, the dressing room clone), clone the template's attachments onto
     the hat MeshPart or the named cape rows. Only one effect a character: the hat's when a Mythic hat and cape are both worn.
   - **Rank.** Every 0.25 s, rank the wearers within 60 studs of your character by distance and give each a tier:
     - hub: you and the nearest wearer full, the rest quiet;
     - match: you and the nearest wearer quiet, the rest off;
     - beyond 60 studs: off.
   - **Apply** a tier only when it changes:
     - `emitter.Rate = (full and RateFull or RateQuiet) * (lowEnd and 0.5 or 1)`;
     - `emitter.Enabled = Rate > 0`;
     - off disables every emitter and lets live particles age out, so nothing pops.
   - **Pauses** (off until they end):
     - while a WinFx plays (its seconds + 0.5);
     - while your dressing room is open, for every character outside it (yours included; the clone plays yours in full).
   - **Low-end:** the saved graphics level is at or under `Theme.Fx.LowQualityLevel` (3), RewardFx's test.
4. **Orbit loop.** One `RenderStepped` connection moves every orbit attachment whose effect is not off: at most 6 in the hub and 2 in
   a match, one `CFrame` write each.

   ```lua
   local theta = (os.clock() * math.rad(degs)) % (2 * math.pi)
   if plane == "XZ" then -- a ring round the hat: +X radial out, tilted up by Tilt
   	att.CFrame = CFrame.new(centre) * CFrame.Angles(0, -theta, 0) * CFrame.new(r, 0, 0) * CFrame.Angles(0, 0, math.rad(tilt))
   else -- "XY", the cape's plane: +X radial out, so Left emits inward
   	att.CFrame = CFrame.new(centre) * CFrame.Angles(0, 0, theta) * CFrame.new(r, 0, 0)
   end
   ```

5. **Theme rows** (numbers, not code): `Theme.Fx.Mythic = { Range = 60, RankSeconds = 0.25, HubFull = 2, MatchQuiet = 2,
   LowEndRate = 0.5, WinPauseExtra = 0.5 }`.
6. **Performance.**
   - The worst case is 6 wearers in the hub (2 full, 4 quiet): 42.2 live particles in all.
   - Each effect has at most 4 emitters and 1 orbit.
   - There are no bursts and no per-frame tweens.
   - The bodies are 1.6-1.9 large, see-through cards per effect. That is the fill cost, and the F captures measure it (section 9).

## 6. The LOD and match rule (chosen) and why

**Hub:** full on you and the nearest wearer within 60 studs; quiet on the other wearers in view; off beyond 60 studs.
- Why the nearest one and not the nearest two: F0 direction B's full-body auras already use the hub's room. With two nearest, the
  hub floor would be 126.0 of 120 in B. With one it is 117.2 (B) and 108.2 (A).

**Match:** quiet on you and the nearest wearer within 60 studs; off beyond; paused during the WinFx.
- Why quiet: the brief's starting rule (full on you and the 2 nearest) is 100.6 (A) and 106.6 (B) of 80 while fighting, and 105.6
  and 112.6 at the win.
- What quiet keeps: the body stays at its full rate, so each effect keeps its shape (the heat, the corona, the band of sky, the
  well), with a trickle of its signature particles.

**Two Mythic items:** one plays, the hat's.
- Two full effects on one player double that player's share of every cap.
- A hat's effect reads from every side.
- The cape keeps its glow and its own moving part.

**Dressing room:** the room is enclosed and parented under the camera (dressing-room spec, "Lifecycle"). While it is open, other
characters' auras and Mythic effects pause. That is what lets F0's previews (KillFx + WinFx, 42-43 live) leave the hub floor's sum.

## 7. Caps (`check_caps_mythic`, both F0 directions; F0's own `check_caps` is unchanged and still PASS)

Worst case: 6 players in view, all wearing the heaviest effect, Ember Spiral (12.87 full, 4.12 quiet). The caps are F0's: hub 120,
match 80, half on low-end.

| Scene (chosen rule) | A | B | Cap | Gate |
|---|---|---|---|---|
| Hub floor: F0 hub without the previews + 2 full + 4 quiet | **108.2**; low-end 39.2 | **117.2**; low-end 39.2 | 120 (60) | PASS |
| Dressing room: your aura + trail + KillFx and WinFx previews + your Mythic in full | **66.9**; low-end 33.5 | **70.9**; low-end 34.5 | 120 (60) | PASS |
| Match, fighting: F0 fight + 2 quiet | **70.2**; low-end 22.1 | **76.2**; low-end 24.1 | 80 (40) | PASS |
| Match, the win: F0 win, Mythic paused | **67.0**; low-end 24.0 | **74.0**; low-end 25.0 | 80 (40) | PASS |
| F0's hub sum (previews beside the hub) + Mythic | 151.2 | 159.2 | 120 | not gating: the dressing-room pause removes it |

The brief's starting rule fails:

| Scene | A | B | Cap |
|---|---|---|---|
| Hub, F0 sum | 160.0 | 168.0 | 120 |
| Match, fighting | 100.6 | 106.6 | 80 |
| Match, the win | 105.6 | 112.6 | 80 |

**What has to give** (the open questions in section 10):
- Full effects in matches need the match cap to rise to about 106.
- Without the dressing-room pause, the hub's cosmetic cap must rise to about 160, beside HubWorldFx's own 250 (F0 open question 6).

## 8. VFX and sound kit

**New textures**
- Each is drawn in both looks, under `art/kit/fx/mythic/<crisp|soft>/flipbooks/`.
- 1.63 MB uncompressed per look (1,703,936 bytes). Files: 138 KB (A) and 406 KB (B).
- F0's books are reused by key, not copied.

| Key | Layout | Size | Used by | What it is |
|---|---|---|---|---|
| Fx_HeatPlume | sprite | 256 | Ember Spiral (body) | a tall soft column of heat: gold low, peach high, faint ripples, warm specks, no flame tongues |
| Fx_Streak | Grid2x2 Loop | 256 x 256 | Ember Spiral, Starwell | a hot dot with a soft tail, white (tinted); the head leads along the velocity; it breathes once a loop (1.5 Hz) |
| Fx_Corona | sprite | 256 | Prism Rays (body) | a wide soft ring of split light, coloured by radius, with a clear middle for the head |
| Fx_Shard | Grid2x2 OneShot | 256 x 256 | Prism Rays | a crystal sliver with the spectrum painted along it and a glint running down it |
| Fx_Caustic | sprite | 128 | Prism Rays | a spot of split light: a spectrum ring that RotSpeed turns |
| Fx_Nebula | sprite | 256 | Meteor Shower (body) | a wide, flat band of night sky (a little Milky Way): indigo, violet and lavender drifts, stars |
| Fx_Meteor | sprite | 128 | Meteor Shower | a four-point star head with a tapering lavender tail and three sparkles |
| Fx_Swirl | sprite | 256 | Starwell (body) | a well of night sky: a dark violet eye, two lavender arms, star specks |

**Sounds** (suggestions; the Game Master verifies Roblox-authored library ids). Played once on equip in the dressing room, never
looped on a character:

| Key | Sound | Length |
|---|---|---|
| `FxMythicEmber` | a soft crackle into a warm chime | 0.5 s |
| `FxMythicPrism` | a glass chime | 0.5 s |
| `FxMythicStarfall` | a short rising twinkle run | 0.5 s |
| `FxMythicVoid` | a soft low hum that opens into a chime; mysterious, not menacing | 0.6 s |

## 9. What the F Studio captures must prove

1. **Point emission.** Attachment emitters emit from a point, and every ring of spawns comes from the orbit loop.
2. **VelocityParallel** leads with the texture's top: the meteor's head first, the ember's hot end up. If it does not, set
   `Rotation = 180`.
3. **LockedToPart** on a hinged row's attachment follows that row's swing.
4. **ZOffset puts each body behind the head or the body without cutting through it:**
   - the heat plume, -0.8;
   - the corona, -1.0;
   - the band of sky, -0.6;
   - the well, -0.5.
   The face, the hat and the cape stay readable through it.
5. **Size scale** (F0 item 1): if Roblox draws particles at a different size, rescale the Size rows first. The envelopes in sections 1
   and 4 assume Size is the card's width in studs.
6. **Reading on a phone at 30 studs**, in the hub and over the arena. The offline phone frames (the board's far shots) read as
   follows:
   - Prism Rays: clearly.
   - Ember Spiral: the embers clearly; the heat haze faintly on the warm wall.
   - Starwell: as a violet arc beside the cape.
   - Meteor Shower: most weakly; the band is mostly behind the body from straight behind.
   If Meteor Shower does not read, raise the band's LightEmission toward 0.6 or its opacity.
7. **C134 extended.**
   - Hub floor at most 120 with 6 wearers; match at most 80; half on low-end.
   - Tiers switch without popping.
   - Pauses on the win and the dressing room.
   - One effect a player.
8. **Overdraw.** The large see-through bodies (4 to 5.3 studs across) on 6 wearers in the hub, at 60 fps on a mid phone in the
   MicroProfiler.
9. **Orbit cost:** at most 6 attachment moves a frame.
10. **Prism Halo:** the Spin part turns while the attachments stay on the still hat.
11. **Playtester Test 7:** GraphicsTexture within 150 MB with the new 1.63 MB (one look) added.

## 10. Open questions

For Aiden (on the board):
1. Each effect: yes, or what to change?
2. Mythic effects in matches at the quiet tier, or full (match cap raised to about 106)?
3. Two Mythic items: the hat's effect, or a hat / cape switch in the dressing room?
4. Keep the names Ember Spiral, Prism Rays, Meteor Shower and Starwell?

For the architect:
5. **The dressing-room pause.** Confirm that every aura and Mythic effect outside the open dressing room pauses. Without it, the hub's
   F0 sum plus Mythic is 151.2 (A) and 159.2 (B) of 120.
6. **One ranking?** Should one ranking drive B's aura tiers (you and the 2 nearest) and the Mythic tiers (you and the nearest)?
7. **The host files.**
   - The round-2 hats export moved Flame Halo's UV cell (sheet 3 to sheet 2) with the same geometry.
   - Prism Halo is its first build (22:14).
   - The capes' `_Row1` to `_Row5` export is still to come; the attachments assume each row's origin is its hinge.
   - Copies are in `art/kit/fx/mythic/hosts/`.


## 11. Legendary tier (round 3, 2026-11-10; brief `legendary-fx-brief.md`; reworked after the Game Master's review)

**Approved by Aiden, 2026-11-11** (relayed by the main session): "Yes to both." He was answering this board and an unrelated
product question.
- The four effects are approved as on the published board (https://claude.ai/artifact/TgD12ppDs8JsZdkicdKaff, round 2 with
  Lantern Drift on the built crown):
  - Crown: Gilded Gleam;
  - Ember Lantern Crown: Lantern Drift;
  - Phoenix Cape: Firefeathers;
  - Thunder Cape: Static Crackle.

  Do not change them.
- LOD: the Mythic rule, with one shared nearest-player ranking (11.3).
- Names: unchanged.
- **Frozen at the published size.** `art/kit/fx/frozen.json` pins, by sha1:
  - this tier's 27 files (textures, manifest, checks, contact sheet, host copies) and its board's 43;
  - the Mythic tier's 43 files and its board's 30.

  How the freeze works:
  - `make_fx_tex.py --legendary` and `--mythic` refuse to write a frozen tier's folder, and `render_fx_board.py` refuses its board
    (exit 3).
  - A rerun goes to `--out <folder>` or `--board <folder>`. It must equal the frozen manifest (texture paths aside), the checks
    and every pinned file, or it exits 2.
  - `-- --frozen all` checks every pinned file.
  - The working frames (`art/kit/fx/<tier>/board/`) are regenerable and not pinned. A frozen tier's rerun draws its frames in
    `<board>/frames-work`.
- The 2026-11-11 rerun into scratch equals the frozen files.
- Still open, for the architect: the one-effect-a-player order (11.7).

Aiden, after the Mythic board: "Bigger works, I like the Mythic effects. Let's add weaker effects for legendary items as well."
The four Mythic effects above are frozen. This run proves them unchanged:
- a scratch rerun of `make_fx_tex.py --mythic all` gives the same `mythic-checks.json` rules, caps and envelopes, the same 16
  texture sha1s and the same effect rows;
- the Mythic files on disk (43) and the Mythic board (30 files) match their sha1 baselines;
- F0 is unchanged as before.

**The rework.** The first Legendary pass stepped down too far: several frames showed almost nothing. The Game Master asked for about
half the Mythic presence: clearly an effect up close and at 15 studs, and a small effect, not a speck, at 30 studs. Each effect now
has:
- one small soft **accent**, gated against its Mythic counterpart's body;
- its live budget used up to the 6-particle limit, with steady spawns spread across the item;
- an envelope range with minimums as well as maximums.

The renderer counts the effect particles visible in every frame. Every view and loop frame with the effect on shows at least 3.

Every number below comes from `tools/kit/make_fx_tex.py --legendary all` (`art/kit/fx/legendary/legendary-manifest.json`,
`legendary-checks.json`). The board is `reports/v1/wardrobe-art/legendary-board/index.html`.

### 11.1 Which items, and the tier at a glance

**Mythic > Legendary > glow only.**
- Epic and below keep only their Neon glow steps: Epic 4%, Legendary 8%, Mythic 12% of the visible area.
- A Legendary effect sits on top of its 8% glow: a small accent that hugs the item, and a few particles.
- A Mythic effect is a big, soft body that fills the space round the item.

| Item | Effect | What you see | Mythic counterpart on the board |
|---|---|---|---|
| Crown (`W0B_Hat_Crown`) | **Gilded Gleam** | A thin ring of gold light hugs the top of the band, its bright arc running round. A shine slides over the band, catching each gem in turn. Gold dust drifts up off the points and fades about three quarters of a stud above the crown. | Prism Halo (Prism Rays) |
| Ember Lantern Crown (`W1_Hat_EmberLanternCrown`) | **Lantern Drift** | Tiny paper lanterns lift off the crown one after another, lit gold from below, and float up about a stud before they fade, over a soft pool of lantern light. The lanterns' glass winks with ember light. Rendered on the built crown: the lanterns rise from among its four corner lanterns. | Flame Halo (Ember Spiral) |
| Phoenix Cape (`W0_Cape_Phoenix`) | **Firefeathers** | A small warm glow sits at the hem. Glowing feathers lift off the cape's sides and lower rows and drift out behind, turning slowly as they fade. Warm sparks rise off the ember tips. | Starfall Cape (Meteor Shower) |
| Thunder Cape (`W0_Cape_Thunder`) | **Static Crackle** | A faint storm-blue glow sits round the lightning bolt. Little sparks of static crackle along the cape's edges and hem, two or three a second. Charged motes drift up off the cloud collar. | Void Cape (Starwell) |

**No effect on the other Legendary rows:**
- Name_Gold, Title_Legend, Frame_Ember and Kill_Thunder are UI slots, with no body to carry an effect.
- Trail_Ember and F0's Legendary trails, KillFx, Auras and WinFx are effects already.
- There is no Legendary class outfit: since 2026-11-11 every class outfit is its Class Kit's Epic outfit (`w0-spec.md` section
  12). If a Legendary one is added later, its effect is decided after that outfit pick.

**Original, and not a small Mythic.**
- Gilded Gleam is a gold sheen and a shine sliding over metal, not crystal rays or a corona.
- Lantern Drift is little paper lanterns over lantern light, not embers and a heat column.
- Firefeathers peel off the cape's sides, where Meteor Shower's stars streak down from a band of sky.
- Static Crackle is sparks along the cape's edges and a glow round its own bolt, not a well of stars, and not lightning over the
  head.
- Every name is new.

### 11.2 The limits (gated by `check_legendary_rules`, beside Mythic's)

| Limit | Legendary | Mythic (for comparison) |
|---|---|---|
| Body layer | none. One small accent instead: at most 45% of the counterpart Mythic body's size, LightEmission at least 0.1 under that body's (0 when the body's is 0), at most 1 live | one body, 3-5.3 studs |
| Emitters | at most 2, plus the accent | 3-4 |
| Other cards | at most 1.0 stud | - |
| Live particles, full / quiet | at most 6 / 2 | at most 13.5 / 4.5 |
| Envelope, hat | 0.7-1.05 studs above the hat's top; 1.15-1.65 head widths | body 1.45-2.3 above, 1.5-2.2 heads |
| Envelope, cape | at most 0.65 above the shoulders; 1.1-1.45 out from the spine; at least 1.8 down the cape from the shoulders | body 0.75-1.7 above, 1.7-2.3 out |
| Share of the mean Mythic reach | height at most 0.7, width at most 0.7, full particles at most 0.55 | - |
| Client loops | none, unless one small orbit is the whole idea (Gilded Gleam's shine) | at most 1 |
| LightEmission | at most 0.8 (the Legendary glow step) | at most 1.0 |
| Flashes | at most 3 a second | at most 3 a second |

**The accents against their Mythic bodies:**

| Accent | Size | Counterpart body | Share | LightEmission (body's) |
|---|---|---|---|---|
| Gilded Gleam's sheen ring | 1.7 | Prism Rays' corona, 3.8 | 0.45 | 0.45 (0.6) |
| Lantern Drift's glow | 1.85 | Ember Spiral's plume, 4.2 | 0.44 | 0.35 (0.5) |
| Firefeathers' hem glow | 1.9 | Meteor Shower's band, 5.3 | 0.36 | 0.2 (0.35) |
| Static Crackle's storm glow | 2.0 | Starwell's well, 4.6 | 0.43 | 0 (0) |

**Results, all PASS:**

| Effect | Full / quiet (low-end) | Envelope | Share of Mythic (height, width, particles) | Visible particles a frame (loop strip; views with the effect) |
|---|---|---|---|---|
| Gilded Gleam | 5.87 / 1.7 (2.93 / 0.85) | 0.73 above the hat's top, 1.60 heads | 0.40, 0.58, 0.49 | loop 5-6; views 4-5; phone 6 |
| Lantern Drift | 5.32 / 1.9 (2.66 / 0.95) | 0.86 above the hat's top, 1.25 heads | 0.48, 0.45, 0.44 | loop 4-6; views 4; phone 4 |
| Firefeathers | 5.95 / 1.91 (2.97 / 0.95) | nothing above the shoulders, 1.32 out, 3.49 down | 0, 0.58, 0.50 | loop 3-5; views 3-4; phone 5 |
| Static Crackle | 5.92 / 1.5 (2.96 / 0.75) | 0.54 above the shoulders, 1.38 out, 2.85 down | 0.46, 0.61, 0.49 | loop 4-6; views 3-4; phone 6 |

### 11.3 The LOD rule (approved 2026-11-11: one rule and one ranking for both tiers)

**Rule.** Legendary effects follow the Mythic rule, ranked in the same list:
- hub: full on you and the nearest wearer within 60 studs, quiet on the other wearers in view;
- match: quiet on you and the nearest wearer, off beyond;
- off beyond 60 studs;
- paused while a WinFx plays and, for other players, while your dressing room is open.

One effect a player: Mythic over Legendary, then the hat over the cape.

**The quiet tier** keeps the accent and a trickle of the signature particles, at most 2 live.

**Why.**
- At every tier a Legendary effect is lighter than any Mythic one, so mixing never raises the worst case.
- It is one helper and one rule.
- The step stays visible in matches.

**The alternative ("wide"):** Legendary in full on every wearer in view in the hub, and quiet on every wearer within 60 studs in a
match.
- F0 A fails it now: match fighting 81.7 of 80.
- F0 B fails it: hub floor 124.5 of 120, match fighting 87.7.

### 11.4 Caps with Mythic and Legendary worn together (`check_caps_tiers`)

Every way of handing the 6 players in view (hub) or the 8 in a match a Mythic or a Legendary item is tried, and the worst is kept.
The heaviest effect of each tier stands in:
- Mythic: Ember Spiral, 12.87 full and 4.12 quiet;
- Legendary: Firefeathers, 5.95 full and 1.91 quiet.

The caps are hub 120 and match 80, half on low-end.

| Scene (chosen rule) | A | B | Cap |
|---|---|---|---|
| Hub floor (F0 hub without previews + the worst mix) | **108.2**; low-end 39.2 | **117.2**; low-end 39.2 | 120 (60): PASS |
| Dressing room (your aura + trail + previews + your effect in full) | **66.9**; 33.5 | **70.9**; 34.5 | 120 (60): PASS |
| Match, fighting (F0 fight + the worst mix) | **70.2**; 22.1 | **76.2**; 24.1 | 80 (40): PASS |
| Match, the win (every effect paused) | **67.0**; 24.0 | **74.0**; 25.0 | 80 (40): PASS |

These equal the Mythic-only numbers: the worst mix is still all-Mythic.

**A full 8-player match, everyone wearing a Legendary item:**

| | A | B | Cap |
|---|---|---|---|
| Under the chosen rule (2 quiet effects, 3.82 live) | **65.8** | **71.8** | 80: fits |
| With no LOD at all (all 8 in full, 47.6 live) | **109.6** | **115.6** | 80: over by 30-36 |
| For comparison, everyone Mythic with no LOD (103 live) | 165.0 | 171.0 | 80 |

### 11.5 Attachments and emitters

Frames as in section 4: hats in the seat frame, capes row-local on `<key>_Row1..5`.
- The attributes are `RateFull`, `RateQuiet` and `Role` ("Accent", "Signature" or "Detail").
- Each effect's signature emitter and its accent keep a quiet rate.
- Gilded Gleam's one orbit is the whole idea of the effect, and the section 5 loop moves it.
- The sheen ring is laid flat (VelocityPerpendicular, a tiny upward speed to set its orientation), and RotSpeed runs its bright arc
  round.
- A "Back" emission (Firefeathers) points away from the body on the row, with SpreadAngle (40, 70): 70 degrees across the cape's
  width.

#### Legendary_Crown: Gilded Gleam on Crown (`W0B_Hat_Crown`)

| Attachment | Parent | Position (seat frame) | Client loop |
|---|---|---|---|
| Leg_Band | `W0B_Hat_Crown` | (0, -0.08, 0) | orbit r 0.86, 140 deg/s, XZ plane (the effect's idea: the shine running round the band) |
| Leg_Sheen | `W0B_Hat_Crown` | (0, 0.1, 0) | - |
| Leg_Points | `W0B_Hat_Crown` | (0, 0.5, 0) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| the band's sheen (the accent) on Leg_Sheen | Fx_Sheen | 0.35 / 0.35 | 2.85 | 0.01 | Top, (0, 0) | 0, 0 | 0:1.6 1:1.7 | 0:1 0.2:0.2 0.8:0.2 1:1 | #FFFFFF | 0.45 | yes, 0 | VelocityPerpendicular | None | 0-360, 40, 0 |
| the shine (the signature) on Leg_Band | Fx_Gleam | 2.5 / 1 | 0.7 | 0 | Top, (0, 0) | 0, 0 | 0:0.5 0.4:0.8 1:0.55 | 0:0.2 0.5:0 1:1 | #FFFFFF | 0.8 | no, 0.9 | FacingCamera | Grid2x2 OneShot | 0, 0, 0.25 |
| gold dust on Leg_Points | Fx_Mote (F0) | 1.3 / off | 1.8-2.4 | 0.6-0.85 | Top, (60, 60) | 0, 0.7 | 0:0 0.2:0.7 0.8:0.55 1:0 | 0:1 0.2:0 0.8:0.2 1:1 | #FFF2C0 | 0.7 | no, 0.9 | FacingCamera | Grid4x4 Loop 8 fps | 0, 0, 0 |

Live particles: full 5.87, quiet 1.7; low-end 2.93 / 0.85. Envelope: 0.73 studs above the hat's top, 1.60 head widths. Share of Mythic: height 0.4, width 0.58, particles 0.49. Textures: new Fx_Sheen, Fx_Gleam (512 KB), reused F0 Fx_Mote.

#### Legendary_EmberLantern: Lantern Drift on Ember Lantern Crown (`W1_Hat_EmberLanternCrown`)

Measured on the built model (`art/kit/fx/legendary/hosts/W1_Hat_EmberLanternCrown.fbx`, the wearables export of
2026-11-11): the crown's top is 0.56 studs above the seat, its four lanterns stand at the corners (about +-0.81, +-0.81), their
glass runs 0.05-0.32 above the seat and the ember cores sit at 0.17. The winks start at the glass height, the lanterns rise
from among the four, and the glow sits just over the crown.

| Attachment | Parent | Position (seat frame) | Client loop |
|---|---|---|---|
| Leg_Lanterns | `W1_Hat_EmberLanternCrown` | (0, 0.4, 0) | - |
| Leg_Glass | `W1_Hat_EmberLanternCrown` | (0, 0.17, 0) | - |
| Leg_Light | `W1_Hat_EmberLanternCrown` | (0, 0.62, 0) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| lantern light (the accent) on Leg_Light | Fx_Glow | 0.35 / 0.35 | 2.85 | 0 | Top, (0, 0) | 0, 0 | 0:1.7 0.5:1.85 1:1.8 | 0:1 0.25:0.45 0.75:0.45 1:1 | #FFB04A | 0.35 | yes, 0 | FacingCamera | None | 0, 0, -0.4 |
| sky lanterns (the signature) on Leg_Lanterns | Fx_SkyLantern | 1.2 / 0.3 | 2.4-3 | 0.45-0.65 | Top, (65, 65) | 0.06, 0.6 | 0:0 0.15:0.8 0.8:0.72 1:0.45 | 0:1 0.15:0 0.75:0.15 1:1 | #FFFFFF | 0.6 | no, 0.8 | FacingCamera | None | -10-10, -15-15, 0 |
| ember winks on Leg_Glass | Fx_Spark (F0) | 1.2 / off | 0.4-0.6 | 3-3.4 | Top, (85, 85) | 0, 2.5 | 0:0.15 0.3:0.45 1:0.1 | 0 | #FFB04A | 0.8 | no, 0.9 | FacingCamera | Grid4x4 OneShot | 0, 0, 0 |

Live particles: full 5.32, quiet 1.9; low-end 2.66 / 0.95. Envelope: 0.86 studs above the hat's top, 1.25 head widths. Share of Mythic: height 0.48, width 0.45, particles 0.44. Textures: new Fx_Glow, Fx_SkyLantern (128 KB), reused F0 Fx_Spark.

#### Legendary_Phoenix: Firefeathers on Phoenix Cape (`W0_Cape_Phoenix`)

| Attachment | Parent | Position (row-local) | Client loop |
|---|---|---|---|
| Leg_Glow | `W0_Cape_Phoenix_Row5` | (0, -0.35, 0.15) | - |
| Leg_Rows | `W0_Cape_Phoenix_Row4` | (0, -0.2, 0.12) | - |
| Leg_Tips | `W0_Cape_Phoenix_Row5` | (0, -0.45, 0.1) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| the hem's warm glow (the accent) on Leg_Glow | Fx_Glow | 0.35 / 0.35 | 2.85 | 0 | Top, (0, 0) | 0, 0 | 0:1.7 0.5:1.9 1:1.8 | 0:1 0.25:0.3 0.75:0.3 1:1 | #FFC060 | 0.2 | yes, 0 | FacingCamera | None | 0, 0, -0.15 |
| feathers (the signature) on Leg_Rows | Fx_Feather | 1.5 / 0.35 | 2-2.6 | 1.4-1.9 | Back, (40, 70) | -0.4, 1.3 | 0:0.3 0.15:0.85 0.8:0.8 1:0.4 | 0:1 0.12:0 0.75:0.15 1:1 | #FFFFFF | 0.5 | no, 0.6 | FacingCamera | None | 0-360, -70-70, 0 |
| warm sparks on Leg_Tips | Fx_Spark (F0) | 1.5 / off | 0.5-0.7 | 0.6-1 | Top, (50, 20) | 0, 1 | 0:0.15 0.3:0.45 1:0.1 | 0 | #FFC23D | 0.8 | no, 0.6 | FacingCamera | Grid4x4 OneShot | 0, 0, 0 |

Live particles: full 5.95, quiet 1.91; low-end 2.97 / 0.95. Envelope: nothing above the shoulders, 1.32 out from the spine, 3.49 down from the shoulders. Share of Mythic: height 0.0, width 0.58, particles 0.5. Textures: new Fx_Glow, Fx_Feather (128 KB), reused F0 Fx_Spark.

#### Legendary_Thunder: Static Crackle on Thunder Cape (`W0_Cape_Thunder`)

| Attachment | Parent | Position (row-local) | Client loop |
|---|---|---|---|
| Leg_Bolt | `W0_Cape_Thunder_Row3` | (0, 0, 0.12) | - |
| Leg_Edges | `W0_Cape_Thunder_Row4` | (0, 0, 0.1) | - |
| Leg_Collar | `W0_Cape_Thunder_Row1` | (0, 0, 0.18) | - |

| Emitter (role) | Texture | Rate full / quiet | Lifetime | Speed | Dir, SpreadAngle | Accel Y, Drag | Size | Transparency | Color | LE | Locked, Inherit | Orientation | Flipbook | Rotation, RotSpeed, ZOffset |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| the storm glow (the accent) on Leg_Bolt | Fx_Glow | 0.35 / 0.35 | 2.85 | 0 | Top, (0, 0) | 0, 0 | 0:1.8 0.5:2 1:1.9 | 0:1 0.25:0.3 0.75:0.3 1:1 | #9FD0FF | 0 | yes, 0 | FacingCamera | None | 0, 0, 0.05 |
| static sparks (the signature) on Leg_Edges | Fx_Arc | 2.8 / 1 | 0.5 | 4-5.8 | Bottom, (88, 8) | 0, 6 | 0:0.9 1:1 | 0 | #FFFFFF | 0.8 | yes, 0 | FacingCamera | Grid2x2 OneShot | 0-360, 0, 0.1 |
| charged motes on Leg_Collar | Fx_Mote (F0) | 1.6 / off | 1.8-2.2 | 0.3-0.5 | Top, (70, 30) | 0, 0.8 | 0:0 0.2:0.42 0.8:0.34 1:0 | 0:1 0.2:0 0.8:0.2 1:1 | #BFE8FF | 0.6 | no, 0.8 | FacingCamera | Grid4x4 Loop 8 fps | 0, 0, 0 |

Live particles: full 5.92, quiet 1.5; low-end 2.96 / 0.75. Envelope: 0.54 above the shoulders, 1.38 out from the spine, 2.85 down from the shoulders. Share of Mythic: height 0.46, width 0.61, particles 0.49. Textures: new Fx_Glow, Fx_Arc (320 KB), reused F0 Fx_Mote.

**Textures.**
- Six new textures in both looks, under `art/kit/fx/legendary/<crisp|soft>/flipbooks/`:
  - Fx_Gleam (Grid2x2 OneShot 256): a shine sliding over gold;
  - Fx_SkyLantern (sprite 128): a tiny lit paper lantern;
  - Fx_Feather (sprite 128): a glowing phoenix feather;
  - Fx_Arc (Grid2x2 OneShot 256): a small spark of static;
  - Fx_Glow (sprite 128): a plain soft glow, the shared accent;
  - Fx_Sheen (sprite 256): a thin ring of gold light, the Crown's accent.
- 960 KB uncompressed per look; files 59 KB (A) and 183 KB (B).
- F0's Fx_Spark and Fx_Mote are reused. No Mythic texture is reused, so the tiers never look alike.

**Sounds** (suggestions; one soft equip chime each in the dressing room, never looped): `FxLegendaryGleam` (a bright metal tick),
`FxLegendaryLantern` (a soft paper-and-flame puff), `FxLegendaryFeather` (a warm flutter), `FxLegendaryStatic` (a small dry
crackle, not loud).

### 11.6 What the F Studio captures must prove (in addition to section 9)

1. The flat sheen ring hugs the top of the Crown's band: a tiny upward speed sets its VelocityPerpendicular orientation. The
   gleam (ZOffset 0.25) shows in front of the band round the front half.
2. On a phone in the hub, the tier step reads: glow only, then Legendary, then Mythic. Legendary must be clearly an effect at 15
   studs and a small effect at 30.
3. Lantern Drift on the Ember Lantern Crown in Studio: the lanterns rise from among its four lanterns, and the glass winks land
   near the lanterns, not out in the air beside the head.
4. Static Crackle's sparks (2.8 a second, each one flash of 0.5 s) are calm on a phone: no strobing.
5. The "Back" emission on a hinged row sends Firefeathers out behind the cape. SpreadAngle's axes are as the spec says; swap them if
   Studio reads them the other way.

### 11.7 Questions

Answered by Aiden (2026-11-11, "Yes to both"):
1. Each Legendary effect: yes, all four as on the board (Gilded Gleam, Lantern Drift, Firefeathers, Static Crackle).
2. The Legendary LOD: the same rule and ranking as Mythic. The other option, Legendary in full on everyone in view in the hub,
   failed F0 B's hub cap and both directions' match cap.
3. The names: unchanged.

Still open, for the architect:
4. Confirm the one-effect-a-player order: Mythic over Legendary, then the hat over the cape.
