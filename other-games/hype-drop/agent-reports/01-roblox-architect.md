# HYPE DROP — Architecture Document
Cycle: 1 | Studio: not provided (paper-only blueprint; Studio time belongs to Giant Pumpkin) | Report path: T-Interactive/games/drop/reports/01-roblox-architect.md
Architecture: none | Task: New game (TYPE A): the full architecture for DROP (working title), a rhythm clicker where players build a crowd's hype to the beat drop; Aiden chose the concept 2026-10-21 ("as action packed and visually appealing as possible"); paper only, built after Giant Pumpkin Drop 5 (Thu 5 Nov 2026)
Task type: A | Genre: rhythm clicker / incremental (interface-driven, visually intense), chosen by Aiden 2026-10-21
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: online (Roblox omni-search API at apis.roblox.com, 13 phrasings, live counts 2026-10-21; games.roblox.com/v1/games for loops and visits)
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 700 (hard limit 3,000; actual before this cycle 0: no place exists yet)

## Core Concept
Up to 8 players stand behind DJ decks in a row of booths on one festival stage, under one giant shared LED wall. Each player taps anywhere on the screen in time with the server's DJ set. On-beat taps earn Cheers, build a combo and fill your own hype meter. When the meter is full, your booth DROPS on the next bar. Every on-beat tap from every player also fills one shared Crowd meter, and when that fills the whole arena gets a HEADLINE DROP on the next phrase.

Cheers buy stage gear. Each piece is a voxel model that lands on your booth and joins the show (speakers that pump, lasers that sweep, spark jets, LED panels, a mirror ball). A new player's screen starts calm; after an hour it is a light show. Booking the next venue (Garage, Club, Festival, Stadium, Space Stage) resets your gear for a permanent multiplier and gives your booth a new look, right next to everyone else's.

Why this angle: Roblox clickers pay per click. Here, pay comes per beat, so spam fizzles and auto-clickers cannot break the economy. Roblox rhythm games are mostly solo or 1v1 lane charts. This one is a single-button, co-op crowd game with an incremental economy you can see on stage.

## Originality Check
Searches (all `apis.roblox.com/search-api/omni-search`): "DROP", "rhythm clicker", "DJ simulator", "beat drop", "hype clicker", "concert simulator", "DJ tycoon", "drop the beat", "bass drop", "hype drop", "crowd hype stage", "hype DJ", "beat drop DJ", "Aura Dance Battles". None of them returned a game with a beat-timed clicker plus a shared drop.

| Similar game | Its loop | Ours differs: loop | Ours differs: metadata | Ours differs: place structure |
|---|---|---|---|---|
| Funky Friday (2.02B visits, ~1.9K online, 1.98M upvotes) | FNF-style 4-lane arrow charts, 1v1 battles | One button, tap anywhere on the beat; no note charts and no opponent; co-op shared drop; incremental gear and prestige | Never "Friday", "FNF", "battle" or "arrows"; the icon is a voxel stage blowing up, not two singers | A row of 8 booths facing one crowd under a shared LED wall, not paired battle pads |
| [🎃] +1 Aura Per Click (113M visits, ~2.7K online) | Click for aura, treadmills, rebirth | Clicks pay only on the beat (spam fizzles); rebirth is a venue move you can see; the upgrades are the visuals | Never "+1", "per click" or "aura" | Locked-camera stage booth, not an open treadmill/obby map |
| Phonk Clicker 🎵 (5.9M visits, ~80 online) | Click for cash, upgrades, rebirth; Lucky Blocks unlock tracks | Timing is the skill; no Lucky Blocks and no randomness of any kind; music is a shared server set | Never "phonk" or "clicker" in the title | 3D stage show, not a single click button |
| [🎶] ClickBeats (4.9M visits, ~80 online) | Compose songs note by note; play community songs | No editor and no UGC (that would be Free-Form Creation); one curated set | No "create your own songs" | Fixed festival stage, not a studio editor |
| BEAT BOUNCE 🎶 (531M visits, ~2.6K online) | Geometry-Dash tap-to-jump over obstacles, level editor | No platforming, obstacles or death; a stage show | Not "geometry dash", "levels" or "dash" | No course; a stationary booth and a crowd |
| [UPD] Aura Dance Battles 🔥 (~5.1K online, Minimal) | 1v1 dance battles, aura voting | No battles, no voting on players; co-op crowd | No "battle", "aura" or "dance-off" | Booth row, not a battle ring |

Concert showcases (Concert Stage V3/V5, Create a CONCERT, DJ Starlight Stadium Stage, Sound System Simulator, Rise to Fame Music Tycoon) are stage props with no beat loop, or a tycoon without rhythm. Ours is the beat loop.

Verdict: PASS. No listed hit shares our loop: per-beat pay with a personal drop plus a shared headline drop, and visible gear as the upgrade. Our metadata and place layout also differ from each.

Title finding: the bare title "DROP" is a problem, not because one game owns it but because the word belongs to a different cluster. The omni-search for "DROP" is all droppers and falls: The Dropper (367K upvotes), DROPPER HELL, Realistic Phone Drop Test (~12.2K online), Drop a Fruit, Dropper 🌈 300 Levels. Players and the recommender would read "DROP" as a falling obby, which is metadata that mismatches gameplay (deprioritized). Searches for "hype drop" and "beat drop DJ" found no music game with those titles. Titles for Aiden (the final name is his):
1. **HYPE DROP** (recommended; used in this document). Icon: a voxel DJ with arms up behind a glowing deck, laser fan and confetti, "DROP!" in bold. Thumbnail: a calm garage booth on the left against a full Space Stage light show on the right.
2. **Drop the Beat!**. Icon: a giant voxel speaker cone mid-pump with a beat ring. Thumbnail: 8 booths erupting together under the headline wall.
3. **Build the Drop**. Icon: a hype meter at 100% with sparks. Thumbnail: the wide lineup shot at the headline drop.

Description line 1: "Tap on the beat to hype the crowd. Fill the meter and the beat DROPS, and every upgrade adds lasers, sparks and screens to your stage." Keywords: rhythm, DJ, beat drop, stage, concert, tap, music, co-op.

## Content Label
Minimal. What we will not put in:
- **Blood or violence:** none. No Health changes anywhere, no weapons. "Pyro" is cold-spark fountains and sparkle fireworks.
- **Fear:** none. No dark horror, no jump scares. The stage is at night, but the ambient light is always readable.
- **Gambling look:** none. No wheels, reels, crates, lucky blocks, reveal delays or odds. Nothing is random and paid. Gear is bought by name at a shown price.
- **Romance:** none. No couples, no dance partners.
- **Crude humour:** none.
- **Club venue:** an all-ages dance venue. No bar, drinks, bottles or smoking. The "haze" is stage haze.
- **Music:** instrumental only, from Roblox's licensed music library (no lyrics, so no explicit lyric risk).
- **Free-form text or drawing:** none. No TextBox anywhere. Names on booths are the Roblox DisplayName set by the server. Chat is TextChatService only. Glows are picked from a list.
- **Media feed with rewards:** none.

Photosensitivity rule (not a questionnaire item, but required): no light or UI flash faster than `Fx.MaxFlashHz` (3 Hz), no full-screen white flash, and a Reduced Motion setting.

PolicyService descriptors Aiden declares: none. There are no paid random items and no trading, so no PolicyGate is needed. If either is ever added, it needs a fail-closed PolicyGate first.

## Kit Composition
Base: none. The petsim kit is the wrong base: it is built around eggs (paid random items), pets and trading. Its custom trade chat is a Free-Form risk, and it brings its own ProcessReceipt and a PROFILE_KEY trap. A rhythm clicker would delete almost all of it and inherit its hazards for nothing.

Reused studio code (not a kit, read-only from `T-Interactive/games/giant-pumpkin/src-mirror/`):
- `RateLimiter` verbatim.
- `DayMath` verbatim.
- `PlayerData` port: field lists replaced (see Player Data); keep the session lock, withRetry, autosave, BindToClose, Memory store in Studio, migrations, the reconcile that refuses fractional numbers, `saveNow`, and the dev ops.
- `MonetizationService` port: the one ProcessReceipt, receipt ledger, pass cache, `Price_<Key>` attributes.
- `Analytics` port: new funnel steps.
- Client `ButtonFeel` and `Sfx` ports (pooled 2D sounds, verified ids only, 0 means silent).

Rewritten: none (there is no kit).

Hazards to avoid (kit-hazards.md):
- A second `ProcessReceipt`: exactly one assignment, in `MonetizationService.init`.
- A custom trade or chat channel: none.
- The client-grant trap: nothing runs on PromptPurchaseFinished except closing UI.
- The PROFILE_KEY lesson: `Data.StoreName` never changes after launch, even if the title changes.
- Unauthorized audio: every music and SFX id must be in the game's `content/assets.json` `verified`, proven with `ContentProvider:PreloadAsync` → `AssetFetchStatus.Success` in this game's own place, as Giant Pumpkin did. Unverified rows stay 0 and silent.
- `Permissions.UsePermissions`: not applicable (no admin suite).

## Retention Design
- **First 60 s (bounce):**
  - 0:00: you spawn already behind your DJ deck with a locked camera on your booth (a dim garage with a bare bulb and 4 fans). The music plays, and a big ring in the centre shrinks onto a target ring on every beat while a ghost hand taps it. No reading needed.
  - 0:03: your first tap pops "PERFECT", the fans bounce and the hype bar jumps.
  - 0:08-0:15: the first meter fills twice as fast (`Meter.FirstDropMult`). On the next bar the music muffles for 4 beats, "DROP IN 4·3·2·1" shows, then the FIRST DROP hits: confetti from the deck, a camera punch, the crowd jumps, your avatar dances, and a hologram preview of every gear piece flashes on your stage for 8 beats ("the Taste"). The burst pops "+10 👏".
  - 0:25-0:45: the Quick Buy button glows "🔊 Bass Stacks 40". One tap and the speakers drop onto the stage on the next downbeat and start pumping, and a 5th fan appears.
  - 0:60: your second drop, now with speakers.
- **Visible progress every 30 s:**
  - Cheers tick on every hit.
  - Combo tier colours (10/25/50/100).
  - The hype meter (a personal drop about every 20-40 s).
  - The shared Crowd meter (a headline drop about every 70-110 s).
  - Quick Buy shows the next goal and lights up when affordable.
  - A new gear level about every 1-3 minutes early on, each visibly brighter or bigger.
  - The crowd grows one fan per gear level, up to 18.
  - The venue progress bar.
  - A Boss Set every 3 tracks (about 4 minutes).
- **D1 return reasons:**
  - Fan Mail: offline Cheers from your passive gear, at `FanMail.OfflineFraction` of the online rate, capped at 8 h, paid on join with a card.
  - Gig Days streak: your first headline drop of each day advances a 7-day ladder (`Content.StreakDays`); day 3 unlocks the Sunset glow and day 7 the Aurora glow.
  - Today's Request Track: one set track pays ×1.5 for everyone that day.
  - The half-built venue progress bar.
- **Weekly live-ops slot:** Saturday 16:00 UTC (Home traffic peaks on Saturday). A "Weekend Headliner" `Content.Tracks` boss row with `availableFrom`/`availableUntil` (Sat 16:00 to Mon 00:00) takes every second boss slot, and clearing it unlocks a limited `Content.Glows` row. Always a config row, never a new system.

## Core Loop
1. **Tap on the beat.** `Rhythm_TapBatch` sends tap times; the server bounds each time, scores only the first tap per beat, and treats a tap on a rest beat as a miss.
2. **Feedback.** The client predicts PERFECT, GOOD or fizzle instantly with the shared `RhythmMath`; the server's verdict lands about 0.2 s later in attributes. Feeling: being in the groove.
3. **Climb.** Combo and hype meter climb and Cheers tick (`perHit`). Every hit also feeds the server Crowd meter.
4. **Your drop.** When the meter is full, your booth drops on the next bar for 8 beats at ×3 or more, with a burst. Feeling: payoff.
5. **Buy gear.** `Gear_Buy` sends an index; the server checks level < 5, venue unlocked and cheers ≥ cost. The gear lands on the next downbeat and makes hits, drops or the meter better. Feeling: my show is growing.
6. **Headline drop.** When the Crowd meter is full, everyone drops on the next 16-beat phrase. Contributors get a co-op bonus and a ×2 section. Feeling: we did it together.
7. **Boss Set** every 3 tracks: a faster, patterned track (rests must not be tapped) with a clear target and a big reward. Feeling: mastery.
8. **Book the next venue.** When venue earnings reach the threshold, `Venue_Book` resets gear and Cheers for a permanent ×. You get a new booth look in front of everyone. Feeling: status.

## Service Architecture
27 scripts.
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
  Assets (Folder): GearPreview (Folder of 11 Models, the same parts as the gear templates; client Taste + panel ViewportFrames)
ServerStorage
  Templates (Folder): Gear (11 Models: speakers .. hologram), Venues (5 Models: garage .. space)
  DevHooks (BindableFunction, created by Main only when RunService:IsStudio())
SoundService
  DropMusic (Sound, Looped false, Volume 0.8) with BuildFilter (EqualizerSoundEffect, Enabled false)
  BeatClick (Sound, SoundId = Balance.Audio.BeatClickContent)
StarterPlayer.StarterPlayerScripts
  DropClient (LocalScript)
  Client (Folder of ModuleScripts): ClientState, BeatInput, MusicSync, CameraRig, StageFx, CrowdFx,
    Hud, Panels, Notify, ButtonFeel, Sfx
StarterGui
  TapGui (ScreenGui): TapZone (TextButton)
  DropGui (ScreenGui): Hud, panels, cards (UI Brief)
Workspace
  Map (Folder): Arena, Wings, Booths (Booth1..Booth8)
```

### Scripts Detail
**Main (Script) — ServerScriptService.Main**
- Purpose: boot and player lifecycle.
  - Asserts: config validity (every `Content.Tracks` row has `Rhythm.GoodWindowSeconds < 30 / bpm`), `Balance.Data.StoreName == "HypeDropPlayer_v1"`, the 7 remotes, `ServerStorage.Templates.Gear.<id>` for every gear row, `ServerStorage.Templates.Venues.<id>` for every venue row, and Booth1..Booth8.
  - Sets `StarterGui.ScreenOrientation` to LandscapeSensor.
- Init order: PlayerData.init → Analytics → StageService.init → SetService.init → RhythmService.init → ProgressionService.init → MonetizationService.init.
- Join (PlayerAdded, then iterate existing players):
  - leaderstats (IntValue `Cheers`, IntValue `Venue`).
  - StageService.assignBooth; CharacterAdded → StageService.placeAtDeck.
  - task.spawn joinData: PlayerData.load (failSession on throw) → markReady → MonetizationService.onJoin → ProgressionService.onJoin (fan mail, streak state, glows, settings attributes) → StageService.applyProfile (venue skin, gear models, glow, fans) → RhythmService.onJoin → Analytics step Spawn. Each step goes through safeCall.
- Leave: RateLimiter.clear → RhythmService.clear → ProgressionService.clear (writes lastSeen) → MonetizationService.clear → StageService.clear (booth back to empty Garage) → PlayerData.release last.
- DevHooks ops (Studio only, each returns a short string):
  - Window(name, "slot"|"normal"), AutoGroove(name, bool), Snapshot(name), FillCrowd(): forwarded to RhythmService.dev or SetService.dev.
  - Track(trackId): skip to that row.
  - Cheers(name, n), Gear(name, gearId, level), Venue(name, n): Studio grants through ProgressionService.dev.
  - Showcase(bool): every booth gets max gear and the Space skin, for the perf and part-count test.
  - MathCheck(): RhythmMath self-tests; returns "ok <n>" or the first failure.
  - Rejoin(name, seedJson?), Seed, SaveNow, PeekStore, FailNext: forwarded to PlayerData.dev.
  - Receipt(name, key, purchaseId), PassGrant(name, key): MonetizationService.dev.
  - Analytics Log.

**PlayerSchema (ModuleScript) — ServerScriptService.Services.PlayerSchema** (the foreman.json dataSchemaFile)
- `SCHEMA_VERSION = 1`, `DEFAULTS` (Player Data), `MIGRATIONS = {}`, `export type Profile`. Requires nothing.

**PlayerData (ModuleScript) — ServerScriptService.Services.PlayerData** (Giant Pumpkin port)
- Replace the field lists: `SET_FIELDS = { glowsOwned = true }`, `WHOLE_MAP_FIELDS = { gear = true }`. Nested tables (stats, settings, streak, boosts) merge field by field.
- Public: init, load, failSession, markReady, update, get, today, canWrite, saveNow, release, dev. It publishes `DataState`.
- Depends on: PlayerSchema, Balance, Content.Messages, DayMath, `Remotes.Ui_Notify`.

**RateLimiter (ModuleScript) — ServerScriptService.Services.RateLimiter**: verbatim. `allow(player, key)`, `clear(player)`; keys are the remote names, gaps come from `Balance.RemoteCooldowns`.

**Analytics (ModuleScript) — ServerScriptService.Services.Analytics** (port)
- Funnel steps, fixed forever: 1 Spawn, 2 FirstHit, 3 FirstDrop, 4 FirstGear, 5 SecondGear, 6 FirstHeadline, 7 FirstVenue.
- Economy: Cheers source (Hit, Drop, Headline, Boss, FanMail, Streak) and sink (Gear).
- Custom events: BossClear, VenueBooked, CalibrationApplied.
- In Studio it writes to a ring buffer of `Analytics.StudioLogSize` lines.

**SetService (ModuleScript) — ServerScriptService.Services.SetService**
- Purpose: the server's DJ set and the shared Crowd meter. Owns the beat clock: beat k of the current track is at `TrackStartTime + k × 60/bpm` (`workspace:GetServerTimeNow()` time base).
- Key functions:
  - `init()`
  - `startTrack(rowIndex)`: sets `TrackStartTime = now + Set.GapSeconds`, SetState "Gap", then "Playing" at TrackStartTime.
  - `nextRow()`: set rows in order; after every `Set.BossEveryTracks` set tracks, the next active boss row. Rows outside `availableFrom/Until` are skipped.
  - `onHeartbeat()`: computes the current beat from time (never a counter, so a hitch catches up beat by beat) and calls `RhythmService.onBeat(k)` once per crossed beat. At `lengthBeats` it calls `RhythmService.onTrackEnd(row)` and starts the next track.
  - `addCrowd(n)`
  - `armHeadline()`: start = next multiple of `Headline.PhraseBeats` at least `Headline.CountdownBeats` ahead; if fewer than `Headline.MinBeats` beats would remain, carry to beat `Headline.CarryStartBeat` of the next track.
  - `startHeadline()` / `endHeadline()`.
  - `crowdTarget()` = `Headline.BaseTarget + Headline.PerPlayerTarget × activePlayers` (active = tapped within `Rhythm.ActiveWindowSeconds`), fixed when a build starts.
  - `dailyRequestRow()`: (`DayMath` today % number of set rows) + 1.
  - `dev(op, ...)`: Track, FillCrowd.
- Publishes the ReplicatedStorage attributes (Data Flow).
- Depends on: Balance, Content, DayMath, RhythmService (lazy require), Analytics.

**RhythmService (ModuleScript) — ServerScriptService.Services.RhythmService**
- Purpose: scoring and every per-player rhythm state.
- In-memory state per player: lastTapTime, lastScoredSlot, combo, missedRun, meter (0..`Meter.Max`), dropArmed, dropStart/dropEnd beats, cheersCarry (fraction), recentTaps (1 s window), headlineHits, bossHits, lastActiveAt, devWindow, autoGroove.
- Key functions:
  - `onTapBatch(player, taps)`: the handler; validation in Data Flow.
  - `scoreTap(player, t)`: tAdj = t − offsetSeconds(settings.audioOffset); k = slotOf; the first tap per slot only; pattern rest → miss (ignored while `tutorialStep < Tutorial.DoneStep`); judge. A hit gives combo +1, meter + gain, `credit(perHit)`, `SetService.addCrowd(1)`, stats, and bossHits during a boss. A miss sets combo 0 and meter − `Meter.LossPerMiss`.
  - `onBeat(k)`:
    - For each active player, slot k − `Rhythm.ScoreLagBeats` closes. A tap beat with no scored tap gives missedRun +1, and `missedRun ≥ Rhythm.ComboGraceBeats` sets combo 0. Passive income: `credit(passivePerBeat)`.
    - Drop scheduling: when armed, start = next bar; end = start + `Meter.DropBeats`, clipped at the track end. A drop armed too late carries to beat `Meter.CarryStartBeat` of the next track. At drop start: meter 0, burst `perHitBase × Meter.DropBurstHits`, stats.drops +1, tutorial 1→2.
    - AutoGroove (Studio): scores a Perfect at `beatTime(k)` for every tap beat through `scoreTap`.
  - `onTrackEnd(row)`: boss clear when `bossHits ≥ row.clearHits` → reward `perHitBase × row.rewardHits`, stats.bossClears +1, `ProgressionService.onBossClear`. Resets bossHits.
  - `onHeadlineStart(contributors)`: each player with `headlineHits ≥ Headline.MinHits` gets `perHitBase × Headline.BonusHits × min(Headline.CoopMax, 1 + Headline.CoopStep × (n − 1))` and `ProgressionService.onHeadline(player)`; resets headlineHits.
  - `credit(player, amount, source)`: carry += amount; whole = floor(carry); a single `PlayerData.update` adds whole to cheers, venueEarned and lifetimeEarned.
  - `useHypeShot(player)`: meter = `Meter.Max`, armed.
  - `publish(player)`: once per batch or beat change.
  - `onJoin`, `clear`, `dev`.
- Writes tutorialStep 0→1 (first hit) and 1→2 (first drop). Booth attributes DropStartBeat, DropEndBeat and Combo (sole writer).
- Depends on: PlayerData, RateLimiter, RhythmMath, SetService, StageService (booth lookup), ProgressionService (lazy), MonetizationService.ownsPass (lazy), Analytics, Balance, Content.

**StageService (ModuleScript) — ServerScriptService.Services.StageService**
- Purpose: booths and everything physical on them.
- Key functions:
  - `assignBooth(player)`: `Stage.AssignOrder`; none free → BoothIndex 0 plus the StageFull toast.
  - `placeAtDeck(player, character)`: pivot the root to `DeckSpot.CFrame + (0, Stage.RootHeightOffset, 0)`, anchor HumanoidRootPart, WalkSpeed 0, UseJumpPower true, JumpPower 0.
  - `applyProfile(player)`.
  - `applyGear(player, gearId, level, spawnBeat)`: clone `Templates.Gear.<id>` into `Booth<i>.Gear` at `AnchorRoot.Anchor_<id>.WorldCFrame` on the first level; sets model attributes `Level`, `SpawnBeat`.
  - `applyVenue(player, venue)`: swap `Backdrop` with `Templates.Venues.<id>` at pivot (cx, 4, −42).
  - `applyGlow(player)`: recolours DeckLights and GlowStrip.
  - `setFans(player)`: FansVisible = min(`Stage.FansMax`, `Stage.FansBase` + total gear levels); hidden fans get Transparency 1.
  - `writeNamePlate`: DisplayName, venue name, 🏆 bossClears.
  - `clear(player)`: destroy gear, Garage backdrop, nameplate "OPEN", fans back to FansBase.
  - `dev("Showcase", bool)`.
- Sole writer of booth attributes OwnerUserId, Venue, FansVisible, Glow.
- Depends on: Balance, Content, PlayerData.get, Templates.

**ProgressionService (ModuleScript) — ServerScriptService.Services.ProgressionService**
- Purpose: everything you spend or unlock.
- Key functions:
  - Handlers for Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow and Boost_Use (Data Flow).
  - `onJoin(player)`: fan mail when away ≥ `FanMail.MinAwaySeconds`; unlock checks for glows; publish settings, glows, boosts and the venue.
  - `onHeadline(player)`: Gig Days streak through `DayMath`, once per day.
  - `onBossClear(player)`: glow unlocks.
  - `clear(player)`: lastSeen = os.time().
  - `dev`.
- Writes tutorialStep 2→3 on the first gear bought (`Tutorial.DoneStep`).
- Depends on: PlayerData, RateLimiter, RhythmMath, StageService, RhythmService (useHypeShot), SetService (addCrowd, state), MonetizationService.ownsPass, Analytics, Balance, Content.

**MonetizationService (ModuleScript) — ServerScriptService.Services.MonetizationService** (port)
- The only `MarketplaceService.ProcessReceipt` assignment in the place.
- Dev products: HypeShot → `boosts.hypeShots + 1`; CrowdPush → `boosts.crowdPushes + 1`. Each grant and its ledger entry land in one update, then saveNow.
- Passes: DoubleCheers, VipBooth (ownsPass cache, `Pass_<Key>` attributes; a VipBooth purchase adds the gold glow).
- Publishes `Price_<Key>` attributes; rows with id 0 are hidden. `dev(Receipt, PassGrant)`.

**Balance / Content / Products (ModuleScripts) — ReplicatedStorage.Shared.Config.\***: frozen tables (Config section).

**RhythmMath (ModuleScript) — ReplicatedStorage.Shared.RhythmMath**
- Pure; requires only Balance and Content. Client prediction and server authority run the same code.
- `period(bpm)` = 60/bpm; `beatTime(start, bpm, k)` = start + k·period; `slotOf(t, start, bpm)` = floor((t − start)/period + 0.5).
- `isTapBeat(pattern, k)`: the character at (k mod #pattern) + 1 is "1".
- `judge(absDt, perfectW, goodW)` → "Perfect" | "Good" | "Miss".
- `comboMult(combo)`: the last `Content.ComboTiers` row with minCombo ≤ combo.
- `sums(gearLevels)` → {hit, passive, meter, drop}, each Σ perLevel × level.
- `perHitBase(sums, venue, hasDoubleCheers, isRequestTrack)` = `Economy.BaseCheersPerHit × (1 + sums.hit) × venue.mult × (Economy.DoubleCheersMult or 1) × (Economy.RequestTrackMult or 1)`.
- `perHit(base, judgement, combo, inDrop, dropSum, inHeadline)` = base × (`Economy.PerfectMult` or `Economy.GoodMult`) × comboMult × min(`Economy.MaxStackMult`, (inDrop and `Meter.DropBaseMult` + dropSum or 1) × (inHeadline and `Headline.Mult` or 1)).
- `passivePerBeat(sums, venue, hasDoubleCheers)` = sums.passive × venue.mult × pass mult.
- `meterGain(judgement, sums, firstDropPending)` = floor((`Meter.PerPerfect` or `Meter.PerGood`) × (1 + sums.meter) × (`Meter.FirstDropMult` or 1)).
- `gearCost(row, level)` = floor(row.baseCost × row.costGrowth ^ level).
- `offsetSeconds(index)` = (index − `Calibration.OffsetCenterIndex`) × `Calibration.OffsetStepMs` / 1000.
- `nextBar(k)`, `nextPhrase(k, lead)`.
- `fanMail(passivePerBeat, awaySeconds)` = floor(passivePerBeat × `FanMail.BeatsPerHour` × `FanMail.OfflineFraction` × min(away, `FanMail.CapSeconds`) / 3600).
- `selfTest()`: returns the count of passed cases or the first failure (DevHooks MathCheck).

**DayMath (ModuleScript) — ReplicatedStorage.Shared.DayMath**: verbatim from Giant Pumpkin.

**DropClient (LocalScript) — StarterPlayer.StarterPlayerScripts.DropClient**
- Boots the Client modules in order: ClientState → Sfx → MusicSync → CameraRig → CrowdFx → StageFx → Hud → Panels → Notify → BeatInput.
- Disables the PlayerModule controls (`GetControls():Disable()`) and sets `GuiService.TouchControlsEnabled = false`.

**ClientState (ModuleScript)**
- Caches ReplicatedStorage, player and own-booth attributes with change signals.
- `beatNow()`: the fractional beat from `GetServerTimeNow`, shifted by the player's audio offset for visuals.

**BeatInput (ModuleScript)**
- Taps come from `TapGui.TapZone.InputBegan` (MouseButton1, Touch) and the ContextActionService action "DropTap" (Space, ButtonA, ButtonR2; createTouchButton false, high priority, sinks Space so the avatar never jumps).
- Each tap takes t = `workspace:GetServerTimeNow()`, is predicted with RhythmMath (honouring the `DevWindow` attribute), shown with `Hud.judge` and queued.
- Sends `Rhythm_TapBatch` every `Rhythm.BatchSeconds` when the queue is non-empty (at most `Rhythm.MaxTapsPerBatch`; the rest are dropped).
- In calibration mode, taps go to `Panels.calibrateTap` instead.

**MusicSync (ModuleScript)**
- On TrackIndex/TrackStartTime: sets `DropMusic.SoundId` from the row (skipped when the id is 0), preloads, and plays at TimePosition = `audioOffset + (now − TrackStartTime)` (waits while negative).
- Every `Sync.CheckSeconds`: drift ≥ `Sync.ResyncDriftSeconds` → seek; ≥ `Sync.NudgeDriftSeconds` → PlaybackSpeed 1 ± `Sync.NudgeSpeed` until in sync.
- Build-up: enables `BuildFilter` (LowGain `Sync.FilterLowGainDb`, MidGain `Sync.FilterMidGainDb`) for the `Headline.CountdownBeats` beats before your drop or a headline, and releases it on the downbeat (the music "drops" back in).
- `BeatClick` plays on each beat when the beatClick setting is on, or automatically when the music has not loaded after `Sync.LoadTimeoutSeconds`.
- Volume comes from `Audio.MusicVolumeSteps`.

**CameraRig (ModuleScript)**
- CameraType Scriptable; CFrame = `Booth<i>.CameraPoint.CFrame` × shake offset; FieldOfView `Camera.Fov`. BoothIndex 0 → `Arena.WideShot`.
- Drop punch: FOV −`Camera.PunchFovDelta` over `Camera.PunchSeconds` and a shake of `Camera.ShakeStuds` for `Camera.ShakeSeconds`.
- Headline: cut to WideShot (`Camera.WideFov`) for `Camera.WideShotBeats`.
- LineupButton toggles a held wide shot.
- Reduced Motion: no punch, shake or cuts. The HUD never moves.
- `Camera.UseOrthographic` (false) is the switch for Roblox's announced orthographic camera; nothing depends on it.

**StageFx (ModuleScript)**
- Every booth, driven by ClientState beats and attributes:
  - speakers: cone Size pulse each beat;
  - lightbars: chase in the glow colour, with N lit bars by Level;
  - lasers: Beams to `LaserTarget1..6`, N by Level (2/4/6), targets swept each bar;
  - ledpanels and jumbotrons: SurfaceGui bars seeded per beat so every client shows the same, plus combo and avatar headshot from `GetUserThumbnailAsync`;
  - mirrorball: spins;
  - hologram: scale pulse.
- On a booth's DropStartBeat: `Emit` confetti, sparks, haze and fireworks (counts × Level × the quality scale), mirror-ball sparkle beams, and a DeckLights colour cycle capped at `Fx.MaxFlashHz`.
- Headline: SkyRig beams fan across the row, every booth fires, and the HeadlineScreen counts down.
- Gear landing: a model with SpawnBeat in the future is offset up `Stage.GearDropStuds` and tweened down over `Stage.GearDropSeconds` at that beat.
- Taste: on your first drop, clones `Assets.GearPreview.*` at your anchors with Transparency 0.5 for `Fx.TasteBeats`, then destroys them.
- Quality from `UserGameSettings().SavedQualityLevel`:
  - ≤ `Fx.QualityLowMax` = Low: `Fx.ScaleLow`, only your booth's lights, other booths drop-burst only, Bloom `Fx.BloomIntensityLow`.
  - ≥ `Fx.QualityHighMin` = High: `Fx.ScaleHigh`.
  - Otherwise Mid: `Fx.ScaleMid`, full fx on `Fx.NeighbourBoothsMid` booths each side.
  - The effects setting overrides Auto.
- Venue tint: `Lighting.VenueGrade.TintColor` from the venue row (local).

**CrowdFx (ModuleScript)**
- Visible fans bob each frame by `workspace:BulkMoveTo` (local CFrames on anchored unions): amplitude by combo tier, jumps on drops.
- Reduced Motion halves the amplitude and removes jumps; Low quality animates only your booth and its neighbours.

**Hud / Panels / Notify / ButtonFeel / Sfx (ModuleScripts)**: wire the UI Brief. ButtonFeel and Sfx are ports. Panels include the calibration flow:
- `Calibration.Clicks` BeatClicks at `Calibration.Bpm`;
- the player taps `CalibratePad`;
- the first `Calibration.DiscardFirst` taps are discarded, the mean offset is rounded to the nearest index (clamped to 1..41);
- ApplyButton → `Settings_Set(3, index)`.

## Data Flow
Every C→S handler runs in this order: `RateLimiter.allow(player, "<Remote>")` → types (`typeof`, integer, finite) → range → `player:GetAttribute("BoothIndex") > 0` → `PlayerData.canWrite(player)` → state → one `PlayerData.update` → publish. It fails silently.

`Rhythm_TapBatch` carries the only non-index payload in the game: tap times. A time is a measurement, never an outcome, amount or reward. The server bounds it to the receive time, scores at most one tap per beat and computes the judgement itself. A fabricated perfect stream earns exactly what a perfect human earns, which is capped by BPM.

Considered and rejected: judging by server receive time minus `GetNetworkPing`. Mobile jitter of 30-100 ms would make the windows unfair.

| Remote | Kind | Direction | Client payload (index or intent only) | Server validation | Effect |
|---|---|---|---|---|---|
| Rhythm_TapBatch | RemoteEvent | C→S | `taps`: array of 1..`Rhythm.MaxTapsPerBatch` numbers (client `GetServerTimeNow()` at each tap) | rate; `typeof(taps) == "table"`, read only `ipairs` up to the cap; each finite number; BoothIndex > 0; canWrite; per tap: `recv − t` within [−`Rhythm.FutureToleranceSeconds`, `Rhythm.MaxTapAgeSeconds`]; `t > lastTapTime`; ≤ `Rhythm.MaxTapsPerSecond` in the trailing 1 s (excess dropped); tAdj in the current track (slot 0..lengthBeats−1, `t ≥ TrackStartTime`); `slot > lastScoredSlot` (first tap per beat); rest beat → miss; judge with `Rhythm.PerfectWindowSeconds` / `Rhythm.GoodWindowSeconds` (Studio DevWindow "slot": half the period) | hit: combo +1, meter + gain (arm at `Meter.Max`), cheers via carry, crowd +1, stats; miss: combo 0, meter − `Meter.LossPerMiss`; `TapsScored` +1; tutorial 0→1 |
| Gear_Buy | RemoteEvent | C→S | gearIndex 1..#Content.Gear | rate; integer in range; BoothIndex > 0; canWrite; `venue ≥ row.venueMin`; level < `Economy.MaxGearLevel`; `cheers ≥ gearCost(row, level)` | cheers − cost; `gear[id] = level + 1`; StageService.applyGear at the next downbeat; fans; tutorial 2→3; Analytics FirstGear/SecondGear |
| Venue_Book | RemoteEvent | C→S | none | rate; BoothIndex > 0; canWrite; `venue < #Content.Venues`; `venueEarned ≥ Content.Venues[venue + 1].bookCost` | venue + 1; cheers 0; venueEarned 0; gear = {}; meter 0, combo 0; StageService.applyVenue, clear gear; glow unlocks; shout ShoutVenue; Analytics |
| Settings_Set | RemoteEvent | C→S | settingIndex 1..#Content.Settings, valueIndex integer | rate; integers; settingIndex in range; `row.min ≤ valueIndex ≤ row.max`; canWrite | `settings[row.key] = valueIndex`; attribute `Set_<key>` (audioOffset is used by scoring from the next tap) |
| Style_SelectGlow | RemoteEvent | C→S | glowIndex 1..#Content.Glows | rate; integer in range; canWrite; `glowsOwned[id]` or (`row.unlockKind == "pass"` and ownsPass) | `glow = id`; StageService.applyGlow |
| Boost_Use | RemoteEvent | C→S | boostIndex 1..#Content.Boosts | rate; integer in range; canWrite; `boosts[row.field] ≥ 1`; SetState "Playing"; HypeShot: not armed and not in a drop; CrowdPush: HeadlineArmed false | token −1 in one update; HypeShot → RhythmService.useHypeShot; CrowdPush → `SetService.addCrowd(ceil(CrowdTarget × Boosts.CrowdPushFraction))` |
| Ui_Notify | RemoteEvent | S→C | (messageIndex, a?, b?, c?, displayName?): numbers, plus a DisplayName in shouts only | client: messageIndex in Content.Messages, numbers typed, else ignored | toast, card or shout banner |

Server → client pushes:
- **Player attributes:** `DataState`, `BoothIndex`, `Cheers`, `VenueIndex`, `VenueEarned`, `Combo`, `HypeMeter` (0..1000), `DropArmed`, `TutorialStep`, `Gear_<id>` (level), `Hits`, `PerfectHits`, `TapsScored`, `Drops`, `Headlines`, `BossClears`, `BossHits`, `BestCombo`, `HypeShots`, `CrowdPushes`, `Pass_DoubleCheers`, `Pass_VipBooth`, `GlowSelected`, `Glow_<id>` (owned), `StreakDays`, `Set_<key>`, `DevWindow` (Studio only).
- **Booth attributes** (`Workspace.Map.Booths.Booth<i>`): OwnerUserId, Venue, FansVisible, Glow (StageService); DropStartBeat, DropEndBeat, Combo (RhythmService).
- **Gear model attributes:** Level, SpawnBeat.
- **ReplicatedStorage attributes** (SetService): `SetState` ("Gap" | "Playing"), `TrackIndex`, `TrackStartTime`, `TrackBpm`, `TrackLengthBeats`, `TrackKind` ("set" | "boss"), `CrowdMeter`, `CrowdTarget`, `HeadlineArmed`, `HeadlineStartBeat`, `HeadlineEndBeat`, `HeadlineDrops` (count since server start), `BossActive`, `DailyRequestTrack`; `Price_<Key>` (MonetizationService).
- **Ui_Notify:** fired on fan mail, streak, gear landed, venue booked, headline bonus, boss clear, glow unlocked, purchase thanks; FireAllClients for shouts (min gap `Ui.ShoutMinGapSeconds`).

## Config (Balance)
| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| RemoteCooldowns.Default / Rhythm_TapBatch / Gear_Buy / Venue_Book / Settings_Set / Style_SelectGlow / Boost_Use | number | 0.25 / 0.1 / 0.2 / 1 / 0.2 / 0.5 / 1 | RateLimiter | the batch remote is the fastest (client sends at most every 0.15 s) |
| Data.StoreName / StudioStoreSuffix | string | "HypeDropPlayer_v1" / "_Studio_" | PlayerData, Main | never rename after launch, whatever the final title |
| Data.RetryAttempts / RetryBaseSeconds / BudgetWaitSeconds / AutosaveSeconds / CloseBudgetSeconds / LockStaleSeconds / LockWaitSeconds / LockPollSeconds / SaveNowWaitSeconds | number | 3 / 1 / 1 / 60 / 25 / 1800 / 12 / 3 / 10 | PlayerData | proven Giant Pumpkin values |
| Dev.StudioDataMode / StudioStoreTag | string | "Memory" / "hd1" | PlayerData | Studio never opens the live store |
| Rhythm.PerfectWindowSeconds / GoodWindowSeconds | number | 0.07 / 0.15 | RhythmMath, RhythmService, BeatInput | generous; Good < half a beat for every row up to 199 BPM |
| Rhythm.BatchSeconds / MaxTapsPerBatch | number | 0.15 / 8 | BeatInput, RhythmService | batching |
| Rhythm.MaxTapAgeSeconds / FutureToleranceSeconds | number | 0.8 / 0.05 | RhythmService | timestamp plausibility (batch delay + one-way ping) |
| Rhythm.MaxTapsPerSecond | number | 12 | RhythmService | auto-clicker cap |
| Rhythm.ComboGraceBeats / ScoreLagBeats / ActiveWindowSeconds | number | 2 / 2 / 30 | RhythmService, SetService | combo survives one skipped beat; late batches still score; passive pay needs recent taps |
| Meter.Max / PerPerfect / PerGood / LossPerMiss | number | 1000 / 90 / 60 / 40 | RhythmMath, RhythmService, Hud | about 12-16 hits per drop |
| Meter.FirstDropMult | number | 2 | RhythmMath | first drop within about 15 s |
| Meter.BarBeats / DropBeats / DropBaseMult / DropBurstHits / CarryStartBeat | number | 4 / 8 / 3 / 10 / 4 | RhythmService, RhythmMath | drops land on the bar |
| Headline.BaseTarget / PerPlayerTarget | number | 80 / 100 | SetService | about 110 s solo, about 70 s with 8 players |
| Headline.PhraseBeats / CountdownBeats / Beats / MinBeats / CarryStartBeat | number | 16 / 4 / 16 / 8 / 8 | SetService, MusicSync, StageFx | the headline lands on a phrase |
| Headline.Mult / MinHits / BonusHits / CoopStep / CoopMax | number | 2 / 10 / 20 / 0.1 / 1.5 | RhythmMath, RhythmService | co-play reward |
| Economy.BaseCheersPerHit / PerfectMult / GoodMult / MaxStackMult | number | 1 / 1.5 / 1 / 8 | RhythmMath | per-hit pay |
| Economy.DoubleCheersMult / RequestTrackMult / MaxGearLevel | number | 2 / 1.5 / 5 | RhythmMath, ProgressionService | pass, daily request, gear cap |
| Set.GapSeconds / BossEveryTracks / MaxLengthBeats | number | 3 / 3 / 160 | SetService | count-in, boss cadence (about 4 min), track length cap |
| FanMail.MinAwaySeconds / CapSeconds / OfflineFraction / BeatsPerHour | number | 600 / 28800 / 0.05 / 7200 | RhythmMath, ProgressionService | D1 reason, 8 h cap |
| Boosts.CrowdPushFraction | number | 0.25 | ProgressionService | Crowd Push size |
| Stage.BoothCount / FirstBoothX / BoothSpacing / DeckTopY / RootHeightOffset | number | 8 / −84 / 24 / 4 / 3 | StageService, Main | world shape |
| Stage.AssignOrder | {number} | {4, 5, 3, 6, 2, 7, 1, 8} | StageService | a solo player is centre stage |
| Stage.FansBase / FansMax | number | 4 / 18 | StageService | the crowd grows with gear |
| Stage.GearDropStuds / GearDropSeconds | number | 12 / 0.4 | StageFx | gear landing |
| Camera.Fov / WideFov / PunchFovDelta / PunchSeconds / ShakeStuds / ShakeSeconds / WideShotBeats | number | 45 / 60 / 6 / 0.25 / 0.35 / 0.3 / 2 | CameraRig | world-camera juice only |
| Camera.UseOrthographic | boolean | false | CameraRig | future engine feature, never a dependency |
| Fx.QualityLowMax / QualityHighMin | number | 3 / 8 | StageFx, CrowdFx | device tiers |
| Fx.ScaleLow / ScaleMid / ScaleHigh | number | 0.3 / 0.6 / 1 | StageFx | particle scale |
| Fx.MaxFlashHz / NeighbourBoothsMid / TasteBeats | number | 3 / 1 / 8 | StageFx | photosensitivity, perf, first-drop preview |
| Fx.BloomIntensity / BloomIntensityLow | number | 0.8 / 0.3 | StageFx | Neon glow |
| Sync.CheckSeconds / NudgeDriftSeconds / ResyncDriftSeconds / NudgeSpeed / LoadTimeoutSeconds | number | 0.5 / 0.03 / 0.12 / 0.02 / 5 | MusicSync | music follows the server clock |
| Sync.FilterLowGainDb / FilterMidGainDb | number | −30 / −12 | MusicSync | build-up filter |
| Audio.MusicVolumeSteps | {number} | {0, 0.2, 0.4, 0.6, 0.8, 1} | MusicSync | volume setting |
| Audio.BeatClickContent | string | "rbxasset://sounds/electronicpingshort.wav" | MusicSync, Panels | built-in client sound, no upload or authorization (scripter confirms it loads; else 0 = silent with a visual-only metronome) |
| Audio.BeatClickVolume | number | 0.5 | MusicSync | |
| Audio.UiTapId / DropHitId / CrowdCheerId | number | 0 / 0 / 0 | Sfx | 0 = silent until a verified licensed-library id |
| Calibration.Clicks / Bpm / DiscardFirst / OffsetStepMs / OffsetCenterIndex | number | 10 / 100 / 2 / 10 / 21 | Panels, RhythmMath | audio latency calibration (−200..+200 ms) |
| Tutorial.DoneStep | number | 3 | RhythmService, ProgressionService | 0 new, 1 first hit, 2 first drop, 3 first gear |
| Ui.ToastSeconds / CardSeconds / ShoutSeconds / ShoutMinGapSeconds / ApproachScale / JudgePopSeconds | number | 4 / 3 / 5 / 10 / 2.2 / 0.35 | Hud, Notify | UI timing |
| Monetization.ReceiptLedgerSize / PassRetryAttempts / PassRetrySeconds | number | 100 / 3 / 2 | MonetizationService | port |
| Analytics.StudioLogSize | number | 50 | Analytics | Studio ring buffer |

Content tables (rows, not systems; array order is the remote index):

**`Content.Tracks`**
- Row shape: `{id, displayName, kind ("set"|"boss"), soundId, bpm, audioOffset, lengthBeats, pattern, clearHits, rewardHits, availableFrom = 0, availableUntil = 0}`.
- BPM and audioOffset follow the chosen music, never the other way. soundId 0 = silent: the game is fully playable with the visual ring and BeatClick.

| # | id | displayName | kind | soundId | bpm | audioOffset | lengthBeats | pattern | clearHits | rewardHits |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | warmup | Warm-Up | set | 0 | 110 | 0 | 112 | "1" | 0 | 0 |
| 2 | groove | Groove Line | set | 0 | 120 | 0 | 128 | "1" | 0 | 0 |
| 3 | neon | Neon Rush | set | 0 | 128 | 0 | 128 | "1" | 0 | 0 |
| 4 | bounce | Big Bounce | set | 0 | 124 | 0 | 124 | "1" | 0 | 0 |
| 5 | boss1 | BOSS: Double Back | boss | 0 | 150 | 0 | 96 | "1101" | 54 | 150 |

**`Content.Gear`**
- Row shape: `{id, displayName, icon, effect ("hit"|"passive"|"meter"|"drop"), perLevel, baseCost, costGrowth, venueMin, parts}`. The template key and the anchor name both equal `id`.

| # | id | displayName | icon | effect | perLevel | baseCost | growth | venueMin |
|---|---|---|---|---|---|---|---|---|
| 1 | speakers | Bass Stacks | 🔊 | hit | 0.25 | 40 | 1.55 | 1 |
| 2 | lightbars | Light Bars | 💡 | passive | 0.3 | 150 | 1.55 | 1 |
| 3 | haze | Haze Machines | ☁️ | meter | 0.10 | 400 | 1.6 | 1 |
| 4 | confetti | Confetti Cannons | 🎉 | drop | 0.25 | 900 | 1.6 | 1 |
| 5 | lasers | Laser Rig | 🔦 | hit | 0.6 | 2200 | 1.6 | 1 |
| 6 | ledpanels | LED Panels | 📺 | passive | 1.5 | 5000 | 1.6 | 1 |
| 7 | sparks | Spark Jets | 🎇 | drop | 0.5 | 11000 | 1.65 | 1 |
| 8 | mirrorball | Mirror Ball | ✨ | meter | 0.15 | 24000 | 1.65 | 1 |
| 9 | fireworks | Firework Rack | 🎆 | drop | 0.75 | 90000 | 1.7 | 3 |
| 10 | jumbotrons | Jumbotrons | 🎥 | passive | 12 | 400000 | 1.7 | 4 |
| 11 | hologram | Hologram DJ | 👾 | hit | 2 | 2500000 | 1.75 | 5 |

**`Content.Venues`**
- Row shape: `{id, displayName, mult, bookCost, backdrop, palette = {main, accent, light}, gradeTint}`. bookCost is the venueEarned needed in the previous venue.
- Rows:
  - garage "Garage": ×1, 0, #8c8a86 / #9a6b3f / #ffd27a, tint #fff1e0.
  - club "Club": ×2.5, 20,000, #1b1630 / #ff4fd8 / #3de8ff, #f3e6ff.
  - festival "Festival": ×6, 150,000, #f2efe6 / #ff9a3d / #5ad16a, #fff0dc.
  - stadium "Stadium": ×15, 1,200,000, #5b6573 / #2f6fff / #fff3c4, #e8f0ff.
  - space "Space Stage": ×40, 10,000,000, #1a1240 / #8cf2ff / #b78cff, #e6e8ff.
- Expected pacing: about 20 min to the Club, 40 to the Festival. Economy-designer tunes these in Phase 3.

**`Content.ComboTiers`** `{minCombo, mult, hex}`: {0, 1, #ffffff}, {10, 1.5, #3de8ff}, {25, 2, #8cff4f}, {50, 2.5, #ffd34f}, {100, 3, #ff4fd8}.

**`Content.Glows`** `{id, displayName, hex, unlockKind, unlockValue}`:
- blue "Electric Blue" #3de8ff free
- pink "Hot Pink" #ff4fd8 free
- lime "Lime" #8cff4f boss 1
- sunset "Sunset" #ff9a3d streak 3
- aurora "Aurora" #7dffb0 streak 7
- violet "Violet" #b78cff venue 3
- gold "Gold" #ffd34f pass VipBooth

**`Content.StreakDays`** (7) `{rewardHits, glowId?}`: 20, 30, 40 + sunset, 60, 80, 100, 150 + aurora. The reward is `perHitBase × rewardHits`.

**`Content.Settings`** `{key, min, max, default}`:
- reducedMotion 0..1 = 0
- effects 1..4 = 1 (Auto, Low, Mid, High)
- audioOffset 1..41 = 21
- musicVolume 0..5 = 4
- beatClick 0..1 = 0

**`Content.Boosts`** `{id, displayName, icon, field}`: hypeshot "Hype Shot" ⚡ hypeShots; crowdpush "Crowd Push" 📣 crowdPushes.

**`Content.Messages`** (`{id, text}` plus `MessageIndex`; every glyph is Emoji 12 or older, and ui-designer captures each one):
- NotSaved "Saving is paused this visit; your stage is still here 🎧"
- StageFull "The stage is full right now; enjoy the crowd! 🎧"
- GearLanded "{gear} joined your show! 🎉"
- VenueBooked "You booked the {venue}! ×{a} forever 🎉"
- ShoutVenue "{name} booked the {venue}! 🎉"
- HeadlineBonus "Headline drop! +{a} 👏"
- BossCleared "Boss Set cleared! +{a} 👏 🏆"
- ShoutBoss "{a} DJs cleared the Boss Set! 🏆"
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
DEFAULTS = { cheers = 0, venue = 1, venueEarned = 0, lifetimeEarned = 0,
  gear = {},                                   -- whole map: gearId -> level 1..5
  tutorialStep = 0, lastSeen = 0,
  stats = { hits = 0, perfects = 0, drops = 0, headlines = 0, bossClears = 0, bestCombo = 0 },
  settings = { reducedMotion = 0, effects = 1, audioOffset = 21, musicVolume = 4, beatClick = 0 },
  glow = "blue", glowsOwned = { blue = true, pink = true },     -- set field
  streak = { lastDay = 0, days = 0 },
  boosts = { hypeShots = 0, crowdPushes = 0 },
  receipts = {} }                              -- purchaseId -> time, newest 100
```
- Integer rule: per-hit pay is fractional, so it accumulates in RhythmService's in-memory `cheersCarry`, and only `floor` reaches `update` (reconcile refuses fractions). At most 1 Cheer is lost per session.
- Migration: none (new store). Unsure: none.

## Monetization (design only)
| Product | Kind | Grant (in ProcessReceipt) | Price | Descriptor |
|---|---|---|---|---|
| 2× Cheers | game pass | not a receipt: `ownsPass` cache → RhythmMath pass mult `Economy.DoubleCheersMult` | R$ TBD | none |
| VIP Booth | game pass | not a receipt: owns the Gold glow, gold NamePlate trim; cosmetic only | R$ TBD | none |
| Hype Shot | developer product | `boosts.hypeShots + 1` plus the ledger in one update, then saveNow; used by `Boost_Use` (fills your meter; you drop on the next bar) | R$ TBD | none |
| Crowd Push | developer product | `boosts.crowdPushes + 1` plus the ledger; used by `Boost_Use` (+25% of the server's Crowd meter, which helps everyone) | R$ TBD | none |

All prices are R$ TBD (pricing gate). The client only prompts. Ids of 0 keep a row hidden, and Foreman C1 stays HIGH until Aiden's ids arrive.

Never sold: anything random, Cheers packs, venue skips. Auto-tap pass: NOT designed. Recommendation: do not sell it, because it would undercut the skill and the per-beat economy. If Aiden wants one, the safe shape is Good-only hits at combo ×1, with no meter gain, at most 40% of manual income. That is listed under WAITING ON AIDEN.

## World Layout
Ground plane Y=0 (`Arena.Floor` top); the stage deck top is Y=4. Streaming: off (`Workspace.StreamingEnabled = false`): a small single-stage map, and every client renders every booth.

Players never walk. The camera is locked and the character is anchored on its deck, so the walkway, doorway and overlap rules do not apply. The only "connection" is the server pivot from the SpawnLocation to the DeckSpot.

Lighting global (night by design; readable, never black):
- ClockTime 20, Brightness 1.5, Ambient #4a4560, OutdoorAmbient #6a6290, EnvironmentDiffuseScale 0.3, EnvironmentSpecularScale 0.4, GlobalShadows true, FogColor #2a2340, FogStart 250, FogEnd 700.
- `Lighting.Atmosphere`: Density 0.32, Offset 0.1, Color #3a2f5c, Decay #5a3a7a, Glare 0, Haze 1.5.
- `Lighting.StageBloom` (BloomEffect): Intensity 0.8, Size 24, Threshold 1.2.
- `Lighting.VenueGrade` (ColorCorrection): Saturation 0.15, Contrast 0.05, TintColor #fff1e0 (clients retint per venue).

Base palette: floor #1c1a26, deck #2a2833, deck edge #34313f, truss #8e96a3 / dark #6f7783, barricade #3a3a46, screen bezel #111018. Neon glow colours come from `Content.Glows`.

Voxel rules: world pieces on the 1-stud grid, props under 6 studs on the 0.5-stud grid, SmoothPlastic, Neon only for lights. Exception: HologramDJ is Neon at Transparency 0.35 because it is a light figure. Every decor named part is a VoxelBuilder union. Script-touched parts are single-colour Parts with the exact names below. All new voxel assets go in `T-Interactive/shared-assets/voxel/src/drop/` (palette `src/drop/palette.mjs`) → `models/drop/`. No existing model fits (hold-fast is nautical, giant-pumpkin is farm).

Camera frame acceptance (world-builder verifies by `screen_capture` from each CameraPoint at 16:9):
- Your booth fills at least 40% of the width.
- The DJ's head sits at 55-70% of the screen height.
- The HeadlineScreen's top band (y 26..34) is visible.
- Crowd heads run along the bottom edge.
Tune CameraPoint y/z and `Camera.Fov` to pass; report the values.

### Templates (built first; ServerStorage and ReplicatedStorage; not in the static budget)
`ServerStorage.Templates.Gear.<id>`: Models with WorldPivot at the anchor; parts Anchored, CanCollide false, CanQuery false, CanTouch false. `ReplicatedStorage.Assets.GearPreview.<id>` is an identical copy.

| id | Parts (names) | Size / grid | Notes |
|---|---|---|---|
| speakers | StackL, StackR (unions), ConeL, ConeR (Parts #1a1a22, 3x3x0.5 on the stack fronts) | stacks 4x8x4, 1-stud, at local x ±9 | cones pulse; Attachment `Fx_Ripple` with a ParticleEmitter (ring, Enabled false) |
| lightbars | Mount (union 16x1x1, 0.5-stud), Bar1..Bar3 (Neon Parts 4x0.5x0.5 at x −6/0/6) | | bars recolour |
| haze | HazeL, HazeR (unions 2x1.5x1.5, 0.5-stud, x ±6) | | `Fx_Haze` emitter each (smoke texture `rbxasset://textures/particles/smoke_main.dds`, low, slow) |
| confetti | CannonL, CannonR (unions 1x2.5x1, 0.5-stud, x ±3.5) | | `Fx_Confetti` emitter (default square texture, 6-colour ColorSequence, RotSpeed) |
| lasers | Body (union 6x2x3, 0.5-stud), Heads (Neon Part 5x0.5x0.5 on the front) | | 6 Attachments `Beam1..6` origins; 6 Beams (no texture, LightEmission 1, Width 0.3, FaceCamera) to `Booth<i>.AnchorRoot.LaserTarget1..6`; one SpotLight |
| ledpanels | FrameL, FrameR (unions 4.5x8.5x1, 0.5-stud), ScreenL, ScreenR (Parts #0b0b12 4x8x0.5, x ±7) | | `PanelGui` SurfaceGui on Back (+Z) with 12 `Bar` Frames |
| sparks | Bases (one union of 4 1x1x1 boxes at x −9, −1.5, 1.5, 9; 0.5-stud) | | 4 `Fx_Spark` emitters (sparkles texture `rbxasset://textures/particles/sparkles_main.dds`, gold) |
| mirrorball | Ball (union, 3x3x3 0.5-stud staircase sphere, #d9dde3 / #b9bec7), Chain (union 0.5x6.5x0.5) | | PointLight; `Fx_Sparkle` emitter |
| fireworks | Rack (union 8x2x2, 1-stud) | | 3 `Fx_Shell` emitters (sparkles texture, upward speed 40, 1 s) |
| jumbotrons | FrameL, FrameR (unions 4.5x7.5x1), ScreenL, ScreenR (Parts 4x7x0.5 at local x ±9.5) | | `JumboGui` SurfaceGui on Back: DisplayName, combo, headshot ImageLabel |
| hologram | Figure (Neon union 6x10x1, 1-stud DJ silhouette with arms up, #8cf2ff, Transparency 0.35) | | |

`ServerStorage.Templates.Venues.<id>`: Models with WorldPivot at the booth back centre (cx, 4, −42); each ≤ 6 parts; footprint x ±11, z −44..−40, y 4..22 (nothing above y 22, so the Jumbotrons and the HeadlineScreen band stay clear).

| id | Parts |
|---|---|
| garage | DoorFrame (union: roller-door frame and shutter bands, 22x14x2), Shelf (union), BareBulb (Neon Part 1x1x1 at y 16 + PointLight Range 16 Brightness 1.5 #ffd27a), Toolboard (union) |
| club | Walls (union), NeonArch (Neon Part frame as a union of Neon boxes only, #ff4fd8), FloorTiles (union, 2-colour checker on the deck top, 0.2 high), Speakers (union) |
| festival | Flats (union canvas #f2efe6 with #ff9a3d stripes), Flags (union bunting), Scaffold (union #c0c4cc) |
| stadium | SteelFrame (union), SpotLamps (Neon Part pair #fff3c4 + 2 SpotLights), Banner (union #2f6fff) |
| space | ChromeArch (union #d9e1ea), Planet (union staircase disc #b78cff / #8a63d9), Stars (Neon union of 12 1x1x1 boxes #8cf2ff) |

### Arena  (Workspace.Map.Arena)
- Position: Vector3(0, −1, −20) centre (the Floor) | Dimensions: 256x2x200 floor (x −128..128, z −120..80); structures up to y 40.
- Floor #1c1a26 / Deck #2a2833 / Truss #8e96a3 / Accent: glow colours and headline magenta #ff4fd8, cyan #3de8ff, gold #ffd34f.
- Lighting: SkyRig 2 SpotLights at (±48, 35, −44) aimed at the crowd; global as above.
- Part count: ~25 | Voxel assets (all to author): Truss (1-stud, 2x32x2 lattice), TopBeam (1-stud, 4 unions of 49x2x2), Barricade (1-stud, 4 unions of 50x3x1), HeadlineFrame (1-stud border 194x26x1), SkyRigBody (1-stud 192x1x2). Assets: none.
- Connections: none walkable (see above). Every booth's deck front is the shared `StageDeck` edge at z −18.
- Key objects:
  - `Floor`: Part 256x2x200 at (0, −1, −20), top Y=0.
  - `StageDeck`: Part 200x4x30 at (0, 2, −33) (x −100..100, z −48..−18, top Y=4).
  - `Barricade`: 4 unions, together x −100..100, y 0..3, z −17..−16.
  - `Trusses.Truss0..Truss8`: unions 2x32x2, centre (−96 + 24·j, 20, −45), y 4..36.
  - `TopBeam`: 4 unions, together 196x2x2 at (0, 37, −45).
  - `HeadlineScreen`: Part 192x24x1 at (0, 22, −47.5) (y 10..34), #0b0b12, tag HeadlineScreen. `HeadlineGui` SurfaceGui on **Back** (+Z faces the crowd), LightInfluence 0, with: `CrowdBar` (Frame + `Fill`), `CountdownLabel` ("DROP IN 4"), `TrackLabel` (track name, "BOSS SET"), `BossTimer`; the readable content sits in the top band (Scale y 0..0.35, which is y 26..34).
  - `HeadlineFrame`: union around it.
  - `SkyRigBody` (union at (0, 38.5, −45)) and `SkyRigHeads` (Neon Part 190x0.5x0.5 at (0, 35.75, −43.75)) with 16 Attachments `Sky1..16` (x −90..90), 16 Beams to `Floor` Attachments `SkyTarget1..16` at (x, 0, 20), Enabled false.
  - `WideShot`: Part 1x1x1, Transparency 1, no collide/query/touch, CFrame lookAt((0, 30, 100), (0, 16, −40)), tag CameraPoint, BoothIndex 0.
  - `SpawnLocation` (below).
- Character: a night festival main stage split into 8 DJ booths under one giant LED wall | Life: the HeadlineScreen visualiser bars bounce to every beat and show the Crowd meter (ambient); the screen counts down and the SkyRig fans out at a headline drop that the players filled (reactive).

### Wings  (Workspace.Map.Wings)
- Position: WingL Vector3(−108, 12, −30), WingR Vector3(108, 12, −30) | Dimensions: 8x24x8 each (y 0..24).
- Speaker tower #2a2833 / grille #1a1a22 / accent Neon #3de8ff.
- Lighting: one PointLight each in `WingLights` (Range 20, #3de8ff).
- Part count: ~6 (per wing: Tower union, Grille union, WingLights Neon Part) | Voxel assets: WingTower (to author, 1-stud, 8x24x8). Assets: none.
- Connections: none (backdrop beside the deck ends at x ±100).
- Character: festival PA towers framing the lineup shot | Life: WingLights pulse on the beat (ambient); they flash gold on a headline drop (reactive).

### Booths  (Workspace.Map.Booths.Booth1 .. Booth8)
Booth i centre x: cx = −84 + 24·(i − 1) → −84, −60, −36, −12, 12, 36, 60, 84. Each Booth is a Model, tag Booth, with attributes BoothIndex = i, OwnerUserId = 0, Venue = 1, DropStartBeat = −1, DropEndBeat = −1, FansVisible = 4, Glow = "blue", Combo = 0.

Values for one booth:
- Position: Vector3(cx, 4, −30) centre | Dimensions: 24x36x48 (x cx−12..cx+12, y 0..36, z −46..2), including the crowd pit in front.
- Deck #2a2833 (shared) / Trim from the venue palette / Accent: the player's glow (Neon).
- Lighting: the venue backdrop's light (Garage BareBulb PointLight); gear adds a SpotLight (lasers) and a PointLight (mirrorball).
- Part count: ~31 static (DeckBody, DeckLights, NamePlate, DeckSpot, CameraPoint, AnchorRoot, GlowStrip, Backdrop ≤ 6, 18 fans) | Voxel assets (to author): DJDeck (1-stud, 8x4x3, #34313f with #1a1a22 jog wheels), CrowdFan (0.5-stud, 2x4.5x1, arms up; 4 recolour variants FanA..FanD with shirts #ff4fd8 / #3de8ff / #ffd34f / #8cff4f, skin #e8b98f / #a86b44 alternating, hair #2a1d14), plus the Venue backdrops above. Assets: none.
- Connections: none walkable. Camera: CameraPoint → booth.
- Key objects (world positions):
  - `DJDeck.DeckBody`: union 8x4x3, x cx−4..cx+4, y 4..8, z −26..−23.
  - `DJDeck.DeckLights`: Neon Part 7x0.5x0.5 at (cx, 7.75, −22.75); colour = glow.
  - `NamePlate`: Part 8x2x0.5 at (cx, 5, −22.75), #111018. `PlateGui` SurfaceGui on Back (+Z): `NameLabel` (DisplayName or "OPEN"), `VenueLabel`, `TrophyLabel` ("🏆 3"). TextScaled false, fixed TextSize (cycle 12 gotcha).
  - `GlowStrip`: Neon Part 22x0.5x0.5 at (cx, 3.75, −17.75); colour = glow.
  - `DeckSpot`: Part 2x1x2, Transparency 1, Anchored, no collide/query/touch, at (cx, 4.5, −28), Orientation (0, 180, 0) (LookVector +Z, toward the camera and crowd). Tag AgentMarker, attribute BoothIndex.
  - `CameraPoint`: Part 1x1x1, Transparency 1, no collide/query/touch, CFrame = lookAt((cx, 13, 10), (cx, 13, −40)). Tag CameraPoint, attribute BoothIndex.
  - `AnchorRoot`: Part 1x1x1, Transparency 1, no collide/query/touch, at (cx, 4, −30). Attachments with world positions:

    | Attachment | World position |
    |---|---|
    | Anchor_speakers | (cx, 4, −21) |
    | Anchor_lightbars | (cx, 34, −43) |
    | Anchor_haze | (cx, 4, −19.25) |
    | Anchor_confetti | (cx, 4, −19) |
    | Anchor_lasers | (cx, 30, −41) |
    | Anchor_ledpanels | (cx, 4, −36) |
    | Anchor_sparks | (cx, 4, −18.5) |
    | Anchor_mirrorball | (cx, 28, −45) (chain up to the TopBeam underside y 36) |
    | Anchor_fireworks | (cx, 38, −45) (on the TopBeam) |
    | Anchor_jumbotrons | (cx, 22, −43.5) |
    | Anchor_hologram | (cx, 4, −33) |
    | LaserTarget1..6 | (cx − 10 + 4·n, 0.5, −8), n = 0..5 |

  - `Backdrop`: Model, the Garage template at build time.
  - `Gear`: Folder, empty at build time (runtime).
  - `CrowdPit`: Folder with `Fan01..Fan18` (CrowdFan unions, tag CrowdFan, attributes BoothIndex, FanIndex), base on y 0, facing −Z (toward the stage). Rows at z −14, −10, −6; x = cx − 10 + 4·j (j = 0..5), the middle row shifted −1 (x = cx − 11 + 4·j). Variants cycle FanA..FanD. Fans 5..18 start Transparency 1.
- Character: your DJ booth, dim and small in the Garage, a light show by the Space Stage | Life: fans bob to every beat even in empty booths (ambient); gear lands, pumps and erupts on your drops (reactive).

### SpawnLocation
`Workspace.Map.Arena.SpawnLocation` at Vector3(0, 0.5, 0), 6x1x6, #34313f, Neutral true, Duration 0, Orientation (0, 0, 0), so LookVector is −Z, facing the stage (verify `dot(LookVector, (HeadlineScreen.Position − spawn.Position).Unit) > 0`). The server immediately pivots each booth owner to their `DeckSpot` (+ `Stage.RootHeightOffset`). A player with no booth (only possible above 8 in Studio) stays here with the WideShot camera.

### Tags  (one row per tag)
| Tag | ClassName | Zone (Workspace.Map.<Zone>) | Count | Attributes (name: type = value) | Purpose | Set by |
|---|---|---|---|---|---|---|
| Booth | Model | Booths | 8 | BoothIndex: number = 1..8; OwnerUserId: number = 0; Venue: number = 1; DropStartBeat: number = −1; DropEndBeat: number = −1; FansVisible: number = 4; Glow: string = "blue"; Combo: number = 0 (runtime writers in Data Flow) | booth lookup | world-builder (initial), StageService / RhythmService (runtime) |
| CrowdFan | UnionOperation (a Model if a union failed) | Booths (Booth<i>.CrowdPit) | 144 | BoothIndex: number = 1..8; FanIndex: number = 1..18 | CrowdFx bob, visibility | world-builder |
| CameraPoint | Part | Booths (8) and Arena (WideShot, 1) | 9 | BoothIndex: number = 1..8, WideShot 0 | CameraRig | world-builder |
| AgentMarker | Part | Booths (Booth<i>.DeckSpot) | 8 | BoothIndex: number = 1..8 | GameStateBridge.markers() for computer-player | world-builder |
| HeadlineScreen | Part | Arena | 1 | none | HeadlineGui target, StageFx | world-builder |

## UI Brief
Two ScreenGuis, ResetOnSpawn false, ZIndexBehavior Sibling. All sizes are Scale. Every button gets a UISizeConstraint MinSize 44x44. Clone prototypes are named `RowTemplate` (Visible false). No TextBox anywhere.

- **`TapGui`** (DisplayOrder 0, IgnoreGuiInset true): `TapZone` (TextButton, Size 1,1, BackgroundTransparency 1, Text "", AutoButtonColor false, Selectable false). It catches every tap that no DropGui element takes.
- **`DropGui`** (DisplayOrder 1, ScreenInsets DeviceSafeInsets). Hud Frames are Active false, so taps fall through to TapZone. Open panels are Active true, so taps on them never count as beats.
  - **`Hud`:**
    - `CheersLabel` (0.02,0.03 / 0.22x0.07, "👏 1,234").
    - `HypeMeter` (0.30,0.03 / 0.40x0.05) with `Fill` and `DropTag` ("DROP!" pulses when armed).
    - `ComboLabel` (0.40,0.09 / 0.20x0.05, "×24 COMBO", tier colour).
    - `CrowdMeter` (0.30,0.15 / 0.40x0.025) with `Fill` and `HeadlineIcon` "👥".
    - `BeatRing` (centre 0.5,0.42 anchor 0.5, 0.18 of height with UIAspectRatioConstraint 1):
      - `TargetRing` (UIStroke circle);
      - `ApproachRing` (shrinks from `Ui.ApproachScale` to 1 exactly on each beat);
      - `GhostHand` (TutorialStep 0 only);
      - `JudgeLabel` (PERFECT / GOOD / fizzle pop, `Ui.JudgePopSeconds`);
      - `NextPips` (4 dots: filled = tap, hollow = rest).
    - `CountIn` (centre, "3·2·1" in Gap).
    - `BossBanner` (0.5,0.20 anchor 0.5 / 0.5x0.06, "BOSS SET 0:38 · 41/54").
    - `QuickBuyButton` (0.76,0.84 / 0.22x0.11; "🔊 Bass Stacks 40 👏"; the cheapest available upgrade; dimmed with a progress fill when unaffordable).
    - `BoostBar` (0.02,0.40 / 0.08x0.2): `HypeShotButton` "⚡ 2", `CrowdPushButton` "📣 1"; hidden at 0, disabled in Gap.
    - `ButtonBar` (0.90,0.24 / 0.08x0.56, vertical UIListLayout): `GearButton`, `VenueButton` (pulses when bookable), `StyleButton`, `StoreButton`, `InviteButton` (`SocialService:PromptGameInvite`, shown only if `CanSendGameInviteAsync`), `LineupButton`, `SettingsButton`; each UIAspectRatioConstraint 1.
  - **Panels** (centred, anchor 0.5, 0.6x0.72, MinSize 300x260; `Title`, `CloseButton`, `List` ScrollingFrame):
    - `GearPanel`: `List.Row_<id>` with `Icon` (ViewportFrame of the GearPreview), `NameLabel`, `LevelPips`, `EffectLabel` ("+25% 👏"), `CostLabel`, `BuyButton`; locked rows show the venue icon.
    - `VenuePanel`: `CurrentLabel`, `NextLabel`, `ProgressBar` (venueEarned / bookCost), `MultLabel` "×2.5 forever", `ResetIcons` (gear and 👏 shown with a reset arrow), `BookButton`.
    - `StylePanel`: `List.Row_<id>` swatches with `SelectButton` and `LockLabel` ("🏆 1", "Day 3", "Festival").
    - `StorePanel`: `List.Row_<Key>` with `NameLabel`, `BlurbLabel`, `PriceLabel` from `Price_<Key>`, `BuyButton` ("Owned ✓").
    - `SettingsPanel`: `ReducedMotionToggle`, `EffectsButtons` (Auto/Low/Mid/High), `VolumeDown`/`VolumeUp`, `OffsetDown`/`OffsetUp` + `OffsetLabel` "+30 ms", `CalibrateButton`, `BeatClickToggle`.
    - `CalibratePanel`: `CalibratePad` (big TextButton 0.5x0.4), `ResultLabel`, `ApplyButton`.
  - **Cards:** `DropBurst` (+n pop near the ring), `FanMailCard`, `ToastStack`, `ShoutBanner`.
- Scripter wires: names, Visible, Text, every handler, prompts; QuickBuy picks the cheapest affordable row (else the cheapest overall); every value comes from attributes.
- ui-designer polishes: neon-on-ink palette (panels #15121f, borders glow colour, text #f5f3ff), UICorner, UIStroke, GothamBold, the ring's glow, and the readability of all glyphs.
- No gambling look: no spinning reveals, no "???".

## Signature Moments
1. **The First Drop (about 0:12).**
   - Trigger: your meter reaches 1000.
   - Build-up: 4 beats of muffled music (BuildFilter) with "DROP IN 4·3·2·1" on your DropTag.
   - The drop: confetti from the deck (base kit), camera punch, the crowd jumps, your avatar `PlayEmote("dance2")`, the Taste (every gear piece flashes in as a hologram for 8 beats), and a "+10 👏" burst.
   - Aftermath: the Quick Buy glows.
   - Builders: scripter (RhythmService drop, MusicSync, CameraRig, StageFx Taste); world-builder (GearPreview, the confetti emitter on DeckBody).
2. **Gear Lands.**
   - Trigger: Gear_Buy.
   - On the next downbeat the model falls 12 studs onto its anchor in 0.4 s with a spark puff, one more fan appears, and from then on it pumps on every beat.
   - Builders: world-builder (templates), scripter (StageService, StageFx).
3. **The Headline Drop (about every 1-2 min).**
   - Trigger: the Crowd meter fills.
   - HeadlineScreen counts down; every client's music filter-sweeps.
   - On the phrase: the SkyRig lasers fan across the whole row, every booth fires its drop gear at once, a 2-beat wide-shot cut shows the lineup, and contributors get a co-op bonus card.
   - Builders: scripter (SetService, StageFx, CameraRig); world-builder (SkyRig, HeadlineScreen).
4. **Moving Day.** Venue_Book swaps the backdrop with a 1-beat dolly, the gear clears, the crowd cheers, and a "CLUB ×2.5" card shows. Everyone else sees your booth change. Scripter plus world-builder (venue templates).

## Build Order
1. **world-builder:** the drop voxel palette and the assets to author; then the templates (11 Gear, 5 Venues, GearPreview copies). The scripter's visuals depend on these exact names.
2. **In parallel:**
   - **world-builder:**
     - Arena, Wings, Booth1..8 (DeckSpot, CameraPoint, AnchorRoot attachments, CrowdPit), SpawnLocation;
     - Lighting (+ StageBloom, VenueGrade), tags, `StreamingEnabled = false`;
     - SoundService.DropMusic + BuildFilter + BeatClick;
     - the camera-frame captures.
   - **luau-scripter:**
     - Remotes (7);
     - Shared config (Balance, Content, Products), RhythmMath (+ selfTest), DayMath;
     - PlayerSchema, RateLimiter, the PlayerData port, Analytics, StageService, SetService, RhythmService, ProgressionService, MonetizationService, Main with DevHooks.
3. **luau-scripter:** TapGui and DropGui hierarchy, DropClient and the Client modules. Cross-check that every FireServer path and payload matches the handlers. `DevHooks MathCheck` returns "ok".
4. **Music (can trail; the game is complete on silent rows):**
   - world-builder `search_asset` finds 4 instrumental tracks plus 1 faster boss track from Roblox's licensed music library.
   - The Game Master verifies the ids with `ContentProvider:PreloadAsync` and writes them into the game's `content/assets.json` `verified`.
   - The scripter measures BPM and audioOffset. Use the listed BPM where the asset shows one, then confirm with a Studio Client chunk: an `AudioPlayer` → `AudioAnalyzer` probe logs `PeakLevel` onsets over 20 s, and the inter-onset median gives the period and the first onset gives the offset.
   - The rows are filled in.
5. **Then:** review (Foreman C1 stays HIGH until real product ids), UI polish, playtester (Test 7 with `DevHooks Showcase(true)`: BaseParts ≤ 700 and the FPS read), computer-player.

## Part Budget
| Zone or agent | Parts | Notes |
|---|---|---|
| Arena | 25 | Floor, StageDeck, Barricade ×4, Trusses ×9, TopBeam ×4, HeadlineScreen, HeadlineFrame, SkyRigBody, SkyRigHeads, WideShot, SpawnLocation |
| Wings | 6 | 2 × (Tower, Grille, WingLights) |
| Booths (static) | 248 | 8 × 31 (deck 2, NamePlate, DeckSpot, CameraPoint, AnchorRoot, GlowStrip, Backdrop ≤ 6, 18 fans) |
| Gear (runtime, worst case) | 216 | 8 booths × 27 parts with all 11 gear owned |
| Taste preview (client-local) | 27 | one client, 8 beats, once per player |
| Reserve | 178 | |

Total 700 of 700, hard limit 3,000. Templates and GearPreview in ServerStorage/ReplicatedStorage are outside Workspace. The visual intensity comes from ParticleEmitters, Beams, lights, Bloom and SurfaceGuis, not from parts. Lights worst case is about 28; Low quality keeps only your own booth's and the SkyRig's.

## PLAY-TEST WALKTHROUGH
Goal: as a new player, tap until your first drop, buy your first gear, and take part in a headline drop.

Proof: `Players.<name>` attribute `TutorialStep` expected `3`, AND `ReplicatedStorage` attribute `HeadlineDrops` expected `>= 1`, within 20 seconds of the last step. Read with execute_luau, `datamodel_type: "Server"`. Backup: `Players.<name>` attribute `Drops >= 1`.

Rhythm transport: computer-player cannot hit beats through MCP latency, so it uses the Studio-only DevHook `Window "slot"`. The server then judges the first tap in every beat slot as at least Good; the taps still go through TapZone → BeatInput → `Rhythm_TapBatch` → RhythmService, so the real input path is tested. DevHooks exist only when `RunService:IsStudio()`. The windows are already generous for humans (±0.15 s).

Controls:
- Tap: click `Players.<name>.PlayerGui.TapGui.TapZone` (`user_mouse_input` with the instance path), or Space (`user_keyboard_input`).
- Buttons: `Players.<name>.PlayerGui.DropGui.Hud.QuickBuyButton`, `DropGui.Hud.ButtonBar.GearButton`, `DropGui.GearPanel.List.Row_speakers.BuyButton`, `DropGui.GearPanel.CloseButton`.
- DevHooks: `return game.ServerStorage.DevHooks:Invoke("<Op>", ...)` (Server).

Hazards per zone: Workspace.Map.Arena: none | Workspace.Map.Booths: none | Workspace.Map.Wings: none. No damage exists anywhere. The character is anchored on its deck, so "cannot walk" is expected.

Steps (solo, so BoothIndex 4, cx −12):
1. Start play. Spawn at `Workspace.Map.Arena.SpawnLocation`. Within 10 s expect:
   - `DataState = "Ready"`, `BoothIndex = 4`, `TutorialStep = 0`, `Cheers = 0`;
   - HumanoidRootPart within 4 studs of (−12, 7.5, −28) (`Workspace.Map.Booths.Booth4.DeckSpot` + 3);
   - `Booth4.OwnerUserId` = your UserId;
   - ReplicatedStorage `SetState = "Playing"` within 6 s;
   - Client read: `workspace.CurrentCamera.CameraType == Enum.CameraType.Scriptable`.
   If `BossActive` is true, wait for the next track.
2. Server: `DevHooks:Invoke("Window", "<name>", "slot")` → expect "ok slot" and player attribute `DevWindow = "slot"`.
3. Click TapZone 3 times about 1 s apart. Expect within 2 s: `TapsScored >= 1`, `Hits >= 1`, `TutorialStep = 1`, `Cheers >= 1`.
4. Keep clicking TapZone (one click every 0.6-1.5 s) until `Drops >= 1` (expect ≤ 12 clicks; HypeMeter climbs about 120 per Good). Expect `Booth4.DropEndBeat > Booth4.DropStartBeat` and `TutorialStep = 2`.
5. Keep clicking until `Cheers >= 40` (expect ≤ 15 more clicks; clicks during the drop pay ×3). Expect `DropGui.Hud.QuickBuyButton.Text` to contain "40".
6. Click `DropGui.Hud.QuickBuyButton`. Expect `Gear_speakers = 1`, Cheers down by 40, `TutorialStep = 3`, and `Workspace.Map.Booths.Booth4.Gear.speakers` existing with 4 BaseParts.
7. Server: `DevHooks:Invoke("FillCrowd")` → expect ReplicatedStorage `CrowdMeter = CrowdTarget − 1`. Click TapZone twice. Expect `HeadlineArmed = true`, then `HeadlineDrops >= 1` within 12 s (the next 16-beat phrase).
8. Optional, report only: `DevHooks:Invoke("Track", "boss1")`, then `DevHooks:Invoke("AutoGroove", "<name>", true)`. After the boss track ends expect `BossClears >= 1`. Then `AutoGroove false` and `Window normal`.

Abort if:
- `BoothIndex` is not set within 15 s;
- `SetState` is never "Playing" within 15 s;
- `TapsScored` is still 0 after 5 clicks with `DevWindow = "slot"`;
- `Drops` is 0 after 30 scored hits;
- the camera is not Scriptable;
- the output shows any error from Main or a Service.

## Risk Areas
- **Audio latency (mobile, Bluetooth up to about 250 ms):** judgement uses the server clock, not the audio. The visual ring is offset by the player's calibration, the calibration panel measures it, and the windows are generous. MEDIUM.
- **BPM and offset of licensed tracks are unknown until measured:** rows carry soundId 0 until verified and measured; the game is fully playable silent with the visual ring and BeatClick. The AudioAnalyzer probe is Studio-only and never ships. MEDIUM.
- **Unauthorized audio is silent with no error:** PreloadAsync verification before any id enters a row (C3 gate). After `Sync.LoadTimeoutSeconds` the BeatClick turns on by itself.
- **The timestamp payload (the one non-index payload):** bounded to the receive time, monotonic, one score per beat, rate-capped. Rests punish blind tapping. A perfect bot equals a perfect human, and income is capped by BPM × perHit. The luau-reviewer must see these checks in the handler (R3).
- **Low-end phones:** quality tiers, the light cap, `BulkMoveTo` for fans, particle scales, no streaming of extra parts. Playtester Test 7 runs `Showcase(true)`.
- **Photosensitivity:** flash cap `Fx.MaxFlashHz`, no white full-screen flashes, Reduced Motion. ui-designer and reviewer both check.
- **Locked camera framing differs per aspect ratio:** world-builder's capture acceptance; the HUD keeps the centre band clear.
- **`Humanoid:PlayEmote` can fail on some avatars:** pcall; it is cosmetic.
- **8 booths:** Max Players 8 (studio_ui gate). A 9th Studio client gets the crowd view and the StageFull toast.
- **Server hitch:** the beat index is derived from time, so missed beats are processed in order and nothing double-pays (lastScoredSlot).
- **Economy defaults are untested:** venue thresholds and gear curves are first guesses (about 20 min to the Club). The Analytics funnel and Cheers source/sink feed economy-designer in Phase 3.
- **Title "DROP" reads as a dropper obby in search:** recommend HYPE DROP; Aiden picks. `Data.StoreName` is title-independent.
- **The orthographic camera and animated images (RDC 2026):** behind `Camera.UseOrthographic`; never required.
- **Script count (27):** the client is split by concern; a new feature goes into an existing module or a config row.

## Mobile Checklist
- [x] every action has a touch path (tap anywhere; HUD and panel buttons; touch controls disabled because the avatar never moves)  - [x] UI Scale-based, 44 px MinSize on every button, ScreenInsets DeviceSafeInsets, LandscapeSensor  - [x] parts under budget (≈ 522 worst case of 700; hard limit 3,000)

## WAITING ON AIDEN
- { "gate": "genre", "ask": "Pick the title: the bare word DROP reads as a dropper/falling obby in Roblox search (The Dropper, DROPPER HELL, Realistic Phone Drop Test), so the architect recommends HYPE DROP, with Drop the Beat! or Build the Drop as alternatives.", "since": "2026-10-21" }
- { "gate": "universe", "ask": "When the game is scheduled, create its universe once in Studio (Baseplate > Publish to Roblox as a new experience, Private).", "since": "2026-10-21" }
- { "gate": "studio_ui", "ask": "Experience Settings for the new universe: Places > Max Players 8; Avatar > R15 only; Security > Enable Studio Access to API Services.", "since": "2026-10-21" }
- { "gate": "pricing", "ask": "Create and price 2 game passes (2× Cheers, VIP Booth cosmetic) and 2 developer products (Hype Shot: fill your meter once; Crowd Push: +25% to the server's Crowd meter), then send the 4 ids; and decide whether an auto-tap pass exists at all (architect recommends no).", "since": "2026-10-21" }
- { "gate": "questionnaire", "ask": "Answer the maturity questionnaire as Minimal: an all-ages DJ stage show with instrumental licensed music, no violence, blood, fear, romance, crude humour, alcohol or smoking; built-in chat only (no free-form creation); no paid random items; no paid trading.", "since": "2026-10-21" }

ARCHITECTURE COMPLETE