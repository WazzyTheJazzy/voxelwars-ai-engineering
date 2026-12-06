--!strict
--[[
	AudioToggles (client)
	=====================
	Two small kit buttons in the hub HUD's lower right, Music and Sound, each showing on or off. Required only with
	Theme.Polish.Enabled. They last the session: nothing is saved, because saving them would change the player data. They
	live in HubHud, so they hide with it. Music mutes the Music group; Sound mutes the others. AudioMix keeps a mute on the
	group itself, so a crossfade, a duck or a rest cannot undo one. On a phone they fold into the hub's Menu tray
	(Theme.Phone.HubHud, MetaUI): built here at the place above, they take their tray row before they first draw when
	the hub's phone rows are on already, so leaving the phone layout returns them to the place above.

	API: Init().
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Theme = require(Shared:WaitForChild("Theme"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))
local UI = require(script.Parent:WaitForChild("UI"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local AUDIO = Config.Audio :: { [string]: any }
local TOGGLES = AUDIO.Toggles
local NO_ICON = ""
local MUSIC_GROUP = "Music"
local HUD_WAIT_SECONDS = 30

local AudioToggles = {}

local initialized = false
local musicOn = true
local soundOn = true

local function setLook(button: Instance, on: boolean, onText: string, offText: string)
	UIKit.SetPrice(button, if on then onText else offText, NO_ICON)
	UIKit.SetButtonState(button, if on then TOGGLES.OnState else TOGGLES.OffState)
end

local function makeButton(
	parent: Instance,
	name: string,
	order: number,
	press: () -> ()
): TextButton
	local button = UIKit.PriceButton(parent, {
		Name = name,
		Amount = "",
		IconKey = NO_ICON,
		LayoutOrder = order,
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Size = TOGGLES.Size,
		Studs = false,
	})
	button.Activated:Connect(press)
	return button
end

local function build(hud: Instance)
	local isTouch = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
	local inset: UDim2 = TOGGLES.Inset
	local width = TOGGLES.Size.X.Offset * 2 + TOGGLES.Gap
	local holder = UI.Make("Frame", {
		Name = TOGGLES.Name,
		AnchorPoint = Vector2.new(1, 1),
		BackgroundTransparency = 1,
		Position = UDim2.new(
			1,
			inset.X.Offset,
			1,
			inset.Y.Offset - (if isTouch then TOGGLES.TouchLift else 0)
		),
		Size = UDim2.fromOffset(width, TOGGLES.Size.Y.Offset),
		Parent = hud,
	})
	UI.Make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, TOGGLES.Gap),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = holder,
	})
	local music: TextButton
	local sound: TextButton
	music = makeButton(holder, "MusicToggle", 1, function()
		musicOn = not musicOn
		AudioMix.SetMuted(MUSIC_GROUP, not musicOn)
		setLook(music, musicOn, TOGGLES.MusicOn, TOGGLES.MusicOff)
	end)
	sound = makeButton(holder, "SoundToggle", 2, function()
		soundOn = not soundOn
		for _, name in AUDIO.SoundToggleGroups do
			AudioMix.SetMuted(name, not soundOn)
		end
		setLook(sound, soundOn, TOGGLES.SoundOn, TOGGLES.SoundOff)
	end)
	setLook(music, musicOn, TOGGLES.MusicOn, TOGGLES.MusicOff)
	setLook(sound, soundOn, TOGGLES.SoundOn, TOGGLES.SoundOff)
	-- Rows already on touch only what is new, so this sets the toggles' tray row and nothing else.
	if UIKit.PhoneApplied(hud) then
		UIKit.ApplyPhoneRows(hud, Theme.Phone.HubHud)
	end
end

function AudioToggles.Init()
	if initialized then
		return
	end
	initialized = true
	local hud = player:WaitForChild("PlayerGui"):WaitForChild("HubHud", HUD_WAIT_SECONDS)
	if hud then
		build(hud)
	end
end

return AudioToggles
