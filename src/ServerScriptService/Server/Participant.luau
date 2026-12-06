--!strict
--[[
	Participant
	===========
	A match participant is a real Player or a server-owned Bot. Services and
	modes treat a participant as opaque (a table key, compared with ==) and do
	every Player-API access through these helpers. The bot registry lives here,
	so nothing below BotService needs BotService.
]]

local Players = game:GetService("Players")

local Bot = require(script.Parent:WaitForChild("Bots"):WaitForChild("Bot"))

export type Bot = Bot.Bot
export type Participant = Player | Bot.Bot

local Participant = {}

local registry: { [number]: Bot } = {}
local removingListeners: { (any) -> () } = {}
local skippedBotFires = 0

function Participant.IsBot(v: any): boolean
	return type(v) == "table" and v.IsBot == true
end

function Participant.IsPlayer(v: any): boolean
	return typeof(v) == "Instance" and v:IsA("Player")
end

function Participant.Is(v: unknown): boolean
	return Participant.IsBot(v) or Participant.IsPlayer(v)
end

function Participant.IsPresent(p: any): boolean
	if Participant.IsPlayer(p) then
		return (p :: Player).Parent == Players
	end
	if Participant.IsBot(p) then
		local bot = p :: Bot
		return registry[bot.Id] == bot and bot.Active and not bot.Releasing
	end
	return false
end

function Participant.Character(p: any): Model?
	if not Participant.Is(p) then
		return nil
	end
	local character = (p :: any).Character
	if typeof(character) == "Instance" and character:IsA("Model") then
		return character
	end
	return nil
end

function Participant.Root(p: any): BasePart?
	local character = Participant.Character(p)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		return root
	end
	return nil
end

function Participant.Head(p: any): BasePart?
	local character = Participant.Character(p)
	local head = character and character:FindFirstChild("Head")
	if head and head:IsA("BasePart") then
		return head
	end
	return nil
end

-- The Humanoid while it is alive (Health > 0), otherwise nil.
function Participant.Humanoid(p: any): Humanoid?
	local character = Participant.Character(p)
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if humanoid and humanoid.Health > 0 then
		return humanoid
	end
	return nil
end

function Participant.DisplayName(p: any): string
	if Participant.IsBot(p) then
		return (p :: Bot).DisplayName
	end
	if Participant.IsPlayer(p) then
		return (p :: Player).DisplayName
	end
	return "?"
end

function Participant.Name(p: any): string
	if Participant.Is(p) then
		return (p :: any).Name
	end
	return "?"
end

function Participant.GetAttribute(p: any, name: string): any
	if Participant.IsBot(p) then
		return (p :: Bot).Identity:GetAttribute(name)
	end
	if Participant.IsPlayer(p) then
		return (p :: Player):GetAttribute(name)
	end
	return nil
end

function Participant.SetAttribute(p: any, name: string, value: any)
	if Participant.IsBot(p) then
		(p :: Bot).Identity:SetAttribute(name, value)
	elseif Participant.IsPlayer(p) then
		(p :: Player):SetAttribute(name, value)
	end
end

-- Fires only at a present real player; a bot is counted and skipped.
function Participant.FireClient(remote: RemoteEvent, p: any, ...: any)
	if Participant.IsPlayer(p) then
		if (p :: Player).Parent == Players then
			remote:FireClient(p :: Player, ...)
		end
	elseif Participant.IsBot(p) then
		skippedBotFires += 1
	end
end

function Participant.SkippedBotFires(): number
	return skippedBotFires
end

-- ─── Registry ──────────────────────────────────────────────────────────────

function Participant.RegisterBot(bot: Bot)
	registry[bot.Id] = bot
end

function Participant.UnregisterBot(bot: Bot)
	if registry[bot.Id] == bot then
		registry[bot.Id] = nil
	end
end

function Participant.GetBot(id: number): Bot?
	return registry[id]
end

-- Active bots in Id order.
function Participant.ActiveBots(): { Bot }
	local list: { Bot } = {}
	for _, bot in registry do
		if bot.Active and not bot.Releasing then
			table.insert(list, bot)
		end
	end
	table.sort(list, function(a: Bot, b: Bot): boolean
		return a.Id < b.Id
	end)
	return list
end

-- ─── Lookups ───────────────────────────────────────────────────────────────

function Participant.FromCharacter(model: Instance?): Participant?
	if not model or not model:IsA("Model") then
		return nil
	end
	local player = Players:GetPlayerFromCharacter(model)
	if player then
		return player
	end
	local id = model:GetAttribute("BotId")
	if type(id) ~= "number" then
		return nil
	end
	local bot = registry[id]
	if bot and bot.Character == model and Participant.IsPresent(bot) then
		return bot
	end
	return nil
end

--[[
	Remote-input resolver (Combat_Attack). A present Player resolves to itself;
	a Model resolves only when its server-set BotId names an active registered
	bot whose current Character is that exact Model. Client-set attributes never
	replicate, so a forged Model resolves to nil.
]]
function Participant.FromInstance(v: unknown): Participant?
	if typeof(v) ~= "Instance" then
		return nil
	end
	if v:IsA("Player") then
		return if v.Parent == Players then v else nil
	end
	if v:IsA("Model") then
		return Participant.FromCharacter(v)
	end
	return nil
end

function Participant.All(): { Participant }
	local list: { Participant } = {}
	for _, player in Players:GetPlayers() do
		table.insert(list, player)
	end
	for _, bot in Participant.ActiveBots() do
		table.insert(list, bot)
	end
	return list
end

function Participant.AllCharacters(): { Model }
	local list: { Model } = {}
	for _, p in Participant.All() do
		local character = Participant.Character(p)
		if character then
			table.insert(list, character)
		end
	end
	return list
end

--[[
	Harness only. "@player" = the first real player (in the match when given),
	"@<n>" = the n-th bot of the match in participant order, otherwise a bot
	Name (Bot_7) or a player Name.
]]
function Participant.FindByRef(ref: string, match: any?): Participant?
	if ref == "@player" then
		if match then
			for _, p in match.Players do
				if Participant.IsPlayer(p) then
					return p
				end
			end
			return nil
		end
		return Players:GetPlayers()[1]
	end
	local n = tonumber(string.match(ref, "^@(%d+)$"))
	if n then
		if not match then
			return nil
		end
		local seen = 0
		for _, p in match.Players do
			if Participant.IsBot(p) then
				seen += 1
				if seen == n then
					return p
				end
			end
		end
		return nil
	end
	for _, bot in registry do
		if bot.Name == ref then
			return bot
		end
	end
	local player = Players:FindFirstChild(ref)
	if player and player:IsA("Player") then
		return player
	end
	return nil
end

-- ─── Removal ───────────────────────────────────────────────────────────────

-- Runs `fn` when a player leaves the game and when a bot is released.
function Participant.OnRemoving(fn: (any) -> ())
	table.insert(removingListeners, fn)
	Players.PlayerRemoving:Connect(fn)
end

-- Called once by BotService.Release.
function Participant.FireRemoving(bot: Bot)
	for _, fn in removingListeners do
		local ok, err = pcall(fn, bot)
		if not ok then
			warn("[Bots] removing listener error", err)
		end
	end
end

return Participant
