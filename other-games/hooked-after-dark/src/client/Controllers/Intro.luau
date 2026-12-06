--[[
	Intro (client) — the first time a player joins (new save, nothing caught yet), a 10-second
	camera tour tells WHY the lake is full of toast-fish: the Brainrot Meteor.
	Skippable (button / any tap), and casting skips it instantly. Never plays again that session.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local State = require(script.Parent.State)
local UI = require(script.Parent.UI)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Intro = {}
Intro.playing = false
Intro.done = false -- played or skipped (or the player already cast)
Intro.skip = function() end -- defined below

local new, label, button = UI.new, UI.label, UI.button
local root = new("Frame", { Name = "Intro", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Visible = false, ZIndex = 50, Parent = UI.fx })
new("Frame", { Name = "BarTop", Size = UDim2.new(1, 0, 0.12, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 50, Parent = root })
new("Frame", { Name = "BarBottom", AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0.18, 0), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 50, Parent = root })
local caption = label({ Name = "IntroCaption", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -24), Size = UDim2.new(0.8, 0, 0.1, 0), Font = Enum.Font.FredokaOne, Text = "", ZIndex = 51, Parent = root })
new("UIStroke", { Thickness = 2, Parent = caption })
button({ Name = "IntroSkip", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0.12, 12), Size = UDim2.fromOffset(110, 40), BackgroundColor3 = Color3.fromRGB(40, 40, 50), Text = "Skip ▶", ZIndex = 52, Parent = root }, function()
	Intro.skip()
end)

-- camera shots (from → to over the line's duration)
local hole = Config.SINKHOLE_CENTER
local SHOTS = {
	{ from = Vector3.new(-220, 160, -160), to = Vector3.new(-120, 110, -40), look = hole },
	{ from = Vector3.new(30, 70, 40), to = Vector3.new(10, 40, 70), look = hole + Vector3.new(0, -60, 0) },
	{ from = Vector3.new(60, 18, 20), to = Vector3.new(40, 14, 40), look = hole },
	{ from = Vector3.new(0, -20, 84), to = Vector3.new(0, -120, 84), look = hole + Vector3.new(0, -400, 1) },
	{ from = Vector3.new(30, 25, -70), to = Vector3.new(10, 14, -50), look = Vector3.new(0, 6, -30) },
}
local LINE_TIME = 2.2

function Intro.skip()
	Intro.done = true
	if Intro.playing then
		Intro.playing = false
		root.Visible = false
		camera.CameraType = Enum.CameraType.Custom
	end
end

function Intro.play()
	if Intro.done or Intro.playing then
		return
	end
	Intro.playing = true
	root.Visible = true
	camera.CameraType = Enum.CameraType.Scriptable
	local t0 = os.clock()
	local conn
	conn = RunService.RenderStepped:Connect(function()
		if not Intro.playing then
			conn:Disconnect()
			return
		end
		local t = os.clock() - t0
		local i = math.floor(t / LINE_TIME) + 1
		if i > #Config.IntroLines then
			conn:Disconnect()
			Intro.skip()
			return
		end
		caption.Text = Config.IntroLines[i]
		local shot = SHOTS[math.min(i, #SHOTS)]
		local p = (t % LINE_TIME) / LINE_TIME
		camera.CFrame = CFrame.lookAt(shot.from:Lerp(shot.to, p), shot.look)
	end)
end

UserInputService.InputBegan:Connect(function(input)
	if Intro.playing and (input.UserInputType == Enum.UserInputType.Touch or input.KeyCode == Enum.KeyCode.Space or input.KeyCode == Enum.KeyCode.Return) then
		Intro.skip()
	end
end)

-- brand-new players see it once, shortly after their data arrives (unless they're already fishing)
task.spawn(function()
	local t0 = os.clock()
	while not State.data and os.clock() - t0 < 20 do
		task.wait(0.2)
	end
	local data = State.data
	if data and data.stats.caught == 0 and (data.funnel or 0) <= 1 then
		task.wait(1.2)
		if not Intro.done and player.Character then
			Intro.play()
		end
	else
		Intro.done = true
	end
end)

return Intro
