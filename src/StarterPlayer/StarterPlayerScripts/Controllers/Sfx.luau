--!strict
--[[
	Sfx (client)
	============
	Plays Meta.Audio rows on this client, one Sound per row. Preload loads every row off the main
	path, so the first play of a moment is not late. A key with no row plays nothing. FadeOut ends rows
	that are playing; a later Play of a row starts at its full volume.

	With Theme.Polish.Enabled every row goes through AudioMix instead, in its SoundGroup, with no PlayLocalSound, and
	Click answers a press on a button with no sound of its own. With it off, this is what it always was.
]]

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))

local AUDIO = Config.Meta.Audio
local AudioMix: any = if Theme.Polish.Enabled
	then require(script.Parent:WaitForChild("AudioMix"))
	else nil

-- PlayLocalSound leaves no handle: IsPlaying stays false and Stop does nothing. These rows use Play.
local STOPPABLE: { [string]: boolean } = {}
if Theme.Cutscene.Enabled then
	for _, key in Theme.Cutscene.Effects.SoundFade.Keys do
		STOPPABLE[key] = true
	end
end

local Sfx = {}

local sounds: { [string]: Sound } = {}
local fades: { [string]: Tween } = {}
local plays: { [string]: number } = {} -- Studio's checks: PlayLocalSound leaves nothing else to read back

local function soundFor(key: string): Sound?
	local existing = sounds[key]
	if existing then
		return existing
	end
	local row = AUDIO[key]
	if not row then
		return nil
	end
	local created = Instance.new("Sound")
	created.Name = "Sfx_" .. key
	created.SoundId = row.Id
	created.Volume = row.Volume
	created.PlaybackSpeed = row.Speed
	created.Parent = SoundService
	sounds[key] = created
	return created
end

function Sfx.Play(key: string)
	if AudioMix then
		if Config.IsStudio and AudioMix.Has(key) then
			plays[key] = (plays[key] or 0) + 1
		end
		AudioMix.Play(key)
		return
	end
	local sound = soundFor(key)
	if sound then
		if Config.IsStudio then
			plays[key] = (plays[key] or 0) + 1
		end
		local fade = fades[key]
		if fade then
			fades[key] = nil
			fade:Cancel()
			sound.Volume = AUDIO[key].Volume
		end
		if STOPPABLE[key] then
			sound:Play()
		else
			SoundService:PlayLocalSound(sound)
		end
	end
end

-- Fades rows out over seconds and stops them, or stops them at once when seconds is 0.
function Sfx.FadeOut(keys: { string }, seconds: number)
	if AudioMix then
		AudioMix.FadeOutRows(keys, seconds)
		return
	end
	for _, key in keys do
		local sound = sounds[key]
		if sound then
			local running = fades[key]
			if running then
				fades[key] = nil
				running:Cancel()
			end
			if seconds <= 0 then
				sound:Stop()
				sound.Volume = AUDIO[key].Volume
			elseif sound.IsPlaying then
				local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
				local fade = TweenService:Create(sound, info, { Volume = 0 })
				fades[key] = fade
				fade.Completed:Once(function(state)
					if state == Enum.PlaybackState.Completed and fades[key] == fade then
						fades[key] = nil
						sound:Stop()
						sound.Volume = AUDIO[key].Volume
					end
				end)
				fade:Play()
			end
		end
	end
end

-- A press on a kit button. Polish only: UIKit calls this, and with Polish off nobody does.
function Sfx.Click(button: GuiButton)
	local click = (Config.Audio :: { [string]: any }).Click
	if button:GetAttribute(click.SkipAttribute) then
		return
	end
	for _, pattern in click.SilentNames do
		if string.find(button.Name, pattern) then
			return
		end
	end
	AudioMix.ClickLater()
end

-- How many times a row has played, in Studio.
function Sfx.PlayCount(key: string): number
	return plays[key] or 0
end

-- Yields until the rows have loaded; call it with task.spawn. A failed load is harmless.
function Sfx.Preload()
	if AudioMix then
		AudioMix.Preload()
		return
	end
	local list: { Instance } = {}
	for key in AUDIO do
		local sound = soundFor(key)
		if sound then
			table.insert(list, sound)
		end
	end
	pcall(ContentProvider.PreloadAsync, ContentProvider, list)
end

return Sfx
