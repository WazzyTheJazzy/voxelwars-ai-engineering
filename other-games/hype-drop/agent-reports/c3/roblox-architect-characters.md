# HYPE DROP — Architecture Document
Cycle: 3 planning (written during cycle 2's review), HYPE DROP character variety: Meshy phases 7, 8 and 9 | Studio: not provided (paper only; place "music game", placeId 106505494394351, universe 10772403712; no Studio calls made) | Report path: T-Interactive/games/drop/reports/c3/roblox-architect-characters.md
Architecture: T-Interactive/games/drop/architecture.md (rev 2) amended by reports/06-roblox-architect-rev3-production-plan.md (rev 3), reports/09-roblox-architect-rev3.1-fit.md (rev 3.1) and reports/c2/roblox-architect-showtime.md (cycle 2), all read from disk; code = src-mirror/ (32 scripts, 1,014,242 bytes, equal to Studio at 385f12f) | Task: TYPE B (expansion), a three-phase plan for character variety (new Meshy models, more animations) on top of the built game; brief briefs/c3-characters.md
Task type: B | Genre: rhythm clicker / incremental (HYPE DROP; hook: tap on the beat to hype your crowd until the beat DROPS; every upgrade is stage gear that joins the show)
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: online (WebSearch 2026-10-26 for the new characters and their names; sources listed in the Originality Check), plus loop, metadata and place structure carried from cycle 2 (report 06; rev 2 online check 2026-10-21)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 900 (hard limit 3,000; actual before this cycle 340 static under Workspace.Map, 588 server in Showcase, 692 worst with Showtime's client-local parts; this plan adds at most 24 client-local parts, worst 716)

## How to read this
- **Format.** This is a TYPE B plan written as a delta, following the precedent of rev 3 (report 06). Precedence: a block here beats the cycle 2 Showtime spec, which beats rev 3.1, then rev 3, then rev 2.
- **What stays in force.** Everything not named here stays in force word for word: the loop, economy, the 7 remotes and their payloads, server-written attributes, player-data schema v1, monetization, lighting, UI layout and the base walkthrough proof.
- **Shape.** There are three phases, and each ships on its own once cycle 2 closes. Phase 7 fits inside the 127 credits left. Phases 8 and 9 each need a cap decision (WAITING ON AIDEN), and each still delivers something at 0 extra credits.
- **Studio timing.** Nothing here touches Studio until cycle 2's quality gate passes and Aiden saves the place. Items marked **Offline now** can start at once.
- **Owners.** This plan follows the brief's owners, with one honest correction: the Studio MCP has no mesh-import tool (report 05 B3). The Import 3D dialog therefore stays the Game Master's computer-use step, as in Phases 3-4. world-builder rigs and sockets everything after that dialog.

## At a glance
| Phase | What players get | Where they first see it | Meshy credits | Against the cap | At 0 extra credits |
|---|---|---|---|---|---|
| **7 THE PIT** | Two new crowd archetypes: a white puffer jacket with a pom-pom beanie, and a smaller fan in a star-hood onesie. Every fan gets its own look, size, move set and timing, plus idle fidgets, per-venue light props and new far-row strips. | The Garage pit at spawn (0:00) and the first drop (about 0:15) | 67 planned (61-99 by outcome); 28 reroll reserve | Inside the 127: 940-972 of 1,000 used, never over | n/a |
| **8 RIVAL CIRCUIT** | Two new rival DJs rotate with VOLT: DJ FROST (a big fluffy yeti) and DJ PLUME (a drum major). Each has its own entrance, groove, comic defeat, bow, victory dance, boss track and tap pattern. | The Boss Set after VOLT's (about 8 min into a fresh server) | 94 planned + 20 reserve = **114** | **+54** if Phase 7 lands on plan; **+86** in its worst case. FROST alone fits inside the cap on the plan path. | Two pixel-portrait rivals with their own boss tracks and patterns |
| **9 SHOW CREW** | An MC host on the LED wall raises the roof before every headline drop and welcomes songs. Two backup dancers join your deck at every drop once the Bass Stacks reach LV 5. | Host: the first headline build-up (about 1-2 min). Dancers: Bass Stacks LV 5 (about 10 min in the Garage). | 91 planned + 19 reserve = **110** | **+110** | Dancers ship as two classic fans in crew colours; no host |

- **Ledger.** 873 of 1,000 spent; 127 left.
- **Account.** The Meshy account holds 324 credits (read 2026-10-27 02:35Z).
- **Planned spend.** All three phases' planned calls total 252, which fits the account.
- **Worst case.** The account would run up to 27 short only if every reserve in every phase were spent. A top-up is not approved.

## Core Concept
Your crowd, your rivals and your stage crew become a cast of characters who grow with the show. The game is still a per-beat tap clicker. The variety goes where players look 95% of the time: the pit below the camera, the LED wall during boss sets and headline drops, and your own deck at your drops. "Every upgrade joins the show" now covers people too: venues bring a dress code, fan milestones bring new looks, and a gear tier brings dancers.

## Originality Check
Short re-run for an expansion (characters only; loop, metadata and place structure are unchanged from cycle 2).

| Similar game (2026) | Its loop and cast | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Funky Friday (Roblox, FNF-style) | 4-lane arrow battles. FNF's cast includes a girlfriend who sits on top of the speakers. | Unchanged: one button, per-beat co-op. The new rivals are scripted DJs on a shared wall, never a player opponent. | No FNF cast names, no "vs". Every name was searched. | Nobody stands or sits on speakers: the dancers stand on the deck beside the decks. |
| Music Festival Tycoon (Live Nation / Livewire, July 2026) | Festival-building tycoon with a real K-pop group (CORTIS) and brand mascots (Lollapalooza's lollipop) | Ours is tap on the beat; no building, no booking | No real artists, brands or mascots | An 8-booth stage row, not a festival plot |
| Afterbeat / Project Arrhythmia | Rhythm game whose boss "Lumi" wears headphones | — | Our host is not called Lumi | — |
| DJ Rivals (2011 mobile) | Beat local DJs, then "evil boss DJs" | Our rivals are friendly good sports who bow; no evil framing | Existing forbidden-word list (no "battle", "vs") | — |

| New character | Closest existing characters found | Why ours stays apart | Rule for its concept and name |
|---|---|---|---|
| Puffer fan | Generic streetwear; South Park's Kenny (orange parka, hood drawn) | White quilted puffer, beanie with a pom, hood down | No orange parka, no drawn hood, no logos |
| Star Hood fan | SpongeBob's Patrick (pink starfish); Mario's Power Star (a star with eyes) | A costume hood with soft gold points, worn by a fan whose face shows | The star never has a face; never pink |
| DJ FROST (yeti) | Mario's "Flurry" (a snow creature); Atlus's Jack Frost (snowman mascot); Monsters, Inc.'s yeti | A big biped yeti DJ with cyan earmuff headphones and a scarf | Not named "Flurry" (that name clashed). No snowman body, no jester hat, not white fur with a blue face. |
| DJ PLUME (drum major) | Sega's "Tempo" and its host "Major Minor"; Sgt. Pepper uniforms | A marching-band drum major with a tall plumed shako | Not named "Tempo" or "Major" (both clashed). No Sgt. Pepper satin colours, no military insignia, no weapon. |
| MC HOOPLA (host, working name) | Afterbeat's Lumi (name only) | Original look; Aiden picks between two directions | Not "Lumi". Gestures only, no voice lines. |
| Backup dancers | FNF's girlfriend on the speakers | They stand on the deck floor | Never on top of speakers |
| Every head and mask | Masked real DJs (Marshmello, deadmau5, Daft Punk, Alan Walker); Skibidi Toilet's Speakermen and TV Men (speaker and screen heads) | Faces stay visible; no object heads | No helmeted or masked DJ; no speaker, TV, camera or boombox head |

**Verdict: PASS.** No new character is a near-duplicate of a chart game's cast, a real person, a brand or another game's character. The names that clashed in the search (Flurry, Tempo/Major, Lumi) were replaced before this document. The Game Master re-runs a name search on any name Aiden picks before the Content row is written.

Sources:
- [Funky Friday (Roblox wiki)](https://roblox.fandom.com/wiki/Lyte_Interactive/Funky_Friday)
- [FNF character list (girlfriend on the speakers)](https://digistatement.com/friday-night-funkin-all-characters-names-list/)
- [Music Festival Tycoon (Live Nation)](https://news.livenationentertainment.com/news/live-nation-and-livewire-bring-music-festival-tycoon-to-roblox)
- [Music Festival Tycoon (Music Business Worldwide)](https://www.musicbusinessworldwide.com/live-nation-launches-roblox-game-that-lets-players-build-their-own-festivals-with-cortis-as-the-first-featured-artist/)
- [Lumi (Afterbeat wiki)](https://afterbeat.wiki.gg/wiki/Lumi)
- [Flurry (MarioWiki)](https://www.mariowiki.com/Flurry)
- [Tempo (Giant Bomb)](https://www.giantbomb.com/games/3030-39569/)
- [Normal Speakerman (Skibidi Toilet wiki)](https://skibidi-toilet.fandom.com/wiki/Normal_Speakerman)
- [DJ Rivals (TouchArcade)](https://toucharcade.com/2011/03/10/dj-rivals-now-available/)

## Content Label
Minimal. What we will not put in, per questionnaire item:
- **Violence:** no weapons or weapon looks. PLUME has no baton in the concept and no insignia. Glow sticks are held upright, never swung at anyone.
- **Fear:** FROST has no fangs, claws or roar; his face is round and smiling.
- **Defeats:** never a fall, hit or injury. FROST's defeat is a comic shiver and PLUME's is a plume-droop shrug; VOLT's short-circuit spin stays the bar.
- **Romance or suggestive content:** none. Dancers wear sporty streetwear, and their choreography is checked from the GIF (no hip thrusts or twerks).
- **Crude humour and mocking:** a rival's victory dance never points at or mocks the player.
- **Real brands and signature dances:** no text or logos on clothing, no drinks. Clips that copy a named signature dance (YMCA 596, Gangnam 74, floss-like moves) are excluded.
- **Free-form text or drawing:** none. No TextBox; names are config rows.
- **Media feed with rewards:** none.

PolicyService descriptors Aiden declares: none. There are no paid random items and no trading.

## Kit Composition
Base: none (unchanged; the petsim kit does not fit a rhythm clicker). Reused: nothing new. Hazards to avoid: unchanged from rev 2 (second ProcessReceipt, custom trade chat, client grants, PROFILE_KEY, unauthorized audio).

## Retention Design
- **First 60 s (bounce):**
  - At spawn, the Garage's 4 friends now show at least 3 different silhouettes (the layout guarantees it), each grooving its own way.
  - At the first drop (about 0:15), most jump, a few throw their hands up, then each dances differently. The first screen reads as a living crowd, not a copy-paste.
- **Visible progress every 30 s:**
  - Every new fan that gear levels and milestones add is a new person from the layout, with its own size and moves.
  - Venues add a dress code: glow sticks at the Club, bobbles at the Festival, a second stick at the Stadium, star bobbles at the Space Stage.
  - The host hypes every headline build-up (about every 70-110 s).
  - The dancers arrive at the Bass Stacks' LV 5 tier.
- **D1 return reason:**
  - "My crew" is the same people every visit: each fan's look is seeded from your UserId, with no save data.
  - The dancers you unlocked are on your deck.
  - The Boss Set rotates three rivals, so the next session brings a face you have not beaten today.
- **Weekly live-ops slot:** Saturday 16:00 UTC, unchanged. Phase 8 makes the "Weekend Headliner" guest rival a pipeline proven three times: a `Content.Rivals` row plus a boss `Tracks` row with availableFrom/Until. A guest costs one 57-credit block, or 0 as a pixel-portrait guest.

## Core Loop
Unchanged. Characters react at each step:
- **Taps:** combo steps raise hands from the armed and hey pools.
- **Your drop:** the crowd moves through pools; dancers perform on your deck from Phase 9.
- **Gear:** CrewJoin fires at speakers LV 5.
- **Headline drop:** the host raises the roof on the wall.
- **Boss Set:** three rivals rotate.
- **Venue:** a new dress code arrives.

Every server check is unchanged. The server proves the inputs (Drops, Gear_speakers, TrackRival, HeadlineDrops, BossClears); characters are client-local presentation.

## Service Architecture
The script tree is unchanged: 32 scripts, no new module, no new remote. New instances:
```
ReplicatedStorage.Assets.Crowd   + Puffer_A, StarHood_A (Phase 7; Puffer_B, StarHood_B only on the retexture path), Dancer_A (Phase 9)
ReplicatedStorage.Assets.Rigs    + Frost, Plume (Phase 8), Host (Phase 9)
ServerStorage.RBX_ANIMSAVES      + the Clip Editor's own entries for the new rigs (authoring only; cleared after publishing)
Workspace.Map.Booths.Booth<i>.ClientFx   (client-made, as today) + prop Parts and crew clones; test-hook attributes
Workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel.RivalView   reused for the new rivals and the host
```
Modules that change: Content, Balance, Assets, CrowdFx, AnimSync, StageFx, ShowFx, Showtime, Hud, DropClient and Main. Per-module detail is under Script Modifications.

---

## Phase 7 — THE PIT (inside the cap)

### 7.1 Goal and player-visible result
**Goal.** The crowd stops being one fan copied 144 times.

**In the Garage.** Your four friends are three kinds of people:
- one in a chunky white puffer and a pom-pom beanie;
- a smaller fan in a soft star-hood onesie;
- two classic fans.

Each grooves to its own move at its own point of the bar. Between drops one stretches, one looks around, one throws a quick "woo".

**At the drop.** Most jump, a few throw their hands up, then each dances its own way.

**As the pit grows.** Gear levels and fan milestones fill the pit with the same mix. The venues add a dress code:
- glow sticks at the Club;
- light-up bobbles at the Festival;
- a second stick at the Stadium;
- cyan star bobbles at the Space Stage.

The far rows in the wide shot show the new silhouettes too.

**First seen:** the Garage pit at spawn (0:00), then the first drop (about 0:15).

### 7.2 Make list
The booth camera sees fans from behind, so every silhouette is designed from the back.

| Item | Role and silhouette | Palette direction (exact colours are experience-designer's) | Tris cap / skeleton | Route (credits) |
|---|---|---|---|---|
| `crowd.Puffer_A` (near rig) | The "big" fan: wide round quilted torso, big pom-pom on a beanie | White/pearl quilted jacket (tint-ready), gold beanie, white pom, violet-graphite trousers, thin cyan piping | 2,050 (crowdNear: C512 N512 R256, metalness cleared at socketing). `meshy_rig` 1.3 m: the shared 24-bone names and order | Concept sheet (shared) + 7-M1 (15) + 7-R1 (5) |
| `crowd.StarHood_A` (near rig) | The "costume" fan: a soft five-point star hood around the head; played smaller (younger) | Lavender-white onesie (tint-ready), gold star tips, magenta piping; the star has no face | Same | 7-M2 (15) + 7-R2 (5) |
| Concept sheets | Both archetypes side by side, front A-pose, proportioned like FanRig_A | — | — | 7-C1, 7-C2 (6 each) |
| Colourways (2 per archetype) | Per-fan jacket tint | Muted Afterglow tints (`SoftCyan`, `SoftViolet`, `SoftMagenta`, new Palette keys, never full neon: G3) | — | **Free:** SurfaceAppearance AlphaMode TintMask plus a per-fan runtime `Color`, if probe P7-S0 passes. Fallback: 7-T1 / 7-T2 retexture (10 each). |
| Classic fans | FanRig_A-D and FanPose_A-D unchanged | — | 2,020 / 998 | 0 |
| Sizes and stance | Per-fan uniform scale (classic 0.92-1.06, puffer 0.96-1.04, star hood 0.86-0.98) and yaw ±8° | — | — | Free (code) |
| Props (per-venue dress code) | Neon Block Parts on bones: glow stick 0.18×1×0.18, bobble cube 0.3 | Palette swatches, steady (no flashing) | 12 tris each | Free (code) |
| 8 impostor cards | `_Sway` and `_Up` for each of the 4 new looks, at the same 98.46 px per stud and feet line as today's 8 | — | Decal | Free: Studio bake (world/p3-socket-5..7 method) + Pillow key + `upload_image` |
| `CrowdStrip1` / `CrowdStrip2` redrawn | The far rows mix the new silhouettes | — | Texture | Free (`tools/arenaimages.py` from the 16 cards) |

**Concept prompt P7-A (Offline now; G2 template plus negative list).** Inputs: `concepts/fan-front-1.jpg` (proportions and pose) and `style/style-ref.jpg`. Format 16:9.

> "Two friendly stylized cartoon concert fans side by side, all ages, soft rounded shapes, head about 1/5 of height, the same height and proportions as the reference fan, A-pose, full body, front view, neutral grey background, even flat lighting, no baked shadows. Left: a chunky quilted white puffer jacket with wide rounded shoulders, hip length, hood down, a knitted gold beanie with a big white pom-pom, dark cargo trousers, chunky sneakers. Right: a soft lavender-white onesie whose hood is a big soft five-point star with gold tips (no face on the star), the fan's face visible, sneakers. Crisp chrome style, satin materials, thin magenta and cyan piping. No text, no logos, no brand names."

Negative list: text, letters, logos, brands, weapons, guns, alcohol, bottles, cups, cigarettes, skulls, blood, scary faces, revealing clothing.

The image_to_3d texture prompt also describes each back: plain quilted jacket with a cyan piping stripe across the shoulders; star hood points seen from behind.

### 7.3 Animations
**Clip pick rules (every library call in Phases 7-9; the Game Master previews `https://cdn.meshy.ai/webapp-assets/feature-demo/animation/preview/biped/<id>.gif` before spending 3):**
1. **Kid-safe.** No fall, hit, fighting stance, taunt, rude or crotch-level gesture, hip thrust, or mocking point. No named signature dance.
   - Excluded: 596 YMCA, 74 Gangnam, floss-like moves, the Fighting, Dying and GettingHit groups, 88 Chest Pound Taunt, 51 Shouting Angrily, 299 Stand Clap and Sit Down, 384 and 397.
2. **Pelvis.** Feet within about 0.5 stud. Hips rotation ≤ about 25°; otherwise apply the legs fold (`world/c2-clip-11-legs-fold-variant.luau`) or reject.
   - No move may depend on travel or a spin: the root pose never applies (report 10 finding 32). Avoid jumps for characters without a code hop curve.
3. **Reads where it is seen.** Crowd from behind (cheers raise an arm above the shoulder at least once per loop). Rivals and host waist-up on the wall.
4. **Beat.** A regular pulse that AnimProbe can measure (b), and a clear hit frame for one-shots.

Phase 7 clips (all on the shared skeleton). L = clip length in seconds, b = beats per loop.

| Key | Source | Move | L | b | Loop | Priority | Plays | Reduced Motion row |
|---|---|---|---|---|---|---|---|---|
| Crowd_Groove2 | Library on FanRig_A (7-A1) | A relaxed bounce on the beat, shoulder rolls and a head bob; less energy than Crowd_Dance | measured | AnimProbe | yes | Movement | `rest` pool | Crowd_Groove, damped |
| Crowd_Cheer2 | Library (7-A2) | One arm pumps overhead on each beat, the other waves wide | measured | AnimProbe | yes | Action | `armed` and `dropping` pools | Crowd_Cheer, damped |
| Crowd_Stretch | Library (7-A3) | Standing; both arms rise overhead in a stretch, shoulders roll, back to rest in 2-3 s | measured | AnimProbe (≈ 4) | no | Action2 | `fidget` pool | Itself, damped (never cued under RM) |
| Crowd_GrooveM | Code (0 credits): mirror of Crowd_Groove | The groove reflected left-right | 6.17 | 13 | yes | Movement | `rest` pool | Crowd_Groove, damped |
| Crowd_FistPumpL | Code: mirror of Crowd_FistPump | Left-fist pump | 1.53 | 3 | yes | Action | `armed`, `hey` pools | Crowd_Groove, damped |
| Crowd_LookAround | Code: keys only Neck, Head and Spine2 | Looks over the left shoulder, then the right, back to the stage; the body keeps its loop underneath | 1.5 | 3 | no | Action2 | `fidget` pool | Itself (never cued under RM) |
| Crowd_ReachUp | Code: pose blend from rest to Crowd_Cheer's peak keyframe 19 (the `_Up` card pose); arms and Spine2 only | A quick "woo": both arms up for a beat, back down | 1.0 | 2 (hit 0.25) | no | Action2 | `fidget` pool | Itself (never cued under RM) |
| Puffer_Shimmy | Library on Puffer_A's own rig (7-S1); bought only if Puffer passes the fit test | Elbows-out shoulder shimmy, feet planted, comic but not mocking | measured | AnimProbe | yes | Movement | Puffer `rest` extra | Crowd_Groove, damped |
| StarHood_Bounce | Library on StarHood_A's own rig (7-S2); bought only if Star Hood passes | Small bounces of the arms waving overhead (arm-driven, no hop) | measured | AnimProbe | yes | Action | Star Hood `dropping` extra | Crowd_Cheer, damped |
| Puffer_ / StarHood_ Groove, Cheer, Dance | Library on the archetype's own rig (7-X1..X6); bought **only for an archetype that fails the fit test**, instead of its signature clip | The same moves as Crowd_Groove (65), Crowd_Cheer (298) and Crowd_Dance (78), re-animated to fit the body | as source | AnimProbe | yes | Movement / Action / Movement | through `clipMap` | Own groove, damped |

Candidate library ids (the GIF decides; if none passes, the described move is the brief):

| Key | Candidates | The move in words |
|---|---|---|
| Crowd_Groove2 | 64 All Night Dance; 66 Boom Dance; 79 OMG Groove | Rest-level bounce, shoulders and head on the beat, feet near place |
| Crowd_Cheer2 | 306 Cheer with One Hand Up; 49 Motivational Cheer; 301 Cheer with Both Hands 1 | A hand pumps above the head each beat, readable from behind |
| Crowd_Stretch | Idle group: 0, 11, 12, 243–254 (names not in our records) | Standing overhead stretch with a shoulder roll |
| Puffer_Shimmy | 22 Funny Dancing 1; 63 Arm Circle Shuffle; 79 OMG Groove | Elbows-out shimmy |
| StarHood_Bounce | 59 Victory Cheer; 49 Motivational Cheer; 303 Cheer with Both Hands | Arms waving overhead on the beat |
| Fail-path own clips | 65 Bass Beats, 298 Cheer with Both Hands Up, 78 Rhythmic Dance | Identical to the shared clips, so the style stays one |

**Code clips (0 credits; world-builder writes them, since it owns clip data).**
- **Mirror.** Each bone's rest-relative world rotation is reflected through the rig's sagittal plane and assigned to its Left/Right partner, expressed in the partner's own rest frame. Centre bones (Hips, Spine*, Neck, Head) take their own reflection.
- **Pose blend.** Keyframes between rest and an existing clip pose, Cubic InOut.
- **Location.** All four are written into the Clip Editor's own FanRig_A entry, "Scene" (finding 38).
- **Proof.** FK against the source within 0.05 stud on every keyframe, plus chunk 6's limb checks.

**Publishing count.** 9 clips if both archetypes pass the fit test, 13 if both fail, at about 5 min each in the Clip Editor: 45-65 min of Game Master computer use.

### 7.4 Game integration
**Content (new types and rows).**
```lua
export type CrowdLook = { rig: string, pose: string, card: string, tint: string } -- pose "" = its card at mid tier; tint "" = none, else a Palette key
export type CrowdArchetype = {
  id: string,
  looks: { CrowdLook },                 -- classic: by the card's Variant (A..D); others: by the fan's seed
  scaleMin: number, scaleMax: number,
  clipMap: { [string]: string },        -- shared Anims key -> own key; "" = this archetype skips it; missing = shared
  poolExtras: { [string]: { string } }, -- pool id -> keys only this archetype adds
  props: boolean,                       -- may wear Content.CrowdProps
}
export type CrowdPool = { id: string, keys: { string } }
export type CrowdProp = { id: string, venueMin: number, bone: string, size: { number }, offset: { number }, colors: { string }, share: number }

CrowdArchetypes = {
  { id = "classic", looks = {
      { rig = "FanRig_A", pose = "FanPose_A", card = "ImpostorA", tint = "" }, { rig = "FanRig_B", pose = "FanPose_B", card = "ImpostorB", tint = "" },
      { rig = "FanRig_C", pose = "FanPose_C", card = "ImpostorC", tint = "" }, { rig = "FanRig_D", pose = "FanPose_D", card = "ImpostorD", tint = "" } },
    scaleMin = 0.92, scaleMax = 1.06, clipMap = {}, poolExtras = {}, props = true },
  { id = "puffer", looks = {
      { rig = "Puffer_A", pose = "", card = "PufferA", tint = "SoftCyan" }, { rig = "Puffer_A", pose = "", card = "PufferB", tint = "SoftViolet" } },
    scaleMin = 0.96, scaleMax = 1.04, clipMap = {}, poolExtras = { rest = { "Puffer_Shimmy" } }, props = false },
  { id = "starhood", looks = {
      { rig = "StarHood_A", pose = "", card = "StarHoodA", tint = "SoftMagenta" }, { rig = "StarHood_A", pose = "", card = "StarHoodB", tint = "SoftCyan" } },
    scaleMin = 0.86, scaleMax = 0.98, clipMap = {}, poolExtras = { dropping = { "StarHood_Bounce" } }, props = false },
}
-- FanIndex 1..18; any 4 in a row (cyclic) hold at least one puffer and one starhood (C 8, P 5, S 5)
CrowdLayout = { "classic", "puffer", "starhood", "classic", "puffer", "classic", "starhood", "classic", "puffer",
  "starhood", "classic", "puffer", "classic", "starhood", "classic", "puffer", "starhood", "classic" }
CrowdPools = {
  { id = "rest", keys = { "Crowd_Groove", "Crowd_GrooveM", "Crowd_Groove2" } },
  { id = "armed", keys = { "Crowd_Cheer", "Crowd_Cheer2", "Crowd_FistPump", "Crowd_FistPumpL" } },
  { id = "dropping", keys = { "Crowd_Dance", "Crowd_HandWave", "Crowd_Cheer2" } },
  { id = "hey", keys = { "Crowd_FistPump", "Crowd_FistPumpL" } },
  { id = "fidget", keys = { "Crowd_Stretch", "Crowd_LookAround", "Crowd_ReachUp" } },
}
-- bone-local offsets are first guesses; world-builder measures them on FanRig_A's bones
CrowdProps = {
  { id = "glowstick", venueMin = 2, bone = "RightHand", size = { 0.18, 1, 0.18 }, offset = { 0, 0.5, 0 }, colors = { "LaserCyan", "AuraMagenta", "PerfectGold" }, share = 0.3 },
  { id = "bobble", venueMin = 3, bone = "Head", size = { 0.3, 0.3, 0.3 }, offset = { 0, 0.95, 0 }, colors = { "PerfectGold", "AuraMagenta" }, share = 0.2 },
  { id = "glowstickLeft", venueMin = 4, bone = "LeftHand", size = { 0.18, 1, 0.18 }, offset = { 0, 0.5, 0 }, colors = { "LaserCyan", "ChromeWhite" }, share = 0.2 },
  { id = "starbobble", venueMin = 5, bone = "Head", size = { 0.35, 0.35, 0.35 }, offset = { 0, 1, 0 }, colors = { "LaserCyan" }, share = 0.25 },
}
-- Palette: + SoftCyan, SoftViolet, SoftMagenta (desaturated; jacket luma >= 0.30)
-- Anims: + the 7 shared rows of 7.3, + Puffer_Shimmy / StarHood_Bounce (pass path) or the 6 own rows (fail path)
```
- **Retexture path.** If TintMask fails, the second look of each archetype becomes `{ rig = "Puffer_B" / "StarHood_B", tint = "" }`.
- **Fail path.** An archetype that fails the fit test gets a `clipMap` that sends every shared key to its own groove, cheer or dance, and the fidget keys to "".

**Balance (new rows; table under Config).** In the `Crowd` table:
- CalmShare, CalmWeight, JumpSkipShare, YawJitterDegrees;
- FidgetMinBars, FidgetMaxBars, FidgetMaxPerBooth;
- ArchetypeRankBonusStuds;
- PropsMaxLow, PropsMaxMid, PropsMaxHigh;
- PoolRepickOnTrack, LayoutRotatePerOwner, UseTints;
- new `HipBobStuds` keys.

**Assets.**
- `Animations` gains the 7 shared keys plus 2 or 6 archetype keys, all "" until verified (C3 literals).
- `Images` gains `PufferA_Sway`, `PufferA_Up`, `PufferB_Sway`, `PufferB_Up`, `StarHoodA_Sway`, `StarHoodA_Up`, `StarHoodB_Sway`, `StarHoodB_Up`.
- `CrowdVariants` and the rig/pose prefixes are retired in the same edit: `Content.CrowdArchetypes` becomes the one source of crowd looks.

**Modules and how they change.**

| Module | Change | What it does for composition, lockstep and Showtime |
|---|---|---|
| CrowdFx | See the breakdown below this table | **Composition:** layout + FansVisible + venue props. **Mood:** pools. **Lockstep:** broken by key, phase, weight and fidgets. **Showtime:** moods (Clap, Wave, Phones, Hey, Celebrate) still override pools, resolved through `clipMap`; milestone run-ins bring whichever archetypes the layout puts in the new slots. |
| AnimSync | `playLoop(binding, key, phaseBeats?, weightScale?)`: the final weight is the RM weight × weightScale (0..1). The speed and phase logic is unchanged. Half-time per fan was rejected: the 13-beat groove would play at 0.47×, under `Anim.MinSpeed`. | Calm fans |
| Main | `DevHooks` op `CrowdMix`; crowd asserts (below) | — |
| Content / Balance / Assets | Rows above | — |

CrowdFx changes:
- **Slot identity.**
  - Each slot gets an archetype: `CrowdLayout[(FanIndex − 1 + offset) % 18 + 1]`. The offset is seeded from the booth's `OwnerUserId` (booth index when it is 0), while `Crowd.LayoutRotatePerOwner` is on.
  - Each slot gets a look: classic fans use the card's `Variant`; the new archetypes are seeded.
  - Seeds are a deterministic `Random` per (owner, FanIndex, salt), so every client agrees.
- **On take** (rigs and poses are pooled by look):
  - `Model:ScaleTo(template:GetScale() × the fan's scale)`, with `bodyOffset` re-read after scaling;
  - yaw ±`Crowd.YawJitterDegrees`;
  - `Body.SurfaceAppearance.Color` = the tint, when `Crowd.UseTints` is on;
  - the pelvis bob is multiplied by the fan's scale.
- **Moods to clips.**
  - The mood picks a pool: `rest`, `armed`, `dropping` or `hey`.
  - A fan's key is that pool's keys plus its archetype's `poolExtras`, indexed by (fan seed + TrackIndex while `PoolRepickOnTrack`), then passed through `clipMap`.
  - The phase is the fan's place in a per-booth shuffle of 0..15, so no two fans of a booth share both key and phase.
  - `Crowd.CalmShare` of fans play their loops at `Crowd.CalmWeight`.
- **The downbeat.** Crowd_Jump, except `Crowd.JumpSkipShare` of fans, who play Crowd_Cheer.
- **Fidgets.**
  - Each fan's next fidget bar is seeded in `FidgetMinBars..FidgetMaxBars`, then cued on the bar line with `AnimSync.cue`.
  - At most `FidgetMaxPerBooth` per booth at a time.
  - Only in the rest mood: never under Reduced Motion, a show mood, the roll call, the zone, a boss win or a drop cue.
- **Tiers.**
  - Near rank = distance − `ArchetypeRankBonusStuds` for non-classic fans.
  - An archetype fan without a near rig shows its own card; archetypes have no mid tier.
- **Props.**
  - Rows qualify by the booth's `Venue` (`venueMin`); at most one per bone per fan, the higher `venueMin` winning.
  - They go to the first ceil(share × visible classic near fans) in seed order, so at least one is shown when any classic near fan is visible, capped by `Crowd.PropsMax<Q>`.
  - They are pooled Neon Block Parts in ClientFx (Anchored; collide, query and touch off; CastShadow false), moved each frame to `bone.TransformedWorldCFrame × offset` in the existing `BulkMoveTo` arrays, and hidden off the near tier.
- **Hooks.** Test-hook attributes on `Booth<i>.ClientFx` (below).
- **Studio only.** `DevCrowd`.

**DevHooks (Studio only).**
- `CrowdMix(name, archetypeId | "auto")` sets player attribute `DevCrowd = "<id>|<n>"`. In Studio, CrowdFx then forces every slot of that player's booth to the archetype's first look; "auto" clears it.
- It returns "ok <id>", "no archetype" or "bad arguments".
- Existing ops used for testing: `Venue`, `Fans`, `Gear`, `Showcase`, `Window`, `Showtime`.

**Test-hook attributes** (CrowdFx writes them on `Workspace.Map.Booths.Booth<i>.ClientFx` on bar lines; client-local):

| Attribute | Value |
|---|---|
| `CrowdLooks` | "classic:2,puffer:1,starhood:1" for the booth's visible fans |
| `CrowdNearLooks` | The same, for near-tier fans |
| `CrowdLockstepMax` | Largest share (0..1) of the booth's near rigs on one (key, phase, weight) in the rest pool |
| `CrowdDistinctKeys` | Number of distinct playing keys among the booth's near rigs |
| `CrowdFidgets` | Count of fidgets cued since join |
| `CrowdProps` | Number of props shown |

**Main asserts.**
- Errors:
  - every `CrowdLayout` entry is an archetype id, and `#CrowdLayout ≥ Stage.FansMax`;
  - every pool key and `clipMap` value is a `Content.Anims` key or "";
  - every `tint` is "" or a Palette key;
  - every `CrowdProps` row is well-formed (size and offset 3 numbers, Palette colours, share 0..1).
- Warnings (the look falls back to classic):
  - a look's rig template is missing, or lacks Root, Body, AnimationController > Animator, or 23 Bones named like FanRig_A's;
  - a card id is "".

**Performance (rev 3 B budgets, Test 7).**

| Budget | Limit | Before | Phase 7 adds | After |
|---|---|---|---|---|
| Workspace.Map BaseParts, server + client-local, Showcase | 900 | 692 | Props ≤ 24 (High), ≤ 6 (Low) | 716 |
| Booth-view triangles, High, Showcase | 250,000 | 243,880 (+9,000 for 2.4 s of Showtime close-ups) | Props 24 × 12 = 288. Archetype rigs replace classic rigs under the same 2,050 cap. | 244,168 |
| WideShot triangles, High | 380,000 | ≈ 362,500 | 0 (every fan is a card in WideShot) | ≈ 362,500 |
| GraphicsTexture, Low, Showcase | 160 MB | 76 MB (measured, report 12) | 2 bodies × ≈ 3.1 MB + 8 cards × ≈ 0.7 MB ≈ 12 MB | ≈ 88 MB |
| GraphicsMeshParts | 60 MB | ≈ 4.3 MB (pilot) | ≈ 0.6 MB | ≈ 5 MB |
| Near rigs, Low / Mid / High | 6 / 12 / 24 | same | Same caps, shared with the archetypes | same |
| Animators with playing tracks, Low | NearRigsLow + 2 = 8 | ≤ 8 | 0 | ≤ 8 |
| Playing tracks per near rig | — | ≤ 2 (+1 during a 0.15 s cross-fade) | A fidget is the one-shot | ≤ 3 |
| Enabled lights, Low | 10 | 5 | 0 (props are Neon Parts, not Lights) | 5 |

### 7.5 Credits
All calls are run by the Game Master and logged to `art/meshy/credits.md` and `meshes.json`. Every download happens in the same session (results expire).

| Call | Tool and settings | Makes | Credits |
|---|---|---|---|
| 7-C1, 7-C2 | `meshy_image_to_image`, nano-banana-2, 16:9, refs fan-front-1 + style-ref, prompt P7-A | 2 concept sheets (both archetypes each) | 12 |
| 7-M1, 7-M2 | `meshy_image_to_3d`, meshy-t2.5, smart-topology, target 1,940, PBR 2K, remove_lighting, glb, moderation; from the chosen crops (Pillow, padded to 3:4) | Puffer_A, StarHood_A meshes | 30 |
| 7-R1, 7-R2 | `meshy_rig`, height 1.3 m | 2 rigs (24 bones) | 10 |
| 7-A1..A3 | `meshy_animate`, one action each, change_fps 30, on FanRig_A's rig 01a164a8-398f-7168-92ec-c305d73b6228 | Crowd_Groove2, Crowd_Cheer2, Crowd_Stretch | 9 |
| **Base** | | | **61** |
| 7-S1, 7-S2 | `meshy_animate` on the archetype's own rig (7-R1 / 7-R2): only for an archetype that **passes** the fit test | Puffer_Shimmy, StarHood_Bounce | 3 each |
| 7-X1..X6 | `meshy_animate` on the archetype's own rig, actions 65, 298, 78: only for an archetype that **fails**, instead of its 7-S call | Own groove, cheer, dance | 9 each |
| 7-T1, 7-T2 | `meshy_retexture`, meshy-7, enable_original_uv, colour only, image_style_url style-ref: only if probe P7-S0 fails | Puffer_B, StarHood_B | 10 each |
| **Outcomes** | Both pass: **67** (plan). One fails: 73. Both fail: 79. Plus TintMask fails: +20, so **99** worst. | | |
| **Reserve** | Rerolls: a concept 6 + a mesh 15 + a rig 5 = 26 fits | | **28** (22% of 127) |

**Running total against the 127 left:**
- Plan: 873 + 67 = 940 (60 left).
- Worst: 972 (28 left).
- With every reroll: exactly 1,000. Phase 7 never passes the cap.

### 7.6 Acceptance tests
1. **glbcheck PASS** for Puffer_A and StarHood_A, class crowdNear:
   - ≤ 2,050 tris, 24 bones, ≤ 4 influences, no "root" bone;
   - C512 N512 R256;
   - character luma band [0.22, 0.75];
   - Star Hood hands-up height ≤ 5.2 studs at game scale (the card window).
2. **Fit test** (world-builder, Edit, real Animator, chunk 6 method), for each of the 8 existing plus 3 new shared clips on each archetype. A clip that fails is remapped through `clipMap` or re-animated (7-X).
   - 0 limb-side flips;
   - toes forward cos ≥ −0.1;
   - head cos ≥ 0;
   - leg side within ±0.15 of the rig's rest value (VOLT failed with +0.18 against 0.70);
   - hand tips never inside the torso hull for more than 0.2 s (new measure for the puffer);
   - a booth-angle capture looks right.
3. **Every new clip:**
   - fetch-back equal to its local clip, pose by pose;
   - play check after publishing (`world/p3-play-check-published.luau`, on the rig it plays on): 0 flips;
   - typed PreloadAsync Success;
   - recorded in `content/assets.json` verified;
   - AnimProbe b and hit in its Content row.
4. **Cards:** 8 images at 256 × 512 RGBA with the shared scale and feet line; PreloadAsync Success. Strips: 2 images; 32 field-row textures repointed with no part change.
5. **P7-S0 TintMask probe** (world-builder, Edit, a temporary FanRig_A clone):
   - AlphaMode TintMask with a Pillow-keyed test map and a client-set `Color` tints only the masked region;
   - if it does, `Crowd.UseTints = true`; if not, run 7-T1 / 7-T2.
6. **In play** (walkthrough P7-1..P7-5): a mixed crowd, no lockstep, fidgets, distinct drop moves, props.
7. **Test 7 additions:** at Showcase Low,
   - near rigs ≤ 6, playing Animators ≤ 8, ≤ 3 playing tracks per rig;
   - props ≤ `Crowd.PropsMaxLow`;
   - GraphicsTexture ≤ 160 MB (expect ≈ 88);
   - Map BaseParts (server + client) ≤ 900 (expect ≤ 716);
   - `AssetAudit` "ok", `LightFloor` "ok".
8. **Captures at 844×390** from Booth4 in the Garage and the Club: the 3 silhouettes are distinguishable from behind by eye, and the DJ torso box stays clear.
9. **Reduced Motion:** no fidgets; loops damped.
10. **Kid-safety read** of every mesh and clip against the Content Label list.

### 7.7 Walkthrough additions
Steps P7-1 to P7-5 in the PLAY-TEST WALKTHROUGH. Proof attributes: `CrowdLooks`, `CrowdLockstepMax`, `CrowdDistinctKeys`, `CrowdFidgets`, `CrowdProps` on `Booth4.ClientFx`.

### 7.8 Build order and owners
**Offline now** (no Studio):
1. **Game Master:**
   - free GIF previews of every 7.3 candidate; write the picks into the brief;
   - confirm Meshy's terms for preset animation clips (still open in state.json #7) before the first animate call;
   - after Aiden approves Phase 7: 7-C1/C2, pick per G5 (Aiden may veto on the board), Pillow crops, 7-M1/M2, `glbshrink` + `glbcheck`, 7-R1/R2, `glbcheck` (bones, influences, no "root"), 7-A1..A3. Every download in the same session.
2. **luau-scripter:** draft in scratch the Content, Balance and Assets rows (ids "") and the CrowdFx, AnimSync and Main changes, against cycle 2's final mirror. Nothing is written to Studio; rebase if cycle 2's last review round changes CrowdFx.
3. **world-builder:** parameterise the chunk files (files only):
   - socket a new crowd rig;
   - fix-clip chunk 5 using the **target rig's own** rest frames;
   - a new mirror and pose-blend chunk;
   - the fit-test chunk (chunk 6 plus the hand-in-torso measure);
   - the card bake and `tools/arenaimages.py` for the strips.
4. **experience-designer:** the three Soft* tints; a contact-sheet board (concept sheets plus glbcheck renders) for Aiden's optional veto.

**After cycle 2's gate passes and Aiden saves:**

5. **Game Master:** Import 3D through computer use: the 2 rigs (Rig Type Custom, rest clip unticked) and the 3 FanRig clips.
6. **world-builder:**
   - socket `Assets.Crowd.Puffer_A` and `StarHood_A`: Root + Body + AnimationController > Animator, 4.5 studs, feet y 0, faces −Z, MetalnessMap cleared, A2 flags;
   - fix and trim the 3 clips into FanRig_A's editor entry;
   - run P7-S0;
   - run the fit test (11 clips × 2 rigs) and report pass or fail per clip.
7. **Game Master:**
   - per archetype, 7-S (pass) or 7-X (fail); 7-T if P7-S0 failed;
   - import those clips; world-builder fixes them into the archetype's own editor entry.
8. **world-builder:**
   - the 4 code clips;
   - AnimProbe for every new clip (b, hit, `HipBobStuds`);
   - the tint-ready maps (AlphaMode set at socketing: map properties are plugin security);
   - bake the 8 cards; redraw the strips.
9. **Game Master:**
   - publish 9-13 clips in the Clip Editor (about 5 min each), with fetch-back, play check and typed PreloadAsync;
   - `upload_image` the cards and strips;
   - `content/assets.json` verified; `meshes.json` rows.
10. **world-builder:** repoint the 32 `CrowdField` row textures to the new strip ids.
11. **luau-scripter:** apply the code with the verified ids.
12. **Tests:** luau-reviewer, then fixes, then mirror + `mirror-gate`, then roblox-playtester (Test 7 additions), then computer-player (P7 steps).
13. **Game Master:** the place-save ask.

---

## Phase 8 — RIVAL CIRCUIT (over the cap: a decision for Aiden)

### 8.1 Goal and player-visible result
**Goal.** The Boss Set stops being always VOLT. Boss slots rotate VOLT, DJ FROST, DJ PLUME; `SetService` already rotates the available boss rows.

**Each new rival has:**
- its own boss track and tap pattern;
- its own entrance on the LED wall: a plain reveal (a frost-over for FROST, a gold fanfare for PLUME) instead of VOLT's glitch and visor eyes;
- a groove through the track;
- a comic defeat when you win (FROST's big shiver; PLUME's plume-droop shrug), then a good-sport bow;
- a victory dance when you lose.

**First seen:** the Boss Set after VOLT's, about 8 minutes into a fresh server. A late joiner may meet any of the three first.

### 8.2 Make list
| Item | Role and silhouette (read waist-up on the wall) | Palette direction | Tris cap / skeleton | Route (credits) |
|---|---|---|---|---|
| `rigs.Frost` | Rival DJ: a big round fluffy yeti. Round head, cyan earmuff headphones, short scarf, mitten hands, wide smile with no teeth showing. | Lavender-white and ice-cyan fur, cyan earmuffs, ultraviolet scarf, magenta grin | 6,000 (character: C1024 N1024 R512 M512). `meshy_rig` 1.7 m with the shared bone names. Clips are animated on its own rig: no fit risk. | 8-F1/F2 (12) + 8-F3 (15) + 8-F4 (5) + 8-F5..F9 (15) = 47 |
| `rigs.Plume` | Rival DJ: a marching-band drum major. A tall shako topped by a big soft plume, braided jacket, white gloves, DJ headphones round the neck, warm smile. | Ultraviolet jacket, gold braid and shako band, magenta plume, chrome buttons, deep skin tone | Same | 8-P1..P9: 47 |
| Pixel portraits | The mandatory 12 × 12 fallbacks (drafts in 8.4) | Palette letters | — | Free |
| Boss tracks | 2 licensed instrumental tracks, no vocals: FROST about 128-138 BPM, PLUME about 138-150 | — | — | Free (licensed library; verified with the CoreGui probe; measured) |

**Concept prompts (Offline now; style-ref input; 3:4, full body, A-pose, front view).** These are full-body concepts, so Aiden picks the look directly and there is no separate face step: this saves 6 credits per rival over VOLT's route. Each prompt starts with the G2 base "Friendly stylized cartoon DJ, all ages", then:
- **FROST:** "a big round fluffy yeti with soft lavender-white and ice-cyan fur, a wide happy smile with no teeth showing, round dark eyes, chunky cyan earmuff headphones, a short ultraviolet scarf, rounded mitten hands", then the G2 tail and negative list.
- **PLUME:** "a marching-band drum major with a tall gold-banded shako hat topped by a big soft magenta plume, an ultraviolet band jacket with gold braid and chrome buttons, white gloves, big chrome DJ headphones around the neck, empty hands, a warm smile", then the G2 tail and negative list, plus "no military insignia, no weapons".

### 8.3 Animations (all on each rival's own rig)
| Key | RivalClips slot | Move | L | Loop | Priority | Reduced Motion row | Candidates |
|---|---|---|---|---|---|---|---|
| Frost_Groove | loop | A heavy happy side-to-side sway, arms swinging loose | measured | yes | Movement | Itself, damped | 415 Happy Sway Standing; 65 Bass Beats; 64 All Night Dance |
| Frost_Intro | intro | Blows into cupped paws, then a friendly point at the crowd | 2-4 s | no | Action | Itself | 72 Dont You Dare; 28 Big Wave Hello; 306 Cheer with One Hand Up |
| Frost_Defeat | win | A big comic shiver: arms hug the body, knees wobble, upright, no fall | 2-4 s | no | Action | Itself | Acting group "shivering cold" (pick by GIF); fallback 316 Headache Relief |
| Frost_Party | lose | A bouncy celebration with both arms up, never pointing at the player | measured | yes | Action | Frost_Groove, damped | 22 Funny Dancing 1; 59 Victory Cheer; 79 OMG Groove |
| Frost_Bow | bow | A small wave, then a bow | 3-6 s | no | Action | Itself | 41 Formal Bow; 28 Big Wave Hello |
| Plume_Groove | loop | Marching in place: knees up on the beat, crisp arm swings | measured | yes | Movement | Itself, damped | Acting group "march in place" (pick by GIF); 66 Boom Dance; 63 Arm Circle Shuffle |
| Plume_Intro | intro | A two-handed conducting flourish, then a point at the crowd | 2-4 s | no | Action | Itself | Describe and pick by GIF; 72 Dont You Dare; 306 Cheer with One Hand Up |
| Plume_Defeat | win | A slow "aww" shrug: shoulders drop, head shakes, upright | 2-4 s | no | Action | Itself | "Disappointed shrug" (pick by GIF); fallback 316 Headache Relief |
| Plume_Party | lose | A proud strut in place with fist pumps | measured | yes | Action | Plume_Groove, damped | 412 Victory; 403 Victory Fist Pump; 59 Victory Cheer |
| Plume_Bow | bow | A deep formal bow, hand to chest | 5-8 s | no | Action | Itself | 41 Formal Bow |

- **Legs fold.** Any pick whose source Hips pitch exceeds 25° (bows, lean-in challenges) gets the legs fold (chunk 11) and is judged side by side with the plain fix.
- **Turns.** The rivals' defeats need no code turn: `winTurns` is 0 for both.
- **Publishing:** 10 clips, about 50 min.

### 8.4 Game integration
**Content.**
```lua
export type Rival = { ... existing fields ...,
  entrance: string,   -- "glitch" (glitch bars and visor eyes, VOLT) | "reveal" (a plain fade-in on the wall)
  winTurns: number,   -- code-driven full turns in clips.win (VOLT 1, since the root never turns; others 0)
  viewWaist: number,  -- 0 = Balance.Boss.ViewWaistFraction, else this rival's waist fraction for the RivalView camera
  sfx: { eyes: string, intro: string, win: string } } -- Balance.Audio.Sfx keys, "" = none
-- VOLT's row gains: entrance = "glitch", winTurns = 1, viewWaist = 0, sfx = { eyes = "VoltEyes", intro = "VoltChallenge", win = "VoltShortCircuit" }
Rivals[2] = { id = "frost", displayName = "DJ FROST", tugHex = "#8A5CFF", rigKey = "Frost", entrance = "reveal", winTurns = 0, viewWaist = 0,
  sfx = { eyes = "", intro = "FrostIntro", win = "FrostDefeat" },
  clips = { intro = "Frost_Intro", loop = "Frost_Groove", win = "Frost_Defeat", lose = "Frost_Party", bow = "Frost_Bow" },
  letters = { F = "ChromeShade", W = "ChromeWhite", C = "LaserCyan", K = "NightInk", M = "AuraMagenta", U = "Ultraviolet", ["."] = "" },
  pixels = { "...FFFFFF...", "..FFFFFFFF..", ".CFFFFFFFFC.", "CCFFKFFKFFCC", "CCFFKFFKFFCC", ".CFFFFFFFFC.",
             "..FFMMMMFF..", "...FFMMFF...", "...FFFFFF...", "..UUUUUUUU..", ".UUUUUUUUUU.", "FFFFFFFFFFFF" } }
Rivals[3] = { id = "plume", displayName = "DJ PLUME", tugHex = "#FFD34D", rigKey = "Plume", entrance = "reveal", winTurns = 0, viewWaist = 0,
  sfx = { eyes = "", intro = "PlumeIntro", win = "PlumeDefeat" },
  clips = { intro = "Plume_Intro", loop = "Plume_Groove", win = "Plume_Defeat", lose = "Plume_Party", bow = "Plume_Bow" },
  letters = { M = "AuraMagenta", U = "Ultraviolet", G = "PerfectGold", S = "SkinDeep", K = "NightInk", W = "ChromeWhite", ["."] = "" },
  pixels = { "....MMM.....", "...MMMMM....", "....MMM.....", "...UUUUUU...", "...UGGGGU...", "...UUUUUU...",
             "...SSSSSS...", "...SKSSKS...", "...SSSSSS...", "....SMMS....", ".GGUUUUUUGG.", "GUUUWUUWUUUG" } }
-- Tracks: soundId 0 until a licensed id is verified; bpm, audioOffset and musicDrops follow the measured music
Tracks += { id = "boss2", displayName = "Snow Day Bounce", kind = "boss", difficulty = "Normal", rival = 2, soundId = 0, bpm = 132, audioOffset = 0,
            lengthBeats = 96, pattern = "1011", musicDrops = {}, clearHits = 54, rewardHits = 150, fansReward = 200, availableFrom = 0, availableUntil = 0 }
Tracks += { id = "boss3", displayName = "Plume Parade", ..., rival = 3, bpm = 140, pattern = "1110", (same reward fields) }
-- Anims: + the 10 rows of 8.3
```
- **Pixel drafts.** experience-designer may refine the pixels; the row shape (12 × 12, known letters) is fixed and Main asserts it.
- **Pattern parity.** "1011" and "1110" keep 72 tap beats in 96, so clearHits stays 54 (75%), as for VOLT.
- **0-credit path.** Rows 2 and 3 ship with `rigKey = ""`: the pixel portrait shows (the existing D5 fallback).

**Balance:** `Boss.TugClashDistance` 0.15; `Audio.Sfx` + FrostIntro, FrostDefeat, PlumeIntro, PlumeDefeat (0 = silent until verified).

**Assets:** `Animations` + 10 keys (""); templates `Assets.Rigs.Frost` and `Assets.Rigs.Plume`.

**Modules.**

| Module | Change |
|---|---|
| SetService | **None.** Rotation exists: "two available boss rows take turns" generalises to three via the boss cursor. |
| StageFx | `buildVolt(index)` is already generic by `rigKey`. Add: the turn in `rivalPlay("win")` only when `winTurns > 0`; the RivalView camera uses `viewWaist` when > 0; per-row sfx keys; hook attributes `RivalShown` (rival id), `RivalPixels` (true while the portrait shows), `RivalClipLast` (the key last played) on `HeadlineGui.RivalPanel`. |
| ShowFx | The `wall` entrance takes the row's `entrance`. "glitch" stays VOLT's exactly. "reveal" is a NightInk fade-out over `Showtime.VoltRevealSeconds` with no Eyes. [look: frost-over and gold fanfare variants, experience-designer] |
| Showtime | VoltEntrance plays long on **each rival's first meeting this session**: a session set keyed by `TrackRival` replaces `_voltLongShown`. It plays the row's sfx; any tap still skips. No schema change. |
| Hud | `refreshBoss`: if your glow's colour is within `Boss.TugClashDistance` of the rival's tugHex, YouFill uses ChromeWhite. This fixes today's cyan glow against VOLT and a gold glow against PLUME. |
| DropClient | After your own booth, venue and the other booths, preload the `Assets.Rigs` templates, so a rival never appears untextured at its first entrance. |
| Main | Asserts: `entrance` is in {glitch, reveal}; `winTurns` is a whole number 0..2; `viewWaist` is 0 or in (0, 1); sfx keys are "" or `Audio.Sfx` keys; clip keys are in Anims; pixels are 12 × 12 with known letters (kept). `AssetAudit` checks each rig template (Root, Body, AnimationController > Animator, 23 Bones). |

**DevHooks:** existing `Track("boss2")` / `Track("boss3")` and `AutoGroove`; no new op.

**Performance:** one rival at a time in RivalView (cap 6,000, as VOLT). 0 Workspace parts. GraphicsTexture ≈ +14 MB per rival once preloaded (+28 MB for two), ≈ 116 MB of 160 after Phases 7-8. Animators: the RivalView slot is unchanged.

### 8.5 Credits
| Call (per rival; PLUME repeats with 8-P*) | Tool and settings | Credits |
|---|---|---|
| 8-F1, 8-F2 | `meshy_image_to_image`, nano-banana-2, 3:4, style-ref; 2 full-body candidates for Aiden's pick | 12 |
| 8-F3 | `meshy_image_to_3d`, meshy-t2.5, smart-topology, target 5,700, PBR 2K | 15 |
| 8-F4 | `meshy_rig`, 1.7 m | 5 |
| 8-F5..F9 | `meshy_animate` × 5 on its own rig, change_fps 30 | 15 |
| **Per rival** | 47 planned + 10 reserve | **57** |
| **Phase 8** | 94 planned + 20 reserve (21%) | **114** |

**Exact amount over the cap.** The cap left after Phase 7 counts first.

| Path | Left after Phase 7 | DJ FROST block (57) | DJ PLUME block (57) | Phase 8 total raise | Cap becomes |
|---|---|---|---|---|---|
| Phase 7 on plan (67) | 60 | Inside the cap (3 left) | +54 | **+54** | 1,054 |
| Phase 7 worst (99) | 28 | +29 | +57 | **+86** | 1,086 |
| Planned calls only (no reserve spent), plan path | 60 | inside | +34 | +34 | 1,034 |

- **What each block buys.** 57 credits = one 3D rival: two look candidates for Aiden, the mesh, the rig, 5 clips, and 10 credits of reroll reserve.
- **At 0 extra credits, Phase 8 still delivers:**
  - two pixel-portrait rivals with their own names, pixel faces, tug colours, boss tracks and tap patterns, rotating with VOLT;
  - the reveal entrance, the VsCard, the trophy, the copy and the crowd reactions;
  - DJ FROST in full 3D as well, if Phase 7 lands on plan.

### 8.6 Acceptance tests
1. **glbcheck PASS** (character class): ≤ 6,000 tris, 24 bones, ≤ 4 influences, maps C1024 N1024 R512 M512, luma band. Aiden picked each look; the name search is clean.
2. **10 clips verified:** fetch-back, play check in RivalView by limb side, typed PreloadAsync, AnimProbe rows. The defeat clips read comic, not hurt.
3. **Rotation:** `Track("boss2")` gives `TrackRival` = 2 and `RivalShown` "frost". `Track("boss3")` gives 3 and "plume". The natural rotation runs boss1 → boss2 → boss3.
4. **Showtime:** a long entrance on each rival's first meeting this session, short after. Victory: defeat clip, then bow, with `winTurns` honoured. Loss: party clip. Skip works.
5. **Fallback:** with `rigKey` "" (the 0-credit path), the PixelGrid shows and `RivalPixels` is true. No error.
6. **Music:** both boss ids verified (C3 clean), BPM measured, the Easy-window assert passes (good < 30 / bpm).
7. **Hud:** with the Laser Cyan glow against VOLT, or the Gold glow against PLUME, YouFill is ChromeWhite.
8. **Budgets:** GraphicsTexture ≤ 160 MB after preload; `AssetAudit` "ok".

### 8.7 Walkthrough additions
Steps P8-1 to P8-3 in the PLAY-TEST WALKTHROUGH. Proof: `ReplicatedStorage.TrackRival`, `RivalPanel.RivalShown` / `RivalClipLast`, `Players.<name>.BossClears`.

### 8.8 Build order and owners
1. **Offline now:** experience-designer drafts the look briefs and refines the pixel portraits; the Game Master previews the clip GIFs.
2. **Game Master** (after Aiden's cap decision):
   - 8-F1/F2 and 8-P1/P2, then an experience-designer board, then Aiden picks the looks and confirms the names, then a name search;
   - 8-F3..F9 and 8-P3..P9; download in the same session; `glbcheck`.
3. **After cycle 2 is saved (and Phase 7's Studio work):**
   - Game Master: Import 3D;
   - world-builder: socket `Assets.Rigs.Frost` and `Plume` as Volt (Root + Body + AnimationController > Animator, 6 studs, feet y 0, faces +Z, maps per class); fix the clips (chunk 5 with each rig's rest frames; chunk 11 fold where needed); AnimProbe; tune `viewWaist` by capture.
4. **world-builder:** `search_asset` for the 2 licensed instrumental boss tracks. The Game Master verifies them with the CoreGui probe; luau-scripter measures bpm, audioOffset and musicDrops.
5. **Game Master:** publish 10 clips (about 50 min) and verify them.
6. **luau-scripter:** Config rows plus the StageFx, ShowFx, Showtime, Hud, DropClient and Main changes. **experience-designer:** the reveal looks.
7. **Tests and save:** review, gates, playtester, computer-player (P8 steps), then the save ask.

---

## Phase 9 — SHOW CREW (over the cap: a decision for Aiden)

### 9.1 Goal and player-visible result
**Goal.** People join your show as it grows.

**The host (MC HOOPLA, working name).**
- Slides onto the LED wall (RivalPanel, docked over your booth) as every headline drop arms.
- Raises the roof through the riser, throws its arms wide on the drop, then grooves until it ends.
- Welcomes every second song, counts in the last three beats, and cheers your Venue Unlock.

**The dancers.** Once your Bass Stacks reach LV 5, the moment "DANCERS JOIN YOUR SHOW!" brings two dancers out from behind the stacks. From then on they perform at every one of your drops:
- run in on the riser;
- a mirrored routine through the eruption;
- a finishing pose on the payout;
- then back off-stage.

**First seen:**
- the host at the first headline build-up, about 1-2 minutes into a solo session and sooner with more players; fully framed in the headline WideShot;
- the dancers at the Bass Stacks' LV 5 tier, about 10 minutes into the Garage.

### 9.2 Make list
| Item | Role and silhouette | Palette direction | Tris cap / skeleton | Route (credits) |
|---|---|---|---|---|
| `rigs.Host` | Wall host, read waist-up. Two directions for Aiden: **A** a cheerful human host with a tall glowing quiff cap and a small headset mic; **B** a round furry party creature with glowing antenna tips and a headset mic. | A: ultraviolet sparkle bomber, cyan glow. B: lavender fur, gold antenna tips. | 6,000 (character class), rig 1.7 m, shared bone names | 9-H1/H2 (12) + 9-H3 (15) + 9-H4 (5) + 9-H5..H9 (15) = 47 |
| `crowd.Dancer_A` | Backup dancer: slim, sporty and athletic, cropped track jacket, joggers, high-top sneakers, hair in a high ponytail; stands 4.68 studs at scale 1.04 | Tint-ready light track jacket (pair tinted SoftMagenta and SoftCyan), dark joggers, white sneakers, chrome accents | 2,050 (crowdNear), rig 1.3 m, shared bone names | 9-D1/D2 (12) + 9-D3 (15) + 9-D4 (5) + 9-D5..D8 (12) = 44 |

**Placement (world facts; booth view checked by projection from CameraPoint (cx, 10.5, 10) at FOV 50, 844×390):**
- **Spots.** The two dancers stand at (cx ± 5.5, 4, −24.2), facing +Z.
  - 0.25 stud clear of the DeckBody (x ±4) and of the stacks' inner faces (x ±6.75, which span z −23.19..−19.31).
  - Screen x 0.40-0.44 and 0.56-0.60, y 0.56-0.70: outside the DJ torso box (x 0.45-0.55).
  - During drops they cover the lower half of the LED Wall screens. This is accepted because it is transient.
- **Entry path.** They enter along z −24.2 from x ±11.5, hidden behind the Bass Stacks until x ≈ ±6.5: they appear out of backstage.
- **Host.** The host uses the existing RivalView, so it needs no geometry.
- **Not on the speakers.** Nobody stands on top of the speakers (originality: FNF).

### 9.3 Animations
| Key | Move | Loop | Priority | Plays | Reduced Motion row | Candidates |
|---|---|---|---|---|---|---|
| Host_Groove | Easy hype groove, nodding, one hand pumping | yes | Movement | Between cues while shown | Itself, damped | 78 Rhythmic Dance; 64 All Night Dance; 65 Bass Beats |
| Host_Build | "Raise the roof": both palms push up on each beat | yes | Action | Headline armed (the riser) | Itself, damped | 49 Motivational Cheer; 298 Cheer with Both Hands Up; 303 Cheer with Both Hands |
| Host_Drop | Arms thrown wide and up on the drop (no jump: the pelvis is lost) | no | Action2 | The headline downbeat | Itself | 412 Victory; 59 Victory Cheer |
| Host_Count | Points forward once per count beat, three times | no (3 beats) | Action | Count-in beats −3..−1 | Itself | Describe and pick by GIF; 72 Dont You Dare; 290 Wave One Hand |
| Host_Welcome | A big two-arm welcome wave | no | Action | Gap start (every `Host.CountInEveryGaps`); your Venue Unlock | Itself | 28 Big Wave Hello; 303 Cheer with Both Hands |
| Crew_Groove | A light bounce step with arm swings | yes | Movement | Run-ins and run-outs; the CrewJoin moment | Itself, damped | 591–594 Hip Hop Dance (the cleanest one); 63 Arm Circle Shuffle; 66 Boom Dance |
| Crew_Build | Arms sweep up in time: "here it comes" | yes | Action | The riser | Crew_Groove, damped | 405 Joyful Dance with Hand Sway; 303; 49 |
| Crew_Drop | A full dance, big arm moves, feet near place | yes | Action | The eruption | Crew_Groove, damped | 64 All Night Dance; 22–24 Funny Dancing; 78 Rhythmic Dance |
| Crew_Pose | A finishing pose, arms out | no | Action2 | DropEndBeat; CrewJoin | Itself | 412 Victory; 59 Victory Cheer; 403 Victory Fist Pump |
| Crew_GrooveM, Crew_DropM | Code mirrors (0 credits) for the right-hand dancer, so the pair is symmetric | yes | as source | Right-hand dancer | as source | — |

**Publishing:** 9 library clips + 2 code clips = 11, about 55 min.

### 9.4 Game integration
**Content.**
```lua
export type Host = { id: string, displayName: string, rigKey: string, viewWaist: number,
  clips: { groove: string, build: string, drop: string, count: string, welcome: string } }
Hosts = { { id = "hoopla", displayName = "MC HOOPLA", rigKey = "Host", viewWaist = 0,
  clips = { groove = "Host_Groove", build = "Host_Build", drop = "Host_Drop", count = "Host_Count", welcome = "Host_Welcome" } } }
-- spots: { x offset from the booth's cx, world z } on the deck top (Stage.DeckTopY)
export type Crew = { id: string, looks: { CrowdLook }, gearId: string, minLevel: number, spots: { { number } }, startX: number, scale: number,
  clips: { groove: string, build: string, drop: string, pose: string }, mirror: { [string]: string } }
Crew = { { id = "dancers",
  looks = { { rig = "Dancer_A", pose = "", card = "", tint = "SoftMagenta" }, { rig = "Dancer_A", pose = "", card = "", tint = "SoftCyan" } },
  gearId = "speakers", minLevel = 5, spots = { { -5.5, -24.2 }, { 5.5, -24.2 } }, startX = 11.5, scale = 1.04,
  clips = { groove = "Crew_Groove", build = "Crew_Build", drop = "Crew_Drop", pose = "Crew_Pose" },
  mirror = { Crew_Groove = "Crew_GrooveM", Crew_Drop = "Crew_DropM" } } }
Moments += { id = "CrewJoin", kind = "flourish", priority = 52, longSeconds = 3.0, shortSeconds = 0, camera = false, skippable = false }
Copy += ShowCrewJoin = "DANCERS JOIN YOUR SHOW! 💃"   -- Emoji 1.0; ui-designer captures the glyph
-- Anims: + the 11 rows of 9.3
```
**0-credit path:**
- looks `FanRig_B` and `FanRig_D` (tint "" unless `Crowd.UseTints`);
- clips: groove Crowd_Groove2, build Crowd_Cheer2, drop Crowd_Dance, pose Crowd_ReachUp;
- mirror: Crowd_Dance to `Crowd_DanceM`, a 0-credit code mirror and the only extra publish;
- `Hosts = {}`.

**Balance:**
- `Host`: Enabled, InBeats, OutBeats, CountInEveryGaps, MinBeatsLeft;
- `Crew`: RunInBeats, RunOutBeats, ReserveRigs, WideBoothRadiusHigh;
- `Audio.Sfx.CrewJoin` = 0.

**Assets:** `Animations` + 11 keys (""); `Assets.Rigs.Host`; `Assets.Crowd.Dancer_A`.

**Modules.**

| Module | Change |
|---|---|
| StageFx | **Host mode** for RivalPanel during set rows, generalising `buildVolt` into a builder for a rival or host row (one rig in RivalView at a time). The host: slides in (Motion.Settle; a fade under RM) `Host.InBeats` before HeadlineStartBeat and plays Host_Build. Host_Drop is cued on the downbeat, then Host_Groove. It leaves `Host.OutBeats` after HeadlineEndBeat. At a set-row Gap start (every `CountInEveryGaps` gaps) it plays Host_Welcome, then Host_Count from beat −3 under ShowLayer's digits. It never shows in a boss row or its gap (the rival owns the panel), nor when fewer than `Host.MinBeatsLeft` beats remain. Public `hostPlay(which, beat?)`. Hooks `HostShown` and `HostClipLast`. |
| CrowdFx | **Crew slots:** two per booth whose `Gear.speakers` model has `Level ≥ minLevel`. Armed: run in from x = cx ± startX along the spot's z over `Crew.RunInBeats` (BulkMoveTo; Crew_Groove), then Crew_Build. Downbeat: Crew_Drop (left) and Crew_DropM (right). DropEndBeat: Crew_Pose, then run out over `Crew.RunOutBeats`. Headline drops: your booth, plus ±`WideBoothRadiusHigh` on High. With `Crew.ReserveRigs`, the crew's 2 rigs come out of `Crowd.NearRigs<Q>` permanently once unlocked, so there are no LOD pops (Low: 4 crowd + 2 crew). Full-fx booths only for others. RM: fade in and out at the spot, loops damped. Hooks `CrewShown` and `CrewClipLast`. Public `crewJoin(booth)`. |
| Showtime | **CrewJoin** flourish on a live crossing of your `Gear_speakers` to `minLevel` (the first read after `DataState` Ready is the baseline, as for Fan Milestones; levels never fall, so it fires once per lifetime). Ticker ShowCrewJoin, `CrowdFx.crewJoin`, DJ_Point, `Sfx.CrewJoin`. Host hooks: VenueUnlock calls `hostPlay("welcome")`; FanMilestone calls `hostPlay("build")` for 4 beats. |
| Main | Asserts: Hosts and Crew rows (clip keys in Anims, gearId in Gear, minLevel ≤ the last venue's cap, spots are 2 numbers, looks valid); the CrewJoin Moments row. `AssetAudit` checks the Host and Dancer_A templates. |

**DevHooks:** existing `Gear(name, "speakers", 5)`, `FillCrowd()` and `Showtime(name, "CrewJoin")`; no new op.

**Performance.**
- **Parts:** the crew are near rigs inside the cap (2 parts each), so the worst stays 716.
- **Booth-view triangles:** unchanged (the crew sits inside the near cap).
- **WideShot triangles, High:** crew on ≤ 3 booths = 6 × 2,050 = 12,300, so ≈ 374,800 of 380,000.
- **GraphicsTexture:** host ≈ 14 MB + dancer ≈ 3.1 MB, so ≈ 133 MB of 160 after all phases.
- **Low:** near rigs ≤ 6 (4 crowd + 2 crew); Animators playing ≤ 8 (6 + DJ + the RivalView host or rival).
- **Lights:** 0 new.

### 9.5 Credits
| Call | Tool and settings | Credits |
|---|---|---|
| 9-H1, 9-H2 | `image_to_image`, nano-banana-2, 3:4, style-ref; host directions A and B, full body A-pose | 12 |
| 9-H3 | `image_to_3d`, meshy-t2.5, target 5,700, PBR 2K | 15 |
| 9-H4 | `meshy_rig`, 1.7 m | 5 |
| 9-H5..H9 | `meshy_animate` × 5 | 15 |
| **Host block** | 47 + 10 reserve | **57** |
| 9-D1, 9-D2 | `image_to_image`, 3:4, refs fan-front-1 + style-ref; 2 candidates | 12 |
| 9-D3 | `image_to_3d`, meshy-t2.5, target 1,940, PBR 2K | 15 |
| 9-D4 | `meshy_rig`, 1.3 m | 5 |
| 9-D5..D8 | `meshy_animate` × 4 | 12 |
| **Dancer block** | 44 + 9 reserve | **53** |
| **Phase 9** | 91 planned + 19 reserve | **110** |

**Exact amount over the cap.**
- Phase 9 is entirely over the cap: **+110**, or **+57** (host only) or **+53** (dancers only).
- Cumulative with Phase 8: **+164** on the plan path (cap 1,164) and **+196** on Phase 7's worst path (cap 1,196).
- Planned calls only (no reserve spent): 873 + 67 + 94 + 91 = 1,125, which is **+125**.

**Account check (324 credits at 2026-10-27 02:35Z).**
- Planned calls of all three phases: 252, which fits (72 spare).
- Phase 7 on plan with every later reserve spent: 291, which fits.
- Only Phase 7's full 127 plus every later reserve (351) runs **27 short**, which would need a top-up (not approved).

**At 0 extra credits, Phase 9 still delivers** the dancer moment and routine with two classic fans in crew colours, on existing clips plus one code mirror. There is no host: the wall keeps today's count-in and headline burst.

### 9.6 Acceptance tests
1. **glbcheck PASS:** host (character class), dancer (crowdNear). Aiden picked the host's look and name; the name search is clean.
2. **11 clips verified;** the dancers' choreography passes the kid-safety read from the GIF and in play.
3. **CrewJoin:** `Gear(name, "speakers", 5)` gives `ShowtimeLast` "CrewJoin:long" within 2 s and `CrewShown` 2 during it. Not again at the next join (baseline rule).
4. **Drop routine:** `CrewShown` = 2 from DropStartBeat − 4 to DropEndBeat + `Crew.RunOutBeats`. The left dancer plays Crew_Drop and the right Crew_DropM. Crew_Pose at DropEndBeat.
5. **Host:** on HeadlineArmed, `HostShown` true and `HostClipLast` "Host_Build"; "Host_Drop" at HeadlineStartBeat; hidden `Host.OutBeats` after the end. Never shown in a boss row.
6. **Camera:** a projection check of both spots shows screen x ≤ 0.44 and ≥ 0.56 (torso box clear). Captures at 844×390 during a drop.
7. **Budgets:** Low, Showcase, during a drop: near rigs (crowd + crew) ≤ 6, Animators playing ≤ 8, GraphicsTexture ≤ 160 MB. WideShot High: triangles by overlay ≤ 380,000.

### 9.7 Walkthrough additions
Steps P9-1 to P9-4 in the PLAY-TEST WALKTHROUGH. Proof: `Players.<name>.Gear_speakers`, `ReplicatedStorage.HeadlineDrops`, `Booth4.ClientFx.CrewShown`, `RivalPanel.HostShown`.

### 9.8 Build order and owners
1. **Offline now:** experience-designer drafts the host directions board (A, B). The Game Master previews the clip GIFs.
2. **Game Master** (after the cap decision):
   - 9-H1/H2, then Aiden picks the direction and name, then a name search;
   - 9-D1/D2 (the Game Master picks; Aiden may veto);
   - meshes, rigs and clips; download; `glbcheck`.
3. **After the save:** the Game Master imports. world-builder sockets `Assets.Rigs.Host` (as Volt) and `Assets.Crowd.Dancer_A` (as Puffer_A), fixes the clips, writes the 2 code mirrors, runs AnimProbe and the tint maps, and projects the crew spots.
4. **Game Master:** publish 11 clips (about 55 min) and verify them.
5. **luau-scripter:** Config rows plus the StageFx, CrowdFx, Showtime and Main changes. **ui-designer:** glyph capture for 💃.
6. **Tests and save:** review, gates, playtester, computer-player (P9 steps), then the save ask.

---

## Connection Point
This expansion adds no area, zone or walkway. The characters attach to existing anchors:
- **Crowd:** `Workspace.Map.Booths.Booth<i>.CrowdPit.Fan01..Fan18` (server card Parts, tag CrowdFan). Client clones stand at each card's feet CFrame, unchanged.
- **Rivals and host:** `Workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel.RivalView` (ViewportFrame + WorldModel), docked per client at X = clamp((cx + 96) / 192, 0.09, 0.91).
- **Crew:**
  - two spots per booth on the StageDeck at (cx ± 5.5, 4, −24.2), facing +Z;
  - the entrance runs from (cx ± 11.5, 4, −24.2) behind the Bass Stacks;
  - mechanism: BulkMoveTo of client clones;
  - trigger: the booth's drop cue, a headline drop, or the CrewJoin moment, once `Booth<i>.Gear.speakers` has `Level ≥ 5`.

## Script Modifications
| Script | CURRENTLY | CHANGE (phase) | READS | EDGE CASES | INTERACTION |
|---|---|---|---|---|---|
| Config.Content | Tracks (5), Rivals (1), Anims (27), CrowdMoods, Moments, Copy | P7: types and tables CrowdArchetypes, CrowdLayout, CrowdPools, CrowdProps; Palette Soft*; Anims. P8: Rival fields (VOLT's row filled with today's behaviour), Rivals 2-3, Tracks boss2-3, Anims. P9: Hosts, Crew, Moments CrewJoin, Copy, Anims. | — | Ids stay "" until verified; the 0-credit paths are row edits | Main asserts every row |
| Config.Balance | Crowd, Anim, Boss, Audio.Sfx | P7 Crowd rows; P8 Boss.TugClashDistance and sfx; P9 Host, Crew and sfx | — | — | — |
| Config.Assets | 27 Animations, 8 Images, CrowdVariants | P7 +7 (+2 or 6) Animations, +8 Images, CrowdVariants retired; P8 +10; P9 +11 | — | Full `rbxassetid` literals only (C3) | — |
| Client.CrowdFx | Tiers, moods, run-ins; one clip per mood; phase = FanIndex | P7: archetypes and looks, seeds, pools, clipMap, phases, calm weights, fidgets, jump-skip, rank bonus, archetype cards, scale/yaw/tint, props, hooks, DevCrowd. P9: crew slots and the reserved rigs. | Content.Crowd*, Crew, Balance.Crowd, Crew, booth OwnerUserId, Venue, gear Level | Owner leaves mid-drop (park the clones, drop the props); booth reassigned (re-seed); owner 0 (booth-index seed); venue swap mid-fidget (finish); RM toggled (fidgets stop, loops re-weighted); quality change (props and crew per the caps); WideShot (cards; crew only within the radius); missing template or "" id (classic look or shared key); Phones mood on a remapped archetype (no phone light on a fan that is not playing Crowd_Sway) | Showtime moods override pools; StageFx's governor still owns Decal swaps |
| Client.AnimSync | `playLoop(binding, key, phaseBeats?)` | P7: optional `weightScale` | Balance.Anim | Clamped 0..1; RM weight multiplies it | CrowdFx |
| Client.StageFx | VOLT in RivalView; rivalPlay with the turn | P8: winTurns, viewWaist, sfx, hooks. P9: host mode, `hostPlay`. | Content.Rivals, Hosts; Balance.Host; HeadlineArmed and cues | A boss row starting while the host shows (the rival takes over); a headline carried into the next track; RM fades; missing host rig (hidden) | ShowLayer is drawn above the panel |
| Client.ShowFx | Wall glitch and eyes | P8: entrance style "reveal" | Rivals.entrance | — | — |
| Client.Showtime | VoltEntrance long while BossClears == 0, once | P8: long on each rival's first meeting this session, row sfx. P9: CrewJoin, host hooks. | — | Joined mid-gap (short) | — |
| Client.Hud | Tug colours from the glow and tugHex | P8: clash rule | Boss.TugClashDistance | — | — |
| DropClient | Preload own booth first | P8: Assets.Rigs last | — | — | — |
| Main | Asserts, DevHooks | P7: CrowdMix and crowd asserts. P8: rival-field asserts and AssetAudit rigs. P9: Hosts and Crew asserts. | Content, Assets | Missing templates warn, never error | — |
| SetService, RhythmService, ProgressionService, StageService, PlayerData, MonetizationService | — | **None** (boss rotation exists; no server change) | — | — | — |

## Progression Arc
| Area | Today | After Phases 7-9 |
|---|---|---|
| Garage | 4 friends with one body, one groove | 4 friends in at least 3 looks with their own moves and fidgets. VOLT, FROST and PLUME rotate in boss sets. The host at every headline. Dancers from Bass Stacks LV 5. |
| Club | Pit 8+, 1 field row | + glow sticks; field strips show the new silhouettes |
| Festival | Pit 12+, 2 rows | + light-up bobbles |
| Stadium | Pit 15+, 3 rows | + a second glow stick |
| Space Stage | Pit 18, 4 rows | + cyan star bobbles: the loudest, most dressed-up crowd |
| Boss Set | Always DJ VOLT | Three rivals in turn; weekly guests possible |

## Data Flow
**Unchanged.** No new remote, payload or validation.
- **New server-written attribute:** player `DevCrowd` (Main DevHooks, Studio only, string).
- **Client-local hooks** (one writer each):
  - CrowdFx on `Booth<i>.ClientFx`: `CrowdLooks`, `CrowdNearLooks`, `CrowdLockstepMax`, `CrowdDistinctKeys`, `CrowdFidgets`, `CrowdProps`, `CrewShown`, `CrewClipLast`;
  - StageFx on `HeadlineGui.RivalPanel`: `RivalShown`, `RivalPixels`, `RivalClipLast`, `HostShown`, `HostClipLast`.

Server → client pushes are unchanged: CrowdFx and StageFx read booth `OwnerUserId`, `Venue`, gear `Level`, `TrackRival`, `HeadlineArmed`, and the drop and headline beats.

## Config (Balance)
New rows only (existing keys unchanged):

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Crowd.CalmShare / CalmWeight | number | 0.25 / 0.6 | CrowdFx | A quarter of fans move calmer (weight-damped loops), not slower |
| Crowd.JumpSkipShare | number | 0.2 | CrowdFx | Some fans throw their hands up instead of jumping on the drop |
| Crowd.YawJitterDegrees | number | 8 | CrowdFx | Fans do not all face dead ahead |
| Crowd.FidgetMinBars / FidgetMaxBars / FidgetMaxPerBooth | number | 4 / 10 / 2 | CrowdFx | Idle life without chaos |
| Crowd.ArchetypeRankBonusStuds | number | 8 | CrowdFx | The new silhouettes win near rigs first |
| Crowd.PropsMaxLow / PropsMaxMid / PropsMaxHigh | number | 6 / 12 / 24 | CrowdFx | Prop part and triangle cap |
| Crowd.PoolRepickOnTrack | boolean | true | CrowdFx | Moves change each song |
| Crowd.LayoutRotatePerOwner | boolean | true | CrowdFx | Each player's pit order differs |
| Crowd.UseTints | boolean | false (true after P7-S0) | CrowdFx | Kill switch for TintMask colourways |
| Crowd.HipBobStuds.Crowd_GrooveM / Crowd_FistPumpL / Crowd_LookAround / Crowd_ReachUp | number | 0.34 / 0.12 / 0 / 0 | CrowdFx | Mirror = source; head and arm clips have no pelvis |
| Crowd.HipBobStuds.Crowd_Groove2 / Crowd_Cheer2 / Crowd_Stretch / Puffer_Shimmy / StarHood_Bounce (and the fail-path keys) | number | AnimProbe half-range | CrowdFx | Lost pelvis motion (finding 32) |
| Boss.TugClashDistance | number | 0.15 | Hud | Your glow never matches the rival's tug colour |
| Host.Enabled | boolean | true | StageFx | Host switch |
| Host.InBeats / OutBeats | number | 4 / 2 | StageFx | In with the riser (= Headline.CountdownBeats), out after the drop |
| Host.CountInEveryGaps / MinBeatsLeft | number | 2 / 8 | StageFx | Not every gap; never for a stub |
| Crew.RunInBeats / RunOutBeats | number | 2 / 2 | CrowdFx | Entrance inside the 4-beat riser |
| Crew.ReserveRigs | boolean | true | CrowdFx | No LOD pops when the crew arrives |
| Crew.WideBoothRadiusHigh | number | 1 | CrowdFx | WideShot triangle budget |
| Audio.Sfx.FrostIntro / FrostDefeat / PlumeIntro / PlumeDefeat / CrewJoin | number | 0 each | Showtime, StageFx | Silent until a verified licensed id |

Content tables (rows, not systems): CrowdArchetypes, CrowdLayout, CrowdPools and CrowdProps (P7); Rivals 2-3 and Tracks boss2-3 (P8); Hosts, Crew, Moments CrewJoin and Copy ShowCrewJoin (P9); Anims rows for every clip.

## Player Data
- **Store:** HypeDropPlayer_v1, schema **v1 unchanged**, no migration.
- **Session-derived state:** "first meeting of a rival this session" and the crew baseline are derived in the session from existing stats.
- **Fan identities:** seeded from UserId and never saved.
- **Unsure:** none.

## Monetization (design only)
Unchanged: no new product. Every character is free and earned by play. One question for Aiden is under WAITING ON AIDEN (pricing, question only).

## World Layout
- **Ground and streaming:** ground Y = 0, deck top Y = 4, streaming off, lighting unchanged.
- **New static geometry:** none. Phase 7 repoints 32 `CrowdField` row Strip textures to the redrawn strips, with no part change.
- **Client-local only:** crew spots and path (Connection Point); props on bones; new rigs in ClientFx and RivalView.
- **Tags:** no new tags; CrowdFan (144) and CrowdField (32) are unchanged.

| Tag | ClassName | Zone | Count | Attributes | Purpose | Set by |
|---|---|---|---|---|---|---|
| (none new) | — | — | — | — | — | — |

## UI Brief
- **ScreenGuis:** no new ScreenGui, no TextBox, no new touch target.
- **Showtime ticker:** + ShowCrewJoin.
- **Hud tug bar:** the clash colour rule.
- **RivalPanel:** shows two new rivals and the host (StageFx).
- **experience-designer [look] hooks:** the rival "reveal" entrance variants (frost-over, gold fanfare), the pixel-portrait refinements, the host slide timing, and the Soft* tints.
- **ui-designer:** captures 💃.

## Signature Moments
Timings at 120 BPM.
1. **The pit at your drop (P7).**
   - Armed (D − 4): each near fan crosses to its own armed clip (Cheer, Cheer2, FistPump, FistPumpL by seed).
   - The hush: everyone freezes.
   - D: 80% jump, 20% hands up.
   - Eruption: three or four different dance clips across the pit, StarHood_Bounce among them.
   - Payout: back to each fan's own groove and phase.
   - Between drops: at most two fidgets per booth at a time.
   - Builders: luau-scripter (CrowdFx), world-builder (clips), Game Master (Meshy and publishing).
2. **A new rival's entrance (P8).**
   - Gap start: the wall reveals (a frost-over or gold fanfare), the rival plays its intro, the VsCard shows the pixel face.
   - Through the track: its groove.
   - Your win: its comic defeat, then its bow.
   - Your loss: its party dance.
   - Builders: luau-scripter, experience-designer (looks), world-builder (sockets and clips).
3. **Dancers join your show (P9).**
   - Bass Stacks LV 5: two dancers emerge from behind the stacks (2 beats), strike Crew_Pose (2 beats), the ticker shows, the DJ points; then they leave.
   - Thereafter they run in on every riser and perform the mirrored routine.
4. **The host raises the roof (P9).** HeadlineArmed: the host slides onto the wall (Host_Build). Downbeat: Host_Drop, framed in the WideShot. It leaves 2 beats after the drop.

## Build Order
Order: Phase 7, then Phase 8, then Phase 9. Each is fully tested and saved before the next one starts in Studio.

1. **Offline now (cycle 2 still open):**
   - Game Master: all GIF previews; Phase 7 Meshy calls once Aiden approves Phase 7 (processing offline: `glbshrink`, `glbcheck`, crops);
   - luau-scripter: offline Phase 7 code drafts;
   - world-builder: chunk files;
   - experience-designer: tints, the contact sheet, Phase 8 and 9 look boards (once concepts exist).
2. **Phase 7 Studio work** (after cycle 2's gate and Aiden's save): 7.8 steps 5-13.
3. **Phase 8** (after Aiden's cap decision and Phase 7's save): 8.8.
4. **Phase 9** (after Aiden's cap decision and Phase 8's save, or straight after Phase 7 if Aiden funds 9 and not 8): 9.8.

Every phase ends with review PASS, `mirror-gate` PASS, playtester PASS, computer-player `Level completed: yes` on the base walkthrough plus that phase's steps, then Aiden's save. Staging follows the normal cycle rules.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Arena | 64 | Actual, unchanged |
| Wings | 4 | Actual, unchanged |
| Booths, static | 272 | Actual, unchanged (340 static total) |
| Gear, runtime (Showcase) | 248 | 588 server worst, unchanged |
| Client-local (near rigs, mid pool, Taste, hologram, Showtime) | 104 | 692 worst before this plan |
| Phase 7 props (client-local, High) | 24 | ≤ 6 on Low |
| Phase 8 rivals | 0 | ViewportFrame |
| Phase 9 crew and host | 0 | Inside the near-rig cap; ViewportFrame |
| Reserve | 184 | |

Total 716 of 900 (hard limit 3,000). Triangles, texture memory, rigs and tracks are in each phase's performance table; parts no longer measure cost.

## PLAY-TEST WALKTHROUGH
**Goal:** as a solo player (Booth4, cx −12), see a mixed crowd with no lockstep (P7), meet DJ FROST in the boss rotation (P8), and get the dancers at a drop and the host at a headline (P9). Run each phase's steps once that phase ships.

**Proof**, read within 20 seconds of the last step:
- Server (`execute_luau`, datamodel Server):
  - `Players.<name>` attributes `Drops` ≥ 1, `BossClears` ≥ 1 (P8), `Gear_speakers` ≥ 5 (P9);
  - `ReplicatedStorage` attribute `HeadlineDrops` ≥ 1.
- Client (datamodel Client):
  - `Workspace.Map.Booths.Booth4.ClientFx`: `CrowdLooks` contains "puffer" and "starhood"; `CrowdLockstepMax` ≤ 0.5 and `CrowdFidgets` ≥ 1 (read at P7-2); `CrewShown` = 2 (read at P9-2);
  - `Workspace.Map.Arena.HeadlineScreen.HeadlineGui.RivalPanel`: `RivalShown` = "frost" (read at P8-1), `HostShown` = true (read at P9-3).

**Controls:**
- Space or click `Players.<name>.PlayerGui.TapGui.TapZone` to tap.
- `DropGui.SettingsPanel.List.EffectsButtons` (Low).
- DevHooks on the Server: `return game.ServerStorage.DevHooks:Invoke("<Op>", ...)`.

**Hazards per zone:** Workspace.Map.Arena, Booths and Wings: none. There is no damage, and the DJ is anchored, so "cannot walk" is expected.

**Steps** (after base steps 1-3, `Window "slot"`):
- **P7-1.** Within 5 s of `SetState` "Playing" in the Garage: Client `Booth4.ClientFx.CrowdLooks` lists 4 visible fans including "classic", "puffer" and "starhood"; `CrowdNearLooks` is the same (all 4 near on every quality).
- **P7-2.** Do not tap for 16 beats. At the next bar line, `CrowdLockstepMax` ≤ 0.5 and `CrowdDistinctKeys` ≥ 2. Within 12 bars, `CrowdFidgets` ≥ 1.
- **P7-3.** Tap to the first drop (base step 5). During the drop, `CrowdDistinctKeys` ≥ 2. After it, Server `Drops` ≥ 1.
- **P7-4.** Server `CrowdMix(<name>, "starhood")` returns "ok starhood"; within 2 bars `CrowdNearLooks` = "starhood:4". Then `CrowdMix(<name>, "auto")`: the mix returns within 2 bars.
- **P7-5.** Server `Venue(<name>, 2)`, then `Showcase(true)`. Within 2 bars, `CrowdProps` ≥ 1 (glow sticks). Effects Low: near rigs ≤ 6, playing Animators ≤ 8. Then `Showcase(false)`.
- **P8-1.** Server `Track("boss2")`. In its gap: `ReplicatedStorage.TrackRival` = 2, `RivalShown` = "frost" (`RivalPixels` false; true on the 0-credit path), `ShowtimeLast` = "VoltEntrance:long".
- **P8-2.** Server `AutoGroove(<name>, true)` through the boss. After it, Server `BossClears` ≥ 1, and in the after-boss gap `RivalClipLast` goes "Frost_Defeat" then "Frost_Bow". Then `AutoGroove false`.
- **P8-3.** Server `Track("boss3")`: `TrackRival` = 3, `RivalShown` = "plume". Report only: the natural order is boss1 → boss2 → boss3.
- **P9-1.** Server `Gear(<name>, "speakers", 5)`. Within 2 s, `ShowtimeLast` = "CrewJoin:long" and `CrewShown` = 2 during it, then 0.
- **P9-2.** Tap to the next drop. From DropStartBeat − 4, `CrewShown` = 2 and `CrewClipLast` ∈ {Crew_Build, Crew_Drop}. At DropEndBeat, "Crew_Pose"; 0 after the run-out.
- **P9-3.** Server `FillCrowd()`, tap twice. On `HeadlineArmed` true: `HostShown` = true, `HostClipLast` = "Host_Build". At HeadlineStartBeat: "Host_Drop". `HeadlineDrops` ≥ 1. `HostShown` is false 2 beats after HeadlineEndBeat.
- **P9-4.** Effects Low, during a drop: near rigs (crowd + crew) ≤ 6, playing Animators ≤ 8.

**Abort if:**
- any error from CrowdFx, StageFx, Showtime, ShowFx or Main;
- `CrowdLooks` is never set within 10 s;
- `TrackRival` is not 2 within 2 s of `Track("boss2")`;
- playing Animators exceed 8 on Low;
- a Gap lasts more than 12 s;
- `TapsScored` stops rising while taps are sent.

## Risk Areas
- **HIGH, shared bone names are not shared proportions** (report 10 finding 30). The archetypes may not fit the 11 shared crowd clips (arms through the puffer, crossed legs). Mitigation:
  - concepts use FanRig_A's front concept as the proportion reference, and the rigs use the same 1.3 m height;
  - a free per-clip fit test runs before any archetype clip spend;
  - the own-clip fallback (≤ 18) is inside Phase 7's worst case.
- **HIGH, the clip pipeline:**
  - the importer mirrors limbs: chunk 5's conjugation must use each **target rig's own** rest frames;
  - new imports lack the Mesh_0 root pose: a play check after publishing is mandatory;
  - the Animator never applies the Hips: spins and travel go in code, tilts by the legs fold (chunk 11), and library picks follow the pelvis rules.
- **MEDIUM, publishing throughput.** 9-13, 10 and 11 clips at about 5 min each in the Clip Editor (about 2.5 h of Game Master computer use over three phases). The editor can get stuck closed (finding 36: save, then restart) and lists only its own `RBX_ANIMSAVES` entries (finding 38), so code clips go into the editor's entry. Clips are counted per phase in each build order.
- **MEDIUM, TintMask is unverified in this project** (map properties are plugin security; runtime `Color` is documented in report 05 B1). Mitigation: probe P7-S0 before any tint art; retexture fallback (20) inside the worst case; the `Crowd.UseTints` kill switch.
- **MEDIUM, auto-rig weights on bulky costumes** (puffer sleeves, star-hood points) can deform. Mitigation: concept rules (points clear of the shoulders, sleeves apart from the torso), `glbcheck` renders, the fit test, and a reroll from the 28 reserve.
- **MEDIUM, originality drift** in later picks and names: masked or helmeted DJs, object heads, FNF's speaker-sitting girlfriend, Mario's Flurry, Atlus's Jack Frost, Sega's Tempo, Afterbeat's Lumi. Mitigation: the rules table, Aiden's pick boards, and a name search before a row is written.
- **MEDIUM, budget margins.** Booth view High 244,168 of 250,000; WideShot High with crew ≈ 374,800 of 380,000; GraphicsTexture ≈ 133 of 160 MB after all phases. Mitigation: Test 7 every phase, `Crew.ReserveRigs`, prop caps, rivals capped at 6,000.
- **MEDIUM, credits and account.** All planned calls (252) fit the 324 in the account; every reserve spent would need up to 27 more (not approved). Whether the Meshy account is shared with Giant Pumpkin is unknown, so the balance check before each phase is the truth. The licence for Meshy preset clips is still open (state.json #7) and now covers about 20 more clips: confirm before 7-A1.
- **MEDIUM, crowding the booth view.** During drops the dancers cover the LED Wall screens' lower half. Accepted as transient; the torso box stays clear by projection.
- **LOW, VOLT's existing Rival_Dance is Meshy 74 "Gangnam Groove",** a real song's signature dance. There is no likeness of the artist, but it brushes the "no real people or brands" rule. Option: swap it inside block 8A's reserve (3 credits; 22 Funny Dancing 1 or 79 OMG Groove), or play Rival_Groove for `clips.lose` at 0 credits.
- **LOW, the archetype rank bonus can move LOD tiers.** Reassignment stays on bar lines with the existing hysteresis.
- **LOW, boss music.** Two licensed instrumental tracks are needed; until verified, the rows are silent but playable on the ring and BeatClick.
- **LOW, moderation.** A pending or rejected upload shows nothing, so only PreloadAsync-verified ids enter Config (C3); "" falls back.
- **LOW, Studio timing.** Offline drafts must rebase on cycle 2's final mirror. CrowdFx grows by about 600 lines and StageFx by about 250; the mirror already pages large scripts by byte range.

## Mobile Checklist
- [x] Every action has a touch path: unchanged; no new input, and characters are presentation only.
- [x] UI Scale-based with 44 px targets: no new UI; one new ticker string.
- [x] Parts under budget: 716 of 900, plus the triangle, texture, rig and track budgets per phase.

## WAITING ON AIDEN
- { "gate": "spending", "ask": "Approve Meshy Phase 7 (THE PIT) inside the current 1,000 cap: 67 credits planned for 2 crowd archetypes (white puffer with a pom beanie; a star-hood onesie), 3 shared crowd clips and 2 signature moves; at most 99 if the clip fit or the tint test fails, plus a 28-credit reroll reserve, so 1,000 is never passed. Optional: veto either archetype on the contact sheet (silence means go).", "since": "2026-10-26" }
- { "gate": "spending", "ask": "Phase 8 (two new rival DJs rotating with VOLT) needs 114 credits including a 20% reserve (94 planned), in two blocks of 57 (DJ FROST, DJ PLUME). Whatever Phase 7 leaves counts first: if Phase 7 lands on plan, FROST fits inside the current cap and PLUME needs +54 (cap 1,054); in Phase 7's worst case the raise is +86 (cap 1,086). Raise by +54/+86, approve FROST only (0-29 more), or 0 (both ship as pixel-portrait rivals with their own boss tracks).", "since": "2026-10-26" }
- { "gate": "spending", "ask": "Phase 9 (show crew) needs 110 credits over the cap including reserves (91 planned): MC host block +57, backup dancers block +53, or either alone, or 0 (the dancers ship as two classic fans in crew colours, no host). The account holds 324 credits (2026-10-27): the planned calls of all three phases (252) fit; only if every reserve were spent would it run up to 27 short, and a top-up is not approved.", "since": "2026-10-26" }
- { "gate": "genre", "ask": "Phase 8 look picks: choose 1 of 2 full-body concepts for DJ FROST (a fluffy friendly yeti DJ) and 1 of 2 for DJ PLUME (a drum-major DJ), and confirm or change the working names (the name search ruled out 'Flurry', 'Tempo'/'Major' and 'Lumi').", "since": "2026-10-26" }
- { "gate": "genre", "ask": "Phase 9 look pick: the MC host direction (A: a human host with a glowing quiff cap and a headset mic; B: a round furry party creature with glowing antenna tips) and its name (working name MC HOOPLA); the dancers follow the style bible with your veto.", "since": "2026-10-26" }
- { "gate": "pricing", "ask": "Question only, no design change: should any character ever be sellable (for example a cosmetic pass that picks your crowd's look or adds a dance crew)? The plan keeps every character free and earned by play; answer 'no' or 'design it later'.", "since": "2026-10-26" }
- { "gate": "studio_ui", "ask": "After each phase's Studio session (imports, sockets, published clips, code), save the music game place (File > Save to Roblox) so the work survives a restart; saving is not publishing and the experience stays Private.", "since": "2026-10-26" }

ARCHITECTURE COMPLETE
