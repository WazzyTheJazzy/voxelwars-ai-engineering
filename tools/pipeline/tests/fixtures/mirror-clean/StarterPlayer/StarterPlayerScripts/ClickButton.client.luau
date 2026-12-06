--!strict
-- Wires the counter button to the server. Sends intent only; the server decides.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local remotes = ReplicatedStorage:WaitForChild("Remotes")

local counterGui = playerGui:WaitForChild("CounterGui")
local button = counterGui:WaitForChild("CountButton")

if button:IsA("TextButton") then
	button.Activated:Connect(function()
		remotes.Click_Request:FireServer()
	end)
end
