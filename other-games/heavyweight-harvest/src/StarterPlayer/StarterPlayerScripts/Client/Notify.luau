--!strict
-- Notify: the one Ui_Notify listener (architecture-v2 B3). It validates every message as v1's
-- onNotify did (an index in range; a, b, c, d nil or finite numbers; a DisplayName string only on a
-- Shout* row; anything else is ignored), fills the Content.Messages placeholders, and routes each
-- row: the harvest facts and Harvest to WeighQueue, the cart beat, the host's lines, the bag pop,
-- the gift beat, the unlock beat (PlotSigns), the chip's row done line, the welcome back (buffered
-- until the patch is bound and the player arrived, dropped after WelcomeBack.BufferSeconds), and
-- MomentGui's calm NoticeCard and WaitingCard. The weigh-off (architecture-v2-drop2 B4, B10):
-- ContestEntry is a harvest fact; ContestCeremony, ContestFirstEntry and ContestResult go straight
-- to Podium, ContestCard and the round marker's pulse (Hud), never into the fact buffer (no harvest
-- group is open when they arrive, and one may open in the same frame); a result with a place sets the
-- Ribbons tab's dot (Satchel). It never grants or decides anything.
-- The Prize Pumpkin Season (architecture-v2-drop4 Data Flow): row 29 PrizeTended goes to
-- Season.prizeTended, and row 30 SeasonResult becomes a calm notice with Season's words, the medal
-- picture and Season's beat when it shows (the Prize sound, the coins to the purse).
-- Drop 5 (architecture-v2-drop5 Data Flow and Script Modifications; report 231a): row 31 FairPunch
-- goes to FairCard (the punch moment) and FairPlay (the result card's punch line), 32 FairPrize to
-- FairCard (the full card's prize), 33 FairPennant and 34 FairResult to FairPlay (the result
-- card). Rows 35-37 (GuessReveal, DuckFound, DucksHome) go to the modules that register for them
-- with Notify.register (step 3b's GuessStand and Ducklings), each handler in a pcall that is
-- reported once and never stops the others. Numbers only, validated as every row is. Notify.notice
-- queues another module's calm notice as its own are (GuessStand's reveal, A7; review 234b).
-- Drop 5.1 (S4, report 239 section 4.3): row 38 FairCheer is registrable too (Client.Regatta's
-- cheer puff over the cheerer).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local ClientState = require(script.Parent.ClientState)
local ContestCard = require(script.Parent.ContestCard)
local FairCard = require(script.Parent.FairCard)
local FairLife = require(script.Parent.FairLife)
local FairPlay = require(script.Parent.FairPlay)
local Fx = require(script.Parent.Fx)
local GoalPicker = require(script.Parent.GoalPicker)
local Hud = require(script.Parent.Hud)
local PatchView = require(script.Parent.PatchView)
local PlotSigns = require(script.Parent.PlotSigns)
local Podium = require(script.Parent.Podium)
local Satchel = require(script.Parent.Satchel)
local Season = require(script.Parent.Season)
local SeedCart = require(script.Parent.SeedCart)
local Sfx = require(script.Parent.Sfx)
local WeighQueue = require(script.Parent.WeighQueue)

type Message = Content.Message
-- A calm notice; onShow (Drop 4, SeasonResult) runs as the card shows, with its Portrait.
type Notice = { text: string, image: string, onShow: ((GuiObject?) -> ())? }
type Away = { slot: number, lbs: number, at: number }

-- Drop 5: a registered row's handler (Notify.register): the row's a, b, c and d (finite or nil).
export type RowHandler = (a: number?, b: number?, c: number?, d: number?) -> ()

local Messages = Content.Messages
local Section = ClientState.Section

local SHOUT_PREFIX = "Shout"
local EXTRA_SLOT_PASS = "ExtraSlot"
local NOTICE_FROM_Y = -0.2 -- handoff: the notice card drops in from Y -0.2
local NOTICE_POP_FROM = 0.9
-- The harvest facts WeighQueue buffers until Harvest closes the group (rows 18-23, RowComplete and
-- ContestEntry).
local FACTS: { [string]: boolean } = {
	WeighSlot = true,
	RibbonEarned = true,
	PersonalBest = true,
	FairRecord = true,
	IndexNew = true,
	FirstWeighIn = true,
	RowComplete = true,
	ContestEntry = true,
}
-- Drop 5 (step 3b): the rows other modules register for, by Content.Messages id; Notify routes
-- each to every handler registered for it.
local REGISTRABLE: { [string]: boolean } = {
	GuessReveal = true, -- row 35: GuessStand
	DuckFound = true, -- row 36: Ducklings
	DucksHome = true, -- row 37: Ducklings
	FairCheer = true, -- Drop 5.1 (S4) row 38: Regatta
}

local Notify = {}

local _card: GuiObject? = nil
local _cardHome = UDim2.new()
local _waiting: GuiObject? = nil
local _notices: { Notice } = {}
local _showing = false
local _noticeToken = 0
local _noticeClosing = false -- the card is leaving until its hide runs (#77)
local _away: { Away } = {}
local _registered: { [string]: { RowHandler } } = {} -- Drop 5: Notify.register's handlers
local _failed: { [string]: boolean } = {} -- a registered row whose handler failed, reported once

-- Notices ---------------------------------------------------------------------------------------

local showNext: () -> ()

-- One close at a time (#77): while the card leaves (Motion.LeaveSeconds) a second CloseButton
-- press changes nothing.
local function closeNotice()
	local card = _card
	if card == nil or not _showing or _noticeClosing then
		return
	end
	_noticeClosing = true
	_noticeToken += 1
	local token = _noticeToken
	Sfx.play("UiClose")
	Fx.tween(card, "leave", { Position = UDim2.new(_cardHome.X, UDim.new(NOTICE_FROM_Y, 0)) })
	task.delay(Balance.Motion.LeaveSeconds, function()
		if _noticeToken == token then
			_noticeClosing = false
			card.Visible = false
			_showing = false
			showNext()
		end
	end)
end

-- One calm card at a time, never during a moment (the moment lock) or over a weigh-off result card.
function showNext()
	local card = _card
	if card == nil or _showing or #_notices == 0 or ClientState.busy() or ContestCard.showing() then
		return
	end
	local notice = table.remove(_notices, 1) :: Notice
	_showing = true
	_noticeToken += 1
	local token = _noticeToken
	local label = ClientState.find(card, "NoticeLabel", "TextLabel")
	if label then
		label.Text = notice.text
	end
	local portrait = ClientState.find(card, "Portrait", "ImageLabel")
	if portrait then
		portrait.Image = notice.image
	end
	card.Position = UDim2.new(_cardHome.X, UDim.new(NOTICE_FROM_Y, 0))
	card.Visible = true
	Fx.tween(card, "settle", { Position = _cardHome })
	Fx.popIn(ClientState.find(card, "PopScale", "UIScale"), NOTICE_POP_FROM)
	Sfx.play("UiOpen")
	local onShow = notice.onShow
	if onShow then
		onShow(portrait)
	end
	task.delay(Balance.Ui.NoticeSeconds, function()
		if _noticeToken == token then
			closeNotice()
		end
	end)
end

local function notice(text: string, image: string, onShow: ((GuiObject?) -> ())?)
	table.insert(_notices, { text = text, image = image, onShow = onShow })
	showNext()
end

-- Drop 5 (review 234b; A7): another module's calm notice, queued as Notify's own are (one card at a
-- time, never during a moment or over a weigh-off result card): GuessStand's reveal, for its
-- player alone; onShow runs as the card shows. Words and a picture only; it grants nothing.
function Notify.notice(text: string, image: string, onShow: ((GuiObject?) -> ())?)
	notice(text, image, onShow)
end

-- The waiting card shows while the server holds the player without a patch (PatchIndex exactly 0,
-- v1's rule) until a patch frees up; it is not a choice, so it has no close button.
local function renderWaiting(forceShow: boolean)
	local card = _waiting
	if card == nil then
		return
	end
	local index = Players.LocalPlayer:GetAttribute(Content.Attributes.PatchIndex)
	local waiting = (forceShow or index == 0) and ClientState.patchIndex() == 0
	if waiting and not card.Visible then
		card.Visible = true
		Sfx.play("UiOpen")
	elseif not waiting and card.Visible then
		card.Visible = false
	end
end

-- Welcome back ----------------------------------------------------------------------------------

-- "+N lbs while you were away" floats in slot order, the host at the gate, then the gift pop.
local function playWelcome()
	if #_away == 0 or not PatchView.ready() or ClientState.busy() then
		return
	end
	local now = os.clock()
	local due: { Away } = {}
	for _, entry in _away do
		if now - entry.at <= Balance.WelcomeBack.BufferSeconds then
			table.insert(due, entry)
		end
	end
	table.clear(_away)
	if #due == 0 then
		return
	end
	table.sort(due, function(a: Away, b: Away): boolean
		return a.slot < b.slot
	end)
	local gap = Balance.WelcomeBack.FloatGapSeconds
	for order, entry in due do
		task.delay((order - 1) * gap, PatchView.floatAway, entry.slot, entry.lbs)
	end
	Sfx.play("GoalDone")
	FairLife.greetAt(ClientState.patch().hostMark, "HostWelcomeBack")
	Satchel.afterWelcomeBack(now + (#due - 1) * gap)
end

-- Routing ---------------------------------------------------------------------------------------

-- Drop 5: a registered row to its handlers, each in a pcall (one failure reported per row).
local function dispatch(id: string, a: number?, b: number?, c: number?, d: number?)
	for _, handler in _registered[id] or {} do
		local ok, problem = pcall(handler, a, b, c, d)
		if not ok and not _failed[id] then
			_failed[id] = true
			warn("Notify: a " .. id .. " handler failed: " .. tostring(problem))
		end
	end
end

local function finiteOrNil(value: unknown): boolean
	return value == nil or ClientState.finite(value) ~= nil
end

-- Content.Messages text with its placeholders filled ({crop} = Crops[a], {mutation} =
-- Mutations[d], {product} = a Passes or DevProducts row by a, {name} = the shout's DisplayName,
-- {a} {b} {c} = whole numbers); nil when one cannot be filled, and the message is dropped.
local function fillMessage(
	message: Message,
	a: number?,
	b: number?,
	c: number?,
	d: number?,
	name: string?
): string?
	local values: ClientState.Values = {}
	local crop = ClientState.rowAt(Content.Crops, a)
	local mutation = ClientState.rowAt(Content.Mutations, d)
	local products = if message.id == "PassActive" then Products.Passes else Products.DevProducts
	local product = ClientState.rowAt(products :: { any }, a)
	values.crop = if crop then crop.displayName else nil
	values.mutation = if mutation then mutation.displayName else nil
	values.product = if product then product.displayName else nil
	values.name = name
	values.a, values.b, values.c = a, b, c
	return ClientState.fill(message.text, values)
end

local function route(message: Message, text: string, a: number?, b: number?, c: number?, d: number?)
	local id = message.id
	if FACTS[id] then
		WeighQueue.fact(id, a, b, c, d)
		if id == "RowComplete" then
			GoalPicker.noteRowComplete(a or 0, b or 0)
		elseif id == "IndexNew" then
			local crop = ClientState.rowAt(Content.Crops, a)
			Satchel.noteIndexNew(if crop then crop.id else "")
		end
	elseif id == "Harvest" then
		WeighQueue.harvest(a, b, c, d)
	elseif id == "ContestCeremony" then
		Podium.ceremony(a or 0, b or 0)
		ContestCard.noteCeremony(a or 0)
		Hud.weighOffPulse()
	elseif id == "ContestFirstEntry" then
		ContestCard.firstEntry()
	elseif id == "ContestResult" then
		ContestCard.result(a or 0, b or 0, c or 0, d or 0)
		if (a or 0) >= 1 then
			Satchel.noteRosette() -- a place: the Ribbons tab's dot
		end
	elseif id == "Restock" then
		SeedCart.onRestock()
	elseif id == "RareRestock" or string.sub(id, 1, #SHOUT_PREFIX) == SHOUT_PREFIX then
		FairLife.hostText(id, text)
	elseif id == "FreeSeed" then
		Hud.bagPop()
	elseif id == "GiftClaimed" then
		Satchel.onGiftClaimed(a or 0)
	elseif id == "SlotUnlocked" then
		PlotSigns.slotUnlocked(a or 0)
	elseif id == "WelcomeBack" then
		table.insert(_away, { slot = a or 0, lbs = b or 0, at = os.clock() })
		playWelcome()
	elseif id == "PatchWaiting" then
		renderWaiting(true)
	elseif id == "NotSaved" then
		notice(text, ClientState.itemImage("SeedBag"))
	elseif id == "PurchaseThanks" then
		local product = ClientState.rowAt(Products.DevProducts, a)
		notice(text, if product then ClientState.itemImage("Product_" .. product.key) else "")
		if product and product.coins then
			Hud.revealPurse()
		elseif product then
			Hud.bagPop()
		end
	elseif id == "PassActive" then
		local pass = ClientState.rowAt(Products.Passes, a)
		notice(text, if pass then ClientState.itemImage("Pass_" .. pass.key) else "")
		if pass and pass.key == EXTRA_SLOT_PASS then
			PlotSigns.slotUnlocked(Balance.Slots.PassSlot)
		end
	elseif id == "PrizeTended" then
		Season.prizeTended(a or 0, b or 0, c or 0, d or 0)
	elseif id == "SeasonResult" then
		local words, image, onShow = Season.result(a or 0, b or 0, c or 0)
		notice(words, image, onShow)
	elseif id == "FairPunch" then -- Drop 5: the punch moment and the result card's punch line
		FairCard.notePunch(a or 0, b or 0, c or 0, d or 0)
		FairPlay.notePunch(a or 0, b or 0, c or 0, d or 0)
	elseif id == "FairPrize" then
		FairCard.notePrize(a or 0, b or 0, c or 0, d or 0)
	elseif id == "FairPennant" then
		FairPlay.notePennant(a or 0, b or 0, c or 0)
	elseif id == "FairResult" then
		FairPlay.noteResult(a or 0, b or 0, c or 0, d or 0)
	elseif REGISTRABLE[id] then
		dispatch(id, a, b, c, d)
	end
end

-- (messageIndex, a?, b?, c?, d?, displayName?): numbers only, plus a DisplayName on Shout* rows.
local function onNotify(
	rawIndex: unknown,
	rawA: unknown,
	rawB: unknown,
	rawC: unknown,
	rawD: unknown,
	rawName: unknown
)
	local index = ClientState.whole(rawIndex, 1, #Messages)
	if index == nil then
		return
	end
	if
		not (finiteOrNil(rawA) and finiteOrNil(rawB) and finiteOrNil(rawC) and finiteOrNil(rawD))
	then
		return
	end
	local message = Messages[index]
	local name: string? = nil
	if string.sub(message.id, 1, #SHOUT_PREFIX) == SHOUT_PREFIX then
		if typeof(rawName) ~= "string" then
			return
		end
		name = rawName
	end
	local a, b = ClientState.finite(rawA), ClientState.finite(rawB)
	local c, d = ClientState.finite(rawC), ClientState.finite(rawD)
	local text = fillMessage(message, a, b, c, d, name)
	if text == nil then
		return
	end
	route(message, text, a, b, c, d)
end

-- Drop 5 (step 3b): a module asks for one of the rows 35-37 by its Content.Messages id (GuessReveal,
-- DuckFound, DucksHome; Drop 5.1: and row 38, FairCheer), from its own init; handler gets the row's
-- a, b, c and d. Any other id is a mistake and stops the caller's init with its name.
function Notify.register(messageId: string, handler: RowHandler)
	assert(REGISTRABLE[messageId] == true, "Notify: row " .. messageId .. " is not registrable")
	assert(Content.MessageIndex[messageId] ~= nil, "Notify: no Content.Messages row " .. messageId)
	local list = _registered[messageId] or {}
	_registered[messageId] = list
	table.insert(list, handler)
end

-- Once per server second: a buffered welcome back, a notice that waited for the moment lock.
function Notify.onSecond()
	playWelcome()
	showNext()
end

function Notify.init(gui: ScreenGui)
	local card = ClientState.find(gui, "NoticeCard", "GuiObject")
	_card = card
	if card then
		_cardHome = card.Position
		card.Visible = false
		local close = ClientState.find(card, "CloseButton", "GuiButton")
		if close then
			close.Activated:Connect(closeNotice)
		end
	end
	local waiting = ClientState.find(gui, "WaitingCard", "GuiObject")
	_waiting = waiting
	if waiting then
		waiting.Visible = false
		local label = ClientState.find(waiting, "WaitingLabel", "TextLabel")
		local row = Messages[Content.MessageIndex.PatchWaiting]
		if label and row then
			label.Text = row.text
		end
	end
	ClientState.on(Section.Patch, function()
		renderWaiting(false)
	end)
	ClientState.on(Section.Moment, showNext)
	ClientState.Remotes.Ui_Notify.OnClientEvent:Connect(onNotify)
end

return Notify
