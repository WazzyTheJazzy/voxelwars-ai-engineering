--!strict
--[[
	PassService
	===========
	Gamepasses (Config.Meta.Products.Passes) and the Pass_<Key> player attributes. A pass is
	ownership read from Roblox, so it grants no currency and writes nothing to the profile:
	  UserOwnsGamePassAsync at join (pcall, retries), cached per player
	  PromptGamePassPurchaseFinished on the server re-checks through ownership, so a closed
	  prompt alone never turns a pass on (Studio test purchases cannot be confirmed, so Studio
	  trusts the signal). A false is asked again, within a bound; after that the player gets
	  Meta_Result PassPending and the pass waits for the next join
	  ServerStorage attribute DevOwnedPasses ("VIP,Gold2x"), Studio only, is OR-ed in at read time
	A pass unknown means false: a failed check under-credits, never over-credits.

	Perks read PerkOn, which is off where PolicyService restricts paid random items: real money
	reaches Gold through these passes and Gold buys Wood Chests, so there both passes stay hidden
	with their perks off (CrateService's header states the rule). Pass_<Key> is true only while the
	perk is live. Pass_Starter mirrors the Starter Pack's one-per-account flag instead: that pack
	is a developer product, granted only by ReceiptService.

	Remote: Store_PromptPass(key) prompts and never grants. Refusals are Meta_Result Error with
	code "disabled", "policy" or "owned" and passKey; a confirmed purchase is Bought with pass,
	and one still unconfirmed after the re-checks is PassPending with pass.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local PolicyGate = require(Services:WaitForChild("PolicyGate"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

local PRODUCTS = Config.Meta.Products
local PASSES = PRODUCTS.Passes
local PACKS = PRODUCTS.Packs
local PREFIX = PRODUCTS.PassAttributePrefix
local DEV_OWNED_ATTRIBUTE = "DevOwnedPasses" -- Studio only, on ServerStorage
local DEV_LIST_KEY_PATTERN = "[^,%s]+" -- each key of "VIP, Gold2x"

local PassService = {}

local owned: { [Player]: { [string]: boolean } } = {}
local confirming: { [Player]: { [number]: boolean } } = {} -- pass ids being confirmed

local promptPass = function(player: Player, passId: number)
	MarketplaceService:PromptGamePassPurchase(player, passId)
end

local function isRealId(id: unknown): boolean
	return type(id) == "number" and id > 0
end

local function devOwned(): { [string]: boolean }
	local keys: { [string]: boolean } = {}
	local value = ServerStorage:GetAttribute(DEV_OWNED_ATTRIBUTE)
	if Config.IsStudio and type(value) == "string" then
		for key in string.gmatch(value, DEV_LIST_KEY_PATTERN) do
			keys[key] = true
		end
	end
	return keys
end

function PassService.Owns(player: Player, key: string): boolean
	local cached = owned[player]
	return (cached ~= nil and cached[key] == true) or devOwned()[key] == true
end

-- The one gate every perk reads: owned, and allowed where this player is.
function PassService.PerkOn(player: Player, key: string): boolean
	return PASSES[key] ~= nil
		and PassService.Owns(player, key)
		and PolicyGate.CanBuyRandomItem(player)
end

local function multiplier(player: Player, field: string): number
	local mult = 1
	for _, key in PRODUCTS.PassOrder do
		local value = (PASSES[key] :: any)[field]
		if value and PassService.PerkOn(player, key) then
			mult *= value
		end
	end
	return mult
end

function PassService.GoldMultiplier(player: Player): number
	return multiplier(player, "GoldMult")
end

function PassService.XpMultiplier(player: Player): number
	return multiplier(player, "XpMult")
end

local function setFlag(player: Player, key: string, on: boolean): boolean
	local name = PREFIX .. key
	if player:GetAttribute(name) == on then
		return false
	end
	player:SetAttribute(name, on)
	return true
end

-- Writes every Pass_<Key> attribute; StatsService.Touch tells the listeners when one moved.
function PassService.Publish(player: Player)
	if player.Parent ~= Players then
		return
	end
	local moved = false
	for _, key in PRODUCTS.PassOrder do
		moved = setFlag(player, key, PassService.PerkOn(player, key)) or moved
	end
	local profile = if StatsService.IsLoaded(player) then StatsService.Read(player) else nil
	for key, pack in PACKS do
		local flag = pack.OwnedFlag
		if flag then
			local has = profile ~= nil and profile.Owned.Cosmetics[flag] == true
			moved = setFlag(player, key, has) or moved
		end
	end
	if moved then
		StatsService.Touch(player, "pass")
	end
end

local function checkOwnership(player: Player, passId: number): boolean
	local attempts = PRODUCTS.PassRetryAttempts
	for attempt = 1, attempts do
		local ok, answer = pcall(
			MarketplaceService.UserOwnsGamePassAsync,
			MarketplaceService,
			player.UserId,
			passId
		)
		if ok then
			return answer == true
		end
		warn("[Pass] ownership check try " .. attempt .. " failed: " .. tostring(answer))
		if attempt < attempts then
			task.wait(PRODUCTS.PassRetrySeconds)
		end
		if player.Parent ~= Players then
			return false
		end
	end
	return false
end

-- Join: one check per real id, side by side. A purchase during a check stays on.
function PassService.Load(player: Player)
	local cached: { [string]: boolean } = owned[player] or {}
	owned[player] = cached
	for _, key in PRODUCTS.PassOrder do
		local passId = PASSES[key].PassId
		if isRealId(passId) then
			task.spawn(function()
				local has = checkOwnership(player, passId :: number)
				if has and owned[player] == cached then
					cached[key] = true
					PassService.Publish(player)
				end
			end)
		end
	end
	PassService.Publish(player)
end

local function refusal(player: Player, row: any): string?
	if not PRODUCTS.IsOnSale(row) then
		return "disabled"
	end
	if not PolicyGate.CanBuyRandomItem(player) then
		return "policy"
	end
	if PassService.Owns(player, row.Key) then
		return "owned"
	end
	return nil
end

local function promptFrom(player: Player, key: unknown, rows: { [string]: any })
	if not RateLimiter.Guard(player, "Store_PromptPass", false, false) then
		return
	end
	if not RateLimiter.IsId(key) then
		return
	end
	local row = rows[key :: string]
	if not row then
		return
	end
	local code = refusal(player, row)
	if code then
		StatsService.Result(player, "Error", { code = code, passKey = row.Key })
		return
	end
	promptPass(player, row.PassId)
end

-- Right after a purchase the answer can still read false, so a false is asked again, within a bound.
local function confirmPurchase(player: Player, passId: number): boolean
	local attempts = PRODUCTS.PassConfirmAttempts
	for attempt = 1, attempts do
		if checkOwnership(player, passId) then
			return true
		end
		if player.Parent ~= Players then
			return false
		end
		if attempt < attempts then
			task.wait(PRODUCTS.PassConfirmSeconds)
		end
	end
	return false
end

-- The signal only says a prompt closed, so the pass turns on once Roblox confirms the ownership.
local function onPurchaseFinished(player: Player, passId: number, wasPurchased: boolean)
	if not wasPurchased or player.Parent ~= Players then
		return
	end
	local row = PRODUCTS.PassByPassId[passId]
	if not row or PassService.Owns(player, row.Key) then
		return
	end
	local pending = confirming[player]
	if not pending then
		pending = {}
		confirming[player] = pending
	end
	if pending[passId] then
		return
	end
	pending[passId] = true
	local confirmed = Config.IsStudio or confirmPurchase(player, passId)
	pending[passId] = nil
	local cached = owned[player]
	if not cached then
		return
	end
	if confirmed then
		cached[row.Key] = true
		PassService.Publish(player)
		StatsService.Result(player, "Bought", { pass = row.Key })
	else
		StatsService.Result(player, "PassPending", { pass = row.Key })
	end
end

function PassService.Clear(player: any)
	owned[player] = nil
	confirming[player] = nil
end

-- Studio only (MetaHarness): swaps the join check's answers, so a check sets ownership through
-- DevOwnedPasses alone, whoever is playing. Returns the answers it replaced.
function PassService._TestSwapOwned(
	player: Player,
	answers: { [string]: boolean }?
): { [string]: boolean }?
	assert(Config.IsStudio, "PassService test hook runs in Studio only")
	local prior = owned[player]
	owned[player] = answers
	return prior
end

-- Studio only (MetaHarness C47, C48): the real handler with a stand-in for the Roblox prompt and,
-- when given, stand-in rows.
function PassService._TestPrompt(
	player: Player,
	key: unknown,
	stand: (Player, number) -> (),
	rows: { [string]: any }?
)
	assert(Config.IsStudio, "PassService test hook runs in Studio only")
	local real = promptPass
	promptPass = stand
	local ok, err = pcall(promptFrom, player, key, rows or PASSES)
	promptPass = real
	assert(ok, err)
end

function PassService.Init()
	Net.Get("Store_PromptPass").OnServerEvent:Connect(function(player: Player, key: unknown)
		promptFrom(player, key, PASSES)
	end)
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onPurchaseFinished)
	StatsService.OnChanged(function(player)
		PassService.Publish(player)
	end)
	Players.PlayerAdded:Connect(PassService.Load)
	for _, player in Players:GetPlayers() do
		PassService.Load(player)
	end
	if Config.IsStudio then
		ServerStorage:GetAttributeChangedSignal(DEV_OWNED_ATTRIBUTE):Connect(function()
			for _, player in Players:GetPlayers() do
				PassService.Publish(player)
			end
		end)
	end
end

return PassService
