--!strict
--[[
	ClientMain (LocalScript)
	========================
	Boots the client controllers. The hub UI (MetaUI) replaces the legacy PLAY
	menu when StarterGui ships HubPanels, and MatchHud replaces the legacy
	in-match HUD when StarterGui ships MatchHud; menus from either side share
	one modal state (interaction off, mouse free, the touch buttons hidden).
	Release 3 Wave 1: with Config.Gameplay's Debris on at boot, Controllers.FeelFx (block chips and crit sparks) starts
	beside the others; missing or failing, it warns and the boot goes on without it.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")
local UserInputService = game:GetService("UserInputService")

local Theme = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Theme"))
local Config = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("Config"))

local Controllers = script.Parent:WaitForChild("Controllers")
local Hotbar = require(Controllers:WaitForChild("Hotbar"))
local Interact = require(Controllers:WaitForChild("Interact"))
local Hud = require(Controllers:WaitForChild("Hud"))
local Meta = require(Controllers:WaitForChild("Meta"))
local MetaUI = require(Controllers:WaitForChild("MetaUI"))
local MatchHud = require(Controllers:WaitForChild("MatchHud"))
local ItemShop = require(Controllers:WaitForChild("ItemShop"))
local HubFx = require(Controllers:WaitForChild("HubFx"))
local CharacterSkin = require(Controllers:WaitForChild("CharacterSkin"))
local AnimationPlayer = require(Controllers:WaitForChild("AnimationPlayer"))
local UI = require(Controllers:WaitForChild("UI"))
local TouchActions = require(Controllers:WaitForChild("TouchActions"))

-- HubHud and MatchHud own the screen; the legacy sidebar, hotbar, titles and
-- notice strip are built only when either gui is missing (fallback).
local modernUi = StarterGui:FindFirstChild("HubHud") ~= nil
	and StarterGui:FindFirstChild("MatchHud") ~= nil
task.spawn(UI.PreloadFonts)

-- Our own hotbar and health bar replace Roblox's.
task.spawn(function()
	for _ = 1, 10 do
		local ok = pcall(function()
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
			StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
		end)
		if ok then
			break
		end
		task.wait(0.5)
	end
end)

Hotbar.Init(not modernUi)
Interact.Init(Hotbar.GetSelected)
CharacterSkin.Init()
AnimationPlayer.Init(Interact)
if Theme.Polish.Enabled then
	task.spawn(function()
		require(Controllers:WaitForChild("Stance")).Init()
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("ViewModel")).Init(Interact)
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("BowRig")).Init(Interact)
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("ArrowFlight")).Init(Interact)
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("Audio")).Init(Interact, Hotbar, AnimationPlayer)
	end)
	-- Slice 5: this client's lighting, the hub's living world and its mode statues (ui/CONTRACT-polish.md).
	task.spawn(function()
		require(Controllers:WaitForChild("HubLighting")).Init()
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("HubWorldFx")).Init()
	end)
	-- Slice 11 (roblox-architect-slice11-vfx.md): auras, trail streams and the item, kill and win effects. Studio only
	-- until Release 2 (Theme.KitArt), so a live client never requires it.
	if Theme.KitArt.Enabled then
		task.spawn(function()
			require(Controllers:WaitForChild("CosmeticFx")).Init()
		end)
	end
	-- The Vault's display chests: in the town only, they breathe, notice the Chests prompt and answer this player.
	task.spawn(function()
		require(Controllers:WaitForChild("HubShowpieces")).Init()
	end)
	task.spawn(function()
		require(Controllers:WaitForChild("ModeStatues")).Init()
	end)
end
-- Release 3 Wave 1 (Config.Gameplay.Debris): block chips and crit sparks, local to this client. Read once at boot.
if Config.Gameplay.Enabled and Config.Gameplay.Debris.Enabled then
	task.spawn(function()
		local module = Controllers:WaitForChild("FeelFx", Config.Gameplay.Debris.ModuleWaitSeconds)
		if module and module:IsA("ModuleScript") then
			local ok, err = pcall(function()
				(require(module) :: any).Init(Interact)
			end)
			if not ok then
				warn("[ClientMain] FeelFx failed:", err)
			end
		end
	end)
end
-- While this shows, a mouse the camera has locked is free: a visible Modal button is what the engine looks for. It has
-- its own gui so every menu that reports below is covered, and it is one see-through pixel so it takes no clicks.
local menuMouse = Instance.new("ScreenGui")
menuMouse.Name = "MenuMouse"
menuMouse.Enabled = false
menuMouse.ResetOnSpawn = false
local menuMouseButton = Instance.new("TextButton")
menuMouseButton.Name = "Button"
menuMouseButton.Size = UDim2.fromOffset(1, 1)
menuMouseButton.BackgroundTransparency = 1
menuMouseButton.Text = ""
menuMouseButton.AutoButtonColor = false
menuMouseButton.Selectable = false
menuMouseButton.Modal = true
menuMouseButton.Parent = menuMouse
menuMouse.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

local hudModal, metaModal, shopModal, trainingModal = false, false, false, false
local matchCamera: any = nil
local function applyModal()
	local open = hudModal or metaModal or shopModal or trainingModal
	Interact.SetEnabled(not open)
	TouchActions.SetModal(open)
	menuMouse.Enabled = open
	-- Free the mouse while a menu is open (matters in first person / shift lock).
	if matchCamera then
		matchCamera.SetModal(open) -- it hides the arrow in a match with no menu open
	else
		UserInputService.MouseIconEnabled = true
	end
end
if Theme.Polish.Enabled then
	task.spawn(function()
		local module = require(Controllers:WaitForChild("MatchCamera"))
		module.Init()
		matchCamera = module
		applyModal()
		-- The town's rooms: their roofs fade and the zoom stays inside. It waits for the town, so the slice 5 hub runs it
		-- idle.
		require(Controllers:WaitForChild("InteriorFade")).Init()
	end)
end

Hud.Init(function(modalOpen: boolean)
	hudModal = modalOpen
	applyModal()
end, not modernUi)
if StarterGui:FindFirstChild("HubPanels") then
	Hud.SetLegacyMenu(false)
end

Meta.Init()
task.spawn(function()
	local bound = MetaUI.Init(function(modalOpen: boolean)
		metaModal = modalOpen
		applyModal()
	end, modernUi)
	Hud.SetLegacyMenu(not bound)
end)
task.spawn(function()
	if not MatchHud.Init(modernUi) and modernUi then
		-- MatchHud never reached PlayerGui: bring the legacy HUD back.
		Hotbar.EnableLegacy()
		Hud.EnableLegacy()
	end
end)
task.spawn(function()
	ItemShop.Init(function(modalOpen: boolean)
		shopModal = modalOpen
		applyModal()
	end)
end)
task.spawn(HubFx.Init)
-- Phones and tablets: the two mouse buttons as two buttons in MatchHud, in a match and in Training.
task.spawn(function()
	TouchActions.Init(Interact, Hotbar)
end)
-- On a phone: your own name tag hidden, others' nearer (the HUD rows are MetaUI's and MatchHud's).
task.spawn(function()
	require(Controllers:WaitForChild("PhoneLayout")).Init()
end)
if Theme.Polish.Enabled then
	task.spawn(function()
		require(Controllers:WaitForChild("TrainingPanel")).Init(function(modalOpen: boolean)
			trainingModal = modalOpen
			applyModal()
		end)
	end)
end

return
