--!strict
-- StageFx: every booth's show, the arena's and your DJ's (architecture.md A:515-554 and the Signature
-- Moments A:1140-1177; revision 3 A4, D5, D7, E1, E4-E7 in reports/06; revision 3.1 RB10, RB15, F5-F7
-- in reports/09; luau-scripter run 4). It reads ClientState's beats, cues and attributes and changes
-- only this client's copies of the world.
-- - Gear drivers, found by socket name (F6), each scaled by RhythmMath.levelTier(Level): Light Bar
--   bars chase in the glow colour and LightCone1..tier shine; the Fog Machine's haze runs at its base
--   rate x tier; Bass Stack cones pulse their BaseSize by Motion.BeatScaleMax on the beat and ripple
--   on drops; the Laser Rig lights LaserBeam1..(1 + tier) and sweeps its LaserTargets
--   +-Fx.LaserSweepStuds (slow idle, converging when armed, fanning in the drop, never faster than
--   Fx.MaxSweepHz); the LED Wall equaliser follows RB10; the Mirror Ball spins Fx.MirrorBallRps with
--   its sparkle at base x tier; the jog wheels spin Fx.JogRps; Pyro Cannons, Confetti Cannon and the
--   Firework Rack burst on drops; the Jumbotrons show the owner's name, headshot, glow and combo
--   (RB10, written on change only); the Hologram DJ's Figure pulses its scale with its feet held.
-- - Drops (E4): armed, the lasers converge and your DJ points (D - 4); the hush dims your booth's
--   lights, Neon, beams and screens to Hush.LightFraction over Hush.DimSeconds and lights HushSpot;
--   the downbeat restores them and fires the popper (Fx.PopperBurst at DeckSpot), every owned burst
--   (count x tier x the quality scale, each <= Fx.MaxBurstParticles; PyroGlow under Reduced Motion),
--   the LED burst, the aura flare, Fx.DropSpinFactor spins, the lasers' fan and the DeckLights colour
--   cycle (Fx.DeckCycle); your DJ plays DJ_ArmsUp (fallback: the "cheer" emote) and DJ_Point at the
--   end. Another booth's drop fires its own fx; outside the quality radius only its popper.
-- - The headline: every client's booths dim, every booth fires, Fx.HeadlineBurst rings the LED wall
--   (BurstLayer), the SkyRig heads tilt-fan +-Fx.SkyHeadTiltDegrees with SkyBeam1..16 on, and the
--   WingLights turn gold. The LED wall also carries the crowd bar, the track label, the song bar and
--   24 visualiser bars on the equaliser's draws.
-- - DJ VOLT (D5): a boss row shows RivalPanel. The rig (Assets.Rigs[rigKey]) is cloned into a
--   WorldModel in RivalView with a Camera framing him from the waist up and plays clips.intro in the
--   Gap, clips.loop beat-locked through the boss track, clips.win or clips.lose on your result; when
--   the rig or a clip is missing, RivalPanel.PixelGrid (built once from the rival's 12 x 12 pixels)
--   shows instead. It slides in over Boss.IntroSeconds (a fade under Reduced Motion), with BossRewind
--   and two BossToms on the count-in.
-- - Gear landing (RB15): a piece whose SpawnBeat is ahead hangs Stage.GearDropStuds up on
--   client-local Beam cables from each CableTop to max(Stage.CableTopMinY, anchor y +
--   Stage.CableRiseStuds), drops over Stage.GearDropSeconds at that beat easing as Motion.Settle,
--   then bursts Fx.GearLand, plays GearCable and its GearTest_<id>, and runs its test effect; your DJ
--   points. Stage.HungGear keeps its cables and skips GearLand. Reduced Motion: no drop or cable, a
--   fade-in over Motion.Settle, GearLand x Fx.RmBurstFactor (hung gear's cables fade in with it).
-- - Moving Day: every owned piece plays its test effect, one per beat (Fx.RmRollCallBeats under
--   Reduced Motion, bursts x Fx.RmBurstFactor), with VenueDoors and CrowdChant on yours; the grade
--   tint follows your backdrop (Lighting.VenueGrade.TintColor).
-- - The aura: an AuraWisp clone and its AuraLight on every owner's UpperTorso in the glow colour,
--   strength = Content.ComboTiers[tier].aura, flaring on the downbeat (light only under Reduced
--   Motion). The DJ nods (Neck C0, Motion.NodDegrees, x Motion.RmNodFactor under Reduced Motion)
--   only while DJ_Groove (DJ_GrooveRm under Reduced Motion) cannot play.
-- - Quality: full fx on your booth (Low), +- Fx.NeighbourBoothsMid (Mid) or every booth (High); other
--   booths keep their pieces still and burst only the popper. Every Light under Workspace.Map plus
--   the auras goes through one gate: your booth's, then the SkyRig's, the WingLights' (not on Low) and
--   the full-fx booths' by distance, at most Fx.MaxLightsLow / Mid / High; the rest are switched off
--   here (venue and wing lights ship on). Bloom: Fx.BloomIntensityLow on Low.
-- - Photosensitivity (E7, RB15): one flash governor (flashAllowed) owns every brightness change,
--   Neon colours, light, beam and screen brightness, Decal swaps (CrowdFx asks it too) and the
--   equaliser colour: an extreme comes at most once per 1 / Fx.MaxFlashHz per booth (same-frame
--   changes are one flash); pulses only on ClientState.pulseBeat beats; pulses stay within base and
--   base x Fx.EmissivePulseMax (Fx.EmissivePulseMaxRm under Reduced Motion); nothing flashes white.
-- - Showtime's hooks (reports/c2/roblox-architect-showtime.md FD1, FD3, FD6; run S3), each a public
--   function Showtime and ShowFx call (nothing here requires them):
--   - flashSoon(key, apply): a brightness change through the governor (now, or its first allowed
--     frame); sweepSpot/cancelSweep: the booth's HushSpot re-aimed client-locally across a piece at
--     Showtime.UnboxSpotBrightness (one governed on, one off; refused during a hush, which cancels
--     it; under Reduced Motion it only fades on and off at the piece's centre); fireAll: every
--     owned piece's test effect at once (one flash, bursts capped, no GearTest sounds);
--     holdVenueLights/snapVenueLight: the backdrop's lights and pulse parts, then each piece in
--     Content.Gear order, held dark and snapped back one step per call (governed; released at the
--     latest when the next track plays).
--   - djPlay(key, beat?) and djLoop(key?): your DJ's one-shots and loop (an unpublished loop falls
--     back to DJ_Groove, which falls back to the nod); the DJ scratches (DJ_Scratch) on the next
--     beat when your combo steps up to any tier below the top one (FD4).
--   - rivalPlay(which, beat?), rivalSettle(), rivalHold(time): VOLT's clips by Content.RivalClips
--     slot (an unplayable intro falls back to Rival_Wave), his slide-in finished at once, and the
--     panel held up past the boss row. "win" also turns his model one full turn in RivalView with a
--     dizzy wobble (Balance.Showtime.VoltTurn* and VoltWobble*; none under Reduced Motion), the
--     Meshy rig's root never turning him, and plays clips.bow once Rival_Spin has ended.
--   - While ClientState.showtimeReady(), VOLT's intro (in the boss Gap) and his win or lose clip are
--     Showtime's to cue, the panel stays up after the boss row until heard beat
--     -Showtime.CountInBeats of the next track (rivalHold moves that), and Moving Day plays without
--     VenueDoors and CrowdChant (Venue Unlock has its own sounds). Without Showtime all three behave
--     as before.
--   - Every booth: a gear level that raises its tier (RhythmMath.levelTier) or reaches the last
--     venue's cap blooms Assets.Fx.TierRing around the piece (Showtime.TierRingGrow over
--     TierRingSeconds; a fade under Reduced Motion; governed) with its test burst, never at clone or
--     join; each piece of tier 2 or more on a full-fx booth keeps a TierGlint emitter at its centre
--     (Showtime.TierGlintRate x (tier - 1) x the quality scale).
--   - The RivalPanel docks above your booth on the LED wall (ClientState.wallDockX, the X ShowFx
--     gives ShowLayer); its slide keeps that X.
-- - The story (reports/c4/roblox-architect-story.md, run S6): storyRival(index?) puts a rival's face
--   on the wall outside boss rows (the rig, or the pixel grid without one; it slides in like a boss
--   entrance, with no BossRewind or toms) and keeps it there until storyRival(nil); a boss row
--   always wins the panel; rivalPlay works while it shows. deckGlow(booth) turns that booth's
--   DeckLights PerfectGold for two beats (both changes governed).
-- - Buglist #29 (world-builder run 5): a ViewportFrame in a SurfaceGui under Workspace draws
--   nothing, so RivalPanel moves at init into PlayerGui.HeadlineRival, a client SurfaceGui adorned
--   to the HeadlineScreen with HeadlineGui's face, canvas, light and z order plus one ZOffset (the
--   same 1920 x 240 canvas: the dock and the slide keep their Scale values; RivalView, the pixel
--   grid and VOLT's camera move with it). On the first frame (every module has started and ShowFx
--   holds its references) the ShowLayer follows, so VOLT's glitch, sunglasses and sparks stay over
--   his face.
-- A missing socket, template or name skips that effect and never throws. Sounds: GearCable,
-- GearTest_<id>, BossRewind, BossToms, VenueDoors, CrowdChant, FogHiss and SpeakerHum, on your
-- booth only (Showtime plays its moments' own sounds).

local CollectionService = game:GetService("CollectionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local AnimSync = require(script.Parent.AnimSync)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type Binding = AnimSync.Binding
type DropEvent = ClientState.DropEvent

-- One brightness target the governor owns: a Neon part (Color), a light, a screen or a beam.
type Glow = {
	instance: Instance,
	kind: number,
	booth: number, -- 0 = the arena
	base: Color3, -- parts: the colour at full
	baseValue: number, -- lights, screens, beams: the brightness at full
	pulses: boolean, -- it pulses on its beats (full-fx booths only)
	pulseAt: number, -- os.clock of the last pulse peak
	flareAt: number, -- os.clock of the last flare (lights above full)
	override: Color3?, -- a driver's colour instead of base (the chase, the drop cycle, gold)
	written: Color3?,
	writtenValue: number,
	held: boolean, -- holdVenueLights keeps it dark until its snapVenueLight step
}

type Panel = { bars: { GuiObject }, idle: { number } }

type Jumbo = {
	name: TextLabel?,
	headshot: ImageLabel?,
	ring: UIStroke?,
	combo: TextLabel?,
}

type Cone = { part: BasePart, base: Vector3 }

type Burst = { emitter: ParticleEmitter, base: number, spark: boolean }

type Landing = {
	startAt: number, -- server time the drop starts (the SpawnBeat's heard time)
	fade: boolean, -- Reduced Motion: a fade-in at the anchor
	parts: { BasePart },
	rest: { CFrame },
}

type GearFx = {
	id: string,
	booth: number,
	model: Model,
	anchor: CFrame,
	tier: number,
	hung: boolean,
	landing: Landing?,
	cables: { Beam },
	cableTops: { Attachment },
	glows: { Glow },
	bars: { Glow }, -- Bar1..Bar3: the chase
	heads: { Glow }, -- Heads: pulses in the drop
	cones: { Cone },
	coneAt: number,
	ball: BasePart?,
	ballOffset: CFrame, -- anchor -> Ball
	figure: BasePart?,
	figureGlow: Glow?, -- under Reduced Motion the Figure pulses brightness, not scale (E6)
	figureBase: Vector3,
	figureOffset: CFrame, -- anchor -> Figure
	figureBottom: number, -- the Figure's feet above the anchor
	figureAt: number,
	lightCones: { Beam },
	laserBeams: { Beam },
	steady: { ParticleEmitter }, -- run at base rate x tier (haze, sparkle)
	baseRates: { [ParticleEmitter]: number },
	bursts: { Burst },
	sparks: { Attachment }, -- Fx_Spark: PyroGlow under Reduced Motion
	pyroGlows: { ParticleEmitter },
	nozzles: { Attachment }, -- haze nozzles: FogPuff on the test
	panels: { Panel },
	jumbos: { Jumbo },
	connections: { RBXScriptConnection },
	level: number, -- the Level last seen (a tier-up blooms only on a raise)
	glint: Attachment?, -- the TierGlint clone at the piece's centre
	glintEmitter: ParticleEmitter?,
}

-- A TierRing blooming around a piece (destroyed when its fade ends).
type TierRing = {
	gui: BillboardGui,
	point: Attachment,
	scale: UIScale?,
	stroke: UIStroke?,
	at: number,
	rm: boolean,
}

-- The HushSpot re-aimed across a piece (sweepSpot).
type Sweep = { from: Vector3, to: Vector3, at: number, seconds: number, rm: boolean }

type Aura = {
	character: Model,
	attachment: Attachment,
	wisps: ParticleEmitter?,
	light: Light?,
	glow: Glow?,
	baseRate: number,
	baseBrightness: number,
	colour: Color3?, -- the glow colour written last
}

type RollCall = { queue: { string }, index: number, nextBeat: number, step: number, factor: number }

type Dim = { from: number, to: number, at: number, seconds: number }

type BoothFx = {
	index: number,
	model: Model,
	full: boolean,
	anchorRoot: BasePart?,
	deckSpot: BasePart?,
	jogs: { BasePart },
	jogRest: { CFrame },
	jogAngle: number,
	ballAngle: number,
	hushSpot: Light?,
	laserTargets: { Attachment },
	laserRest: { Vector3 },
	laserMode: number,
	fanUntil: number,
	popper: Attachment?,
	gear: { [string]: GearFx },
	deckGlows: { Glow }, -- DeckLights and GlowStrip (base = the glow colour)
	deckLights: Glow?,
	venueGlows: { Glow },
	venueEmitters: { ParticleEmitter },
	venueId: string,
	inDrop: boolean,
	cycle: number,
	eqBurstAt: number?,
	eqBurstColour: boolean,
	eqFadeAt: number?,
	eqFadeFrom: Color3,
	eqFadeTo: Color3,
	rollCall: RollCall?,
	hushUntil: number?,
	ownerId: number,
	owner: Player?,
	aura: Aura?,
	auraWaitFor: Model?, -- the character whose torso the aura waited for (once per character)
	ownerConnections: { RBXScriptConnection },
	connections: { RBXScriptConnection },
	hushAtt: Attachment?, -- HushSpot's attachment and its CFrame as built (sweepSpot aims it)
	hushRest: CFrame,
	sweep: Sweep?,
	lightHold: boolean, -- holdVenueLights: the venue and gear lights wait dark
	snapped: { [string]: boolean }, -- the hold's steps snapped back on (VENUE_STEP, gear ids)
	snaps: number,
}

type SkyHead = {
	head: BasePart,
	rest: CFrame,
	beam: Beam?,
	target: Attachment?,
	targetRest: Vector3,
	spread: number, -- -1 (first head) .. 1 (last)
}

-- The LED wall's HeadlineGui pieces this module writes.
type HeadlineWall = {
	crowdLabel: TextLabel?,
	crowdFill: GuiObject?,
	trackLabel: TextLabel?,
	songFill: GuiObject?,
	bars: { GuiObject },
	idle: { number },
	burst: GuiObject?,
	burstStroke: UIStroke?,
	burstSize: UDim2,
	burstAt: number?,
	burstRm: boolean,
}

-- DJ VOLT on the LED wall: the panel, the pixel fallback and the rig in RivalView.
type RivalState = {
	panel: GuiObject?,
	view: ViewportFrame?,
	grid: CanvasGroup?,
	gridFor: number, -- the Content.Rivals index the grid shows
	rigFor: number, -- the Content.Rivals index the rig was built for
	rig: Model?,
	binding: Binding?,
	shown: boolean,
	index: number,
	voltOk: boolean, -- the rig shows (else the pixel grid)
	introAt: number,
	introPending: boolean, -- the boss Gap's intro waits for this frame's render (the boss clock)
	bowAt: number,
	rest: UDim2,
	gridRest: UDim2,
	toms: { number }, -- server times of the count-in beats still to play BossToms on
	looping: boolean,
	holdPending: boolean, -- a boss result under Showtime: held until the next track's count-in
	holdUntil: number, -- server time the panel may hide after the boss row (0: no hold)
	rigRest: CFrame, -- the rig's pivot as placed in RivalView
	rigCentre: Vector3, -- its bounding-box centre (the turn's axis) and bottom centre (the wobble's)
	rigFeet: Vector3,
	turnAt: number, -- os.clock Rival_Spin started (the turn and wobble run from it); -inf: none
	bowPending: boolean, -- the win clip plays: clips.bow follows when it ends
	winKey: string,
	winSeen: boolean,
	winBy: number, -- os.clock by which the win clip must have started, or it bows at once
}

-- Your own DJ: its clips, and the Neck for the nod fallback.
type DjState = {
	character: Model?,
	humanoid: Humanoid?,
	binding: Binding?,
	grooving: boolean,
	neck: Motor6D?,
	neckC0: CFrame,
	nodAt: number,
	nodding: boolean,
	loopKey: string?, -- the loop asked for (djLoop; nil: DJ_Groove)
	loopPlaying: string?, -- the loop playing now (nil: the nod fallback)
	comboTier: number?, -- your combo tier last seen (DJ_Scratch on a step up)
}

local Fx = Balance.Fx
local Hush = Balance.Hush
local Motion = Balance.Motion
local Stage = Balance.Stage
local Boss = Balance.Boss
local Ui = Balance.Ui
local Meter = Balance.Meter
local Showtime = Balance.Showtime
local Attr = Content.Attributes
local Phases = ClientState.Phases
local Qualities = ClientState.Qualities
local Section = ClientState.Section

local KIND_PART = 1
local KIND_LIGHT = 2
local KIND_GUI = 3
local KIND_BEAM = 4
local ARENA = 0 -- the booth index of arena-wide glows
local HEADLINE = 0 -- ClientState's cue index of the headline drop
local NO_BEAT = -1
local LASER_IDLE = 0
local LASER_CONVERGE = 1
local LASER_FAN = 2
local FULL_TURN = 2 * math.pi
local SWEEPS_PER_CYCLE = 2 -- a sine sweep goes out and back: two sweeps per cycle (a math fact)
local MIN_FLASH_GAP = 1 / Fx.MaxFlashHz
local NOT_WRITTEN = -1
-- SpawnBeat is the next bar line after the next beat; a landing further than that plus a beat of
-- slack (the audio offset) belongs to another track's clock and is not animated.
local SPAWN_SLACK_BEATS = 2
local PYRO_GEAR = "sparks" -- a headline downbeat shakes your camera once you own the Pyro Cannons
local NAME = table.freeze({
	Map = "Map",
	Arena = "Arena",
	Wings = "Wings",
	Floor = "Floor",
	SkyRig = "SkyRig",
	SkyTarget = "SkyTarget",
	SkyBeam = "SkyBeam",
	Sky = "Sky",
	WingLights = "WingLights",
	HeadlineGui = "HeadlineGui",
	CrowdLabel = "CrowdLabel",
	CrowdBar = "CrowdBar",
	TrackLabel = "TrackLabel",
	SongBar = "SongBar",
	Fill = "Fill",
	Visualiser = "VisualiserBars",
	BurstLayer = "BurstLayer",
	RivalPanel = "RivalPanel",
	RivalView = "RivalView",
	HeadlineRival = "HeadlineRival", -- PlayerGui's SurfaceGui that hosts RivalPanel (buglist #29)
	PixelGrid = "PixelGrid",
	AnchorRoot = "AnchorRoot",
	DeckSpot = "DeckSpot",
	DJDeck = "DJDeck",
	DeckLights = "DeckLights",
	GlowStrip = "GlowStrip",
	JogL = "JogL",
	JogR = "JogR",
	FillAtt = "FillAtt",
	FrontFill = "FrontFill",
	HushAtt = "HushAtt",
	HushSpot = "HushSpot",
	LaserTarget = "LaserTarget",
	Gear = "Gear",
	Backdrop = "Backdrop",
	ClientFx = "ClientFx",
	Anchor = "Anchor_",
	CableTop = "CableTop",
	Bar = "^Bar%d$",
	Heads = "Heads",
	ConeL = "ConeL",
	ConeR = "ConeR",
	Ball = "Ball",
	Figure = "Figure",
	LightCone = "^LightCone(%d+)$",
	LaserBeam = "^LaserBeam(%d+)$",
	FxHaze = "Fx_Haze",
	FxSparkle = "Fx_Sparkle",
	FxConfetti = "Fx_Confetti",
	FxSpark = "Fx_Spark",
	FxShell = "Fx_Shell",
	Ripple = "Ripple",
	Nozzle = "Nozzle",
	PanelGui = "PanelGui",
	JumboGui = "JumboGui",
	Eq = "Eq",
	EqBar = "^Bar(%d+)$",
	Safe = "Safe",
	DisplayName = "DisplayName",
	Headshot = "Headshot",
	GlowRing = "GlowRing",
	Combo = "Combo",
	UpperTorso = "UpperTorso",
	Torso = "Torso",
	RootPart = "HumanoidRootPart",
	Neck = "Neck",
	VenueGrade = "VenueGrade",
	StageBloom = "StageBloom",
	BurstCount = "BurstCount",
	Cable = "Cable_",
	CableTopPoint = "CableTopPoint",
})
local GEAR_LIGHTS: { [string]: boolean } = { LaserSpot = true, BallLight = true }
local CLIP = table.freeze({
	Groove = "DJ_Groove",
	ArmsUp = "DJ_ArmsUp",
	Point = "DJ_Point",
	Hush = "DJ_Hush",
	Scratch = "DJ_Scratch", -- FD4: a combo step up, on the next beat
})
local RIVAL_INTRO = "intro" -- Content.RivalClips slots rivalPlay takes
local RIVAL_LOOP = "loop"
local RIVAL_WIN = "win"
local RIVAL_LOSE = "lose"
local RIVAL_BOW = "bow"
local RIVAL_INTRO_FALLBACK = "Rival_Wave" -- FD3.2: an unplayable entrance clip plays this instead
local HOLD_NONE = 0 -- RivalState.holdUntil with no hold
local VENUE_STEP = "" -- holdVenueLights' first step: the backdrop's lights and pulse parts
local TIER_RING = "TierRing" -- Assets.Fx templates (experience-designer's build)
local TIER_GLINT = "TierGlint"
local TIER_RING_POINT = "TierRingPoint"
local TIER_GLINT_NAME = "TierGlint_"
local WIDTH_FACTOR = "WidthFactor" -- TierRing: its size as a share of the piece's width
local RING_NAME = "Ring"
local STROKE_NAME = "Stroke"
local SCALE_NAME = "Scale"
-- A level reaching the last venue's cap blooms a ring too (MAX), though its tier stays.
local MAX_LEVEL = Content.Venues[#Content.Venues].levelCap
local EMOTE_CHEER = "cheer"
local MESSAGE_BOSS_CLEARED = "BossCleared"
local MESSAGE_BOSS_LOST = "BossLost"
local SFX = table.freeze({
	GearCable = "GearCable",
	GearTestPrefix = "GearTest_",
	BossRewind = "BossRewind",
	BossToms = "BossToms",
	VenueDoors = "VenueDoors",
	CrowdChant = "CrowdChant",
	FogHiss = "FogHiss",
	SpeakerHum = "SpeakerHum",
})
local TOM_BEATS = { -2, -1 } -- the two BossToms land on the last two beats of the boss count-in
local DECK_GLOW_BEATS = 2 -- the story's deckGlow: the DeckLights hold gold this many beats
local DECK_GLOW_COLOUR = "PerfectGold"
local SECONDS_PER_MINUTE = 60

local StageFx = {}

local _booths: { [number]: BoothFx } = {}
local _glows: { [Instance]: Glow } = {}
local _activeGlows: { [Glow]: boolean } = {}
local _dims: { [number]: Dim } = {}
local _lights: { [Light]: { booth: number, rank: number, want: boolean } } = {}
local _gateDirty = true
local _frame = 0
local _flashAt: { [string]: number } = {}
local _flashFrame: { [string]: number } = {}
local _deferred: { [string]: { () -> () } } = {} -- key -> its deferred changes, oldest first
local _fxTemplates: { [string]: Instance } = {}
local _rigsFolder: Instance? = nil
local _thumbs: { [number]: string } = {}
local _thumbPending: { [number]: boolean } = {}
local _draws: { number } = {}
local _drawsBeat: number? = nil
local _moveParts: { BasePart } = {}
local _moveCFrames: { CFrame } = {}
local _speakerHum: Sound? = nil
local _cameraRig: any = nil
local _tierRings: { TierRing } = {}
local _storyRival = 0 -- the Content.Rivals index a story scene keeps on the wall (0: none)
local _rivalHost: SurfaceGui? = nil -- PlayerGui.HeadlineRival (buglist #29)
local _headlineGui: SurfaceGui? = nil
local _showLayerPending = false -- the ShowLayer moves into _rivalHost on the first frame

local _sky: { SkyHead } = {}
local _skyOn = false
local _wingGlows: { Glow } = {}
local _wingLights: { Light } = {}
local _wingColours: { [Light]: Color3 } = {}
local _gold = false

local _headline: HeadlineWall = {
	crowdLabel = nil,
	crowdFill = nil,
	trackLabel = nil,
	songFill = nil,
	bars = {},
	idle = {},
	burst = nil,
	burstStroke = nil,
	burstSize = UDim2.new(),
	burstAt = nil,
	burstRm = false,
}

local _rival: RivalState = {
	panel = nil,
	view = nil,
	grid = nil,
	gridFor = 0,
	rigFor = 0,
	rig = nil,
	binding = nil,
	shown = false,
	index = 0,
	voltOk = false,
	introAt = -math.huge,
	introPending = false,
	bowAt = -math.huge,
	rest = UDim2.new(),
	gridRest = UDim2.new(),
	toms = {},
	looping = false,
	holdPending = false,
	holdUntil = HOLD_NONE,
	rigRest = CFrame.identity,
	rigCentre = Vector3.zero,
	rigFeet = Vector3.zero,
	turnAt = -math.huge,
	bowPending = false,
	winKey = "",
	winSeen = false,
	winBy = 0,
}

local _dj: DjState = {
	character = nil,
	humanoid = nil,
	binding = nil,
	grooving = false,
	neck = nil,
	neckC0 = CFrame.identity,
	nodAt = -math.huge,
	nodding = false,
	loopKey = nil,
	loopPlaying = nil,
	comboTier = nil,
}

-- Small helpers ------------------------------------------------------------------------------------

local function boothKey(index: number): string
	return "booth" .. index
end

local function centreBooth(): number
	local own = ClientState.boothIndex()
	return if own > 0 then own else Stage.AssignOrder[1]
end

-- Full fx: your booth (Low), +- Fx.NeighbourBoothsMid (Mid), every booth (High).
local function fullBooth(index: number): boolean
	local quality = ClientState.quality()
	if quality == Qualities.High then
		return true
	end
	local radius = if quality == Qualities.Mid then Fx.NeighbourBoothsMid else 0
	return math.abs(index - centreBooth()) <= radius
end

local function lightCap(): number
	local quality = ClientState.quality()
	if quality == Qualities.Low then
		return Fx.MaxLightsLow
	elseif quality == Qualities.Mid then
		return Fx.MaxLightsMid
	end
	return Fx.MaxLightsHigh
end

local function scaled(base: number, factor: number): number
	return math.min(Fx.MaxBurstParticles, math.ceil(base * factor))
end

local function templateBurst(templateName: string, emitterName: string?): number
	local template = _fxTemplates[templateName]
	if template == nil then
		return 0
	end
	for _, child in template:GetChildren() do
		if child:IsA("ParticleEmitter") and (emitterName == nil or child.Name == emitterName) then
			return ClientState.finite(child:GetAttribute(NAME.BurstCount)) or 0
		end
	end
	return 0
end

-- An Fx template attachment cloned at a world point under parent; nil when the template is missing.
local function fxAt(templateName: string, parent: Instance, point: Vector3): Attachment?
	local template = _fxTemplates[templateName]
	if template == nil or not template:IsA("Attachment") then
		return nil
	end
	local attachment = template:Clone()
	attachment.Parent = parent
	attachment.WorldPosition = point
	return attachment
end

-- Emits every emitter of an Fx attachment at its template BurstCount x factor, then cleans it up.
local function burstOnce(attachment: Attachment?, factor: number)
	if attachment == nil then
		return
	end
	local longest = 0
	for _, child in attachment:GetChildren() do
		if child:IsA("ParticleEmitter") then
			local base = ClientState.finite(child:GetAttribute(NAME.BurstCount)) or 0
			local count = scaled(base, factor)
			if count > 0 then
				child:Emit(count)
			end
			longest = math.max(longest, child.Lifetime.Max)
		end
	end
	task.delay(longest, function()
		attachment:Destroy()
	end)
end

local function clientFx(booth: BoothFx): Instance
	local existing = booth.model:FindFirstChild(NAME.ClientFx)
	if existing then
		return existing
	end
	local folder = Instance.new("Folder")
	folder.Name = NAME.ClientFx
	folder.Parent = booth.model
	return folder
end

local function glowColour(booth: BoothFx): Color3
	local glowId = booth.model:GetAttribute(Attr.Glow)
	local row = if type(glowId) == "string" then Content.GlowById[glowId] else nil
	return ClientState.color(if row then row.hex else Content.Glows[1].hex)
end

local function comboTierOf(booth: BoothFx): number
	return RhythmMath.comboTier(ClientState.boothNum(booth.index, Attr.Combo))
end

local function comboRow(booth: BoothFx): Content.ComboTier
	return Content.ComboTiers[comboTierOf(booth)]
end

local function ownBooth(booth: BoothFx): boolean
	return booth.index == ClientState.boothIndex()
end

local function playOwn(booth: BoothFx, key: string)
	if ownBooth(booth) then
		Sfx.play(key)
	end
end

local function numbered(parent: Instance, pattern: string, className: string): { Instance }
	local found: { { n: number, instance: Instance } } = {}
	for _, descendant in parent:GetDescendants() do
		local n = tonumber(string.match(descendant.Name, pattern))
		if n and descendant:IsA(className) then
			table.insert(found, { n = n, instance = descendant })
		end
	end
	table.sort(found, function(a, b): boolean
		return a.n < b.n
	end)
	local list: { Instance } = {}
	for _, item in found do
		table.insert(list, item.instance)
	end
	return list
end

-- The flash governor (E7, RB15) -------------------------------------------------------------------

-- True when key may show a brightness extreme now: at least 1 / Fx.MaxFlashHz after its last one,
-- or within the same frame as it (one flash across many parts). Keys: "booth<i>", "booth0" (arena).
function StageFx.flashAllowed(key: string): boolean
	if _flashFrame[key] == _frame then
		return true
	end
	local now = os.clock()
	local last = _flashAt[key]
	if last ~= nil and now - last < MIN_FLASH_GAP then
		return false
	end
	_flashAt[key] = now
	_flashFrame[key] = _frame
	return true
end

-- True when a beat pulse may run now. Pulses are bounded on their own (E7: at most one per pulse
-- beat, between base / pulseRatio() and base), so they never land within 1 / Fx.MaxFlashHz after
-- an extreme of key, but they record nothing: the hush, its restore and a landing flare keep their
-- own times.
local function pulseAllowed(key: string): boolean
	if _flashFrame[key] == _frame then
		return true
	end
	local last = _flashAt[key]
	return last == nil or os.clock() - last >= MIN_FLASH_GAP
end

-- Applies every deferred change of key, oldest first (one flash).
local function flushDeferred(key: string)
	local pending = _deferred[key]
	if pending == nil then
		return
	end
	_deferred[key] = nil
	for _, apply in pending do
		apply()
	end
end

-- A change that must happen (the hush dim, its restore, a colour back): now when allowed, else in
-- the first allowed frame. Every deferred change of a key is kept and applied in request order, so
-- a later request (the LED burst) never drops an earlier one (the restore).
local function flashSoon(key: string, apply: () -> ())
	if StageFx.flashAllowed(key) then
		flushDeferred(key)
		apply()
		return
	end
	local pending = _deferred[key]
	if pending then
		table.insert(pending, apply)
	else
		_deferred[key] = { apply }
	end
end

-- Showtime and ShowFx: a brightness change (a light snapping on, a screen or wall flash) through the
-- governor, now when key ("booth<i>", "booth0" the arena) may show an extreme, else in its first
-- allowed frame, after every change already waiting for it.
function StageFx.flashSoon(key: string, apply: () -> ())
	flashSoon(key, apply)
end

-- Glows ----------------------------------------------------------------------------------------------

-- Light, SurfaceGui and Beam each carry a Brightness.
local function setBrightness(instance: Instance, value: number)
	if instance:IsA("Light") or instance:IsA("SurfaceGui") or instance:IsA("Beam") then
		local lit: any = instance
		lit.Brightness = value
	end
end

local function addGlow(instance: Instance, kind: number, booth: number, pulses: boolean): Glow
	local existing = _glows[instance]
	if existing then
		return existing
	end
	local glow: Glow = {
		instance = instance,
		kind = kind,
		booth = booth,
		base = Color3.new(1, 1, 1),
		baseValue = 0,
		pulses = pulses,
		pulseAt = -math.huge,
		flareAt = -math.huge,
		override = nil,
		written = nil,
		writtenValue = NOT_WRITTEN,
		held = false,
	}
	if instance:IsA("BasePart") then
		glow.base = instance.Color
	elseif instance:IsA("SurfaceGui") then
		glow.baseValue = Fx.ScreenBrightness
	elseif instance:IsA("Light") or instance:IsA("Beam") then
		local lit: any = instance
		glow.baseValue = lit.Brightness
	end
	_glows[instance] = glow
	return glow
end

local function dimFactor(booth: number, now: number): number
	local dim = _dims[booth]
	if dim == nil then
		return 1
	end
	if dim.seconds <= 0 then
		return dim.to
	end
	local u = math.clamp((now - dim.at) / dim.seconds, 0, 1)
	return dim.from + (dim.to - dim.from) * u
end

local function dimMoving(booth: number, now: number): boolean
	local dim = _dims[booth]
	return dim ~= nil and dim.seconds > 0 and now - dim.at < dim.seconds
end

local function pulseRatio(): number
	return if ClientState.reducedMotion() then Fx.EmissivePulseMaxRm else Fx.EmissivePulseMax
end

-- The glow's factor now: the booth's dim x its pulse (rest = 1 / ratio between peaks) x its flare;
-- 0 while holdVenueLights holds it. Returns the factor and whether it is still changing.
local function glowFactor(glow: Glow, now: number): (number, boolean)
	if glow.held then
		return 0, false
	end
	local factor = dimFactor(glow.booth, now)
	local moving = dimMoving(glow.booth, now)
	local booth = _booths[glow.booth]
	local full = glow.booth == ARENA or (booth ~= nil and booth.full)
	if glow.pulses and full then
		local rest = 1 / pulseRatio()
		local since = now - glow.pulseAt
		local envelope = 0
		if since >= 0 and since < Motion.Beat.seconds then
			envelope = 1 - ClientState.ease(Motion.Beat, since / Motion.Beat.seconds)
			moving = true
		end
		factor *= rest + (1 - rest) * envelope
	end
	local flareSince = now - glow.flareAt
	if flareSince >= 0 and flareSince < Motion.Settle.seconds then
		local envelope = 1 - ClientState.ease(Motion.Settle, flareSince / Motion.Settle.seconds)
		factor *= 1 + (pulseRatio() - 1) * envelope
		moving = true
	end
	return factor, moving
end

-- Writes the glow's value when it changed; true while it is still changing.
local function writeGlow(glow: Glow, now: number): boolean
	local instance = glow.instance
	if instance.Parent == nil then
		return false
	end
	local factor, moving = glowFactor(glow, now)
	if glow.kind == KIND_PART then
		local colour = glow.override or glow.base
		local value = Color3.new(
			math.min(1, colour.R * factor),
			math.min(1, colour.G * factor),
			math.min(1, colour.B * factor)
		)
		if glow.written ~= value then
			glow.written = value
			local part = instance :: BasePart
			part.Color = value
		end
	else
		local value = glow.baseValue * factor
		if glow.writtenValue ~= value then
			glow.writtenValue = value
			setBrightness(instance, value)
		end
	end
	return moving
end

local function touch(glow: Glow)
	_activeGlows[glow] = true
end

local function touchBooth(index: number)
	for _, glow in _glows do
		if glow.booth == index then
			_activeGlows[glow] = true
		end
	end
end

-- Puts a glow back at full (no pulse, no override) and forgets it.
local function removeGlow(instance: Instance)
	local glow = _glows[instance]
	if glow == nil then
		return
	end
	_glows[instance] = nil
	_activeGlows[glow] = nil
	if instance.Parent == nil then
		return
	end
	if instance:IsA("BasePart") then
		instance.Color = glow.base
	else
		setBrightness(instance, glow.baseValue)
	end
end

local function pulse(glow: Glow, now: number)
	glow.pulseAt = now
	_activeGlows[glow] = true
end

local function setDim(index: number, to: number, seconds: number)
	local now = os.clock()
	_dims[index] = { from = dimFactor(index, now), to = to, at = now, seconds = seconds }
	touchBooth(index)
end

-- The light gate --------------------------------------------------------------------------------------

local RANK_OWN = 0
local RANK_SKY = 1
local RANK_WING = 2
local RANK_BOOTH = 3 -- + the distance in booths from yours
local RANK_OTHER = 100

local function boothOf(instance: Instance): number
	local model = instance:FindFirstAncestorWhichIsA("Model")
	while model do
		if CollectionService:HasTag(model, Content.Tags.Booth) then
			return ClientState.whole(model:GetAttribute(Attr.BoothIndex), 1, Stage.BoothCount)
				or ARENA
		end
		model = model:FindFirstAncestorWhichIsA("Model")
	end
	return ARENA
end

-- Booth lights rank by their booth; the Arena's two are the SkyRig's.
local function registerLight(light: Light, booth: number, want: boolean)
	local rank = RANK_OTHER
	if booth > 0 then
		rank = RANK_BOOTH
	elseif light:FindFirstAncestor(NAME.Wings) then
		rank = RANK_WING
	elseif light:FindFirstAncestor(NAME.Arena) then
		rank = RANK_SKY
	end
	_lights[light] = { booth = booth, rank = rank, want = want }
	_gateDirty = true
end

local function onMapDescendant(descendant: Instance)
	if not descendant:IsA("Light") or _lights[descendant] ~= nil then
		return
	end
	if descendant:FindFirstAncestor(NAME.ClientFx) then
		return
	end
	local want = descendant.Enabled
	if descendant.Name == NAME.HushSpot then
		want = false
	elseif GEAR_LIGHTS[descendant.Name] then
		want = true
	end
	registerLight(descendant, boothOf(descendant), want)
end

local function setWant(light: Light?, want: boolean)
	if light == nil then
		return
	end
	local info = _lights[light]
	if info and info.want ~= want then
		info.want = want
		_gateDirty = true
	end
end

-- Your booth's lights first, then the SkyRig's, the WingLights' (not on Low) and the full-fx
-- booths' by distance; at most the quality's cap stay on.
local function refreshGate()
	_gateDirty = false
	local centre = centreBooth()
	local low = ClientState.quality() == Qualities.Low
	local list: { { light: Light, order: number, allowed: boolean } } = {}
	for light, info in _lights do
		if light.Parent == nil then
			_lights[light] = nil
		else
			local order = info.rank
			local allowed = info.want
			if info.booth > 0 then
				local booth = _booths[info.booth]
				allowed = allowed and booth ~= nil and booth.full
				order = if info.booth == centre
					then RANK_OWN
					else RANK_BOOTH + math.abs(info.booth - centre)
			elseif info.rank ~= RANK_SKY then
				allowed = allowed and not low -- Low keeps your booth's and the SkyRig's only
			end
			table.insert(list, { light = light, order = order, allowed = allowed })
		end
	end
	table.sort(list, function(a, b): boolean
		if a.order ~= b.order then
			return a.order < b.order
		end
		return a.light:GetFullName() < b.light:GetFullName()
	end)
	local cap = lightCap()
	local count = 0
	for _, item in list do
		local on = item.allowed and count < cap
		if on then
			count += 1
		end
		if item.light.Enabled ~= on then
			item.light.Enabled = on
		end
	end
end

-- Gear ------------------------------------------------------------------------------------------------

local function gearRunning(gear: GearFx): boolean
	local booth = _booths[gear.booth]
	return gear.landing == nil and booth ~= nil and booth.full
end

-- The lasting tier gain (FD3.5): a TierGlint at the piece's centre from tier 2 on a full-fx booth,
-- Showtime.TierGlintRate x (tier - 1) x the quality scale.
local function applyGlint(gear: GearFx, running: boolean, scale: number)
	local wanted = running and gear.tier > 1
	if wanted and gear.glint == nil then
		local booth = _booths[gear.booth]
		local anchorRoot = if booth then booth.anchorRoot else nil
		local template = _fxTemplates[TIER_GLINT]
		if anchorRoot and template and template:IsA("Attachment") then
			local box = gear.model:GetBoundingBox()
			local glint = template:Clone()
			glint.Name = TIER_GLINT_NAME .. gear.id
			glint.Parent = anchorRoot
			glint.WorldPosition = box.Position
			gear.glint = glint
			gear.glintEmitter = glint:FindFirstChildWhichIsA("ParticleEmitter")
		end
	end
	local emitter = gear.glintEmitter
	if emitter then
		local rate = if wanted then Showtime.TierGlintRate * (gear.tier - 1) * scale else 0
		if emitter.Rate ~= rate then
			emitter.Rate = rate
		end
		if emitter.Enabled ~= wanted then
			emitter.Enabled = wanted
		end
	end
end

-- Tier-scaled steady effects (A:518-529): cones, beams, haze and sparkle, on full-fx booths only.
local function applyTier(gear: GearFx)
	local running = gearRunning(gear)
	local scale = ClientState.qualityScale()
	for index, beam in gear.lightCones do
		local on = running and index <= gear.tier
		if beam.Enabled ~= on then
			beam.Enabled = on
		end
	end
	local lasersOn = math.min(#gear.laserBeams, 1 + gear.tier)
	for index, beam in gear.laserBeams do
		local on = running and index <= lasersOn
		if beam.Enabled ~= on then
			beam.Enabled = on
		end
	end
	for _, emitter in gear.steady do
		local rate = (gear.baseRates[emitter] or 0) * gear.tier * scale
		if emitter.Rate ~= rate then
			emitter.Rate = rate
		end
		local on = running and rate > 0
		if emitter.Enabled ~= on then
			emitter.Enabled = on
		end
	end
	local booth = _booths[gear.booth]
	for _, cable in gear.cables do
		local on = booth ~= nil and (booth.full or gear.landing ~= nil)
		if cable.Enabled ~= on then
			cable.Enabled = on
		end
	end
	applyGlint(gear, running, scale)
end

local function idlePanels(gear: GearFx)
	local colour = ClientState.color(Fx.EqColor)
	for _, panel in gear.panels do
		for index, bar in panel.bars do
			local size = UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, panel.idle[index], 0)
			if bar.Size ~= size then
				bar.Size = size
			end
			if bar.BackgroundColor3 ~= colour then
				bar.BackgroundColor3 = colour
			end
		end
	end
end

local function setPanelColour(gear: GearFx, colour: Color3)
	for _, panel in gear.panels do
		for _, bar in panel.bars do
			if bar.BackgroundColor3 ~= colour then
				bar.BackgroundColor3 = colour
			end
		end
	end
end

local function setPanelHeights(gear: GearFx, heights: { number }, floor: number)
	for _, panel in gear.panels do
		for index, bar in panel.bars do
			local height = math.max(heights[index] or panel.idle[index], floor)
			local size = UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, height, 0)
			if bar.Size ~= size then
				bar.Size = size
			end
		end
	end
end

-- One equaliser bar at full height (the drop burst).
local function burstBar(bar: GuiObject?)
	if bar == nil then
		return
	end
	local size = UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, Fx.EqMaxHeight, 0)
	if bar.Size ~= size then
		bar.Size = size
	end
end

-- The jumbotron screens (RB10): written on change only.
local function writeJumbos(booth: BoothFx, gear: GearFx)
	if #gear.jumbos == 0 then
		return
	end
	local owner = booth.owner
	local name = if owner then owner.DisplayName else ""
	local image = _thumbs[booth.ownerId] or ""
	local ring = glowColour(booth)
	local row = comboRow(booth)
	local comboColour = ClientState.color(row.hex)
	for _, jumbo in gear.jumbos do
		local label = jumbo.name
		if label and label.Text ~= name then
			label.Text = name
		end
		local headshot = jumbo.headshot
		if headshot and headshot.Image ~= image then
			headshot.Image = image
		end
		local stroke = jumbo.ring
		if stroke and stroke.Color ~= ring then
			stroke.Color = ring
		end
		local combo = jumbo.combo
		if combo then
			if combo.Text ~= row.label then
				combo.Text = row.label
			end
			if combo.TextColor3 ~= comboColour then
				combo.TextColor3 = comboColour
			end
		end
	end
end

local function requestThumb(userId: number)
	if userId <= 0 or _thumbs[userId] ~= nil or _thumbPending[userId] then
		return
	end
	_thumbPending[userId] = true
	task.spawn(function()
		local ok, image = pcall(function(): string
			local size = (Enum.ThumbnailSize :: any)[Ui.JumboHeadshotSize]
			return (Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, size))
		end)
		_thumbPending[userId] = nil
		if not ok or type(image) ~= "string" then
			return -- the disc stays (RB10)
		end
		_thumbs[userId] = image
		for _, booth in _booths do
			if booth.ownerId == userId then
				for _, gear in booth.gear do
					writeJumbos(booth, gear)
				end
			end
		end
	end)
end

local function emitBursts(gear: GearFx, factor: number)
	local scale = ClientState.qualityScale() * factor
	local rm = ClientState.reducedMotion()
	for _, burst in gear.bursts do
		if not (burst.spark and rm) then
			local count = scaled(burst.base, gear.tier * scale)
			if count > 0 then
				burst.emitter:Emit(count)
			end
		end
	end
end

local function setPyroGlow(gear: GearFx, on: boolean)
	if on and #gear.pyroGlows == 0 then
		for _, spark in gear.sparks do
			local glow = fxAt("PyroGlow", spark.Parent :: Instance, spark.WorldPosition)
			if glow then
				for _, child in glow:GetChildren() do
					if child:IsA("ParticleEmitter") then
						table.insert(gear.pyroGlows, child)
					end
				end
			end
		end
	end
	for _, emitter in gear.pyroGlows do
		if emitter.Enabled ~= on then
			emitter.Enabled = on
		end
	end
end

-- The piece's test effect (on landing and in the Moving Day roll call): its bursts, its pulses, a
-- FogPuff from each haze nozzle and the laser fan for a beat, with GearTest_<id> on your booth
-- (silent: no sound, for fireAll and the tier-ups, whose moments bring their own).
local function testGear(booth: BoothFx, gear: GearFx, factor: number, silent: boolean?)
	if gear.landing ~= nil or not booth.full then
		return
	end
	local now = os.clock()
	if StageFx.flashAllowed(boothKey(booth.index)) then
		for _, glow in gear.glows do
			glow.flareAt = now -- one flare of the piece's lights, Neon and screens
			touch(glow)
		end
	end
	emitBursts(gear, factor)
	if ClientState.reducedMotion() and #gear.sparks > 0 then
		setPyroGlow(gear, true)
		task.delay(math.max(ClientState.period(), Motion.Settle.seconds), function()
			if not booth.inDrop then
				setPyroGlow(gear, false)
			end
		end)
	end
	if not ClientState.reducedMotion() then
		gear.coneAt = now
		gear.figureAt = now
	end
	local anchorRoot = booth.anchorRoot
	if anchorRoot then
		for _, nozzle in gear.nozzles do
			burstOnce(
				fxAt("FogPuff", anchorRoot, nozzle.WorldPosition),
				ClientState.qualityScale() * factor
			)
		end
	end
	if #gear.nozzles > 0 and not silent then
		playOwn(booth, SFX.FogHiss)
	end
	if #gear.laserBeams > 0 then
		booth.fanUntil = now + ClientState.period()
	end
	if #gear.panels > 0 and not ClientState.reducedMotion() then
		booth.eqBurstAt = now
	end
	if not silent then
		playOwn(booth, SFX.GearTestPrefix .. gear.id)
	end
end

-- Cables (RB15): one Beam per CableTop up to max(Stage.CableTopMinY, anchor y + CableRiseStuds).
local function addCables(booth: BoothFx, gear: GearFx, transparency: number)
	local anchorRoot = booth.anchorRoot
	if anchorRoot == nil or #gear.cables > 0 then
		return
	end
	local topY = math.max(Stage.CableTopMinY, gear.anchor.Position.Y + Stage.CableRiseStuds)
	local folder = clientFx(booth)
	local colour = ClientState.color(Stage.CableColor)
	for index, descendant in gear.model:GetDescendants() do
		if descendant:IsA("Attachment") and descendant.Name == NAME.CableTop then
			local bottom = descendant.WorldPosition
			local top = Instance.new("Attachment")
			top.Name = NAME.CableTopPoint
			top.Parent = anchorRoot
			top.WorldPosition = Vector3.new(bottom.X, topY, bottom.Z)
			local beam = Instance.new("Beam")
			beam.Name = NAME.Cable .. gear.id .. "_" .. index
			beam.Attachment0 = descendant
			beam.Attachment1 = top
			beam.Width0 = Stage.CableWidth
			beam.Width1 = Stage.CableWidth
			beam.Color = ColorSequence.new(colour)
			beam.LightEmission = 0
			beam.LightInfluence = 1
			beam.FaceCamera = true
			beam.Segments = 1
			beam.Transparency = NumberSequence.new(transparency)
			beam.Parent = folder
			table.insert(gear.cables, beam)
			table.insert(gear.cableTops, top)
		end
	end
end

local function removeCables(gear: GearFx)
	for _, cable in gear.cables do
		cable:Destroy()
	end
	for _, top in gear.cableTops do
		top:Destroy()
	end
	table.clear(gear.cables)
	table.clear(gear.cableTops)
end

local function setCableTransparency(gear: GearFx, transparency: number)
	for _, cable in gear.cables do
		cable.Transparency = NumberSequence.new(transparency)
	end
end

local function setPartsHidden(parts: { BasePart }, amount: number)
	for _, part in parts do
		if part.LocalTransparencyModifier ~= amount then
			part.LocalTransparencyModifier = amount
		end
	end
end

local function finishLanding(booth: BoothFx, gear: GearFx)
	local landing = gear.landing
	if landing == nil then
		return
	end
	gear.landing = nil
	for index, part in landing.parts do
		part.CFrame = landing.rest[index]
	end
	setPartsHidden(landing.parts, 0)
	local factor = if landing.fade then Fx.RmBurstFactor else 1
	if gear.hung then
		setCableTransparency(gear, 0)
	else
		removeCables(gear)
		local anchorRoot = booth.anchorRoot
		if anchorRoot and booth.full then
			burstOnce(
				fxAt("GearLand", anchorRoot, gear.anchor.Position),
				ClientState.qualityScale() * factor
			)
		end
	end
	playOwn(booth, SFX.GearCable)
	applyTier(gear)
	if #gear.jumbos > 0 then
		writeJumbos(booth, gear)
	end
	testGear(booth, gear, factor)
	if ownBooth(booth) and _dj.binding then
		AnimSync.cue(_dj.binding, CLIP.Point, nil)
	end
end

-- A piece whose SpawnBeat is ahead hangs up (or hides under Reduced Motion) until it lands.
local function startLanding(booth: BoothFx, gear: GearFx)
	local spawnBeat = ClientState.finite(gear.model:GetAttribute(Attr.SpawnBeat)) or NO_BEAT
	local period = ClientState.period()
	if spawnBeat <= NO_BEAT or not ClientState.hasClock() or period <= 0 or not booth.full then
		return
	end
	local startAt = ClientState.heardTime(spawnBeat)
	local untilStart = startAt - ClientState.serverNow()
	local furthest = (Meter.BarBeats + SPAWN_SLACK_BEATS) * period
	if untilStart + Stage.GearDropSeconds <= 0 or untilStart > furthest then
		return -- already down, or a SpawnBeat of another track
	end
	local parts: { BasePart } = {}
	local rest: { CFrame } = {}
	for _, descendant in gear.model:GetDescendants() do
		if descendant:IsA("BasePart") then
			table.insert(parts, descendant)
			table.insert(rest, descendant.CFrame)
		end
	end
	local fade = ClientState.reducedMotion()
	gear.landing = { startAt = startAt, fade = fade, parts = parts, rest = rest }
	if fade then
		setPartsHidden(parts, 1)
		if gear.hung then
			addCables(booth, gear, 1)
			setCableTransparency(gear, 1) -- hung cables fade in with the piece
		end
	else
		addCables(booth, gear, 0)
		local lift = Vector3.new(0, Stage.GearDropStuds, 0)
		for index, part in parts do
			part.CFrame = rest[index] + lift
		end
	end
	applyTier(gear)
end

local function stepLanding(booth: BoothFx, gear: GearFx, serverNow: number)
	local landing = gear.landing
	if landing == nil then
		return
	end
	local elapsed = serverNow - landing.startAt
	if landing.fade then
		local u = elapsed / Motion.Settle.seconds
		if u >= 1 then
			finishLanding(booth, gear)
			return
		end
		local hidden = if u <= 0 then 1 else 1 - ClientState.ease(Motion.Settle, u)
		setPartsHidden(landing.parts, hidden)
		if gear.hung then
			setCableTransparency(gear, hidden)
		end
		return
	end
	local u = elapsed / Stage.GearDropSeconds
	if u >= 1 then
		finishLanding(booth, gear)
		return
	end
	local offset = Stage.GearDropStuds
	if u > 0 then
		offset *= 1 - ClientState.ease(Motion.Settle, u)
	end
	local lift = Vector3.new(0, offset, 0)
	for index, part in landing.parts do
		table.insert(_moveParts, part)
		table.insert(_moveCFrames, landing.rest[index] + lift)
	end
end

-- A tier-up (FD3.5): the piece's test burst at factor 1, silent (Showtime plays TierUp on your
-- booth), and Assets.Fx.TierRing blooming around its bounding box, governed. Full-fx booths only.
local function tierUp(booth: BoothFx, gear: GearFx)
	if not booth.full or gear.landing ~= nil then
		return
	end
	testGear(booth, gear, 1, true)
	local template = _fxTemplates[TIER_RING]
	local anchorRoot = booth.anchorRoot
	if template == nil or not template:IsA("BillboardGui") or anchorRoot == nil then
		return -- no ring template: the burst alone
	end
	local ringTemplate: BillboardGui = template :: any
	local root: BasePart = anchorRoot :: any
	local rm = ClientState.reducedMotion()
	flashSoon(boothKey(booth.index), function()
		if gear.model.Parent == nil or booth.gear[gear.id] ~= gear then
			return
		end
		local box, size = gear.model:GetBoundingBox()
		local point = Instance.new("Attachment")
		point.Name = TIER_RING_POINT
		point.Parent = root
		point.WorldPosition = box.Position
		local gui = ringTemplate:Clone() :: BillboardGui
		local width = (ClientState.finite(gui:GetAttribute(WIDTH_FACTOR)) or 1) * size.X
		gui.Size = UDim2.fromScale(width, width)
		gui.Adornee = point
		gui.Enabled = true
		local ring = gui:FindFirstChild(RING_NAME)
		gui.Parent = clientFx(booth)
		table.insert(_tierRings, {
			gui = gui,
			point = point,
			scale = ClientState.find(ring, SCALE_NAME, "UIScale"),
			stroke = ClientState.find(ring, STROKE_NAME, "UIStroke"),
			at = os.clock(),
			rm = rm,
		})
	end)
end

-- The piece's tier from its Level. raised: a Level change (not a clone or a join), which blooms the
-- tier ring when the tier went up or the level reached the last venue's cap.
local function setTier(gear: GearFx, raised: boolean)
	local level = ClientState.finite(gear.model:GetAttribute(Attr.Level)) or 1
	local previousLevel = gear.level
	local previousTier = gear.tier
	gear.level = level
	gear.tier = math.max(1, RhythmMath.levelTier(level))
	applyTier(gear)
	local maxed = level >= MAX_LEVEL and previousLevel < MAX_LEVEL
	local booth = _booths[gear.booth]
	if raised and booth and level > previousLevel and (gear.tier > previousTier or maxed) then
		tierUp(booth, gear)
	end
end

-- Every frame: the tier rings grow (not under Reduced Motion) and fade over Showtime.TierRingSeconds
-- (Motion.Settle's easing), then go.
local function stepTierRings(now: number)
	for index = #_tierRings, 1, -1 do
		local ring = _tierRings[index]
		local u = if Showtime.TierRingSeconds > 0
			then (now - ring.at) / Showtime.TierRingSeconds
			else 1
		if u >= 1 or ring.gui.Parent == nil then
			ring.gui:Destroy()
			ring.point:Destroy()
			table.remove(_tierRings, index)
		else
			local eased = ClientState.ease(Motion.Settle, u)
			local scale = ring.scale
			if scale and not ring.rm then
				scale.Scale = 1 + (Showtime.TierRingGrow - 1) * eased
			end
			local stroke = ring.stroke
			if stroke then
				stroke.Transparency = eased
			end
		end
	end
end

local function addGear(booth: BoothFx, instance: Instance)
	if not instance:IsA("Model") or booth.gear[instance.Name] ~= nil then
		return
	end
	local id = instance.Name
	if Content.GearById[id] == nil then
		return
	end
	local anchorRoot = booth.anchorRoot
	local anchor = if anchorRoot then anchorRoot:FindFirstChild(NAME.Anchor .. id) else nil
	local anchorCFrame = if anchor and anchor:IsA("Attachment")
		then anchor.WorldCFrame
		else instance:GetPivot()
	local gear: GearFx = {
		id = id,
		booth = booth.index,
		model = instance,
		anchor = anchorCFrame,
		tier = 1,
		hung = table.find(Stage.HungGear, id) ~= nil,
		landing = nil,
		cables = {},
		cableTops = {},
		glows = {},
		bars = {},
		heads = {},
		cones = {},
		coneAt = -math.huge,
		ball = nil,
		ballOffset = CFrame.identity,
		figure = nil,
		figureGlow = nil,
		figureBase = Vector3.one,
		figureOffset = CFrame.identity,
		figureBottom = 0,
		figureAt = -math.huge,
		lightCones = {},
		laserBeams = {},
		steady = {},
		baseRates = {},
		bursts = {},
		sparks = {},
		pyroGlows = {},
		nozzles = {},
		panels = {},
		jumbos = {},
		connections = {},
		level = 0,
		glint = nil,
		glintEmitter = nil,
	}
	for _, beam in numbered(instance, NAME.LightCone, "Beam") do
		table.insert(gear.lightCones, beam :: Beam)
		table.insert(gear.glows, addGlow(beam, KIND_BEAM, booth.index, false))
	end
	for _, beam in numbered(instance, NAME.LaserBeam, "Beam") do
		table.insert(gear.laserBeams, beam :: Beam)
		table.insert(gear.glows, addGlow(beam, KIND_BEAM, booth.index, false))
	end
	local confettiBase = templateBurst("Confetti", nil)
	local sparkBase = templateBurst("PyroBurst", "Sparks")
	for _, descendant in instance:GetDescendants() do
		local name = descendant.Name
		if descendant:IsA("BasePart") then
			if string.match(name, NAME.Bar) and descendant.Material == Enum.Material.Neon then
				local glow = addGlow(descendant, KIND_PART, booth.index, true)
				glow.override = glowColour(booth)
				table.insert(gear.bars, glow)
				table.insert(gear.glows, glow)
			elseif name == NAME.Heads then
				local glow = addGlow(descendant, KIND_PART, booth.index, false)
				table.insert(gear.heads, glow)
				table.insert(gear.glows, glow)
			elseif name == NAME.ConeL or name == NAME.ConeR then
				local base = descendant:GetAttribute(Attr.BaseSize)
				table.insert(gear.cones, {
					part = descendant,
					base = if typeof(base) == "Vector3" then base else descendant.Size,
				})
			elseif name == NAME.Ball then
				gear.ball = descendant
				gear.ballOffset = anchorCFrame:ToObjectSpace(descendant.CFrame)
			elseif name == NAME.Figure then
				gear.figure = descendant
				gear.figureBase = descendant.Size
				gear.figureOffset = anchorCFrame:ToObjectSpace(descendant.CFrame)
				gear.figureBottom = gear.figureOffset.Y - descendant.Size.Y / 2
				local glow = addGlow(descendant, KIND_PART, booth.index, false)
				gear.figureGlow = glow
				table.insert(gear.glows, glow)
			end
		elseif descendant:IsA("Light") then
			table.insert(gear.glows, addGlow(descendant, KIND_LIGHT, booth.index, false))
		elseif descendant:IsA("ParticleEmitter") then
			local parentName = if descendant.Parent then descendant.Parent.Name else ""
			if name == NAME.FxHaze or name == NAME.FxSparkle then
				table.insert(gear.steady, descendant)
				gear.baseRates[descendant] = descendant.Rate
				if name == NAME.FxSparkle then
					table.insert(
						gear.bursts,
						{ emitter = descendant, base = Fx.SparkleBurst, spark = false }
					)
				end
			elseif name == NAME.FxConfetti then
				table.insert(
					gear.bursts,
					{ emitter = descendant, base = confettiBase, spark = false }
				)
			elseif name == NAME.FxSpark then
				table.insert(gear.bursts, { emitter = descendant, base = sparkBase, spark = true })
			elseif name == NAME.FxShell then
				table.insert(
					gear.bursts,
					{ emitter = descendant, base = Fx.ShellBurst, spark = false }
				)
			elseif name == NAME.Ripple or parentName == "Fx_Ripple" then
				table.insert(
					gear.bursts,
					{ emitter = descendant, base = Fx.RippleBurst, spark = false }
				)
			end
		elseif descendant:IsA("Attachment") then
			if name == NAME.FxSpark then
				table.insert(gear.sparks, descendant)
			elseif name == NAME.Nozzle then
				table.insert(gear.nozzles, descendant)
			end
		elseif descendant:IsA("SurfaceGui") then
			table.insert(gear.glows, addGlow(descendant, KIND_GUI, booth.index, false))
			if name == NAME.PanelGui then
				local eq = descendant:FindFirstChild(NAME.Eq)
				if eq then
					local panel: Panel = { bars = {}, idle = {} }
					for _, bar in numbered(eq, NAME.EqBar, "GuiObject") do
						local frame = bar :: GuiObject
						table.insert(panel.bars, frame)
						table.insert(panel.idle, frame.Size.Y.Scale)
					end
					table.insert(gear.panels, panel)
				end
			elseif name == NAME.JumboGui then
				local safe = descendant:FindFirstChild(NAME.Safe)
				local headshot = if safe then safe:FindFirstChild(NAME.Headshot) else nil
				table.insert(gear.jumbos, {
					name = ClientState.find(safe, NAME.DisplayName, "TextLabel"),
					headshot = if headshot and headshot:IsA("ImageLabel") then headshot else nil,
					ring = ClientState.find(headshot, NAME.GlowRing, "UIStroke"),
					combo = ClientState.find(safe, NAME.Combo, "TextLabel"),
				})
			end
		end
	end
	booth.gear[id] = gear
	table.insert(
		gear.connections,
		instance:GetAttributeChangedSignal(Attr.Level):Connect(function()
			setTier(gear, true)
		end)
	)
	if gear.hung then
		addCables(booth, gear, 0)
	end
	startLanding(booth, gear)
	setTier(gear, false) -- a clone or a join: no tier ring
	if booth.lightHold and not booth.snapped[id] then
		for _, glow in gear.glows do
			glow.held = true -- a piece landing during Venue Unlock's build waits for its light step
			touch(glow)
		end
	end
	writeJumbos(booth, gear)
	requestThumb(booth.ownerId)
	if ownBooth(booth) and #gear.cones > 0 and _speakerHum == nil then
		_speakerHum = Sfx.loop(SFX.SpeakerHum)
	end
end

local function removeGear(booth: BoothFx, instance: Instance)
	local gear = booth.gear[instance.Name]
	if gear == nil or gear.model ~= instance then
		return
	end
	booth.gear[instance.Name] = nil
	for _, connection in gear.connections do
		connection:Disconnect()
	end
	for _, glow in gear.glows do
		removeGlow(glow.instance)
	end
	removeCables(gear)
	for _, emitter in gear.pyroGlows do
		local attachment = emitter.Parent
		if attachment then
			attachment:Destroy()
		end
	end
	local glint = gear.glint
	if glint then
		glint:Destroy()
		gear.glint = nil
		gear.glintEmitter = nil
	end
	gear.landing = nil
	if ownBooth(booth) and #gear.cones > 0 and _speakerHum then
		Sfx.stop(_speakerHum)
		_speakerHum = nil
	end
end

-- Venues -------------------------------------------------------------------------------------------

local function unbindVenue(booth: BoothFx)
	for _, glow in booth.venueGlows do
		removeGlow(glow.instance)
	end
	table.clear(booth.venueGlows)
	table.clear(booth.venueEmitters)
	booth.venueId = ""
end

local function applyTint()
	local own = _booths[ClientState.boothIndex()]
	local row = if own then Content.VenueById[own.venueId] else nil
	local grade = Lighting:FindFirstChild(NAME.VenueGrade)
	if row and grade and grade:IsA("ColorCorrectionEffect") then
		local tint = ClientState.color(row.gradeTint)
		if grade.TintColor ~= tint then
			grade.TintColor = tint
		end
	end
end

local function applyVenueEmitters(booth: BoothFx)
	for _, emitter in booth.venueEmitters do
		if emitter.Enabled ~= booth.full then
			emitter.Enabled = booth.full
		end
	end
end

local function bindVenue(booth: BoothFx, backdrop: Instance)
	unbindVenue(booth)
	local venueId = backdrop:GetAttribute(Attr.VenueId)
	local row = if type(venueId) == "string" then Content.VenueById[venueId] else nil
	booth.venueId = if row then row.id else ""
	if row then
		for _, partName in row.pulseParts do
			local part = backdrop:FindFirstChild(partName, true)
			if part and part:IsA("BasePart") then
				table.insert(booth.venueGlows, addGlow(part, KIND_PART, booth.index, true))
			end
		end
	end
	for _, descendant in backdrop:GetDescendants() do
		if descendant:IsA("Light") then
			table.insert(booth.venueGlows, addGlow(descendant, KIND_LIGHT, booth.index, false))
		elseif descendant:IsA("ParticleEmitter") then
			table.insert(booth.venueEmitters, descendant)
		end
	end
	if booth.lightHold and not booth.snapped[VENUE_STEP] then
		for _, glow in booth.venueGlows do
			glow.held = true -- Venue Unlock: the new room stays dark until its light step
			touch(glow)
		end
	end
	applyVenueEmitters(booth)
	if ownBooth(booth) then
		applyTint()
	end
end

-- Venue Unlock's lights (FD3.1) ------------------------------------------------------------------

local function setHeld(glows: { Glow }, held: boolean)
	for _, glow in glows do
		if glow.held ~= held then
			glow.held = held
			touch(glow)
		end
	end
end

-- Every held light of the booth back on at once, governed.
local function releaseHold(booth: BoothFx)
	if not booth.lightHold then
		return
	end
	booth.lightHold = false
	flashSoon(boothKey(booth.index), function()
		if booth.lightHold then
			return -- held again meanwhile
		end
		setHeld(booth.venueGlows, false)
		for _, gear in booth.gear do
			setHeld(gear.glows, false)
		end
	end)
end

-- Showtime (Venue Unlock, FD3.1): held, every piece's lights, Neon, beams and screens go dark
-- (governed) and the arriving room binds dark (bindVenue); both wait for snapVenueLight. The room
-- on stage keeps its light until the swap replaces it with ShowFx's lit copy, so it never goes
-- dark and back on a beat later; currentRoom (a late window or a replay: no swap is coming) holds
-- it too. false releases what is still held (governed). The next track playing releases a hold
-- Showtime forgot.
function StageFx.holdVenueLights(boothIndex: number, held: boolean, currentRoom: boolean?)
	local booth = _booths[boothIndex]
	if booth == nil then
		return
	end
	if not held then
		releaseHold(booth)
		return
	end
	booth.lightHold = true
	booth.snaps = 0
	table.clear(booth.snapped)
	flashSoon(boothKey(boothIndex), function()
		if not booth.lightHold then
			return
		end
		if currentRoom then
			setHeld(booth.venueGlows, true)
		end
		for _, gear in booth.gear do
			setHeld(gear.glows, true)
		end
	end)
end

-- Showtime: the next held step snaps on (governed): first the backdrop's lights and pulse parts,
-- then each piece in Content.Gear order (a step with nothing to light is skipped). Returns this
-- snap's number (1, 2, ...: Showtime pitches LightSnap a semitone up per light), or 0 when nothing
-- is held any more.
function StageFx.snapVenueLight(boothIndex: number): number
	local booth = _booths[boothIndex]
	if booth == nil or not booth.lightHold then
		return 0
	end
	local step: { Glow }? = nil
	if not booth.snapped[VENUE_STEP] then
		booth.snapped[VENUE_STEP] = true
		if #booth.venueGlows > 0 then
			step = booth.venueGlows
		end
	end
	if step == nil then
		for _, row in Content.Gear do
			local gear = booth.gear[row.id]
			if gear and not booth.snapped[row.id] then
				booth.snapped[row.id] = true
				if #gear.glows > 0 then
					step = gear.glows
					break
				end
			end
		end
	end
	if step == nil then
		return 0
	end
	local glows: { Glow } = step
	booth.snaps += 1
	flashSoon(boothKey(boothIndex), function()
		setHeld(glows, false)
	end)
	return booth.snaps
end

-- The aura --------------------------------------------------------------------------------------------

local MAX_AURA = (function(): number
	local most = 0
	for _, row in Content.ComboTiers do
		most = math.max(most, row.aura)
	end
	return most
end)()

local function destroyAura(booth: BoothFx)
	local aura = booth.aura
	if aura == nil then
		return
	end
	booth.aura = nil
	local light = aura.light
	if light then
		removeGlow(light)
		_lights[light] = nil
		_gateDirty = true
	end
	aura.attachment:Destroy()
end

local function updateAura(booth: BoothFx)
	local aura = booth.aura
	if aura == nil then
		return
	end
	local strength = comboRow(booth).aura
	local colour = glowColour(booth)
	local recolour = aura.colour ~= colour
	aura.colour = colour
	local wisps = aura.wisps
	if wisps then
		local rate = aura.baseRate * strength * ClientState.qualityScale()
		if wisps.Rate ~= rate then
			wisps.Rate = rate
		end
		local on = strength > 0 and booth.full
		if wisps.Enabled ~= on then
			wisps.Enabled = on
		end
		if recolour then
			wisps.Color = ColorSequence.new(colour)
		end
	end
	local light = aura.light
	local glow = aura.glow
	if light and glow then
		if recolour then
			light.Color = colour
		end
		local value = if MAX_AURA > 0 then aura.baseBrightness * strength / MAX_AURA else 0
		if glow.baseValue ~= value then
			glow.baseValue = value
			touch(glow)
		end
		setWant(light, strength > 0)
	end
end

local function buildAura(booth: BoothFx)
	local owner = booth.owner
	local character = if owner then owner.Character else nil
	local current = booth.aura
	if current and current.character ~= character then
		destroyAura(booth)
	end
	if character == nil or booth.aura ~= nil then
		updateAura(booth)
		return
	end
	local template = _fxTemplates.AuraWisp
	if template == nil then
		return
	end
	local torso = character:FindFirstChild(NAME.UpperTorso)
		or character:FindFirstChild(NAME.Torso)
		or character:FindFirstChild(NAME.RootPart)
	if torso == nil or not torso:IsA("BasePart") then
		if booth.auraWaitFor ~= character then
			booth.auraWaitFor = character -- the body may still be streaming in: wait once
			task.spawn(function()
				character:WaitForChild(NAME.RootPart, Stage.CharacterWaitSeconds)
				local stillOwner = booth.owner
				if stillOwner and stillOwner.Character == character then
					buildAura(booth)
				end
			end)
		end
		return
	end
	local attachment = template:Clone() :: Attachment
	attachment.Parent = torso
	attachment.Position = Vector3.zero
	local wisps = attachment:FindFirstChildWhichIsA("ParticleEmitter")
	local light = attachment:FindFirstChildWhichIsA("Light")
	local aura: Aura = {
		character = character,
		attachment = attachment,
		wisps = wisps,
		light = light,
		glow = nil,
		baseRate = if wisps then wisps.Rate else 0,
		baseBrightness = if light then light.Brightness else 0,
		colour = nil,
	}
	if light then
		aura.glow = addGlow(light, KIND_LIGHT, booth.index, false)
		registerLight(light, booth.index, false)
	end
	booth.aura = aura
	updateAura(booth)
end

-- The DJ (D7) ------------------------------------------------------------------------------------------

local function resetNeck()
	local neck = _dj.neck
	if neck and _dj.nodding then
		neck.C0 = _dj.neckC0
	end
	_dj.nodding = false
end

-- Your DJ's loop while you stand at a booth: djLoop's key (DJ_HeadBang In The Zone), else DJ_Groove
-- (an unpublished key falls back to it); when neither can play, the Neck-C0 nod takes over.
local function startGroove()
	local binding = _dj.binding
	if binding == nil then
		_dj.loopPlaying = nil
		return
	end
	if ClientState.boothIndex() <= 0 then
		AnimSync.stopLoop(binding)
		_dj.grooving = false
		_dj.loopPlaying = nil
		return
	end
	local wanted = _dj.loopKey
	local playing: string? = nil
	if wanted and wanted ~= CLIP.Groove and AnimSync.playLoop(binding, wanted, 0) ~= nil then
		playing = wanted
	elseif AnimSync.playLoop(binding, CLIP.Groove, 0) ~= nil then
		playing = CLIP.Groove
	end
	_dj.loopPlaying = playing
	_dj.grooving = playing ~= nil
	if _dj.grooving then
		resetNeck()
	end
end

local function unbindDj()
	local binding = _dj.binding
	if binding then
		AnimSync.unbind(binding)
	end
	resetNeck()
	_dj.binding = nil
	_dj.character = nil
	_dj.humanoid = nil
	_dj.neck = nil
	_dj.grooving = false
end

local function bindDj(character: Model)
	unbindDj()
	_dj.character = character
	task.spawn(function()
		local humanoid = character:WaitForChild("Humanoid", Stage.CharacterWaitSeconds)
		if humanoid == nil or not humanoid:IsA("Humanoid") or _dj.character ~= character then
			return
		end
		local animator = humanoid:WaitForChild("Animator", Stage.CharacterWaitSeconds)
		if animator == nil or not animator:IsA("Animator") or _dj.character ~= character then
			return
		end
		_dj.humanoid = humanoid
		_dj.binding = AnimSync.bind(animator)
		for _, descendant in character:GetDescendants() do
			if descendant:IsA("Motor6D") and descendant.Name == NAME.Neck then
				_dj.neck = descendant
				_dj.neckC0 = descendant.C0
				break
			end
		end
		startGroove()
	end)
end

local function djCue(key: string, beat: number?): boolean
	local binding = _dj.binding
	return binding ~= nil and AnimSync.cue(binding, key, beat) ~= nil
end

-- Showtime: a one-shot of your DJ (a Content.Anims key: DJ_Wave, DJ_Spin, DJ_VictoryPose, DJ_Bow,
-- DJ_CrowdPump...) whose hit lands on heard beat `beat`, or at once. False when it cannot play
-- (an unpublished id, no character yet): your DJ keeps grooving.
function StageFx.djPlay(key: string, beat: number?): boolean
	if Content.AnimByKey[key] == nil then
		return false
	end
	return djCue(key, beat)
end

-- Showtime: your DJ's loop (DJ_HeadBang In The Zone; nil: back to DJ_Groove). Returns the key that
-- plays now: the asked one, DJ_Groove when it cannot play, or nil for the nod fallback.
function StageFx.djLoop(key: string?): string?
	_dj.loopKey = key
	startGroove()
	return _dj.loopPlaying
end

-- The loop your DJ plays now (Showtime's DjLoop test hook reads it), or nil while the nod stands in.
function StageFx.djLoopPlaying(): string?
	return _dj.loopPlaying
end

-- FD4: your combo stepping up to any tier below the top one (x2, x3) scratches on the next beat; the
-- top tier is In The Zone's (DJ_HeadBang). Your first reading is the baseline.
local function onOwnCombo(booth: BoothFx)
	local tier = comboTierOf(booth)
	local previous = _dj.comboTier
	_dj.comboTier = tier
	if previous == nil or tier <= previous or tier >= #Content.ComboTiers then
		return
	end
	if ClientState.hasClock() then
		djCue(CLIP.Scratch, math.floor(ClientState.beatNow()) + 1)
	end
end

local function djCheer()
	local humanoid = _dj.humanoid
	if humanoid == nil then
		return
	end
	task.spawn(function()
		pcall(function()
			humanoid:PlayEmoteAsync(EMOTE_CHEER)
		end)
	end)
end

-- The equaliser draws (RB10) --------------------------------------------------------------------------

-- The shared draws of heard beat k: Random.new(TrackIndex x Fx.EqSeedStride + k) in
-- Fx.EqMinHeight..EqMaxHeight, so every client and every booth shows the same bars.
local function drawsFor(k: number, count: number): { number }
	if _drawsBeat == k and #_draws >= count then
		return _draws
	end
	local rng = Random.new(ClientState.trackIndex() * Fx.EqSeedStride + k)
	table.clear(_draws)
	for index = 1, count do
		_draws[index] = rng:NextNumber(Fx.EqMinHeight, Fx.EqMaxHeight)
	end
	_drawsBeat = k
	return _draws
end

local function startEqColourFade(booth: BoothFx, toBurst: boolean)
	local burst = ClientState.color(Fx.EqBurstColor)
	local normal = ClientState.color(Fx.EqColor)
	booth.eqFadeFrom = if toBurst then normal else burst
	booth.eqFadeTo = if toBurst then burst else normal
	booth.eqFadeAt = os.clock()
end

-- The LED wall (HeadlineGui) ---------------------------------------------------------------------------

local function writeCrowd()
	local target = ClientState.crowdTarget()
	local fill = _headline.crowdFill
	if fill then
		local share = if target > 0 then math.clamp(ClientState.crowdMeter() / target, 0, 1) else 0
		local size = UDim2.new(share, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		if fill.Size ~= size then
			fill.Size = size
		end
	end
	local label = _headline.crowdLabel
	if label then
		local count = ClientState.activePlayers()
		local key = if count == 1 then "CrowdLabelSolo" else "CrowdLabel" -- one DJ: the singular
		local text = ClientState.copy(key, { count = count })
		if label.Text ~= text then
			label.Text = text
		end
	end
end

local function writeTrackLabel()
	local label = _headline.trackLabel
	local row = ClientState.trackRow()
	if label == nil or row == nil then
		return
	end
	local text = if ClientState.isBossTrack()
		then ClientState.copy("TrackBoss", { track = row.displayName })
		else row.displayName
	if label.Text ~= text then
		label.Text = text
	end
end

local function writeSongBar(k: number)
	local fill = _headline.songFill
	local length = ClientState.lengthBeats()
	if fill == nil or length <= 0 then
		return
	end
	local share = math.clamp((k + 1) / length, 0, 1)
	local size = UDim2.new(share, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
	if fill.Size ~= size then
		fill.Size = size
	end
end

local function idleWall()
	for index, bar in _headline.bars do
		local size = UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, _headline.idle[index], 0)
		if bar.Size ~= size then
			bar.Size = size
		end
	end
end

-- SkyRig and WingLights -----------------------------------------------------------------------------------

local function setSky(on: boolean)
	if _skyOn == on then
		return
	end
	_skyOn = on
	flashSoon(boothKey(ARENA), function()
		for _, head in _sky do
			local beam = head.beam
			if beam and beam.Enabled ~= on then
				beam.Enabled = on
			end
			if not on then
				head.head.CFrame = head.rest
				local target = head.target
				if target then
					target.WorldPosition = head.targetRest
				end
			end
		end
	end)
end

local function setGold(on: boolean)
	if _gold == on then
		return
	end
	_gold = on
	flashSoon(boothKey(ARENA), function()
		local gold = ClientState.color(Fx.EqBurstColor)
		for _, glow in _wingGlows do
			glow.override = if on then gold else nil
			touch(glow)
		end
		for _, light in _wingLights do
			light.Color = if on then gold else (_wingColours[light] or light.Color)
		end
	end)
end

-- DJ VOLT (D5) -----------------------------------------------------------------------------------------

local function buildGrid(index: number)
	local panel = _rival.panel
	local row = Content.Rivals[index]
	if panel == nil or row == nil or _rival.gridFor == index then
		return
	end
	local old = _rival.grid
	if old then
		old:Destroy()
	end
	local grid = Instance.new("CanvasGroup")
	grid.Name = NAME.PixelGrid
	grid.Size = UDim2.fromScale(1, 1)
	grid.BackgroundTransparency = 1
	grid.BorderSizePixel = 0
	grid.ZIndex = (_rival.view and _rival.view.ZIndex or 1) + 1
	grid.Visible = false
	local rows = #row.pixels
	for y, line in row.pixels do
		local columns = #line
		for x = 1, columns do
			local key = row.letters[string.sub(line, x, x)]
			if key ~= nil and key ~= "" then
				local pixel = Instance.new("Frame")
				pixel.Name = string.format("Pixel%02d_%02d", y, x)
				pixel.BorderSizePixel = 0
				pixel.BackgroundColor3 = ClientState.color(key)
				pixel.Size = UDim2.fromScale(1 / columns, 1 / rows)
				pixel.Position = UDim2.fromScale((x - 1) / columns, (y - 1) / rows)
				pixel.Parent = grid
			end
		end
	end
	grid.Parent = panel
	_rival.grid = grid
	_rival.gridFor = index
	_rival.gridRest = grid.Position
end

-- The rig in RivalView's WorldModel with a Camera on him from the waist up; false when it cannot be.
local function buildVolt(index: number): boolean
	if _rival.rigFor == index then
		return _rival.rig ~= nil
	end
	_rival.rigFor = index
	local old = _rival.rig
	if old then
		old:Destroy()
	end
	_rival.rig = nil
	local oldBinding = _rival.binding
	if oldBinding then
		AnimSync.unbind(oldBinding)
	end
	_rival.binding = nil
	local view = _rival.view
	local row = Content.Rivals[index]
	local rigs = _rigsFolder
	local template = if rigs
			and row
			and row.rigKey ~= ""
		then rigs:FindFirstChild(row.rigKey)
		else nil
	if view == nil or template == nil or not template:IsA("Model") then
		return false
	end
	local worldModel = view:FindFirstChildOfClass("WorldModel")
	if worldModel == nil then
		local created = Instance.new("WorldModel")
		created.Parent = view
		worldModel = created
	end
	local rig = template:Clone()
	local animator = rig:FindFirstChildWhichIsA("Animator", true)
	if animator == nil then
		rig:Destroy()
		return false
	end
	rig.Parent = worldModel
	local boxCFrame, size = rig:GetBoundingBox()
	local bottom = boxCFrame.Position.Y - size.Y / 2
	local top = boxCFrame.Position.Y + size.Y / 2
	local waist = bottom + size.Y * Boss.ViewWaistFraction
	local centreY = (waist + top) / 2
	local height = (top - waist) * Boss.ViewPadding
	local distance = (height / 2) / math.tan(math.rad(Boss.ViewFov) / 2)
	local focus = Vector3.new(boxCFrame.Position.X, centreY, boxCFrame.Position.Z)
	local camera = view.CurrentCamera
	if camera == nil then
		local created = Instance.new("Camera")
		created.Parent = view
		camera = created
	end
	local viewCamera = camera :: Camera
	viewCamera.FieldOfView = Boss.ViewFov
	viewCamera.CFrame = CFrame.lookAt(focus + Vector3.new(0, 0, distance), focus) -- VOLT faces +Z
	view.CurrentCamera = viewCamera
	_rival.rig = rig
	_rival.binding = AnimSync.bind(animator :: Animator)
	_rival.rigRest = rig:GetPivot()
	_rival.rigCentre = boxCFrame.Position
	_rival.rigFeet = Vector3.new(boxCFrame.Position.X, bottom, boxCFrame.Position.Z)
	_rival.turnAt = -math.huge
	return true
end

local function showVolt(ok: boolean)
	_rival.voltOk = ok
	local view = _rival.view
	if view and view.Visible ~= ok then
		view.Visible = ok
	end
	local grid = _rival.grid
	if grid and grid.Visible == ok then
		grid.Visible = not ok
	end
end

local function rivalClip(which: string): string?
	local row = Content.Rivals[_rival.index]
	if row == nil then
		return nil
	end
	return (row.clips :: any)[which]
end

-- The RivalPanel docks above your booth on the LED wall (ClientState.wallDockX: the X ShowFx gives
-- ShowLayer, FD6); stepRival's slide keeps that X.
local function dockRival()
	local panel = _rival.panel
	if panel == nil then
		return
	end
	local x = ClientState.wallDockX()
	local rest = _rival.rest
	if rest.X.Scale ~= x then
		_rival.rest = UDim2.new(x, rest.X.Offset, rest.Y.Scale, rest.Y.Offset)
		if not _rival.shown then
			panel.Position = _rival.rest
		end
	end
end

-- VOLT's turn and wobble end: the rig back at its rest pose.
local function resetTurn()
	if _rival.turnAt == -math.huge then
		return
	end
	_rival.turnAt = -math.huge
	local rig = _rival.rig
	if rig then
		rig:PivotTo(_rival.rigRest)
	end
end

-- An entrance clip, or Rival_Wave when it cannot play (FD3.2).
local function cueIntro(binding: Binding, key: string, beat: number?): boolean
	return AnimSync.cue(binding, key, beat) ~= nil
		or AnimSync.cue(binding, RIVAL_INTRO_FALLBACK, beat) ~= nil
end

-- VOLT plays the clip of a Content.RivalClips slot: a looped row (loop, lose) as his loop, a
-- one-shot over a stopped loop with its hit on heard beat `beat` (or at once). "win" also starts
-- the code turn once the clip plays and the bow once it ends; "bow" ends a win clip still playing.
-- The pixel grid bows on win and bow. False when the rig cannot play it (the grid shows).
local function playRival(which: string, beat: number?): boolean
	if not _rival.shown then
		return false
	end
	_rival.introPending = false -- a clip asked for now replaces the Gap's pending intro
	local key = rivalClip(which)
	if key == nil then
		return false
	end
	if which == RIVAL_WIN or which == RIVAL_BOW then
		_rival.bowAt = os.clock() -- the pixel grid's bow dip (D5)
	end
	if which ~= RIVAL_WIN then
		_rival.bowPending = false
		resetTurn()
	end
	local binding = _rival.binding
	if binding == nil or not _rival.voltOk then
		return false
	end
	local row = Content.AnimByKey[key]
	if row and row.looped then
		return AnimSync.playLoop(binding, key, 0) ~= nil
	end
	AnimSync.stopLoop(binding)
	if which == RIVAL_BOW and _rival.winKey ~= "" then
		AnimSync.stopShot(binding, _rival.winKey)
	end
	local played = if which == RIVAL_INTRO
		then cueIntro(binding, key, beat)
		else AnimSync.cue(binding, key, beat) ~= nil
	if which == RIVAL_WIN then
		resetTurn()
		local lead = if beat then math.max(0, ClientState.secondsUntilBeat(beat)) else 0
		_rival.winKey = key
		_rival.winSeen = false
		_rival.bowPending = true
		_rival.winBy = os.clock() + lead + Motion.Settle.seconds
	end
	return played
end

-- story: a story scene's wall face (it slides in; no BossRewind, no toms, and Showtime cues its
-- clips), else a boss row's panel.
local function showRival(index: number, story: boolean)
	local panel = _rival.panel
	if panel == nil then
		return
	end
	_rival.shown = true
	_rival.index = index
	_rival.looping = false
	_rival.holdPending = false
	_rival.holdUntil = HOLD_NONE
	_rival.bowPending = false
	dockRival()
	buildGrid(index)
	local hasRig = buildVolt(index)
	local binding = _rival.binding
	local intro = rivalClip(RIVAL_INTRO)
	local loop = rivalClip(RIVAL_LOOP)
	local inGap = not ClientState.playing() -- joining mid-boss skips the intro
	-- In the Gap the intro plays on this frame's render (stepRival), once ClientState's clock has
	-- taken the boss track: the panel shows from the section flush, which runs before onRender's
	-- applyTrack, so a cue here would time the clip on the old track's tempo. While Showtime runs,
	-- its entrance cues the intro instead.
	local introOk = true
	if inGap and binding and intro then
		introOk = AnimSync.available(intro) or AnimSync.available(RIVAL_INTRO_FALLBACK)
		_rival.introPending = not story and not ClientState.showtimeReady()
	elseif inGap then
		introOk = false
	end
	showVolt(hasRig and binding ~= nil and introOk and loop ~= nil and AnimSync.available(loop))
	panel.Visible = true
	_rival.introAt = if inGap or story then os.clock() else -math.huge
	table.clear(_rival.toms)
	if not inGap or story then
		return
	end
	Sfx.play(SFX.BossRewind)
	-- The toms land on the boss track's last count-in beats, timed from its own attributes (the
	-- shared clock may not have switched to the boss track yet).
	local start = ClientState.snum(Attr.TrackStartTime)
	local bpm = ClientState.snum(Attr.TrackBpm)
	if bpm > 0 then
		local offset = ClientState.audioOffsetSeconds()
		for _, beat in TOM_BEATS do
			local at = RhythmMath.beatTime(start, bpm, beat) + offset
			if at > ClientState.serverNow() then
				table.insert(_rival.toms, at)
			end
		end
	end
end

local function hideRival()
	_rival.shown = false
	_rival.looping = false
	_rival.introPending = false
	_rival.holdPending = false
	_rival.holdUntil = HOLD_NONE
	_rival.bowPending = false
	resetTurn()
	local binding = _rival.binding
	if binding then
		AnimSync.stopAll(binding)
	end
	local panel = _rival.panel
	if panel then
		panel.Visible = false
		panel.Position = _rival.rest
	end
	table.clear(_rival.toms)
end

-- The panel stays up after its boss row: a result under Showtime holds it (until the next track's
-- count-in, or rivalHold's time).
local function rivalHeld(): boolean
	return _rival.holdPending or ClientState.serverNow() < _rival.holdUntil
end

local function bossRowShowing(): boolean
	return ClientState.sbool(Attr.BossActive) and ClientState.trackRival() > 0
end

-- The panel follows the boss row, else the story's wall face (a boss row always wins it).
local function refreshBoss()
	local boss = bossRowShowing()
	local index = if boss then ClientState.trackRival() else _storyRival
	local shown = boss or _storyRival > 0
	if shown and (not _rival.shown or _rival.index ~= index) then
		showRival(index, not boss)
	elseif not shown and _rival.shown and not rivalHeld() then
		hideRival()
	end
	if boss and _rival.shown and ClientState.playing() and not _rival.looping then
		_rival.looping = true
		local binding = _rival.binding
		local loop = rivalClip(RIVAL_LOOP)
		local playing = binding ~= nil
			and loop ~= nil
			and _rival.rig ~= nil
			and AnimSync.playLoop(binding, loop, 0) ~= nil
		showVolt(playing)
	end
end

-- Your boss result. While Showtime runs, its Boss Victory or Loss plays VOLT's reaction
-- (rivalPlay) and the panel is held for it; without it, his win or lose clip plays now as before.
local function onBossResult(won: boolean)
	if not _rival.shown then
		return
	end
	if ClientState.showtimeReady() then
		_rival.holdPending = true
		return
	end
	playRival(if won then RIVAL_WIN else RIVAL_LOSE, nil)
end

-- Showtime: VOLT plays a Content.RivalClips slot ("intro", "loop", "win", "lose" or "bow") with its
-- hit on heard beat `beat` (or at once). "intro" falls back to Rival_Wave; "win" (Rival_Spin) turns
-- him one full turn in RivalView with a dizzy wobble (none under Reduced Motion) and bows when the
-- clip ends. False when the panel is not up or the rig cannot play it (the pixel grid stands in).
function StageFx.rivalPlay(which: string, beat: number?): boolean
	return playRival(which, beat)
end

-- Showtime: VOLT's slide-in (or Reduced Motion fade-in) finishes now (FD3.2: before the reveal).
function StageFx.rivalSettle()
	_rival.introAt = -math.huge
end

-- Showtime: the panel stays up after the boss row until server time untilTime (FD3.3: until the
-- count-in; a time already past lets it go now). It never brings back a panel already hidden.
function StageFx.rivalHold(untilTime: number)
	_rival.holdPending = false
	_rival.holdUntil = untilTime
end

-- VOLT's panel is up on the wall now (a boss row, held after it, or a story face).
function StageFx.rivalShown(): boolean
	return _rival.shown
end

-- Showtime (the story's wall steps): a Content.Rivals face on the wall outside boss rows until
-- storyRival(nil); a boss row wins the panel while it plays. rivalPlay cues its clips.
function StageFx.storyRival(index: number?)
	local wanted = if index ~= nil and Content.Rivals[index] ~= nil then index else 0
	if wanted == _storyRival then
		return
	end
	_storyRival = wanted
	refreshBoss()
end

-- Showtime (the story's deckGlow): the booth's DeckLights turn PerfectGold for DECK_GLOW_BEATS beats
-- (VOLT's tempo, Story.LoopBpm, with no song clock); the change and its return are governed.
function StageFx.deckGlow(boothIndex: number)
	local booth = _booths[boothIndex]
	local glow = if booth then booth.deckLights else nil
	if glow == nil then
		return
	end
	local deckLights = glow :: Glow
	local key = boothKey(boothIndex)
	local gold = ClientState.color(DECK_GLOW_COLOUR)
	flashSoon(key, function()
		deckLights.override = gold
		touch(deckLights)
	end)
	local period = ClientState.period()
	local beat = if period > 0 then period else SECONDS_PER_MINUTE / Balance.Story.LoopBpm
	task.delay(DECK_GLOW_BEATS * beat, function()
		flashSoon(key, function()
			if deckLights.override == gold then
				deckLights.override = nil
				touch(deckLights)
			end
		end)
	end)
end

-- Booths ---------------------------------------------------------------------------------------------

local function setOwner(booth: BoothFx)
	local ownerId = ClientState.boothOwner(booth.index)
	local owner = if ownerId > 0 then Players:GetPlayerByUserId(ownerId) else nil
	if booth.ownerId == ownerId and booth.owner == owner then
		return
	end
	for _, connection in booth.ownerConnections do
		connection:Disconnect()
	end
	table.clear(booth.ownerConnections)
	destroyAura(booth)
	booth.ownerId = ownerId
	booth.owner = owner
	if owner then
		table.insert(
			booth.ownerConnections,
			owner.CharacterAdded:Connect(function()
				buildAura(booth)
			end)
		)
		table.insert(
			booth.ownerConnections,
			owner.CharacterRemoving:Connect(function()
				destroyAura(booth)
			end)
		)
		buildAura(booth)
		requestThumb(ownerId)
	end
	for _, gear in booth.gear do
		writeJumbos(booth, gear)
	end
end

local function onGlowChanged(booth: BoothFx)
	local colour = glowColour(booth)
	for _, glow in booth.deckGlows do
		glow.base = colour
		touch(glow)
	end
	for _, gear in booth.gear do
		for _, glow in gear.bars do
			glow.override = colour
			touch(glow)
		end
		writeJumbos(booth, gear)
	end
	updateAura(booth)
end

local function bindBooth(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	local index = ClientState.whole(instance:GetAttribute(Attr.BoothIndex), 1, Stage.BoothCount)
	if index == nil or _booths[index] ~= nil then
		return
	end
	local anchorRoot = ClientState.find(instance, NAME.AnchorRoot, "BasePart")
	local deck = instance:FindFirstChild(NAME.DJDeck)
	local booth: BoothFx = {
		index = index,
		model = instance,
		full = fullBooth(index),
		anchorRoot = anchorRoot,
		deckSpot = ClientState.find(instance, NAME.DeckSpot, "BasePart"),
		jogs = {},
		jogRest = {},
		jogAngle = 0,
		ballAngle = 0,
		hushSpot = nil,
		laserTargets = {},
		laserRest = {},
		laserMode = LASER_IDLE,
		fanUntil = -math.huge,
		popper = nil,
		gear = {},
		deckGlows = {},
		deckLights = nil,
		venueGlows = {},
		venueEmitters = {},
		venueId = "",
		inDrop = false,
		cycle = 0,
		eqBurstAt = nil,
		eqBurstColour = false,
		eqFadeAt = nil,
		eqFadeFrom = Color3.new(),
		eqFadeTo = Color3.new(),
		rollCall = nil,
		hushUntil = nil,
		ownerId = 0,
		owner = nil,
		aura = nil,
		auraWaitFor = nil,
		ownerConnections = {},
		connections = {},
		hushAtt = nil,
		hushRest = CFrame.identity,
		sweep = nil,
		lightHold = false,
		snapped = {},
		snaps = 0,
	}
	_booths[index] = booth
	for _, name in { NAME.JogL, NAME.JogR } do
		local jog = ClientState.find(deck, name, "BasePart")
		if jog then
			table.insert(booth.jogs, jog)
			table.insert(booth.jogRest, jog.CFrame)
		end
	end
	local deckLights = ClientState.find(deck, NAME.DeckLights, "BasePart")
	if deckLights then
		local glow = addGlow(deckLights, KIND_PART, index, false)
		glow.base = glowColour(booth)
		booth.deckLights = glow
		table.insert(booth.deckGlows, glow)
	end
	local strip = ClientState.find(instance, NAME.GlowStrip, "BasePart")
	if strip then
		local glow = addGlow(strip, KIND_PART, index, false)
		glow.base = glowColour(booth)
		table.insert(booth.deckGlows, glow)
	end
	if anchorRoot then
		local fillAtt = anchorRoot:FindFirstChild(NAME.FillAtt)
		local fill = if fillAtt then fillAtt:FindFirstChildWhichIsA("Light") else nil
		if fill then
			addGlow(fill, KIND_LIGHT, index, false)
		end
		local hushAtt = anchorRoot:FindFirstChild(NAME.HushAtt)
		local hush = if hushAtt then hushAtt:FindFirstChildWhichIsA("Light") else nil
		booth.hushSpot = hush
		if hushAtt and hushAtt:IsA("Attachment") then
			booth.hushAtt = hushAtt
			booth.hushRest = hushAtt.CFrame
		end
		for _, target in numbered(anchorRoot, "^" .. NAME.LaserTarget .. "(%d+)$", "Attachment") do
			local attachment = target :: Attachment
			table.insert(booth.laserTargets, attachment)
			table.insert(booth.laserRest, attachment.Position)
		end
	end
	local gearFolder = instance:FindFirstChild(NAME.Gear)
	if gearFolder then
		for _, child in gearFolder:GetChildren() do
			addGear(booth, child)
		end
		table.insert(
			booth.connections,
			gearFolder.ChildAdded:Connect(function(child: Instance)
				addGear(booth, child)
			end)
		)
		table.insert(
			booth.connections,
			gearFolder.ChildRemoved:Connect(function(child: Instance)
				removeGear(booth, child)
			end)
		)
	end
	local backdrop = instance:FindFirstChild(NAME.Backdrop)
	if backdrop then
		bindVenue(booth, backdrop)
	end
	table.insert(
		booth.connections,
		instance.ChildAdded:Connect(function(child: Instance)
			if child.Name == NAME.Backdrop then
				bindVenue(booth, child)
			end
		end)
	)
	setOwner(booth)
end

-- The quality radius ---------------------------------------------------------------------------------

local function restBooth(booth: BoothFx)
	for index, jog in booth.jogs do
		jog.CFrame = booth.jogRest[index]
	end
	for index, target in booth.laserTargets do
		target.Position = booth.laserRest[index]
	end
	for _, gear in booth.gear do
		local ball = gear.ball
		if ball and gear.landing == nil then
			ball.CFrame = gear.anchor * gear.ballOffset
		end
		idlePanels(gear)
	end
end

local function refreshRadius()
	for _, booth in _booths do
		local full = fullBooth(booth.index)
		if booth.full ~= full then
			booth.full = full
			if not full then
				restBooth(booth)
			end
			touchBooth(booth.index)
		end
		for _, gear in booth.gear do
			applyTier(gear)
		end
		applyVenueEmitters(booth)
		updateAura(booth)
	end
	local bloom = Lighting:FindFirstChild(NAME.StageBloom)
	if bloom and bloom:IsA("BloomEffect") then
		local intensity = if ClientState.quality() == Qualities.Low
			then Fx.BloomIntensityLow
			else Fx.BloomIntensity
		if bloom.Intensity ~= intensity then
			bloom.Intensity = intensity
		end
	end
	_gateDirty = true
end

-- Drops ------------------------------------------------------------------------------------------------

-- The unbox spot sweep (FD3.4) ------------------------------------------------------------------

-- HushSpot's attachment turned to look at target (its SpotLight shines along the LookVector).
local function aimSpot(booth: BoothFx, target: Vector3)
	local attachment = booth.hushAtt
	if attachment == nil then
		return
	end
	local origin = attachment.WorldPosition
	if (target - origin).Magnitude > 0 then
		attachment.WorldCFrame = CFrame.lookAt(origin, target)
	end
end

-- The sweep ends: the spot goes off (governed) and turns home. forHush: a hush takes the spot over
-- now, so it turns home at once and stays on for it.
local function endSweep(booth: BoothFx, forHush: boolean)
	if booth.sweep == nil then
		return
	end
	booth.sweep = nil
	local attachment = booth.hushAtt
	if forHush then
		if attachment then
			attachment.CFrame = booth.hushRest
		end
		return
	end
	local spot = booth.hushSpot
	flashSoon(boothKey(booth.index), function()
		if booth.sweep ~= nil or booth.hushUntil ~= nil then
			return -- a new sweep or a hush owns the spot now
		end
		setWant(spot, false)
		if attachment then
			attachment.CFrame = booth.hushRest
		end
	end)
end

-- Showtime (Gear Unboxing, FD3.4): the booth's HushSpot, re-aimed client-locally, sweeps from
-- `from` to `to` (a piece's two edges) over seconds at Showtime.UnboxSpotBrightness: one governed
-- on, one governed off. Under Reduced Motion it stays on the piece's centre and only fades on and
-- off. Refused (false) during a hush; a hush starting cancels it (the hush wins).
function StageFx.sweepSpot(boothIndex: number, from: Vector3, to: Vector3, seconds: number): boolean
	local booth = _booths[boothIndex]
	local spot = if booth then booth.hushSpot else nil
	if booth == nil or spot == nil or booth.hushAtt == nil or booth.hushUntil ~= nil then
		return false
	end
	if not (seconds > 0) then
		return false
	end
	local light: Light = spot
	local rm = ClientState.reducedMotion()
	local sweep: Sweep = { from = from, to = to, at = os.clock(), seconds = seconds, rm = rm }
	booth.sweep = sweep
	aimSpot(booth, if rm then (from + to) / 2 else from)
	flashSoon(boothKey(boothIndex), function()
		if booth.sweep == sweep then
			-- The sweep runs from the frame its light may come on: a governor wait never starts the
			-- Reduced Motion fade part-way up, or the sweep part-way across the piece.
			sweep.at = os.clock()
			light.Brightness = if rm then 0 else Showtime.UnboxSpotBrightness
			setWant(light, true)
		end
	end)
	return true
end

-- Showtime: the booth's sweep stops now (the spot off, governed, and home).
function StageFx.cancelSweep(boothIndex: number)
	local booth = _booths[boothIndex]
	if booth then
		endSweep(booth, false)
	end
end

local function stepSweep(booth: BoothFx, now: number)
	local sweep = booth.sweep
	if sweep == nil then
		return
	end
	local u = (now - sweep.at) / sweep.seconds
	if u >= 1 then
		endSweep(booth, false)
		return
	end
	if sweep.rm then
		local spot = booth.hushSpot
		if spot then
			spot.Brightness = Showtime.UnboxSpotBrightness * math.sin(math.pi * u)
		end
	else
		aimSpot(booth, sweep.from:Lerp(sweep.to, ClientState.ease(Motion.EaseCam, u)))
	end
end

-- Showtime (Boss Victory, FD3.3): every owned piece's test effect at once at factor (one governed
-- flash for the booth, every burst capped at Fx.MaxBurstParticles, the LED burst and the laser fan),
-- without the GearTest sounds. Full-fx booths only.
function StageFx.fireAll(boothIndex: number, factor: number)
	local booth = _booths[boothIndex]
	if booth == nil or not booth.full then
		return
	end
	for _, row in Content.Gear do
		local gear = booth.gear[row.id]
		if gear then
			testGear(booth, gear, factor, true)
		end
	end
end

local function startHush(booth: BoothFx)
	local key = boothKey(booth.index)
	endSweep(booth, true) -- the hush wins over a sweep
	booth.hushUntil = os.clock() + Hush.Seconds + Hush.DimSeconds + ClientState.period()
	flashSoon(key, function()
		setDim(booth.index, Hush.LightFraction, Hush.DimSeconds)
		local spot = booth.hushSpot
		if spot then
			spot.Brightness = Hush.SpotBrightness
			setWant(spot, true)
		end
	end)
end

local function endHush(booth: BoothFx)
	if booth.hushUntil == nil then
		return
	end
	booth.hushUntil = nil
	flashSoon(boothKey(booth.index), function()
		setDim(booth.index, 1, 0)
		setWant(booth.hushSpot, false)
	end)
end

local function popper(booth: BoothFx, factor: number)
	local spot = booth.deckSpot
	if spot == nil then
		return
	end
	local attachment = booth.popper
	if attachment == nil then
		attachment = fxAt("Confetti", spot, spot.Position + Vector3.new(0, spot.Size.Y / 2, 0))
		booth.popper = attachment
	end
	if attachment then
		local count = scaled(Fx.PopperBurst, factor)
		for _, child in attachment:GetChildren() do
			if child:IsA("ParticleEmitter") and count > 0 then
				child:Emit(count)
			end
		end
	end
end

local function dropFx(booth: BoothFx, late: boolean)
	booth.inDrop = true
	booth.cycle = 0
	booth.laserMode = LASER_FAN
	if late then
		return
	end
	local rm = ClientState.reducedMotion()
	local factor = if rm then Fx.RmBurstFactor else 1
	popper(booth, factor)
	if not booth.full then
		return
	end
	local now = os.clock()
	for _, gear in booth.gear do
		if gear.landing == nil then
			emitBursts(gear, factor)
			if rm and #gear.sparks > 0 then
				setPyroGlow(gear, true)
			end
			if not rm then
				gear.coneAt = now
				gear.figureAt = now
			end
			if #gear.panels > 0 then
				flashSoon(boothKey(booth.index), function()
					if rm then
						startEqColourFade(booth, true)
					else
						booth.eqBurstAt = now
						setPanelColour(gear, ClientState.color(Fx.EqBurstColor))
					end
					booth.eqBurstColour = true
				end)
			end
		end
	end
	local aura = booth.aura
	if aura and StageFx.flashAllowed(boothKey(booth.index)) then -- the flare is an extreme (E7)
		local wisps = aura.wisps
		if wisps and not rm and wisps.Enabled then
			wisps:Emit(scaled(Fx.AuraFlareBurst, ClientState.qualityScale()))
		end
		local glow = aura.glow
		if glow then
			glow.flareAt = now
			touch(glow)
		end
	end
	for _, glow in booth.deckGlows do
		glow.pulses = true
	end
	for _, gear in booth.gear do
		for _, glow in gear.heads do
			glow.pulses = true
		end
	end
	touchBooth(booth.index)
end

local function endDrop(booth: BoothFx)
	if ClientState.inDrop(booth.index) or ClientState.inDrop(HEADLINE) then
		return -- the booth's own drop and the headline can overlap: the one still running keeps it
	end
	booth.inDrop = false
	booth.laserMode = LASER_IDLE
	endHush(booth)
	for _, glow in booth.deckGlows do
		glow.pulses = false
		glow.override = nil
	end
	for _, gear in booth.gear do
		for _, glow in gear.heads do
			glow.pulses = false
		end
		if #gear.pyroGlows > 0 then
			setPyroGlow(gear, false)
		end
	end
	touchBooth(booth.index)
end

local function boothsFor(event: DropEvent): { BoothFx }
	local list: { BoothFx } = {}
	if event.headline then
		for _, booth in _booths do
			if booth.ownerId > 0 then
				table.insert(list, booth)
			end
		end
	else
		local booth = _booths[event.boothIndex]
		if booth then
			table.insert(list, booth)
		end
	end
	return list
end

local function onDrop(event: DropEvent)
	local booths = boothsFor(event)
	local own = ClientState.boothIndex()
	local lead = if event.headline then Balance.Headline.CountdownBeats else Meter.RiserBeats
	if event.phase == Phases.Armed then
		if not ClientState.reducedMotion() then
			for _, booth in booths do
				booth.laserMode = LASER_CONVERGE
			end
		end
		if event.own then
			djCue(CLIP.Point, event.startBeat - lead)
		end
	elseif event.phase == Phases.Hush then
		for _, booth in booths do
			if booth.full and (event.headline or booth.index == own) then
				startHush(booth)
			end
		end
		if event.own then
			djCue(CLIP.Hush, nil)
		end
	elseif event.phase == Phases.Start then
		for _, booth in booths do
			endHush(booth)
			dropFx(booth, event.late)
		end
		if event.headline and not event.late then
			setSky(true)
			setGold(true)
			if StageFx.flashAllowed(boothKey(ARENA)) then
				_headline.burstAt = os.clock()
				_headline.burstRm = ClientState.reducedMotion()
			end
			local ownFx = _booths[own]
			local rig = _cameraRig
			if ownFx and rig and ClientState.gearLevel(PYRO_GEAR) >= 1 and ownFx.full then
				rig.shake()
			end
		end
		if event.own and _dj.binding then
			AnimSync.stopShot(_dj.binding :: Binding, CLIP.Hush)
			if not event.late and not djCue(CLIP.ArmsUp, event.startBeat) then
				djCheer()
			end
		end
	elseif event.phase == Phases.End then
		for _, booth in booths do
			endDrop(booth)
		end
		if event.headline then
			setSky(false)
			setGold(false)
		end
		if event.own then
			djCue(CLIP.Point, event.endBeat)
		end
	end
end

-- Beats --------------------------------------------------------------------------------------------------

local function stepRollCall(booth: BoothFx, k: number)
	local call = booth.rollCall
	if call == nil or k < call.nextBeat then
		return
	end
	local id = call.queue[call.index]
	local gear = if id then booth.gear[id] else nil
	if gear then
		testGear(booth, gear, call.factor)
	end
	call.index += 1
	call.nextBeat += call.step
	if call.index > #call.queue then
		booth.rollCall = nil
	end
end

local function onBeat(k: number)
	local now = os.clock()
	local pulseBeat = ClientState.pulseBeat(k)
	local rm = ClientState.reducedMotion()
	local eqBeat = pulseBeat and (not rm or k % 2 == 0)
	local playing = ClientState.playing()
	local wallCount = #_headline.bars
	for _, booth in _booths do
		stepRollCall(booth, k)
		if booth.full then
			local key = boothKey(booth.index)
			if booth.eqBurstColour then
				booth.eqBurstColour = false
				flashSoon(key, function()
					for _, gear in booth.gear do
						if rm then
							startEqColourFade(booth, false)
						else
							setPanelColour(gear, ClientState.color(Fx.EqColor))
						end
					end
				end)
			end
			if pulseBeat and pulseAllowed(key) then
				for _, glow in booth.venueGlows do
					if glow.pulses then
						pulse(glow, now)
					end
				end
				for _, gear in booth.gear do
					if gear.landing == nil then
						local bars = gear.bars
						if #bars > 0 then
							pulse(bars[(k % #bars) + 1], now)
						end
						if booth.inDrop then
							for _, glow in gear.heads do
								pulse(glow, now)
							end
						end
						local figureGlow = gear.figureGlow
						if figureGlow then
							figureGlow.pulses = rm
							if rm then
								pulse(figureGlow, now)
							end
						end
					end
				end
				if booth.inDrop then
					for _, glow in booth.deckGlows do
						pulse(glow, now)
					end
					local deckLights = booth.deckLights
					-- the colour step is an extreme, so it is recorded (a pulse is not)
					if deckLights and #Fx.DeckCycle > 0 and StageFx.flashAllowed(key) then
						booth.cycle = booth.cycle % #Fx.DeckCycle + 1
						deckLights.override = ClientState.color(Fx.DeckCycle[booth.cycle])
					end
				end
			end
			for _, gear in booth.gear do
				if gear.landing == nil then
					if pulseBeat and not rm then
						gear.coneAt = now
						gear.figureAt = now
					end
					if #gear.panels > 0 and booth.eqBurstAt == nil then
						if eqBeat and playing then
							local floor = if booth.inDrop then Fx.EqDropMinHeight else 0
							setPanelHeights(
								gear,
								drawsFor(k, math.max(wallCount, #gear.panels[1].bars)),
								floor
							)
						elseif not playing then
							idlePanels(gear)
						end
					end
				end
			end
		end
	end
	if pulseBeat and pulseAllowed(boothKey(ARENA)) then
		for _, glow in _wingGlows do
			pulse(glow, now)
		end
	end
	if eqBeat and playing and wallCount > 0 then
		local draws = drawsFor(k, wallCount)
		local floor = if ClientState.inDrop(HEADLINE) then Fx.EqDropMinHeight else 0
		for index, bar in _headline.bars do
			local size =
				UDim2.new(bar.Size.X.Scale, bar.Size.X.Offset, math.max(draws[index], floor), 0)
			if bar.Size ~= size then
				bar.Size = size
			end
		end
	end
	writeSongBar(k)
	if pulseBeat and not _dj.grooving and _dj.neck ~= nil then
		_dj.nodAt = now
	end
end

-- Moving Day: the roll call, one piece per beat. A swap lands at its track's end (run S2), so a roll
-- call cued on the old track's closing beats starts on beat 0 of the next one ("your rig powers up
-- in the new room", FD3.1). VenueDoors and CrowdChant play only while Showtime is not running.
local function onSwap(boothIndex: number)
	local booth = _booths[boothIndex]
	if booth == nil then
		return
	end
	if ownBooth(booth) and not ClientState.showtimeReady() then
		Sfx.play(SFX.VenueDoors)
		Sfx.play(SFX.CrowdChant) -- A:1174: Moving Day plays VenueDoors and CrowdChant
	end
	if not booth.full then
		return
	end
	local queue: { string } = {}
	for _, row in Content.Gear do
		if booth.gear[row.id] then
			table.insert(queue, row.id)
		end
	end
	if #queue == 0 then
		return
	end
	local rm = ClientState.reducedMotion()
	local beat = ClientState.beatNow()
	-- Past the old track's end (its closing beats, or the coming track's Gap when the clock moved
	-- before the swap beat was heard) the roll call starts on beat 0 of the coming track.
	local afterEnd = beat < 0 or beat >= ClientState.lengthBeats()
	booth.rollCall = {
		queue = queue,
		index = 1,
		nextBeat = if afterEnd then 0 else math.floor(beat) + 1,
		step = if rm then Fx.RmRollCallBeats else 1,
		factor = if rm then Fx.RmBurstFactor else 1,
	}
end

local function onTrack()
	setSky(false)
	setGold(false)
	for _, booth in _booths do
		if booth.inDrop then
			endDrop(booth)
		end
		booth.eqBurstAt = nil
	end
	writeTrackLabel()
end

local function onSetState()
	if ClientState.playing() then
		for _, booth in _booths do
			releaseHold(booth) -- a Venue Unlock light hold never outlives its Gap
		end
	end
	if not ClientState.playing() then
		for _, booth in _booths do
			for _, gear in booth.gear do
				idlePanels(gear)
			end
		end
		idleWall()
	end
	refreshBoss()
end

-- Frames ---------------------------------------------------------------------------------------------

-- Per-frame spins, sweeps, scale pulses, landings and fades, written in one BulkMoveTo.
local function stepBooth(booth: BoothFx, now: number, dt: number, serverNow: number)
	for _, gear in booth.gear do
		if gear.landing then
			stepLanding(booth, gear, serverNow)
		end
	end
	if not booth.full then
		return
	end
	local rm = ClientState.reducedMotion()
	local spinFactor = (if booth.inDrop then Fx.DropSpinFactor else 1)
		* (if rm then Fx.RmSpinFactor else 1)
	if booth.ownerId > 0 then
		booth.jogAngle = (booth.jogAngle + FULL_TURN * Fx.JogRps * spinFactor * dt) % FULL_TURN
		for index, jog in booth.jogs do
			table.insert(_moveParts, jog)
			table.insert(_moveCFrames, booth.jogRest[index] * CFrame.Angles(0, booth.jogAngle, 0))
		end
	end
	booth.ballAngle = (booth.ballAngle + FULL_TURN * Fx.MirrorBallRps * spinFactor * dt) % FULL_TURN
	local bps = ClientState.bpm() / 60
	local period = ClientState.period()
	for _, gear in booth.gear do
		if gear.landing == nil then
			local ball = gear.ball
			if ball then
				table.insert(_moveParts, ball)
				table.insert(
					_moveCFrames,
					gear.anchor * CFrame.Angles(0, booth.ballAngle, 0) * gear.ballOffset
				)
			end
			local coneSince = now - gear.coneAt
			local coneEnvelope = if coneSince >= 0 and coneSince < Motion.Beat.seconds
				then 1 - ClientState.ease(Motion.Beat, coneSince / Motion.Beat.seconds)
				else 0
			for _, cone in gear.cones do
				local size = cone.base * (1 + Motion.BeatScaleMax * coneEnvelope)
				if cone.part.Size ~= size then
					cone.part.Size = size
				end
			end
			local figure = gear.figure
			if figure then
				local since = now - gear.figureAt
				local envelope = if since >= 0 and since < Motion.Beat.seconds
					then 1 - ClientState.ease(Motion.Beat, since / Motion.Beat.seconds)
					else 0
				local scale = 1 + Motion.BeatScaleMax * envelope
				local size = gear.figureBase * scale
				if figure.Size ~= size then
					figure.Size = size
					local offset = gear.figureOffset
					local centreY = gear.figureBottom + gear.figureBase.Y * scale / 2
					local placed = CFrame.new(offset.X, centreY, offset.Z) * offset.Rotation
					table.insert(_moveParts, figure)
					table.insert(_moveCFrames, gear.anchor * placed)
				end
			end
			if #gear.laserBeams > 0 and #booth.laserTargets > 0 and bps > 0 then
				local count = #booth.laserTargets
				local fan = booth.laserMode == LASER_FAN or now < booth.fanUntil
				local hz = math.min(
					Fx.MaxSweepHz / SWEEPS_PER_CYCLE,
					if fan then bps / 2 else bps / (2 * Meter.BarBeats)
				)
				local blend = 1 - math.exp(-dt / Motion.Settle.seconds)
				for index, target in booth.laserTargets do
					local rest = booth.laserRest[index]
					local goal = rest
					if booth.laserMode == LASER_CONVERGE and not rm then
						local centre = (booth.laserRest[1] + booth.laserRest[count]) / 2
						goal = Vector3.new(centre.X, rest.Y, rest.Z)
					elseif not rm then
						local phase = (index - 1) / count
						goal = rest
							+ Vector3.new(
								Fx.LaserSweepStuds * math.sin(FULL_TURN * (hz * now + phase)),
								0,
								0
							)
					end
					local position = if booth.laserMode == LASER_CONVERGE
						then target.Position:Lerp(goal, blend)
						else goal
					if target.Position ~= position then
						target.Position = position
					end
				end
			end
		end
	end
	local burstAt = booth.eqBurstAt
	if burstAt and period > 0 then
		local total = Fx.EqBurstBeats * period
		local elapsed = now - burstAt
		for _, gear in booth.gear do
			for _, panel in gear.panels do
				-- Centre-out in pair steps: 06/07, 05/08 ... 01/12 for twelve bars (RB10).
				local count = #panel.bars
				local pairCount = math.ceil(count / 2)
				local step = math.clamp(math.floor(elapsed / total * pairCount) + 1, 0, pairCount)
				for pair = 1, step do
					burstBar(panel.bars[pairCount - pair + 1])
					burstBar(panel.bars[count - pairCount + pair])
				end
			end
		end
		if elapsed >= total then
			booth.eqBurstAt = nil
		end
	end
	local fadeAt = booth.eqFadeAt
	if fadeAt then
		local u = (now - fadeAt) / Motion.Settle.seconds
		local colour = booth.eqFadeFrom:Lerp(booth.eqFadeTo, ClientState.ease(Motion.Settle, u))
		for _, gear in booth.gear do
			setPanelColour(gear, colour)
		end
		if u >= 1 then
			booth.eqFadeAt = nil
		end
	end
end

local function stepSky(now: number)
	if not _skyOn or #_sky == 0 then
		return
	end
	local tilt = math.rad(Fx.SkyHeadTiltDegrees)
	local rm = ClientState.reducedMotion()
	local bps = ClientState.bpm() / 60
	local hz = math.min(Fx.MaxSweepHz / SWEEPS_PER_CYCLE, bps / Meter.BarBeats)
	for _, head in _sky do
		local angle = if rm
			then tilt * head.spread
			else tilt * math.sin(FULL_TURN * hz * now + head.spread * math.pi / 2)
		local turn = CFrame.Angles(0, angle, 0)
		table.insert(_moveParts, head.head)
		table.insert(_moveCFrames, head.rest * turn)
		local target = head.target
		if target then
			local pivot = head.rest.Position
			target.WorldPosition = pivot + turn:VectorToWorldSpace(head.targetRest - pivot)
		end
	end
end

local function stepHeadlineBurst(now: number)
	local at = _headline.burstAt
	local layer = _headline.burst
	local stroke = _headline.burstStroke
	if at == nil or layer == nil or stroke == nil then
		return
	end
	local period = ClientState.period()
	local rm = _headline.burstRm
	local duration = if rm
		then 2 * Motion.Settle.seconds
		else Fx.EqBurstBeats * math.max(period, Motion.Beat.seconds)
	local u = (now - at) / duration
	if u >= 1 then
		_headline.burstAt = nil
		layer.Size = _headline.burstSize
		stroke.Transparency = 1
		return
	end
	if rm then
		stroke.Transparency = 1 - math.sin(math.pi * u)
	else
		local grow = 1 + (Fx.HeadlineBurstGrow - 1) * ClientState.ease(Motion.Settle, u)
		local start = _headline.burstSize
		layer.Size = UDim2.fromScale(start.X.Scale * grow, start.Y.Scale * grow)
		stroke.Transparency = ClientState.ease(Motion.Leave, u)
	end
end

-- VOLT's dizzy spin (rivalPlay "win"; Balance.Showtime.VoltTurn* and VoltWobble*): one full turn
-- about his vertical axis, then a fading roll about his feet. Reduced Motion ends it at once.
local function stepTurn(now: number)
	local rig = _rival.rig
	if rig == nil or _rival.turnAt == -math.huge then
		return
	end
	if ClientState.reducedMotion() then
		resetTurn()
		return
	end
	local t = now - _rival.turnAt
	local turnEnd = Showtime.VoltTurnDelaySeconds + Showtime.VoltTurnSeconds
	if t >= turnEnd + Showtime.VoltWobbleSeconds then
		resetTurn()
		return
	end
	local yaw = 0
	if t > Showtime.VoltTurnDelaySeconds and Showtime.VoltTurnSeconds > 0 then
		local u = math.min(1, (t - Showtime.VoltTurnDelaySeconds) / Showtime.VoltTurnSeconds)
		yaw = FULL_TURN * ClientState.ease(Motion.EaseCam, u)
	end
	local roll = 0
	if t > turnEnd and Showtime.VoltWobbleSeconds > 0 then
		local w = t - turnEnd
		roll = math.rad(Showtime.VoltWobbleDegrees)
			* math.sin(FULL_TURN * Showtime.VoltWobbleHz * w)
			* (1 - w / Showtime.VoltWobbleSeconds)
	end
	local centre, feet = _rival.rigCentre, _rival.rigFeet
	local spin = CFrame.new(centre) * CFrame.Angles(0, yaw, 0) * CFrame.new(-centre)
	local rock = CFrame.new(feet) * CFrame.Angles(0, 0, roll) * CFrame.new(-feet)
	rig:PivotTo(rock * spin * _rival.rigRest)
end

-- The win clip: the turn starts when it plays, and clips.bow follows when it ends (Rival_Spin ends
-- with his arms out). A clip that never started bows once its start is overdue.
local function stepBow(now: number)
	if not _rival.bowPending then
		return
	end
	local binding = _rival.binding
	local playing = false
	if binding then
		local _, track = AnimSync.shot(binding, _rival.winKey)
		playing = track ~= nil
	end
	if playing then
		if not _rival.winSeen then
			_rival.winSeen = true
			if not ClientState.reducedMotion() then
				_rival.turnAt = now
			end
		end
		return
	end
	if _rival.winSeen or now >= _rival.winBy then
		_rival.bowPending = false
		playRival(RIVAL_BOW, nil)
	end
end

local function stepRival(now: number)
	local panel = _rival.panel
	if panel == nil or not _rival.shown then
		return
	end
	-- After the boss row: a pending hold takes the coming track's count-in once its Gap began, and
	-- the panel goes when neither its row nor a hold keeps it up.
	if _rival.holdPending and not bossRowShowing() then
		_rival.holdPending = false
		_rival.holdUntil = ClientState.countInStart()
	end
	if not bossRowShowing() and not rivalHeld() and _storyRival == 0 then
		hideRival()
		return
	end
	if not bossRowShowing() and _storyRival > 0 and _rival.index ~= _storyRival then
		refreshBoss() -- the boss row ended: the story's face takes the panel back
	end
	if _rival.introPending then
		_rival.introPending = false -- the clock is the boss track's now (ClientState renders first)
		local binding = _rival.binding
		local intro = rivalClip(RIVAL_INTRO)
		if binding and intro then
			cueIntro(binding, intro, nil)
		end
	end
	stepBow(now)
	stepTurn(now)
	local u = math.clamp((now - _rival.introAt) / Boss.IntroSeconds, 0, 1)
	local eased = ClientState.ease(Motion.Settle, u)
	if ClientState.reducedMotion() then
		if panel.Position ~= _rival.rest then
			panel.Position = _rival.rest
		end
		local hidden = 1 - eased
		local view = _rival.view
		if view and view.ImageTransparency ~= hidden then
			view.ImageTransparency = hidden
		end
		local grid = _rival.grid
		if grid and grid.GroupTransparency ~= hidden then
			grid.GroupTransparency = hidden
		end
	else
		local rest = _rival.rest
		local height = panel.Size.Y.Scale
		local position = UDim2.new(
			rest.X.Scale,
			rest.X.Offset,
			rest.Y.Scale - height * (1 - eased),
			rest.Y.Offset
		)
		if panel.Position ~= position then
			panel.Position = position
		end
		local view = _rival.view
		if view and view.ImageTransparency ~= 0 then
			view.ImageTransparency = 0
		end
		local grid = _rival.grid
		if grid and grid.GroupTransparency ~= 0 then
			grid.GroupTransparency = 0
		end
	end
	local grid = _rival.grid
	if grid and not _rival.voltOk then
		local bow = (now - _rival.bowAt) / (2 * Motion.Settle.seconds)
		local dip = if bow >= 0 and bow < 1 then math.sin(math.pi * bow) else 0
		local rows = #(Content.Rivals[_rival.index] or { pixels = {} }).pixels
		local drop = if rows > 0 then dip / rows else 0
		local position = UDim2.fromScale(_rival.gridRest.X.Scale, _rival.gridRest.Y.Scale + drop)
		if grid.Position ~= position then
			grid.Position = position
		end
	end
	if #_rival.toms > 0 and ClientState.serverNow() >= _rival.toms[1] then
		table.remove(_rival.toms, 1)
		Sfx.play(SFX.BossToms)
	end
end

local function stepNod(now: number)
	local neck = _dj.neck
	if neck == nil or _dj.grooving then
		return
	end
	local half = ClientState.period() / 2
	local u = if half > 0 then (now - _dj.nodAt) / half else 1
	if u >= 0 and u < 1 then
		local factor = if ClientState.reducedMotion() then Motion.RmNodFactor else 1
		local angle = math.rad(Motion.NodDegrees * factor) * math.sin(math.pi * u)
		neck.C0 = _dj.neckC0 * CFrame.Angles(-angle, 0, 0)
		_dj.nodding = true
	elseif _dj.nodding then
		resetNeck()
	end
end

-- Lifecycle ----------------------------------------------------------------------------------------------

-- PlayerGui.HeadlineRival (buglist #29): a client SurfaceGui on the HeadlineScreen with
-- HeadlineGui's face, canvas, light and z order, one ZOffset above it. ViewportFrames draw there.
local function rivalHost(gui: SurfaceGui, screen: BasePart): SurfaceGui?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if playerGui == nil then
		return nil
	end
	local existing = playerGui:FindFirstChild(NAME.HeadlineRival)
	if existing and existing:IsA("SurfaceGui") then
		return existing
	end
	local host = Instance.new("SurfaceGui")
	host.Name = NAME.HeadlineRival
	host.Adornee = screen
	host.Face = gui.Face
	host.SizingMode = gui.SizingMode
	host.PixelsPerStud = gui.PixelsPerStud
	host.CanvasSize = gui.CanvasSize
	host.LightInfluence = gui.LightInfluence
	host.Brightness = gui.Brightness
	host.AlwaysOnTop = gui.AlwaysOnTop
	host.ClipsDescendants = gui.ClipsDescendants
	host.ZIndexBehavior = gui.ZIndexBehavior
	host.ZOffset = gui.ZOffset + 1
	host.ResetOnSpawn = false
	host.Parent = playerGui
	return host
end

local function bindArena()
	local map = workspace:FindFirstChild(NAME.Map)
	local arena = if map then map:FindFirstChild(NAME.Arena) else nil
	local skyRig = if arena then arena:FindFirstChild(NAME.SkyRig) else nil
	local floor = if arena then arena:FindFirstChild(NAME.Floor) else nil
	if skyRig then
		local heads = numbered(skyRig, "^Head(%d+)$", "BasePart")
		for index, instance in heads do
			local head = instance :: BasePart
			local beam = head:FindFirstChild(NAME.SkyBeam .. index)
			local target = if floor then floor:FindFirstChild(NAME.SkyTarget .. index) else nil
			local spread = if #heads > 1 then (index - 1) / (#heads - 1) * 2 - 1 else 0
			table.insert(_sky, {
				head = head,
				rest = head.CFrame,
				beam = if beam and beam:IsA("Beam") then beam else nil,
				target = if target and target:IsA("Attachment") then target else nil,
				targetRest = if target and target:IsA("Attachment")
					then target.WorldPosition
					else Vector3.zero,
				spread = spread,
			})
		end
	end
	local wings = if map then map:FindFirstChild(NAME.Wings) else nil
	if wings then
		for _, descendant in wings:GetDescendants() do
			if descendant.Name == NAME.WingLights and descendant:IsA("BasePart") then
				table.insert(_wingGlows, addGlow(descendant, KIND_PART, ARENA, true))
			elseif descendant:IsA("Light") then
				table.insert(_wingLights, descendant)
				_wingColours[descendant] = descendant.Color
			end
		end
	end
	local screen = ClientState.headlineScreen()
	local gui = if screen then screen:FindFirstChild(NAME.HeadlineGui) else nil
	if gui then
		_headline.crowdLabel = ClientState.find(gui, NAME.CrowdLabel, "TextLabel")
		_headline.crowdFill =
			ClientState.find(gui:FindFirstChild(NAME.CrowdBar), NAME.Fill, "GuiObject")
		_headline.trackLabel = ClientState.find(gui, NAME.TrackLabel, "TextLabel")
		_headline.songFill =
			ClientState.find(gui:FindFirstChild(NAME.SongBar), NAME.Fill, "GuiObject")
		local bars = gui:FindFirstChild(NAME.Visualiser)
		if bars then
			for _, bar in numbered(bars, "^Bar(%d+)$", "GuiObject") do
				local frame = bar :: GuiObject
				table.insert(_headline.bars, frame)
				table.insert(_headline.idle, frame.Size.Y.Scale)
			end
		end
		local burst = ClientState.find(gui, NAME.BurstLayer, "GuiObject")
		_headline.burst = burst
		_headline.burstStroke = if burst then burst:FindFirstChildWhichIsA("UIStroke") else nil
		_headline.burstSize = if burst then burst.Size else UDim2.new()
		local panel = ClientState.find(gui, NAME.RivalPanel, "GuiObject")
		if panel and screen and gui:IsA("SurfaceGui") then
			_headlineGui = gui
			local host = rivalHost(gui, screen)
			if host then
				_rivalHost = host
				panel.Parent = host -- VOLT draws there; under Workspace he never did
				_showLayerPending = true
			end
		end
		_rival.panel = panel
		_rival.view = ClientState.find(panel, NAME.RivalView, "ViewportFrame")
		local view = _rival.view
		if view then -- the D5 lighting, from Balance (the frame ships with the same values)
			local direction = Boss.ViewLightDirection
			view.Ambient = ClientState.color(Boss.ViewAmbient)
			view.LightColor = ClientState.color(Boss.ViewLightColor)
			view.LightDirection = Vector3.new(direction[1], direction[2], direction[3])
		end
		if panel then
			_rival.rest = panel.Position
			panel.Visible = false
		end
	end
end

function StageFx.init(_context: ClientState.Context)
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local fx = if assets then assets:FindFirstChild("Fx") else nil
	if fx then
		for _, name in Assets.Fx do
			local template = fx:FindFirstChild(name)
			if template then
				_fxTemplates[name] = template
			end
		end
	end
	_rigsFolder = if assets then assets:FindFirstChild("Rigs") else nil
	local okRig, rig = pcall(require, script.Parent:FindFirstChild("CameraRig") :: ModuleScript)
	if okRig and type(rig) == "table" and type((rig :: any).shake) == "function" then
		_cameraRig = rig
	end
	bindArena()
	local map = workspace:FindFirstChild(NAME.Map)
	if map then
		for _, descendant in map:GetDescendants() do
			onMapDescendant(descendant)
		end
		map.DescendantAdded:Connect(onMapDescendant)
		map.DescendantRemoving:Connect(function(descendant: Instance)
			if descendant:IsA("Light") and _lights[descendant] ~= nil then
				_lights[descendant] = nil
				_gateDirty = true -- a light gone frees a place under the cap
			end
		end)
	end
	for _, model in CollectionService:GetTagged(Content.Tags.Booth) do
		bindBooth(model)
	end
	CollectionService:GetInstanceAddedSignal(Content.Tags.Booth):Connect(bindBooth)
	Players.PlayerAdded:Connect(function(player: Player)
		for _, booth in _booths do
			if booth.ownerId == player.UserId then
				setOwner(booth)
			end
		end
	end)
	ClientState.BoothAttribute:Connect(function(index: number, name: string)
		local booth = _booths[index]
		if booth == nil then
			return
		end
		if name == Attr.OwnerUserId then
			setOwner(booth)
		elseif name == Attr.Glow then
			onGlowChanged(booth)
		elseif name == Attr.Combo then
			updateAura(booth)
			for _, gear in booth.gear do
				writeJumbos(booth, gear)
			end
			if ownBooth(booth) then
				onOwnCombo(booth)
			end
		end
	end)
	ClientState.Drop:Connect(onDrop)
	ClientState.Beat:Connect(onBeat)
	ClientState.Swap:Connect(onSwap)
	ClientState.Track:Connect(onTrack)
	ClientState.SetState:Connect(onSetState)
	ClientState.Quality:Connect(refreshRadius)
	ClientState.ReducedMotion:Connect(function()
		startGroove()
		refreshRadius()
	end)
	ClientState.OwnBooth:Connect(function()
		refreshRadius()
		applyTint()
		startGroove()
		dockRival()
		_dj.comboTier = nil -- the new booth's combo is the next baseline
	end)
	ClientState.Message:Connect(function(id: string)
		if id == MESSAGE_BOSS_CLEARED then
			onBossResult(true)
		elseif id == MESSAGE_BOSS_LOST then
			onBossResult(false)
		end
	end)
	ClientState.on(Section.Crowd, writeCrowd)
	ClientState.on(Section.Track, function()
		writeTrackLabel()
		refreshBoss()
	end)
	local player = Players.LocalPlayer
	if player.Character then
		bindDj(player.Character)
	end
	player.CharacterAdded:Connect(bindDj)
	player.CharacterRemoving:Connect(function(character: Model)
		if _dj.character == character then
			unbindDj()
		end
	end)
end

function StageFx.start()
	refreshRadius()
	applyTint()
	writeCrowd()
	writeTrackLabel()
	dockRival()
	refreshBoss()
end

function StageFx.onRender(dt: number)
	local now = os.clock()
	local serverNow = ClientState.serverNow()
	if _showLayerPending then
		-- every module has started (ShowFx holds its ShowLayer references): the layer joins the
		-- panel's host above it, as it sat above the panel in HeadlineGui (ZIndex 6 over 3)
		_showLayerPending = false
		local gui, host = _headlineGui, _rivalHost
		local layer = if gui then gui:FindFirstChild(Assets.ShowLayer) else nil
		if host and layer and layer:IsA("GuiObject") then
			layer.Parent = host
		end
	end
	if next(_deferred) ~= nil then
		for key in table.clone(_deferred) do
			if StageFx.flashAllowed(key) then
				flushDeferred(key)
			end
		end
	end
	for _, booth in _booths do
		local hushUntil = booth.hushUntil
		if hushUntil and now > hushUntil then
			endHush(booth) -- a hush whose downbeat never came is restored
		end
		stepSweep(booth, now)
	end
	stepTierRings(now)
	table.clear(_moveParts)
	table.clear(_moveCFrames)
	for _, booth in _booths do
		stepBooth(booth, now, dt, serverNow)
	end
	stepSky(now)
	if #_moveParts > 0 then
		workspace:BulkMoveTo(_moveParts, _moveCFrames, Enum.BulkMoveMode.FireCFrameChanged)
	end
	-- Writing a glow never adds one, so clearing finished entries during the walk is safe.
	for glow in _activeGlows do
		if not writeGlow(glow, now) then
			_activeGlows[glow] = nil
		end
	end
	if _gateDirty then
		refreshGate()
	end
	stepHeadlineBurst(now)
	stepRival(now)
	stepNod(now)
	_frame += 1
end

return StageFx
