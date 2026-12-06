--!strict
--[[
	TrainingPanel (client)
	======================
	The gate's prompt, and the HUD in a Training match (ui/CONTRACT-polish.md), built in code through UIKit. Required
	only with Theme.Polish.Enabled, and shown only while the Player attribute Mode is Training.

	  OpenButton  opens the panel, with a click, a touch or the Panel.Key
	  DpsMeter    total, DPS and time, from Training_Stats
	  Panel       Items: any item (Training_Give). Class: any class, for this arena (Training_SetClass).
	              Dummies: RESET and the fighter (Training_ResetDummies, Training_SetAttacker).
	              In Studio only, never live: Clips plays any AnimationData clip on him, Sounds plays any Sfx row.
	              Above them all, the view: first or third person, for this session (Controllers.MatchCamera).

	It sends only an id or a flag. The server decides everything, and the attributes TrainingClass and
	TrainingAttacker say what is on.

	Release 4 A2b, waiting from Training (Config.Scale.Queue.TrainWhileQueued, read at Init; off, none of this is
	built and nothing listens): a Play tab whose buttons join a mode's queue or leave the one he is in, as a mode card
	does (Queue_Request "Join" with an id from the lobby snapshot, or "Leave"), and beside the meter, while he is
	queued, QueueCard: when his match starts and that he can practise until then, with LEAVE QUEUE. The server
	decides who goes: when his queue launches, his match takes him out of here.

	API: Init(modalChanged), Debug(), _Press(name), _Tab(name), _SetOpen(open): the last three for the Studio checks.
]]

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local AnimationData = require(Shared:WaitForChild("AnimationData"))
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local AnimationPlayer = require(script.Parent:WaitForChild("AnimationPlayer"))
local Icon3D = require(script.Parent:WaitForChild("Icon3D"))
local MatchCamera = require(script.Parent:WaitForChild("MatchCamera"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UI = require(script.Parent:WaitForChild("UI"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))

local player = Players.LocalPlayer
local TRAINING = Config.Training
local PANEL = TRAINING.Panel
local QUEUE_COPY = TRAINING.QueueCopy
local CLASSES = Config.Meta.Classes
local IS_STUDIO = Config.IsStudio
local FULL = UDim2.fromScale(1, 1)
local NO_ICON = ""
local CHEST_ICON = "Item_Chest" -- its atlas cell was drawn from the old art, a latch on every side
local STILL_ICON = { Static = true, NoHover = true }
local TOP_LEFT = Vector2.zero

local TrainingPanel = {}

type Tab =
	{ Name: string, Build: (ScrollingFrame) -> (), Frame: ScrollingFrame?, Button: Instance? }

local gui: ScreenGui? = nil
local panel: Frame? = nil
local classLabel: TextLabel? = nil
local attackerButton: TextButton? = nil
local viewButton: TextButton? = nil
local clipToken = 0
local meterLabels: { [string]: TextLabel } = {}
local clipLabel: TextLabel? = nil
local classButtons: { [string]: Instance } = {}
local tabs: { Tab } = {}
local actions: { [string]: () -> () } = {}
local onModal: (boolean) -> () = function(_open: boolean) end
local stopClip: (() -> ())? = nil
local statsSeen = 0
local lastStats: { number } = { 0, 0, 0 }
local tabOpen: string? = nil
local panelOpen = false
local tabStrip: Frame? = nil
-- Release 4 A2b: the queue while he trains (nil while TrainWhileQueued was off at Init).
local lastLobby: { [string]: any }? = nil -- the last Lobby_Snapshot
local queueCard: Frame? = nil
local queueLine: TextLabel? = nil
local playPage: ScrollingFrame? = nil
local playButtons: { [string]: TextButton } = {}

local function inTraining(): boolean
	return player:GetAttribute("Mode") == TRAINING.ModeId
end

-- Release 4 A2b, waiting from Training: Config.Scale.Queue.TrainWhileQueued under Scale and Scale.Queue.
local function trainWhileQueuedOn(): boolean
	local scale = Config.Scale
	return scale.Enabled and scale.Queue.Enabled and scale.Queue.TrainWhileQueued
end

local function sorted<T>(rows: { [string]: T }): { string }
	local names: { string } = {}
	for name in rows do
		table.insert(names, name)
	end
	table.sort(names)
	return names
end

-- A kit button in a grid or list, whose press is also an action the checks can run by name.
local function button(
	parent: Instance,
	name: string,
	text: string,
	iconKey: string,
	order: number,
	press: () -> ()
): TextButton
	local made = UIKit.PriceButton(parent, {
		Name = name,
		Amount = text,
		IconKey = iconKey,
		LayoutOrder = order,
		AnchorPoint = TOP_LEFT,
		Position = UDim2.new(),
		Size = UDim2.new(1, 0, 0, PANEL.CellHeight),
		Studs = false,
	})
	actions[name] = press
	made.Activated:Connect(press)
	local icon = made:FindFirstChild("Icon")
	if iconKey ~= NO_ICON and icon and icon:IsA("GuiObject") then
		icon.AnchorPoint = Vector2.new(0, icon.AnchorPoint.Y) -- the kit keeps it by the text, which a long name covers
		icon.Position = UDim2.new(0, PANEL.Padding, icon.Position.Y.Scale, 0)
		if iconKey == CHEST_ICON and icon:IsA("ImageLabel") then
			Icon3D.Mount(icon, iconKey, STILL_ICON)
		end
	end
	return made
end

local function hint(parent: Instance, text: string, order: number): TextLabel
	return UIKit.ThickText(parent, {
		Name = "Hint",
		LayoutOrder = order,
		Size = UDim2.new(1, 0, 0, PANEL.RowHeight),
		SizeTier = "Small",
		Text = text,
		TextXAlignment = Enum.TextXAlignment.Left,
	})
end

local function list(parent: Instance)
	UI.Make("UIListLayout", {
		Padding = UDim.new(0, PANEL.Padding),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

local function grid(parent: Instance, columns: number)
	UI.Make("UIGridLayout", {
		CellPadding = UDim2.fromOffset(PANEL.Padding, PANEL.Padding),
		CellSize = UDim2.new(
			1 / columns,
			-PANEL.Padding,
			0,
			if columns > 1 then PANEL.SmallCellHeight else PANEL.CellHeight
		),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = parent,
	})
end

-- ─── The panel's pages ─────────────────────────────────────────────────────

local function buildItems(page: ScrollingFrame)
	grid(page, PANEL.ItemColumns)
	local remote = Net.Get("Training_Give")
	local ids: { string } = {}
	for id, item in Items :: any do
		if type(item) == "table" then
			table.insert(ids, id)
		end
	end
	table.sort(ids, function(a: string, b: string): boolean
		local ka, kb = (Items :: any)[a].Kind, (Items :: any)[b].Kind
		return if ka == kb then a < b else ka > kb -- swords and tools before blocks
	end)
	for order, id in ids do
		button(page, "Give_" .. id, (Items :: any)[id].Name, "Item_" .. id, order, function()
			Sfx.Play("Equip")
			remote:FireServer(id)
		end)
	end
end

local function renderClass()
	local id = player:GetAttribute(TRAINING.ClassAttribute)
	local row = if type(id) == "string" then CLASSES.Rows[id] else nil
	UIKit.SetText(classLabel, string.format(PANEL.ClassOn, if row then row.Name else "-"))
	for classId, made in classButtons do
		UIKit.SetButtonState(made, if classId == id then "AffordableGold" else "Normal")
	end
end

local function buildClass(page: ScrollingFrame)
	list(page)
	local remote = Net.Get("Training_SetClass")
	for order, id in CLASSES.Order do
		local row = CLASSES.Rows[id]
		local holder = UI.Make("Frame", {
			Name = "Class_" .. id,
			BackgroundTransparency = 1,
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, PANEL.RowHeight),
			Parent = page,
		})
		local made = button(holder, "Set_" .. id, row.Name, NO_ICON, order, function()
			Sfx.Play("UiTab")
			remote:FireServer(id)
		end)
		made.Size = UDim2.fromScale(0.42, 1)
		classButtons[id] = made
		local text = hint(holder, row.Desc, order)
		text.Position = UDim2.fromScale(0.45, 0)
		text.Size = UDim2.fromScale(0.55, 1)
	end
	renderClass()
end

local function renderAttacker()
	local on = player:GetAttribute(TRAINING.AttackerAttribute) == true
	if attackerButton then
		UIKit.SetPrice(attackerButton, if on then PANEL.AttackerOn else PANEL.AttackerOff, NO_ICON)
		UIKit.SetButtonState(attackerButton, if on then "AffordableGold" else "Normal")
	end
end

local function buildDummies(page: ScrollingFrame)
	list(page)
	local reset = Net.Get("Training_ResetDummies")
	local attacker = Net.Get("Training_SetAttacker")
	button(page, "ResetDummies", PANEL.ResetText, NO_ICON, 1, function()
		Sfx.Play("UiTab")
		reset:FireServer()
	end)
	hint(page, PANEL.ResetHint, 2)
	attackerButton = button(page, "ToggleAttacker", PANEL.AttackerOff, NO_ICON, 3, function()
		Sfx.Play("UiTab")
		attacker:FireServer(player:GetAttribute(TRAINING.AttackerAttribute) ~= true)
	end)
	hint(page, PANEL.AttackerHint, 4)
	renderAttacker()
end

-- ─── Release 4 A2b: the queue while he trains ──────────────────────────────

-- What a mode card sends: Join with a mode id the snapshot named, or Leave. The server checks both.
local function sendQueue(action: string, modeId: string?)
	Net.Get("Queue_Request"):FireServer(action, modeId)
end

-- The queue he is in, as the last lobby snapshot's mode row, or nil.
local function myQueueRow(): { [string]: any }?
	local snapshot = lastLobby
	if not snapshot or type(snapshot.MyQueue) ~= "string" or type(snapshot.Modes) ~= "table" then
		return nil
	end
	for _, row in snapshot.Modes do
		if type(row) == "table" and row.Id == snapshot.MyQueue then
			return row
		end
	end
	return nil
end

-- When his match starts (the queue's countdown, once one runs) and that he can practise until then.
local function queueText(row: { [string]: any }): string
	local name = tostring(row.Name)
	local countdown = row.Countdown
	if type(countdown) == "number" then
		return string.format(QUEUE_COPY.Next, name, countdown // 60, countdown % 60)
	end
	return string.format(QUEUE_COPY.Waiting, name)
end

local function renderQueue()
	local card = queueCard
	if not card then
		return
	end
	local row = myQueueRow()
	card.Visible = row ~= nil
	UIKit.SetText(queueLine, if row then queueText(row) else "")
end

-- A button for each mode the snapshot lists: JOIN it, or LEAVE the queue he is in, as a mode card does.
local function renderPlay()
	local page = playPage
	local snapshot = lastLobby
	if not page or not snapshot or type(snapshot.Modes) ~= "table" then
		return
	end
	for order, row in snapshot.Modes do
		if type(row) == "table" and type(row.Id) == "string" and type(row.Name) == "string" then
			local id: string = row.Id
			local made = playButtons[id]
			if not made then
				local function press()
					Sfx.Play("UiTab")
					local current = lastLobby
					if current and current.MyQueue == id then
						sendQueue("Leave", nil)
					else
						sendQueue("Join", id)
					end
				end
				local created = button(page, "Queue_" .. id, row.Name, NO_ICON, order + 1, press)
				playButtons[id] = created
				made = created
			end
			local queued = snapshot.MyQueue == id
			UIKit.SetPrice(
				made,
				string.format(if queued then QUEUE_COPY.Joined else QUEUE_COPY.Join, row.Name),
				NO_ICON
			)
			UIKit.SetButtonState(made, if queued then "AffordableGold" else "Normal")
		end
	end
end

local function buildPlay(page: ScrollingFrame)
	list(page)
	hint(page, QUEUE_COPY.PlayHint, 0)
	playPage = page
	renderPlay()
end

-- Beside the meter, as tall as its line and button, so it follows the meter on every screen (on a phone the meter
-- sits lower, under MatchHud's InfoPanel, and a card under it would run off a short screen). Shown while he is queued.
local function buildQueueCard(meter: Instance)
	local pad = PANEL.Padding
	local card = UIKit.Card(meter, {
		Name = "QueueCard",
		GradientKey = PANEL.GradientKey,
		Position = UDim2.new(1, PANEL.QueueGap, 0, 0),
		Size = UDim2.new(1, 0, 0, pad * 3 + PANEL.QueueTextHeight + PANEL.CellHeight),
		Surface = false,
		Visible = false,
	})
	queueCard = card
	queueLine = UIKit.ThickText(card, {
		Name = "Status",
		Position = UDim2.fromOffset(pad, pad),
		Size = UDim2.new(1, -pad * 2, 0, PANEL.QueueTextHeight),
		SizeTier = "Small",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local leave = button(card, "LeaveQueue", QUEUE_COPY.Leave, NO_ICON, 0, function()
		Sfx.Play("UiTab")
		sendQueue("Leave", nil)
	end)
	leave.AnchorPoint = Vector2.new(0, 1)
	leave.Position = UDim2.new(0, pad, 1, -pad)
	leave.Size = UDim2.new(1, -pad * 2, 0, PANEL.CellHeight)
	renderQueue()
end

local function onLobby(info: unknown)
	if type(info) ~= "table" then
		return
	end
	lastLobby = info :: { [string]: any }
	renderQueue()
	renderPlay()
end

local function endClip()
	clipToken += 1
	if stopClip then
		stopClip()
		stopClip = nil
	end
	UIKit.SetText(clipLabel, PANEL.NoClip)
	MatchCamera.ViewClip(false)
end

local function buildClips(page: ScrollingFrame)
	grid(page, PANEL.ClipColumns)
	button(page, "StopClip", PANEL.StopClip, NO_ICON, 0, endClip)
	clipLabel = hint(page, PANEL.NoClip, 1)
	for order, name in sorted((AnimationData :: any).Clips) do
		button(page, "Clip_" .. name, name, NO_ICON, order + 1, function()
			if stopClip then
				stopClip()
			end
			local character = player.Character
			if character then
				stopClip = AnimationPlayer.DebugViewClip(character, name)
				UIKit.SetText(clipLabel, string.format(PANEL.NowPlaying, name))
				MatchCamera.ViewClip(true)
				clipToken += 1
				local mine = clipToken
				local clip = (AnimationData :: any).Clips[name]
				if not clip.Loop then
					task.delay(clip.Length + PANEL.ClipEndSeconds, function()
						if clipToken == mine then
							endClip()
						end
					end)
				end
			end
		end)
	end
end

-- The sound board: Studio's, and so is its module.
local function buildSounds(page: ScrollingFrame)
	require(script.Parent:WaitForChild("SoundBoard")).Build(
		page,
		function(name: string, press: () -> ())
			actions[name] = press
		end
	)
end

-- ─── The frame around them ─────────────────────────────────────────────────

-- What pops when a page comes up. A grid's cells, or a row's button: a row itself sits in a list, where a scale moves the rest.
local function popPage(page: ScrollingFrame)
	local cards: { GuiObject } = {}
	for _, child in page:GetChildren() do
		if child:IsA("GuiObject") and child.Visible then
			local inner = child:FindFirstChildWhichIsA("GuiButton")
			if page:FindFirstChildOfClass("UIGridLayout") then
				table.insert(cards, child)
			elseif not child:IsA("GuiButton") and inner then
				table.insert(cards, inner)
			end
		end
	end
	table.sort(cards, function(a: GuiObject, b: GuiObject): boolean
		return a.LayoutOrder < b.LayoutOrder
	end)
	UIKit.Stagger(panel :: Frame, cards)
end

local function showTab(name: string, moving: boolean?)
	local changed = tabOpen ~= name
	tabOpen = name
	for _, tab in tabs do
		local shown = tab.Name == name
		if shown and not tab.Frame then
			local page: ScrollingFrame = UI.Make("ScrollingFrame", {
				Name = "Page_" .. tab.Name,
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				CanvasSize = UDim2.new(),
				ScrollBarThickness = PANEL.ScrollBar,
				ScrollingDirection = Enum.ScrollingDirection.Y,
				Size = FULL,
				Parent = (panel :: Frame):FindFirstChild("Body"),
			})
			tab.Build(page)
			tab.Frame = page
		end
		local page = tab.Frame
		if page then
			if shown then
				UIKit.PageBack(page)
				page.Visible = true
				if moving then
					popPage(page)
				end
			elseif moving and changed and page.Visible then
				UIKit.FadeOutPage(page)
			else
				UIKit.PageBack(page)
				page.Visible = false
			end
		end
		UIKit.SetButtonState(tab.Button, if shown then "Normal" else "Owned")
		if shown then
			UIKit.SelectTab(tabStrip, tab.Button)
		end
	end
end

local function setOpen(open: boolean)
	local frame = panel
	if not frame or panelOpen == open then
		return
	end
	panelOpen = open
	if open then
		UIKit.OpenPanel(frame)
		showTab(tabOpen or PANEL.TabItems, true)
	else
		UIKit.ClosePanel(frame)
	end
	onModal(open)
end

local function renderView()
	if viewButton then
		local third = MatchCamera.IsThirdPerson()
		UIKit.SetPrice(viewButton, if third then PANEL.ViewThird else PANEL.ViewFirst, NO_ICON)
		UIKit.SetButtonState(viewButton, if third then "AffordableGold" else "Normal")
	end
end

local function buildTabs(bar: Instance)
	for order, tab in tabs do
		local name = "Tab_" .. tab.Name
		tab.Button = UIKit.PriceButton(bar, {
			Name = name,
			Amount = tab.Name,
			IconKey = NO_ICON,
			LayoutOrder = order,
			AnchorPoint = TOP_LEFT,
			Position = UDim2.new(),
			Size = UDim2.new(1 / #tabs, -PANEL.Padding, 1, 0),
			Studs = false,
		})
		local press = function()
			Sfx.Play("UiTab")
			showTab(tab.Name, tabOpen ~= tab.Name or UIKit.Broken("SameTabMoves"))
		end
		actions[name] = press;
		(tab.Button :: TextButton).Activated:Connect(press)
	end
end

local function buildPanel(root: ScreenGui)
	local frame = UIKit.Card(root, {
		Name = "Panel",
		AnchorPoint = Vector2.new(0, 0.5),
		ClipsDescendants = true,
		GradientKey = PANEL.GradientKey,
		Position = PANEL.Position,
		Size = PANEL.Size,
		Surface = false,
		Visible = false,
	})
	UI.Make("UISizeConstraint", { MinSize = PANEL.MinSize, Parent = frame })
	panel = frame
	local header = UIKit.StudHeader(frame, {
		Title = TRAINING.Copy.StartTitle,
		Size = UDim2.new(1, 0, 0, PANEL.HeaderHeight),
	})
	header.ZIndex = 2
	local close = UIKit.CloseX(frame, { ZIndex = 3 })
	close.Modal = true -- frees the mouse in first person while the panel is open
	close.Activated:Connect(function()
		Sfx.Play("UiClose")
		setOpen(false)
	end)
	local pad = PANEL.Padding
	classLabel = UIKit.ThickText(frame, {
		Name = "ClassOn",
		Position = UDim2.fromOffset(pad * 2, PANEL.HeaderHeight + pad),
		Size = UDim2.new(1, -pad * 5 - PANEL.ViewButtonWidth, 0, PANEL.TabHeight - pad),
		SizeTier = "Body",
		TextXAlignment = Enum.TextXAlignment.Left,
	})
	local toggleView = button(frame, "ToggleView", PANEL.ViewFirst, NO_ICON, 0, function()
		Sfx.Play("UiTab")
		MatchCamera.SetThirdPerson(not MatchCamera.IsThirdPerson())
		renderView()
	end)
	toggleView.AnchorPoint = Vector2.new(1, 0)
	toggleView.Position = UDim2.new(1, -pad * 2, 0, PANEL.HeaderHeight + pad)
	toggleView.Size = UDim2.fromOffset(PANEL.ViewButtonWidth, PANEL.TabHeight - pad)
	viewButton = toggleView
	renderView()
	local bar = UI.Make("Frame", {
		Name = "Tabs",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(pad, PANEL.HeaderHeight + PANEL.TabHeight),
		Size = UDim2.new(1, -pad, 0, PANEL.TabHeight),
		Parent = frame,
	})
	tabStrip = bar
	UI.Make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		Padding = UDim.new(0, pad),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = bar,
	})
	buildTabs(bar)
	local top = PANEL.HeaderHeight + 2 * PANEL.TabHeight + pad
	UI.Make("Frame", {
		Name = "Body",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(pad, top),
		Size = UDim2.new(1, -pad * 2, 1, -top - pad),
		Parent = frame,
	})
end

local function trimmed(value: number): string
	return string.format("%.1f", value)
end

local function renderMeter(total: number, dps: number, seconds: number)
	UIKit.SetText(meterLabels.Total, string.format(PANEL.MeterTotal, trimmed(total)))
	UIKit.SetText(meterLabels.Dps, string.format(PANEL.MeterDps, trimmed(dps)))
	UIKit.SetText(meterLabels.Time, string.format(PANEL.MeterTime, trimmed(seconds)))
end

local function buildMeter(root: ScreenGui)
	local meter = UIKit.Card(root, {
		Name = "DpsMeter",
		GradientKey = PANEL.GradientKey,
		Position = PANEL.MeterPosition,
		Size = PANEL.MeterSize,
		Surface = false,
	})
	for i, key in { "Total", "Dps", "Time" } do
		meterLabels[key] = UIKit.ThickText(meter, {
			Name = key,
			Position = UDim2.new(0, PANEL.Padding, (i - 1) / 3, 0),
			Size = UDim2.new(1, -PANEL.Padding * 2, 1 / 3, 0),
			SizeTier = "Small",
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	end
	renderMeter(0, 0, 0)
end

local function onModeChanged()
	local active = inTraining()
	if gui then
		gui.Enabled = active
	end
	if not active then
		setOpen(false)
		endClip()
		statsSeen = 0
		lastStats = { 0, 0, 0 }
		renderMeter(0, 0, 0)
	end
end

function TrainingPanel.Init(modalChanged: (boolean) -> ())
	onModal = modalChanged
	tabs = {
		{ Name = PANEL.TabItems, Build = buildItems },
		{ Name = PANEL.TabClass, Build = buildClass },
		{ Name = PANEL.TabDummies, Build = buildDummies },
	}
	local queueOn = trainWhileQueuedOn() -- Release 4 A2b, read once: a client's Config never changes after load
	if queueOn then
		table.insert(tabs, { Name = PANEL.TabPlay, Build = buildPlay })
	end
	if IS_STUDIO then
		table.insert(tabs, { Name = PANEL.TabClips, Build = buildClips })
		table.insert(tabs, { Name = PANEL.TabSounds, Build = buildSounds })
	end
	local enter = Net.Get("Training_Enter")
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt)
		if prompt.Name == TRAINING.Gate.PromptName then
			enter:FireServer()
		end
	end)

	local root: ScreenGui = UI.Make("ScreenGui", {
		Name = "TrainingHud",
		DisplayOrder = PANEL.DisplayOrder,
		Enabled = false,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	})
	gui = root
	local desktop = UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
	local open = UIKit.PriceButton(root, {
		Name = "OpenButton",
		Amount = if desktop then PANEL.ButtonTextDesktop else PANEL.ButtonTextTouch,
		IconKey = NO_ICON,
		AnchorPoint = TOP_LEFT,
		Position = PANEL.ButtonPosition,
		Size = PANEL.ButtonSize,
		Studs = false,
	})
	local function toggle()
		Sfx.Play(if panelOpen then "UiClose" else "UiOpen")
		setOpen(not panelOpen)
	end
	open.Activated:Connect(toggle)
	buildMeter(root)
	local meterCard = root:FindFirstChild("DpsMeter")
	if queueOn and meterCard then
		buildQueueCard(meterCard)
		Net.Get("Lobby_Snapshot").OnClientEvent:Connect(onLobby)
	end
	buildPanel(root)
	UIKit.BindHoverTree(root)
	-- Theme.Phone.TrainingHud while the viewport is a phone's: clear of MatchHud's InfoPanel at the top left. That
	-- panel grows with the screen's height (RelativeYY, 196x144 up to 260x190), so on a phone the Training button stays
	-- PANEL.PhoneButtonGap right of its Lobby button and the meter PANEL.PhoneMeterGap under the panel, measured live.
	-- The rows are the floor, and the live places at 332 px tall. RestorePhoneRows puts the desktop places back.
	local followToken = 0
	local following: { RBXScriptConnection } = {}
	local function followInfoPanel()
		followToken += 1
		local token = followToken
		for _, connection in following do
			connection:Disconnect()
		end
		table.clear(following)
		if not UIKit.PhoneApplied(root) then
			return
		end
		task.spawn(function()
			local playerGui = player:WaitForChild("PlayerGui")
			local hud = playerGui:FindFirstChild("MatchHud")
				or playerGui:WaitForChild("MatchHud", Config.Meta.UI.BindWaitSeconds)
			local info = if hud then hud:FindFirstChild("InfoPanel") else nil
			local lobby = if info then info:FindFirstChild("LobbyButton") else nil
			local meter = root:FindFirstChild("DpsMeter")
			if
				token ~= followToken
				or not (hud and hud:IsA("ScreenGui"))
				or not (info and info:IsA("GuiObject"))
				or not (lobby and lobby:IsA("GuiObject"))
				or not (meter and meter:IsA("GuiObject"))
			then
				return
			end
			local hudGui = hud :: ScreenGui
			local panelBox = info :: GuiObject
			local lobbyBox = lobby :: GuiObject
			local meterBox = meter :: GuiObject
			local phoneRows = Theme.Phone.TrainingHud
			local openFloor: UDim2 = phoneRows.OpenButton.Position
			local meterFloor: UDim2 = phoneRows.DpsMeter.Position
			local function place()
				if token ~= followToken or not UIKit.PhoneApplied(root) then
					return
				end
				local openX, meterY = openFloor.X.Offset, meterFloor.Y.Offset
				if UIKit.PhoneApplied(hudGui) then
					local origin = hudGui.AbsolutePosition
					local lobbyAt, lobbySize = lobbyBox.AbsolutePosition, lobbyBox.AbsoluteSize
					local panelAt, panelSize = panelBox.AbsolutePosition, panelBox.AbsoluteSize
					local lobbyRight = lobbyAt.X + lobbySize.X - origin.X
					local panelBottom = panelAt.Y + panelSize.Y - origin.Y
					openX = math.max(openX, math.ceil(lobbyRight) + PANEL.PhoneButtonGap)
					meterY = math.max(meterY, math.ceil(panelBottom) + PANEL.PhoneMeterGap)
				end
				open.Position = UDim2.fromOffset(openX, openFloor.Y.Offset)
				meterBox.Position = UDim2.fromOffset(meterFloor.X.Offset, meterY)
			end
			for _, watched in { panelBox, lobbyBox } do
				local moved = watched:GetPropertyChangedSignal("AbsolutePosition")
				local resized = watched:GetPropertyChangedSignal("AbsoluteSize")
				table.insert(following, moved:Connect(place))
				table.insert(following, resized:Connect(place))
			end
			-- MatchHud takes its rows in its own WatchPhone listener, which can run after this one. The attribute
			-- ApplyPhoneRows sets there places these again at once, with no wait for a layout pass to move the panel.
			table.insert(following, hudGui.AttributeChanged:Connect(place))
			place()
		end)
	end
	UIKit.WatchPhone(function(on: boolean)
		if on then
			UIKit.ApplyPhoneRows(root, Theme.Phone.TrainingHud)
		else
			UIKit.RestorePhoneRows(root)
		end
		followInfoPanel()
	end)

	UserInputService.InputBegan:Connect(function(input: InputObject, processed: boolean)
		if processed or not root.Enabled then
			return
		end
		local key = input.KeyCode
		if key == PANEL.Key then
			toggle()
		elseif (key == Enum.KeyCode.Q or key == Enum.KeyCode.Backspace) and panel and panelOpen then
			setOpen(false)
		end
	end)
	Net.Get("Training_Stats").OnClientEvent
		:Connect(function(total: unknown, dps: unknown, seconds: unknown)
			if type(total) == "number" and type(dps) == "number" and type(seconds) == "number" then
				statsSeen += 1
				lastStats = { total, dps, seconds }
				renderMeter(total, dps, seconds)
			end
		end)
	player:GetAttributeChangedSignal("Mode"):Connect(onModeChanged)
	player:GetAttributeChangedSignal(TRAINING.ClassAttribute):Connect(renderClass)
	player:GetAttributeChangedSignal(TRAINING.AttackerAttribute):Connect(renderAttacker)
	onModeChanged()
	renderClass()
	if IS_STUDIO then
		require(script.Parent:WaitForChild("TrainingProbe")).Init(TrainingPanel)
	end
end

-- ─── Studio's checks ───────────────────────────────────────────────────────

function TrainingPanel.Debug(): { [string]: any }
	local names: { string } = {}
	for name in actions do
		table.insert(names, name)
	end
	table.sort(names)
	return {
		enabled = gui ~= nil and gui.Enabled,
		open = panelOpen,
		tab = tabOpen,
		actions = names,
		tabs = #tabs,
		classText = if classLabel then classLabel.Text else nil,
		attackerText = if attackerButton
			then (attackerButton:FindFirstChild("Label") :: TextLabel).Text
			else nil,
		meter = {
			Total = meterLabels.Total and meterLabels.Total.Text,
			Dps = meterLabels.Dps and meterLabels.Dps.Text,
			Time = meterLabels.Time and meterLabels.Time.Text,
		},
		statsSeen = statsSeen,
		lastStats = lastStats,
		-- Release 4 A2b's queue card (nil while TrainWhileQueued was off at Init)
		queue = if queueCard
			then { shown = queueCard.Visible, text = if queueLine then queueLine.Text else nil }
			else nil,
	}
end

function TrainingPanel._SetOpen(open: boolean)
	setOpen(open)
end

function TrainingPanel._Tab(name: string)
	showTab(name, true)
end

function TrainingPanel._Press(name: string): boolean
	local press = actions[name]
	if press then
		press()
	end
	return press ~= nil
end

return TrainingPanel
