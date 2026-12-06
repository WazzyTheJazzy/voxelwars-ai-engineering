--!strict
-- MonetizationService: game passes and developer products. init holds the ONLY assignment of
-- MarketplaceService.ProcessReceipt in the place. Every developer-product grant happens in
-- processReceipt: the grant and its ledger entry land in one PlayerData.update (keyed by PurchaseId,
-- so a retried receipt never pays twice), then PlayerData.saveNow, and PurchaseGranted is returned
-- only after that write landed. Nothing on any client grants anything; clients only prompt.
--
-- Passes: UserOwnsGamePassAsync at join (pcall, PassRetryAttempts), cached per player and mirrored to
-- the Pass_<Key> player attributes; the server-side PromptGamePassPurchaseFinished turns a pass on
-- mid-session (2x Growth settles the growth so far at the old rate first). In Studio only, the
-- ServerStorage attribute DevOwnedPasses ("Growth2x,BrassCan") is OR-ed in, so drills run before the
-- real ids exist. Price_<Key> ReplicatedStorage attributes come from GetProductInfoAsync, only for
-- rows with a real id. No Robux path touches randomness: nothing here needs PolicyService.
-- Drop 1: a paid grant (saved, not a ledger hit) is logged with Analytics.purchase after the publish
-- and the PurchaseThanks notify; the decision, the returns, the ledger and the pass effects are v1's.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local Analytics = require(script.Parent.Analytics)
local GardenService = require(script.Parent.GardenService)
local PlayerData = require(script.Parent.PlayerData)

type Profile = PlayerData.Profile
type Pass = Products.Pass
type DevProduct = Products.DevProduct

local Attr = Content.Attributes
local Tuning = Balance.Monetization

local PASS_GROWTH = "Growth2x"
local DEV_OWNED_PASSES_ATTRIBUTE = "DevOwnedPasses" -- Studio only, set in Edit
local DEV_LIST_KEY_PATTERN = "[^,%s]+" -- each key of "Growth2x, BrassCan"
local NOT_PROCESSED = Enum.ProductPurchaseDecision.NotProcessedYet
local GRANTED = Enum.ProductPurchaseDecision.PurchaseGranted

local MonetizationService = {}

local _initialized = false
local _owned: { [Player]: { [string]: boolean } } = {}
local _confirming: { [Player]: { [number]: boolean } } = {} -- pass ids whose purchase is being confirmed

local function setPassAttribute(player: Player, key: string, owned: boolean)
	if player.Parent == Players then
		player:SetAttribute(Attr.PassPrefix .. key, owned)
	end
end

local function rowIndex<T>(rows: { T }, row: T): number
	return table.find(rows, row) or 0
end

local function passByKey(key: string): Pass?
	for _, row in Products.Passes do
		if row.key == key then
			return row
		end
	end
	return nil
end

local function devProductByKey(key: string): DevProduct?
	for _, row in Products.DevProducts do
		if row.key == key then
			return row
		end
	end
	return nil
end

-- Studio only: the pass keys listed in ServerStorage.DevOwnedPasses.
local function devOwnedPasses(): { [string]: boolean }
	local owned: { [string]: boolean } = {}
	local value = ServerStorage:GetAttribute(DEV_OWNED_PASSES_ATTRIBUTE)
	if type(value) == "string" then
		for key in string.gmatch(value, DEV_LIST_KEY_PATTERN) do
			owned[key] = true
		end
	end
	return owned
end

-- True when the pass is on for this player this session (the join check, a purchase, or Studio's
-- DevOwnedPasses). Unknown means false: a failed check under-credits, never over-credits.
function MonetizationService.ownsPass(player: Player, key: string): boolean
	local owned = _owned[player]
	return owned ~= nil and owned[key] == true
end

local function checkOwnership(player: Player, gamePassId: number): boolean
	for attempt = 1, Tuning.PassRetryAttempts do
		local ok, result = pcall(
			MarketplaceService.UserOwnsGamePassAsync,
			MarketplaceService,
			player.UserId,
			gamePassId
		)
		if ok then
			return result == true
		end
		warn("MonetizationService: pass check try " .. attempt .. " failed: " .. tostring(result))
		if attempt < Tuning.PassRetryAttempts then
			task.wait(Tuning.PassRetrySeconds)
		end
		if player.Parent ~= Players then
			return false
		end
	end
	return false
end

-- Join, after markReady and before GardenService.onJoin (its offline credit uses the rate). Yields
-- until every pass check has answered. The checks run side by side, so a slow or failing
-- MarketplaceService delays the join by one retry chain, not one chain per pass.
function MonetizationService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local owned = _owned[player]
	if owned == nil then
		owned = {}
		_owned[player] = owned
	end
	local devOwned = if RunService:IsStudio() then devOwnedPasses() else {}
	local checked: { [string]: boolean } = {}
	local pending = 0
	for _, row in Products.Passes do
		if devOwned[row.key] == true then
			checked[row.key] = true
		elseif Products.isRealId(row.gamePassId) then
			pending += 1
			task.spawn(function()
				local ok, has = pcall(checkOwnership, player, row.gamePassId)
				checked[row.key] = ok and has == true
				pending -= 1
			end)
		end
	end
	while pending > 0 do
		RunService.Heartbeat:Wait()
		if player.Parent ~= Players or _owned[player] ~= owned then
			return
		end
	end
	if player.Parent ~= Players or _owned[player] ~= owned then
		return
	end
	for _, row in Products.Passes do
		-- a purchase during the check stays on
		owned[row.key] = owned[row.key] == true or checked[row.key] == true
	end
	for _, row in Products.Passes do
		setPassAttribute(player, row.key, owned[row.key] == true)
	end
end

-- A pass turned on mid-session (a purchase, or Studio's PassGrant).
local function activatePass(player: Player, row: Pass)
	if player.Parent ~= Players then
		return
	end
	local owned = _owned[player]
	if owned == nil then
		owned = {}
		_owned[player] = owned
	end
	if owned[row.key] then
		return
	end
	if row.key == PASS_GROWTH then
		GardenService.settle(player) -- the growth so far at the old rate
	end
	owned[row.key] = true
	setPassAttribute(player, row.key, true)
	GardenService.publish(player) -- the pass slot opens; SlotsUnlocked
	GardenService.notify(player, "PassActive", rowIndex(Products.Passes, row))
end

-- The signal reports a prompt the client closed, so the pass turns on only once Roblox confirms the
-- ownership (UserOwnsGamePassAsync answers true after an in-game purchase). Studio test purchases
-- cannot be confirmed, so Studio trusts the signal. A failed check leaves the pass to the next join.
local function onPassPurchaseFinished(player: Player, gamePassId: number, wasPurchased: boolean)
	if not wasPurchased or player.Parent ~= Players then
		return
	end
	local row = Products.PassById[gamePassId]
	if row == nil or MonetizationService.ownsPass(player, row.key) then
		return
	end
	local pending = _confirming[player]
	if pending == nil then
		pending = {}
		_confirming[player] = pending
	end
	if pending[gamePassId] then
		return -- one confirmation per pass at a time
	end
	pending[gamePassId] = true
	local confirmed = RunService:IsStudio() or checkOwnership(player, gamePassId)
	pending[gamePassId] = nil
	if confirmed then
		activatePass(player, row)
	end
end

-- Keep the newest ReceiptLedgerSize entries (oldest time first out; ties by key). Inside a mutator.
local function trimLedger(receipts: { [string]: number })
	local keys: { string } = {}
	for key in receipts do
		table.insert(keys, key)
	end
	local excess = #keys - Tuning.ReceiptLedgerSize
	if excess <= 0 then
		return
	end
	table.sort(keys, function(a: string, b: string): boolean
		local aTime, bTime = receipts[a], receipts[b]
		if aTime ~= bTime then
			return aTime < bTime
		end
		return a < b
	end)
	for index = 1, excess do
		receipts[keys[index]] = nil
	end
end

-- The grant: one update holds the ledger check, the grant and the ledger entry; then the save. The
-- second result is true when this call paid (false for a receipt already in the ledger). A receipt
-- that arrives while the profile loads (Roblox re-sends pending receipts at join) waits for it.
local function grantReceipt(
	player: Player,
	row: DevProduct,
	purchaseKey: string
): (Enum.ProductPurchaseDecision, boolean)
	if not PlayerData.waitForWritable(player, Tuning.ReceiptLoadWaitSeconds) then
		return NOT_PROCESSED, false
	end
	local paid = false
	local endingCoins = 0
	local endingTokens = 0
	local updated = PlayerData.update(player, function(draft: Profile)
		paid = false
		endingCoins = 0
		endingTokens = 0
		if draft.receipts[purchaseKey] ~= nil then
			return -- already granted: idempotent
		end
		draft.coins += row.coins or 0
		draft.growTokens += row.growTokens or 0
		endingCoins = draft.coins
		endingTokens = draft.growTokens
		draft.receipts[purchaseKey] = os.time()
		trimLedger(draft.receipts)
		paid = true
	end)
	if not updated then
		return NOT_PROCESSED, false
	end
	if not PlayerData.saveNow(player) then
		return NOT_PROCESSED, false -- Roblox retries; the ledger stops a second grant
	end
	GardenService.publish(player)
	if paid then
		GardenService.notify(player, "PurchaseThanks", rowIndex(Products.DevProducts, row))
		Analytics.purchase(
			player,
			row.key,
			row.coins or 0,
			row.growTokens or 0,
			endingCoins,
			endingTokens
		)
	end
	return GRANTED, paid
end

local function handleReceipt(receiptInfo: { [string]: any }): Enum.ProductPurchaseDecision
	local playerId = receiptInfo.PlayerId
	local productId = receiptInfo.ProductId
	local purchaseId = receiptInfo.PurchaseId
	if type(playerId) ~= "number" or type(productId) ~= "number" or purchaseId == nil then
		return NOT_PROCESSED
	end
	local player = Players:GetPlayerByUserId(playerId)
	local row = Products.ById[productId]
	if player == nil or row == nil then
		return NOT_PROCESSED
	end
	local decision = grantReceipt(player, row, tostring(purchaseId))
	return decision
end

-- MarketplaceService.ProcessReceipt. NotProcessedYet until the profile is Ready and the write landed.
function MonetizationService.processReceipt(
	receiptInfo: { [string]: any }
): Enum.ProductPurchaseDecision
	local ok, decision = pcall(handleReceipt, receiptInfo)
	if ok then
		return decision
	end
	warn("MonetizationService: receipt handling threw: " .. tostring(decision))
	return NOT_PROCESSED
end

local function publishPrice(key: string, id: number, infoType: Enum.InfoType): boolean
	for attempt = 1, Tuning.PassRetryAttempts do
		local ok, info =
			pcall(MarketplaceService.GetProductInfoAsync, MarketplaceService, id, infoType)
		if ok and type(info) == "table" and type(info.PriceInRobux) == "number" then
			ReplicatedStorage:SetAttribute(Attr.PricePrefix .. key, info.PriceInRobux)
			return true
		end
		warn(
			"MonetizationService: price of "
				.. key
				.. " try "
				.. attempt
				.. " failed: "
				.. tostring(info)
		)
		if attempt < Tuning.PassRetryAttempts then
			task.wait(Tuning.PassRetrySeconds)
		end
	end
	return false
end

type PriceRow = { key: string, id: number, infoType: Enum.InfoType }

-- Price_<Key> for every row with a real id (a hidden row gets none). Runs in its own thread; a row
-- whose lookup failed is tried again every PriceRetryRoundSeconds until it is set, so a failure at
-- server start never hides that Store row for the server's whole life.
local function publishPrices()
	local pending: { PriceRow } = {}
	for _, row in Products.Passes do
		if Products.isRealId(row.gamePassId) then
			table.insert(
				pending,
				{ key = row.key, id = row.gamePassId, infoType = Enum.InfoType.GamePass }
			)
		end
	end
	for _, row in Products.DevProducts do
		if Products.isRealId(row.productId) then
			table.insert(
				pending,
				{ key = row.key, id = row.productId, infoType = Enum.InfoType.Product }
			)
		end
	end
	while #pending > 0 do
		local failed: { PriceRow } = {}
		for _, row in pending do
			if not publishPrice(row.key, row.id, row.infoType) then
				table.insert(failed, row)
			end
		end
		pending = failed
		if #pending > 0 then
			task.wait(Tuning.PriceRetryRoundSeconds)
		end
	end
end

function MonetizationService.clear(player: Player)
	_owned[player] = nil
	_confirming[player] = nil
end

-- Binds the one ProcessReceipt, the pass purchase signal and the price lookup, and hands
-- GardenService the pass lookup. Main runs it last.
function MonetizationService.init()
	if _initialized then
		return
	end
	_initialized = true
	GardenService.setPassLookup(MonetizationService.ownsPass)
	MarketplaceService.ProcessReceipt = MonetizationService.processReceipt
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(onPassPurchaseFinished)
	task.spawn(publishPrices)
end

-- Studio only; only Main's DevHooks reaches it. Receipt(key, purchaseId) runs the real grant for a
-- developer-product row by key (ids may still be 0); PassGrant(key) turns a pass on as a purchase
-- would. Each returns a short string.
function MonetizationService.dev(
	op: string,
	player: Player,
	first: unknown,
	second: unknown
): string
	if not RunService:IsStudio() then
		error("MonetizationService.dev is Studio only")
	end
	if op == "Receipt" then
		if type(first) ~= "string" or (type(second) ~= "string" and type(second) ~= "number") then
			return "bad arguments"
		end
		local row = devProductByKey(first)
		if row == nil then
			return "no product " .. first
		end
		local decision, paid = grantReceipt(player, row, tostring(second))
		return decision.Name
			.. (if decision == GRANTED and not paid then " (already in ledger)" else "")
	elseif op == "PassGrant" then
		if type(first) ~= "string" then
			return "bad arguments"
		end
		local row = passByKey(first)
		if row == nil then
			return "no pass " .. first
		end
		activatePass(player, row)
		return "granted " .. row.key
	end
	return "unknown op"
end

return table.freeze(MonetizationService)
