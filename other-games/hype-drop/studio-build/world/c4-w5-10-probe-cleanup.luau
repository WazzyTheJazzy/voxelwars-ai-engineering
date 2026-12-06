assert(game.GameId == 10772403712 and game.PlaceId == 106505494394351, "wrong place")
-- HYPE DROP cycle 4, world-builder run 5, chunk 10: destroy every temporary instance this run made for the VOLT diagnosis (and the scratch WorldModels of chunks 5-8,
-- which already destroyed themselves) and prove StarterGui is back to its four original ScreenGuis.
local SG = game:GetService("StarterGui")
local removed = {}
for _, container in ipairs({ SG, game:GetService("CoreGui"), game:GetService("ServerStorage"), workspace }) do
	for _, name in ipairs({ "W5_VoltProbe", "W5Scratch", "W5Probe", "W5_VoltStage" }) do
		local x = container:FindFirstChild(name)
		while x do
			table.insert(removed, container.Name .. "." .. name)
			x:Destroy()
			x = container:FindFirstChild(name)
		end
	end
end
local names = {}
for _, c in ipairs(SG:GetChildren()) do table.insert(names, c.Name) end
local parts = 0
for _, i in ipairs(workspace:GetDescendants()) do if i:IsA("BasePart") then parts += 1 end end
return "removed: " .. (#removed == 0 and "nothing" or table.concat(removed, ", ")) .. "\nStarterGui now: " .. table.concat(names, ", ") .. "\nWorkspace BaseParts: " .. parts .. "\nServerStorage children: " .. #game:GetService("ServerStorage"):GetChildren()
