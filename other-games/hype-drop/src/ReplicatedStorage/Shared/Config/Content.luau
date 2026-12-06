--!strict
-- Content: the rows of HYPE DROP (architecture.md revision 2, Config "Content tables" A:695-828;
-- revision 3 A5 and E3 in reports/06; the DJ_GrooveRm row from reports/10 line 110), plus the
-- attribute, value, tag, remote and tutorial-step names the server and the client share, and the
-- fixed words the code writes. Requires nothing. Frozen. Array order is a contract: it is the index
-- every remote and Ui_Notify carries (Gear_Buy gearIndex, Settings_Set settingIndex,
-- Style_SelectGlow glowIndex, Boost_Use boostIndex, Ui_Notify messageIndex and its content
-- indices). Append rows; never reorder or remove a shipped row.
--
-- Ui_Notify(messageIndex, a?, b?, c?, displayName?) carries numbers only, plus a DisplayName in
-- shouts. {a}, {b} and {c} are the number slots (shown through RhythmMath.formatNumber). A named
-- placeholder takes the next free number slot in reading order and carries a content index: {gear}
-- Gear, {venue} Venues, {rival} Rivals, {glow} Glows, {track} Tracks, {product}
-- Products.DevProducts (PurchaseThanks) or Products.Passes (PassActive); {name} is displayName.
-- The slots per message: GearLanded a gear; DropPayout a Cheers, b Fans, c 1 for a Perfect Drop
-- (shown as the payout card, never a toast); VenueReady and VenueBooked a venue; ShoutVenue a venue
-- plus displayName; HeadlineBonus a Cheers, b Fans; BossCleared a Cheers, b Fans, c rival;
-- BossLost a rival; ShoutBoss a DJ count, b rival; FanMail a Cheers; StreakDay a day, b Cheers;
-- GlowUnlocked a glow; RequestTrack a track; PurchaseThanks a dev product; PassActive a pass;
-- ChapterCleared a chapter ({chapter} Chapters); RecordFreed a setlist ({setlist} Setlists).
-- NotSaved, StageFull and TeleportFailed carry nothing. Every glyph is Emoji 12 or older.
--
-- Showtime (reports/c2/roblox-architect-showtime.md FD7) adds the Moments, Shots, FanMilestones and
-- CrowdMoods tables, the Venues showTitle, the RivalClips bow, its Anims rows and the Show* Copy;
-- the Game Master's decisions of 2026-10-26 add the VenueFront shot, two milestones, the build's
-- Copy rows (reports/c2/experience-designer-build.md) and the measured Meshy clip rows.
--
-- The story build "The Forever Loop" (reports/c4/roblox-architect-story.md, Config) adds the Modes,
-- Setlists, Chapters, StoryMarks, Cast and Scenes tables, four story-only boss Tracks (arena = false,
-- stand-ins of boss1's audio), two Rivals, three Moments, ten Shots (and every Shot's frame), two
-- CrowdMoods, three Messages and remotes, the story Values, Attributes and Copy (every dialogue line
-- is a Copy key: no free text anywhere). Chapters that are not ready yet are checked only when they
-- become ready. A Setlists anthem slot points at a stand-in row (standIn true) until the real song
-- arrives: add the Tracks row with id = anthemKey, point anthem at it, set standIn false.
--
-- The story cast's actors (reports/c5/roblox-architect-cast-actors.md, cycle 5) add the Cast actor
-- facing and visor fields (HOOPLA and KNOX as their Meshy rigs), the ActorStates and ActorClips
-- tables, six acting Anims rows, two StoryMarks, the HooplaClose shot, the actor steps and
-- re-places in P2, P3 and C1_1-C1_3 (no scene's seconds change) and the actors' test-hook
-- Attributes. world-builder run 6 (reports/c5/world-builder-6-cast-fit.md) measured the facing,
-- the visor rows, DeckLeft and DeckRight, and the KnoxClose, HooplaClose and StoryWide rows.

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

export type Track = {
	id: string,
	displayName: string,
	kind: string, -- Values.KindSet | Values.KindBoss
	difficulty: string, -- a Balance.Rhythm.Windows key
	rival: number, -- 0, or a Rivals index (boss rows)
	soundId: number, -- 0 = silent until a licensed-library id is verified (content/assets.json)
	bpm: number,
	audioOffset: number, -- seconds into the audio at beat 0 (measured with the music)
	lengthBeats: number,
	pattern: string, -- "1" a tap beat, "0" a rest; repeats from beat 0
	musicDrops: { number }, -- beats where the track's own drop lands (headline alignment)
	clearHits: number, -- boss rows: boss hits that beat the rival
	rewardHits: number, -- boss rows: the win's Cheers in perHitBase units
	fansReward: number, -- boss rows: the win's Fans before the venue's fanMult
	availableFrom: number, -- os.time(); 0 = always
	availableUntil: number, -- os.time(); 0 = always
	arena: boolean?, -- false = a story-only row the arena never plays (nil = an arena row)
	standIn: string?, -- the Tracks id whose audio a stand-in row borrows (story boss rows)
}

export type RivalClips = {
	intro: string, -- Anims keys
	loop: string,
	win: string,
	lose: string,
	bow: string, -- after the win, a good sport (Boss Victory)
}

export type Rival = {
	id: string,
	displayName: string,
	pixels: { string }, -- 12 rows of 12 letters: the mandatory pixel-portrait fallback
	letters: { [string]: string }, -- letter -> Palette key ("" = empty)
	tugHex: string,
	rigKey: string, -- a ReplicatedStorage.Assets.Rigs child; "" = pixels only (rev 3 A1 #16)
	clips: RivalClips,
}

export type Gear = {
	id: string, -- the template name and the anchor name (Anchor_<id>)
	displayName: string,
	icon: string,
	effect: string, -- a GearEffects value
	perLevel: number,
	words: string, -- the Gear panel EffectLabel
	baseCost: number,
	costGrowth: number, -- level n -> n + 1 costs floor(baseCost x costGrowth ^ n)
	venueMin: number, -- the first venue index that sells it
	parts: number, -- BaseParts in its template (Main asserts it; rev 3 A1 #17)
}

export type Venue = {
	id: string,
	displayName: string,
	fansRequired: number,
	mult: number, -- the Cheers multiplier
	fanMult: number,
	levelCap: number, -- the highest gear level here
	pitBase: number, -- pit fans before gear adds more
	crowdLabel: string,
	newGearText: string,
	accentHex: string,
	gradeTint: string, -- the VenueGrade TintColor (luma >= Balance.LightFloor.MinTintLuma)
	crowdRows: number, -- CrowdField rows shown (rev 3 A5)
	pulseParts: { string }, -- backdrop part names StageFx pulses on the beat (rev 3 A5)
	crowdBedMult: number, -- x Balance.Audio.CrowdBedVolume (rev 3 A5)
	showTitle: string, -- the Venue Unlock title card (Showtime)
}

export type ComboTier = {
	minCombo: number,
	mult: number,
	label: string,
	hex: string,
	aura: number, -- 0 none, then 1..3 sizes
}

export type Glow = {
	id: string,
	displayName: string,
	hex: string,
	unlockKind: string, -- "free" | "boss" | "streak" | "venue" | "pass"
	unlockValue: number | string, -- boss clears, streak days or a venue index; a pass key; 0 free
}

export type StreakDay = {
	rewardHits: number, -- the day's Cheers in perHitBase units
	glowId: string?, -- a Glows id the day unlocks
}

export type Setting = {
	key: string, -- the profile settings key and the Set_<key> attribute
	min: number,
	max: number,
	default: number,
}

export type Boost = {
	id: string,
	displayName: string,
	icon: string,
	field: string, -- the profile boosts field
}

export type Message = { id: string, text: string }

-- One clip of the animation library (rev 3 E3). beatsPerLoop is measured by AnimProbe; a row
-- whose E3 b is "-" (no beat structure) carries 1, which satisfies A3 #8 and lets E2's doubling
-- pick a speed in Balance.Anim.MinSpeed..MaxSpeed. hitSeconds is the clip time that lands on the
-- cue beat. priority is an Enum.AnimationPriority name; AnimSync sets every track's Priority from
-- it. Under Reduced Motion AnimSync plays rmKey instead, at weight Balance.Anim.RmWeight when
-- rmDamped is true and at full weight otherwise (E3 and E6; DJ_Groove's own RM clip DJ_GrooveRm
-- plays at full weight, reports/10 line 110).
export type Anim = {
	key: string, -- a Config.Assets.Animations key
	beatsPerLoop: number,
	hitSeconds: number,
	looped: boolean,
	priority: string,
	rmKey: string,
	rmDamped: boolean,
}

-- One Showtime moment: its queue priority (higher plays first), the seconds its long and short
-- versions need (0 = it has no such version), whether it takes the camera and whether a tap skips
-- it. The client director (Showtime) plays the timelines; the server only lengthens the Gap.
export type Moment = {
	id: string,
	kind: string, -- Values.MomentCutscene | MomentFlourish | MomentCount
	priority: number,
	longSeconds: number,
	shortSeconds: number,
	camera: boolean,
	skippable: boolean,
}

-- A Showtime camera shot (CameraRig): eye and look are { x offset from the booth's centre x,
-- world y, world z } for frame "booth" (with no booth such a shot is skipped), or absolute world
-- { x, y, z } for frame "world" (the story's booth-less shots); fov in degrees.
export type Shot = {
	id: string,
	frame: string, -- Values.ShotBooth | ShotWorld
	eye: { number },
	look: { number },
	fov: number,
}

-- A lifetime Fans threshold: crossing it plays the Fan Milestone moment, and every row the owner has
-- reached adds pitBonus pit fans (StageService, FansVisible). More rows are content, not code.
export type FanMilestone = {
	fans: number,
	pitBonus: number,
	title: string,
}

-- A crowd mood Showtime asks CrowdFx for: the near rigs' clip, when the mid and impostor fans raise
-- their hands (a Values.MoodUp* value) and whether they hop. Drop moods always win over these.
export type CrowdMood = {
	id: string,
	nearKey: string, -- an Anims key
	upOn: string,
	hop: boolean,
}

-- The story (reports/c4/roblox-architect-story.md, Types). A mode on the title; a chapter's flow
-- steps (scene: ref a Scenes id, goal ""; track: ref a Tracks id, goal a Values.Goal* value).
export type Mode = { id: string, label: string } -- id a Values.Mode*; label a Copy key
export type FlowStep = { kind: string, ref: string, goal: string }
export type Chapter = {
	id: string,
	displayName: string,
	label: string, -- a Copy key
	venue: number, -- the Venues index you must have booked
	setlist: string, -- a Setlists id
	boss: number, -- 0, or the Rivals index of the chapter's boss
	ready: boolean, -- false: COMING SOON (its flow is checked once it is ready)
	flow: { FlowStep },
}
export type Setlist = {
	id: string,
	displayName: string, -- the anthem's title
	venue: number,
	tracks: { string }, -- Tracks ids
	anthem: string, -- the Tracks id that plays the anthem now (a stand-in while standIn is true)
	anthemKey: string, -- the real song's future Tracks id; records are keyed by it
	standIn: boolean,
	boss: string, -- "" or a boss Tracks id
}
export type CastActor = {
	asset: string,
	folder: string,
	scale: number,
	tint: string,
	-- degrees added to a mark's yaw so yaw 0 faces +Z: 180 for FanRig clones and Assets.Rigs (their
	-- pivots face -Z), 0 for props
	facing: number,
	-- the LoopVisor's centre in studs below the mesh top, at scale 1; nil = 0.75 (a FanRig)
	visorDrop: number?,
	visorWidth: number?, -- the LoopVisor's width in studs at scale 1; nil = 1.1 (a FanRig)
	-- the LoopVisor's camera-space offset toward the camera in studs (StudsOffset z), so the face
	-- does not hide it; nil = 0 (a FanRig)
	visorFront: number?,
}
-- An actor state a scene or a line can ask for. kind: Values.ActStance (a loop the actor stands
-- in), ActPose (a held still frame), ActMove (a one-shot). fallback: an Anims key played when the
-- actor has no row for the state or its clip is unpublished ("" = see StoryCast's rules M1-M8).
export type ActorState = { id: string, kind: string, fallback: string }
-- One actor's clip for one state. fromSeconds: where a move starts or which frame a pose holds;
-- restStart: the played frame at fromSeconds is the rest pose (short fade) or not (long fade);
-- phaseBeats: a stance's loop phase (two actors on one clip never move in lockstep).
export type ActorClip = {
	cast: string,
	state: string,
	key: string,
	fromSeconds: number,
	restStart: boolean,
	phaseBeats: number,
}
export type Cast = {
	id: string,
	displayName: string,
	kind: string, -- Values.CastSpeaker | CastProp
	rival: number, -- 0, or a Rivals index (empty pixels: that rival's portrait)
	pixels: { string }, -- 12 rows of 12 letters, or {} (props, rival portraits)
	loopedPixels: { string }, -- the looped portrait (VOLT's visor band), or {}
	letters: { [string]: string }, -- letter -> Palette key ("" = empty)
	accent: string, -- a Palette key (speakers), "" for props
	actor: CastActor, -- asset "" = no 3D actor
}
export type SceneStep = { at: number, kind: string, ref: string, speaker: string, arg: string }
export type Scene = {
	id: string,
	chapter: number, -- the Chapters index it belongs to, 0 = shared (the retries)
	moment: string, -- a Moments id (ColdOpen or StoryScene)
	seconds: number,
	bed: string, -- "" or the Tracks id that loops under it
	title: string, -- a Copy key
	steps: { SceneStep },
}
export type StoryMark = { id: string, x: number, y: number, z: number, yaw: number } -- booth-relative

-- The Afterglow palette: the seven swatches, four world shades and two crowd skins. Neon parts,
-- EmissiveTint and SurfaceGui colours use these exactly (rev 3 A1 #15).
local Palette: { [string]: string } = {
	NightInk = "#0B0716",
	StagePurple = "#1E1236",
	AuraMagenta = "#FF3DA8",
	LaserCyan = "#2EF2FF",
	Ultraviolet = "#8A5CFF",
	PerfectGold = "#FFD34D",
	ChromeWhite = "#F2EEFF",
	DeckPurple = "#2A1C4A",
	EdgePurple = "#3A2860",
	TrussViolet = "#4A4066",
	ChromeShade = "#C9C2E6",
	SkinLight = "#E8B98F",
	SkinDeep = "#A86B44",
	-- The story (Cast portraits and the looped fans).
	HairBrown = "#5A3A22",
	SunsetOrange = "#FF9A3D",
	LoopTint = "#9FEFFF",
}

-- Shared string values (attribute values, row kinds, difficulties).
local Values = {
	DataLoading = "Loading",
	DataReady = "Ready",
	DataUnsaved = "Unsaved",
	SetGap = "Gap",
	SetPlaying = "Playing",
	KindSet = "set",
	KindBoss = "boss",
	DifficultyEasy = "Easy",
	DifficultyNormal = "Normal",
	DevWindowSlot = "slot",
	DevWindowNormal = "normal",
	-- Showtime: the Moments kinds; the versions a moment plays in (the client's ShowtimeLast and
	-- DevHooks Showtime; "auto" lets the director choose); the CrowdMoods upOn values.
	MomentCutscene = "cutscene",
	MomentFlourish = "flourish",
	MomentCount = "count",
	VersionLong = "long",
	VersionShort = "short",
	VersionRm = "rm",
	VersionCard = "card",
	VersionAuto = "auto",
	MoodUpBeat = "beat",
	MoodUpHey = "hey",
	MoodUpWave = "wave",
	MoodUpNone = "none",
	-- Balance.Showtime.VenueBuildStyle's two values: the hologram print (call 1 B) and the roller
	-- shutter (call 1 A).
	VenueBuildPrint = "Print",
	VenueBuildShutter = "Shutter",
	-- The story: SetState in a scene hold or at the menu; the server modes; a chapter's flow kinds
	-- and track goals; the scene step kinds and their args; the Shots frames; the Cast kinds; the
	-- CrowdMoods upOn of the looped and still pits (no hands).
	SetScene = "Scene",
	ModeArena = "Arena",
	ModeStory = "Story",
	FlowScene = "scene",
	FlowTrack = "track",
	GoalDrop = "drop",
	GoalFree = "free",
	GoalWin = "win",
	GoalSong = "song",
	GoalRing = "ring",
	StepShot = "shot",
	StepLine = "line",
	StepActor = "actor",
	StepDj = "dj",
	StepCrowd = "crowd",
	StepWall = "wall",
	StepFx = "fx",
	StepSfx = "sfx",
	StepWait = "wait",
	ActorLoop = "loop",
	ActorFree = "free",
	ActorLeave = "leave",
	LineLooped = "looped",
	ShotCut = "cut",
	CrowdAll = "all",
	ShotBooth = "booth",
	ShotWorld = "world",
	CastSpeaker = "speaker",
	CastProp = "prop",
	MoodUpNever = "never",
	-- The story's actors (reports/c5/roblox-architect-cast-actors.md): the ActorStates kinds and
	-- the four state ids the code reads (gasp, hype, block and yes exist only as rows).
	ActStance = "stance",
	ActPose = "pose",
	ActMove = "move",
	StateIdle = "idle",
	StateDance = "dance",
	StateStill = "still",
	StateTalk = "talk",
}

-- The gear effect kinds (Gear.effect): RhythmMath.sums adds perLevel x level into each.
local GearEffects = {
	Hit = "hit",
	Passive = "passive",
	Meter = "meter",
	Drop = "drop",
	Length = "length",
}

-- The DJ set. BPM, audioOffset and musicDrops follow the chosen music, never the other way;
-- soundId 0 is silent and the game is fully playable on the ring and the BeatClick.
-- The music is APM Music's (content/audio-candidates.json, first pick per row; all in
-- content/assets.json verified). Measured in Studio Edit (cycle 2, luau-scripter run S2): an
-- AudioPlayer wired only to an AudioAnalyzer under CoreGui, the whole track at 60 samples a second,
-- kick onsets from the spectrum's lowest three bins (0-140 Hz), a least-squares beat grid over every
-- onset within 40 ms of it. bpm is the grid's tempo (rounded where the drift over the row stays under
-- 3 ms); audioOffset is a kick on a phrase-start downbeat, so the game's bars and 16-beat phrases fall
-- on the music's (rev 3 decision 21); musicDrops are the beats where the music lifts after a break or
-- a new section enters.
local Tracks: { Track } = {
	{
		-- "I Told You - Instrumental" (Javin Flex), measured 99.997 BPM: from its 9th beat (the full
		-- groove after a 2-bar intro); a 1-bar break, then the lift at 64.
		id = "warmup",
		displayName = "Warm-Up",
		kind = "set",
		difficulty = "Normal",
		rival = 0,
		soundId = 1843527768,
		bpm = 100,
		audioOffset = 4.933,
		lengthBeats = 112,
		pattern = "1",
		musicDrops = { 64 },
		clearHits = 0,
		rewardHits = 0,
		fansReward = 0,
		availableFrom = 0,
		availableUntil = 0,
	},
	{
		-- "Realize U (non vocal) OL" (Gary Scargill), measured 120.005 BPM: from the first steady kick
		-- after the 12 s intro; the hook section enters at 32.
		id = "groove",
		displayName = "Groove Line",
		kind = "set",
		difficulty = "Normal",
		rival = 0,
		soundId = 1837679311,
		bpm = 120,
		audioOffset = 12.296,
		lengthBeats = 128,
		pattern = "1",
		musicDrops = { 32 },
		clearHits = 0,
		rewardHits = 0,
		fansReward = 0,
		availableFrom = 0,
		availableUntil = 0,
	},
	{
		-- "Knock Down Tech A" (Mark Nolan), measured 128.999 BPM (the design's 128 takes the music's
		-- 129): from its first drop (the bass enters, 15.1 s); a bass-out break and build, then the
		-- second drop at 64.
		id = "neon",
		displayName = "Neon Rush",
		kind = "set",
		difficulty = "Normal",
		rival = 0,
		soundId = 1847478967,
		bpm = 129,
		audioOffset = 15.094,
		lengthBeats = 128,
		pattern = "1",
		musicDrops = { 64 },
		clearHits = 0,
		rewardHits = 0,
		fansReward = 0,
		availableFrom = 0,
		availableUntil = 0,
	},
	{
		-- "Move It Up (B)" (Richard John Cottle), measured 124.625 BPM (the design's 124 takes the
		-- music's): from the first kick; the hook enters at 80, a 2-bar fill lands at 112.
		id = "bounce",
		displayName = "Big Bounce",
		kind = "set",
		difficulty = "Normal",
		rival = 0,
		soundId = 1840389526,
		bpm = 124.625,
		audioOffset = 0.461,
		lengthBeats = 124,
		pattern = "1",
		musicDrops = { 80, 112 },
		clearHits = 0,
		rewardHits = 0,
		fansReward = 0,
		availableFrom = 0,
		availableUntil = 0,
	},
	{
		-- "Banger Twice" (Voodoo Don): a kick on every beat, so 145, not the 72 half-time reading. Its
		-- tempo is steady only in the first 44 s (later sections drift), where it measures 145.13 BPM;
		-- the row (96 beats, 39.7 s) plays from the first kick and stays inside that stretch. The
		-- design's 150 takes the music's 145.13; Motion.BeatHalveFromBpm 145 keeps its half time.
		-- The bass deepens at 64.
		id = "boss1",
		displayName = "Midnight Rush",
		kind = "boss",
		difficulty = "Normal",
		rival = 1,
		soundId = 1842788821,
		bpm = 145.13,
		audioOffset = 0.026,
		lengthBeats = 96,
		pattern = "1101",
		musicDrops = { 64 },
		clearHits = 54,
		rewardHits = 150,
		fansReward = 200,
		availableFrom = 0,
		availableUntil = 0,
	},
	-- The story's boss rows (story only: arena = false). Stand-ins of boss1's audio until each
	-- boss gets its own song (standIn); same tempo, pattern and clear rule as boss1.
	{
		id = "frostset",
		displayName = "Frozen Field",
		kind = "boss",
		difficulty = "Normal",
		rival = 2,
		soundId = 1842788821,
		bpm = 145.13,
		audioOffset = 0.026,
		lengthBeats = 96,
		pattern = "1101",
		musicDrops = { 64 },
		clearHits = 54,
		rewardHits = 150,
		fansReward = 200,
		availableFrom = 0,
		availableUntil = 0,
		arena = false,
		standIn = "boss1",
	},
	{
		id = "plumeset",
		displayName = "Band in a Loop",
		kind = "boss",
		difficulty = "Normal",
		rival = 3,
		soundId = 1842788821,
		bpm = 145.13,
		audioOffset = 0.026,
		lengthBeats = 96,
		pattern = "1101",
		musicDrops = { 64 },
		clearHits = 54,
		rewardHits = 150,
		fansReward = 200,
		availableFrom = 0,
		availableUntil = 0,
		arena = false,
		standIn = "boss1",
	},
	{
		id = "voltset",
		displayName = "VOLT Live",
		kind = "boss",
		difficulty = "Normal",
		rival = 1,
		soundId = 1842788821,
		bpm = 145.13,
		audioOffset = 0.026,
		lengthBeats = 96,
		pattern = "1101",
		musicDrops = { 64 },
		clearHits = 54,
		rewardHits = 150,
		fansReward = 200,
		availableFrom = 0,
		availableUntil = 0,
		arena = false,
		standIn = "boss1",
	},
	{
		id = "voltfinale",
		displayName = "The Broadcast",
		kind = "boss",
		difficulty = "Normal",
		rival = 1,
		soundId = 1842788821,
		bpm = 145.13,
		audioOffset = 0.026,
		lengthBeats = 96,
		pattern = "1101",
		musicDrops = { 64 },
		clearHits = 54,
		rewardHits = 150,
		fansReward = 200,
		availableFrom = 0,
		availableUntil = 0,
		arena = false,
		standIn = "boss1",
	},
}

-- DJ VOLT, a friendly chrome robot DJ with a gold lightning-bolt quiff, cyan-glint shades and a
-- magenta grin. ui-designer may refine the pixels; the shape of the row does not change.
local Rivals: { Rival } = {
	{
		id = "volt",
		displayName = "DJ VOLT",
		pixels = {
			"....GGG.....",
			"...GGG.GG...",
			"..WWWWWWWW..",
			".WWWWWWWWWW.",
			".WKKKKKKKKW.",
			".WKCCKKCCKW.",
			".WKKKKKKKKW.",
			".WWWWWWWWWW.",
			".WWMWWWWMWW.",
			".WWWMMMMWWW.",
			"..WWWWWWWW..",
			"...UUUUUU...",
		},
		letters = {
			G = "PerfectGold",
			W = "ChromeWhite",
			K = "NightInk",
			C = "LaserCyan",
			M = "AuraMagenta",
			U = "Ultraviolet",
			["."] = "",
		},
		tugHex = "#2EF2FF",
		rigKey = "Volt",
		-- Showtime's clips (reports/c2 FD7), switched in the edit that recorded their verified ids:
		-- the finger wag on his entrance, the dizzy spin when you win, the dance when you lose.
		clips = {
			intro = "Rival_Challenge",
			loop = "Rival_Groove",
			win = "Rival_Spin",
			lose = "Rival_Dance",
			bow = "Rival_Bow",
		},
	},
	-- The story's looped DJs (pixel portraits only; their clips are VOLT's keys, unused without a rig).
	{
		id = "frost",
		displayName = "DJ FROST",
		pixels = {
			"...FFFFFF...",
			".FFFFFFFFFF.",
			"CFFFFFFFFFFC",
			"CFWWWWWWWWFC",
			"CFWKWWWWKWFC",
			"CFWWWWWWWWFC",
			".FWWWWWWWWF.",
			".FWKWWWWKWF.",
			".FWWKKKKWWF.",
			".FFFFFFFFFF.",
			"..MMMMMMMM..",
			".MMMMMMMMMM.",
		},
		letters = {
			F = "ChromeShade",
			C = "LaserCyan",
			W = "ChromeWhite",
			K = "NightInk",
			M = "AuraMagenta",
			["."] = "",
		},
		tugHex = "#9FEFFF",
		rigKey = "",
		clips = {
			intro = "Rival_Challenge",
			loop = "Rival_Groove",
			win = "Rival_Spin",
			lose = "Rival_Dance",
			bow = "Rival_Bow",
		},
	},
	{
		id = "plume",
		displayName = "DJ PLUME",
		pixels = {
			".....GG.....",
			"....GGGG....",
			"...UUUUUU...",
			"...UUUUUU...",
			"..UUUUUUUU..",
			"..GGGGGGGG..",
			"..SSSSSSSS..",
			"..SKSSSSKS..",
			"..SMSSSSMS..",
			"..SSMMMMSS..",
			"..GSSSSSSG..",
			".CCCCCCCCCC.",
		},
		letters = {
			G = "PerfectGold",
			U = "Ultraviolet",
			S = "SkinLight",
			K = "NightInk",
			M = "AuraMagenta",
			C = "LaserCyan",
			["."] = "",
		},
		tugHex = "#FF3DA8",
		rigKey = "",
		clips = {
			intro = "Rival_Challenge",
			loop = "Rival_Groove",
			win = "Rival_Spin",
			lose = "Rival_Dance",
			bow = "Rival_Bow",
		},
	},
}

-- Stage gear. The template key and the anchor name both equal id; parts never change with level.
local Gear: { Gear } = {
	{
		id = "lightbars",
		displayName = "Light Bar",
		icon = "💡",
		effect = "hit",
		perLevel = 1,
		words = "+1 👏 per tap",
		baseCost = 50,
		costGrowth = 1.6,
		venueMin = 1,
		parts = 4,
	},
	{
		id = "haze",
		displayName = "Fog Machine",
		icon = "☁️",
		effect = "meter",
		perLevel = 0.05,
		words = "Hype fills faster",
		baseCost = 150,
		costGrowth = 1.6,
		venueMin = 1,
		parts = 2,
	},
	{
		id = "speakers",
		displayName = "Bass Stacks",
		icon = "🔊",
		effect = "hit",
		perLevel = 3,
		words = "+3 👏 per tap",
		baseCost = 400,
		costGrowth = 1.6,
		venueMin = 1,
		parts = 4,
	},
	{
		id = "confetti",
		displayName = "Confetti Cannon",
		icon = "🎉",
		effect = "length",
		perLevel = 0.4,
		words = "Drops last longer",
		baseCost = 1000,
		costGrowth = 1.65,
		venueMin = 1,
		parts = 2,
	},
	{
		id = "lasers",
		displayName = "Laser Rig",
		icon = "🔦",
		effect = "drop",
		perLevel = 0.25,
		words = "Drops pay more",
		baseCost = 6000,
		costGrowth = 1.6,
		venueMin = 2,
		parts = 2,
	},
	{
		id = "ledpanels",
		displayName = "LED Wall",
		icon = "📺",
		effect = "passive",
		perLevel = 5,
		words = "+5 👏 every beat",
		baseCost = 15000,
		costGrowth = 1.6,
		venueMin = 2,
		parts = 4,
	},
	{
		id = "mirrorball",
		displayName = "Mirror Ball",
		icon = "✨",
		effect = "meter",
		perLevel = 0.05,
		words = "Hype fills faster",
		baseCost = 40000,
		costGrowth = 1.6,
		venueMin = 2,
		parts = 2,
	},
	{
		id = "sparks",
		displayName = "Pyro Cannons",
		icon = "🎇",
		effect = "hit",
		perLevel = 25,
		words = "+25 👏 per tap",
		baseCost = 250000,
		costGrowth = 1.6,
		venueMin = 3,
		parts = 4,
	},
	{
		id = "fireworks",
		displayName = "Firework Rack",
		icon = "🎆",
		effect = "drop",
		perLevel = 0.5,
		words = "Drops pay more",
		baseCost = 800000,
		costGrowth = 1.65,
		venueMin = 3,
		parts = 1,
	},
	{
		id = "jumbotrons",
		displayName = "Jumbotrons",
		icon = "🎥",
		effect = "passive",
		perLevel = 150,
		words = "+150 👏 every beat",
		baseCost = 15000000,
		costGrowth = 1.6,
		venueMin = 4,
		parts = 4,
	},
	{
		id = "hologram",
		displayName = "Hologram DJ",
		icon = "👾",
		effect = "hit",
		perLevel = 400,
		words = "+400 👏 per tap",
		baseCost = 400000000,
		costGrowth = 1.6,
		venueMin = 5,
		parts = 2,
	},
}

-- Venues. Booking needs Fans >= the next row's fansRequired and every unlocked gear on stage;
-- nothing resets on booking.
local Venues: { Venue } = {
	{
		id = "garage",
		displayName = "Garage",
		fansRequired = 0,
		mult = 1,
		fanMult = 1,
		levelCap = 5,
		pitBase = 4,
		crowdLabel = "4 friends",
		newGearText = "New: Light Bar, Fog Machine, Bass Stacks, Confetti Cannon",
		accentHex = "#FFD34D",
		gradeTint = "#FFF4E6",
		crowdRows = 0,
		pulseParts = { "StringBulbs" },
		crowdBedMult = 0.6,
		showTitle = "THE GARAGE",
	},
	{
		id = "club",
		displayName = "Club",
		fansRequired = 2500,
		mult = 2,
		fanMult = 3,
		levelCap = 10,
		pitBase = 8,
		crowdLabel = "60",
		newGearText = "New: Laser Rig, LED Wall, Mirror Ball",
		accentHex = "#FF3DA8",
		gradeTint = "#FFEFF8",
		crowdRows = 1,
		pulseParts = { "NeonArch", "BackGlow" },
		crowdBedMult = 0.8,
		showTitle = "THE CLUB · 60 FANS",
	},
	{
		id = "festival",
		displayName = "Festival",
		fansRequired = 25000,
		mult = 4,
		fanMult = 8,
		levelCap = 15,
		pitBase = 12,
		crowdLabel = "2,000",
		newGearText = "New: Pyro Cannons, Firework Rack",
		accentHex = "#8A5CFF",
		gradeTint = "#F6F0FF",
		crowdRows = 2,
		pulseParts = { "FestoonLights" },
		crowdBedMult = 1,
		showTitle = "THE FESTIVAL · 2,000 FANS",
	},
	{
		id = "stadium",
		displayName = "Stadium",
		fansRequired = 250000,
		mult = 8,
		fanMult = 20,
		levelCap = 20,
		pitBase = 15,
		crowdLabel = "40,000",
		newGearText = "New: Jumbotrons",
		accentHex = "#2EF2FF",
		gradeTint = "#EEF8FF",
		crowdRows = 3,
		pulseParts = { "SpotLampL", "SpotLampR" },
		crowdBedMult = 1.2,
		showTitle = "THE STADIUM · 40,000 FANS",
	},
	{
		id = "space",
		displayName = "Space Stage",
		fansRequired = 2000000,
		mult = 16,
		fanMult = 50,
		levelCap = 25,
		pitBase = 18,
		crowdLabel = "Everyone",
		newGearText = "New: Hologram DJ",
		accentHex = "#F2EEFF",
		gradeTint = "#F0F0FF",
		crowdRows = 4,
		pulseParts = {}, -- the Fx_Stars emitter twinkles instead
		crowdBedMult = 1.2,
		showTitle = "THE SPACE STAGE · EVERYONE",
	},
}

-- Combo tiers, lowest first: a combo uses the last row whose minCombo it has reached.
local ComboTiers: { ComboTier } = {
	{ minCombo = 0, mult = 1, label = "x1", hex = "#F2EEFF", aura = 0 },
	{ minCombo = 8, mult = 2, label = "x2", hex = "#2EF2FF", aura = 1 },
	{ minCombo = 24, mult = 3, label = "x3", hex = "#8A5CFF", aura = 2 },
	{ minCombo = 48, mult = 4, label = "x4", hex = "#FF3DA8", aura = 3 },
}

-- Glows: picked from this list, never typed. unlockValue: boss clears ("boss"), Gig Days streak
-- days ("streak"), a venue index ("venue"), a Products pass key ("pass"); 0 for "free".
local Glows: { Glow } = {
	{
		id = "magenta",
		displayName = "Aura Pink",
		hex = "#FF3DA8",
		unlockKind = "free",
		unlockValue = 0,
	},
	{
		id = "cyan",
		displayName = "Laser Cyan",
		hex = "#2EF2FF",
		unlockKind = "free",
		unlockValue = 0,
	},
	{
		id = "lime",
		displayName = "Lime",
		hex = "#8CFF4F",
		unlockKind = "boss",
		unlockValue = 1,
	},
	{
		id = "sunset",
		displayName = "Sunset",
		hex = "#FF9A3D",
		unlockKind = "streak",
		unlockValue = 3,
	},
	{
		id = "aurora",
		displayName = "Aurora",
		hex = "#7DFFB0",
		unlockKind = "streak",
		unlockValue = 7,
	},
	{
		id = "chrome",
		displayName = "Chrome",
		hex = "#F2EEFF",
		unlockKind = "venue",
		unlockValue = 3,
	},
	{
		id = "gold",
		displayName = "Gold",
		hex = "#FFD34D",
		unlockKind = "pass",
		unlockValue = "VipBooth",
	},
}

-- The Gig Days ladder: the first headline drop of each UTC day advances it (7 days).
local StreakDays: { StreakDay } = {
	{ rewardHits = 20 },
	{ rewardHits = 30 },
	{ rewardHits = 40, glowId = "sunset" },
	{ rewardHits = 60 },
	{ rewardHits = 80 },
	{ rewardHits = 100 },
	{ rewardHits = 150, glowId = "aurora" },
}

-- Settings: Settings_Set(settingIndex, valueIndex) with min <= valueIndex <= max. The defaults
-- equal PlayerSchema DEFAULTS.settings (PlayerData.init checks it).
local Settings: { Setting } = {
	{ key = "reducedMotion", min = 0, max = 2, default = 0 }, -- 0 Auto (the device), 1 Off, 2 On
	{ key = "effects", min = 1, max = 4, default = 1 }, -- 1 Auto, 2 Low, 3 Mid, 4 High
	{ key = "audioOffset", min = 1, max = 41, default = 21 }, -- RhythmMath.offsetSeconds(index)
	{ key = "musicVolume", min = 0, max = 5, default = 4 }, -- Audio.MusicVolumeSteps[v + 1]
	{ key = "beatClick", min = 0, max = 1, default = 0 },
	{ key = "sfxVolume", min = 0, max = 5, default = 4 }, -- Audio.SfxVolumeSteps[v + 1]
	{ key = "beatHelper", min = 0, max = 1, default = 1 }, -- ring ticks and the TAP hint
	{ key = "cameraKick", min = 0, max = 1, default = 1 },
}

-- Boost tokens: bought as developer products, spent with Boost_Use(boostIndex).
local Boosts: { Boost } = {
	{ id = "hypeshot", displayName = "Hype Shot", icon = "⚡", field = "hypeShots" },
	{ id = "crowdpush", displayName = "Crowd Push", icon = "📣", field = "crowdPushes" },
}

-- Ui_Notify messages (the slots are in the header). RequestTrack's x1.5 matches
-- Balance.Economy.RequestTrackMult; change both together.
local Messages: { Message } = {
	{ id = "NotSaved", text = "Saving is paused this visit; your stage is still here 🎧" },
	{ id = "StageFull", text = "The stage is full right now; enjoy the crowd! 🎧" },
	{ id = "GearLanded", text = "{gear} joined your show! 🎉" },
	{ id = "DropPayout", text = "+{a} 👏 +{b} 👥" },
	{ id = "VenueReady", text = "The {venue} wants you! Tap VENUES 🎟" },
	{ id = "VenueBooked", text = "You booked the {venue}! Your whole rig came with you 🎉" },
	{ id = "ShoutVenue", text = "{name} booked the {venue}! 🎉" },
	{ id = "HeadlineBonus", text = "Headline drop! +{a} 👏 +{b} 👥" },
	{ id = "BossCleared", text = "You beat {rival}! +{a} 👏 +{b} 👥 🏆" },
	{ id = "BossLost", text = "So close! {rival} bows to the crowd. Next Boss Set soon 🎧" },
	{ id = "ShoutBoss", text = "{a} DJs beat {rival}! 🏆" },
	{ id = "FanMail", text = "Fan mail while you were away: +{a} 👏 💌" },
	{ id = "StreakDay", text = "Gig day {a}! +{b} 👏" },
	{ id = "GlowUnlocked", text = "New glow: {glow} ✨" },
	{ id = "RequestTrack", text = "Today's request: {track} pays ×1.5 🎵" },
	{ id = "PurchaseThanks", text = "Thank you! {product} added ✨" },
	{ id = "PassActive", text = "{product} is active ✨" },
	-- The story (StoryService, ModeService).
	{ id = "ChapterCleared", text = "{chapter} cleared! A record is free 🎉" },
	{ id = "RecordFreed", text = "Record freed: {setlist} 🎵" },
	{ id = "TeleportFailed", text = "The stage door stuck. Try again! 🎧" },
}

-- The clip library (rev 3 E3; ids in Config.Assets.Animations). beatsPerLoop and Crowd_Jump's
-- hitSeconds are AnimProbe measurements (luau-scripter run 4): each imported clip's Hips heights,
-- their minima fitted to an even L / b beat grid (the b with the lowest RMS offset that covers at
-- least two thirds of the grid). Crowd_Groove and Rival_Groove (one Meshy action) fit 13 at 0.09
-- beat RMS (the pilot's 12 drifted half a dip across the loop), Crowd_Dance 11 (0.18: a loosely
-- rhythmic dance), Crowd_FistPump 3 (0.04). Crowd_Jump's 4 only sets its speed; its landing crouch
-- is at 2.375 s. Crowd_Cheer 2 is the pilot's measurement (its arm pumps).
local Anims: { Anim } = {
	{
		key = "Crowd_Groove",
		beatsPerLoop = 13,
		hitSeconds = 0,
		looped = true,
		priority = "Movement",
		rmKey = "Crowd_Groove",
		rmDamped = true,
	},
	{
		key = "Crowd_Dance",
		beatsPerLoop = 11,
		hitSeconds = 0,
		looped = true,
		priority = "Movement",
		rmKey = "Crowd_Groove",
		rmDamped = true,
	},
	{
		key = "Crowd_Cheer",
		beatsPerLoop = 2,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "Crowd_Cheer",
		rmDamped = true,
	},
	{
		key = "Crowd_FistPump",
		beatsPerLoop = 3,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "Crowd_Groove",
		rmDamped = true,
	},
	{
		key = "Crowd_Jump",
		beatsPerLoop = 4,
		hitSeconds = 2.375,
		looped = false,
		priority = "Action2",
		rmKey = "Crowd_Cheer",
		rmDamped = true,
	},
	{
		key = "Rival_Groove",
		beatsPerLoop = 13,
		hitSeconds = 0,
		looped = true,
		priority = "Movement",
		rmKey = "Rival_Groove",
		rmDamped = true,
	},
	{
		key = "Rival_Wave",
		beatsPerLoop = 1,
		hitSeconds = 0,
		looped = false,
		priority = "Action",
		rmKey = "Rival_Wave",
		rmDamped = false,
	},
	{
		key = "Rival_Bow",
		beatsPerLoop = 1,
		hitSeconds = 0,
		looped = false,
		priority = "Action",
		rmKey = "Rival_Bow",
		rmDamped = false,
	},
	{
		key = "DJ_Groove",
		beatsPerLoop = 2,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "DJ_GrooveRm",
		rmDamped = false,
	},
	{
		key = "DJ_ArmsUp",
		beatsPerLoop = 2,
		hitSeconds = 0.25,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_ArmsUp",
		rmDamped = false,
	},
	{
		key = "DJ_Point",
		beatsPerLoop = 2,
		hitSeconds = 0.2,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_Point",
		rmDamped = false,
	},
	{
		key = "DJ_Hush",
		beatsPerLoop = 1,
		hitSeconds = 0,
		looped = false,
		priority = "Action3",
		rmKey = "DJ_Hush",
		rmDamped = false,
	},
	{
		-- DJ_Groove's Reduced Motion clip: the same stance with half the dip, sway and nod, at full
		-- weight.
		key = "DJ_GrooveRm",
		beatsPerLoop = 2,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "DJ_GrooveRm",
		rmDamped = false,
	},
	-- Showtime's DJ moves (reports/c2 FD4): R15 clips authored in code by run S1, published.
	{
		key = "DJ_HeadBang", -- In The Zone's loop
		beatsPerLoop = 2,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "DJ_GrooveRm",
		rmDamped = false,
	},
	{
		key = "DJ_Scratch", -- combo steps to x2 and x3
		beatsPerLoop = 2,
		hitSeconds = 0,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_Scratch",
		rmDamped = false,
	},
	{
		key = "DJ_CrowdPump", -- Fan Milestones
		beatsPerLoop = 4,
		hitSeconds = 0.25,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_CrowdPump",
		rmDamped = false,
	},
	{
		key = "DJ_Wave", -- Between Songs, at the Gap's start
		beatsPerLoop = 4,
		hitSeconds = 0.5,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_Wave",
		rmDamped = false,
	},
	{
		key = "DJ_Spin", -- Boss Victory
		beatsPerLoop = 4,
		hitSeconds = 1.5,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_VictoryPose",
		rmDamped = false,
	},
	{
		key = "DJ_VictoryPose", -- the ends of Venue Unlock and Boss Victory
		beatsPerLoop = 4,
		hitSeconds = 0.5,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_VictoryPose",
		rmDamped = false,
	},
	{
		key = "DJ_Bow", -- Boss Loss
		beatsPerLoop = 4,
		hitSeconds = 1.0,
		looped = false,
		priority = "Action2",
		rmKey = "DJ_Bow",
		rmDamped = false,
	},
	-- Showtime's Meshy library clips (reports/c2 FD5, with the Game Master's picks after the
	-- previews), published and verified. beatsPerLoop and hitSeconds are world-builder's
	-- measurements of the fixed clips (reports/c2/world-builder-2-clip-fix.md section E): the claps,
	-- pumps, strokes or steps in one loop; for a one-shot, the b whose speed is nearest 1 at 120 BPM.
	{
		key = "Crowd_Run", -- 35 Clapping Run (1.583 s, a clap a beat): run-ins and the count-in clap
		beatsPerLoop = 2,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "Crowd_Cheer",
		rmDamped = true,
	},
	{
		key = "Crowd_HandWave", -- Cheer with Both Hands (2.933 s, 7 pumps): the pit wave, Celebrate
		beatsPerLoop = 7,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "Crowd_Cheer",
		rmDamped = true,
	},
	{
		key = "Crowd_Sway", -- Wave One Hand (0.46 s, one wrist stroke): the phone-light sway
		beatsPerLoop = 1,
		hitSeconds = 0,
		looped = true,
		priority = "Movement",
		rmKey = "Crowd_Groove",
		rmDamped = true,
	},
	{
		-- Finger Wag No (3.458 s): clips.intro; the hit is its forward point. b 4, not the measured
		-- 7 (the Game Master's decision on run S2's issue #9): it only plays in the boss gap, where
		-- half time on the 145 BPM boss row doubles it to 8, so the wag runs at about 1.05x.
		key = "Rival_Challenge",
		beatsPerLoop = 4,
		hitSeconds = 1.792,
		looped = false,
		priority = "Action",
		rmKey = "Rival_Challenge",
		rmDamped = false,
	},
	{
		key = "Rival_Spin", -- Headache Relief (4.833 s; the turn is in code): clips.win, your victory
		beatsPerLoop = 10,
		hitSeconds = 2.79,
		looped = false,
		priority = "Action",
		rmKey = "Rival_Spin",
		rmDamped = false,
	},
	{
		key = "Rival_Dance", -- 74 Gangnam Groove (10.133 s, 21 steps): clips.lose (never mocking)
		beatsPerLoop = 21,
		hitSeconds = 0,
		looped = true,
		priority = "Action",
		rmKey = "Rival_Groove",
		rmDamped = true,
	},
	-- The story cast's acting moves (reports/c5/roblox-architect-cast-actors.md; Meshy library
	-- clips on the HOOPLA and KNOX rigs, art/meshy/meshes.json). Acting moves play at their own
	-- speed, never on the beat grid: beatsPerLoop 1 means no beat structure, and hitSeconds is the
	-- gesture's peak, for authoring only. Under Reduced Motion Gasp and Hype play Hoopla_Talk.
	{
		key = "Hoopla_Talk", -- 313 (4.0 s): both hands open out, palms up
		beatsPerLoop = 1,
		hitSeconds = 0.6,
		looped = false,
		priority = "Action",
		rmKey = "Hoopla_Talk",
		rmDamped = true,
	},
	{
		key = "Hoopla_Gasp", -- 316 (4.87 s): hands on head, then arms open wide in delight
		beatsPerLoop = 1,
		hitSeconds = 3.2,
		looped = false,
		priority = "Action",
		rmKey = "Hoopla_Talk",
		rmDamped = true,
	},
	{
		key = "Hoopla_Hype", -- 295 (3.2 s): a two-arm overhead welcome
		beatsPerLoop = 1,
		hitSeconds = 0.8,
		looped = false,
		priority = "Action",
		rmKey = "Hoopla_Talk",
		rmDamped = true,
	},
	{
		key = "Knox_Block", -- 409 (5.03 s): a playful finger-wag "no" (legs fold at import)
		beatsPerLoop = 1,
		hitSeconds = 0.8,
		looped = false,
		priority = "Action",
		rmKey = "Knox_Block",
		rmDamped = true,
	},
	{
		key = "Knox_Talk", -- 314 (3.77 s): the right hand opens out, palm up
		beatsPerLoop = 1,
		hitSeconds = 0.6,
		looped = false,
		priority = "Action",
		rmKey = "Knox_Talk",
		rmDamped = true,
	},
	{
		key = "Knox_Yes", -- 412 (8.57 s): fists up overhead, never forward (legs fold at import)
		beatsPerLoop = 1,
		hitSeconds = 1.4,
		looped = false,
		priority = "Action",
		rmKey = "Knox_Yes",
		rmDamped = true,
	},
}

-- Showtime's moments, by priority (reports/c2 FD7). Cutscenes play in the Gap the server lengthens
-- for them; flourishes run beside play; the count-in owns the end of every Gap.
local Moments: { Moment } = {
	{
		id = "VenueUnlock",
		kind = "cutscene",
		priority = 100,
		longSeconds = 7.0,
		shortSeconds = 3.0,
		camera = true,
		skippable = true,
	},
	{
		id = "BossVictory",
		kind = "cutscene",
		priority = 90,
		longSeconds = 5.0,
		shortSeconds = 3.0,
		camera = true,
		skippable = true,
	},
	{
		-- The long entrance is 4.2 s, not FD7's 3.6 s: Showtime (run S4) retimes it around the
		-- finger wag's point (Rival_Challenge's hit).
		id = "VoltEntrance",
		kind = "cutscene",
		priority = 85,
		longSeconds = 4.2,
		shortSeconds = 2.4,
		camera = true,
		skippable = true,
	},
	{
		id = "BossLoss",
		kind = "cutscene",
		priority = 80,
		longSeconds = 0,
		shortSeconds = 3.0,
		camera = false,
		skippable = true,
	},
	{
		id = "GearUnbox",
		kind = "flourish",
		priority = 60,
		longSeconds = 2.4,
		shortSeconds = 2.4,
		camera = false,
		skippable = false,
	},
	{
		id = "FanMilestone",
		kind = "flourish",
		priority = 55,
		longSeconds = 4.0,
		shortSeconds = 4.0,
		camera = false,
		skippable = false,
	},
	{
		id = "TierUp",
		kind = "flourish",
		priority = 50,
		longSeconds = 1.6,
		shortSeconds = 1.0,
		camera = false,
		skippable = false,
	},
	{
		id = "InTheZone",
		kind = "flourish",
		priority = 40,
		longSeconds = 1.5,
		shortSeconds = 0,
		camera = false,
		skippable = false,
	},
	{
		id = "BetweenSongs",
		kind = "count",
		priority = 10,
		longSeconds = 0,
		shortSeconds = 0,
		camera = false,
		skippable = false,
	},
	-- The story: the Cold Open (first join, client-only), every story scene (its length is the Scenes
	-- row's), and the ChapterCard after a chapter clears.
	{
		id = "ColdOpen",
		kind = "cutscene",
		priority = 110,
		longSeconds = 20,
		shortSeconds = 0,
		camera = true,
		skippable = true,
	},
	{
		id = "StoryScene",
		kind = "cutscene",
		priority = 95,
		longSeconds = 0,
		shortSeconds = 0,
		camera = true,
		skippable = true,
	},
	{
		id = "ChapterCard",
		kind = "flourish",
		priority = 70,
		longSeconds = 6,
		shortSeconds = 3,
		camera = false,
		skippable = false,
	},
}

-- Showtime's camera shots (CameraRig), relative to the booth's centre x. Venue Unlock frames the
-- new venue with VenueFront while Balance.Showtime.VenueBuildStyle is "Print" and with
-- VenueCrane while it is "Shutter" (experience-spec-showtime.md 4.6 and 7.3).
local Shots: { Shot } = {
	{ id = "VenueCrane", frame = "booth", eye = { 0, 30, 18 }, look = { 0, 8, -34 }, fov = 50 },
	{
		id = "VenueFront",
		frame = "booth",
		eye = { 0, 13.5, 24 },
		look = { 0, 11.3, -39.6 },
		fov = 50,
	},
	{ id = "VenueHero", frame = "booth", eye = { 0, 13, 18 }, look = { 0, 10, -40 }, fov = 52 },
	{ id = "VoltWall", frame = "booth", eye = { 0, 19, -4 }, look = { 0, 26, -47.5 }, fov = 42 },
	{ id = "VictoryPush", frame = "booth", eye = { 0, 9.5, -6 }, look = { 0, 8.2, -28 }, fov = 46 },
	-- The story's shots: world-builder run 5's FINAL rows (reports/c4/world-builder-5-story-props.md
	-- section 4: the hero's head at screen y .36, nothing below .70, no part within 1 stud of the
	-- eye). "world" shots are absolute and need no booth (the Cold Open). StoryWide's look y is
	-- world-builder run 6's retune for HOOPLA and KNOX at the deck marks (cycle 5; was 0.6).
	{ id = "StoryWide", frame = "booth", eye = { 0, 13, 20 }, look = { 0, 2, -30 }, fov = 55 },
	{ id = "PitHero", frame = "booth", eye = { 3, 8.5, -21 }, look = { 0, -0.4, -13 }, fov = 50 },
	{ id = "DeckClose", frame = "booth", eye = { 0, 10, -14 }, look = { 0, 6.5, -24.5 }, fov = 45 },
	{
		id = "SpeakerClose",
		frame = "booth",
		eye = { -3, 11, -21 },
		look = { -10.5, 12.5, -37.5 },
		fov = 45,
	},
	{
		id = "GarageTV",
		frame = "booth",
		eye = { 5, 10, -27 },
		look = { 8.5, 8.1, -40.15 },
		fov = 40,
	},
	-- KnoxClose retuned for the KNOX rig at DeckRight z -29.5 (cycle 5, world-builder run 6: his
	-- face at screen y .36).
	{
		id = "KnoxClose",
		frame = "booth",
		eye = { 2, 10, -15 },
		look = { 5.6, 8.4, -29.5 },
		fov = 40,
	},
	{
		id = "TowerClose",
		frame = "booth",
		eye = { 2, 12, -18 },
		look = { 10, 13.1, -39 },
		fov = 45,
	},
	{ id = "StreetWide", frame = "world", eye = { 0, 26, 100 }, look = { 0, 14, -40 }, fov = 58 },
	{ id = "WallCentre", frame = "world", eye = { 0, 20, 2 }, look = { 0, 22, -47.5 }, fov = 46 },
	{ id = "PitSweep", frame = "world", eye = { -22, 8, 6 }, look = { -12, 2, -12 }, fov = 55 },
	-- Cycle 5 (story cast actors): KnoxClose mirrored onto DeckLeft for HOOPLA's entrance (world-
	-- builder run 6: his face at screen y .36 through Gasp, Hype and the idle).
	{
		id = "HooplaClose",
		frame = "booth",
		eye = { -2, 10, -15 },
		look = { -5.6, 7.2, -29.5 },
		fov = 40,
	},
}

-- Lifetime Fans milestones, lowest first.
local FanMilestones: { FanMilestone } = {
	{ fans = 100, pitBonus = 2, title = "100 FANS!" },
	{ fans = 1000, pitBonus = 2, title = "1,000 FANS!" },
	{ fans = 10000, pitBonus = 2, title = "10,000 FANS!" },
	{ fans = 100000, pitBonus = 2, title = "100,000 FANS!" },
	{ fans = 1000000, pitBonus = 2, title = "1,000,000 FANS!" },
}

-- Showtime's crowd moods (CrowdFx).
local CrowdMoods: { CrowdMood } = {
	{ id = "Clap", nearKey = "Crowd_Run", upOn = "beat", hop = false },
	{ id = "Wave", nearKey = "Crowd_HandWave", upOn = "wave", hop = true },
	{ id = "Phones", nearKey = "Crowd_Sway", upOn = "none", hop = false },
	{ id = "Hey", nearKey = "Crowd_FistPump", upOn = "hey", hop = false },
	{ id = "Celebrate", nearKey = "Crowd_HandWave", upOn = "beat", hop = true },
	-- The story: a still pit, and the looped pit (CrowdFx special-cases Looped by id).
	{ id = "Still", nearKey = "Crowd_Groove", upOn = "never", hop = false },
	{ id = "Looped", nearKey = "Crowd_Groove", upOn = "never", hop = false },
}

-- The title's two modes (Mode_Choose modeIndex).
local Modes: { Mode } = {
	{ id = "Arena", label = "TitleArena" },
	{ id = "Story", label = "TitleStory" },
}

-- One setlist per venue: its tracks and its anthem (FREE PLAY loops them; a chapter clear frees the
-- anthem's record, keyed by anthemKey so it survives the swap to the real song).
local Setlists: { Setlist } = {
	{
		id = "prologue",
		displayName = "Bring Back the Drop",
		venue = 1,
		tracks = { "warmup", "groove" },
		anthem = "bounce",
		anthemKey = "bringbackthedrop",
		standIn = true,
		boss = "",
	},
	{
		id = "club",
		displayName = "Everybody's On the List",
		venue = 2,
		tracks = { "neon", "bounce" },
		anthem = "groove",
		anthemKey = "everybodysonthelist",
		standIn = true,
		boss = "",
	},
	{
		id = "festival",
		displayName = "Wake Up the Field",
		venue = 3,
		tracks = { "neon", "bounce" },
		anthem = "warmup",
		anthemKey = "wakeupthefield",
		standIn = true,
		boss = "frostset",
	},
	{
		id = "stadium",
		displayName = "Louder Than the Loop",
		venue = 4,
		tracks = { "groove", "bounce" },
		anthem = "bounce",
		anthemKey = "louderthantheloop",
		standIn = true,
		boss = "plumeset",
	},
	{
		id = "space",
		displayName = "Break the Loop",
		venue = 5,
		tracks = { "neon", "groove" },
		anthem = "groove",
		anthemKey = "breaktheloop",
		standIn = true,
		boss = "voltfinale",
	},
}

-- The chapters, in order (Story_Begin and Mode_Choose chapterIndex). A chapter opens once you have
-- booked its venue and cleared the one before; chapters 3-5 are COMING SOON.
local Chapters: { Chapter } = {
	{
		id = "prologue",
		displayName = "The Garage",
		label = "ChapterPrologue",
		venue = 1,
		setlist = "prologue",
		boss = 0,
		ready = true,
		flow = {
			{ kind = "scene", ref = "P1", goal = "" },
			{ kind = "track", ref = "warmup", goal = "drop" },
			{ kind = "scene", ref = "P2", goal = "" },
			{ kind = "track", ref = "groove", goal = "free" },
			{ kind = "scene", ref = "P3", goal = "" },
			{ kind = "track", ref = "bounce", goal = "song" },
		},
	},
	{
		id = "club",
		displayName = "The Club",
		label = "Chapter1",
		venue = 2,
		setlist = "club",
		boss = 0,
		ready = true,
		flow = {
			{ kind = "scene", ref = "C1_1", goal = "" },
			{ kind = "track", ref = "neon", goal = "drop" },
			{ kind = "scene", ref = "C1_2", goal = "" },
			{ kind = "track", ref = "bounce", goal = "free" },
			{ kind = "scene", ref = "C1_3", goal = "" },
			{ kind = "track", ref = "groove", goal = "song" },
		},
	},
	{
		id = "festival",
		displayName = "The Festival",
		label = "Chapter2",
		venue = 3,
		setlist = "festival",
		boss = 2,
		ready = false,
		flow = {
			{ kind = "scene", ref = "C2_1", goal = "" },
			{ kind = "track", ref = "neon", goal = "drop" },
			{ kind = "track", ref = "bounce", goal = "free" },
			{ kind = "track", ref = "frostset", goal = "win" },
			{ kind = "scene", ref = "C2_2", goal = "" },
			{ kind = "track", ref = "warmup", goal = "song" },
			{ kind = "scene", ref = "C2_3", goal = "" },
		},
	},
	{
		id = "stadium",
		displayName = "The Stadium",
		label = "Chapter3",
		venue = 4,
		setlist = "stadium",
		boss = 3,
		ready = false,
		flow = {
			{ kind = "scene", ref = "C3_1", goal = "" },
			{ kind = "track", ref = "groove", goal = "drop" },
			{ kind = "track", ref = "plumeset", goal = "win" },
			{ kind = "scene", ref = "C3_2", goal = "" },
			{ kind = "track", ref = "voltset", goal = "win" },
			{ kind = "scene", ref = "C3_3", goal = "" },
			{ kind = "track", ref = "bounce", goal = "song" },
		},
	},
	{
		id = "space",
		displayName = "The Space Stage",
		label = "Chapter4",
		venue = 5,
		setlist = "space",
		boss = 1,
		ready = false,
		flow = {
			{ kind = "scene", ref = "C4_1", goal = "" },
			{ kind = "track", ref = "neon", goal = "free" },
			{ kind = "track", ref = "voltfinale", goal = "ring" },
			{ kind = "scene", ref = "C4_2", goal = "" },
			{ kind = "track", ref = "groove", goal = "song" },
		},
	},
}

-- Where the story's actors and props stand (world-builder run 5's FINAL rows: PitFront, GarageTV and
-- TowerBack moved clear of the barricade, the wall and the LED panels): booth-relative (x from the
-- booth's centre x, world y of the feet, GarageTV's centre; world z); yaw 0 faces +Z, the camera.
-- Cycle 5 (world-builder run 6): DeckLeft and DeckRight moved back to z -29.5 (was -27), so the
-- actors' swept arms and feet stay at least 1.2 studs from the DJ deck.
local StoryMarks: { StoryMark } = {
	{ id = "PitFront", x = 0, y = 0, z = -15.3, yaw = 180 },
	{ id = "DeckLeft", x = -5.6, y = 4, z = -29.5, yaw = 0 },
	{ id = "DeckRight", x = 5.6, y = 4, z = -29.5, yaw = 0 },
	{ id = "TarpDeck", x = 0, y = 4, z = -24.5, yaw = 0 },
	{ id = "StreetSpeaker", x = -10.5, y = 4, z = -37.5, yaw = 0 },
	{ id = "GarageTV", x = 8.5, y = 9.5, z = -40.15, yaw = 0 },
	{ id = "TowerBack", x = 10, y = 4, z = -39, yaw = 0 },
	-- Cycle 5 (story cast actors): HOOPLA's Prologue entrance in the stage-left wing (facing the
	-- centre), and PIP's Chapter 1 spot in the pit facing the camera.
	{ id = "WingLeft", x = -10.5, y = 4, z = -28, yaw = 90 },
	{ id = "PitCheer", x = 0, y = 0, z = -15.3, yaw = 0 },
}

-- The story's cast: speakers (pixel portraits; warm smiles, and a looped face only swaps the eyes
-- for VOLT's cyan band) and props (client-local models in ReplicatedStorage.Assets.Story). Cycle 5:
-- HOOPLA and KNOX act as their Meshy rigs (Assets.Rigs.Hoopla and .Knox, their own textures: no
-- tint); PIP stays a FanRig clone. All three templates' pivots face -Z, so their facing is 180
-- (world-builder run 6: with 0 the rigs showed their backs).
local Cast: { Cast } = {
	{
		id = "volt",
		displayName = "DJ VOLT",
		kind = "speaker",
		rival = 1,
		pixels = {},
		loopedPixels = {},
		letters = {},
		accent = "LaserCyan",
		actor = { asset = "", folder = "", scale = 1, tint = "", facing = 0 },
	},
	{
		id = "hoopla",
		displayName = "MC HOOPLA",
		kind = "speaker",
		rival = 0,
		pixels = {
			"..UUUUUUUU..",
			".UUUUUUUUUU.",
			"UUUUUUUUUUUU",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			".DKWDDDDKWD.",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			".DWWWWWWWWD.",
			"..DWWWWWWD..",
			"...DDDDDD...",
			"..GGGGGGGG..",
		},
		loopedPixels = {
			"..UUUUUUUU..",
			".UUUUUUUUUU.",
			"UUUUUUUUUUUU",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			".DCCCCCCCCD.",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			"...DDKKDD...",
			"...DDDDDD...",
			"..GGGGGGGG..",
		},
		letters = {
			U = "Ultraviolet",
			D = "SkinDeep",
			K = "NightInk",
			W = "ChromeWhite",
			G = "PerfectGold",
			C = "LaserCyan",
			["."] = "",
		},
		accent = "PerfectGold",
		-- the visor: world-builder run 6's measurement on the held still pose (Talk at 0.2 s)
		actor = {
			asset = "Hoopla",
			folder = "Rigs",
			scale = 1,
			tint = "",
			facing = 180,
			visorDrop = 1.25,
			visorWidth = 1.1,
			visorFront = 1.2,
		},
	},
	{
		id = "pip",
		displayName = "PIP",
		kind = "speaker",
		rival = 0,
		pixels = {
			"...HHHHHH...",
			"..HHHHHHHH..",
			".HHHHHHHHHH.",
			".HSSSSSSSSH.",
			".SSSSSSSSSS.",
			".SSKKSSKKSS.",
			".SSKWSSKWSS.",
			".SSSSSSSSSS.",
			".SSMSSSSMSS.",
			"..SSMMMMSS..",
			"...SSSSSS...",
			"..OOOOOOOO..",
		},
		loopedPixels = {
			"...HHHHHH...",
			"..HHHHHHHH..",
			".HHHHHHHHHH.",
			".HSSSSSSSSH.",
			".SSSSSSSSSS.",
			".SCCCCCCCCS.",
			".SSSSSSSSSS.",
			".SSSSSSSSSS.",
			".SSSSSSSSSS.",
			"...SSKKSS...",
			"...SSSSSS...",
			"..OOOOOOOO..",
		},
		letters = {
			H = "HairBrown",
			S = "SkinLight",
			K = "NightInk",
			W = "ChromeWhite",
			M = "AuraMagenta",
			O = "SunsetOrange",
			C = "LaserCyan",
			["."] = "",
		},
		accent = "SunsetOrange",
		actor = {
			asset = "FanRig_B",
			folder = "Crowd",
			scale = 0.85,
			tint = "SunsetOrange",
			facing = 180,
		},
	},
	{
		id = "knox",
		displayName = "KNOX",
		kind = "speaker",
		rival = 0,
		pixels = {
			"..KKKKKKKK..",
			".KKKKKKKKKK.",
			".KKKKKKKKKK.",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			".DKKDDDDKKD.",
			".DDDDDDDDDD.",
			"CDDDDDDDDDD.",
			".DDDKKKKDDD.",
			".DDDDDDDDDD.",
			"..DDDDDDDD..",
			"PPPPPPPPPPPP",
		},
		loopedPixels = {
			"..KKKKKKKK..",
			".KKKKKKKKKK.",
			".KKKKKKKKKK.",
			".DDDDDDDDDD.",
			".DDDDDDDDDD.",
			".DCCCCCCCCD.",
			".DDDDDDDDDD.",
			"CDDDDDDDDDD.",
			".DDDKKKKDDD.",
			".DDDDDDDDDD.",
			"..DDDDDDDD..",
			"PPPPPPPPPPPP",
		},
		letters = { K = "NightInk", D = "SkinDeep", C = "LaserCyan", P = "DeckPurple", ["."] = "" },
		accent = "Ultraviolet",
		-- the visor: world-builder run 6's measurement on the held still pose (Talk at 0.2 s)
		actor = {
			asset = "Knox",
			folder = "Rigs",
			scale = 1,
			tint = "",
			facing = 180,
			visorDrop = 0.8,
			visorWidth = 1.0,
			visorFront = 1.2,
		},
	},
	{
		id = "frost",
		displayName = "DJ FROST",
		kind = "speaker",
		rival = 2,
		pixels = {},
		loopedPixels = {
			"...FFFFFF...",
			".FFFFFFFFFF.",
			"CFFFFFFFFFFC",
			"CFWWWWWWWWFC",
			"CFCCCCCCCCFC",
			"CFWWWWWWWWFC",
			".FWWWWWWWWF.",
			".FWWWWWWWWF.",
			".FWWWKKWWWF.",
			".FFFFFFFFFF.",
			"..MMMMMMMM..",
			".MMMMMMMMMM.",
		},
		letters = {
			F = "ChromeShade",
			C = "LaserCyan",
			W = "ChromeWhite",
			K = "NightInk",
			M = "AuraMagenta",
			["."] = "",
		},
		accent = "ChromeShade",
		actor = { asset = "", folder = "", scale = 1, tint = "", facing = 0 },
	},
	{
		id = "plume",
		displayName = "DJ PLUME",
		kind = "speaker",
		rival = 3,
		pixels = {},
		loopedPixels = {
			".....GG.....",
			"....GGGG....",
			"...UUUUUU...",
			"...UUUUUU...",
			"..UUUUUUUU..",
			"..GGGGGGGG..",
			"..SSSSSSSS..",
			"..CCCCCCCC..",
			"..SSSSSSSS..",
			"..SSSKKSSS..",
			"..GSSSSSSG..",
			".CCCCCCCCCC.",
		},
		letters = {
			G = "PerfectGold",
			U = "Ultraviolet",
			S = "SkinLight",
			K = "NightInk",
			M = "AuraMagenta",
			C = "LaserCyan",
			["."] = "",
		},
		accent = "AuraMagenta",
		actor = { asset = "", folder = "", scale = 1, tint = "", facing = 0 },
	},
	{
		id = "tarp",
		displayName = "",
		kind = "prop",
		rival = 0,
		pixels = {},
		loopedPixels = {},
		letters = {},
		accent = "",
		actor = { asset = "DeckTarp", folder = "Story", scale = 1, tint = "", facing = 0 },
	},
	{
		id = "streetspeaker",
		displayName = "",
		kind = "prop",
		rival = 0,
		pixels = {},
		loopedPixels = {},
		letters = {},
		accent = "",
		actor = { asset = "StreetSpeaker", folder = "Story", scale = 1, tint = "", facing = 0 },
	},
	{
		id = "garagetv",
		displayName = "",
		kind = "prop",
		rival = 0,
		pixels = {},
		loopedPixels = {},
		letters = {},
		accent = "",
		actor = { asset = "GarageTV", folder = "Story", scale = 1, tint = "", facing = 0 },
	},
	{
		id = "looptower",
		displayName = "",
		kind = "prop",
		rival = 0,
		pixels = {},
		loopedPixels = {},
		letters = {},
		accent = "",
		actor = { asset = "LoopTower", folder = "Story", scale = 1, tint = "", facing = 0 },
	},
}

-- The states a story actor can be asked for (reports/c5/roblox-architect-cast-actors.md; StoryCast
-- rules M1-M10). A stance loops, the pose holds one frame (reached only through the "loop" arg), a
-- move plays once over the stance. fallback: the Anims key played when the actor has no row for
-- the state or its own clip is unpublished; "" = idle keeps the current loop, still takes the
-- looped path (Crowd_Groove frozen), talk plays nothing. Append only.
local ActorStates: { ActorState } = {
	{ id = "idle", kind = "stance", fallback = "" },
	{ id = "dance", kind = "stance", fallback = "Crowd_Dance" },
	{ id = "still", kind = "pose", fallback = "" },
	{ id = "talk", kind = "move", fallback = "" },
	{ id = "gasp", kind = "move", fallback = "Rival_Spin" },
	{ id = "hype", kind = "move", fallback = "Crowd_HandWave" },
	{ id = "block", kind = "move", fallback = "Rival_Challenge" },
	{ id = "yes", kind = "move", fallback = "Crowd_FistPump" },
}

-- Each rig actor's own clips (StoryCast looks them up by cast and state). Rival_Groove is the
-- stance: VOLT's groove was fixed for a rig with the same 24 bones. Gasp starts at 1.0 s (hands on
-- head held 1.4 s, then arms wide). PIP has no rows: every state falls back. Append only.
local ActorClips: { ActorClip } = {
	{
		cast = "hoopla",
		state = "idle",
		key = "Rival_Groove",
		fromSeconds = 0,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "hoopla",
		state = "dance",
		key = "Rival_Groove",
		fromSeconds = 0,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "hoopla",
		state = "still",
		key = "Hoopla_Talk",
		fromSeconds = 0.2,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "hoopla",
		state = "talk",
		key = "Hoopla_Talk",
		fromSeconds = 0.3,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "hoopla",
		state = "gasp",
		key = "Hoopla_Gasp",
		fromSeconds = 1.0,
		restStart = false,
		phaseBeats = 0,
	},
	{
		cast = "hoopla",
		state = "hype",
		key = "Hoopla_Hype",
		fromSeconds = 0.1,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "knox",
		state = "idle",
		key = "Rival_Groove",
		fromSeconds = 0,
		restStart = true,
		phaseBeats = 6,
	},
	{
		cast = "knox",
		state = "dance",
		key = "Rival_Groove",
		fromSeconds = 0,
		restStart = true,
		phaseBeats = 6,
	},
	{
		cast = "knox",
		state = "still",
		key = "Knox_Talk",
		fromSeconds = 0.2,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "knox",
		state = "talk",
		key = "Knox_Talk",
		fromSeconds = 0.3,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "knox",
		state = "block",
		key = "Knox_Block",
		fromSeconds = 0.3,
		restStart = true,
		phaseBeats = 0,
	},
	{
		cast = "knox",
		state = "yes",
		key = "Knox_Yes",
		fromSeconds = 0.5,
		restStart = true,
		phaseBeats = 0,
	},
}

-- The story scenes. Each step is { at, kind, ref, speaker, arg } (reports/c4 Scenes, step
-- semantics); Showtime plays them and StoryService holds the server's clock for seconds (+ grace).
local Scenes: { Scene } = {
	{
		id = "P0",
		chapter = 1,
		moment = "ColdOpen",
		seconds = 20,
		bed = "",
		title = "SceneTitleP0",
		steps = {
			{ at = 0, kind = "shot", ref = "StreetWide", speaker = "", arg = "cut" },
			{ at = 0, kind = "crowd", ref = "Looped", speaker = "", arg = "all" },
			{ at = 0, kind = "sfx", ref = "LoopPulse", speaker = "", arg = "" },
			{ at = 1.2, kind = "wall", ref = "volt", speaker = "", arg = "intro" },
			{ at = 1.5, kind = "shot", ref = "WallCentre", speaker = "", arg = "" },
			{ at = 2.5, kind = "line", ref = "P0_Volt1", speaker = "volt", arg = "" },
			{ at = 6.5, kind = "line", ref = "P0_Volt2", speaker = "volt", arg = "" },
			{ at = 10.5, kind = "wall", ref = "volt", speaker = "", arg = "loop" },
			{ at = 11, kind = "shot", ref = "PitSweep", speaker = "", arg = "" },
			{ at = 11.2, kind = "wall", ref = "", speaker = "", arg = "" },
			{ at = 12, kind = "line", ref = "P0_Hoopla1", speaker = "hoopla", arg = "" },
			{ at = 16, kind = "line", ref = "P0_Hoopla2", speaker = "hoopla", arg = "" },
			{ at = 19.5, kind = "crowd", ref = "", speaker = "", arg = "all" },
			{ at = 20, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "P1",
		chapter = 1,
		moment = "StoryScene",
		seconds = 36,
		bed = "",
		title = "SceneTitleP1",
		steps = {
			{ at = 0, kind = "shot", ref = "StoryWide", speaker = "", arg = "cut" },
			{ at = 0, kind = "crowd", ref = "Still", speaker = "", arg = "" },
			{ at = 0, kind = "actor", ref = "PitFront", speaker = "pip", arg = "Crowd_Dance" },
			{ at = 0, kind = "actor", ref = "TarpDeck", speaker = "tarp", arg = "" },
			{ at = 0, kind = "actor", ref = "StreetSpeaker", speaker = "streetspeaker", arg = "" },
			{ at = 0.8, kind = "line", ref = "P1_Pip1", speaker = "pip", arg = "" },
			{ at = 4.8, kind = "shot", ref = "SpeakerClose", speaker = "", arg = "" },
			{ at = 5.6, kind = "fx", ref = "loopPulse", speaker = "streetspeaker", arg = "" },
			{ at = 5.6, kind = "sfx", ref = "LoopPulse", speaker = "", arg = "" },
			{ at = 6.2, kind = "line", ref = "P1_Volt1", speaker = "volt", arg = "" },
			{ at = 10.2, kind = "crowd", ref = "Looped", speaker = "", arg = "" },
			{ at = 10.2, kind = "actor", ref = "PitFront", speaker = "pip", arg = "loop" },
			{ at = 10.2, kind = "shot", ref = "PitHero", speaker = "", arg = "" },
			{ at = 11, kind = "line", ref = "P1_Volt2", speaker = "volt", arg = "" },
			{ at = 15, kind = "line", ref = "P1_Pip2", speaker = "pip", arg = "looped" },
			{ at = 19, kind = "shot", ref = "DeckClose", speaker = "", arg = "" },
			{ at = 19.6, kind = "fx", ref = "deckGlow", speaker = "", arg = "" },
			{ at = 20, kind = "line", ref = "P1_Pip3", speaker = "pip", arg = "looped" },
			{ at = 24, kind = "actor", ref = "", speaker = "tarp", arg = "leave" },
			{ at = 24, kind = "sfx", ref = "TarpPull", speaker = "", arg = "" },
			{ at = 24.4, kind = "dj", ref = "DJ_Point", speaker = "", arg = "" },
			{ at = 25, kind = "line", ref = "P1_Pip4", speaker = "pip", arg = "looped" },
			{ at = 29, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 29, kind = "crowd", ref = "", speaker = "", arg = "" },
			{ at = 29.4, kind = "line", ref = "P1_Pip5", speaker = "pip", arg = "looped" },
			{ at = 34, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "P2",
		chapter = 1,
		moment = "StoryScene",
		seconds = 26,
		bed = "",
		title = "SceneTitleP2",
		steps = {
			{ at = 0, kind = "shot", ref = "PitHero", speaker = "", arg = "cut" },
			{ at = 0, kind = "actor", ref = "PitFront", speaker = "pip", arg = "loop" },
			{ at = 0.3, kind = "fx", ref = "free", speaker = "pip", arg = "" },
			{ at = 0.3, kind = "actor", ref = "PitFront", speaker = "pip", arg = "free" },
			{ at = 0.3, kind = "sfx", ref = "FreedChime", speaker = "", arg = "" },
			{ at = 1, kind = "line", ref = "P2_Pip1", speaker = "pip", arg = "" },
			{ at = 4.6, kind = "sfx", ref = "DoorBurst", speaker = "", arg = "" },
			{ at = 4.6, kind = "shot", ref = "HooplaClose", speaker = "", arg = "" },
			{ at = 4.6, kind = "actor", ref = "WingLeft", speaker = "hoopla", arg = "gasp" },
			{ at = 4.6, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "" },
			{ at = 4.8, kind = "line", ref = "P2_Hoopla1", speaker = "hoopla", arg = "" },
			{ at = 9, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "hype" },
			{ at = 9, kind = "line", ref = "P2_Hoopla2", speaker = "hoopla", arg = "" },
			{ at = 13, kind = "actor", ref = "GarageTV", speaker = "garagetv", arg = "" },
			{ at = 13, kind = "shot", ref = "GarageTV", speaker = "", arg = "" },
			{ at = 13.6, kind = "fx", ref = "tvOn", speaker = "garagetv", arg = "volt" },
			{ at = 14, kind = "line", ref = "P2_Volt1", speaker = "volt", arg = "" },
			{ at = 18, kind = "line", ref = "P2_Volt2", speaker = "volt", arg = "" },
			{ at = 22, kind = "fx", ref = "tvOff", speaker = "garagetv", arg = "" },
			{ at = 22, kind = "actor", ref = "", speaker = "garagetv", arg = "leave" },
			{ at = 22, kind = "actor", ref = "DeckRight", speaker = "pip", arg = "Crowd_Groove" },
			{ at = 22, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 22.6, kind = "line", ref = "P2_Pip2", speaker = "pip", arg = "" },
			{ at = 26, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "P3",
		chapter = 1,
		moment = "StoryScene",
		seconds = 27,
		bed = "",
		title = "SceneTitleP3",
		steps = {
			{ at = 0, kind = "shot", ref = "StoryWide", speaker = "", arg = "cut" },
			{ at = 0, kind = "crowd", ref = "Celebrate", speaker = "", arg = "" },
			{ at = 0, kind = "actor", ref = "DeckRight", speaker = "pip", arg = "Crowd_Dance" },
			{ at = 0, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "idle" },
			{ at = 0.5, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "hype" },
			{ at = 0.5, kind = "line", ref = "P3_Pip1", speaker = "pip", arg = "" },
			{ at = 4.5, kind = "line", ref = "P3_Hoopla1", speaker = "hoopla", arg = "" },
			{ at = 8.5, kind = "line", ref = "P3_Hoopla2", speaker = "hoopla", arg = "" },
			{ at = 12.5, kind = "line", ref = "P3_Hoopla3", speaker = "hoopla", arg = "" },
			{ at = 16.5, kind = "line", ref = "P3_Pip2", speaker = "pip", arg = "" },
			{ at = 20.5, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "hype" },
			{ at = 20.5, kind = "line", ref = "P3_Pip3", speaker = "pip", arg = "" },
			{ at = 24.5, kind = "crowd", ref = "", speaker = "", arg = "" },
			{ at = 24.5, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 25, kind = "fx", ref = "anthemCard", speaker = "", arg = "" },
			{ at = 27, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "C1_1",
		chapter = 2,
		moment = "StoryScene",
		seconds = 35,
		bed = "",
		title = "SceneTitleC1_1",
		steps = {
			{ at = 0, kind = "shot", ref = "StoryWide", speaker = "", arg = "cut" },
			{ at = 0, kind = "crowd", ref = "Looped", speaker = "", arg = "" },
			{ at = 0, kind = "actor", ref = "DeckRight", speaker = "knox", arg = "loop" },
			{ at = 0, kind = "actor", ref = "PitCheer", speaker = "pip", arg = "Crowd_Groove" },
			{ at = 0, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "idle" },
			{ at = 0, kind = "actor", ref = "TowerBack", speaker = "looptower", arg = "" },
			{ at = 0.5, kind = "line", ref = "C1_1_Hoopla1", speaker = "hoopla", arg = "" },
			{ at = 4.5, kind = "shot", ref = "KnoxClose", speaker = "", arg = "" },
			{ at = 5, kind = "line", ref = "C1_1_Knox1", speaker = "knox", arg = "looped" },
			{ at = 9, kind = "line", ref = "C1_1_Pip1", speaker = "pip", arg = "" },
			{ at = 13, kind = "shot", ref = "TowerClose", speaker = "", arg = "" },
			{ at = 13.4, kind = "fx", ref = "towerPulse", speaker = "looptower", arg = "" },
			{ at = 14, kind = "line", ref = "C1_1_Hoopla2", speaker = "hoopla", arg = "" },
			{ at = 18, kind = "line", ref = "C1_1_Hoopla3", speaker = "hoopla", arg = "" },
			{ at = 22, kind = "wall", ref = "volt", speaker = "", arg = "intro" },
			{ at = 22, kind = "shot", ref = "VoltWall", speaker = "", arg = "" },
			{ at = 23, kind = "line", ref = "C1_1_Volt1", speaker = "volt", arg = "" },
			{ at = 27, kind = "line", ref = "C1_1_Volt2", speaker = "volt", arg = "" },
			{ at = 30.8, kind = "actor", ref = "", speaker = "hoopla", arg = "leave" },
			{ at = 31, kind = "wall", ref = "", speaker = "", arg = "" },
			{ at = 31, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 31, kind = "crowd", ref = "", speaker = "", arg = "" },
			{ at = 31.4, kind = "line", ref = "C1_1_Knox2", speaker = "knox", arg = "looped" },
			{ at = 35, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "C1_2",
		chapter = 2,
		moment = "StoryScene",
		seconds = 20,
		bed = "",
		title = "SceneTitleC1_2",
		steps = {
			{ at = 0, kind = "shot", ref = "StoryWide", speaker = "", arg = "cut" },
			{ at = 0, kind = "actor", ref = "DeckRight", speaker = "knox", arg = "loop" },
			{ at = 0, kind = "actor", ref = "PitCheer", speaker = "pip", arg = "Crowd_Groove" },
			{ at = 0, kind = "actor", ref = "TowerBack", speaker = "looptower", arg = "" },
			{ at = 0.4, kind = "fx", ref = "towerFlicker", speaker = "looptower", arg = "" },
			{ at = 1, kind = "line", ref = "C1_2_Pip1", speaker = "pip", arg = "" },
			{ at = 5, kind = "shot", ref = "KnoxClose", speaker = "", arg = "" },
			{ at = 5.4, kind = "line", ref = "C1_2_Knox1", speaker = "knox", arg = "looped" },
			{ at = 9.6, kind = "wall", ref = "volt", speaker = "", arg = "loop" },
			{ at = 9.6, kind = "shot", ref = "VoltWall", speaker = "", arg = "" },
			{ at = 10.4, kind = "line", ref = "C1_2_Volt1", speaker = "volt", arg = "" },
			{ at = 14.4, kind = "line", ref = "C1_2_Volt2", speaker = "volt", arg = "" },
			{ at = 18.4, kind = "wall", ref = "", speaker = "", arg = "" },
			{ at = 18.4, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 20, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "C1_3",
		chapter = 2,
		moment = "StoryScene",
		seconds = 36,
		bed = "",
		title = "SceneTitleC1_3",
		steps = {
			{ at = 0, kind = "shot", ref = "TowerClose", speaker = "", arg = "cut" },
			{ at = 0, kind = "crowd", ref = "Celebrate", speaker = "", arg = "" },
			{ at = 0, kind = "actor", ref = "TowerBack", speaker = "looptower", arg = "" },
			{ at = 0, kind = "actor", ref = "DeckRight", speaker = "knox", arg = "loop" },
			{ at = 0, kind = "actor", ref = "PitCheer", speaker = "pip", arg = "Crowd_Dance" },
			{ at = 0.5, kind = "fx", ref = "towerDown", speaker = "looptower", arg = "" },
			{ at = 0.5, kind = "sfx", ref = "TowerDown", speaker = "", arg = "" },
			{ at = 2.4, kind = "shot", ref = "KnoxClose", speaker = "", arg = "" },
			{ at = 2.6, kind = "fx", ref = "free", speaker = "knox", arg = "" },
			{ at = 2.6, kind = "actor", ref = "DeckRight", speaker = "knox", arg = "free" },
			{ at = 3.4, kind = "actor", ref = "DeckRight", speaker = "knox", arg = "block" },
			{ at = 3.4, kind = "line", ref = "C1_3_Knox1", speaker = "knox", arg = "" },
			{ at = 7.4, kind = "actor", ref = "DeckRight", speaker = "knox", arg = "yes" },
			{ at = 7.4, kind = "line", ref = "C1_3_Knox2", speaker = "knox", arg = "" },
			{ at = 11.4, kind = "line", ref = "C1_3_Pip1", speaker = "pip", arg = "" },
			{ at = 15.4, kind = "wall", ref = "volt", speaker = "", arg = "lose" },
			{ at = 15.4, kind = "shot", ref = "VoltWall", speaker = "", arg = "" },
			{ at = 16, kind = "line", ref = "C1_3_Volt1", speaker = "volt", arg = "" },
			{ at = 20, kind = "line", ref = "C1_3_Volt2", speaker = "volt", arg = "" },
			{ at = 23.6, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "idle" },
			{ at = 24, kind = "wall", ref = "", speaker = "", arg = "" },
			{ at = 24, kind = "shot", ref = "StoryWide", speaker = "", arg = "" },
			{ at = 24.4, kind = "actor", ref = "DeckLeft", speaker = "hoopla", arg = "gasp" },
			{ at = 24.4, kind = "line", ref = "C1_3_Hoopla1", speaker = "hoopla", arg = "" },
			{ at = 28.4, kind = "line", ref = "C1_3_Knox3", speaker = "knox", arg = "" },
			{ at = 32.4, kind = "line", ref = "C1_3_Pip2", speaker = "pip", arg = "" },
			{ at = 35.6, kind = "crowd", ref = "", speaker = "", arg = "" },
			{ at = 35.6, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 35.6, kind = "actor", ref = "", speaker = "looptower", arg = "leave" },
			{ at = 35.8, kind = "fx", ref = "anthemCard", speaker = "", arg = "" },
			{ at = 36, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "R_Free",
		chapter = 0,
		moment = "StoryScene",
		seconds = 8,
		bed = "",
		title = "SceneTitleRFree",
		steps = {
			{ at = 0, kind = "shot", ref = "StoryWide", speaker = "", arg = "cut" },
			{ at = 0.4, kind = "line", ref = "R_Free1", speaker = "pip", arg = "" },
			{ at = 4.4, kind = "line", ref = "R_Free2", speaker = "pip", arg = "" },
			{ at = 8, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 8, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
	{
		id = "R_Boss",
		chapter = 0,
		moment = "StoryScene",
		seconds = 9,
		bed = "",
		title = "SceneTitleRBoss",
		steps = {
			{ at = 0, kind = "shot", ref = "StoryWide", speaker = "", arg = "cut" },
			{ at = 0, kind = "crowd", ref = "Looped", speaker = "", arg = "" },
			{ at = 0.4, kind = "line", ref = "R_Boss1", speaker = "pip", arg = "" },
			{ at = 4.4, kind = "line", ref = "R_Boss2", speaker = "pip", arg = "" },
			{ at = 8.6, kind = "crowd", ref = "", speaker = "", arg = "" },
			{ at = 8.6, kind = "shot", ref = "", speaker = "", arg = "" },
			{ at = 9, kind = "wait", ref = "", speaker = "", arg = "" },
		},
	},
}

-- Attribute and leaderstat names (architecture A:612-631). One writer each. Named by the spec:
-- DataState and DataSaving PlayerData; the booth's OwnerUserId, Venue, SwapBeat, FansVisible, Glow
-- and BossWins, the gear models' Level and SpawnBeat and the backdrop's VenueId StageService; the
-- player's DevShowtime Main (Studio only); the booth's
-- DropStartBeat, DropEndBeat and Combo RhythmService; LevelCap and VenueReady ProgressionService;
-- Pass_<Key> and Price_<Key> MonetizationService; the ReplicatedStorage set and crowd attributes
-- SetService; BoothIndex, FanIndex, Variant, Row and BaseSize on world parts world-builder. Every
-- other player attribute mirrors a profile or session field and has the one writer run 2 names.
local Attributes = {
	-- Player: session and booth.
	DataState = "DataState", -- Values.DataLoading | DataReady | DataUnsaved
	DataSaving = "DataSaving", -- true while this session's saves reach a store
	BoothIndex = "BoothIndex", -- 1..8, 0 = no booth (also on Booth, DeckSpot, CameraPoint, fans)
	TutorialStep = "TutorialStep",
	Difficulty = "Difficulty", -- Values.DifficultyEasy | DifficultyNormal
	-- Player: economy and venue.
	Cheers = "Cheers",
	Fans = "Fans",
	VenueIndex = "VenueIndex",
	LevelCap = "LevelCap",
	VenueReady = "VenueReady",
	-- Player: rhythm.
	Combo = "Combo", -- also on the Booth model
	HypeMeter = "HypeMeter", -- 0..Balance.Meter.Max
	DropArmed = "DropArmed",
	-- Player: gear, stats, boosts, passes, style and settings.
	GearPrefix = "Gear_", -- Gear_<id>: the level
	Hits = "Hits",
	PerfectHits = "PerfectHits",
	TapsScored = "TapsScored",
	Drops = "Drops",
	Headlines = "Headlines",
	BossClears = "BossClears",
	BossHits = "BossHits",
	BestCombo = "BestCombo",
	HypeShots = "HypeShots",
	CrowdPushes = "CrowdPushes",
	PassPrefix = "Pass_", -- Pass_<Key>: owned
	GlowSelected = "GlowSelected",
	GlowPrefix = "Glow_", -- Glow_<id>: owned
	StreakDays = "StreakDays",
	SettingPrefix = "Set_", -- Set_<key>: the value index
	DevWindow = "DevWindow", -- Studio only: Values.DevWindowSlot | DevWindowNormal
	-- Studio only (Main's DevHooks Showtime): "<Moments id>|<version or auto>|<n>", n counts up so a
	-- repeated request still changes it; the client reads it only in Studio.
	DevShowtime = "DevShowtime",
	-- Player: the story (StoryService; AwaitingMode ModeService). Scene_<id> is true for each seen
	-- scene, Record_<anthemKey> the os.time() its record was freed.
	StoryIntroSeen = "StoryIntroSeen",
	StoryCleared = "StoryCleared",
	StoryActive = "StoryActive",
	StoryCheckpoint = "StoryCheckpoint",
	LoopHold = "LoopHold", -- 0..1, the share of your pit still looped (0 outside an active chapter)
	AwaitingMode = "AwaitingMode", -- true while an arena player has not chosen a mode yet
	ScenePrefix = "Scene_",
	RecordPrefix = "Record_",
	-- Booth model (Workspace.Map.Booths.Booth<i>).
	OwnerUserId = "OwnerUserId",
	Venue = "Venue",
	SwapBeat = "SwapBeat",
	FansVisible = "FansVisible",
	Glow = "Glow",
	DropStartBeat = "DropStartBeat",
	DropEndBeat = "DropEndBeat",
	BossWins = "BossWins", -- the owner's boss clears (the TrophyLabel's number), 0 on an empty booth
	-- Gear models and the backdrop.
	Level = "Level",
	SpawnBeat = "SpawnBeat",
	VenueId = "VenueId",
	-- World parts (world-builder): crowd cards, crowd field rows, speaker cones.
	FanIndex = "FanIndex",
	Variant = "Variant",
	Row = "Row",
	BaseSize = "BaseSize",
	-- ReplicatedStorage (SetService; MonetizationService for Price_<Key>).
	SetState = "SetState", -- Values.SetGap | SetPlaying
	TrackIndex = "TrackIndex",
	TrackStartTime = "TrackStartTime",
	TrackBpm = "TrackBpm",
	TrackLengthBeats = "TrackLengthBeats",
	TrackKind = "TrackKind", -- Values.KindSet | KindBoss
	TrackRival = "TrackRival", -- a Rivals index, 0 = none
	TrackClearHits = "TrackClearHits",
	BossActive = "BossActive",
	DailyRequestTrack = "DailyRequestTrack",
	ActivePlayers = "ActivePlayers",
	CrowdMeter = "CrowdMeter",
	CrowdTarget = "CrowdTarget",
	HeadlineArmed = "HeadlineArmed",
	HeadlineStartBeat = "HeadlineStartBeat",
	HeadlineEndBeat = "HeadlineEndBeat",
	HeadlineDrops = "HeadlineDrops", -- headline drops since the server started
	PricePrefix = "Price_", -- Price_<Key>: Robux, only for rows with a real id
	-- ReplicatedStorage, the story: ServerMode and StoryOwnerUserId (ModeService); SceneIndex (0 at
	-- the menu), SceneSerial, SceneUntil, NextTrackIndex and NextBossIn (SetService); BroadcastStart
	-- and BroadcastEnd (StoryService, the finale ring); StoryFreePlay (StoryService: true only while a
	-- free-play session runs, which the menu may interrupt).
	ServerMode = "ServerMode", -- Values.ModeArena | ModeStory
	StoryOwnerUserId = "StoryOwnerUserId",
	SceneIndex = "SceneIndex",
	SceneSerial = "SceneSerial",
	SceneUntil = "SceneUntil",
	NextTrackIndex = "NextTrackIndex",
	NextBossIn = "NextBossIn",
	BroadcastStart = "BroadcastStart",
	BroadcastEnd = "BroadcastEnd",
	StoryFreePlay = "StoryFreePlay",
	-- ServerStorage, Studio only (set in Edit): "Story" makes the play server a story server.
	DevServerMode = "DevServerMode",
	-- leaderstats (Main; Tour StoryService).
	LeaderstatsFolder = "leaderstats",
	LeaderCheers = "Cheers",
	LeaderVenue = "Venue",
	LeaderTour = "Tour",
	-- Test hooks (the story client): ShowGui's StoryScene, StoryLine, LoopedFans, FreedFans and
	-- StoryCameraInPlay; TitleGui's TitleState.
	StoryScene = "StoryScene",
	StoryLine = "StoryLine",
	LoopedFans = "LoopedFans",
	FreedFans = "FreedFans",
	StoryCameraInPlay = "StoryCameraInPlay",
	TitleState = "TitleState",
	-- Test hooks (cycle 5, the story cast's actors; StoryCast writes them, gameplay never reads
	-- them): ShowGui's StoryRigs, StoryMoveLog and StoryMoveCount; each Story_<castId> model's
	-- CastId, MarkId, ActorTemplate, ActorState and ActorClip.
	StoryRigs = "StoryRigs",
	StoryMoveLog = "StoryMoveLog",
	StoryMoveCount = "StoryMoveCount",
	CastId = "CastId",
	MarkId = "MarkId",
	ActorTemplate = "ActorTemplate",
	ActorState = "ActorState",
	ActorClip = "ActorClip",
}

-- CollectionService tags (world-builder sets them; scripts find objects by tag, never by path).
local Tags = {
	Booth = "Booth",
	CrowdFan = "CrowdFan",
	CrowdField = "CrowdField",
	CameraPoint = "CameraPoint",
	AgentMarker = "AgentMarker",
	HeadlineScreen = "HeadlineScreen",
}

-- The 10 RemoteEvents in ReplicatedStorage.Remotes (made at edit time; Main asserts them).
local RemoteNames: { string } = {
	"Rhythm_TapBatch",
	"Gear_Buy",
	"Venue_Book",
	"Settings_Set",
	"Style_SelectGlow",
	"Boost_Use",
	"Ui_Notify",
	"Mode_Choose",
	"Story_Begin",
	"Story_SceneDone",
}

-- TutorialStep values; Balance.Tutorial.DoneStep equals FirstGear.
local TutorialSteps = {
	New = 0,
	FirstHit = 1,
	FirstDrop = 2,
	FirstGear = 3,
}

-- Fixed words the code writes. {placeholders} are filled by the writer, numbers through
-- RhythmMath.formatNumber. Player words only: no percentages, no seconds, no internal names.
local Copy = {
	PlateOpen = "OPEN", -- NamePlate.NameLabel of a booth with no owner
	PlateFans = "👥 {fans}",
	PlateTrophies = "🏆 {count}",
	HypeLabel = "HYPE",
	DropTag = "DROP",
	CrowdLabel = "CROWD · {count} DJs",
	CrowdLabelSolo = "CROWD · 1 DJ", -- CrowdLabel for exactly one DJ (StageFx.writeCrowd)
	TapHint = "TAP",
	DesktopHint = "SPACE or CLICK on the beat",
	JudgePerfect = "PERFECT",
	JudgeGood = "GOOD",
	ComboWord = "COMBO",
	GoalFirstDrop = "Next: First drop",
	GoalTapOnBeat = "Tap on the beat",
	GoalFillHype = "Fill the HYPE bar",
	GoalNext = "Next: {name}",
	GoalNextLevel = "Next: {name} LV {level}",
	GoalCheers = "{have} / {need} 👏",
	GoalFans = "{have} / {need} 👥",
	HoloTagReady = "{name} · TAP TO ADD · {cost}",
	HoloTagProgress = "{name} · {have} / {cost}",
	TrackBoss = "BOSS SET · {track}",
	SongLabel = "{track} · {bpm} BPM",
	TugYou = "YOU",
	YouTag = "YOU",
	DropBanner = "DROP! x{mult}",
	HeadlineBanner = "HEADLINE DROP · {count} DJs on beat · everyone x{mult}",
	HeadlineBannerSolo = "HEADLINE DROP · 1 DJ on beat · everyone x{mult}", -- HeadlineBanner for exactly one DJ (Hud)
	MovingDay = "{venue} · ×{mult} 👏 · gear up to LV {cap} · {count} new gear",
	PayoutCheers = "+{a} 👏",
	PayoutFans = "+{b} 👥",
	PerfectDrop = "PERFECT DROP",
	BossWin = "+{a} 👏 +{b} 👥 🏆",
	GearLevel = "LV {level} / {cap}",
	GearOnStage = "ON STAGE",
	GearLocked = "At the {venue}",
	VenueMult = "×{mult} 👏",
	VenueCap = "Gear up to LV {cap}",
	VenueCrowd = "Crowd: {label}",
	VenueKeep = "Your whole rig comes with you",
	StoreOwned = "Owned ✓",
	LockBoss = "🏆 {count}",
	LockStreak = "Day {day}",
	LockVip = "VIP",
	OffsetMs = "{ms} ms",
	-- luau-scripter run 3: the words the UI tree carries (buttons, titles, settings rows) and the
	-- HUD formats runs 4 and 5 fill.
	ButtonGear = "GEAR",
	ButtonShop = "SHOP",
	ButtonVenues = "VENUES",
	ButtonStyle = "STYLE",
	ButtonSettings = "≡", -- U+2261, which TextColor3 tints (U+2699 draws as a grey emoji)
	ButtonClose = "CLOSE",
	ButtonOk = "OK",
	ButtonAdd = "ADD",
	ButtonBuy = "BUY",
	ButtonBook = "BOOK",
	ButtonSelect = "SELECT",
	ButtonCalibrate = "CALIBRATE",
	ButtonApply = "APPLY",
	ButtonLineup = "HOLD",
	ButtonInvite = "INVITE",
	TitleGear = "GEAR",
	TitleVenues = "VENUES",
	TitleStyle = "STYLE",
	TitleShop = "SHOP",
	TitleSettings = "SETTINGS",
	TitleCalibrate = "CALIBRATE",
	SetReducedMotion = "Reduced motion",
	SetCameraKick = "Camera kick on drops",
	SetMusic = "Music",
	SetSfx = "Sound effects",
	SetBeatHelper = "Beat helper",
	SetEffects = "Effects",
	SetOffset = "Audio timing",
	SetCalibrate = "Find my timing",
	SetBeatClick = "Beat click",
	SetLineup = "See the whole stage",
	SetInvite = "Invite friends",
	OptAuto = "Auto",
	OptOff = "Off",
	OptOn = "On",
	OptLow = "Low",
	OptMid = "Mid",
	OptHigh = "High",
	StepDown = "-",
	StepUp = "+",
	CalibratePad = "TAP ON EVERY CLICK",
	StoreEmpty = "The shop opens soon 🎧",
	GoalDropGlyph = "🎧",
	GoalVenueGlyph = "🎟",
	CounterCheers = "👏 {n}",
	CounterFans = "👥 {n}",
	BoostCount = "{icon} {count}",
	CheckMark = "✓",
	BossWinTitle = "You beat {rival}!",
	-- luau-scripter run 5: the Venues panel's current venue and its line at the last venue, the
	-- Store price, and the calibration retry line.
	VenueNow = "Now: {venue}",
	VenueTop = "You play the biggest stage there is! 🎉",
	StorePrice = "{price} Robux",
	CalibrateAgain = "Tap the pad to try again",
	-- Showtime (reports/c2 FD7): the ticker, the title cards, the VS card and the count-in wall.
	ShowVenueSoon = "{venue} OPENS AFTER THIS SONG 🎟",
	ShowBossWinTitle = "YOU BEAT {rival}!",
	ShowBossLossTitle = "So close!",
	ShowBossLossSub = "Rematch in {count} songs 🎧",
	ShowYou = "YOU",
	ShowVs = "VS",
	ShowNewGear = "NEW GEAR · {gear}",
	ShowTierUp = "TIER UP · {gear} LV {level}",
	ShowTierMax = "{gear} · MAX",
	ShowZone = "IN THE ZONE",
	ShowNext = "NEXT · {track}",
	ShowBpm = "{bpm} BPM",
	ShowSkip = "TAP TO SKIP",
	-- experience-designer's build (reports/c2/experience-designer-build.md HANDOFF): the ticker's
	-- gear words and glyphs, the title cards' detail lines, the count-in's hint and GO, and the
	-- gear screens' caption.
	ShowNewGearWords = "NEW GEAR · {gear} · {words}",
	ShowBossWinSub = "+{cheers} 👏 +{fans} 👥 🏆",
	ShowNewGlow = "New glow: {glow} ✨",
	ShowVenueDetail = "×{mult} 👏 · gear up to LV {cap} · {count} new gear",
	ShowVenueOpen = "{venue} OPENS!",
	ShowCountHint = "Tap with the count",
	ShowGo = "GO",
	ShowScreenNew = "NEW",
	ShowGlyphNext = "🎧",
	ShowGlyphVenue = "🎟",
	ShowGlyphZone = "⚡",
	ShowGlyphFans = "🎉",
	ShowGlyphWin = "🏆",
	-- luau-scripter run S4: the between-songs line on the ticker (the wall splits it into ShowNext
	-- and ShowBpm).
	ShowTickerNext = "NEXT · {track} · {bpm} BPM",
	-- The story (reports/c4/roblox-architect-story.md, Copy): the title, chapter labels, menu, Tour
	-- Log, dialogue, LOOP bar, cards, arena touches and scene titles.
	TitleLogo = "HYPE DROP",
	TitleStory = "STORY",
	TitleStoryStart = "STORY · START",
	TitleStoryContinue = "STORY · CONTINUE · {chapter}",
	TitleStorySub = "Bring back the drop",
	TitleArena = "LIVE ARENA",
	TitleArenaSub = "Play with up to 8 DJs",
	TitleTour = "TOUR LOG",
	TitleConnecting = "Heading backstage...",
	TitleTeleportFailed = "The stage door stuck. Try again!",
	ChapterPrologue = "PROLOGUE",
	Chapter1 = "CHAPTER 1",
	Chapter2 = "CHAPTER 2",
	Chapter3 = "CHAPTER 3",
	Chapter4 = "CHAPTER 4",
	MenuTitle = "THE TOUR",
	MenuPlay = "PLAY",
	MenuReplay = "REPLAY",
	MenuFreePlay = "FREE PLAY",
	MenuArena = "LIVE ARENA",
	MenuCleared = "CLEARED ✓",
	MenuLocked = "Book the {venue} · {have} / {need} 👥",
	MenuSoon = "COMING SOON",
	MenuOpen = "CHAPTER OPEN!",
	TourTitle = "TOUR LOG",
	TourWatch = "WATCH",
	TourWatchInStory = "WATCH IN STORY MODE",
	TourRecords = "RECORDS FREED",
	TourNoRecords = "Free a venue to save its record",
	TourUnseen = "Not seen yet",
	TourBack = "BACK",
	DialogueTap = "TAP",
	DialogueSkip = "SKIP",
	LoopLabel = "LOOP",
	LoopFreed = "FREE!",
	CardCleared = "CLEARED",
	CardRecord = "🎵 Record freed: {setlist}",
	AnthemNow = "NOW PLAYING · {setlist}",
	ShowChapterOpen = "STORY: {chapter} IS OPEN",
	ShowVoltTaunt = "DJ VOLT: Obey the beat.",
	SceneTitleP0 = "The Forever Loop",
	SceneTitleP1 = "The Old Deck",
	SceneTitleP2 = "First Free",
	SceneTitleP3 = "Garage Gig",
	SceneTitleC1_1 = "Velvet Rope",
	SceneTitleC1_2 = "Crack in the Loop",
	SceneTitleC1_3 = "Tower Down",
	SceneTitleRFree = "One More Song",
	SceneTitleRBoss = "Again!",
	-- The story's dialogue lines (each at most 60 characters, no placeholder; the player is never
	-- named).
	P0_Volt1 = "Four beats. Forever. No more drops.",
	P0_Volt2 = "Stay still. Stay looped. Obey the beat.",
	P0_Hoopla1 = "Unless somebody out there still has one...",
	P0_Hoopla2 = "One real DROP. That's all it takes.",
	P1_Pip1 = "This garage is the last place in town that still dances!",
	P1_Volt1 = "Attention, garage. You are now on the Forever Loop.",
	P1_Volt2 = "Nod along. Four beats. No more dancing. Ever.",
	P1_Pip2 = "Can't... stop... nodding...",
	P1_Pip3 = "Hey... your old deck... it's glowing...",
	P1_Pip4 = "One button still works. It says... DROP.",
	P1_Pip5 = "Tap on the beat. Fill the HYPE. Then DROP it!",
	P2_Pip1 = "I... I can MOVE! I can DANCE again!",
	P2_Hoopla1 = "Nobody's DROPPED in five years! Who did that?!",
	P2_Hoopla2 = "Name's MC HOOPLA. I broke out of the loop, too.",
	P2_Volt1 = "An unauthorized drop. Find that DJ.",
	P2_Volt2 = "Every drop will be looped. Every last one.",
	P2_Pip2 = "The rest of the garage is looped. Keep hitting the beat!",
	P3_Pip1 = "Everybody's FREE! Look at them go!",
	P3_Hoopla1 = "Five years I waited for a DJ like you.",
	P3_Hoopla2 = "VOLT built his first Loop Tower at the Club.",
	P3_Hoopla3 = "That's where the loop is strongest.",
	P3_Pip2 = "Then that's where we go next!",
	P3_Pip3 = "But first, one song for the garage. Play it LOUD!",
	C1_1_Hoopla1 = "The Club. Best dance floor in the city. Once.",
	C1_1_Knox1 = "Not on the Loop List. Nobody dances in here.",
	C1_1_Pip1 = "KNOX? He used to let EVERYBODY in!",
	C1_1_Hoopla2 = "That tower keeps the whole club looped.",
	C1_1_Hoopla3 = "Free the dance floor and it goes dark.",
	C1_1_Volt1 = "The little garage DJ. How very loud of you.",
	C1_1_Volt2 = "My Loop Warden will keep you quiet.",
	C1_1_Knox2 = "Rope stays closed. Four beats. Forever.",
	C1_2_Pip1 = "The front row's moving! It's WORKING!",
	C1_2_Knox1 = "My foot is... tapping. That's not on the list.",
	C1_2_Volt1 = "You're making noise in MY club.",
	C1_2_Volt2 = "Loop them tighter. Every last one.",
	C1_3_Knox1 = "Five years I've been saying no.",
	C1_3_Knox2 = "Can I say YES now? YES! Everybody's in!",
	C1_3_Pip1 = "KNOX is free! And he's DANCING!",
	C1_3_Volt1 = "One tower. I have three more.",
	C1_3_Volt2 = "Fine. FROST will freeze you out.",
	C1_3_Hoopla1 = "FROST? The Festival DJ? He's looped too?!",
	C1_3_Knox3 = "You're on MY list now, DJ. For life.",
	C1_3_Pip2 = "Now give the Club its song back!",
	R_Free1 = "So close! They're slipping out of the loop!",
	R_Free2 = "One more song, DJ. Hit every beat!",
	R_Boss1 = "Aw, he looped everyone again!",
	R_Boss2 = "Shake it off. We go AGAIN, louder!",
}

-- An id -> array index map and an id -> row map, refusing a duplicate id.
local function buildIndex<T>(
	rows: { T },
	label: string,
	idOf: (T) -> string
): ({ [string]: number }, { [string]: T })
	local indexById: { [string]: number } = {}
	local rowById: { [string]: T } = {}
	for index, row in rows do
		local id = idOf(row)
		assert(rowById[id] == nil, "Content: duplicate " .. label .. " id " .. id)
		indexById[id] = index
		rowById[id] = row
	end
	return indexById, rowById
end

local TrackIndex, TrackById = buildIndex(Tracks, "track", function(row: Track): string
	return row.id
end)
local RivalIndex, RivalById = buildIndex(Rivals, "rival", function(row: Rival): string
	return row.id
end)
local GearIndex, GearById = buildIndex(Gear, "gear", function(row: Gear): string
	return row.id
end)
local VenueIndex, VenueById = buildIndex(Venues, "venue", function(row: Venue): string
	return row.id
end)
local GlowIndex, GlowById = buildIndex(Glows, "glow", function(row: Glow): string
	return row.id
end)
local SettingIndex, SettingByKey = buildIndex(Settings, "setting", function(row: Setting): string
	return row.key
end)
local BoostIndex, BoostById = buildIndex(Boosts, "boost", function(row: Boost): string
	return row.id
end)
local MessageIndex = buildIndex(Messages, "message", function(row: Message): string
	return row.id
end)
local _, AnimByKey = buildIndex(Anims, "anim", function(row: Anim): string
	return row.key
end)
local MomentIndex, MomentById = buildIndex(Moments, "moment", function(row: Moment): string
	return row.id
end)
local _, ShotById = buildIndex(Shots, "shot", function(row: Shot): string
	return row.id
end)
local _, CrowdMoodById = buildIndex(CrowdMoods, "crowd mood", function(row: CrowdMood): string
	return row.id
end)
local ModeIndex, ModeById = buildIndex(Modes, "mode", function(row: Mode): string
	return row.id
end)
local SetlistIndex, SetlistById = buildIndex(Setlists, "setlist", function(row: Setlist): string
	return row.id
end)
local ChapterIndex, ChapterById = buildIndex(Chapters, "chapter", function(row: Chapter): string
	return row.id
end)
local _, StoryMarkById = buildIndex(StoryMarks, "story mark", function(row: StoryMark): string
	return row.id
end)
local CastIndex, CastById = buildIndex(Cast, "cast", function(row: Cast): string
	return row.id
end)
local SceneIndex, SceneById = buildIndex(Scenes, "scene", function(row: Scene): string
	return row.id
end)
local _, ActorStateById = buildIndex(ActorStates, "actor state", function(row: ActorState): string
	return row.id
end)
-- ActorClipByCast[castId][stateId]: one actor's clip for one state (a duplicate pair is refused).
local ActorClipByCast: { [string]: { [string]: ActorClip } } = {}
for _, row in ActorClips do
	local byState: { [string]: ActorClip } = ActorClipByCast[row.cast] or {}
	assert(
		byState[row.state] == nil,
		"Content: duplicate actor clip " .. row.cast .. " " .. row.state
	)
	byState[row.state] = row
	ActorClipByCast[row.cast] = byState
end

-- Cross-references inside Content, checked once at load so a typo fails in Studio, not in play.
for _, track in Tracks do
	assert(
		track.kind == Values.KindSet or track.kind == Values.KindBoss,
		"Content: track " .. track.id .. " has an unknown kind"
	)
	assert(
		#track.pattern > 0 and string.find(track.pattern, "[^01]") == nil,
		"Content: track " .. track.id .. " pattern must be 0s and 1s"
	)
	assert(
		track.rival == 0 or Rivals[track.rival] ~= nil,
		"Content: track " .. track.id .. " names a missing rival"
	)
end
for _, rival in Rivals do
	local clips = rival.clips
	for _, clipKey in { clips.intro, clips.loop, clips.win, clips.lose, clips.bow } do
		assert(AnimByKey[clipKey] ~= nil, "Content: rival " .. rival.id .. " clip " .. clipKey)
	end
	for letter, paletteKey in rival.letters do
		assert(
			paletteKey == "" or Palette[paletteKey] ~= nil,
			"Content: rival " .. rival.id .. " letter " .. letter .. " names a missing colour"
		)
	end
end
local effectNames: { [string]: boolean } = {}
for _, effect in GearEffects do
	effectNames[effect] = true
end
for _, row in Gear do
	assert(effectNames[row.effect], "Content: gear " .. row.id .. " has an unknown effect")
end
for day, row in StreakDays do
	assert(
		row.glowId == nil or GlowById[row.glowId :: string] ~= nil,
		"Content: streak day " .. day .. " names a missing glow"
	)
end
for _, row in Anims do
	assert(AnimByKey[row.rmKey] ~= nil, "Content: anim " .. row.key .. " rmKey " .. row.rmKey)
end
local momentKinds: { [string]: boolean } = {
	[Values.MomentCutscene] = true,
	[Values.MomentFlourish] = true,
	[Values.MomentCount] = true,
}
for _, row in Moments do
	assert(momentKinds[row.kind], "Content: moment " .. row.id .. " has an unknown kind")
end
local moodUps: { [string]: boolean } = {
	[Values.MoodUpBeat] = true,
	[Values.MoodUpHey] = true,
	[Values.MoodUpWave] = true,
	[Values.MoodUpNone] = true,
	[Values.MoodUpNever] = true,
}
for _, row in CrowdMoods do
	assert(
		AnimByKey[row.nearKey] ~= nil,
		"Content: crowd mood " .. row.id .. " clip " .. row.nearKey
	)
	assert(moodUps[row.upOn], "Content: crowd mood " .. row.id .. " has an unknown upOn")
end
for _, row in Shots do
	assert(
		row.frame == Values.ShotBooth or row.frame == Values.ShotWorld,
		"Content: shot " .. row.id .. " has an unknown frame"
	)
end

-- The story rows (reports/c4/roblox-architect-story.md, "Load asserts"). Sfx refs are Main's check:
-- Content requires nothing.
local PORTRAIT_GRID = 12 -- a portrait is 12 rows of 12 letters
local LINE_MAX_CHARS = 60 -- a dialogue line fits two lines of the Dialogue panel at 844 x 390
local PLACEHOLDER_OPEN = "{"
local NO_RIVAL = 0
local stepKinds: { [string]: boolean } = {}
for _, kind in
	{
		Values.StepShot,
		Values.StepLine,
		Values.StepActor,
		Values.StepDj,
		Values.StepCrowd,
		Values.StepWall,
		Values.StepFx,
		Values.StepSfx,
		Values.StepWait,
	}
do
	stepKinds[kind] = true
end
local actorArgs: { [string]: boolean } = {
	[""] = true,
	[Values.ActorLoop] = true,
	[Values.ActorFree] = true,
	[Values.ActorLeave] = true,
}
local goals: { [string]: boolean } = {
	[Values.GoalDrop] = true,
	[Values.GoalFree] = true,
	[Values.GoalWin] = true,
	[Values.GoalSong] = true,
	[Values.GoalRing] = true,
}
local rivalClipSlots: { [string]: boolean } =
	{ intro = true, loop = true, win = true, lose = true, bow = true }
local FACING_LIMIT = 360 -- a Cast actor's facing is in -360..360 degrees
local actorKinds: { [string]: boolean } = {
	[Values.ActStance] = true,
	[Values.ActPose] = true,
	[Values.ActMove] = true,
}
-- A scene plays as the Cold Open (client-only, booth-less) or as a server-held story scene.
local sceneMoments: { [string]: boolean } = { ColdOpen = true, StoryScene = true }
local copyKeys = (Copy :: any) :: { [string]: string }

local function checkGrid(label: string, pixels: { string }, letters: { [string]: string })
	assert(#pixels == PORTRAIT_GRID, "Content: " .. label .. " needs 12 pixel rows")
	for rowIndex, line in pixels do
		assert(
			#line == PORTRAIT_GRID,
			"Content: " .. label .. " row " .. rowIndex .. " needs 12 letters"
		)
		for column = 1, #line do
			local letter = string.sub(line, column, column)
			assert(
				letters[letter] ~= nil,
				"Content: " .. label .. " uses unknown letter " .. letter
			)
		end
	end
end

for _, row in Cast do
	assert(
		row.kind == Values.CastSpeaker or row.kind == Values.CastProp,
		"Content: cast " .. row.id .. " has an unknown kind"
	)
	assert(
		row.rival == NO_RIVAL or Rivals[row.rival] ~= nil,
		"Content: cast " .. row.id .. " rival"
	)
	for letter, paletteKey in row.letters do
		assert(
			paletteKey == "" or Palette[paletteKey] ~= nil,
			"Content: cast " .. row.id .. " letter " .. letter .. " names a missing colour"
		)
	end
	assert(
		row.actor.tint == "" or Palette[row.actor.tint] ~= nil,
		"Content: cast " .. row.id .. " tint names a missing colour"
	)
	assert(row.actor.scale > 0, "Content: cast " .. row.id .. " actor scale must be above 0")
	local facing = row.actor.facing
	assert(
		type(facing) == "number" and facing >= -FACING_LIMIT and facing <= FACING_LIMIT,
		"Content: cast " .. row.id .. " facing must be a number in -360..360"
	)
	local visorDrop, visorWidth = row.actor.visorDrop, row.actor.visorWidth
	assert(
		visorDrop == nil or visorDrop >= 0,
		"Content: cast " .. row.id .. " visorDrop must be >= 0"
	)
	assert(
		visorWidth == nil or visorWidth > 0,
		"Content: cast " .. row.id .. " visorWidth must be > 0"
	)
	local visorFront = row.actor.visorFront
	assert(
		visorFront == nil or visorFront >= 0,
		"Content: cast " .. row.id .. " visorFront must be >= 0"
	)
	if row.kind == Values.CastSpeaker then
		assert(
			Palette[row.accent] ~= nil,
			"Content: cast " .. row.id .. " accent names a missing colour"
		)
		if #row.pixels > 0 then
			checkGrid("cast " .. row.id, row.pixels, row.letters)
		else
			local rival = Rivals[row.rival]
			assert(rival ~= nil, "Content: cast " .. row.id .. " has no pixels and no rival")
			checkGrid("cast " .. row.id .. " (rival)", rival.pixels, rival.letters)
		end
		if #row.loopedPixels > 0 then
			checkGrid("cast " .. row.id .. " looped", row.loopedPixels, row.letters)
		end
	end
end

-- The actors' states and clips (reports/c5/roblox-architect-cast-actors.md, "Load asserts").
for _, row in ActorStates do
	assert(actorKinds[row.kind], "Content: actor state " .. row.id .. " has an unknown kind")
	assert(
		row.fallback == "" or AnimByKey[row.fallback] ~= nil,
		"Content: actor state " .. row.id .. " fallback " .. row.fallback .. " is not an Anims key"
	)
end
for stateId, kind in
	{
		[Values.StateIdle] = Values.ActStance,
		[Values.StateDance] = Values.ActStance,
		[Values.StateStill] = Values.ActPose,
		[Values.StateTalk] = Values.ActMove,
	}
do
	local row = ActorStateById[stateId]
	assert(
		row ~= nil and row.kind == kind,
		"Content: actor state " .. stateId .. " must be a " .. kind
	)
end
for _, row in ActorClips do
	local where = "Content: actor clip " .. row.cast .. " " .. row.state
	local cast = CastById[row.cast]
	assert(
		cast ~= nil and cast.kind == Values.CastSpeaker and cast.actor.asset ~= "",
		where .. ": the cast row must be a speaker with an actor"
	)
	assert(ActorStateById[row.state] ~= nil, where .. ": unknown state")
	assert(AnimByKey[row.key] ~= nil, where .. ": " .. row.key .. " is not an Anims key")
	assert(row.fromSeconds >= 0, where .. ": fromSeconds must be >= 0")
	assert(row.phaseBeats >= 0, where .. ": phaseBeats must be >= 0")
end

local function checkStep(sceneId: string, step: SceneStep)
	local where = "Content: scene " .. sceneId .. " step at " .. step.at .. " (" .. step.kind .. ")"
	assert(stepKinds[step.kind], where .. " has an unknown kind")
	if step.kind == Values.StepLine then
		local text = copyKeys[step.ref]
		assert(text ~= nil, where .. ": line " .. step.ref .. " is not a Copy key")
		local length = utf8.len(text)
		assert(
			length ~= nil and length <= LINE_MAX_CHARS,
			where .. ": line " .. step.ref .. " is too long"
		)
		assert(
			string.find(text, PLACEHOLDER_OPEN, 1, true) == nil,
			where .. ": line " .. step.ref .. " has a placeholder"
		)
		local speaker = CastById[step.speaker]
		assert(speaker ~= nil, where .. ": speaker " .. step.speaker .. " is not a Cast row")
		assert(
			speaker.kind == Values.CastSpeaker,
			where .. ": " .. step.speaker .. " is not a speaker"
		)
		assert(step.arg == "" or step.arg == Values.LineLooped, where .. ": arg")
		assert(
			step.arg == "" or #speaker.loopedPixels > 0,
			where .. ": " .. step.speaker .. " has no looped portrait"
		)
	elseif step.kind == Values.StepActor then
		assert(CastById[step.speaker] ~= nil, where .. ": cast " .. step.speaker)
		if step.ref == "" then
			assert(step.arg == Values.ActorLeave, where .. ': ref "" needs arg leave')
		else
			assert(StoryMarkById[step.ref] ~= nil, where .. ": mark " .. step.ref)
		end
		-- an arg is "", loop, free, leave, an Anims key (a loop), or an actor state that is not the
		-- pose (still is reached only through loop)
		local state = ActorStateById[step.arg]
		assert(
			actorArgs[step.arg]
				or AnimByKey[step.arg] ~= nil
				or (state ~= nil and state.kind ~= Values.ActPose),
			where .. ": arg " .. step.arg
		)
	elseif step.kind == Values.StepShot then
		assert(step.ref == "" or ShotById[step.ref] ~= nil, where .. ": shot " .. step.ref)
		assert(step.arg == "" or step.arg == Values.ShotCut, where .. ": arg")
	elseif step.kind == Values.StepCrowd then
		assert(step.ref == "" or CrowdMoodById[step.ref] ~= nil, where .. ": mood " .. step.ref)
		assert(step.arg == "" or step.arg == Values.CrowdAll, where .. ": arg")
	elseif step.kind == Values.StepDj then
		assert(AnimByKey[step.ref] ~= nil, where .. ": anim " .. step.ref)
	elseif step.kind == Values.StepWall then
		local cast = if step.ref == "" then nil else CastById[step.ref]
		assert(
			step.ref == "" or (cast ~= nil and cast.rival > NO_RIVAL),
			where .. ": wall " .. step.ref
		)
		assert(step.arg == "" or rivalClipSlots[step.arg], where .. ": clip slot " .. step.arg)
	elseif step.kind == Values.StepFx then
		assert(
			step.speaker == "" or CastById[step.speaker] ~= nil,
			where .. ": target " .. step.speaker
		)
	end
end

for _, row in Scenes do
	assert(
		MomentById[row.moment] ~= nil and sceneMoments[row.moment] == true,
		"Content: scene " .. row.id .. " moment must be ColdOpen or StoryScene"
	)
	assert(copyKeys[row.title] ~= nil, "Content: scene " .. row.id .. " title is not a Copy key")
	assert(row.bed == "" or TrackById[row.bed] ~= nil, "Content: scene " .. row.id .. " bed")
	assert(
		row.chapter == 0 or Chapters[row.chapter] ~= nil,
		"Content: scene " .. row.id .. " chapter"
	)
	local lastAt = 0
	for _, step in row.steps do
		assert(step.at >= lastAt, "Content: scene " .. row.id .. " steps must be sorted by at")
		lastAt = step.at
		checkStep(row.id, step)
	end
	assert(lastAt <= row.seconds, "Content: scene " .. row.id .. " has a step past its seconds")
end

for _, row in Setlists do
	assert(row.venue >= 1 and row.venue <= #Venues, "Content: setlist " .. row.id .. " venue")
	for _, trackId in row.tracks do
		assert(TrackById[trackId] ~= nil, "Content: setlist " .. row.id .. " track " .. trackId)
	end
	assert(TrackById[row.anthem] ~= nil, "Content: setlist " .. row.id .. " anthem " .. row.anthem)
	assert(row.anthemKey ~= "", "Content: setlist " .. row.id .. " needs an anthemKey")
	assert(
		row.boss == ""
			or (TrackById[row.boss] ~= nil and TrackById[row.boss].kind == Values.KindBoss),
		"Content: setlist " .. row.id .. " boss must be a boss row"
	)
end

for index, row in Chapters do
	assert(copyKeys[row.label] ~= nil, "Content: chapter " .. row.id .. " label is not a Copy key")
	assert(row.venue >= 1 and row.venue <= #Venues, "Content: chapter " .. row.id .. " venue")
	assert(SetlistById[row.setlist] ~= nil, "Content: chapter " .. row.id .. " setlist")
	assert(
		row.boss == NO_RIVAL or Rivals[row.boss] ~= nil,
		"Content: chapter " .. row.id .. " boss"
	)
	if row.ready then
		assert(#row.flow > 0, "Content: chapter " .. row.id .. " has no flow")
		for stepIndex, step in row.flow do
			local where = "Content: chapter " .. index .. " flow step " .. stepIndex
			if step.kind == Values.FlowScene then
				assert(
					SceneById[step.ref] ~= nil and step.goal == "",
					where .. ": scene " .. step.ref
				)
			else
				local track = TrackById[step.ref]
				assert(
					step.kind == Values.FlowTrack and track ~= nil,
					where .. ": track " .. step.ref
				)
				assert(goals[step.goal], where .. ": goal " .. step.goal)
				assert(
					(step.goal ~= Values.GoalWin and step.goal ~= Values.GoalRing)
						or track.kind == Values.KindBoss,
					where .. ": a " .. step.goal .. " goal needs a boss row"
				)
			end
		end
	end
end

for _, row in Modes do
	assert(
		row.id == Values.ModeArena or row.id == Values.ModeStory,
		"Content: mode " .. row.id .. " is not a Values.Mode* value"
	)
	assert(copyKeys[row.label] ~= nil, "Content: mode " .. row.id .. " label is not a Copy key")
end

return deepFreeze({
	Palette = Palette,
	Values = Values,
	GearEffects = GearEffects,
	Tracks = Tracks,
	TrackIndex = TrackIndex,
	TrackById = TrackById,
	Rivals = Rivals,
	RivalIndex = RivalIndex,
	RivalById = RivalById,
	Gear = Gear,
	GearIndex = GearIndex,
	GearById = GearById,
	Venues = Venues,
	VenueIndex = VenueIndex,
	VenueById = VenueById,
	ComboTiers = ComboTiers,
	Glows = Glows,
	GlowIndex = GlowIndex,
	GlowById = GlowById,
	StreakDays = StreakDays,
	Settings = Settings,
	SettingIndex = SettingIndex,
	SettingByKey = SettingByKey,
	Boosts = Boosts,
	BoostIndex = BoostIndex,
	BoostById = BoostById,
	Messages = Messages,
	MessageIndex = MessageIndex,
	Anims = Anims,
	AnimByKey = AnimByKey,
	Moments = Moments,
	MomentIndex = MomentIndex,
	MomentById = MomentById,
	Shots = Shots,
	ShotById = ShotById,
	FanMilestones = FanMilestones,
	CrowdMoods = CrowdMoods,
	CrowdMoodById = CrowdMoodById,
	Modes = Modes,
	ModeIndex = ModeIndex,
	ModeById = ModeById,
	Setlists = Setlists,
	SetlistIndex = SetlistIndex,
	SetlistById = SetlistById,
	Chapters = Chapters,
	ChapterIndex = ChapterIndex,
	ChapterById = ChapterById,
	StoryMarks = StoryMarks,
	StoryMarkById = StoryMarkById,
	Cast = Cast,
	CastIndex = CastIndex,
	CastById = CastById,
	Scenes = Scenes,
	SceneIndex = SceneIndex,
	SceneById = SceneById,
	ActorStates = ActorStates,
	ActorStateById = ActorStateById,
	ActorClips = ActorClips,
	ActorClipByCast = ActorClipByCast,
	Attributes = Attributes,
	Tags = Tags,
	RemoteNames = RemoteNames,
	TutorialSteps = TutorialSteps,
	Copy = Copy,
})
