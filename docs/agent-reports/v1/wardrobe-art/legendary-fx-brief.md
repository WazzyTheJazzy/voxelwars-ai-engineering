# Legendary effects brief: a weaker tier below the Mythic effects

Release 2 "Wardrobe", Part B Slices 10 and 11. Game folder: `T-Interactive/games/voxelwars/` (paths below are relative
to it).

## What Aiden said (2026-11-10, relayed by the main session)
"Bigger works, I like the Mythic effects. Let's add weaker effects for legendary items as well."

**Approved and frozen.** The four Mythic effects on the published board
(https://claude.ai/artifact/AWmSX2VAXRRM2W3mm9D8K4, round 2, the bigger size) are approved: Ember Spiral, Prism Rays,
Meteor Shower and Starwell. Their rows, textures and renders must not change. Prove it: the Mythic textures' sha1s and
`mythic-checks.json` effect rows are unchanged by this run. Also prove that F0 is unchanged, as before.

## Which Legendary items get an effect
Effects go on the body wearables, the slots where the Mythic effects live:

| Item | Kind | Theme | Host |
|---|---|---|---|
| Crown | Hat, remake | a gold crown with a velvet cap and set gems | `W0B_Hat_Crown` (in `art/kit/wear/hats/`) |
| Ember Lantern Crown | Hat, new | a crown of little lanterns with ember light | `W1_Hat_EmberLanternCrown`, being modelled by the wearables agent; may not exist yet |
| Phoenix Cape | Cape, remake | phoenix feathers in fire colours | `W0_Cape_Phoenix` (in `art/kit/wear/capes/`) |
| Thunder Cape | Cape, new | a storm cape with lightning | `W0_Cape_Thunder` |

**No effect on the other Legendary rows,** and the board says why in one line each:
- Name_Gold, Title_Legend, Frame_Ember and Kill_Thunder are UI slots, so there is no body to carry an effect.
- Trail_Ember and F0's Legendary trails, KillFx, Auras and WinFx are effects already.

**Class outfits.** If the wearables agent's round 2 proposes a Legendary class outfit, name it on the board as "effect
to decide after the outfit pick". Do not build it.

**Ember Lantern Crown host.** Same pattern as Prism Halo:
- Copy the hosts into `art/kit/fx/legendary/hosts/` at the start.
- Render Ember Lantern Crown if its FBX and manifest entry exist by the time the other three are done.
- Otherwise design it fully, render the other three, and say its render is pending.

## The tier must read at a glance: Mythic > Legendary > glow only
- **Legendary is a clear step down from Mythic.** Use a smaller envelope, a lower rate, fewer emitters, and shorter or
  dimmer motion.
  - No large body layer: nothing that fills the space above the head or round the cape the way the Mythic bodies do.
  - No full-body or screen-filling layer.
  - Propose limits and gate them in the checks next to Mythic's, for example:
    - at most about half the Mythic envelope;
    - at most 5-6 live full and 2 quiet;
    - at most 2 emitters;
    - no orbit loop, unless one small one is the whole idea.
- **Epic and below keep only the Neon glow steps** (Epic 4%, Legendary 8%, Mythic 12% of the visible area). The
  Legendary effect sits on top of its glow.
- **Each Legendary effect is born from its item's theme and is original.** It must not copy another game's effect, and
  it must not look like a smaller copy of a Mythic effect. If a Legendary and a Mythic share a theme (Phoenix and Flame
  Halo are both fire), they must still read as two different things.

## Caps
- **Part B caps:** hub at most 120 live, match at most 80, half on low-end devices.
- **Run the caps with Mythic and Legendary items worn together,** for both F0 directions. Decide the Legendary LOD:
  for example, the same "you and the nearest" rule as Mythic, or Legendary only on yourself in matches. Say why.
- **Say on the board what a full 8-player match costs when everyone wears Legendary,** both under the rule you choose
  and with no LOD at all.
- **One effect per player:** the hat's wins over the cape's, and Mythic wins over Legendary.

## Board
- **Path:** `reports/v1/wardrobe-art/legendary-board/index.html` plus `img/`. Same page rules and media as the Mythic
  board: short looping MP4 clips, loop strips, the views, the phone far shot, a match frame, a size line, and a
  particles line.
- **Pairs.** Show each Legendary effect next to a Mythic counterpart, so the step down is plain:
  - Crown beside Prism Halo;
  - Ember Lantern Crown beside Flame Halo;
  - Phoenix beside Starfall;
  - Thunder beside Void.

  You may pick better pairs if they read better; it should be hat with hat and cape with cape. Reuse the approved
  Mythic clips and frames from `mythic-board/img/`; do not re-render the Mythic effects.
- **One row of three** for the tier at a glance: Epic (glow only), Legendary and Mythic, on the same character and
  camera.
- **Top of the page:** what he is approving (each Legendary effect, yes or change; the Legendary LOD rule; the names).
- **Spec:** add a Legendary section to `reports/v1/wardrobe-art/mythic-fx-spec.md`. Keep the approval note at its top
  as written.
- **Report:** `reports/v1/wardrobe-art/experience-designer-legendary-board.md`.

## Tools and limits
- **Extend, do not fork.** `tools/kit/make_fx_tex.py` (Legendary rows next to the Mythic rows, for example a `--legendary`
  branch or a tier field) and `tools/kit/render_fx_board.py`. New outputs go under `art/kit/fx/legendary/`.
- **Offline only.** No Studio, uploads, Creator Hub or Import 3D.
- **No commits, no stash, no branch changes.**
- **Read only:** `make_wear.py`, `art/kit/wear/`, kitlib, `art/gear/`, `art/anim/` and `vw_anim.blend`. Do not edit
  the F0 board or the Mythic board.
- **Kid-safety block,** as before: nothing scary, and nothing flashing faster than 3 times a second.
