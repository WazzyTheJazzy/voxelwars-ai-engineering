# Publish audit: live v53 (83ba1da0) against HEAD (738120b4)

Read-only audit made 2026-11-09 for plan Part A's preflight. A read-only explorer wrote it and the Game Master filed it.

**Headline:** the Studio-only switches cover only the voxel-3D round (11-03) and the polish round (11-04 to 11-09). Three earlier rounds were never switched, by design: the fidelity round (10-29 to 11-02), the cartoon UI round (11-02), and passes plus the Starter Pack (11-02 and 11-03). The next publish therefore ships much more than the bots fix:
- 65 scripts added, 47 modified, 0 deleted.
- Of the new scripts, 16 run live and 49 are Studio-only.

## Ships live with the switches off
- **Fidelity:**
  - every player becomes the blocky 6-stud R6 rig (avatars off, CharacterService.luau:219-230), with a 1.8x5.4x1.8 Hitbox;
  - skins, AnimationPlayer and AnimationCues, held item meshes;
  - 21 MaterialVariants with studs, Lighting Realistic, the props pass (Map 877 → 2,011 parts);
  - the hub lighting preset and LobbyService post effects;
  - blocky-rig statues, keepers and mannequins.
- **Cartoon UI:** Theme, UIKit, Rewards (2D reveal), RewardFx, WalletDisplay, ItemShop, Sfx, Locker look tab, pass and Starter cards, MenuMouse modal button (ClientMain.client.luau:88-99), FitCanvas on the Shop.
- **Monetization:** PassService, VIP (2068698703), 2x Gold (2066832819), Starter Pack (3727584925), Store_PromptPass remote.
- **Data:** SCHEMA BUMP 2 → 3 (StatsService.luau:54). MIGRATIONS[2] adds Equipped.Skin, Hair and Eyes. There is no `.schema-snapshot.json` baseline yet, and a stored v2 profile has never been migrated on a live server.
- **Fixes:**
  - first-life respawn;
  - bot network ownership (ask 40);
  - Murder Mystery HideKiller kill hold;
  - Spleef bot overshoot;
  - big-roll broadcast delay;
  - the queue bots fix (Q1), once it is built.

## Studio-only until Gate C
- **Voxel3D:** Icon3D, RigPreview, voxel held and worn meshes, atlas v4/v5.
- **Cutscene:** ChestCutscene, PropClips, the Vault.
- **Polish:**
  - bow, sprint and crouch, first-person hand, match camera, Training;
  - polish audio;
  - HubDress, MapV2, the town and Vault showpieces, hub lighting and effects, ModeStatues, HubWalks, InteriorFade;
  - ArenaDecor, class gear.
- **Test code:** all VoxelTest harnesses and the four client probes.
- **Templates:** the published file holds WorldKit, MapV2, MapTown, ArenaDecor and ClassGearKit in ServerStorage (never replicated). Assets.Models (94 voxel meshes) and Assets.Vault are replicated and downloaded by every client, but used only with the switches on.

## Risks of publishing now
| Risk | Evidence |
|---|---|
| Schema v3 with no baseline | No `.schema-snapshot.json` (buglist "Schema baseline"); MIGRATIONS[2] never run on a stored live profile (luau-reviewer-fidelity.md:193) |
| Monetization never proven live | No real pass purchase (ask 16), Gem Handful test purchase not recorded (ask 9), questionnaire recheck open (ask 15), ids possibly never hand-saved (ask 18) |
| Uploaded assets and third-party IP | 92 fidelity uploads, atlas v3, Minecraft-pack Steve-style skin and items (decision 4, takedown risk accepted), Simulator Icon Pack (decision 7) |
| Never run on a live server | Fidelity and cartoon build never published (ask 12); no real-phone test (asks 13, V9); no touch controls (P1, ask 23) |
| Polish-off boot not re-run after Slices 6-7 | C114 last PASS 2026-11-07; NOT RUN since (the Theme flip is Aiden's call); the delta review proved it from code only |
| Ungated changes beyond state.json's list | MenuMouse, big-roll delay, Murder Mystery kill hold, Spleef overshoot |

## What the preflight must add (Game Master)
1. **C114 Polish-off boot test:** run it with the switches off (Aiden's OK for the flip). Play a full match of each mode, the shop, chests and the Locker.
2. **Schema baseline:** take `foreman.mjs schema-snapshot` at the staged version. Prove MIGRATIONS[2] on a copied v2 profile in Studio.
3. **Live play pass:** a computer-player pass of the live-path build (switches off), covering combat, queue with bots, respawn, Murder Mystery, store cards.
4. **Aiden's asks:** questionnaire (15), Studio test purchase (9), audience 16+ right after publish (12), phone check (13) before or right after.
