--!strict
--[[
	Audio (client)
	==============
	Starts the polish round's sound. Required only with Theme.Polish.Enabled, from ClientMain. Each system is its own module:
	AudioMix (groups, voices, limits), AudioMusic, AudioCharacters, AudioCombat, AudioBlocks, AudioWorld and AudioToggles.
	AudioProbe is Studio's.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local AudioBlocks = require(script.Parent:WaitForChild("AudioBlocks"))
local AudioCharacters = require(script.Parent:WaitForChild("AudioCharacters"))
local AudioCombat = require(script.Parent:WaitForChild("AudioCombat"))
local AudioMusic = require(script.Parent:WaitForChild("AudioMusic"))
local AudioToggles = require(script.Parent:WaitForChild("AudioToggles"))
local AudioWorld = require(script.Parent:WaitForChild("AudioWorld"))

local Audio = {}

function Audio.Init(interact: any, hotbar: any, animationPlayer: any)
	AudioMusic.Init()
	AudioCharacters.Init(hotbar)
	AudioWorld.Init(animationPlayer)
	AudioCombat.Init(interact, hotbar, animationPlayer, AudioCharacters)
	AudioBlocks.Init(interact, hotbar, AudioCharacters, AudioWorld)
	task.spawn(AudioToggles.Init)
	if Config.IsStudio then
		require(script.Parent:WaitForChild("AudioProbe")).Init(animationPlayer)
	end
end

return Audio
