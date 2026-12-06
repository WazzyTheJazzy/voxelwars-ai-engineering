--!strict
--[[
	AudioMix (client)
	=================
	Every sound on the polish path plays through here (ui/CONTRACT-polish.md). Required only with Theme.Polish.Enabled;
	with it off, Sfx plays as it always has and this module never loads.

	The four SoundGroups, a small pool of voices, the limits and the mute. A voice is a Sound played with Sound:Play in its
	row's group. 2D voices sit under SoundService.AudioVoices, 3D ones on an Attachment under Terrain, moved to the point
	they sound from.

	Limits: a row's Gap per source. A 3D row past its RollMax does not start. At most Limits.StepVoices 3D steps, and at
	most Limits.MaxVoices of everything together: past either, the farthest 3D voice goes, or the new one if it is farther
	still. Own 2D sounds are never taken for a 3D one.

	Mute and duck live on the groups, never on a voice, so a crossfade, a duck or a rest cannot undo them.

	API: Play(key, options) -> Handle?, Stop(handle, seconds?), FadeOutRows(keys, seconds), ClickLater(), Preload(),
	Fade(sound, to, seconds, done?), NewLong(key, parent, id?) for music and loops, Group(name), SetMuted(name, on),
	IsMuted(name), Duck(level, seconds), RefreshGroups(), Row(key), Has(key), Watch(keys, fn), Listener(), Debug(), Log().
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))

local AUDIO = Config.Audio :: { [string]: any }
local LIMITS = AUDIO.Limits
local CLICK = AUDIO.Click
local IS_STUDIO = Config.IsStudio
local VOICES_FOLDER = "AudioVoices"
local HOLDERS_FOLDER = "AudioHolders"
local VOICE_3D_NAME = "AudioVoice3D_"
local GLOBAL_SOURCE = "global"
local DUCK_GROUP = "Music"
local IDLE_GROUP = "Sfx" -- a voice no row has used yet; a row sets its own

export type Row = {
	Id: string,
	Volume: number,
	Speed: number,
	Group: string,
	Space: string,
	Gap: number,
	RollMin: number?,
	RollMax: number?,
	Loop: boolean?,
	Self2D: boolean?,
	Jitter: number?,
	StopAfter: number?,
	Step: boolean?,
}

export type Options = {
	Source: any?, -- what the row's Gap counts by: a character, usually
	Position: Vector3?, -- where a 3D row sounds from
	Self: boolean?, -- the local player's own use, which a Self2D row plays 2D
	Scale: number?, -- on the row's Volume
}

type Voice = {
	Sound: Sound,
	Anchor: Attachment?,
	Key: string?,
	Token: number,
	Started: number,
	Position: Vector3?,
	Step: boolean,
	FadeAt: number?,
}

export type Handle = { Voice: any, Token: number }

type Fade = {
	From: number,
	To: number,
	Start: number,
	Seconds: number,
	Done: (() -> ())?,
}

local AudioMix = {}

local rows: { [string]: Row } = {}
for key, row in AUDIO.Rows do
	rows[key] = row :: any
end
for key, old in Config.Meta.Audio do
	if not rows[key] then
		rows[key] = {
			Id = old.Id,
			Volume = old.Volume,
			Speed = old.Speed,
			Group = AUDIO.ExistingGroups[key] or AUDIO.ExistingGroupDefault,
			Space = "2D",
			Gap = 0,
		}
	end
end

local groups: { [string]: SoundGroup } = {}
local muted: { [string]: boolean } = {}
local duck = 1
local duckFrom, duckTo, duckStart, duckSeconds = 1, 1, 0, 0
local broken: { [string]: boolean } = {}
local voices2D: { Voice } = {}
local voices3D: { Voice } = {}
local fades: { [Sound]: Fade } = {}
local longs: { [Sound]: boolean } = {}
local gaps: { [any]: { [string]: number } } = setmetatable({}, { __mode = "k" }) :: any
local watchers: { [string]: { (string) -> () } } = {}
local random = Random.new()
local frame = 0
local answeredFrame = -1 -- the frame some row last answered a press in
local log: { { [string]: any } } = {}
local counts = { started = 0, gapped = 0, far = 0, full = 0, stolen = 0, peak = 0 }
local paused = false -- a check's control, for what the audio costs
local spent: { [string]: number } = {}
local spentFrames = 0

local folder = Instance.new("Folder")
folder.Name = VOICES_FOLDER
folder.Parent = SoundService

for name, level in AUDIO.Groups do
	local group = Instance.new("SoundGroup")
	group.Name = name
	group.Volume = level
	group.Parent = SoundService
	groups[name] = group
	muted[name] = false
end

local function applyGroup(name: string)
	local group = groups[name]
	local level = AUDIO.Groups[name]
	if name == DUCK_GROUP then
		level *= duck
	end
	if muted[name] and not broken.ForgetMute then
		level = 0
	end
	group.Volume = level
end

-- ─── Voices ────────────────────────────────────────────────────────────────

local function newVoice2D(index: number): Voice
	local sound = Instance.new("Sound")
	sound.Name = "Voice2D_" .. index
	sound.SoundGroup = groups[IDLE_GROUP]
	sound.Parent = folder
	return {
		Sound = sound,
		Anchor = nil,
		Key = nil,
		Token = 0,
		Started = 0,
		Position = nil,
		Step = false,
		FadeAt = nil,
	}
end

local function newVoice3D(index: number): Voice
	local anchor = Instance.new("Attachment")
	anchor.Name = VOICE_3D_NAME .. index
	local sound = Instance.new("Sound")
	sound.Name = "Voice"
	sound.SoundGroup = groups[IDLE_GROUP]
	sound.Parent = anchor
	anchor.Parent = workspace.Terrain
	return {
		Sound = sound,
		Anchor = anchor,
		Key = nil,
		Token = 0,
		Started = 0,
		Position = nil,
		Step = false,
		FadeAt = nil,
	}
end

for index = 1, LIMITS.Voices2D do
	voices2D[index] = newVoice2D(index)
end
for index = 1, LIMITS.Voices3D do
	voices3D[index] = newVoice3D(index)
end

local function release(voice: Voice)
	voice.Key = nil
	voice.Token += 1
	voice.Step = false
	voice.FadeAt = nil
	voice.Position = nil
	fades[voice.Sound] = nil
	voice.Sound:Stop()
end

-- Where this client hears from: the engine's listener is the camera.
function AudioMix.Listener(): Vector3
	local camera = workspace.CurrentCamera
	return if camera then camera.CFrame.Position else Vector3.zero
end

local function activeCount(): number
	local count = 0
	for _, voice in voices2D do
		if voice.Key then
			count += 1
		end
	end
	for _, voice in voices3D do
		if voice.Key then
			count += 1
		end
	end
	for sound in longs do
		if sound.IsPlaying then
			count += 1
		end
	end
	return count
end

-- The 3D voice farthest from the listener, or nil. stepOnly: among steps.
local function farthest(listener: Vector3, stepOnly: boolean): (Voice?, number)
	local best: Voice? = nil
	local bestDistance = -1
	for _, voice in voices3D do
		local position = voice.Position
		if voice.Key and position and (voice.Step or not stepOnly) then
			local distance = (position - listener).Magnitude
			if distance > bestDistance then
				best, bestDistance = voice, distance
			end
		end
	end
	return best, bestDistance
end

local function oldest2D(): Voice?
	local best: Voice? = nil
	for _, voice in voices2D do
		if voice.Key and (not best or voice.Started < best.Started) then
			best = voice
		end
	end
	return best
end

-- A free voice, the one already holding this sound if there is one: changing SoundId is the slow part.
local function freeVoice(pool: { Voice }, id: string): Voice?
	local free: Voice? = nil
	for _, voice in pool do
		if not voice.Key then
			if voice.Sound.SoundId == id then
				return voice
			end
			free = free or voice
		end
	end
	return free
end

local function steal(voice: Voice)
	counts.stolen += 1
	release(voice)
end

-- A voice for this row, or nil if the row should not start. distance is nil for 2D.
local function takeVoice(row: Row, distance: number?, listener: Vector3): Voice?
	if distance then
		if row.Step and not broken.NoStepLimit then
			local steps = 0
			for _, voice in voices3D do
				if voice.Key and voice.Step then
					steps += 1
				end
			end
			if steps >= LIMITS.StepVoices then
				local far, farDistance = farthest(listener, true)
				if not far or farDistance <= distance then
					return nil
				end
				steal(far)
			end
		end
		if activeCount() >= LIMITS.MaxVoices and not broken.NoCap then
			local far, farDistance = farthest(listener, false)
			if not far or farDistance <= distance then
				return nil
			end
			steal(far)
		end
		local voice = freeVoice(voices3D, row.Id)
		if voice then
			return voice
		end
		local far, farDistance = farthest(listener, false)
		if not far or farDistance <= distance then
			return nil
		end
		steal(far)
		return far
	end
	if activeCount() >= LIMITS.MaxVoices and not broken.NoCap then
		local far = farthest(listener, false)
		if far then
			steal(far)
		else
			local old = oldest2D()
			if old then
				steal(old)
			end
		end
	end
	local voice = freeVoice(voices2D, row.Id)
	if voice then
		return voice
	end
	local old = oldest2D()
	if old then
		steal(old)
	end
	return old
end

local function record(
	key: string,
	what: string,
	distance: number?,
	options: Options?,
	extra: number?
)
	if not IS_STUDIO then
		return
	end
	local source = options and options.Source
	table.insert(log, {
		Key = key,
		What = what,
		At = os.clock(),
		Distance = distance,
		Source = if typeof(source) == "Instance" then source.Name else nil,
		Value = extra,
		Frame = frame,
	})
	if #log > LIMITS.LogMax then
		table.remove(log, 1)
	end
end

-- Puts a row's sound and settings on a Sound. id: audition another sound in this row's place.
function AudioMix.ApplyRow(sound: Sound, key: string, id: string?)
	local row = rows[key]
	local wanted = id or row.Id
	if sound.SoundId ~= wanted then
		sound.SoundId = wanted
	end
	sound.Volume = row.Volume
	sound.PlaybackSpeed = row.Speed
	sound.SoundGroup = groups[row.Group]
	if row.RollMax then
		sound.RollOffMode = Enum.RollOffMode.InverseTapered
		sound.RollOffMinDistance = row.RollMin or 0
		sound.RollOffMaxDistance = row.RollMax
	end
end

-- Plays a row. Returns a handle while it sounds, or nil if it did not start.
function AudioMix.Play(key: string, options: Options?): Handle?
	local row = rows[key]
	if not row then
		return nil
	end
	local now = os.clock()
	local source = options and options.Source or GLOBAL_SOURCE
	local own = options ~= nil and options.Self == true
	-- A press answers through Sfx.Play, with no options. A step or a hit that happens to land in this frame is no answer.
	if key ~= CLICK.Hover and (not options or broken.ClickAnyRow) then
		answeredFrame = frame
	end
	if row.Gap > 0 and not broken.NoGap then
		local lastBySource = gaps[source]
		local last = lastBySource and lastBySource[key]
		if last and now - last < row.Gap then
			counts.gapped += 1
			record(key, "gapped", nil, options)
			return nil
		end
	end
	local twoD = row.Space ~= "3D" or (own and row.Self2D == true)
	local position = options and options.Position
	if not twoD and not position then
		return nil
	end
	local listener = AudioMix.Listener()
	local distance: number? = nil
	if not twoD then
		distance = ((position :: Vector3) - listener).Magnitude
		if distance > (row.RollMax or math.huge) and not broken.NoFar then
			counts.far += 1
			record(key, "far", distance, options)
			return nil
		end
	end
	local voice = takeVoice(row, distance, listener)
	if not voice then
		counts.full += 1
		record(key, "full", distance, options)
		return nil
	end
	local sound = voice.Sound
	AudioMix.ApplyRow(sound, key)
	sound.Volume = row.Volume * (options and options.Scale or 1)
	local jitter = row.Jitter
	local speed = if jitter then row.Speed * (1 + random:NextNumber(-jitter, jitter)) else row.Speed
	sound.PlaybackSpeed = speed
	sound.Looped = false
	sound.TimePosition = 0
	local anchor = voice.Anchor
	if anchor and position then
		anchor.WorldPosition = position
	end
	voice.Key = key
	voice.Started = now
	voice.Position = if twoD then nil else position
	voice.Step = row.Step == true and not twoD
	voice.FadeAt = if row.StopAfter then now + row.StopAfter / speed else nil
	sound:Play()
	if row.Gap > 0 then
		local bySource = gaps[source]
		if not bySource then
			bySource = {}
			gaps[source] = bySource
		end
		bySource[key] = now
	end
	counts.started += 1
	record(key, if twoD then "2D" else "3D", distance, options, sound.Volume)
	local peak = activeCount()
	if peak > counts.peak then
		counts.peak = peak
	end
	local listeners = watchers[key]
	if listeners then
		for _, fn in listeners do
			fn(key)
		end
	end
	return { Voice = voice, Token = voice.Token }
end

function AudioMix.Has(key: string): boolean
	return rows[key] ~= nil
end

function AudioMix.Row(key: string): Row?
	return rows[key]
end

function AudioMix.AllRows(): { [string]: Row }
	return rows
end

-- Runs fn when any of these rows starts.
function AudioMix.Watch(keys: { [string]: boolean }, fn: (string) -> ())
	for key in keys do
		local list = watchers[key]
		if not list then
			list = {}
			watchers[key] = list
		end
		table.insert(list, fn)
	end
end

-- A Heartbeat body. In Studio it can be paused and its time is counted, for what the audio costs; live it is only fn.
function AudioMix.Timed<A...>(name: string, fn: (A...) -> ()): (A...) -> ()
	if not IS_STUDIO then
		return fn
	end
	return function(...: A...)
		if paused then
			return
		end
		local started = os.clock()
		fn(...)
		spent[name] = (spent[name] or 0) + os.clock() - started
	end
end

-- ─── Fades ─────────────────────────────────────────────────────────────────

-- Moves a Sound's Volume to `to` over `seconds`. A new fade on the same Sound replaces the old one and its done.
function AudioMix.Fade(sound: Sound, to: number, seconds: number, done: (() -> ())?)
	if seconds <= 0 then
		fades[sound] = nil
		sound.Volume = to
		if done then
			done()
		end
		return
	end
	fades[sound] =
		{ From = sound.Volume, To = to, Start = os.clock(), Seconds = seconds, Done = done }
end

local function fadeRelease(voice: Voice, seconds: number)
	local token = voice.Token
	AudioMix.Fade(voice.Sound, 0, seconds, function()
		if voice.Token == token then
			release(voice)
		end
	end)
end

-- Ends a sound a handle still owns.
function AudioMix.Stop(handle: Handle?, seconds: number?)
	if not handle then
		return
	end
	local voice = handle.Voice :: Voice
	if voice.Token == handle.Token and voice.Key then
		voice.FadeAt = nil
		fadeRelease(voice, seconds or LIMITS.CancelFadeSeconds)
	end
end

-- Fades rows out over seconds and stops them, or stops them at once when seconds is 0.
function AudioMix.FadeOutRows(keys: { string }, seconds: number)
	local set: { [string]: boolean } = {}
	for _, key in keys do
		set[key] = true
	end
	for _, pool in { voices2D, voices3D } do
		for _, voice in pool do
			local key = voice.Key
			if key and set[key] then
				if seconds <= 0 then
					release(voice)
				else
					voice.FadeAt = nil
					fadeRelease(voice, seconds)
				end
			end
		end
	end
end

-- A press on a button with no sound of its own: UiClick, unless some row answered it in this frame. Called from the
-- press itself, whichever order its handlers run in, so it looks after they have all run.
function AudioMix.ClickLater()
	task.defer(function()
		if answeredFrame ~= frame then
			AudioMix.Play(CLICK.Row)
		end
	end)
end

-- A long Sound in a row's group that its owner plays and stops: music, a bed, a placed loop or an audition. Counted against
-- the cap for as long as it plays, and never taken for another sound. Destroying it ends the count.
function AudioMix.NewLong(key: string, parent: Instance, id: string?): Sound
	local sound = Instance.new("Sound")
	sound.Name = key
	AudioMix.ApplyRow(sound, key, id)
	sound.Looped = rows[key].Loop == true
	sound.Parent = parent
	longs[sound] = true
	sound.Destroying:Once(function()
		longs[sound] = nil
		fades[sound] = nil
	end)
	return sound
end

function AudioMix.VoiceFolder(): Folder
	return folder
end

-- ─── Groups ────────────────────────────────────────────────────────────────

function AudioMix.Group(name: string): SoundGroup
	return groups[name]
end

function AudioMix.SetMuted(name: string, on: boolean)
	muted[name] = on
	applyGroup(name)
end

function AudioMix.IsMuted(name: string): boolean
	return muted[name] == true
end

-- Every group's level again. A crossfade and a rest call this, so a control can prove that nothing they do undoes a mute.
function AudioMix.RefreshGroups()
	for name in groups do
		applyGroup(name)
	end
end

-- The Music group's duck: level is a share of its normal level.
function AudioMix.Duck(level: number, seconds: number)
	duckFrom, duckTo, duckStart, duckSeconds = duck, level, os.clock(), seconds
	if seconds <= 0 then
		duck = level
		applyGroup(DUCK_GROUP)
	end
end

-- ─── Preload ───────────────────────────────────────────────────────────────

-- Yields until the rows have loaded; call it with task.spawn. A failed load is harmless. Loops stay out: music and beds
-- are long and start when they are needed.
function AudioMix.Preload()
	local holders = Instance.new("Folder")
	holders.Name = HOLDERS_FOLDER
	local list: { Instance } = {}
	local seen: { [string]: boolean } = {}
	for key, row in rows do
		if not row.Loop and not seen[row.Id] then
			seen[row.Id] = true
			local holder = Instance.new("Sound")
			holder.Name = key
			holder.SoundId = row.Id
			holder.SoundGroup = groups[row.Group]
			holder.Parent = holders
			table.insert(list, holder)
		end
	end
	holders.Parent = SoundService
	pcall(ContentProvider.PreloadAsync, ContentProvider, list)
end

-- ─── The sweep ─────────────────────────────────────────────────────────────

local function sweepVoices(pool: { Voice }, now: number)
	for _, voice in pool do
		if voice.Key then
			local sound = voice.Sound
			local fadeAt = voice.FadeAt
			if fadeAt and now >= fadeAt then
				voice.FadeAt = nil
				fadeRelease(voice, LIMITS.StopFadeSeconds)
			else
				local age = now - voice.Started
				if
					(age > LIMITS.StartGraceSeconds and sound.IsLoaded and not sound.IsPlaying)
					or (age > LIMITS.LoadWaitSeconds and not sound.IsLoaded)
				then
					release(voice)
				end
			end
		end
	end
end

RunService.Heartbeat:Connect(AudioMix.Timed("Mix", function()
	frame += 1
	spentFrames += 1
	local now = os.clock()
	for sound, fade in fades do
		local t = math.clamp((now - fade.Start) / fade.Seconds, 0, 1)
		sound.Volume = fade.From + (fade.To - fade.From) * t
		if t >= 1 then
			fades[sound] = nil
			if fade.Done then
				fade.Done()
			end
		end
	end
	sweepVoices(voices2D, now)
	sweepVoices(voices3D, now)
	if duck ~= duckTo and duckSeconds > 0 then
		local t = math.clamp((now - duckStart) / duckSeconds, 0, 1)
		duck = if t >= 1 and not broken.DuckInexact
			then duckTo
			else duckFrom + (duckTo - duckFrom) * t
		applyGroup(DUCK_GROUP)
	end
end))

-- ─── Studio ────────────────────────────────────────────────────────────────

-- A check's control: one rule off.
function AudioMix._Break(name: string, on: boolean)
	assert(RunService:IsStudio(), "AudioMix._Break is Studio only")
	broken[name] = if on then true else nil
	AudioMix.RefreshGroups()
end

function AudioMix.Broken(name: string): boolean
	return broken[name] == true
end

-- What played, oldest first, and clears it when asked.
function AudioMix.Log(clear: boolean?): { { [string]: any } }
	local copy = log
	if clear then
		log = {}
	end
	return copy
end

function AudioMix.Debug(): { [string]: any }
	local playing2D, playing3D, steps = 0, 0, 0
	local keys: { [string]: number } = {}
	for _, voice in voices2D do
		local key = voice.Key
		if key then
			playing2D += 1
			keys[key] = (keys[key] or 0) + 1
		end
	end
	for _, voice in voices3D do
		local key = voice.Key
		if key then
			playing3D += 1
			keys[key] = (keys[key] or 0) + 1
			if voice.Step then
				steps += 1
			end
		end
	end
	local levels: { [string]: number } = {}
	for name, group in groups do
		levels[name] = group.Volume
	end
	local long = 0
	local longPlaying = 0
	for sound in longs do
		long += 1
		if sound.IsPlaying then
			longPlaying += 1
		end
	end
	local fadeCount = 0
	for _ in fades do
		fadeCount += 1
	end
	local watcherCount = 0
	for _, list in watchers do
		watcherCount += #list
	end
	local sources = 0
	for _ in gaps do
		sources += 1
	end
	return {
		watchers = watcherCount,
		gapSources = sources,
		voices2D = playing2D,
		voices3D = playing3D,
		steps = steps,
		keys = keys,
		levels = levels,
		active = activeCount(),
		longs = long,
		longPlaying = longPlaying,
		fades = fadeCount,
		duck = duck,
		started = counts.started,
		gapped = counts.gapped,
		far = counts.far,
		full = counts.full,
		stolen = counts.stolen,
		peak = counts.peak,
	}
end

function AudioMix.ResetPeak()
	counts.peak = 0
end

-- Every voice sounding now, for Studio's checks.
function AudioMix.Voices(): { { [string]: any } }
	local list: { { [string]: any } } = {}
	local listener = AudioMix.Listener()
	for _, pool in { voices2D, voices3D } do
		for _, voice in pool do
			if voice.Key then
				local position = voice.Position
				table.insert(list, {
					key = voice.Key,
					step = voice.Step,
					distance = if position then (position - listener).Magnitude else nil,
					group = if voice.Sound.SoundGroup then voice.Sound.SoundGroup.Name else "",
				})
			end
		end
	end
	return list
end

-- Milliseconds a frame each Heartbeat body has taken since the last clear.
function AudioMix.Costs(clear: boolean?): { [string]: any }
	local out: { [string]: any } = { frames = spentFrames }
	local total = 0
	for name, seconds in spent do
		local ms = seconds / math.max(spentFrames, 1) * 1000
		out[name] = ms
		total += ms
	end
	out.total = total
	if clear then
		table.clear(spent)
		spentFrames = 0
	end
	return out
end

-- A check's control: the audio's Heartbeats stop and everything goes quiet, for the frame cost of having none.
function AudioMix._SetPaused(on: boolean)
	assert(RunService:IsStudio(), "AudioMix._SetPaused is Studio only")
	paused = on
	if on then
		for _, pool in { voices2D, voices3D } do
			for _, voice in pool do
				if voice.Key then
					release(voice)
				end
			end
		end
		table.clear(fades)
		for sound in longs do
			sound:Stop()
		end
	end
end

return AudioMix
