# HYPE DROP — Architecture Document
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments) | Studio: not provided (paper only; place "music game", placeId 106505494394351, universe 10772403712; no Studio calls made) | Report path: T-Interactive/games/drop/reports/c2/roblox-architect-showtime.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2, "A:<n>") amended by reports/06-roblox-architect-rev3-production-plan.md (rev 3, "R3") and reports/09-roblox-architect-rev3.1-fit.md (rev 3.1, "RB<n>"); as built per reports/12-phase0-build.md, reports/phase0/* and src-mirror/ (30 scripts) | Task: TYPE C (feature) "Showtime": the animations and cutscenes Aiden picked (moments 1, 2, 3, 6, 7, 8, 10, 11, 12, 13, 14 of briefs/c2-showtime.md) specified on top of the built Phase 0 game: a client moment director, each moment beat by beat, the DJ R15 clips, the Meshy clip picks, new Content/Balance/Assets rows, DevHooks proofs, decisions on buglist #2 #4 #5 #10 #15 #16, build order, budgets, risks
Task type: C-HYBRID | Genre: rhythm clicker / incremental (HYPE DROP)
Feature: Showtime
HOOK: You're the DJ: tap on the beat to hype your crowd until the beat DROPS and the whole arena erupts, and every upgrade is new stage gear that joins the show.
ORIGINALITY CHECK: PASS
Originality source: carried from cycle 1 (revision 3, report 06; revision 2 online check 2026-10-21): this feature changes no loop step, no metadata field and no place structure
CONTENT LABEL TARGET: Minimal
KITS USED: none
PART BUDGET: 900 (hard limit 3,000; actual before this cycle 340 static under Workspace.Map, Showcase worst 588 server / 648 client; this feature adds at most 44 client-local parts, worst 692)

Precedence for this document: a block here beats rev 3.1, rev 3.1 beats rev 3, rev 3 beats rev 2. Everything not named stays in force. Colours, fonts, exact layouts and FX looks belong to experience-designer's `experience-spec-showtime.md` and `art/board-showtime/`; every hook it fills is named below as **[look: <hook>]**.

## Overview
Showtime adds a client "moment director" that turns the game's big events into short shows without ever costing a tap:
- **Gap cutscenes** (camera, HUD hidden, skippable, long first time / short after): Venue Unlock (1), DJ VOLT Entrance (2), Boss Victory / Loss (3). They play only in the gap between songs, which the server now lengthens when one is due.
- **In-the-moment flourishes** (no camera takeover): Gear Unboxing (6), Tier-Ups (7), In The Zone (8), Fan Milestones (10), and the Between Songs count-in (11), which runs every gap and helps players catch the new beat.
- **New moves**: 8 code-authored R15 DJ clips (12), 3 Meshy crowd clips (13), 3 Meshy VOLT clips (14): 18 credits.

Two new client modules (32 scripts): `Showtime` (director, timelines, cards) and `ShowFx` (world and LED-wall effects of moments). Existing modules get small hook APIs; nothing they do today changes except where named. **No new remote.** Server changes: gap lengths (SetService), a deferred venue swap that lands at the end of the song (StageService, ProgressionService), one new booth attribute `BossWins`, a fan-milestone pit bonus, a Studio-only DevHooks op. Player-data schema unchanged (v1, no migration): "first time" is derived from existing stats.

## Feature Scope
- **Flavour:** C-HYBRID (client systems and UI, server timing, GUI/FX templates, animation assets).
- **Agents:** luau-scripter (4 runs), experience-designer (spec, then build mode for GUI and FX templates), world-builder (1 small run), Game Master (Meshy calls, imports, clip fix, Clip Editor publishing, id verification), luau-reviewer, ui-designer, roblox-playtester, computer-player.
- **World changes:** yes, small: PlateGui label inset on 8 booths (#4), optional WideShot retune (#16b), new SurfaceGui children in 4 gear templates + 4 previews, new `HeadlineGui.ShowLayer`, 5 new `Assets.Fx` templates. No new static parts in Workspace.Map.
- **Current actuals:** 30 scripts (703,981 bytes), Workspace.Map 340 BaseParts (Arena 64, Wings 4, Booths 272), Showcase 588 server / 648 client; 13 published clips (DJ_GrooveRm still ""); Meshy 145 credits left of the 1,000 cap.

## Feature Design

### FD1. The director (`Client.Showtime`) and who owns what
**Module map** (one-directional requires; no existing module ever requires Showtime or ShowFx; they read `ClientState` state instead):

| Module | Owns |
|---|---|
| Showtime (new) | the queue, priorities, windows, versions (long / short / rm / card), skip, timelines, the `ShowGui` ScreenGui (cards, ticker, letterbox, skip hint), test hooks, `ClientState.setShowtime` / `setZone` |
| ShowFx (new) | `HeadlineGui.ShowLayer` (wall glitch, eyes, count, title), screen close-ups (`PanelGui.Show` / `JumboGui.Show`), venue shutter and piece-by-piece build, trophy rise, phone lights |
| CameraRig | the camera; new shots (`Content.Shots`) in mode `Showtime`; RM fade cuts; zone creep |
| StageFx | gear, lights, governor, DJ, VOLT: new public hooks (FD6) incl. tier ring + glint on every booth |
| CrowdFx | crowd: mood overrides (`Content.CrowdMoods`), run-in, pit wave |
| Hud | count-in digits + ghost approach rings, zone trail, cinematic HUD fade, approach-ring fade-in (#5) |
| Notify | unchanged listener; defers BossResultCard, GearLanded toast and ShoutBanner to Showtime when `ClientState.showtimeReady()` |
| MusicSync | count-in ticks and BeatClick on count beats |

**Queue and priority.** Each moment is a `Content.Moments` row (FD7). One cutscene at a time; flourishes run in parallel with each other but their ticker cards queue (one card on screen; a card waiting longer than `Showtime.TickerMaxWaitSeconds` is dropped). When two cutscenes fall in one gap, the highest priority plays its best fitting version and the others degrade to their **card** version (ticker card plus their world bits: trophy, gear fire), never a second camera move.

**Windows (never take the camera while a beat must be tapped).**
- A cutscene's window opens at the gap start (`SetState` "Gap" with the new `TrackStartTime`), except Venue Unlock, which opens `Showtime.ShutterLeadBeats` (1) before the swap, on the old track's first closing beat (beat `TrackLengthBeats`; no slot there can score).
- The window closes at `countStart = ClientState.heardTime(-Showtime.CountInBeats) - Showtime.HudReturnSeconds` on the new clock. The count-in (FD3.8) always owns the last `CountInBeats`.
- Version pick: long if `window >= row.longSeconds` and the long condition holds; else short if `window >= row.shortSeconds`; else card. Remaining steps are time-scaled when the window shrinks after re-planning at the gap start (scale >= `Showtime.MinTimeScale` 0.75), else the director jumps to the short tail.
- No cutscene camera when: a panel is open (`ClientState.panel() ~= nil`), the camera is in Lineup, the player has no booth, or the player joined mid-gap: short (or card) without camera.

**First time vs repeat (no schema change).**

| Moment | Long when | Short when |
|---|---|---|
| Venue Unlock | always (each venue happens once in a lifetime) | skip target, RM uses rm |
| VOLT Entrance | `BossClears == 0` and not yet shown this session | otherwise |
| Boss Victory | `BossClears == 1` after the win (first win ever) | otherwise |
| Boss Loss | (short only) | always |
| Gear Unbox | always (each piece arrives once) | — |
| Tier-Up | no owned gear had level >= 5 before this change (first tier-up ever), once per session | otherwise (no card) |
| In The Zone | `BestCombo < 48` before entering (first ever) | otherwise (no card) |
| Fan Milestone | always (each threshold is crossed once) | — |

**Skip.** Any tap (TapZone, Space, ButtonA: Showtime subscribes to `ClientState.Prediction`, which BeatInput publishes for every tap, judgement None included) during a skippable cutscene calls every hook's `finish` (end state at once), `CameraRig.releaseShot(Showtime.SkipReturnSeconds)` and the HUD returns. The tap itself is processed normally (in a gap it is None and not sent). `ShowGui.Letterbox.BottomBar.SkipHint` shows "TAP TO SKIP" in long versions only.

**Reduced Motion (version "rm").** Camera flights become `CameraRig.fadeShot` cuts (NightInk at `Camera.RmOverlayTransparency`, never white); no pop scale, shake, glitch bars, run-ins, spins or shutter roll (fades instead); character one-shots keep their RM rows (FD4/FD5); every light, flash and sweep stays under the governor (E7, RB15).

**Low quality.** No screen close-ups (ticker icon only), no phone-light parts (impostor `_Up` only), light versions for other booths only on full-fx booths, trophy on your booth only.

**Multiplayer.** Your cutscene camera and cards are yours. Others see a light version on your booth with no camera: the venue build (from your booth's `SwapBeat` / `Venue` / Backdrop), the victory gear fire and trophy (from `Booth<i>.BossWins` +1 during the post-boss gap), tier rings (from the gear's `Level`), run-ins (from `FansVisible`), and your DJ's clips (they replicate). VOLT's entrance, the count-in and the boss result are shared moments: every client runs them on its own copy of the LED wall, docked over its own booth.

**Performance contract.** No allocation per frame: timelines are built once per moment start as frozen step arrays and walked by index from `onRender`; ShowFx and CrowdFx add to their existing single `BulkMoveTo` arrays; screen/ticker viewports reuse one pooled GearPreview clone per viewport. No new Light instance anywhere (the unbox sweep reuses `HushSpot`). Budgets: FD8.

### FD2. Server signals

| Moment | Trigger (client reads) | Server source | New? |
|---|---|---|---|
| Venue Unlock | own booth `SwapBeat` >= 0 (pending), `Venue`, then the Backdrop swap at the track end; `Ui_Notify VenueBooked` (a venue) | ProgressionService / StageService | swap timing changed (below) |
| VOLT Entrance | `SetState` "Gap" with `BossActive` true and `TrackRival` > 0 | SetService | no |
| Boss Victory | `Ui_Notify BossCleared` (a Cheers, b Fans, c rival) + `BossClears` | RhythmService | no |
| Boss Loss | `Ui_Notify BossLost` (a rival) | RhythmService | no |
| Victory light version (others) | `Booth<i>.BossWins` +1 while the previous row was a boss | StageService.writePlate | **new booth attribute** |
| Gear Unbox | `Ui_Notify GearLanded` (a gear index) | ProgressionService | no |
| Tier-Up | own `Gear_<id>` crossing a tier; others: gear model `Level` | ProgressionService / StageService | no |
| In The Zone | own `Combo`, `BestCombo` | RhythmService | no |
| Fan Milestone | own `Fans` crossing a `Content.FanMilestones` row; `FansVisible` (+pitBonus) | ProgressionService / StageService | FansVisible formula changed |
| Between Songs | `SetState`, `TrackIndex`, `TrackBpm`, `TrackStartTime` | SetService | no |
| Dev | player attribute `DevShowtime` (Studio only) | Main DevHooks | **new, Studio only** |

**Server changes (all server-authoritative, no client input):**
1. **Deferred venue swap.** `Venue_Book` keeps its validation and its single update (venue + 1, LevelCap, VenueReady, glows, messages, analytics, all at once). Only the visual swap moves: StageService records a pending swap and sets `SwapBeat = TrackLengthBeats - 1 + Rhythm.ScoreLagBeats` (the current track's last closing beat; in a Gap, the coming track's). SetService's `endTrack` calls `StageService.flushSwaps()`, which applies every pending backdrop, pit and plate change at once (the old `swapAt` task.delay is removed). Dev `Venue`, join and Showcase stay at once (`SwapBeat` -1).
2. **Gap lengths.** `SetService.startTrack` gap = `Set.GapSeconds`, or `Set.BossGapSeconds` before a boss row; then `max(gap, Set.AfterBossGapSeconds)` when the ended row was a boss; then `max(gap, Set.ShowtimeGapSeconds)` when `flushSwaps()` returned > 0 or a Studio `requestShowtimeGap()` is pending.
3. **`BossWins` booth attribute** (number, 0 on an empty booth): written by `StageService.writePlate` = the owner's `stats.bossClears` (the same number as the TrophyLabel).
4. **Fan milestone pit bonus:** `FansVisible = min(Stage.FansMax, pitBase + floor(levels / LevelsPerFan) + Σ pitBonus of Content.FanMilestones rows with fans <= profile.fans)`. `ProgressionService.publish` calls `StageService.setFans` (it already writes the plate there).
5. **DevHooks `Showtime(name, momentId, version?)`** (Studio only): validates `momentId` against `Content.Moments` and `version` in {"long", "short", "rm", "card", nil}; sets player attribute `DevShowtime = "<id>|<version or auto>|<n>"` (n increments); for cutscenes also `SetService.requestShowtimeGap()`. Returns "ok <id>" | "no moment" | "bad arguments". The client reads `DevShowtime` only when `RunService:IsStudio()`.

### FD3. The moments, beat by beat
Times are seconds from the moment's anchor; "B" = beats at the track's BPM. Audio keys are `Balance.Audio.Sfx` (new ones in Config, all 0 = silent until verified).

#### FD3.1 Venue Unlock, "Welcome to the Club" (cutscene, priority 100)
Anchor T0 = the server swap (gap start). Starts at T-1 B (closing beat), gap `Set.ShowtimeGapSeconds` 10.

| t | Camera | Stage (ShowFx / StageFx) | Crowd | DJ | UI | Audio |
|---|---|---|---|---|---|---|
| -1 B | booth | `ShowFx.shutter(own, "down", Showtime.ShutterSeconds)`: `VenueShutter` rolls down over the garage facade (z -39.6) | — | — | `Hud` cinematic fade-out; Letterbox in | ShutterRoll |
| 0.0 | `playShot("VenueCrane", Showtime.RiseSeconds)` | new Backdrop arrives: `ShowFx.hideBackdrop(own)` the same frame (LocalTransparencyModifier 1); `StageFx.holdVenueLights(own, true)` | — | DJ_Groove continues | — | VenueDoors |
| 1.2 | crane hold | shutter rolls up (0.5 s) | — | — | — | — |
| 1.6-3.6 | crane | `ShowFx.buildStep` every `Showtime.BuildStepSeconds`: Shell, props, Neon parts pop in (MeshPart Size 0.85→1 over Motion.Pop + fade-in) | — | — | — | BuildPop each |
| 3.6-4.8 | `playShot("VenueHero", 1.0)` | `StageFx.snapVenueLight(own)` one per `Showtime.LightStepSeconds` (>= 1/Fx.MaxFlashHz, governor key booth<i>) | the new pit fans run in from the back (`CrowdFx.runIn(own, "back")`, near rigs Crowd_Run), CrowdField rows rise from y-5 | — | — | LightSnap each, CrowdRoar |
| 4.8 | hero | — | mood Celebrate (Crowd_HandWave) | `djPlay("DJ_VictoryPose", next beat)` | `ShowCard`: Title `venue.showTitle` ("THE CLUB · 60 FANS") | ShowTitle |
| 6.4 | `releaseShot()` (EaseCam) | `ShowFx.finishBuild`, lights released | mood off | — | card leaves; HUD fades in | — |
| countStart | booth | — | — | — | count-in (FD3.8) | — |

- Length long 7.0 s, short 3.0 s (no camera: shutter 0.4, build 0.15/part, lights 0.34/step, card 1.2 s), card = ticker "THE CLUB OPENS!".
- RM: shutter fades; `fadeShot("VenueHero")` at 0.3, parts and crowd fade in, lights still one by one, `fadeShot(nil)` at 6.0.
- Skip: shutter gone, all parts shown, lights on, crowd at rest, card hidden, camera home in 0.3 s.
- On booking (mid-song): ticker "THE CLUB OPENS AFTER THIS SONG 🎟" (`Copy.ShowVenueSoon`); the gear panel and holograms update at once as today.
- Others (light, full-fx booths): shutter + build + light steps on that booth, no camera, no card.
- The roll call (StageFx `onSwap`) now lands on beats 0.. of the next song: "your rig powers up in the new room" (no change needed). StageFx's VenueDoors/CrowdChant on swap and CameraRig's Moving Day pull-back run only when Showtime is not ready (fallback).

#### FD3.2 DJ VOLT Entrance (cutscene, shared, priority 85)
Gap `Set.BossGapSeconds` 6 (was 5). RivalPanel and ShowLayer are docked over your booth on every client (FD6).

| t | Camera | Wall (your copy) | VOLT | UI | Audio |
|---|---|---|---|---|---|
| 0.0 | `playShot("VoltWall", 1.0)` | `ShowFx.wall("Glitch")`: black layer with 6 bars stepping <= 2 per second, fading to black over `Showtime.VoltGlitchSeconds` (governor booth0) | StageFx slides the panel in underneath (hidden) | HUD fades, Letterbox | BossRewind (existing), WallGlitch |
| 0.9 | wall | `wall("Eyes")`: two cyan visor bars fade in over the black [look: ShowLayer.Eyes] | — | — | VoltEyes |
| 1.6 | wall | black fades out over `Showtime.VoltRevealSeconds`; `StageFx.rivalSettle()` | `StageFx.rivalPlay("intro")` = Rival_Challenge, he points straight at you (hit 2.0) | — | VoltChallenge |
| 2.3 | wall | — | — | `VsCard` pops: your headshot + "YOU", "VS", VOLT's pixel face + "DJ VOLT" | VsSting |
| 3.0 | `releaseShot()` | — | — | VsCard leaves at 3.4; HUD back with TugBar/SongBar | — |
| count | booth | `wall("Count", 3/2/1)` | Rival_Groove from beat 0 (existing loop) | ring count | CountTick, BossToms on -2, -1 (existing) |

- Long 3.6 s; short 2.4 s: no camera, existing 2.5 s slide-in, VOLT points at 1.0, VsCard 1.0-2.4.
- RM: no glitch bars (plain fade), `fadeShot("VoltWall")` / `fadeShot(nil)`, VsCard without scale, existing RM panel fade.
- Fallback: a missing rig or clip id shows the PixelGrid (existing D5 rule); a missing Rival_Challenge id plays Rival_Wave.

#### FD3.3 Boss Victory and Loss (cutscene, shared result, priorities 90 / 80)
Gap `Set.AfterBossGapSeconds` 8. StageFx holds the RivalPanel through the gap (`StageFx.rivalHold(countStart)`); today it hides the moment `BossActive` turns false, so VOLT's reaction was never seen.

Victory, long (first win):

| t | Camera | Stage | VOLT (wall) | DJ | Crowd | UI | Audio |
|---|---|---|---|---|---|---|---|
| 0.0 | booth, HUD hidden | — | `rivalPlay("win")` = Rival_Spin: a comic short-circuit dizzy spin; `wall("Sparks")` small cyan/gold GUI sparks around the panel (no smoke, no fall) | — | mood Celebrate | Letterbox | VoltShortCircuit |
| 0.3 | — | `StageFx.fireAll(own, 1)`: every owned piece's test effect at once (one governed flash, bursts <= 40 each), LED burst, laser fan | — | — | — | — | CrowdRoar, CrowdChant (Notify) |
| 0.6 | — | — | — | `djPlay("DJ_Spin")` | — | — | — |
| 1.4 | `playShot("VictoryPush", 1.0)` | — | after the spin: `rivalPlay("bow")` = Rival_Bow (good sport) | — | — | — | — |
| 1.8 | push | `ShowFx.trophy(own)`: `TrophyRise` rises from y 3 onto the plate top (y 6.3) over 1.0 s, one sparkle burst | — | `djPlay("DJ_VictoryPose")` at 2.1 | — | — | TrophyRise |
| 2.4 | push | — | — | — | — | `ShowCard`: "YOU BEAT DJ VOLT!" / "+n 👏 +n 👥 🏆" | ShowTitle |
| 4.4 | `releaseShot()` | trophy holds, fades at count-in | — | — | — | card leaves 4.4, HUD back 5.0 | — |

- Long 5.0 s; short 3.0 s (no camera: spin, fireAll, VictoryPose, trophy, card "+n 👏 +n 👥 🏆").
- Loss (short only, 3.0 s, no camera): `rivalPlay("lose")` = Rival_Dance (a cheeky, celebratory dance, never pointing at or mocking the player); `djPlay("DJ_Bow")`; crowd Groove; `ShowCard` small: "So close!" / "Rematch in 3 songs" (`{count}` = `Set.BossEveryTracks`); CrowdAww then Applause (Notify, existing).
- Players with 0 boss hits get no message: no result moment, panel released at the gap start.
- Others (light): on `BossWins` +1, fireAll + trophy on that booth (full-fx booths), no camera.
- RM: `fadeShot`; DJ_Spin plays its RM row DJ_VictoryPose; sparks off; trophy fades in.

#### FD3.4 Gear Unboxing (flourish, priority 60)
Trigger `GearLanded` (a = gear index), mid-song, no camera, ~2.4 s.
- 0.0: ticker card "NEW GEAR · Laser Rig" with the piece in `Ticker.Icon` (ViewportFrame, the Hud icon camera rule `Ui.IconFov/IconFill/IconPitchDegrees`), slow turn; NewGear sound.
- 0.0: on Mid/High, if the booth owns landed `jumbotrons` (else `ledpanels`): `ShowFx.screenShow(own, gearId, Showtime.UnboxScreenSeconds)` shows the same close-up on that piece's ScreenL and ScreenR (`Show.ShowView`, caption "NEW") over the equaliser.
- 0.1: `StageFx.sweepSpot(own, leftEdge, rightEdge, Showtime.UnboxSweepSeconds)`: HushSpot re-aimed client-locally, Brightness `Showtime.UnboxSpotBrightness`, one governed on and one off; refused during a hush, cancelled when a hush starts (the hush wins). SpotSweep sound.
- DJ points at it: StageFx's existing DJ_Point cue in `finishLanding` (no change).
- Notify suppresses the GearLanded toast while Showtime is ready.
- RM: no icon turn, no sweep motion (the spot only fades on and off at the piece centre).

#### FD3.5 Tier-Ups at levels 5, 10, 15, 20, 25 (flourish, priority 50)
- Every booth (StageFx, light version included): when a gear model's `Level` change raises `RhythmMath.levelTier` (5, 10, 15, 20) or reaches `Content.Venues[#Venues].levelCap` (25, MAX): `TierRing` (BillboardGui ring at the piece's bounding-box centre) grows `Showtime.TierRingGrow`x and fades over `Showtime.TierRingSeconds` (governed); the piece's test burst at factor 1. Not at clone or join.
- Lasting gain: `TierGlint` emitter at the piece centre, `Rate = Showtime.TierGlintRate x (tier - 1) x qualityScale`, full-fx booths only (beams already scale by tier for Light Bar and Laser Rig).
- Your booth (Showtime): TierUp sound; DJ_Point; long (first tier-up ever): ticker "TIER UP · Light Bar LV 5" (MAX: "Light Bar · MAX").
- RM: ring fades without growing.

#### FD3.6 In The Zone (state flourish, priority 40)
Enters when your `Combo >= Content.ComboTiers[#ComboTiers].minCombo` (48), leaves when it drops below.
- Showtime: `ClientState.setZone(true)`; long (first ever): ticker "IN THE ZONE"; ZoneOn sound.
- Hud: `BeatRing.ZoneTrail` on: `Showtime.ZoneTrailRings` gold rings trail the approach ring [look: BeatRing.ZoneTrail]; static gold ring under RM.
- Crowd: HEY chant every `Showtime.ZoneHeyEvery` beats: CrowdHey (Hud's every-4th-Perfect HEY is muted while in the zone), near fans cue Crowd_FistPump on those beats, impostors `_Up` on those beats (governor).
- DJ: `StageFx.djLoop("DJ_HeadBang")` (RM row DJ_GrooveRm); back to DJ_Groove on leaving.
- Camera: CameraRig Booth mode FOV creeps in by `Showtime.ZoneCreepFov` over `Showtime.ZoneCreepBeats`, out over 2 beats on leaving; off under RM or cameraKick off. At -2° the DJ torso stays inside RB11's box (bottom 0.619).
- Drops win: the drop crowd mood and DJ one-shots play over the zone; the hush pauses HEY.

#### FD3.7 Fan Milestones 100 / 1,000 / 10,000 (flourish, priority 55)
Trigger: your `Fans` crossing a `Content.FanMilestones` row live in this session (the first read after `DataState` Ready is the baseline: nothing fires at join). About 8 beats, no camera.
- 0 B: server `FansVisible` +pitBonus (2): the new fans run in from the nearest pit side (`CrowdFx.runIn(own, "sides")`: near rigs Crowd_Run moved by BulkMoveTo from x = cx ± `Showtime.RunInStuds` over `Showtime.RunInBeats`; mid and impostor hop in). At `Stage.FansMax` the two outermost visible fans run in instead.
- 2 B: the pit wave: mood Wave travels across the pit's columns over `Showtime.WaveBeatsAcross` beats (near fans Crowd_HandWave as it passes, mid and impostor hop + `_Up`).
- 2-10 B: the back row (z -6, nearest the camera) sways phone lights: mood Phones (near rigs Crowd_Sway; `PhoneLight` Neon parts, <= `Showtime.PhoneLightsMax`, held above raised hands on Mid/High; impostor `_Up` on Low) for `Showtime.PhoneSwayBeats` x 2.
- DJ: DJ_CrowdPump. Ticker "1,000 FANS!". FansArrive + CrowdRoar.
- RM: fans fade in, the wave is `_Up` only, phone lights static.
- Others: the run-in plays on any animated booth whose `FansVisible` rises (CrowdFx, general rule).

#### FD3.8 Between Songs count-in (every gap, shared, priority 10)
- Gap start: wall `ShowLayer.Title` "NEXT · Groove Line", `Sub` "120 BPM"; ticker the same line (skipped when the ticker is busy) [look: ShowLayer]; DJ: `djPlay("DJ_Wave")` (hands back on the decks before beat -1); crowd mood Clap (near rigs Crowd_Run in place: legs sit below the booth view's bottom edge, the hands clap; impostors `_Up` on count beats).
- Heard beats -3, -2, -1: `wall("Count", n)` and `Hud BeatRing.CountLabel` show 3, 2, 1; Hud shows ghost approach rings for k in [-CountInBeats, -1] (hollow style [look: BeatRing ghost]); MusicSync plays CountTick and, when `clicking()`, the BeatClick on those beats.
- Beat 0: everything clears; Clap mood ends; play resumes. A cutscene never runs into the count-in.
- RM: digits fade (no pop). Boss gaps keep the toms on -2, -1.

### FD4. #12 DJ moves (R15 clips authored in code, published by the Game Master)
Authored with the Phase 3 solver (`world/p3-dj-clips-2-solve-write.luau`, new rows in its CLIPS table) on `ServerStorage.AuthoringRigs.DJ_R15Rig`, written into the Clip Editor's own `RBX_ANIMSAVES` entry (report 10 finding 38), checked with chunks 3 and 4. Rules kept: root at DeckSpot + `Stage.RootHeightOffset` 3, the shared stance, hands IK on the jog and mixer, feet planted (except DJ_Spin), torso and head clear the deck box, root pose Weight 0, Cubic InOut, kid-safe (no rude or aggressive gesture).

| key | pose intent | L s | b | hit s | looped | priority | RM row (damped) | plays when |
|---|---|---|---|---|---|---|---|---|
| DJ_GrooveRm | DJ_Groove's stance with half the dip, sway and nod; hands stay on the decks | 1.0 | 2 | 0 | yes | Action | self (false) | the groove under Reduced Motion (owed since report 10) |
| DJ_HeadBang | hands on the decks; head pitches -24° and chest -8° on each beat, back up between | 1.0 | 2 | 0 | yes | Action | DJ_GrooveRm (false) | loop while In The Zone |
| DJ_Scratch | left on the fader; right hand scratches the jog in quarter-beat strokes with a 6° lean | 1.0 | 2 | 0 | no | Action2 | self (false) | combo steps to x2 and x3, on the next beat |
| DJ_CrowdPump | left on the mixer; right fist pumps toward the crowd (+Z) on each of 4 beats | 2.0 | 4 | 0.25 | no | Action2 | self (false) | Fan Milestones |
| DJ_Wave | right hand up, waves side to side twice, back on the jog by 1.75 s | 2.0 | 4 | 0.5 | no | Action2 | self (false) | Between Songs (gap start) |
| DJ_Spin | hips back to the root, arms up and in; a 360° turn on the spot over 2 beats, feet pivoting; ends facing the crowd | 2.0 | 4 | 1.5 | no | Action2 | DJ_VictoryPose (false) | Boss Victory |
| DJ_VictoryPose | both fists up in a V, chest out, chin up; holds to the end | 2.0 | 4 | 0.5 | no | Action2 | self (false) | Venue Unlock end, Boss Victory end |
| DJ_Bow | hands off the decks, right hand to the chest, a 30° bow, back up | 2.0 | 4 | 1.0 | no | Action2 | self (false) | Boss Loss |

Speeds through `AnimSync.speedFor` stay inside [Anim.MinSpeed, Anim.MaxSpeed]: L/b = 0.5 s for every row (0.833 at 100 BPM, 1.0 at 120, 0.625 at 150 half time). DJ_Hush (Action3) still outranks all of them.

### FD5. #13 and #14 Meshy library clips (6 x 3 = 18 credits)
Before each call (free): the Game Master views the library preview GIF and accepts it only if it is kid-safe (no fall, hit, rude gesture or mocking point-and-laugh), reads from behind (crowd) or waist-up (VOLT), and keeps the feet near place (Crowd_Run excepted; root motion is dropped anyway, finding 32). A rejected pick uses its fallback (3 credits). Ceiling 24 credits (two fallbacks); 145 → 127 planned, >= 121 worst. Then the Phase 3 pipeline: `meshy_animate` on the rig's own task (FanRig_A rig 01a164a8-398f-7168-92ec-c305d73b6228; Volt rig 01a166c1-68bc-7624-b848-65269047de25), download the same session, import, `world/p3-socket-12-fix-clip.luau` (`<Name>_Fixed`), publish in the Clip Editor as Aiden's account (computer use, already approved), fetch-back equality, limb-side play check (`world/p3-play-check-published.luau`), typed PreloadAsync, `content/assets.json` verified, AnimProbe for b and hit.

| key | rig | action (fallback) | b guess | hit | looped | priority | RM row (damped) | plays |
|---|---|---|---|---|---|---|---|---|
| Crowd_Run | FanRig | 35 Clapping Run (303 Cheer with Both Hands) | 2 | 0 | yes | Action | Crowd_Cheer (true) | run-ins (moved in code), the count-in clap in place |
| Crowd_HandWave | FanRig | 405 Joyful Dance with Hand Sway (306 Cheer with One Hand Up) | 4 | 0 | yes | Action | Crowd_Cheer (true) | the pit wave as it passes, Celebrate mood |
| Crowd_Sway | FanRig | 415 Happy Sway Standing (49 Motivational Cheer) | 4 | 0 | yes | Movement | Crowd_Groove (true) | phone-light sway |
| Rival_Challenge | Volt | 72 Dont You Dare (keep Rival_Wave) | 1 | 0 | no | Action | self (false) | VOLT Entrance (`clips.intro`) |
| Rival_Spin | Volt | 384 Quick Step and Spin Dodge (397 360 Power Spin Jump) | 1 | 0 | no | Action | self (false) | Boss Victory (`clips.win`), then `clips.bow` |
| Rival_Dance | Volt | 74 Gangnam Groove (22 Funny Dancing 1) | 8 | 0 | yes | Action | Rival_Groove (true) | Boss Loss (`clips.lose`) |

`Crowd.HipBobStuds` gains the three crowd keys (half the measured hip range, as run 4 did). The Fighting "Dying" and "GettingHit" groups stay excluded.

### FD6. UI and world hooks (names fixed here; looks in experience-spec-showtime.md)
**`StarterGui.ShowGui`** (ScreenGui, DisplayOrder 2, ScreenInsets DeviceSafeInsets, ResetOnSpawn false; every GuiObject Active false so taps reach TapZone; Scale sizes with UISizeConstraint caps; TextScaled false with fixed TextSize >= 14 at 844x390; no TextBox):
- `Letterbox` (Frame, hidden): `TopBar`, `BottomBar` (each Size (1, 0.08)); `BottomBar.SkipHint` (TextLabel "TAP TO SKIP") [look: Letterbox].
- `ShowCard` (Frame, hidden; AnchorPoint (0.5, 0.5), Position (0.5, 0.40), Size (0.62, 0.26), max 720x200, UIScale `PopScale`): `Title`, `Subtitle`, `Detail` (TextLabels) [look: ShowCard].
- `VsCard` (Frame, hidden; (0.5, 0.42), Size (0.7, 0.3), `PopScale`): `YouFace` (ImageLabel, `Players:GetUserThumbnailAsync` headshot, pcall, cached), `YouLabel`, `VsLabel`, `RivalFace` (Frame; Showtime builds the 12x12 pixel portrait once from `Content.Rivals`), `RivalLabel` [look: VsCard].
- `Ticker` (Frame, hidden; AnchorPoint (0.5, 1), Position (0.5, 0.96), Size (0.5, 0.1), max 560x56, `PopScale`): `Icon` (ViewportFrame), `Glyph`, `TickerLabel` [look: Ticker]. Clear of the BoostBar (x <= 0.19) and the bottom-right 180x180 zone.
- Attributes (test hooks, `ClientState.hookAttribute`): `ShowtimeLast` (string "<id>:<version>[:skipped]"), `ShowtimePlayed` (count), `ShowtimeState` ("Idle" or the id), `CountInShown`, `TickerShown`, `ZoneOn` (bool), `DjLoop` (key playing), `TrophiesRisen`, `CameraShots`, `CameraFades`.

**`DropGui.Hud.BeatRing`** (Hud-owned): `CountLabel` (TextLabel, hidden), `ZoneTrail` (Frame, hidden) with `Trail1..Trail3` (each UIStroke `Stroke` + UIScale `Scale`) [look: BeatRing].

**`Workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer`** (ShowFx-owned; Frame, Visible false, AnchorPoint (0.5, 0), Position X docked per client at `clamp((cx + 96) / 192, 0.09, 0.91)`, Size (0.18, 1), ZIndex 6): `Glitch` (Frame NightInk with `Bar1..Bar6`), `Eyes` (`EyeL`, `EyeR`), `Sparks` (Frame with `Spark1..Spark8`), `Count`, `Title`, `Sub` (TextLabels) [look: ShowLayer]. StageFx docks `RivalPanel` at the same X per client (its slide keeps that X).

**Screen close-ups** in `Templates.Gear.ledpanels` and `.jumbotrons` ScreenL/ScreenR and their 4 GearPreview copies (8 SurfaceGuis, template ≡ preview): `Show` (Frame, Visible false, Size (1, 1), ZIndex 10) with `ShowBack`, `ShowView` (ViewportFrame), `ShowCaption` (TextLabel). HoloShop already disables SurfaceGuis in its clones.

**`ReplicatedStorage.Assets.Fx`** new templates (built-in textures only; bursts <= 40): `TierRing` (BillboardGui, LightInfluence 0, with `Ring` Frame: UICorner 0.5 + UIStroke), `TierGlint` (Attachment + ParticleEmitter, sparkles texture, Rate 0), `TrophyRise` (Model of <= 3 Parts: Cup, Handles, Base; gold SmoothPlastic, no collide/query/touch, <= 1.5 studs tall; Attachment `Burst` with emitter), `VenueShutter` (Model, 1 Part 22x18x0.2 with a ribbed Texture), `PhoneLight` (Part Neon 0.25x0.45x0.05, ChromeWhite/LaserCyan) [look: each].

### FD7. Data structures
- `Content.Moments` `{id, kind ("cutscene" | "flourish" | "count"), priority, longSeconds, shortSeconds, camera, skippable}`: VenueUnlock (cutscene, 100, 7.0, 3.0, true, true), BossVictory (cutscene, 90, 5.0, 3.0, true, true), VoltEntrance (cutscene, 85, 3.6, 2.4, true, true), BossLoss (cutscene, 80, 0, 3.0, false, true), GearUnbox (flourish, 60, 2.4, 2.4, false, false), FanMilestone (flourish, 55, 4.0, 4.0, false, false), TierUp (flourish, 50, 1.6, 1.0, false, false), InTheZone (flourish, 40, 1.5, 0, false, false), BetweenSongs (count, 10, 0, 0, false, false).
- `Content.Shots` `{id, eye, look (x offsets from the booth cx; world y and z), fov}`: VenueCrane (0, 40, 4) → (0, 8, -34), 55; VenueHero (0, 13, 18) → (0, 10, -40), 52; VoltWall (0, 19, -4) → (0, 26, -47.5), 42; VictoryPush (0, 9.5, -6) → (0, 8.2, -28), 46. With no booth every shot is skipped.
- `Content.FanMilestones` `{fans, pitBonus, title}`: {100, 2, "100 FANS!"}, {1000, 2, "1,000 FANS!"}, {10000, 2, "10,000 FANS!"}. More rows are content, not code.
- `Content.CrowdMoods` `{id, nearKey, upOn ("beat" | "hey" | "wave" | "none"), hop}`: Clap (Crowd_Run, beat, false), Wave (Crowd_HandWave, wave, true), Phones (Crowd_Sway, none, false), Hey (Crowd_FistPump, hey, false), Celebrate (Crowd_HandWave, beat, true). Drop moods (armed, hush, dropping) always win.
- `Content.Venues` adds `showTitle`: garage "THE GARAGE", club "THE CLUB · 60 FANS", festival "THE FESTIVAL · 2,000 FANS", stadium "THE STADIUM · 40,000 FANS", space "THE SPACE STAGE · EVERYONE".
- `Content.Rivals` type `RivalClips` adds `bow`; row 1 clips become {intro Rival_Challenge, loop Rival_Groove, win Rival_Spin, lose Rival_Dance, bow Rival_Bow}, **switched in the same edit that records their verified ids** (until then: intro Rival_Wave, win Rival_Bow, lose Rival_Wave, bow Rival_Bow).
- `Content.Anims`: the 14 rows of FD4 and FD5 (DJ_GrooveRm exists).
- `Content.Copy` adds: ShowVenueSoon "{venue} OPENS AFTER THIS SONG 🎟", ShowBossWinTitle "YOU BEAT {rival}!", ShowBossLossTitle "So close!", ShowBossLossSub "Rematch in {count} songs", ShowYou "YOU", ShowVs "VS", ShowNewGear "NEW GEAR · {gear}", ShowTierUp "TIER UP · {gear} LV {level}", ShowTierMax "{gear} · MAX", ShowZone "IN THE ZONE", ShowNext "NEXT · {track}", ShowBpm "{bpm} BPM", ShowSkip "TAP TO SKIP" (Emoji 12 or older; ui-designer captures new glyphs).
- `ClientState` adds: `CameraModes.Showtime`; `showtime()` / `setShowtime(state?)` (Showtime only; state `{id, version, cinematic}`), signal `ShowtimeChanged`; `zone()` / `setZone(on)`, signal `Zone`; `showtimeReady()` / `setShowtimeReady()`.

### FD8. Budgets (rev 3 B)
| Budget | Added | Worst |
|---|---|---|
| Client-local parts | trophies 8 x 3, shutters <= 8, phone lights 12 | 648 + 44 = 692 / 900 |
| Triangles, booth view | ticker icon + 2 screen views, <= 3,000 each, 2.4 s, Mid/High only | 243,400 + 9,000 for 2.4 s (1% over for 2.4 s on High Showcase only; 0 on Low) |
| Lights | 0 (HushSpot reused) | unchanged |
| Animated rigs | 0 (runners are existing slots) | unchanged |
| Particles, steady | TierGlint, own booth on Low: <= 44 live | <= ~294 on Low |
| Bursts | trophy, tier ring, fireAll (each <= 40, same caps) | unchanged per burst |
| Gap time | +1 s per boss set, +5 s after a boss, +7 s on a venue swap | about 2.5% less tap time per boss cycle |

## Decisions on the buglist items
- **#2 (MEDIUM) RB11 criterion 1 vs the DJ's own console.** Amend RB11 criterion 1: "The DJ's torso (default R15 at DeckSpot, the LowerTorso + UpperTorso box) projects inside x 0.45..0.55, y 0.45..0.62, and no gear piece, venue part or crowd card crosses that box. The DJ's own DJDeck (DeckBody, JogL, JogR, DeckLights) is exempt: it stands in front of the DJ by design." CameraPoint y 10.5 and `Camera.Fov` 50 are confirmed. Showtime shots and the zone creep are temporary framings outside this criterion. Close #2.
- **#4 (LOW) "ub" at the Club.** By projection from (cx, 10.5, 10) the haze units fall outside the plate; the occluders are the Confetti Cannon blowers (CannonL / CannonR at x ±3.5 cover the plate's outer ≈ 0.8 stud each side, hiding the VenueLabel on the left and the TrophyLabel on the right, which the victory trophy now points at). Fix: world-builder insets `PlateGui` (8 booths, build chunk `p0-w2-1`): NameLabel within Scale x 0.10..0.90, the three bottom labels within x 0.13..0.87 (>= 1 stud clear of each edge), TextSize unchanged.
- **#5 (LOW) ring over the name.** The static ring overlaps the plate by design (the ring centres on the DJ; the plate is under the deck). Fix: approach rings fade in over their first `Ui.ApproachFadeInFraction` (0.3) of the close, so the widest rings are faint where they cross the plate (Hud `stepApproach`; ghost count rings follow it). Accept the rest.
- **#10 (LOW) shared hero positions.** One element per position at a time: HeadlineBanner keeps (0.5, 0.33); ShoutBanner moves to the bottom ticker (Notify hands shouts to `ShowGui.Ticker` while Showtime is ready); ShowCard (0.5, 0.40) and VsCard (0.5, 0.42) appear only while the HUD is hidden in a cutscene; MovingDayCard and BossResultCard become fallbacks shown only when Showtime is not running; FanMailCard keeps (0.5, 0.45), and Showtime starts no ShowCard while it is visible. Ticker cards queue (FD1).
- **#15 (LOW) 0.593x at 150 BPM.** Accept half time; set `Anim.MinSpeed` = 0.59 so the floor matches what plays. No code change.
- **#16 (LOW) confirmations.**
  - (a) R3 C4 card: Card Part 2.6 x 5.2 x 0.1 (as built).
  - (b) WideShot sky: world-builder retunes `Arena.WideShot` by projection so the LED wall sits at frame y 0.25..0.45 and the deck front near 0.62 at 16:9 and 844x390, WideFov unchanged unless needed; report the CFrame. Optional, after the Showtime build.
  - (c) The near-black floor outside the SkyRig pools: accepted (LightFloor passes; avatars, fans and neon contrast).
  - (d) HeadlineGui layout: confirmed as built, plus FD6's per-client RivalPanel/ShowLayer docking.
  - (e) VIP Booth "gold NamePlate trim": dropped from the spec (VIP Booth = the Gold glow, already applied to DeckLights and GlowStrip; pass still under gate #5).
  - (f) Spec-silent choices of luau-scripter runs 1-5: all confirmed (rmDamped joins R3 E3's row shape; derived copy; the closing beats before the Gap, now relied on by Showtime; server choices 4a-4i; client choices 3a-3g, 4a-4d, 5a-5j), except server choice 4j, which this feature amends (the backdrop swaps at the end of the song). Walkthrough step 8 wording becomes "call FillCrowd when TrackLengthBeats − beat > 24, else wait up to 25 s".

## Script Modifications
| Script | CURRENTLY | CHANGE | READS | EDGE CASES |
|---|---|---|---|---|
| Client.Showtime (new, ~900 lines) | — | FD1, FD3 director; builds ShowGui refs; subscribes to Message, Prediction, Track, SetState, Swap, BoothAttribute, sections Economy/Rhythm/Gear/Stats; test hooks; Studio `DevShowtime` | Content.Moments/Shots/FanMilestones/Copy, Balance.Showtime, ClientState clock | late join mid-gap; window shrinks at the gap start; two cutscenes in one gap; panel open; Lineup held; no booth; RM toggled mid-moment (finish with the current version) |
| Client.ShowFx (new, ~700 lines) | — | FD6 wall layer, screen close-ups, shutter, build, trophy, phone lights; governor via `StageFx.flashAllowed` / `flashSoon` | Assets.Fx, Balance.Showtime | backdrop replaced mid-build (finish at once); owner leaves (destroy client parts); missing template skips silently |
| ClientState | hub | FD7 state and signals; `CameraModes.Showtime` | — | setters are single-writer (Showtime, CameraRig) |
| CameraRig | modes Booth, Intro, Wide, Lineup, MovingDay, NoBooth | `playShot`, `fadeShot`, `releaseShot`; mode Showtime; zone creep; own Moving Day pull-back only when Showtime is not ready; Wide refused in Showtime | Content.Shots, Balance.Showtime | shot during a fade; release with nothing held; booth lost mid-shot (go home) |
| StageFx | as built | public `flashSoon(key, fn)`, `sweepSpot`, `cancelSweep`, `fireAll`, `holdVenueLights`, `snapVenueLight`, `djPlay(key, beat?)`, `djLoop(key?)`, `rivalPlay(which)`, `rivalSettle()`, `rivalHold(serverTime)`; RivalPanel docked per client; tier ring + TierGlint in `setTier` on raises; VenueDoors/CrowdChant on swap only when Showtime is not ready | Balance.Showtime, Assets.Fx | a hush during a sweep (hush wins); rival hidden while held only after the hold; an unpublished key falls back (Rival_Challenge → Rival_Wave, DJ_HeadBang → DJ_Groove) |
| CrowdFx | tiers and moods | `showMood(booth, moodId, untilBeat)`, `runIn(booth, "sides" or "back")`, newly visible slots run in on animated booths, pit wave, phone lights handled by ShowFx positions from CrowdFx slot data (`CrowdFx.backRowHands(booth)` returns pooled positions) | Content.CrowdMoods, Balance.Showtime, Crowd.HipBobStuds | runner reassigned at a bar line (keep its path); RM fades |
| Hud | HUD | cinematic fade on `ShowtimeChanged` (hides top row, columns, boost bar, ring, hints; back on release); CountLabel and ghost rings; ZoneTrail; approach fade-in (#5); CrowdHey muted in the zone | ClientState.showtime(), zone() | the boss HUD swap returns with the cinematic end |
| Notify | routes messages | while `showtimeReady()`: no BossResultCard (sounds kept), no GearLanded toast, shouts to Showtime's ticker; else as today | ClientState | Showtime skipped by DropClient → old behaviour |
| MusicSync | clicks for k >= 0 | CountTick on heard beats -CountInBeats..-1; BeatClick there when `clicking()` | Balance.Showtime | a boss gap still plays the toms |
| DropClient | 13 modules | BOOT_ORDER: ClientState, Sfx, MusicSync, AnimSync, CameraRig, CrowdFx, StageFx, ShowFx, HoloShop, Hud, Panels, ButtonFeel, Showtime, Notify, BeatInput | — | either new module skipped: the game plays as today |
| SetService | gap 3 / 5 s | FD2 #2 gap rule; `endTrack` → `StageService.flushSwaps()`; `requestShowtimeGap()` (Studio) | Balance.Set | DevHooks Track also flushes |
| StageService | swaps at swapAt | FD2 #1 pending swaps + `flushSwaps(): number`; `BossWins` in writePlate; pitBonus in `fansFor` | Content.FanMilestones | leave clears the pending swap; Showcase ignores pending swaps |
| ProgressionService | swap at the next downbeat | `applyVenue(player, venue, lastClosingBeat)` while Playing or in a Gap; publish → `setFans`; dev Venue at once | SetService.current() | booking in the closing beats: still this track's end |
| Main | DevHooks, asserts | op `Showtime`; asserts: Moments/Shots/FanMilestones/CrowdMoods rows valid, every Moments-referenced Anims key exists, the 5 new Fx templates, ShowLayer and Show children (Assets.Sockets) | Content, Assets | missing new templates: warn, not error (Showtime degrades) |
| Balance / Content / Assets | — | Config rows below | — | ids stay "" until verified |

## Data Flow and Config (new rows only)
**Data Flow.** No new remote; payloads unchanged. Changed effect: **Venue_Book** — "venue + 1 in one update (unchanged); `SwapBeat` = the current (or coming) track's last closing beat; StageService applies the backdrop, pit and plate at that track's end (`flushSwaps`); the next gap lasts `Set.ShowtimeGapSeconds`". New server-written attributes: `Booth<i>.BossWins` (StageService; number); player `DevShowtime` (Main DevHooks, Studio only; string). Changed formula: `FansVisible` (pitBonus). Client-local only: every Showtime visual.

| Key | Type | Default | Read by | Why |
|---|---|---|---|---|
| Set.BossGapSeconds | number | 6 (was 5) | SetService | VOLT Entrance long + count-in |
| Set.AfterBossGapSeconds / ShowtimeGapSeconds | number | 8 / 10 | SetService | Boss result; Venue Unlock |
| Showtime.CountInBeats / HudReturnSeconds / SkipReturnSeconds / MinTimeScale | number | 3 / 0.4 / 0.3 / 0.75 | Showtime, Hud, MusicSync | windows, skip |
| Showtime.TickerSeconds / TickerMaxWaitSeconds | number | 2 / 4 | Showtime | ticker queue |
| Showtime.ShutterLeadBeats / ShutterSeconds / RiseSeconds / BuildStepSeconds / LightStepSeconds | number | 1 / 0.8 / 1.2 / 0.4 / 0.4 | Showtime, ShowFx | Venue Unlock (LightStep >= 1 / Fx.MaxFlashHz) |
| Showtime.VoltGlitchSeconds / VoltRevealSeconds / VsCardSeconds | number | 0.9 / 0.3 / 1.1 | Showtime, ShowFx | VOLT Entrance |
| Showtime.TrophyRiseSeconds / VictoryPushSeconds / TitleSeconds | number | 1.0 / 1.0 / 1.6 | Showtime, ShowFx | Boss Victory, titles |
| Showtime.UnboxScreenSeconds / UnboxSweepSeconds / UnboxSpotBrightness | number | 2.4 / 1.0 / 3 | Showtime, StageFx | Gear Unbox |
| Showtime.TierRingSeconds / TierRingGrow / TierGlintRate | number | 0.6 / 1.6 / 0.5 | StageFx | Tier-Ups |
| Showtime.ZoneCreepFov / ZoneCreepBeats / ZoneHeyEvery / ZoneTrailRings | number | 2 / 8 / 2 / 3 | CameraRig, CrowdFx, Hud | In The Zone |
| Showtime.RunInStuds / RunInBeats / WaveBeatsAcross / PhoneSwayBeats / PhoneLightsMax | number | 13 / 2 / 2 / 4 / 12 | CrowdFx, ShowFx | Fan Milestones |
| Anim.MinSpeed | number | 0.59 (was 0.6) | AnimSync | #15 |
| Ui.ApproachFadeInFraction | number | 0.3 | Hud | #5 |
| Crowd.HipBobStuds.Crowd_Run / Crowd_HandWave / Crowd_Sway | number | AnimProbe half-range | CrowdFx | pelvis dip |
| Audio.Sfx: CountTick, ShutterRoll, BuildPop, LightSnap, ShowTitle, WallGlitch, VoltEyes, VoltChallenge, VsSting, VoltShortCircuit, TrophyRise, NewGear, SpotSweep, TierUp, ZoneOn, FansArrive | number | 0 each | Showtime, ShowFx, MusicSync | silent until a verified licensed id |
| Assets.Animations: DJ_HeadBang, DJ_Scratch, DJ_CrowdPump, DJ_Wave, DJ_Spin, DJ_VictoryPose, DJ_Bow, Crowd_Run, Crowd_HandWave, Crowd_Sway, Rival_Challenge, Rival_Spin, Rival_Dance | string | "" | AnimSync | full literals once verified (C3) |
| Assets.Fx (+5) | {string} | TierRing, TierGlint, TrophyRise, VenueShutter, PhoneLight | Main, ShowFx, StageFx | boot assert |
| Assets.Sockets.ledpanels / jumbotrons (+3 each) | {string} | Show, ShowView, ShowCaption | Main | RB13 extension |

## Existing System Interactions
- **Drops:** the hush owns HushSpot and the booth dim; Showtime never takes the camera mid-song, so drops, the punch and the headline wide shot are untouched. A headline never starts in a Gap (it carries to beat 8 of the next song).
- **Boss row:** VOLT clip changes go through `Content.Rivals` keys; the pixel fallback stays mandatory; the 12x12 assert stays.
- **Moving Day:** replaced for your own booth by Venue Unlock; the fallback stays when Showtime is skipped; the roll call now plays on beats 0.. of the next song.
- **HoloShop:** its tag hides outside Booth camera mode (already), so it hides in Showtime mode.
- **Panels:** an open panel downgrades a cutscene to short without camera; the VenuePanel still closes on VenueBooked.
- **Flash governor / light gate:** every new brightness extreme asks `StageFx.flashAllowed` or `flashSoon`; no new light is created.
- **AnimSync:** unchanged; new rows only; Reduced Motion mapping through `rmKey`.
- **Analytics, economy, PlayerData, MonetizationService, kid safety:** unchanged. Display names show only where the server already shows them (VsCard shows "YOU", not the name; the headshot is the player's own avatar thumbnail).
- **DevHooks Venue / Showcase:** swap at once (unchanged); Showtime plays Venue Unlock in the next gap only for real bookings or `DevShowtime`.

## Build Order
1. **Game Master:** file this document; record the decisions (#2, #4, #5, #10, #15, #16) in the buglist; no Studio change yet.
2. **In parallel:**
   - **Game Master (Meshy, 18 credits):** FD5 previews, 6 `meshy_animate` calls, download, import, fix-clip, Clip Editor publishing, verification, AnimProbe; ids to `art/meshy/credits.md`, `meshes.json`, `content/assets.json`.
   - **luau-scripter run S1 (animation data):** FD4's 8 clips with the Phase 3 solver chunks; then the Game Master publishes them through the Clip Editor and verifies (fetch-back, typed preload, a Client play check on your character).
   - **experience-designer:** `experience-spec-showtime.md` and the board, filling every [look: …] hook; then **build mode**: ShowGui, BeatRing children, HeadlineGui.ShowLayer, the 8 Show frames, the 5 Fx templates (chunk files with the place assert).
3. **luau-scripter run S2 (server + config):** Balance, Content (ids "" and Rivals clips unchanged until verified), Assets, SetService, StageService, ProgressionService, Main. Review (server scope).
4. **luau-scripter run S3 (client hooks):** ClientState, CameraRig, StageFx, CrowdFx, Hud, Notify, MusicSync, DropClient. Review (client core + show).
5. **luau-scripter run S4:** Showtime and ShowFx; then record the verified clip ids and switch the Rivals clips in one Config edit. Review.
6. **world-builder:** PlateGui inset (#4); optional WideShot retune (#16b).
7. **Mirror + mirror-gate, ui-designer (ShowGui polish, glyph captures), roblox-playtester (Test 7 with Showcase and a forced Venue Unlock at Low), computer-player (walkthrough below).**
8. **Game Master:** clear `RBX_ANIMSAVES` and `AuthoringRigs.DJ_R15Rig` once every DJ clip is published (#18); place save (gate below).

## Part Budget impact
| Zone or agent | Parts | Notes |
|---|---|---|
| Workspace.Map static | 0 | 340 unchanged |
| Templates | +0 under Map | Fx templates live in ReplicatedStorage |
| Client-local: trophies | <= 24 | 3 per winning booth, ~6 s |
| Client-local: shutters | <= 8 | 1 per swapping booth, ~2 s |
| Client-local: phone lights | <= 12 | own booth, Mid/High, ~4 s |
| Total change | +44 worst | 692 of 900; hard limit 3,000 |

## PLAY-TEST WALKTHROUGH
Goal: as a new solo player, see every Showtime moment fire at the right time without losing a single tap beat, then book the Club and watch it open after the song.

**Proof** (execute_luau, within 20 s of the last step):
- Server: `Players.<name>` `VenueIndex` = 2, `BossClears` >= 1; `Workspace.Map.Booths.Booth4` `BossWins` >= 1; `Booth4.Backdrop:GetAttribute("VenueId")` = "club".
- Client: `Players.<name>.PlayerGui.ShowGui` attributes `ShowtimePlayed` >= 7, `CountInShown` >= 2, and `ShowtimeLast` history covered below (each step reads it right after its trigger).

**Controls:** Space taps; `DropGui.Hud.HoloTagButton`, `DropGui.Hud.LeftColumn.VenueButton`, `DropGui.VenuePanel.BookButton`, `DropGui.SettingsPanel.List.ReducedMotionRow.ReducedMotionButtons.On`; DevHooks on the Server: `return game.ServerStorage.DevHooks:Invoke("<Op>", ...)`.

**Hazards per zone:** Workspace.Map.Arena, Booths, Wings: none (no damage; the DJ is anchored).

**Steps** (after base walkthrough steps 1-3, `Window "slot"`):
1. Wait for the next track change. Expect within one track: `CountInShown` >= 1, `ShowtimeLast` = "BetweenSongs:short", and `ReplicatedStorage.SetState` back to "Playing" with the Client camera mode not "Showtime".
2. Base steps 4-7 (first drop, hologram, first gear). Within 3 s of `Gear_lightbars` = 1: `ShowtimeLast` = "GearUnbox:long", `TickerShown` >= 1.
3. Server `Gear(<name>, "lightbars", 5)`. Within 2 s: `ShowtimeLast` = "TierUp:long".
4. Server `Fans(<name>, 99)`, then `Fans(<name>, 150)`. Within 2 s: `ShowtimeLast` = "FanMilestone:long"; Server `Booth4.FansVisible` rose by 2 (unless at 18).
5. Server `AutoGroove(<name>, true)`. Within 60 beats: `ZoneOn` = true, `ShowtimeLast` = "InTheZone:long", `DjLoop` = "DJ_HeadBang" (or "DJ_Groove" if unpublished). Then `AutoGroove false`; within 3 beats `ZoneOn` = false.
6. Server `Track("boss1")`. In its gap: `ShowtimeLast` = "VoltEntrance:long", `CameraShots` increased, and the camera mode is "Booth" again before heard beat -3 (read `ShowtimeState` = "Idle" at beat -3).
7. Server `AutoGroove(<name>, true)` through the boss. After it ends: Server `BossClears` = 1, `Booth4.BossWins` = 1; Client `ShowtimeLast` = "BossVictory:long", `TrophiesRisen` >= 1, VOLT still shown in the gap (`HeadlineGui.RivalPanel.Visible` true until beat -3). `AutoGroove false`.
8. Base step 9 grants, VenueButton, BookButton. Within 3 s: Server `VenueIndex` = 2, `Booth4.Venue` = 2, `Booth4.SwapBeat` = `TrackLengthBeats` + 1, Backdrop still "garage". Then Server `Track("groove")`: within 1 s Backdrop VenueId "club" and `TrackStartTime − GetServerTimeNow()` >= 9.5; Client `ShowtimeLast` = "VenueUnlock:long" within 10 s.
9. Server `Showtime(<name>, "BossVictory", "long")`, then `Track("neon")`; when `ShowtimeState` = "BossVictory", press Space once. Within 1 s: `ShowtimeLast` = "BossVictory:long:skipped", `ShowtimeState` = "Idle".
10. Click `ReducedMotionButtons.On`; Server `Showtime(<name>, "VenueUnlock")`, `Track("bounce")`. Expect `ShowtimeLast` = "VenueUnlock:rm" and `CameraFades` increased. Restore Reduced Motion Auto.

**Abort if:** a Gap lasts > 12 s; `ShowtimeState` is not "Idle" at heard beat 0 of any track (a cutscene ran into play); `TapsScored` stops increasing while Space taps are sent in a track; any error from Showtime, ShowFx or a Service; `VenueIndex` does not become 2 within 3 s of BookButton.

## Risk Areas
- **Longer gaps for everyone (MEDIUM).** +1 s per boss set, +5 s after it, +7 s on any player's venue swap. Bounded and rare; numbers are Balance rows for economy-designer.
- **Venue opens after the song (MEDIUM).** A UX change from "at the next bar". Mitigated by the immediate economy, the "OPENS AFTER THIS SONG" ticker, and the payoff cinematic. Walkthrough step 8 updated.
- **"First time" is derived, not stored (LOW).** A losing player sees the long VOLT entrance once per session until the first win. No schema change by design; a persisted set would need a schema v2 and is not proposed.
- **Clip quality (MEDIUM).** Library picks are judged from GIFs; the mirroring fix and limb-side check stay mandatory; fallbacks are named; ceiling 24 credits.
- **DJ_Spin on unusual avatars (LOW).** Arms may clip the deck; the solver's deck-box checks and the RM row (VictoryPose) bound it; cosmetic (D7).
- **Photosensitivity (MEDIUM).** Glitch bars, light snaps, ring flashes and fireAll all pass the governor; glitch steps <= 2 per second; no white or red full-screen flash. Reviewer checks every new brightness write.
- **Script size (MEDIUM).** StageFx (94 KB) only gains thin hooks; new visuals live in ShowFx; mirror byte-range reads (#17) still apply.
- **Cyclic requires (MEDIUM).** Only Showtime and ShowFx require others; nothing requires them; Notify and CameraRig read `ClientState.showtimeReady()`.
- **Phone HUD hidden during cutscenes (LOW).** Only in gaps; the count-in always returns the ring with ghost beats first.
- **Viewport triangles on High (LOW).** 1% over the booth-view budget for 2.4 s on Showcase High only; Low untouched.

## WAITING ON AIDEN
- { "gate": "studio_ui", "ask": "After the Showtime build is verified, save the music game place (File > Save to Roblox): the new scripts, templates, GUI and published clip ids exist only in the open session until then. Saving is not publishing; the experience stays Private.", "since": "2026-10-26" }
No other new gate: the 18 Meshy credits (ceiling 24) are inside Aiden's approval of 3 credits per clip for items 13 and 14, and publishing the DJ and Meshy clips as his account was approved in the brief.

ARCHITECTURE COMPLETE
