--!strict
--[[
	PolicyGate
	==========
	PolicyService gate for paid random items (the Gem Crate), failing closed:
	an error or a missing answer means "not allowed". Loaded once per player
	and mirrored to the PaidRandomAllowed attribute so the client can hide the
	button without asking. CrateService checks CanBuyRandomItem on the server
	before every paid roll.
	IsKnown (Slice 12) says the answer has come: an error counts as known (and
	not allowed), while a policy still loading is unknown. The Workshop
	(StoreService) sells only on a known "not allowed", so a player is never
	sold a fixed-price item in the seconds before his answer arrives.
]]

local Players = game:GetService("Players")
local PolicyService = game:GetService("PolicyService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local StatsService = require(script.Parent:WaitForChild("StatsService"))

type Policy = { paidRandom: boolean, paidTrading: boolean }

local PolicyGate = {}

local cache: { [Player]: Policy } = {}

local function publish(player: Player)
	local policy = cache[player]
	player:SetAttribute("PaidRandomAllowed", policy ~= nil and policy.paidRandom)
	StatsService.Touch(player, "policy")
end

function PolicyGate.Load(player: Player)
	local ok, info = pcall(function()
		return PolicyService:GetPolicyInfoForPlayerAsync(player)
	end)
	if player.Parent ~= Players then
		return
	end
	if ok and type(info) == "table" then
		cache[player] = {
			paidRandom = info.ArePaidRandomItemsRestricted == false,
			paidTrading = info.IsPaidItemTradingAllowed == true,
		}
	else
		cache[player] = { paidRandom = false, paidTrading = false } -- an error means no
	end
	publish(player)
end

function PolicyGate.CanBuyRandomItem(player: Player): boolean
	local policy = cache[player]
	return policy ~= nil and policy.paidRandom
end

-- The answer has come (an error answer counts: it means no). False while the policy is still loading.
function PolicyGate.IsKnown(player: Player): boolean
	return cache[player] ~= nil
end

function PolicyGate.Clear(player: any)
	cache[player] = nil
end

-- Studio only (MetaHarness C29): force the paid-random answer.
function PolicyGate._TestOverride(player: Player, paidRandom: boolean)
	assert(Config.IsStudio, "PolicyGate test hook runs in Studio only")
	cache[player] = { paidRandom = paidRandom, paidTrading = false }
	publish(player)
end

-- Studio only (LootHarness C135): forget the answer, exactly as while it loads: IsKnown and CanBuyRandomItem false,
-- the attribute nil (it is first set by Load) and the view field false. Load(player) brings the real answer back.
function PolicyGate._TestClear(player: Player)
	assert(Config.IsStudio, "PolicyGate test hook runs in Studio only")
	cache[player] = nil
	player:SetAttribute("PaidRandomAllowed", nil)
	StatsService.Touch(player, "policy")
end

function PolicyGate.Init()
	StatsService.AddViewField("PaidRandomAllowed", PolicyGate.CanBuyRandomItem)
	Players.PlayerAdded:Connect(function(player)
		PolicyGate.Load(player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(PolicyGate.Load, player)
	end
end

return PolicyGate
