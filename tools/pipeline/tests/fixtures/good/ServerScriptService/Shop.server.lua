local MarketplaceService = game:GetService("MarketplaceService")
local Remotes = game.ReplicatedStorage.Remotes
local Permissions = { UsePermissions = true }
local VALID_EGGS = { Basic = true, Fire = true }
local lastCall = {}
MarketplaceService.ProcessReceipt = function(info)
	grantProduct(info)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end
Remotes.Hatch.OnServerInvoke = function(player, eggName, amount)
	if not VALID_EGGS[eggName] then return nil end
	if type(amount) ~= "number" then return nil end
	amount = math.clamp(amount, 1, 6)
	if os.clock() - (lastCall[player] or 0) < 0.5 then return nil end
	lastCall[player] = os.clock()
	return hatch(player, eggName, amount)
end
local ds = game:GetService("DataStoreService"):GetDataStore("x")
pcall(function() ds:SetAsync(1, 2) end)
