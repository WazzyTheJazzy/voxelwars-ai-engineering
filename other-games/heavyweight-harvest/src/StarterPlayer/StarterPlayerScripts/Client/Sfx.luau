--!strict
-- Sfx: the sound kit (architecture-v2 A3, B9). A small pool of 2D Sounds per Balance.Audio key
-- under SoundService, one SoundGroup per Sfx.GroupVolumes row (Ui, Moments, World, Ambience, and
-- Country for the countryside's one-shots since Drop 3), pooled 3D emitters for sounds placed in
-- the world, looped beds and spots, a trim per row (PlaybackRegion 0..regionEnd), pitch jitter so
-- repeats never machine-gun, and per-key minimum gaps. Every id is a verified licensed-library
-- asset (content/assets.json); ids are numbers here, never literals.
-- Drop 5 (experience handoff 228b section 9; report 226 #3; report 231a): the fair games' one-shots
-- have their groups: the punch, the pennant's flick and bell, a round's start and a found
-- duckling's answer are Ui; the paddle's splash and the duckling's peep are World (3D). Drop 5.1:
-- the pull's PedalCreak and WheelSpin and the kite's KiteFlutter are World too.

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)

type AudioRow = Balance.AudioRow

export type PlayOptions = {
	speed: number?, -- a PlaybackSpeed multiplier over the row's speed
	volume: number?, -- a Volume multiplier over the row's volume
	rollOff: number?, -- RollOffMaxDistance of a 3D sound (default Sfx.SpotRollOffMaxStuds)
	minGap: number?, -- skipped when this key played less than minGap seconds ago
	noJitter: boolean?,
}

type Pool = { sounds: { Sound }, nextIndex: number }
type Spot = { attachment: Attachment, sound: Sound }

local Tuning = Balance.Sfx

local ASSET_FORMAT = "rbxassetid://%d"
local POOL_SIZE = 2 -- 2D Sounds per key, so a repeat can overlap the last one
local SPOT_POOL_SIZE = 6 -- 3D emitters shared by every placed sound
local DEFAULT_GROUP = "Moments"
-- The SoundGroup of each key that is not a moment sound (architecture-v2 A3 uses).
local GROUP_OF: { [string]: string } = {
	UiTap = "Ui",
	UiOpen = "Ui",
	UiClose = "Ui",
	AmbientBirds = "Ambience",
	AmbientCrowd = "Ambience",
	CartWheels = "World",
	Restock = "World",
	Claps = "World",
	CatBell = "World", -- Drop 4.1.4: Marmalade's collar bell at the stall (StallCat), world life
	-- Drop 3: the countryside's one-shots (CountrysideLife) have a group of their own.
	CountryMoo = "Country",
	CountryQuack = "Country",
	CountryRustle = "Country",
	CountryGust = "Country",
	CountryCreak = "Country",
	CountryPutter = "Country",
	-- Drop 5 (handoff 228b 9): the fair's games
	PunchClack = "Ui",
	PennantFlap = "Ui",
	PennantBell = "Ui",
	GameStart = "Ui",
	DuckJoin = "Ui",
	PaddleSplash = "World",
	DucklingPeep = "World",
	-- Drop 5.1 (report 240 #5; report 239 4.3): the pull's pedal creak and wheel spin and the
	-- kite's flutter play in the world (3D at the tractor and the kite)
	PedalCreak = "World",
	WheelSpin = "World",
	KiteFlutter = "World",
}
local AMBIENT_BED = "AmbientBirds" -- everywhere, 2D
local AMBIENT_SPOT = "AmbientCrowd" -- 3D at the stage

local Sfx = {}

local _folder: Folder? = nil
local _groups: { [string]: SoundGroup } = {}
local _pools: { [string]: Pool } = {}
local _spots: { Spot } = {}
local _spotNext = 1
local _lastPlayed: { [string]: number } = {}
local _rng = Random.new()
local _warned: { [string]: boolean } = {}
local _ambience = false

local function rowOf(key: string): AudioRow?
	local row = Balance.Audio[key]
	if row == nil and not _warned[key] then
		_warned[key] = true
		warn("Sfx: Balance.Audio has no row " .. key)
	end
	return row
end

local function applyRow(sound: Sound, key: string, row: AudioRow)
	sound.SoundId = string.format(ASSET_FORMAT, row.id)
	sound.Volume = row.volume
	sound.PlaybackSpeed = row.speed
	sound.Looped = row.looped
	sound.PlaybackRegionsEnabled = row.regionEnd > 0
	if row.regionEnd > 0 then
		sound.PlaybackRegion = NumberRange.new(0, row.regionEnd)
	end
	sound.SoundGroup = _groups[GROUP_OF[key] or DEFAULT_GROUP]
end

local function newSound(key: string, row: AudioRow, parent: Instance): Sound
	local sound = Instance.new("Sound")
	sound.Name = key
	applyRow(sound, key, row)
	sound.RollOffMaxDistance = Tuning.SpotRollOffMaxStuds
	sound.Parent = parent
	return sound
end

local function poolOf(key: string): Pool?
	local existing = _pools[key]
	if existing then
		return existing
	end
	local row = rowOf(key)
	local folder = _folder
	if row == nil or folder == nil then
		return nil
	end
	local created: Pool = { sounds = {}, nextIndex = 1 }
	for _ = 1, POOL_SIZE do
		table.insert(created.sounds, newSound(key, row, folder))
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

local function speedOf(row: AudioRow, opts: PlayOptions?): number
	local speed = row.speed * (if opts and opts.speed then opts.speed else 1)
	if not (opts and opts.noJitter) then
		speed *= 1 + _rng:NextNumber(-Tuning.PitchJitter, Tuning.PitchJitter)
	end
	return speed
end

-- A 2D one-shot from the key's pool.
function Sfx.play(key: string, opts: PlayOptions?)
	local pool = poolOf(key)
	local row = rowOf(key)
	if pool == nil or row == nil or not claimGap(key, opts and opts.minGap) then
		return
	end
	local sound = pool.sounds[pool.nextIndex]
	pool.nextIndex = pool.nextIndex % #pool.sounds + 1
	sound.Volume = row.volume * (if opts and opts.volume then opts.volume else 1)
	sound.PlaybackSpeed = speedOf(row, opts)
	sound.TimePosition = 0
	sound:Play()
end

-- A 3D one-shot at a part or a point (the bell at the stall, claps at the stage).
function Sfx.playAt(key: string, at: BasePart | Vector3, opts: PlayOptions?)
	local row = rowOf(key)
	if row == nil or #_spots == 0 or not claimGap(key, opts and opts.minGap) then
		return
	end
	local spot = _spots[_spotNext]
	_spotNext = _spotNext % #_spots + 1
	spot.attachment.WorldPosition = if typeof(at) == "Vector3" then at else at.Position
	local sound = spot.sound
	sound:Stop()
	applyRow(sound, key, row)
	local rollOff = if opts then opts.rollOff else nil
	sound.RollOffMaxDistance = rollOff or Tuning.SpotRollOffMaxStuds
	sound.Volume = row.volume * (if opts and opts.volume then opts.volume else 1)
	sound.PlaybackSpeed = speedOf(row, opts)
	sound.TimePosition = 0
	sound:Play()
end

-- A looped sound (3D under a part, else 2D); the caller stops it with Sfx.stop.
function Sfx.loop(key: string, parent: Instance?): Sound?
	local row = rowOf(key)
	local folder = _folder
	if row == nil or folder == nil then
		return nil
	end
	local sound = newSound(key, row, parent or folder)
	sound.Looped = true
	sound:Play()
	return sound
end

function Sfx.stop(sound: Sound?)
	if sound then
		sound:Stop()
		sound:Destroy()
	end
end

-- The bed everywhere and the crowd spot at the stage (once per session).
function Sfx.startAmbience(stage: BasePart?)
	if _ambience then
		return
	end
	_ambience = true
	Sfx.loop(AMBIENT_BED, nil)
	if stage then
		local crowd = Sfx.loop(AMBIENT_SPOT, stage)
		if crowd then
			crowd.RollOffMaxDistance = Tuning.SpotRollOffMaxStuds
		end
	end
end

function Sfx.init()
	local folder = Instance.new("Folder")
	folder.Name = "FairSfx"
	folder.Parent = SoundService
	_folder = folder
	for name, volume in Tuning.GroupVolumes do
		local group = Instance.new("SoundGroup")
		group.Name = name
		group.Volume = volume
		group.Parent = folder
		_groups[name] = group
	end
	for key, row in Balance.Audio do
		if not row.looped then
			poolOf(key)
		end
	end
	for index = 1, SPOT_POOL_SIZE do
		local attachment = Instance.new("Attachment")
		attachment.Name = "FairSfxSpot" .. index
		local sound = Instance.new("Sound")
		sound.Name = "Spot"
		sound.Parent = attachment
		attachment.Parent = workspace.Terrain
		table.insert(_spots, { attachment = attachment, sound = sound })
	end
	task.spawn(function()
		local sounds: { Instance } = {}
		for _, pool in _pools do
			table.insert(sounds, pool.sounds[1])
		end
		local ok, err = pcall(ContentProvider.PreloadAsync, ContentProvider, sounds)
		if not ok then
			warn("Sfx: preload failed: " .. tostring(err))
		end
	end)
end

return Sfx
