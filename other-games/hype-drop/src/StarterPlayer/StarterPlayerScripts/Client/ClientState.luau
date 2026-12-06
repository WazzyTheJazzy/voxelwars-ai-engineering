--!strict
-- ClientState: the client's shared hub (architecture.md revision 2 A:478-482; revision 3 A4, E2 and
-- E6 in reports/06; luau-scripter run 3). Every Client module requires it and it requires none of
-- them. It holds:
-- - the beat clock. beatNow() is the fractional beat the player hears now: the server clock
--   (workspace:GetServerTimeNow) shifted by the audioOffset setting, so the ring closes on the heard
--   beat. rawBeatNow() is the unshifted beat audio is scheduled on. Both keep the last track's clock
--   through a Gap;
-- - the cues on that clock, each fired once: Beat and Bar; Drop (every booth's drop and the shared
--   headline drop, in the phases Armed, Riser, Hush, Start and End; a drop set near a track's end for
--   the next track waits for it); Swap (a booth's Moving Day beat); Track and SetState;
-- - the attribute mirror: typed getters over the player, ReplicatedStorage and booth attributes, and
--   change sections that flush once per frame (on);
-- - quality() and reducedMotion(), the camera mode (CameraRig writes it), the open panel (Panels
--   writes it), the context DropClient hands every module, and the copy, colour, font and motion
--   helpers (a HUD font family that fails to load falls back to Ui.FontFallback);
-- - the goal logic (A:1104-1109: goal(), currentGoal(), GoalChanged; the one source for Hud's
--   GoalChip and HoloShop's hologram), the client copies of the server's rules, so a button offers
--   what the server would accept, and the only senders of Gear_Buy, Venue_Book, Settings_Set,
--   Style_SelectGlow and Boost_Use (BeatInput sends Rhythm_TapBatch);
-- - Showtime's state (reports/c2/roblox-architect-showtime.md FD1 and FD7; run S3): showtimeReady()
--   (the director runs: Notify, CameraRig, StageFx, Hud and CrowdFx hand it their moments),
--   showtime() (the moment playing; its cinematic flag fades the HUD) with ShowtimeChanged, zone()
--   with Zone, the Shout hand-off (Notify's shouts go to Showtime's ticker), and the shared helpers
--   countInStart(), wallDockX(), boothCentreX(), tickerY() and displayBpm(). Showtime is their only
--   writer; with no Showtime module they stay idle and the game plays as before. SetState fires
--   from onRender, after the clock has taken the new track, so a Gap's handlers see its count-in.
-- - The story (reports/c4/roblox-architect-story.md, run S6): the Story section (the StoryService and
--   ModeService attributes, Scene_<id> and Record_<key>), the story rows by id (scenes, cast, marks,
--   chapters, setlists), the Scene signal (SetState "Scene", SceneIndex or SceneSerial changed;
--   fired from onRender after SetState) and SceneRequest (a client-only play: the Cold Open, a Tour
--   Log replay), windowEnd() (when the screen goes back to the taps) and tapDue() (a beat must be
--   tapped now), the chapter rule (chapterOpen, defaultChapter) and the only senders of
--   Mode_Choose, Story_Begin and Story_SceneDone (an ack the cooldown holds back goes on the next
--   allowed frame), plus the pixel-portrait builder Showtime, StoryClient and StoryCast share.
--   The cast's actors (reports/c5/roblox-architect-cast-actors.md): actorClip(castId, stateId) and
--   actorState(stateId) look up Content's ActorClips and ActorStates (built once when Content
--   loads), and buildVisor takes a Cast row's visorDrop, visorWidth and visorFront.
-- It decides nothing: every value comes from a server attribute, every send is an index or an intent
-- the server validates again, and a refused send only means the client knew the answer first.

local CollectionService = game:GetService("CollectionService")
local ContentProvider = game:GetService("ContentProvider")
local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Assets = require(ReplicatedStorage.Shared.Config.Assets)
local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)

type TrackRow = Content.Track
type VenueRow = Content.Venue
type MotionToken = Balance.MotionToken

export type Connection = {
	Connected: boolean,
	Disconnect: (self: Connection) -> (),
}

-- A synchronous signal: a handler that errors is reported once and never stops the others.
export type Signal = {
	Connect: (self: Signal, handler: (...any) -> ()) -> Connection,
	Fire: (self: Signal, ...any) -> (),
}

-- What DropClient hands every module's init (a missing ScreenGui is nil, and that module skips).
export type Context = {
	player: Player,
	playerGui: PlayerGui,
	tapGui: ScreenGui?,
	dropGui: ScreenGui?,
	hud: Frame?,
	youTag: BillboardGui?,
	showGui: ScreenGui?, -- Showtime's (FD6); nil skips only what needs it
	titleGui: ScreenGui?, -- StoryClient's (the title, the chapter menu, the Tour Log); nil skips it
}

-- The Showtime moment playing (FD7; Showtime is the only writer): a Content.Moments id, the version
-- it plays in (a Content.Values Version* value) and whether it is cinematic (the HUD fades out, the
-- letterbox shows).
export type ShowtimeState = {
	id: string,
	version: string,
	cinematic: boolean,
}

-- A tap's local judgement (BeatInput), published before the server's verdict arrives.
export type Prediction = {
	judgement: string, -- ClientState.Judgements
	slot: number, -- the beat slot the tap counts for (-1 with None)
	offset: number, -- seconds from that beat after the audio offset (negative = early)
	time: number, -- the tap's workspace:GetServerTimeNow()
	rest: boolean, -- the slot is a pattern rest
}

export type DropEvent = {
	boothIndex: number, -- 1..Stage.BoothCount, or 0 for the shared headline drop
	own: boolean, -- your booth's drop, or the headline (everyone's)
	headline: boolean,
	phase: string, -- ClientState.Phases
	startBeat: number,
	endBeat: number,
	late: boolean, -- a Start for a drop already running when first seen (no Riser or Hush before)
}

export type CueInfo = {
	id: string, -- unique per drop
	boothIndex: number,
	startBeat: number,
	endBeat: number,
	current: boolean, -- its beats count in the track playing now (false while carried to the next)
	running: boolean, -- Start fired, End not yet
	late: boolean,
}

export type Goal = {
	kind: string, -- ClientState.GoalKinds
	gearIndex: number, -- the Content.Gear index of a Gear or Level goal, else 0
	gearId: string, -- that row's id ("" when not a gear goal)
	venueIndex: number, -- the next venue of a Venue goal, else 0
	level: number, -- the level a Gear or Level goal buys
	have: number, -- Cheers (gear goals) or Fans (Venue)
	need: number, -- the price (gear goals) or the next venue's fansRequired
	affordable: boolean, -- gear: buyable now; Venue: VenueReady
	hit: boolean, -- FirstDrop: you have scored a hit ("Fill the HYPE bar" replaces "Tap on the beat")
}

export type Values = { [string]: string | number }

export type Remotes = {
	Rhythm_TapBatch: RemoteEvent,
	Gear_Buy: RemoteEvent,
	Venue_Book: RemoteEvent,
	Settings_Set: RemoteEvent,
	Style_SelectGlow: RemoteEvent,
	Boost_Use: RemoteEvent,
	Ui_Notify: RemoteEvent,
	Mode_Choose: RemoteEvent,
	Story_Begin: RemoteEvent,
	Story_SceneDone: RemoteEvent,
}

type PrefixRule = { prefix: string, section: string }

type Cue = {
	boothIndex: number,
	startBeat: number,
	endBeat: number,
	trackKey: number, -- the TrackStartTime of the track its beats count in
	carried: boolean, -- set during an earlier track: its beats count in the next one
	stage: number, -- the STAGE_* reached
	late: boolean,
}

local Attr = Content.Attributes
local States = Content.Values -- attribute values: DataReady, SetPlaying, KindBoss, ...
local Meter = Balance.Meter
local Ui = Balance.Ui

local HEADLINE = 0 -- the cue key of the shared headline drop (booths are 1..BoothCount)
local WIDE_SHOT = 0 -- the BoothIndex of Arena.WideShot's CameraPoint
local NO_BEAT = -1 -- a drop or swap attribute with nothing scheduled
local STAGE_ARMED = 0
local STAGE_RISER = 1
local STAGE_HUSH = 2
local STAGE_START = 3
local STAGE_END = 4
local MAX_CATCHUP_BEATS = 2 -- after a hitch at most this many missed beats fire; older ones are skipped
local AUTOMATIC_QUALITY = 0 -- Enum.SavedQualitySetting.Automatic.Value
local REDUCED_MOTION_AUTO = 0 -- Content.Settings reducedMotion: 0 Auto (the device), 1 Off, 2 On
local REDUCED_MOTION_ON = 2
local EFFECTS_LOW = 2 -- Content.Settings effects: 1 Auto, 2 Low, 3 Mid, 4 High
local EFFECTS_MID = 3
local EFFECTS_HIGH = 4
local TOGGLE_ON = 1 -- a 0..1 Content.Settings row
local UNLOCK_PASS = "pass" -- the Content.Glows unlockKind of a pass glow
local PLACEHOLDER = "{(%w+)}"
local BOOST_HYPE_SHOT = "hypeshot" -- Content.Boosts ids
local BOOST_CROWD_PUSH = "crowdpush"
local REMOTE_GEAR_BUY = "Gear_Buy"
local REMOTE_VENUE_BOOK = "Venue_Book"
local REMOTE_SETTINGS_SET = "Settings_Set"
local REMOTE_STYLE_SELECT = "Style_SelectGlow"
local REMOTE_BOOST_USE = "Boost_Use"
local REMOTE_MODE_CHOOSE = "Mode_Choose"
local REMOTE_STORY_BEGIN = "Story_Begin"
local REMOTE_SCENE_DONE = "Story_SceneDone"
local EMPTY_PIXEL = "." -- a clear pixel in a pixel portrait
-- The LoopVisor (the story spec, StoryCast): VOLT's cyan band across a looped face, 1.1 x 0.25
-- studs at the bounding box's top less 0.75 studs (each x the actor's scale; a Cast row's
-- visorWidth and visorDrop replace 1.1 and 0.75, and its visorFront moves the band toward the
-- camera), unlit, one rounded LaserCyan Frame at BackgroundTransparency 0.15. Never glowing eyes.
local VISOR_NAME = "LoopVisor"
local VISOR_WIDTH_STUDS = 1.1
local VISOR_HEIGHT_STUDS = 0.25
local VISOR_BELOW_TOP_STUDS = 0.75
local VISOR_TRANSPARENCY = 0.15
local VISOR_COLOUR = "LaserCyan"
local VISOR_ROUND = 0.5 -- the band's corner radius, a share of its height (a pill)
local MESSAGE_VENUE_BOOKED = "VenueBooked" -- a booking applied at once (SwapBeat -1) still moves
local FONT_PROBE_TEXT = "0Aa" -- the font check draws these, so PreloadAsync fetches the face
local ROUND_HALF = 0.5 -- displayBpm rounds to the nearest whole BPM
local WALL_MIDDLE = 0.5 -- wallDockX before the wall or a booth is known: the wall's middle
local TICKER_NAME = "Ticker" -- ShowGui.Ticker (experience-designer's build)
local TICKER_LETTERBOX_Y = "LetterboxY" -- its Y while the letterbox shows (build issue #3)
-- Fetch results that mark a font family failed (Risk Areas "Fonts").
local FONT_FAILED: { [Enum.AssetFetchStatus]: boolean } = {
	[Enum.AssetFetchStatus.Failure] = true,
	[Enum.AssetFetchStatus.TimedOut] = true,
}
-- The sections whose attributes can change the goal (ClientState.goal, GoalChanged).
local GOAL_SECTIONS = { "Data", "Booth", "Economy", "Venue", "Gear", "Stats", "Tutorial" }

local Judgements = table.freeze({
	Perfect = RhythmMath.Judgements.Perfect,
	Good = RhythmMath.Judgements.Good,
	Miss = RhythmMath.Judgements.Miss, -- off-beat, or a tap on a rest after the tutorial
	Extra = "Extra", -- another tap in a slot already tapped: the server ignores it (spam fizzles)
	None = "None", -- outside the track (a Gap, before beat 0, after the last beat): not sent
})
local Phases = table.freeze({
	Armed = "Armed", -- scheduled (DropStartBeat / HeadlineStartBeat set)
	Riser = "Riser", -- Meter.RiserBeats (Headline.CountdownBeats) before the downbeat
	Hush = "Hush", -- Hush.Seconds before the downbeat
	Start = "Start", -- the downbeat
	End = "End", -- DropEndBeat / HeadlineEndBeat, or the drop was cancelled
})
local CameraModes = table.freeze({
	Booth = "Booth", -- your booth's CameraPoint
	Intro = "Intro", -- the spawn ease-in
	Wide = "Wide", -- the headline wide shot
	Lineup = "Lineup", -- the held wide shot (SettingsPanel LineupButton)
	MovingDay = "MovingDay", -- the venue pull-back
	NoBooth = "NoBooth", -- no booth: Arena.WideShot
	Showtime = "Showtime", -- a Content.Shots shot held for a Showtime cutscene (FD7)
})
local Qualities = table.freeze({ Low = "Low", Mid = "Mid", High = "High" })
local GoalKinds = table.freeze({
	FirstDrop = "FirstDrop",
	Gear = "Gear", -- a piece not on stage yet
	Level = "Level", -- a level-up of a piece on stage
	Venue = "Venue",
	None = "None",
})
local Refusals = table.freeze({
	Ok = "Ok",
	NotReady = "NotReady", -- no booth yet, or the profile is still loading
	Range = "Range", -- no such row, or no next venue
	Locked = "Locked", -- sold from a later venue
	AtCap = "AtCap", -- at the venue's level cap
	Cheers = "Cheers",
	Fans = "Fans",
	Gear = "Gear", -- an unlocked piece is not on stage yet
	NotOwned = "NotOwned",
	Selected = "Selected",
	Empty = "Empty", -- no boost token
	Gap = "Gap", -- between tracks
	Busy = "Busy", -- the boost cannot work right now (armed, in a drop, a boss, a headline building)
	Cooldown = "Cooldown", -- sent too recently (the server would drop it)
})
local SettingKeys = table.freeze({
	ReducedMotion = "reducedMotion",
	Effects = "effects",
	AudioOffset = "audioOffset",
	MusicVolume = "musicVolume",
	BeatClick = "beatClick",
	SfxVolume = "sfxVolume",
	BeatHelper = "beatHelper",
	CameraKick = "cameraKick",
})
local Fonts = table.freeze({ Numbers = "Numbers", Labels = "Labels" })

for _, key in SettingKeys do
	assert(Content.SettingByKey[key] ~= nil, "ClientState: Content.Settings has no row " .. key)
end
for _, tier in { Balance.Fx.AutoQualityTouch, Balance.Fx.AutoQualityOther } do
	assert((Qualities :: any)[tier] ~= nil, "ClientState: Balance.Fx auto quality " .. tier)
end

-- The change sections presenters subscribe to (ClientState.on), flushed in this order.
local SECTION_ORDER = {
	"Data",
	"Booth",
	"OwnBooth",
	"Economy",
	"Venue",
	"Rhythm",
	"Gear",
	"Stats",
	"Tutorial",
	"Boosts",
	"Pass",
	"Style",
	"Settings",
	"Dev",
	"Track",
	"Crowd",
	"Headline",
	"Price",
	"Camera",
	"Panel",
	"Motion",
	"Story",
}
local Section: { [string]: string } = {}
for _, name in SECTION_ORDER do
	Section[name] = name
end
table.freeze(Section)

local PLAYER_EXACT: { [string]: string } = {
	[Attr.DataState] = Section.Data,
	[Attr.DataSaving] = Section.Data,
	[Attr.BoothIndex] = Section.Booth,
	[Attr.TutorialStep] = Section.Tutorial,
	[Attr.Difficulty] = Section.Rhythm,
	[Attr.Cheers] = Section.Economy,
	[Attr.Fans] = Section.Economy,
	[Attr.VenueIndex] = Section.Venue,
	[Attr.LevelCap] = Section.Venue,
	[Attr.VenueReady] = Section.Venue,
	[Attr.Combo] = Section.Rhythm,
	[Attr.HypeMeter] = Section.Rhythm,
	[Attr.DropArmed] = Section.Rhythm,
	[Attr.Hits] = Section.Stats,
	[Attr.PerfectHits] = Section.Stats,
	[Attr.TapsScored] = Section.Stats,
	[Attr.Drops] = Section.Stats,
	[Attr.Headlines] = Section.Stats,
	[Attr.BossClears] = Section.Stats,
	[Attr.BossHits] = Section.Stats,
	[Attr.BestCombo] = Section.Stats,
	[Attr.HypeShots] = Section.Boosts,
	[Attr.CrowdPushes] = Section.Boosts,
	[Attr.GlowSelected] = Section.Style,
	[Attr.StreakDays] = Section.Style,
	[Attr.DevWindow] = Section.Dev,
	[Attr.StoryIntroSeen] = Section.Story,
	[Attr.StoryCleared] = Section.Story,
	[Attr.StoryActive] = Section.Story,
	[Attr.StoryCheckpoint] = Section.Story,
	[Attr.LoopHold] = Section.Story,
	[Attr.AwaitingMode] = Section.Story,
}
local PLAYER_PREFIXES: { PrefixRule } = {
	{ prefix = Attr.GearPrefix, section = Section.Gear },
	{ prefix = Attr.PassPrefix, section = Section.Pass },
	{ prefix = Attr.GlowPrefix, section = Section.Style },
	{ prefix = Attr.SettingPrefix, section = Section.Settings },
	{ prefix = Attr.ScenePrefix, section = Section.Story },
	{ prefix = Attr.RecordPrefix, section = Section.Story },
}
local SHARED_EXACT: { [string]: string } = {
	[Attr.SetState] = Section.Track,
	[Attr.TrackIndex] = Section.Track,
	[Attr.TrackStartTime] = Section.Track,
	[Attr.TrackBpm] = Section.Track,
	[Attr.TrackLengthBeats] = Section.Track,
	[Attr.TrackKind] = Section.Track,
	[Attr.TrackRival] = Section.Track,
	[Attr.TrackClearHits] = Section.Track,
	[Attr.BossActive] = Section.Track,
	[Attr.DailyRequestTrack] = Section.Track,
	[Attr.ActivePlayers] = Section.Crowd,
	[Attr.CrowdMeter] = Section.Crowd,
	[Attr.CrowdTarget] = Section.Crowd,
	[Attr.HeadlineArmed] = Section.Headline,
	[Attr.HeadlineStartBeat] = Section.Headline,
	[Attr.HeadlineEndBeat] = Section.Headline,
	[Attr.HeadlineDrops] = Section.Headline,
	[Attr.NextTrackIndex] = Section.Track,
	[Attr.NextBossIn] = Section.Track,
	[Attr.ServerMode] = Section.Story,
	[Attr.StoryOwnerUserId] = Section.Story,
	[Attr.SceneIndex] = Section.Story,
	[Attr.SceneSerial] = Section.Story,
	[Attr.SceneUntil] = Section.Story,
	[Attr.StoryFreePlay] = Section.Story,
	[Attr.BroadcastStart] = Section.Story,
	[Attr.BroadcastEnd] = Section.Story,
}
local SHARED_PREFIXES: { PrefixRule } = {
	{ prefix = Attr.PricePrefix, section = Section.Price },
}
-- The track clock: a change to any of these re-reads the clock on the next frame.
local CLOCK_ATTRIBUTES: { [string]: boolean } = {
	[Attr.TrackStartTime] = true,
	[Attr.TrackBpm] = true,
	[Attr.TrackIndex] = true,
	[Attr.TrackLengthBeats] = true,
}
-- Boost row field -> the player attribute counting its tokens.
local BOOST_ATTRIBUTE: { [string]: string } = {
	hypeShots = Attr.HypeShots,
	crowdPushes = Attr.CrowdPushes,
}

local EASING_STYLES: { [string]: Enum.EasingStyle } = {}
for _, item in Enum.EasingStyle:GetEnumItems() do
	EASING_STYLES[item.Name] = item :: any
end
local EASING_DIRECTIONS: { [string]: Enum.EasingDirection } = {}
for _, item in Enum.EasingDirection:GetEnumItems() do
	EASING_DIRECTIONS[item.Name] = item :: any
end

local localPlayer = Players.LocalPlayer

local ClientState = {}

local function newSignal(name: string): Signal
	local handlers: { (...any) -> () } = {}
	local reported: { [(...any) -> ()]: boolean } = {}
	local signal: Signal = {
		Connect = function(_self: Signal, handler: (...any) -> ()): Connection
			table.insert(handlers, handler)
			local connection: Connection
			connection = {
				Connected = true,
				Disconnect = function(_connection: Connection)
					if connection.Connected then
						connection.Connected = false
						local index = table.find(handlers, handler)
						if index then
							table.remove(handlers, index)
						end
					end
				end,
			}
			return connection
		end,
		Fire = function(_self: Signal, ...: any)
			for _, handler in table.clone(handlers) do
				local ok, err = pcall(handler, ...)
				if not ok and not reported[handler] then
					reported[handler] = true
					warn("ClientState: a " .. name .. " handler failed: " .. tostring(err))
				end
			end
		end,
	}
	return signal
end

ClientState.Section = Section
ClientState.Judgements = Judgements
ClientState.Phases = Phases
ClientState.CameraModes = CameraModes
ClientState.Qualities = Qualities
ClientState.GoalKinds = GoalKinds
ClientState.Refusals = Refusals
ClientState.SettingKeys = SettingKeys
ClientState.Fonts = Fonts

ClientState.Beat = newSignal("Beat") -- (k: number) a heard beat of the playing track
ClientState.Bar = newSignal("Bar") -- (k: number) a heard beat on a bar line (k % Meter.BarBeats == 0)
ClientState.Drop = newSignal("Drop") -- (event: DropEvent)
ClientState.Swap = newSignal("Swap") -- (boothIndex: number, swapBeat: number) a booth's Moving Day
ClientState.Track = newSignal("Track") -- (trackIndex: number) a new track's clock
ClientState.SetState = newSignal("SetState") -- (state: string) Content.Values SetGap or SetPlaying
ClientState.CameraMode = newSignal("CameraMode") -- (mode: string, previous: string)
ClientState.Viewport = newSignal("Viewport") -- (size: Vector2)
ClientState.Panel = newSignal("Panel") -- (name: string?) the open panel changed
ClientState.PanelRequest = newSignal("PanelRequest") -- (name: string) open or toggle that panel
ClientState.Prediction = newSignal("Prediction") -- (prediction: Prediction)
ClientState.Message = newSignal("Message") -- (id: string, a: number?, b: number?, c: number?, text: string)
ClientState.Setting = newSignal("Setting") -- (key: string, value: number) an effective setting changed
ClientState.Quality = newSignal("Quality") -- (quality: string)
ClientState.ReducedMotion = newSignal("ReducedMotion") -- (on: boolean)
ClientState.OwnBooth = newSignal("OwnBooth") -- (boothIndex: number, booth: Model?)
ClientState.BoothAttribute = newSignal("BoothAttribute") -- (boothIndex: number, name: string)
ClientState.GoalChanged = newSignal("GoalChanged") -- (goal: Goal, previous: Goal?) any field changed
-- Showtime (FD7): the moment playing changed (setShowtime), the zone turned on or off (setZone), and
-- a shout Notify hands to Showtime's ticker while showtimeReady() (it shows no ShoutBanner then).
ClientState.ShowtimeChanged = newSignal("ShowtimeChanged") -- (state: ShowtimeState?, previous)
ClientState.Zone = newSignal("Zone") -- (on: boolean)
ClientState.Shout = newSignal("Shout") -- (text: string, messageId: string)
-- The story (run S6): the server's Scene hold changed (SetState "Scene", or its SceneIndex or
-- SceneSerial; index 0 is the idle menu), and a client-only story play was asked for (the Cold
-- Open with ack true, a Tour Log replay with ack false).
ClientState.Scene = newSignal("Scene") -- (sceneIndex: number, serial: number)
ClientState.SceneRequest = newSignal("SceneRequest") -- (sceneIndex: number, serial: number, ack: boolean)
-- StoryCast's animated actors on stage changed in number (CrowdFx's Low near-rig budget).
ClientState.StoryRigs = newSignal("StoryRigs") -- (count: number)

local remoteFolder = ReplicatedStorage:WaitForChild("Remotes")
local function remoteEvent(name: string): RemoteEvent
	local found = remoteFolder:WaitForChild(name)
	if found:IsA("RemoteEvent") then
		return found
	end
	error("ClientState: ReplicatedStorage.Remotes." .. name .. " is not a RemoteEvent")
end
ClientState.Remotes = {
	Rhythm_TapBatch = remoteEvent("Rhythm_TapBatch"),
	Gear_Buy = remoteEvent("Gear_Buy"),
	Venue_Book = remoteEvent("Venue_Book"),
	Settings_Set = remoteEvent("Settings_Set"),
	Style_SelectGlow = remoteEvent("Style_SelectGlow"),
	Boost_Use = remoteEvent("Boost_Use"),
	Ui_Notify = remoteEvent("Ui_Notify"),
	Mode_Choose = remoteEvent(REMOTE_MODE_CHOOSE),
	Story_Begin = remoteEvent(REMOTE_STORY_BEGIN),
	Story_SceneDone = remoteEvent(REMOTE_SCENE_DONE),
} :: Remotes

local _handlers: { [string]: { () -> () } } = {}
local _dirty: { [string]: boolean } = {}
local _flushQueued = false
local _warned: { [string]: boolean } = {}
local _context: Context? = nil

local _booths: { [number]: Model } = {}
local _boothConnections: { [Model]: RBXScriptConnection } = {}
local _cameraPoints: { [number]: BasePart } = {}
local _headlineScreen: BasePart? = nil
local _showLayer: GuiObject? = nil -- the LED wall's ShowLayer, kept once found (wallDockX)
local _ownIndex = 0

local _clockStart = 0
local _clockBpm = 0
local _trackKey = 0
local _trackDirty = false
local _lastBeat: number? = nil
local _setState = ""

local _dropCues: { [number]: Cue } = {}
local _swapCues: { [number]: Cue } = {}
local _cueDirty: { [number]: boolean } = {}
local _cueForced: { [number]: boolean } = {}
local _swapDirty: { [number]: boolean } = {}
local _bookingCheck = false -- VenueBooked arrived: next frame, a SwapBeat of -1 means "moved at once"

local _wanted: { [string]: number } = {}
local _wantedTries: { [string]: number } = {}
local _wantedSentAt: { [string]: number } = {}
local _effective: { [string]: number } = {}
local _lastSent: { [string]: number } = {}

local _quality = ""
local _reducedMotion = false
local _cameraMode: string = CameraModes.NoBooth
local _panel: string? = nil
local _prediction: Prediction? = nil
local _goal: Goal? = nil
local _viewport = Vector2.zero
local _viewportConnection: RBXScriptConnection? = nil
-- Font families that failed to load on this device: their text shows in Ui.FontFallback.
local _failedFamilies: { [string]: boolean } = {}
local _setStateDirty = false -- SetState changed: onRender fires it once the clock took the track
local _showtime: ShowtimeState? = nil
local _showtimeReady = false
local _zone = false
local _tickerRestY: number? = nil -- ShowGui.Ticker's Y as built (tickerY)
local _tickerLetterboxY: number? = nil -- its LetterboxY attribute
-- The story (run S6): the Scene hold last fired (onRender fires Scene when it changes), and an ack
-- the Story_SceneDone cooldown held back (sent on the first allowed frame; a newer ack replaces it).
local _sceneDirty = false
local _sceneState = ""
local _sceneIndexSeen = -1
local _sceneSerialSeen = -1
local _pendingAck: { index: number, serial: number, skipped: boolean }? = nil
local _storyRigs = 0 -- StoryCast's animated actors on stage now

local function warnOnce(key: string, message: string)
	if not _warned[key] then
		_warned[key] = true
		warn(message)
	end
end

-- Numbers and attributes -------------------------------------------------------------------------

-- A number that is not NaN or infinite, or nil.
function ClientState.finite(value: unknown): number?
	if typeof(value) ~= "number" then
		return nil
	end
	local number = value :: number
	if number ~= number or math.abs(number) == math.huge then
		return nil
	end
	return number
end

-- A whole number in low..high, or nil.
function ClientState.whole(value: unknown, low: number, high: number): number?
	local number = ClientState.finite(value)
	if number == nil or number % 1 ~= 0 or number < low or number > high then
		return nil
	end
	return number
end

-- A finite number attribute of an instance, 0 when missing.
function ClientState.num(instance: Instance?, name: string): number
	if instance == nil then
		return 0
	end
	return ClientState.finite(instance:GetAttribute(name)) or 0
end

function ClientState.pnum(name: string): number
	return ClientState.num(localPlayer, name)
end

function ClientState.snum(name: string): number
	return ClientState.num(ReplicatedStorage, name)
end

function ClientState.pbool(name: string): boolean
	return localPlayer:GetAttribute(name) == true
end

function ClientState.sbool(name: string): boolean
	return ReplicatedStorage:GetAttribute(name) == true
end

local function stringAttribute(instance: Instance, name: string): string
	local value = instance:GetAttribute(name)
	return if typeof(value) == "string" then value else ""
end

function ClientState.pstring(name: string): string
	return stringAttribute(localPlayer, name)
end

function ClientState.sstring(name: string): string
	return stringAttribute(ReplicatedStorage, name)
end

-- A local test hook (an attribute on a client instance; never read by gameplay), written on change.
function ClientState.hookAttribute(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

-- The row at a 1-based index of a config list, or nil.
function ClientState.rowAt<T>(list: { T }, index: unknown): T?
	local whole = ClientState.whole(index, 1, #list)
	return if whole then list[whole] else nil
end

-- Sections ---------------------------------------------------------------------------------------

local function flush()
	_flushQueued = false
	local dirty = _dirty
	_dirty = {}
	for _, section in SECTION_ORDER do
		if dirty[section] then
			for _, handler in table.clone(_handlers[section] or {}) do
				local ok, err = pcall(handler)
				if not ok then
					warnOnce(
						"section " .. section .. " " .. tostring(handler),
						"ClientState: a " .. section .. " handler failed: " .. tostring(err)
					)
				end
			end
		end
	end
end

-- Marks sections changed; their handlers run once, later this frame (task.defer).
function ClientState.markDirty(...: string)
	for _, section in { ... } do
		_dirty[section] = true
	end
	if not _flushQueued then
		_flushQueued = true
		task.defer(flush)
	end
end

-- Every section (the first render after boot).
function ClientState.markAll()
	ClientState.markDirty(table.unpack(SECTION_ORDER))
end

-- handler() runs once per frame after any attribute of the section changed.
function ClientState.on(section: string, handler: () -> ()): Connection
	assert(Section[section] ~= nil, "ClientState: no section " .. section)
	local list = _handlers[section] or {}
	_handlers[section] = list
	table.insert(list, handler)
	local connection: Connection
	connection = {
		Connected = true,
		Disconnect = function(_connection: Connection)
			if connection.Connected then
				connection.Connected = false
				local index = table.find(list, handler)
				if index then
					table.remove(list, index)
				end
			end
		end,
	}
	return connection
end

local function sectionOf(name: string, exact: { [string]: string }, rules: { PrefixRule }): string?
	local section = exact[name]
	if section then
		return section
	end
	for _, rule in rules do
		if string.sub(name, 1, #rule.prefix) == rule.prefix then
			return rule.section
		end
	end
	return nil
end

-- Context, GUI lookup ----------------------------------------------------------------------------

function ClientState.setContext(context: Context)
	_context = context
end

function ClientState.context(): Context
	local context = _context
	assert(context, "ClientState: DropClient sets the context before any init")
	return context
end

-- A child by name and class; the GUI tree is the contract, so a missing piece stops with its path.
function ClientState.need(parent: Instance?, name: string, className: string): any
	local found = if parent then parent:FindFirstChild(name) else nil
	if found and found:IsA(className) then
		return found
	end
	local where = if parent then parent:GetFullName() else "(nil)"
	error(string.format("ClientState: %s.%s (%s) is missing", where, name, className))
end

-- An optional child by name and class, or nil.
function ClientState.find(parent: Instance?, name: string, className: string): any
	local found = if parent then parent:FindFirstChild(name) else nil
	return if found and found:IsA(className) then found else nil
end

-- Words, colours, fonts, motion ------------------------------------------------------------------

-- template with each {key} filled from values (numbers through RhythmMath.formatNumber); nil when a
-- placeholder has no value, so a half-filled line never shows.
function ClientState.fill(template: string, values: Values?): string?
	local complete = true
	local filled = string.gsub(template, PLACEHOLDER, function(key: string): string
		local value = if values then values[key] else nil
		if value == nil then
			complete = false
			return ""
		end
		if type(value) == "number" then
			return RhythmMath.formatNumber(value)
		end
		return value
	end)
	return if complete then filled else nil
end

-- A Content.Copy line by key, filled; "" (warned once) when the key or a value is missing.
function ClientState.copy(key: string, values: Values?): string
	local copyTable: { [string]: string } = Content.Copy :: any
	local template = copyTable[key]
	local filled = if template then ClientState.fill(template, values) else nil
	if filled == nil then
		warnOnce("copy " .. key, "ClientState: Content.Copy." .. key .. " could not be filled")
		return ""
	end
	return filled
end

ClientState.formatNumber = RhythmMath.formatNumber

-- A BPM as the player reads it: the nearest whole number, so a measured 124.625 shows "125" (run
-- S2's issue #1). Hud's SongLabel and Showtime's ShowBpm line both take it.
function ClientState.displayBpm(bpm: number): number
	return math.floor(bpm + ROUND_HALF)
end

-- A Content.Palette key or a "#RRGGBB" hex as a Color3 (white when neither).
function ClientState.color(value: string): Color3
	local hex = Content.Palette[value] or value
	local ok, color = pcall(Color3.fromHex, hex)
	if ok then
		return color
	end
	warnOnce("color " .. value, "ClientState: no colour " .. value)
	return Color3.new(1, 1, 1)
end

-- Fonts.Numbers (Ui.FontNumbers) or Fonts.Labels (Ui.FontLabels, bold); Ui.FontFallback at the same
-- weight once that family failed to load on this device (Risk Areas "Fonts").
function ClientState.font(kind: string): Font
	local numbers = kind == Fonts.Numbers
	local family = if numbers then Ui.FontNumbers else Ui.FontLabels
	local weight = if numbers then Enum.FontWeight.Regular else Enum.FontWeight.Bold
	return Font.new(if _failedFamilies[family] then Ui.FontFallback else family, weight)
end

-- The text objects under root set in a failed family switch to Ui.FontFallback, keeping their
-- weight and style.
local function applyFontFallback(root: Instance?)
	if root == nil then
		return
	end
	for _, object in root:GetDescendants() do
		if object:IsA("TextLabel") or object:IsA("TextButton") then
			local face = object.FontFace
			if _failedFamilies[face.Family] then
				object.FontFace = Font.new(Ui.FontFallback, face.Weight, face.Style)
			end
		end
	end
end

-- Preloads the two families the HUD is built in (Risk Areas "Fonts"). A family whose face fails or
-- times out is marked failed: ClientState.font answers Ui.FontFallback for it from then on, and the
-- text already built in it (TapGui, DropGui, YouTag and ShowGui; rows cloned later copy the
-- switched templates) switches over. Runs once, off the boot path.
local function checkFonts(context: Context)
	local failedAny = false
	for _, kind in { Fonts.Numbers, Fonts.Labels } do
		local probe = Instance.new("TextLabel")
		probe.FontFace = ClientState.font(kind)
		probe.Text = FONT_PROBE_TEXT
		local family = probe.FontFace.Family
		local ok, err = pcall(function()
			ContentProvider:PreloadAsync(
				{ probe },
				function(contentId: string, status: Enum.AssetFetchStatus)
					-- Only the family's own fetch counts: every TextLabel probe also reports an
					-- empty content id as Failure, even when its font loads.
					if contentId == family and FONT_FAILED[status] then
						_failedFamilies[family] = true
					end
				end
			)
		end)
		probe:Destroy()
		if not ok then
			warnOnce("font check", "ClientState: the font check could not run: " .. tostring(err))
		elseif _failedFamilies[family] then
			failedAny = true
		end
	end
	if failedAny then
		warnOnce(
			"font fallback",
			"ClientState: a HUD font failed to load; it falls back to " .. Ui.FontFallback
		)
		applyFontFallback(context.tapGui)
		applyFontFallback(context.dropGui)
		applyFontFallback(context.youTag)
		applyFontFallback(context.showGui)
	end
end

-- A Balance.Motion token as TweenInfo (seconds overrides its duration).
function ClientState.tweenInfo(token: MotionToken, seconds: number?): TweenInfo
	return TweenInfo.new(
		seconds or token.seconds,
		EASING_STYLES[token.style] or Enum.EasingStyle.Quad,
		EASING_DIRECTIONS[token.direction] or Enum.EasingDirection.Out
	)
end

-- A Balance.Motion token's easing at alpha (clamped to 0..1).
function ClientState.ease(token: MotionToken, alpha: number): number
	return TweenService:GetValue(
		math.clamp(alpha, 0, 1),
		EASING_STYLES[token.style] or Enum.EasingStyle.Quad,
		EASING_DIRECTIONS[token.direction] or Enum.EasingDirection.Out
	)
end

-- The player -------------------------------------------------------------------------------------

function ClientState.dataState(): string
	return ClientState.pstring(Attr.DataState)
end

-- The profile has loaded (Ready, or Unsaved: playing on without saving).
function ClientState.loaded(): boolean
	local state = ClientState.dataState()
	return state == States.DataReady or state == States.DataUnsaved
end

function ClientState.boothIndex(): number
	return ClientState.whole(localPlayer:GetAttribute(Attr.BoothIndex), 0, Balance.Stage.BoothCount)
		or 0
end

-- Ready and standing at a booth: the server accepts taps and intents only then. Unsaved is not
-- enough: PlayerData.canWrite (step 5 of every handler, and of RhythmService's tap batch) needs
-- DataState "Ready", so every tap and intent of an Unsaved session is refused.
function ClientState.canAct(): boolean
	return ClientState.dataState() == States.DataReady and ClientState.boothIndex() > 0
end

function ClientState.tutorialStep(): number
	return ClientState.pnum(Attr.TutorialStep)
end

function ClientState.cheers(): number
	return ClientState.pnum(Attr.Cheers)
end

function ClientState.fans(): number
	return ClientState.pnum(Attr.Fans)
end

-- Your venue index, 1..#Content.Venues (1 until the server publishes it).
function ClientState.venue(): number
	return ClientState.whole(localPlayer:GetAttribute(Attr.VenueIndex), 1, #Content.Venues) or 1
end

function ClientState.venueRow(): VenueRow
	return Content.Venues[ClientState.venue()]
end

-- The gear level cap: LevelCap, else your venue row's.
function ClientState.levelCap(): number
	local cap = ClientState.pnum(Attr.LevelCap)
	return if cap > 0 then cap else ClientState.venueRow().levelCap
end

function ClientState.gearLevel(gearId: string): number
	return ClientState.pnum(Attr.GearPrefix .. gearId)
end

-- gearId -> level for every piece on stage (the shape RhythmMath.sums and venueReady take).
function ClientState.gearLevels(): { [string]: number }
	local levels: { [string]: number } = {}
	for _, row in Content.Gear do
		local level = ClientState.gearLevel(row.id)
		if level > 0 then
			levels[row.id] = level
		end
	end
	return levels
end

-- The server's VenueReady, else the same rule computed here (RhythmMath.venueReady).
function ClientState.venueReady(): boolean
	local value = localPlayer:GetAttribute(Attr.VenueReady)
	if type(value) == "boolean" then
		return value
	end
	return RhythmMath.venueReady(ClientState.fans(), ClientState.venue(), ClientState.gearLevels())
end

function ClientState.combo(): number
	return ClientState.pnum(Attr.Combo)
end

function ClientState.comboTier(): number
	return RhythmMath.comboTier(ClientState.combo())
end

function ClientState.hypeMeter(): number
	return ClientState.pnum(Attr.HypeMeter)
end

-- HypeMeter as 0..1 of Meter.Max.
function ClientState.hypeFraction(): number
	return math.clamp(ClientState.hypeMeter() / Meter.Max, 0, 1)
end

function ClientState.dropArmed(): boolean
	return ClientState.pbool(Attr.DropArmed)
end

-- The difficulty you are judged on: the server's Difficulty, else Easy until the first gear.
function ClientState.difficulty(): string
	local value = ClientState.pstring(Attr.Difficulty)
	if Balance.Rhythm.Windows[value] ~= nil then
		return value
	end
	local row = ClientState.trackRow()
	if row == nil then
		return States.DifficultyEasy
	end
	return RhythmMath.difficultyFor(ClientState.tutorialStep(), row)
end

-- Studio's DevWindow "slot": any tap in the beat slot is at least Good.
function ClientState.devSlot(): boolean
	return ClientState.pstring(Attr.DevWindow) == States.DevWindowSlot
end

function ClientState.hits(): number
	return ClientState.pnum(Attr.Hits)
end

function ClientState.drops(): number
	return ClientState.pnum(Attr.Drops)
end

function ClientState.bossHits(): number
	return ClientState.pnum(Attr.BossHits)
end

function ClientState.bossClears(): number
	return ClientState.pnum(Attr.BossClears)
end

-- Tokens of a Content.Boosts row.
function ClientState.boostCount(boostIndex: number): number
	local row = ClientState.rowAt(Content.Boosts, boostIndex)
	local name = if row then BOOST_ATTRIBUTE[row.field] else nil
	return if name then ClientState.pnum(name) else 0
end

-- true or false once the server's pass check answered, nil before (and for a pass with no id).
function ClientState.passOwned(key: string): boolean?
	local value = localPlayer:GetAttribute(Attr.PassPrefix .. key)
	return if type(value) == "boolean" then value else nil
end

-- The selected glow id (the first Content.Glows row until the server publishes it).
function ClientState.glowSelected(): string
	local value = ClientState.pstring(Attr.GlowSelected)
	return if Content.GlowById[value] then value else Content.Glows[1].id
end

function ClientState.glowOwned(glowId: string): boolean
	return ClientState.pbool(Attr.GlowPrefix .. glowId)
end

function ClientState.streakDays(): number
	return ClientState.pnum(Attr.StreakDays)
end

-- The Robux price of a Products row (Price_<Key>), nil while it has no real id or no price yet.
function ClientState.price(key: string): number?
	return ClientState.finite(ReplicatedStorage:GetAttribute(Attr.PricePrefix .. key))
end

-- The set ------------------------------------------------------------------------------------------

function ClientState.setState(): string
	return ClientState.sstring(Attr.SetState)
end

function ClientState.playing(): boolean
	return ClientState.setState() == States.SetPlaying
end

function ClientState.trackIndex(): number
	return ClientState.whole(ReplicatedStorage:GetAttribute(Attr.TrackIndex), 1, #Content.Tracks)
		or 0
end

function ClientState.trackRow(): TrackRow?
	local index = ClientState.trackIndex()
	return if index > 0 then Content.Tracks[index] else nil
end

-- The track's length in beats: TrackLengthBeats, else its row's.
function ClientState.lengthBeats(): number
	local length = ClientState.snum(Attr.TrackLengthBeats)
	if length > 0 then
		return length
	end
	local row = ClientState.trackRow()
	return if row then row.lengthBeats else 0
end

function ClientState.trackKind(): string
	local kind = ClientState.sstring(Attr.TrackKind)
	if kind ~= "" then
		return kind
	end
	local row = ClientState.trackRow()
	return if row then row.kind else States.KindSet
end

-- A boss row plays (never while the story clock holds a scene or idles at the menu: SetService
-- rewrites the track attributes only at a track start, so BossActive outlives a boss into R_Boss).
function ClientState.isBossTrack(): boolean
	if ClientState.inScene() then
		return false
	end
	return ClientState.trackKind() == States.KindBoss or ClientState.sbool(Attr.BossActive)
end

-- The Content.Rivals index of the playing boss row, 0 for none (and 0 in a scene, as above).
function ClientState.trackRival(): number
	if ClientState.inScene() then
		return 0
	end
	return ClientState.whole(ReplicatedStorage:GetAttribute(Attr.TrackRival), 0, #Content.Rivals)
		or 0
end

function ClientState.trackClearHits(): number
	return ClientState.snum(Attr.TrackClearHits)
end

function ClientState.dailyRequestTrack(): number
	return ClientState.snum(Attr.DailyRequestTrack)
end

function ClientState.activePlayers(): number
	return ClientState.snum(Attr.ActivePlayers)
end

function ClientState.crowdMeter(): number
	return ClientState.snum(Attr.CrowdMeter)
end

function ClientState.crowdTarget(): number
	return ClientState.snum(Attr.CrowdTarget)
end

function ClientState.headlineArmed(): boolean
	return ClientState.sbool(Attr.HeadlineArmed)
end

function ClientState.headlineDrops(): number
	return ClientState.snum(Attr.HeadlineDrops)
end

-- The beat clock ---------------------------------------------------------------------------------

function ClientState.serverNow(): number
	return workspace:GetServerTimeNow()
end

-- A track clock has arrived (it is kept through Gaps).
function ClientState.hasClock(): boolean
	return _clockBpm > 0
end

-- The clock's BPM (the last track's through a Gap), 0 before any track.
function ClientState.bpm(): number
	return _clockBpm
end

-- The clock's TrackStartTime (the next track's during a Gap: its beats count from there).
function ClientState.trackStart(): number
	return _clockStart
end

function ClientState.period(): number
	return if _clockBpm > 0 then RhythmMath.period(_clockBpm) else 0
end

-- The audio offset in seconds (the audioOffset setting through RhythmMath.offsetSeconds).
function ClientState.audioOffsetSeconds(): number
	return RhythmMath.offsetSeconds(ClientState.setting(SettingKeys.AudioOffset))
end

-- The fractional beat on the server clock: what audio is scheduled on (0 before any track).
function ClientState.rawBeatNow(): number
	if _clockBpm <= 0 then
		return 0
	end
	return RhythmMath.beatAt(workspace:GetServerTimeNow(), _clockStart, _clockBpm)
end

-- The fractional beat the player hears now (the server clock less the audio offset): every visual
-- runs on it. Negative before beat 0 (the Gap's count-in); 0 before any track.
function ClientState.beatNow(): number
	if _clockBpm <= 0 then
		return 0
	end
	local heard = workspace:GetServerTimeNow() - ClientState.audioOffsetSeconds()
	return RhythmMath.beatAt(heard, _clockStart, _clockBpm)
end

-- The server time at which beat k is heard (math.huge before any track).
function ClientState.heardTime(k: number): number
	if _clockBpm <= 0 then
		return math.huge
	end
	return RhythmMath.beatTime(_clockStart, _clockBpm, k) + ClientState.audioOffsetSeconds()
end

-- Seconds until beat k is heard (negative once it has passed).
function ClientState.secondsUntilBeat(k: number): number
	return ClientState.heardTime(k) - workspace:GetServerTimeNow()
end

-- The server time heard beat -Showtime.CountInBeats of the track the ReplicatedStorage attributes
-- name is heard (in a Gap the coming track's: its count-in starts then), read from the attributes so
-- it is right in the very frame a Gap begins; math.huge before any track. Showtime's windows close
-- Showtime.HudReturnSeconds before it, and Hud and CameraRig give the screen back by then even
-- when a moment overruns.
function ClientState.countInStart(): number
	local start = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.TrackStartTime))
	local bpm = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.TrackBpm))
	if start == nil or bpm == nil or bpm <= 0 then
		return math.huge
	end
	return RhythmMath.beatTime(start, bpm, -Balance.Showtime.CountInBeats)
		+ ClientState.audioOffsetSeconds()
end

-- From Motion.BeatHalveFromBpm, pulses and clips run every other beat (photosensitivity).
function ClientState.halfTime(): boolean
	return _clockBpm >= Balance.Motion.BeatHalveFromBpm
end

-- Whether beat k carries a pulse (every beat, or the even ones in half time).
function ClientState.pulseBeat(k: number): boolean
	return not ClientState.halfTime() or k % 2 == 0
end

function ClientState.isBar(k: number): boolean
	return k % Meter.BarBeats == 0
end

-- Settings, quality, Reduced Motion --------------------------------------------------------------

-- The effective value of a Content.Settings row: a requested value the server has not echoed yet,
-- else Set_<key>, else the row's default.
function ClientState.setting(key: string): number
	local row = Content.SettingByKey[key]
	if row == nil then
		warnOnce("setting " .. key, "ClientState: Content.Settings has no row " .. key)
		return 0
	end
	local wanted = _wanted[key]
	if wanted ~= nil then
		return wanted
	end
	local value =
		ClientState.whole(localPlayer:GetAttribute(Attr.SettingPrefix .. key), row.min, row.max)
	return if value ~= nil then value else row.default
end

-- A 0..1 row is on.
function ClientState.toggle(key: string): boolean
	return ClientState.setting(key) == TOGGLE_ON
end

local function savedQualityLevel(): number
	local ok, level = pcall(function(): number
		local userSettings = UserSettings():GetService("UserGameSettings") :: UserGameSettings
		return userSettings.SavedQualityLevel.Value
	end)
	return if ok then level else AUTOMATIC_QUALITY
end

local function computeQuality(): string
	local effects = ClientState.setting(SettingKeys.Effects)
	if effects == EFFECTS_LOW then
		return Qualities.Low
	elseif effects == EFFECTS_MID then
		return Qualities.Mid
	elseif effects == EFFECTS_HIGH then
		return Qualities.High
	end
	local level = savedQualityLevel()
	if level == AUTOMATIC_QUALITY then
		local touchOnly = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
		return if touchOnly then Balance.Fx.AutoQualityTouch else Balance.Fx.AutoQualityOther
	elseif level <= Balance.Fx.QualityLowMax then
		return Qualities.Low
	elseif level >= Balance.Fx.QualityHighMin then
		return Qualities.High
	end
	return Qualities.Mid
end

local function deviceReducedMotion(): boolean
	local ok, value = pcall(function(): any
		return (GuiService :: any).ReducedMotionEnabled
	end)
	return ok and value == true
end

local function computeReducedMotion(): boolean
	local value = ClientState.setting(SettingKeys.ReducedMotion)
	if value == REDUCED_MOTION_AUTO then
		return deviceReducedMotion()
	end
	return value == REDUCED_MOTION_ON
end

-- Quality tier: the effects setting, else the device's graphics level (Fx.QualityLowMax /
-- QualityHighMin; Automatic graphics play Fx.AutoQualityTouch on a touch-only device, else
-- Fx.AutoQualityOther).
function ClientState.quality(): string
	if _quality == "" then
		_quality = computeQuality()
	end
	return _quality
end

-- The particle scale of the quality tier (Fx.ScaleLow / ScaleMid / ScaleHigh).
function ClientState.qualityScale(): number
	local quality = ClientState.quality()
	if quality == Qualities.Low then
		return Balance.Fx.ScaleLow
	elseif quality == Qualities.High then
		return Balance.Fx.ScaleHigh
	end
	return Balance.Fx.ScaleMid
end

-- Reduced Motion: setting 0 follows GuiService.ReducedMotionEnabled, 1 Off, 2 On.
function ClientState.reducedMotion(): boolean
	return _reducedMotion
end

-- Recomputes every effective setting, quality and Reduced Motion, and fires what changed.
local function settingsChanged()
	local changed: { string } = {}
	for _, row in Content.Settings do
		local value = ClientState.setting(row.key)
		if _effective[row.key] ~= value then
			_effective[row.key] = value
			table.insert(changed, row.key)
		end
	end
	if #changed > 0 then
		ClientState.markDirty(Section.Settings)
		for _, key in changed do
			ClientState.Setting:Fire(key, _effective[key])
		end
	end
	local quality = computeQuality()
	if quality ~= _quality then
		_quality = quality
		ClientState.markDirty(Section.Motion)
		ClientState.Quality:Fire(quality)
	end
	local reduced = computeReducedMotion()
	if reduced ~= _reducedMotion then
		_reducedMotion = reduced
		ClientState.markDirty(Section.Motion)
		ClientState.ReducedMotion:Fire(reduced)
	end
end

-- Sends ------------------------------------------------------------------------------------------

local function sendGap(remoteName: string): number
	local cooldowns = Balance.RemoteCooldowns
	return (cooldowns[remoteName] or cooldowns.Default) + Ui.SendGapMarginSeconds
end

-- True (and counted as sent now) when the remote's last send is a full gap ago.
local function claimSend(remoteName: string): boolean
	local now = os.clock()
	local last = _lastSent[remoteName]
	if last ~= nil and now - last < sendGap(remoteName) then
		return false
	end
	_lastSent[remoteName] = now
	return true
end

-- The value last sent per key, until Set_<key> echoes the request or the request is dropped.
local _inFlight: { [string]: number } = {}
-- Keys whose last send went out while another of their values was still unconfirmed. The server
-- applies that other value first, so a Set_<key> equal to the request may still be the stale value
-- from before both sends: such a request settles only Ui.SendAckSeconds after its send, never on
-- the first match, or the in-flight value would flash on screen for one round trip.
local _overlap: { [string]: boolean } = {}

local function clearWanted(key: string)
	_wanted[key] = nil
	_wantedTries[key] = nil
	_wantedSentAt[key] = nil
	_inFlight[key] = nil
	_overlap[key] = nil
end

-- Sends requested settings one at a time (the server rate-limits Settings_Set per player), sends a
-- request again when Set_<key> has not echoed it within Ui.SendAckSeconds, and gives up after
-- Ui.SendRetries sends (the server refused: its own value shows again). A request is settled only
-- when Set_<key> equals it and no other value of that key is still on its way: after a quick
-- "On, Off, On" the published On is stale while Off is in flight, so On is sent again and lands
-- after Off (one client's remote events arrive in order), and it settles only once Off's echo has
-- had its round trip (_overlap), so the panel holds On throughout.
local function pumpSettings()
	if next(_wanted) == nil then
		return
	end
	local now = os.clock()
	local dropped = false
	for key, wanted in table.clone(_wanted) do
		local row = Content.SettingByKey[key]
		local published =
			ClientState.whole(localPlayer:GetAttribute(Attr.SettingPrefix .. key), row.min, row.max)
		local inFlight = _inFlight[key]
		local sentAt = _wantedSentAt[key]
		local echoed = inFlight == nil
			or (
				inFlight == wanted
				and (not _overlap[key] or (sentAt ~= nil and now - sentAt >= Ui.SendAckSeconds))
			)
		if published == wanted and echoed then
			clearWanted(key)
		elseif sentAt == nil or now - sentAt >= Ui.SendAckSeconds then
			local tries = _wantedTries[key] or 0
			if tries >= Ui.SendRetries then
				clearWanted(key)
				dropped = true
			elseif claimSend(REMOTE_SETTINGS_SET) then
				_wantedTries[key] = tries + 1
				_wantedSentAt[key] = now
				_overlap[key] = inFlight ~= nil and inFlight ~= wanted
				_inFlight[key] = wanted
				ClientState.Remotes.Settings_Set:FireServer(Content.SettingIndex[key], wanted)
			end
		end
	end
	if dropped then
		settingsChanged()
	end
end

-- Asks the server to set a Content.Settings row (Settings_Set(settingIndex, valueIndex)). The value
-- applies here at once (setting(), quality(), reducedMotion() and the Setting signal) and stays
-- until the server echoes it in Set_<key> or refuses it. False for a key or value out of range.
-- Asking again for the value already requested keeps that request's retries and timing.
function ClientState.requestSetting(key: string, value: number): boolean
	local row = Content.SettingByKey[key]
	if row == nil or ClientState.whole(value, row.min, row.max) == nil then
		return false
	end
	if _wanted[key] ~= value then
		_wanted[key] = value
		_wantedTries[key] = 0
		_wantedSentAt[key] = nil
	end
	settingsChanged()
	pumpSettings()
	return true
end

-- Gear_Buy's rule (A:605) on the attributes: (true, Ok) or (false, a Refusals value).
function ClientState.canBuyGear(gearIndex: number): (boolean, string)
	local row = ClientState.rowAt(Content.Gear, gearIndex)
	if row == nil then
		return false, Refusals.Range
	end
	if not ClientState.canAct() then
		return false, Refusals.NotReady
	end
	if ClientState.venue() < row.venueMin then
		return false, Refusals.Locked
	end
	local level = ClientState.gearLevel(row.id)
	if level >= ClientState.levelCap() then
		return false, Refusals.AtCap
	end
	if ClientState.cheers() < RhythmMath.gearCost(row, level) then
		return false, Refusals.Cheers
	end
	return true, Refusals.Ok
end

-- The price of a gear row's next level (its first level when not on stage).
function ClientState.gearCost(gearIndex: number): number
	local row = ClientState.rowAt(Content.Gear, gearIndex)
	if row == nil then
		return math.huge
	end
	return RhythmMath.gearCost(row, ClientState.gearLevel(row.id))
end

-- Sends Gear_Buy(gearIndex) when the server would accept it; else the reason (CantAfford, a nudge).
function ClientState.buyGear(gearIndex: number): (boolean, string)
	local ok, reason = ClientState.canBuyGear(gearIndex)
	if not ok then
		return false, reason
	end
	if not claimSend(REMOTE_GEAR_BUY) then
		return false, Refusals.Cooldown
	end
	ClientState.Remotes.Gear_Buy:FireServer(gearIndex)
	return true, Refusals.Ok
end

-- Venue_Book's rule (A:606).
function ClientState.canBookVenue(): (boolean, string)
	if not ClientState.canAct() then
		return false, Refusals.NotReady
	end
	local venue = ClientState.venue()
	local nextVenue = Content.Venues[venue + 1]
	if nextVenue == nil then
		return false, Refusals.Range
	end
	if not ClientState.venueReady() then
		if ClientState.fans() < nextVenue.fansRequired then
			return false, Refusals.Fans
		end
		return false, Refusals.Gear
	end
	return true, Refusals.Ok
end

-- Sends Venue_Book() (intent only) when the server would accept it.
function ClientState.bookVenue(): (boolean, string)
	local ok, reason = ClientState.canBookVenue()
	if not ok then
		return false, reason
	end
	if not claimSend(REMOTE_VENUE_BOOK) then
		return false, Refusals.Cooldown
	end
	ClientState.Remotes.Venue_Book:FireServer()
	return true, Refusals.Ok
end

-- Style_SelectGlow's rule (A:608): owned, or a pass glow whose pass you own.
function ClientState.canSelectGlow(glowIndex: number): (boolean, string)
	local row = ClientState.rowAt(Content.Glows, glowIndex)
	if row == nil then
		return false, Refusals.Range
	end
	if ClientState.dataState() ~= States.DataReady then
		return false, Refusals.NotReady -- Style_SelectGlow needs PlayerData.canWrite (Ready)
	end
	if ClientState.glowSelected() == row.id then
		return false, Refusals.Selected
	end
	local owned = ClientState.glowOwned(row.id)
		or (
			row.unlockKind == UNLOCK_PASS
			and ClientState.passOwned(tostring(row.unlockValue)) == true
		)
	if not owned then
		return false, Refusals.NotOwned
	end
	return true, Refusals.Ok
end

-- Sends Style_SelectGlow(glowIndex) when the server would accept it.
function ClientState.selectGlow(glowIndex: number): (boolean, string)
	local ok, reason = ClientState.canSelectGlow(glowIndex)
	if not ok then
		return false, reason
	end
	if not claimSend(REMOTE_STYLE_SELECT) then
		return false, Refusals.Cooldown
	end
	ClientState.Remotes.Style_SelectGlow:FireServer(glowIndex)
	return true, Refusals.Ok
end

-- Your drop is armed or running, or ended less than Meter.MinGapBeats ago on the server clock: a
-- Hype Shot would be refused (RhythmService.canUseHypeShot keeps the drop until its payout, then
-- waits MinGapBeats past DropEndBeat).
local function ownDropBusy(): boolean
	if _ownIndex < 1 then
		return false
	end
	local cue = _dropCues[_ownIndex]
	if cue == nil or cue.carried then
		return false
	end
	if cue.stage < STAGE_END then
		return true
	end
	return cue.trackKey == _trackKey and ClientState.rawBeatNow() < cue.endBeat + Meter.MinGapBeats
end

-- Boost_Use's rule (A:609): a token, a playing track, and the boost's own state.
function ClientState.canUseBoost(boostIndex: number): (boolean, string)
	local row = ClientState.rowAt(Content.Boosts, boostIndex)
	if row == nil then
		return false, Refusals.Range
	end
	if not ClientState.canAct() then
		return false, Refusals.NotReady
	end
	if ClientState.boostCount(boostIndex) < 1 then
		return false, Refusals.Empty
	end
	if not ClientState.playing() then
		return false, Refusals.Gap
	end
	if
		row.id == BOOST_HYPE_SHOT
		and (
			ClientState.dropArmed()
			or ownDropBusy()
			or ClientState.isBossTrack()
			or ClientState.hypeMeter() >= Meter.Max
		)
	then
		return false, Refusals.Busy
	end
	if row.id == BOOST_CROWD_PUSH and ClientState.headlineArmed() then
		return false, Refusals.Busy
	end
	return true, Refusals.Ok
end

-- Sends Boost_Use(boostIndex) when the server would accept it.
function ClientState.useBoost(boostIndex: number): (boolean, string)
	local ok, reason = ClientState.canUseBoost(boostIndex)
	if not ok then
		return false, reason
	end
	if not claimSend(REMOTE_BOOST_USE) then
		return false, Refusals.Cooldown
	end
	ClientState.Remotes.Boost_Use:FireServer(boostIndex)
	return true, Refusals.Ok
end

-- Goals (A:1104-1109) ----------------------------------------------------------------------------

-- Any gear level buyable now (the GearButton dot and its first reveal).
function ClientState.anyGearAffordable(): boolean
	for index in Content.Gear do
		local buyable = ClientState.canBuyGear(index)
		if buyable then
			return true
		end
	end
	return false
end

-- The one goal, first match wins: no drop yet; a gear level buyable now (a new piece before a
-- level-up); the cheapest piece not on stage; the next venue; the cheapest level-up; none.
function ClientState.goal(): Goal
	local goal: Goal = {
		kind = GoalKinds.None,
		gearIndex = 0,
		gearId = "",
		venueIndex = 0,
		level = 0,
		have = 0,
		need = 0,
		affordable = false,
		hit = false,
	}
	if ClientState.drops() < 1 then
		goal.kind = GoalKinds.FirstDrop
		goal.hit = ClientState.hits() > 0
			or ClientState.tutorialStep() >= Content.TutorialSteps.FirstHit
		return goal
	end
	local venue = ClientState.venue()
	local cap = ClientState.levelCap()
	local cheers = ClientState.cheers()
	local newIndex, newCost = 0, math.huge
	local upIndex, upCost = 0, math.huge
	for index, row in Content.Gear do
		if row.venueMin <= venue then
			local level = ClientState.gearLevel(row.id)
			if level < cap then
				local cost = RhythmMath.gearCost(row, level)
				if level == 0 and cost < newCost then
					newIndex, newCost = index, cost
				elseif level > 0 and cost < upCost then
					upIndex, upCost = index, cost
				end
			end
		end
	end
	local function gearGoal(kind: string, index: number, cost: number): Goal
		local row = Content.Gear[index]
		goal.kind = kind
		goal.gearIndex = index
		goal.gearId = row.id
		goal.level = ClientState.gearLevel(row.id) + 1
		goal.have = cheers
		goal.need = cost
		goal.affordable = cheers >= cost
		return goal
	end
	if newIndex > 0 and cheers >= newCost then
		return gearGoal(GoalKinds.Gear, newIndex, newCost)
	elseif upIndex > 0 and cheers >= upCost then
		return gearGoal(GoalKinds.Level, upIndex, upCost)
	elseif newIndex > 0 then
		return gearGoal(GoalKinds.Gear, newIndex, newCost)
	end
	local nextVenue = Content.Venues[venue + 1]
	if nextVenue then
		goal.kind = GoalKinds.Venue
		goal.venueIndex = venue + 1
		goal.have = ClientState.fans()
		goal.need = nextVenue.fansRequired
		goal.affordable = ClientState.venueReady()
		return goal
	elseif upIndex > 0 then
		return gearGoal(GoalKinds.Level, upIndex, upCost)
	end
	return goal
end

local function sameGoal(a: Goal, b: Goal): boolean
	return a.kind == b.kind
		and a.gearIndex == b.gearIndex
		and a.venueIndex == b.venueIndex
		and a.level == b.level
		and a.have == b.have
		and a.need == b.need
		and a.affordable == b.affordable
		and a.hit == b.hit
end

-- Recomputes the goal and fires GoalChanged when any field moved; it runs from the GOAL_SECTIONS
-- handlers, so at most once per frame.
local function refreshGoal()
	local goal = table.freeze(ClientState.goal())
	local previous = _goal
	if previous and sameGoal(previous, goal) then
		return
	end
	_goal = goal
	ClientState.GoalChanged:Fire(goal, previous)
end

-- The goal GoalChanged last carried (frozen; computed now if none was published yet).
function ClientState.currentGoal(): Goal
	local goal = _goal
	if goal == nil then
		goal = table.freeze(ClientState.goal())
		_goal = goal
	end
	return goal
end

-- Booths and the world ---------------------------------------------------------------------------

function ClientState.booth(index: number): Model?
	return _booths[index]
end

function ClientState.ownBooth(): Model?
	return _booths[_ownIndex]
end

function ClientState.boothNum(index: number, name: string): number
	return ClientState.num(_booths[index], name)
end

-- The UserId standing at a booth, 0 when open.
function ClientState.boothOwner(index: number): number
	return ClientState.boothNum(index, Attr.OwnerUserId)
end

-- A booth's CameraPoint by its BoothIndex attribute; 0 is Arena.WideShot.
function ClientState.cameraPoint(index: number): BasePart?
	return _cameraPoints[index]
end

function ClientState.wideShot(): BasePart?
	return _cameraPoints[WIDE_SHOT]
end

function ClientState.deckSpot(index: number): BasePart?
	return ClientState.find(_booths[index], "DeckSpot", "BasePart")
end

function ClientState.headlineScreen(): BasePart?
	return _headlineScreen
end

function ClientState.viewportSize(): Vector2
	return _viewport
end

-- A booth's centre x in the world (its model's pivot; its CameraPoint's x until the model streams
-- in), or nil. Content.Shots and the LED wall dock measure from it.
function ClientState.boothCentreX(index: number): number?
	local booth = _booths[index]
	if booth then
		return booth:GetPivot().Position.X
	end
	local point = _cameraPoints[index]
	return if point then point.Position.X else nil
end

-- The LED wall's ShowLayer, kept once found under HeadlineGui (StageFx later hosts it with the
-- RivalPanel in PlayerGui.HeadlineRival, buglist #29), or nil.
local function showLayer(): GuiObject?
	local found = _showLayer
	if found then
		return found
	end
	local screen = _headlineScreen
	if screen == nil then
		return nil
	end
	local guiName = Assets.ScreenGuis.arena and Assets.ScreenGuis.arena[screen.Name]
	local gui = if guiName then screen:FindFirstChild(guiName) else nil
	local layer = if gui then gui:FindFirstChild(Assets.ShowLayer) else nil
	if layer and layer:IsA("GuiObject") then
		_showLayer = layer
		return layer
	end
	return nil
end

-- The LED wall's X (a HeadlineGui Scale, 0..1) right above your booth, where StageFx docks the
-- RivalPanel and ShowFx the ShowLayer (FD6): your booth's centre across the HeadlineScreen (the
-- first Stage.AssignOrder booth stands in without a booth), clamped by half of ShowLayer's Scale
-- width so both stay on the wall. The GUI sits on the screen's Back face, which the crowd faces, so
-- its x grows with the part's local x.
function ClientState.wallDockX(): number
	local screen = _headlineScreen
	if screen == nil or screen.Size.X <= 0 then
		return WALL_MIDDLE
	end
	local index = ClientState.boothIndex()
	if index < 1 then
		index = Balance.Stage.AssignOrder[1]
	end
	local cx = ClientState.boothCentreX(index)
	if cx == nil then
		return WALL_MIDDLE
	end
	local width = screen.Size.X
	local centre = screen.Position
	local localX = screen.CFrame:PointToObjectSpace(Vector3.new(cx, centre.Y, centre.Z)).X
	local half = 0
	local layer = showLayer()
	if layer then
		half = math.clamp(layer.Size.X.Scale / 2, 0, WALL_MIDDLE)
	end
	return math.clamp((localX + width / 2) / width, half, 1 - half)
end

-- ShowGui.Ticker's Y (its Scale bottom edge) at letterbox 0..1: its built rest Y, moving to its
-- LetterboxY attribute while the letterbox shows (experience-designer build issue #3: Showtime
-- calls this as the bars slide, so the ticker never sits on the bottom bar). The rest Y without the
-- attribute; 1 before ShowGui is known.
function ClientState.tickerY(letterbox: number): number
	local rest = _tickerRestY
	if rest == nil then
		return 1
	end
	local boxed = _tickerLetterboxY or rest
	return rest + (boxed - rest) * math.clamp(letterbox, 0, 1)
end

-- Camera mode, panels, predictions ---------------------------------------------------------------

function ClientState.cameraMode(): string
	return _cameraMode
end

-- CameraRig only.
function ClientState.setCameraMode(mode: string)
	if mode ~= _cameraMode then
		local previous = _cameraMode
		_cameraMode = mode
		ClientState.markDirty(Section.Camera)
		ClientState.CameraMode:Fire(mode, previous)
	end
end

-- The open panel's name (a DropGui child, e.g. "GearPanel"), or nil.
function ClientState.panel(): string?
	return _panel
end

-- Panels only: the panel now open, or nil.
function ClientState.setPanel(name: string?)
	if name ~= _panel then
		_panel = name
		ClientState.markDirty(Section.Panel)
		ClientState.Panel:Fire(name)
	end
end

-- Asks Panels to open (or toggle) a panel: the G key, the GoalChip, a toast.
function ClientState.requestPanel(name: string)
	ClientState.PanelRequest:Fire(name)
end

-- BeatInput only: the latest tap's local judgement.
function ClientState.publishPrediction(prediction: Prediction)
	_prediction = prediction
	ClientState.Prediction:Fire(prediction)
end

function ClientState.lastPrediction(): Prediction?
	return _prediction
end

-- Showtime (FD1, FD7) --------------------------------------------------------------------------------

-- The moment director runs (DropClient sets it once Showtime's require, init and start succeeded):
-- Notify, CameraRig, StageFx, Hud and CrowdFx leave their moments to it. False with no Showtime
-- module, or one that failed to boot, and every module then plays as it did before Showtime (the
-- fallbacks: Moving Day, BossResultCard, ShoutBanner, toasts).
function ClientState.showtimeReady(): boolean
	return _showtimeReady
end

-- DropClient only, once, after Showtime's start returned. Showtime itself never calls it.
function ClientState.setShowtimeReady()
	_showtimeReady = true
end

-- The moment playing now (frozen), or nil.
function ClientState.showtime(): ShowtimeState?
	return _showtime
end

-- Showtime only: the moment now playing (nil: none). ShowtimeChanged fires when any field changed;
-- Hud fades out while a cinematic one plays and back when it ends.
function ClientState.setShowtime(state: ShowtimeState?)
	local previous = _showtime
	if state == nil then
		if previous ~= nil then
			_showtime = nil
			ClientState.ShowtimeChanged:Fire(nil, previous)
		end
		return
	end
	if
		previous
		and previous.id == state.id
		and previous.version == state.version
		and previous.cinematic == state.cinematic
	then
		return
	end
	local copy: ShowtimeState =
		table.freeze({ id = state.id, version = state.version, cinematic = state.cinematic })
	_showtime = copy
	ClientState.ShowtimeChanged:Fire(copy, previous)
end

-- In The Zone (FD3.6): your combo is at the top tier, as Showtime judges it.
function ClientState.zone(): boolean
	return _zone
end

-- Showtime only. Zone fires on a change.
function ClientState.setZone(on: boolean)
	if on ~= _zone then
		_zone = on
		ClientState.Zone:Fire(on)
	end
end

-- The story (reports/c4/roblox-architect-story.md, run S6) ------------------------------------------

type SceneRow = Content.Scene
type CastRow = Content.Cast
type ChapterRow = Content.Chapter
type SetlistRow = Content.Setlist
type StoryMarkRow = Content.StoryMark
type ActorClipRow = Content.ActorClip
type ActorStateRow = Content.ActorState

-- The story rows by id, built once here, so every Client module looks them up one way. The arrays
-- are Content's contract: their order is the index the story remotes and Ui_Notify carry.
local SCENE_INDEX: { [string]: number } = {}
for index, row in Content.Scenes do
	SCENE_INDEX[row.id] = index
end
local CAST_BY_ID: { [string]: CastRow } = {}
for _, row in Content.Cast do
	CAST_BY_ID[row.id] = row
end
local MARK_BY_ID: { [string]: StoryMarkRow } = {}
for _, row in Content.StoryMarks do
	MARK_BY_ID[row.id] = row
end
local SETLIST_BY_ID: { [string]: SetlistRow } = {}
for _, row in Content.Setlists do
	SETLIST_BY_ID[row.id] = row
end
local MODE_INDEX: { [string]: number } = {}
for index, row in Content.Modes do
	MODE_INDEX[row.id] = index
end

-- ServerMode: Content.Values ModeArena or ModeStory (ModeService), "" before it is published.
function ClientState.serverMode(): string
	return ClientState.sstring(Attr.ServerMode)
end

function ClientState.isStory(): boolean
	return ClientState.serverMode() == States.ModeStory
end

-- You own this story server (StoryOwnerUserId): only the owner plays its chapters.
function ClientState.storyOwner(): boolean
	return ClientState.snum(Attr.StoryOwnerUserId) == localPlayer.UserId
end

-- The Content.Modes index of a Values Mode* id (0 for none).
function ClientState.modeIndex(modeId: string): number
	return MODE_INDEX[modeId] or 0
end

-- SetState is "Scene": the story clock holds a scene (SceneIndex > 0) or idles at the menu (0).
function ClientState.inScene(): boolean
	return ClientState.setState() == States.SetScene
end

function ClientState.sceneIndex(): number
	return ClientState.whole(ReplicatedStorage:GetAttribute(Attr.SceneIndex), 0, #Content.Scenes)
		or 0
end

function ClientState.sceneSerial(): number
	return ClientState.whole(ReplicatedStorage:GetAttribute(Attr.SceneSerial), 0, math.huge) or 0
end

-- The server time the hold times out (0 at the idle menu).
function ClientState.sceneUntil(): number
	return ClientState.snum(Attr.SceneUntil)
end

function ClientState.sceneRow(index: number): SceneRow?
	return ClientState.rowAt(Content.Scenes, index)
end

-- The Content.Scenes index of a scene id, 0 for none.
function ClientState.sceneIndexOf(sceneId: string): number
	return SCENE_INDEX[sceneId] or 0
end

function ClientState.castRow(castId: string): CastRow?
	return CAST_BY_ID[castId]
end

function ClientState.storyMark(markId: string): StoryMarkRow?
	return MARK_BY_ID[markId]
end

-- One story actor's clip for one state (Content.ActorClips), or nil: the state then falls back.
function ClientState.actorClip(castId: string, stateId: string): ActorClipRow?
	local byState = Content.ActorClipByCast[castId]
	return if byState then byState[stateId] else nil
end

-- A Content.ActorStates row (its kind and fallback clip), or nil.
function ClientState.actorState(stateId: string): ActorStateRow?
	return Content.ActorStateById[stateId]
end

function ClientState.chapterRow(index: number): ChapterRow?
	return ClientState.rowAt(Content.Chapters, index)
end

function ClientState.setlistRow(setlistId: string): SetlistRow?
	return SETLIST_BY_ID[setlistId]
end

-- LoopHold, 0..1: the share of your pit still looped (StoryService; 0 outside an active chapter).
function ClientState.loopHold(): number
	return math.clamp(ClientState.pnum(Attr.LoopHold), 0, 1)
end

-- Free play on the story server you own: a track or its Gap of the session StoryService flags with
-- RS StoryFreePlay (its only writer; true only in free play). The menu may interrupt it: Story_Begin
-- then ends it (the Game Master's decisions after server review 4a #6 and client review 4b #8).
function ClientState.freePlay(): boolean
	local state = ClientState.setState()
	return ClientState.isStory()
		and ClientState.storyOwner()
		and (state == States.SetPlaying or state == States.SetGap)
		and ClientState.sbool(Attr.StoryFreePlay)
end

-- AwaitingMode: you are at the arena's title, booth-less, until you choose (ModeService).
function ClientState.awaitingMode(): boolean
	return ClientState.pbool(Attr.AwaitingMode)
end

function ClientState.storyIntroSeen(): boolean
	return ClientState.pnum(Attr.StoryIntroSeen) >= 1
end

function ClientState.storyCleared(): number
	return ClientState.whole(localPlayer:GetAttribute(Attr.StoryCleared), 0, #Content.Chapters) or 0
end

-- The chapter in progress, 0 for none.
function ClientState.storyActive(): number
	return ClientState.whole(localPlayer:GetAttribute(Attr.StoryActive), 0, #Content.Chapters) or 0
end

function ClientState.storyCheckpoint(): number
	return ClientState.pnum(Attr.StoryCheckpoint)
end

-- Scene_<id>: you have seen that scene (Tour Log).
function ClientState.sceneSeen(sceneId: string): boolean
	return ClientState.pbool(Attr.ScenePrefix .. sceneId)
end

-- Record_<anthemKey>: you freed that record.
function ClientState.recordFreed(anthemKey: string): boolean
	return ClientState.pnum(Attr.RecordPrefix .. anthemKey) > 0
end

-- The Content.Tracks index SetService picked for the next track (0: none published).
function ClientState.nextTrackIndex(): number
	return ClientState.whole(
		ReplicatedStorage:GetAttribute(Attr.NextTrackIndex),
		0,
		#Content.Tracks
	) or 0
end

-- StoryService.isOpen on the attributes: the chapter is ready, its venue is booked, and every
-- chapter before it is cleared.
function ClientState.chapterOpen(chapterIndex: number): boolean
	local row = ClientState.chapterRow(chapterIndex)
	if row == nil then
		return false
	end
	return row.ready
		and ClientState.venue() >= row.venue
		and ClientState.storyCleared() >= chapterIndex - 1
end

-- StoryService.defaultChapter: the chapter in progress, else the lowest open chapter not cleared,
-- else 0 (free play).
function ClientState.defaultChapter(): number
	local active = ClientState.storyActive()
	if active > 0 then
		return active
	end
	local cleared = ClientState.storyCleared()
	for index in Content.Chapters do
		if index > cleared and ClientState.chapterOpen(index) then
			return index
		end
	end
	return 0
end

-- When the screen goes back to the taps (server time): SceneUntil while the story clock holds a
-- scene, never at the idle menu or without a booth (nothing to tap: a booth-less Cold Open keeps
-- its shots and its letterbox through a Gap), else Showtime.HudReturnSeconds before the coming
-- count-in. Showtime's windows, Hud's cinematic fade and CameraRig's shots all close by it.
function ClientState.windowEnd(): number
	if ClientState.inScene() then
		local untilTime = ClientState.sceneUntil()
		if ClientState.sceneIndex() > 0 and untilTime > 0 then
			return untilTime
		end
		return math.huge
	end
	if ClientState.boothIndex() <= 0 then
		return math.huge
	end
	return ClientState.countInStart() - Balance.Showtime.HudReturnSeconds
end

-- A beat must be tapped now: a booth, a playing track, and the heard beat inside it. The stage,
-- the camera and the HUD all give the screen back while this holds.
function ClientState.tapDue(): boolean
	if ClientState.boothIndex() <= 0 or not ClientState.playing() or not ClientState.hasClock() then
		return false
	end
	local beat = ClientState.beatNow()
	return beat >= 0 and beat < ClientState.lengthBeats()
end

-- A client-only story play (Showtime plays it): the Cold Open (serial 0, ack true: the intro is
-- marked seen at its end) or a Tour Log replay (ack false).
-- StoryCast only: how many animated story actors stand on stage (StoryRigs fires on a change).
-- On effects Low CrowdFx takes them off its near-fan rigs, so the Animator cap holds (playtest #1).
function ClientState.setStoryRigs(count: number)
	if count ~= _storyRigs then
		_storyRigs = count
		ClientState.StoryRigs:Fire(count)
	end
end

function ClientState.storyRigs(): number
	return _storyRigs
end

function ClientState.requestScene(sceneIndex: number, serial: number, ack: boolean)
	if ClientState.sceneRow(sceneIndex) == nil then
		return
	end
	ClientState.SceneRequest:Fire(sceneIndex, serial, ack)
end

-- Mode_Choose's rule (the story spec's Data Flow): (true, Ok) or (false, a Refusals value). A story
-- server takes only the arena; an arena server the arena while you await your choice, and the
-- story at its default chapter (0) or an open one.
function ClientState.canChooseMode(modeIndex: number, chapterIndex: number): (boolean, string)
	local mode = ClientState.rowAt(Content.Modes, modeIndex)
	if mode == nil or ClientState.whole(chapterIndex, 0, #Content.Chapters) == nil then
		return false, Refusals.Range
	end
	-- The arena takes any resolved profile: Ready, or Unsaved in a DataStore outage (a booth writes
	-- nothing; server review 4a #2). The story needs a profile that saves.
	local data = ClientState.dataState()
	local resolved = data == States.DataReady
		or (data == States.DataUnsaved and mode.id == States.ModeArena)
	if not resolved then
		return false, Refusals.NotReady
	end
	if ClientState.isStory() then
		if mode.id ~= States.ModeArena then
			return false, Refusals.Range
		end
		return true, Refusals.Ok
	end
	if mode.id == States.ModeArena and not ClientState.awaitingMode() then
		return false, Refusals.Busy
	end
	if
		mode.id == States.ModeStory
		and chapterIndex > 0
		and not ClientState.chapterOpen(chapterIndex)
	then
		return false, Refusals.Locked
	end
	return true, Refusals.Ok
end

-- Sends Mode_Choose(modeIndex, chapterIndex) when the server would accept it.
function ClientState.chooseMode(modeIndex: number, chapterIndex: number): (boolean, string)
	local ok, reason = ClientState.canChooseMode(modeIndex, chapterIndex)
	if not ok then
		return false, reason
	end
	if not claimSend(REMOTE_MODE_CHOOSE) then
		return false, Refusals.Cooldown
	end
	ClientState.Remotes.Mode_Choose:FireServer(modeIndex, chapterIndex)
	return true, Refusals.Ok
end

-- Story_Begin's rule: the owner of a story server at its idle menu or in free play (the menu
-- interrupts it), free play (0) or an open chapter.
function ClientState.canBeginChapter(chapterIndex: number): (boolean, string)
	if ClientState.whole(chapterIndex, 0, #Content.Chapters) == nil then
		return false, Refusals.Range
	end
	if
		ClientState.dataState() ~= States.DataReady
		or not ClientState.isStory()
		or not ClientState.storyOwner()
	then
		return false, Refusals.NotReady
	end
	local atMenu = ClientState.inScene() and ClientState.sceneIndex() == 0
	if not atMenu and not ClientState.freePlay() then
		return false, Refusals.Busy
	end
	if chapterIndex > 0 and not ClientState.chapterOpen(chapterIndex) then
		return false, Refusals.Locked
	end
	return true, Refusals.Ok
end

-- Sends Story_Begin(chapterIndex) when the server would accept it.
function ClientState.beginChapter(chapterIndex: number): (boolean, string)
	local ok, reason = ClientState.canBeginChapter(chapterIndex)
	if not ok then
		return false, reason
	end
	if not claimSend(REMOTE_STORY_BEGIN) then
		return false, Refusals.Cooldown
	end
	ClientState.Remotes.Story_Begin:FireServer(chapterIndex)
	return true, Refusals.Ok
end

-- Showtime only: a story play ended (Story_SceneDone(sceneIndex, holdSerial, skipped)): a server
-- hold (its serial) or the Cold Open (serial 0). An ack the cooldown holds back goes on the first
-- allowed frame (onRender); a newer one replaces it.
function ClientState.sceneDone(sceneIndex: number, serial: number, skipped: boolean)
	if
		ClientState.sceneRow(sceneIndex) == nil
		or ClientState.whole(serial, 0, math.huge) == nil
		or ClientState.dataState() ~= States.DataReady
	then
		return
	end
	if not claimSend(REMOTE_SCENE_DONE) then
		_pendingAck = { index = sceneIndex, serial = serial, skipped = skipped }
		return
	end
	_pendingAck = nil
	ClientState.Remotes.Story_SceneDone:FireServer(sceneIndex, serial, skipped)
end

-- The 12 x 12 portrait of a Content.Cast row: its pixels (looped: its loopedPixels when it has
-- any), or its Rivals row's when its own are empty, with the letters that go with them.
function ClientState.castPixels(castId: string, looped: boolean): ({ string }, { [string]: string })
	local row = CAST_BY_ID[castId]
	if row == nil then
		return {}, {}
	end
	local rival = if row.rival > 0 then Content.Rivals[row.rival] else nil
	if looped and #row.loopedPixels > 0 then
		local letters = if next(row.letters) == nil and rival then rival.letters else row.letters
		return row.loopedPixels, letters
	end
	if #row.pixels > 0 then
		return row.pixels, row.letters
	end
	if rival then
		return rival.pixels, rival.letters
	end
	return {}, {}
end

-- Builds a pixel portrait into parent (Scale-sized, so it fills parent): one Frame per run of
-- same-letter pixels in a row, so a 12 x 12 face is a few dozen frames, not 144. Clear letters
-- ("." or a "" palette key) leave holes.
function ClientState.buildPixels(
	parent: Instance,
	pixels: { string },
	letters: { [string]: string },
	zIndex: number
)
	local rows = #pixels
	for y, line in pixels do
		local columns = #line
		local x = 1
		while x <= columns do
			local letter = string.sub(line, x, x)
			local run = 1
			while x + run <= columns and string.sub(line, x + run, x + run) == letter do
				run += 1
			end
			local key = letters[letter]
			if letter ~= EMPTY_PIXEL and key ~= nil and key ~= "" then
				local pixel = Instance.new("Frame")
				pixel.Name = string.format("Pixel%02d_%02d", y, x)
				pixel.BorderSizePixel = 0
				pixel.Active = false
				pixel.BackgroundColor3 = ClientState.color(key)
				pixel.Size = UDim2.fromScale(run / columns, 1 / rows)
				pixel.Position = UDim2.fromScale((x - 1) / columns, (y - 1) / rows)
				pixel.ZIndex = zIndex
				pixel.Parent = parent
			end
			x += run
		end
	end
end

-- A LoopVisor on adornee (unparented: the caller parents it): topAbove is the actor's bounding-box
-- top above the adornee's centre, scale the actor's scale. CrowdFx's looped near fans and
-- StoryCast's looped actors wear it. dropStuds (the band's centre below the top), widthStuds and
-- frontStuds are a Cast row's visorDrop, visorWidth and visorFront at scale 1; nil keeps a
-- FanRig's 0.75, 1.1 and 0. frontStuds is camera-space (StudsOffset z, toward the camera), so a
-- face mesh in front of the adornee's centre never hides the band (world-builder run 6).
function ClientState.buildVisor(
	adornee: BasePart,
	topAbove: number,
	scale: number,
	dropStuds: number?,
	widthStuds: number?,
	frontStuds: number?
): BillboardGui
	local drop = dropStuds or VISOR_BELOW_TOP_STUDS
	local width = widthStuds or VISOR_WIDTH_STUDS
	local front = frontStuds or 0
	local visor = Instance.new("BillboardGui")
	visor.Name = VISOR_NAME
	visor.Adornee = adornee
	visor.Size = UDim2.fromScale(width * scale, VISOR_HEIGHT_STUDS * scale)
	visor.StudsOffsetWorldSpace = Vector3.new(0, topAbove - drop * scale, 0)
	visor.StudsOffset = Vector3.new(0, 0, front * scale)
	visor.LightInfluence = 0
	visor.AlwaysOnTop = false
	visor.ResetOnSpawn = false
	local band = Instance.new("Frame")
	band.Name = "Band"
	band.Size = UDim2.fromScale(1, 1)
	band.BackgroundColor3 = ClientState.color(VISOR_COLOUR)
	band.BackgroundTransparency = VISOR_TRANSPARENCY
	band.BorderSizePixel = 0
	band.Active = false
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(VISOR_ROUND, 0)
	corner.Parent = band
	band.Parent = visor
	return visor
end

-- Cues: drops, the headline, Moving Day ----------------------------------------------------------

local function fireDrop(cue: Cue, phase: string, late: boolean)
	local headline = cue.boothIndex == HEADLINE
	local event: DropEvent = table.freeze({
		boothIndex = cue.boothIndex,
		own = headline or cue.boothIndex == _ownIndex,
		headline = headline,
		phase = phase,
		startBeat = cue.startBeat,
		endBeat = cue.endBeat,
		late = late,
	})
	ClientState.Drop:Fire(event)
end

-- Ends a cue: End fires only for a drop that started.
local function endCue(cue: Cue)
	if cue.stage >= STAGE_START and cue.stage < STAGE_END then
		cue.stage = STAGE_END
		fireDrop(cue, Phases.End, false)
	end
	cue.stage = STAGE_END
end

local function currentBeat(): number?
	return if _clockBpm > 0 then ClientState.beatNow() else nil
end

-- (start, end, armed) of a booth's drop, or the headline's.
local function dropSchedule(index: number): (number, number, boolean)
	if index == HEADLINE then
		local start = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.HeadlineStartBeat))
			or NO_BEAT
		local finish = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.HeadlineEndBeat))
			or NO_BEAT
		return start, finish, ClientState.headlineArmed()
	end
	local booth = _booths[index]
	if booth == nil then
		return NO_BEAT, NO_BEAT, false
	end
	local start = ClientState.finite(booth:GetAttribute(Attr.DropStartBeat)) or NO_BEAT
	local finish = ClientState.finite(booth:GetAttribute(Attr.DropEndBeat)) or NO_BEAT
	return start, finish, index == _ownIndex and ClientState.dropArmed()
end

-- Reads a drop cue from its attributes. initial: the value was there before this client looked
-- (boot, a booth that just streamed in): a drop already over is history, one running now starts
-- late, one ahead is kept (RhythmService and SetService reset the beats to -1 at every track start,
-- so a value ahead is live). forced: the same numbers as before still mean a new drop (DropArmed /
-- HeadlineArmed turned on: a drop carried to the next track gets the same beats every time).
local function readDropCue(index: number, initial: boolean, forced: boolean)
	local start, finish, armed = dropSchedule(index)
	local existing = _dropCues[index]
	if existing and existing.startBeat == start and existing.endBeat == finish and not forced then
		return
	end
	if existing then
		if forced and existing.stage < STAGE_END and existing.startBeat == start then
			return -- the drop being cued already is this one
		end
		endCue(existing)
		_dropCues[index] = nil
	end
	if start < 0 or finish <= start then
		return
	end
	local cue: Cue = {
		boothIndex = index,
		startBeat = start,
		endBeat = finish,
		trackKey = _trackKey,
		carried = false,
		stage = STAGE_ARMED,
		late = false,
	}
	local now = currentBeat()
	if now == nil then
		if initial and not armed then
			return
		end
		cue.carried = true -- no clock yet: it counts in the first track that arrives
	elseif now >= finish then
		if initial then
			return -- a drop that already ended
		end
		cue.carried = true -- set near the end of this track for the next one (Meter.CarryStartBeat)
	elseif now >= start then
		cue.stage = STAGE_HUSH -- already running: Start fires on the next frame, marked late
		cue.late = true
	end
	_dropCues[index] = cue
	if not initial then
		fireDrop(cue, Phases.Armed, false)
	end
end

-- Reads a booth's Moving Day beat. A swap seen at boot is history; a swap beat that passed less than
-- a bar ago fires at once (latency); one further back counts in the next track.
local function readSwapCue(index: number, initial: boolean)
	local booth = _booths[index]
	local swapBeat = if booth
		then ClientState.finite(booth:GetAttribute(Attr.SwapBeat)) or NO_BEAT
		else NO_BEAT
	local existing = _swapCues[index]
	if existing and existing.startBeat == swapBeat then
		return
	end
	_swapCues[index] = nil
	if swapBeat < 0 then
		return
	end
	local cue: Cue = {
		boothIndex = index,
		startBeat = swapBeat,
		endBeat = swapBeat,
		trackKey = _trackKey,
		carried = false,
		stage = if initial then STAGE_END else STAGE_ARMED,
		late = false,
	}
	local now = currentBeat()
	if not initial and (now == nil or now - swapBeat > Meter.BarBeats) then
		cue.carried = true
	end
	_swapCues[index] = cue
end

local function stepDropCue(cue: Cue, now: number, nowTime: number)
	if cue.carried or cue.stage >= STAGE_END or cue.trackKey ~= _trackKey then
		return
	end
	local lead = if cue.boothIndex == HEADLINE
		then Balance.Headline.CountdownBeats
		else Meter.RiserBeats
	if cue.stage < STAGE_RISER and now >= cue.startBeat - lead then
		cue.stage = STAGE_RISER
		fireDrop(cue, Phases.Riser, false)
	end
	if
		cue.stage < STAGE_HUSH
		and nowTime >= ClientState.heardTime(cue.startBeat) - Balance.Hush.Seconds
	then
		cue.stage = STAGE_HUSH
		fireDrop(cue, Phases.Hush, false)
	end
	if cue.stage < STAGE_START and now >= cue.startBeat then
		cue.stage = STAGE_START
		fireDrop(cue, Phases.Start, cue.late)
	end
	if cue.stage < STAGE_END and now >= cue.endBeat then
		cue.stage = STAGE_END
		fireDrop(cue, Phases.End, false)
	end
end

local function stepSwapCue(index: number, cue: Cue, now: number)
	if cue.carried or cue.stage >= STAGE_END or cue.trackKey ~= _trackKey then
		return
	end
	if now >= cue.startBeat then
		cue.stage = STAGE_END
		ClientState.Swap:Fire(index, cue.startBeat)
	end
end

-- Drop and headline info for audio (MusicSync schedules on rawBeatNow) and the other presenters.
local function cueInfo(cue: Cue?): CueInfo?
	if cue == nil then
		return nil
	end
	return table.freeze({
		id = string.format(
			"%d:%s:%s",
			cue.boothIndex,
			tostring(cue.trackKey),
			tostring(cue.startBeat)
		),
		boothIndex = cue.boothIndex,
		startBeat = cue.startBeat,
		endBeat = cue.endBeat,
		current = not cue.carried and cue.trackKey == _trackKey,
		running = cue.stage == STAGE_START,
		late = cue.late,
	})
end

-- A booth's drop (1..BoothCount) or the headline (0), or nil when none is scheduled.
function ClientState.dropCue(index: number): CueInfo?
	return cueInfo(_dropCues[index])
end

function ClientState.headlineCue(): CueInfo?
	return cueInfo(_dropCues[HEADLINE])
end

-- A booth's drop (or the headline, 0) is between its Start and End now.
function ClientState.inDrop(index: number): boolean
	local cue = _dropCues[index]
	return cue ~= nil and cue.stage == STAGE_START and not cue.carried
end

-- The track clock --------------------------------------------------------------------------------

local function applyTrack()
	local start = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.TrackStartTime))
	local bpm = ClientState.finite(ReplicatedStorage:GetAttribute(Attr.TrackBpm))
	if start == nil or bpm == nil or bpm <= 0 then
		return
	end
	_clockStart = start
	_clockBpm = bpm
	if start == _trackKey then
		return
	end
	local previous = _trackKey
	_trackKey = start
	_lastBeat = nil
	for _, cue in _dropCues do
		if cue.carried then
			cue.carried = false
			cue.trackKey = start
		elseif cue.trackKey == previous then
			endCue(cue)
		end
	end
	for index, cue in _swapCues do
		if cue.carried then
			cue.carried = false
			cue.trackKey = start
		elseif cue.stage < STAGE_END then
			cue.stage = STAGE_END -- its beat fell past the old track's end: Moving Day plays now
			ClientState.Swap:Fire(index, cue.startBeat)
		end
	end
	ClientState.Track:Fire(ClientState.trackIndex())
end

local function stepBeats(now: number)
	local k = math.floor(now)
	local length = ClientState.lengthBeats()
	if k < 0 or (length > 0 and k >= length) then
		return
	end
	local last = _lastBeat
	if last ~= nil and k <= last then
		return
	end
	local first = if last == nil then k else math.max(last + 1, k - MAX_CATCHUP_BEATS + 1)
	_lastBeat = k
	for beat = first, k do
		ClientState.Beat:Fire(beat)
		if beat % Meter.BarBeats == 0 then
			ClientState.Bar:Fire(beat)
		end
	end
end

-- Attribute changes --------------------------------------------------------------------------------

local function onOwnIndex()
	local index = ClientState.boothIndex()
	if index ~= _ownIndex then
		_ownIndex = index
		ClientState.markDirty(Section.OwnBooth)
		ClientState.OwnBooth:Fire(index, _booths[index])
	end
end

local function onPlayerAttribute(name: string)
	local section = sectionOf(name, PLAYER_EXACT, PLAYER_PREFIXES)
	if section then
		ClientState.markDirty(section)
	end
	if name == Attr.BoothIndex then
		onOwnIndex()
	elseif name == Attr.DropArmed then
		if ClientState.dropArmed() and _ownIndex > 0 then
			_cueDirty[_ownIndex] = true
			_cueForced[_ownIndex] = true
		end
	elseif string.sub(name, 1, #Attr.SettingPrefix) == Attr.SettingPrefix then
		settingsChanged()
	end
end

local function onSharedAttribute(name: string)
	local section = sectionOf(name, SHARED_EXACT, SHARED_PREFIXES)
	if section then
		ClientState.markDirty(section)
	end
	if CLOCK_ATTRIBUTES[name] then
		_trackDirty = true
	elseif name == Attr.SetState then
		_setStateDirty = true -- fired from onRender, once the clock has taken the new track
		_sceneDirty = true
	elseif name == Attr.SceneIndex or name == Attr.SceneSerial then
		_sceneDirty = true
	elseif name == Attr.HeadlineStartBeat or name == Attr.HeadlineEndBeat then
		_cueDirty[HEADLINE] = true
	elseif name == Attr.HeadlineArmed and ClientState.headlineArmed() then
		_cueDirty[HEADLINE] = true
		_cueForced[HEADLINE] = true
	end
end

local function onBoothAttribute(index: number, name: string)
	if index == _ownIndex then
		ClientState.markDirty(Section.OwnBooth)
	end
	if name == Attr.DropStartBeat or name == Attr.DropEndBeat then
		_cueDirty[index] = true
	elseif name == Attr.SwapBeat then
		_swapDirty[index] = true
	end
	ClientState.BoothAttribute:Fire(index, name)
end

local function bindBooth(instance: Instance)
	if not instance:IsA("Model") then
		return
	end
	local index =
		ClientState.whole(instance:GetAttribute(Attr.BoothIndex), 1, Balance.Stage.BoothCount)
	if index == nil then
		return
	end
	_booths[index] = instance
	if _boothConnections[instance] == nil then
		_boothConnections[instance] = instance.AttributeChanged:Connect(function(name: string)
			onBoothAttribute(index, name)
		end)
	end
	readDropCue(index, true, false)
	readSwapCue(index, true)
	if index == _ownIndex then
		ClientState.markDirty(Section.OwnBooth)
		ClientState.OwnBooth:Fire(index, instance)
	end
end

local function unbindBooth(instance: Instance)
	for index, booth in _booths do
		if booth == instance then
			_booths[index] = nil
			local cue = _dropCues[index]
			if cue then
				endCue(cue)
				_dropCues[index] = nil
			end
			_swapCues[index] = nil
		end
	end
	if instance:IsA("Model") then
		local connection = _boothConnections[instance]
		if connection then
			connection:Disconnect()
			_boothConnections[instance] = nil
		end
	end
end

local function bindCameraPoint(instance: Instance)
	if not instance:IsA("BasePart") then
		return
	end
	local index = ClientState.whole(
		instance:GetAttribute(Attr.BoothIndex),
		WIDE_SHOT,
		Balance.Stage.BoothCount
	)
	if index ~= nil then
		_cameraPoints[index] = instance
	end
end

local function unbindCameraPoint(instance: Instance)
	for index, point in _cameraPoints do
		if point == instance then
			_cameraPoints[index] = nil
		end
	end
end

local function bindCamera()
	if _viewportConnection then
		_viewportConnection:Disconnect()
		_viewportConnection = nil
	end
	local camera = workspace.CurrentCamera
	if camera == nil then
		return
	end
	_viewport = camera.ViewportSize
	_viewportConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		_viewport = camera.ViewportSize
		ClientState.Viewport:Fire(_viewport)
	end)
	ClientState.Viewport:Fire(_viewport)
end

-- Lifecycle ----------------------------------------------------------------------------------------

function ClientState.init(context: Context)
	_context = context
	task.spawn(checkFonts, context)
	local ticker = ClientState.find(context.showGui, TICKER_NAME, "GuiObject")
	if ticker then
		_tickerRestY = ticker.Position.Y.Scale
		_tickerLetterboxY = ClientState.finite(ticker:GetAttribute(TICKER_LETTERBOX_Y))
	end
	applyTrack()
	_setState = ClientState.setState()
	_ownIndex = ClientState.boothIndex()
	settingsChanged()

	local tags = Content.Tags
	for _, instance in CollectionService:GetTagged(tags.Booth) do
		bindBooth(instance)
	end
	CollectionService:GetInstanceAddedSignal(tags.Booth):Connect(bindBooth)
	CollectionService:GetInstanceRemovedSignal(tags.Booth):Connect(unbindBooth)
	for _, instance in CollectionService:GetTagged(tags.CameraPoint) do
		bindCameraPoint(instance)
	end
	CollectionService:GetInstanceAddedSignal(tags.CameraPoint):Connect(bindCameraPoint)
	CollectionService:GetInstanceRemovedSignal(tags.CameraPoint):Connect(unbindCameraPoint)
	local screen = CollectionService:GetTagged(tags.HeadlineScreen)[1]
	_headlineScreen = if screen and screen:IsA("BasePart") then screen else nil
	showLayer() -- found while it still sits in HeadlineGui
	CollectionService:GetInstanceAddedSignal(tags.HeadlineScreen)
		:Connect(function(instance: Instance)
			if instance:IsA("BasePart") then
				_headlineScreen = instance
				showLayer()
			end
		end)
	readDropCue(HEADLINE, true, false)
	for _, section in GOAL_SECTIONS do
		ClientState.on(section, refreshGoal)
	end
	ClientState.Message:Connect(function(id: string)
		if id == MESSAGE_VENUE_BOOKED then
			_bookingCheck = true
		end
	end)

	localPlayer.AttributeChanged:Connect(onPlayerAttribute)
	ReplicatedStorage.AttributeChanged:Connect(onSharedAttribute)
	local ok, signal = pcall(function(): RBXScriptSignal
		return GuiService:GetPropertyChangedSignal("ReducedMotionEnabled" :: any)
	end)
	if ok then
		signal:Connect(settingsChanged)
	end
	local okSettings, userSettings = pcall(function(): UserGameSettings
		return UserSettings():GetService("UserGameSettings") :: UserGameSettings
	end)
	if okSettings then
		userSettings:GetPropertyChangedSignal("SavedQualityLevel"):Connect(settingsChanged)
	end
	bindCamera()
	workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(bindCamera)
end

-- After every module's init: the first render of every section.
function ClientState.start()
	ClientState.markAll()
	_sceneDirty = true -- the first render fires Scene for a hold this client joined into
end

-- Every frame, before the camera and every presenter (DropClient): the clock, SetState, the cues,
-- the beats and the settings queue. SetState fires after the clock took the new track: a Gap's
-- start and its TrackStartTime arrive together, so its handlers already see the coming count-in.
function ClientState.onRender(_dt: number)
	if _trackDirty then
		_trackDirty = false
		applyTrack()
	end
	if _setStateDirty then
		_setStateDirty = false
		local state = ClientState.setState()
		if state ~= _setState then
			_setState = state
			ClientState.SetState:Fire(state)
		end
	end
	if _sceneDirty then
		-- after SetState: the story clock's hold (or the idle menu) changed
		_sceneDirty = false
		local state = ClientState.setState()
		local index = ClientState.sceneIndex()
		local serial = ClientState.sceneSerial()
		local changed = state ~= _sceneState
			or index ~= _sceneIndexSeen
			or serial ~= _sceneSerialSeen
		_sceneState = state
		_sceneIndexSeen = index
		_sceneSerialSeen = serial
		if changed and state == States.SetScene then
			ClientState.Scene:Fire(index, serial)
		end
	end
	local pending = _pendingAck
	if pending and claimSend(REMOTE_SCENE_DONE) then
		_pendingAck = nil
		ClientState.Remotes.Story_SceneDone:FireServer(
			pending.index,
			pending.serial,
			pending.skipped
		)
	end
	if next(_cueDirty) ~= nil then
		local dirty, forced = _cueDirty, _cueForced
		_cueDirty, _cueForced = {}, {}
		for index in dirty do
			readDropCue(index, false, forced[index] == true)
		end
	end
	if next(_swapDirty) ~= nil then
		local dirty = _swapDirty
		_swapDirty = {}
		for index in dirty do
			readSwapCue(index, false)
		end
	end
	if _bookingCheck then
		-- Your booking with SwapBeat -1 (a Gap, or past the last bar line) moved at once: the Moving
		-- Day plays now. A SwapBeat ahead plays through its own cue.
		_bookingCheck = false
		local booth = _booths[_ownIndex]
		local swapBeat = if booth
			then ClientState.finite(booth:GetAttribute(Attr.SwapBeat))
			else nil
		if booth and (swapBeat == nil or swapBeat < 0) then
			ClientState.Swap:Fire(_ownIndex, NO_BEAT)
		end
	end
	if _clockBpm > 0 then
		local now = ClientState.beatNow()
		local nowTime = workspace:GetServerTimeNow()
		stepBeats(now)
		for _, cue in _dropCues do
			stepDropCue(cue, now, nowTime)
		end
		for index, cue in _swapCues do
			stepSwapCue(index, cue, now)
		end
	end
	pumpSettings()
end

return ClientState
