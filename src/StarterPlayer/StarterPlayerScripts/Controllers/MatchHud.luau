--!strict
--[[
	MatchHud (client)
	=================
	Wires StarterGui.MatchHud (experience-designer build, ui/08-matchhud.luau) and
	the match Moments (Countdown, Victory, Defeated) by Name. Enabled only while the
	Player attribute Mode is set; the legacy hotbar, sidebar and Leave button hide
	while it is up, so one HUD is on screen.
	  Hotbar     mirrors the Hotbar controller (InventoryService state); a click selects
	  Hearts     Humanoid health, ArmorRow the Armor attribute
	  XpBar      AccountXp / AccountXpNext / AccountLevel (never hub gold)
	  InfoPanel  parsed from Hud_Scoreboard; Resources from the Bed Wars attributes;
	             LobbyButton and the L key send LeaveMatch
	  KillFeed   Hud_Notice lines the server tags "Kill" or "FinalKill" (the killer's Kill Message);
	             with MatchHud.Init(true) every in-match notice and title (bed news,
	             start lines, ELIMINATED) lands here and the legacy strip is not built
	  Moments    Countdown from MatchStartedAt and the mode's Grace (GO alone when the
	             mode has none); end and elimination titles go to Controllers.Rewards,
	             with a feed line if those moments are missing
	  Phone      while UIKit.IsPhone() the gui takes Theme.Phone.MatchHud (hearts and armour on one row, the
	             panel and the feed in the top corners) and the feed shows KillFeedLinesPhone lines
	Display only: every decision stays on the server.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Items = require(Shared:WaitForChild("Items"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))
local Hotbar = require(script.Parent:WaitForChild("Hotbar"))
local Hud = require(script.Parent:WaitForChild("Hud"))
local RewardFx = require(script.Parent:WaitForChild("RewardFx"))
local Rewards = require(script.Parent:WaitForChild("Rewards"))
local Sfx = require(script.Parent:WaitForChild("Sfx"))
local UIKit = require(script.Parent:WaitForChild("UIKit"))
local Icon3D = if Theme.Voxel3D.Enabled then require(script.Parent:WaitForChild("Icon3D")) else nil

local player = Players.LocalPlayer
local META = Config.Meta
local MH = META.MatchHud
local STILL_ICON = { Static = true, NoHover = true } -- hotbar and Resources: no work while nothing changes

local SLOT_COUNT = Config.Inventory.SlotCount
local TIMER_PATTERN = "(%d+:%d%d)"
local COUNT_SLACK = 0.05 -- seconds; keeps a late wake-up from repeating a number

local MatchHud = {}

local gui: ScreenGui? = nil
local moments: Instance? = nil
local queueRemote = Net.Get("Queue_Request")
local warned: { [string]: boolean } = {}
local modeNames: { [string]: string } = {}
local maxArmor = 0
for _, reduction in Config.ArmorLevels do
	maxArmor = math.max(maxArmor, reduction)
end

local killLines: { { Text: string, Mine: boolean, Frame: Color3? } } = {}
local settledSlot: number? = nil
local killToken = 0
local bedStates: { [string]: string } = {}
local healthConn: RBXScriptConnection? = nil
local lastHealth = 0
local countdownToken = 0

local routeAll = false
local slotScales: { [number]: number } = {}
local rowFilled: { [string]: number } = {}
local slotShown: { [number]: { Id: string, Count: number } } = {}
local resourcesShown: { [string]: number } = {}
local xpLevel: number? = nil

local function warnOnce(name: string)
	if not warned[name] then
		warned[name] = true
		warn("[MatchHud] missing " .. name)
	end
end

local function find(root: Instance?, path: string): Instance?
	local node = root
	for part in string.gmatch(path, "[^%.]+") do
		if not node then
			return nil
		end
		node = node:FindFirstChild(part)
	end
	if not node then
		warnOnce(path)
	end
	return node
end

local function setText(inst: Instance?, text: string)
	if not inst then
		return
	end
	local label = inst:FindFirstChild("Label")
	local target = if inst:IsA("GuiButton") and label then label else inst
	UIKit.SetText(target, text)
end

local function setVisible(inst: Instance?, visible: boolean)
	if inst and inst:IsA("GuiObject") then
		inst.Visible = visible
	end
end

local function setBackground(inst: Instance?, color: Color3)
	if inst and inst:IsA("GuiObject") then
		inst.BackgroundColor3 = color
	end
end

local sound = Sfx.Play

local function inMatch(): boolean
	return player:GetAttribute("Mode") ~= nil
end

local function strip(text: string): string
	return (string.gsub(text, "<[^>]->", ""))
end

-- ─── Hotbar ────────────────────────────────────────────────────────────────

local function renderHotbar()
	local bar = find(gui, "Hotbar")
	if not bar then
		return
	end
	local state, selected = Hotbar.GetState()
	for i = 1, SLOT_COUNT do
		local slot = bar:FindFirstChild("Slot" .. i)
		if slot then
			local s = state[i]
			local item = if s then Items[s.Id] else nil
			local border = slot:FindFirstChild("Border")
			if border and border:IsA("UIStroke") then
				local style = if i == selected then MH.SelectedStroke else MH.IdleStroke
				border.Color = style.Color
				border.Thickness = style.Thickness
			end
			-- Scaled up, the selected slot's Count reaches over the next slot, so it draws on top.
			if slot:IsA("GuiObject") then
				slot.ZIndex = if i == selected then MH.SelectedZIndex else MH.IdleZIndex
			end
			local selectScale = slot:FindFirstChild("SelectScale")
			local scaleGoal = if i == selected then MH.SelectScale else 1
			if selectScale and selectScale:IsA("UIScale") and slotScales[i] ~= scaleGoal then
				slotScales[i] = scaleGoal
				if Theme.Polish.Enabled and UIKit.Reduced() then
					selectScale.Scale = scaleGoal
				else
					TweenService
						:Create(
							selectScale,
							UIKit.MotionInfo(Theme.Motion.Pop),
							{ Scale = scaleGoal }
						)
						:Play()
				end
			end
			local icon = slot:FindFirstChild("Icon")
			local hasIcon = UIKit.SetIcon(icon, if s then "Item_" .. s.Id else "")
			if Icon3D and s and inMatch() then
				hasIcon = Icon3D.Mount(icon :: any, "Item_" .. s.Id, STILL_ICON) or hasIcon
			end
			if Icon3D and i == selected and settledSlot ~= selected then
				settledSlot = selected
				Icon3D.Play(icon, "Settle")
			end
			local swatch = slot:FindFirstChild("Swatch")
			setVisible(swatch, item ~= nil and not hasIcon)
			if item then
				setBackground(swatch, item.Color)
			end
			setText(
				slot:FindFirstChild("Count"),
				if s and s.Count > 1 then tostring(s.Count) else ""
			)
			local before = slotShown[i]
			if s and before and before.Id == s.Id and s.Count > before.Count then
				RewardFx.Bump(slot:FindFirstChild("Count"))
			end
			slotShown[i] = if s then { Id = s.Id, Count = s.Count } else nil :: any
		end
	end
end

local function wireHotbar()
	local bar = find(gui, "Hotbar")
	if not bar then
		return
	end
	for i = 1, SLOT_COUNT do
		local slot = bar:FindFirstChild("Slot" .. i)
		setText(find(slot, "Key"), tostring(i))
		if slot and slot:IsA("GuiButton") then
			slot.Activated:Connect(function()
				Hotbar.Select(i)
			end)
		end
	end
	Hotbar.Changed:Connect(renderHotbar)
end

-- ─── Hearts, armour, XP ────────────────────────────────────────────────────

local function popCell(cell: GuiObject)
	local pop = cell:FindFirstChildOfClass("UIScale")
	if not pop then
		local created = Instance.new("UIScale")
		created.Name = "PopScale"
		created.Parent = cell
		pop = created
	end
	local scale = pop :: UIScale
	scale.Scale = MH.HeartPopScale
	TweenService:Create(scale, Theme.Motion.Pop.Info, { Scale = 1 }):Play()
end

-- Hearts and armour are icons: a full one shows as drawn, an empty one goes dark, and one that just
-- emptied pops. A plain frame, from a GUI older than the cartoon look, keeps its fill colour.
local function fillRow(row: Instance?, prefix: string, filled: number, color: Color3)
	if not row then
		return
	end
	local was = rowFilled[prefix] or filled
	rowFilled[prefix] = filled
	for i = 1, MH.Hearts do
		local cell = row:FindFirstChild(prefix .. i)
		local full = i <= filled
		if cell and cell:IsA("ImageLabel") then
			cell.ImageColor3 = if full then MH.FullImageColor else Theme.Colors.HeartEmpty
			cell.ImageTransparency = if full then 0 else MH.EmptyImageTransparency
			if not full and i <= was then
				popCell(cell)
			end
		else
			setBackground(cell, if full then color else MH.EmptyColor)
		end
	end
end

local function wireRowIcons()
	local hearts = find(gui, "Hearts")
	local armor = find(gui, "ArmorRow")
	for i = 1, MH.Hearts do
		UIKit.SetIcon(hearts and hearts:FindFirstChild("Heart" .. i), "Heart")
		UIKit.SetIcon(armor and armor:FindFirstChild("Armor" .. i), "Armor")
	end
end

local function shake(target: Instance?)
	if target and target:IsA("GuiObject") then
		target.Rotation = MH.ShakeDegrees
		TweenService:Create(target, TweenInfo.new(MH.ShakeSeconds), { Rotation = 0 }):Play()
	end
end

local function renderHealth(hum: Humanoid)
	local ratio = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
	local hearts = find(gui, "Hearts")
	fillRow(hearts, "Heart", math.ceil(ratio * MH.Hearts), MH.HeartColor)
	if hum.Health < lastHealth then
		shake(hearts)
	end
	lastHealth = hum.Health
end

local function watchCharacter(character: Model)
	if healthConn then
		healthConn:Disconnect()
		healthConn = nil
	end
	local found = character:WaitForChild("Humanoid", 5)
	if not found or not found:IsA("Humanoid") or character ~= player.Character then
		return
	end
	local hum: Humanoid = found
	lastHealth = hum.Health
	healthConn = hum.HealthChanged:Connect(function()
		renderHealth(hum)
	end)
	renderHealth(hum)
end

local function renderArmor()
	local row = find(gui, "ArmorRow")
	local armor = player:GetAttribute("Armor")
	local value = if typeof(armor) == "number" then armor else 0
	setVisible(row, value > 0)
	local filled = if maxArmor > 0
		then math.clamp(math.floor(value / maxArmor * MH.Hearts + 0.5), 0, MH.Hearts)
		else 0
	fillRow(row, "Armor", filled, MH.ArmorColor)
end

local function renderXp()
	local bar = find(gui, "XpBar")
	if not bar then
		return
	end
	local a = player:GetAttributes()
	local xpNext = if type(a.AccountXpNext) == "number" then a.AccountXpNext else 0
	local xp = if type(a.AccountXp) == "number" then a.AccountXp else 0
	local fill = bar:FindFirstChild("Fill")
	if fill and fill:IsA("GuiObject") then
		local ratio = if xpNext > 0 then math.clamp(xp / xpNext, 0, 1) else 1
		if Theme.Polish.Enabled then
			local level = a.AccountLevel
			local rolled = type(level) == "number" and xpLevel ~= nil and level > xpLevel
			xpLevel = if type(level) == "number" then level else xpLevel
			UIKit.EaseFill(fill, ratio, rolled)
		else
			fill.Size = UDim2.fromScale(ratio, 1)
		end
	end
	setText(bar:FindFirstChild("Level"), "LV " .. tostring(a.AccountLevel or 1))
	setVisible(bar:FindFirstChild("Gain"), false)
end

-- ─── InfoPanel ─────────────────────────────────────────────────────────────

local function renderResources()
	local res = find(gui, "InfoPanel.Resources")
	local mode = player:GetAttribute("Mode")
	local show = type(mode) == "string" and MH.ResourceModes[mode] == true
	setVisible(res, show)
	if not res or not show then
		return
	end
	for _, name in MH.Resources do
		local v = player:GetAttribute(name)
		local value: number = if typeof(v) == "number" then v else 0
		local count = find(res, name .. ".Count")
		setText(count, tostring(value))
		-- Aiden's rule for these numbers: white over the black outline.
		if count and count:IsA("TextLabel") then
			count.TextColor3 = Theme.Colors.TextWhite
		end
		local icon = find(res, name .. ".Icon")
		if Icon3D then
			Icon3D.Mount(icon :: any, "Res_" .. name, STILL_ICON)
		end
		if value > (resourcesShown[name] or value) then
			RewardFx.Bump(count)
			RewardFx.Tick()
			if Icon3D then
				Icon3D.Play(icon, "Bump")
			end
		end
		resourcesShown[name] = value
	end
end

-- Bed Wars statuses are a bare mark or count; anything else ("82 HP") shows as sent.
local function bedState(status: string): string
	if status == "✔" then
		return MH.BedSafe
	elseif status == "✘" then
		return MH.Out
	elseif string.match(status, "^%d+$") then
		return string.format(MH.NoBed, status)
	end
	return status
end

-- Release 3 Wave 2 (Config.Loop.Tiers): the event Bed Wars' "Next: <event> in m:ss" line names ("Tier II"), so the
-- InfoPanel's timer says what it counts to. nil for every other line, and always nil with Loop or Tiers off: the
-- build before.
local function nextEventOf(text: string): string?
	local loop = Config.Loop
	if not (loop.Enabled and loop.Tiers.Enabled) then
		return nil
	end
	local before, after = string.match(loop.Tiers.Line, "^(.-)%%s(.-)$")
	if not before or before == "" or string.sub(text, 1, #before) ~= before then
		return nil
	end
	local words = string.match(string.sub(text, #before + 1), "^(.-)%s*%d+:%d%d")
	if not words then
		return nil
	end
	local tail = string.match(after or "", "^%s*(.-)%s*$") or ""
	if tail ~= "" and string.sub(words, -#tail) == tail then
		words = string.match(string.sub(words, 1, #words - #tail), "^(.-)%s*$") or words
	end
	return if words ~= "" then words else nil
end

local function renderScoreboard(lines: { string })
	local panel = find(gui, "InfoPanel")
	if not panel then
		return
	end
	local mode = player:GetAttribute("Mode")
	local name = if type(mode) == "string" then modeNames[mode] or mode else ""
	local timer: string? = nil
	local timerEvent: string? = nil
	local stats: { [string]: string } = {}
	local rows: { { Name: string, State: string, Color: Color3? } } = {}
	for _, raw in lines do
		local text = strip(raw)
		local foundTimer = string.match(text, TIMER_PATTERN)
		if foundTimer then
			if not timer then
				timer = foundTimer
				timerEvent = nextEventOf(text)
			end
			continue
		end
		local key, value = string.match(text, "^(.-): (.+)$")
		if not key or not value then
			continue
		end
		local isStat = false
		for _, stat in MH.Stats do
			if stat.Key == key then
				stats[key] = value
				isStat = true
			end
		end
		if not isStat then
			local hex = string.match(raw, "^<font color=['\"](#%x%x%x%x%x%x)['\"]>")
			local you = string.sub(value, -4) == " YOU"
			if you then
				value = string.sub(value, 1, -5)
			end
			-- Bed Wars rows lead with a coloured team initial: "R Red: ✔".
			local teamName = string.match(key, "^%a (.+)$")
			if teamName and hex and string.match(raw, "^<font[^>]*>%a</font> ") then
				key = teamName
			end
			table.insert(rows, {
				Name = key .. (if you then MH.You else ""),
				State = bedState(value),
				Color = if hex then Color3.fromHex(hex) else nil,
			})
		end
	end

	local timerText = if timer and timerEvent then timerEvent .. " " .. timer else timer
	-- On a phone (UIKit.IsPhone()) the InfoPanel can shrink to its 196 px floor, where the label's
	-- 14 px floor sets "<mode> · Sudden Death m:ss" on two lines: there the named event stands in for the
	-- mode name. Without an event (Loop or Tiers off, and every line but Bed Wars' Next line) the text is
	-- the build before on every device.
	local eventOnly = timerEvent ~= nil and UIKit.IsPhone()
	local modeTimerText = if timerText and eventOnly
		then timerText
		elseif timerText then name .. " · " .. timerText
		else name
	setText(panel:FindFirstChild("ModeTimer"), modeTimerText)
	local teams = panel:FindFirstChild("Teams")
	if teams then
		for _, child in teams:GetChildren() do
			local index = tonumber(string.match(child.Name, "^TeamRow(%d+)$"))
			local row = if index then rows[index] else nil
			setVisible(child, row ~= nil)
			if row then
				setText(child:FindFirstChild("TeamName"), row.Name)
				setText(child:FindFirstChild("BedState"), row.State)
				local swatch = child:FindFirstChild("Swatch")
				setVisible(swatch, row.Color ~= nil)
				if row.Color then
					setBackground(swatch, row.Color)
				end
				local before = bedStates[row.Name]
				if before == MH.BedSafe and row.State ~= MH.BedSafe then
					sound("BedBroken")
				end
				bedStates[row.Name] = row.State
			end
		end
	end
	local parts = {}
	for _, stat in MH.Stats do
		local v = stats[stat.Key]
		if v then
			table.insert(parts, stat.Label .. " " .. v)
		end
	end
	local statsLabel = panel:FindFirstChild("Stats")
	setVisible(statsLabel, #parts > 0)
	setText(statsLabel, table.concat(parts, " · "))
	renderResources()
end

local function wireLobbyButton()
	local button = find(gui, "InfoPanel.LobbyButton")
	local desktop = UserInputService.KeyboardEnabled and not UserInputService.TouchEnabled
	setText(button, if desktop then MH.LobbyTextDesktop else MH.LobbyTextTouch)
	if button and button:IsA("GuiButton") then
		button.Activated:Connect(function()
			if inMatch() then
				sound("UiClose")
				queueRemote:FireServer("LeaveMatch")
			end
		end)
	end
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == MH.LobbyKey and gui and gui.Enabled then
			sound("UiClose")
			queueRemote:FireServer("LeaveMatch")
		end
	end)
end

-- ─── KillFeed ──────────────────────────────────────────────────────────────

-- How many lines the feed shows: fewer on a phone, where it sits in the top right corner.
local function feedLines(): number
	return if UIKit.IsPhone() then MH.KillFeedLinesPhone else MH.KillFeedLines
end

local function renderKillFeed()
	local feed = find(gui, "KillFeed")
	if not feed then
		return
	end
	local shown = feedLines()
	for i = 1, MH.KillFeedLines do
		local line = feed:FindFirstChild("Line" .. i)
		local entry = if i <= shown then killLines[i] else nil
		if line and (line:IsA("TextLabel") or line:IsA("TextButton")) then
			line.RichText = false -- feed lines carry player names: always plain text
			line.TextColor3 = if entry and entry.Mine
				then Theme.Colors.KillMine
				else Theme.Colors.TextWhite
		end
		setText(line, if entry then entry.Text else "")
		setVisible(line, entry ~= nil)
		if Theme.Voxel3D.Enabled then
			UIKit.SetFrameStroke(line, if entry then entry.Frame else nil)
		end
	end
end

-- Who a kill line is about. The server builds it from the killer's own Kill Message and both names, and every
-- player's message is on their mirrored equipped data, so the notice needs no extra field. A bot has no Frame.
local function killerOfLine(text: string, mine: boolean): Player?
	if mine then
		return player
	end
	for _, other in Players:GetPlayers() do
		local id = other:GetAttribute("Cos_KillMessage")
		local row = if type(id) == "string" then META.Cosmetics.Rows[id] else nil
		local template = if row and row.Text then row.Text else META.Cosmetics.DefaultKillLine
		local filled = string.gsub(template, "{killer}", function()
			return other.DisplayName
		end)
		local parts = string.split(filled, "{victim}")
		local _, last = string.find(text, parts[2] or "", #parts[1] + 1, true)
		-- The name must end there: "Sam" is not "Samuel". A mode may add its own words after a space.
		local after = if last then string.sub(text, last + 1, last + 1) else nil
		if
			#parts == 2
			and string.sub(text, 1, #parts[1]) == parts[1]
			and (after == "" or after == " ")
		then
			return other
		end
	end
	return nil
end

local function frameOfLine(text: string, mine: boolean): Color3?
	local killer = if Theme.Voxel3D.Enabled then killerOfLine(text, mine) else nil
	local id = if killer then killer:GetAttribute("Cos_Frame") else nil
	local row = if type(id) == "string" then META.Cosmetics.Rows[id] else nil
	return if row and row.Slot == "Frame" then row.Color else nil
end

local function addKillLine(text: string, mine: boolean, frame: Color3?)
	table.insert(killLines, 1, { Text = text, Mine = mine, Frame = frame })
	while #killLines > feedLines() do
		table.remove(killLines)
	end
	renderKillFeed()
	local feed = find(gui, "KillFeed")
	if feed and feed:IsA("GuiObject") then
		UIKit.PushDown(feed)
	end
	killToken += 1
	local token = killToken
	task.delay(MH.KillFeedSeconds, function()
		if token == killToken then
			table.clear(killLines)
			renderKillFeed()
		end
	end)
end

-- A title whose subtitle says what a Hud_Notice line has said already: the feed keeps the notice.
local function repeatsNotice(text: string, sub: unknown): boolean
	local fragment = MH.FeedRepeatTitles[text]
	return fragment ~= nil and type(sub) == "string" and string.find(sub, fragment, 1, true) ~= nil
end

-- ─── Moments ───────────────────────────────────────────────────────────────

local function runCountdown(startedAt: number)
	local mode = player:GetAttribute("Mode")
	local row = if type(mode) == "string" then Config.Modes[mode] else nil
	local grace = if row and type(row.Grace) == "number" then row.Grace else 0
	local box = find(moments, "Countdown")
	if not box or not box:IsA("GuiObject") then
		return
	end
	countdownToken += 1
	local token = countdownToken
	local number = box:FindFirstChild("Number")
	task.spawn(function()
		while grace > 0 and token == countdownToken do
			local left = grace - (workspace:GetServerTimeNow() - startedAt)
			local shown = math.ceil(left - COUNT_SLACK)
			if shown <= 0 then
				break
			end
			setText(number, tostring(shown))
			box.Visible = true
			sound("CountTick")
			task.wait(left - (shown - 1))
		end
		if token ~= countdownToken then
			return
		end
		if inMatch() then
			setText(number, "GO")
			box.Visible = true
			sound("CountGo")
			task.wait(MH.CountdownGoSeconds)
		end
		if token == countdownToken then
			box.Visible = false
		end
	end)
end

-- ─── Mode ──────────────────────────────────────────────────────────────────

local function onModeChanged()
	local active = inMatch()
	if gui then
		gui.Enabled = active
	end
	Hotbar.SetLegacyVisible(not active)
	local endMoments = moments ~= nil
		and moments:FindFirstChild("Victory") ~= nil
		and moments:FindFirstChild("Defeated") ~= nil
	Hud.SetMatchHudActive(active, endMoments)
	if active then
		table.clear(killLines)
		table.clear(bedStates)
		table.clear(resourcesShown)
		table.clear(slotShown)
		renderKillFeed()
		renderHotbar()
		renderArmor()
		renderXp()
		renderResources()
		renderScoreboard({})
	else
		countdownToken += 1
		setVisible(find(moments, "Countdown"), false)
		if Icon3D and gui then
			Icon3D.ReleaseTree(gui)
		end
		settledSlot = nil
	end
end

-- routeTitles: the legacy title and notice strip is not built, so every in-match
-- title and notice goes to the KillFeed.
function MatchHud.Init(routeTitles: boolean): boolean
	routeAll = routeTitles
	local playerGui = player:WaitForChild("PlayerGui")
	local found = playerGui:WaitForChild("MatchHud", META.UI.BindWaitSeconds)
	moments = playerGui:WaitForChild("Moments", META.UI.BindWaitSeconds)
	if not found or not found:IsA("ScreenGui") then
		warnOnce("PlayerGui.MatchHud")
		return false -- ClientMain brings the legacy HUD back
	end
	gui = found
	UIKit.BindTree(found)
	-- Theme.Phone.MatchHud while the viewport is a phone's; the feed's line count follows.
	UIKit.WatchPhone(function(on: boolean)
		if on then
			UIKit.ApplyPhoneRows(found, Theme.Phone.MatchHud)
		else
			UIKit.RestorePhoneRows(found)
		end
		renderKillFeed()
	end)

	wireHotbar()
	wireRowIcons()
	wireLobbyButton()

	-- KILL, FINAL KILL and BED pops for the player who did it. No numbers: the server has the score.
	local function popFor(kind: unknown)
		if kind == "Kill" then
			Rewards.PopKill(false)
		elseif kind == "FinalKill" then
			Rewards.PopKill(true)
		elseif kind == "Bed" then
			Rewards.PopBed()
		end
	end

	Net.Get("Lobby_Snapshot").OnClientEvent:Connect(function(info: unknown)
		if type(info) == "table" and type((info :: any).Modes) == "table" then
			for _, m in (info :: any).Modes do
				if type(m) == "table" and type(m.Id) == "string" and type(m.Name) == "string" then
					modeNames[m.Id] = m.Name
				end
			end
		end
	end)
	Net.Get("Hud_Scoreboard").OnClientEvent:Connect(function(_title: unknown, lines: unknown)
		if inMatch() and type(lines) == "table" then
			local clean: { string } = {}
			for _, line in lines :: { any } do
				if type(line) == "string" then
					table.insert(clean, line)
				end
			end
			renderScoreboard(clean)
		end
	end)
	Net.Get("Hud_Notice").OnClientEvent
		:Connect(function(text: unknown, kind: unknown, mine: unknown)
			if inMatch() and type(text) == "string" then
				local isKill = kind == "Kill" or kind == "FinalKill"
				if mine == true then
					popFor(kind)
					if isKill then
						sound("Kill")
					end
				end
				if routeAll or isKill then
					addKillLine(
						text,
						mine == true,
						if isKill then frameOfLine(text, mine == true) else nil
					)
				end
			end
		end)
	Net.Get("Hud_Title").OnClientEvent:Connect(function(text: unknown, sub: unknown)
		if not inMatch() or type(text) ~= "string" then
			return
		end
		if MH.EndTitles[text] then
			countdownToken += 1
			setVisible(find(moments, "Countdown"), false)
			if not Rewards.ShowEnd(text) then
				addKillLine(text, false) -- no moment to show: keep the result on screen
			end
		elseif Rewards.ShowEliminated(text, if type(sub) == "string" then sub else nil) then
			return
		elseif routeAll and not repeatsNotice(text, sub) then
			local parts = {}
			for _, piece in { text, if type(sub) == "string" then sub else "" } do
				if piece ~= "" then
					table.insert(parts, piece)
				end
			end
			if #parts > 0 then
				addKillLine(table.concat(parts, MH.Copy.TitleJoin), false)
			end
		end
	end)

	player:GetAttributeChangedSignal("Mode"):Connect(onModeChanged)
	player:GetAttributeChangedSignal("MatchStartedAt"):Connect(function()
		local startedAt = player:GetAttribute("MatchStartedAt")
		if type(startedAt) == "number" and inMatch() then
			runCountdown(startedAt)
		end
	end)
	player:GetAttributeChangedSignal("Armor"):Connect(renderArmor)
	for _, attr in { "AccountXp", "AccountXpNext", "AccountLevel" } do
		player:GetAttributeChangedSignal(attr):Connect(renderXp)
	end
	for _, name in MH.Resources do
		player:GetAttributeChangedSignal(name):Connect(renderResources)
	end
	if player.Character then
		task.spawn(watchCharacter, player.Character)
	end
	player.CharacterAdded:Connect(watchCharacter)

	onModeChanged()
	return true
end

return MatchHud
