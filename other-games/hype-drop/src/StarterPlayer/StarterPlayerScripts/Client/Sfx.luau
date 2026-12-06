--!strict
-- Sfx: the sound kit (architecture.md A:572-573, Audio A:679-683; the Giant Pumpkin Sfx port, read
-- only from T-Interactive/games/giant-pumpkin/src-mirror/StarterPlayer/StarterPlayerScripts/Client/
-- Sfx.luau). A small pool of 2D Sounds per Balance.Audio.Sfx key under SoundService.DropSfx, all in
-- one SoundGroup whose volume follows the sfxVolume setting (Audio.SfxVolumeSteps[v + 1]); pitch
-- jitter so repeats never machine-gun (Audio.PitchJitter); per-key minimum gaps; the combo pluck
-- pitched per step (Audio.ComboStepPitch); a loop and a play-then-play for sequences. Ids are numbers
-- in Balance and 0 means silent: no Sound is made for a 0 key and every call on it returns at once.
-- An id enters Balance only once it is verified in content/assets.json. Each key plays in its
-- Audio.SfxShape row's shape (cycle 2, run S3): it starts startAt seconds into the file, stops
-- stopAfter seconds of file time after it started unless that pooled Sound played again meanwhile,
-- and plays at the row's volume (x the caller's). A loop takes the row's startAt (its first pass)
-- and volume only. Kept from the port: pools, jitter, gaps, loops, the background preload. Left
-- out: 3D spots and groups. Safe to call before init (it does nothing then).

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local ClientState = require(script.Parent.ClientState)

export type PlayOptions = {
	speed: number?, -- a PlaybackSpeed multiplier
	semitones: number?, -- a pitch step: PlaybackSpeed x 2 ^ (semitones / 12) (with speed, both apply)
	volume: number?, -- a Volume multiplier (x the key's Audio.SfxShape volume)
	minGap: number?, -- skipped when this key played less than minGap seconds ago
	noJitter: boolean?,
}

type SfxShape = Balance.SfxShape
-- serials: one per pooled Sound, raised by every play, so a stopAfter only stops its own play.
type Pool = { sounds: { Sound }, serials: { number }, nextIndex: number }

local Audio = Balance.Audio

local ASSET_FORMAT = "rbxassetid://%d"
local POOL_SIZE = 2 -- 2D Sounds per key, so a repeat can overlap the last one
local FOLDER_NAME = "DropSfx"
local GROUP_NAME = "DropSfx"
local SILENT = 0
local SEMITONES_PER_OCTAVE = 12 -- a semitone is 2 ^ (1 / 12) in speed (a music fact)

local Sfx = {}

local _folder: Folder? = nil
local _group: SoundGroup? = nil
local _pools: { [string]: Pool } = {}
local _lastPlayed: { [string]: number } = {}
local _warned: { [string]: boolean } = {}
local _rng = Random.new()

-- The key's id: nil for an unknown key (warned once), 0 for a silent one.
local function idOf(key: string): number?
	local id = Audio.Sfx[key]
	if id == nil then
		if not _warned[key] then
			_warned[key] = true
			warn("Sfx: Balance.Audio.Sfx has no key " .. key)
		end
		return nil
	end
	return id
end

-- "rbxassetid://<id>" for a key with a verified id, or nil while it is silent (0) or unknown.
function Sfx.contentId(key: string): string?
	local id = idOf(key)
	if id == nil or id == SILENT then
		return nil
	end
	return string.format(ASSET_FORMAT, id)
end

-- True while the key has no id (0): playing it does nothing.
function Sfx.isSilent(key: string): boolean
	return Sfx.contentId(key) == nil
end

-- The SoundGroup every Sfx sound plays in (its volume is the sfxVolume setting), or nil before init.
function Sfx.group(): SoundGroup?
	return _group
end

-- The Volume multiplier of the key's Audio.SfxShape row (1 without one). MusicSync's crowd bed reads
-- the CrowdBed row through this.
function Sfx.shapeVolume(key: string): number
	local shape = Audio.SfxShape[key]
	return if shape and shape.volume then shape.volume else 1
end

local function newSound(key: string, contentId: string, parent: Instance): Sound
	local sound = Instance.new("Sound")
	sound.Name = key
	sound.SoundId = contentId
	sound.SoundGroup = _group
	sound.Parent = parent
	return sound
end

local function poolOf(key: string): Pool?
	local existing = _pools[key]
	if existing then
		return existing
	end
	local folder = _folder
	local contentId = Sfx.contentId(key)
	if folder == nil or contentId == nil then
		return nil
	end
	local created: Pool = { sounds = {}, serials = {}, nextIndex = 1 }
	for index = 1, POOL_SIZE do
		table.insert(created.sounds, newSound(key, contentId, folder))
		created.serials[index] = 0
	end
	_pools[key] = created
	return created
end

-- False when the key played less than minGap seconds ago; otherwise it counts as played now.
local function claimGap(key: string, minGap: number?): boolean
	local now = os.clock()
	local last = _lastPlayed[key]
	if minGap and last and now - last < minGap then
		return false
	end
	_lastPlayed[key] = now
	return true
end

local function speedOf(opts: PlayOptions?): number
	local speed = if opts and opts.speed then opts.speed else 1
	if opts and opts.semitones then
		speed *= 2 ^ (opts.semitones / SEMITONES_PER_OCTAVE)
	end
	if not (opts and opts.noJitter) then
		speed *= 1 + _rng:NextNumber(-Audio.PitchJitter, Audio.PitchJitter)
	end
	return speed
end

-- A stopAfter coming due: the pooled Sound stops unless it played again since (a newer serial).
local function stopIfCurrent(pool: Pool, index: number, serial: number)
	if pool.serials[index] == serial then
		pool.sounds[index]:Stop()
	end
end

-- A 2D one-shot from the key's pool in its Audio.SfxShape (seek, stop, volume); returns the Sound
-- that plays, or nil (silent, gap, no init).
function Sfx.play(key: string, opts: PlayOptions?): Sound?
	local pool = poolOf(key)
	if pool == nil or not claimGap(key, opts and opts.minGap) then
		return nil
	end
	local index = pool.nextIndex
	local sound = pool.sounds[index]
	pool.nextIndex = index % #pool.sounds + 1
	local serial = pool.serials[index] + 1
	pool.serials[index] = serial
	local shape: SfxShape? = Audio.SfxShape[key]
	local speed = speedOf(opts)
	sound.Volume = (if opts and opts.volume then opts.volume else 1) * Sfx.shapeVolume(key)
	sound.PlaybackSpeed = speed
	sound.TimePosition = if shape and shape.startAt then shape.startAt else 0
	sound:Play()
	local stopAfter = if shape then shape.stopAfter else nil
	if stopAfter and speed > 0 then
		task.delay(stopAfter / speed, stopIfCurrent, pool, index, serial)
	end
	return sound
end

-- The combo pluck pitched for a Content.ComboTiers step (Audio.ComboStepPitch, clamped).
function Sfx.playComboStep(tier: number)
	local pitches = Audio.ComboStepPitch
	local step = math.clamp(math.floor(tier), 1, #pitches)
	Sfx.play("ComboStep", { speed = pitches[step], noJitter = true })
end

-- first, then second when first ends (at once when first is silent): CrowdAww then Applause. A
-- first key with an Audio.SfxShape stopAfter ends through Stop(), which fires Stopped, not Ended.
function Sfx.playThen(first: string, second: string)
	local sound = Sfx.play(first)
	if sound == nil then
		Sfx.play(second)
		return
	end
	local followed = false
	local function follow()
		if not followed then
			followed = true
			Sfx.play(second)
		end
	end
	sound.Ended:Once(follow)
	sound.Stopped:Once(follow)
end

-- A looped 2D sound (under parent, else the Sfx folder) at its Audio.SfxShape volume, its first pass
-- from the row's startAt; the caller stops it with Sfx.stop. Nil while the key is silent.
function Sfx.loop(key: string, parent: Instance?): Sound?
	local folder = _folder
	local contentId = Sfx.contentId(key)
	if folder == nil or contentId == nil then
		return nil
	end
	local shape: SfxShape? = Audio.SfxShape[key]
	local sound = newSound(key, contentId, parent or folder)
	sound.Looped = true
	sound.Volume = Sfx.shapeVolume(key)
	sound.TimePosition = if shape and shape.startAt then shape.startAt else 0
	sound:Play()
	return sound
end

function Sfx.stop(sound: Sound?)
	if sound then
		sound:Stop()
		sound:Destroy()
	end
end

local function applyVolume()
	local group = _group
	if group then
		local step = ClientState.setting(ClientState.SettingKeys.SfxVolume)
		group.Volume = Audio.SfxVolumeSteps[step + 1] or 0
	end
end

function Sfx.init(_context: ClientState.Context)
	local folder = Instance.new("Folder")
	folder.Name = FOLDER_NAME
	local group = Instance.new("SoundGroup")
	group.Name = GROUP_NAME
	group.Parent = folder
	folder.Parent = SoundService
	_folder = folder
	_group = group
	applyVolume()
	ClientState.Setting:Connect(function(key: string)
		if key == ClientState.SettingKeys.SfxVolume then
			applyVolume()
		end
	end)
	for key in Audio.Sfx do
		poolOf(key)
	end
	task.spawn(function()
		local sounds: { Instance } = {}
		for _, pool in _pools do
			table.insert(sounds, pool.sounds[1])
		end
		if #sounds == 0 then
			return
		end
		local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, sounds)
		if not ok then
			warn("Sfx: preload failed: " .. tostring(err))
		end
	end)
end

return Sfx
