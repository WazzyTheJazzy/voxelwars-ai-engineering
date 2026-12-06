local Remotes = game.ReplicatedStorage.Remotes
local ui = require(script.Parent.ui_functions)
local function spin()
	local reward = pickRewardLocally()
	Remotes.RewardAfterSpin:FireServer(reward)
end
return spin
