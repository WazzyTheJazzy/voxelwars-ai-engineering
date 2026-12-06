--!strict
-- Keeps the on-screen total in sync with leaderstats. Display only.
local Players = game:GetService("Players")

local player = Players.LocalPlayer
local gui = script.Parent
local label = gui:WaitForChild("TotalLabel")

local function bind()
	local leaderstats = player:WaitForChild("leaderstats")
	local clicks = leaderstats:WaitForChild("Clicks")
	if label:IsA("TextLabel") and clicks:IsA("IntValue") then
		label.Text = tostring(clicks.Value)
		clicks.Changed:Connect(function(value)
			label.Text = tostring(value)
		end)
	end
end

bind()
