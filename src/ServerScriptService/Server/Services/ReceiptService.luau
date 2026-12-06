--!strict
--[[
	ReceiptService
	==============
	The one and only MarketplaceService.ProcessReceipt handler in the place.
	A pack (its Gems, plus the cosmetics in its Owns row) is granted here and
	nowhere else, through StatsService.CommitReceipt: one UpdateAsync that writes
	the grant and the receipt ledger entry together, so a Roblox retry of the same
	PurchaseId is answered "already granted" and never pays twice. A second Starter
	Pack receipt that raced past the prompt's refusal has a new PurchaseId, so it
	still pays its Gems and Robux is never eaten; Own is a union. The client only
	prompts (StoreService); nothing runs on PromptProductPurchaseFinished.
	A pack whose OwnedFlag is not one of its Owns ids (the Champion Bundle's rowless
	Bundle_Champion) is granted that flag too, so its one-per-account refusal holds.
	Class Kits are Gems only (ClassKitService) and never reach this file.
]]

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))
local StatsService = require(script.Parent:WaitForChild("StatsService"))

type PackGrant = { Key: string?, Gems: number, Owns: { string }?, OwnedFlag: string? }

local ReceiptService = {}

-- The profile ops a pack pays: its Gems, its Owns cosmetics and its OwnedFlag when Owns lacks it.
function ReceiptService.GrantOps(pack: PackGrant): { StatsService.Op }
	local ops: { StatsService.Op } = { { Op = "Add", Path = "Gems", Amount = pack.Gems } }
	local owns = pack.Owns or {}
	for _, id in owns do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	local flag = pack.OwnedFlag
	if flag and not table.find(owns, flag) then
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = flag })
	end
	return ops
end

local function grant(receipt: { [string]: any }, pack: PackGrant?): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(receipt.PlayerId)
	if not player or not pack or not StatsService.IsLoaded(player) then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local purchaseId = tostring(receipt.PurchaseId)
	local ok, status = StatsService.CommitReceipt(player, purchaseId, ReceiptService.GrantOps(pack))
	if not ok then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	if status == "granted" then
		StatsService.Result(player, "Bought", {
			pack = receipt.ProductId,
			gems = pack.Gems,
			key = pack.Key,
			owns = pack.Owns,
		})
	end
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function ReceiptService.Process(receipt: { [string]: any }): Enum.ProductPurchaseDecision
	local productId = receipt.ProductId
	local pack = if type(productId) == "number"
		then Config.Meta.Products.ByProductId[productId]
		else nil
	return grant(receipt, pack)
end

-- Studio only (MetaHarness C31): runs the real grant path with a stand-in pack row.
function ReceiptService._TestProcess(
	receipt: { [string]: any },
	packRow: PackGrant
): Enum.ProductPurchaseDecision
	assert(Config.IsStudio, "ReceiptService test hook runs in Studio only")
	return grant(receipt, packRow)
end

function ReceiptService.Init()
	MarketplaceService.ProcessReceipt = ReceiptService.Process
end

return ReceiptService
