=== SCRIPTER REPORT ===
Cycle: 1 (HYPE DROP Phase 0: code and world build; scripter run 1 of 4)
Studio: 8bd24564-0554-4884-ac3a-dc94a1856842 (place "music game", placeId 106505494394351)
Report path: T-Interactive/games/drop/reports/phase0/luau-scripter-1-shared-core.md
Architecture: T-Interactive/games/drop/architecture.md (revision 2), amended by reports/06-roblox-architect-rev3-production-plan.md (revision 3) and reports/09-roblox-architect-rev3.1-fit.md (revision 3.1); an RB block beats rev 3, rev 3 beats rev 2
Mode: A full build (the Game Master's "Mode create"; run 1 of 4: the shared modules and the server foundation on an empty script tree)
Task: The 7 remotes, the 4 Config modules (Balance, Content, Products, Assets), RhythmMath with selfTest, DayMath, and the PlayerSchema, RateLimiter, PlayerData and Analytics services, complete to the spec for runs 2-4.

SCRIPTS CREATED:
- ReplicatedStorage.Shared.Config.Balance (ModuleScript, 474 lines) — every tunable: all 236 keys the rev 2, rev 3 A5 and rev 3.1 Config tables name (Motion.BeatHalveAboveBpm renamed Motion.BeatHalveFromBpm = 150; Data.StoreName = "HypeDropPlayer_v1"), plus 31 keys that turn values the spec states in prose into config (listed under API FOR LATER RUNS); 29 sections, 267 keys, deep-frozen
- ReplicatedStorage.Shared.Config.Content (ModuleScript, 1077 lines) — every Content table (Palette, Tracks with soundId 0, Rivals with rigKey "Volt" and clips, Gear with the rev 3 part counts, Venues with crowdRows/pulseParts/crowdBedMult, ComboTiers, Glows, StreakDays, Settings, Boosts, Messages), Content.Anims per rev 3 E3 plus the DJ_GrooveRm row, the shared names (Values, GearEffects, Attributes, Tags, RemoteNames, TutorialSteps, Copy) and id/index maps; checks its own cross-references at load
- ReplicatedStorage.Shared.Config.Products (ModuleScript, 113 lines) — 2 passes and 2 dev products with no id fields (pricing gate #5), isRealId, and the id/key lookups that skip id-less rows (so every row stays hidden until a real id arrives)
- ReplicatedStorage.Shared.Config.Assets (ModuleScript, 224 lines) — the 12 published animation ids, DJ_GrooveRm = "", the 8 impostor image ids (all full "rbxassetid://" literals in content/assets.json verified), the RB13 Sockets, NeonParts, and the names and property rules Main's boot asserts need
- ReplicatedStorage.Shared.RhythmMath (ModuleScript, 666 lines) — the pure timing, judgement, combo, gear, pay, meter, drop, headline, boss, venue, calibration, fan-mail and number-format maths both sides run, and selfTest() (213 cases)
- ReplicatedStorage.Shared.DayMath (ModuleScript, 15 lines) — the Giant Pumpkin module, byte for byte (utcDay)
- ServerScriptService.Services.PlayerSchema (ModuleScript, 109 lines) — SCHEMA_VERSION = 1, DEFAULTS per Player Data A:830-852, MIGRATIONS = {}, export type Profile; requires nothing (foreman.json's dataSchemaFile)
- ServerScriptService.Services.RateLimiter (ModuleScript, 37 lines) — the Giant Pumpkin module, byte for byte (allow, clear)
- ServerScriptService.Services.PlayerData (ModuleScript, 1620 lines) — the Giant Pumpkin port with HYPE DROP's field lists: session lock, withRetry with pcall on every UpdateAsync, autosave, BindToClose, Studio Memory store, migrations, reconcile (now also keeps venue, glow and settings inside their Content rows), saveNow, waitForWritable, today, dev ops; a Studio session never fails (Offline on DEFAULTS, DataState Ready, DataSaving false)
- ServerScriptService.Services.Analytics (ModuleScript, 386 lines) — the Giant Pumpkin port: funnel steps 1-7, Cheers and Fans economy events (Hit and Passive summed and flushed once a minute and on leave), the 6 custom events with a venue breakdown, the Studio ring buffer and dev "Log"

SCRIPTS MODIFIED:
- None

REMOTES:
- Rhythm_TapBatch (RemoteEvent, client->server, payload: taps {number}, 1..Balance.Rhythm.MaxTapsPerBatch client GetServerTimeNow() times) fired by StarterPlayer.StarterPlayerScripts.Client.BeatInput (run 3, not written yet), handled by ServerScriptService.Services.RhythmService (run 2, not written yet)
- Gear_Buy (RemoteEvent, client->server, payload: gearIndex number 1..#Content.Gear) fired by Client.HoloShop and Client.Panels (runs 3-4), handled by ServerScriptService.Services.ProgressionService (run 2)
- Venue_Book (RemoteEvent, client->server, payload: none) fired by Client.Panels (run 3), handled by ServerScriptService.Services.ProgressionService (run 2)
- Settings_Set (RemoteEvent, client->server, payload: settingIndex number 1..#Content.Settings, valueIndex number row.min..row.max) fired by Client.Panels (run 3), handled by ServerScriptService.Services.ProgressionService (run 2)
- Style_SelectGlow (RemoteEvent, client->server, payload: glowIndex number 1..#Content.Glows) fired by Client.Panels (run 3), handled by ServerScriptService.Services.ProgressionService (run 2)
- Boost_Use (RemoteEvent, client->server, payload: boostIndex number 1..#Content.Boosts) fired by Client.Hud BoostBar (run 3), handled by ServerScriptService.Services.ProgressionService (run 2)
- Ui_Notify (RemoteEvent, server->client, payload: messageIndex number, a number?, b number?, c number?, displayName string?) fired by ServerScriptService.Services.PlayerData (NotSaved, this run) and the run 2 services, handled by StarterPlayer.StarterPlayerScripts.Client.Notify (run 3)
No handler and no client caller exists yet, so remote-audit has nothing to pair (0 findings in the gate preview). Each remote has its own Balance.RemoteCooldowns row.

INTERFACE CONTRACT:
- N/A (mode A; the contract for runs 2-4 is the API FOR LATER RUNS section below)

INSTANCES CREATED:
- ReplicatedStorage.Remotes (Folder) — the remotes folder, made at edit time
- ReplicatedStorage.Remotes.Rhythm_TapBatch, .Gear_Buy, .Venue_Book, .Settings_Set, .Style_SelectGlow, .Boost_Use, .Ui_Notify (RemoteEvent x7) — the architecture's 7 remotes (A:227-228)
- ReplicatedStorage.Shared (Folder), ReplicatedStorage.Shared.Config (Folder) — homes of the shared modules
- ServerScriptService.Services (Folder) — home of the service modules

ASSETS USED:
- rbxassetid://118495303063109 — Crowd_Groove (Assets.Animations)
- rbxassetid://113694513312937 — Crowd_Dance (Assets.Animations)
- rbxassetid://139693873646257 — Crowd_Cheer (Assets.Animations)
- rbxassetid://117994724084245 — Crowd_FistPump (Assets.Animations)
- rbxassetid://78709597426690 — Crowd_Jump (Assets.Animations)
- rbxassetid://128169389493795 — Rival_Groove (Assets.Animations)
- rbxassetid://74923014671643 — Rival_Wave (Assets.Animations)
- rbxassetid://95379079645577 — Rival_Bow (Assets.Animations)
- rbxassetid://70952347430168 — DJ_Groove (Assets.Animations)
- rbxassetid://71846183578902 — DJ_ArmsUp (Assets.Animations)
- rbxassetid://140708412138666 — DJ_Point (Assets.Animations)
- rbxassetid://122484338904505 — DJ_Hush (Assets.Animations)
- rbxassetid://78689112652971 / 92155984319482 / 98616445444543 / 135679424270108 — ImpostorA..D_Sway (Assets.Images)
- rbxassetid://123308918488630 / 70584767813084 / 136454173021619 / 107481772166763 — ImpostorA..D_Up (Assets.Images)
All 20 are already in T-Interactive/games/drop/content/assets.json verified (checked id by id); no new id needs recording. Built-in rbxasset:// paths (BeatClick sound, the three font families) need no entry.

SCHEMA MODULE: src-mirror/ServerScriptService/Services/PlayerSchema.luau

FIXES APPLIED:
- N/A

VERIFICATION:
- [x] Every script read back after writing; line counts match; --!strict on line 1
  Each Source's byte length, newline count and FNV-1a hash, computed in Studio, equal the local StyLua-formatted, Selene-clean file: Balance 17243 B / 474 / ea21458f; Content 30421 / 1077 / 569d932f; Products 4379 / 113 / 7deb48f6; Assets 6636 / 224 / dd07ca92; RhythmMath 25288 / 666 / 0bb00691; DayMath 495 / 15 / 80b8b7e3; PlayerSchema 3329 / 109 / 30860893; RateLimiter 1124 / 37 / 8ad64918; Analytics 11878 / 386 / 23257df7; PlayerData 54026 / 1620 / 677e66b3 (written in 3 chunks, each prefix hash-checked before the next append). Tails of PlayerData and RhythmMath read with script_read. All 10 start "--!strict"; they are the only 10 scripts in the place.
- [x] Remote cross-reference: every client fire has a server handler with the same payload; every handler has a caller (R1)
  No handler or caller exists in this run (handlers are run 2's, callers run 3's); remote-audit preview: 0 handlers, 0 callers, 0 findings. The payload shapes runs 2 and 3 must share are under REMOTES and in the API section.
- [x] Purchase-finished handlers are UI-only (R2); ProcessReceipt assignments in place: 0
  script_grep "ProcessReceipt%s*=" finds nothing; no client code exists yet. Products rows carry no ids, so nothing can be prompted.
- [x] Every handler: RateLimiter, typeof, range, existence, state (E5, R3)
  No handlers in this run. ServerScriptService.Services.RateLimiter exists (E5's token) with a Balance.RemoteCooldowns row for each of the 7 remotes; RateLimiter tested on a copy: first call true, immediate repeat false, another key true, true again after clear.
- [x] Every DataStore write has a literal pcall( in its own statement, with retry (E4); SCHEMA_VERSION = 1
  Every UpdateAsync/GetAsync is pcall(store.X, store, ...) inside withRetry or a guarded best-effort call; the store resolves lazily on the first load (never at module scope); exploit-lint preview 0 findings.
- [x] No magic numbers outside Balance; no loadstring (E3); no permission flag false (E2)
  script_grep: no loadstring, TODO, global wait(, spawn( or delay( (the wait( hits are RunService.Heartbeat:Wait()). The only literals left are calendar/unit facts (60 s, 3600 s, 1000 ms, 86400 s), rounding halves and selfTest inputs.
- [x] Instances proved with search_game_tree / inspect_instance
  search_game_tree shows ReplicatedStorage.Remotes with the 7 RemoteEvents, ReplicatedStorage.Shared (DayMath, RhythmMath, Config: Balance, Content, Products, Assets) and ServerScriptService.Services (PlayerSchema, RateLimiter, Analytics, PlayerData), all ModuleScripts.
- [x] get_console_output clean (or: <n> lines, listed under ISSUES)
  No error from these writes. The only lines from these modules are the expected warnings of the Edit-mode harness below ("PlayerData: ... HarnessDj ...": one Offline notice and the 8 deliberate refusals, one of them the "boom" mutator). The many "ContentId ... being generated" lines, the ClubDanceTiles MaterialVariant NetFail and the "cannot read 'Technology'" line come from world-builder's concurrent work, not from any script.
- [x] Completion check: one execute_luau (Edit) required all 10 modules and returned "ok" (each returned a frozen table).
- [x] RhythmMath.selfTest() in Studio: "ok 213" (213 passed, no failure). Samples: formatNumber(1234567) = "1.2M", gearCost(lightbars, 4) = 327.
- [x] Balance against the spec: all 237 keys extracted from A:636-693, rev 3 A5 and rev 3.1 lines 384-395 checked in the live module; the only one absent is Motion.BeatHalveAboveBpm, which rev 3 A1 #14 renamed (Motion.BeatHalveFromBpm = 150 is present).
- [x] Content in Studio: 5 tracks, 11 gear, 5 venues, 7 glows, 8 settings, 2 boosts, 17 messages, 13 anims, 1 rival, 39 Audio.Sfx keys; every Anims row has an Assets.Animations entry (only DJ_GrooveRm is ""); 0 real product or pass ids; emoji glyphs survive the write.
- [x] PlayerData, RateLimiter and Analytics exercised on copies parented to nil (the place untouched; init never called, so no ServerStorage attribute or connection was made): a Studio load whose store is unusable returns "Offline", markReady sets DataState "Ready", DataSaving false and canWrite true; a valid update commits; fractional, negative, NaN, venue 0, venue 6, unknown glow, audioOffset 42 and a throwing mutator are all refused and leave the profile unchanged; saveNow on an Offline session returns false (nothing written); release clears the session. Analytics logs Drop, the Gear sink, Fans Drop, the FirstHit step and VenueReady (venue "club") at once, ignores a sink used as a source, a non-Fans source and an unknown event, and logs the summed Hit (3.5) and Passive (5) only at the flush.
- [x] Foreman gate preview: node T-Interactive/pipeline/foreman.mjs mirror-gate on a scratch folder holding these exact 10 files (hashes equal to Studio) plus copies of foreman.json, selene.toml, stylua.toml and content/assets.json: remote-audit 0, exploit-lint 0, content-lint 0, schema-guard 0 (version 1, no previous snapshot), selene 0, stylua 0; MIRROR GATE PASSED. The real mirror and gate are the Game Master's step; nothing was written to games/drop/src-mirror.

ISSUES:
#1 [MEDIUM]: Balance.Camera.Fov starts at 50, not revision 2's 45
Location: ReplicatedStorage.Shared.Config.Balance, Camera.Fov
Expected: the Fov world-builder settles on in its F10 / RB11 CameraPoint tune   Actual: 50, RB11's computed tune start (FD1 shows 45 with the original CameraPoint puts the DJ torso at 0.62-0.69, outside the 0.45-0.62 box; y 11 at Fov 50 passes all six criteria)
Impact: if world-builder tunes the CameraPoints for another Fov, the booth view frames wrong until Balance matches
Fix: luau-scripter — set Balance.Camera.Fov to the value world-builder's tune reports (one-line edit); architect/Game Master confirm 50 if world-builder keeps the start point

#2 [LOW]: Content.Anims beats per loop are partly unmeasured; two differ from E3's first guess
Location: ReplicatedStorage.Shared.Config.Content, Anims
Expected: AnimProbe-measured beatsPerLoop and hitSeconds for every row (E3: "b is a first guess until AnimProbe measures it")   Actual: Crowd_Groove 12 (the pilot's measurement, reports/07 finding 13; E3 guessed 4) and Crowd_Cheer 2 (measured); Rival_Groove 12 (the same Meshy 65 action at the same 6.17 s, inferred, not measured); Crowd_Dance 4, Crowd_FistPump 2 and the DJ clips 2 are E3's values; the "—" rows (Rival_Wave, Rival_Bow, DJ_Hush) carry 1 so A3 #8 (beatsPerLoop >= 1) holds; Crowd_Jump hitSeconds 0 (its landing is not measured)
Impact: a wrong b makes that clip dance off the beat (cosmetic); with E3's 4, Crowd_Groove would dip 1.5 times per beat
Fix: luau-scripter (run 4, AnimSync) — run AnimProbe on Rival_Groove, Crowd_Dance, Crowd_FistPump and Crowd_Jump and update the rows

#3 [LOW]: Content.Anims rows carry one field beyond E3's shape, rmDamped
Location: ReplicatedStorage.Shared.Config.Content, Anims
Expected: E3's {key, beatsPerLoop, hitSeconds, looped, priority, rmKey}   Actual: the same plus rmDamped (true = play rmKey at Balance.Anim.RmWeight)
Impact: none; without it E3/E6 ("loops at weight 0.5", "Dance becomes Groove") and reports/10 line 110 (DJ_GrooveRm at weight 1) contradict each other for AnimSync
Fix: architect — accept the field into E3, or name another encoding; AnimSync (run 4) reads rmKey and rmDamped

#4 [LOW]: Spec gaps filled with derived values
Location: Content.Venues newGearText; Content.Copy; Content.Messages DropPayout and RequestTrack; Products blurbs
Expected: values from the spec   Actual: newGearText is derived from the gear venueMin column ("New: Laser Rig, LED Wall, Mirror Ball"); Copy holds the UI Brief's quoted strings under keys of my naming; DropPayout's text is a one-line fallback ("+{a} 👏 +{b} 👥"), the card lines are Copy.PayoutCheers/PayoutFans/PerfectDrop; RequestTrack keeps the spec's literal "×1.5", which must change with Economy.RequestTrackMult; the four Store blurbs are new player-facing copy
Impact: wording only
Fix: ui-designer / architect — edit the rows if the wording should differ; no code depends on the exact words

WAITING ON AIDEN:
- pricing: already open as gate #5 (do not duplicate): create and price the 2 passes (DoubleCheers, VipBooth) and 2 developer products (HypeShot, CrowdPush) and send the 4 ids. Until then every Products row ships without an id and stays hidden (no prompt, no Price_ attribute, no Store row).
- studio_ui: already open as gate #4 (do not duplicate): Studio access to API services. PlayerData does not depend on it: Studio defaults to the Memory store, and a Studio session whose store fails plays Offline (DataState Ready, DataSaving false).

API FOR LATER RUNS:

Paths (every module is a ModuleScript that returns a frozen table; require these exact paths):
- ReplicatedStorage.Shared.Config.Balance, .Content, .Products, .Assets
- ReplicatedStorage.Shared.RhythmMath, ReplicatedStorage.Shared.DayMath
- ServerScriptService.Services.PlayerSchema, .RateLimiter, .PlayerData, .Analytics
- ReplicatedStorage.Remotes: Rhythm_TapBatch, Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use, Ui_Notify (RemoteEvents; Content.RemoteNames lists them)

Remote payloads (one shape each; server handlers fail silently, first call RateLimiter.allow(player, "<RemoteName>")):
- Rhythm_TapBatch C->S (taps: {number}): read with ipairs up to Balance.Rhythm.MaxTapsPerBatch; each a finite client workspace:GetServerTimeNow() time; server checks per A:604.
- Gear_Buy C->S (gearIndex: number): integer 1..#Content.Gear.
- Venue_Book C->S (): no payload.
- Settings_Set C->S (settingIndex: number, valueIndex: number): integers; Content.Settings[settingIndex].min <= valueIndex <= .max.
- Style_SelectGlow C->S (glowIndex: number): integer 1..#Content.Glows.
- Boost_Use C->S (boostIndex: number): integer 1..#Content.Boosts.
- Ui_Notify S->C (messageIndex: number, a: number?, b: number?, c: number?, displayName: string?): messageIndex = Content.MessageIndex[id]. {a} {b} {c} are number slots; a named placeholder takes the next free number slot in reading order and carries a content index ({gear} Gear, {venue} Venues, {rival} Rivals, {glow} Glows, {track} Tracks, {product} Products.DevProducts for PurchaseThanks or Products.Passes for PassActive); {name} is displayName (shouts only). Per message: NotSaved none; StageFull none; GearLanded a=gear; DropPayout a=Cheers b=Fans c=1 Perfect Drop else 0 (payout card, not a toast); VenueReady a=venue; VenueBooked a=venue; ShoutVenue a=venue + displayName; HeadlineBonus a=Cheers b=Fans; BossCleared a=Cheers b=Fans c=rival; BossLost a=rival; ShoutBoss a=DJ count b=rival; FanMail a=Cheers; StreakDay a=day b=Cheers; GlowUnlocked a=glow; RequestTrack a=track; PurchaseThanks a=dev product; PassActive a=pass.

Attributes published by this run:
- Player DataState (string): Content.Values.DataLoading "Loading" | DataReady "Ready" | DataUnsaved "Unsaved". Writer PlayerData (load sets Loading; markReady sets Ready or Unsaved; a live lost lock sets Unsaved).
- Player DataSaving (boolean): true while this session's saves reach a store (the Studio Memory store counts); false for a Studio Offline session, after a lost lock, and on an Unsaved session. Writer PlayerData (markReady, lost lock).
- ServerStorage PlayerDataMode (string "Memory" | "DataStore"): written by PlayerData.init.
- Studio-only ServerStorage inputs PlayerData reads: DevDataMode ("Store" opens HypeDropPlayer_v1_Studio_<tag>), DevStoreTag, DevSeedJson, DevDayOffset (whole days added to today()), DevLiveFailures (true = Studio fails a load like a live server, for data drills).
- Every other attribute name is a constant in Content.Attributes (below); writers are run 2's.

Config tables:
- Balance (types Balance.Window {perfect, good}, Balance.MotionToken {seconds, style, direction}, Balance.Balance). Sections and keys (+ = beyond the spec tables):
  RemoteCooldowns: Default, Rhythm_TapBatch, Gear_Buy, Venue_Book, Settings_Set, Style_SelectGlow, Boost_Use
  Data: StoreName "HypeDropPlayer_v1", StudioStoreSuffix, RetryAttempts, RetryBaseSeconds, BudgetWaitSeconds, AutosaveSeconds, +EconomyRetrySeconds (15, port), CloseBudgetSeconds, LockStaleSeconds, LockWaitSeconds, LockPollSeconds, SaveNowWaitSeconds
  Dev: StudioDataMode "Memory", StudioStoreTag "hd1", +StudioLoadBudgetSeconds (8), +SlotWindowFraction (0.5, DevWindow "slot")
  Rhythm: Windows {Easy {0.1, 0.18}, Normal {0.07, 0.15}}, BatchSeconds, MaxTapsPerBatch, MaxTapAgeSeconds, FutureToleranceSeconds, MaxTapsPerSecond, ComboGraceBeats, ScoreLagBeats, ActiveWindowSeconds
  Meter: Max, PerPerfect, PerGood, LossPerMiss, FirstDropMult, MaxGainMult, BarBeats, RiserBeats, DropBeats, MaxDropBeats, MinGapBeats, CarryStartBeat, DropBaseMult, DropBurstHits, PerfectDropBurstMult
  Hush: Seconds, MusicVolume, LightFraction, SpotBrightness, DimSeconds
  Fans: PerDrop, PerDropHit, PerHeadline
  Headline: BaseTarget, PerPlayerTarget, PhraseBeats, CountdownBeats, Beats, MinBeats, CarryStartBeat, MusicDropWindowBeats, Mult, MinHits, BonusHits, CoopStep, CoopMax
  Economy: BaseCheersPerHit, PerfectMult, GoodMult, MaxStackMult, DoubleCheersMult, RequestTrackMult, CheersCap (1e15)
  Set: GapSeconds, BossGapSeconds, BossEveryTracks, MaxLengthBeats
  Boss: TugSpanHits, IntroSeconds, +ViewAmbient "#8A7CB0", +ViewLightColor "#F2EEFF", +ViewLightDirection {-0.3, -1, -0.6} (rev 3 D5 RivalView)
  FanMail: MinAwaySeconds, CapSeconds, OfflineFraction, BeatsPerHour
  Boosts: CrowdPushFraction
  Stage: BoothCount, FirstBoothX, BoothSpacing, DeckTopY, RootHeightOffset, RingHeightOffset, AssignOrder {4,5,3,6,2,7,1,8}, FansMax, LevelsPerFan, +VenuePivotZ (-42), GearDropStuds, GearDropSeconds, CableTopMinY, CableRiseStuds, HungGear {"jumbotrons", "fireworks"}
  Camera: Fov (50, see ISSUES #1), WideFov, PunchFovDelta, PunchInSeconds, PunchOutSeconds, ShakeStuds, ShakeSeconds, WideShotBeats, IntroSeconds, IntroBackStuds, MovingDaySeconds, +RmFadeSeconds (0.3), +RmOverlayTransparency (0.5), UseOrthographic
  Fx: QualityLowMax, QualityHighMin, ScaleLow, ScaleMid, ScaleHigh, MaxFlashHz, MaxSweepHz, MaxBurstParticles, NeighbourBoothsMid, TasteBeats, MaxLightsLow, MaxLightsMid, MaxLightsHigh, LevelTierAt {1,5,10,15,20}, BloomIntensity, BloomIntensityLow, HologramTransparency, HologramMaterial "ForceField", HologramFallbackTransparency, HoloFloatStuds, EmissivePulseMax, EmissivePulseMaxRm, LaserSweepStuds, SkyHeadTiltDegrees, MirrorBallRps, JogRps, +DropSpinFactor (2), PopperBurst, ScreenBrightness, EqMinHeight, EqMaxHeight, EqDropMinHeight, EqBurstBeats, EqColor "LaserCyan", EqBurstColor "PerfectGold", +EqSeedStride (100000), +RmSpinFactor (0.5), +RmRollCallBeats (2), +RmBurstFactor (1/3)
  Motion: Pop, Settle, Leave, Float, EaseCam, Beat (MotionToken), CountMinSeconds, CountMaxSeconds, BeatScaleMax, FloatScaleMax, BeatHalveFromBpm (150), NodDegrees, +RmNodFactor (0.5)
  Sync: CheckSeconds, NudgeDriftSeconds, ResyncDriftSeconds, NudgeSpeed, LoadTimeoutSeconds, FilterLowGainDb, FilterMidGainDb
  Audio: MusicVolumeSteps, SfxVolumeSteps (setting v uses step v + 1), BeatClickContent, BeatClickVolume, CrowdBedVolume, ComboStepPitch, Sfx (the 39 keys, all 0 = silent)
  Calibration: Clicks, Bpm, DiscardFirst, OffsetStepMs, OffsetCenterIndex
  Tutorial: DoneStep (3), TapHintGoodTaps
  Ui: ToastSeconds, CardSeconds, ShoutSeconds, ShoutMinGapSeconds, ApproachScale, JudgePopSeconds, PayoutCardSeconds, HologramShowFraction, +NumberPlainBelow (100000), NumberSuffixes, FontNumbers, FontLabels, FontFallback, GlassColor, GlassTransparency, GlassStroke, GlassStrokeThickness, CornerPx, TextColor, MinTextPx, MinTargetPx, +RingWideShotX (0.5), +RingWideShotY (0.62), JumboHeadshotSize "Size150x150", TagBandMinX, TagBandMaxX, TagBandMinY, TagBandMaxY, TagRingGapPx
  LightFloor: MinBrightness, MinAmbientLuma, MinOutdoorLuma, MinExposure, MaxExposure, MaxGradeContrast, MinBloomThreshold, MaxAtmosphereDensity, MinFillBrightness, MinTintLuma, +LumaWeights {0.2126, 0.7152, 0.0722}
  Monetization: ReceiptLedgerSize, PassRetryAttempts, PassRetrySeconds, +ReceiptLoadWaitSeconds (60, port), +PriceRetryRoundSeconds (60, port)
  Analytics: StudioLogSize, +EconomyFlushSeconds (60)
  Crowd: NearRigsLow/Mid/High, MidPoolLow/Mid/High, MidBoothRadius, NearMaxDistance, ReassignBeats, +LodHysteresisRanks (2, D2), BobStuds, JumpStuds, RowBobStuds, TiltDegrees, +ArmedFieldBobFactor (1.5, E4), +RmBobFactor (0.5, E6)
  Anim: MinSpeed, MaxSpeed, ResyncBeats, ResyncToleranceBeats, FadeSeconds, RmWeight
  Perf: PreloadOwnFirst
  +Audit (Main's boot asserts and AssetAudit): VenueMaxParts (6), VenueHalfWidth (11.5), VenueMinY (-0.5), VenueMaxY (18.5), VenueHalfDepth (2.5), ScreenPixelsPerStud (100)
- Content (row types exported: Content.Track, Rival, RivalClips, Gear, Venue, ComboTier, Glow, StreakDay, Setting, Boost, Message, Anim). Array order is the remote and Ui_Notify index; append only.
  Palette {[name]: hex}: NightInk, StagePurple, AuraMagenta, LaserCyan, Ultraviolet, PerfectGold, ChromeWhite, DeckPurple, EdgePurple, TrussViolet, ChromeShade, SkinLight, SkinDeep
  Values: DataLoading/DataReady/DataUnsaved, SetGap "Gap"/SetPlaying "Playing", KindSet "set"/KindBoss "boss", DifficultyEasy "Easy"/DifficultyNormal "Normal", DevWindowSlot "slot"/DevWindowNormal "normal"
  GearEffects: Hit "hit", Passive "passive", Meter "meter", Drop "drop", Length "length"
  Tracks {id, displayName, kind, difficulty, rival, soundId, bpm, audioOffset, lengthBeats, pattern, musicDrops, clearHits, rewardHits, fansReward, availableFrom, availableUntil} + TrackIndex, TrackById (warmup, groove, neon, bounce, boss1)
  Rivals {id, displayName, pixels, letters, tugHex, rigKey, clips {intro, loop, win, lose}} + RivalIndex, RivalById (volt)
  Gear {id, displayName, icon, effect, perLevel, words, baseCost, costGrowth, venueMin, parts} + GearIndex, GearById
  Venues {id, displayName, fansRequired, mult, fanMult, levelCap, pitBase, crowdLabel, newGearText, accentHex, gradeTint, crowdRows, pulseParts, crowdBedMult} + VenueIndex, VenueById
  ComboTiers {minCombo, mult, label, hex, aura}
  Glows {id, displayName, hex, unlockKind "free"|"boss"|"streak"|"venue"|"pass", unlockValue number|string} + GlowIndex, GlowById
  StreakDays {rewardHits, glowId?}
  Settings {key, min, max, default} + SettingIndex, SettingByKey (reducedMotion, effects, audioOffset, musicVolume, beatClick, sfxVolume, beatHelper, cameraKick)
  Boosts {id, displayName, icon, field} + BoostIndex, BoostById (hypeshot -> hypeShots, crowdpush -> crowdPushes)
  Messages {id, text} + MessageIndex (NotSaved, StageFull, GearLanded, DropPayout, VenueReady, VenueBooked, ShoutVenue, HeadlineBonus, BossCleared, BossLost, ShoutBoss, FanMail, StreakDay, GlowUnlocked, RequestTrack, PurchaseThanks, PassActive)
  Anims {key, beatsPerLoop, hitSeconds, looped, priority (Enum.AnimationPriority name; set each track's Priority from it), rmKey, rmDamped} + AnimByKey (Crowd_Groove, Crowd_Dance, Crowd_Cheer, Crowd_FistPump, Crowd_Jump, Rival_Groove, Rival_Wave, Rival_Bow, DJ_Groove, DJ_ArmsUp, DJ_Point, DJ_Hush, DJ_GrooveRm). Under Reduced Motion play rmKey, at Balance.Anim.RmWeight when rmDamped, else full weight; DJ_Groove -> DJ_GrooveRm (id "" until published: fall back).
  Attributes: player DataState, DataSaving, BoothIndex, TutorialStep, Difficulty, Cheers, Fans, VenueIndex, LevelCap, VenueReady, Combo, HypeMeter, DropArmed, GearPrefix "Gear_", Hits, PerfectHits, TapsScored, Drops, Headlines, BossClears, BossHits, BestCombo, HypeShots, CrowdPushes, PassPrefix "Pass_", GlowSelected, GlowPrefix "Glow_", StreakDays, SettingPrefix "Set_", DevWindow; booth OwnerUserId, Venue, SwapBeat, FansVisible, Glow, DropStartBeat, DropEndBeat, Combo, BoothIndex; gear model Level, SpawnBeat; backdrop VenueId; world parts FanIndex, Variant, Row, BaseSize; ReplicatedStorage SetState, TrackIndex, TrackStartTime, TrackBpm, TrackLengthBeats, TrackKind, TrackRival, TrackClearHits, BossActive, DailyRequestTrack, ActivePlayers, CrowdMeter, CrowdTarget, HeadlineArmed, HeadlineStartBeat, HeadlineEndBeat, HeadlineDrops, PricePrefix "Price_"; LeaderstatsFolder "leaderstats", LeaderCheers "Cheers", LeaderVenue "Venue"
  Tags: Booth, CrowdFan, CrowdField, CameraPoint, AgentMarker, HeadlineScreen
  RemoteNames: the 7 remotes in order
  TutorialSteps: New 0, FirstHit 1, FirstDrop 2, FirstGear 3 (= Balance.Tutorial.DoneStep)
  Copy (fixed words; {placeholders} filled by the writer, numbers through formatNumber): PlateOpen, PlateFans "👥 {fans}", PlateTrophies "🏆 {count}", HypeLabel, DropTag, CrowdLabel "CROWD · {count} DJs", TapHint, DesktopHint, JudgePerfect, JudgeGood, ComboWord, GoalFirstDrop, GoalTapOnBeat, GoalFillHype, GoalNext "Next: {name}", GoalNextLevel "Next: {name} LV {level}", GoalCheers "{have} / {need} 👏", GoalFans "{have} / {need} 👥", HoloTagReady "{name} · TAP TO ADD · {cost}", HoloTagProgress "{name} · {have} / {cost}", TrackBoss "BOSS SET · {track}", SongLabel "{track} · {bpm} BPM", TugYou, YouTag, DropBanner "DROP! x{mult}", HeadlineBanner, MovingDay, PayoutCheers "+{a} 👏", PayoutFans "+{b} 👥", PerfectDrop, BossWin, GearLevel "LV {level} / {cap}", GearOnStage, GearLocked "At the {venue}", VenueMult, VenueCap, VenueCrowd, VenueKeep, StoreOwned "Owned ✓", LockBoss, LockStreak "Day {day}", LockVip, OffsetMs "{ms} ms"
- Products (types Products.Pass {key, gamePassId?, displayName, blurb}, Products.DevProduct {key, productId?, displayName, blurb, hypeShots?, crowdPushes?}): Passes (DoubleCheers, VipBooth), DevProducts (HypeShot hypeShots 1, CrowdPush crowdPushes 1), ById [productId] -> DevProduct (real ids only: ProcessReceipt's lookup), ProductByKey, PassById, PassByKey (real ids only), ProductIndexByKey, PassIndexByKey (every row: the Ui_Notify {product} index), isRealId(id: number?): boolean. Today ById, ProductByKey, PassById and PassByKey are empty.
- Assets: Animations [key] -> "rbxassetid://n" or ""; Images [ImpostorA_Sway .. ImpostorD_Up]; Sockets [gear or venue id] -> {descendant names}; NeonParts; PulseParts {"Figure"} (+ every Venues pulseParts name); ScreenGuis {ledpanels = {ScreenL/R = "PanelGui"}, jumbotrons = {ScreenL/R = "JumboGui"}, booth = {NamePlate = "PlateGui"}, arena = {HeadlineScreen = "HeadlineGui"}}; PartFlags {Anchored true, CanCollide/CanQuery/CanTouch/CastShadow false}; MeshPartFlags {DoubleSided false}; MeshPartEnums {CollisionFidelity "Box", RenderFidelity "Automatic"}; Fx (the 12 ReplicatedStorage.Assets.Fx names); CrowdVariants {"A","B","C","D"}, CrowdRigPrefix "FanRig_", CrowdPosePrefix "FanPose_", ImpostorPrefix "Impostor", ImpostorSwaySuffix "_Sway", ImpostorUpSuffix "_Up", ImpostorDecal "Impostor", Headphones "DJHeadphones", DeckTemplate "DJDeck". Never build an id string at runtime (C3).

RhythmMath (pure; RhythmMath.Sums = {hit, passive, meter, drop, length}; RhythmMath.Judgements = {Perfect, Good, Miss}):
- period(bpm: number): number
- beatTime(start: number, bpm: number, k: number): number
- beatAt(t: number, start: number, bpm: number): number  (fractional beat)
- slotOf(t: number, start: number, bpm: number): number  (nearest beat)
- isTapBeat(pattern: string, k: number): boolean
- windows(difficulty: string): (perfect: number, good: number)  (unknown difficulty = Normal)
- windowsFor(difficulty: string, bpm: number, slotMode: boolean): (number, number)  (slot mode: Good = max(good, period x Dev.SlotWindowFraction))
- difficultyFor(tutorialStep: number, trackRow: Content.Track): string  (Easy until Tutorial.DoneStep)
- judge(absDt: number, perfectW: number, goodW: number): string  ("Perfect" | "Good" | "Miss"; bounds inclusive; NaN = Miss)
- nextBar(k: number): number; nextPhrase(k: number, lead: number): number
- comboTier(combo: number): number; comboMult(combo: number): number
- sums(gearLevels: {[string]: number}): Sums; levelTier(level: number): number (0..5); gearCost(row: Content.Gear, level: number): number (the price of level -> level + 1)
- perHitBase(sums, venueRow: Content.Venue, hasDoubleCheers: boolean, isRequestTrack: boolean): number
- perHit(base: number, judgement: string, combo: number, inDrop: boolean, sums, inHeadline: boolean): number  (fractional; Miss = 0)
- passivePerBeat(sums, venueRow, hasDoubleCheers: boolean): number
- meterGain(judgement: string, sums, firstDropPending: boolean): number  (whole; Miss = 0)
- dropBeats(sums): number; fansForDrop(venueRow, dropHits: number): number
- coopMult(contributors: number): number; crowdTarget(activePlayers: number): number; fansForHeadline(venueRow, coop: number): number; bossFans(venueRow, trackRow: Content.Track): number
- tugPosition(bossHits: number, clearHits: number, tapBeatsElapsed: number, totalTapBeats: number): number  (0..1)
- venueReady(fans: number, venue: number, gearLevels: {[string]: number}): boolean
- offsetSeconds(index: number): number; offsetIndexFor(seconds: number): number (clamped to the audioOffset row)
- fanMail(passivePerBeat: number, awaySeconds: number): number  (caller checks FanMail.MinAwaySeconds)
- formatNumber(n: number): string  ("1,234" below 100,000, then "1.2M", rounded down)
- selfTest(): (passed: number, failure: string?)  (DevHooks MathCheck: return failure or ("ok " .. passed))

DayMath: utcDay(t: number): number

PlayerSchema: SCHEMA_VERSION 1; DEFAULTS: Profile = {SCHEMA_VERSION, cheers 0, fans 0, venue 1, lifetimeEarned 0, gear {}, tutorialStep 0, lastSeen 0, stats {hits, perfects, drops, headlines, bossClears, bestCombo, playSeconds}, settings {reducedMotion 0, effects 1, audioOffset 21, musicVolume 4, beatClick 0, sfxVolume 4, beatHelper 1, cameraKick 1}, glow "magenta", glowsOwned {magenta, cyan}, streak {lastDay, days}, boosts {hypeShots, crowdPushes}, receipts {}}; MIGRATIONS {}; types PlayerSchema.Profile, Stats, Streak (settings, boosts, gear, receipts are {[string]: number} maps, glowsOwned {[string]: boolean}).

RateLimiter: allow(player: Player, key: string): boolean (key = the remote name; gap from Balance.RemoteCooldowns, Default otherwise; false for a player whose Parent is nil); clear(player: Player)

PlayerData (server only; Profile = PlayerSchema.Profile):
- Outcomes = {New, Loaded, Failed, Newer, Left, Offline}
- init()  (once, first at boot: checks the schema against Content, picks the store mode, starts the autosave, binds BindToClose)
- load(player): string  (yields; an Outcomes value; Studio returns Offline whenever its store cannot be used; DataState stays Loading until markReady)
- failSession(player)  (Main only, when an error escapes load: Failed live, Offline in Studio)
- markReady(player)  (DataSaving, then DataState Ready, or Unsaved plus one NotSaved toast)
- update(player, mutator: (Profile) -> ()): boolean  (never yields; refuses any draft reconcile changes: fractional, negative or NaN numbers, a wrong type, a venue outside 1..#Venues, an unknown glow, a setting outside its row. So floor Cheers before update (the carry stays in memory) and clamp at Economy.CheersCap yourself)
- get(player): Profile?  (a deep copy)
- today(): number  (UTC day + Studio DevDayOffset)
- canWrite(player): boolean  (resolved, writable, not releasing, DataState Ready)
- waitForWritable(player, timeoutSeconds: number): boolean  (ProcessReceipt waits here)
- saveNow(player): boolean  (true only when the write landed; false in a Studio Offline session, so ProcessReceipt returns NotProcessedYet there)
- release(player)  (yields; the last leave step)
- dev(op, first, second): string  (Studio only): Seed(userId, json), SeedRaw(userId, json), SeedLock(userId, ageSeconds | -1 unlock | -2 junk), FailNext(n), SaveNow(player), PeekStore(userId), Session(player), UpdateProbe(player, "nan" | "negative" | "fraction")
- Main's flow for run 2: boot PlayerData.init() then Analytics.init(); join: outcome = pcall(PlayerData.load, player) (on a throw call PlayerData.failSession), stop on Outcomes.Left, PlayerData.markReady(player), Analytics.onboarding(player, Analytics.Steps.Spawn) only when outcome == Outcomes.New; leave: RateLimiter.clear(player) ... PlayerData.release(player) last. Analytics flushes its own per-player sums on PlayerRemoving.

Analytics (server only):
- Steps {Spawn, FirstHit, FirstDrop, FirstGear, SecondGear, FirstHeadline, FirstVenue} = funnel steps 1..7; Sources {Hit, Passive, Drop, Headline, Boss, FanMail, Streak}; Sinks {Gear}; Custom {BossClear, BossLost, VenueReady, VenueBooked, CapReached, CalibrationApplied}
- init()  (once at boot: the minute flush and the flush on PlayerRemoving)
- onboarding(player, stepKey: string)
- cheersSource(player, sourceKey: string, amount: number, ending: number)  (Hit and Passive are summed and flushed; the rest log at once)
- cheersSink(player, sinkKey: string, amount: number, ending: number, sku: string)  (Gear, sku = the gear id)
- fansSource(player, sourceKey: string, amount: number, ending: number)  (Drop, Headline, Boss)
- custom(player, eventName: string, value: number?, venue: number?)  (counters omit value; VenueReady, VenueBooked and CapReached pass the player's play seconds; CalibrationApplied passes the offset index; venue = the venue index)
- flush(player); clear(player)
- dev(op: string, first: unknown): string  ("Log", n?)

TOTAL: 10 scripts, 4721 lines
READY FOR REVIEW
