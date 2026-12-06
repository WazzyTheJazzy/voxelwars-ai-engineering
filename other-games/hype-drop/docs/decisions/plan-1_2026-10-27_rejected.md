<!-- Plan Claude proposed on the laptop, 2026-10-27T04:38:50.998Z. Outcome: rejected. My reason: The story doesn't have any pressure or threat to make the player want to actual help the world. If the enemy is friendly that somewhat defeats the purpose. -->

# HYPE DROP — "Bring Back the Drop": story, Story mode, cutscenes, and a generated-music pipeline

## Context
Aiden (2026-10-26/27): "I plan on adding a ton more music. We need cutscenes, we need a reason the player is djing.
Write a story. Let's find a way to implement." Then: "I am going to sleep. Integrate into story so I can see in the
morning." His decisions:
- Story: **Bring Back the Drop**. Delivery: **a solo Story mode AND the multiplayer arena**, an intro on first join,
  chapter scenes at each venue, a **Tour Log** to rewatch.
- Music: **he generates it with YuE2** (style tags + lyrics with [verse]/[chorus]); we write the prompts. **One sung
  story anthem per chapter + instrumentals** (changes today's "no vocals at all" rule).
- **Schema v2 approved** for story save data. **Shared progression** across both modes.
- Meshy: **story first** (~122 of the 127 credits left under his 1,000 cap: HOOPLA, KNOX, new VOLT moves); the crowd
  Phase 7 waits for a cap raise.

Why a solo mode: one server-wide song clock drives every booth (SetService:304-313), booths are auto-assigned at join
(Main:1075-1081), and the usable Gap is ≤ ~8 s (Balance:169-176, Showtime:2129). Real story scenes (20-60 s) only fit
where the player owns the clock. Refs below are `src-mirror` Module:line (T-Interactive/games/drop/src-mirror/).

## The story (bible draft; the architect formalizes it in step N2)
**Premise.** DJ VOLT, a friendly chrome robot DJ (Content:375-376), noticed every drop ends in quiet. He hated the
quiet, so he put every speaker in the world on one perfect loop that never ends and never drops. People stopped
dancing. Your old deck still has a real DROP. Each venue you win back dances again. VOLT's turn is earned: his wall
slogan "NO ENDINGS. NO SILENCE."; FROST says he "stopped right before drops"; the cheers after your hush confuse him;
at the Space Stage he learns the hush comes "right before the best part" and drops WITH you.

| Cast (working names, name search before rows) | Role | Voice | Asset (story-first) |
|---|---|---|---|
| YOU | the DJ; never named, never speaks | others say "DJ" | your avatar; code DJ clips (0 cr) |
| MC HOOPLA | hype partner, narrator | one CAPS word per line | Meshy host rig + Talk/Gasp (~63 cr) |
| DJ VOLT | made the loop; on every wall; live from Ch.3 | clipped robot → "we" | existing rig + Talk/HighFive/Drop (~9 cr) |
| PIP | next-door kid, first fan | short, excited | recoloured FanRig_B (0 cr) |
| KNOX | Club bouncer: rules first, then bouncing | deadpan | Meshy crowd-class rig + 3 clips (~50 cr) |
| DJ FROST, DJ PLUME | headliners stuck on the loop, freed into friends | cold puns; parade calls | pixel portraits + VOLT's clips until a cap raise |

| Scene | Trigger | Solo / arena | Beat (sample lines) |
|---|---|---|---|
| P0 Cold Open | first join, booth-less | ~20 s wide shot / same | HOOPLA: "The world's stuck on ONE loop." "Your old deck has a real DROP." |
| P1 Old Deck | Story start | 40 s / — | "Tss. Tss. Every speaker, forever." "Nobody dances." "Is that a DROP button?!" |
| P2 Next Door | first drop | 25 s / card | PIP: "My feet moved by THEMSELVES!" HOOPLA: "That's a drop, kid." PIP: "AGAIN!" |
| P3 Garage Gig + anthem | Prologue goals | 30 s + anthem / card | "Four friends, one REAL drop." PIP: "Somewhere BIGGER?" "The Club… only the loop gets in." |
| C1-1 Velvet Rope | Club booked | 35 s / chapter card | KNOX: "Not on the Loop List." HOOPLA: "We're a SHOW!" KNOX: "Rules are rules." |
| C1-2 Foot Tap | first Club drop | 20 s / card | KNOX: "That's… not the loop." "Foot. Stop. Tapping." PIP: "He's TAPPING!" |
| C1-3 On the List + anthem | Ch.1 goals | 45 s + anthem / card | KNOX: "New rule! Feel the drop? You're ON!" "(I'm bouncing. Shh.)" |
| C2-1..3 Festival | booked / beat FROST / goals | 40-30-40 s / cards | the Loop Towers; FROST thaws: "VOLT stopped right before drops." VOLT: "…Interesting." |
| C3-1..3 Stadium | booked / beat PLUME / beat VOLT | 35-45-30 s / cards, VoltEntrance, BossVictory | PLUME: "Band… HALT!" VOLT: "Drops end in silence." … "Does not compute. I'll loop the STARS!" |
| C4-1..2 Space Stage | booked / finale song | 45 s, in-play flourish + 60 s / cards | HOOPLA: "That's the HUSH! Right before the best part!" VOLT: "Can I drop WITH you?" |

Anthems (each chapter's finale and a "record the loop erased"): *Bring Back the Drop* (Prologue), *Everybody's On the
List* (Club), *Wake Up the Field* (Festival), *Louder Than the Loop* (Stadium), *Drop With Me* (Space; the chorus lands
on your drop). Chapter bosses: Club none (KNOX), Festival FROST, Stadium PLUME then VOLT, Space VOLT finale.
Kid-safe: rivals are good sports who bow, VOLT stays friendly, humour slapstick at most; originality: venue chapters,
never "Week/vs/battle" (the nearest structure is FNF's story weeks).

## Design
**Modes (same place, reserved solo servers).** New `ModeService.detect()` before PlayerData.init (Main:1006):
`PrivateServerId ~= "" and PrivateServerOwnerId == 0` → Story, else Arena; Studio reads ServerStorage `DevServerMode`;
result → ReplicatedStorage `ServerMode`. Arena: `Main.join` stops auto-assigning (1075-1081); players wait booth-less
(the existing NoBooth state; gameplay remotes already refuse BoothIndex 0) through the intro and **TitleGui** (STORY
START/CONTINUE · CH.n, LIVE ARENA), then `Mode_Choose` claims a booth (StageService:526-579) or `saveNow` →
`ReserveServer` → `TeleportAsync` (retries, TeleportFailed toast). Story server: booth 4 only. Studio: STORY converts
the running server (teleports fail in Studio), DevHooks `Mode(name, "Story", chapter)`.

**Story clock (solo).** A new SetState **"Scene"** between tracks; SetService stays the sole writer; API
`queue(row) / hold(scene, seconds) / release()` writing `SceneIndex/SceneSerial/SceneUntil`; release → `startTrack`
with the usual Gap; a server timeout `min(seconds + SceneGraceSeconds, SceneHoldMaxSeconds)`. Client
`ClientState.windowEnd()` (SceneUntil in a scene) feeds Showtime (2129, 2161, stepSafety 2901-2922) and
`CameraRig.shotOverdue` (298-304). MusicSync fades the old song (it otherwise plays on, 255-260) and plays the bed.
`mustWin` bosses read `RhythmService.beatRival`; a loss re-queues behind a retry scene.

**Arena (no Gap ever grows).** Rotation: only `arena ~= false` rows, a shuffle bag (`Set.NoRepeatTracks = 4`), an
opener ≤ `Set.OpenerMaxBpm`, bosses round-robin from a random rival, `NextTrackIndex`/`NextBossIn` published and a
silent `SoundService.DropMusicPrefetch` preloads the next song. Story shows as a `ChapterCard` flourish (≤ 6 s, no
camera), a chapter line on VenueUnlock's card, one VOLT line on boss-Gap tickers, freed records on the NEXT line, and the
Tour Log's comic pages (3-6 text-free stills with Copy lines + "WATCH IN STORY MODE").

**Save data, schema v2 (approved).** `SCHEMA_VERSION = 2`; `profile.story = { introSeen, cleared, active,
checkpoint, scenesSeen = {}, records = {} }` (records: trackId → os.time freed) with `MIGRATIONS[1]`; PlayerData
SET_FIELDS/SEED_NESTED_FIELDS/reconcileContent clamps (PlayerData:123, 141, 334-354); store name stays
`HypeDropPlayer_v1`. New **StoryService** is the only writer (attributes StoryIntroSeen/Cleared/Active/Checkpoint,
Scene_<id>, Record_<id>, `leaderstats.Tour`). A chapter is open when `venue >= row.venue and cleared >= index - 1`.

**Remotes (C→S; RateLimiter + typeof/range/state each).** `Mode_Choose(modeIndex, chapterIndex)` 2 s;
`Story_Begin(chapterIndex)` 1 s (story server, solo owner, at the menu, chapter open); `Story_SceneDone(sceneIndex,
holdSerial, skipped)` 0.5 s (must match the live hold; arena only for the intro). Replays at the solo menu are
client-only (idle clock). Ui_Notify gains ChapterCleared, RecordFreed, TeleportFailed.

**Scenes and UI.** Content `Cast`, `Chapters`, `Setlists` (`{id, venue, tracks, anthem, boss}`), `Scenes` (steps: at,
kind shot|line|actor|dj|crowd|wall|fx|sfx|wait, ref, speaker; lines from Copy only, ≤ 60 chars, no `{name}`),
`StoryMarks`, story Shots (Content:1103-1109), crowd moods Still/Loop, Moments `StoryScene`/`ColdOpen`/`ChapterCard`;
Balance `Story = { SoloBooth 4, ChooseTimeoutSeconds 120, SceneGraceSeconds 5, SceneHoldMaxSeconds 90,
SceneMusicFadeSeconds 1, ArenaCardSeconds 6, FinaleMinHits 20, FreeMinHits, TeleportRetries 3 }`. One
`BUILDERS.StoryScene` walks steps through Showtime's existing walker (1353-1411; a tap-hold shifts the anchor).
`ShowGui.Dialogue`: pixel portrait (recoloured like the VS faces, Showtime:772-811), name plate, typed line
(whole line under Reduced Motion), TAP hint, SKIP; y ≥ 0.70. New client modules `StoryClient` (title, chapter select,
Tour Log) and `StoryCast` (solo actors cloned into `Booth<i>.ClientFx` at StoryMarks, ≤ 3 on stage, moved in code; arena
actors are wall-only via StageFx RivalView, StageFx:2325-2389). Every brightness change through flashSoon.

**Music pipeline.**
- Prompt packs `T-Interactive/games/drop/music/prompts/<chapter>.json` → `<chapter>.sheet.md` (copy-paste for YuE2):
  id, title, story blurb, flow (instrumental | song), style tags with BPM, form in 4-bar blocks (drop after one silent
  beat, kick on bar 1 beat 1), excerpt/drop bars, takes, credit; anthems carry kid-safe lyrics. BPM bands: sets 96-140,
  anthems 104-136, bosses 128-140 or 150-158; never 141-149 or ≥ 160 (Main:229-247, Balance:322).
- First batch 27 tracks: Prologue 3 + anthem; Club 4 + anthem; Festival 4 + anthem + FROST boss; Stadium 4 + anthem +
  PLUME boss; Space 4 + anthem + VOLT redone. Until Aiden's songs arrive, setlists use today's tracks as stand-ins.
- Aiden: rights check (YuE2 weights CC BY-NC with a creator permission to monetize outputs), generate 4-6 takes, trim,
  −14 LUFS, FLAC 48 kHz, upload from his account (2,000/30 days ID-verified), send `music/intake/<batch>.json`.
- Saved tooling: `T-Interactive/tools/music/intake.luau` (probe, measure BPM/offset/drops/tempo stability, speech-to-
  text, release), `analyze.mjs` (cross-check, calibration click, ACCEPT/LISTEN/REGENERATE), `music-rows.mjs` (rows,
  assets.json, apply chunk). content-lint **C4** (soundIds must be verified) and **C5** (vocal rows need a reviewed lyrics
  hash). Track rows gain optional `vocals, lyrics, credit, sleeve, arena, gain`; Main boot checks for bar-aligned
  lengths and drops. Lyric review: word list → luau-reviewer → Aiden → hash; sung takes checked by speech-to-text + ear.

## Overnight execution (Aiden asleep; GM runs it; defaults stand, Aiden vetoes in the morning)
Keep the PC awake (`request_keep_awake`) so Studio renders for play-tests. Every Studio write is mirrored to git;
nothing is saved to Roblox or published (the place save waits for Aiden).
- **N0 Record:** decisions in state.json / decisions.md (story, vocals rule change, schema v2, shared progress, Meshy
  story-first ~122 credits approved); gate #25 deferred, #26/#27 stand; HQ card + asks updated.
- **N1 Close cycle 2 (Studio):** roblox-playtester (Tests 1-8) → computer-player walkthrough → fix any HIGH/CRITICAL
  → record and commit. The stopped UI pass folds into the story UI pass (N6).
- **N2 Paper, in parallel with N1 (no Studio):** roblox-architect TYPE B spec from this plan (reports/c4/), with
  every Content/Balance row, the remotes table and the walkthrough; music prompt packs + sheets for Prologue and Club and
  all 5 anthem lyrics drafts; luau-reviewer lyric verdict.
- **N3 Meshy (GM, in parallel):** HOOPLA (2 concepts → pick the board default → mesh → rig → Talk/Gasp), KNOX (2
  concepts → mesh → rig → 3 clips), VOLT Talk/HighFive/Drop; balance checks, ledger rows, downloads, glbcheck.
- **N4 Story foundation (Studio, after N1):** luau-scripter: schema v2 + migration, ModeService + deferred claim +
  Studio path, StoryService, SetService Scene state, 3 remotes, Content/Balance rows → luau-reviewer → mirror-gate.
- **N5 Story client + world:** luau-scripter: StoryClient (TitleGui, chapter select, Tour Log), Dialogue UI,
  BUILDERS.StoryScene, StoryCast, ClientState/Showtime/CameraRig/MusicSync seams; world-builder: StoryMarks, story Shots
  by projection, Garage props, rig imports (HOOPLA/KNOX/PIP); GM publishes clips → review → mirror-gate.
- **N6 Prologue playable:** scenes P0-P3 with stand-in tracks → ui-designer (story UI + the cycle 2 ShowGui pass) →
  roblox-playtester → computer-player Story walkthrough → commit, push. **N7 if time remains:** Chapter 1 (C1-1..3).
- **Morning hand-off:** HQ card "Story: Prologue playable in Studio" with how to see it (Play → intro → STORY), the YuE2
  sheets + lyrics to approve, the Meshy looks to veto, the place save, and the new gates.

## Verification
- Quality gate per build: luau-reviewer PASS, `node T-Interactive/pipeline/foreman.mjs mirror-gate T-Interactive/games/drop`
  PASS (schema-guard sees v2 + migration; a seeded raw v1 profile migrates with every field kept), roblox-playtester
  PASS, computer-player completes the walkthrough.
- Story walkthrough proof attributes: fresh profile → ShowGui `StoryScene` "ColdOpen" within 10 s, then TitleGui;
  STORY → ReplicatedStorage `ServerMode` "Story", `SetState` "Scene" with `SceneUntil`, `StoryLine` advances on taps,
  release → Playing within Gap + 1 s; first drop → "P2:long" with PIP on stage; Prologue goals → anthem → player
  `StoryCleared` 1, `Record_<anthem>` set; skip ends a scene ":skipped".
- Arena regression: LIVE ARENA claims a booth; cycle 2 walkthrough W1-W10 still pass; `StoryCameraInPlay` stays 0 over
  10 min; no Gap longer than today's; shuffle never repeats within 4.
- Performance (Test 7 with 3 actors): parts ≤ 900, booth tris ≤ 250k, Low Animators ≤ 8, GraphicsTexture ≤ 160 MB.

## Risks and Aiden gates
- Teleports cannot run in Studio: the real Story transport is proven only after a Private publish and a run in the
  Roblox app (new studio_ui gate). The save lock between servers relies on `saveNow` before teleport.
- schema-guard has no baseline yet, so S2/S3 cannot fire; the reviewer and the seeded v1 drill prove `MIGRATIONS[1]`.
- Generated audio: tempo drift (per-bar check; fix via `score.abc` re-render), moderation delays, sung words off the
  sheet (speech-to-text + ear), loudness (−14 LUFS + row gain).
- Gates for Aiden: the place save; the questionnaire text (#6) now covers sung anthems; YuE2 rights check; lyric
  approval; Meshy look vetoes; Phase 7-9 cap raises (#25-#27); Max Players 8 (#4); the live Story test.

## Critical files
- src-mirror: `ServerScriptService/Services/SetService.luau`, `PlayerSchema.luau`, `PlayerData.luau`,
  `StageService.luau`, `RhythmService.luau`, new `ModeService`/`StoryService`; `Main.server.luau`;
  `ReplicatedStorage/Shared/Config/Content.luau`, `Balance.luau`; client `Showtime.luau`, `ClientState.luau`,
  `CameraRig.luau`, `MusicSync.luau`, `StageFx.luau`, `DropClient.client.luau`, new `StoryClient`, `StoryCast`.
- Pipeline: `T-Interactive/pipeline/lib/gates/content-lint.mjs` (C4/C5), new `T-Interactive/tools/music/*`,
  `T-Interactive/games/drop/music/prompts/*`.
- Design sources: reports/c2/roblox-architect-showtime.md, reports/c3/roblox-architect-characters.md.

