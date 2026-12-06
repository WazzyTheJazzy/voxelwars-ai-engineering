--!strict
-- MusicSync: the music and the beat's sound follow the server's beat clock (architecture.md
-- A:493-502; Risk Areas A:1312-1314). Audio runs on ClientState.rawBeatNow (the server clock): the
-- player's audio latency delays what they hear, the visuals wait for it (ClientState.beatNow), so the
-- two meet.
-- - Track start: on a new TrackStartTime it sets SoundService.DropMusic.SoundId from the row (a row
--   with soundId 0 stays silent), preloads it, and plays it from TimePosition audioOffset + (now -
--   TrackStartTime) once that is positive. Drift is checked every Sync.CheckSeconds: from
--   Sync.ResyncDriftSeconds it seeks, from Sync.NudgeDriftSeconds it nudges PlaybackSpeed by
--   Sync.NudgeSpeed until back in sync.
-- - BeatClick: plays on every beat while the beatClick setting is on, or by itself once the set has
--   gone Sync.LoadTimeoutSeconds without music it could play (a row whose music never loads keeps
--   it latched on).
-- - The count-in (reports/c2/roblox-architect-showtime.md FD3.8): on the last Showtime.CountInBeats
--   beats of every Gap (-3, -2, -1 on the coming track's clock) CountTick plays, and the BeatClick
--   too while it is wanted; a boss Gap keeps StageFx's BossToms on -2 and -1.
-- - Your drop and the headline drop: from Meter.RiserBeats (Headline.CountdownBeats) before the
--   downbeat BuildFilter ramps to Sync.FilterLowGainDb / FilterMidGainDb and Riser plays; Hush.Seconds
--   before it the music dips to Hush.MusicVolume over Hush.DimSeconds and HushKick plays; on the
--   downbeat the filter and volume restore and DropHit + CrowdRoar (+ PyroWhoosh with Pyro Cannons)
--   or HeadlineHit (+ StadiumRoar from the Stadium on) play.
-- - Volumes: music Audio.MusicVolumeSteps, BeatClick Audio.BeatClickVolume x the SFX step, CrowdBed
--   Audio.CrowdBedVolume x the crowdBedMult of the room on your stage x the SFX step x its
--   Audio.SfxShape volume (its id is Audio.Sfx.CrowdBed; 0 is silent). The room is your booth's
--   Backdrop VenueId, so a booked venue's bed comes in when its room lands at a track's end, not at
--   the booking (reviewer-1 #6); before your booth's backdrop is known, your profile's venue.
-- - The story (reports/c4/roblox-architect-story.md, run S6): while the story clock holds a scene
--   (SetState "Scene", SceneIndex > 0) DropMusic fades to 0 over Story.SceneMusicFadeSeconds and
--   stops (the song would otherwise play on past a cut to its TimeLength), and SoundService.StoryBed
--   (made here) loops the scene's bed track (Content.Tracks[bed]) at Story.SceneBedVolume x the music
--   step; a bed of "" is silence plus the crowd bed. While the Cold Open holds Showtime's stage the
--   music plays at Story.ColdOpenMusicVolume. SoundService.DropMusicPrefetch (made here, Volume 0)
--   preloads the next track's sound (NextTrackIndex) so the song after a Gap starts on time.
-- Reduced Motion changes no audio. Every Sound here is SoundService's, changed on this client only.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RhythmMath = require(ReplicatedStorage.Shared.RhythmMath)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type TrackRow = Content.Track
type CueInfo = ClientState.CueInfo
type Ramp = { from: number, to: number } -- server times

local Audio = Balance.Audio
local Sync = Balance.Sync
local Hush = Balance.Hush
local Keys = ClientState.SettingKeys

local MUSIC_NAME = "DropMusic"
local FILTER_NAME = "BuildFilter"
local CLICK_NAME = "BeatClick"
local BED_NAME = "CrowdBed"
local BED_KEY = "CrowdBed" -- the Audio.Sfx key holding the crowd bed's id
local BACKDROP_NAME = "Backdrop" -- your booth's room (StageService swaps it at a track's end)
local COUNT_TICK = "CountTick" -- the Audio.Sfx key of the count-in's tick
local ASSET_FORMAT = "rbxassetid://%d"
local SILENT = 0
local NEUTRAL_GAIN_DB = 0 -- an EqualizerSoundEffect gain that changes nothing
local ROAR_FROM_VENUE = "stadium" -- StadiumRoar layers on HeadlineHit from this venue on (rev 3 D4)
local PYRO_GEAR = "sparks" -- PyroWhoosh plays on your drop once you own the Pyro Cannons (rev 3 E4)
local STAGE_NONE = 0
local STAGE_RISER = 1
local STAGE_HUSH = 2
local STAGE_DROP = 3
local STORY_BED_NAME = "StoryBed"
local PREFETCH_NAME = "DropMusicPrefetch"
local COLD_OPEN = "ColdOpen" -- the Content.Moments row whose stage ducks the music

local Story = Balance.Story

local MusicSync = {}

local _music: Sound? = nil
local _filter: EqualizerSoundEffect? = nil
local _click: Sound? = nil
local _bed: Sound? = nil
local _musicBase = 1 -- DropMusic's authored Volume
local _trackKey = 0 -- the TrackStartTime whose music is set up
local _row: TrackRow? = nil
local _musicReady = false -- this track's music is loaded and playing
local _waitingSince = os.clock() -- since when the set has had no music it could play
local _autoClick = false -- latched on after Sync.LoadTimeoutSeconds without music
local _lastClickBeat: number? = nil
local _nextCheck = 0
local _calibrating = false
local _cueStages: { [string]: number } = {}
local _risers: { [string]: Ramp } = {}
local _hushes: { [string]: Ramp } = {}
local _stageWatch: RBXScriptConnection? = nil -- your booth's Backdrop swaps re-apply the bed
local _storyBed: Sound? = nil
local _prefetch: Sound? = nil
local _prefetchIndex = 0 -- the Content.Tracks index DropMusicPrefetch holds
local _sceneKey = -1 -- the SceneSerial whose fade runs (-1: no scene)
local _sceneAt = 0 -- os.clock that scene's fade began
local _bedIndex = 0 -- the Content.Tracks index StoryBed plays (0: none)
local _musicEnded = false -- a story scene's fade ended this track's song

local function stepVolume(steps: { number }, key: string): number
	return steps[ClientState.setting(key) + 1] or 0
end

-- The music's hush factor now: Hush.MusicVolume while a hush runs (eased in over Hush.DimSeconds).
local function hushFactor(now: number): number
	local factor = 1
	for _, ramp in _hushes do
		if now >= ramp.from and now < ramp.to then
			local alpha = math.clamp((now - ramp.from) / Hush.DimSeconds, 0, 1)
			factor = math.min(factor, 1 + (Hush.MusicVolume - 1) * alpha)
		end
	end
	return factor
end

-- The story's factor on the music now: the fade-out of a held scene (0 once it has run), the Cold
-- Open's duck, else 1.
local function storyFactor(): number
	if _sceneKey >= 0 then
		if Story.SceneMusicFadeSeconds <= 0 then
			return 0
		end
		return math.clamp(1 - (os.clock() - _sceneAt) / Story.SceneMusicFadeSeconds, 0, 1)
	end
	local showtime = ClientState.showtime()
	if showtime and showtime.id == COLD_OPEN then
		return Story.ColdOpenMusicVolume
	end
	return 1
end

local function applyMusicVolume(now: number)
	local music = _music
	if music == nil then
		return
	end
	if _calibrating then
		music.Volume = 0
		return
	end
	local factor = storyFactor()
	if factor <= 0 and _sceneKey >= 0 then
		-- the scene's fade has run: this track's song ends here, not at its TimeLength (and does
		-- not come back after the scene; the next track sets up its own)
		_musicEnded = true
		if music.IsPlaying then
			music:Stop()
		end
	end
	music.Volume = _musicBase
		* stepVolume(Audio.MusicVolumeSteps, Keys.MusicVolume)
		* hushFactor(now)
		* factor
end

-- The story clock's scene: its fade starts once per hold (SceneSerial), and its bed loops while
-- it holds; leaving the scene ends both (the next track's music sets itself up from its clock).
local function stepStory()
	local held = ClientState.inScene() and ClientState.sceneIndex() > 0
	local serial = if held then ClientState.sceneSerial() else -1
	if serial ~= _sceneKey then
		_sceneKey = serial
		_sceneAt = os.clock()
	end
	local bedIndex = 0
	if held then
		local scene = ClientState.sceneRow(ClientState.sceneIndex())
		if scene and scene.bed ~= "" then
			bedIndex = Content.TrackIndex[scene.bed] or 0
		end
	end
	local bed = _storyBed
	if bed == nil then
		return
	end
	if bedIndex ~= _bedIndex then
		_bedIndex = bedIndex
		bed:Stop()
		local row = Content.Tracks[bedIndex]
		if row and row.soundId ~= SILENT then
			bed.SoundId = string.format(ASSET_FORMAT, row.soundId)
			bed.Looped = true
			bed:Play()
		else
			bed.SoundId = ""
		end
	end
	if _bedIndex > 0 then
		bed.Volume = Story.SceneBedVolume * stepVolume(Audio.MusicVolumeSteps, Keys.MusicVolume)
	end
end

-- DropMusicPrefetch holds the next track's sound (NextTrackIndex), preloaded once per change.
local function stepPrefetch()
	local prefetch = _prefetch
	local index = ClientState.nextTrackIndex()
	if prefetch == nil or index == _prefetchIndex then
		return
	end
	_prefetchIndex = index
	local row = Content.Tracks[index]
	if row == nil or row.soundId == SILENT then
		prefetch.SoundId = ""
		return
	end
	prefetch.SoundId = string.format(ASSET_FORMAT, row.soundId)
	task.spawn(function()
		local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, { prefetch })
		if not ok then
			warn("MusicSync: the next track's preload failed: " .. tostring(err))
		end
	end)
end

-- BuildFilter: on while a riser runs, its cut growing from 0 dB to the Sync targets at the downbeat.
local function applyFilter(now: number)
	local filter = _filter
	if filter == nil then
		return
	end
	local progress = -1
	for _, ramp in _risers do
		if now >= ramp.from and now < ramp.to and ramp.to > ramp.from then
			progress = math.max(progress, (now - ramp.from) / (ramp.to - ramp.from))
		end
	end
	if progress < 0 then
		if filter.Enabled then
			filter.Enabled = false
		end
		return
	end
	filter.LowGain = NEUTRAL_GAIN_DB + (Sync.FilterLowGainDb - NEUTRAL_GAIN_DB) * progress
	filter.MidGain = NEUTRAL_GAIN_DB + (Sync.FilterMidGainDb - NEUTRAL_GAIN_DB) * progress
	filter.HighGain = NEUTRAL_GAIN_DB
	if not filter.Enabled then
		filter.Enabled = true
	end
end

-- The room on your stage: your booth's Backdrop VenueId (it changes when the swap lands, at a
-- track's end), else your venue (no booth or backdrop yet). A booking moves VenueIndex up to a song
-- earlier, so the bed follows the room, not the booking (reviewer-1 #6).
local function stageVenue(): Content.Venue
	local booth = ClientState.ownBooth()
	local backdrop = if booth then booth:FindFirstChild(BACKDROP_NAME) else nil
	local venueId = if backdrop then backdrop:GetAttribute(Content.Attributes.VenueId) else nil
	local row = if type(venueId) == "string" then Content.VenueById[venueId] else nil
	return row or ClientState.venueRow()
end

-- The crowd bed: looped while its Audio.Sfx id is real, at the level of the room on your stage.
local function applyBed()
	local bed = _bed
	if bed == nil then
		return
	end
	local contentId = Sfx.contentId(BED_KEY)
	if contentId == nil then
		if bed.IsPlaying then
			bed:Stop()
		end
		return
	end
	if bed.SoundId ~= contentId then
		bed.SoundId = contentId
	end
	bed.Looped = true
	bed.Volume = Audio.CrowdBedVolume
		* stageVenue().crowdBedMult
		* stepVolume(Audio.SfxVolumeSteps, Keys.SfxVolume)
		* Sfx.shapeVolume(BED_KEY)
	if not bed.IsPlaying then
		bed:Play()
	end
end

-- Your booth (again): the bed is re-applied whenever its Backdrop is replaced (the swap lands).
local function watchStage()
	local watch = _stageWatch
	if watch then
		watch:Disconnect()
		_stageWatch = nil
	end
	local booth = ClientState.ownBooth()
	if booth then
		_stageWatch = booth.ChildAdded:Connect(function(child: Instance)
			if child.Name == BACKDROP_NAME then
				applyBed()
			end
		end)
	end
	applyBed()
end

local function playClick()
	local click = _click
	if click == nil then
		return
	end
	click.Volume = Audio.BeatClickVolume * stepVolume(Audio.SfxVolumeSteps, Keys.SfxVolume)
	click.TimePosition = 0
	click:Play()
end

-- A new track's clock: set its music up (or leave a silent row silent).
local function setUpTrack()
	local key = ClientState.trackStart()
	if key == _trackKey then
		return
	end
	_trackKey = key
	_row = ClientState.trackRow()
	_lastClickBeat = nil
	_musicEnded = false
	table.clear(_cueStages)
	table.clear(_risers)
	table.clear(_hushes)
	local music = _music
	if music == nil then
		return
	end
	local wasReady = _musicReady
	_musicReady = false
	music:Stop()
	music.PlaybackSpeed = 1
	local row = _row
	if row == nil or row.soundId == SILENT then
		music.SoundId = ""
		return -- a silent row: the beat clock and the BeatClick carry the track
	end
	if wasReady then
		_waitingSince = os.clock() -- a new load after music played gets its own timeout
	end
	music.SoundId = string.format(ASSET_FORMAT, row.soundId)
	task.spawn(function()
		local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, { music })
		if not ok then
			warn("MusicSync: music preload failed: " .. tostring(err))
		end
	end)
end

-- Starts the music once it is loaded and the count-in is over, then keeps it on the clock.
local function stepMusic(now: number)
	local music = _music
	local row = _row
	if music == nil or row == nil or row.soundId == SILENT or _musicEnded then
		_musicReady = false
		return
	end
	local expected = row.audioOffset + (now - _trackKey)
	if expected < 0 or not music.IsLoaded then
		return
	end
	if music.TimeLength > 0 and expected >= music.TimeLength then
		if music.IsPlaying then
			music:Stop()
		end
		return
	end
	if not music.IsPlaying then
		music.PlaybackSpeed = 1
		music.TimePosition = expected
		music:Play()
		_musicReady = true
		_nextCheck = os.clock() + Sync.CheckSeconds
		return
	end
	_musicReady = true
	if os.clock() < _nextCheck then
		return
	end
	_nextCheck = os.clock() + Sync.CheckSeconds
	local drift = music.TimePosition - expected
	local size = math.abs(drift)
	if size >= Sync.ResyncDriftSeconds then
		music.TimePosition = expected
		music.PlaybackSpeed = 1
	elseif size >= Sync.NudgeDriftSeconds then
		music.PlaybackSpeed = 1 - math.sign(drift) * Sync.NudgeSpeed
	else
		music.PlaybackSpeed = 1
	end
end

-- The BeatClick plays: the setting is on, or the set has gone LoadTimeoutSeconds without music.
local function clickWanted(): boolean
	if _calibrating then
		return false
	end
	if ClientState.toggle(Keys.BeatClick) then
		return true
	end
	if _musicReady then
		_autoClick = false
		_waitingSince = os.clock()
		return false
	end
	if not _autoClick and os.clock() - _waitingSince >= Sync.LoadTimeoutSeconds then
		_autoClick = true
	end
	return _autoClick
end

-- The beat's sounds on the server clock: the BeatClick on beats 0..length - 1 while it is wanted,
-- and on the count-in's beats -CountInBeats..-1 CountTick as well.
local function stepClicks(raw: number)
	local k = math.floor(raw)
	if k < -Balance.Showtime.CountInBeats or k >= ClientState.lengthBeats() then
		return
	end
	local last = _lastClickBeat
	if last ~= nil and k <= last then
		return
	end
	_lastClickBeat = k
	local late = (raw - k) * ClientState.period()
	-- A sound more than the resync drift late is skipped (a hitch): better none than off-beat.
	if late > Sync.ResyncDriftSeconds then
		return
	end
	if k < 0 and not _calibrating then
		Sfx.play(COUNT_TICK, { noJitter = true })
	end
	if clickWanted() then
		playClick()
	end
end

local function downbeatSounds(headline: boolean)
	if headline then
		Sfx.play("HeadlineHit")
		local roarFrom = Content.VenueIndex[ROAR_FROM_VENUE]
		if roarFrom and ClientState.venue() >= roarFrom then
			Sfx.play("StadiumRoar")
		end
		return
	end
	Sfx.play("DropHit")
	Sfx.play("CrowdRoar")
	if ClientState.gearLevel(PYRO_GEAR) >= 1 then
		Sfx.play("PyroWhoosh")
	end
end

-- The riser, the hush and the downbeat of one drop, on the server clock.
local function stepCue(info: CueInfo?, headline: boolean, now: number, raw: number)
	if info == nil or not info.current then
		return
	end
	local stage = _cueStages[info.id]
	if stage == nil then
		stage = if info.late or raw >= info.endBeat then STAGE_DROP else STAGE_NONE
	end
	local start = info.startBeat
	local downbeat = RhythmMath.beatTime(ClientState.trackStart(), ClientState.bpm(), start)
	local lead = if headline then Balance.Headline.CountdownBeats else Balance.Meter.RiserBeats
	if stage < STAGE_RISER and raw >= start - lead and raw < start then
		stage = STAGE_RISER
		_risers[info.id] = { from = now, to = downbeat }
		Sfx.play("Riser")
	end
	if stage < STAGE_HUSH and now >= downbeat - Hush.Seconds and raw < start then
		stage = STAGE_HUSH
		_hushes[info.id] = { from = now, to = downbeat }
		Sfx.play("HushKick")
	end
	if stage < STAGE_DROP and raw >= start then
		stage = STAGE_DROP
		_risers[info.id] = nil
		_hushes[info.id] = nil
		downbeatSounds(headline)
	end
	_cueStages[info.id] = stage
end

-- The set's music is loaded and playing now.
function MusicSync.musicReady(): boolean
	return _musicReady
end

-- The BeatClick is ticking on the beat now (the setting, or no music).
function MusicSync.clicking(): boolean
	return not _calibrating and (ClientState.toggle(Keys.BeatClick) or _autoClick)
end

-- One BeatClick now (Panels' calibration metronome plays it at Calibration.Bpm).
function MusicSync.playClick()
	playClick()
end

-- Panels while calibrating: the set's music and clicks go quiet, so only the metronome is heard.
function MusicSync.setCalibrating(on: boolean)
	_calibrating = on
end

function MusicSync.init(_context: ClientState.Context)
	local music = SoundService:FindFirstChild(MUSIC_NAME)
	if music and music:IsA("Sound") then
		_music = music
		_musicBase = music.Volume
		music.Looped = false
		local filter = music:FindFirstChild(FILTER_NAME)
		if filter and filter:IsA("EqualizerSoundEffect") then
			_filter = filter
			filter.Enabled = false
		end
	else
		warn("MusicSync: SoundService.DropMusic is missing; the set runs on the BeatClick")
	end
	local click = SoundService:FindFirstChild(CLICK_NAME)
	if click and click:IsA("Sound") then
		_click = click
		click.SoundId = Audio.BeatClickContent
		click.Looped = false
	else
		warn("MusicSync: SoundService.BeatClick is missing; the beat has no sound")
	end
	local bed = SoundService:FindFirstChild(BED_NAME)
	if bed and bed:IsA("Sound") then
		_bed = bed
	end
	-- the story's two client-local sounds (in no SoundGroup: the music step scales them here)
	for _, name in { STORY_BED_NAME, PREFETCH_NAME } do
		local old = SoundService:FindFirstChild(name)
		if old then
			old:Destroy()
		end
		local sound = Instance.new("Sound")
		sound.Name = name
		sound.Volume = 0
		sound.Looped = name == STORY_BED_NAME
		sound.Parent = SoundService
		if name == STORY_BED_NAME then
			_storyBed = sound
		else
			_prefetch = sound
		end
	end
	_waitingSince = os.clock()
	applyBed()
	ClientState.Setting:Connect(function(key: string)
		if key == Keys.SfxVolume then
			applyBed()
		end
	end)
	ClientState.OwnBooth:Connect(watchStage)
	watchStage()
end

-- Every frame (DropClient; Heartbeat while rendering stalls).
function MusicSync.onRender(_dt: number)
	stepStory()
	stepPrefetch()
	if not ClientState.hasClock() then
		return
	end
	setUpTrack()
	local now = workspace:GetServerTimeNow()
	local raw = ClientState.rawBeatNow()
	stepMusic(now)
	stepClicks(raw)
	local own = ClientState.boothIndex()
	if own > 0 then
		stepCue(ClientState.dropCue(own), false, now, raw)
	end
	stepCue(ClientState.headlineCue(), true, now, raw)
	applyFilter(now)
	applyMusicVolume(now)
end

return MusicSync
