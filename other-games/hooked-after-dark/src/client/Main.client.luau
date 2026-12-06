--[[
	Hooked After Dark — client entry point + onboarding.

	Onboarding = the first 60 seconds (the single biggest lever on D1 retention):
	  0-3s   rod auto-equipped, one hint: "face the water and click"
	  3-12s  guaranteed fast bite → scripted RARE catch (server side)
	  12-30s a couple more catches → hint points to the Fish Market
	  30-45s sell → hint + pulsing SHOP button → buy the Oak Rod
	  45-60s night teaser
]]

local Players = game:GetService("Players")
local SocialService = game:GetService("SocialService")
local AvatarEditorService = game:GetService("AvatarEditorService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FishData = require(Shared.FishData)

local Controllers = script.Parent:WaitForChild("Controllers")
local State = require(Controllers.State)
local UI = require(Controllers.UI)
local Fishing = require(Controllers.Fishing)
require(Controllers.Ambience)
require(Controllers.Rainbow) -- rainbow text, rainbow fish, bobbing aquarium fish
require(Controllers.Drop) -- THE DROP dive + dodge minigame
require(Controllers.Raid) -- LURKER RAID HUD
require(Controllers.Intro) -- first-join story intro (the Brainrot Meteor)
require(Controllers.Lake) -- picnic junk drifting into the sinkhole (why the fish are weird)
require(Controllers.DevTools) -- Studio only: DEV panel + on-screen error console

local player = Players.LocalPlayer

---------------------------------------------------------------------------
-- onboarding hints
---------------------------------------------------------------------------
local teaserShown = false
local teaserUntil = 0

-- a glowing guide line from the player to their plot's collect pad (onboarding)
local guideBeam: Beam? = nil
local guideTarget: Instance? = nil
local function setGuide(on: boolean, target: string?)
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local map = workspace:FindFirstChild("Map")
	local pad: BasePart? = nil
	if target == "drop" then
		local sign = map and map:FindFirstChild("DropSign")
		pad = if sign and sign:IsA("BasePart") then sign else nil
	else
		local plotIndex = player:GetAttribute("Plot")
		local plots = map and map:FindFirstChild("Plots")
		local plot = plots and plotIndex and plots:FindFirstChild("Plot" .. tostring(plotIndex))
		local p = plot and plot:FindFirstChild("CollectPad")
		pad = if p and p:IsA("BasePart") then p else nil
	end
	if guideTarget ~= pad and guideBeam then
		guideBeam:Destroy()
		guideBeam = nil
	end
	guideTarget = pad
	if not on or not root or not pad then
		if guideBeam then
			guideBeam:Destroy()
			guideBeam = nil
		end
		return
	end
	if guideBeam and guideBeam.Parent then
		return
	end
	local a0 = Instance.new("Attachment")
	a0.Name = "GuideA0"
	a0.Parent = root
	local a1 = Instance.new("Attachment")
	a1.Name = "GuideA1"
	a1.Parent = pad
	local beam = Instance.new("Beam")
	beam.Name = "GuideBeam"
	beam.Attachment0 = a0
	beam.Attachment1 = a1
	beam.Width0 = 0.8
	beam.Width1 = 0.8
	beam.FaceCamera = true
	beam.Color = ColorSequence.new(Color3.fromRGB(255, 220, 80))
	beam.LightEmission = 1
	beam.Parent = root
	guideBeam = beam
end

local function updateHint()
	local data = State.data
	if not data then
		return
	end
	UI.pulse("Shop", false)
	UI.pulse("Fish", false)
	if os.clock() < teaserUntil then
		return -- keep the teaser on screen
	end
	local guide = false
	local guideTo = "plot"

	if data.stats.caught == 0 then
		if not Fishing.isEquipped() then
			UI.setHint("Press 1 (or tap 🎣) to hold your rod")
		else
			UI.setHint("⬇ Follow the line to THE DROP and CLICK / TAP to drop your line!")
			guide = true
			guideTo = "drop"
		end
	elseif #data.aquarium.fish == 0 and #data.bag > 0 then
		UI.setHint("🐠 Open AQUARIUM and display your fish — it earns money every second!")
		UI.pulse("Fish", true)
	elseif #data.aquarium.fish > 0 and (data.stats.collected or 0) == 0 then
		UI.setHint("💰 Follow the gold line to your plot and step on the pad to collect!")
		guide = true
	elseif #data.ownedRods == 1 and data.rebirths == 0 then
		local price = Config.Rods[2].price
		if data.coins >= price then
			UI.setHint("🎣 Buy the Oak Rod in the SHOP: x2 Power every second!")
			UI.pulse("Shop", true)
		else
			UI.setHint("⚡ Power grows every second → longer casts → rarer fish. Oak Rod: 💰" .. price)
		end
	elseif not teaserShown and data.stats.caught < 40 then
		teaserShown = true
		teaserUntil = os.clock() + 7
		UI.setHint("🌙 Rare fish bite at night in deep water… so does something else.")
		task.delay(7.1, updateHint)
	elseif #data.bag >= data.capacity then
		UI.setHint("🎒 Bag full! Display fish in your AQUARIUM or sell at the Fish Market")
	else
		UI.setHint(nil)
	end
	setGuide(guide, guideTo)
end

State.observe(updateHint)
player.CharacterAdded:Connect(function(character)
	character.ChildAdded:Connect(updateHint)
	character.ChildRemoved:Connect(updateHint)
end)
if player.Character then
	player.Character.ChildAdded:Connect(updateHint)
	player.Character.ChildRemoved:Connect(updateHint)
end

---------------------------------------------------------------------------
-- share moments: invite friends after a big catch, ask for a favorite after a milestone
---------------------------------------------------------------------------
local invitePrompted = false
local favoritePrompted = false

local function promptInvite()
	if invitePrompted then
		return
	end
	invitePrompted = true
	task.delay(3.5, function()
		local ok, canSend = pcall(function()
			return SocialService:CanSendGameInviteAsync(player)
		end)
		if ok and canSend then
			pcall(function()
				SocialService:PromptGameInvite(player)
			end)
		end
	end)
end

local function promptFavorite()
	if favoritePrompted then
		return
	end
	favoritePrompted = true
	task.delay(4, function()
		pcall(function()
			AvatarEditorService:PromptSetFavorite(game.PlaceId, Enum.AvatarItemType.Asset, true)
		end)
	end)
end

Fishing.onCaught = function(info)
	local fish = FishData.byId[info.id]
	if fish and fish.tier >= 4 then -- Legendary+
		promptInvite()
	end
	if fish and fish.tier >= 5 then -- Mythic+
		promptFavorite()
	end
end

local lastRebirths: number? = nil
State.observe(function(data)
	if lastRebirths and data.rebirths > lastRebirths then
		promptFavorite()
	end
	lastRebirths = data.rebirths
end)

print("[Hooked After Dark] client ready")
