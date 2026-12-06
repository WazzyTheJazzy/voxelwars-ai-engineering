--!strict
--[[
	AudioMusic (client)
	===================
	Music and the hub's two beds. Required only with Theme.Polish.Enabled. Music never loops: a library cue ends, rests a
	random time under whatever else is playing, then starts again. The player's Mode attribute says which track: none is
	the hub, any mode is the match track, Training included.

	Every change of track takes a new token. A rest belongs to the token it was taken under, so a mode change during a rest
	cannot start the wrong track, or a second one. Victory and Defeat fade the match track out; it stays out until the mode
	changes. The chest cutscene ducks the Music group through AudioMix, which keeps a mute on top of it.

	API: Init(), SetHeld(on) (the sound board, so an audition is heard alone), Debug().
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))

local player = Players.LocalPlayer
local MUSIC = (Config.Audio :: { [string]: any }).Music
local LIMITS = (Config.Audio :: { [string]: any }).Limits
local CUTSCENE_ATTRIBUTE = Config.Anim.Polish.CutsceneAttribute
local MODE_ATTRIBUTE = "Mode"
local HUB, MATCH, BED = "Hub", "Match", "Bed"

type Track = { Kind: string, Key: string, Volume: number, Sound: Sound, Started: number }
type Rest = { Token: number, Track: Track, At: number }

local AudioMusic = {}

local tracks: { [string]: Track } = {}
local beds: { Track } = {}
local desired: string? = nil
local token = 0
local rest: Rest? = nil
local hold = 1
local random = Random.new()
local initialized = false
local playStarts = 0

local function newTrack(kind: string, key: string): Track
	local sound = AudioMix.NewLong(key, AudioMix.VoiceFolder())
	local volume = sound.Volume
	sound.Volume = 0
	sound.Looped = kind == BED -- a cue has an ending, and it rests: only a bed runs round
	return { Kind = kind, Key = key, Volume = volume, Sound = sound, Started = 0 }
end

-- From silence, or back up from a fade that has not finished.
local function fadeIn(track: Track, seconds: number)
	local sound = track.Sound
	if not sound.IsPlaying then
		sound.TimePosition = 0
		sound:Play()
		playStarts += 1
	end
	track.Started = os.clock()
	AudioMix.Fade(sound, track.Volume * hold, seconds)
end

local function fadeOut(track: Track, seconds: number)
	local sound = track.Sound
	AudioMix.Fade(sound, 0, seconds, function()
		sound:Stop()
	end)
end

local function want(kind: string?, seconds: number)
	if desired == kind then
		return
	end
	desired = kind
	token += 1
	if not AudioMix.Broken("RestNoToken") then
		rest = nil
	end
	AudioMix.RefreshGroups()
	for name, track in tracks do
		if name == kind then
			fadeIn(track, seconds)
		else
			fadeOut(track, seconds)
		end
	end
	for _, bed in beds do
		if kind == HUB then
			fadeIn(bed, seconds)
		else
			fadeOut(bed, seconds)
		end
	end
end

local function applyMode()
	want(if player:GetAttribute(MODE_ATTRIBUTE) ~= nil then MATCH else HUB, MUSIC.CrossfadeSeconds)
end

local function step()
	local now = os.clock()
	local track = if desired then tracks[desired] else nil
	if
		track
		and not rest
		and track.Sound.IsLoaded
		and not track.Sound.IsPlaying
		and now - track.Started > LIMITS.StartGraceSeconds
	then
		-- The cue has ended. It rests, and the rest is this token's.
		rest = {
			Token = token,
			Track = track,
			At = now + random:NextNumber(MUSIC.RestMin, MUSIC.RestMax),
		}
		AudioMix.RefreshGroups()
	end
	local waiting = rest
	if waiting and now >= waiting.At then
		rest = nil
		if waiting.Token == token or AudioMix.Broken("RestNoToken") then
			fadeIn(waiting.Track, 0)
			AudioMix.RefreshGroups()
		end
	end
end

-- The sound board's auditions are heard without the game's own music under them.
function AudioMusic.SetHeld(on: boolean)
	hold = if on then 0 else 1
	local function refresh(track: Track)
		local sound = track.Sound
		if
			sound.IsPlaying and (track.Kind == desired or (track.Kind == BED and desired == HUB))
		then
			AudioMix.Fade(sound, track.Volume * hold, MUSIC.HoldFadeSeconds)
		end
	end
	for _, track in tracks do
		refresh(track)
	end
	for _, bed in beds do
		refresh(bed)
	end
end

function AudioMusic.Init()
	if initialized then
		return
	end
	initialized = true
	tracks[HUB] = newTrack(HUB, MUSIC.Hub)
	tracks[MATCH] = newTrack(MATCH, MUSIC.Match)
	for _, key in MUSIC.Beds do
		table.insert(beds, newTrack(BED, key))
	end
	AudioMix.Watch(MUSIC.EndRows, function()
		want(nil, MUSIC.EndFadeSeconds)
	end)
	player:GetAttributeChangedSignal(MODE_ATTRIBUTE):Connect(applyMode)
	player:GetAttributeChangedSignal(CUTSCENE_ATTRIBUTE):Connect(function()
		local hidden = player:GetAttribute(CUTSCENE_ATTRIBUTE) == true
		AudioMix.Duck(if hidden then MUSIC.DuckLevel else 1, MUSIC.DuckFadeSeconds)
	end)
	RunService.Heartbeat:Connect(AudioMix.Timed("Music", step))
	applyMode()
end

-- ─── Studio ────────────────────────────────────────────────────────────────

-- As a mode change would. Studio's checks: twenty real matches in a row would prove the same thing slower.
function AudioMusic._Want(kind: string?)
	assert(RunService:IsStudio(), "AudioMusic._Want is Studio only")
	want(kind, MUSIC.CrossfadeSeconds)
end

-- Runs a cue to its last moment, so a check need not wait out a track.
function AudioMusic._EndCue(secondsLeft: number): boolean
	assert(RunService:IsStudio(), "AudioMusic._EndCue is Studio only")
	local track = if desired then tracks[desired] else nil
	if not track or track.Sound.TimeLength <= 0 then
		return false
	end
	track.Sound.TimePosition = track.Sound.TimeLength - secondsLeft
	return true
end

-- Brings a rest's end closer, so a check need not wait out a rest.
function AudioMusic._EndRest(secondsLeft: number): boolean
	assert(RunService:IsStudio(), "AudioMusic._EndRest is Studio only")
	if rest then
		rest.At = os.clock() + secondsLeft
		return true
	end
	return false
end

function AudioMusic.Debug(): { [string]: any }
	local playing: { string } = {}
	local volumes: { [string]: number } = {}
	for _, track in tracks do
		if track.Sound.IsPlaying then
			table.insert(playing, track.Key)
		end
		volumes[track.Key] = track.Sound.Volume
	end
	local bedsOn: { string } = {}
	for _, bed in beds do
		if bed.Sound.IsPlaying then
			table.insert(bedsOn, bed.Key)
		end
		volumes[bed.Key] = bed.Sound.Volume
	end
	local waiting = rest
	return {
		desired = desired,
		token = token,
		playing = playing,
		beds = bedsOn,
		volumes = volumes,
		resting = waiting ~= nil,
		restLeft = if waiting then waiting.At - os.clock() else nil,
		held = hold == 0,
		starts = playStarts,
	}
end

return AudioMusic
