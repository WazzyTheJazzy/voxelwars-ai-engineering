# Mythic effects brief: one themed effect on each Mythic hat and cape

Release 2 "Wardrobe", Part B Slices 10 and 11. Game folder: `T-Interactive/games/voxelwars/` (paths below are relative
to it).

## What Aiden asked (2026-11-10)
"For the special mythic items I want unique vfx effects that sit on the hats or cape that are tied to the theme of the
clothing (think tf2 unusuals)."

**What his reference shows.** He sent four screenshots of unusual hats in another game. Take the idea from them, not
the looks:
- A rare item carries a constant, slow, ambient particle effect that sits on the hat (above and around the head) or
  the cape.
- It is large enough to read from across a room: about a head and a half above the head, and wider than the head.
- It is soft and partly transparent, so the face and the hat stay readable.

His examples are a glowing swirl with sparkles, a flame plume, rings round the head, and a small cloud.

**Ours must be original:**
- Each effect is fixed to its item, not a random roll.
- Each is born from that item's own theme.
- No effect may reproduce a recognisable effect from that game or any other, and none may use that game's names.
- The player-facing name for the slot is **"Mythic effect"**.

## The four Mythic items (hosts)

| Item | Kind | Theme | Host files (`art/kit/wear/`, made by `tools/kit/make_wear.py`) |
|---|---|---|---|
| Flame Halo | Hat, Mythic, Gem | a ring of flame (Storybook B: swirling flames) | `W0B_Hat_FlameHalo` |
| Prism Halo | Hat, Mythic, Gem | crystals round a silver band that slowly turn | `W1_Hat_PrismHalo`, being modelled now by the wearables agent (see below) |
| Starfall Cape | Cape, Mythic, Gem | a night cape with a falling-star trail | `W0_Cape_Starfall` |
| Void Cape | Cape, Mythic, Gem | a dark cape with breathing rifts | `W0_Cape_Void` |

- Each already has one animated element in its mesh (`w0-spec.md` section 3): flame cores pulse, the star trail
  shimmers, rifts breathe, crystals turn. The Mythic effect is the particle layer on top, in the same palette.
- Starting points, which you may improve:
  - Flame Halo: embers lifting off the ring in a slow spiral, with a faint warm glow above. Not a big fire column over
    the head.
  - Prism Halo: light glints and thin rainbow shards turning round the head, caught as the crystals turn.
  - Starfall Cape: small shooting stars running down the cape and dropping off the hem with short sparkle tails, plus a
    few twinkles behind the shoulders.
  - Void Cape: a slow dark swirl behind the back, with motes drawn inward into the rifts.
- Read the items' recipes in `make_wear.py` and their round-1 stills (`reports/v1/wardrobe-art/w0-board/img/`:
  `hat-FlameHalo-B.jpg`, `cape-Starfall.jpg`, `new-Void.jpg`).
- **Prism Halo arrives later.** The wearables agent builds `W1_Hat_PrismHalo` first in its run; it is ready when its FBX
  and its entry in the hats manifest exist under `art/kit/wear/`.
  - Do the other three first.
  - If Prism Halo is ready when they are done, render it too.
  - If not, design it fully (textures, rows and caps) and end your run saying the render is pending. The Game Master
    will resume you when the model exists.

## How it works in the engine (write the rows to match)
- **Emitters:** ParticleEmitters on Attachments in the hat or cape MeshParts.
  - Hat: at the ring or crown, and above it.
  - Cape (hinged rows, Aiden's pick): attachments ride the rows (`<key>_Row1` to `_Row5`), so the effect swings with
    the cape.
- **Textures:** new rows in `tools/kit/make_fx_tex.py`. Flipbooks are allowed (Grid4x4); seamless where wrapped.
- **Effect rows** carry the real ParticleEmitter properties:
  - Rate, Lifetime, Speed, SpreadAngle, Acceleration, Drag;
  - Size and Transparency NumberSequences, LightEmission;
  - LockedToPart, VelocityInheritance, Orientation.
- **Orbits:** Roblox particles have no orbit. An orbit is a client loop turning an attachment (cheap), and the row
  says so.
- **Behaviour:** client-side only, paused beyond 60 studs, half rate on low-end devices.
- **Match visibility:** decide whether a Mythic effect shows in matches, with numbers. His reference shows them in play.
  - A likely rule: full on yourself and the 2 nearest players within 60 studs, reduced or off for the rest.
- **Two Mythic items at once:** decide what plays when a player wears a Mythic hat and a Mythic cape together. Both,
  or one wins. Say why.
- **Particle caps:** add Mythic effects to `check_caps`, for both F0 directions (Aiden has not picked F0 yet).
  - Caps: hub at most 120 live, match at most 80, half on low-end.
  - F0's current peaks: hub A 109 / B 117 of 120; match win A 67 / B 74 of 80 (`f0-spec.md` section 8).
  - Find a rule that fits. If none fits without hurting the effect, say what has to give, as an open question for the
    architect. For example, whether the hub's 120 cosmetic cap may rise beside HubWorldFx's own 250 (F0 open
    question 6).
- **F0 untouched.** F0's rows and textures are untouched by your changes: prove the existing textures' sha1s are
  unchanged and `make_fx_tex.py`'s F0 checks still PASS.

## Renders and board
- Extend `tools/kit/render_fx_board.py` with a mythic mode. It draws the rig wearing the host item, with its class
  gear where a match view needs it, and the effect simulated over time, as F0 did.
- Copy the host FBX, images and manifest entries into `art/kit/fx/mythic/hosts/` when you start, so the wearables
  agent's reruns cannot change them under you.
- **Per item:**
  - a timed strip of the loop (about 6 frames);
  - hub idle front and 3/4 (back and 3/4-back for capes);
  - walking;
  - a far shot as seen from about 30 studs, to prove it reads;
  - one match frame with class gear and the LOD rule applied.
- **Moving clip:** if Blender can write it headless (VSE image strip to FFMPEG H.264, no audio), add one short looping
  MP4 per item, 3-4 s, at most 1 MB, for `<video autoplay loop muted playsinline>`. If it cannot, strips only, and say
  so.
- **Board:** `reports/v1/wardrobe-art/mythic-board/index.html` plus `img/`.
  - One self-contained page, inline CSS, readable on a phone held upright.
  - Images at most 300 KB each; all media at most 8 MB.
  - Top: what he is approving (each effect: yes, or what to change) and the match rule.
  - Then one block per item, with a plain-words caption under every image and the numbers in one line: live particles
    full and low-end, textures, and texture memory.
  - Then the caps table, what stays the same, and the open questions.
  - Say these are offline renders and that the real look comes at the F Studio captures.
- **Spec:** `reports/v1/wardrobe-art/mythic-fx-spec.md`, for the architect. It holds:
  - the emitter and attachment rows;
  - the orbit and pause code items;
  - the LOD and match rule;
  - the caps;
  - what the F Studio captures must prove.
- **Report:** `reports/v1/wardrobe-art/experience-designer-mythic-board.md`, in your EXPERIENCE REPORT format.

## Tools
- **Blender:**
  `"C:\Program Files\Blender Foundation\Blender 5.1\blender.exe" --factory-startup --background --python <script> -- <args>`.
  Run long renders in the background.
- **Yours:** `tools/kit/make_fx_tex.py`, `tools/kit/render_fx_board.py` and `art/kit/fx/` (put new outputs under
  `art/kit/fx/mythic/`).
- **Read only:** `art/kit/wear/`, `tools/kit/make_wear.py`, `tools/kit/kitlib/`, `art/gear/`, `art/anim/` and
  `art/blender/vw_anim.blend`. The wearables agent owns `make_wear.py` and `art/kit/wear/` during your run.

## Do not
- Do not touch Roblox Studio, `src-mirror/` (reading is fine), game scripts, uploads, Creator Hub or Import 3D.
- Do not commit, stash or switch branches.
- Do not change the F0 board (`reports/v1/wardrobe-art/f0-board/`) or F0's existing rows.
- Kid-safety block in `.claude/agents/luau-notes.md`: Minimal label, nothing gory or scary. A Void effect is mysterious,
  not menacing. Nothing flashes faster than 3 times a second.
