--[[
	UI — builds every screen element in code (no Studio GUI editing required).
	Other controllers call: UI.toast, UI.banner, UI.showCatch, UI.setHint, UI.openPanel, UI.reel, etc.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")
local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Config)
local FishData = require(Shared.FishData)
local Formulas = require(Shared.Formulas)
local Remotes = require(Shared.Remotes)
local Assets = require(Shared.Assets)
local State = require(script.Parent.State)

local player = Players.LocalPlayer

local UI = {}
UI.onAutoToggle = nil :: (() -> ())?
UI.banner = function(_text: string, _color: Color3?, _seconds: number?) end -- defined below

---------------------------------------------------------------------------
-- theme + tiny helpers
---------------------------------------------------------------------------
local PANEL = Color3.fromRGB(14, 22, 36)
local PANEL_2 = Color3.fromRGB(24, 36, 56)
local ACCENT = Color3.fromRGB(255, 170, 60)
local GOOD = Color3.fromRGB(80, 200, 110)
local BAD = Color3.fromRGB(220, 70, 70)
local WHITE = Color3.new(1, 1, 1)
local HEAD_FONT = Enum.Font.FredokaOne
local BODY_FONT = Enum.Font.GothamBold

local function new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className)
	if props then
		for k, v in props do
			if k ~= "Parent" then
				(inst :: any)[k] = v
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

local function corner(radius: number?): UICorner
	return new("UICorner", { CornerRadius = UDim.new(0, radius or 12) })
end

local function stroke(color: Color3?, thickness: number?): UIStroke
	return new("UIStroke", { Color = color or Color3.new(0, 0, 0), Thickness = thickness or 2, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

local function textStroke(): UIStroke
	return new("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 2 })
end

local function label(props: { [string]: any }): TextLabel
	local defaults = {
		BackgroundTransparency = 1,
		TextColor3 = WHITE,
		Font = BODY_FONT,
		TextScaled = true,
	}
	for k, v in props do
		defaults[k] = v
	end
	return new("TextLabel", defaults)
end

local function button(props: { [string]: any }, onClick: () -> ()): TextButton
	local defaults = {
		BackgroundColor3 = ACCENT,
		TextColor3 = WHITE,
		Font = HEAD_FONT,
		TextScaled = true,
		AutoButtonColor = true,
	}
	for k, v in props do
		defaults[k] = v
	end
	local b = new("TextButton", defaults, { corner(10), textStroke(), new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }) })
	b.Activated:Connect(onClick)
	return b
end

local function fmtTime(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	return string.format("%d:%02d", seconds // 60, seconds % 60)
end

---------------------------------------------------------------------------
-- screen scaling: the HUD is designed at ~1000x640; phones (e.g. 844x390 landscape) scale it down
---------------------------------------------------------------------------
UI.scale = 1
local topLevel: { [Instance]: boolean } = {} -- elements that get the global scale

local function computeScale(): number
	local camera = workspace.CurrentCamera
	local vp = if camera then camera.ViewportSize else Vector2.new(1280, 720)
	if vp.X <= 1 or vp.Y <= 1 then
		return 1
	end
	return math.clamp(math.min(vp.Y / 640, vp.X / 1000), 0.55, 1)
end

local function getScale(inst: Instance): UIScale
	local sc = inst:FindFirstChild("AutoScale")
	if not sc then
		sc = new("UIScale", { Name = "AutoScale", Parent = inst })
	end
	return sc :: UIScale
end

local function targetScale(inst: Instance): number
	return if topLevel[inst] then UI.scale else 1
end

local function pop(inst: GuiObject)
	local scale = getScale(inst)
	local target = targetScale(inst)
	scale.Scale = target * 0.6
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = target }):Play()
end

-- Register a top-level HUD element for screen scaling.
local basePositions: { [Instance]: UDim2 } = {}
local function scaled<T>(inst: T): T
	local gui = inst :: any
	topLevel[gui] = true
	basePositions[gui] = gui.Position
	getScale(gui).Scale = UI.scale
	return inst
end

UI.fmtTime = fmtTime

-- Rainbow text/frames: a UIGradient the Rainbow controller scrolls every frame.
local RAINBOW = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 70, 70)),
	ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 160, 50)),
	ColorSequenceKeypoint.new(0.33, Color3.fromRGB(255, 240, 70)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(80, 230, 110)),
	ColorSequenceKeypoint.new(0.67, Color3.fromRGB(70, 170, 255)),
	ColorSequenceKeypoint.new(0.83, Color3.fromRGB(170, 90, 255)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 70)),
})
UI.RAINBOW = RAINBOW
function UI.rainbow(gui: GuiObject)
	if gui:FindFirstChild("Rainbow") then
		return
	end
	if gui:IsA("TextLabel") or gui:IsA("TextButton") then
		(gui :: TextLabel).TextColor3 = WHITE
	end
	local g = new("UIGradient", { Name = "Rainbow", Color = RAINBOW, Parent = gui })
	g:AddTag("RainbowGradient")
end
function UI.unrainbow(gui: GuiObject)
	local g = gui:FindFirstChild("Rainbow")
	if g then
		g:Destroy()
	end
end

---------------------------------------------------------------------------
-- sounds
---------------------------------------------------------------------------
local soundCache: { [string]: Sound } = {}
function UI.playSound(name: string)
	local id = Config.Sounds[name]
	if not id or id == "" then
		return
	end
	local sound = soundCache[name]
	if not sound then
		sound = new("Sound", { SoundId = id, Volume = 0.6, Parent = SoundService })
		soundCache[name] = sound
	end
	SoundService:PlayLocalSound(sound)
end

---------------------------------------------------------------------------
-- root guis
---------------------------------------------------------------------------
local playerGui = player:WaitForChild("PlayerGui")
local hud = new("ScreenGui", { Name = "HUD", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 5, Parent = playerGui })
local fx = new("ScreenGui", { Name = "FX", ResetOnSpawn = false, IgnoreGuiInset = true, DisplayOrder = 10, Parent = playerGui })

-- red danger vignette (full screen)
UI.vignette = new("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(180, 0, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	Parent = fx,
})

---------------------------------------------------------------------------
-- top: clock + luck boost + announcement banner
---------------------------------------------------------------------------
local clockPill = scaled(new("Frame", {
	Name = "Clock",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 8),
	Size = UDim2.fromOffset(300, 40),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.15,
	Parent = hud,
}, { corner(20), stroke(ACCENT, 2) }))
local clockText = label({ Name = "ClockText", Size = UDim2.new(1, -16, 1, -8), Position = UDim2.fromOffset(8, 4), Font = HEAD_FONT, Text = "", Parent = clockPill })

local boostText = scaled(label({
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 52),
	Size = UDim2.fromOffset(300, 22),
	TextColor3 = Color3.fromRGB(120, 255, 140),
	Text = "",
	Visible = false,
	Parent = hud,
}))
textStroke().Parent = boostText

local eventText = scaled(label({
	Name = "EventText",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 52),
	Size = UDim2.fromOffset(320, 22),
	TextColor3 = Color3.fromRGB(255, 170, 80),
	Text = "",
	Visible = false,
	Parent = hud,
}))
textStroke().Parent = eventText

---------------------------------------------------------------------------
-- POWER panel (top centre): the +1 stat, its rate and where your cast reaches
---------------------------------------------------------------------------
local powerPanel = scaled(new("Frame", {
	Name = "PowerPanel",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 54),
	Size = UDim2.fromOffset(320, 104),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.1,
	Parent = hud,
}, { corner(16), stroke(Color3.fromRGB(255, 230, 90), 3) }))
local powerText = label({ Name = "PowerText", Size = UDim2.new(0.68, -8, 0, 40), Position = UDim2.fromOffset(10, 4), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, Text = "⚡ 0", TextColor3 = Color3.fromRGB(255, 230, 90), Parent = powerPanel })
textStroke().Parent = powerText
local powerRate = label({ Name = "PowerRate", AnchorPoint = Vector2.new(1, 0), Size = UDim2.new(0.32, -8, 0, 30), Position = UDim2.new(1, -10, 0, 9), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Right, Text = "+1/s", TextColor3 = Color3.fromRGB(120, 255, 120), Parent = powerPanel })
textStroke().Parent = powerRate
local castText = label({ Name = "CastText", Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 48), Font = HEAD_FONT, Text = "⬇ Drop 15m · Sunlit Shallows", Parent = powerPanel })
textStroke().Parent = castText
local jumpText = label({ Name = "JumpText", Size = UDim2.new(1, -20, 0, 22), Position = UDim2.fromOffset(10, 76), Font = HEAD_FONT, Text = "⬆ Jump 7", TextColor3 = Color3.fromRGB(150, 230, 255), Parent = powerPanel })
textStroke().Parent = jumpText
-- the boost / event lines sit under the power panel
boostText.Position = UDim2.new(0.5, 0, 0, 164)
eventText.Position = UDim2.new(0.5, 0, 0, 164)

UI.power = 0
UI.powerPerSecond = 1
local lastZone = 0
function UI.setPower(power: number, perSecond: number?)
	UI.power = power
	if perSecond then
		UI.powerPerSecond = perSecond
	end
	powerText.Text = "⚡ " .. Formulas.short(power) .. " POWER"
	powerRate.Text = "+" .. Formulas.short(UI.powerPerSecond) .. "/s"
	local distance = Formulas.castDistance(power)
	local zi = Formulas.zoneIndex(distance)
	local zone = Config.Zones[zi]
	castText.Text = string.format("⬇ Drop %dm · %s", math.floor(distance), zone.name)
	local jump = Formulas.jumpHeight(power)
	local reach = 0
	for i = 1, #Config.Ledges do
		if Formulas.ledgeGap(i) <= jump then
			reach = i
		else
			break
		end
	end
	local nextLedge = Config.Ledges[reach + 1]
	jumpText.Text = if nextLedge
		then string.format("⬆ Jump %d · next ledge needs %d", math.floor(jump), math.floor(Formulas.ledgeGap(reach + 1)))
		else string.format("⬆ Jump %d · you can reach the SUMMIT!", math.floor(jump))
	castText.TextColor3 = zone.color
	if zone.rainbow then
		UI.rainbow(castText)
	else
		UI.unrainbow(castText)
	end
	if lastZone ~= 0 and zi > lastZone then
		UI.banner("🎯 NEW ZONE UNLOCKED: " .. zone.name:upper() .. "! Rarer fish bite out here.", zone.color, 5)
		UI.playSound("RareCatch")
	end
	lastZone = zi
end

-- "+N" popping over your head every second: the heartbeat of a +1 game.
local plusGui: BillboardGui? = nil
function UI.plusOne(amount: number)
	local character = player.Character
	local head = character and character:FindFirstChild("Head")
	if not head then
		return
	end
	if not plusGui or plusGui.Adornee ~= head then
		if plusGui then
			plusGui:Destroy()
		end
		plusGui = new("BillboardGui", { Name = "PlusOne", Size = UDim2.fromOffset(160, 120), StudsOffset = Vector3.new(0, 3, 0), AlwaysOnTop = true, LightInfluence = 0, Adornee = head, Parent = player:WaitForChild("PlayerGui") })
	end
	local l = label({ Name = "Plus", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, math.random(-30, 30), 1, 0), Size = UDim2.fromOffset(150, 34), Font = HEAD_FONT, Text = "+" .. Formulas.short(amount) .. " ⚡", TextColor3 = Color3.fromRGB(255, 230, 90), Parent = plusGui })
	textStroke().Parent = l
	if amount >= 8 then
		UI.rainbow(l)
	end
	TweenService:Create(l, TweenInfo.new(1.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.new(0.5, l.Position.X.Offset, 0, 20), TextTransparency = 1 }):Play()
	task.delay(1.15, function()
		l:Destroy()
	end)
	-- the counter "pops"
	local sc = getScale(powerText)
	sc.Scale = 1.12
	TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
end

Remotes.PowerTick.OnClientEvent:Connect(function(power: number, gain: number)
	UI.setPower(power, gain)
	UI.plusOne(gain)
	UI.playSound("PowerTick")
end)

local bannerFrame = scaled(new("Frame", {
	Name = "Banner",
	AnchorPoint = Vector2.new(0.5, 0),
	Position = UDim2.new(0.5, 0, 0, 80),
	Size = UDim2.new(0.6, 0, 0, 42),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.1,
	Visible = false,
	Parent = hud,
}, { corner(12), stroke(ACCENT, 2) }))
local bannerText = label({ Name = "BannerText", Size = UDim2.new(1, -20, 1, -10), Position = UDim2.fromOffset(10, 5), Font = HEAD_FONT, Text = "", Parent = bannerFrame })

local bannerToken = 0
function UI.banner(text: string, color: Color3?, seconds: number?)
	bannerToken += 1
	local my = bannerToken
	bannerText.Text = text
	bannerText.TextColor3 = color or WHITE
	local s = bannerFrame:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = color or ACCENT
	end
	bannerFrame.Visible = true
	pop(bannerFrame)
	task.delay(seconds or 5, function()
		if bannerToken == my then
			bannerFrame.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- toasts (top right)
---------------------------------------------------------------------------
local toastHolder = scaled(new("Frame", {
	Name = "Toasts",
	AnchorPoint = Vector2.new(1, 0),
	Position = UDim2.new(1, -12, 0, 60),
	Size = UDim2.fromOffset(320, 300),
	BackgroundTransparency = 1,
	Parent = hud,
}, { new("UIListLayout", { Padding = UDim.new(0, 6), HorizontalAlignment = Enum.HorizontalAlignment.Right, SortOrder = Enum.SortOrder.LayoutOrder }) }))

local toastCount = 0
function UI.toast(text: string, kind: string?)
	toastCount += 1
	local color = if kind == "error" then BAD elseif kind == "success" then GOOD else ACCENT
	local t = new("Frame", {
		Size = UDim2.fromOffset(320, 44),
		BackgroundColor3 = PANEL,
		BackgroundTransparency = 0.1,
		LayoutOrder = toastCount,
		Parent = toastHolder,
	}, { corner(10), stroke(color, 2) })
	label({ Size = UDim2.new(1, -16, 1, -10), Position = UDim2.fromOffset(8, 5), Text = text, TextXAlignment = Enum.TextXAlignment.Left, Parent = t })
	pop(t)
	task.delay(4, function()
		t:Destroy()
	end)
	-- keep at most 5
	local items = {}
	for _, c in toastHolder:GetChildren() do
		if c:IsA("Frame") then
			table.insert(items, c)
		end
	end
	if #items > 5 then
		table.sort(items, function(a, b)
			return a.LayoutOrder < b.LayoutOrder
		end)
		items[1]:Destroy()
	end
end

---------------------------------------------------------------------------
-- bottom stats bar: coins, bag, bait
---------------------------------------------------------------------------
local bottomBar = scaled(new("Frame", {
	Name = "BottomBar",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -12),
	Size = UDim2.fromOffset(470, 46),
	BackgroundTransparency = 1,
	Parent = hud,
}, { new("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), HorizontalAlignment = Enum.HorizontalAlignment.Center }) }))

local function statPill(name: string, width: number, color: Color3): TextLabel
	local f = new("Frame", { Name = name .. "Pill", Size = UDim2.fromOffset(width, 46), BackgroundColor3 = PANEL, BackgroundTransparency = 0.15, Parent = bottomBar }, { corner(14), stroke(color, 2) })
	return label({ Name = name .. "Text", Size = UDim2.new(1, -16, 1, -10), Position = UDim2.fromOffset(8, 5), Font = HEAD_FONT, Text = "", Parent = f })
end
local coinsText = statPill("Coins", 190, Color3.fromRGB(255, 210, 60))
local bagText = statPill("Bag", 140, Color3.fromRGB(80, 180, 255))
local baitText = statPill("Bait", 110, Color3.fromRGB(255, 240, 140))

---------------------------------------------------------------------------
-- hint (onboarding) + status line
---------------------------------------------------------------------------
local hintFrame = scaled(new("Frame", {
	Name = "Hint",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -208),
	Size = UDim2.fromOffset(520, 46),
	BackgroundColor3 = Color3.fromRGB(255, 170, 60),
	Visible = false,
	Parent = hud,
}, { corner(14), stroke(Color3.new(0, 0, 0), 2) }))
local hintText = label({ Name = "HintText", Size = UDim2.new(1, -20, 1, -10), Position = UDim2.fromOffset(10, 5), Font = HEAD_FONT, Text = "", Parent = hintFrame })
textStroke().Parent = hintText

local currentHint = ""
function UI.setHint(text: string?)
	if not text or text == "" then
		hintFrame.Visible = false
		currentHint = ""
		return
	end
	if text ~= currentHint then
		currentHint = text
		hintText.Text = text
		hintFrame.Visible = true
		pop(hintFrame)
	end
end

local statusText = scaled(label({
	Name = "Status",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -66),
	Size = UDim2.fromOffset(400, 26),
	Font = HEAD_FONT,
	Text = "",
	Parent = hud,
}))
textStroke().Parent = statusText
function UI.setStatus(text: string?)
	statusText.Text = text or ""
end

---------------------------------------------------------------------------
-- reel minigame widgets (driven by the Fishing controller)
---------------------------------------------------------------------------
local reelFrame = scaled(new("Frame", {
	Name = "ReelFrame",
	AnchorPoint = Vector2.new(0.5, 1),
	Position = UDim2.new(0.5, 0, 1, -100),
	Size = UDim2.fromOffset(460, 96),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.1,
	Visible = false,
	Parent = hud,
}, { corner(14), stroke(ACCENT, 2) }))
local reelTitle = label({ Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 4), Font = HEAD_FONT, Text = "HOLD to reel — keep the line in the green!", Parent = reelFrame })
local reelBar = new("Frame", { Size = UDim2.new(1, -20, 0, 28), Position = UDim2.fromOffset(10, 34), BackgroundColor3 = PANEL_2, ClipsDescendants = true, Parent = reelFrame }, { corner(8) })
local reelZone = new("Frame", { Name = "ReelZone", Size = UDim2.fromScale(0.3, 1), BackgroundColor3 = GOOD, BorderSizePixel = 0, Parent = reelBar }, { corner(8) })
local reelMarker = new("Frame", { Name = "ReelMarker", AnchorPoint = Vector2.new(0.5, 0), Size = UDim2.new(0, 6, 1, 0), BackgroundColor3 = WHITE, BorderSizePixel = 0, Parent = reelBar }, { stroke(Color3.new(0, 0, 0), 1) })
local progressBack = new("Frame", { Size = UDim2.new(1, -20, 0, 14), Position = UDim2.fromOffset(10, 70), BackgroundColor3 = PANEL_2, Parent = reelFrame }, { corner(7) })
local progressFill = new("Frame", { Name = "ReelProgress", Size = UDim2.fromScale(0.3, 1), BackgroundColor3 = ACCENT, BorderSizePixel = 0, Parent = progressBack }, { corner(7) })

UI.reel = {
	show = function(visible: boolean, title: string?)
		reelFrame.Visible = visible
		if title then
			reelTitle.Text = title
		end
		if visible then
			pop(reelFrame)
		end
	end,
	update = function(zonePos: number, zoneSize: number, marker: number, progress: number, inside: boolean)
		reelZone.Position = UDim2.fromScale(zonePos - zoneSize / 2, 0)
		reelZone.Size = UDim2.fromScale(zoneSize, 1)
		reelZone.BackgroundColor3 = if inside then GOOD else Color3.fromRGB(200, 170, 60)
		reelMarker.Position = UDim2.fromScale(marker, 0)
		progressFill.Size = UDim2.fromScale(math.clamp(progress, 0, 1), 1)
	end,
}

---------------------------------------------------------------------------
-- catch popup
---------------------------------------------------------------------------
local catchFrame = scaled(new("Frame", {
	Name = "CatchPopup",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.42),
	Size = UDim2.fromOffset(400, 310),
	BackgroundColor3 = PANEL,
	BackgroundTransparency = 0.05,
	Visible = false,
	Parent = hud,
}, { corner(16), stroke(ACCENT, 3) }))
local catchView = new("ViewportFrame", { Name = "CatchView", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(200, 112), BackgroundTransparency = 1, Ambient = Color3.fromRGB(200, 200, 200), LightColor = Color3.new(1, 1, 1), Parent = catchFrame })
local catchCamera = new("Camera", { FieldOfView = 40, Parent = catchView })
catchView.CurrentCamera = catchCamera
local catchRarity = label({ Name = "CatchRarity", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 120), Font = HEAD_FONT, Text = "", Parent = catchFrame })
local catchName = label({ Name = "CatchName", Size = UDim2.new(1, -20, 0, 40), Position = UDim2.fromOffset(10, 146), Font = HEAD_FONT, Text = "", Parent = catchFrame })
local catchInfo = label({ Size = UDim2.new(1, -20, 0, 24), Position = UDim2.fromOffset(10, 188), Text = "", Parent = catchFrame })
local catchBadge = label({ Name = "CatchBadge", Size = UDim2.new(1, -20, 0, 26), Position = UDim2.fromOffset(10, 222), Font = HEAD_FONT, Text = "", TextColor3 = ACCENT, Parent = catchFrame })
local catchLore = label({ Name = "CatchLore", Size = UDim2.new(1, -24, 0, 50), Position = UDim2.fromOffset(12, 252), Font = Enum.Font.GothamMedium, TextWrapped = true, Text = "", TextColor3 = Color3.fromRGB(200, 210, 230), Parent = catchFrame })
textStroke().Parent = catchName

local catchToken = 0
function UI.showCatch(info: any)
	local fish = FishData.byId[info.id]
	if not fish then
		return
	end
	local rarity = Config.Rarities[fish.tier]
	catchToken += 1
	local my = catchToken
	local mutation = Formulas.mutation(info.mutation)
	catchRarity.Text = (if mutation then (mutation.id:upper() .. " ") else "") .. rarity.name:upper() .. (if info.night then " · 🌙 NIGHT CATCH" else "")
	catchRarity.TextColor3 = rarity.color
	catchName.Text = fish.name
	catchName.TextColor3 = rarity.color
	if rarity.rainbow or (mutation and mutation.rainbow) then
		UI.rainbow(catchRarity)
		UI.rainbow(catchName)
	else
		UI.unrainbow(catchRarity)
		UI.unrainbow(catchName)
	end
	catchInfo.Text = string.format("%.2f kg  ·  💰 %s  ·  $%s/s in your aquarium", info.kg, Formulas.short(info.value), Formulas.short(info.income or 0))
	-- the fish itself, spinning in 3D
	for _, c in catchView:GetChildren() do
		if c:IsA("Model") then
			c:Destroy()
		end
	end
	local model = Assets.fish(info.id, 4, CFrame.new(), info.mutation)
	model.Parent = catchView
	catchCamera.CFrame = CFrame.lookAt(Vector3.new(6.5, 1.5, 0), Vector3.zero)
	task.spawn(function()
		local t0 = os.clock()
		while model.Parent and catchToken == my do
			model:PivotTo(CFrame.Angles(0, math.sin((os.clock() - t0) * 1.5) * 0.6, 0))
			task.wait(1 / 30)
		end
	end)
	local badges = {}
	if mutation then
		table.insert(badges, "🌟 " .. mutation.id:upper() .. " x" .. mutation.mult .. "!")
	end
	if info.isNew then
		table.insert(badges, "✨ NEW TO YOUR INDEX!")
	end
	if info.isRecord then
		table.insert(badges, "🏆 NEW RECORD!")
	end
	catchBadge.Text = table.concat(badges, "  ")
	catchLore.Text = if fish.lore then ("“" .. fish.lore .. "”") else ""
	local s = catchFrame:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = rarity.color
	end
	catchFrame.Visible = true
	pop(catchFrame)
	UI.playSound(if fish.tier >= 3 then "RareCatch" else "Catch")
	task.delay(if fish.tier >= 4 then 4.5 else 3.2, function()
		if catchToken == my then
			catchFrame.Visible = false
		end
	end)
end

function UI.floatText(text: string, color: Color3)
	local l = scaled(label({
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.55),
		Size = UDim2.fromOffset(400, 50),
		Font = HEAD_FONT,
		Text = text,
		TextColor3 = color,
		Parent = hud,
	}))
	textStroke().Parent = l
	pop(l)
	TweenService:Create(l, TweenInfo.new(1.6), { Position = UDim2.fromScale(0.5, 0.42), TextTransparency = 1 }):Play()
	task.delay(1.6, function()
		l:Destroy()
	end)
end

---------------------------------------------------------------------------
-- big centre warning text (Lurker)
---------------------------------------------------------------------------
local warningText = scaled(label({
	Name = "Warning",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.25),
	Size = UDim2.new(0.8, 0, 0, 60),
	Font = HEAD_FONT,
	TextColor3 = Color3.fromRGB(255, 80, 80),
	Text = "",
	Visible = false,
	Parent = fx,
}))
textStroke().Parent = warningText
function UI.warning(text: string?, seconds: number?)
	if not text then
		warningText.Visible = false
		return
	end
	warningText.Text = text
	warningText.Visible = true
	pop(warningText)
	local my = text
	task.delay(seconds or 3, function()
		if warningText.Text == my then
			warningText.Visible = false
		end
	end)
end

---------------------------------------------------------------------------
-- rescue popup
---------------------------------------------------------------------------
local rescueFrame = scaled(new("Frame", {
	Name = "Rescue",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.6),
	Size = UDim2.fromOffset(380, 140),
	BackgroundColor3 = PANEL,
	Visible = false,
	Parent = hud,
}, { corner(16), stroke(BAD, 3) }))
local rescueText = label({ Size = UDim2.new(1, -20, 0, 50), Position = UDim2.fromOffset(10, 8), Font = HEAD_FONT, Text = "", Parent = rescueFrame })
local rescueButton = button({ Name = "RescueButton", Size = UDim2.new(0.62, 0, 0, 46), Position = UDim2.new(0.04, 0, 0, 74), BackgroundColor3 = GOOD, Text = "Rescue", Parent = rescueFrame }, function()
	local data = State.data
	if not data then
		return
	end
	if data.freeRescueAvailable then
		Remotes.Rescue:FireServer()
	elseif Config.Products.BagRescue ~= 0 then
		MarketplaceService:PromptProductPurchase(player, Config.Products.BagRescue)
	end
	rescueFrame.Visible = false
end)
button({ Size = UDim2.new(0.28, 0, 0, 46), Position = UDim2.new(0.68, 0, 0, 74), BackgroundColor3 = PANEL_2, Text = "Let it go", Parent = rescueFrame }, function()
	rescueFrame.Visible = false
end)

function UI.showRescue(lostCount: number)
	local data = State.data
	local free = data and data.freeRescueAvailable
	if not free and Config.Products.BagRescue == 0 then
		UI.toast("The Lurker ate " .. lostCount .. " fish! Sell before dark next time.", "error")
		return
	end
	rescueText.Text = "🦷 The Lurker swallowed your bag (" .. lostCount .. " fish)!"
	rescueButton.Text = if free then "Rescue (FREE · 1/day)" else "Rescue · R$ " .. Config.ProductInfo.BagRescue.price
	rescueFrame.Visible = true
	pop(rescueFrame)
	task.delay(Config.RESCUE_WINDOW, function()
		rescueFrame.Visible = false
	end)
end

---------------------------------------------------------------------------
-- panels (Shop / Index / Tale / Daily / Store)
---------------------------------------------------------------------------
local panel = new("Frame", {
	Name = "Panel",
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.9, 0.82),
	BackgroundColor3 = PANEL,
	Visible = false,
	ZIndex = 20,
	Parent = hud,
}, { corner(18), stroke(ACCENT, 3), new("UISizeConstraint", { MaxSize = Vector2.new(640, 540) }) })
local panelTitle = label({ Name = "PanelTitle", Size = UDim2.new(1, -80, 0, 40), Position = UDim2.fromOffset(16, 8), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, Text = "", ZIndex = 21, Parent = panel })
local panelContent = new("ScrollingFrame", {
	Name = "PanelContent",
	Size = UDim2.new(1, -24, 1, -64),
	Position = UDim2.fromOffset(12, 56),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollBarThickness = 6,
	AutomaticCanvasSize = Enum.AutomaticSize.Y,
	CanvasSize = UDim2.new(),
	ZIndex = 21,
	Parent = panel,
})
local openPanelName: string? = nil
function UI.closePanel()
	openPanelName = nil
	panel.Visible = false
end
button({ AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(40, 40), BackgroundColor3 = BAD, Text = "X", ZIndex = 22, Parent = panel }, function()
	UI.closePanel()
end)

local function clearContent()
	for _, c in panelContent:GetChildren() do
		c:Destroy()
	end
end

local function listLayout(parent: Instance, padding: number?)
	new("UIListLayout", { Padding = UDim.new(0, padding or 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = parent })
end

local function row(order: number, height: number): Frame
	return new("Frame", { Size = UDim2.new(1, -8, 0, height), BackgroundColor3 = PANEL_2, LayoutOrder = order, ZIndex = 21, Parent = panelContent }, { corner(12) })
end

local builders: { [string]: (any) -> () } = {}

builders.Shop = function(data)
	panelTitle.Text = "🎣 Rod Shop"
	listLayout(panelContent)
	for i, rod in Config.Rods do
		local r = row(i, 64)
		local owned = table.find(data.ownedRods, i) ~= nil
		label({ Size = UDim2.new(0.5, 0, 0, 28), Position = UDim2.fromOffset(12, 6), Font = HEAD_FONT, TextColor3 = rod.color, TextXAlignment = Enum.TextXAlignment.Left, Text = rod.name, ZIndex = 22, Parent = r })
		label({
			Size = UDim2.new(0.62, 0, 0, 20),
			Position = UDim2.fromOffset(12, 36),
			TextColor3 = Color3.fromRGB(190, 200, 220),
			TextXAlignment = Enum.TextXAlignment.Left,
			Text = string.format("⚡ Power x%d · Luck x%.2f · 🔦 Light +%d", rod.powerMult, rod.luck, rod.light or 0),
			ZIndex = 22,
			Parent = r,
		})
		local text, color
		if data.rod == i then
			text, color = "Equipped", PANEL
		elseif owned then
			text, color = "Equip", GOOD
		else
			text = "💰 " .. Formulas.short(rod.price)
			color = if data.coins >= rod.price then ACCENT else Color3.fromRGB(90, 90, 100)
		end
		button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 44), BackgroundColor3 = color, Text = text, ZIndex = 22, Parent = r }, function()
			if data.rod ~= i then
				Remotes.BuyRod:FireServer(i)
			end
		end)
	end
	local nextBag = Config.Bags[data.bagLevel + 1]
	local r = row(100, 64)
	label({ Size = UDim2.new(0.6, 0, 0, 28), Position = UDim2.fromOffset(12, 6), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, Text = "🎒 Bag: " .. data.capacity .. " slots", ZIndex = 22, Parent = r })
	label({ Size = UDim2.new(0.6, 0, 0, 20), Position = UDim2.fromOffset(12, 36), TextColor3 = Color3.fromRGB(190, 200, 220), TextXAlignment = Enum.TextXAlignment.Left, Text = if nextBag then ("Upgrade to " .. nextBag.capacity .. " slots") else "Max size!", ZIndex = 22, Parent = r })
	if nextBag then
		button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 44), BackgroundColor3 = if data.coins >= nextBag.price then ACCENT else Color3.fromRGB(90, 90, 100), Text = "💰 " .. Formulas.short(nextBag.price), ZIndex = 22, Parent = r }, function()
			Remotes.BuyBag:FireServer()
		end)
	end
end

builders.Index = function(data)
	local total, found = #FishData.list, 0
	for _ in data.index do
		found += 1
	end
	panelTitle.Text = string.format("📖 Fish Index  %d/%d", found, total)
	local luck = Formulas.luck(data.rod, os.time() < (ReplicatedStorage:GetAttribute("LuckBoostUntil") or 0))
	local distance = Formulas.castDistance(data.power)
	local dayOdds = FishData.getOdds(luck, false, distance)
	local nightOdds = FishData.getOdds(luck, true, distance)
	local function mutLine(m)
		return string.format("%s 1 in %d (x%d%s)", m.id, math.floor(1 / m.chance + 0.5), m.mult, if m.nightOnly then ", night" else "")
	end
	local muts = {}
	for _, m in Config.Mutations do
		table.insert(muts, mutLine(m))
	end

	label({
		Size = UDim2.new(1, -8, 0, 46),
		TextColor3 = Color3.fromRGB(190, 200, 220),
		TextWrapped = true,
		Text = string.format("Exact odds at your cast (%dm) with your rod (luck x%.2f). Each fish needs a minimum cast distance. Mutations: %s.", math.floor(distance), luck, table.concat(muts, " · ")),
		LayoutOrder = 0,
		ZIndex = 22,
		Parent = panelContent,
	})
	local grid = new("Frame", { Size = UDim2.new(1, -8, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 21, Parent = panelContent })
	new("UIGridLayout", { CellSize = UDim2.new(0.5, -6, 0, 118), CellPadding = UDim2.fromOffset(8, 8), SortOrder = Enum.SortOrder.LayoutOrder, Parent = grid })
	listLayout(panelContent)

	local function oneIn(p: number?): string
		if not p or p <= 0 then
			return "—"
		end
		return "1 in " .. Formulas.comma(math.max(1, math.floor(1 / p + 0.5)))
	end

	for i, fish in FishData.list do
		local entry = data.index[fish.id]
		local rarity = Config.Rarities[fish.tier]
		local cell = new("Frame", { BackgroundColor3 = PANEL_2, LayoutOrder = i, ZIndex = 22, Parent = grid }, { corner(10), stroke(rarity.color, 2) })
		label({
			Size = UDim2.new(1, -12, 0, 26),
			Position = UDim2.fromOffset(6, 4),
			Font = HEAD_FONT,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = if entry then rarity.color else Color3.fromRGB(120, 120, 130),
			Text = (if entry then fish.name else "???") .. (if fish.nightOnly then " 🌙" else "") .. (if entry and entry.m and entry.m.Gold then " 🟡" else "") .. (if entry and entry.m and entry.m.Diamond then " 💎" else "") .. (if entry and entry.m and entry.m.Rainbow then " 🌈" else ""),
			ZIndex = 23,
			Parent = cell,
		})
		label({
			Size = UDim2.new(1, -12, 0, 18),
			Position = UDim2.fromOffset(6, 32),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(190, 200, 220),
			Text = rarity.name .. " · from " .. fish.minDist .. "m" .. (if entry then string.format(" · caught %d", entry.c) else ""),
			ZIndex = 23,
			Parent = cell,
		})
		label({
			Size = UDim2.new(1, -12, 0, 18),
			Position = UDim2.fromOffset(6, 56),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromRGB(255, 220, 140),
			Text = if distance < fish.minDist then ("🔒 cast " .. fish.minDist .. "m to unlock") else ("☀ " .. oneIn(dayOdds[fish.id]) .. "   🌙 " .. oneIn(nightOdds[fish.id])),
			ZIndex = 23,
			Parent = cell,
		})
		label({
			Name = "Lore",
			Size = UDim2.new(1, -12, 0, 30),
			Position = UDim2.fromOffset(6, 82),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
			Font = Enum.Font.GothamMedium,
			TextColor3 = Color3.fromRGB(170, 180, 200),
			Text = if entry and fish.lore then fish.lore else "Catch it to learn its story…",
			ZIndex = 23,
			Parent = cell,
		})
	end
end

local questById = {}
for _, q in Config.QuestPool do
	questById[q.id] = q
end

local function questComplete(entry): boolean
	local q = questById[entry.id]
	return q ~= nil and entry.p >= q.goal
end

builders.Quests = function(data)
	panelTitle.Text = "📋 Daily Quests"
	listLayout(panelContent)
	local list = (data.quests and data.quests.list) or {}
	for slot, entry in list do
		local q = questById[entry.id]
		if q then
			local r = row(slot, 76)
			label({ Size = UDim2.new(0.62, 0, 0, 26), Position = UDim2.fromOffset(12, 6), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, Text = q.text, ZIndex = 22, Parent = r })
			local back = new("Frame", { Size = UDim2.new(0.6, 0, 0, 14), Position = UDim2.fromOffset(12, 38), BackgroundColor3 = PANEL, ZIndex = 22, Parent = r }, { corner(7) })
			new("Frame", { Size = UDim2.fromScale(math.clamp(entry.p / q.goal, 0, 1), 1), BackgroundColor3 = GOOD, BorderSizePixel = 0, ZIndex = 23, Parent = back }, { corner(7) })
			local reward = {}
			if q.coins then
				table.insert(reward, "💰 " .. Formulas.comma(Formulas.questCoins(q.coins, data.rebirths)))
			end
			if q.bait then
				table.insert(reward, "✨ " .. q.bait .. " bait")
			end
			label({ Size = UDim2.new(0.6, 0, 0, 16), Position = UDim2.fromOffset(12, 56), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(190, 200, 220), Text = Formulas.comma(entry.p) .. " / " .. Formulas.comma(q.goal) .. "   Reward: " .. table.concat(reward, " + "), ZIndex = 22, Parent = r })
			local text, color
			if entry.done then
				text, color = "Done ✓", PANEL
			elseif entry.p >= q.goal then
				text, color = "Claim!", GOOD
			else
				text, color = "In progress", Color3.fromRGB(90, 90, 100)
			end
			button({ Name = "QuestClaim" .. slot, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 44), BackgroundColor3 = color, Text = text, ZIndex = 22, Parent = r }, function()
				if not entry.done and entry.p >= q.goal then
					Remotes.ClaimQuest:FireServer(slot)
				end
			end)
		end
	end
	label({ Size = UDim2.new(1, -8, 0, 24), TextColor3 = Color3.fromRGB(190, 200, 220), Text = "New quests every day at 00:00 UTC", LayoutOrder = 99, ZIndex = 22, Parent = panelContent })
end

builders.Tale = function(data)
	panelTitle.Text = "🌈 Rebirth"
	listLayout(panelContent, 10)
	local mult = 1 + data.rebirths
	label({
		Size = UDim2.new(1, -8, 0, 90),
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "Rebirth to multiply your Power gain FOREVER.\nYou LOSE: Power, coins, rods, bag upgrades.\nYou KEEP: your aquarium fish, Fish Index and Golden Bait."
			.. (if data.rebirths == 0 then "\nFirst rebirth also unlocks free Auto-Reel!" else ""),
		LayoutOrder = 1,
		ZIndex = 22,
		Parent = panelContent,
	})
	local gain = label({ Name = "RebirthGain", Size = UDim2.new(1, -8, 0, 34), Font = HEAD_FONT, Text = string.format("Power x%d → x%d   ·   Money +%d%% → +%d%%", mult, mult + 1, math.floor(data.rebirths * Config.REBIRTH_INCOME_BONUS * 100), math.floor((data.rebirths + 1) * Config.REBIRTH_INCOME_BONUS * 100)), LayoutOrder = 2, ZIndex = 22, Parent = panelContent })
	UI.rainbow(gain)
	local back = new("Frame", { Size = UDim2.new(1, -8, 0, 26), BackgroundColor3 = PANEL_2, LayoutOrder = 3, ZIndex = 22, Parent = panelContent }, { corner(8) })
	local pct = math.clamp(data.power / data.rebirthCost, 0, 1)
	new("Frame", { Size = UDim2.fromScale(pct, 1), BackgroundColor3 = GOOD, BorderSizePixel = 0, ZIndex = 23, Parent = back }, { corner(8) })
	label({ Size = UDim2.fromScale(1, 1), Font = HEAD_FONT, Text = "⚡ " .. Formulas.short(data.power) .. " / " .. Formulas.short(data.rebirthCost), ZIndex = 24, Parent = back })
	local b = button({ Name = "RebirthButton", Size = UDim2.new(1, -8, 0, 52), BackgroundColor3 = if pct >= 1 then GOOD else Color3.fromRGB(90, 90, 100), Text = "REBIRTH!", LayoutOrder = 4, ZIndex = 22, Parent = panelContent }, function()
		Remotes.Rebirth:FireServer()
		UI.closePanel()
	end)
	if pct >= 1 then
		UI.rainbow(b)
	end
end

-- Aquarium + bag: display fish to earn every second, take them out, upgrade slots
builders.Fish = function(data)
	local slots = data.aquariumSlots
	local displayed = data.aquarium.fish
	local income = 0
	for _, f in displayed do
		income += Formulas.fishIncome(f.id, f.kg, f.n == true, f.m)
	end
	income *= data.moneyMult
	panelTitle.Text = string.format("🐠 Aquarium %d/%d · $%s/s", #displayed, slots, Formulas.short(income))
	listLayout(panelContent, 6)
	local order = 0
	local function fishRow(entry, buttonText: string, buttonColor: Color3, onClick: () -> (), name: string)
		order += 1
		local fish = FishData.byId[entry.id]
		if not fish then
			return
		end
		local rarity = Config.Rarities[fish.tier]
		local m = Formulas.mutation(entry.m)
		local r = row(order, 58)
		r.Name = name
		local title = label({ Size = UDim2.new(0.62, 0, 0, 26), Position = UDim2.fromOffset(12, 4), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = if m then m.color else rarity.color, Text = (if m then (m.id .. " ") else "") .. fish.name, ZIndex = 22, Parent = r })
		if rarity.rainbow or (m and m.rainbow) then
			UI.rainbow(title)
		end
		label({ Size = UDim2.new(0.62, 0, 0, 20), Position = UDim2.fromOffset(12, 32), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(190, 200, 220), Text = string.format("%s · %.1f kg · $%s/s · sells %s", rarity.name, entry.kg, Formulas.short(Formulas.fishIncome(entry.id, entry.kg, entry.n == true, entry.m) * data.moneyMult), Formulas.short(Formulas.sellValue(entry.id, entry.kg, entry.n == true, data.moneyMult, entry.m))), ZIndex = 22, Parent = r })
		button({ Name = "Action", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(130, 40), BackgroundColor3 = buttonColor, Text = buttonText, ZIndex = 22, Parent = r }, onClick)
	end
	-- upgrade row
	order += 1
	local up = row(order, 50)
	local price = Config.AQUARIUM_SLOT_PRICES[data.aquarium.upgrades + 1]
	label({ Size = UDim2.new(0.62, 0, 1, 0), Position = UDim2.fromOffset(12, 0), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, Text = "Displayed fish earn money every second — collect it on your plot's gold pad.", TextWrapped = true, TextScaled = true, ZIndex = 22, Parent = up })
	if price and slots < Config.AQUARIUM_MAX_SLOTS then
		button({ Name = "BuySlots", AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(130, 40), BackgroundColor3 = if data.coins >= price then ACCENT else Color3.fromRGB(90, 90, 100), Text = "+2 slots 💰" .. Formulas.short(price), ZIndex = 22, Parent = up }, function()
			Remotes.BuyAquarium:FireServer()
		end)
	end
	for _, f in displayed do
		fishRow(f, "Take out", Color3.fromRGB(120, 90, 60), function()
			Remotes.Undisplay:FireServer(f.s)
		end, "Displayed" .. f.s)
	end
	order += 1
	label({ Size = UDim2.new(1, -8, 0, 26), Font = HEAD_FONT, Text = string.format("🎒 Bag %d/%d (sell the rest at the Fish Market)", #data.bag, data.capacity), LayoutOrder = order, ZIndex = 22, Parent = panelContent })
	-- when full, "Swap" replaces your weakest displayed fish (only if this one earns more)
	local weakest = math.huge
	for _, f in displayed do
		weakest = math.min(weakest, Formulas.fishIncome(f.id, f.kg, f.n == true, f.m))
	end
	for i, f in data.bag do
		local full = #displayed >= slots
		local better = Formulas.fishIncome(f.id, f.kg, f.n == true, f.m) > weakest
		local text = if not full then "Display" elseif better then "Swap ↔" else "Weaker"
		fishRow(f, text, if not full then GOOD elseif better then ACCENT else Color3.fromRGB(90, 90, 100), function()
			if not full or better then
				Remotes.Display:FireServer(i)
			end
		end, "Bag" .. i)
	end
end

builders.Daily = function(data)
	panelTitle.Text = "🎁 Daily Catch"
	listLayout(panelContent, 10)
	local claimable = data.daily.last ~= data.serverDay
	local nextStreak
	if data.daily.last == data.serverDay - 1 then
		nextStreak = (data.daily.streak % #Config.DailyRewards) + 1
	elseif claimable then
		nextStreak = math.max(1, data.daily.streak - 1)
	else
		nextStreak = data.daily.streak
	end
	local strip = new("Frame", { Size = UDim2.new(1, -8, 0, 100), BackgroundTransparency = 1, LayoutOrder = 1, ZIndex = 21, Parent = panelContent })
	new("UIGridLayout", { CellSize = UDim2.new(1 / 7, -6, 1, 0), CellPadding = UDim2.fromOffset(6, 0), SortOrder = Enum.SortOrder.LayoutOrder, Parent = strip })
	for day, reward in Config.DailyRewards do
		local isNext = day == nextStreak
		local done = (not claimable and day <= data.daily.streak) or (claimable and day < nextStreak)
		local cell = new("Frame", { BackgroundColor3 = if isNext then ACCENT elseif done then GOOD else PANEL_2, LayoutOrder = day, ZIndex = 22, Parent = strip }, { corner(10) })
		local parts = {}
		if reward.coins then
			table.insert(parts, "💰" .. Formulas.short(reward.coins))
		end
		if reward.bait then
			table.insert(parts, "✨" .. reward.bait)
		end
		if reward.power then
			table.insert(parts, "⚡" .. Formulas.short(reward.power))
		end
		label({ Size = UDim2.new(1, -6, 0, 24), Position = UDim2.fromOffset(3, 4), Font = HEAD_FONT, Text = "Day " .. day, ZIndex = 23, Parent = cell })
		label({ Size = UDim2.new(1, -6, 0, 50), Position = UDim2.fromOffset(3, 34), TextWrapped = true, Text = table.concat(parts, "\n"), ZIndex = 23, Parent = cell })
	end
	label({ Size = UDim2.new(1, -8, 0, 40), TextWrapped = true, TextColor3 = Color3.fromRGB(190, 200, 220), Text = "Miss a day and you only step back one day — not to the start. VIP & Premium get +2 Golden Bait every claim.", LayoutOrder = 2, ZIndex = 22, Parent = panelContent })
	button({ Size = UDim2.new(1, -8, 0, 52), BackgroundColor3 = if claimable then GOOD else Color3.fromRGB(90, 90, 100), Text = if claimable then "Claim!" else "Come back tomorrow", LayoutOrder = 3, ZIndex = 22, Parent = panelContent }, function()
		if claimable then
			Remotes.ClaimDaily:FireServer()
		end
	end)
end

builders.Store = function(data)
	panelTitle.Text = "💎 Store"
	listLayout(panelContent)
	local order = 0
	local shown = 0
	local function storeRow(title: string, desc: string, price: number, owned: boolean, id: number, isPass: boolean)
		if id == 0 and not RunService:IsStudio() then
			return
		end
		shown += 1
		order += 1
		local r = row(order, 64)
		label({ Size = UDim2.new(0.62, 0, 0, 26), Position = UDim2.fromOffset(12, 6), Font = HEAD_FONT, TextXAlignment = Enum.TextXAlignment.Left, Text = title, ZIndex = 22, Parent = r })
		label({ Size = UDim2.new(0.62, 0, 0, 22), Position = UDim2.fromOffset(12, 36), TextWrapped = true, TextColor3 = Color3.fromRGB(190, 200, 220), TextXAlignment = Enum.TextXAlignment.Left, Text = desc, ZIndex = 22, Parent = r })
		local text = if owned then "Owned" elseif id == 0 then "Set ID in Config" else "R$ " .. price
		button({ AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(150, 44), BackgroundColor3 = if owned or id == 0 then Color3.fromRGB(90, 90, 100) else GOOD, Text = text, ZIndex = 22, Parent = r }, function()
			if owned or id == 0 then
				return
			end
			if isPass then
				MarketplaceService:PromptGamePassPurchase(player, id)
			else
				MarketplaceService:PromptProductPurchase(player, id)
			end
		end)
	end
	for _, name in { "DoublePower", "DoubleMoney", "BiggerAquarium", "AutoReel", "BiggerBag", "VIP" } do
		local info = Config.PassInfo[name]
		storeRow("⭐ " .. info.title, info.desc, info.price, data.passes[name] == true, Config.GamePasses[name], true)
	end
	for _, name in { "PowerBoost", "LuckBoost", "GoldenBait5", "CoinsSmall", "CoinsMedium", "CoinsLarge" } do
		local info = Config.ProductInfo[name]
		storeRow(info.title, info.desc, info.price, false, Config.Products[name], false)
	end
	if shown == 0 then
		label({ Size = UDim2.new(1, -8, 0, 40), Text = "The store opens soon!", ZIndex = 22, Parent = panelContent })
	end
end

function UI.openPanel(name: string)
	if not builders[name] or not State.data then
		return
	end
	openPanelName = name
	clearContent()
	builders[name](State.data)
	panel.Visible = true
	pop(panel)
end

function UI.isPanelOpen(): boolean
	return openPanelName ~= nil
end

---------------------------------------------------------------------------
-- left menu
---------------------------------------------------------------------------
local menu = scaled(new("Frame", {
	Name = "Menu",
	AnchorPoint = Vector2.new(0, 0.5),
	Position = UDim2.new(0, 10, 0.5, 0),
	Size = UDim2.fromOffset(78, 444),
	BackgroundTransparency = 1,
	Parent = hud,
}, { new("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder }) }))

UI.menuButtons = {} :: { [string]: TextButton }
local function menuButton(key: string, icon: string, text: string, color: Color3, order: number, onClick: () -> ())
	local b = button({ Name = "Menu_" .. key, Size = UDim2.fromOffset(72, 52), BackgroundColor3 = color, Text = "", LayoutOrder = order, Parent = menu }, onClick)
	label({ Size = UDim2.new(1, 0, 0, 26), Position = UDim2.fromOffset(0, 2), Font = HEAD_FONT, Text = icon, Parent = b })
	local l = label({ Size = UDim2.new(1, 0, 0, 14), Position = UDim2.fromOffset(0, 32), Font = HEAD_FONT, Text = text, Parent = b })
	textStroke().Parent = l
	new("Frame", { Name = "Dot", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(16, 16), BackgroundColor3 = BAD, Visible = false, Parent = b }, { corner(8) })
	UI.menuButtons[key] = b
	return b
end

local function toggle(name: string)
	if openPanelName == name then
		UI.closePanel()
	else
		UI.openPanel(name)
	end
end
menuButton("Shop", "🎣", "SHOP", Color3.fromRGB(70, 110, 190), 1, function()
	toggle("Shop")
end)
menuButton("Fish", "🐠", "AQUARIUM", Color3.fromRGB(30, 150, 200), 2, function()
	toggle("Fish")
end)
menuButton("Index", "📖", "INDEX", Color3.fromRGB(120, 80, 170), 3, function()
	toggle("Index")
end)
menuButton("Quests", "📋", "QUESTS", Color3.fromRGB(40, 140, 160), 4, function()
	toggle("Quests")
end)
menuButton("Tale", "🌈", "REBIRTH", Color3.fromRGB(170, 120, 50), 5, function()
	toggle("Tale")
end)
menuButton("Daily", "🎁", "DAILY", Color3.fromRGB(60, 150, 90), 6, function()
	toggle("Daily")
end)
menuButton("Store", "💎", "STORE", Color3.fromRGB(190, 60, 120), 7, function()
	toggle("Store")
end)
local autoButton = menuButton("Auto", "🤖", "AUTO", Color3.fromRGB(90, 90, 100), 8, function()
	if UI.onAutoToggle then
		UI.onAutoToggle()
	end
end)
autoButton.Visible = false

function UI.setAutoVisual(on: boolean)
	autoButton.BackgroundColor3 = if on then GOOD else Color3.fromRGB(90, 90, 100)
end

-- pulsing highlight for onboarding ("click THIS")
local pulsing: { [string]: boolean } = {}
function UI.pulse(key: string, on: boolean)
	local b = UI.menuButtons[key]
	if not b or (pulsing[key] or false) == on then
		return
	end
	pulsing[key] = on
	local s = b:FindFirstChildOfClass("UIStroke")
	if s then
		s.Color = if on then Color3.fromRGB(255, 255, 120) else Color3.new(0, 0, 0)
		s.Thickness = if on then 4 else 2
	end
end

---------------------------------------------------------------------------
-- refresh from state
---------------------------------------------------------------------------
State.observe(function(data)
	coinsText.Text = "💰 " .. Formulas.short(data.coins)
	UI.setPower(data.power, data.powerPerSecond)
	bagText.Text = "🐟 " .. #data.bag .. "/" .. data.capacity
	bagText.TextColor3 = if #data.bag >= data.capacity then BAD else WHITE
	baitText.Text = "✨ " .. data.goldenBait
	autoButton.Visible = data.canAuto
	local dailyDot = UI.menuButtons.Daily:FindFirstChild("Dot") :: Frame
	dailyDot.Visible = data.daily.last ~= data.serverDay
	local taleDot = UI.menuButtons.Tale:FindFirstChild("Dot") :: Frame
	taleDot.Visible = data.power >= data.rebirthCost
	local fishDot = UI.menuButtons.Fish:FindFirstChild("Dot") :: Frame
	fishDot.Visible = #data.bag > 0 and #data.aquarium.fish < data.aquariumSlots
	local questDot = UI.menuButtons.Quests:FindFirstChild("Dot") :: Frame
	local claimable = false
	for _, entry in (data.quests and data.quests.list) or {} do
		if not entry.done and questComplete(entry) then
			claimable = true
		end
	end
	questDot.Visible = claimable
	if openPanelName then
		local scroll = panelContent.CanvasPosition
		clearContent()
		builders[openPanelName](data)
		panelContent.CanvasPosition = scroll
	end
end)

-- clock + boost every frame-ish
task.spawn(function()
	while true do
		local phase = ReplicatedStorage:GetAttribute("Phase") or "Day"
		local ends = ReplicatedStorage:GetAttribute("PhaseEnds") or 0
		local left = ends - workspace:GetServerTimeNow()
		if phase == "Night" then
			clockText.Text = "🌙 NIGHT · Dawn in " .. fmtTime(left)
			clockText.TextColor3 = Color3.fromRGB(170, 190, 255)
		else
			clockText.Text = "☀ DAY · Night in " .. fmtTime(left)
			clockText.TextColor3 = if left < Config.DUSK_WARNING then Color3.fromRGB(255, 130, 90) else WHITE
		end
		local boostLeft = (ReplicatedStorage:GetAttribute("LuckBoostUntil") or 0) - os.time()
		boostText.Visible = boostLeft > 0
		if boostLeft > 0 then
			boostText.Text = "🍀 SERVER LUCK x" .. Config.LUCK_BOOST_MULT .. " · " .. fmtTime(boostLeft)
		end
		-- second line: Frenzy countdown, or beacon progress once someone has lit one
		local frenzyLeft = (ReplicatedStorage:GetAttribute("FrenzyUntil") or 0) - os.time()
		local beacons = ReplicatedStorage:GetAttribute("BeaconsLit") or 0
		eventText.Position = UDim2.new(0.5, 0, 0, (if boostText.Visible then 188 else 164) * UI.scale)
		if frenzyLeft > 0 then
			eventText.Text = "🔥 FRENZY x" .. Config.FRENZY_LUCK_MULT .. " luck · no Lurker · " .. fmtTime(frenzyLeft)
			eventText.Visible = true
		elseif beacons > 0 then
			eventText.Text = "🔥 Beacons lit " .. beacons .. "/5 — light them all for a FRENZY"
			eventText.Visible = true
		else
			eventText.Visible = false
		end
		task.wait(0.25)
	end
end)

-- keep the HUD scaled to the screen (phones, window resizes, rotating a tablet)
local function applyScale()
	UI.scale = computeScale()
	for inst in topLevel do
		if inst.Parent then
			getScale(inst).Scale = UI.scale
			-- pixel offsets shrink with the sizes, so the layout keeps its proportions
			local base = basePositions[inst]
			if base then
				(inst :: GuiObject).Position = UDim2.new(base.X.Scale, base.X.Offset * UI.scale, base.Y.Scale, base.Y.Offset * UI.scale)
			end
		else
			topLevel[inst] = nil
			basePositions[inst] = nil
		end
	end
end
applyScale()
local function watchCamera()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyScale)
	end
end
watchCamera()
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	watchCamera()
	applyScale()
end)

UI.hud = hud
UI.fx = fx
UI.new = new
UI.button = button
UI.label = label
UI.corner = corner
UI.stroke = stroke
UI.scaled = scaled

return UI
