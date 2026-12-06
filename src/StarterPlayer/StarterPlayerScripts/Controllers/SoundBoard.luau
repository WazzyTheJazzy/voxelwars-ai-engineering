--!strict
--[[
	SoundBoard (client, Studio only)
	================================
	The Training panel's Sounds tab, so Aiden can hear every row and name the bad ones. TrainingPanel requires this only in
	Studio, and only this and the probe require AudioAlternates, so a live client loads neither.

	A section per group of use. Each row shows its key and a short what, a button for the pick and one for each alternate
	(A1, A2). A button plays that sound at the row's volume and speed through the row's group, heard flat rather than from a
	place, and with the row's StopAfter. Pressing an alternate changes nothing: it only auditions. A row plays one sound at a
	time, a loop's button stops it when pressed again, and any section's STOP ALL stops everything. While a long row plays
	the game's own music holds, so it is heard alone.

	API: Build(page, register), Button(key, index), StopAll(), Debug().
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AudioAlternates = require(Shared:WaitForChild("AudioAlternates"))
local Config = require(Shared:WaitForChild("Config"))
local AudioMix = require(script.Parent:WaitForChild("AudioMix"))
local AudioMusic = require(script.Parent:WaitForChild("AudioMusic"))
local UI = require(script.Parent:WaitForChild("UI"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local AUDIO = Config.Audio :: { [string]: any }
local LIMITS = AUDIO.Limits
local PANEL = Config.Training.Panel
local NO_ICON = ""
local BUTTON_HEIGHT = 44
local BUTTON_COLUMNS = 5
local LABEL_HEIGHT = 40
local HEADER_HEIGHT = 44
local STOP_WIDTH = 0.34
local PICK_TEXT = "PICK"
local ALT_TEXT = "A%d"
local STOP_TEXT = "STOP ALL"
local ON_STATE, OFF_STATE = "Owned", "Normal"
local MOMENTS_SECTION = "Moments, as they are"
local MOMENT_NOTE = "a row that stays as it is"

type Audition = { Sound: Sound, Button: Instance, Index: number }

local SoundBoard = {}

local auditions: { [string]: Audition } = {}
local presses = 0
local pressLog: { { [string]: any } } = {}

local function refreshHold()
	local long = false
	for key in auditions do
		local row = AudioMix.Row(key)
		if row and row.Loop then
			long = true
		end
	end
	AudioMusic.SetHeld(long)
end

local function stop(key: string)
	local audition = auditions[key]
	if audition then
		auditions[key] = nil
		UIKit.SetButtonState(audition.Button, OFF_STATE)
		audition.Sound:Destroy()
		refreshHold()
	end
end

local function play(key: string, index: number, button: Instance)
	local row = AudioMix.Row(key) :: AudioMix.Row
	local current = auditions[key]
	local wasThis = current ~= nil and current.Index == index
	stop(key)
	if row.Loop and wasThis then
		return -- a loop's button is its off switch
	end
	local note = AudioAlternates.Rows[key]
	local alt = if index > 0 and note then note.Alts[index] else nil
	local sound = AudioMix.NewLong(key, AudioMix.VoiceFolder(), if alt then alt.Id else nil)
	sound.Name = "Audition_" .. key
	local audition: Audition = { Sound = sound, Button = button, Index = index }
	auditions[key] = audition
	UIKit.SetButtonState(button, ON_STATE)
	sound.Ended:Once(function()
		if auditions[key] == audition then
			stop(key)
		end
	end)
	local stopAfter = row.StopAfter
	if stopAfter then
		task.delay(stopAfter / row.Speed, function()
			if auditions[key] == audition then
				AudioMix.Fade(sound, 0, LIMITS.StopFadeSeconds, function()
					if auditions[key] == audition then
						stop(key)
					end
				end)
			end
		end)
	end
	refreshHold()
	sound:Play()
	table.insert(pressLog, {
		key = key,
		index = index,
		id = sound.SoundId,
		volume = sound.Volume,
		speed = sound.PlaybackSpeed,
		group = if sound.SoundGroup then sound.SoundGroup.Name else "",
		playing = sound.IsPlaying,
	})
end

function SoundBoard.StopAll()
	for key in auditions do
		stop(key)
	end
end

local buttons: { [string]: { [number]: TextButton } } = {}

local function smallButton(parent: Instance, name: string, text: string, order: number): TextButton
	local button = UIKit.PriceButton(parent, {
		Name = name,
		Amount = text,
		IconKey = NO_ICON,
		LayoutOrder = order,
		AnchorPoint = Vector2.zero,
		Position = UDim2.new(),
		Size = UDim2.new(1 / BUTTON_COLUMNS, -PANEL.Padding, 0, BUTTON_HEIGHT),
		Studs = false,
	})
	button:SetAttribute(AUDIO.Click.SkipAttribute, true)
	return button
end

local function header(page: Instance, name: string, order: number)
	local holder = UI.Make("Frame", {
		Name = "Section_" .. name,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
		Parent = page,
	})
	UIKit.ThickText(holder, {
		Name = "Title",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.fromScale(0, 0.5),
		Size = UDim2.fromScale(1 - STOP_WIDTH, 1),
		SizeTier = "Body",
		Text = name,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local button = UIKit.PriceButton(holder, {
		Name = "StopAll",
		Amount = STOP_TEXT,
		IconKey = NO_ICON,
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.fromScale(1, 0.5),
		Size = UDim2.new(STOP_WIDTH, 0, 0, BUTTON_HEIGHT),
		Studs = false,
	})
	button:SetAttribute(AUDIO.Click.SkipAttribute, true)
	button.Activated:Connect(SoundBoard.StopAll)
end

local function rowFrame(
	page: Instance,
	key: string,
	what: string,
	alts: number,
	order: number,
	register: (string, () -> ()) -> ()
)
	local holder = UI.Make("Frame", {
		Name = "Row_" .. key,
		BackgroundTransparency = 1,
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, LABEL_HEIGHT + BUTTON_HEIGHT + PANEL.Padding),
		Parent = page,
	})
	UIKit.ThickText(holder, {
		Name = "What",
		Position = UDim2.new(),
		AnchorPoint = Vector2.zero,
		Size = UDim2.new(1, 0, 0, LABEL_HEIGHT),
		SizeTier = "Small",
		Text = key .. ": " .. what,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local strip = UI.Make("Frame", {
		Name = "Buttons",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(0, LABEL_HEIGHT + PANEL.Padding),
		Size = UDim2.new(1, 0, 0, BUTTON_HEIGHT),
		Parent = holder,
	})
	UI.Make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, PANEL.Padding),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = strip,
	})
	buttons[key] = {}
	for index = 0, alts do
		local text = if index == 0 then PICK_TEXT else string.format(ALT_TEXT, index)
		local button = smallButton(strip, "Play_" .. index, text, index + 1)
		buttons[key][index] = button
		local function press()
			presses += 1
			play(key, index, button)
		end
		button.Activated:Connect(press)
		if index == 0 then
			register("Play_" .. key, press) -- a kit press the panel's checks can run by name
		end
	end
end

function SoundBoard.Build(page: ScrollingFrame, register: (string, () -> ()) -> ())
	UI.Make("UIListLayout", {
		Padding = UDim.new(0, PANEL.Padding),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = page,
	})
	local order = 0
	for _, section in AudioAlternates.Sections do
		order += 1
		header(page, section.Name, order)
		for _, key in section.Rows do
			local note = AudioAlternates.Rows[key]
			order += 1
			rowFrame(page, key, note.Short, #note.Alts, order, register)
		end
	end
	local moments: { string } = {}
	for key in AudioMix.AllRows() do
		if not AudioAlternates.Rows[key] then
			table.insert(moments, key)
		end
	end
	table.sort(moments)
	order += 1
	header(page, MOMENTS_SECTION, order)
	for _, key in moments do
		order += 1
		rowFrame(page, key, MOMENT_NOTE, 0, order, register)
	end
end

-- The button itself, so a check can click where it is.
function SoundBoard.Button(key: string, index: number): TextButton?
	local row = buttons[key]
	return if row then row[index] else nil
end

-- Every press so far, in order, and clears them when asked.
function SoundBoard.PressLog(clear: boolean?): { { [string]: any } }
	local copy = pressLog
	if clear then
		pressLog = {}
	end
	return copy
end

function SoundBoard.Debug(): { [string]: any }
	local playing: { [string]: { [string]: any } } = {}
	local count = 0
	for key, audition in auditions do
		count += 1
		playing[key] = {
			index = audition.Index,
			id = audition.Sound.SoundId,
			volume = audition.Sound.Volume,
			speed = audition.Sound.PlaybackSpeed,
			group = if audition.Sound.SoundGroup then audition.Sound.SoundGroup.Name else "",
			isPlaying = audition.Sound.IsPlaying,
			loaded = audition.Sound.IsLoaded,
			loudness = audition.Sound.PlaybackLoudness,
		}
	end
	return { playing = playing, count = count, presses = presses }
end

return SoundBoard
