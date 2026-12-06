--[[
	Ambience (client) — day/night lighting, Lurker warnings/strikes, server messages.
	Lighting is changed locally on the client (smooth, no network cost); the server only
	replicates the phase + end time.
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local Formulas = require(Shared.Formulas)
local UI = require(script.Parent.UI)
local Fishing = require(script.Parent.Fishing)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local Ambience = {}

---------------------------------------------------------------------------
-- day / night lighting
---------------------------------------------------------------------------
local DAY = {
	brightness = 2.2,
	ambient = Color3.fromRGB(80, 80, 90),
	outdoor = Color3.fromRGB(140, 140, 140),
	tint = Color3.new(1, 1, 1),
	atmoColor = Color3.fromRGB(199, 170, 140),
	atmoDecay = Color3.fromRGB(106, 112, 125),
	water = Color3.fromRGB(20, 70, 80),
}
local NIGHT = {
	brightness = 0.5,
	ambient = Color3.fromRGB(20, 24, 50),
	outdoor = Color3.fromRGB(45, 55, 100),
	tint = Color3.fromRGB(170, 190, 255),
	atmoColor = Color3.fromRGB(40, 55, 90),
	atmoDecay = Color3.fromRGB(15, 20, 45),
	water = Color3.fromRGB(8, 22, 38),
}

local nightAmount = 0
local function lerp(a: number, b: number, t: number): number
	return a + (b - a) * t
end

RunService.RenderStepped:Connect(function(dt)
	local phase = ReplicatedStorage:GetAttribute("Phase") or "Day"
	local ends = ReplicatedStorage:GetAttribute("PhaseEnds") or 0
	local length = ReplicatedStorage:GetAttribute("PhaseLength") or Config.DAY_LENGTH
	local left = math.max(0, ends - workspace:GetServerTimeNow())
	local p = math.clamp(1 - left / length, 0, 1)

	local target
	if phase == "Night" then
		Lighting.ClockTime = (18 + p * 11) % 24 -- 18:00 → 05:00
		target = 1
	else
		Lighting.ClockTime = 5 + p * 13 -- 05:00 → 18:00
		target = if left < Config.DUSK_WARNING then 0.55 else 0
	end
	nightAmount += (target - nightAmount) * math.min(1, dt * 0.6)
	local n = nightAmount

	Lighting.Brightness = lerp(DAY.brightness, NIGHT.brightness, n)
	Lighting.Ambient = DAY.ambient:Lerp(NIGHT.ambient, n)
	Lighting.OutdoorAmbient = DAY.outdoor:Lerp(NIGHT.outdoor, n)
	local cc = Lighting:FindFirstChild("DayNight") :: ColorCorrectionEffect?
	if cc then
		cc.TintColor = DAY.tint:Lerp(NIGHT.tint, n)
		cc.Saturation = -0.15 * n
		cc.Contrast = 0.12 * n
	end
	local atmo = Lighting:FindFirstChildOfClass("Atmosphere")
	if atmo then
		atmo.Density = lerp(0.3, 0.45, n)
		atmo.Color = DAY.atmoColor:Lerp(NIGHT.atmoColor, n)
		atmo.Decay = DAY.atmoDecay:Lerp(NIGHT.atmoDecay, n)
	end
	workspace.Terrain.WaterColor = DAY.water:Lerp(NIGHT.water, n)
end)

ReplicatedStorage:GetAttributeChangedSignal("Phase"):Connect(function()
	if ReplicatedStorage:GetAttribute("Phase") == "Night" then
		UI.banner("🌙 Night falls. Rare fish are biting in deep water… and so is something else.", Color3.fromRGB(170, 190, 255), 6)
	else
		UI.banner("☀ Dawn breaks. The Lurker sinks back into the deep.", Color3.fromRGB(255, 220, 140), 5)
	end
end)

---------------------------------------------------------------------------
-- camera shake
---------------------------------------------------------------------------
local shakeUntil = 0
local shakeStrength = 0
RunService:BindToRenderStep("HADShake", Enum.RenderPriority.Camera.Value + 1, function()
	local now = os.clock()
	if now < shakeUntil then
		local s = shakeStrength * ((shakeUntil - now) / 0.8)
		camera.CFrame *= CFrame.Angles(math.rad((math.random() - 0.5) * s), math.rad((math.random() - 0.5) * s), 0)
	end
end)
function Ambience.shake(strength: number, duration: number)
	shakeStrength = strength
	shakeUntil = os.clock() + duration
end

local function flashVignette(peak: number, duration: number)
	UI.vignette.BackgroundTransparency = peak
	TweenService:Create(UI.vignette, TweenInfo.new(duration), { BackgroundTransparency = 1 }):Play()
end

---------------------------------------------------------------------------
-- Lurker
---------------------------------------------------------------------------
local function localRootIn(cframe: CFrame, size: Vector3): boolean
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root then
		return false
	end
	local rel = cframe:PointToObjectSpace(root.Position)
	return math.abs(rel.X) <= size.X / 2 and math.abs(rel.Z) <= size.Z / 2 and math.abs(rel.Y) <= size.Y / 2
end

Remotes.LurkerWarning.OnClientEvent:Connect(function(zoneName: string, cframe: CFrame, size: Vector3, seconds: number)
	UI.playSound("Warning")
	if localRootIn(cframe, size) then
		UI.warning("⚠ THE WATER BENEATH YOU IS MOVING — RUN! ⚠", seconds)
		-- pulse red while we're inside the zone
		task.spawn(function()
			local t0 = os.clock()
			while os.clock() - t0 < seconds do
				if localRootIn(cframe, size) then
					flashVignette(0.75, 0.45)
				end
				task.wait(0.5)
			end
		end)
	else
		UI.toast("👁 Something stirs near " .. zoneName .. "…", "error")
	end
end)

Remotes.LurkerStrike.OnClientEvent:Connect(function(lostCount: number)
	Fishing.reset()
	UI.playSound("Roar")
	Ambience.shake(6, 0.8)
	flashVignette(0.3, 1.2)
	-- fling toward shore (we own our character's physics)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if root then
		root.AssemblyLinearVelocity = Vector3.new(math.random(-15, 15), 70, -75)
	end
	if lostCount > 0 then
		UI.warning("🦷 THE LURKER TOOK YOUR BAG!", 3)
		UI.showRescue(lostCount)
	else
		UI.warning("🦷 THE LURKER MISSED… barely.", 2.5)
	end
end)

---------------------------------------------------------------------------
-- generic server messages
---------------------------------------------------------------------------
Remotes.Notify.OnClientEvent:Connect(function(text: string, kind: string?)
	UI.toast(text, kind)
end)
Remotes.Announce.OnClientEvent:Connect(function(text: string, color: Color3?)
	UI.banner(text, color, 6)
end)
Remotes.OpenPanel.OnClientEvent:Connect(function(name: string)
	UI.openPanel(name)
end)
Remotes.Sold.OnClientEvent:Connect(function(total: number, count: number)
	UI.playSound("Sell")
	UI.floatText("+💰 " .. Formulas.short(total) .. "  (" .. count .. " fish)", Color3.fromRGB(255, 220, 80))
end)
Remotes.Collected.OnClientEvent:Connect(function(amount: number, offline: boolean)
	if offline then
		UI.banner("👋 Welcome back! Your aquarium earned $" .. Formulas.short(amount) .. " while you were away — collect it on your pad!", Color3.fromRGB(120, 255, 120), 7)
	else
		UI.playSound("Collect")
		UI.floatText("+$" .. Formulas.short(amount), Color3.fromRGB(120, 255, 120))
	end
end)

return Ambience
