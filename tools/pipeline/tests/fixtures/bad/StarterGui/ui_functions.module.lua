local MarketplaceService = game:GetService("MarketplaceService")
local Remotes = game.ReplicatedStorage.Remotes
local module = {}
function module.PurchaseFinished(player, id, bought)
	if not bought then return end
	Remotes.BuyWheelSpin:FireServer()
end
MarketplaceService.PromptProductPurchaseFinished:Connect(module.PurchaseFinished)
return module
