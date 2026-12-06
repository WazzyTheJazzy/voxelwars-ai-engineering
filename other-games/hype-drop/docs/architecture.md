# HYPE DROP — Architecture Document
Cycle: 1 (revision 2) | Studio: not provided (paper-only blueprint; Studio time belongs to Giant Pumpkin until after its Drop 5) | Report path: T-Interactive/games/drop/reports/03-roblox-architect-rev2.md
Architecture: T-Interactive/games/drop/architecture.md (revision 1, read in full; nothing built, so TYPE A revised) | Task: New game (TYPE A), revision 2 of HYPE DROP after Aiden's decisions of 2026-10-21: title HYPE DROP; look A "Afterglow" as the full package; gear is kept when booking a venue; names reconciled with the board; DJ VOLT merged with the Boss Set; everything else kept; a complete self-standing document
Task type: A | Genre: rhythm clicker / incremental (interface-driven, visually intense), chosen by Aiden 2026-10-21
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: online (apis.roblox.com omni-search: revision 1's 13 phrasings plus 3 new ones on 2026-10-21 for the Afterglow nouns, "phonk aura DJ", "neon club DJ" and "DJ battle rival")
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 700 (hard limit 3,000; actual before this cycle 0: no place exists yet)

## CHANGES FROM REVISION 1
1. **Title.** HYPE DROP is final, so the title gate is resolved and gone from WAITING ON AIDEN. `Data.StoreName` stays `"HypeDropPlayer_v1"`, which does not depend on the title.
2. **Look: Afterglow.**
   - Palette is now the seven Afterglow swatches plus four named world shades (`Content.Palette`).
   - Fonts: Michroma for numbers, Sarpanch for labels.
   - The HUD is dark glass panels.
   - The beat ring now centres on your DJ (projected from the world), not on the screen.
   - Your avatar grows an aura (`AuraWisp`) as the combo climbs.
   - The 4-beat "DROP IN 4·3·2·1" countdown is replaced by a 4-beat riser, then the hush (0.4 s near silence, your booth dims to 40%, one `HushSpot` on the DJ).
   - The designer's sound kit is now `Balance.Audio.Sfx` keys, the VFX kit is the 12 `ReplicatedStorage.Assets.Fx.<Name>` templates, and the motion tokens are `Balance.Motion`.
   - Photosensitivity caps and the Settings card follow the spec.
   - Lighting is re-specified for readability: brighter purple ambient, a `FrontFill` SpotLight on every DJ, and a numeric `LightFloor` that the playtester checks through `DevHooks LightFloor`.
   - Dropped as B-only: the note lane, the crowd countdown, sticker panels, golden hour, beach balls and `CrowdCount`.
3. **Gear is kept when you book a venue.**
   - **Fans** (lifetime, never spent) replace `venueEarned`. Drops, headline drops and boss wins earn them.
   - Booking needs two things: Fans ≥ the venue's `fansRequired`, and every unlocked gear piece on stage (level ≥ 1).
   - Booking costs nothing and resets nothing: Cheers, gear and Fans all stay.
   - It gives ×2 Cheers, a higher Fans multiplier, a gear level cap 5 higher (5 → 25), 1-3 new gear pieces, a fuller crowd pit, a new backdrop, and a "Moving Day" moment where your whole rig powers up in the new room.
   - Gear levels now run 1-25. Higher levels raise a visual tier (beams, emitter rates, light brightness) but never add parts.
   - New Meter rules: `Meter.MaxGainMult`, `Meter.MinGapBeats`, and no meter gain while armed or in a drop.
   - The drop payout and its Fans are now paid at the drop's END (the board's payout beat), with a Perfect Drop bonus.
   - New Analytics events `VenueReady` and `CapReached`.
   - Worst case re-checked: 526 / 700 parts; lights capped at 60 on High and 10 on Low.
4. **Names.**
   - The board's Cash = Cheers, BIG DROP = Headline Drop, fans = Fans.
   - One gear list: the 11 revision-1 ids with the designer's display names where they overlap (mapping in Config).
   - The Quick Buy button is replaced by the designer's in-world hologram plus `HoloTagButton`. It also left the bottom-right jump zone.
5. **Boss.** DJ VOLT, a friendly rival, appears on the LED wall during the shared Boss Set, which stays every 3 tracks. Each player gets a YOU vs DJ VOLT tug bar and a song bar. Win if your boss hits reach `clearHits`.
6. **Kept from revision 1:**
   - per-beat scoring judged by the server, and the rate limits;
   - 7 remotes, 8 booths, Max Players 8;
   - monetization design with prices TBD, no auto-tap pass;
   - kid safety and DevHooks.

   Small changes:
   - Easy timing windows until your first gear.
   - First track slower (100 BPM).
   - 3 new settings (cameraKick, sfxVolume, beatHelper).
   - reducedMotion follows the device by default.
   - Glows re-hexed to the palette.
   - One new client module, HoloShop (28 scripts).

## Core Concept
Up to 8 players stand behind DJ decks in a row of booths on one neon club stage after dark, under one giant shared LED wall.

**The beat.** You tap anywhere on the screen in time with the server's DJ set. A ring closes around your DJ on every beat. On-beat taps:
- earn Cheers;
- build a combo, which grows a magenta-ultraviolet aura around your avatar;
- fill your HYPE bar.

**Your drop.** When the HYPE bar is full, a riser builds over the next bar. Then comes the hush: 0.4 s of near silence and one white spotlight on you. Then your booth DROPS: lasers, sparks, confetti and the crowd jumping. It pays Cheers plus Fans.

**The shared drop.** Every on-beat tap from every player also fills one shared Crowd meter on the LED wall. When it fills, the whole stage gets a HEADLINE DROP.

**Gear.** Cheers buy stage gear. Each piece is a voxel model that drops onto your booth on a cable and joins the show.

**Venues.** Fans open the next venue: Garage → Club → Festival → Stadium → Space Stage. You keep every piece of gear, so your stage only ever gets louder, right next to everyone else's.

**Why this angle.** Roblox clickers pay per click. Here pay comes per beat, so spam fizzles and auto-clickers cannot break the economy. Roblox rhythm games are mostly solo or 1v1 lane charts. This is a single-button, co-op crowd game with an incremental economy you can see on stage. Afterglow rides the glow-and-lights trend in the visuals only (see Originality).

## Originality Check
Searches (`apis.roblox.com/search-api/omni-search`):
- Revision 1: "DROP", "rhythm clicker", "DJ simulator", "beat drop", "hype clicker", "concert simulator", "DJ tycoon", "drop the beat", "bass drop", "hype drop", "crowd hype stage", "hype DJ", "beat drop DJ".
- 2026-10-21, for the Afterglow nouns: "phonk aura DJ", "neon club DJ", "DJ battle rival".

None returned a game with a beat-timed clicker plus a shared drop. The new searches show a dense metadata cluster around "phonk" and "aura" made of towers, obbies and click-farms ([🔥AURA] Phonk Edit Tower, +1 Aura Phonk towers, Phonk Slap, Click to Aura Farm). They also show a "battle" cluster: Aura Dance Battles, +1 Dance Battle Evolution, Beat Battle, Funky Friday.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Funky Friday (2.0B visits, ~2.1K online, 1.98M upvotes) | FNF-style 4-lane arrow charts, 1v1 battles | One button, tap anywhere on the beat; no note charts; the rival is a friendly computer DJ on a shared wall, not a player opponent; co-op shared drop; gear you can see | Never "Friday", "FNF", "battle", "vs" or "arrows"; icon is a voxel DJ under lasers, not two singers | A row of 8 booths facing one crowd under a shared LED wall, not paired battle pads |
| [🔥AURA] Phonk Edit Tower 🎶 (~5.9K online, 262K upvotes) | Tower obby with phonk music and aura cosmetics | No climbing, no obstacles; the aura is a combo light, not a purchase or a rank | Never "aura", "phonk", "edit", "mog" or "tower" in title, description or keywords; "glow" and "light show" instead | Locked-camera stage booth, not a vertical tower |
| [🎃] +1 Aura Per Click (113M visits, ~2.7K online) | Click for aura, treadmills, rebirth | Clicks pay only on the beat (spam fizzles); no rebirth: venues keep everything and the upgrades are the visuals | Never "+1", "per click" or "aura" | Stage booth, not an open treadmill or obby map |
| Phonk Clicker 🎵 (~100 online) | Click for cash, upgrades, rebirth; Lucky Blocks unlock tracks | Timing is the skill; no Lucky Blocks and no randomness of any kind; one shared server set | Never "phonk" or "clicker" in the title | 3D stage show, not a single click button |
| BEAT BOUNCE 🎶 (531M visits, ~2.6K online) | Geometry-Dash tap-to-jump over obstacles, level editor | No platforming, obstacles or death; no editor | Not "geometry dash", "levels" or "dash" | No course; a stationary booth and a crowd |
| [UPD] Aura Dance Battles 🔥 (~5.2K online) / +1 Dance Battle Evolution (~7.5K online) | Dance battles between players, aura voting | No player-vs-player, no voting on players; DJ VOLT is a scripted friendly rival everyone plays against together | No "battle", "aura", "dance-off" or "vs" | Booth row, not a battle ring |

Concert showcases (Concert Stage V3/V5, Create a CONCERT, DJ Starlight Stadium Stage, DJ Nexus World Festival, Sound System Simulator, ♬DJ club) are stage props or roleplay with no beat loop. Ours is the beat loop.

Metadata (title final):
- Title: HYPE DROP.
- Description line 1: "Tap on the beat to hype the crowd. Fill the meter and the beat DROPS, and every upgrade adds lasers, sparks and screens to your stage."
- Keywords: rhythm, DJ, beat drop, stage, concert, tap, music, co-op, light show.
- Icon: a voxel DJ with arms up behind a glowing deck in magenta and cyan light, laser fan, the HYPE ring around him.
- Thumbnail: a dim garage booth on the left against a full Space Stage light show on the right.
- Never in any metadata field: aura, phonk, edit, mog, battle, vs, tower, dropper.

Verdict: PASS. No listed hit shares our loop (per-beat pay, a personal drop plus a shared headline drop, gear you can see). The Afterglow look borrows the trend's colours only, never its words, so metadata and place structure stay apart from the phonk/aura and battle clusters.

## Content Label
Minimal. What we will not put in:
- **Blood or violence:** none. No Health changes, no weapons. Pyro Cannons fire spark columns and a warm glow; nothing burns or hurts.
- **Fear:** none. The club is at night, but the ambient light is always readable (the LightFloor below). The hush is 0.4 s of quiet before a celebration, never darkness: the booth dims to 40% and a spotlight lights the DJ.
- **Gambling look:** none. No wheels, reels, crates, lucky blocks, reveal delays or odds. The aura is a combo light, never bought or rolled. Gear is bought by name at a shown price. The payout is a chord and applause, never a coin cascade.
- **Romance:** none.
- **Crude humour:** none. DJ VOLT is a friendly robot DJ who grins and bows. No mocking, no "mog", no rating of players.
- **Club venue:** an all-ages dance venue: no bar, drinks, bottles or smoking. Fog is stage fog.
- **Music:** instrumental only, from Roblox's licensed music library, with no vocal samples at all (no lyric risk).
- **Free-form text or drawing:** none. There is no TextBox anywhere. Booth names are the Roblox DisplayName set by the server. Chat is TextChatService only. Glows are picked from a list.
- **Media feed with rewards:** none.

Photosensitivity (required, not a questionnaire item):
- No light or UI brightness change faster than `Fx.MaxFlashHz` (3 Hz).
- Laser sweeps at most `Fx.MaxSweepHz` (2.5 per second).
- No full-screen white or saturated red flash. Strobes do not exist.
- Beat pulses halve above `Motion.BeatHalveAboveBpm` (150).
- The hush is one 0.1 s dim and one restore per drop.
- Reduced Motion is a setting that follows the device by default.

PolicyService descriptors Aiden declares: none. There are no paid random items and no trading, so there is no PolicyGate. If either is ever added, a fail-closed PolicyGate comes first.

## Kit Composition
Base: none. The petsim kit is built around eggs (paid random items), pets and trading. It carries a custom trade chat (Free-Form risk), its own ProcessReceipt and the PROFILE_KEY trap. A rhythm clicker would delete almost all of it and inherit its hazards for nothing. `hardened/` is still unbuilt either way.

Reused studio code (not a kit, read-only from `T-Interactive/games/giant-pumpkin/src-mirror/`):
- `RateLimiter` and `DayMath`: verbatim.
- `PlayerData` port: replace the field lists; keep the session lock, withRetry, autosave, BindToClose, the Memory store in Studio, migrations, the reconcile that refuses fractional numbers, `saveNow` and the dev ops.
- `MonetizationService` port: the one ProcessReceipt, receipt ledger, pass cache and `Price_<Key>` attributes.
- `Analytics` port: new funnel steps and events.
- Client `ButtonFeel` and `Sfx` ports: pooled 2D sounds, verified ids only, 0 means silent.

Rewritten: none (no kit).

Hazards to avoid (kit-hazards.md):
- **Second `ProcessReceipt`:** exactly one assignment, in `MonetizationService.init`.
- **Custom trade or chat channel:** none.
- **Client-grant trap:** nothing runs on PromptPurchaseFinished except closing UI.
- **PROFILE_KEY lesson:** `Data.StoreName` never changes after launch.
- **Unauthorized audio:** every music and SFX id must be in the game's `content/assets.json` `verified`, proven with `ContentProvider:PreloadAsync` → `AssetFetchStatus.Success` in this game's own place. Unverified rows stay 0 and silent.
- **`Permissions.UsePermissions`:** not applicable (no admin suite).

## Retention Design
- **First 60 s (bounce):**
  - **0:00 Spawn.** You spawn behind your deck in a dim purple garage: string bulbs breathing on the beat, a folding table, 4 friends in the pit. The camera eases in from the garage door (`Camera.IntroSeconds` 1.5 s; Reduced Motion cuts straight in). The 100 BPM Warm-Up plays.
  - **What is on screen.** Only the HYPE bar, the goal chip ("Next: First drop" / "Tap on the beat") and the beat ring around your DJ, with "TAP" inside it and approach rings closing on every beat. Desktop also shows the chip "SPACE or CLICK on the beat".
  - **Easy windows.** Until your first gear you are judged on `Rhythm.Windows.Easy`, ±0.18 s for a Good.
  - **0:03 First tap.** It pops PERFECT in gold, the ring snaps, the friends nod and Cheers appear. After 8 good taps "TAP" fades for good (`Tutorial.TapHintGoodTaps`).
  - **About 0:08 Combo x2.** The aura appears as a faint glow.
  - **0:12-0:18 First drop.** The first meter fills twice as fast (`Meter.FirstDropMult`). Riser, hush and spotlight, then the DROP: confetti popper, the friends jump, camera punch.
  - **The Taste.** Every gear piece flashes in as a hologram for 8 beats.
  - **Payout at the drop's end:** "+n 👏 +n 👥", with a chord and applause.
  - **0:25-0:40 First gear.** Once Cheers reach half its price, the dashed Light Bar hologram appears on the truss with its tag. At 50 Cheers the tag turns gold, "Light Bar · TAP TO ADD · 50". One tap: it drops in on a cable, clunks and does a test sweep. The goal moves to the Fog Machine.
  - **About 0:50.** Second drop, now with a light sweep.
- **Visible progress every 30 s:**
  - Cheers tick on every hit.
  - Combo steps (x2/x3/x4) grow the aura in three sizes.
  - A personal drop every 20-40 s early, and every 10-20 s once meter gear is high (`Meter.MaxGainMult`). Each pays Cheers and Fans.
  - The Fans counter and the venue bar move on every drop and never go backward.
  - The shared Crowd meter: a headline drop about every 70-110 s.
  - The goal chip always names the next thing and turns gold when it is affordable.
  - Gear purchases target one every 30-90 s at the start of each venue, stretching to about 3-4 minutes near the venue's level cap. By then the venue bar is the goal chip. Booking doubles Cheers and lifts the cap by 5, so the first minutes in every new venue are a shopping spree (target 3-6 buys in 2 minutes).
  - Every gear level raises a visible tier at levels 1/5/10/15/20.
  - The crowd pit fills (1 fan per 2 gear levels, up to 18).
  - A DJ VOLT Boss Set every 3 tracks (about 4 minutes).
- **D1 return reasons:**
  - Nothing is ever lost: your stage is exactly as loud as you left it.
  - Fan Mail: offline Cheers from passive gear (LED Wall, Jumbotrons) at `FanMail.OfflineFraction` of the online rate, capped at 8 h, paid on join with a card.
  - Gig Days streak: your first headline drop of each day advances a 7-day ladder (`Content.StreakDays`). Day 3 unlocks the Sunset glow and day 7 the Aurora glow.
  - Today's Request Track: one set track pays ×1.5 for everyone that day.
  - The venue bar: "1,840 / 2,500 👥".
- **Weekly live-ops slot:** Saturday 16:00 UTC (Home traffic peaks on Saturday).
  - A "Weekend Headliner" `Content.Tracks` boss row with a guest rival from a `Content.Rivals` row, live from `availableFrom` (Sat 16:00) to `availableUntil` (Mon 00:00), takes every second boss slot.
  - Beating it unlocks a limited `Content.Glows` row.
  - Always config rows, never a new system.

## Core Loop
1. **Tap on the beat.**
   - `Rhythm_TapBatch` sends tap times.
   - The server bounds each time, scores only the first tap per beat, judges with your difficulty window, and treats a tap on a rest beat as a miss.
   - Feeling: in the groove.
2. **Feedback.**
   - The client predicts PERFECT, GOOD or off-beat at once with the shared `RhythmMath`. The ring snaps gold, flashes white, or wobbles with grey sparks.
   - The server's verdict lands about 0.2 s later in attributes.
3. **Climb.**
   - Combo, aura, HYPE bar and Cheers (`perHit`) climb.
   - Every hit also feeds the server's Crowd meter.
4. **Your drop.**
   - When the meter is full, the drop is scheduled on the first bar at least 4 beats ahead.
   - Riser, then the hush (0.4 s), then the DROP: hits pay at least ×3 for 8 to 16 beats.
   - At the drop's end the server pays the burst (×2 for a Perfect on the downbeat) and Fans, based on the hits it counted during the drop.
   - Feeling: payoff.
5. **Buy gear.**
   - Tap the hologram tag or use the Gear panel. `Gear_Buy` sends an index.
   - The server checks venue unlocked, level below the venue's cap, and cheers ≥ cost.
   - The gear lands on the next downbeat.
   - Feeling: my show is growing.
6. **Headline drop.**
   - The Crowd meter fills. Everyone gets a riser and hush, and the drop lands on the next 16-beat phrase (or the track's own drop, if one is close).
   - The camera eases to the lineup.
   - Contributors earn a co-op bonus and Fans.
   - Feeling: we did it together.
7. **DJ VOLT Boss Set** every 3 tracks.
   - A faster patterned track; rests must not be tapped.
   - Your tug bar against VOLT's pace.
   - Win at `clearHits`: Cheers, Fans and a trophy.
   - Feeling: mastery.
8. **Book the next venue.**
   - Requires Fans ≥ next `fansRequired` and every unlocked gear on stage. `Venue_Book`, no payload.
   - Everything is kept. Your rig powers up in the new room.
   - ×2 Cheers, cap +5, new gear holograms appear.
   - Feeling: status, and the screen gets louder.

## Service Architecture
28 scripts.
```
ServerScriptService
  Main (Script)
  Services (Folder)
    PlayerSchema (ModuleScript)     PlayerData (ModuleScript)      RateLimiter (ModuleScript)
    Analytics (ModuleScript)        SetService (ModuleScript)      RhythmService (ModuleScript)
    StageService (ModuleScript)     ProgressionService (ModuleScript)
    MonetizationService (ModuleScript)
ReplicatedStorage
  Shared (Folder)
    Config (Folder): Balance, Content, Products (ModuleScripts)
    RhythmMath (ModuleScript)       DayMath (ModuleScript)
  Remotes (Folder, made at edit time): Rhythm_TapBatch, Gear_Buy, Venue_Book, Settings_Set,
    Style_SelectGlow, Boost_Use, Ui_Notify (7 RemoteEvents)
  Assets (Folder)
    GearPreview (Folder of 11 Models, same parts as the gear templates; holograms, Taste, panel icons)
    Fx (Folder of 12 templates: TapSpark, FizzleSpark, AuraWisp, Confetti, PyroBurst, PyroGlow,
        FogPuff, LaserBeams, LightCones, HologramShimmer, GearLand, HeadlineBurst)
ServerStorage
  Templates (Folder): Gear (11 Models), Venues (5 Models)
  DevHooks (BindableFunction, created by Main only when RunService:IsStudio())
SoundService
  DropMusic (Sound, Looped false, Volume 0.8) with BuildFilter (EqualizerSoundEffect, Enabled false)
  BeatClick (Sound, SoundId = Balance.Audio.BeatClickContent)
  CrowdBed (Sound, Looped true, SoundId set at runtime from Balance.Audio.Sfx.CrowdBed; 0 = silent)
Lighting
  NightSky (Sky), Atmosphere, StageBloom (BloomEffect), VenueGrade (ColorCorrectionEffect)
StarterPlayer.StarterPlayerScripts
  DropClient (LocalScript)
  Client (Folder of ModuleScripts): ClientState, BeatInput, MusicSync, CameraRig, StageFx, CrowdFx,
    HoloShop, Hud, Panels, Notify, ButtonFeel, Sfx
StarterGui
  TapGui (ScreenGui): TapZone (TextButton)
  DropGui (ScreenGui): Hud, panels, cards (UI Brief)
Workspace
  Map (Folder): Arena, Wings, Booths (Booth1..Booth8)
```

### Scripts Detail
**Main (Script) — ServerScriptService.Main**
- **Purpose:** boot and the player lifecycle.
- **Boot asserts:**
  - Every `Content.Tracks` row satisfies `Rhythm.Windows.Easy.good < 30 / bpm` and `Rhythm.Windows[row.difficulty].good < 30 / bpm`.
  - `Balance.Data.StoreName == "HypeDropPlayer_v1"`.
  - The 7 remotes exist.
  - `ServerStorage.Templates.Gear.<id>` exists for every gear row, with BasePart count ≤ `row.parts`.
  - `ServerStorage.Templates.Venues.<id>` exists for every venue row, with ≤ 6 BaseParts.
  - The 12 `Assets.Fx` names and Booth1..Booth8 exist.
  - Every `Content.Venues.gradeTint` has luma ≥ `LightFloor.MinTintLuma`.
  - `gearCost(row, lastVenue.levelCap − 1) < Economy.CheersCap` for every row.
  - `Content.Rivals` pixel rows are 12 × 12 with known letters.
- **Studio only:** run `lightFloor()` and `warn` on the first failure.
- Sets `StarterGui.ScreenOrientation` to LandscapeSensor.
- **Init order:** PlayerData.init → Analytics → StageService.init → SetService.init → RhythmService.init → ProgressionService.init → MonetizationService.init.
- **Join** (PlayerAdded, then iterate existing players):
  - leaderstats: IntValue `Cheers`, IntValue `Venue`.
  - StageService.assignBooth; CharacterAdded → StageService.placeAtDeck.
  - task.spawn joinData, each step through safeCall:
    1. PlayerData.load (failSession on throw)
    2. markReady
    3. MonetizationService.onJoin
    4. ProgressionService.onJoin (fan mail, streak, glows, settings, Fans, LevelCap, VenueReady)
    5. StageService.applyProfile (venue skin, gear models with Level, glow, fans)
    6. RhythmService.onJoin
    7. Analytics step Spawn
- **Leave:** RateLimiter.clear → RhythmService.clear → ProgressionService.clear (lastSeen, playSeconds) → MonetizationService.clear → StageService.clear → PlayerData.release last.
- **`lightFloor()`:** returns "ok" or the first failing check. Checks:
  - `Lighting.Brightness ≥ LightFloor.MinBrightness`;
  - luma(Ambient) ≥ `MinAmbientLuma` and luma(OutdoorAmbient) ≥ `MinOutdoorLuma`, where luma = 0.2126 R + 0.7152 G + 0.0722 B on 0..1 channels;
  - ExposureCompensation within [`MinExposure`, `MaxExposure`];
  - `VenueGrade.Brightness ≥ 0` and `Contrast ≤ MaxGradeContrast`;
  - `StageBloom.Threshold ≥ MinBloomThreshold`;
  - `Atmosphere.Density ≤ MaxAtmosphereDensity`;
  - every `Booth<i>.AnchorRoot.FillAtt.FrontFill` Enabled with Brightness ≥ `MinFillBrightness`;
  - every Garage backdrop light Enabled.
- **DevHooks ops** (Studio only; each returns a short string):
  - Window(name, "slot"|"normal"), AutoGroove(name, bool), Snapshot(name), FillCrowd(), Track(trackId): forwarded to RhythmService.dev or SetService.dev.
  - Cheers(name, n), Fans(name, n), Gear(name, gearId, level), Venue(name, n): Studio grants through ProgressionService.dev. Gear clamps to the cap; Venue keeps gear.
  - Showcase(bool): every booth gets every gear at level 25 and the Space skin, for the perf and part-count test.
  - MathCheck(): RhythmMath self-tests; "ok <n>" or the first failure.
  - LightFloor(): `lightFloor()`.
  - Rejoin(name, seedJson?), Seed, SaveNow, PeekStore, FailNext: forwarded to PlayerData.dev.
  - Receipt(name, key, purchaseId), PassGrant(name, key): MonetizationService.dev.
  - Analytics Log.

**PlayerSchema (ModuleScript) — ServerScriptService.Services.PlayerSchema** (the foreman.json dataSchemaFile)
- `SCHEMA_VERSION = 1`, `DEFAULTS` (Player Data), `MIGRATIONS = {}`, `export type Profile`. Requires nothing.

**PlayerData (ModuleScript) — ServerScriptService.Services.PlayerData** (Giant Pumpkin port)
- Field lists:
  - `SET_FIELDS = { glowsOwned = true }`;
  - `WHOLE_MAP_FIELDS = { gear = true }`;
  - nested tables (stats, settings, streak, boosts) merge field by field.
- Public: init, load, failSession, markReady, update, get, today, canWrite, saveNow, release, dev. It publishes `DataState`.
- Depends on: PlayerSchema, Balance, Content.Messages, DayMath, `Remotes.Ui_Notify`.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter**: verbatim. `allow(player, key)`, `clear(player)`; keys are remote names, gaps from `Balance.RemoteCooldowns`.

**Analytics (ModuleScript) — ServerScriptService.Services.Analytics** (port)
- **Funnel steps** (fixed forever): 1 Spawn, 2 FirstHit, 3 FirstDrop, 4 FirstGear, 5 SecondGear, 6 FirstHeadline, 7 FirstVenue.
- **Economy events**, two currencies:
  - Cheers: sources Hit, Drop, Headline, Boss, FanMail, Streak; sink Gear.
  - Fans: sources Drop, Headline, Boss; no sinks, ever.
- **Custom events:**
  - BossClear (venue), BossLost (venue);
  - VenueReady (venue, playSeconds), VenueBooked (venue, playSeconds);
  - CapReached (venue, playSeconds): every unlocked gear is at the venue cap, the start of a stall;
  - CalibrationApplied.
- VenueReady vs CapReached vs VenueBooked is the alignment metric of a no-reset economy, for economy-designer in Phase 3.
- In Studio, writes a ring buffer of `Analytics.StudioLogSize` lines.

**SetService (ModuleScript) — ServerScriptService.Services.SetService**
- **Purpose:** the server's DJ set, the shared Crowd meter and the Boss Set.
- **Beat clock:** beat k of the current track is at `TrackStartTime + k × 60/bpm` (`workspace:GetServerTimeNow()` time base).
- **Key functions:**
  - `init()`.
  - `startTrack(rowIndex)`: `TrackStartTime = now + (Set.BossGapSeconds for boss rows, else Set.GapSeconds)`; SetState "Gap", then "Playing" at TrackStartTime. Publishes track attributes, including `TrackRival` and `TrackClearHits`.
  - `nextRow()`: set rows in order. After every `Set.BossEveryTracks` set tracks, the next active boss row. Rows outside `availableFrom/Until` are skipped.
  - `onHeartbeat()`: computes the current beat from time, never from a counter, so a hitch catches up beat by beat. Calls `RhythmService.onBeat(k)` once per crossed beat. At `lengthBeats` it calls `RhythmService.onTrackEnd(row)` and starts the next track.
  - `addCrowd(n)`.
  - `armHeadline()`:
    - The earliest beat b ≥ k + `Headline.CountdownBeats` in `row.musicDrops` with b − (k + CountdownBeats) ≤ `Headline.MusicDropWindowBeats`.
    - Otherwise the next multiple of `Headline.PhraseBeats` at least CountdownBeats ahead.
    - If fewer than `Headline.MinBeats` beats would remain, carry to beat `Headline.CarryStartBeat` of the next track.
  - `startHeadline()` / `endHeadline()`.
  - `crowdTarget()` = `Headline.BaseTarget + Headline.PerPlayerTarget × activePlayers` (active = tapped within `Rhythm.ActiveWindowSeconds`), fixed when a build starts.
  - `dailyRequestRow()`: (`DayMath` today % number of set rows) + 1.
  - `dev(op, ...)`: Track, FillCrowd.
- Publishes the ReplicatedStorage attributes (Data Flow).
- Depends on: Balance, Content, DayMath, RhythmService (lazy require), Analytics.

**RhythmService (ModuleScript) — ServerScriptService.Services.RhythmService**
- **Purpose:** scoring and all per-player rhythm state.
- **In-memory state per player:** lastTapTime, lastScoredSlot, combo, missedRun, meter (0..`Meter.Max`), dropArmed, dropStart/dropEnd beats, lastDropEnd, dropHits, dropPerfectDownbeat, cheersCarry (fraction), recentTaps (1 s window), headlineHits, bossHits, lastActiveAt, devWindow, autoGroove.
- **`onTapBatch(player, taps)`:** the handler; validation in Data Flow.
- **`scoreTap(player, t)`:**
  - tAdj = t − offsetSeconds(settings.audioOffset); k = slotOf; first tap per slot only.
  - A pattern rest is a miss (ignored while `tutorialStep < Tutorial.DoneStep`).
  - Judge with `RhythmMath.windows(difficulty)`: difficulty is "Easy" while `tutorialStep < Tutorial.DoneStep`, else the row's.
  - **Hit:**
    - combo +1;
    - meter + gain, unless armed, in a drop, or in a boss row with `tutorialStep ≥ 2`;
    - `credit(perHit)`, `SetService.addCrowd(1)`, stats;
    - dropHits +1 inside [dropStart, dropEnd); dropPerfectDownbeat when k == dropStart and Perfect;
    - bossHits +1 in a boss row; headlineHits +1.
  - **Miss:** combo 0, meter − `Meter.LossPerMiss` (never below 0).
- **`onBeat(k)`:**
  - **Per active player:**
    - Slot k − `Rhythm.ScoreLagBeats` closes. A tap beat with no scored tap gives missedRun +1; missedRun ≥ `Rhythm.ComboGraceBeats` sets combo 0.
    - Passive income: `credit(passivePerBeat)`.
  - **Drop scheduling:**
    - When the meter reaches Max, not armed, not in a drop, k ≥ lastDropEnd + `Meter.MinGapBeats`, and not a boss row (unless tutorialStep < 2): armed.
    - start = `nextBar(k + Meter.RiserBeats)`; end = start + `RhythmMath.dropBeats(sums)`.
    - If end would pass the track end, carry: start = beat `Meter.CarryStartBeat` of the next track.
    - Sets booth DropStartBeat/DropEndBeat immediately, so clients get at least 4 beats for the riser and the hush.
  - **At drop start:** meter 0, stats.drops +1, tutorial 1→2, Analytics FirstDrop.
  - **At drop end, the payout:**
    - Cheers burst = `perHitBase × Meter.DropBurstHits × (dropPerfectDownbeat and Meter.PerfectDropBurstMult or 1)`;
    - Fans = `RhythmMath.fansForDrop(venueRow, dropHits)`;
    - one update; Ui_Notify DropPayout(cheers, fans, perfect 0/1); lastDropEnd = k; dropHits 0.
  - **AutoGroove (Studio):** scores a Perfect at `beatTime(k)` for every tap beat through `scoreTap`.
- **`onTrackEnd(row)`:**
  - Boss rows:
    - Win: bossHits ≥ row.clearHits pays `perHitBase × row.rewardHits` Cheers and `venue.fanMult × row.fansReward` Fans, stats.bossClears +1, `ProgressionService.onBossClear`, Ui_Notify BossCleared, Analytics BossClear.
    - Loss: 1 ≤ bossHits < clearHits sends Ui_Notify BossLost and Analytics BossLost.
  - Resets bossHits.
- **`onHeadlineStart(contributors)`:** each player with `headlineHits ≥ Headline.MinHits` gets:
  - Cheers: `perHitBase × Headline.BonusHits × coop`, where coop = `min(Headline.CoopMax, 1 + Headline.CoopStep × (n − 1))`;
  - Fans: `venue.fanMult × Fans.PerHeadline × coop` (floored);
  - `ProgressionService.onHeadline(player)`.
  - Resets headlineHits.
- **`credit(player, amount, source)`:** carry += amount; whole = floor(carry). A single `PlayerData.update` adds whole to cheers (clamped at `Economy.CheersCap`) and lifetimeEarned.
- **`creditFans(player, n, source)`:** integer add to fans in the same kind of update, then `ProgressionService.refreshVenueReady(player)`.
- **`useHypeShot(player)`:** meter = `Meter.Max` (arms on the next beat under the normal rules).
- `publish(player)`: once per batch or beat change. `onJoin`, `clear`, `dev`.
- **Writes:** tutorialStep 0→1 (first hit) and 1→2 (first drop); booth attributes DropStartBeat, DropEndBeat and Combo (sole writer).
- **Depends on:** PlayerData, RateLimiter, RhythmMath, SetService, StageService (booth lookup), ProgressionService (lazy), MonetizationService.ownsPass (lazy), Analytics, Balance, Content.

**StageService (ModuleScript) — ServerScriptService.Services.StageService**
- **Purpose:** booths and everything physical on them.
- **Key functions:**
  - `assignBooth(player)`: `Stage.AssignOrder`; none free gives BoothIndex 0 plus the StageFull toast.
  - `placeAtDeck(player, character)`: pivot the root to `DeckSpot.CFrame + (0, Stage.RootHeightOffset, 0)`, anchor HumanoidRootPart, WalkSpeed 0, UseJumpPower true, JumpPower 0.
  - `applyProfile(player)`.
  - `applyGear(player, gearId, level, spawnBeat)`:
    - First level: clone `Templates.Gear.<id>` into `Booth<i>.Gear` at `AnchorRoot.Anchor_<id>.WorldCFrame`.
    - Every level: sets model attributes `Level` and `SpawnBeat` (SpawnBeat only on the first level).
    - The part count never changes after the clone.
  - `applyVenue(player, venue, swapBeat)`:
    - Swaps `Backdrop` for `Templates.Venues.<id>` at pivot (cx, 4, −42); the backdrop gets attribute `VenueId`.
    - Sets booth `Venue` and `SwapBeat`, then `setFans` and `writeNamePlate`.
    - Gear is untouched.
  - `applyGlow(player)`: recolours DeckLights and GlowStrip.
  - `setFans(player)`: FansVisible = min(`Stage.FansMax`, venue.pitBase + floor(total gear levels / `Stage.LevelsPerFan`)); hidden fans get Transparency 1.
  - `writeNamePlate`: DisplayName, venue name, "👥 <Fans>", "🏆 <bossClears>".
  - `clear(player)`: destroy gear; Garage backdrop; nameplate "OPEN"; fans back to the Garage pitBase.
  - `dev("Showcase", bool)`.
- **Sole writer** of booth attributes OwnerUserId, Venue, SwapBeat, FansVisible, Glow.
- **Depends on:** Balance, Content, PlayerData.get, Templates.

**ProgressionService (ModuleScript) — ServerScriptService.Services.ProgressionService**
- **Purpose:** everything you spend or unlock.
- **Handlers:** Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow and Boost_Use (Data Flow).
- **`refreshVenueReady(player)`:**
  - Sets attribute `VenueReady` = `RhythmMath.venueReady(fans, venue, gear)`.
  - On a false → true edge: Ui_Notify VenueReady (once per venue per session) and Analytics VenueReady.
  - Also sets `LevelCap`. Fires Analytics CapReached once per venue when every unlocked gear row is at the cap.
- **`onJoin(player)`:**
  - Fan mail when away ≥ `FanMail.MinAwaySeconds`.
  - Glow unlock checks.
  - Publishes settings, glows, boosts, venue, Fans, LevelCap, VenueReady.
  - Starts the play-time clock.
- **`onHeadline(player)`:** Gig Days streak through `DayMath`, once per day.
- **`onBossClear(player)`:** glow unlocks.
- **`clear(player)`:** lastSeen = os.time(); stats.playSeconds += session seconds.
- `dev`.
- **Writes:** tutorialStep 2→3 on the first gear bought (`Tutorial.DoneStep`).
- **Depends on:** PlayerData, RateLimiter, RhythmMath, StageService, RhythmService (useHypeShot), SetService (addCrowd, state), MonetizationService.ownsPass, Analytics, Balance, Content.

**MonetizationService (ModuleScript) — ServerScriptService.Services.MonetizationService** (port)
- The only `MarketplaceService.ProcessReceipt` assignment in the place.
- Dev products: HypeShot → `boosts.hypeShots + 1`; CrowdPush → `boosts.crowdPushes + 1`. Each grant and its ledger entry land in one update, then saveNow.
- Passes: DoubleCheers, VipBooth (ownsPass cache, `Pass_<Key>` attributes). A VipBooth purchase adds the Gold glow.
- Publishes `Price_<Key>` attributes; rows with id 0 are hidden. `dev(Receipt, PassGrant)`.

**Balance / Content / Products (ModuleScripts) — ReplicatedStorage.Shared.Config.\***: frozen tables (Config section).

**RhythmMath (ModuleScript) — ReplicatedStorage.Shared.RhythmMath**
- Pure; requires only Balance and Content. Client prediction and server authority run the same code.
- **Timing:**
  - `period(bpm)` = 60/bpm; `beatTime(start, bpm, k)` = start + k·period; `slotOf(t, start, bpm)` = floor((t − start)/period + 0.5).
  - `isTapBeat(pattern, k)`: the character at (k mod #pattern) + 1 is "1".
  - `windows(difficulty)` → perfect, good from `Rhythm.Windows`.
  - `judge(absDt, perfectW, goodW)` → "Perfect" | "Good" | "Miss".
  - `nextBar(k)`, `nextPhrase(k, lead)`.
- **Combo:**
  - `comboTier(combo)` → index into `Content.ComboTiers`; `comboMult(combo)` = that row's mult.
- **Gear:**
  - `sums(gearLevels)` → {hit, passive, meter, drop, length}, each Σ perLevel × level.
  - `levelTier(level)`: count of `Fx.LevelTierAt` entries ≤ level (1..5).
  - `gearCost(row, level)` = floor(row.baseCost × row.costGrowth ^ level).
- **Pay:**
  - `perHitBase(sums, venueRow, hasDoubleCheers, isRequestTrack)` = `(Economy.BaseCheersPerHit + sums.hit) × venueRow.mult × (Economy.DoubleCheersMult or 1) × (Economy.RequestTrackMult or 1)`.
  - `perHit(base, judgement, combo, inDrop, sums, inHeadline)` = base × (`Economy.PerfectMult` or `Economy.GoodMult`) × comboMult × min(`Economy.MaxStackMult`, (inDrop and `Meter.DropBaseMult` + sums.drop or 1) × (inHeadline and `Headline.Mult` or 1)).
  - `passivePerBeat(sums, venueRow, hasDoubleCheers)` = sums.passive × venueRow.mult × pass mult.
- **Meter and drops:**
  - `meterGain(judgement, sums, firstDropPending)` = floor((`Meter.PerPerfect` or `Meter.PerGood`) × min(`Meter.MaxGainMult`, 1 + sums.meter) × (`Meter.FirstDropMult` or 1)).
  - `dropBeats(sums)` = min(`Meter.MaxDropBeats`, `Meter.DropBeats` + floor(sums.length)).
  - `fansForDrop(venueRow, dropHits)` = floor(venueRow.fanMult × (`Fans.PerDrop` + `Fans.PerDropHit` × dropHits)).
- **Venues:** `venueReady(fans, venue, gearLevels)` = venue < #Content.Venues, fans ≥ Content.Venues[venue + 1].fansRequired, and every gear row with venueMin ≤ venue has a level ≥ 1.
- **Boss:** `tugPosition(bossHits, clearHits, tapBeatsElapsed, totalTapBeats)` = clamp(0.5 + (bossHits − clearHits × tapBeatsElapsed / totalTapBeats) / (2 × `Boss.TugSpanHits`), 0, 1).
- **Other:**
  - `offsetSeconds(index)` = (index − `Calibration.OffsetCenterIndex`) × `Calibration.OffsetStepMs` / 1000.
  - `fanMail(passivePerBeat, awaySeconds)` = floor(passivePerBeat × `FanMail.BeatsPerHour` × `FanMail.OfflineFraction` × min(away, `FanMail.CapSeconds`) / 3600).
  - `formatNumber(n)`: thousands separators below 100,000, then `Ui.NumberSuffixes` with one decimal.
  - `selfTest()`: the count of passed cases or the first failure (DevHooks MathCheck).

**DayMath (ModuleScript) — ReplicatedStorage.Shared.DayMath**: verbatim from Giant Pumpkin.

**DropClient (LocalScript) — StarterPlayer.StarterPlayerScripts.DropClient**
- Boots the Client modules in order: ClientState → Sfx → MusicSync → CameraRig → CrowdFx → StageFx → HoloShop → Hud → Panels → Notify → BeatInput.
- Disables the PlayerModule controls (`GetControls():Disable()`) and sets `GuiService.TouchControlsEnabled = false`.

**ClientState (ModuleScript)**
- Caches ReplicatedStorage, player and own-booth attributes with change signals.
- `beatNow()`: the fractional beat from `GetServerTimeNow`, shifted by the player's audio offset for visuals.
- `reducedMotion()`: setting 0 follows `GuiService.ReducedMotionEnabled`; 1 Off; 2 On.
- `quality()`: Low / Mid / High, from the effects setting or `UserGameSettings().SavedQualityLevel`.

**BeatInput (ModuleScript)**
- **Input sources:**
  - `TapGui.TapZone.InputBegan` (MouseButton1, Touch);
  - the ContextActionService action "DropTap" (Space, ButtonA, ButtonR2; createTouchButton false, high priority; sinks Space so the avatar never jumps);
  - G opens the Gear panel.
- **Per tap:** t = `workspace:GetServerTimeNow()`. Predicted with RhythmMath (honouring the `DevWindow` and `Difficulty` attributes), shown through `Hud.judge`, and queued.
- **Sending:** `Rhythm_TapBatch` every `Rhythm.BatchSeconds` when the queue is non-empty, at most `Rhythm.MaxTapsPerBatch` (the rest are dropped).
- In calibration mode, taps go to `Panels.calibrateTap`.

**MusicSync (ModuleScript)**
- **Track start:** on TrackIndex/TrackStartTime, sets `DropMusic.SoundId` from the row (skipped when 0), preloads, and plays at TimePosition = `audioOffset + (now − TrackStartTime)` (waits while negative).
- **Drift:** every `Sync.CheckSeconds`. Drift ≥ `Sync.ResyncDriftSeconds` seeks; drift ≥ `Sync.NudgeDriftSeconds` sets PlaybackSpeed 1 ± `Sync.NudgeSpeed` until in sync.
- **Riser:** for `Meter.RiserBeats` before your DropStartBeat, or `Headline.CountdownBeats` before HeadlineStartBeat:
  - enables `BuildFilter`, ramping LowGain to `Sync.FilterLowGainDb` and MidGain to `Sync.FilterMidGainDb`;
  - plays `Sfx.Riser`.
- **Hush:** `Hush.Seconds` before the downbeat, DropMusic volume tweens to `Hush.MusicVolume` × the setting and `HushKick` plays.
- **Downbeat:** filter off, volume restored, `DropHit` (or `HeadlineHit`).
- **BeatClick:** plays on each beat when the beatClick setting is on, or automatically when the music has not loaded after `Sync.LoadTimeoutSeconds`.
- **Volumes:** music from `Audio.MusicVolumeSteps`; `CrowdBed` at `Audio.CrowdBedVolume` × the SFX step.

**CameraRig (ModuleScript)**
- **Base camera:** CameraType Scriptable; CFrame = `Booth<i>.CameraPoint.CFrame` × shake offset; FieldOfView `Camera.Fov`. BoothIndex 0 uses `Arena.WideShot`.
- **Intro:** from CameraPoint pushed back `Camera.IntroBackStuds` to CameraPoint over `Camera.IntroSeconds` (Motion.EaseCam style).
- **Drop punch** (if the cameraKick setting is on): FOV −`Camera.PunchFovDelta` in `Camera.PunchInSeconds`, back in `Camera.PunchOutSeconds`.
- **Pyro shake:** `Camera.ShakeStuds` for `Camera.ShakeSeconds`.
- **Headline:** ease (`Motion.EaseCam`) to WideShot (`Camera.WideFov`) for `Camera.WideShotBeats`, then back. Skipped while a panel is open or during a boss row.
- **Moving Day:** pull back `Camera.IntroBackStuds` and push in over `Camera.MovingDaySeconds`.
- **Reduced Motion:** no punch, shake or moves; headline and Moving Day become a 0.3 s cross-fade of a Night ink overlay at 50% (never white).
- The HUD never moves.
- `Camera.UseOrthographic` (false) is the switch for Roblox's announced orthographic camera; nothing depends on it.

**StageFx (ModuleScript)**
Drives every booth from ClientState beats and attributes. Each gear's look scales with `levelTier(Level)` (1..5); parts never change.

| Gear | What it does | Tier scaling |
|---|---|---|
| lightbars | Bars chase in the glow colour | Tier = `Fx.LightCones` beams enabled (1..5) |
| haze | `Fx_Haze` low fog | Rate × tier |
| speakers | Cone Size pulse each beat (`Motion.Beat`, ≤ `Motion.BeatScaleMax`); `Fx_Ripple` on drops | — |
| lasers | Beams to `LaserTarget1..6`, slow idle sweep, fan on drops (≤ `Fx.MaxSweepHz`) | Beams enabled = 1 + tier (cap 6) |
| ledpanels | `PanelGui` equaliser bars seeded per beat, so every client shows the same; burst from the centre on drops | — (rev 3.1: `reports/09-roblox-architect-rev3.1-fit.md` RB10 replaces this row) |
| sparks | `Fx.PyroBurst` on drops (`PyroGlow` under Reduced Motion) | — |
| mirrorball | Spins; sparkle rate × tier | Rate × tier |
| fireworks | Shells on drops | — |
| jumbotrons | DisplayName, combo, headshot from `GetUserThumbnailAsync` | — (rev 3.1: report 09 RB10 replaces this row) |
| hologram | Scale pulse | — |

- **Aura:**
  - For every owned booth, an `AuraWisp` clone plus a PointLight on the owner's HumanoidRootPart (client-local).
  - Strength 0..3 from booth Combo tier: tier 1 none, then tiers 2/3/4.
  - Flares on the drop downbeat.
- **Your drop, by phase:**
  - **Hush:** your booth's lights to `Hush.LightFraction` over `Hush.DimSeconds`; `AnchorRoot.HushAtt.HushSpot` Enabled at `Hush.SpotBrightness`.
  - **Downbeat:** restore; `Emit` Confetti, PyroBurst and fireworks (counts × tier × the quality scale, each burst ≤ `Fx.MaxBurstParticles`); mirror-ball sparkle; DeckLights colour cycle capped at `Fx.MaxFlashHz`; DJ `Humanoid:PlayEmote("cheer")` (own client, pcall).
  - **Payout:** at DropEndBeat.
- **DJ nod:** on each beat, the R15 Neck `C0` rotates `Motion.NodDegrees` (client-local, every other beat above `Motion.BeatHalveAboveBpm`).
- **Headline:**
  - Every client gets the hush.
  - SkyRig beams fan across the row, every booth fires its drop fx, and `Fx.HeadlineBurst` plays on the HeadlineScreen.
- **HeadlineGui:**
  - CrowdBar.
  - Boss: builds `RivalPanel` once from `Content.Rivals` pixels (144 Frames); slides it in on a boss Gap; "bows" (a `Motion.Settle` dip) on a win.
- **Gear landing:**
  - A model with SpawnBeat in the future starts `Stage.GearDropStuds` up, with a client-local Beam "cable" to the TopBeam.
  - It tweens down over `Stage.GearDropSeconds` at that beat, then `Motion.Settle`, `Fx.GearLand`, `Sfx.GearCable`, and the test effect (`Sfx.GearTest_<id>`).
- **Moving Day** (booth `SwapBeat`): roll call. Every owned gear plays its test effect, one per beat, in `Content.Gear` order.
- **Quality:**
  - **Low** (`Fx.QualityLowMax` or the setting): `Fx.ScaleLow`; full fx only on your booth; other booths drop-burst Confetti only; all lights outside your booth disabled locally except the SkyRig (≤ `Fx.MaxLightsLow`); Bloom `Fx.BloomIntensityLow`.
  - **Mid:** `Fx.ScaleMid`; full fx on `Fx.NeighbourBoothsMid` booths each side; ≤ `Fx.MaxLightsMid`.
  - **High** (≥ `Fx.QualityHighMin`): `Fx.ScaleHigh`; ≤ `Fx.MaxLightsHigh`.
- **Venue tint:** `Lighting.VenueGrade.TintColor` from your own venue row (local only).

**CrowdFx (ModuleScript)**
- Visible fans bob each frame by `workspace:BulkMoveTo` (local CFrames on anchored unions): `Motion.Float` sway, amplitude by combo tier, hands-up tilt on combo steps, jumps on drops.
- Reduced Motion: half amplitude, no jumps. Low quality animates only your booth and its neighbours.

**HoloShop (ModuleScript)** (new)
- **What it shows:** the goal-chip target gear (Goal Logic in UI Brief).
- **Hologram:** when Cheers ≥ `Ui.HologramShowFraction` × cost, a client-local clone of `Assets.GearPreview.<id>`:
  - placed at the anchor in `Booth<i>.ClientFx` as `Hologram_<id>`;
  - all parts Material ForceField, Color Ultraviolet, Transparency `Fx.HologramTransparency`; (rev 3.1 adds: every SurfaceGui in the clone Enabled false; report 09 RB16)
  - plays `Fx.HologramShimmer` and `Sfx.HologramShimmer`.
- **Tag:** projects the anchor with `Camera:WorldToViewportPoint` (on goal change, camera change or viewport resize) and places `DropGui.Hud.HoloTagButton` there. (rev 3.1: report 09 RB16 replaces the tag rule)
  - Text: "<name> · TAP TO ADD · <cost>" (gold) when affordable, else "<name> · <cheers> / <cost>".
  - Tap: affordable fires `Gear_Buy(index)`; else `Sfx.CantAfford` and a nudge.
- **The Taste:** on your first drop, clones every GearPreview at your anchors for `Fx.TasteBeats`, then destroys them. (rev 3.1: SurfaceGuis off in these clones; report 09 RB16)
- Removes the hologram when that gear lands.

**Hud / Panels / Notify / ButtonFeel / Sfx (ModuleScripts)**
- Wire the UI Brief. ButtonFeel and Sfx are ports; Sfx reads `Balance.Audio.Sfx` (0 = silent).
- **Hud:**
  - the ring (positioned on the DJ), combo, judgement, goal chip, counters, tug bar and song bar;
  - payout, headline and Moving Day cards;
  - progressive reveal.
- **Panels:** Gear, Venue, Style, Store, Settings, plus the calibration flow:
  1. `Calibration.Clicks` BeatClicks at `Calibration.Bpm`.
  2. The player taps `CalibratePad`.
  3. The first `Calibration.DiscardFirst` taps are discarded; the mean offset is rounded to the nearest index (clamped 1..41).
  4. ApplyButton fires `Settings_Set(3, index)`.

## Data Flow
**Handler order.** Every C→S handler runs:
1. `RateLimiter.allow(player, "<Remote>")`;
2. types (`typeof`, integer, finite);
3. range;
4. `player:GetAttribute("BoothIndex") > 0`;
5. `PlayerData.canWrite(player)`;
6. state;
7. one `PlayerData.update`;
8. publish.

It fails silently.

**The timestamp payload.** `Rhythm_TapBatch` carries the only non-index payload: tap times. A time is a measurement, never an outcome, amount or reward.
- The server bounds each time to the receive time, scores at most one tap per beat, and computes the judgement itself.
- A fabricated perfect stream earns exactly what a perfect human earns, which is capped by BPM.
- Rejected design: judging by server receive time minus `GetNetworkPing`. Mobile jitter of 30-100 ms would make the windows unfair.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Rhythm_TapBatch | RemoteEvent | C→S | `taps`: array of 1..`Rhythm.MaxTapsPerBatch` numbers (client `GetServerTimeNow()` at each tap) | rate; `typeof(taps) == "table"`, read only `ipairs` up to the cap; each finite number; BoothIndex > 0; canWrite; per tap: `recv − t` within [−`Rhythm.FutureToleranceSeconds`, `Rhythm.MaxTapAgeSeconds`]; `t > lastTapTime`; ≤ `Rhythm.MaxTapsPerSecond` in the trailing 1 s (excess dropped); tAdj in the current track (`t ≥ TrackStartTime`, slot 0..lengthBeats−1); `slot > lastScoredSlot`; rest beat → miss (not in tutorial); judge with `RhythmMath.windows(Easy while tutorialStep < Tutorial.DoneStep, else row.difficulty)` (Studio DevWindow "slot": half the period) | hit: combo +1; meter + gain unless armed, in a drop, or in a boss after tutorial step 2; cheers via carry; crowd +1; dropHits / bossHits / headlineHits; stats. Miss: combo 0, meter − `Meter.LossPerMiss`. `TapsScored` +1; tutorial 0→1 |
| Gear_Buy | RemoteEvent | C→S | gearIndex 1..#Content.Gear | rate; integer in range; BoothIndex > 0; canWrite; `venue ≥ row.venueMin`; `level < Content.Venues[venue].levelCap`; `cheers ≥ gearCost(row, level)` | cheers − cost; `gear[id] = level + 1`; StageService.applyGear at the next downbeat (first level lands, later levels raise Level); fans; refreshVenueReady and the CapReached check; tutorial 2→3; Analytics FirstGear/SecondGear, sink Gear |
| Venue_Book | RemoteEvent | C→S | none (intent only) | rate; BoothIndex > 0; canWrite; `venue < #Content.Venues`; `fans ≥ Content.Venues[venue + 1].fansRequired`; every gear row with `venueMin ≤ venue` has `gear[id] ≥ 1` (`RhythmMath.venueReady`) | venue + 1 in one update. **Nothing resets:** cheers, fans, gear, meter and combo are untouched. StageService.applyVenue at the next downbeat (SwapBeat); `LevelCap` = new cap; VenueReady recomputed; glow unlocks (venue rows); Ui_Notify VenueBooked to the player and ShoutVenue to all; Analytics VenueBooked and FirstVenue |
| Settings_Set | RemoteEvent | C→S | settingIndex 1..#Content.Settings, valueIndex integer | rate; integers; settingIndex in range; `row.min ≤ valueIndex ≤ row.max`; canWrite | `settings[row.key] = valueIndex`; attribute `Set_<key>` (audioOffset is used by scoring from the next tap) |
| Style_SelectGlow | RemoteEvent | C→S | glowIndex 1..#Content.Glows | rate; integer in range; canWrite; `glowsOwned[id]` or (`row.unlockKind == "pass"` and ownsPass) | `glow = id`; StageService.applyGlow |
| Boost_Use | RemoteEvent | C→S | boostIndex 1..#Content.Boosts | rate; integer in range; canWrite; `boosts[row.field] ≥ 1`; SetState "Playing". HypeShot: not armed, not in a drop, k ≥ lastDropEnd + `Meter.MinGapBeats`, not a boss row. CrowdPush: HeadlineArmed false | token −1 in one update. HypeShot → RhythmService.useHypeShot. CrowdPush → `SetService.addCrowd(ceil(CrowdTarget × Boosts.CrowdPushFraction))` |
| Ui_Notify | RemoteEvent | S→C | (messageIndex, a?, b?, c?, displayName?): numbers, plus a DisplayName in shouts only. Named placeholders ({gear}, {venue}, {rival}, {glow}, {track}, {product}) arrive as content indices in the next free number slot, in reading order | client: messageIndex in Content.Messages, numbers typed, indices in range, else ignored | toast, card, payout card or shout banner |

Server → client pushes:
- **Player attributes:**
  - Session and booth: `DataState`, `BoothIndex`, `TutorialStep`, `Difficulty` ("Easy" | "Normal").
  - Economy and venue: `Cheers`, `Fans`, `VenueIndex`, `LevelCap`, `VenueReady`.
  - Rhythm: `Combo`, `HypeMeter` (0..1000), `DropArmed`.
  - Gear: `Gear_<id>` (level).
  - Stats: `Hits`, `PerfectHits`, `TapsScored`, `Drops`, `Headlines`, `BossClears`, `BossHits`, `BestCombo`.
  - Boosts and passes: `HypeShots`, `CrowdPushes`, `Pass_DoubleCheers`, `Pass_VipBooth`.
  - Style and settings: `GlowSelected`, `Glow_<id>` (owned), `StreakDays`, `Set_<key>`.
  - `DevWindow` (Studio only).
- **Booth attributes** (`Workspace.Map.Booths.Booth<i>`):
  - StageService: OwnerUserId, Venue, SwapBeat, FansVisible, Glow.
  - RhythmService: DropStartBeat, DropEndBeat, Combo.
- **Gear model attributes:** Level, SpawnBeat. **Backdrop attribute:** VenueId.
- **ReplicatedStorage attributes:**
  - SetService:
    - track state: `SetState` ("Gap" | "Playing"), `TrackIndex`, `TrackStartTime`, `TrackBpm`, `TrackLengthBeats`, `TrackKind` ("set" | "boss"), `TrackRival` (index, 0 if none), `TrackClearHits`, `BossActive`, `DailyRequestTrack`, `ActivePlayers`;
    - crowd and headline: `CrowdMeter`, `CrowdTarget`, `HeadlineArmed`, `HeadlineStartBeat`, `HeadlineEndBeat`, `HeadlineDrops` (count since server start).
  - MonetizationService: `Price_<Key>`.
- **Ui_Notify:** fired on drop payout, fan mail, streak, gear landed, venue ready, venue booked, headline bonus, boss cleared or lost, glow unlocked, purchase thanks. Shouts go through FireAllClients, with a minimum gap of `Ui.ShoutMinGapSeconds`.

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default / Rhythm_TapBatch / Gear_Buy / Venue_Book / Settings_Set / Style_SelectGlow / Boost_Use | number | 0.25 / 0.1 / 0.2 / 1 / 0.2 / 0.5 / 1 | RateLimiter | the batch remote is the fastest (the client sends at most every 0.15 s) |
| Data.StoreName / StudioStoreSuffix | string | "HypeDropPlayer_v1" / "_Studio_" | PlayerData, Main | never renamed after launch |
| Data.RetryAttempts / RetryBaseSeconds / BudgetWaitSeconds / AutosaveSeconds / CloseBudgetSeconds / LockStaleSeconds / LockWaitSeconds / LockPollSeconds / SaveNowWaitSeconds | number | 3 / 1 / 1 / 60 / 25 / 1800 / 12 / 3 / 10 | PlayerData | proven Giant Pumpkin values |
| Dev.StudioDataMode / StudioStoreTag | string | "Memory" / "hd1" | PlayerData | Studio never opens the live store |
| Rhythm.Windows | {[string]: {perfect: number, good: number}} | Easy {0.10, 0.18}; Normal {0.07, 0.15} | RhythmMath, RhythmService, BeatInput, Main | Easy until the first gear (the designer's wider first track); Easy Good < half a beat up to 166 BPM |
| Rhythm.BatchSeconds / MaxTapsPerBatch | number | 0.15 / 8 | BeatInput, RhythmService | batching |
| Rhythm.MaxTapAgeSeconds / FutureToleranceSeconds | number | 0.8 / 0.05 | RhythmService | timestamp plausibility |
| Rhythm.MaxTapsPerSecond | number | 12 | RhythmService | auto-clicker cap |
| Rhythm.ComboGraceBeats / ScoreLagBeats / ActiveWindowSeconds | number | 2 / 2 / 30 | RhythmService, SetService | combo survives one skipped beat; late batches still score; passive pay needs recent taps |
| Meter.Max / PerPerfect / PerGood / LossPerMiss | number | 1000 / 90 / 60 / 40 | RhythmMath, RhythmService, Hud | about 12-16 hits per drop early |
| Meter.FirstDropMult / MaxGainMult | number | 2 / 3 | RhythmMath | first drop in about 15 s; with gear kept, meter gear is capped at ×3 so drops never chain |
| Meter.BarBeats / RiserBeats / DropBeats / MaxDropBeats / MinGapBeats / CarryStartBeat | number | 4 / 4 / 8 / 16 / 8 / 4 | RhythmService, RhythmMath, MusicSync | riser bar, drop length (Confetti Cannon adds), gap between drops |
| Meter.DropBaseMult / DropBurstHits / PerfectDropBurstMult | number | 3 / 10 / 2 | RhythmMath, RhythmService | drop pay; Perfect Drop doubles the burst |
| Hush.Seconds / MusicVolume / LightFraction / SpotBrightness / DimSeconds | number | 0.4 / 0.08 / 0.4 / 6 / 0.1 | MusicSync, StageFx | the Afterglow hush |
| Fans.PerDrop / PerDropHit / PerHeadline | number | 10 / 3 / 50 | RhythmMath, RhythmService | Fans drive venues; about 120 Fans/min in the Garage, so the Club arrives in about 20 min |
| Headline.BaseTarget / PerPlayerTarget | number | 80 / 100 | SetService | about 110 s solo, about 70 s with 8 players |
| Headline.PhraseBeats / CountdownBeats / Beats / MinBeats / CarryStartBeat / MusicDropWindowBeats | number | 16 / 4 / 16 / 8 / 8 / 16 | SetService, MusicSync, StageFx | lands on a phrase or the track's own drop |
| Headline.Mult / MinHits / BonusHits / CoopStep / CoopMax | number | 2 / 10 / 20 / 0.1 / 1.5 | RhythmMath, RhythmService | co-play reward |
| Economy.BaseCheersPerHit / PerfectMult / GoodMult / MaxStackMult | number | 1 / 1.5 / 1 / 20 | RhythmMath | per-hit pay; additive hit gear reads as "+n per tap" |
| Economy.DoubleCheersMult / RequestTrackMult / CheersCap | number | 2 / 1.5 / 1e15 | RhythmMath, RhythmService, Main | pass, daily request; the cap keeps integers below 2^53 |
| Set.GapSeconds / BossGapSeconds / BossEveryTracks / MaxLengthBeats | number | 3 / 5 / 3 / 160 | SetService | count-in, VOLT's intro, boss cadence (about 4 min), length cap |
| Boss.TugSpanHits / IntroSeconds | number | 12 / 2.5 | RhythmMath, Hud, StageFx | tug bar full deflection; rival slide-in |
| FanMail.MinAwaySeconds / CapSeconds / OfflineFraction / BeatsPerHour | number | 600 / 28800 / 0.05 / 7200 | RhythmMath, ProgressionService | D1 reason, 8 h cap |
| Boosts.CrowdPushFraction | number | 0.25 | ProgressionService | Crowd Push size |
| Stage.BoothCount / FirstBoothX / BoothSpacing / DeckTopY / RootHeightOffset / RingHeightOffset | number | 8 / −84 / 24 / 4 / 3 / 2 | StageService, Main, Hud | world shape; the ring centres on the DJ's chest |
| Stage.AssignOrder | {number} | {4, 5, 3, 6, 2, 7, 1, 8} | StageService | a solo player is centre stage |
| Stage.FansMax / LevelsPerFan | number | 18 / 2 | StageService | the crowd grows with gear; the venue sets the base |
| Stage.GearDropStuds / GearDropSeconds | number | 12 / 0.8 | StageFx | cable landing, about 1.2 s with the settle |
| Camera.Fov / WideFov / PunchFovDelta / PunchInSeconds / PunchOutSeconds / ShakeStuds / ShakeSeconds | number | 45 / 60 / 6 / 0.1 / 0.25 / 0.35 / 0.25 | CameraRig | world-camera juice only |
| Camera.WideShotBeats / IntroSeconds / IntroBackStuds / MovingDaySeconds | number | 16 / 1.5 / 14 / 3 | CameraRig | headline lineup, spawn ease-in, venue move |
| Camera.UseOrthographic | boolean | false | CameraRig | future engine feature, never a dependency |
| Fx.QualityLowMax / QualityHighMin | number | 3 / 8 | ClientState | device tiers |
| Fx.ScaleLow / ScaleMid / ScaleHigh | number | 0.3 / 0.6 / 1 | StageFx, CrowdFx | particle scale |
| Fx.MaxFlashHz / MaxSweepHz / MaxBurstParticles | number | 3 / 2.5 / 40 | StageFx | photosensitivity, per-burst cap |
| Fx.NeighbourBoothsMid / TasteBeats | number | 1 / 8 | StageFx, HoloShop | perf, first-drop preview |
| Fx.MaxLightsLow / MaxLightsMid / MaxLightsHigh | number | 10 / 24 / 60 | StageFx | lights budget with every gear kept |
| Fx.LevelTierAt | {number} | {1, 5, 10, 15, 20} | RhythmMath, StageFx | the stage gets louder by level, not by parts |
| Fx.BloomIntensity / BloomIntensityLow / HologramTransparency | number | 0.6 / 0.3 / 0.55 | StageFx, HoloShop | Neon glow, hologram look |
| Motion.Pop / Settle / Leave / Float / EaseCam / Beat | {seconds, style, direction} | {0.18, Back, Out} / {0.35, Quad, Out} / {0.2, Quad, In} / {2.5, Sine, InOut} / {0.6, Sine, InOut} / {0.12, Quad, Out} | Hud, Panels, StageFx, CrowdFx, CameraRig | the designer's motion tokens |
| Motion.CountMinSeconds / CountMaxSeconds | number | 0.6 / 1.2 | Hud | number count-up (Quad Out) |
| Motion.BeatScaleMax / FloatScaleMax / BeatHalveAboveBpm / NodDegrees | number | 0.04 / 0.06 / 150 / 6 | StageFx, CrowdFx, Hud | token limits |
| Sync.CheckSeconds / NudgeDriftSeconds / ResyncDriftSeconds / NudgeSpeed / LoadTimeoutSeconds | number | 0.5 / 0.03 / 0.12 / 0.02 / 5 | MusicSync | music follows the server clock |
| Sync.FilterLowGainDb / FilterMidGainDb | number | −30 / −12 | MusicSync | riser and hush filter |
| Audio.MusicVolumeSteps / SfxVolumeSteps | {number} | {0, 0.2, 0.4, 0.6, 0.8, 1} each | MusicSync, Sfx | volume settings |
| Audio.BeatClickContent / BeatClickVolume | string / number | "rbxasset://sounds/electronicpingshort.wav" / 0.5 | MusicSync, Panels | built-in client sound, no upload (scripter confirms it loads; else 0 = silent with a visual metronome) |
| Audio.CrowdBedVolume | number | 0.25 | MusicSync | ambient bed |
| Audio.ComboStepPitch | {number} | {1, 1.12, 1.26, 1.41} | Sfx | pluck pitched per combo step |
| Audio.Sfx | {[string]: number} | every key 0 | Sfx, MusicSync, StageFx | the sound kit; 0 = silent until a verified licensed-library id. Keys: TapPerfect, TapGood, TapOff, CrowdHey, ComboStep, ComboLost, Riser, HushKick, DropHit, CrowdRoar, PyroWhoosh, PayoutChord, Applause, GearCable, GearTest_lightbars, GearTest_haze, GearTest_speakers, GearTest_confetti, GearTest_lasers, GearTest_ledpanels, GearTest_mirrorball, GearTest_sparks, GearTest_fireworks, GearTest_jumbotrons, GearTest_hologram, HologramShimmer, CantAfford, HeadlineHit, StadiumRoar, BossRewind, BossToms, CrowdChant, CrowdAww, VenueDoors, PanelOpen, PanelClose, CrowdBed, FogHiss, SpeakerHum |
| Calibration.Clicks / Bpm / DiscardFirst / OffsetStepMs / OffsetCenterIndex | number | 10 / 100 / 2 / 10 / 21 | Panels, RhythmMath | audio latency calibration (−200..+200 ms) |
| Tutorial.DoneStep / TapHintGoodTaps | number | 3 / 8 | RhythmService, ProgressionService, Hud | 0 new, 1 first hit, 2 first drop, 3 first gear |
| Ui.ToastSeconds / CardSeconds / ShoutSeconds / ShoutMinGapSeconds / ApproachScale / JudgePopSeconds / PayoutCardSeconds | number | 4 / 3 / 5 / 10 / 2.2 / 0.35 / 2 | Hud, Notify | UI timing |
| Ui.HologramShowFraction | number | 0.5 | HoloShop | anticipation before affordability |
| Ui.NumberSuffixes | {string} | {"K", "M", "B", "T", "Qa"} | RhythmMath.formatNumber | numbers grow without a reset |
| Ui.FontNumbers / FontLabels / FontFallback | string | "rbxasset://fonts/families/Michroma.json" / "rbxasset://fonts/families/Sarpanch.json" / "rbxasset://fonts/families/GothamSSm.json" | Hud, Panels | Afterglow type; fallback if a family fails to load |
| Ui.GlassColor / GlassTransparency / GlassStroke / GlassStrokeThickness / CornerPx / TextColor / MinTextPx / MinTargetPx | string / number | "#0B0716" / 0.22 / "#8A5CFF" / 1.5 / 12 / "#F2EEFF" / 14 / 44 | Hud, Panels | dark glass HUD |
| LightFloor.MinBrightness / MinAmbientLuma / MinOutdoorLuma / MinExposure / MaxExposure / MaxGradeContrast / MinBloomThreshold / MaxAtmosphereDensity / MinFillBrightness / MinTintLuma | number | 1 / 0.28 / 0.33 / 0 / 0.6 / 0.2 / 1.2 / 0.3 / 1 / 0.85 | Main (lightFloor), roblox-playtester | the dark scene never goes muddy or black |
| Monetization.ReceiptLedgerSize / PassRetryAttempts / PassRetrySeconds | number | 100 / 3 / 2 | MonetizationService | port |
| Analytics.StudioLogSize | number | 50 | Analytics | Studio ring buffer |

Content tables (rows, not systems; array order is the remote index):

**`Content.Palette`** (the voxel palette in `T-Interactive/shared-assets/voxel/src/drop/palette.mjs`):
- The seven Afterglow swatches: NightInk #0B0716, StagePurple #1E1236, AuraMagenta #FF3DA8, LaserCyan #2EF2FF, Ultraviolet #8A5CFF, PerfectGold #FFD34D, ChromeWhite #F2EEFF.
- World shades (tints of the swatches): DeckPurple #2A1C4A, EdgePurple #3A2860, TrussViolet #4A4066, ChromeShade #C9C2E6.
- Crowd skin #E8B98F / #A86B44.

**`Content.Tracks`**
- Row shape: `{id, displayName, kind ("set"|"boss"), difficulty ("Normal"), rival (0 or a Rivals index), soundId, bpm, audioOffset, lengthBeats, pattern, musicDrops = {}, clearHits, rewardHits, fansReward, availableFrom = 0, availableUntil = 0}`.
- BPM, audioOffset and musicDrops follow the chosen music, never the other way.
- soundId 0 = silent: the game is fully playable with the visual ring and BeatClick.

| # | id | displayName | kind | rival | soundId | bpm | lengthBeats | pattern | clearHits | rewardHits | fansReward |
|---|---|---|---|---|---|---|---|---|---|---|---|
| 1 | warmup | Warm-Up | set | 0 | 0 | 100 | 112 | "1" | 0 | 0 | 0 |
| 2 | groove | Groove Line | set | 0 | 0 | 120 | 128 | "1" | 0 | 0 | 0 |
| 3 | neon | Neon Rush | set | 0 | 0 | 128 | 128 | "1" | 0 | 0 | 0 |
| 4 | bounce | Big Bounce | set | 0 | 0 | 124 | 124 | "1" | 0 | 0 | 0 |
| 5 | boss1 | Midnight Rush | boss | 1 | 0 | 150 | 96 | "1101" | 54 | 150 | 200 |

**`Content.Rivals`** `{id, displayName, pixels (12 strings of 12 letters), letters = {G=PerfectGold, W=ChromeWhite, K=NightInk, C=LaserCyan, M=AuraMagenta, U=Ultraviolet, "."=empty}, tugHex}`. Row 1:
- volt, "DJ VOLT", tugHex #2EF2FF. A friendly chrome robot DJ with a gold lightning-bolt quiff, cyan-glint shades and a magenta grin.
- Pixels: `"....GGG.....", "...GGG.GG...", "..WWWWWWWW..", ".WWWWWWWWWW.", ".WKKKKKKKKW.", ".WKCCKKCCKW.", ".WKKKKKKKKW.", ".WWWWWWWWWW.", ".WWMWWWWMWW.", ".WWWMMMMWWW.", "..WWWWWWWW..", "...UUUUUU..."`.
- ui-designer may refine the pixels; the shape of the row does not change.

**`Content.Gear`**
- Row shape: `{id, displayName, icon, effect ("hit"|"passive"|"meter"|"drop"|"length"), perLevel, words, baseCost, costGrowth, venueMin, parts}`.
- The template key and the anchor name both equal `id`.
- Display-name mapping from the board:
  - Light Bar = lightbars; Fog Machine = haze; Bass Stacks = speakers; Laser Rig = lasers; LED Wall = ledpanels; Pyro Cannons = sparks; Confetti Cannon = confetti.
  - Mirror Ball, Firework Rack, Jumbotrons and Hologram DJ keep their revision-1 names.
- Not adopted from the board:
  - "LED Wall raises the combo cap": one effect kind per row keeps the math simple, so the LED Wall pays per beat instead.
  - Per-venue boss gear pieces: part budget; the boss gives a glow and a trophy instead.

| # | id | displayName | icon | effect | perLevel | words (EffectLabel) | baseCost | growth | venueMin | parts |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | lightbars | Light Bar | 💡 | hit | 1 | "+1 👏 per tap" | 50 | 1.6 | 1 | 4 |
| 2 | haze | Fog Machine | ☁️ | meter | 0.05 | "Hype fills faster" | 150 | 1.6 | 1 | 2 |
| 3 | speakers | Bass Stacks | 🔊 | hit | 3 | "+3 👏 per tap" | 400 | 1.6 | 1 | 4 |
| 4 | confetti | Confetti Cannon | 🎉 | length | 0.4 | "Drops last longer" | 1,000 | 1.65 | 1 | 2 |
| 5 | lasers | Laser Rig | 🔦 | drop | 0.25 | "Drops pay more" | 6,000 | 1.6 | 2 | 2 |
| 6 | ledpanels | LED Wall | 📺 | passive | 5 | "+5 👏 every beat" | 15,000 | 1.6 | 2 | 4 |
| 7 | mirrorball | Mirror Ball | ✨ | meter | 0.05 | "Hype fills faster" | 40,000 | 1.6 | 2 | 2 |
| 8 | sparks | Pyro Cannons | 🎇 | hit | 25 | "+25 👏 per tap" | 250,000 | 1.6 | 3 | 1 |
| 9 | fireworks | Firework Rack | 🎆 | drop | 0.5 | "Drops pay more" | 800,000 | 1.65 | 3 | 1 |
| 10 | jumbotrons | Jumbotrons | 🎥 | passive | 150 | "+150 👏 every beat" | 15,000,000 | 1.6 | 4 | 4 |
| 11 | hologram | Hologram DJ | 👾 | hit | 400 | "+400 👏 per tap" | 400,000,000 | 1.6 | 5 | 1 |

**`Content.Venues`**
- Row shape: `{id, displayName, fansRequired, mult, fanMult, levelCap, pitBase, crowdLabel, newGearText, accentHex, gradeTint}`.
- Nothing resets on booking.

| # | id | displayName | fansRequired | mult (Cheers) | fanMult | levelCap | pitBase | crowdLabel | accent | gradeTint |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | garage | Garage | 0 | 1 | 1 | 5 | 4 | "4 friends" | #FFD34D | #FFF4E6 |
| 2 | club | Club | 2,500 | 2 | 3 | 10 | 8 | "60" | #FF3DA8 | #FFEFF8 |
| 3 | festival | Festival | 25,000 | 4 | 8 | 15 | 12 | "2,000" | #8A5CFF | #F6F0FF |
| 4 | stadium | Stadium | 250,000 | 8 | 20 | 20 | 15 | "40,000" | #2EF2FF | #EEF8FF |
| 5 | space | Space Stage | 2,000,000 | 16 | 50 | 25 | 18 | "Everyone" | #F2EEFF | #F0F0FF |

Pacing targets (defaults, untested; economy-designer tunes in Phase 3 from VenueReady / CapReached / VenueBooked):

| Venue | Target arrival | Why it holds without a reset |
|---|---|---|
| Garage | 0 | First gear at about 0:30; 3-4 pieces by 5 min; garage max costs about 26.8K Cheers against an income rising from about 220 to 6,000 per minute, so the cap arrives at about 15-20 min |
| Club | ~20 min | About 120 Fans/min; the cap and the Fans requirement land together |
| Festival | ~75 min | ×2 Cheers on booking plus cap 10 gives a shopping spree; the new gear (6K-40K) is bought in the first minutes; Fans at ×3 plus more drops, about 450/min |
| Stadium | ~4 h | Fans ×8 |
| Space Stage | ~14 h of play | Spread across D8-28 |

Fans are earned by drops, which skill bounds, not by the exponential Cheers curve. That keeps venue pacing predictable while Cheers and gear grow freely.

**`Content.ComboTiers`** `{minCombo, mult, label, hex, aura}`:

| minCombo | mult | label | hex | aura |
|---|---|---|---|---|
| 0 | 1 | "x1" | #F2EEFF | 0 |
| 8 | 2 | "x2" | #2EF2FF | 1 |
| 24 | 3 | "x3" | #8A5CFF | 2 |
| 48 | 4 | "x4" | #FF3DA8 | 3 |

**`Content.Glows`** `{id, displayName, hex, unlockKind, unlockValue}`:

| id | displayName | hex | unlock |
|---|---|---|---|
| magenta | Aura Pink | #FF3DA8 | free (default) |
| cyan | Laser Cyan | #2EF2FF | free |
| lime | Lime | #8CFF4F | boss 1 |
| sunset | Sunset | #FF9A3D | streak 3 |
| aurora | Aurora | #7DFFB0 | streak 7 |
| chrome | Chrome | #F2EEFF | venue 3 |
| gold | Gold | #FFD34D | pass VipBooth |

**`Content.StreakDays`** (7) `{rewardHits, glowId?}`: 20, 30, 40 + sunset, 60, 80, 100, 150 + aurora. The reward is `perHitBase × rewardHits`.

**`Content.Settings`** `{key, min, max, default}` (indices 1-5 unchanged from revision 1):

| # | key | range | default | values |
|---|---|---|---|---|
| 1 | reducedMotion | 0..2 | 0 | Auto follows the device, Off, On |
| 2 | effects | 1..4 | 1 | Auto, Low, Mid, High |
| 3 | audioOffset | 1..41 | 21 | |
| 4 | musicVolume | 0..5 | 4 | |
| 5 | beatClick | 0..1 | 0 | |
| 6 | sfxVolume | 0..5 | 4 | |
| 7 | beatHelper | 0..1 | 1 | ring ticks and the TAP hint |
| 8 | cameraKick | 0..1 | 1 | |

**`Content.Boosts`** `{id, displayName, icon, field}`: hypeshot "Hype Shot" ⚡ hypeShots; crowdpush "Crowd Push" 📣 crowdPushes.

**`Content.Messages`** (`{id, text}` plus `MessageIndex`; every glyph is Emoji 12 or older, and ui-designer captures each):
- NotSaved "Saving is paused this visit; your stage is still here 🎧"
- StageFull "The stage is full right now; enjoy the crowd! 🎧"
- GearLanded "{gear} joined your show! 🎉"
- DropPayout (payout card, not a toast) "+{a} 👏" / "+{b} 👥" / "PERFECT DROP" when c = 1
- VenueReady "The {venue} wants you! Tap VENUES 🎟"
- VenueBooked "You booked the {venue}! Your whole rig came with you 🎉"
- ShoutVenue "{name} booked the {venue}! 🎉"
- HeadlineBonus "Headline drop! +{a} 👏 +{b} 👥"
- BossCleared "You beat {rival}! +{a} 👏 +{b} 👥 🏆"
- BossLost "So close! {rival} bows to the crowd. Next Boss Set soon 🎧"
- ShoutBoss "{a} DJs beat {rival}! 🏆"
- FanMail "Fan mail while you were away: +{a} 👏 💌"
- StreakDay "Gig day {a}! +{b} 👏"
- GlowUnlocked "New glow: {glow} ✨"
- RequestTrack "Today's request: {track} pays ×1.5 🎵"
- PurchaseThanks "Thank you! {product} added ✨"
- PassActive "{product} is active ✨"

**`Products`**:
- `Passes = { {key = "DoubleCheers", gamePassId = 0, displayName = "2× Cheers"}, {key = "VipBooth", gamePassId = 0, displayName = "VIP Booth"} }`
- `DevProducts = { {key = "HypeShot", productId = 0, hypeShots = 1}, {key = "CrowdPush", productId = 0, crowdPushes = 1} }`
- Plus `ById` and `PassByKey`, built at load and skipping 0.

## Player Data
Store: `HypeDropPlayer_v1`, key `u_<UserId>`, UpdateAsync only. Studio: Memory, or `HypeDropPlayer_v1_Studio_<tag>`.
```
SCHEMA_VERSION = 1   MIGRATIONS = {}
DEFAULTS = { cheers = 0, fans = 0, venue = 1, lifetimeEarned = 0,
  gear = {},                                   -- whole map: gearId -> level 1..25 (capped by the venue)
  tutorialStep = 0, lastSeen = 0,
  stats = { hits = 0, perfects = 0, drops = 0, headlines = 0, bossClears = 0, bestCombo = 0, playSeconds = 0 },
  settings = { reducedMotion = 0, effects = 1, audioOffset = 21, musicVolume = 4, beatClick = 0,
               sfxVolume = 4, beatHelper = 1, cameraKick = 1 },
  glow = "magenta", glowsOwned = { magenta = true, cyan = true },     -- set field
  streak = { lastDay = 0, days = 0 },
  boosts = { hypeShots = 0, crowdPushes = 0 },
  receipts = {} }                              -- purchaseId -> time, newest 100
```
- **Changes from revision 1:**
  - `venueEarned` removed; `fans` added (integer, only grows).
  - `stats.playSeconds` added.
  - Three settings added.
  - Glow ids re-hexed.
  - Still schema v1, because nothing has shipped.
- **Integer rule:** per-hit pay is fractional, so it accumulates in RhythmService's in-memory `cheersCarry`; only `floor` reaches `update` (reconcile refuses fractions). Fans are always whole numbers. Cheers are clamped at `Economy.CheersCap` (1e15 < 2^53).
- **Migration:** none (new store). **Unsure:** none.

## Monetization (design only)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| 2× Cheers | game pass | not a receipt: `ownsPass` cache → RhythmMath pass mult `Economy.DoubleCheersMult` (Cheers only; never Fans, so venue pacing is not for sale) | R$ TBD | none |
| VIP Booth | game pass | not a receipt: owns the Gold glow, gold NamePlate trim; cosmetic only | R$ TBD | none |
| Hype Shot | developer product | `boosts.hypeShots + 1` plus the ledger in one update, then saveNow. Used by `Boost_Use`: fills your meter; you drop on the next bar after the riser, and the drop gap still applies | R$ TBD | none |
| Crowd Push | developer product | `boosts.crowdPushes + 1` plus the ledger. Used by `Boost_Use`: +25% of the server's Crowd meter, which helps everyone | R$ TBD | none |

- All prices are R$ TBD (pricing gate). The client only prompts. Ids of 0 keep a row hidden, and Foreman C1 stays HIGH until Aiden's ids arrive.
- Store cards show the Robux price and exactly what you get. Close is as visible as Buy. No timers next to Robux, nothing random.
- **Never sold:** anything random, Cheers packs, Fans, venue skips.
- **Auto-tap pass: NOT designed.** Recommendation: do not sell one; it would undercut the skill and the per-beat economy. If Aiden wants one, the safe shape is Good-only hits at combo x1, no meter gain and no Fans, capped at 40% of manual income.

## World Layout
**Ground and streaming.** Ground plane Y=0 (`Arena.Floor` top); the stage deck top is Y=4. Streaming off (`Workspace.StreamingEnabled = false`): a small single-stage map where every client renders every booth.

**Movement.** Players never walk. The camera is locked and the character is anchored on its deck, so the walkway, doorway and overlap rules do not apply. The only "connection" is the server pivot from the SpawnLocation to the DeckSpot. (The board's "Walk the floor" is not adopted.)

**Lighting global** (night by design; readable, never black; LightFloor in Config):
- `Lighting`:
  - ClockTime 23, Brightness 1.2, ExposureCompensation 0.3;
  - Ambient #5A4A80 (luma 0.32), OutdoorAmbient #6E5C9C (luma 0.39);
  - EnvironmentDiffuseScale 0.2, EnvironmentSpecularScale 0.5, GlobalShadows true;
  - FogColor #1E1236, FogStart 300, FogEnd 900;
  - Technology: leave the place default and report its value (no change needed).
- `Lighting.NightSky` (Sky): StarCount 3000, CelestialBodiesShown false, default skybox textures.
- `Lighting.Atmosphere`: Density 0.25, Offset 0, Color #1E1236, Decay #3A2860, Glare 0, Haze 1.
- `Lighting.StageBloom` (BloomEffect): Intensity 0.6, Size 24, Threshold 1.6. Only Neon and SurfaceGuis bloom, so the lit floor never washes out.
- `Lighting.VenueGrade` (ColorCorrectionEffect): Brightness 0.05, Contrast 0.12, Saturation 0.2, TintColor #FFF4E6. Clients retint to their own venue; every tint luma ≥ 0.85.
- Readability does not depend on local lights. On Low quality other booths' lights are off, and the ambient floor alone keeps every booth, fan and avatar visible. Every DJ also gets a FrontFill SpotLight from the crowd side.

**Palette:**
- Floor StagePurple #1E1236; deck DeckPurple #2A1C4A; deck edge EdgePurple #3A2860; truss and TopBeam TrussViolet #4A4066; screens and bezels NightInk #0B0716.
- Neon accents: AuraMagenta #FF3DA8, LaserCyan #2EF2FF, Ultraviolet #8A5CFF, PerfectGold #FFD34D, ChromeWhite #F2EEFF.
- Glow colours come from `Content.Glows`.

**Voxel rules:**
- World pieces on the 1-stud grid, props under 6 studs on the 0.5-stud grid, SmoothPlastic, Neon only for lights.
- Every decor part is a VoxelBuilder union. Script-touched parts are single-colour Parts with the exact names below.
- New voxel assets go in `T-Interactive/shared-assets/voxel/src/drop/` (palette `src/drop/palette.mjs`) → `models/drop/`. No existing model fits (hold-fast is nautical, giant-pumpkin is farm).
- Named exceptions:
  - HologramDJ is Neon at Transparency 0.35 (a light figure).
  - Client-local holograms (HoloShop, Taste) use ForceField material: a hologram read, never in Workspace on the server, never collidable.

**Camera frame acceptance** (world-builder verifies with `screen_capture` from each CameraPoint at 16:9 and at 844x390): (rev 3.1: report 09 RB11 replaces A:898-904)
- Your booth fills at least 40% of the width.
- The DJ's torso projects inside x 0.45..0.55, y 0.45..0.62, so the ring centred on the DJ clears the HUD bands.
- The HeadlineScreen's top band (y 26..34) is visible.
- Crowd heads run along the bottom edge.

Tune CameraPoint y/z and `Camera.Fov` to pass, and report the values.

### Templates (built first; ServerStorage and ReplicatedStorage; not in the static budget)
`ServerStorage.Templates.Gear.<id>`: Models with WorldPivot at the anchor; parts Anchored, CanCollide false, CanQuery false, CanTouch false. `ReplicatedStorage.Assets.GearPreview.<id>` is an identical copy.

**Fixed part count.** Level and venue change only emitter rates, enabled Beams, light brightness, colours and SurfaceGui content, never parts. Main asserts the count against `row.parts`.

| id | Parts (names) | Size / grid | Notes |
|---|---|---|---|
| lightbars | Mount (union 16x1x1, #4A4066, 0.5-stud), Bar1..Bar3 (Neon Parts 4x0.5x0.5 at x −6/0/6) | | bars recolour to the glow; 5 `Fx.LightCones` Beams (Enabled by tier) aimed at the crowd |
| haze | HazeL, HazeR (unions 2x1.5x1.5, #3A2860, 0.5-stud, x ±6) | | `Fx_Haze` emitter each (smoke texture `rbxasset://textures/particles/smoke_main.dds`, low, slow, Color #8A5CFF→#1E1236); Sound `FogHiss` (3D, RollOffMaxDistance 40) |
| speakers | StackL, StackR (unions 4x8x4, #2A1C4A, 1-stud, at local x ±9), ConeL, ConeR (Parts #0B0716, 3x3x0.5 on the stack fronts) | | cones pulse; Attachment `Fx_Ripple` with a ParticleEmitter (cyan ring, Enabled false); Sound `SpeakerHum` |
| confetti | CannonL, CannonR (unions 1x2.5x1, #4A4066, 0.5-stud, x ±3.5) | | `Fx_Confetti` emitter (default square texture, ColorSequence of the 5 neon swatches, RotSpeed) |
| lasers | Body (union 6x2x3, #2A1C4A, 0.5-stud), Heads (Neon Part 5x0.5x0.5, #2EF2FF, on the front) | | 6 Attachments `Beam1..6`; 6 Beams (no texture, LightEmission 1, Width 0.3, FaceCamera; alternating #2EF2FF / #FF3DA8) to `Booth<i>.AnchorRoot.LaserTarget1..6`; one SpotLight |
| ledpanels (LED Wall) | FrameL, FrameR (unions 4.5x8.5x1, #2A1C4A, 0.5-stud), ScreenL, ScreenR (Parts #0B0716 4x8x0.5, x ±7) | | `PanelGui` SurfaceGui on Back (+Z), LightInfluence 0, Brightness 1.2, with 12 `Bar` Frames (rev 3.1: as built, report 09 RB9) |
| sparks (Pyro Cannons) | Bases (one union of 4 1x1x1 boxes at x −9, −1.5, 1.5, 9; #4A4066; 0.5-stud) | | 4 `Fx_Spark` emitters (sparkles texture `rbxasset://textures/particles/sparkles_main.dds`, #FFD34D→#FF3DA8) |
| mirrorball | Ball (union, 3x3x3 0.5-stud staircase sphere, #F2EEFF / #C9C2E6), Chain (union 0.5x6.5x0.5, #4A4066) | | PointLight; `Fx_Sparkle` emitter |
| fireworks | Rack (union 8x2x2, #2A1C4A, 1-stud) | | 3 `Fx_Shell` emitters (sparkles texture, upward speed 40, 1 s) |
| jumbotrons | FrameL, FrameR (unions 4.5x7.5x1, #2A1C4A), ScreenL, ScreenR (Parts #0B0716 4x7x0.5 at local x ±9.5) | | `JumboGui` SurfaceGui on Back: DisplayName, combo, headshot ImageLabel (rev 3.1: as built, report 09 RB9) |
| hologram | Figure (Neon union 6x10x1, 1-stud DJ silhouette with arms up, #2EF2FF, Transparency 0.35) | | |

`ReplicatedStorage.Assets.Fx.<Name>` (world-builder authors; built-in rbxasset textures only; each burst ≤ 40 particles):
- TapSpark (gold sparks), FizzleSpark (grey), AuraWisp (Attachment with a ParticleEmitter, sparkles texture, #FF3DA8→#8A5CFF, LightEmission 1, plus a PointLight #FF3DA8), Confetti, PyroBurst (spark column + warm glow), PyroGlow (steady glow column for Reduced Motion), FogPuff, LaserBeams (Beam style template), LightCones (Beam style template), HologramShimmer, GearLand (dust ring #C9C2E6), HeadlineBurst (centre burst for the LED wall).

`ServerStorage.Templates.Venues.<id>`:
- Models with WorldPivot at the booth back centre (cx, 4, −42); each ≤ 6 BaseParts; attribute `VenueId`.
- Footprint x ±11, z −44..−40, y 4..22. Nothing above y 22, so the Jumbotrons and the HeadlineScreen band stay clear. (rev 3.1: report 09 RB12)

| id | Parts |
|---|---|
| garage | DoorFrame (union: roller-door frame and shutter bands, 22x14x2, #3A2860 / #4A4066), FoldingTable (union, #4A4066), SmallSpeakers (union, #2A1C4A / #0B0716), Toolboard (union, #2A1C4A), StringBulbs (Neon union of 9 1x1x1 boxes on a 0.5-stud zigzag, #FFD34D, at y 15..17) with a PointLight `BulbLight` (Range 18, Brightness 2, #FFD34D) |
| club | Walls (union #1E1236 / #2A1C4A), NeonArch (Neon union of boxes, #FF3DA8), FloorTiles (union, #2A1C4A / #3A2860 checker on the deck top, 0.2 high), Speakers (union), BackGlow (Neon Part 20x0.5x0.5, #8A5CFF) |
| festival | Flats (union #2A1C4A with #8A5CFF stripes), Flags (union bunting #FF3DA8 / #2EF2FF / #FFD34D), Scaffold (union #4A4066), FestoonLights (Neon union, #FFD34D) |
| stadium | SteelFrame (union #4A4066), SpotLamps (Neon Part pair #F2EEFF + 2 SpotLights), Banner (union #2EF2FF / #0B0716) |
| space | ChromeArch (union #F2EEFF / #C9C2E6), Planet (union staircase disc #8A5CFF / #5E3FB0), Stars (Neon union of 12 1x1x1 boxes #2EF2FF) |

### Arena  (Workspace.Map.Arena)
- Position: Vector3(0, −1, −20) centre (the Floor) | Dimensions: 256x2x200 floor (x −128..128, z −120..80); structures up to y 40.
- Floor #1E1236 / Deck #2A1C4A / Truss #4A4066 / Accent Neon #FF3DA8, #2EF2FF, #8A5CFF, #FFD34D.
- Lighting: SkyRig 2 SpotLights at (±48, 35, −44) aimed at the crowd (Brightness 2, Range 60, #8A5CFF left, #FF3DA8 right); global as above.
- Part count: ~25.
- Voxel assets (all to author):
  - Truss (1-stud, 2x32x2 lattice);
  - TopBeam (1-stud, 4 unions of 49x2x2);
  - Barricade (1-stud, 4 unions of 50x3x1);
  - HeadlineFrame (1-stud border 194x26x1);
  - SkyRigBody (1-stud 192x1x2).
- Assets: none.
- Connections: none walkable (see above). Every booth's deck front is the shared `StageDeck` edge at z −18.
- Key objects:
  - `Floor`: Part 256x2x200 at (0, −1, −20), top Y=0, #1E1236.
  - `StageDeck`: Part 200x4x30 at (0, 2, −33) (x −100..100, z −48..−18, top Y=4), #2A1C4A.
  - `Barricade`: 4 unions, together x −100..100, y 0..3, z −17..−16, #2A1C4A.
  - `Trusses.Truss0..Truss8`: unions 2x32x2, centre (−96 + 24·j, 20, −45), y 4..36, #4A4066.
  - `TopBeam`: 4 unions, together 196x2x2 at (0, 37, −45).
  - `HeadlineScreen` (the shared LED wall):
    - Part 192x24x1 at (0, 22, −47.5) (y 10..34), #0B0716, tag HeadlineScreen.
    - `HeadlineGui` SurfaceGui on **Back** (+Z faces the crowd), LightInfluence 0, Brightness 1.2.
    - Children: `CrowdBar` (Frame + `Fill`, #2EF2FF), `CrowdLabel` ("CROWD · 6 DJs"), `TrackLabel` (track name, "BOSS SET · Midnight Rush"), `SongBar` (Frame + `Fill`, #FFD34D), `RivalPanel` (Frame, UIAspectRatioConstraint 1, filled with 144 pixel Frames by StageFx), `VisualiserBars` (24 Frames).
    - Readable content sits in the top band (Scale y 0..0.35 = world y 26..34).
  - `HeadlineFrame`: union around it, #4A4066.
  - `SkyRigBody` (union at (0, 38.5, −45)) and `SkyRigHeads` (Neon Part 190x0.5x0.5 at (0, 35.75, −43.75), #8A5CFF). 16 Attachments `Sky1..16` (x −90..90) with 16 Beams to `Floor` Attachments `SkyTarget1..16` at (x, 0, 20), Enabled false.
  - `WideShot`: Part 1x1x1, Transparency 1, no collide/query/touch, CFrame lookAt((0, 30, 100), (0, 16, −40)), tag CameraPoint, BoothIndex 0.
  - `SpawnLocation` (below).
- Character: a neon club main stage after dark, split into 8 DJ booths under one giant LED wall.
- Life: the LED wall visualiser bounces to every beat and shows the Crowd meter (ambient); it shows DJ VOLT on boss sets and bursts when the players fill a headline drop (reactive).

### Wings  (Workspace.Map.Wings)
- Position: WingL Vector3(−108, 12, −30), WingR Vector3(108, 12, −30) | Dimensions: 8x24x8 each (y 0..24).
- Speaker tower #2A1C4A / grille #0B0716 / accent Neon #2EF2FF.
- Lighting: one PointLight each in `WingLights` (Range 20, #2EF2FF).
- Part count: ~6 (per wing: Tower union, Grille union, WingLights Neon Part) | Voxel assets: WingTower (to author, 1-stud, 8x24x8). Assets: none.
- Connections: none (backdrop beside the deck ends at x ±100).
- Character: PA towers framing the lineup shot | Life: WingLights pulse on the beat (ambient); they turn gold on a headline drop (reactive).

### Booths  (Workspace.Map.Booths.Booth1 .. Booth8)
Booth i centre x: cx = −84 + 24·(i − 1) → −84, −60, −36, −12, 12, 36, 60, 84. Each Booth is a Model, tag Booth, with attributes BoothIndex = i, OwnerUserId = 0, Venue = 1, SwapBeat = −1, DropStartBeat = −1, DropEndBeat = −1, FansVisible = 4, Glow = "magenta", Combo = 0.

Values for one booth:
- Position: Vector3(cx, 4, −30) centre | Dimensions: 24x36x48 (x cx−12..cx+12, y 0..36, z −46..2), including the crowd pit in front.
- Deck #2A1C4A (shared) / Trim from the venue accent / Accent: the player's glow (Neon).
- Lighting:
  - `FrontFill` SpotLight (always on);
  - `HushSpot` SpotLight (on only during the hush);
  - the venue backdrop's light (Garage `BulbLight`);
  - gear adds a SpotLight (lasers) and a PointLight (mirrorball);
  - the client adds the aura PointLight.
- Part count: ~31 static: DeckBody, DeckLights, NamePlate, DeckSpot, CameraPoint, AnchorRoot, GlowStrip, Backdrop ≤ 6, 18 fans.
- Voxel assets (to author):
  - DJDeck (1-stud, 8x4x3, #3A2860 with #0B0716 jog wheels).
  - CrowdFan (0.5-stud, 2x4.5x1, arms up; dark rim-lit look: body and legs #2A1C4A, hair #0B0716, skin #E8B98F / #A86B44 alternating; 4 shirt variants FanA..FanD in #FF3DA8 / #2EF2FF / #8A5CFF / #FFD34D so they read in the dark).
  - The Venue backdrops above.
- Assets: none.
- Connections: none walkable. Camera: CameraPoint → booth.
- Key objects (world positions):
  - `DJDeck.DeckBody`: union 8x4x3, x cx−4..cx+4, y 4..8, z −26..−23. (rev 3.1: the Phase 2 template, top plateau y 7.65; report 09 RB4)
  - `DJDeck.DeckLights`: Neon Part 7x0.5x0.5 at (cx, 7.75, −22.75); colour = glow. (rev 3.1: y 7.4; report 09 RB4)
  - `NamePlate`: Part 8x2x0.5 at (cx, 5, −22.75), #0B0716. `PlateGui` SurfaceGui on Back (+Z): `NameLabel` (DisplayName or "OPEN"), `VenueLabel`, `FansLabel` ("👥 2,480"), `TrophyLabel` ("🏆 3"). TextScaled false with a fixed TextSize (cycle 12 gotcha); Sarpanch font.
  - `GlowStrip`: Neon Part 22x0.5x0.5 at (cx, 3.75, −17.75); colour = glow.
  - `DeckSpot`: Part 2x1x2, Transparency 1, Anchored, no collide/query/touch, at (cx, 4.5, −28), Orientation (0, 180, 0) (LookVector +Z, toward the camera and crowd). Tag AgentMarker, attribute BoothIndex.
  - `CameraPoint`: Part 1x1x1, Transparency 1, no collide/query/touch, CFrame = lookAt((cx, 13, 10), (cx, 13, −40)). Tag CameraPoint, attribute BoothIndex.
  - `AnchorRoot`: Part 1x1x1, Transparency 1, no collide/query/touch, at (cx, 4, −30). Attachments with world positions:

    | Attachment | World position |
    |---|---|
    | Anchor_lightbars | (cx, 34, −43) |
    | Anchor_haze | (cx, 4, −19.25) |
    | Anchor_speakers | (cx, 4, −21) (rev 3.1: (cx, 4, −21.25); report 09 RB5) |
    | Anchor_confetti | (cx, 4, −19) |
    | Anchor_lasers | (cx, 30, −41) |
    | Anchor_ledpanels | (cx, 4, −36) |
    | Anchor_mirrorball | (cx, 28, −45) (chain up to the TopBeam underside y 36) (rev 3.1: (cx, 25, −45); report 09 RB5) |
    | Anchor_sparks | (cx, 4, −18.5) |
    | Anchor_fireworks | (cx, 38, −45) (on the TopBeam) (rev 3.1: (cx, 15.5, −38.2), flown; report 09 RB5) |
    | Anchor_jumbotrons | (cx, 22, −43.5) (rev 3.1: (cx, 12, −38.2), flown; report 09 RB5) |
    | Anchor_hologram | (cx, 4, −33) |
    | LaserTarget1..6 | (cx − 10 + 4·n, 0.5, −8), n = 0..5 |
    | FillAtt | WorldCFrame lookAt((cx, 16, −8), (cx, 8, −27)); SpotLight `FrontFill` Face Front, Brightness 1.2, Range 30, Angle 70, Color #FFE6F4, Shadows false, Enabled true |
    | HushAtt | WorldCFrame lookAt((cx, 30, −22), (cx, 6, −28)); SpotLight `HushSpot` Face Front, Brightness 6, Range 36, Angle 28, Color #F2EEFF, Enabled false |

  - `Backdrop`: Model, the Garage template at build time.
  - `Gear`: Folder, empty at build time (runtime).
  - `ClientFx`: created by the client at runtime (holograms, Taste). Not built by world-builder.
  - `CrowdPit`: Folder with `Fan01..Fan18` (CrowdFan unions, tag CrowdFan, attributes BoothIndex, FanIndex).
    - Base on y 0, facing −Z (toward the stage).
    - Rows at z −14, −10, −6; x = cx − 10 + 4·j (j = 0..5); the middle row shifted −1 (x = cx − 11 + 4·j).
    - Variants cycle FanA..FanD. Fans 5..18 start at Transparency 1.
- Character: your DJ booth, a dim purple garage at first, a light show by the Space Stage.
- Life: string bulbs breathe and fans sway to every beat even in empty booths (ambient); gear lands, pumps and erupts on your drops, and your aura grows with your combo (reactive).

### SpawnLocation
`Workspace.Map.Arena.SpawnLocation`:
- Vector3(0, 0.5, 0), 6x1x6, #3A2860, Neutral true, Duration 0.
- Orientation (0, 0, 0), so LookVector is −Z, facing the stage. Verify `dot(LookVector, (HeadlineScreen.Position − spawn.Position).Unit) > 0`.
- The server immediately pivots each booth owner to their `DeckSpot` (+ `Stage.RootHeightOffset`). A player with no booth (only possible above 8 in Studio) stays here with the WideShot camera.

### Tags  (one row per tag)
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Booth | Model | Booths | 8 | BoothIndex: number = 1..8; OwnerUserId: number = 0; Venue: number = 1; SwapBeat: number = −1; DropStartBeat: number = −1; DropEndBeat: number = −1; FansVisible: number = 4; Glow: string = "magenta"; Combo: number = 0 | booth lookup | world-builder (initial), StageService / RhythmService (runtime) |
| CrowdFan | UnionOperation (a Model if a union failed) | Booths (Booth<i>.CrowdPit) | 144 | BoothIndex: number = 1..8; FanIndex: number = 1..18 | CrowdFx bob, visibility | world-builder |
| CameraPoint | Part | Booths (8) and Arena (WideShot, 1) | 9 | BoothIndex: number = 1..8, WideShot 0 | CameraRig | world-builder |
| AgentMarker | Part | Booths (Booth<i>.DeckSpot) | 8 | BoothIndex: number = 1..8 | GameStateBridge.markers() for computer-player | world-builder |
| HeadlineScreen | Part | Arena | 1 | none | HeadlineGui target, StageFx | world-builder |

## UI Brief
**Two ScreenGuis**, ResetOnSpawn false, ZIndexBehavior Sibling.
- All sizes are Scale, with UISizeConstraint caps for desktop. Every button gets UISizeConstraint MinSize 44x44.
- Text uses UITextSizeConstraint MinTextSize 14. Clone prototypes are named `RowTemplate` (Visible false). No TextBox anywhere.
- **Glass style** (every Hud panel and Panel): BackgroundColor3 `Ui.GlassColor`, BackgroundTransparency `Ui.GlassTransparency`, UIStroke `Ui.GlassStroke` at `Ui.GlassStrokeThickness` px, UICorner `Ui.CornerPx`, text `Ui.TextColor`.
- **Fonts:** numbers `Ui.FontNumbers` (Michroma); labels `Ui.FontLabels` (Sarpanch Bold).
- **Reserved zones:** nothing sits in the top 58 px band or in the bottom-right 180x180 zone at 844x390 (Scale below).

- **`TapGui`** (DisplayOrder 0, IgnoreGuiInset true): `TapZone` (TextButton, Size 1,1, BackgroundTransparency 1, Text "", AutoButtonColor false, Selectable false). It catches every tap no DropGui element takes.
- **`DropGui`** (DisplayOrder 1, ScreenInsets DeviceSafeInsets). Hud Frames are Active false, so taps fall through to TapZone. Buttons and open panels take their taps, which never count as beats.
  - **`Hud`** (positions as Scale of the 844x390 reference):
    - **Top centre:**
      - `HypeMeter`: AnchorPoint (0.5, 0), Position (0.5, 0.164), Size (0.355, 0.072), max 420x40. Children: `Fill` (UIGradient #FF3DA8→#8A5CFF), `HypeLabel` "HYPE", `DropTag` "DROP" (lights #FFD34D when armed).
      - `CrowdMeter`: (0.5, 0.251) anchor (0.5, 0), Size (0.237, 0.056), max 300x30. Children: `Fill` #2EF2FF, `CrowdLabel` "CROWD · 6 DJs". Visible only when `ActivePlayers ≥ 2` and not in a boss.
    - **Top left:** `GoalChip` (TextButton), Position (0.019, 0.164), Size (0.28, 0.123), max 330x64.
      - Children: `Icon`, `GoalTitle` "Next: Laser Rig", `GoalProgress` "1,240 / 2,000 👏".
      - Gold stroke when affordable. A tap opens the Gear or Venue panel.
    - **Top right:**
      - `Counters`: (0.687, 0.164), Size (0.213, 0.123), max 250x64, with `CheersLabel` "👏 1,234" and `FansLabel` "👥 480".
      - `SettingsButton`: (0.91, 0.164), Size (0.071, 0.123), max 76.
    - **Right column:** `GearButton` "GEAR", Position (0.905, 0.308), Size (0.076, 0.154), max 76; a dot when something is affordable.
    - **Left column:** `LeftColumn` Frame at (0.019, 0.308), Size (0.076, 0.5), UIListLayout vertical, padding 0.017. Children, each UIAspectRatioConstraint 1.07 (64x60):
      - `StoreButton` "SHOP";
      - `VenueButton` "VENUES" (pulses when `VenueReady`);
      - `StyleButton`.
    - **Bottom left:** `BoostBar` (0.019, 0.815), Size (0.17, 0.154), horizontal: `HypeShotButton` "⚡ 2", `CrowdPushButton` "📣 1". Hidden at 0, disabled in Gap.
    - **`BeatRing`:**
      - Size (0.267, 0.267) with SizeConstraint RelativeYY, max 148.
      - Position: the projection of `DeckSpot.Position + (0, Stage.RingHeightOffset, 0)`. During the headline wide shot it tweens to (0.5, 0.62).
      - Children:
        - `TargetRing` (UIStroke circle, #F2EEFF, 3 px);
        - `ApproachRing` (2 pooled Frames shrinking from `Ui.ApproachScale` to 1 exactly on each beat, #8A5CFF turning #FFD34D on a perfect);
        - `PatternTicks` (8 tick Frames on the circumference: gold for upcoming tap beats, hollow for rests; shown on boss rows when beatHelper is on);
        - `TapHint` "TAP" (until `Tutorial.TapHintGoodTaps`, beatHelper on);
        - `JudgeLabel` (PERFECT #FFD34D / GOOD #F2EEFF / nothing off-beat; pop `Ui.JudgePopSeconds`);
        - `ComboLabel` (Position (1.12, 0.5) anchor (0, 0.5): "x4" Michroma plus "COMBO" Sarpanch, in the tier colour).
    - `DesktopHint` chip under the ring, "SPACE or CLICK on the beat" (keyboard or mouse only, first track only).
    - `HoloTagButton` (TextButton, Size (0.25, 0.1), max 300x52, glass with a gold stroke when affordable): placed by HoloShop over the hologram anchor; Visible only while a hologram shows.
    - **Boss HUD:**
      - `TugBar` replaces HypeMeter at the same place during boss rows: `YouFill` (your glow colour), `VoltFill` (the rival's tugHex), `Knot`, `YouLabel` "YOU", `VoltLabel` "DJ VOLT".
      - `SongBar` replaces CrowdMeter: Fill #FFD34D, `SongLabel` "Midnight Rush · 150 BPM".
    - **Cards:**
      - `PayoutCard` (near Counters: "+2,400 👏" then "+36 👥", Motion Pop and count-up; "PERFECT DROP" line);
      - `DropBanner` ("DROP! x3" above the ring);
      - `HeadlineBanner` ("HEADLINE DROP · 6 DJs on beat · everyone x2");
      - `MovingDayCard` ("CLUB · ×2 👏 · gear up to LV 10 · 3 new gear");
      - `BossResultCard`;
      - `FanMailCard`, `ToastStack`, `ShoutBanner`.
  - **Progressive reveal** (Hud reads attributes):
    - Minute one: only HypeMeter, GoalChip and BeatRing.
    - `Counters` appear at the first Cheers.
    - `GearButton` appears when any gear is first affordable.
    - `LeftColumn` appears at TutorialStep 3.
    - `CrowdMeter` appears when ActivePlayers ≥ 2.
    - `BoostBar` appears when a token is owned.
  - **Goal logic** (one goal; first match wins):
    1. No drop yet: "Next: First drop" / "Tap on the beat", then "Fill the HYPE bar".
    2. A gear level is affordable now: "Next: <gear>", chip gold, hologram shown.
    3. The cheapest unowned unlocked gear: "Next: <gear>" / "<cheers> / <price> 👏".
    4. Every unlocked gear owned and the next venue exists: "Next: <venue>" / "<fans> / <needed> 👥" (gold when VenueReady).
    5. Otherwise the cheapest level-up: "Next: <gear> LV <n>".

    Player words only: no percentages, no seconds, no internal names.
  - **Panels** (glass, centred, anchor 0.5, Size 0.6x0.72, MinSize 300x260; `Title`, `CloseButton`, `List` ScrollingFrame; open with `Sfx.PanelOpen`, Motion Settle; close with `Sfx.PanelClose`, Motion Leave):
    - `GearPanel`: `List.Row_<id>` with:
      - `Icon` (ViewportFrame of the GearPreview);
      - `NameLabel`; `LevelLabel` "LV 3 / 10" with `LevelBar`;
      - `EffectLabel` (row.words); `CostLabel`; `BuyButton`;
      - `StatusLabel` ("ON STAGE", or "At the Club" for locked rows).
    - `VenuePanel`:
      - `CurrentLabel`, `NextLabel`;
      - `FansBar` (fans / fansRequired) with `FansLabel`;
      - `GearChecklist` (one icon per unlocked gear, ✓ when owned);
      - `UnlockList` ("×2 👏", "Gear up to LV 10", "New: Laser Rig, LED Wall, Mirror Ball", "Crowd: 60");
      - `KeepNote` "Your whole rig comes with you";
      - `BookButton` (enabled when VenueReady).
    - `StylePanel`: `List.Row_<id>` swatches with `SelectButton` and `LockLabel` ("🏆 1", "Day 3", "Festival", "VIP").
    - `StorePanel`: `List.Row_<Key>` with `NameLabel`, `BlurbLabel` (exactly what it gives), `PriceLabel` from `Price_<Key>`, `BuyButton` ("Owned ✓").
    - `SettingsPanel`:
      - `ReducedMotionButtons` (Auto / Off / On), `CameraKickToggle`;
      - `MusicDown` / `MusicUp` + `MusicLabel`; `SfxDown` / `SfxUp` + `SfxLabel`;
      - `BeatHelperToggle`, `EffectsButtons` (Auto / Low / Mid / High);
      - `OffsetDown` / `OffsetUp` + `OffsetLabel` "+30 ms", `CalibrateButton`, `BeatClickToggle`;
      - `LineupButton` (held wide shot);
      - `InviteButton` (`SocialService:PromptGameInvite`, shown only if `CanSendGameInviteAsync`).
    - `CalibratePanel`: `CalibratePad` (big TextButton 0.5x0.4), `ResultLabel`, `ApplyButton`.
- **Split of work:**
  - Scripter wires names, Visible, Text, every handler, prompts, the projection and the reveal. Every value comes from attributes.
  - ui-designer polishes the glass, strokes, glow on the ring, fonts, glyph readability and the 44 px targets. ui-designer also checks text contrast on glass over the brightest drop frame.
- **No gambling look:** no spinning reveals, no "???", no coin cascades.

## Signature Moments
Times are at 120 BPM (1 beat = 0.5 s).

1. **Your Drop** (first one at about 0:15, then every 10-40 s).
   - **Meter full** (≥ 4 beats before the downbeat): DropTag lights gold, hands rise in the pit, `Sfx.Riser`, BuildFilter sweeps over `Meter.RiserBeats`.
   - **The hush** (downbeat − 0.4 s): music to `Hush.MusicVolume`, `HushKick`, your booth's lights dim to 40% in 0.1 s, and `HushSpot` lights your DJ in chrome white.
   - **DROP** (the downbeat):
     - sound: `DropHit` plus `CrowdRoar`; the music is back at full;
     - camera: punch (if cameraKick);
     - stage: lasers fan, PyroBurst, Confetti, the LED Wall bursts from the centre;
     - DJ: emote "cheer", the aura flares;
     - "DROP! x3".
   - **Eruption** (8-16 beats): lights pulse on the beat, lasers sweep ≤ 2.5/s, confetti drifts; taps pay ×3+.
   - **Payout** (DropEndBeat): `PayoutChord` plus `Applause`; PayoutCard "+n 👏 +n 👥" counts up. The goal chip turns gold if something is now affordable.
   - **First time only:** the Taste (every gear hologram for 8 beats).
   - **Reduced Motion:** no punch or shake, a fixed laser fan, PyroGlow, a third of the confetti. Audio, hush and payouts are unchanged.
   - **Builders:** scripter (RhythmService, MusicSync, StageFx, CameraRig, Hud, HoloShop); world-builder (HushAtt/HushSpot, Assets.Fx, the gear emitters).
2. **Gear Arrives** (about 1.2 s).
   - The hologram (ForceField, ultraviolet, shimmer) hangs at its anchor with its tag. Tapping the tag fires Gear_Buy.
   - On the next downbeat the piece drops on a Beam cable (0.8 s), settles, kicks up a GearLand dust ring, clunks (`GearCable`) and plays its test effect (`GearTest_<id>`).
   - A fan joins the pit every 2 levels. Later levels raise its tier: more beams, more sparkle.
   - **Builders:** world-builder (templates, GearPreview); scripter (StageService, StageFx, HoloShop).
3. **The Headline Drop** (about every 70-110 s).
   - **Build-up:** the LED wall CrowdBar fills. HeadlineStartBeat is set ≥ 4 beats ahead (the track's own drop when one is within 16 beats, else the next phrase). Every client gets the riser and the hush.
   - **The drop:** the camera eases to the lineup for 16 beats (unless a boss row or an open panel is active; Reduced Motion fades). The LED wall plays HeadlineBurst, the SkyRig fans across the row, every booth fires at once, and WingLights turn gold. Banner "HEADLINE DROP · 6 DJs on beat · everyone x2".
   - **After:** contributors get the co-op Cheers and Fans card.
   - **Builders:** scripter (SetService, StageFx, CameraRig); world-builder (SkyRig, HeadlineScreen).
4. **DJ VOLT** (every 3 tracks, about 38 s).
   - **Intro** (in the 5 s gap): `BossRewind` then two `BossToms`. VOLT's pixel face slides onto the LED wall (Motion Settle, 2.5 s). The HUD swaps HYPE for the YOU vs DJ VOLT tug bar and CROWD for the song bar "Midnight Rush · 150 BPM". Gold ticks on the ring mark the "1101" pattern.
   - **During:** your tug bar moves with your boss hits against VOLT's pace. Lights pulse every other beat (150 BPM rule).
   - **Win:** `CrowdChant`, VOLT bows, confetti, BossResultCard "+n 👏 +n 👥 🏆", trophy +1 on your NamePlate; first win unlocks the Lime glow.
   - **Loss:** `CrowdAww` then `Applause`, "So close! Next Boss Set soon".
   - **Builders:** scripter (SetService, RhythmService, StageFx RivalPanel, Hud); world-builder (HeadlineGui frames).
5. **Moving Day** (Venue_Book).
   - On the next downbeat (SwapBeat), the camera pulls back and pushes in over 3 s (`VenueDoors`, `CrowdChant`). The backdrop swaps, the pit fills to the new base, and the grade tint changes.
   - Then the roll call: every piece of your gear plays its test effect, one per beat. Your whole rig powers up in the new room.
   - MovingDayCard; everyone else sees your booth change and a ShoutVenue.
   - **Builders:** scripter (StageService, CameraRig, StageFx); world-builder (venue templates).

## Build Order
1. **world-builder, first:** the drop voxel palette (`src/drop/palette.mjs`) and the assets to author; then the templates (11 Gear, 5 Venues, GearPreview copies) and the 12 `Assets.Fx` templates. The scripter's visuals depend on these exact names.
2. **In parallel:**
   - **world-builder:**
     - Arena, Wings, Booth1..8 (DeckSpot, CameraPoint, AnchorRoot attachments including FillAtt/FrontFill and HushAtt/HushSpot, CrowdPit), SpawnLocation;
     - Lighting (NightSky, Atmosphere, StageBloom, VenueGrade) at the exact values, tags, `StreamingEnabled = false`;
     - SoundService DropMusic + BuildFilter, BeatClick, CrowdBed;
     - the camera-frame captures, including one at 844x390 from Booth4 in the Garage to judge readability.
   - **luau-scripter:**
     - Remotes (7);
     - Shared config (Balance, Content, Products), RhythmMath (+ selfTest), DayMath;
     - PlayerSchema, RateLimiter, the PlayerData port, Analytics, StageService, SetService, RhythmService, ProgressionService, MonetizationService;
     - Main with DevHooks and `lightFloor()`.
3. **luau-scripter:** the TapGui and DropGui hierarchy, DropClient and the 12 Client modules (HoloShop included). Cross-check that every FireServer path and payload matches its handler. `DevHooks MathCheck` returns "ok", and `DevHooks LightFloor` returns "ok".
4. **Music** (can trail; the game is complete on silent rows):
   - world-builder `search_asset` finds 4 instrumental tracks (no vocal samples; the first about 100 BPM) and 1 faster boss track from Roblox's licensed music library.
   - The Game Master verifies the ids with `ContentProvider:PreloadAsync` and writes them into the game's `content/assets.json` `verified`.
   - The scripter measures BPM, audioOffset and musicDrops. Use the listed BPM where the asset shows one, then confirm with a Studio Client chunk: an `AudioPlayer` → `AudioAnalyzer` probe logs `PeakLevel` onsets over 20 s. The inter-onset median gives the period and the first onset gives the offset.
   - The rows are filled in, and the same verification runs for SFX ids.
5. **Then:**
   - review (Foreman C1 stays HIGH until real product ids);
   - UI polish;
   - playtester: Test 4 lighting floor; Test 7 with `DevHooks Showcase(true)` for BaseParts under `Workspace.Map` ≤ 700, the enabled-lights count on an effects-Low client ≤ `Fx.MaxLightsLow`, and the FPS read;
   - computer-player.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Arena | 25 | Floor, StageDeck, Barricade ×4, Trusses ×9, TopBeam ×4, HeadlineScreen, HeadlineFrame, SkyRigBody, SkyRigHeads, WideShot, SpawnLocation |
| Wings | 6 | 2 × (Tower, Grille, WingLights) |
| Booths (static) | 248 | 8 × 31 (deck 2, NamePlate, DeckSpot, CameraPoint, AnchorRoot, GlowStrip, Backdrop ≤ 6, 18 fans); the Space backdrop is ≤ 6 too |
| Gear (runtime, worst case) | 216 | every booth owns all 11 gear: 8 × 27. Gear is kept and only grows, but parts per piece are fixed, so level 25 at the Space Stage costs exactly what level 1 does |
| Taste preview (client-local, `ClientFx`) | 27 | one client, 8 beats, once per player |
| Next-gear hologram (client-local, `ClientFx`) | 4 | one piece at a time (largest template is 4 parts) |
| Reserve | 174 | |

Total 700 of 700, hard limit 3,000.
- **Worst case under `Workspace.Map`:** 495 server parts (Showcase) + 31 client-local = 526.
- **Outside the count:** player characters, and the templates, GearPreview and Assets.Fx (in ServerStorage/ReplicatedStorage, outside Workspace).
- **Where the intensity comes from:** ParticleEmitters, Beams, lights, Bloom and SurfaceGuis, not parts.

**Lights budget** (instances, worst case with every gear kept):

| Group | Lights |
|---|---|
| SkyRig | 2 |
| WingLights | 2 |
| FrontFill | 8 |
| Backdrop lights (≤ 2 per booth, Stadium) | 16 |
| lasers + mirrorball | 16 |
| Aura (client) | 8 |
| HushSpot (only for 0.4 s) | 8 |

That totals ≤ 52 steady, against `Fx.MaxLightsHigh` 60. Low keeps your booth plus the SkyRig, ≤ 10; Mid keeps ≤ 24.

**Particles on Low:**
- Your drop: ≤ about 110 (each burst ≤ 40 × 0.3 scale).
- Other booths: Confetti only (12 each).
- Steady state: ≤ about 250 live.

## PLAY-TEST WALKTHROUGH
Goal: as a new player, tap to your first drop, buy your first gear from its hologram, take part in a headline drop, and book the Club while keeping your gear.

**Proof:** read with execute_luau, `datamodel_type: "Server"`, within 20 seconds of the last step:
- `Players.<name>` attribute `VenueIndex` = 2;
- `Players.<name>` attribute `Gear_lightbars` ≥ 1;
- `Players.<name>` attribute `TutorialStep` = 3;
- `ReplicatedStorage` attribute `HeadlineDrops` ≥ 1.

Backup: `Players.<name>` attributes `Drops ≥ 1` and `Fans ≥ 1`.

**Rhythm transport:** computer-player cannot hit beats through MCP latency, so it uses the Studio-only DevHook `Window "slot"`. The server then judges the first tap in every beat slot as at least Good. Taps still go TapZone → BeatInput → `Rhythm_TapBatch` → RhythmService, so the real input path is tested. DevHooks exist only when `RunService:IsStudio()`.

**Controls:**
- Tap: click `Players.<name>.PlayerGui.TapGui.TapZone` (`user_mouse_input` with the instance path), or Space (`user_keyboard_input`).
- Buttons: `Players.<name>.PlayerGui.DropGui.Hud.HoloTagButton`, `DropGui.Hud.GearButton`, `DropGui.GearPanel.List.Row_lightbars.BuyButton`, `DropGui.Hud.LeftColumn.VenueButton`, `DropGui.VenuePanel.BookButton`, `DropGui.VenuePanel.CloseButton`.
- DevHooks: `return game.ServerStorage.DevHooks:Invoke("<Op>", ...)` (Server).

**Hazards per zone:** Workspace.Map.Arena: none | Workspace.Map.Booths: none | Workspace.Map.Wings: none. No damage exists anywhere. The character is anchored on its deck, so "cannot walk" is expected.

**Steps** (solo, so BoothIndex 4, cx −12):
1. **Start play and spawn** at `Workspace.Map.Arena.SpawnLocation`. Within 10 s expect:
   - `DataState = "Ready"`, `BoothIndex = 4`, `TutorialStep = 0`, `Cheers = 0`, `Fans = 0`, `VenueIndex = 1`, `LevelCap = 5`, `Difficulty = "Easy"`;
   - HumanoidRootPart within 4 studs of (−12, 7.5, −28) (`Workspace.Map.Booths.Booth4.DeckSpot` + 3);
   - `Booth4.OwnerUserId` = your UserId;
   - ReplicatedStorage `SetState = "Playing"` within 6 s;
   - Client read: `workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable`.

   If `BossActive` is true, wait for the next track.
2. **Lighting floor.** Server: `DevHooks:Invoke("LightFloor")` → expect "ok". Then `screen_capture` once: the DJ avatar, the deck, four fans and the HYPE bar are distinguishable (a human-eye check; note it either way).
3. **Slot window.** Server: `DevHooks:Invoke("Window", "<name>", "slot")` → expect "ok slot" and player attribute `DevWindow = "slot"`.
4. **First hits.** Click TapZone 3 times about 1 s apart. Expect within 2 s: `TapsScored >= 1`, `Hits >= 1`, `TutorialStep = 1`, `Cheers >= 1`.
5. **First drop.** Keep clicking TapZone (one click every 0.6-1.5 s) until `Drops >= 1` (expect ≤ 12 clicks). Expect:
   - `Booth4.DropEndBeat > Booth4.DropStartBeat` and `TutorialStep = 2`;
   - after the drop ends (≤ 10 s more of clicking), `Fans >= 10`.
6. **Hologram.** Keep clicking until `Cheers >= 50`, then stop clicking. Expect:
   - `DropGui.Hud.HoloTagButton.Visible = true`, and its Text contains "Light Bar" and "50";
   - Client read: `Workspace.Map.Booths.Booth4.ClientFx.Hologram_lightbars` exists.
7. **First gear.** Note Cheers as C1. Click `DropGui.Hud.HoloTagButton`. Within 3 s expect:
   - `Gear_lightbars = 1`, `Cheers = C1 − 50`, `TutorialStep = 3`;
   - `Workspace.Map.Booths.Booth4.Gear.lightbars` exists with 4 BaseParts;
   - `DropGui.Hud.LeftColumn.Visible = true`.
8. **Headline drop.** Server: `DevHooks:Invoke("FillCrowd")` → expect ReplicatedStorage `CrowdMeter = CrowdTarget − 1`. Click TapZone twice. Expect `HeadlineArmed = true`, then `HeadlineDrops >= 1` within 12 s.
9. **Venue, gear kept.**
   1. Server: `DevHooks:Invoke("Fans", "<name>", 2500)`, then `DevHooks:Invoke("Gear", "<name>", "haze", 1)`, `("Gear", "<name>", "speakers", 1)`, `("Gear", "<name>", "confetti", 1)`. Expect `VenueReady = true`.
   2. Stop clicking; note Cheers as C2.
   3. Click `DropGui.Hud.LeftColumn.VenueButton` → `DropGui.VenuePanel.Visible = true` and `BookButton` active.
   4. Click `DropGui.VenuePanel.BookButton`. Within 3 s expect:
      - `VenueIndex = 2`, `LevelCap = 10`, `Booth4.Venue = 2`, `Booth4.Backdrop:GetAttribute("VenueId") == "club"`;
      - `Cheers >= C2` (nothing reset), `Gear_lightbars = 1`;
      - `Booth4.Gear` still holds 4 Models (lightbars, haze, speakers, confetti), with `Booth4.Gear.lightbars` still at 4 BaseParts.
10. **Optional, report only.** `DevHooks:Invoke("Track", "boss1")`, then `DevHooks:Invoke("AutoGroove", "<name>", true)`. Expect `DropGui.Hud.TugBar.Visible = true` during the boss and `BossClears >= 1` after it ends. Then `AutoGroove false` and `Window normal`.

**Abort if:**
- `BoothIndex` is not set within 15 s;
- `SetState` is never "Playing" within 15 s;
- `DevHooks LightFloor` returns anything but "ok" (the build is too dark);
- `TapsScored` is still 0 after 5 clicks with `DevWindow = "slot"`;
- `Drops` is 0 after 30 scored hits;
- `VenueReady` stays false after step 9's grants;
- the camera is not Scriptable;
- the output shows any error from Main or a Service.

## Risk Areas
- **A dark scene goes muddy on cheap phones in sunlight, or ships black (this studio did once): HIGH, mitigated.**
  - Readability rides on the ambient floor (lumas 0.32 / 0.39, Brightness 1.2, exposure +0.3), not on local lights.
  - Every DJ has a FrontFill. Bloom only affects Neon. Venue tints are near-white.
  - `lightFloor()` is checked at Studio boot, by the playtester and by the computer-player (step 2).
  - world-builder captures Booth4 at 844x390 in the Garage.
- **A no-reset incremental can stall (nothing affordable) or explode (everything trivial): MEDIUM.**
  - Fans pace the venues and drops earn them, which skill bounds.
  - Level caps rise per venue; meter gain capped (`Meter.MaxGainMult`); drop gap; `Economy.MaxStackMult`; Cheers capped below 2^53.
  - Analytics VenueReady / CapReached / VenueBooked give economy-designer the stall measurement in Phase 3. The defaults are first guesses.
- **Audio latency (mobile, Bluetooth up to about 250 ms): MEDIUM.** Judgement uses the server clock, not the audio. The visual ring is offset by calibration, Easy windows apply in the first minutes, and the windows are generous.
- **BPM, offset and music drops of licensed tracks are unknown until measured: MEDIUM.** Rows carry soundId 0 until verified and measured. The game is fully playable silent with the ring and BeatClick. The AudioAnalyzer probe is Studio-only.
- **Unauthorized audio is silent with no error.** PreloadAsync verification before any id enters a row (C3 gate). After `Sync.LoadTimeoutSeconds` the BeatClick turns on by itself.
- **The timestamp payload (the one non-index payload).** Bounded to receive time, monotonic, one score per beat, rate-capped. Rests punish blind tapping. A perfect bot equals a perfect human. The luau-reviewer must see these checks in the handler (R3).
- **Metadata drifting into the phonk/aura or battle clusters: MEDIUM.** The forbidden-word list in Originality applies to title, description, keywords, badges and update names. The aura stays a visual.
- **Low-end phones with every gear kept: MEDIUM.**
  - Fixed parts per gear; the lights cap per quality; particle scale and the 40-particle burst cap.
  - `BulkMoveTo` for fans; no streaming of extra parts.
  - Test 7 runs `Showcase(true)` and reads parts, lights and FPS.
- **Photosensitivity.** Flash and sweep caps, the 150 BPM halving, the hush as a single dim, no white or red full-screen flash, Reduced Motion following the device. ui-designer and the reviewer both check.
- **Fonts.** Michroma and Sarpanch are Roblox built-in families; if either fails to load, `Ui.FontFallback`.
- **ForceField material on holograms** is a named exception to the voxel material rule: client-local, non-collidable, never saved.
- **Locked camera framing and the projected ring differ per aspect ratio.** The world-builder's capture acceptance checks it, and the projection recomputes on viewport resize.
- **`Humanoid:PlayEmote` and the Neck-C0 nod can fail on some avatars.** pcall; cosmetic. R15 only (studio_ui gate).
- **8 booths.** Max Players 8 (studio_ui gate). A 9th Studio client gets the crowd view and the StageFull toast.
- **Server hitch.** The beat index is derived from time, so missed beats are processed in order and nothing double-pays (lastScoredSlot).
- **The orthographic camera and animated images (RDC 2026).** Behind `Camera.UseOrthographic`; never required.
- **Script count (28).** The client is split by concern; new content is a config row (tracks, rivals, gear, venues, glows).

## Mobile Checklist
- [x] every action has a touch path (tap anywhere; HUD, hologram tag and panel buttons; touch controls disabled because the avatar never moves)
- [x] UI Scale-based, 44 px MinSize on every button, text ≥ 14 px, ScreenInsets DeviceSafeInsets, LandscapeSensor, top band and bottom-right zone kept clear
- [x] parts under budget (526 worst case of 700; hard limit 3,000)

## WAITING ON AIDEN
- { "gate": "universe", "ask": "When HYPE DROP is scheduled (after Giant Pumpkin's Drop 5), create its universe once in Studio (Baseplate > Publish to Roblox as a new experience, Private).", "since": "2026-10-21" }
- { "gate": "studio_ui", "ask": "Experience Settings for the new universe: Places > Max Players 8; Avatar > R15 only; Security > Enable Studio Access to API Services.", "since": "2026-10-21" }
- { "gate": "pricing", "ask": "Create and price 2 game passes (2x Cheers: doubles Cheers, never Fans; VIP Booth: Gold glow and nameplate trim, cosmetic) and 2 developer products (Hype Shot: fill your HYPE meter once; Crowd Push: +25% to the server's Crowd meter), then send the 4 ids; and decide whether an auto-tap pass exists at all (architect recommends no).", "since": "2026-10-21" }
- { "gate": "questionnaire", "ask": "Answer the maturity questionnaire as Minimal: an all-ages neon DJ stage show with instrumental licensed music (no vocals), a friendly robot rival DJ, no violence, blood, fear, romance, crude humour, alcohol or smoking; built-in chat only (no free-form creation); no paid random items; no paid trading.", "since": "2026-10-21" }

ARCHITECTURE COMPLETE
