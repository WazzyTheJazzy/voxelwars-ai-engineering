--!strict
-- Stall: the seed stall board (architecture-v2 A1, B9, C1 board A2). One card per Content.Crops
-- row: portrait, rarity band and pill, name, moon badge, the stock as seed packets plus "{n} left"
-- (the real stock left to this player; architecture-v2-drop2 #19), the price on the buy button
-- (dimmed when unaffordable) or Sold out; the cart road toward the next cart (progress, no numbers);
-- the restock refresh (Restocking for Stall.RefreshDelaySeconds, so nothing swaps under a finger);
-- and the counter crates' pictures (Stock_* rarest first, at most 4). It fires only
-- Remotes.Shop_BuySeed(stockIndex) after the server's own rule; Seeds_<id> confirms a buy.
-- Drop 4 (architecture-v2-drop4 Clarity fix 2, D15; handoff 6): a card shows only while its crop is
-- on sale on the season clock (a fall variety in its sale windows; an unreleased crop never), and a
-- fall variety on sale sorts first with "New this week" in its first sale (not in the encore, Game
-- Master decision 16 Q3) and "Until {date}", the sale's end in local time, on the name's second
-- line (the name then sits at the top, and the moon hint skips that card).
-- Drop 5.1 (buglist #60, report 117 #1; report 239 4.9): a sale's end that does not fit on its
-- UntilLabel (TextFits false as drawn, while the stall shows; in some time zones and locales the
-- line wraps and drops AM/PM) shows the day alone, "Until Sat", until that line or the label's
-- width changes.

local Players = game:GetService("Players")
local ProximityPromptService = game:GetService("ProximityPromptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Sfx = require(script.Parent.Sfx)

type Crop = Content.Crop
type Card = {
	crop: Crop,
	index: number,
	frame: Frame,
	buy: GuiButton,
	face: GuiObject?,
	price: TextLabel?,
	coin: ImageLabel?,
	portrait: ImageLabel,
	soldOut: GuiObject,
	name: TextLabel?,
	dots: { GuiObject },
	bands: { [number]: GuiObject }, -- each packet's red band, by its index in dots
	stockLeft: TextLabel?,
	popScale: UIScale?,
	newBadge: GuiObject?, -- Drop 4: "New this week" over the rarity pill
	untilLabel: TextLabel?, -- Drop 4: "Until {date}", the sale's end
	nameAlign: Enum.TextYAlignment, -- the NameLabel's shipped alignment
	-- Drop 5.1 (#60): the full line last written, the label's width then, and whether it did not
	-- fit
	untilFull: string,
	untilWidth: number,
	untilShort: boolean,
}

local Remotes = ClientState.Remotes
local Attr = Content.Attributes
local Section = ClientState.Section

local PANEL = "Stall"
-- The stock packets (Drop 2 handoff 5): a packet left is tan with its red band, one gone is faded ink.
local DOT_FILLED, DOT_EMPTY = Color3.fromHex("#d9b878"), Color3.fromHex("#4a2e1a")
local DOT_EMPTY_TRANSPARENCY = 0.84
local DIM_FACE, DIM_PRICE, DIM_COIN = 0.45, 0.3, 0.4 -- handoff: an unaffordable buy button
local SOLD_OUT_PORTRAIT = 0.35
local MAX_DOTS = 6
local CARD_HOP_FROM, CARD_HOP_GAP = 0.9, 0.04 -- handoff: cards hop 0.9 to 1, 0.04 s apart
local ROAD_FROM, ROAD_SPAN, ROAD_Y = 0.52, 0.35, 0.62 -- CartIcon centre: Road start + half an icon
local BUY_CONFIRM_SECONDS = 2 -- A1: a buy shows when Seeds_<id> rises within 2 s of the tap
local PACKET_HOP_SECONDS = 0.4 -- A1: the packet hops to the bag
local WIGGLE_DEGREES = 6 -- a refused tap wiggles the button
local MAX_CRATES = 4
local CRATE_HOP_RISE = 0.06 -- handoff 11.2: a crate picture hops Position Y 0.5 to 0.44 and back
local OPEN_FROM_SCALE, OPEN_DROP = 0.94, 0.04 -- handoff: the stall settles in
local CANVAS_PAD = 8 -- handoff: the sideways card list's canvas = its content + 8 px
-- Drop 4 handoff 6: "Until Fri 4 PM", with the minutes only when they are not zero ("Fri 9:30 PM")
local UNTIL_HOUR_FORMAT, UNTIL_MINUTE_FORMAT = "ddd h A", "ddd h:mm A"
local UNTIL_DAY_FORMAT = "ddd" -- Drop 5.1 (#60): "Until Sat", when the full line does not fit

local localPlayer = Players.LocalPlayer

local Stall = {}

local _stall: Frame = nil :: any
local _popScale: UIScale? = nil
local _home = UDim2.new()
local _dim: GuiObject? = nil
local _cartIcon: GuiObject? = nil
local _shopPrompt: ProximityPrompt? = nil
local _cards: { Card } = {}
local _held: { [string]: number } = {}
local _pending: { [string]: number } = {}
local _window: number? = nil
local _restocking = false
local _autoOpened = false
local _moonCard: Card? = nil
local _moonHinted = false
local _closing = 0
local _closePending = false -- a close is under way until its hide runs (#77)

-- The server's shop rule, mirrored ---------------------------------------------------------------

local function listed(crop: Crop): number
	return ClientState.num(ReplicatedStorage, Attr.StockPrefix .. crop.id)
end
-- This window's stock less what this player bought in it (counted only in the same window).
local function left(crop: Crop): number
	local sameWindow = ClientState.pnum(Attr.ShopWindowSeen)
		== ClientState.num(ReplicatedStorage, Attr.ShopWindow)
	local bought = if sameWindow then ClientState.pnum(Attr.ShopBoughtPrefix .. crop.id) else 0
	return math.max(listed(crop) - bought, 0)
end
-- Shop_BuySeed's rule: a patch, a writable profile, stock left and the coins.
local function canBuy(crop: Crop): boolean
	return ClientState.isReady()
		and ClientState.patchIndex() > 0
		and left(crop) > 0
		and ClientState.coins() >= crop.seedPrice
end

-- Cards -----------------------------------------------------------------------------------------

-- A sale's end in the player's local time, the minutes only when they are not zero (handoff 6).
local function untilDate(t: number): string
	local ok, minute = pcall(function(): number
		return DateTime.fromUnixTimestamp(t):ToLocalTime().Minute
	end)
	return ClientState.localTime(
		t,
		if ok and minute == 0 then UNTIL_HOUR_FORMAT else UNTIL_MINUTE_FORMAT
	)
end

-- Drop 4: the card shows while its crop is on sale; a fall variety on sale sorts first, with its
-- badge in its first sale and its sale's end. Written on change only.
local function renderSale(card: Card)
	local crop = card.crop
	local onSale = ClientState.isCropOnSale(crop)
	local seasonal = crop.season ~= nil
	local order = if seasonal and onSale then card.index - #Content.Crops else card.index
	if card.frame.Visible ~= onSale then
		card.frame.Visible = onSale
	end
	if card.frame.LayoutOrder ~= order then
		card.frame.LayoutOrder = order
	end
	local badge = card.newBadge
	local fresh = onSale and ClientState.isCropNew(crop)
	if badge and badge.Visible ~= fresh then
		badge.Visible = fresh
	end
	local endsAt = if onSale then ClientState.saleEndsAt(crop) else 0
	local untilLabel = card.untilLabel
	local shows = untilLabel ~= nil and endsAt > 0
	if untilLabel then
		local full = if shows
			then ClientState.copy("StallUntil", { date = untilDate(endsAt) })
			else ""
		-- Drop 5.1 (#60): the full line is judged as drawn (the stall and the card showing)
		local width = untilLabel.AbsoluteSize.X
		if full ~= card.untilFull or width ~= card.untilWidth then
			card.untilFull, card.untilWidth, card.untilShort = full, width, false
		elseif
			full ~= ""
			and _stall.Visible
			and card.frame.Visible
			and untilLabel.Text == full
			and not untilLabel.TextFits
		then
			card.untilShort = true
		end
		local text = if card.untilShort
			then ClientState.copy(
				"StallUntil",
				{ date = ClientState.localTime(endsAt, UNTIL_DAY_FORMAT) }
			)
			else full
		if untilLabel.Text ~= text then
			untilLabel.Text = text
		end
		untilLabel.Visible = shows
	end
	local name = card.name
	if name then
		-- The name's first line ends above UntilLabel (handoff 6); the shipped alignment otherwise.
		name.TextYAlignment = if shows then Enum.TextYAlignment.Top else card.nameAlign
	end
end

local function renderCard(card: Card)
	renderSale(card)
	local crop = card.crop
	local stocked = math.min(listed(crop), MAX_DOTS)
	local remaining = left(crop)
	for number, dot in card.dots do
		local filled = number <= remaining
		dot.Visible = number <= stocked
		dot.BackgroundColor3 = if filled then DOT_FILLED else DOT_EMPTY
		dot.BackgroundTransparency = if filled then 0 else DOT_EMPTY_TRANSPARENCY
		local band = card.bands[number]
		if band then
			band.Visible = filled
		end
	end
	local stockLeft = card.stockLeft
	if stockLeft then
		stockLeft.Visible = remaining > 0 -- Sold out replaces the buy button instead
		stockLeft.Text = ClientState.copy("StallLeft", { n = remaining })
	end
	local soldOut = remaining <= 0
	card.buy.Visible = not soldOut
	card.soldOut.Visible = soldOut
	card.portrait.ImageTransparency = if soldOut then SOLD_OUT_PORTRAIT else 0
	local dim = ClientState.coins() < crop.seedPrice
	if card.face then
		card.face.BackgroundTransparency = if dim then DIM_FACE else 0
	end
	if card.price then
		card.price.TextTransparency = if dim then DIM_PRICE else 0
	end
	if card.coin then
		card.coin.ImageTransparency = if dim then DIM_COIN else 0
	end
end

local function renderCards()
	if _restocking then
		return -- the refresh after the dim draws them (no swap under a finger)
	end
	for _, card in _cards do
		renderCard(card)
	end
end

-- This window's stocked crops, rarest first (then Crops order): the crates' pictures.
function Stall.stockedCrops(): { Crop }
	local stocked: { Crop } = {}
	for _, crop in Content.Crops do
		if listed(crop) > 0 then
			table.insert(stocked, crop)
		end
	end
	table.sort(stocked, function(a: Crop, b: Crop): boolean
		if a.rarity ~= b.rarity then
			return a.rarity > b.rarity
		end
		return Content.CropIndex[a.id] < Content.CropIndex[b.id]
	end)
	return stocked
end

-- The counter crates show this window's stock, rarest first; hop hops their pictures.
local function renderCrates(hop: boolean)
	local stocked = Stall.stockedCrops()
	local crates = ClientState.mapChild({ "Hub", "SeedStall", "Crates" })
	for number = 1, MAX_CRATES do
		local crate = if crates then crates:FindFirstChild("Crate" .. number) else nil
		local gui = ClientState.find(crate, "CrateGui", "SurfaceGui")
		local picture = ClientState.find(gui, "Picture", "ImageLabel")
		local crop = stocked[number]
		if gui then
			gui.Enabled = crop ~= nil
		end
		if picture and crop then
			picture.Image = ClientState.cropImage(crop.id)
			if hop then
				Fx.hop(picture, CRATE_HOP_RISE)
			end
		end
	end
end

-- A new window while the board is open: dim for Stall.RefreshDelaySeconds, then refresh and hop.
local function refreshAfterRestock()
	if not _stall.Visible then
		renderCards()
		return
	end
	_restocking = true
	ClientState.setHook(_stall, Attr.Restocking, true)
	if _dim then
		_dim.Visible = true
	end
	task.delay(Balance.Stall.RefreshDelaySeconds, function()
		_restocking = false
		ClientState.setHook(_stall, Attr.Restocking, false)
		if _dim then
			_dim.Visible = false
		end
		for order, card in _cards do
			renderCard(card)
			task.delay((order - 1) * CARD_HOP_GAP, Fx.popIn, card.popScale, CARD_HOP_FROM)
		end
	end)
end

local function onShop()
	local window = ClientState.num(ReplicatedStorage, Attr.ShopWindow)
	local changed = _window ~= nil and window ~= _window
	_window = window
	if changed then
		refreshAfterRestock()
	else
		renderCards()
	end
	renderCrates(false)
end

-- A buy shows when Seeds_<id> rises within BUY_CONFIRM_SECONDS of the tap (never assumed).
local function onSeeds()
	local bag = ClientState.find(ClientState.guis().HudGui, "BagButton", "GuiObject")
	for _, card in _cards do
		local crop = card.crop
		local held = ClientState.held(crop)
		local tapped = _pending[crop.id]
		if
			held > (_held[crop.id] or held)
			and tapped
			and os.clock() - tapped <= BUY_CONFIRM_SECONDS
		then
			_pending[crop.id] = nil
			Sfx.play("Buy")
			FairLife.keeperThanks()
			if bag then
				local image = ClientState.cropImage(crop.id)
				Fx.fly(Fx.guiPoint(card.portrait), bag, image, 1, PACKET_HOP_SECONDS)
			end
		end
		_held[crop.id] = held
	end
	renderCards()
end

local function buy(card: Card)
	if not canBuy(card.crop) then
		Fx.wiggle(card.buy, WIGGLE_DEGREES)
		return
	end
	_pending[card.crop.id] = os.clock()
	Remotes.Shop_BuySeed:FireServer(card.index)
end

-- Open and close ---------------------------------------------------------------------------------

-- The first stocked moon crop a player sees shows Copy.StallMoonHint under its name, once a visit;
-- never on a hidden card or one whose UntilLabel holds that line (Drop 4, handoff 6).
local function showMoonHint()
	if _moonHinted then
		return
	end
	for _, card in _cards do
		local untilLabel = card.untilLabel
		local untilShows = untilLabel ~= nil and untilLabel.Visible
		if
			card.crop.moon
			and left(card.crop) > 0
			and card.name
			and card.frame.Visible
			and not untilShows
		then
			_moonHinted = true
			_moonCard = card
			card.name.Text = card.crop.displayName .. "\n" .. ClientState.copy("StallMoonHint")
			return
		end
	end
end

function Stall.isOpen(): boolean
	return _stall.Visible
end

function Stall.open()
	_closing += 1
	_closePending = false
	ClientState.openPanel(PANEL)
	if _stall.Visible then
		if _popScale then
			Fx.tween(_popScale, "settle", { Scale = 1 }) -- reopened while it was closing
		end
		return
	end
	_stall.Visible = true
	Fx.popIn(_popScale, OPEN_FROM_SCALE)
	_stall.Position = _home + UDim2.fromScale(0, OPEN_DROP)
	Fx.tween(_stall, "settle", { Position = _home })
	Sfx.play("UiOpen")
	renderCards()
	showMoonHint()
	Stall.onSecond()
end

-- Once a session, at TutorialStep 3 (Harvested), on reaching the CustomerMark (A4).
function Stall.openOnce()
	if not _autoOpened and ClientState.step() == Content.TutorialSteps.Harvested then
		_autoOpened = true
		Stall.open()
	end
end

-- One close at a time (#77): while its hide is pending (Motion.LeaveSeconds) a repeat (a second
-- CloseButton press, another panel opening, a weigh-in starting) changes nothing; Stall.open
-- cancels a pending close.
function Stall.close()
	if not _stall.Visible or _closePending then
		return
	end
	_closePending = true
	_closing += 1
	local token = _closing
	ClientState.closePanel(PANEL)
	Sfx.play("UiClose")
	local moon = _moonCard
	if moon and moon.name then
		moon.name.Text = moon.crop.displayName
		_moonCard = nil
	end
	local scale = _popScale
	if scale then
		Fx.tween(scale, "leave", { Scale = OPEN_FROM_SCALE })
	end
	-- hidden on a timer, not on the tween's end, so it closes even where tweens stall
	task.delay(Balance.Motion.LeaveSeconds, function()
		if _closing == token then
			_closePending = false
			_stall.Visible = false
			if scale then
				scale.Scale = 1
			end
		end
	end)
end

-- The cart arrived (SeedCart, on the Restock notify): the counter crates hop with their pictures.
function Stall.onRestock()
	renderCrates(true)
end

-- Once per server second while open: the cards' sales (a week turning over under the player's
-- eyes) and the cart icon along the Next cart road.
function Stall.onSecond()
	if _stall.Visible and not _restocking then
		for _, card in _cards do
			renderSale(card)
		end
	end
	local icon = _cartIcon
	if icon == nil or not _stall.Visible then
		return
	end
	local nextAt = ClientState.num(ReplicatedStorage, Attr.NextRestockAt)
	local window = Balance.Shop.WindowSeconds
	local progress = math.clamp(1 - (nextAt - ClientState.serverNow()) / window, 0, 1)
	icon.Position = UDim2.fromScale(ROAD_FROM + ROAD_SPAN * progress, ROAD_Y)
end

-- Build -----------------------------------------------------------------------------------------

local function buildCard(template: Frame, list: Instance, crop: Crop, index: number): Card
	local frame = template:Clone()
	frame.Name = "Card_" .. crop.id
	frame.LayoutOrder = index
	frame.Visible = true
	local color = Color3.fromHex(Content.RarityColors[crop.rarity] or Content.RarityColors[1])
	local band = ClientState.find(frame, "RarityBand", "GuiObject")
	local pill = ClientState.find(frame, "RarityPill", "GuiObject")
	for _, piece in { band, ClientState.find(band, "BandBottom", "GuiObject"), pill } do
		piece.BackgroundColor3 = color
	end
	local rarity = ClientState.find(pill, "RarityLabel", "TextLabel")
	if rarity then
		rarity.Text = Content.Rarities[crop.rarity] or ""
	end
	local portrait = ClientState.need(frame, "Portrait", "ImageLabel")
	portrait.Image = ClientState.cropImage(crop.id)
	local name = ClientState.find(frame, "NameLabel", "TextLabel")
	if name then
		name.Text = crop.displayName
	end
	ClientState.need(frame, "MoonBadge", "GuiObject").Visible = crop.moon
	local buyButton = ClientState.need(frame, "BuyButton", "GuiButton")
	local price = ClientState.find(buyButton, "PriceLabel", "TextLabel")
	if price then
		price.Text = ClientState.copy("PriceCoins", { coins = crop.seedPrice })
	end
	local coin = ClientState.find(buyButton, "CoinIcon", "ImageLabel")
	if coin then
		coin.Image = ClientState.itemImage("Coin")
	end
	local soldOut = ClientState.need(frame, "SoldOut", "GuiObject")
	if soldOut:IsA("TextLabel") then
		soldOut.Text = ClientState.copy("StallSoldOut")
	end
	local dots: { GuiObject } = {}
	local bands: { [number]: GuiObject } = {}
	local dotFrame = ClientState.find(frame, "StockDots", "GuiObject")
	for number = 1, MAX_DOTS do
		local dot = ClientState.find(dotFrame, "Dot" .. number, "GuiObject")
		if dot then
			table.insert(dots, dot)
			local packetBand = ClientState.find(dot, "Band", "GuiObject")
			if packetBand then
				bands[#dots] = packetBand
			end
		end
	end
	local stockLeft = ClientState.find(frame, "StockLeft", "TextLabel")
	if stockLeft then
		stockLeft.Text = "" -- written with the real stock on the first render
	end
	local newBadge = ClientState.find(frame, "NewBadge", "GuiObject")
	local newLabel = ClientState.find(newBadge, "Label", "TextLabel")
	if newLabel then
		newLabel.Text = ClientState.copy("StallNew")
	end
	local untilLabel = ClientState.find(frame, "UntilLabel", "TextLabel")
	local card: Card = {
		crop = crop,
		index = index,
		frame = frame,
		buy = buyButton,
		face = ClientState.find(buyButton, "Face", "GuiObject"),
		price = price,
		coin = coin,
		portrait = portrait,
		soldOut = soldOut,
		name = name,
		dots = dots,
		bands = bands,
		stockLeft = stockLeft,
		popScale = ClientState.find(frame, "PopScale", "UIScale"),
		newBadge = newBadge,
		untilLabel = untilLabel,
		nameAlign = if name then name.TextYAlignment else Enum.TextYAlignment.Center,
		untilFull = "",
		untilWidth = -1,
		untilShort = false,
	}
	buyButton.Activated:Connect(function()
		buy(card)
	end)
	renderSale(card)
	frame.Parent = list
	return card
end

function Stall.init(gui: ScreenGui)
	_stall = ClientState.need(gui, "Stall", "Frame")
	_popScale = ClientState.find(_stall, "PopScale", "UIScale")
	_home = _stall.Position
	_stall.Visible = false
	ClientState.setHook(_stall, Attr.Restocking, false)
	_dim = ClientState.find(_stall, "RestockDim", "GuiObject")
	if _dim then
		_dim.Visible = false
	end
	local title = ClientState.find(_stall, "Title", "GuiObject")
	local titleLabel = ClientState.find(title, "TitleLabel", "TextLabel")
	if titleLabel then
		titleLabel.Text = ClientState.copy("StallTitle")
	end
	local road = ClientState.find(_stall, "CartRoad", "GuiObject")
	_cartIcon = ClientState.find(road, "CartIcon", "GuiObject")
	local nextLabel = ClientState.find(road, "NextLabel", "TextLabel")
	if nextLabel then
		nextLabel.Text = ClientState.copy("StallNextCart")
	end
	local list = ClientState.need(_stall, "Cards", "ScrollingFrame")
	local template = ClientState.need(list, "RowTemplate", "Frame")
	for index, crop in Content.Crops do
		table.insert(_cards, buildCard(template, list, crop, index))
	end
	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout then
		local function fit()
			list.CanvasSize = UDim2.fromOffset(layout.AbsoluteContentSize.X + CANVAS_PAD, 0)
		end
		layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
		fit()
	end
	ClientState.need(_stall, "CloseButton", "GuiButton").Activated:Connect(Stall.close)
	local counter = ClientState.mapChild({ "Hub", "SeedStall", "Counter" })
	_shopPrompt = ClientState.find(counter, "ShopPrompt", "ProximityPrompt")
	ProximityPromptService.PromptTriggered:Connect(function(prompt: ProximityPrompt, who: Player)
		if who == localPlayer and prompt == _shopPrompt and not ClientState.busy() then
			Stall.open()
		end
	end)
	for _, crop in Content.Crops do
		_held[crop.id] = ClientState.held(crop)
	end
	ClientState.on(Section.Shop, onShop)
	ClientState.on(Section.Seeds, onSeeds)
	for _, section in { Section.Coins, Section.Data, Section.Patch } do
		ClientState.on(section, renderCards)
	end
	ClientState.on(Section.Panel, function()
		local open = ClientState.openPanelName()
		if open ~= nil and open ~= PANEL then
			Stall.close()
		end
	end)
end

return Stall
