local MarketplaceService = game:GetService("MarketplaceService")
local Remotes = game.ReplicatedStorage.Remotes
local function buy(eggName, hatchMode)
	MarketplaceService:PromptProductPurchase(Player, 123456)
	MarketplaceService.PromptPurchaseFinished:Connect(function(_, _, bought)
		if bought then
			Remotes.Hatch:InvokeServer(eggName, hatchMode)
		end
	end)
end
return buy
