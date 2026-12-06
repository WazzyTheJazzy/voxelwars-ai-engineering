--[[
	WorldClock — server-owned day/night cycle.
	Replicates via ReplicatedStorage attributes:
	  Phase      = "Day" | "Night"
	  PhaseEnds  = workspace:GetServerTimeNow() timestamp when the phase ends
	  PhaseLength= seconds of the current phase
	The client reads these to tween lighting and show the countdown.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local CollectionService = game:GetService("CollectionService")

local Config = require(ReplicatedStorage:WaitForChild("Shared").Config)

local WorldClock = {}
WorldClock.Changed = Instance.new("BindableEvent") -- fires (phase: string)

local dayLength = Config.DAY_LENGTH
local nightLength = Config.NIGHT_LENGTH
if RunService:IsStudio() and Config.STUDIO_FAST_CYCLE then
	dayLength = Config.STUDIO_DAY_LENGTH
	nightLength = Config.STUDIO_NIGHT_LENGTH
end

function WorldClock.isNight(): boolean
	return ReplicatedStorage:GetAttribute("Phase") == "Night"
end

function WorldClock.secondsLeft(): number
	local ends = ReplicatedStorage:GetAttribute("PhaseEnds") or 0
	return math.max(0, ends - workspace:GetServerTimeNow())
end

local function setLamps(on: boolean)
	for _, bulb in CollectionService:GetTagged("NightLight") do
		if bulb:IsA("BasePart") then
			bulb.Material = if on then Enum.Material.Neon else Enum.Material.Glass
			local light = bulb:FindFirstChildOfClass("PointLight")
			if light then
				light.Brightness = if on then 2 else 0
			end
		end
	end
end

local function setPhase(phase: string, length: number)
	ReplicatedStorage:SetAttribute("Phase", phase)
	ReplicatedStorage:SetAttribute("PhaseLength", length)
	ReplicatedStorage:SetAttribute("PhaseEnds", workspace:GetServerTimeNow() + length)
	setLamps(phase == "Night")
	WorldClock.Changed:Fire(phase)
end

local skipRequested: string? = nil

-- Jump straight to "Day" or "Night" (used by the Studio dev tools).
function WorldClock.skipTo(phase: string)
	skipRequested = phase
end

function WorldClock.start()
	task.spawn(function()
		local phase = "Day"
		while true do
			local length = if phase == "Day" then dayLength else nightLength
			setPhase(phase, length)
			local ends = os.clock() + length
			while os.clock() < ends and not skipRequested do
				task.wait(0.25)
			end
			if skipRequested then
				phase = skipRequested
				skipRequested = nil
			else
				phase = if phase == "Day" then "Night" else "Day"
			end
		end
	end)
end

return WorldClock
