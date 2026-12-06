--!strict
-- Notify: the one Ui_Notify listener (architecture.md Data Flow A:610, A:631; Content.Messages
-- A:806-823). It validates every message (messageIndex a whole number in Content.Messages; a, b and c
-- nil or finite numbers; a DisplayName string on a Shout row only; every content index in range;
-- anything else is dropped), fills the text (a named placeholder takes the next free number slot in
-- reading order and shows that Content row's displayName; numbers go through RhythmMath.formatNumber),
-- fires ClientState.Message for any module that reacts to a message, and shows it:
-- - DropPayout and HeadlineBonus: PayoutCard ("+a 👏" and "+b 👥" counting up over
--   Motion.CountMinSeconds..CountMaxSeconds, "PERFECT DROP" when c = 1), PayoutChord + Applause;
-- - BossCleared: BossResultCard (Copy.BossWinTitle over Copy.BossWin), CrowdChant; BossLost: the
--   card with the message, CrowdAww then Applause;
-- - FanMail: FanMailCard;
-- - ShoutVenue, ShoutBoss: ShoutBanner (the server keeps Ui.ShoutMinGapSeconds between shouts);
-- - every other message: a toast in ToastStack (at most Ui.ToastMax, Ui.ToastSeconds each).
-- Cards pop in (Motion.Pop from Ui.PopFromScale; no scale under Reduced Motion) and leave
-- (Motion.Leave) after their Ui seconds or their CloseButton. It never grants or decides anything.
-- While ClientState.showtimeReady() (reports/c2/roblox-architect-showtime.md FD1, decision #10, and
-- experience-designer build issue #4) Showtime shows these moments instead: no BossResultCard (its
-- sounds stay), no GearLanded or VenueBooked toast, and shouts go to Showtime's ticker through
-- ClientState.Shout instead of the ShoutBanner. Showtime may drop the next toast of one message
-- (skipToast: the first win's glow line on its result card). While ShowGui.Ticker shows, ToastStack
-- lifts so its bottom stays Ui.TagRingGapPx above the ticker.
-- The story (reports/c4/roblox-architect-story.md, run S6): {chapter} names a Content.Chapters row
-- and {setlist} a Content.Setlists row; ChapterCleared is Showtime's ChapterCard while it runs (a
-- toast otherwise); RecordFreed and TeleportFailed are toasts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local ClientState = require(script.Parent.ClientState)
local Sfx = require(script.Parent.Sfx)

type Message = Content.Message
type Named = { displayName: string }
type Count = {
	label: TextLabel,
	copyKey: string,
	slot: string,
	target: number,
	startAt: number,
	seconds: number,
}

local Ui = Balance.Ui
local Motion = Balance.Motion
local Messages = Content.Messages

local SLOTS = { "a", "b", "c" }
local NAME_PLACEHOLDER = "name"
local PLACEHOLDER = "{(%w+)}"
local POP_SCALE = "PopScale"
local TEMPLATE_NAME = "RowTemplate"
local TOAST_NAME = "Toast"
local PERFECT_FLAG = 1 -- DropPayout c = 1: a Perfect Drop
local COUNT_STYLE = Enum.EasingStyle.Quad -- the count-up eases Quad Out (UI Brief A:1091)
local COUNT_DIRECTION = Enum.EasingDirection.Out
local MESSAGE_DROP_PAYOUT = "DropPayout"
local MESSAGE_HEADLINE_BONUS = "HeadlineBonus"
local MESSAGE_BOSS_CLEARED = "BossCleared"
local MESSAGE_BOSS_LOST = "BossLost"
local MESSAGE_FAN_MAIL = "FanMail"
local MESSAGE_PASS_ACTIVE = "PassActive" -- its {product} indexes Products.Passes, not DevProducts
local PRODUCT_PLACEHOLDER = "product"
local SHOUTS: { [string]: boolean } = { ShoutVenue = true, ShoutBoss = true }
-- The toasts Showtime replaces while it runs: the gear's ticker card, the booking's ticker line,
-- the cleared chapter's ChapterCard.
local SHOWTIME_TOASTS: { [string]: boolean } =
	{ GearLanded = true, VenueBooked = true, ChapterCleared = true }
local TICKER_NAME = "Ticker" -- ShowGui.Ticker (Showtime's), which ToastStack keeps clear of
-- A named placeholder -> the list its number slot indexes.
local NAMED_LISTS: { [string]: { Named } } = {
	gear = Content.Gear :: any,
	venue = Content.Venues :: any,
	rival = Content.Rivals :: any,
	glow = Content.Glows :: any,
	track = Content.Tracks :: any,
	chapter = Content.Chapters :: any,
	setlist = Content.Setlists :: any,
	[PRODUCT_PLACEHOLDER] = Products.DevProducts :: any,
}

local Notify = {}

local _payout: GuiObject? = nil
local _cheersLine: TextLabel? = nil
local _fansLine: TextLabel? = nil
local _perfectLine: GuiObject? = nil
local _bossCard: GuiObject? = nil
local _bossTitle: TextLabel? = nil
local _bossDetail: TextLabel? = nil
local _mailCard: GuiObject? = nil
local _mailLabel: TextLabel? = nil
local _shoutBanner: GuiObject? = nil
local _shoutLabel: TextLabel? = nil
local _toastStack: GuiObject? = nil
local _toastTemplate: GuiObject? = nil
local _toasts: { GuiObject } = {}
local _toastOrder = 0
local _cardTokens: { [GuiObject]: number } = {}
local _counts: { Count } = {}
local _hud: GuiObject? = nil
local _ticker: GuiObject? = nil
local _stackRest = UDim2.new() -- ToastStack's Position as built
local _skipToasts: { [string]: boolean } = {} -- message ids whose next toast Showtime drops

local function finiteOrNil(value: unknown): boolean
	return value == nil or ClientState.finite(value) ~= nil
end

-- message.text filled from (a, b, c) and a shout's DisplayName; nil when a slot or index is missing.
local function fillMessage(
	message: Message,
	numbers: { [string]: number? },
	displayName: string?
): string?
	local text = message.text
	local used: { [string]: boolean } = {}
	for key in string.gmatch(text, PLACEHOLDER) do
		if table.find(SLOTS, key) then
			used[key] = true
		end
	end
	local free: { string } = {}
	local values: ClientState.Values = {}
	for _, slot in SLOTS do
		local number = numbers[slot]
		if used[slot] then
			if number == nil then
				return nil
			end
			values[slot] = number
		else
			table.insert(free, slot)
		end
	end
	local nextFree = 1
	for key in string.gmatch(text, PLACEHOLDER) do
		if key == NAME_PLACEHOLDER then
			if displayName == nil then
				return nil
			end
			values[key] = displayName
		elseif values[key] == nil then
			local list = NAMED_LISTS[key]
			if key == PRODUCT_PLACEHOLDER and message.id == MESSAGE_PASS_ACTIVE then
				list = Products.Passes :: any
			end
			local slot = free[nextFree]
			nextFree += 1
			local row = if list and slot then ClientState.rowAt(list, numbers[slot]) else nil
			if row == nil then
				return nil
			end
			values[key] = row.displayName
		end
	end
	return ClientState.fill(text, values)
end

-- Cards -------------------------------------------------------------------------------------------

local function popScale(object: GuiObject): UIScale?
	local scale = object:FindFirstChild(POP_SCALE)
	return if scale and scale:IsA("UIScale") then scale else nil
end

local function popIn(object: GuiObject)
	local scale = popScale(object)
	if scale == nil then
		return
	end
	if ClientState.reducedMotion() then
		scale.Scale = 1
		return
	end
	scale.Scale = Ui.PopFromScale
	TweenService:Create(scale, ClientState.tweenInfo(Motion.Pop), { Scale = 1 }):Play()
end

-- Hides a card (after the Motion.Leave tween); a newer show cancels the hide.
local function hideCard(card: GuiObject)
	local token = (_cardTokens[card] or 0) + 1
	_cardTokens[card] = token
	local scale = popScale(card)
	if scale == nil or ClientState.reducedMotion() or not card.Visible then
		card.Visible = false
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	tween.Completed:Once(function()
		if _cardTokens[card] == token then
			card.Visible = false
			scale.Scale = 1
		end
	end)
	tween:Play()
end

-- Shows a card for seconds (a repeat restarts it).
local function showCard(card: GuiObject, seconds: number)
	local token = (_cardTokens[card] or 0) + 1
	_cardTokens[card] = token
	card.Visible = true
	popIn(card)
	task.delay(seconds, function()
		if _cardTokens[card] == token then
			hideCard(card)
		end
	end)
end

local function bindClose(card: GuiObject?)
	local close = ClientState.find(card, "CloseButton", "GuiButton")
	if card and close then
		close.Activated:Connect(function()
			hideCard(card)
		end)
	end
end

-- Toasts ------------------------------------------------------------------------------------------

local function refreshStack()
	local stack = _toastStack
	if stack == nil then
		return
	end
	local live = false
	for _, child in stack:GetChildren() do
		if child.Name == TOAST_NAME then
			live = true
			break
		end
	end
	stack.Visible = live
end

local function removeToast(row: GuiObject, animated: boolean)
	local index = table.find(_toasts, row)
	if index == nil then
		return
	end
	table.remove(_toasts, index)
	local scale = popScale(row)
	if not animated or scale == nil or ClientState.reducedMotion() then
		row:Destroy()
		refreshStack()
		return
	end
	local tween =
		TweenService:Create(scale, ClientState.tweenInfo(Motion.Leave), { Scale = Ui.PopFromScale })
	tween.Completed:Once(function()
		row:Destroy()
		refreshStack()
	end)
	tween:Play()
end

-- A toast with text, newest at the bottom; a toast past Ui.ToastMax pushes the oldest out.
function Notify.toast(text: string)
	local stack = _toastStack
	local template = _toastTemplate
	if stack == nil or template == nil then
		return
	end
	_toastOrder += 1
	local row = template:Clone()
	row.Name = TOAST_NAME
	row.LayoutOrder = _toastOrder
	local label = ClientState.find(row, "ToastLabel", "TextLabel")
	if label then
		label.Text = text
	end
	row.Visible = true
	row.Parent = stack
	stack.Visible = true
	table.insert(_toasts, row)
	while #_toasts > Ui.ToastMax do
		removeToast(_toasts[1], false)
	end
	popIn(row)
	task.delay(Ui.ToastSeconds, removeToast, row, true)
end

-- The payout card ---------------------------------------------------------------------------------

-- Count-up seconds: Motion.CountMinSeconds for one digit up to CountMaxSeconds at CountFullDigits.
local function countSeconds(target: number): number
	local digits = #tostring(math.floor(math.abs(target)))
	local span = math.max(1, Motion.CountFullDigits - 1)
	local fraction = math.clamp((digits - 1) / span, 0, 1)
	return Motion.CountMinSeconds + (Motion.CountMaxSeconds - Motion.CountMinSeconds) * fraction
end

local function startCount(
	label: TextLabel?,
	copyKey: string,
	slot: string,
	target: number,
	seconds: number
)
	if label == nil then
		return
	end
	for index = #_counts, 1, -1 do
		if _counts[index].label == label then
			table.remove(_counts, index)
		end
	end
	label.Text = ClientState.copy(copyKey, { [slot] = 0 })
	table.insert(_counts, {
		label = label,
		copyKey = copyKey,
		slot = slot,
		target = target,
		startAt = os.clock(),
		seconds = seconds,
	})
end

local function showPayout(cheers: number, fans: number, perfect: boolean, fallback: string)
	local card = _payout
	if card == nil then
		Notify.toast(fallback)
		return
	end
	local seconds = countSeconds(math.max(cheers, fans))
	startCount(_cheersLine, "PayoutCheers", "a", cheers, seconds)
	startCount(_fansLine, "PayoutFans", "b", fans, seconds)
	local perfectLine = _perfectLine
	if perfectLine then
		perfectLine.Visible = perfect
	end
	showCard(card, Ui.PayoutCardSeconds + seconds)
	Sfx.play("PayoutChord")
	Sfx.play("Applause")
end

-- Routing -----------------------------------------------------------------------------------------

local function showBossResult(title: string, detail: string)
	local card = _bossCard
	if card == nil then
		Notify.toast(if detail ~= "" then title .. " " .. detail else title)
		return
	end
	local titleLabel = _bossTitle
	if titleLabel then
		titleLabel.Text = title
	end
	local detailLabel = _bossDetail
	if detailLabel then
		detailLabel.Text = detail
		detailLabel.Visible = detail ~= ""
	end
	showCard(card, Ui.CardSeconds)
end

-- While Showtime runs, the result is its show (VOLT's reaction, the result card); the crowd's sounds
-- stay here. Without it, BossResultCard as before.
local function route(id: string, text: string, a: number?, b: number?, c: number?)
	local showtime = ClientState.showtimeReady()
	if id == MESSAGE_DROP_PAYOUT then
		showPayout(a or 0, b or 0, c == PERFECT_FLAG, text)
	elseif id == MESSAGE_HEADLINE_BONUS then
		showPayout(a or 0, b or 0, false, text)
	elseif id == MESSAGE_BOSS_CLEARED then
		if not showtime then
			local rival = ClientState.rowAt(Content.Rivals, c)
			local title = ClientState.copy(
				"BossWinTitle",
				{ rival = if rival then rival.displayName else "" }
			)
			showBossResult(title, ClientState.copy("BossWin", { a = a or 0, b = b or 0 }))
		end
		Sfx.play("CrowdChant")
	elseif id == MESSAGE_BOSS_LOST then
		if not showtime then
			showBossResult(text, "")
		end
		Sfx.playThen("CrowdAww", "Applause")
	elseif id == MESSAGE_FAN_MAIL then
		local card, label = _mailCard, _mailLabel
		if card and label then
			label.Text = text
			showCard(card, Ui.CardSeconds)
		else
			Notify.toast(text)
		end
	elseif SHOUTS[id] then
		local banner, label = _shoutBanner, _shoutLabel
		if showtime then
			ClientState.Shout:Fire(text, id) -- Showtime's ticker carries it (decision #10)
		elseif banner and label then
			label.Text = text
			showCard(banner, Ui.ShoutSeconds)
		else
			Notify.toast(text)
		end
	elseif showtime and SHOWTIME_TOASTS[id] then
		return -- Showtime's ticker says it (FD3.4; build issue #4)
	elseif _skipToasts[id] then
		_skipToasts[id] = nil -- Showtime shows this one itself (the first win's glow line)
	else
		Notify.toast(text)
	end
end

-- Showtime: the next toast of this Content.Messages id (before the next track's clock) is not shown,
-- because a Showtime card carries its words (the first boss win's "New glow" line).
function Notify.skipToast(messageId: string)
	_skipToasts[messageId] = true
end

-- FanMailCard shows now (it keeps the hero spot: Showtime starts no ShowCard over it, decision #10).
function Notify.fanMailShowing(): boolean
	local card = _mailCard
	return card ~= nil and card.Visible
end

-- Ui_Notify(messageIndex, a?, b?, c?, displayName?): numbers only, plus a DisplayName on shouts.
local function onNotify(
	rawIndex: unknown,
	rawA: unknown,
	rawB: unknown,
	rawC: unknown,
	rawName: unknown
)
	local index = ClientState.whole(rawIndex, 1, #Messages)
	if index == nil then
		return
	end
	if not (finiteOrNil(rawA) and finiteOrNil(rawB) and finiteOrNil(rawC)) then
		return
	end
	local message = Messages[index]
	local displayName: string? = nil
	if SHOUTS[message.id] then
		if typeof(rawName) ~= "string" then
			return
		end
		displayName = rawName :: string
	end
	local a, b, c = ClientState.finite(rawA), ClientState.finite(rawB), ClientState.finite(rawC)
	local text = fillMessage(message, { a = a, b = b, c = c }, displayName)
	if text == nil then
		return
	end
	ClientState.Message:Fire(message.id, a, b, c, text)
	route(message.id, text, a, b, c)
end

function Notify.init(context: ClientState.Context)
	local hud = context.hud
	if hud == nil then
		error("Notify: DropGui.Hud is missing")
	end
	local payout = ClientState.find(hud, "PayoutCard", "GuiObject")
	_payout = payout
	_cheersLine = ClientState.find(payout, "CheersLine", "TextLabel")
	_fansLine = ClientState.find(payout, "FansLine", "TextLabel")
	_perfectLine = ClientState.find(payout, "PerfectLine", "GuiObject")
	local bossCard = ClientState.find(hud, "BossResultCard", "GuiObject")
	_bossCard = bossCard
	_bossTitle = ClientState.find(bossCard, "TitleLabel", "TextLabel")
	_bossDetail = ClientState.find(bossCard, "DetailLabel", "TextLabel")
	local mailCard = ClientState.find(hud, "FanMailCard", "GuiObject")
	_mailCard = mailCard
	_mailLabel = ClientState.find(mailCard, "MailLabel", "TextLabel")
	local shout = ClientState.find(hud, "ShoutBanner", "GuiObject")
	_shoutBanner = shout
	_shoutLabel = ClientState.find(shout, "ShoutLabel", "TextLabel")
	local stack = ClientState.find(hud, "ToastStack", "GuiObject")
	_toastStack = stack
	_toastTemplate = ClientState.find(stack, TEMPLATE_NAME, "GuiObject")
	for _, card in { payout, bossCard, mailCard, shout } do
		if card then
			card.Visible = false
		end
	end
	if stack then
		stack.Visible = false
		_stackRest = stack.Position
	end
	_hud = hud
	_ticker = ClientState.find(context.showGui, TICKER_NAME, "GuiObject")
	bindClose(bossCard)
	bindClose(mailCard)
	ClientState.Remotes.Ui_Notify.OnClientEvent:Connect(onNotify)
	ClientState.Track:Connect(function()
		table.clear(_skipToasts) -- a skip belongs to the moment that asked for it
	end)
end

-- ToastStack's bottom Ui.TagRingGapPx above ShowGui.Ticker while the ticker shows (build issue #4:
-- one message in one place), else where it was built. Written only when it moves.
local function placeStack()
	local stack, hud, ticker = _toastStack, _hud, _ticker
	if stack == nil or hud == nil then
		return
	end
	local rest = _stackRest
	local position = rest
	local height = hud.AbsoluteSize.Y
	if ticker and ticker.Visible and height > 0 then
		local top = ticker.AbsolutePosition.Y - Ui.TagRingGapPx
		local lifted = (top - hud.AbsolutePosition.Y) / height
		if lifted < rest.Y.Scale then
			position = UDim2.new(rest.X.Scale, rest.X.Offset, lifted, rest.Y.Offset)
		end
	end
	if stack.Position ~= position then
		stack.Position = position
	end
end

-- Every frame: the payout count-ups and the toast stack's place.
function Notify.onRender(_dt: number)
	placeStack()
	if #_counts == 0 then
		return
	end
	local now = os.clock()
	for index = #_counts, 1, -1 do
		local count = _counts[index]
		local progress = math.clamp((now - count.startAt) / count.seconds, 0, 1)
		local eased = TweenService:GetValue(progress, COUNT_STYLE, COUNT_DIRECTION)
		local value = if progress >= 1 then count.target else math.floor(count.target * eased)
		count.label.Text = ClientState.copy(count.copyKey, { [count.slot] = value })
		if progress >= 1 then
			table.remove(_counts, index)
		end
	end
end

return Notify
