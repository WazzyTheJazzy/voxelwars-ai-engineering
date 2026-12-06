assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP Phase 0, world-builder run 1, chunk 2: SoundService (A:236-239, A:1185).
--   DropMusic  Sound, Looped false, Volume 0.8, SoundId "" (the scripter's MusicSync sets it per track); child BuildFilter (EqualizerSoundEffect, Enabled false)
--   BeatClick  Sound, SoundId = Balance.Audio.BeatClickContent = "rbxasset://sounds/electronicpingshort.wav" (A:680, a built-in path, no upload), Volume 0.5 (Balance.Audio.BeatClickVolume)
--   CrowdBed   Sound, Looped true, SoundId "" (set at runtime from Balance.Audio.Sfx.CrowdBed), Volume 0.25 (Balance.Audio.CrowdBedVolume)
-- Run through execute_luau (Edit). Idempotent: existing Sounds with these names are reused and reset to these values.
local SoundService = game:GetService("SoundService")

local function sound(name)
	local s = SoundService:FindFirstChild(name)
	if not s then
		s = Instance.new("Sound")
		s.Name = name
		s.Parent = SoundService
	end
	s.Playing = false
	return s
end

local music = sound("DropMusic")
music.SoundId = ""
music.Looped = false
music.Volume = 0.8

local filter = music:FindFirstChild("BuildFilter")
if not filter then
	filter = Instance.new("EqualizerSoundEffect")
	filter.Name = "BuildFilter"
	filter.Parent = music
end
filter.Enabled = false

local click = sound("BeatClick")
click.SoundId = "rbxasset://sounds/electronicpingshort.wav"
click.Looped = false
click.Volume = 0.5

local bed = sound("CrowdBed")
bed.SoundId = ""
bed.Looped = true
bed.Volume = 0.25

local lines = {}
for _, c in ipairs(SoundService:GetChildren()) do
	local line = c.Name .. " [" .. c.ClassName .. "]"
	if c:IsA("Sound") then
		line ..= string.format(" SoundId=%q Looped=%s Volume=%.2f Playing=%s", c.SoundId, tostring(c.Looped), c.Volume, tostring(c.Playing))
		for _, d in ipairs(c:GetChildren()) do
			line ..= string.format(" | child %s [%s] Enabled=%s", d.Name, d.ClassName, tostring(d.Enabled))
		end
	end
	lines[#lines + 1] = line
end
return table.concat(lines, "\n")
