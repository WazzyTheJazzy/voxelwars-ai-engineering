--[[
	Fishing (client) — input, the reel minigame, and auto-fishing.
	The client only REQUESTS a cast and REPORTS the minigame result. The server decides
	what fish it was and whether the timing is legit.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local Remotes = require(Shared.Remotes)
local Formulas = require(Shared.Formulas)
local State = require(script.Parent.State)
local UI = require(script.Parent.UI)
local Drop = require(script.Parent.Drop)
local Assets = require(Shared.Assets)
local FishPose = require(Shared.FishPose)
local Intro = require(script.Parent.Intro)

local player = Players.LocalPlayer
local rng = Random.new()

local Fishing = {}
Fishing.onCaught = nil :: ((any) -> ())?
Fishing.setAuto = nil :: any

local casting = false -- waiting for server / waiting for bite
local reeling = false -- minigame running
local holding = false
local token: number? = nil
local castStartedAt = 0
local autoOn = false
local minigameConn: RBXScriptConnection? = nil

local function getTool(): Tool?
	local character = player.Character
	local tool = character and character:FindFirstChild("Rod")
	return if tool and tool:IsA("Tool") then tool else nil
end

function Fishing.isEquipped(): boolean
	return getTool() ~= nil
end

local poolFish: Model? = nil
local poolConn: RBXScriptConnection? = nil
local function clearPoolFish()
	if poolConn then
		poolConn:Disconnect()
		poolConn = nil
	end
	if poolFish then
		poolFish:Destroy()
		poolFish = nil
	end
end

function Fishing.reset()
	Drop.cancel()
	clearPoolFish()
	casting = false
	reeling = false
	token = nil
	if minigameConn then
		minigameConn:Disconnect()
		minigameConn = nil
	end
	UI.reel.show(false)
	UI.setStatus(nil)
end

local function bagFull(): boolean
	local data = State.data
	return data ~= nil and #data.bag >= data.capacity
end

function Fishing.cast()
	if casting or reeling or not getTool() or UI.isPanelOpen() or Drop.isActive() then
		return
	end
	local raid = ReplicatedStorage:GetAttribute("RaidState")
	if raid == "active" or raid == "warning" then
		return -- every click is a PULL during the raid
	end
	if bagFull() then
		UI.toast("Your bag is full! Sell at the 💰 Fish Market.", "error")
		return
	end
	Intro.skip() -- casting always wins over the intro
	casting = true
	castStartedAt = os.clock()
	token = nil
	UI.setStatus("Casting…")
	Remotes.Cast:FireServer()
end

---------------------------------------------------------------------------
-- minigame
---------------------------------------------------------------------------
local function runMinigame(myToken: number, tier: number, zoneSize: number)
	reeling = true
	UI.setStatus(nil)
	UI.reel.show(true, if tier >= 5 then "‼ IT'S ENORMOUS — HOLD to reel!" elseif tier >= 4 then "! It's heavy — HOLD to reel!" else "HOLD to raise the line — keep it in the green!")

	local speed = Config.REEL_ZONE_SPEED[tier] or 0.5
	local dartRate = Config.REEL_DART_RATE[tier] or 0
	local zonePos = 0.5
	local zoneTarget = rng:NextNumber(zoneSize / 2, 1 - zoneSize / 2)
	local marker = 0.5
	local progress = Config.REEL_START
	local started = os.clock()

	minigameConn = RunService.RenderStepped:Connect(function(dt)
		-- the fish (green zone) swims toward a target; rarer fish dart around more
		if math.abs(zoneTarget - zonePos) < 0.02 or rng:NextNumber() < dartRate * dt then
			zoneTarget = rng:NextNumber(zoneSize / 2, 1 - zoneSize / 2)
		end
		zonePos += math.clamp(zoneTarget - zonePos, -speed * dt, speed * dt)

		-- the line (white marker): hold = rise, release = sink, constant speed (easy to read)
		marker = math.clamp(marker + (if holding then Config.REEL_LINE_SPEED else -Config.REEL_LINE_SPEED) * dt, 0, 1)

		local inside = math.abs(marker - zonePos) <= zoneSize / 2
		progress += (if inside then Config.REEL_GAIN else -Config.REEL_LOSS) * dt
		UI.reel.update(zonePos, zoneSize, marker, progress, inside)

		local timedOut = os.clock() - started > 20
		if progress >= 1 or progress <= 0 or timedOut then
			local success = progress >= 1
			if minigameConn then
				minigameConn:Disconnect()
				minigameConn = nil
			end
			UI.reel.show(false)
			if token == myToken then
				Remotes.Reel:FireServer(myToken, success, false)
			end
		end
	end)
end

---------------------------------------------------------------------------
-- server events
---------------------------------------------------------------------------
Remotes.CastStarted.OnClientEvent:Connect(function(newToken: number, _target: Vector3?, distance: number?, ledgeName: string?)
	token = newToken
	castStartedAt = os.clock()
	local zone = Config.Zones[Formulas.zoneIndex(distance or 0)]
	UI.setStatus(string.format("🎣 %s pool (%s fish) — waiting for a bite…", ledgeName or "Pool", zone.name))
	UI.playSound("Cast")
end)

Remotes.DropStart.OnClientEvent:Connect(function(info)
	token = info.token
	reeling = true -- busy until Caught / Escaped
	UI.setStatus(nil)
end)

Remotes.CastFailed.OnClientEvent:Connect(function(message: string)
	if Drop.isActive() or reeling then
		return -- a stray reply to an extra click must never cancel the catch in progress
	end
	Fishing.reset()
	if message ~= "" then
		UI.toast(message, "error")
		if autoOn then
			Fishing.setAuto(false)
		end
	end
end)

Remotes.Bite.OnClientEvent:Connect(function(biteToken: number, tier: number, zoneSize: number, info: any)
	if biteToken ~= token then
		return
	end
	UI.playSound("Bite")
	-- the fish breaks the surface of the pool and fights at the bobber
	clearPoolFish()
	if info and info.fishId and info.pool then
		-- the hook hangs just under the bobber; the fish's MOUTH is on it, facing the pull of the
		-- line (toward you), back up (shared/FishPose)
		local bobber = workspace:FindFirstChild(player.Name .. "_Bobber")
		local hookAt = (if bobber and bobber:IsA("BasePart") then bobber.Position else info.pool + Vector3.new(0, 0.2, 0)) + Vector3.new(0, -0.45, 0)
		local m = Assets.fish(info.fishId, 3, CFrame.new(hookAt), info.mutation)
		m.Name = "PoolFish"
		m:SetAttribute("FishId", info.fishId)
		m.Parent = workspace
		poolFish = m
		Drop.splash(hookAt)
		local mouth = FishPose.mouthOffset(m)
		local mouthAttachment = m.PrimaryPart and m.PrimaryPart:FindFirstChild("Mouth")
		local bobberAttachment = bobber and bobber:FindFirstChildOfClass("Attachment")
		if mouthAttachment and mouthAttachment:IsA("Attachment") and bobberAttachment then
			local leader = Instance.new("Beam")
			leader.Name = "Leader"
			leader.Attachment0 = bobberAttachment
			leader.Attachment1 = mouthAttachment
			leader.Width0 = 0.05
			leader.Width1 = 0.05
			leader.FaceCamera = true
			leader.Segments = 1
			leader.Color = ColorSequence.new(Color3.fromRGB(240, 240, 240))
			leader.Parent = m
		end
		local t0 = os.clock()
		poolConn = RunService.RenderStepped:Connect(function()
			if not m.Parent then
				return
			end
			local t = os.clock() - t0
			local tug = math.max(0, math.sin(t * 2.2)) * 0.5 -- yanks the hook up a little
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			local heading = if root and root:IsA("BasePart") then root.Position - hookAt else Vector3.new(0, 0, -1)
			m:PivotTo(FishPose.hooked(hookAt + Vector3.new(0, tug, 0), heading, mouth, t, 1, math.rad(22)))
		end)
	end
	if autoOn then
		reeling = true
		UI.setStatus("🤖 Auto-reeling…")
		task.delay(Config.MIN_REEL_TIME + 0.4, function()
			if token == biteToken then
				Remotes.Reel:FireServer(biteToken, true, true)
			end
		end)
	else
		runMinigame(biteToken, tier, zoneSize)
	end
end)

Remotes.Caught.OnClientEvent:Connect(function(info)
	if poolFish then
		if poolConn then
			poolConn:Disconnect()
			poolConn = nil
		end
		local m = poolFish
		poolFish = nil
		Drop.splash(m:GetPivot().Position, true)
		Drop.flyToPlayer(m)
	end
	Fishing.reset()
	UI.showCatch(info)
	if Fishing.onCaught then
		Fishing.onCaught(info)
	end
end)

Remotes.Escaped.OnClientEvent:Connect(function()
	if poolFish then
		if poolConn then
			poolConn:Disconnect()
			poolConn = nil
		end
		local m = poolFish
		poolFish = nil
		Drop.swimAway(m)
	end
	Fishing.reset()
	UI.toast("It got away…")
end)

---------------------------------------------------------------------------
-- input
---------------------------------------------------------------------------
local HOLD_INPUTS = {
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.Touch] = true,
}
local HOLD_KEYS = {
	[Enum.KeyCode.Space] = true,
	[Enum.KeyCode.ButtonR2] = true,
	[Enum.KeyCode.ButtonA] = true,
}

UserInputService.InputBegan:Connect(function(input, processed)
	if HOLD_INPUTS[input.UserInputType] or HOLD_KEYS[input.KeyCode] then
		if reeling and (not processed or input.UserInputType == Enum.UserInputType.Touch) then
			holding = true
		end
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if HOLD_INPUTS[input.UserInputType] or HOLD_KEYS[input.KeyCode] then
		holding = false
	end
end)

local function hookTool(tool: Instance)
	if not tool:IsA("Tool") or tool.Name ~= "Rod" or tool:GetAttribute("Hooked") then
		return
	end
	tool:SetAttribute("Hooked", true)
	tool.Activated:Connect(Fishing.cast)
	tool.Unequipped:Connect(function()
		if casting or reeling then
			Remotes.CancelCast:FireServer()
		end
		Fishing.reset()
	end)
end

local function onCharacter(character: Model)
	Fishing.reset()
	for _, child in character:GetChildren() do
		hookTool(child)
	end
	character.ChildAdded:Connect(hookTool)
	local backpack = player:WaitForChild("Backpack")
	for _, child in backpack:GetChildren() do
		hookTool(child)
	end
	backpack.ChildAdded:Connect(hookTool)
end
if player.Character then
	task.spawn(onCharacter, player.Character)
end
player.CharacterAdded:Connect(onCharacter)

---------------------------------------------------------------------------
-- auto fishing (unlocked by first rebirth or the Auto-Reel pass; server re-checks)
---------------------------------------------------------------------------
function Fishing.setAuto(on: boolean)
	local data = State.data
	if on and not (data and data.canAuto) then
		return
	end
	autoOn = on
	Drop.auto = on
	UI.setAutoVisual(on)
	UI.toast(if on then "🤖 Auto-fishing ON — face the water!" else "🤖 Auto-fishing OFF")
end
UI.onAutoToggle = function()
	Fishing.setAuto(not autoOn)
end

task.spawn(function()
	while true do
		task.wait(0.5)
		-- safety net: if the server silently cancelled our cast (Lurker, rebirth...), unstick
		if casting and not reeling and not Drop.isActive() and os.clock() - castStartedAt > Config.BITE_TIME_MAX + 5 then
			Fishing.reset()
		end
		if autoOn and not casting and not reeling and getTool() then
			if bagFull() then
				Fishing.setAuto(false)
				UI.toast("🎒 Bag full — auto-fishing paused. Go sell!", "error")
			else
				Fishing.cast()
			end
		end
	end
end)

return Fishing
