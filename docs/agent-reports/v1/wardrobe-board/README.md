# Dressing-room board (Release 2 "Wardrobe", step 2a)

Published at https://claude.ai/artifact/D9ggPNgzGZ126So9ZgCegp (private). `index.html` is the page source.

**Approved and locked, 2026-11-11.** Aiden: "Approve as shown" (answering "approve the dressing room with the six working choices?").
- `locked.json` pins `index.html` and the 34 pictures it shows by sha1.
- `render/stage.py` refuses to write into `img/` while `locked.json` exists (exit 3). Render anywhere else with `--out <folder>`.
- Any change needs Aiden's OK and a new record.

- Version 1 (2026-11-10): directions A and B.
- Version 2 (2026-11-10): the board is finalised on Aiden's pick:

  > "I like A more. Don't use voxel hats, caps, accessories, etc. Make custom models in blender."

  It is Juniper's Dressing Room. Every worn cosmetic is a custom Blender model, and the open choices carried working defaults until version 9.

- Version 3 (2026-11-10) records Aiden's answer to issue #7, choice 8:

  > "Keep the scene. Apply to locker/index and hats/capes."

  - The chest cutscene stays as it is.
  - Hat and cape cards (Locker, Index, Shop), the flat atlas icons and every worn hat and cape, bots included, move to the custom models.
  - New choice 9 (issue #8) asked what a won piece rises as in the kept cutscene.
- Version 4 (2026-11-10) records Aiden's answer to choice 9:

  > "Yes, custom model."

  Only the cutscene's rising item becomes the custom model; the chest, Vault, camera and beats stay.
- Version 5 (2026-11-11) adds Kit and bundle sources, after Aiden's "make every class outfit a kit outfit" and "Kits in Release 2":
  - Two action-bar cases:
    - a class outfit reads "Comes with the <Class> Kit";
    - the Champion Hat and Cape read "Comes with the Champion Bundle".
  - A reserved offer sheet. It opens only from those buttons, inside the room, with contents and prices left to the Class Kits spec.
  - The pacing rules.
- Version 6 (2026-11-11) fills the offer sheet from `../roblox-architect-class-kits.md` (commit 854dea50):
  - "Squire's Gambeson · Epic · Comes with the Knight Kit";
  - chips for the outfit, the title and the class;
  - prices R$149 / 220 Gems, labelled as proposals;
  - the Shop's "Try on" and the Classes panel's "Kit" button as more ways in.
- Version 7 (2026-11-11) applies the Game Master amendments (`../game-master-class-kits-amendments.md`):
  - A1: Kit and bundle cards are hidden unless the player owns them or the offer is available.
  - A2: the Champion cards also need the Shop's eligibility rule.
  - A3: a class outfit shows in full in the town, only on its own class in matches, and on any class in the room.
- Version 8 (2026-11-11) applies amendment A4, Aiden's prices:

  > "220 gems per kit. 199 for champion bundle is fine" … "Gems only"

  - The Kit sheet has one "220 Gems" main button and no Robux button.
  - A new card shows the Tank Kit without the Tank: "Needs the Tank class first", the buy button off, and a "Tank class ›" link.
  - The Champion Bundle is Robux only at the live R$199.
- Version 9 (2026-11-11) is the locked copy of version 8, after Aiden's "Approve as shown":
  - an "Approved and locked" box with his quote;
  - choices 2-7 now read "Decided 11 Nov", and the section is called Decisions;
  - the Tank Kit card no longer calls the Tank rule his call (ask 42, "Yes, as proposed");
  - a lock line in the footer.

  The designs are version 8's.
- Report and full experience spec: `../experience-designer-wardrobe-board.md`. The spec starts below `=== EXPERIENCE SPEC ===`. Section 0 holds the decisions; section 1 is the kit-only rule for worn models.
- `render/stage.py` runs in Blender 5.1, Eevee, headless, and saves no `.blend`.
  - It renders the A room (`a-*.jpg`, `head.jpg`, `fx.jpg`), the small "not chosen" B shot (`b-hero.jpg`) and the card pictures (`card-*.png`).
- Hats and capes are stand-ins from `tools/kit/make_wear.py`, run unchanged with `--out render/kitwear/`.
  - These are the W0 board's A rows. Using them is not a pick on W0.
  - The final models come from the W stills.
- Copies of other art:
  - The two "today" captures:
    - `today-locker.jpg` from `art/look-ui-art/`
    - `cape-tab-before.jpg` from `art/look-1/12b-panel-locker-cape.png`
  - The `Cos_Frame_*`, `Slot_*`, `Crate_*`, `Lock`, `Locker` and wallet icons, copied from `art/icons/64/`.
- Not used since version 2 and removed from the published page:
  - `Cos_Cape_*.png`, `Cos_Head_*.png`, `Item_WoodSword.png`
  - `b-back.jpg`, `face.jpg`, `trail.jpg`
  - `a-*-draft.jpg`, which was never published

  They are still on disk.
- Odds on the board are checked against the live rows. The Crown in the Gem Chest is 0.93% per open: a 6.5% Legendary tier over 7 Legendary Gem items, with `CrateService.PickItem` uniform within a tier.
