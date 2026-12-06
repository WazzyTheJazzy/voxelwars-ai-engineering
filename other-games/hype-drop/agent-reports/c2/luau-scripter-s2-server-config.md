=== SCRIPTER REPORT ===
Cycle: 2 (HYPE DROP: sound, polish and "Showtime" moments), luau-scripter run S2 (server + config + licensed audio), PHASE 1 of 2 (Edit mode only)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351, universe 10772403712; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s2-server-config.md
Architecture: T-Interactive/games/drop/reports/c2/roblox-architect-showtime.md (Showtime spec), over reports/09 (rev 3.1), reports/06 (rev 3) and architecture.md (rev 2)
Mode: E cross-cutting (the server + config half; the client hooks are run S3)
Task: Showtime Build Order step 3: Balance, Content and Assets rows (FD7 and the Config table), the server changes of FD2 (deferred venue swap, gap rule, BossWins, fan-milestone pit bonus, DevHooks Showtime, Main's new checks), and the licensed audio (5 music rows measured, 36 Sfx ids).

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
Lines are newline counts (as the mirror counts them); hashes are FNV-1a of the Studio Source, equal to the linted local files.
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 576 -> 665 lines, 22406 -> 27908 B, 2d26c059 -> d9bc44d7) — Set gap rows, the Showtime section, Anim.MinSpeed, Ui.ApproachFadeInFraction, Crowd.HipBobStuds +3, Audio.Sfx: 36 ids and 16 new keys at 0 [rewrite, 2 chunks]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1138 -> 1514 lines, 32599 -> 44695 B, 1a77c876 -> 65b5f576) — measured Tracks rows, RivalClips.bow, Venues.showTitle, 13 Anims rows, Moments, Shots, FanMilestones, CrowdMoods, 13 Show* Copy rows, Values and Attributes for the server side, index maps, load-time cross-checks [rewrite, 2 chunks]
- ReplicatedStorage.Shared.Config.Assets (ModuleScript, 224 -> 267 lines, 6636 -> 7869 B, dd07ca92 -> e9b3cfe8) — 13 Animations keys at "", Fx +5, ledpanels/jumbotrons Sockets +3 each, ShowtimeOptional, ShowLayer [rewrite]
- ServerScriptService.Services.SetService (ModuleScript, 529 -> 574 lines, 17104 -> 19164 B, 9b123efd -> 7b98ac80) — the FD2 gap rule; endTrack flushes the venue swaps first (in its own pcall); lastClosingBeat(); requestShowtimeGap() (Studio) [rewrite]
- ServerScriptService.Services.StageService (ModuleScript, 721 -> 754 lines, 25215 -> 26755 B, f522ab23 -> a9876f62) — pending swaps (pendingVenue replaces swapToken and the task.delay), applyVenue(player, venue, swapBeat), flushSwaps(): number, BossWins in writePlate, the milestone pit bonus in fansFor [rewrite, 2 chunks, then one surgical comment edit]
- ServerScriptService.Services.ProgressionService (ModuleScript, 764 -> 767 lines, 26912 -> 27109 B, 4d645057 -> 530bea9a) — Venue_Book books the swap for SetService.lastClosingBeat(); dev Venue swaps at once with the 3-argument applyVenue; publish calls StageService.setFans [rewrite, 2 chunks]
- ServerScriptService.Main (Script, 1148 -> 1295 lines, 36994 -> 42431 B, d1e8d9b9 -> ea1af9c4) — check 17 checkShowtimeRows (errors on a bad row); Showtime templates only warn (showtimeNote, skipped by checkSockets and checkFxAndBooths); DevHooks op Showtime [rewrite, 2 chunks]

Every write was a chunked execute_luau whose commit step first proved the live Source still had the hash I had read (other agents were writing in this place), then proved the assembled text equals the local file (bytes and FNV), then set Source. The tails were read back with script_read (StageService 598-640, SetService 560-574, Main 1282-1295).

CONFIG ROWS:
Balance (nothing else changed; fix round 3's deletions Stage.FirstBoothX, Stage.BoothSpacing and Motion.FloatScaleMax are still nil in a fresh clone):
- Set.BossGapSeconds 5 -> 6; Set.AfterBossGapSeconds = 8; Set.ShowtimeGapSeconds = 10 (Set.GapSeconds 3 unchanged)
- Showtime (32 keys, the spec's values): CountInBeats 3, HudReturnSeconds 0.4, SkipReturnSeconds 0.3, MinTimeScale 0.75; TickerSeconds 2, TickerMaxWaitSeconds 4; ShutterLeadBeats 1, ShutterSeconds 0.8, RiseSeconds 1.2, BuildStepSeconds 0.4, LightStepSeconds 0.4; VoltGlitchSeconds 0.9, VoltRevealSeconds 0.3, VsCardSeconds 1.1; TrophyRiseSeconds 1.0, VictoryPushSeconds 1.0, TitleSeconds 1.6; UnboxScreenSeconds 2.4, UnboxSweepSeconds 1.0, UnboxSpotBrightness 3; TierRingSeconds 0.6, TierRingGrow 1.6, TierGlintRate 0.5; ZoneCreepFov 2, ZoneCreepBeats 8, ZoneHeyEvery 2, ZoneTrailRings 3; RunInStuds 13, RunInBeats 2, WaveBeatsAcross 2, PhoneSwayBeats 4, PhoneLightsMax 12
- Anim.MinSpeed 0.6 -> 0.59 (buglist #15)
- Ui.ApproachFadeInFraction = 0.3 (buglist #5)
- Crowd.HipBobStuds: Crowd_Run 0, Crowd_HandWave 0, Crowd_Sway 0 (commented: world-builder's AnimProbe fills them later)
- Audio.Sfx: 36 first-pick ids (list under AUDIO); CrowdHey, CrowdChant, StadiumRoar, GearTest_lasers stay 0; 16 new keys at 0: CountTick, ShutterRoll, BuildPop, LightSnap, ShowTitle, WallGlitch, VoltEyes, VoltChallenge, VsSting, VoltShortCircuit, TrophyRise, NewGear, SpotSweep, TierUp, ZoneOn, FansArrive (56 keys: 36 ids, 20 silent)
Content:
- Tracks: soundId, bpm, audioOffset, musicDrops of all 5 rows (AUDIO); lengthBeats unchanged (112, 128, 128, 124, 96)
- RivalClips gains bow; Rivals row 1 clips stay intro Rival_Wave, loop Rival_Groove, win Rival_Bow, lose Rival_Wave, bow Rival_Bow (S4 switches them with the verified ids)
- Venues.showTitle: "THE GARAGE", "THE CLUB · 60 FANS", "THE FESTIVAL · 2,000 FANS", "THE STADIUM · 40,000 FANS", "THE SPACE STAGE · EVERYONE"
- Anims: 13 new rows per FD4 and FD5 (DJ_HeadBang, DJ_Scratch, DJ_CrowdPump, DJ_Wave, DJ_Spin, DJ_VictoryPose, DJ_Bow; Crowd_Run, Crowd_HandWave, Crowd_Sway, Rival_Challenge, Rival_Spin, Rival_Dance), b / hit / looped / priority / rmKey / rmDamped as the tables say; the existing DJ_GrooveRm row already matches FD4 (14 FD4+FD5 rows in all). The Game Master's four changed Meshy picks are in the row comments (Cheer with Both Hands, Wave One Hand, Finger Wag No, Headache Relief); b and hit stay FD5's guesses.
- Moments (9 rows, FD7 exactly), Shots (4), FanMilestones (100/1,000/10,000, pitBonus 2 each), CrowdMoods (5)
- Copy: ShowVenueSoon, ShowBossWinTitle, ShowBossLossTitle, ShowBossLossSub, ShowYou, ShowVs, ShowNewGear, ShowTierUp, ShowTierMax, ShowZone, ShowNext, ShowBpm, ShowSkip
- Added so no server string is a magic literal (not tunables): Values MomentCutscene/MomentFlourish/MomentCount, VersionLong/Short/Rm/Card/Auto, MoodUpBeat/Hey/Wave/None; Attributes BossWins (booth) and DevShowtime (player, Studio only); maps MomentIndex, MomentById, ShotById, CrowdMoodById
- New load-time asserts: every rival clip incl. bow is an Anims row; every Moments kind is a known kind; every CrowdMoods nearKey is an Anims row and upOn a known value
Assets:
- Animations: the 13 keys above = "" (26 keys, 14 empty with DJ_GrooveRm)
- Fx +5: TierRing, TierGlint, TrophyRise, VenueShutter, PhoneLight (17)
- Sockets.ledpanels and .jumbotrons + Show, ShowView, ShowCaption
- Added: ShowtimeOptional (those 8 names: Main warns, never errors, when one is missing) and ShowLayer = "ShowLayer" (the HeadlineGui child Main looks for)

AUDIO:
Method (Edit mode, as asked): per track, 4 AudioPlayers at staggered start times, each wired only to its own AudioAnalyzer (no AudioDeviceOutput, so nothing audible), in a non-archivable CoreGui folder destroyed in the same call (0 left after each call); the whole track sampled at Heartbeat rate (~60 Hz; TimePosition updates ~45 Hz) with GetSpectrum (512 bins, ~47 Hz each). Kick onsets = peaks of the log-energy rise of bins 1-3 (0-140 Hz); tempo = the best comb over +-0.8 BPM in 0.01 steps, then least squares of every onset within 40 ms of the grid (period precision ~0.002 BPM); offset = that grid's phase; sections from per-bar RMS, low, mid and high-band means. Numeric captures stayed in Studio's shared table between calls (no instance) and were released at the end.
Rule I applied for the window (rev 3 decision 21): audioOffset is a kick on a phrase-start downbeat, so the game's 4-beat bars and 16-beat phrase lines fall on the music's; musicDrops are the section lifts or post-break drops inside the row.
- warmup 1843527768 "I Told You - Instrumental": measured 99.997 BPM (91% of beats with an on-grid kick, sd 10.4 ms); row bpm 100 (drift over the row 2 ms). First kick 0.132 s, but beats 0-7 are a softer 2-bar intro and the music's 8-bar phrases start on its beat 8, so audioOffset 4.933 (beat 8). musicDrops {64} (a 1-bar kick break at 60-63, then the lift). Literal first-kick alternative: offset 0.132, drops {8, 72}.
- groove 1837679311 "Realize U (non vocal) OL": 120.005 BPM (89%, sd 9.6 ms); bpm 120 (drift 2.6 ms). No kick for 4.3 s, a downbeat-only kick to 12.3 s, steady from 12.296 s = audioOffset (the first steady kick). musicDrops {32} (the hook section: mid band +50%). The song's real breakdown-and-drop (100 s) is past the row.
- neon 1847478967 "Knock Down Tech A": 128.999 BPM (77%: a 30 s kickless breakdown later; sd 9.0 ms); the design's 128 takes 129 (drift 0.1 ms). Beats 0-31 are an intro with a high-passed kick and no bass, so audioOffset 15.094 (its first drop, beat 32). musicDrops {64}: a bass-out break (rel 48-59), a 1-bar build, then the second drop. Literal first-kick alternative: offset 0.210, drops {32, 96}.
- bounce 1840389526 "Move It Up (B)": 124.625 BPM (97%, sd 9.4 ms); the design's 124 takes 124.625. Four-on-the-floor from the first kick: audioOffset 0.461. musicDrops {80, 112} (the hook enters; a 2-bar fill lands).
- boss1 1842788821 "Banger Twice": octave settled at 145 (a kick on every beat; the 72.2 reading was half time). The tempo is steady only for the first ~44 s (fits there: 145.10-145.13 BPM by band, residual trend within +-7 ms to 40 s); later sections drift (local fits 143.6-145.1). The row (96 beats = 39.7 s + 2 closing beats) plays 0.026-40.1 s, inside the steady stretch: bpm 145.13, audioOffset 0.026, musicDrops {64} (the bass deepens). The design's 150 takes 145.13: length 96 beats now 39.7 s (was 38.4 s); 1101 taps at 1.81/s; clip speeds rise ~0.97x of their 150 values without half time; pulses no longer halve (ISSUES #2). Kept as the first pick: it fits; no pick change on any row.
- Easy Good 0.18 s stays under half a beat on every row (boss half beat 0.207 s): Main's checkTrackWindows passes.
- Timing precision: the offset is the analyzer's kick grid in reported-TimePosition terms, about +-10-15 ms (21 ms buffers); MusicSync nudges only past 30 ms and each player's audio-timing setting absorbs the rest.
Sound effects (Balance.Audio.Sfx), the JSON's first pick for all 36 named keys, checked programmatically against content/audio-candidates.json (0 mismatches) and against content/assets.json verified (all 41 audio ids present): TapPerfect 9114758332, TapGood 9114762437, TapOff 9120917813, ComboStep 9126072453, ComboLost 9117869522, Riser 9043343133, HushKick 9043367283, DropHit 9043340902, CrowdRoar 9113273642, PyroWhoosh 9114445306, PayoutChord 9114302180, Applause 9113137529, GearCable 9117951468, GearTest_lightbars 9117885276, GearTest_haze 9113055933, GearTest_speakers 9125404582, GearTest_confetti 9113263647, GearTest_ledpanels 9116730789, GearTest_mirrorball 9120751432, GearTest_sparks 9114446409, GearTest_fireworks 9114447104, GearTest_jumbotrons 9116993003, GearTest_hologram 9125524598, HologramShimmer 9120296573, CantAfford 9119669225, HeadlineHit 9043338041, BossRewind 9043343295, BossToms 9125514525, CrowdAww 9114010279, VenueDoors 9113283827, PanelOpen 9119696500, PanelClose 9126018162, UiTap 9119539451, CrowdBed 9112766532, FogHiss 9116496050, SpeakerHum 9125785014.
JSON hints: only ComboStep's (pitch per combo step) has a Balance field, Audio.ComboStepPitch, which Sfx.playComboStep already applies. The rest have no field (Sfx plays every key at volume 1 with no trims): ISSUES #3.

REMOTES:
- None new, none renamed or removed; every payload unchanged. remote-audit: 6 handlers, 6 callers, 0 findings.
- Venue_Book (RemoteEvent, client->server, payload: none) fired by StarterPlayer.StarterPlayerScripts.Client.ClientState (Panels' BookButton), handled by ServerScriptService.Services.ProgressionService — same validation and single update; only the visual swap now waits for the track end.

INTERFACE CONTRACT:
For run S3 (client hooks) and S4 (Showtime, ShowFx):
- Attributes:
  - Booth<i>.SwapBeat (number), set by StageService, read by ClientState / Showtime / StageFx / CameraRig: -1 = no swap pending. >= 0 = a booked venue swap lands when the server ends the track whose last closing beat this is (TrackLengthBeats - 1 + Rhythm.ScoreLagBeats of the current track; booked in a Gap, of the coming track). At that track end, in one server frame: the new Backdrop (VenueId), CrowdField rows, FansVisible and NamePlate land, then SwapBeat -> -1, then the next Gap's attributes (SetState "Gap", TrackStartTime >= now + Set.ShowtimeGapSeconds). The shutter beat is SwapBeat - Showtime.ShutterLeadBeats on the old track's clock. Join, dev Venue and Showcase write -1 and swap at once. Leaving drops a pending swap. Changed from Phase 0, where SwapBeat named a mid-track beat and stayed set after the swap; today's ClientState Moving Day cue still fires at that beat or at the track change, so the old fallback plays at the song's end until S3.
  - Booth<i>.Venue (number), StageService: written at booking, at once, before the backdrop lands (unchanged).
  - Booth<i>.BossWins (number), StageService.writePlate, read by Showtime (light victory) / StageFx: the owner's stats.bossClears, the TrophyLabel's number; 0 on an empty booth. A win is +1, written at the boss track's end in the same server frame as the next row's SetState "Gap". It also jumps to the owner's lifetime count at join (applyProfile) and back to 0 at leave: those are not wins.
  - Booth<i>.FansVisible (number), StageService: min(Stage.FansMax, pitBase + floor(levels / LevelsPerFan) + the pitBonus of every FanMilestones row with fans <= profile.fans). Rises with any Fans credit (ProgressionService.publish calls setFans), with gear, at the swap and at join.
  - Player DevShowtime (string, Studio only), Main DevHooks: "<Moments id>|<long|short|rm|card|auto>|<n>", n counts up across all requests so a repeat still changes the attribute.
  - ReplicatedStorage TrackStartTime: the Gap is now 3 s, 6 s before a boss row, at least 8 s after a boss row, at least 10 s after a landed swap or a Studio requestShowtimeGap.
- Server API: SetService.lastClosingBeat(): number (-1 before init); SetService.requestShowtimeGap() (errors outside Studio); StageService.applyVenue(player, venue, swapBeat) (3 arguments now; >= 0 books, -1 at once); StageService.flushSwaps(): number (SetService.endTrack only).
- Config keys: Balance.Set.{GapSeconds 3, BossGapSeconds 6, AfterBossGapSeconds 8, ShowtimeGapSeconds 10}; Balance.Showtime.* (32 keys above); Content.Moments / Shots / FanMilestones / CrowdMoods / Values.Moment* / Values.Version* / Values.MoodUp* / Copy.Show*; Assets.ShowtimeOptional, Assets.ShowLayer.
- Built names (experience-designer's build landed during this run; S4 must use these): HeadlineGui.ShowLayer children NextPlate, Glitch (Slice1..Slice6, not FD6's Bar1..Bar6), Eyes (EyeL, EyeR, Bridge, Glint), Sparks (Spark1..8), Title, Sub, Count; Show / ShowBack / ShowView / ShowCaption in all 8 screen SurfaceGuis; StarterGui.ShowGui.
- Authority: the server owns gap lengths, when a swap lands, BossWins, FansVisible and DevShowtime; the client only reads. No remote, no client input.

INSTANCES CREATED:
- None in the game tree. Transient and destroyed in the same call: the S2AudioProbe folders (AudioPlayer, AudioAnalyzer, Wire) under CoreGui, Archivable false; the S2Trace verification folder (clones of Shared and Services plus a MainTrace module), never parented into the DataModel. Final check: 0 probe folders in CoreGui; shared.S2Audio and shared.S2Write released.

ASSETS USED:
- Music (numeric ids in Content.Tracks.soundId): rbxassetid://1843527768 (warmup), 1837679311 (groove), 1847478967 (neon), 1840389526 (bounce), 1842788821 (boss1); APM Music, all already in content/assets.json verified.
- SFX (numeric ids in Balance.Audio.Sfx): the 36 ids under AUDIO; Pro Sound Effects and APM Music's Epic Score elements, all already in content/assets.json verified. No new id to record. No rbxassetid string was added (content-lint C3: 0).

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau (unchanged; SCHEMA_VERSION 1, schema-guard hash cde498cc7e4916ab as before; data store HypeDropPlayer_v1 and the profile shape untouched)

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Final inventory of all 30 Studio scripts: 30 of 30 equal the expected FNV hashes (the 7 above, the other 23 unchanged since fix round 3), all start with --!strict.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  No remote touched; gate preview remote-audit 0 (6 handlers, 6 callers).
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 1
  MonetizationService untouched (402cfd3c).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  The only handler touched is onVenueBook; its checks and order are unchanged.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  No DataStore code touched.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  The new server literals are an engine fact (MAX_FIELD_OF_VIEW 120), a shape constant (SHOT_COORDINATES 3) and the DevShowtime separator.
- [x] Instances proved with search_game_tree / inspect_instance
  No instance created. Read only: the Showtime templates exist (5 Fx, ShowLayer and its 38 descendants, 8 Show frames, ShowGui), and no Neon-contract name (Bar1..3 and the rest) collides under Workspace.Map.
- [x] get_console_output clean (or: n lines, listed under ISSUES)
  No line from this run's writes or traces. The log holds older lines from other agents' work: a PreloadAsync callback error from a probe chunk, SpeechToText 429s, the Game Master's calibration ids 9999999999 and 17669542793, "Asset content representation is being generated" notices, and an AnimationRigData line from S1's work.
- [x] StyLua 2.5.2 --check and Selene 0.29.0 (the drop's stylua.toml and selene.toml) on all 7 files: clean.
  Gate preview: the full 30-script tree as Studio holds it now, with these 7 files, run through node T-Interactive/pipeline/foreman.mjs mirror-gate on a scratch copy. Result: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0, MIRROR GATE PASSED. The repo mirror is untouched.
- [x] Fresh-clone requires (Edit's require cache is stale): Balance, Content and Assets clones load. All the values under CONFIG ROWS read back. Every Content.Anims row has an Assets entry. Milestone bonus at 99/100/150/1,000/10,000 Fans = 0/2/2/4/6.
- [x] Static boot trace: Main's Source above its Boot marker ran in a nil-parented module, with clones of Shared and Services (requires redirected to the clones).
  - All 9 service modules load (top level only; no init).
  - SetService.lastClosingBeat() is -1 and StageService.flushSwaps() is 0 before init.
  - All 17 checks pass (firstFailure nil). lightFloor = ok.
  - The only boot warning is the unpublished-animation line (the 13 new keys and DJ_GrooveRm). There is no Showtime-templates warning because the templates exist now.
- [ ] Runtime behaviour (gaps, the swap at the track end, BossWins, pitBonus, DevHooks Showtime, a clean boot)
  Not run: Phase 1 forbids play sessions. See PLAY CHECKS PENDING.

PLAY CHECKS PENDING:
For PHASE 2. One play session, Server datamodel unless marked; stopped at the end with get_studio_state showing Edit.
1. Boot clean
   - get_console_output: no error from Main or a Service. Main warns only the 14 unpublished animation ids, plus the known PlayerData Memory and DropClient PlayerModule lines.
   - DevHooks: AssetAudit first line "ok", MathCheck "ok 213", LightFloor "ok".
2. Gap lengths: at each SetState -> "Gap", read TrackStartTime - workspace:GetServerTimeNow().
   - Set to set: ~3.0 s.
   - Track("boss1"): ~6.0 s.
   - The boss row ending naturally into a set row: ~8.0 s.
   - A track end that lands a swap: ~10.0 s.
   - Showtime(name, "VenueUnlock") then Track("bounce"): ~10.0 s.
   - Showtime(name, "GearUnbox") then Track("groove"): ~3.0 s (a flourish requests no gap).
3. Deferred swap
   - Seed: Fans(name, 2500), Gear for each Garage piece at its cap 5.
   - Book: Client remotes.Venue_Book:FireServer(), or BookButton.
   - At once: VenueIndex 2, LevelCap 10, Booth4.Venue 2, Booth4.SwapBeat = TrackLengthBeats + 1, Backdrop VenueId still "garage".
   - At the natural track end (and again through a Track() call):
     - Backdrop "club", SwapBeat -1, FansVisible on the Club's pitBase, Gap >= 9.5 s;
     - the same frame as SetState "Gap", by polling at Heartbeat.
   - Book in a Gap: SwapBeat is the coming track's L + 1, and the swap lands at that track's end.
   - Book, then Rejoin: no pending swap survives.
   - dev Venue(name, 3): SwapBeat -1 and the swap at once.
4. BossWins
   - Booth4.BossWins = the profile's bossClears after join (0 for a new profile).
   - AutoGroove(name, true) through boss1: BossClears 1 and Booth4.BossWins 1, written before or in the frame the next Gap starts.
   - An empty booth reads 0.
5. Pit bonus: Fans(name, 99) -> FansVisible F; Fans(name, 150) -> F + 2; Fans(name, 1000) -> F + 4; never above 18.
6. DevHooks Showtime
   - Showtime(name, "BossVictory", "long") -> "ok BossVictory", Players.<name>.DevShowtime = "BossVictory|long|<n>", and the next Gap >= 10 s.
   - Showtime(name, "TierUp") -> "TierUp|auto|<n+1>", no gap request.
   - Showtime(name, "Nope") -> "no moment".
   - Showtime(name, "TierUp", "huge") and Showtime(name, 5) -> "bad arguments".
   - Showtime("ghost", "TierUp") -> "no player".
7. No regression
   - A first Light Bar still lands on the next downbeat (SpawnBeat, then GearLanded).
   - Showcase(true) / Showcase(false) still work; a booking under Showcase lands no backdrop until Showcase(false).
8. Music spot-check, Client: during a track, SoundService.DropMusic.SoundId is the row's id, IsLoaded is true, and TimePosition ~ audioOffset + (now - TrackStartTime) within 0.12 s.

ISSUES:
#1 [LOW]: The HUD shows a floored BPM for the measured tempos
Location: StarterPlayer.StarterPlayerScripts.Client.Hud (SongLabel through ClientState.copy -> RhythmMath.formatNumber, which floors); the same for Content.Copy.ShowBpm in S4
Expected: "125 BPM" / "145 BPM" (nearest)   Actual: bounce 124.625 shows "124 BPM", boss1 145.13 "145 BPM", warmup/groove/neon exact
Impact: cosmetic; a 0.6 BPM under-read on Big Bounce
Fix: luau-scripter (S3) — pass math.floor(bpm + 0.5) into SongLabel and ShowBpm

#2 [LOW]: The boss row's measured 145.13 BPM is under Motion.BeatHalveFromBpm (150)
Location: Content.Tracks boss1; Balance.Motion.BeatHalveFromBpm
Expected (design): lights and clips pulse every other beat on the 150 BPM boss   Actual: every beat (2.42 Hz, under Fx.MaxFlashHz 3, and the flash governor still caps extremes)
Impact: a busier boss light show than designed; no photosensitivity breach
Fix: architect — accept, or lower Motion.BeatHalveFromBpm to 145 in a later Balance edit (not done here: "nothing else changes" in Balance)

#3 [LOW]: Audio hints from content/audio-candidates.json that Balance has no field for
Location: Balance.Audio.Sfx and Client.Sfx. Sfx's header says it left out trims and per-row volumes; every key plays at volume 1 in the SFX SoundGroup.
Expected: the hints applied   Actual: not applied. ComboStep's pitch hint is the one with a field (ComboStepPitch, already applied). The rest:
  - TapOff: "roll off the highs in code if it is too bright".
  - GearTest_fireworks: "trim with a region end" (5.32 s, 4 s decay).
  - CrowdBed: "loop it with a long cross-fade". It is also very quiet (peak -33 dB); at CrowdBedVolume 0.25 x crowdBedMult 0.6 x step 0.8 it is likely inaudible in the Garage.
  - FogHiss: "loop it quietly". SpeakerHum: "loop with care". Both are single releases or pulses that Sfx.loop repeats.
  - Quiet peaks: GearTest_mirrorball -28 dB, CrowdAww -25 dB, PanelClose -25 dB, GearTest_speakers -23 dB, GearTest_hologram -23 dB.
Impact: some sounds may be too bright, too long, too quiet or loop audibly; nobody has listened yet
Fix: Game Master / architect, after the first listen: raise Balance.Audio.CrowdBedVolume (one existing key) if the bed is inaudible; if trims or per-key volumes are wanted, add rows and a client Sfx change (S3) or swap picks from the JSON

#4 [LOW]: Two rows start where the music's groove starts, not at its very first kick
Location: Content.Tracks warmup (audioOffset 4.933) and neon (15.094)
Expected (the Task's wording): "the first steady kick for audioOffset"   Actual:
  - warmup skips a 2-bar soft intro, so the music's 8-bar phrases fall on the game's 16-beat phrase lines.
  - neon skips a 32-beat intro whose kick is high-passed with no bass, so play starts at its first drop and holds its second drop at 64.
Impact: none known; a design choice the Game Master may prefer the other way
Fix: Game Master — keep, or swap in the literal alternatives (one Content edit): warmup 0.132 with drops {8, 72}; neon 0.210 with drops {32, 96}

#5 [LOW]: The Showtime build's names differ from FD6 in two places
Location: Workspace.Map.Arena.HeadlineScreen.HeadlineGui.ShowLayer
Expected (FD6): Glitch.Bar1..Bar6   Actual: Glitch.Slice1..Slice6, plus a NextPlate frame
Impact: none for the server. "Bar1".."Bar3" under Workspace.Map would have failed Main's Neon check, so the built names are the safer ones. S4 must use the built names.
Fix: architect / luau-scripter (S4) — adopt Slice1..Slice6 and NextPlate

#6 [LOW]: experience-spec-showtime.md lists alternatives to FD7 for the Game Master to reconcile; this run wrote FD7 as instructed
Location: experience-spec-showtime.md §7.1 and §7.3
Expected: one settled set of rows   Actual:
  - §7.1 call 1 B: ScanPlane and HoloPrint instead of VenueShutter, VenueFront instead of VenueCrane.
  - §7.1 call 2 B: an UnboxTag. §7.1 call 3 B: a WallCount shot.
  - §7.1 call 4 "yes": FanMilestones rows 100,000 and 1,000,000.
  - §7.3: VenueCrane at eye (cx, 30, 18) and FOV 50.
  - Studio holds FD7's rows: VenueShutter in Assets.Fx, VenueCrane (0, 40, 4) -> (0, 8, -34) at FOV 55, three milestones.
Impact: if Aiden chose any B, S4 builds against a row set that needs one more config edit
Fix: Game Master — reconcile; each change is a Content or Assets row edit (plus an Assets.ShowtimeOptional entry for any new Fx)

#7 [LOW]: FansVisible is written twice at join, in one server frame
Location: ProgressionService.onJoin -> publish -> StageService.setFans (the Garage), then StageService.applyProfile (the owner's venue)
Expected: one write   Actual: two writes in the same frame; the second (correct) value is what clients see
Impact: none seen statically. A join was already a FansVisible rise from 4.
Fix: luau-scripter (S3) — CrowdFx's run-in must ignore rises that come with an owner change or join (FD3.7 "nothing fires at join")

WAITING ON AIDEN:
- studio_ui: save the music game place (File > Save to Roblox) once the Showtime build is verified. These 7 script writes exist only in the open Team Create session until then. The architect's Showtime spec already lists this save gate; record it once, without a duplicate.

TOTAL: 7 scripts, 5836 lines
READY FOR REVIEW

=== SCRIPTER REPORT ADDENDUM: PHASE 2a (config decisions) ===
Cycle: 2, luau-scripter run S2, PHASE 2a (Edit mode only; no play session started)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351, universe 10772403712; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s2-server-config.md (this addendum is appended under the Phase 1 report)
Architecture: as in Phase 1, plus the Game Master's 12 decisions of 2026-10-26
Mode: B targeted changes (config only)
Task: apply the Game Master's 12 decisions to Balance, Content and Assets. No server or client script was touched.

SCRIPTS CREATED:
- None

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 665 -> 732 lines, 27908 -> 32680 B, d9bc44d7 -> f110479d): decisions 1-5, plus the SfxShape load check [rewrite: one chunk, 15 exact replacements]
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1514 -> 1542 lines, 44695 -> 46333 B, 65b5f576 -> 7cbb0464): decisions 6 and 8-11 [rewrite: one chunk, 9 exact replacements]
- ReplicatedStorage.Shared.Config.Assets (ModuleScript, 267 -> 273 lines, 7869 -> 8392 B, e9b3cfe8 -> a558c91c): decisions 7 and 12 [rewrite: one chunk, 7 exact replacements]

Each write was one execute_luau chunk that ran these steps in order:
1. The place assert.
2. A check that the live Source still had the hash read at the start of this run.
3. The replacements, applied with plain string.find; each had to match exactly once.
4. A check that the result equals the linted local file in bytes and FNV.
5. A check that a nil-parented clone with that Source loads without error.
6. Only then, setting Source and reading it back.

REMOTES:
- None new and none changed. remote-audit: 6 handlers, 6 callers, 0 findings.

DECISIONS APPLIED (all 12):
1. Balance.Audio.Sfx.
   - Five ids replaced: Riser 9125806038, BossRewind 9120735697, HushKick 9126009638, DropHit 9125401735, HeadlineHit 9116384762. No Horror Tools id is left.
   - The 16 Showtime keys now carry their rank-1 ids. A script compared them with content/audio-candidates.json showtimeSfx: 0 mismatches.
   - Two keys added: HoloPrint 9120296580 and BuildPopAlt 9117833615.
   - Result: 58 keys, 54 with ids and 4 silent (CrowdHey, CrowdChant, StadiumRoar, GearTest_lasers).
   - Every id is in content/assets.json verified, every id is Pro Sound Effects by its detail source, and no id repeats.
2. Balance.Audio.SfxShape: a new table of 17 rows, each commented with its reason. The rule is in the comment: x1.5 for a peak of -22 to -25 dB, x2 at -28 dB or quieter, and never above SfxShapeMaxVolume 2.
   - CountTick: volume 1.5 (a -22 dB click).
   - BuildPopAlt: volume 0.65 (4 dB hotter than BuildPop, so the two alternating takes play at one level).
   - LightSnap: stopAfter 0.4 (otherwise its hum tail stacks at one snap per 0.4 s).
   - WallGlitch: startAt 0.15, volume 2 (the static starts 0.19 s in; -29 dB).
   - VsSting: stopAfter 1.6 (the shimmer is gone by 1.6 s of the 3.2 s file).
   - TrophyRise and NewGear: volume 2 each (-29 dB).
   - SpotSweep: startAt 0.4, volume 2 (the sweep starts 0.47 s in; -28 dB).
   - FansArrive: stopAfter 4, the FanMilestone moment's 4.0 s. The 3.83 s take ends first, so this row only matters for a longer take.
   - HoloPrint: stopAfter 2 (spec 4.7's 2.0 s per pass; the build plays it at 0.0 s and 1.6 s).
   - GearTest_fireworks: stopAfter 4 (5.32 s file, 4 s decay).
   - GearTest_mirrorball: volume 2 (-28 dB).
   - GearTest_speakers and GearTest_hologram: volume 1.5 each (-23 dB).
   - CrowdAww and PanelClose: volume 1.5 each (-25 dB).
   - CrowdBed: volume 2 (-33 dB). It takes effect only once MusicSync is wired to it (see the interface contract).
3. Balance.Motion.BeatHalveFromBpm: 150 -> 145.
4. Balance.Crowd.HipBobStuds: Crowd_Run 0.036, Crowd_HandWave 0.041, Crowd_Sway 0.
5. Balance.Showtime: VenueBuildStyle = "Print" and WallCountInBossGap = false.
6. Content.Anims (looped, priority, rmKey and rmDamped unchanged):
   - Crowd_Run: b 2, hit 0 (unchanged).
   - Crowd_HandWave: b 4 -> 7.
   - Crowd_Sway: b 4 -> 1.
   - Rival_Challenge: b 1 -> 7, hit 0 -> 1.792.
   - Rival_Spin: b 1 -> 10, hit 0 -> 2.79.
   - Rival_Dance: b 8 -> 21.
7. Assets.Animations: the six full rbxassetid literals. The 8 DJ keys stay "" (DJ_GrooveRm, DJ_HeadBang, DJ_Scratch, DJ_CrowdPump, DJ_Wave, DJ_Spin, DJ_VictoryPose, DJ_Bow).
8. Content.Rivals row 1 clips: intro Rival_Challenge, loop Rival_Groove, win Rival_Spin, lose Rival_Dance, bow Rival_Bow. Every one of them has a published id now.
9. Content.FanMilestones: two rows added, {100000, 2, "100,000 FANS!"} and {1000000, 2, "1,000,000 FANS!"}, for 5 rows in all.
   - Pit bonus by lifetime Fans: 99 -> 0, 100 -> 2, 1,000 -> 4, 10,000 -> 6, 100,000 -> 8, 1,000,000 -> 10.
   - FansVisible stays capped at Stage.FansMax 18.
10. Content.Shots (5 shots in all):
    - VenueFront added: eye {0, 13.5, 24}, look {0, 11.3, -39.6}, FOV 50.
    - VenueCrane changed to eye {0, 30, 18}, look {0, 8, -34}, FOV 50.
11. Content.Copy:
    - The 13 build rows: ShowNewGearWords, ShowBossWinSub, ShowNewGlow, ShowVenueDetail, ShowVenueOpen, ShowCountHint, ShowGo, ShowScreenNew, ShowGlyphNext, ShowGlyphVenue, ShowGlyphZone, ShowGlyphFans, ShowGlyphWin.
    - ShowBossLossSub is now "Rematch in {count} songs 🎧".
    - All 14 strings were checked by script, byte for byte, against experience-designer-build.md line 65 before the write. Every glyph has the same bytes as the glyphs already in Content.
12. Assets.Fx and Assets.ShowtimeOptional: "ScanPlane" added to both. ReplicatedStorage.Assets.Fx.ScanPlane exists and is a Part.
    - The built ShowLayer names are recorded in a comment over Assets.ShowLayer: NextPlate, Glitch.Slice1..Slice6 (never Bar1..Bar6), Eyes, Sparks, Title, Sub and Count.

ADDED BEYOND THE LIST (config only; say if any is unwanted):
- Content.Values.VenueBuildPrint = "Print" and VenueBuildShutter = "Shutter", so that S4 compares Balance.Showtime.VenueBuildStyle against named values, not literals.
- Balance.Audio.SfxShapeMaxVolume = 2, the type SfxShape, and a load-time loop in Balance. The loop asserts that every SfxShape row names an Audio.Sfx key and that startAt >= 0, stopAfter > 0 and 0 < volume <= 2, so a typo fails in Studio, as Content's own checks do.
- Comments that decision 3 would have made wrong were updated: the Balance header line, the Motion row, the Anim block (half time from 145 now plays the 13-beat grooves at 0.574x on the boss row, under MinSpeed, which AnimSync allows) and the boss1 row in Content, which said pulses no longer halve.
- The Audio block comment now says every id is a Pro Sound Effects clip. No other value in the three modules changed.

NOT APPLIED (no Balance field for it, or no measurement to base a row on):
- TapOff, "roll off the highs in code": that is an EQ, not a seek, a stop or a volume.
- CrowdBed "loop with a long cross-fade", FogHiss "loop it quietly" and SpeakerHum "loop with care": these are loop techniques, and no row type holds them. CrowdBed got only its volume row.
- VoltShortCircuit "play rank 2 then rank 1": that is two cues, so it is S4's call.
- WallGlitch's optional stop at 0.9 s: not set. The JSON says "if needed", and with bursts at 0.88 s and 1.04 s, where to cut is a listening call.
- The five replacement ids (Riser, HushKick, DropHit, HeadlineHit, BossRewind): no onset or tail has been measured, so they have no rows.
  - The Riser matters most: MusicSync starts it Meter.RiserBeats (4) before a drop.
  - The old reverse noise cut at 2.35 s; the new whoosh's peak time is unknown.
- The handoff's pitch rules are S4's rows. They were not in the decisions and were not added.
  - LightSnap: one semitone up per light.
  - BuildPop: +0.03 per part, capped at 1.3.
  - TierUp: two semitones per tier.

INTERFACE CONTRACT (for S3 and S4):
- Balance.Audio.SfxShape[key] = { startAt: number?, stopAfter: number?, volume: number? }.
  - Client.Sfx (S3): seek to startAt instead of 0, set Volume = (opts.volume or 1) x volume, and stop the Sound stopAfter seconds after play unless that pooled Sound was replayed in the meantime.
  - Sfx.loop: startAt and volume only.
  - MusicSync (S3): multiply the bed's Volume by SfxShape.CrowdBed.volume.
- BuildPop and BuildPopAlt alternate on the build steps. HoloPrint plays at 0.0 s and 1.6 s of the print (S4).
- Balance.Showtime.VenueBuildStyle:
  - Values.VenueBuildPrint: the ScanPlane print, HoloPrint and the VenueFront shot.
  - Values.VenueBuildShutter: VenueShutter, ShutterRoll and the VenueCrane shot.
  - Any other value should fall back to Print. Nothing checks it at boot yet (ISSUES #10).
- Balance.Showtime.WallCountInBossGap = false: a boss gap counts in the ring, with BossToms on -2 and -1, and ShowLayer shows no Count over VOLT.
- New Copy placeholders:
  - ShowNewGearWords: {gear} {words}
  - ShowBossWinSub: {cheers} {fans}
  - ShowNewGlow: {glow}
  - ShowVenueDetail: {mult} {cap} {count}
  - ShowVenueOpen: {venue}
  - ShowBossLossSub: {count}
- Rival clips:
  - intro Rival_Challenge: one-shot, b 7, hit 1.792 s (the forward point).
  - loop Rival_Groove.
  - win Rival_Spin: one-shot, b 10, hit 2.79 s (the fastest arm swing). It ends arms-out, so the bow should follow it.
  - lose Rival_Dance: looped, b 21.
  - bow Rival_Bow.
- Clip speeds AnimSync now picks: speed = (L / b) x bpm / 60, with half time from 145 BPM. Columns are the five track tempos.

  | Clip | 100 | 120 | 124.6 | 129 | 145.13 |
  |---|---|---|---|---|---|
  | Crowd_Run | 1.32x | 1.58x | 0.82x | 0.85x | 0.96x |
  | Crowd_HandWave | 0.70x | 0.84x | 0.87x | 0.90x | 0.51x |
  | Crowd_Sway | 0.77x | 0.92x | 0.96x | 0.99x | 0.56x |

  - Rival_Challenge plays only in the boss gap, at 0.60x on the boss clock.
  - Rival_Spin and Rival_Dance play in the gap after the boss, on the next set row's clock: 0.80x to 1.04x.
  - The grooves play at 0.574x on the boss row.

INSTANCES CREATED:
- None in the game tree. Created and destroyed in the same calls, never parented into the DataModel: the per-write probe clones and the S2aTrace folder (clones of Shared and Services plus a MainTrace module).
- Final check: 0 S2 folders in CoreGui; shared.S2aWrite is nil.

ASSETS USED:
- Animations (rbxassetid literals in Assets.Animations): 103975977988011 Crowd_Run, 93891951623458 Crowd_HandWave, 90837841818246 Crowd_Sway, 124452580362960 Rival_Challenge (the FixedLegs clip), 81315086784648 Rival_Spin, 70429632235655 Rival_Dance.
- New sound ids (numbers in Balance.Audio.Sfx): the 23 under decision 1.
- All of them are already in content/assets.json verified, with detail rows, as the Game Master recorded them. There is no new id to record.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau. Unchanged: SCHEMA_VERSION 1, schema-guard hash cde498cc7e4916ab, data store HypeDropPlayer_v1.

FIXES APPLIED:
- Phase 1 #2 is closed by decision 3.
- Phase 1 #3 is reduced to the NOT APPLIED list.
- Phase 1 #5 is recorded in Assets.
- Phase 1 #6 is settled by decisions 5, 9, 10 and 12. The decisions had no UnboxTag Fx or WallCount shot, so none was added.

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  - Each chunk returned the written bytes, newlines, FNV and first and last lines.
  - The tails were also read with script_read: Balance 708-733, Content 1355-1380, Assets 236-274.
  - Final inventory: all 30 scripts equal their expected FNV (these 3 new hashes, and the other 27 unchanged since Phase 1), and all 30 start with --!strict.
- [x] Remote cross-reference (R1): no remote touched; remote-audit 0.
- [x] Purchase-finished handlers are UI-only (R2). ProcessReceipt assignments in place: 1 (MonetizationService untouched, 402cfd3c).
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3). No handler was touched.
- [x] Every DataStore write has a literal pcall( (E4); SCHEMA_VERSION = 1. No DataStore code was touched.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2).
- [x] Instances proved: ReplicatedStorage.Assets.Fx.ScanPlane is a Part (read only). No instance was created.
- [x] get_console_output clean: nothing from this run. The log holds the same older lines from other agents' work as in Phase 1:
  - PreloadAsync callback errors from another chunk
  - "Asset content representation is being generated"
  - the calibration ids 9999999999 and 17669542793
  - SpeechToText 429s
  - the AnimationRigData line
- [x] Local lint: StyLua 2.5.2 --check and Selene 0.29.0, with the drop's stylua.toml and selene.toml, are clean on all 3 files. The patch chunks also parse clean in Selene.
- [x] Fresh-clone values: with Shared cloned nil-parented, Balance, Content and Assets load. Every value of decisions 1-12 read back equal (0 differences). Unchanged neighbours still hold: Anim.MinSpeed 0.59, Set.BossGapSeconds 6, Stage.FirstBoothX nil.
- [x] Static boot trace:
  - The 9 service clones load.
  - Main's 17 checks pass (firstFailure nil); lightFloor is ok.
  - Boot warnings: the 8 unpublished DJ ids, plus two that this run did not cause: Assets.Rigs.Volt and Assets.Crowd.FanRig_A are missing (ISSUES #8).
- [ ] Runtime behaviour: not run here; it waits for PHASE 2b.

GATE PREVIEW:
- The full 30-script tree as Studio holds it now: these 3 files plus the 27 unchanged ones, each hash-equal to Studio.
- It ran with the drop's current content/assets.json, foreman.json, selene.toml and stylua.toml, in a scratch copy, through node T-Interactive/pipeline/foreman.mjs mirror-gate.
- Result: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0, selene 0, stylua 0. MIRROR GATE PASSED.
- Negative control: with 103975977988011 removed from a copy of the manifest, content-lint reports C3 at Assets.luau:52. So the six new literals are checked, and all six are in verified.
- The repo mirror is untouched.

PLAY CHECKS PENDING (PHASE 2b): the Phase 1 list, with these changes.
1. Boot clean: Main warns only about the following. There is no "Balance: Audio.SfxShape" error.
   - the 8 unpublished DJ ids (DJ_Bow, DJ_CrowdPump, DJ_GrooveRm, DJ_HeadBang, DJ_Scratch, DJ_Spin, DJ_VictoryPose, DJ_Wave)
   - the known PlayerData Memory and DropClient PlayerModule lines
   - the Volt and FanRig_A lines, until those rigs are back in Assets (ISSUES #8)
5. Pit bonus: also Fans(name, 100000) -> F + 8 and Fans(name, 1000000) -> F + 10, never above 18.
9. New, Client: SoundService.DropSfx holds 2 Sounds for each of the 54 keys with an id. After the background preload, every Sound reports IsLoaded true, and there is no "Sfx: preload failed" warning.
10. New, Client: the six Meshy ids load in the game.
   - On a clone of each rig (FanRig_A for the crowd keys, Volt for the rival keys), LoadAnimation returns a track whose Length is about 1.583, 2.933, 0.46, 3.458, 4.833 and 10.133 s.
   - With boss1 coming (Track("boss1")), ClientState.halfTime() is true, and AnimSync.speedFor(7, 3.458, 145.13) returns about 0.597 and 14.
Checks 2, 3, 4, 6, 7 and 8 stay as written.

ISSUES (new; Phase 1's #1, #4 and #7 are still open):

#8 [MEDIUM]: VOLT's rig and fan rig A are in Workspace, not in Assets
Location: Workspace.Volt and Workspace.FanRig_A (both Models with an AnimationController and an Animator), plus Workspace.RBX_MICROBONE_NODES. ReplicatedStorage.Assets.Rigs is empty, and Assets.Crowd has no FanRig_A.
Expected: ReplicatedStorage.Assets.Rigs.Volt and ReplicatedStorage.Assets.Crowd.FanRig_A
Actual: both moved into Workspace since Phase 1, most likely by the clip publishing in the Animation Editor.
Impact:
- Main's boot now warns about both.
- In a play session, VOLT shows only his pixel portrait, and the near-tier crowd variant A is skipped.
- Both rigs also stand in the world.
Fix: Game Master or world-builder. Once the clip publishing is done, and before PHASE 2b and the place save, move both rigs back to those paths and remove RBX_MICROBONE_NODES. I did not touch them.

#9 [MEDIUM]: Half time from 145 slows VOLT's entrance clip to 0.6x
Location: Content.Anims Rival_Challenge (b 7) with Balance.Motion.BeatHalveFromBpm 145; FD3.2's timeline
Expected: the wag and the point land inside the entrance (clip from 1.6 s, point at 2.0 s, camera released at 3.0 s, long version 3.6 s).
Actual: the entrance plays on the boss row's clock (145.13 BPM), so half time doubles b to 14. The speed is 0.597x, the point comes 3.0 s after the clip starts, and the clip runs 5.8 s.
Impact: S4 cannot land the point at 2.0 s from a start at 1.6 s, and the wag reads slow.
Fix: architect or Game Master. Options:
- set Rival_Challenge beatsPerLoop to 4 (one Content value): 1.046x on the boss clock, point 1.71 s after the start
- have S4 cue the intro outside half time (a client change)
- accept it
The same half time puts Crowd_HandWave at 0.51x, Crowd_Sway at 0.56x and the grooves at 0.57x on the boss row. That is the designed half time, below MinSpeed 0.59, which AnimSync allows.

#10 [LOW]: Showtime.VenueBuildStyle is not checked at boot
Location: Balance.Showtime.VenueBuildStyle; ServerScriptService.Main checkShowtimeRows
Expected: any value other than Values.VenueBuildPrint or VenueBuildShutter fails in Studio.
Actual: nothing checks it, because this run touched config only.
Impact: a typo would leave Showtime to guess the build style.
Fix: luau-scripter (S3 or S4). Add the check to Main's checkShowtimeRows, and have Showtime fall back to Print.

WAITING ON AIDEN:
- No new gate. The existing studio_ui ask (save the music game place) covers these three writes; until then they live only in the open Team Create session.
- Call 1 stays Aiden's: if he answers A, VenueBuildStyle becomes "Shutter" (one value).

TOTAL: 3 scripts, 2547 lines
READY FOR REVIEW

=== SCRIPTER REPORT ADDENDUM: PHASE 2b-1 (DJ ids, review #1 and #2) ===
Cycle: 2, luau-scripter run S2, PHASE 2b-1 (Edit mode only; no play session started)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351, universe 10772403712; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s2-server-config.md (appended under the Phase 2a addendum)
Mode: B targeted fixes
Task: fill the 8 DJ animation ids in Assets, and apply review round 1 issues #1 (StageService.flushSwaps) and #2 (Main checkShowtimeRows). Content, Balance and every client script were left to run S3.

SCRIPTS MODIFIED:
- ReplicatedStorage.Shared.Config.Assets (ModuleScript, 273 -> 273 lines, 8392 -> 8573 B, a558c91c -> 5dc0b800): the 8 DJ ids and the two comments about them [one chunk, 2 exact replacements]
- ServerScriptService.Services.StageService (ModuleScript, 754 -> 767 lines, 26755 -> 27121 B, a9876f62 -> 14b9d30d): review #1 [one chunk, 1 replacement]
- ServerScriptService.Main (Script, 1295 -> 1306 lines, 42431 -> 42838 B, ea1af9c4 -> 421f4246): review #2, plus the comment at Main:660 [one chunk, 2 replacements]

Write method: the same as in Phase 2a (place assert, live hash checked, exact replacements, result equal to the linted local file), plus a preflight before each Source was set:
- Assets: a nil-parented clone loads.
- StageService: with clones of Shared and Services holding the patched StageService, all 9 services load and flushSwaps() returns 0 before init.
- Main: its 17 boot checks above the Boot marker run against those clones and all pass.

DONE:
1. Assets.Animations, as full rbxassetid literals:
   - DJ_GrooveRm 139859155172750
   - DJ_HeadBang 112380474055226
   - DJ_Scratch 96751543834344
   - DJ_CrowdPump 134387518966883
   - DJ_Wave 75634436329380
   - DJ_Spin 110585907397861
   - DJ_VictoryPose 103092164355296
   - DJ_Bow 76261429708027
   All 8 are in content/assets.json verified, each with a detail row. Assets.Animations now has 26 keys and none is "".
2. Review #1: flushSwaps is the reviewer's replacement block byte for byte.
   - It was taken from the review file by script, and the review's "current code" block matched the live text exactly.
   - Each booth's swap runs pcall(setBackdrop), then pcall(refreshCrowd).
   - A failure warns "StageService: the venue swap on Booth<i> failed: <err>" and is not counted. That booth's SwapBeat still goes back to -1, and the booths after it still swap.
3. Review #2: checkShowtimeRows now ends with the reviewer's block, also taken by script.
   - A Balance.Showtime.VenueBuildStyle other than Content.Values.VenueBuildPrint or VenueBuildShutter returns "Balance.Showtime.VenueBuildStyle must be Print or Shutter", so the boot errors in Studio.
   - The comment at Main:660 now ends ", and a venue build style Showtime knows (Content.Values.VenueBuildPrint or VenueBuildShutter)." It runs over two lines, 660-661.

REMOTES:
- None touched (remote-audit: 6 handlers, 6 callers, 0 findings).

VERIFICATION:
- [x] Read back:
  - Each chunk returned the written bytes, newlines, FNV and first and last lines.
  - script_read covered StageService 617-652, Main 657-709 and Assets 26-60.
  - Inventory: 30 scripts, all 30 with --!strict. My 3 files are at the new hashes; the other 27 are what Studio holds, including S3's files in progress.
- [x] Boot trace against S3's current Balance (c09d7a51) and Content (9b1681f2):
  - The 9 services load.
  - Main's 17 checks pass, with 0 boot warnings: no unpublished animation id is left, and Volt and FanRig_A are back in Assets.
  - lightFloor is ok.
- [x] Negative test: a cloned Balance with VenueBuildStyle "print" makes check 17 return "Balance.Showtime.VenueBuildStyle must be Print or Shutter".
- [x] No handler, remote, purchase or DataStore code was touched (R1-R3, E1-E5). ProcessReceipt assignments: 1.
- [x] Local lint: StyLua 2.5.2 --check and Selene 0.29.0, with the drop's configs, are clean on all 3 files.
- [x] get_console_output: nothing from this run. The newest line, "SignalBehavior is not a valid member of Workspace" from an AssistantCommand, did not come from my chunks; the rest are the older lines already reported.
- [ ] flushSwaps' failure path was not exercised: it needs a broken venue template, so it is reviewed statically only.

GATE PREVIEW:
- The full tree as Studio holds it now: 30 scripts, each hash-equal to Studio.
  - S3's 12 changed files came from S3's own local tree (scratchpad s3/src, read only), whose hashes equal Studio's.
  - My 3 new files, plus the rest unchanged.
- It ran with the drop's current content/assets.json, foreman.json, selene.toml and stylua.toml, through node T-Interactive/pipeline/foreman.mjs mirror-gate.
- Result: remote-audit 0, exploit-lint 0, content-lint 0 (the 8 new DJ literals are in verified), schema-guard 0, selene 0, stylua 0. MIRROR GATE PASSED.
- The repo mirror is untouched.

PLAY CHECKS PENDING (PHASE 2b-2), changes to the 2a list:
1. Boot clean: no animation warning at all now, and no Volt or FanRig_A line.
10. Also the 8 DJ ids: each loads on the player's R15 character (or a clone of it), with a Length that matches the Game Master's recorded clip lengths.

ISSUES (new):
#11 [LOW]: Three comments still say the DJ ids are ""
Location:
- ReplicatedStorage.Shared.Config.Content:876 ("Its id is "" until it is authored and published")
- Content:885 ("ids "" until published")
- StarterPlayer.StarterPlayerScripts.Client.AnimSync:21 ("A key whose id is "" (DJ_GrooveRm today)")
These line numbers are in S3's current copies.
Expected: comments that match Assets.   Actual: stale since this write.
Impact: none; comments only.
Fix: luau-scripter run S3, which owns Content and the client in this window: drop those clauses.

Note for S3: Assets, StageService and Main are now 5dc0b800, 14b9d30d and 421f4246. A hash-checked write that still expects the old hashes will refuse, as it should.

WAITING ON AIDEN:
- No new gate. The existing studio_ui ask (save the place) covers these writes.

TOTAL: 3 scripts, 2346 lines
READY FOR REVIEW

=== SCRIPTER REPORT ADDENDUM: PHASE 2b-2 (play checks) ===
Cycle: 2, luau-scripter run S2, PHASE 2b-2 (one play session; no script edits)
Studio: 418ef6e9-9fe2-4bf4-9a2d-2ffc38206ecb (place "music game", placeId 106505494394351, universe 10772403712; Team Create)
Report path: T-Interactive/games/drop/reports/c2/luau-scripter-s2-server-config.md (appended under the Phase 2b-1 addendum)
Mode: verification (play checks 1-10 from the earlier addenda, plus the Game Master's limb-side check)
Task: run the PLAY CHECKS PENDING list and the published-clip checks in one play session, then stop it.

SESSION:
- One play session, about 12 minutes (44,514 server Heartbeat frames), then stopped. get_studio_state shows Edit.
- Player Partydude896 on Booth4. PlayerData ran in its Memory mode (nothing persists).
- Everything was driven through ServerStorage.DevHooks on the server and through the real remotes from the client (Venue_Book, Gear_Buy). No keyboard or mouse input was used, so the display state did not matter.
- Evidence came from two recorders, both removed before the stop, as were the local check rigs:
  - Server: a Heartbeat monitor that logged every change, with its frame number, of:
    - the ReplicatedStorage set attributes;
    - Booth4's Venue, SwapBeat, FansVisible, BossWins and Backdrop VenueId;
    - the player's VenueIndex, LevelCap, BossClears, Fans and VenueReady.
  - Client: a recorder on every DropSfx Sound (Played, Stopped, Ended, with Volume, TimePosition and speed) and on Ui_Notify.
- After the stop, the Edit place is unchanged:
  - 30 scripts, 842,574 B; Assets 5dc0b800, StageService 14b9d30d, Main 421f4246.
  - Workspace holds Map, Terrain and Camera; ServerStorage holds RBX_ANIMSAVES, Templates and AuthoringRigs.
  - Nothing was saved or published.

RESULTS (all PASS):
1. Boot clean.
   - The console for the whole session holds only two lines, both known: "PlayerData: mode Memory (in-memory store, Studio only; nothing persists)" and "DropClient: PlayerScripts.PlayerModule has not arrived after 10 s; ...".
   - There is no error, no Main warning (no animation line, no Volt or FanRig_A line) and no Balance SfxShape error.
   - S3's live client hooks raised nothing in 12 minutes.
   - DevHooks: AssetAudit "ok" with warnings [] (mapBaseParts 340, mapMeshParts 91, mapLightsEnabled 20); MathCheck "ok 213"; LightFloor "ok".
2. Gap lengths, measured as TrackStartTime minus the server time in the frame SetState turned "Gap":

   | Transition | Expected | Measured |
   |---|---|---|
   | warmup -> groove, natural end (set to set) | 3 s | 2.983 s |
   | Track("neon") after a GearUnbox flourish | 3 s | 3.000 s |
   | Track("bounce") after Showtime VenueUnlock | 10 s | 10.000 s |
   | Track("warmup") after Showtime BossVictory long | 10 s | 10.000 s |
   | Track("groove") after Showtime TierUp (a flourish) | 3 s | 3.000 s |
   | Track("boss1") from a set row (two runs) | 6 s | 6.000 s, 5.984 s |
   | boss1 natural end into a set row: won / lost | 8 s | 7.984 s / 7.985 s |
   | Natural end that lands a swap | 10 s | 9.984 s |
   | Natural end that lands a swap before the rotation's boss row | 10 s | 9.985 s |
   | Track() end that lands a swap | 10 s | 10.000 s |
   | Track() end under Showcase (the swap is dropped) | 3 s | 2.984 s |
   | Track() end after a Rejoin dropped the pending swap | 3 s | 3.000 s |

3. Deferred swap.
   - Club booked mid-bounce through Venue_Book (frame 20629): VenueIndex 2, LevelCap 10, Booth4 Venue 2, and SwapBeat 125 (TrackLengthBeats 124 + 1). The Backdrop stays "garage".
   - Bounce's natural end (frame 22854), all in that one frame:
     - Backdrop "club"
     - SwapBeat -1
     - FansVisible 10 -> 14 (the Club's pitBase 8, + 2 for 4 gear levels, + a bonus of 4)
     - SetState "Gap", with a 9.984 s Gap
   - Festival booked mid-warmup: SwapBeat 113 (112 + 1). It landed at warmup's natural end (frame 27523), in the frame the rotation's boss Gap began.
   - Book in a Gap:
     - Track("neon") opened a 2.984 s Gap (frame 32001).
     - The client booked the Stadium 3 frames later (frame 32004): Venue 4, LevelCap 20, and SwapBeat 129, which is the coming track's 128 + 1.
     - Track("bounce"), called once neon played, landed it in that call's endTrack frame (32962): SwapBeat -1, Gap 10.000 s.
   - Book, then Rejoin:
     - Space booked: SwapBeat 125.
     - The leave reset Booth4: owner 0, BossWins 0, SwapBeat -1, garage.
     - The join landed "space" at once, with BossWins 1, FansVisible 18 and VenueIndex 5.
     - The next track end landed nothing (a 3.000 s Gap).
   - dev Venue(name, 3): the Festival backdrop at once, in the same frame; SwapBeat -1; LevelCap 15.
   - Showcase(true): all 8 booths show "space" with 11 gear.
     - A booking under it (SwapBeat 113) was dropped by the next flush: SwapBeat -1, backdrop unchanged, a plain 2.984 s Gap.
     - Showcase(false): the booked Stadium at once; the other 7 booths go back to empty Garages.
4. BossWins.
   - New profile: Booth4 BossWins 0, and the 7 other booths 0.
   - boss1 with AutoGroove, to its natural end: BossClears 0 -> 1 and BossWins 0 -> 1 in frame 14983, the frame SetState turned "Gap".
   - A loss with no taps changed neither.
   - Rejoin: 0 on the empty booth, then 1 at the join. That jump is the lifetime count, not a win (review #5's case).
5. Pit bonus. Garage, no gear (pitBase 4):

   | Lifetime Fans | FansVisible |
   |---|---|
   | 99 | 4 |
   | 100, 150, 999 | 6 |
   | 1,000 | 8 |
   | 10,000 and 99,999 | 10 |
   | 100,000 | 12 |
   | 1,000,000 | 14 |

   With gear at the Festival, the Stadium (15 + 4 + 8 = 27) and the Space Stage, it holds at 18 and never goes above.
6. DevHooks Showtime.
   - Refusals, none of which set DevShowtime:
     - "Nope" -> "no moment"
     - ("TierUp", "huge") -> "bad arguments"
     - (name, 5) -> "bad arguments"
     - ("ghost", "TierUp") -> "no player"
   - Accepted requests (<n> counts across all of them):

     | Request | Reply | DevShowtime | Next Gap |
     |---|---|---|---|
     | GearUnbox | "ok GearUnbox" | GearUnbox\|auto\|1 | no long Gap |
     | VenueUnlock | ok | VenueUnlock\|auto\|2 | 10 s |
     | BossVictory long | ok | BossVictory\|long\|3 | 10 s |
     | TierUp | ok | TierUp\|auto\|4 | no long Gap |

7. No regression.
   - First Light Bar, bought through Gear_Buy(1): SpawnBeat 72, a bar line (72 mod 4 = 0) and the next downbeat, 1.37 s after the purchase.
   - It landed (SpawnBeat -1) 0.81 s after its beat (Stage.GearDropSeconds 0.8). In that moment the client got GearLanded (a = 1) and played GearTest_lightbars and GearCable.
   - The Speaker Stack, bought 0.17 s before the same downbeat, landed with it.
   - Showcase on and off work, as described under check 3.
8. Music, per row. In every sample, DropMusic.SoundId was the row's id, with IsLoaded and IsPlaying true. TimePosition minus (audioOffset + elapsed), against a limit of 0.12 s:

   | Row | Three samples (s) |
   |---|---|
   | warmup | -0.004, +0.005, +0.007 |
   | groove | -0.023, -0.006, -0.002 |
   | neon | -0.009, -0.022, -0.013 |
   | bounce | -0.044 (just after the start), -0.001, -0.012 |
   | boss1 | -0.026, -0.004, -0.009 |

9. Sfx.
   - DropSfx holds 108 Sounds: 2 for each of the 54 keys with an id, none for the 4 silent keys. All 108 are IsLoaded, with no preload warning.
   - SfxShape is applied:
     - CountTick plays at Volume 1.500, with no pitch jitter, on the 3 count-in beats of every Gap (0.500 s apart at 120 BPM, 0.414 s at 145.13). The boss Gap adds BossToms on -2 and -1.
     - GearTest_speakers plays at 1.500. GearTest_lightbars and GearTest_sparks, which have no row, play at 1.000.
     - GearTest_fireworks was Played, then Stopped 4.030 s later (stopAfter 4 at speed 0.995), well before the end of its 5.32 s file.
     - MusicSync's crowd bed plays at 0.2400 = 0.25 x 0.6 (the Garage) x 0.8 (the sfx step) x 2.
   - Not observable live:
     - The startAt rows (WallGlitch, SpotSweep) and the other Showtime-only keys play only in run S4's moments.
     - CrowdAww plays only on a BossLost message, which RhythmService sends from MIN_BOSS_RESULT_HITS boss hits, so a loss with no taps sends none. It goes through the same Sfx.play path as the rows above.
   - The five replacement sounds played in the game:
     - BossRewind, in the boss Gap.
     - Riser, 1.618 s before the drop's downbeat.
     - HushKick, and DropHit with CrowdRoar on the downbeat.
     - Listening note: the 2.01 s Riser runs 0.39 s past the downbeat.
10. Clip ids.
    - On local clones of FanRig_A and Volt, every Length equals the recorded length: Crowd_Run 1.583, Crowd_HandWave 2.933, Crowd_Sway 0.460, Rival_Challenge 3.458, Rival_Spin 4.833, Rival_Dance 10.133 s.
    - On a local clone of your R15 character, every Length and loop flag equals the record:
      - DJ_GrooveRm and DJ_HeadBang: 1.000 s, looped.
      - DJ_Scratch: 1.000 s, one-shot.
      - DJ_CrowdPump, DJ_Wave, DJ_Spin, DJ_VictoryPose, DJ_Bow: 2.000 s each, one-shots.

Game Master check, limb sides (world/p3-play-check-published.luau's method: the real Animator, every Heartbeat over one full pass): PASS.
- All six clips: 0 leg, shoulder, hand or foot side swaps, and 0 toe-backward frames.
- Lowest head-forward cosine: Crowd_Run 0.87, Crowd_HandWave 0.83, Crowd_Sway 0.99, Rival_Challenge 0.72, Rival_Spin 0.59, Rival_Dance 0.91. All are forward, and they match world-builder's Edit figures.

S3's hooks, seen in passing and not judged:
- CountTick on every count-in.
- VenueDoors (the Moving Day fallback) at each landed swap.
- BossRewind and BossToms in the boss Gaps.
- HologramShimmer on purchases.
- The VenueBooked, ShoutVenue, GlowUnlocked and VenueReady notes.
None of them raised an error.

OBSERVATIONS (no failure):
- Dev-only edge: Track() called during a boss row's Gap ended that row before it played, and the 8 s after-boss Gap followed (7.985 s). No boss result was sent. The review already describes this DevHooks behaviour.
- My own sequencing slip: the first "book in a Gap" attempt fired at a natural track end while the profile still had 25,000 Fans. The server refused it silently, as it should (VenueReady false), and the retry above passed.

FIXES APPLIED:
- N/A (no script was edited in this phase).

ISSUES:
- None new. Still open from earlier phases: #1, #4, #7 and #11, and the review's #3-#6, which are routed to S3, S4 and the architect.

WAITING ON AIDEN:
- No new gate. The existing studio_ui ask (save the place) still covers all S2 writes.

PLAY SESSION STOPPED: yes (get_studio_state: Edit)
READY FOR REVIEW
