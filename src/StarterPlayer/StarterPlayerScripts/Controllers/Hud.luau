--!strict
--[[
	Hud
	===
	Sidebar scoreboard, big center titles, notice feed, the lobby game menu
	(PLAY) and the in-game Leave button. While MatchHud is
	active (Hud.SetMatchHudActive) the sidebar and Leave button hide, and the
	match-end titles and kill lines go to MatchHud instead. Hud.Init(cb, false)
	builds no sidebar, titles or notice feed at all: HubHud, MatchHud and
	MetaUI carry that information, and these remain only as a fallback.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))
local UI = require(script.Parent:WaitForChild("UI"))

local player = Players.LocalPlayer

local Hud = {}

local onModal: (boolean) -> () = function(_modalOpen: boolean) end
local queueRemote = Net.Get("Queue_Request")
local END_TITLES = Config.Meta.MatchHud.EndTitles
local matchHudActive = false
local endMomentsActive = false
local legacyBuilt = false

-- ─── Sidebar ───────────────────────────────────────────────────────────────

local sidebar: Frame
local sideTitle: TextLabel
local sideLines: { TextLabel } = {}

local function buildSidebar(root: ScreenGui)
	sidebar = UI.Make("Frame", {
		Name = "Scoreboard",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.45, 0),
		Size = UDim2.fromOffset(220, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = UI.Panel,
		BackgroundTransparency = 0.45,
		Parent = root,
	}, {
		UI.Corner(4),
		UI.Padding(8),
		UI.Make(
			"UIListLayout",
			{ SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 1) }
		),
	})
	sideTitle = UI.Label({
		LayoutOrder = 0,
		Size = UDim2.new(1, 0, 0, 24),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = UI.Body,
		TextSize = 20,
		TextColor3 = Color3.fromRGB(255, 255, 85),
		Text = "VOXELWARS",
		Parent = sidebar,
	})
end

local function setScoreboard(title: string, lines: { string })
	sideTitle.Text = title
	for i, text in lines do
		local label = sideLines[i]
		if not label then
			label = UI.Label({
				LayoutOrder = i,
				Size = UDim2.new(1, 0, 0, 18),
				TextSize = 15,
				Parent = sidebar,
			})
			sideLines[i] = label
		end
		label.Visible = true
		label.Text = if text == "" then " " else text
	end
	for i = #lines + 1, #sideLines do
		sideLines[i].Visible = false
	end
end

-- ─── Titles ────────────────────────────────────────────────────────────────

local titleLabel: TextLabel
local subtitleLabel: TextLabel
local titleToken = 0

local function buildTitles(root: ScreenGui)
	titleLabel = UI.Label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.3),
		Size = UDim2.new(1, 0, 0, 64),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = UI.Body,
		TextSize = 56,
		TextStrokeTransparency = 0.2,
		TextTransparency = 1,
		Parent = root,
	})
	subtitleLabel = UI.Label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.3, 48),
		Size = UDim2.new(1, 0, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Center,
		FontFace = UI.Body,
		TextSize = 22,
		TextStrokeTransparency = 0.3,
		TextTransparency = 1,
		Parent = root,
	})
end

local function showTitle(text: string, subtitle: string, color: Color3, duration: number)
	titleToken += 1
	local token = titleToken
	titleLabel.Text = text
	titleLabel.TextColor3 = color
	subtitleLabel.Text = subtitle
	local info = TweenInfo.new(0.2)
	for _, l in { titleLabel, subtitleLabel } do
		l.TextTransparency = 1
		l.TextStrokeTransparency = 1
		TweenService:Create(l, info, { TextTransparency = 0, TextStrokeTransparency = 0.3 }):Play()
	end
	task.delay(math.max(0.5, duration), function()
		if token ~= titleToken then
			return
		end
		for _, l in { titleLabel, subtitleLabel } do
			TweenService
				:Create(l, TweenInfo.new(0.5), { TextTransparency = 1, TextStrokeTransparency = 1 })
				:Play()
		end
	end)
end

-- ─── Notices ───────────────────────────────────────────────────────────────

local feed: Frame
local noticeOrder = 0

local function buildFeed(root: ScreenGui)
	feed = UI.Make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 12, 1, -120),
		Size = UDim2.fromOffset(420, 160),
		BackgroundTransparency = 1,
		Parent = root,
	}, {
		UI.Make("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			Padding = UDim.new(0, 2),
		}),
	})
end

local function notice(text: string)
	noticeOrder += 1
	local label = UI.Label({
		LayoutOrder = noticeOrder,
		Size = UDim2.new(1, 0, 0, 20),
		AutomaticSize = Enum.AutomaticSize.Y,
		TextWrapped = true,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.6,
		TextSize = 15,
		Text = " " .. text,
		Parent = feed,
	})
	local children = {}
	for _, c in feed:GetChildren() do
		if c:IsA("TextLabel") then
			table.insert(children, c)
		end
	end
	table.sort(children, function(a, b)
		return a.LayoutOrder < b.LayoutOrder
	end)
	for i = 1, #children - 6 do
		children[i]:Destroy()
	end
	task.delay(7, function()
		if label.Parent then
			local t = TweenService:Create(
				label,
				TweenInfo.new(0.6),
				{ TextTransparency = 1, BackgroundTransparency = 1 }
			)
			t:Play()
			t.Completed:Wait()
			label:Destroy()
		end
	end)
end

-- ─── Modal handling ────────────────────────────────────────────────────────

local menu: Frame
local legacyMenu = true -- the old PLAY button and game menu; off once the hub UI binds
local function refreshModal()
	onModal(menu.Visible)
end

-- ─── Lobby game menu ───────────────────────────────────────────────────────

local playButton: TextButton
local leaveButton: TextButton
local cardList: ScrollingFrame
local cards: { [string]: any } = {}
local lastLobby: any = nil

local function renderLobby(info: any)
	lastLobby = info
	local inMatch = info.InMatch or player:GetAttribute("Mode") ~= nil
	playButton.Visible = legacyMenu and not inMatch
	leaveButton.Visible = inMatch and not matchHudActive
	if inMatch and menu.Visible then
		menu.Visible = false
		refreshModal()
	end
	if info.MyQueue then
		playButton.Text = "IN QUEUE..."
		playButton.BackgroundColor3 = Color3.fromRGB(200, 150, 40)
	else
		playButton.Text = "PLAY"
		playButton.BackgroundColor3 = Color3.fromRGB(60, 160, 70)
	end

	for i, m in info.Modes do
		local card = cards[m.Id]
		if not card then
			local frame = UI.Make("Frame", {
				LayoutOrder = i,
				Size = UDim2.new(1, -8, 0, 70),
				BackgroundColor3 = Color3.fromRGB(32, 32, 40),
				Parent = cardList,
			}, { UI.Corner(6), UI.Stroke(m.Color, 2, 0.4) })
			UI.Make("Frame", {
				Size = UDim2.new(0, 6, 1, 0),
				BackgroundColor3 = m.Color,
				BorderSizePixel = 0,
				Parent = frame,
			}, { UI.Corner(3) })
			local name = UI.Label({
				Position = UDim2.fromOffset(18, 6),
				Size = UDim2.new(1, -150, 0, 24),
				FontFace = UI.Body,
				TextSize = 20,
				TextColor3 = m.Color,
				Text = m.Name,
				Parent = frame,
			})
			local desc = UI.Label({
				Position = UDim2.fromOffset(18, 30),
				Size = UDim2.new(1, -150, 0, 16),
				TextSize = 14,
				FontFace = UI.Body,
				TextColor3 = Color3.fromRGB(200, 200, 210),
				Text = m.Description,
				Parent = frame,
			})
			local status = UI.Label({
				Position = UDim2.fromOffset(18, 48),
				Size = UDim2.new(1, -150, 0, 16),
				TextSize = 13,
				TextColor3 = Color3.fromRGB(150, 150, 160),
				Parent = frame,
			})
			local button = UI.Button({
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(110, 40),
				Text = "JOIN",
				Parent = frame,
			})
			button.Activated:Connect(function()
				if lastLobby and lastLobby.MyQueue == m.Id then
					queueRemote:FireServer("Leave")
				else
					queueRemote:FireServer("Join", m.Id)
				end
			end)
			card = { Name = name, Desc = desc, Status = status, Button = button }
			cards[m.Id] = card
		end
		local s = string.format("Queue %d/%d", m.Queued, m.Min)
		if type(m.Bots) == "number" and m.Bots > 0 then
			s ..= string.format(" (+%d bots)", m.Bots)
		end
		s ..= string.format("  ·  Playing %d", m.Playing)
		if m.Countdown then
			s ..= string.format("  ·  <font color='#ffff55'>Starting in %ds</font>", m.Countdown)
		end
		card.Status.Text = s
		local queued = info.MyQueue == m.Id
		card.Button.Text = if queued then "LEAVE" else "JOIN"
		card.Button.BackgroundColor3 = if queued
			then Color3.fromRGB(190, 60, 60)
			else Color3.fromRGB(60, 160, 70)
	end
end

local function buildMenu(root: ScreenGui)
	playButton = UI.Button({
		Name = "PlayButton",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 56),
		Size = UDim2.fromOffset(200, 50),
		TextSize = 26,
		Text = "PLAY",
		Parent = root,
	})
	leaveButton = UI.Button({
		Name = "LeaveButton",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(12, 56),
		Size = UDim2.fromOffset(120, 32),
		TextSize = 14,
		BackgroundColor3 = Color3.fromRGB(150, 50, 50),
		Text = "LEAVE GAME",
		Visible = false,
		Parent = root,
	})
	leaveButton.Activated:Connect(function()
		queueRemote:FireServer("LeaveMatch")
	end)

	menu = UI.Make("Frame", {
		Name = "GameMenu",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(560, 520),
		BackgroundColor3 = UI.Panel,
		BackgroundTransparency = 0.08,
		Visible = false,
		Parent = root,
	}, { UI.Corner(10), UI.Stroke(Color3.fromRGB(255, 200, 40), 2, 0.3) })
	UI.Label({
		Position = UDim2.fromOffset(20, 12),
		Size = UDim2.new(1, -80, 0, 36),
		FontFace = UI.Body,
		TextSize = 30,
		TextColor3 = Color3.fromRGB(255, 200, 40),
		Text = "PICK A GAME",
		Parent = menu,
	})
	local close = UI.Button({
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 12),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = Color3.fromRGB(150, 50, 50),
		Text = "X",
		Parent = menu,
	})
	close.Modal = true -- frees the mouse in first person while the menu is open
	cardList = UI.Make("ScrollingFrame", {
		Position = UDim2.fromOffset(16, 60),
		Size = UDim2.new(1, -24, 1, -76),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = menu,
	}, {
		UI.Make(
			"UIListLayout",
			{ SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 8) }
		),
	})

	playButton.Activated:Connect(function()
		menu.Visible = not menu.Visible
		refreshModal()
		if menu.Visible then
			queueRemote:FireServer("Refresh")
		end
	end)
	close.Activated:Connect(function()
		menu.Visible = false
		refreshModal()
	end)
end

-- The hub's HubPanels.ModePicker replaces the legacy PLAY menu when present.
function Hud.SetLegacyMenu(enabled: boolean)
	legacyMenu = enabled
	playButton.Visible = enabled and player:GetAttribute("Mode") == nil
	if not enabled and menu.Visible then
		menu.Visible = false
		refreshModal()
	end
end

-- MatchHud owns the in-match HUD: hide the sidebar and the Leave button.
-- endMoments: the Victory / Defeated moments exist, so the legacy end title can hide.
function Hud.SetMatchHudActive(active: boolean, endMoments: boolean?)
	matchHudActive = active
	endMomentsActive = active and endMoments == true
	if legacyBuilt then
		sidebar.Visible = not active
	end
	leaveButton.Visible = player:GetAttribute("Mode") ~= nil and not active
end

-- Opens the legacy game menu (fallback when the hub UI is missing).
function Hud.OpenGameMenu()
	if not legacyMenu then
		return
	end
	menu.Visible = true
	refreshModal()
	queueRemote:FireServer("Refresh")
end

-- Late fallback: builds the sidebar, titles and notice feed once (MatchHud
-- failed to bind); the event handlers already check legacyBuilt.
function Hud.EnableLegacy()
	if legacyBuilt then
		return
	end
	legacyBuilt = true
	local root = UI.Root()
	buildSidebar(root)
	buildTitles(root)
	buildFeed(root)
end

-- ─── Init ──────────────────────────────────────────────────────────────────

function Hud.Init(modalChanged: (boolean) -> (), legacyUi: boolean)
	onModal = modalChanged
	local root = UI.Root()
	if legacyUi then
		legacyBuilt = true
		buildSidebar(root)
		buildTitles(root)
		buildFeed(root)
	end
	buildMenu(root)

	Net.Get("Hud_Scoreboard").OnClientEvent:Connect(function(title: unknown, lines: unknown)
		if legacyBuilt and type(title) == "string" and type(lines) == "table" then
			setScoreboard(title, lines :: { string })
		end
	end)
	Net.Get("Hud_Title").OnClientEvent
		:Connect(function(text: unknown, sub: unknown, color: unknown, duration: unknown)
			if not legacyBuilt then
				return -- MatchHud routes titles
			end
			if endMomentsActive and type(text) == "string" and END_TITLES[text] then
				return -- MatchHud shows the Victory / Defeated moment
			end
			showTitle(
				tostring(text),
				if sub ~= nil then tostring(sub) else "",
				if typeof(color) == "Color3" then color else Color3.new(1, 1, 1),
				if type(duration) == "number" then duration else 2.5
			)
		end)
	Net.Get("Hud_Notice").OnClientEvent:Connect(function(text: unknown, kind: unknown)
		if not legacyBuilt or (matchHudActive and (kind == "Kill" or kind == "FinalKill")) then
			return -- MatchHud.KillFeed / MetaUI's notice banner show these
		end
		notice(tostring(text))
	end)
	Net.Get("Lobby_Snapshot").OnClientEvent:Connect(function(info: unknown)
		if type(info) == "table" then
			renderLobby(info)
		end
	end)
	player:GetAttributeChangedSignal("Mode"):Connect(function()
		if lastLobby then
			lastLobby.InMatch = player:GetAttribute("Mode") ~= nil
			renderLobby(lastLobby)
		end
	end)

	-- Close the menu with Q/Backspace.
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Q or input.KeyCode == Enum.KeyCode.Backspace then
			if menu.Visible then
				menu.Visible = false
				refreshModal()
			end
		end
	end)

	queueRemote:FireServer("Refresh")
end

return Hud
