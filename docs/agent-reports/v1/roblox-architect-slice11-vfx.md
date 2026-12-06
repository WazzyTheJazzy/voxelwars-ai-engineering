# VOXELWARS WARDROBE SLICE 11 VFX — Architecture Document
Cycle: VoxelWars Release 2 (Wardrobe), feature Slice 11 VFX and trails | Studio: not provided (read-only run, no MCP; src-mirror = Studio at b93e32ef, 147 scripts, mirror-gate PASS) | Report path: T-Interactive/games/voxelwars/reports/v1/roblox-architect-slice11-vfx.md
Architecture: on disk under T-Interactive/games/voxelwars/: architecture.md, architecture-wardrobe.md (2a), architecture-kit.md (8a), reports/v1/roblox-architect-wardrobe-s10.md with game-master-s10-amendments.md, reports/v1/roblox-architect-wardrobe-feel.md, reports/v1/roblox-architect-class-kits.md with game-master-class-kits-amendments.md | Task: TYPE C. Specify Slice 11 so luau-scripter and experience-designer (build mode) can build it with no further design: 10 textured DropTrails (5 upgraded, 5 new; fixes V8); the new slots KillFx (6), Aura (5) and WinFx (5); the approved Mythic effects (Ember Spiral, Prism Rays, Meteor Shower, Starwell) and Legendary effects (Gilded Gleam, Lantern Drift, Firefeathers, Static Crackle); dressing-room previews of all of them. Mix per Aiden (2026-11-15): look B Glow Forge everywhere, KillFx B, Aura A, Trails A
Task type: C-HYBRID | Genre: VoxelWars, the existing game (Bed Wars and other modes; the hub, Locker and dressing room)
Feature: Slice 11, VFX and trails (plan typed-imagining-dragon.md Part B row 11; published-i-am-testing-rippling-moon.md 2a and 2b-2d)
HOOK: Your effects finally show: a kill throws a heroic ring along the ground and a rising column where the foe fell, a quiet ring of motes follows you round the town, a win showers you in confetti, fireworks, coins, a beam or a starfall crown, every trail is a picture that gets wider and lasts longer with rarity, and a Mythic or Legendary hat or cape carries its own effect.
ORIGINALITY CHECK: PASS
Originality source: carried from Slice 10 (roblox-architect-wardrobe-s10.md) and the F0 board (experience-designer-f0-board.md, f0-spec.md section 6: no effect copies a known game, film or brand). This feature changes no loop, metadata or place structure.
CONTENT LABEL TARGET: 16+ declared
KITS USED: none
PART BUDGET: 2012 Workspace BaseParts, unchanged (+0; hard limit 5000; actual before this cycle 2012 per state.json 2026-11-14, FEEL added none; the Game Master re-reads the count in Edit before the build)

Paths are relative to T-Interactive/games/voxelwars/ unless they start with `src-mirror/`. Find code by string, never by line number (KNOWN GOTCHAS). Line numbers below are from the mirror at b93e32ef and are orientation only.

## Overview

Slice 11 turns the F0 picks and the two frozen item-effect tiers into one effects system with one budget:
1. **Trails.** Every DropTrail becomes a textured ribbon whose width and lifetime rise with rarity (1.6 to 2.2 studs). Five rows are upgraded and five are new. Only the Mythic Void trail sheds particles, its one animated star stream (Trails A).
2. **KillFx.** The server decides when a kill effect plays and who sees it. It plays at the victim's ground spot for clients within 120 studs, at most once per killer every 0.5 s, at most 2 per client at a time, and never after the win (KillFx B, the heroic burst). Bot kills play too.
3. **Aura.** A quiet ground ring with motes plays in the town only, on everyone, with no tiers (Aura A).
4. **WinFx.** A 2-3 s effect plays on a match winner. Each client plays at most one.
5. **Item effects.** The four Mythic and four Legendary hat and cape effects use one shared nearest-player ranking: full or quiet in the hub, quiet in matches, paused during the win and while your dressing room is open.
6. **Previews.** The dressing room plays each of these:
   - KillFx on the stage dummy;
   - Aura, WinFx and item effects on the clone;
   - the trail on the clone's existing lap.

**Findings (luau-notes issue format, short):**
- #1 [MEDIUM] **Id collision.**
  - Location: MetaConfig COSMETICS. `Kill_Leaves` and `Kill_Thunder` are already KillMessage rows ("Leaf Rake", "Thunder").
  - Expected: one row per Id. Actual: the F0 table's KillFx Ids reuse them.
  - Impact: `Meta.Cosmetics.Rows[id]` would overwrite a live kill message.
  - Fix: architect. The new rows are slot-prefixed `KillFx_*` and `WinFx_*` (decision 3).
- #2 [MEDIUM] **Template home.**
  - Location: architecture-kit.md section 8, world/48 E1 SavedClean. The task says "templates under ReplicatedStorage.Assets.Fx".
  - Expected: saved ReplicatedStorage holds no kit template ("otherwise live clients would download the templates whatever the switch says").
  - Fix: architect. Templates are saved in `ServerStorage.KitArt.Fx` and copied by the existing KitArt.Init to `ReplicatedStorage.Assets.Fx.Cos` only while the switch is on (decision 2). At run time they are under ReplicatedStorage.Assets.Fx, as asked.
- #3 [MEDIUM] **KitArt.Validate refuses every effect.**
  - Location: src-mirror/ServerScriptService/Server/Services/KitArt.luau, `REFUSED` and `commonFaults`.
  - Actual: ParticleEmitter, Trail, Beam and any unnamed Attachment are refused for every family, the Fx family included.
  - Fix: luau-scripter. Add an Fx contract (Script Modifications, KitArt).
- #4 [MEDIUM] **The F0 caps assume a small crowd.**
  - Location: tools/kit/make_fx_tex.py `HUB_AURAS = 6`, `MATCH_TRAILS = 8`, one WinFx.
  - Actual: the game has 12-player modes (Config.luau `MaxPlayers = 12`), an unbounded hub crowd and team wins with several winners.
  - Fix: architect. Fixed per-scene quotas make the caps hold whatever the crowd (decision 10). They are guards inside Aiden's rules, not new tiers, and the F review shows them.
- #5 [HIGH until measured] **8-player match texture memory.**
  - The uncompressed upper bound is 160.7 MB against 150 (Budgets, Texture memory). The compressed estimate is 146.3.
  - Fix: Game Master. Measure in Test 7 scene 2, then use the levers in R1.
- #6 [LOW] **Legendary attachment frames.**
  - Location: art/kit/fx/legendary/hosts/hosts-manifest.json.
  - Actual: it has no `attachments` or `meshBoxes` block. Mythic's art/kit/fx/mythic/hosts-r2/hosts-manifest.json has one.
  - Fix: experience-designer, build step 1c.
- #7 [LOW] **The dressing room laps on the Trail chip.** It does not walk in place.
  - The built room laps the clone round a circle (Theme.Wardrobe.Lap, proven by C133Trail).
  - A trail draws only when it moves, so the lap is kept. The plan's "walks in place" would draw nothing.
- #8 [LOW] **Murder Mystery hides the killer** (`Mode.HideKiller`, AnimationCues precedent). A KillFx would name him, so none plays there.
- #9 [LOW] **Void kills.** A void death's root is below the arena (CharacterService cause "void"). KillFx plays at the victim's last hit spot instead.

## Feature Scope
- **Flavour:** C-HYBRID.
  - Code: shared, server, client and harness.
  - Config rows.
  - A new saved asset group, `ServerStorage.KitArt.Fx` (34 templates), written by a generated chunk.
  - No Workspace or zone change.
- **Agents:**
  - Game Master and experience-designer: the F0 tier freeze and the mix check.
  - experience-designer (build mode): the filing generator, the stand-in and real templates, uploads after Aiden's OK.
  - luau-scripter: every Luau change and the harness.
  - luau-reviewer.
  - roblox-playtester.
  - computer-player.
  - Not needed: world-builder (no zone) and ui-designer (no new GUI; the existing cards and chips are reused).
- **Actuals designed against:**
  - Workspace: 2012 BaseParts.
  - Scripts: 147.
  - StatsService: schema v3, untouched.
  - Texture: hub 107.17 MB; dressing-room peak 113.30 MB (reports/v1/roblox-playtester-feel-f1.md section A); 8-player match 141.5 MB and cutscene 134.8 MB (E1, quoted in roblox-architect-wardrobe-feel.md; to re-measure).
  - Check numbers: C134 is the one the plan reserves for FX (typed-imagining-dragon.md "Proof per slice"), and it is used here. C154-C159 stay free.

## Decisions

1. **The mix, per slot, exactly as the manifests hold it.** All textures are soft/ (look B).

   | Slot | Texture files used (all `style: "soft"`) | Emitter plan used (`fx-manifest.json` "effects", by `key` and `directions`) | Not used |
   |---|---|---|---|
   | DropTrail ribbon (10) | art/kit/fx/soft/trails/Trail_{Leaves,Sparks,Emerald,Ember,Void,Bubbles,Snow,Petals,Starlight,Storm}.png | the "trails" look rows (name, colours, textureLength, lifetime, lightEmission), width by the F0 rarity table (make_fx_tex.py `TRAIL_WIDTH`) | crisp/trails/* |
   | DropTrail particles | soft/flipbooks/Fx_Star.png | `Trail_Void` with `directions "A"` only: Fx_Star, rate 6, lifetime 0.5, sphere 0.6, LE 1, loop 8 fps, `animated` (live 3, low 0) | the seven `DropTrail` rows with `directions "B"` (Sparks, Petals, Emerald, Starlight, Ember, Storm, and Void B with Fx_Wisp) |
   | KillFx (6) | soft/flipbooks/Fx_Ring, Fx_Puff, Fx_Spark, Fx_Confetti, Fx_Leaf, Fx_Bolt, Fx_Star (512, Grid4x4); Fx_StarRing (128) | `Kill_Poof`, `Kill_Confetti`, `Kill_Leaves`, `Kill_Pumpkin`, `Kill_Thunder`, `Kill_Star` with `directions "B"`: the ground ring, then the rising column | the six `directions "A"` Kill rows; Fx_Seed (A Pumpkin only) |
   | Aura (5) | soft/flipbooks/Fx_AuraRing (128), Fx_Mote, Fx_Leaf, Fx_Snow (128), Fx_Spark, Fx_Star | `Aura_Fireflies`, `Aura_Leaves`, `Aura_Frost`, `Aura_Ember`, `Aura_Void` with `directions "A"`: ring + motes at the feet, full = quiet = 8 live | the five `directions "B"` Aura rows (full body, root motes, Fx_Wisp) |
   | WinFx (5) | soft/flipbooks/Fx_Confetti, Fx_Ring, Fx_Spark, Fx_Coin, Fx_Star, Fx_StarRing; soft/beams/Beam_Light | `Win_Confetti`, `Win_Fireworks`, `Win_Gold`, `Win_Beam`, `Win_Starfall` (`directions "AB"`) and `beams.Win_Beam` | none |
   | Mythic (4) | art/kit/fx/mythic/soft/flipbooks/Fx_{HeatPlume,Streak,Corona,Shard,Caustic,Nebula,Meteor,Swirl}.png + F0 soft Fx_Spark, Fx_Star, Fx_Mote | mythic-manifest.json (frozen, round 2), frames from mythic/hosts-r2/hosts-manifest.json `attachments` | mythic/crisp/ |
   | Legendary (4) | art/kit/fx/legendary/soft/flipbooks/Fx_{Gleam,SkyLantern,Feather,Arc,Glow,Sheen}.png + F0 soft Fx_Spark, Fx_Mote | legendary-manifest.json (frozen), frames from the new legendary/hosts-r2 (step 1c) | legendary/crisp/ |

   F0 soft textures shipped: 23 of 25. Fx_Wisp and Fx_Seed are unused and not uploaded.

2. **Templates** are saved in `ServerStorage.KitArt.Fx` (finding #2) and named `Fx_<Id>`:
   - The existing Fx family takes them (Theme.KitArt.Families: `From = "Fx_"`, Target `{ "Fx", "Cos" }`, Fallback true), so KitAssets and Families rows are unchanged.
   - Row templates: `Fx_<RowId>`. Item effects: `Fx_<effect key>`, e.g. `Fx_Mythic_FlameHalo`, `Fx_Legendary_Crown`.
   - 34 templates: 10 trails, 6 KillFx, 5 Aura, 5 WinFx, 4 Mythic, 4 Legendary.
   - At boot, KitArt.Init copies them to `ReplicatedStorage.Assets.Fx.Cos` only while `KitAssets.Enabled()`. On a non-Studio server it strips every `KitStandIn` template first.
3. **Row Ids are slot-prefixed** (finding #1):
   - `KillFx_Poof|Confetti|Leaves|Pumpkin|Thunder|Star`, `Aura_Fireflies|Leaves|Frost|Ember|Void`, `WinFx_Confetti|Fireworks|Gold|Beam|Starfall`.
   - New trails: `Trail_Bubbles|Snow|Petals|Starlight|Storm`.
   - The manifest keys (Kill_*, Win_*) stay the generator's source names, recorded on each template as attribute `FxSource`.
4. **No pools and no Index in Slice 11.**
   - Every new row has `Crates = NONE` and `InIndex = false`, the Slice 10 precedent. This keeps `MetaHarness INDEX_ALL_TOTAL = 44` (C40) unchanged.
   - Slice 12 adds pools, odds and Index pages ("What Slice 12 must add").
   - The 5 upgraded trails keep their rows and pools exactly; only their look changes.
5. **The server decides every KillFx** (CosFxService, on MatchEvents "Death", which fires only while `match.State == "Playing"`). A KillFx is sent only when all of these hold:
   - KitAssets is on;
   - the mode is not HideKiller;
   - the killer is a present Player other than the victim (bots wear nothing, so a bot killer plays none);
   - the killer's `Equipped.KillFx` row is owned and its template resolves;
   - `RateLimiter.Allow(killer, "KillFx_Play")` passes (gap 0.5 s), the shared limiter;
   - the spot is server-computed (ground under the victim's root; void deaths use the last hit spot within `Config.KillCreditWindow`, else no KillFx);
   - the recipient is a player of that match whose root is within 120 studs, with fewer than 2 of its KillFx still playing (server window by template `FxSeconds`).

   The client checks the same and also drops KillFx after the WinFx starts and in the hub. The kill feed is unchanged and still shows every kill.
6. **WinFx** (CosFxService, on MatchEvents "MatchEnded"):
   - **Eligible:** winners in `e.winners` who are present Players, alive in the match (the AnimationCues rule), with an owned `Equipped.WinFx` whose template resolves, and who pass `RateLimiter.Allow(winner, "WinFx_Play")` (gap 5).
   - **Who receives:** every match player within 120 studs of an eligible winner gets at most one WinFx: its own if it is one, else the nearest eligible winner's.
   - **On the client:** the start pauses item effects (approved rule), trail streams (a guard, decision 10) and further KillFx.
7. **Aura is built by the client.**
   - It reads the owner's `Cos_Aura` attribute, which CosmeticService.mirror already writes for every Meta.Slots slot.
   - It shows only while both you and the owner are in the hub (`Mode` attribute nil) and the camera is not away.
   - It has no tiers (Aura A); its rates are the template's.
   - Guard: the 6 nearest within 60 studs, you first.
8. **Trails.**
   - The ribbon is built where it is today: CosmeticService.Dress calls Wear.AttachTrail on the server; WardrobeStage calls it on the clone.
   - With the switch on, Wear.AttachTrail clones the template's Trail and its two attachments (the look lives in the template).
   - The Void star stream is client-only (CosmeticFx), so each client's budget governs it.
   - With no template, Wear.AttachTrail builds today's flat ribbon.
9. **Item effects follow mythic-fx-spec.md sections 6 and 11.3, built as proposed.**
   - **Ranking:** one shared nearest-player ranking over Mythic and Legendary wearers within 60 studs of your character.
   - **Hub:** you and the nearest other wearer full; the next 4 quiet; the rest off. The cap of 4 quiet is a guard: the spec's worst case is 6 in view.
   - **Match:** you and the nearest other wearer quiet; the rest off.
   - **Pauses:** during the WinFx (FxSeconds + 0.5) and while the camera is away (the room or the chest cutscene).
   - **One effect a player:** Mythic over Legendary, then hat over cape. This answers spec 11.7 question 4, confirmed.
   - **Lazy attach:** emitters are cloned when an effect first leaves Off and destroyed after 5 s Off, so far wearers load no textures.
   - **Tier changes never pop:** they only disable emitters, and live particles age out.
   - The Mythic match rule, the two-Mythic rule and the Mythic names are still open in frozen.json, so they go to WAITING ON AIDEN, built as these defaults.
10. **Caps cover cosmetic particles only**, beside HubWorldFx's own `ParticleCap = 250` (F0 question 6). Fixed quotas per scene make each cap hold by construction (sums under Budgets):
    - **Hub:** Aura 6, Stream 6, Item full 2, Item quiet 4.
    - **Match:** Stream 8, Item quiet 2, KillFx 2, WinFx 1.
    - **Room:** your Aura 1, Stream 1, Item full 1, KillFx preview 1, WinFx preview 1, plus the room sparkle budget 24.
    - **At the win:** trail streams are switched off and cleared, because 2 KillFx still live + the WinFx + 8 streams would be 84 of 80.
    - While the room is open, every town effect (yours included) is off (spec section 6, confirmed).
11. **One client controller, `Controllers.CosmeticFx`, and one shared rules module, `Shared.CosFx`.**
    - Slice 10's note named a `Controllers.MythicFx`. It is folded into CosmeticFx because one budget has to govern every slot.
    - Per-frame work runs on Heartbeat, never RenderStepped (the WardrobeStage house rule), so the checks run with the display asleep.
12. **Room previews.**
    - KillFx: plays once on the Dummy's floor point when its chip opens with an id and on every card tap. The clone flexes on the KillFx chip as on KillMessage.
    - Aura: on the clone on every chip while one is worn or tried.
    - WinFx: once on the clone with a win dance on chip open and on every tap.
    - Item effect: on the clone at full on every chip.
    - Trail: on the existing lap, Void with its stream.
    - The clone has no other dummy.
13. **Card art reuses the effect's own texture: no new upload.**
    - A Slice 11 row with no IconRects cell shows `CosFx.CardImage(row)`: frame 0 of its template's emitter marked `Card = true`, tinted with that emitter's first colour.
    - Trail rows show the left 128 x 128 of their trail texture.
    - Atlas cells are Slice 12's.
14. **Gating: no new switch line** (world/48 E2 counts them). Each path names its switch in the Gating table under Feature Design.
15. **Save data stays at schema v3.**
    - The new Equipped keys are derived the way `Equipped.Outfit` is.
    - Ownership stays in `Owned.Cosmetics`, the id set.
    - Ask 53 is widened, not decided (Player Data below).
16. **No sound in Slice 11.** No verified ids exist. F0's keys (`FxKillBurst`, `FxKillThunder`, `FxWin*`, `FxAuraOn`, `FxTrailDrop`) are reserved for a later audio step on the FEEL pipeline.
17. **Size lever.** `Theme.Fx.Cos.SizeScale = 1` multiplies every cloned emitter's Size keys. If F capture 1 shows Roblox draws Size differently, it is one Theme row, with no texture, manifest or frozen-tier change.
18. **Low-end** is `RewardFx.IsLowEnd()` (saved quality at or under `Theme.Fx.LowQualityLevel` 3) or the Studio override:
    - bursts use each emitter's `LowCount`;
    - loops use `LowRate`;
    - item effects run at × 0.5;
    - trail streams are off.
19. **Studio-only overrides** follow FEEL decision 15 (`assert(Config.IsStudio)`, nil resets):
    - `CosFx._SetQuota(scene, kind, n?)`;
    - `CosFxService._Break(name, on)` with NoKillGap, RangeAll, SkipBotVictims, WinFxToAll;
    - `CosmeticFx._Break(name, on)` with AuraInMatch, ItemFullEveryone, NoKillCap, NoWinPause;
    - `CosmeticFx._SetLowEnd(on?)`, `_AddFixture(model, dress)`, `_ClearFixtures()`, `_Receive(kind, ...)`;
    - `WardrobeStage._SetBreak("KeepFx", on)`;
    - reused: `KitAssets._SetEnabled`.

## Feature Design

### Budgets (hand-computed from the manifests; the Game Master reruns the tool, build step 1a)

**Per-row live particles** (fx-manifest.json `live` / `low`; frozen.json `full`/`quiet`/`lowFull`/`lowQuiet`)

| Slot | Rows: live (low-end) |
|---|---|
| Trail stream (A) | Trail_Void 3 (0); every other trail 0 (ribbon only) |
| KillFx (B) | Poof 13 (7) = Ring 1 + Puff 6 + Spark 6; Confetti 17 (9) = 1 + 4×3 + 4; Leaves 16 (8) = 1 + 6 + 6 + 3; Pumpkin 17 (8) = 1 + 5 + 8 + 3; Thunder 18 (10) = Bolt 1 + Ring 1 at 0 and 0.15 s (2) + Spark 12 + Puff 3; Star 18 (10) = StarRing 1 + Ring 1 + Star 8 + Spark 8 |
| Aura (A) | every row 8 (Fireflies, Leaves, Frost, Void 3.01; Ember 3.0). Fireflies: ring 0.5/s × 4 s = 2, motes 2/s × 3 s = 6; low ring 0.25 × 4 + motes 0.67 × 3 = 3.01 |
| WinFx (AB) | Confetti 22 (10), Fireworks 24 (15), Gold 23 (11), Beam 21 (11) + the beam, Starfall 21 (11) |
| Mythic | Ember Spiral 12.87 / 4.12 (6.44 / 2.06), Prism Rays 12.2 / 3.6, Meteor Shower 11.4 / 3.72, Starwell 11.5 / 3.95 |
| Legendary | Gilded Gleam 5.87 / 1.7, Lantern Drift 5.32 / 1.9, Firefeathers 5.95 / 1.91, Static Crackle 5.92 / 1.5 |

Worst row per slot: trail stream 3 (0); KillFx 18 (10); Aura 8 (3.01); WinFx 24 (15); item full 12.87 (6.44); item quiet 4.12 (2.06).

**Scene sums under the Slice 11 quotas** (`CosFx.SceneSum`, C134 Caps):

| Scene | Sum | Live | Cap | Low-end | Cap | Gate |
|---|---|---|---|---|---|---|
| Hub, town (room closed) | 6 aura × 8 + 6 stream × 3 + 2 full × 12.87 + 4 quiet × 4.12 = 48 + 18 + 25.74 + 16.48 | **108.22** | 120 | 6 × 3.01 + 0 + 2 × 6.44 + 4 × 2.06 = **39.18** | 60 | PASS |
| Room (town off) | aura 8 + stream 3 + item full 12.87 + KillFx preview 18 + WinFx preview 24 + room sparkle 24 | **89.87** (65.87 without the sparkle) | 120 | 3.01 + 0 + 6.44 + 10 + 15 + 12 = **46.45** | 60 | PASS |
| Match, fighting | 2 KillFx × 18 + 8 stream × 3 + 2 quiet × 4.12 = 36 + 24 + 8.24 | **68.24** | 80 | 20 + 0 + 4.12 = **24.12** | 40 | PASS |
| Match, the win (items and streams paused) | 2 KillFx still live × 18 + WinFx 24 | **60.00** | 80 | 20 + 15 = **35.00** | 40 | PASS |
| Control (C134 Caps): hub with Aura quota 12 | 96 + 18 + 25.74 + 16.48 | 156.22 | 120 | | | FAIL as expected |

**The tool's own rules on the mix**, as the step-1a rerun must report:
- F0 `check_caps` (previews beside the hub, 1 KillFx at the win):
  - hub 3 × 8 + 3 × 8 + 6 × 3 + 18 + 24 = **108**, low 6 × 3.01 + 0 + 10 + 15 = **43.06**;
  - match fight 2 × 18 + 8 × 3 = **60**, win 18 + 24 + 24 = **66**; low 20 / 25.
- `check_caps_mythic` and `check_caps_tiers` (chosen rule):
  - hub floor **108.22** / 39.18;
  - room **65.87** / 34.45;
  - fight **68.24** / 24.12;
  - win **66.0** / 25.0.
- `check_rules`: PASS. Every row used already passes in its own direction (fx-checks.json `rules.faults: []`), and the mix only selects rows.
- seam: PASS (soft rows, rollMax 1).

**Kid-safety limits:**
- **Bursts:** every Emit ≤ 40 sprites and every effect ≤ 40 live; the largest is Fireworks at 24.
- **Flashes:** Thunderclap's bolt flashes once (`flash: 1`). A client plays at most 2 KillFx, each at least 1.0 s long, so it sees at most 2 bolt flashes a second.
- **Other effects:** Static Crackle 2.8/s and twinkles at most 2.4/s, both ≤ 3.
- **Content:** no blood, gore, skulls or shattering.

**Texture memory** (uncompressed RGBA8, the team's convention, 1 MB = 2^20 bytes; mipmaps add a third; a BC3-compressed estimate is a quarter of that):

| Family | Files | Bytes | MB |
|---|---|---|---|
| F0 trails 512×128 | 10 | 2,621,440 | 2.50 |
| F0 books 512×512: Puff, Confetti, Leaf, Spark, Mote, Ring, Star, Bolt, Coin | 9 | 9,437,184 | 9.00 |
| F0 sprites 128: AuraRing, StarRing, Snow | 3 | 196,608 | 0.19 |
| F0 beam Beam_Light 512×128 | 1 | 262,144 | 0.25 |
| Mythic soft | 8 | 1,703,936 | 1.63 |
| Legendary soft | 6 | 983,040 | 0.94 |
| **All Slice 11** | **37** | **15,204,352** | **14.50** (19.33 with mips; about 4.8 compressed) |

| Scene (Test 7) | Measured baseline | Slice 11 textures that can load there | + MB (mips) | Upper bound | 150 MB cap |
|---|---|---|---|---|---|
| Hub, room closed | 107.17 (F1) | trails, Star, AuraRing, Mote, Leaf, Snow, Spark, Mythic, Legendary: 9.19 | +12.25 | 119.4 | PASS |
| Room peak (every Effects card and every Mythic and Legendary item tried) | 113.30 (F1) | all 37: 14.50 | +19.33 | 132.6 | PASS |
| 8-player Bed Wars match | 141.5 (E1, re-measure first) | all but AuraRing and Snow: 14.375 | +19.17 | **160.7** | OVER at the bound; compressed estimate 146.3 (R1) |
| Chest cutscene | 134.8 (E1) | none (no Slice 11 row in a pool; town effects paused while the camera is away) | +0 | 134.8 | PASS |

**Uploads: 37 images**: 23 F0 soft textures, 8 Mythic soft textures and 6 Legendary soft textures. Each is a new asset upload. The Game Master runs it after Aiden's OK (WAITING ON AIDEN), as with the 38 wear images (ask 56).

### Gating (Aiden may publish any saved state)

| Path | Switch | Live (switch off) |
|---|---|---|
| MetaConfig: the 3 new Slots, 21 rows, `Cosmetics.ItemFx`, 2 `Remote.Gaps`, `Wardrobe.Copy.ItemFx` | `Theme.KitArt.Enabled` (KIT_ART_ENABLED = IS_STUDIO) at load | absent: normalize, mirror and Locker_Equip see today's slots |
| Net: `KillFx_Play`, `WinFx_Play` | `Theme.KitArt.Enabled` at load | Remotes folder identical |
| Main: boot of Services.CosFxService | `Theme.KitArt.Enabled` (FindFirstChild + pcall, the KitArt boot precedent) | never required |
| ClientMain: Controllers.CosmeticFx.Init | `Theme.KitArt.Enabled` | never required |
| Every CosFxService and CosmeticFx path, `Wear.AttachTrail`'s template branch, `CosFx.Template` | `KitAssets.Enabled()` at run time (the same switch plus the Studio override) | not reached; CosmeticService builds today's flat trail |
| Templates: `ServerStorage.KitArt.Fx` to `Assets.Fx.Cos` | KitArt.Init with `KitAssets.Enabled()`; stand-ins stripped off-Studio | server-only Folder, never replicated |
| Room previews, cards, item note | `Theme.Wardrobe.Enabled` (Controllers.Wardrobe and WardrobeStage load only with the room on) | absent |
| Theme.Fx.Cos rows | inert data in the frozen table | read by nobody |

Live v620 republished: the saved additions are inert there. They are a server-only Folder, five ModuleScripts that are never required (Shared.CosFx is required by Shared.Wear but is pure: no instance and no connection at load), Theme rows, and the gated rows. Load-time absence is proven on the release preflight's switch-off boot (the R2-S10-C114OFF precedent), run-time absence by C134 SwitchOff.

### Template contract (`ServerStorage.KitArt.Fx.Fx_<key>`, a Folder)

- **Folder attributes:**
  - `KitKey` = Name, `KitFamily` = "Fx", `KitSlot` ∈ { DropTrail, KillFx, Aura, WinFx, ItemFx };
  - `KitStandIn: boolean`, `KitDigest: string` (the generator's plan digest), `FxSource` (the manifest key);
  - `FxLive`, `FxQuiet`, `FxLow`, `FxLowQuiet: number`;
  - `FxSeconds: number` (one-shots: the last emit time plus the longest lifetime; Win_Beam at least 2.6);
  - `FxAnchor` ∈ { Spot, Feet, Trail, Item }.
- **Children:** only Attachment, ParticleEmitter (under an Attachment), Trail and Beam. No BasePart, script, joint, light, Fire, Smoke or Sparkles.
- **Every ParticleEmitter:**
  - `Enabled = false`;
  - one-shots carry `EmitCount`, `EmitAt` (string "0;0.15"; "0" by default) and `LowCount`;
  - loops carry `Rate` and `LowRate`;
  - item effects carry `RateFull`, `RateQuiet` (0 = off on quiet) and `Role` ("Body" | "Accent" | "Signature" | "Detail");
  - exactly one emitter per KillFx, Aura and WinFx template has `Card = true`, and each Mythic has exactly one with `Animated = true`;
  - `Texture` is `rbxassetid://<n>`, or with `KitStandIn` the stand-in `Theme.Fx.Cos.StandInTexture`;
  - Roblox properties come from make_fx_tex.py `roblox_props()` (one source).
- **DropTrail templates:**
  - Attachments `TrailA` (0, +W/2, 0.5) and `TrailB` (0, −W/2, 0.5).
  - One Trail with Attachment0/1 = those two, set as:
    - Texture, TextureMode Wrap, TextureLength = 4 × W;
    - Lifetime by rarity;
    - WidthScale (0, 1) (1, 0.55);
    - Transparency (0, 0) (0.6, 0.2) (1, 1);
    - Color white (a stand-in uses the row's two colours and no texture);
    - LightEmission per row, FaceCamera true, MinLength 0.1.
  - Trail_Void also has an Attachment `Stream` (0, 0, 0.5) with attribute `Stream = true` and its Fx_Star emitter.
- **Spot, Feet and Trail anchors:** each emitter sits on its own Attachment at (0, y, 0) from the manifest's `y`. Feet is the root minus `CharacterRig.RootCenterY()` × the model's `GetScale()` (3.25 for this rig: its soles; R2-S11-AURAFEET, 2026-11-18).
- **ItemFx templates:**
  - Attachments named as in the manifests (Mythic_Orbit, Leg_Band, ...).
  - Attribute `Parent` ∈ { "Shell", "Row1".."Row5" }.
  - Position = hosts-r2 `partLocalPos`; Orientation = `partLocalOrientationFirst` (0, 180, 0) and then the spec tilt.
  - An orbit attachment also carries `OrbitR`, `OrbitDegs`, `OrbitPlane` ("XZ" | "XY") and `Tilt`.
- **Win_Beam:** Attachments `BeamBase` (feet) and `BeamTop` (+40), and a Beam between them: Beam_Light, Width0 3.0, Width1 1.5, LightEmission 0.8, Transparency (0, 1) (0.08, 0.25) (0.6, 0.35) (1, 1), for 2.6 s.

### Rows (MetaConfig, all under `if Theme.KitArt.Enabled`)

| Id | Slot | Name | Rarity | Set | Template |
|---|---|---|---|---|---|
| Trail_Bubbles | DropTrail | Soap Bubbles | Common | - | Fx_Trail_Bubbles |
| Trail_Snow | DropTrail | Snow Flurry | Uncommon | Frost | Fx_Trail_Snow |
| Trail_Petals | DropTrail | Blossom | Rare | - | Fx_Trail_Petals |
| Trail_Starlight | DropTrail | Starlight | Epic | Star | Fx_Trail_Starlight |
| Trail_Storm | DropTrail | Storm | Legendary | Storm | Fx_Trail_Storm |
| KillFx_Poof | KillFx | Poof | Common | - | Fx_KillFx_Poof (Kill_Poof B) |
| KillFx_Confetti | KillFx | Confetti Pop | Uncommon | - | Fx_KillFx_Confetti (Kill_Confetti B) |
| KillFx_Leaves | KillFx | Leaf Pile | Rare | Autumn | Fx_KillFx_Leaves (Kill_Leaves B) |
| KillFx_Pumpkin | KillFx | Pumpkin Pop | Epic | Autumn | Fx_KillFx_Pumpkin (Kill_Pumpkin B) |
| KillFx_Thunder | KillFx | Thunderclap | Legendary | Storm | Fx_KillFx_Thunder (Kill_Thunder B) |
| KillFx_Star | KillFx | Starburst | Mythic | Star | Fx_KillFx_Star (Kill_Star B) |
| Aura_Fireflies | Aura | Fireflies | Uncommon | - | Fx_Aura_Fireflies (A) |
| Aura_Leaves | Aura | Leaf Swirl | Rare | Autumn | Fx_Aura_Leaves (A) |
| Aura_Frost | Aura | Frost Ring | Epic | Frost | Fx_Aura_Frost (A) |
| Aura_Ember | Aura | Hearth Glow | Legendary | Ember | Fx_Aura_Ember (A) |
| Aura_Void | Aura | Void Ring | Mythic | Void | Fx_Aura_Void (A) |
| WinFx_Confetti | WinFx | Confetti Shower | Uncommon | - | Fx_WinFx_Confetti |
| WinFx_Fireworks | WinFx | Fireworks | Rare | - | Fx_WinFx_Fireworks |
| WinFx_Gold | WinFx | Gold Rush | Epic | - | Fx_WinFx_Gold |
| WinFx_Beam | WinFx | Victory Beam | Legendary | - | Fx_WinFx_Beam |
| WinFx_Starfall | WinFx | Starfall Crown | Mythic | Star | Fx_WinFx_Starfall |

- **Every new row:**
  - `Crates = NONE`, `InIndex = false`;
  - `Color = Meta.Rarities[rarity].Color`; the trails also carry `Color`/`Color2` from fx-manifest "trails" (Locker swatch and flat fallback);
  - `Set` (new optional field);
  - `Fx` = its template key (default `"Fx_" .. Id`).
- **Upgraded rows:** Trail_Leaves, Trail_Sparks, Trail_Emerald, Trail_Ember and Trail_Void are byte-unchanged; their templates `Fx_Trail_<key>` give the look.
- **`Meta.Cosmetics.ItemFx`** (wear Id → `{ Fx, Tier, Name }`):
  - Head_FlameHalo → Fx_Mythic_FlameHalo, Mythic, Ember Spiral;
  - Head_PrismHalo → Fx_Mythic_PrismHalo, Mythic, Prism Rays;
  - Cape_Starfall → Fx_Mythic_Starfall, Mythic, Meteor Shower;
  - Cape_Void → Fx_Mythic_Void, Mythic, Starwell;
  - Head_Crown → Fx_Legendary_Crown, Legendary, Gilded Gleam;
  - Head_EmberLanternCrown → Fx_Legendary_EmberLantern, Legendary, Lantern Drift;
  - Cape_Phoenix → Fx_Legendary_Phoenix, Legendary, Firefeathers;
  - Cape_Thunder → Fx_Legendary_Thunder, Legendary, Static Crackle.
  A new Mythic or Legendary item is one row plus a template.

### Server: CosFxService (detail under Script Modifications)
- **On "Damage":** record `lastHit[victim] = { Spot = victim root position, At = os.clock() }`.
- **On "Death":** the decision of decision 5, then `FireClient(KillFx_Play, recipient, index, spot)`. `index = CosFx.IndexOf("KillFx", id)` (the slot's rows in `COS.List` order, identical on server and client).
- **Spot:** `workspace:Raycast(from + (0, 0.5, 0), (0, −GroundRay − 0.5, 0))` with `RespectCanCollide = true`, excluding the victim and the killer. From = the victim's root (damage) or `lastHit` (void). No hit: from − (0, CharacterRig.RootCenterY(), 0).
- **On "MatchEnded":** decision 6, then `FireClient(WinFx_Play, recipient, index, winnerCharacter)`.
- **Debug** keeps counters and the last 20 sends.

### Client: CosmeticFx
- **Scene:** "Room" while `player:GetAttribute(Config.Anim.Polish.CutsceneAttribute) == true` (MetaUI's camera-away attribute: the room and the chest reveal), else "Match" while `player:GetAttribute("Mode") ~= nil`, else "Hub".
- **Every 0.25 s:**
  1. Candidates are `Players:GetPlayers()` characters plus Studio fixtures.
  2. For each one, read its root, its worn `Cosmetic_Head` / `Cosmetic_Cape` KitKeys, its `Cosmetic_Trail`, and its owner's `Cos_Aura`.
  3. Rank by distance with `CosFx.Rank`.
  4. Apply the scene's quotas. Apply rates only on a change: `Rate = base × (lowEnd and LowRate-or-0.5 or 1)`, `Enabled = Rate > 0`.
- **One-shots:**
  - KillFx: an Attachment `CosFx_Kill_<n>` under `workspace.Terrain` at the spot (world space, no part), with the template's emitter Attachments cloned under it.
  - WinFx: clones on the winner's HumanoidRootPart.
  - Each emitter emits `EmitCount` (or `LowCount`) at each `EmitAt` time (task.delay), and everything is destroyed at FxSeconds + 0.2.
- **Orbit:** one Heartbeat connection moves every orbit attachment whose effect is not Off: at most 6 in the hub and 2 in a match. `att.CFrame = CFrame.new(rest.Position) * rest.Rotation * orbit(θ)`, where rest is the template attachment's CFrame and `orbit` is the spec's XZ or XY formula (mythic-fx-spec.md section 5 item 4).
- **Instances:** every instance it makes is named with `Theme.Fx.Cos.Prefix` ("CosFx_").
- **Ledger:** `CosmeticFx.Debug().live` is the sum of the active entries' budgets for their tier. It is never above `Caps[scene] × (lowEnd and 0.5 or 1)`.
- **Preload:** at match start it preloads only your own KillFx and WinFx templates (`ContentProvider:PreloadAsync`), so your own first play never shows a blank. Others' load on first play (R6).

### UI (existing elements only; scripter wires)
- Chips `KillFxChip`, `AuraChip` and `WinFxChip` appear by themselves once rows exist (`WardrobeRules.ChipShown`). Their labels, hints and the Aura note ("Shows in the town only") are already in Meta.Wardrobe.
- `ActionBar.ItemNote` shows "Mythic effect: Ember Spiral" (`Copy.ItemFx = "%s effect: %s"`) for an item with an ItemFx row, unless the case has its own note. It is shown in the side layout only, as today.
- Cards for Slice 11 rows without an IconRects cell show `CosFx.CardImage` (decision 13).
- Touch: the cards are the existing tap targets. Nothing collects text.

## Script Modifications
One write per file, in the build order. Read every Studio source first; each saved state is publish-safe.

**Theme** (src-mirror/ReplicatedStorage/Shared/Theme.luau)
- CURRENTLY: `Fx = { MaxBurstSprites = 40, MaxFlashesPerSecond = 3, LowQualityLevel = 3, ... }` sits inside the deep-frozen table.
- CHANGE: add `Fx.Cos` (rows in the Config table) inside the literal. The switch lines are not touched.
- EDGE CASES: data only. The Studio overrides live in their readers' locals.

**MetaConfig** (src-mirror/ReplicatedStorage/Shared/MetaConfig.luau)
- CURRENTLY:
  - `SLOTS` gains "Outfit" under `if Theme.KitArt.Enabled`;
  - `CosmeticRow` type;
  - the `COSMETICS` list;
  - `SLICE10_WEAR` under the gate;
  - `Remote.Gaps`;
  - `Meta.Wardrobe.Copy`.
- CHANGE:
  1. The same `if` block inserts "KillFx", "Aura" and "WinFx" after "Outfit".
  2. `CosmeticRow` gains `Set: string?` and `Fx: string?`.
  3. A gated block after SLICE10_WEAR inserts the 21 rows above. It sets `Meta.Cosmetics.ItemFx`, `Meta.Remote.Gaps.KillFx_Play = 0.5`, `Meta.Remote.Gaps.WinFx_Play = 5` and `(Meta.Wardrobe.Copy :: any).ItemFx = "%s effect: %s"`.
  4. The loop that fills `Rows`/`List` stays last.
- EDGE CASES:
  - No existing row changes.
  - `INDEX_ALL_TOTAL` stays 44.
  - Serialise with other slices' MetaConfig edits.

**Net** (src-mirror/ReplicatedStorage/Shared/Net.luau)
- CHANGE:
  - `if Theme.KitArt.Enabled then table.insert(NAMES, "KillFx_Play"); table.insert(NAMES, "WinFx_Play") end`, placed after the Polish block.
  - Header lines under Server -> Client: `KillFx_Play (index: number, spot: Vector3)` and `WinFx_Play (index: number, character: Model)`, both "only with Theme.KitArt.Enabled".
- EDGE CASES: no OnServerEvent is connected, the precedent of Hud_Notice and Combat_Hit. Remote-audit R1 flags only handlers.

**CosFx** (new ModuleScript `ReplicatedStorage.Shared.CosFx`; requires Config, Theme, KitAssets only; pure, never yields or throws)
```lua
--!strict
export type Tier = string -- "Full" | "Quiet" | "Off"
export type Budget = { Live: number, Quiet: number, Low: number, LowQuiet: number, Seconds: number }
CosFx.Enabled(): boolean                                  -- KitAssets.Enabled()
CosFx.TemplateKey(id: string): string?                     -- ItemFx row .Fx, else the row's Fx, else nil
CosFx.Template(id: string): Folder?                        -- Enabled, KitAssets.Model(key) is a Folder with KitKey == key and KitFamily "Fx"
CosFx.ItemFx(wearId: string): { Fx: string, Tier: string, Name: string }?
CosFx.Pick(headId: string?, capeId: string?): string?      -- one effect a player: Mythic over Legendary, then hat over cape
CosFx.Order(slot: string): { string }                      -- the slot's row ids in COS.List order
CosFx.IndexOf(slot: string, id: string): number?
CosFx.IdAt(slot: string, index: number): string?
CosFx.Budget(template: Instance): Budget                   -- from the Fx* attributes
CosFx.TemplateLive(template: Instance, tier: Tier, lowEnd: boolean): number
    -- from the emitters: Σ Rate·maxLifetime (Full: RateFull or Rate; Quiet: RateQuiet; low: LowRate or × 0.5)
    -- + Σ count·#EmitAt (count = EmitCount, or LowCount on low-end), rounded to 0.01 as make_fx_tex.live()
CosFx.SceneSum(scene: string, lowEnd: boolean): (number, number)   -- (sum, cap), the Budgets formulas
CosFx.Rank(list: { { Key: any, Distance: number, Own: boolean } }, scene: string, kind: string): { [any]: Tier }
CosFx.TrailLook(id: string): { Width: number, Lifetime: number, Length: number, Texture: string, LightEmission: number, Stream: boolean }?
CosFx.CardImage(row: any): (string, Vector2, Vector2, Color3)?
CosFx.Validate(root: Instance?): { string }
    -- rows to templates (34), KitSlot = row slot, FxLive within 0.01 of TemplateLive, every EmitCount ≤ Theme.Fx.MaxBurstSprites,
    -- every template live ≤ 40, LightEmission ≤ GlowStep[rarity], one Animated on each Mythic and none below, one Card on
    -- KillFx/Aura/WinFx, flash rate ≤ Theme.Fx.MaxFlashesPerSecond, trail Width = WidthByRarity[rarity] and
    -- TextureLength = LengthPerWidth × Width, and every SceneSum ≤ its cap; root = a fixture for the control
CosFx._SetQuota(scene: string, kind: string, n: number?)   -- Studio only
```
- EDGE CASES:
  - A nil or unknown id returns nil or an empty list.
  - A stand-in template is returned in Studio only (KitArt.Init strips them elsewhere).

**Wear** (src-mirror/ReplicatedStorage/Shared/Wear.luau)
- CURRENTLY: `AttachTrail` builds the flat ribbon from `Theme.Wardrobe.Wear.Trail` and the row's colours. `Worn().Trail` is `{ Id = "", Anchor, Handle, Parts = 0, Color = "c1,c2" }`.
- CHANGE:
  - **AttachTrail:** after its guards, `local template = CosFx.Template(id)`. If it is a DropTrail template:
    1. Clone `TrailA` and `TrailB` as `TRAIL.AttachA` and `TRAIL.AttachB` (their Positions kept) onto the root.
    2. Clone the Trail as `TRAIL.Name` with Attachment0/1 set to the clones.
    3. Return it. The `Stream` attachment is never cloned here.
    Otherwise run today's code unchanged.
  - **Worn().Trail** adds `Width = (a0.Position - a1.Position).Magnitude` and `Texture = trail.Texture`. `WornInfo` gains `Width: number?` and `Texture: string?`.
  - **Header:** document both.
- EDGE CASES:
  - RemoveTrail is unchanged (same names).
  - The server and the clone run the same code, so C133 Parity holds.

**WardrobeRules** (src-mirror/ReplicatedStorage/Shared/WardrobeRules.luau)
- CHANGE: `WardrobeRules.ItemFxNote(row: any): string?` returns `string.format(META.Wardrobe.Copy.ItemFx, fx.Tier, fx.Name)` for a row with an ItemFx entry, else nil.
- EDGE CASES: pure; with the switch off, Copy.ItemFx is nil and it returns nil.

**KitArt** (src-mirror/ServerScriptService/Server/Services/KitArt.luau)
- CURRENTLY: `commonFaults` refuses `REFUSED` classes and any Attachment not in `ATTACHMENTS[family]`, for every family.
- CHANGE:
  - For family "Fx", `commonFaults` allows Attachment (any name), ParticleEmitter, Trail and Beam, and refuses any BasePart.
  - A new `fxFaults(template, final, add)` checks the template contract:
    - a Folder with KitKey = Name, KitFamily "Fx", a valid KitSlot and numeric Fx* attributes;
    - every emitter disabled, with the per-kind attributes;
    - every Texture an rbxassetid, or the stand-in only with KitStandIn;
    - DropTrail: one Trail on TrailA/TrailB and at most one Stream;
    - ItemFx: Parent ∈ {Shell, Row1..Row5};
    - Beam attachments inside the template.
  - With `final`: no stand-in and no stand-in texture.
  - Init is unchanged.
- EDGE CASES: Validate stays pure. Armor and the other families are unchanged.

**CosFxService** (new ModuleScript `ServerScriptService.Server.Services.CosFxService`)
```lua
--!strict
CosFxService.Init()  -- once; returns at once unless KitAssets.Enabled(); MatchEvents.Connect Damage, Death, MatchEnded;
                      -- Participant.OnRemoving clears lastHit and the per-recipient windows
CosFxService.KillSpot(fromRoot: Vector3, exclude: { Instance }): Vector3
CosFxService.Recipients(spot: Vector3, candidates: { { Player: Player, Position: Vector3 } }, range: number?): { Player }  -- pure
CosFxService.DecideKill(e: { [string]: any }): (string?, Vector3?, string)  -- (id, spot, reason); reasons: "ok", "off",
    -- "hidekiller", "notplayer", "self", "noitem", "notemplate", "gap", "nospot"
CosFxService.Debug(): { ran: boolean, sent: { KillFx: number, WinFx: number }, skipped: { [string]: number },
    log: { { kind: string, index: number, to: number, spot: Vector3?, at: number } } }
CosFxService._Break(name: string, on: boolean)          -- Studio: NoKillGap, RangeAll, SkipBotVictims, WinFxToAll
CosFxService._TestDeath(e: { [string]: any }): { [string]: any }   -- Studio: runs onDeath on a fixture event, returns the decision
CosFxService._TestEnd(e: { [string]: any }): { [string]: any }     -- Studio: runs onMatchEnded on a fixture
```
- READS: MatchEvents, Participant, StatsService.Read, RateLimiter.Allow, Net, CosFx, Theme.Fx.Cos, Config.KillCreditWindow.
- EDGE CASES:
  - A victim with no root, or with no hit spot on a void death: no KillFx.
  - A recipient with no root: none.
  - A WinFx sent to a character that dies before it plays: the client checks its root.
  - It never yields inside a MatchEvents handler. FireClient is non-blocking.

**Main** (src-mirror/ServerScriptService/Server/Main.server.luau)
- CHANGE: after `CosmeticService.Init()`, `if Theme.KitArt.Enabled then` find `Services:FindFirstChild("CosFxService")`, then `pcall(function() require(module).Init() end)` with `warn("[Main] CosFxService failed:", err)`. This is the KitArt boot pattern.

**CosmeticFx** (new ModuleScript `StarterPlayer.StarterPlayerScripts.Controllers.CosmeticFx`)
```lua
--!strict
CosmeticFx.Init()   -- once; nothing unless KitAssets.Enabled(); KillFx_Play and WinFx_Play listeners; one Heartbeat;
                    -- in Studio requires script.Parent.FxProbe and calls its Init (the HubWorldFx/WorldProbe precedent)
CosmeticFx.Strip(model: Instance): number             -- destroys every descendant named Prefix..*; the count
CosmeticFx.SyncPreview(model: Model, dress: { [string]: string })  -- room: aura, trail stream and item effect (Full)
CosmeticFx.PlayPreview(slot: string, id: string, at: CFrame | Model): boolean  -- room KillFx at a CFrame, WinFx on a
                    -- Model; replaces that slot's previous preview at once
CosmeticFx.ClearPreview(): number
CosmeticFx.Debug(): { scene: string, lowEnd: boolean, paused: boolean, live: number, cap: number,
    counts: { [string]: number }, entries: { { kind: string, id: string, tier: string, budget: number } },
    dropped: { [string]: number }, winUntil: number, orbitMoves: number, room: number }
-- Studio only: _Break(name, on), _SetLowEnd(on?), _AddFixture(model, dress), _ClearFixtures(), _Receive(kind, ...)
```
- **Client payload checks (fail silently, counted in `dropped.Malformed`):**
  - KillFx: `index` is an integer in 1..#Order("KillFx"); `spot` is a Vector3 with finite components and magnitude < 1e5.
  - WinFx: `character` is a Model in Workspace with a HumanoidRootPart, and `Players:GetPlayerFromCharacter(character)` is non-nil.
- READS: Net, CosFx, Wear (TRAIL names), Theme.Fx.Cos, RewardFx.IsLowEnd, Config.Anim.Polish.CutsceneAttribute, ContentProvider.
- EDGE CASES:
  - A host destroyed by a server re-dress (clearWorn) drops its entry (Destroying).
  - On respawn the character changes and the entry is rebuilt on the next scan.
  - Nothing writes to the server.

**ClientMain** (src-mirror/StarterPlayer/StarterPlayerScripts/ClientMain.client.luau)
- CHANGE: after the HubWorldFx spawn, `if Theme.KitArt.Enabled then task.spawn(function() require(Controllers:WaitForChild("CosmeticFx")).Init() end) end`.

**WardrobeStage** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/WardrobeStage.luau)
- CURRENTLY:
  - `wearSlot` handles the look, wear, tag, Frame and DropTrail slots;
  - `SetChip` sets `s.Flex = slot == "KillMessage"` and parents the Dummy for FaceAnchor shots;
  - `Enter` clones with `RigPreview.CloneForStage` (which keeps particles);
  - `Leave` destroys `s.Temp` and the clone.
- CHANGE:
  1. **Enter:** right after the clone is made, `CosmeticFx.Strip(clone)`. After dressing, `CosmeticFx.SyncPreview(clone, s.Dress)`.
  2. **wearSlot:**
     - "Aura": `SyncPreview`;
     - "KillFx" and "WinFx": record, and if `s.Chip == slot` and the id is not "", `playFx(s, slot)`;
     - after the Head, Cape and DropTrail branches: `SyncPreview`.
  3. **playFx:**
     - KillFx at `CFrame.new(anchorDummy.X, origin floor-top Y, anchorDummy.Z)`, read from `Theme.Fx.Cos.Room.DummyAnchor` and `Floor`;
     - WinFx on the clone, plus `AnimationPlayer.Play(clone, PACK.Dances[1])` unless `reduced()`.
  4. **SetChip:** `s.Flex = slot == "KillMessage" or slot == "KillFx"`. Opening the KillFx or WinFx chip with a dress id calls `playFx`.
  5. New `WardrobeStage.Replay(slot)`: `playFx` again (a re-tap).
  6. **Leave:** `CosmeticFx.ClearPreview()` under its own `safely`, before the clone goes, unless `breaks.KeepFx`.
  7. **Debug:** adds `fx = { room = CosmeticFx.Debug().room, instances = <count of Prefix* under the stage and clone> }`.
  8. **_SetBreak:** accepts "KeepFx".
- EDGE CASES:
  - The room's Temp cleanup is unchanged.
  - Previews never send anything.
  - Reduced motion skips the dance and the flex. The effects still play, because they are the item being previewed.

**Wardrobe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/Wardrobe.luau)
- CHANGE:
  - **mountIcon:** after `UIKit.SetIcon(label, key)`, if `IconRects.Rects[key] == nil` and `CosFx.CardImage(row)` returns, set Image, ImageRectOffset, ImageRectSize and ImageColor3, and set Visible true.
  - **renderActionBar:** `ItemNote` = `case.Note or WardrobeRules.ItemFxNote(row) or ROOM_META.Notes[chip] or ""`.
  - **onCard:** for slot "KillFx" or "WinFx", every tap (the worn branch included) ends with `WardrobeStage.Replay(slot)`.
- EDGE CASES: Locker_Equip is still the one thing sent (Wear and Wear all, unchanged).

**WardrobeProbe** (src-mirror/StarterPlayer/StarterPlayerScripts/Controllers/WardrobeProbe.luau)
- CHANGE:
  - The C133 "DropTrail" shows-branch compares the clone's trail with `CosFx.TrailLook(row.Id)` (Texture, Width ±0.001, Color white) when it returns, else today's colour pair.
  - New reading "C134Room" (Checks).
- EDGE CASES: C133Trail (the lap) is unchanged.

**FxProbe** (new ModuleScript `Controllers.FxProbe`, Studio only, loaded by CosmeticFx.Init)
- `Run` BindableFunction, the WardrobeProbe pattern, with readings C134Caps, C134Trail, C134Kill, C134Aura, C134Win, C134Items and C134Off.
- Each returns JSON `{ id, ok, control = { failed }, real }`, and every override it used is reset to nil.

**FxHarness** (new `ServerStorage.VoxelTest.FxHarness`, loaded by MetaHarness the way FeelHarness is)
- **t134Begin:** from the hub, `metaGrant { snapshot = true }`, then `StatsService._Test.Grant` of 34 ids: the 21 new rows, the 5 upgraded trails and the 8 item hosts. Then metaGrant's wear: Trail_Void and Head_PrismHalo. It returns `{ ok, granted = 34 }`.
- **t134Match / t134Kill / t134Win:** a harness match (Source "harness"; luau-scripter reuses BotHarness's existing harness-match helper) with the player and one passive bot 8 studs away.
  - t134Kill: real damage through CombatService credited to the player until the bot dies (the real Damage, GetKiller and Death chain).
  - t134Win: `match:End({ player }, "test")`.
- **t134End:** `metaGrant { restore = true }`, then Owned and Equipped compared with the snapshot.
- **check C134:** the 12 marks; attribute `FxMarks` on ServerStorage.VoxelTest.
- **MetaHarness:** one load line. The script count goes from 147 to 152.

**Art and tools** (experience-designer, Edit only for chunks; every chunk asserts GameId 10773531246, PlaceId 102398406188704 and `RunService:IsStudio() and not RunService:IsRunning()`, and is idempotent)
- `tools/kit/make_fx_tex.py`:
  - `-- --mix DropTrail=A,KillFx=B,Aura=A,WinFx=AB` runs `check_caps`, `check_caps_mythic` and `check_caps_tiers` on the chosen rows and writes `fx-checks.json` "capsMix";
  - the f0 frozen guard (step 1b).
- `art/kit/fx/legendary/hosts-r2/hosts-manifest.json` (step 1c).
- `tools/kit/make_fx_filing.py`:
  - reads the three manifests, both hosts-r2 files and `art/kit/fx/uploaded-fx.json` (texture key → asset id; 0 = not uploaded);
  - writes `world/43f_file_fx.luau` (the 34 templates; a template with any id 0 is a stand-in) and the E6 block of `world/48_kit_verify.luau`;
  - `--check` compares them with the manifests.
- `world/48`: new E6 FxLayout reading, with its control:
  - Fx holds exactly the 34 EXPECTED_FX keys as Folders with KitFamily "Fx";
  - with FINAL, no stand-in and every Texture = `rbxassetid://<EXPECTED_FX_TEXTURE>`.
- `content/assets.json`: the 37 ids go into "verified" (Foreman C3).

## Data Flow
| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| KillFx_Play (new; Theme.KitArt) | RemoteEvent | S→C | none: the client never sends; it receives `(index: integer, spot: Vector3)`, both server-made | send side: KitAssets.Enabled(); a MatchEvents "Death" (fires only while match.State is "Playing"); mode not HideKiller; killer a present Player ≠ victim; `Equipped.KillFx` row of Slot KillFx, owned (normalize resets anything else), template resolves; `RateLimiter.Allow(killer, "KillFx_Play")` (Gap 0.5); spot by raycast under the victim's root, or the last hit spot within KillCreditWindow on a void death, else none; recipients: that match's players with a root within 120 studs and fewer than 2 of their KillFx inside FxSeconds. No OnServerEvent: a client FireServer reaches nothing | the client checks types and range of index, finite spot; drops in the hub or room scene, after its WinFx start, or when 2 are playing; plays the template at spot (low-end LowCount) |
| WinFx_Play (new; Theme.KitArt) | RemoteEvent | S→C | none sent; receives `(index: integer, character: Model)` | KitAssets.Enabled(); MatchEnded; winner in `e.winners`, present Player, alive in the match, `Equipped.WinFx` owned, template resolves, `RateLimiter.Allow(winner, "WinFx_Play")` (Gap 5); each recipient (match player within 120 studs of an eligible winner) gets at most 1: its own, else the nearest | the client checks types; the character is in Workspace with a root and belongs to a Player; at most 1 playing; it pauses item effects and trail streams and drops later KillFx |
| Locker_Equip (existing, code unchanged) | RemoteEvent | C→S | `slot: string` (now also "KillFx", "Aura", "WinFx" with KitArt), `cosmeticId: string \| false` | unchanged: `RateLimiter.Guard(player, "Locker_Equip", true, true)` (rate, present, loaded, in the hub), slot in SLOT_SET, `RateLimiter.IsId`, `COS.Rows[id].Slot == slot`, owned or Free, changed (CosmeticService equip); fails silently | one `Set Equipped.<slot>`; `Cos_<slot>` mirrored |
| HarnessCall t134Begin, t134Match, t134Kill, t134Win, t134End, check C134, clientEvidence (Studio only) | existing harness path | C→S (harness) | command name | asserts IsStudio; harness only | the C134 marks; the profile is snapshotted and restored |

- **Server → client pushes:** `Cos_KillFx`, `Cos_Aura` and `Cos_WinFx` Player attributes, written by CosmeticService.mirror for every Meta.Slots slot, on load and on change. Clients read others' `Cos_Aura` for the hub aura and their own `Cos_KillFx`/`Cos_WinFx` for the match preload.
- **No paid path is touched:** no ProcessReceipt or product change.

## Config (new rows only)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Theme.Fx.Cos.Prefix | string | "CosFx_" | CosmeticFx, WardrobeStage, probes | one name rule for every client-made effect instance (Strip, teardown checks) |
| ...TemplatePrefix | string | "Fx_" | CosFx | the Fx family's kit prefix (Theme.KitArt.Families) |
| ...StandInTexture | string | "rbxasset://textures/particles/sparkles_main.dds" | generator, KitArt, CosFx | the engine texture ui/07 already uses: stand-ins upload nothing |
| ...SizeScale | number | 1 | CosmeticFx | F capture 1's lever (decision 17) |
| ...Caps | table | `{ Hub = 120, Match = 80, LowEndShare = 0.5 }` | CosFx, CosmeticFx | plan "Rules and budgets", C134 |
| ...Range | number | 60 | CosmeticFx | spec section 6: effects off beyond 60 studs; also auras and streams |
| ...RankSeconds | number | 0.25 | CosmeticFx | spec section 5 item 3 |
| ...Quotas.Hub | table | `{ Aura = 6, Stream = 6, ItemFull = 2, ItemQuiet = 4, KillFx = 0, WinFx = 0 }` | CosFx, CosmeticFx | 108.22 / 39.18 of 120 / 60 (decision 10) |
| ...Quotas.Match | table | `{ Aura = 0, Stream = 8, ItemFull = 0, ItemQuiet = 2, KillFx = 2, WinFx = 1 }` | same | 68.24 fight and 60 win of 80 |
| ...Quotas.Room | table | `{ Aura = 1, Stream = 1, ItemFull = 1, ItemQuiet = 0, KillFx = 1, WinFx = 1, Sparkle = 24 }` | same | 89.87 / 46.45 of 120 / 60; Sparkle = Theme.Wardrobe.Budgets.RoomParticles |
| ...KillFx | table | `{ Range = 120, GroundRay = 8, MaxPlaying = 2 }` | CosFxService, CosmeticFx | the board's "Same in both" |
| ...WinFx | table | `{ Range = 120, MaxPlaying = 1, PauseExtra = 0.5 }` | same | WinFx on the winner only; spec WinPauseExtra |
| ...Item | table | `{ TierOrder = { "Mythic", "Legendary" }, SlotOrder = { "Head", "Cape" }, LowEndRate = 0.5, DetachSeconds = 5 }` | CosFx.Pick, CosmeticFx | one effect a player; spec LowEndRate |
| ...Trail | table | `{ WidthByRarity = { Common = 1.6, Uncommon = 1.6, Rare = 1.8, Epic = 2.0, Legendary = 2.2, Mythic = 2.2 }, LifetimeByRarity = { Common = 0.5, Uncommon = 0.5, Rare = 0.6, Epic = 0.7, Legendary = 0.8, Mythic = 0.8 }, LengthPerWidth = 4, WidthScale = { 1, 0.55 }, Transparency = { { 0, 0 }, { 0.6, 0.2 }, { 1, 1 } } }` | CosFx.Validate, C134 Trail | the F0 rarity table and trail rules (the templates carry the values; these check them) |
| ...GlowStep | table | `{ Common = 0, Uncommon = 0, Rare = 0, Epic = 0.5, Legendary = 0.8, Mythic = 1 }` | CosFx.Validate | Part B's rarity look |
| ...Room | table | `{ DummyAnchor = "Anchor_Dummy", Floor = "Origin" }` | WardrobeStage | KillFx preview spot on the stage's floor |
| ...Preload | table | `{ Own = true, Others = false }` | CosmeticFx | R1/R6 trade-off |
| Meta.Remote.Gaps.KillFx_Play (gated) | number | 0.5 | RateLimiter.Allow | at most 1 per killer per 0.5 s |
| Meta.Remote.Gaps.WinFx_Play (gated) | number | 5 | RateLimiter.Allow | one WinFx a winner a match (safety) |
| Meta.Cosmetics.ItemFx (gated) | table | the 8 rows above | CosFx | spec row field `MythicFx`, as a separate table |
| Meta.Wardrobe.Copy.ItemFx (gated) | string | "%s effect: %s" | WardrobeRules.ItemFxNote | spec section 1 "Mythic effect: Ember Spiral" |
| Meta Slots (gated) | list | + "KillFx", "Aura", "WinFx" | StatsService, CosmeticService, Wardrobe | the new slots |
| Content rows (gated) | rows | the 21 in Feature Design | everything | new content is rows plus templates |

## Player Data
- **Store:** unchanged; schema v3; StatsService untouched, so schema-guard S2 stays quiet (it fingerprints StatsService only).
- **Schema:**
  - `Equipped.KillFx: string = ""`, `Equipped.Aura: string = ""`, `Equipped.WinFx: string = ""`;
  - they exist only while Meta.Slots holds them (KitArt on);
  - defaultProfile adds them for new profiles; normalize adds them to old ones (an absent slot reads `""`) and resets an id that is not owned or not that slot's.
  - **Owned needs no new shape:** the new ids live in `Owned.Cosmetics`, the existing id set.
- **Migration:** none.
  - On a server with the switch off, normalize never iterates the new slots, and "unknown keys stay" (StatsService header), so a save made with Release 2 and then read by today's server keeps the keys and loses nothing.
  - This is exactly Slice 10's `Equipped.Outfit` mechanism (decision 1).
- **Ask 53** (open, live_publish) asks whether Release 2 keeps v3 for "one new field, the class outfit". Slice 11 adds three more fields of the same kind.
  - Not decided here. The Game Master widens ask 53's wording (WAITING ON AIDEN).
  - If Aiden picks v4, `MIGRATIONS[3]` sets all four keys to "" in the Release 2 switch-on change. Slice 11's code is the same either way.

## Existing System Interactions
- **CosmeticService:** code unchanged.
  - Dress calls Wear.AttachTrail when Wear.Enabled() (now templated).
  - clearWorn's names are unchanged, so a re-dress removes the textured trail too.
  - mirror writes the 3 new Cos_ attributes.
  - equip validates the new slots through SLOT_SET.
- **MatchService, CombatService, AnimationCues:** unchanged.
  - CosFxService only subscribes to Damage, Death and MatchEnded.
  - The kill feed (`match:Notice(KillLine)`) and the Kill_Flex cue are untouched.
  - HideKiller handling mirrors AnimationCues.
- **Training:** its dummies' deaths fire "Death", so your KillFx plays on them. This counts as a bot kill (Training is a mode, so the match scene and quotas apply).
- **KitArt.Init and KitAssets:** unchanged. The Fx family's folder is just no longer empty. C130's fixture uses "Fx_A" and is unaffected.
- **world/48:**
  - E1 still holds (nothing saved under ReplicatedStorage);
  - E3 still holds (Fx is a family Source);
  - E6 is new;
  - E2 is unchanged (no new switch line).
- **AnimationPlayer:** the KitMythic glow loops and HatSpin are untouched. Item-effect attachments sit on Shell or Row parts, not on Spin, so Prism Rays sweep the turning crystals (spec section 4).
- **Wear.Worn and C133 Parity:** Attachments are not BaseParts, so Parts counts are unchanged. Trail gains Width and Texture on both sides.
- **RigPreview:** `Clone` strips emitters (portraits, the cutscene). `CloneForStage` keeps them, so WardrobeStage strips `CosFx_*`.
- **ChestCutscene, C50 and C51:** nothing in a pool. The camera-away attribute pauses town effects during the reveal.
- **HubWorldFx:** keeps its own 250 budget.
- **Index and C40:** unchanged (InIndex false).
- **Foreman:**
  - R1: S→C remotes have no handler;
  - R2 and E1: no purchase;
  - C1: no id 0 is ever written, because stand-ins use the engine texture;
  - C3: the 37 ids in content/assets.json;
  - S2: quiet.
- **Switch-off readings for the release preflight boot (they cannot run in Studio):**
  - no KillFx, Aura or WinFx in Meta.Slots and none of the 21 Ids in Rows;
  - `Cosmetics.ItemFx` nil and no Gaps rows;
  - no KillFx_Play or WinFx_Play in ReplicatedStorage.Remotes;
  - no Assets.Fx.Cos;
  - CosFxService.Debug().ran false;
  - a hub trail flat (Texture "", width 1.6, Lifetime 0.5, row colours).

## Checks
Every mark runs its control first, and the control must fail.

**C134 (new): FxHarness, attribute `FxMarks`, 12 marks**

| # | Mark | Side | Passes when | Control (must fail first) |
|---|---|---|---|---|
| 1 | Rows | server, pure | the 21 rows exactly as in Feature Design (Id, Slot, Name, Rarity, Set, Crates {}, InIndex false); the 8 ItemFx rows; Meta.Slots holds KillFx, Aura and WinFx; `Order("KillFx")` and `Order("WinFx")` in table order; 34 templates resolve with the right KitSlot; every FxLive and FxLow equals `TemplateLive` within 0.01 and the Budgets table; `CosFx.Validate()` = 0; `KitArt.Validate(ServerStorage.KitArt)` has 0 Fx problems; the client's Order lists equal the server's (C134Caps evidence) | a detached fixture template with EmitCount 41, LightEmission 0.8 on a Rare row and FxLive 99 gives at least 3 problems from `CosFx.Validate(fixture)` |
| 2 | Caps | server pure + client (FxProbe C134Caps) | `SceneSum`: Hub 108.22 / 39.18, Room 89.87 / 46.45, MatchFight 68.24 / 24.12, MatchWin 60.00 / 35.00, each ≤ its cap; live: in each scripted scene, `CosmeticFx.Debug().live` sampled every 0.1 s stays ≤ cap (× 0.5 under `_SetLowEnd(true)`). The scenes: hub with 8 fixture wearers of the worst rows; room with every preview; match with 2 KillFx, 8 fixture Void trails and 2 Mythic wearers; the win | `CosFx._SetQuota("Hub", "Aura", 12)`: Hub 156.22 > 120 (reset nil) |
| 3 | Trail | client (FxProbe C134Trail) + server | each of the 10 rows on a scratch rig through Wear.AttachTrail: attachment gap = WidthByRarity ±0.001; Lifetime; TextureLength = 4 × Width; Wrap; Texture = the template's; WidthScale and Transparency keys; Color white; LightEmission; FaceCamera; Sparks 1.8 > 1.6 (V8); only Trail_Void gets the client stream (1 emitter, Rate 6, off on low-end); the server half: the test player's server-built trail equals the client-built one (Worn Width, Texture, Color) | `KitAssets._SetEnabled(false)`: Trail_Sparks is the flat 1.6 ribbon with no texture (reset nil) |
| 4 | KillRange | server | `Recipients(spot, fixtures at 0, 60, 119.9, 120.1, 300)` = the first three; t134Kill sends exactly 1 KillFx_Play, to the player, index = `IndexOf("KillFx", Cos_KillFx)`, spot within 0.5 studs of the bot's floor top | `_Break("RangeAll")`: 120.1 and 300 included |
| 5 | KillRate | server | `_TestDeath` by one killer at real times 0, +0.2 and +0.6 s gives sends at 0 and 0.6 only (skipped.gap 1); a second killer interleaved is independent | `_Break("NoKillGap")`: 3 sends |
| 6 | KillWho | server | bot victim: sent; bot killer: none; self-kill: none; HideKiller fixture: none (the feed line is still noticed); void with a hit spot ≤ KillCreditWindow: sent at that spot; void with no spot: none | `_Break("SkipBotVictims")`: the bot victim gets none |
| 7 | KillClient | client (FxProbe C134Kill) | match scene: 4 `_Receive("KillFx")` within 0.1 s give 2 playing and 2 dropped; after a WinFx: dropped; hub scene: dropped; `CosFx_Kill_*` gone by FxSeconds + 0.2; low-end bursts = LowCount; malformed payloads (index 0, 7, 1.5, a NaN spot, a string) dropped silently | `_Break("NoKillCap")`: 4 play |
| 8 | Aura | client (FxProbe C134Aura) | hub, standing: each attachment of your aura and of a WinFx_Beam preview played on you sits at the floor under you (a CanCollide ray from your root) plus its template height, within 0.05 (R2-S11-AURAFEET); your root has `CosFx_Aura` with the row's 2 emitters, LockedToPart, template rates (LowRate on low-end); 8 fixture wearers give exactly the 6 nearest within 60 on; one at 61 is off; room open: every town aura disabled; t134Match: 0 `CosFx_Aura` on any character within 1 s; back in the hub: on again | `CosmeticFx._SetFeet(3.4)` (Slice 11's frame): both Feet gaps 0.15 > 0.05; `_Break("AuraInMatch")`: yours stays in the match; the mark's control fails only when both do |
| 9 | WinFx | server + client (FxProbe C134Win) | t134Win with the player as winner, a bot loser and a fixture second winner: each recipient gets at most 1, its own first; every sent character belongs to a winner; client: `CosFx_Win_*` under the winner's root; item entries and streams Off until FxSeconds + 0.5; KillFx dropped after; at most 1 playing | `CosFxService._Break("WinFxToAll")`: the loser's character gets one |
| 10 | Items | client (FxProbe C134Items) | fixture rigs: FlameHalo @5, Starfall @20, Crown @40, Phoenix @50, PrismHalo + Void cape @30 (the hat plays), Crown + Starfall @35 (the Mythic cape plays), Crown + Phoenix @45 (the hat plays), one @70; your character in Prism Halo. Hub: you and the nearest Full, the next 4 Quiet, the rest Off, 70 Off. Rates are RateFull or RateQuiet (× 0.5 low-end) with Enabled = Rate > 0; a tier change never calls Clear; orbit moves ≤ 6 a frame. Match scene: you and the nearest Quiet, the rest Off. WinFx and room open: all Off | `_Break("ItemFullEveryone")`: the 40-stud rig is Full |
| 11 | Room | client (WardrobeProbe C134Room) | open the room, Effects group:<br>• KillFx chip and each of 6 cards: one `CosFx_Kill_*` at the Dummy's floor point from `Fx_<id>`; a re-tap replays.<br>• Aura chip and each of 5 cards: `CosFx_Aura` on the clone.<br>• WinFx chip and each of 5 cards: `CosFx_Win_*` on the clone.<br>• DropTrail chip with Trail_Void: textured trail and stream on the lapping clone.<br>• Head_PrismHalo try-on: the clone's effect Full.<br>• While open: town paused, live ≤ 120 at every sample, and 0 Locker_Equip except on Wear.<br>• Close: 0 `CosFx_*` under workspace.CurrentCamera, the clone gone, `Debug().room` = 0, the town resumed within 0.5 s | `WardrobeStage._SetBreak("KeepFx", true)`: instances remain after close (reset) |
| 12 | SwitchOff | server + client (FxProbe C134Off) | `KitAssets._SetEnabled(false)` on both sides: a fixture Death and a fixture MatchEnded send 0; within 1 s CosmeticFx has 0 town entries and makes no new `CosFx_*`; Wear.AttachTrail is flat; `CosFx.Template(id)` is nil. The load-time readings join the preflight boot list | the same readings with the override nil show sends > 0, so the "off" expectation fails as expected |

**Existing checks to rerun**
- C133 (13/13): the DropTrail branch reads the textured look; TryOn still sees 0 Locker_Equip.
- C152 (10/10).
- C153 (7/7).
- C50 and C51.
- C130 (8/8, both switch states).
- world/48 (E1-E6).
- roblox-playtester:
  - **Test 6:** ServerStorage.KitArt.Fx has 34 Folders; at run time Assets.Fx.Cos has 34; the 2 remotes exist; CosFx.Validate = 0.
  - **Test 7, scene 1:** the room with every Effects card and every Mythic and Legendary item tried, peak ≤ 150 MB.
  - **Test 7, scene 2:** an 8-player Bed Wars match ≤ 150 MB. The player plus 7 bots; FxProbe puts client-side fixture trails (8 distinct), 2 Mythic effects, all 6 KillFx kinds and 1 WinFx on them.
  - **Test 7, scene 3:** the cutscene unchanged.
  - **All three:** `CosmeticFx.Debug().live` ≤ the cap.
- "Slice 11 complete" means C134 12/12 plus these reruns. It becomes a K3b precondition, together with world/48 FINAL E6 (0 Fx stand-ins) and the 37 ids verified.

## Build Order
Rules for every step:
- Each save is publish-safe.
- The switch lines stay as they are.
- No "PASS" or "gates passed" line is written before a step ends.
- No play session runs while a game is in front.

1. **F0 tier freeze (Aiden-approved 2026-11-15).**
   - **1a. Mix check** (Game Master with experience-designer):
     - add `--mix` to make_fx_tex.py;
     - rerun into `--out` scratch;
     - the results must equal the Budgets section: F0 check_caps hub 108 / 43.06, match 66 / 25 (fight 60 / 20); mythic and tiers hub 108.22 / 39.18, room 65.87 / 34.45, fight 68.24 / 24.12, win 66 / 25; rules PASS; seam PASS;
     - then write fx-checks.json "capsMix".
   - **1b. frozen.json** gains tier `"f0"`:
     - approved 2026-11-15, words = the state.json decision line, board https://claude.ai/artifact/XtnhBNVwyDAETsFdW19q6M;
     - decided: Look B, KillFx B, Aura A, Trails A, width rising with rarity, KillFx on bot kills;
     - open: F0 questions 4 and 5;
     - pinned by sha1: the 23 soft files (sha1 = fx-manifest.json `fileSha1`), fx-manifest.json, fx-checks.json, fx-contact.png, f0-board/index.html and its img/;
     - make_fx_tex.py refuses to write the pinned root files (exit 3), and `-- --frozen all` covers f0.
   - **1c. Legendary hosts-r2:** `art/kit/fx/legendary/hosts-r2/hosts-manifest.json`, with the Mythic hosts-r2 `attachments` block for the 4 Legendary hosts, from the committed Slice 10 wear manifests by the same attachmentFrames rule, and `sameAsFrozenHost` all true.
   - Commit.
2. **experience-designer build mode:**
   - write make_fx_filing.py;
   - generate and run `world/43f_file_fx.luau` with stand-ins (uploaded-fx.json all 0): 34 templates, KitStandIn true;
   - add world/48 E6;
   - run 48 (E6 PASS, stand-ins 34);
   - commit.
   - After Aiden's upload OK (WAITING ON AIDEN):
     1. The Game Master uploads the 37 soft PNGs and verifies they are pixel-identical (the ask-56 procedure).
     2. Fill uploaded-fx.json and content/assets.json.
     3. Rerun `make_fx_filing.py --file`, then 43f (stand-ins 0), then 48.
3. **luau-scripter** (Edit; one write per file, in this order):
   1. Theme
   2. MetaConfig
   3. Net
   4. CosFx
   5. Wear
   6. WardrobeRules
   7. KitArt
   8. CosFxService
   9. Main
   10. CosmeticFx
   11. ClientMain
   12. WardrobeStage
   13. Wardrobe
   14. WardrobeProbe, FxProbe
   15. FxHarness and MetaHarness

   Read BotHarness's harness-match helper first. Then the Game Master runs the mirror and mirror-gate (C1, C3 and R1 clean, S2 quiet).
4. **luau-reviewer:** every diff plus 43f and 48. Fix loop until `VERDICT: PASS`.
5. **Session** (Ask: the session):
   - foreground check;
   - roblox-playtester Tests 1-8 (Tests 6 and 7 as above);
   - the walkthrough (C134 12/12 and the reruns);
   - computer-player by real input.
   - F Studio captures for Aiden:
     1. Size scale: a KillFx burst beside a 2-stud part. Set SizeScale if off.
     2. Thunderclap's bolt is a tall card that flashes once.
     3. FlipbookStartRandom loops are out of step; OneShot books end with the particle.
     4. LightEmission 0.5-1 over the grass and the warm floor: the solid body reads (Glow Forge contrast).
     5. Trails: FaceCamera, widths 1.6-2.2, WidthScale and Transparency, square Wrap texels; Sparks readable at 30 studs on a phone (V8).
     6. ZOffset: the Starfall Crown sits behind the head (-1.2); the Mythic bodies (-0.8, -1.0, -0.6, -0.5) sit behind head and body. B's body glow is not used.
     7. C134 live: hub ≤ 120 with 6 auras and 6 effect wearers; 8-player match ≤ 80; low-end half; KillFx only within 120; no aura in a match; the item LOD.
     8. Test 7 ≤ 150 MB with the room open and in an 8-player match.

     Plus mythic-fx-spec.md section 9 items 1-11 and section 11.6 items 1-5.
6. **Save (Ask), then record:**
   - state.json Slice 11 done; the K3b preconditions; the preflight switch-off readings;
   - buglist (V8 to FIXED once capture 5 passes);
   - commit and push.

**What Slice 12 must add:**
- pools for the 21 rows (F0's proposal: Wood +10, Gem +15, 4 in both) and their per-item odds, per Aiden's P table (ask 18);
- `InIndex` true, Index pages KillFx, Aura and WinFx, DropTrail +5, and `INDEX_ALL_TOTAL` (C40);
- atlas cells `Cos_<id>` for the Index, Locker and reveal, or reuse of `CosFx.CardImage`;
- the chest-reveal look for a won effect row;
- Workshop rows where chests are blocked;
- a source for every row before K3b (a row with no source cannot be got);
- C135.

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace (actual 2012) | +0 | nothing saved in Workspace |
| ServerStorage.KitArt.Fx | +0 | 34 Folders: Attachments, emitters, 10 Trails, 1 Beam; no BasePart (Validate refuses one) |
| Run time, town or match | +0 | KillFx holders are Attachments under workspace.Terrain; WinFx, auras and item effects attach to existing parts |
| Run time, dressing room | +0 | previews attach to the Dummy floor point (Terrain attachment) and the clone; Budgets.StageParts 300 unchanged |
| Scripts | 147 → 152 | CosFx, CosFxService, CosmeticFx, FxProbe, FxHarness |

Total Workspace: 2012 of 5000; reserve 2988.

## PLAY-TEST WALKTHROUGH
**Goal:** in Studio, Slice 11's effects play by the approved rules and within the caps, and they leave nothing behind:
- textured trails;
- KillFx by the server's range and rate rules, bot kills included;
- auras in the hub only;
- WinFx on the winner only;
- Mythic and Legendary effects by the ranking;
- every dressing-room preview, with a clean close.

**Proof:**
- `ServerStorage.VoxelTest` attribute `FxMarks` = 12.
- Read it with execute_luau, datamodel "Server", within 10 s of `check C134` (step 14): `return game:GetService("ServerStorage").VoxelTest:GetAttribute("FxMarks")`.
- The evidence reads `controls=12/12 failed as expected`. FxMarks is set only by FxHarness.

**Controls:**
- W to walk; LeftControl to sprint; E on the HubStation-tagged Locker part (`Station = "Locker"`); Q closes a panel.
- Left click on PlayerGui paths (`user_mouse_input` instance_path; list them with scripts/ClientUiQuery.luau):
  - `PlayerGui.HubPanels.LockerPanel.WardrobeList.Groups.EffectsTab`;
  - `...WardrobeList.Sections.KillFxChip` / `AuraChip` / `WinFxChip` / `DropTrailChip`;
  - `...WardrobeList.CardGrid.ItemCard_<Id>`;
  - `...WardrobeList.ActionBar.MainButton`;
  - `...LockerPanel.StageControls.CloseButton`.
- Harness (Server): `local call = game:GetService("ServerStorage").VoxelTest.HarnessCall; return game:GetService("HttpService"):JSONEncode(call:Invoke("<cmd>", {}))`.
- Probes (Client): `game.Players.LocalPlayer.PlayerScripts.Controllers.FxProbe.Run:Invoke(id)` and `...WardrobeProbe.Run:Invoke("C134Room")`; then Server `call:Invoke("clientEvidence", { id = id, json = <string> })`.

**Hazards per zone:**
- Workspace.Map (the town): none; there is no combat in the hub.
- The t134Match harness arena: the bot is passive, so dying here is not expected. If the player dies, rerun t134Match.
- The dressing room and the Vault stage are client-only: none.

**Steps:**
1. **Edit:**
   - get_studio_state is Edit, DevPlayLock nil, no game in front, RenderStepped > 0.
   - Expect `ServerStorage.KitArt.Fx` with 34 Folders named `Fx_*`.
   - Run world/48: expect E6 pass and, after the upload step, stand-ins 0.
   - Install AgentHelpers.
2. **start_stop_play.**
   - Expect Server and Client datamodels and `ProfileLoaded` true within 30 s.
   - Expect `ReplicatedStorage.Assets.Fx.Cos` with 34 children, and `ReplicatedStorage.Remotes.KillFx_Play` and `.WinFx_Play`.
   - Expect no `[CosmeticFx]`, `[CosFxService]` or `[KitArt]` warning in get_console_output.
3. **Server `t134Begin`.** Expect `{ ok = true, granted = 34 }`. Within 3 s, on the Client:
   - `Players.LocalPlayer.Character.HumanoidRootPart.Cosmetic_Trail.Texture` starts with "rbxassetid://";
   - the gap between `CosmeticTrailA` and `CosmeticTrailB` is 2.2;
   - `CosmeticFx.Debug().entries` holds a Stream for Trail_Void and an Item for Mythic_PrismHalo with tier "Full".
4. **Open the room:**
   - Navigate to the Locker station and press E.
   - Within 1.5 s expect `...LockerPanel.WardrobeList.Visible` true, `workspace.CurrentCamera.Wardrobe.WardrobeClone` present and `CosmeticFx.Debug().paused` true.
5. **KillFx:**
   - Click `Groups.EffectsTab`, then `Sections.KillFxChip`, then `CardGrid.ItemCard_KillFx_Star`.
   - Expect a `CosFx_Kill_*` attachment within 0.3 s, gone within 2.5 s.
   - Click `ActionBar.MainButton`. Expect Server `Players.<you>:GetAttribute("Cos_KillFx")` = "KillFx_Star" within 1.5 s.
6. **Aura, WinFx and Trail:**
   - `AuraChip`, then `ItemCard_Aura_Void`: expect `CosFx_Aura` under the clone's root; click MainButton, then Cos_Aura = "Aura_Void".
   - `WinFxChip`, then `ItemCard_WinFx_Starfall`: expect `CosFx_Win_*` under the clone within 0.3 s; click MainButton, then Cos_WinFx = "WinFx_Starfall".
   - `DropTrailChip`, then `ItemCard_Trail_Starlight`: expect the clone's trail Texture set and a width of 2.0 while it laps.
7. **Probe C134Room** (WardrobeProbe), sent as clientEvidence. Expect `ok = true`.
8. **Close:**
   - Click `StageControls.CloseButton`.
   - Within 0.6 s expect CameraType Custom, no WardrobeClone, 0 `CosFx_*` under workspace.CurrentCamera, and `CosmeticFx.Debug().paused` false within 0.5 s.
9. **Town probes:** Client `C134Trail`, `C134Aura`, `C134Items` and `C134Caps` (FxProbe), each sent as clientEvidence. Each returns `ok = true`.
10. **Server `t134Match`.**
    - Expect the player's `Mode` attribute set.
    - Within 1 s expect 0 `CosFx_Aura` on any character and Item entries at tier "Quiet".
11. **Server `t134Kill`.**
    - Expect `CosFxService.Debug().sent.KillFx` +1.
    - The Client log shows one KillFx_Play with the index of KillFx_Star and a spot within 0.5 studs of the bot's floor.
    - Then Client `C134Kill`, sent as evidence.
12. **Server `t134Win`.**
    - Expect one WinFx_Play to the player with its own character.
    - Expect `CosmeticFx.Debug().winUntil` > now and the Item and Stream entries Off.
    - Then Client `C134Win`, sent as evidence.
13. **Back in the hub** (the match closes after Config.EndScreenTime): within 2 s, `CosFx_Aura` is back on your root. Then Client `C134Off`, sent as evidence.
14. **Server `check { id = "C134" }`.** Expect pass true, `FxMarks` = 12 and `controls=12/12 failed as expected`.
15. **Server `t134End`.** Expect `{ ok = true, restored = true }`.
16. **Reruns:** C133 (13/13), C152 (10/10), C153 (7/7), C50 and C51, and C130 (8/8), each by its own walkthrough's commands.
17. **Stop play.** In Edit: DevPlayLock nil; no `CosFx_*`, WardrobeClone or harness match left; AgentHelpers removed before any stage.

**Abort if:**
- ServerStorage.KitArt.Fx is missing, or a stand-in remains after the upload step;
- any C134 control did not fail;
- t134Begin returns ok false;
- an aura shows on any character while the local Mode is set;
- a KillFx_Play arrives while the local player is in the hub;
- any purchase prompt appears;
- RenderStepped stays 0 (display asleep: run the frame-free marks only and ask Aiden to wake it).

## Risk Areas
- **R1 HIGH, 8-player match texture** (finding #5). The uncompressed upper bound is 160.7 MB against 150; the compressed estimate is 146.3.
  - Mitigation, in order:
    1. Re-measure the match baseline: E1's 141.5 predates the hub's 118.5 → 107.2 drop.
    2. Keep Preload.Others false.
    3. In matches, do not clone item-effect Detail emitters (RateQuiet 0).
    4. Halve the 9 KillFx and WinFx books to 256 px (saves 6.75 MB uncompressed). This is a frozen-tier change, a re-upload and an Aiden ask.
- **R2 MEDIUM, particle Size scale unproven** (F0 #1). Lever: Theme.Fx.Cos.SizeScale; no re-freeze.
- **R3 MEDIUM, guards beyond the approved words.** They are: 6 auras, 6 streams, 2 full + 4 quiet items, 8 streams in a match, and streams paused at the win. They make the caps hold in 12-player modes and crowded hubs, and are shown at the F review. Each is a Theme row.
- **R4 MEDIUM, "Automatic" graphics never takes the low-end path** (RewardFx rule, shared with Mythic). Phones on Automatic run full rates within the caps. Measure on Aiden's phone run.
- **R5 MEDIUM, the Glow Forge look on bright grounds** (F0 trade-off). F capture 4. The lever is opacity or LightEmission in the generator, which is a frozen change.
- **R6 LOW, first-play pop-in** of another player's KillFx texture. Your own is preloaded.
- **R7 LOW, the KillFx shot box.** Thunderclap's bolt reaches about 10 studs and may clip at the top of the Fx shot (Boxes.Fx is 8 high). Lever: a taller box row.
- **R8 LOW, void kills** play at the last hit spot, the edge. With no recent hit there is no KillFx (the feed still shows the kill).
- **R9 LOW, Murder Mystery shows no KillFx,** by design.
- **R10 LOW, card art** comes from effect textures until Slice 12's atlas cells.
- **R11 LOW, publish on sight.** Every path is behind IS_STUDIO switches. The asks still say not to publish mid-session.
- **R12 LOW, Team Create drop.** Re-list studio_id and re-check hashes. The chunks are idempotent.

## Mobile Checklist
- [x] every action has a touch path (no new input; existing card taps, chips and Wear)
- [x] UI Scale-based, 44 px targets (no new GUI)
- [x] parts under budget (Workspace +0; run-time effects attach to existing parts or Terrain)

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "OK to upload the 37 effect textures in the Glow Forge look you picked (10 trails, 12 particle sheets and 1 light beam from the board, plus the approved Mythic 8 and Legendary 6), done by Claude in your Chrome as with the 38 wear images and checked pixel for pixel? The crisp look and 2 unused sheets are not uploaded. It costs nothing, and nothing goes live: the effects stay Studio-only until the Release 2 switch-on.", "since": "2026-11-15" }
- { "gate": "studio_ui", "ask": "About 90 minutes with no game open on the PC and the display awake, for the Slice 11 checks and pictures: the new trails, kill effects, auras, win effects and the Mythic and Legendary hat and cape effects, in the town, in a test match and in the dressing room, then the dressing-room, wear, feel and cutscene checks again and the structural playtest. Claude drives Studio; nothing for you to click.", "since": "2026-11-15" }
- { "gate": "studio_ui", "ask": "Save the VoxelWars place in Studio (File > Save to Roblox) once Slice 11 is reviewed and proven: Theme, MetaConfig, Net, Wear, WardrobeRules, KitArt, WardrobeStage, Wardrobe, the new CosFx, CosFxService, CosmeticFx, FxProbe and FxHarness, and the 34 effect templates in ServerStorage. All of it is Studio-only, and saving publishes nothing. The MCP cannot save.", "since": "2026-11-15" }
- { "gate": "studio_ui", "ask": "F review (one page of Studio captures): mark each effect good or Redo. Please also decide three Mythic calls still open since the Mythic board, built as proposed: (1) in matches a Mythic effect shows at its quiet tier on you and the nearest wearer and pauses during the win; (2) with a Mythic hat and a Mythic cape, the hat's effect plays; (3) the names Ember Spiral, Prism Rays, Meteor Shower and Starwell. And confirm my limits that keep effects within the particle caps in a crowd: at most 6 auras and 6 effect wearers shown in the town (nearest first), and the Void trail's stars pausing during a win.", "since": "2026-11-15" }
- { "gate": "live_publish", "ask": "Ask 53 grows: besides the class outfit, Release 2 also saves the kill effect, aura and win effect you wear (three more fields of the same kind). Claude still proposes the save format stays at version 3 with no upgrade step (older servers leave the fields alone; going back loses nothing). OK for all four, or version 4 with an upgrade step in the Release 2 switch-on change?", "since": "2026-11-15" }
- { "gate": "pricing", "ask": "For Slice 12's pool table: should any of the new effect sets (Void, Star, Storm) be a season or Robux set instead of chest and Shop items, is 21 new effect rows the right number, and should Snow Flurry wait for a winter season? (F0 board questions 4 and 5)", "since": "2026-11-15" }

No spending and no questionnaire change: no paid path, odds or pool changes in Slice 11. The KillFx bursts are playful or heroic, with no blood or gore, on kills the game already has. The Release 2 publish stays K3b's `live_publish` gate.

ARCHITECTURE COMPLETE