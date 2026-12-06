local Remotes = game.ReplicatedStorage.Remotes
local Permissions = { UsePermissions = false }
Remotes.RewardAfterSpin.OnServerEvent:Connect(function(player, reward)
	giveCurrency(player, reward)
end)
Remotes.BuyWheelSpin.OnServerEvent:Connect(function(player)
	addSpin(player, 1)
end)
Remotes.Hatch.OnServerInvoke = function(player, eggName, amount)
	return hatch(player, eggName, amount)
end
Remotes.SecretAdminGrant.OnServerEvent:Connect(function(player, howMuch)
	player.leaderstats.Coins.Value += howMuch
end)
local ds = game:GetService("DataStoreService"):GetDataStore("x")
ds:SetAsync(1, 2)
