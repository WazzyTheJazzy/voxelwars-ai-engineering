--!strict
--[[
	Bot
	===
	A server-owned match participant. It mirrors the Player members the game
	uses (Name, DisplayName, UserId, Character, GetAttribute, SetAttribute,
	LoadCharacter) so a missed call site still behaves, but every service goes
	through Server.Participant. A bot has no Parent, so an un-migrated
	`player.Parent == Players` check reads it as absent and fails safe.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local CharacterRig = require(Shared:WaitForChild("CharacterRig"))

local BOT_LOOKS = Config.Meta.Character.BotLooks

export type BotCommand = {
	Kind: string,
	Target: any?,
	Cell: Vector3?,
	Normal: Vector3?,
	Distance: number?,
	Direct: boolean?,
	Entry: string?,
	Team: string?,
	Index: number?,
	Finished: boolean?, -- an Idle left behind by a finished command keeps its status
}

type BotFields = {
	IsBot: true,
	Id: number,
	Name: string,
	DisplayName: string,
	UserId: number,
	Character: Model?,
	Identity: Configuration,
	Active: boolean,
	Releasing: boolean,
	Brain: { [string]: any },
	Command: BotCommand?,
	CommandStatus: string,
	Busy: boolean,
	LastBreak: { Key: string, Result: string }?,
	Rng: Random,
	Training: boolean, -- one of Training's dummies: their own pool, never counted against MaxBotsPerServer
}

local Bot = {}
Bot.__index = Bot

export type Bot = typeof(setmetatable({} :: BotFields, Bot))

function Bot.new(id: number, displayName: string, identity: Configuration, rng: Random): Bot
	local fields: BotFields = {
		IsBot = true,
		Id = id,
		Name = "Bot_" .. id,
		DisplayName = displayName,
		UserId = 0,
		Character = nil,
		Identity = identity,
		Active = true,
		Releasing = false,
		Brain = {},
		Command = nil,
		CommandStatus = "none",
		Busy = false,
		LastBreak = nil,
		Rng = rng,
		Training = false,
	}
	return setmetatable(fields, Bot)
end

function Bot.GetAttribute(self: Bot, name: string): any
	return self.Identity:GetAttribute(name)
end

function Bot.SetAttribute(self: Bot, name: string, value: any)
	self.Identity:SetAttribute(name, value)
end

function Bot.DestroyCharacter(self: Bot)
	local character = self.Character
	self.Character = nil
	if character then
		character:Destroy()
	end
end

-- Clones the blocky rig template into Workspace.VoxelBots (AnimationPlayer animates
-- it on every client). Returns false when the template or the folders are missing.
function Bot.LoadCharacter(self: Bot): boolean
	self:DestroyCharacter()
	self.Brain = {}
	self.Busy = false
	local store = ServerStorage:FindFirstChild("VoxelBots")
	local template = store and store:FindFirstChild("RigTemplate")
	local folder = workspace:FindFirstChild("VoxelBots")
	if not template or not template:IsA("Model") or not folder then
		return false
	end
	local character = template:Clone()
	character.Name = self.Name
	character:SetAttribute("BotId", self.Id)
	character:SetAttribute("IsBot", true)
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.DisplayName = self.DisplayName
	end
	-- Config looks only (never a player's items); the team band comes from Identity.
	local team = self.Identity:GetAttribute("TeamColor")
	CharacterRig.ApplyLook(
		character,
		BOT_LOOKS[(self.Id - 1) % #BOT_LOOKS + 1],
		if typeof(team) == "Color3" then team else nil
	)
	character.Parent = folder
	self.Character = character
	local root = character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		pcall(function()
			root:SetNetworkOwner(nil)
		end)
	end
	return true
end

return Bot
