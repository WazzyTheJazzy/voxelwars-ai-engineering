# HYPE DROP brief: character variety, the next three phases (Aiden, 2026-10-26)

Aiden, in chat on 2026-10-26 (about 22:30 EDT, while cycle 2 is in code review): "Let's get more character variety in
here. Connect to meshy and generate new models with even more animations. Let's plan the next 3 phases so we know
exactly what we want while this finishes."

So: three phases, each saying exactly what gets made, what it costs, what changes in the game and how we know it is
done, so Aiden can approve them and they can run back to back once cycle 2 closes. Meshy phase numbers continue the
ledger: 1 pilot, 2 gear, 3 characters, 4 venues, 5 reserve (never used), 6 Showtime clips; these are **7, 8 and 9**.

## What exists (built, published, verified)

- **The player's DJ** is the player's own R15 avatar on the deck. DJ moves are R15 KeyframeSequences authored in code
  (0 credits): Phase 3's four (`reports/phase3/luau-scripter-dj-clips.md`) and cycle 2's eight
  (`reports/c2/luau-scripter-s1-dj-clips.md`).
- **The crowd**, per booth:
  - FanRig_A: Meshy multi-image to 3D, then rig; 2,020 tris, 24 bones.
  - FanRig_B, C and D: retextured outfits of FanRig_A (same mesh, UVs and rig; 10 credits each). This is the cheapest
    variety route there is.
  - FanPose_A-D: static posed meshes.
  - 8 crowd cards: 2D, for the far rows.
  - Near rigs are animated (`Balance.Crowd.NearRigsLow` on Low quality). The place holds 144 CrowdFan and 32 CrowdField
    tags.
  - Clips: Crowd_Groove, Cheer, Dance, FistPump and Jump (Phase 3); Crowd_Run, HandWave and Sway (cycle 2).
- **DJ VOLT**, the rival boss. He is a Meshy model rigged at 1.7 m with the same 24 bones, names and order as FanRig_A,
  so every crowd clip can drive him and every new rig on that skeleton can share every clip.
  - Clips: Rival_Groove, Wave and Bow (Phase 3); Rival_Challenge, Spin and Dance (cycle 2).
- **Where each one appears and how it is wired:**
  - `architecture.md` (rev 2), `reports/06-roblox-architect-rev3-production-plan.md` (rev 3: H pilot, I phases, F6
    files) and `reports/09-roblox-architect-rev3.1-fit.md`;
  - `reports/10-meshy-phase3.md` (characters) and `reports/phase3/world-builder-characters.md`;
  - `reports/c2/roblox-architect-showtime.md` (the Showtime moments: VOLT's entrance, victory and loss, fan milestones,
    run-ins);
  - `content/assets.json` (verified ids) and `art/meshy/meshes.json` (every mesh with its caps and task ids);
  - the code: `src-mirror/` (equal to Studio as of commit 385f12f; Showtime and ShowFx are in review round 3 now).

## Budget (hard facts)

- **The cap.** Aiden's limit is 1,000 credits in total for all HYPE DROP Meshy work: "You have a total limit of 1000.
  After that we put meshy assets on hold" (2026-10-22).
  - 873 are spent, so **127 are left**. The ledger is `art/meshy/credits.md`.
  - Anything past 1,000 is not approved. If a phase needs more, say exactly how much more and what it buys, as a WAITING
    ON AIDEN item; he decides whether to raise the cap.
  - The Meshy account balance, read 2026-10-27 02:35Z, is 324 credits. No top-up and no second month are approved.
- **Prices seen in this project:**

  | Call | Credits |
  |---|---|
  | text_to_image or image_to_image (a concept) | 6 |
  | image_to_3d, textured (untextured) | 15 (5) |
  | multi_image_to_3d | 30 |
  | remesh | 5 |
  | rig | 5 |
  | retexture (keeps the mesh, UVs and rig: a new outfit) | 10 |
  | animate, per library action, on any rigged task | 3 |

  An animate clip drives every Roblox model with the same 24-bone skeleton, so one call serves all of them.
- **Reroll reserve.** Failed tasks are refunded, but the pilot lost 40 credits to rejected outputs. Keep a reserve of
  about 20% inside each phase (the ledger's rule).
- **Free routes:**
  - R15 clips authored in code (as the DJ moves were);
  - 2D cards drawn with Pillow;
  - variety in code: colour, scale, accessories, which clip plays, crowd composition.

## Starting points (ideas, not orders; the architect proposes)

- Crowd archetypes with their own silhouettes, not only colours: hats, hair, sizes, a costume or two.
- More rival DJs, for example one per venue tier, each with an entrance, a defeat and a win.
- Characters who react during the Showtime moments.
- Stage people who arrive as gear, such as backup dancers or a hype MC.
- Animation variety: more crowd moves per mood, so a full pit never moves in lockstep; idle fidgets; and per-archetype
  moves.

## Constraints

- **Kid safety, label Minimal.**
  - No violence, weapons, blood, romance, scary looks or gambling looks. Humour is slapstick at most; VOLT's
    short-circuit spin is the bar.
  - Original characters only: no likeness of real people, brands, logos, mascots or other games' characters. The
    originality check applies to every character.
- **Phone budgets** (rev 3 B, playtest Test 7):
  - Workspace.Map BaseParts at most 900;
  - GraphicsTexture at most 160 MB and GraphicsMeshParts at most 60 MB;
  - near rigs at most `Crowd.NearRigsLow` on Low;
  - the triangle caps per class in `art/meshy/meshes.json`.
- **Pipeline lessons** (`reports/10-meshy-phase3.md`; `reports/c2/world-builder-2-clip-fix.md` and its FixedLegs
  addendum):
  - The Roblox importer mirrors limbs; the conjugation fix corrects it.
  - The Animator never applies the Hips or root pose, so spins and travel happen in code and tilts by a fold.
  - New imports lack the Mesh_0 root pose.
  - Library clips are picked from their preview GIF before the 3-credit call.
  - The Game Master publishes every clip through the Clip Editor (computer-use) and verifies it by fetching it back.
    That takes about 5 minutes per clip, so count clips honestly.
- **Code rules.** Server-authoritative; no new remote unless it is unavoidable; every tunable is a Balance row; new
  content is a config row, not a new system.
- **Monetization.** No pricing or monetization decisions; those are Aiden's gate. A paid cosmetic idea can appear only
  as a question.
- **Studio timing.** Nothing touches Studio until cycle 2's quality gate passes and Aiden saves the place. Paper work
  and offline work (concept prompts, the clip shortlist) can start at once.
