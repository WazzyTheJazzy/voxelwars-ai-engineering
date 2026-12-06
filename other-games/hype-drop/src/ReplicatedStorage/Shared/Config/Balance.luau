--!strict
-- Balance: every tunable of HYPE DROP in one frozen table. Read by Main, every service and every
-- client module; nothing writes it. Sources: architecture.md revision 2, Config (Balance)
-- A:636-693; revision 3 A5 and the values revision 3 states in D, E1, E2, E4 and E6
-- (reports/06-roblox-architect-rev3-production-plan.md); revision 3.1's new rows
-- (reports/09-roblox-architect-rev3.1-fit.md lines 384-395); the story build's Story section, Set
-- shuffle rows, remote cooldowns and silent story Sfx keys (reports/c4/roblox-architect-story.md,
-- Config (Balance)). Revision 3 renamed
-- Motion.BeatHalveAboveBpm to Motion.BeatHalveFromBpm (pulses and clips halve from that BPM).
-- New content is a row in Content, never a new key here. A key marked (port) is read by code ported
-- from Giant Pumpkin; a key marked (rev 3 E6) or similar turns a value the spec states in prose
-- into a key, so no script carries a magic number.

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

-- One judgement window: the largest |tap time - beat time| in seconds that still judges Perfect,
-- and the largest that still judges Good.
export type Window = { perfect: number, good: number }

-- One motion token (the designer's): a duration, an Enum.EasingStyle name and an
-- Enum.EasingDirection name.
export type MotionToken = { seconds: number, style: string, direction: string }

-- How Sfx plays one key (Audio.SfxShape): seconds to seek into the file first, seconds of play
-- before it stops, and a Volume multiplier. Every field is optional.
export type SfxShape = { startAt: number?, stopAfter: number?, volume: number? }

local Balance = {
	-- RateLimiter: the minimum seconds between two calls of one remote by one player. The batch
	-- remote is the fastest: the client sends it at most every Rhythm.BatchSeconds.
	RemoteCooldowns = {
		Default = 0.25,
		Rhythm_TapBatch = 0.1,
		Gear_Buy = 0.2,
		Venue_Book = 1,
		Settings_Set = 0.2,
		Style_SelectGlow = 0.5,
		Boost_Use = 1,
		-- The story (reports/c4): the title's choice, a chapter start, a scene's done ack.
		Mode_Choose = 2,
		Story_Begin = 1,
		Story_SceneDone = 0.5,
	} :: { [string]: number },

	-- RateLimiter: how many calls of one remote may arrive back to back (a token bucket refilled one
	-- call per RemoteCooldowns gap). Remote events are reliable and ordered, so after a network stall
	-- tap batches sent Rhythm.BatchSeconds apart arrive together; a remote with no row takes 1 (a
	-- plain minimum gap). RhythmService's per-tap checks still cap what any batch can score.
	RemoteBursts = {
		Rhythm_TapBatch = 3,
	} :: { [string]: number },

	-- PlayerData: the store, retries, save cadence, close budget and session lock (proven Giant
	-- Pumpkin values). StoreName never changes after launch (Main asserts it).
	Data = {
		StoreName = "HypeDropPlayer_v1",
		StudioStoreSuffix = "_Studio_",
		RetryAttempts = 3,
		RetryBaseSeconds = 1,
		BudgetWaitSeconds = 1,
		AutosaveSeconds = 60,
		EconomyRetrySeconds = 15, -- (port) a dirty session whose save failed tries again this soon
		CloseBudgetSeconds = 25,
		LockStaleSeconds = 1800,
		LockWaitSeconds = 12,
		LockPollSeconds = 3,
		SaveNowWaitSeconds = 10,
	},

	-- Studio only. The ServerStorage attributes DevDataMode and DevStoreTag override the first two;
	-- Studio never opens the launch store.
	Dev = {
		StudioDataMode = "Memory",
		StudioStoreTag = "hd1",
		-- A Studio load whose store keeps failing gives up after this long and runs the session on
		-- the schema defaults with saving off (DataSaving false), so play reaches Ready within 10 s.
		StudioLoadBudgetSeconds = 8,
		SlotWindowFraction = 0.5, -- DevHooks Window "slot": Good spans this share of the period
	},

	Rhythm = {
		-- The windows by difficulty: Easy until the first gear (TutorialStep < Tutorial.DoneStep),
		-- then the track row's difficulty. Main asserts every row's Good < 30 / bpm (half a beat).
		Windows = {
			Easy = { perfect = 0.1, good = 0.18 },
			Normal = { perfect = 0.07, good = 0.15 },
		} :: { [string]: Window },
		BatchSeconds = 0.15, -- BeatInput sends Rhythm_TapBatch at most this often
		MaxTapsPerBatch = 8, -- taps past this in one batch are dropped (client and server)
		MaxTapAgeSeconds = 0.8, -- a tap time older than this at receive is dropped
		FutureToleranceSeconds = 0.05, -- a tap time this far past the receive time still counts
		MaxTapsPerSecond = 12, -- the auto-clicker cap over the trailing second
		ComboGraceBeats = 2, -- missed tap beats in a row before the combo breaks
		ScoreLagBeats = 2, -- a beat slot closes this many beats late, so late batches still score
		ActiveWindowSeconds = 30, -- tapped within this long = active (passive pay, crowd target)
	},

	-- The HYPE meter and the personal drop: about 12-16 hits per drop early.
	Meter = {
		Max = 1000,
		PerPerfect = 90,
		PerGood = 60,
		LossPerMiss = 40,
		FirstDropMult = 2, -- the first meter fills this much faster (first drop in about 15 s)
		MaxGainMult = 3, -- meter gear never multiplies gain past this, so drops never chain
		BarBeats = 4,
		RiserBeats = 4, -- a drop lands on the first bar at least this many beats after arming
		DropBeats = 8,
		MaxDropBeats = 16,
		MinGapBeats = 8, -- beats after a drop ends before the meter may arm again
		CarryStartBeat = 4, -- a drop that would pass the track end starts on this beat of the next
		DropBaseMult = 3, -- hits inside a drop pay at least this multiple (plus drop gear)
		DropBurstHits = 10, -- the burst paid at the drop's end, in perHitBase units
		PerfectDropBurstMult = 2, -- a Perfect on the drop's downbeat doubles the burst
	},

	-- The Afterglow hush before every drop downbeat.
	Hush = {
		Seconds = 0.4,
		MusicVolume = 0.08,
		LightFraction = 0.4,
		SpotBrightness = 6,
		DimSeconds = 0.1,
	},

	-- Fans are lifetime and never spent; they pace the venues (about 120 Fans/min in the Garage).
	Fans = {
		PerDrop = 10,
		PerDropHit = 3,
		PerHeadline = 50,
	},

	-- The shared Crowd meter and the headline drop (about 110 s solo, about 70 s with 8 players).
	Headline = {
		BaseTarget = 80,
		PerPlayerTarget = 100, -- CrowdTarget = BaseTarget + PerPlayerTarget x active players
		PhraseBeats = 16,
		CountdownBeats = 4,
		Beats = 16,
		MinBeats = 8, -- fewer beats left in the track than this carries the drop to the next one
		CarryStartBeat = 8,
		MusicDropWindowBeats = 16, -- a track's own drop this close is used instead of a phrase
		Mult = 2,
		MinHits = 10, -- headline hits a player needs for the co-op bonus
		BonusHits = 20,
		CoopStep = 0.1,
		CoopMax = 1.5,
	},

	-- Per-hit pay. Cheers in the profile are whole; per-hit pay is fractional and RhythmService
	-- carries the fraction in memory. CheersCap keeps every Cheers integer exact (below 2^53).
	Economy = {
		BaseCheersPerHit = 1,
		PerfectMult = 1.5,
		GoodMult = 1,
		MaxStackMult = 20,
		DoubleCheersMult = 2,
		RequestTrackMult = 1.5,
		CheersCap = 1e15,
	},

	-- The server's DJ set: the Gap before each track, boss cadence (about 4 min), length cap. A Gap
	-- lasts GapSeconds, or BossGapSeconds before a boss row (VOLT's entrance); at least
	-- AfterBossGapSeconds after a boss row (the boss result); at least ShowtimeGapSeconds when a venue
	-- swap landed at the end of the track (Venue Unlock) or a Studio DevHooks Showtime asked for it
	-- (reports/c2/roblox-architect-showtime.md FD2). The arena shuffles its set rows: a fresh arena
	-- opens on a set row of at most OpenerMaxBpm, and no set row repeats within NoRepeatTracks set
	-- tracks (the recent list holds min(NoRepeatTracks - 1, set rows - 1) rows). A story server's
	-- Gaps are GapSeconds or BossGapSeconds (no AfterBoss rule; reports/c4).
	Set = {
		GapSeconds = 3,
		BossGapSeconds = 6.5, -- room for VOLT's 4.2 s long entrance, the count-in and latency
		AfterBossGapSeconds = 8,
		ShowtimeGapSeconds = 10,
		BossEveryTracks = 3,
		MaxLengthBeats = 160,
		NoRepeatTracks = 4,
		OpenerMaxBpm = 110, -- Warm-Up (100 BPM)
	},

	-- The story (reports/c4/roblox-architect-story.md, Config (Balance)): modes and teleports
	-- (ModeService), the scene hold (SetService: min(seconds + SceneGraceSeconds,
	-- SceneHoldMaxSeconds); Main asserts every scene fits), the loop pressure (StoryService: LoopHold
	-- 0..1 falls FreePerHit per judged hit and FreePerDrop per drop, and each missed tap beat adds
	-- LoopCreepPerMiss, never above LoopCreepMax), and the story client's timings (S6).
	Story = {
		SoloBooth = 4, -- the story booth (centre stage)
		ChooseTimeoutSeconds = 120, -- an idle title still gets an arena booth
		TeleportRetries = 3,
		TeleportRetrySeconds = 2,
		SceneGraceSeconds = 5,
		SceneHoldMaxSeconds = 90,
		ChapterStartHold = 1, -- the pit is fully looped at a chapter start and after a lost boss
		FreePerHit = 0.009, -- about 100 hits by an 80% player per 128-beat song
		FreePerDrop = 0.15, -- 2 drops a song: 0.3
		LoopCreepPerMiss = 0.006, -- about 26 missed tap beats: -0.16
		LoopCreepMax = 0.85, -- misses never raise LoopHold above this
		FreeMinHits = 8, -- a "song" goal (the anthem) needs real play
		FreeCutPhraseBeats = 16, -- a freed pit ends the song at the next phrase line
		BroadcastSeconds = 36, -- the finale ring (stand-in: boss1's audio is steady for only 44 s)
		LoopPublishStep = 0.001, -- the LoopHold attribute's rounding
		SceneMusicFadeSeconds = 1,
		SceneBedVolume = 0.35,
		ColdOpenMusicVolume = 0.25,
		LineCharsPerSecond = 40,
		TapAdvanceArmSeconds = 0.25, -- a double tap never skips two lines
		ActorMax = 3,
		ActorMoveSeconds = 0.8,
		LoopBpm = 100, -- VOLT's four-beat nod, out of time with your song
		LoopNodStuds = 0.12,
		FreedHopBeats = 1,
		VisorMax = 24,
		LoopBarSmoothSeconds = 0.25,
		-- The cast's acting (reports/c5/roblox-architect-cast-actors.md; StoryCast). A rig's facing
		-- is its Content.Cast actor.facing now (RigYawOffset's 180 moved into the rig rows).
		ActFadeSeconds = 0.25, -- a move starting at rest fades in, and any move fades out, in this
		ActNoRestFadeSeconds = 0.6, -- a move starting away from rest (Gasp) blends in slowly
		TalkMinSeconds = 1.5, -- fast taps through one speaker's lines restart Talk no more often
		MoveLogEntries = 24, -- the StoryMoveLog test hook keeps this many entries
	},

	-- The DJ VOLT Boss Set, and the RivalView ViewportFrame lighting (rev 3 D5).
	Boss = {
		TugSpanHits = 12, -- boss hits ahead of or behind VOLT's pace for a full tug bar
		IntroSeconds = 2.5,
		ViewAmbient = "#8A7CB0",
		ViewLightColor = "#F2EEFF",
		ViewLightDirection = { -0.3, -1, -0.6 }, -- x, y, z
		-- RivalView's camera (StageFx, luau-scripter run 4): its field of view, the share of the rig's
		-- height below the frame (VOLT shows from the waist up) and the margin around what it frames.
		ViewFov = 30,
		ViewWaistFraction = 0.45,
		ViewPadding = 1.15,
	},

	-- Fan mail: offline Cheers from passive gear, paid on join, capped at 8 h.
	FanMail = {
		MinAwaySeconds = 600,
		CapSeconds = 28800,
		OfflineFraction = 0.05,
		BeatsPerHour = 7200,
	},

	Boosts = {
		CrowdPushFraction = 0.25, -- a Crowd Push adds ceil(CrowdTarget x this) to the Crowd meter
	},

	-- World shape and booths. The booths stand where world-builder placed them (booth i at
	-- x = -84 + 24 x (i - 1)); scripts find them by tag and BoothIndex, never by position.
	Stage = {
		BoothCount = 8,
		DeckTopY = 4,
		RootHeightOffset = 3, -- the HumanoidRootPart stands this far above DeckSpot
		CharacterWaitSeconds = 10, -- placeAtDeck waits this long for a new character's root part
		RingHeightOffset = 2, -- the beat ring centres this far above DeckSpot (the DJ's chest)
		AssignOrder = { 4, 5, 3, 6, 2, 7, 1, 8 }, -- a solo player is centre stage
		FansMax = 18,
		LevelsPerFan = 2, -- one more pit fan per this many gear levels in total
		VenuePivotZ = -42, -- a venue backdrop pivots at (cx, DeckTopY, VenuePivotZ)
		GearDropStuds = 12,
		GearDropSeconds = 0.8,
		CableTopMinY = 37, -- landing cables run up to at least this world Y (rev 3 A5)
		CableRiseStuds = 14, -- ...or this far above the anchor, whichever is higher
		HungGear = { "jumbotrons", "fireworks" }, -- keep their cables and skip Fx.GearLand (rev 3.1)
		-- StageFx's client-local landing and hung-gear cables (luau-scripter run 4).
		CableWidth = 0.15,
		CableColor = "TrussViolet", -- a Content.Palette key
	},

	-- The locked world camera; juice moves the world camera only, never the HUD. Fov starts at
	-- revision 3.1's computed tune start (RB11: 50; revision 2 had 45); world-builder's CameraPoint
	-- tune reports the final value.
	Camera = {
		Fov = 50,
		WideFov = 60,
		PunchFovDelta = 6,
		PunchInSeconds = 0.1,
		PunchOutSeconds = 0.25,
		ShakeStuds = 0.35,
		ShakeSeconds = 0.25,
		WideShotBeats = 16,
		IntroSeconds = 1.5,
		IntroBackStuds = 14,
		MovingDaySeconds = 3,
		-- Reduced Motion: headline and Moving Day become a cross-fade of a NightInk overlay.
		RmFadeSeconds = 0.3,
		RmOverlayTransparency = 0.5,
		UseOrthographic = false, -- a future engine feature, never a dependency
	},

	-- Effects, quality tiers and the photosensitivity caps.
	Fx = {
		QualityLowMax = 3, -- SavedQualityLevel at or below this is Low
		QualityHighMin = 8, -- ...at or above this is High
		-- Effects setting Auto while the device's graphics are on Automatic (SavedQualityLevel 0,
		-- whose real level no script can read): a touch-only device plays this tier, any other the
		-- next one (ClientState.quality()).
		AutoQualityTouch = "Low",
		AutoQualityOther = "Mid",
		ScaleLow = 0.3,
		ScaleMid = 0.6,
		ScaleHigh = 1,
		MaxFlashHz = 3, -- no brightness extreme follows another faster than this
		MaxSweepHz = 2.5, -- lasers and sky heads sweep at most this often
		MaxBurstParticles = 40,
		NeighbourBoothsMid = 1,
		TasteBeats = 8,
		MaxLightsLow = 10,
		MaxLightsMid = 24,
		MaxLightsHigh = 60,
		LevelTierAt = { 1, 5, 10, 15, 20 }, -- a gear's visual tier = entries at or below its level
		BloomIntensity = 0.6,
		BloomIntensityLow = 0.3,
		HologramTransparency = 0.55,
		HologramMaterial = "ForceField", -- an Enum.Material name (the pilot kept ForceField)
		HologramFallbackTransparency = 0.7, -- when the hologram falls back to Neon
		HoloFloatStuds = 0.3,
		EmissivePulseMax = 1.5, -- emissive pulses between base and base x this (VOLT, venues)
		EmissivePulseMaxRm = 1.15,
		LaserSweepStuds = 6,
		SkyHeadTiltDegrees = 25,
		MirrorBallRps = 0.15,
		JogRps = 0.55,
		DropSpinFactor = 2, -- the mirror ball and jogs spin this much faster in a drop (rev 3 E1)
		PopperBurst = 12, -- the gear-free confetti popper at DeckSpot on every drop
		ScreenBrightness = 1.2, -- screen SurfaceGui Brightness; x Hush.LightFraction in the hush
		EqMinHeight = 0.12,
		EqMaxHeight = 1,
		EqDropMinHeight = 0.45, -- the equaliser floor inside that booth's drop
		EqBurstBeats = 1,
		EqColor = "LaserCyan", -- a Content.Palette key
		EqBurstColor = "PerfectGold", -- a Content.Palette key
		EqSeedStride = 100000, -- the bars on beat k draw from Random.new(TrackIndex x this + k)
		-- Reduced Motion (rev 3 E6): spins x RmSpinFactor; the roll call plays one test per
		-- RmRollCallBeats beats; GearLand, roll-call and drop-confetti bursts x RmBurstFactor.
		RmSpinFactor = 0.5,
		RmRollCallBeats = 2,
		RmBurstFactor = 1 / 3,
		-- StageFx bursts the Fx templates carry no BurstCount for (luau-scripter run 4); like every
		-- drop burst each is x the gear tier and the quality scale, capped at MaxBurstParticles.
		ShellBurst = 4, -- per Fx_Shell tube of the Firework Rack
		RippleBurst = 1, -- per speaker cone Fx_Ripple
		SparkleBurst = 12, -- the Mirror Ball's Fx_Sparkle
		AuraFlareBurst = 10, -- the aura's wisps on a drop downbeat (none under Reduced Motion)
		HeadlineBurstGrow = 6, -- the LED wall's BurstLayer ring grows to this x its start size
		-- The DeckLights colour cycle in a drop, one step per pulse beat (Content.Palette keys).
		DeckCycle = { "AuraMagenta", "LaserCyan", "Ultraviolet", "PerfectGold" },
	},

	-- The designer's motion tokens and limits.
	Motion = {
		Pop = { seconds = 0.18, style = "Back", direction = "Out" } :: MotionToken,
		Settle = { seconds = 0.35, style = "Quad", direction = "Out" } :: MotionToken,
		Leave = { seconds = 0.2, style = "Quad", direction = "In" } :: MotionToken,
		-- Float's seconds time the sine sways of CrowdFx and HoloShop; its style and direction only
		-- complete the token shape.
		Float = { seconds = 2.5, style = "Sine", direction = "InOut" } :: MotionToken,
		EaseCam = { seconds = 0.6, style = "Sine", direction = "InOut" } :: MotionToken,
		Beat = { seconds = 0.12, style = "Quad", direction = "Out" } :: MotionToken,
		CountMinSeconds = 0.6, -- number count-ups (Quad Out) last between these two
		CountMaxSeconds = 1.2,
		CountFullDigits = 6, -- a count-up to a number this many digits long takes CountMaxSeconds
		BeatScaleMax = 0.04,
		-- At or above this BPM, beat pulses and clips run every other beat. 145, not the design's 150:
		-- the boss row measures 145.13 BPM (cycle 2), and its pulses keep their designed half time.
		BeatHalveFromBpm = 145,
		NodDegrees = 6,
		RmNodFactor = 0.5, -- the Reduced Motion nod is NodDegrees x this (rev 3 E6)
	},

	-- MusicSync: the music follows the server clock.
	Sync = {
		CheckSeconds = 0.5,
		NudgeDriftSeconds = 0.03,
		ResyncDriftSeconds = 0.12,
		NudgeSpeed = 0.02,
		LoadTimeoutSeconds = 5, -- the BeatClick turns on by itself when music has not loaded by then
		FilterLowGainDb = -30,
		FilterMidGainDb = -12,
	},

	-- The sound kit. Every Sfx id is 0 = silent until a licensed-library id is proven in this place
	-- and listed in content/assets.json verified. A volume setting v plays at step v + 1. Every id is
	-- a Pro Sound Effects clip, commented with its title: the first picks of
	-- content/audio-candidates.json (sfx; showtimeSfx for CountTick to FansArrive), except Riser,
	-- HushKick, DropHit, HeadlineHit and BossRewind, which replace Epic Score "Horror Tools" album
	-- ids (world-builder run 3, section 6), and the Game Master's HoloPrint and BuildPopAlt (all
	-- with world-builder's CoreGui load proof, re-proven by the Game Master). CrowdHey, StadiumRoar,
	-- CrowdChant and GearTest_lasers stay 0: no licensed match (crowd voices nobody has screened; a
	-- laser category of weapons).
	Audio = {
		MusicVolumeSteps = { 0, 0.2, 0.4, 0.6, 0.8, 1 },
		SfxVolumeSteps = { 0, 0.2, 0.4, 0.6, 0.8, 1 },
		BeatClickContent = "rbxasset://sounds/electronicpingshort.wav", -- built in, no upload
		BeatClickVolume = 0.5,
		CrowdBedVolume = 0.25, -- x your venue's crowdBedMult and the SFX step (client-local)
		ComboStepPitch = { 1, 1.12, 1.26, 1.41 },
		CrowdHeyEvery = 4, -- Hud plays CrowdHey on every this-many-th Perfect tap (the crowd's "hey")
		PitchJitter = 0.04, -- (port) Sfx playback-speed spread, so repeats never machine-gun
		Sfx = {
			TapPerfect = 9114758332, -- Hand Clap 3
			TapGood = 9114762437, -- Hand Clap Single Hits 2
			TapOff = 9120917813, -- Wood Impacts Soft Impacts On Temple Blocks 6
			CrowdHey = 0,
			ComboStep = 9126072453, -- Synth Sparkle Tone High Pitch Bell Tone Burs
			ComboLost = 9117869522, -- Power Down 3
			Riser = 9125806038, -- Rising Whoosh Hissing Build Up Ascending Swoosh
			HushKick = 9126009638, -- Subwoofer Impact Deep Rumbling Pops Booming 5
			DropHit = 9125401735, -- Boom Impact Deep Distant Thumping Hits Booming 16
			CrowdRoar = 9113273642, -- Bar Crowd Yelling 2
			PyroWhoosh = 9114445306, -- Fire Whoosh 10
			PayoutChord = 9114302180, -- Elevator Bell Synth Chimes 3
			Applause = 9113137529, -- Applause Nightclub 1
			GearCable = 9117951468, -- Pulley Picking Up Setting Down 1
			GearTest_lightbars = 9117885276, -- Power Up Sweeteners 14
			GearTest_haze = 9113055933, -- Air Burst Scuba Gear 2
			GearTest_speakers = 9125404582, -- Boom Pass By Subtle Low End Five Variations
			GearTest_confetti = 9113263647, -- Balloon Pop 4
			GearTest_lasers = 0,
			GearTest_ledpanels = 9116730789, -- Metallic Beeps Quick Tones 5
			GearTest_mirrorball = 9120751432, -- Wind Chimes Random Metal Ceramic Clinks 1
			GearTest_sparks = 9114446409, -- Fire Whoosh 7
			GearTest_fireworks = 9114447104, -- Fireworks Fast 2
			GearTest_jumbotrons = 9116993003, -- Motor Wind Up 1
			GearTest_hologram = 9125524598, -- Electro Bubbles Synthy Spins Ascending Tones
			HologramShimmer = 9120296573, -- Twee Light Shimmering 4
			CantAfford = 9119669225, -- Suction Pop 7
			HeadlineHit = 9116384762, -- Magic Burst 4
			StadiumRoar = 0,
			BossRewind = 9120735697, -- Whoosh Suction 8
			BossToms = 9125514525, -- Drum Tom Tom Single Hits Bent Drum Head Stri
			CrowdChant = 0,
			CrowdAww = 9114010279, -- Crowd Disappointment 3
			VenueDoors = 9113283827, -- Barn Doors 1
			PanelOpen = 9119696500, -- Swishes Quick Airy Pass By Whooshy 3
			PanelClose = 9126018162, -- Switches Otari Tape Recorder Small Switches
			UiTap = 9119539451, -- (port) ButtonFeel's press: Squelch Beep Futuristic Synth Beep 10
			CrowdBed = 9112766532, -- Crowd Outdoor 1
			FogHiss = 9116496050, -- Medium Pressure Air Release 7
			SpeakerHum = 9125785014, -- Power Throb Tonal Hum Slow Pulse Electrical
			-- Showtime (reports/c2 FD3; MusicSync, Showtime and ShowFx read them).
			CountTick = 9118148469, -- Relay Clicks 41
			ShutterRoll = 9113763590, -- Chain Rattle Glassy Metal Rattle 3
			BuildPop = 9117835189, -- Pop Airy 24
			LightSnap = 9117886252, -- Power Up Sweeteners 12
			ShowTitle = 9126073318, -- Synth Sparkle Tone High Pitch Bell Tone Ding 1
			WallGlitch = 9120427584, -- Video Static Distortion Short Bursts Rizzy 7
			VoltEyes = 9125524339, -- Electro Bubbles Synthy Spins Ascending Tones 19
			VoltChallenge = 9118272119, -- Robot Kalimba Technical Beep And Borps 11
			VsSting = 9116384485, -- Magic Burst 1
			VoltShortCircuit = 9125411341, -- Bubbly Synth String Percussive Chirping Beeps 4
			TrophyRise = 9125524869, -- Electro Bubbles Synthy Spins Ascending Tones 29
			NewGear = 9116394876, -- Magic Glows Soft Clusters Of Chiming Hits 2
			SpotSweep = 9119421849, -- Space Ship Pass By Soft Airy Hum Hovering 14
			TierUp = 9125446879, -- Computer Melody Melodic Blitz Electronic Game 5
			ZoneOn = 9125805580, -- Rising Whoosh Hissing Build Up Ascending Swoosh 3
			FansArrive = 9120974708, -- Wrestling Crowd 8 (a distant crowd surge, no words)
			-- Venue Unlock's hologram print (Showtime.VenueBuildStyle "Print") and BuildPop's second
			-- take, which alternates with it on the build steps.
			HoloPrint = 9120296580, -- Twee Light Shimmering 6
			BuildPopAlt = 9117833615, -- Pop Airy 7
			-- The story (reports/c4): silent until a licensed id is verified in this place.
			LoopPulse = 0,
			TarpPull = 0,
			FreedChime = 0,
			DoorBurst = 0,
			TowerDown = 0,
			DialogueBlip = 0,
			SceneSkip = 0,
		} :: { [string]: number },
		-- How Sfx plays a key (data for now: run S3 wires Client.Sfx to it, and MusicSync's crowd
		-- bed to the CrowdBed row): startAt = seconds to seek into the file first, stopAfter = seconds
		-- of play before it stops, volume = a Volume multiplier of at most SfxShapeMaxVolume. A key
		-- with no row plays its whole file at volume 1. Nobody has listened yet, so the rows stay
		-- small: a seek only past a measured lead-in, a stop only past a measured tail or a long file,
		-- and volume x1.5 for a peak of -22 to -25 dB, x2 at -28 dB or quieter (world-builder's peaks
		-- and onsets, runs 1 and 3: content/audio-candidates.json).
		SfxShape = {
			-- Showtime (world-builder run 3, section 3).
			CountTick = { volume = 1.5 }, -- a quiet click for a count-in (-22 dB)
			BuildPopAlt = { volume = 0.65 }, -- 4 dB over BuildPop (-15 vs -19 dB): one level
			LightSnap = { stopAfter = 0.4 }, -- its 0.5 s hum tail stacks at one snap per 0.4 s
			WallGlitch = { startAt = 0.15, volume = 2 }, -- the static starts 0.19 s in; -29 dB
			VsSting = { stopAfter = 1.6 }, -- the shimmer is gone by 1.6 s of the 3.2 s file
			TrophyRise = { volume = 2 }, -- -29 dB
			NewGear = { volume = 2 }, -- -29 dB
			SpotSweep = { startAt = 0.4, volume = 2 }, -- the sweep starts 0.47 s in; -28 dB
			FansArrive = { stopAfter = 4 }, -- the FanMilestone moment's 4.0 s; this take runs 3.83 s
			HoloPrint = { stopAfter = 2 }, -- spec 4.7's 2.0 s a pass (it plays at 0.0 and 1.6 s)
			-- The run-1 kit (world-builder run 1's hints).
			GearTest_fireworks = { stopAfter = 4 }, -- "trim with a region end": 5.32 s, 4 s decay
			GearTest_mirrorball = { volume = 2 }, -- -28 dB
			GearTest_speakers = { volume = 1.5 }, -- -23 dB
			GearTest_hologram = { volume = 1.5 }, -- -23 dB
			CrowdAww = { volume = 1.5 }, -- -25 dB
			PanelClose = { volume = 1.5 }, -- -25 dB
			CrowdBed = { volume = 2 }, -- -33 dB (MusicSync's bed Sound, not an Sfx pool)
		} :: { [string]: SfxShape },
		SfxShapeMaxVolume = 2, -- louder only for a quiet file, and never past this
		-- Showtime's pitch rules (experience-designer-build.md HANDOFF; run S4): each Venue Unlock
		-- light snap plays LightSnap this many semitones above the snap before; each tier plays TierUp
		-- this many semitones higher; each built venue part plays BuildPop (alternating with
		-- BuildPopAlt) this much faster than the part before, never past BuildPopSpeedMax.
		LightSnapSemitones = 1,
		TierUpSemitones = 2,
		BuildPopSpeedStep = 0.03,
		BuildPopSpeedMax = 1.3,
	},

	-- Audio latency calibration: setting audioOffset 1..41 spans -200..+200 ms.
	Calibration = {
		Clicks = 10,
		Bpm = 100,
		DiscardFirst = 2,
		OffsetStepMs = 10,
		OffsetCenterIndex = 21,
	},

	-- TutorialStep: 0 new, 1 first hit, 2 first drop, 3 first gear (= DoneStep).
	Tutorial = {
		DoneStep = 3,
		TapHintGoodTaps = 8,
	},

	Ui = {
		ToastSeconds = 4,
		CardSeconds = 3,
		ShoutSeconds = 5,
		ShoutMinGapSeconds = 10,
		ApproachScale = 2.2,
		-- Hud: an approach ring fades in over this first share of its close, so the widest rings are
		-- faint where they cross the NamePlate (buglist #5; ghost count-in rings follow it).
		ApproachFadeInFraction = 0.3,
		-- The count-in's ghost approach rings (experience-spec-showtime.md 4.2): their ChromeShade
		-- stroke's transparency and thickness (px).
		GhostRingTransparency = 0.5,
		GhostRingThickness = 2,
		JudgePopSeconds = 0.35,
		PayoutCardSeconds = 2,
		HologramShowFraction = 0.5, -- the next gear's hologram shows at this share of its price
		NumberPlainBelow = 100000, -- formatNumber: thousands commas below this, suffixes from it
		NumberSuffixes = { "K", "M", "B", "T", "Qa" },
		FontNumbers = "rbxasset://fonts/families/Michroma.json",
		FontLabels = "rbxasset://fonts/families/Sarpanch.json",
		-- ClientState: the family a HUD font switches to if Michroma or Sarpanch fails to load.
		FontFallback = "rbxasset://fonts/families/GothamSSm.json",
		-- Build time only (no script reads them): GlassColor, GlassTransparency and CornerPx are read by
		-- the UI rebuild chunks ui/p0-s3-1 to p0-s3-11 (not p0-s3-4); MinTextPx by p0-s3-1 to
		-- p0-s3-12 and p0-u1-2; MinTargetPx by p0-s3-1 to p0-s3-3 and p0-s3-6 to p0-s3-12.
		GlassColor = "#0B0716",
		GlassTransparency = 0.22,
		GlassStroke = "#8A5CFF",
		GlassStrokeThickness = 1.5,
		CornerPx = 12,
		TextColor = "#F2EEFF",
		MinTextPx = 14,
		MinTargetPx = 44,
		RingWideShotX = 0.5, -- the BeatRing's Scale position during the headline wide shot
		RingWideShotY = 0.62,
		JumboHeadshotSize = "Size150x150", -- an Enum.ThumbnailSize name (rev 3.1)
		-- HoloShop clamps the hologram tag's centre to this Scale band of the DropGui safe area,
		-- below the HUD's top row and clear of the side columns, and keeps it off the ring.
		TagBandMinX = 0.23,
		TagBandMaxX = 0.77,
		TagBandMinY = 0.37,
		TagBandMaxY = 0.52,
		TagRingGapPx = 8,
		TagNudgeDegrees = 4, -- HoloShop's refused-tap wiggle (Motion.Beat; none under Reduced Motion)
		-- ButtonFeel (the Giant Pumpkin port): hover lift, press scale and their timings.
		ButtonHoverLift = 0.06,
		ButtonPressScale = 0.94,
		ButtonHoverSeconds = 0.12,
		ButtonPressSeconds = 0.08,
		PopFromScale = 0.85, -- cards, banners and toasts pop in from this scale (Motion.Pop)
		ToastMax = 3, -- toasts on screen at once; a fourth pushes the oldest out
		-- ClientState senders: one send per remote per its RemoteCooldowns gap plus this margin
		-- (network jitter), and a Settings_Set the server has not echoed in Set_<key> after
		-- SendAckSeconds is sent again, at most SendRetries times.
		SendGapMarginSeconds = 0.1,
		SendAckSeconds = 1,
		SendRetries = 3,
		-- Hud and Panels (luau-scripter run 5): the text and stroke transparency of a button the
		-- server would refuse now (dimmed, or also inactive); the stroke a pulsing button (VENUES
		-- while the next venue is ready) swells to on a beat; and the gear icons' ViewportFrame
		-- camera: its field of view, how much of the frame the piece's bounding sphere fills (above
		-- 1 crops the sphere, which is wider than most pieces) and its pitch above the piece's front.
		DisabledTransparency = 0.5,
		PulseStrokeThickness = 3,
		IconFov = 30,
		IconFill = 1.15,
		IconPitchDegrees = 15,
	},

	-- Showtime, the client moment director and its effects (reports/c2/roblox-architect-showtime.md
	-- FD1-FD3 and its Config table). Seconds unless named Beats; a cutscene never takes the camera
	-- while a beat must be tapped, and the count-in always owns the last CountInBeats of a Gap.
	Showtime = {
		-- Windows and skip: the count-in's beats, whether a boss gap's count also shows on the LED
		-- wall (false: VOLT keeps the wall, and the ring counts with BossToms), the HUD's return
		-- before it, the camera's return after a skip, and the smallest time scale a shrunk window
		-- may play a timeline at.
		CountInBeats = 3,
		WallCountInBossGap = false,
		HudReturnSeconds = 0.4,
		SkipReturnSeconds = 0.3,
		MinTimeScale = 0.75,
		-- The ticker: how long a card shows, and how long one may wait before it is dropped.
		TickerSeconds = 2,
		TickerMaxWaitSeconds = 4,
		-- Venue Unlock: how the new venue builds itself: Content.Values.VenueBuildPrint ("Print",
		-- call 1 B, the default until Aiden answers: the hologram print under Assets.Fx.ScanPlane
		-- and the VenueFront shot) or VenueBuildShutter ("Shutter", option A: the roller shutter
		-- and the VenueCrane shot). The shutter starts this many beats before the swap; then the
		-- shutter roll, the crane rise, one build step per part and one light snap per step
		-- (>= 1 / Fx.MaxFlashHz).
		VenueBuildStyle = "Print",
		ShutterLeadBeats = 1,
		ShutterSeconds = 0.8,
		RiseSeconds = 1.2,
		BuildStepSeconds = 0.4,
		LightStepSeconds = 0.4,
		-- VOLT Entrance: the wall glitch fading to black, the reveal, the VS card.
		VoltGlitchSeconds = 0.9,
		VoltRevealSeconds = 0.3,
		VsCardSeconds = 1.1,
		-- Boss Victory.
		TrophyRiseSeconds = 1.0,
		VictoryPushSeconds = 1.0,
		-- VOLT's dizzy spin (StageFx.rivalPlay "win"): Rival_Spin's root pose never applies on the
		-- Meshy rig, so StageFx turns his model in RivalView. One full turn about his vertical axis
		-- over VoltTurnSeconds (Sine InOut), starting VoltTurnDelaySeconds into the clip, then a
		-- dizzy roll about his feet of VoltWobbleDegrees, rocking VoltWobbleHz times a second and
		-- fading out over VoltWobbleSeconds. Neither under Reduced Motion.
		VoltTurnDelaySeconds = 0.2,
		VoltTurnSeconds = 1.2,
		VoltWobbleDegrees = 6,
		VoltWobbleHz = 1.5,
		VoltWobbleSeconds = 1.6,
		-- Gear Unboxing: the screen close-up, the spot sweep and the sweep's spot brightness.
		UnboxScreenSeconds = 2.4,
		UnboxSweepSeconds = 1.0,
		UnboxSpotBrightness = 3,
		-- Tier-Ups: the ring's fade, how far it grows (x its start size), and the lasting glint's
		-- particle rate per tier above the first.
		TierRingSeconds = 0.6,
		TierRingGrow = 1.6,
		TierGlintRate = 0.5,
		-- In The Zone: the booth camera's FOV creep (degrees) over its beats, the crowd's HEY every
		-- this many beats, and the gold rings trailing the approach ring.
		ZoneCreepFov = 2,
		ZoneCreepBeats = 8,
		ZoneHeyEvery = 2,
		ZoneTrailRings = 3,
		ZoneExitBeats = 2, -- leaving the zone winds the creep and the trail down over these beats
		-- Fan Milestones: how far the run-in starts from the pit (studs) and its beats, the wave's
		-- beats across the pit, the phone sway's beats per side, and the phone-light parts at most.
		RunInStuds = 13,
		RunInBeats = 2,
		-- A booth's newly shown fans run in only once its owner's profile (the Fans attribute) has
		-- been there this long: the rises of a join or an owner change can land a frame later.
		RunInSettleSeconds = 1,
		WaveBeatsAcross = 2,
		PhoneSwayBeats = 4,
		PhoneLightsMax = 12,
		-- Run S4 (Showtime and ShowFx). A cutscene still plans its long version when its window falls
		-- short of the row's longSeconds by at most PlanSlackSeconds (the Gap reaches a client a
		-- network delay late) and then plays it time-scaled. A tap skips a cutscene only once
		-- SkipArmSeconds have passed after its bars arrive (ShowGui's SkipHint carries the same as its
		-- ShowAfterSeconds and wins when set), so the song's last taps never skip one. A boss row's
		-- result message may reach a client up to ResultWaitSeconds after its Gap begins; VOLT's
		-- panel waits that long for it.
		PlanSlackSeconds = 0.25,
		SkipArmSeconds = 0.8,
		ResultWaitSeconds = 0.5,
		-- Venue Unlock: the shutter rolling up (FD3.1, 0.5 s), the hero shot's move, the short
		-- version's shutter, build step and light step (FD3.1: 0.4 s, 0.15 s a part, 0.34 s a step,
		-- the last >= 1 / Fx.MaxFlashHz), and the shutter's gap in front of the backdrop's face.
		ShutterUpSeconds = 0.5,
		HeroShotSeconds = 1.0,
		ShortShutterSeconds = 0.4,
		ShortBuildStepSeconds = 0.15,
		ShortLightStepSeconds = 0.34,
		ShutterGapStuds = 0.2,
		-- VOLT Entrance: the VoltWall shot's move (FD3.2), and how many times a second the glitch's
		-- slices may step at most, whatever the Glitch's StepHz says (decision 8: photosensitivity).
		VoltShotSeconds = 1.0,
		GlitchMaxStepHz = 2,
		-- Boss Victory: the trophy starts this far below the NamePlate's top (y 3 under a 6.3 top, the
		-- build HANDOFF); VOLT's short-circuit sparks fly in this many passes, this far apart.
		TrophyRiseStuds = 3.3,
		SparkPasses = 2,
		SparkPassGapSeconds = 0.34,
		-- Gear Unboxing: the ticker icon's sweep band starts this long after the pop-out and crosses it
		-- in this long (build HANDOFF 7.2).
		IconSweepDelaySeconds = 0.1,
		IconSweepSeconds = 0.6,
		-- Fan Milestones: a phone light hangs this far above the hand that holds it.
		PhoneLiftStuds = 0.3,
	},

	-- Showtime's timelines (reports/c2/roblox-architect-showtime.md FD3 with the Game Master's
	-- decisions of 2026-10-26; run S4): when each step of a moment's version runs, in seconds from
	-- its anchor. Venue Unlock's anchor is the swap at its Gap's start (its window opened
	-- Showtime.ShutterLeadBeats before, on the old track's first closing beat); every other
	-- cutscene's is its start in the Gap. "done" ends the version (the HUD comes back over
	-- Motion.Settle). The Reduced Motion versions of VOLT Entrance and Boss Victory keep the long
	-- times with cross-fades for the camera moves. A shrunk window plays a timeline time-scaled
	-- (Showtime.MinTimeScale and up). FanMilestone counts beats.
	ShowTimes = {
		VenueUnlock = {
			long = { shutterUp = 1.2, build = 1.6, hero = 3.6, card = 4.8, done = 6.4 },
			short = { shutterUp = 0, build = 0.4, hero = 1.3, card = 1.8, done = 3.0 },
			rm = {
				fade = 0.3,
				shutterUp = 1.2,
				build = 1.6,
				hero = 3.6,
				card = 4.8,
				fadeHome = 6.0,
				done = 6.4,
			},
		},
		-- decision 2: the glitch to black (0 - Showtime.VoltGlitchSeconds), the pixel shades, the
		-- reveal with Rival_Challenge cued so its forward point lands at `point`, the VS card after
		-- it, the camera home at `release`.
		VoltEntrance = {
			long = { reveal = 1.6, point = 3.3, vs = 3.35, release = 3.8, done = 4.2 },
			short = { point = 1.0, vs = 1.05, done = 2.4 },
		},
		-- decision 3: Rival_Spin at the Gap's start (StageFx turns, wobbles and bows him); his bow
		-- lands at `bow`, before the card leaves at `release`.
		BossVictory = {
			long = {
				fire = 0.3,
				spin = 0.6,
				push = 1.4,
				trophy = 1.8,
				pose = 2.1,
				card = 2.4,
				bow = 4.2,
				release = 4.4,
				done = 4.6,
			},
			short = {
				fire = 0.3,
				spin = 0.3,
				trophy = 0.8,
				card = 1.0,
				pose = 1.8,
				bow = 2.4,
				release = 2.6,
				done = 3.0,
			},
		},
		BossLoss = {
			short = { bow = 0.3, card = 0.4, release = 2.6, done = 3.0 },
		},
		GearUnbox = { sweep = 0.1 },
		FanMilestone = { waveBeats = 2 },
	},

	-- The readability floor: the dark scene never goes muddy or black. Main's lightFloor() and the
	-- playtester read it; luma = LumaWeights . (R, G, B) on 0..1 channels.
	LightFloor = {
		MinBrightness = 1,
		MinAmbientLuma = 0.28,
		MinOutdoorLuma = 0.33,
		MinExposure = 0,
		MaxExposure = 0.6,
		MaxGradeContrast = 0.2,
		MinBloomThreshold = 1.2,
		MaxAtmosphereDensity = 0.3,
		MinFillBrightness = 1,
		MinTintLuma = 0.85,
		LumaWeights = { 0.2126, 0.7152, 0.0722 },
	},

	Monetization = {
		ReceiptLedgerSize = 100,
		PassRetryAttempts = 3,
		PassRetrySeconds = 2,
		ReceiptLoadWaitSeconds = 60, -- (port) ProcessReceipt waits this long for a loading profile
		PriceRetryRoundSeconds = 60, -- (port) a failed Price_<Key> lookup is tried again this often
	},

	Analytics = {
		StudioLogSize = 50,
		-- Hit and Passive Cheers are summed per player and logged once per this many seconds and on
		-- leave: AnalyticsService allows 120 + 20 x CCU requests per minute per server.
		EconomyFlushSeconds = 60,
		-- A client may send Settings_Set 5 times a second, so CalibrationApplied logs at most once per
		-- player per this many seconds.
		CalibrationLogGapSeconds = 60,
	},

	-- The crowd's three tiers (rev 3 A5 and D1-D2).
	Crowd = {
		NearRigsLow = 6,
		NearRigsMid = 12,
		NearRigsHigh = 24,
		MidPoolLow = 18,
		MidPoolMid = 30,
		MidPoolHigh = 36,
		MidBoothRadius = 1, -- booths either side of yours that get rigid fans
		NearMaxDistance = 40, -- studs from the camera (your pit is 16-26)
		ReassignBeats = 4, -- LOD swaps only on bar lines, never mid-bar
		LodHysteresisRanks = 2, -- a slot keeps its tier until it falls more than this out of rank
		BobStuds = 0.35,
		JumpStuds = 1.2,
		RowBobStuds = 0.25,
		TiltDegrees = 12,
		ArmedFieldBobFactor = 1.5, -- field rows bob this much more while a drop is armed (rev 3 E4)
		RmBobFactor = 0.5, -- Reduced Motion bob for mid and impostor fans (rev 3 E6)
		-- Near rigs lose their pelvis motion (the Animator never applies the root bone; reports/10
		-- finding 32), so CrowdFx adds it back (luau-scripter run 4): Crowd_Jump's hop is the clip's
		-- own Hips height in studs above standing at even steps across the clip (AnimProbe of the
		-- imported clip, 1/6 s apart; apex 1.08 at 1.83 s, landing crouch -0.82); each looped clip dips
		-- this far on its beat, half the source's measured hip range (world-builder-clip-fix #1).
		JumpHopCurve = {
			0,
			-0.01,
			-0.04,
			-0.15,
			0.14,
			0.28,
			-0.05,
			-0.54,
			-0.51,
			0.31,
			0.94,
			1.08,
			0.66,
			-0.37,
			-0.82,
			-0.73,
			-0.33,
			-0.07,
			-0.02,
			-0.03,
			-0.04,
			-0.04,
			-0.03,
		},
		HipBobStuds = {
			Crowd_Groove = 0.34,
			Crowd_Dance = 0.14,
			Crowd_Cheer = 0.17,
			Crowd_FistPump = 0.12,
			-- Showtime's crowd clips (reports/c2 FD5): half the vertical range of each source clip's
			-- Hips over its fixed loop (world-builder-2-clip-fix.md section E); Crowd_Sway's pelvis
			-- does not move.
			Crowd_Run = 0.036,
			Crowd_HandWave = 0.041,
			Crowd_Sway = 0,
		} :: { [string]: number },
	},

	-- AnimSync: beat-locked clips (rev 3 E2). A clip plays between MinSpeed and MaxSpeed: its beats
	-- per loop double or halve until it fits, but half time (Motion.BeatHalveFromBpm) is never
	-- halved back. MinSpeed 0.59 (buglist #15) held the 13-beat grooves' half time at a 150 BPM
	-- boss (0.593x); at the boss row's measured 145.13 they play 0.574x, half time winning.
	Anim = {
		MinSpeed = 0.59,
		MaxSpeed = 1.6,
		ResyncBeats = 4,
		ResyncToleranceBeats = 0.1,
		FadeSeconds = 0.15,
		RmWeight = 0.5, -- the Reduced Motion weight of a Content.Anims row with rmDamped true
	},

	Perf = {
		PreloadOwnFirst = true, -- your own booth's templates load before the others
	},

	-- Main's boot asserts and DevHooks AssetAudit (rev 3 A3; rev 3.1 RB14).
	Audit = {
		VenueMaxParts = 6,
		VenueHalfWidth = 11.5, -- a venue's bounding box stays within local x +-this,
		VenueMinY = -0.5, -- local y from this
		VenueMaxY = 18.5, -- to this,
		VenueHalfDepth = 2.5, -- and local z +-this
		ScreenPixelsPerStud = 100, -- every PanelGui and JumboGui
	},
}

-- Every Audio.SfxShape row names an Audio.Sfx key and stays in range, checked once at load so a
-- typo fails in Studio, not in play.
for key, shape in Balance.Audio.SfxShape do
	local startAt = shape.startAt or 0
	local stopAfter = shape.stopAfter
	local volume = shape.volume or 1
	assert(Balance.Audio.Sfx[key] ~= nil, "Balance: Audio.SfxShape names no Sfx key " .. key)
	assert(
		startAt >= 0
			and (stopAfter == nil or stopAfter > 0)
			and volume > 0
			and volume <= Balance.Audio.SfxShapeMaxVolume,
		"Balance: Audio.SfxShape " .. key .. " is out of range"
	)
end

export type Balance = typeof(Balance)

return deepFreeze(Balance)
