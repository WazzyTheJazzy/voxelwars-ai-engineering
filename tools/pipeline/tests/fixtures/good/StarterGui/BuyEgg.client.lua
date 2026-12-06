local MarketplaceService = game:GetService("MarketplaceService")
local Remotes = game.ReplicatedStorage.Remotes
local function buy(eggName)
	MarketplaceService:PromptProductPurchase(Player, 123456)
end
Remotes.ForceHatch.OnClientEvent:Connect(function(pets) playAnimation(pets) end)
Remotes.Hatch:InvokeServer(eggName)
return buy
