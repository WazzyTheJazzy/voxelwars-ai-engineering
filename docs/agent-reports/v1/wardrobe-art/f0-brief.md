# F0 brief: trails and effect slots storyboard (Release 2 "Wardrobe", Part B Slice 11)

F0 is Aiden's direction gate for the effects. It comes before the F Studio captures, and before anything is uploaded or
built. Game folder: `T-Interactive/games/voxelwars/` (all paths below are relative to it).

## What Aiden said
- 2026-11-09: add outfits, capes, hats, **VFX, trails** and more loot to unbox. **He liked the class gear's quality.**
  `art/gear/gear-look-*.jpg` are in-game captures of it.
- 2026-11-10: the full revamp at once, including textured trails and the new effect slots. A dressing room shows
  them (it has its own board, not this one). It renders trails, particles, auras and the name tag on a clone of the
  player.

## Today
- **Trails.** The slot `DropTrail` is described as "Follows you as you drop into a match".
  - It is an untextured `Trail`: two attachments at ±0.8 studs on the HumanoidRootPart, FaceCamera on, WidthScale 1→0,
    Transparency 0.2→1, and Color going Color → Color2 (`CosmeticService.attachTrail`, read-only).
  - The 5 rows: Leaves (Uncommon), Sparks (Rare), Emerald Dust (Epic), Ember (Legendary), Void (Mythic). Their
    colours are in MetaConfig 1360-1410.
  - Buglist V8: "Cos_Trail_Sparks is the thinnest trail".
- **No effect slots exist yet.**

## What the board covers
1. **Trails.** 5 upgraded trails plus 5 new ones, textured.
   - Each is a `Trail.Texture`: RGBA, 512x128 by default, Wrap or Stretch, with TextureLength in studs, LightEmission,
     width and lifetime.
   - Propose names, rarities and pools for the 5 new trails. These are proposals: the pool table is Slice 12's P gate.
2. **New slots.**
   - **KillFx:** plays where a kill happens. The server sends it to clients within 120 studs only, rate-limited.
   - **Aura:** plays around the player, in the hub only.
   - **WinFx:** plays on the winner when a match is won.
   Propose how many of each, with names and rarities, as proposals.
3. **Particle caps.** At most 120 live particles in the hub and 80 in a match, and half of each on a low-end device.
   - Every effect gets an emitter plan: texture, rate per second, lifetime, burst.
   - Show the scene arithmetic: hub = auras in view + a KillFx + a WinFx; match = KillFx at once + trails + a WinFx.
   - Use `EFFECTS` and `check_caps()` in `tools/kit/make_fx_tex.py`. Change their assumptions only with the reason
     written down.
4. **Rarity steps.** Intensity rises with rarity. Mythic gets one animated element. Glow and Neon are allowed from Epic
   up (the same steps as the wearables: Epic, Legendary, Mythic).
5. **Safety.**
   - Follow the kid-safety block in `.claude/agents/luau-notes.md`: Minimal content label, no blood, no gore.
   - KillFx stays playful or heroic, never cruel.
   - No strobe faster than 3 flashes a second.
   - No item copies a recognisable existing game, film or brand effect.

## Real choices (find the real ones; these are candidates)
- **Look.**
  - Blocky: cube and pixel particles and stepped flipbooks that belong to the block world.
  - Or soft: smooth gradients and glows, painterly.
- **KillFx tone.** A celebratory pop for the killer, or a dramatic burst at the victim.
- **Aura loudness.** A quiet ground ring and a few motes, or a full-body effect.
- **Trail shape.** A ribbon texture only, or a ribbon plus a few particles (which costs live particles).

Show two directions only where the choice is real. Elsewhere show one answer and say "same in both".

## How the images are made
- **Textures.**
  - Trail and flipbook textures come from `tools/kit/make_fx_tex.py` (Blender 5.1 headless, numpy, kitlib noise).
  - Add recipes to `TEXTURES` and their emitter plans to `EFFECTS`.
  - The Wrap seam check and the caps check must PASS.
- **Storyboard frames.** Render them in Blender headless on the rig through kitlib: `kitlib.stage.Stage`, `Poser`, and
  `stage.dress(<class>, gear=...)`. Show the effect as textured cards or flipbook frames placed in the scene at 3-5
  timed moments (for example 0 s, 0.15 s, 0.4 s, 0.8 s, 1.2 s).
  - A trail shows as a textured ribbon behind a running character.
  - An Aura shows on a character standing in the hub.
  - A KillFx shows at a knocked-out bot's spot.
  - A WinFx shows on a winner.
  - Put that render script in a new file `tools/kit/render_fx_board.py`, which imports kitlib.
  - These are pre-Studio approximations, and the board says so. The real look is proved by F Studio captures.
- Output stays in `art/kit/fx/` (the default `--out`). Copy the board's images, resized, into the board folder.

## The board
- One self-contained HTML page. Inline CSS, no external scripts.
- Images go in `img/` next to it as JPEG or PNG: at most 300 KB each and 8 MB in all.
- It must read on a phone held upright.
- Top of the page: what Aiden is choosing, as a short list, then A and B.
- Each effect appears as its timed frames with a caption: what the player sees, when, and for how long.
- Include a table for every effect: slot, rarity, emitters, live particles, low-end plan.
- Include the scene-cap arithmetic for the hub and the match.
- Bottom of the page: what stays the same, the sound idea per slot (a suggestion only), and the open questions.

## Do not
- Do not touch Roblox Studio, `src-mirror/`, game scripts, uploads or Creator Hub.
- Do not commit anything or switch branches.
- Do not edit:
  - `tools/models/make_gear.py`;
  - `tools/kit/kitlib/` (if kitlib lacks something, write it in your own script and say so);
  - `tools/kit/make_wear.py` (another agent owns it).
- Other sessions edit `art/anim/` and `art/blender/vw_anim.blend`: read them only.
