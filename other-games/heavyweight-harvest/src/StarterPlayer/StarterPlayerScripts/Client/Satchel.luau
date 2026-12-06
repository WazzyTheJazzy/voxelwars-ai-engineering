--!strict
-- Satchel: the one satchel (architecture-v2 C1, Aiden's pick 3B) with the tabs Seeds, Index, Treats,
-- Gift and Ribbons (architecture-v2-drop2 A10). Seeds plants (plant mode for a given plot; view mode
-- into the nearest empty own plot in reach, else a trail to one); Index shows the 28 cards and the
-- festival column in real blend art, under the note on looks; Treats only prompts a purchase (v1
-- buyStoreRow: ProcessReceipt and the server's pass signal grant; nothing runs on purchase-finished);
-- Gift collects the day's tile; Ribbons draws through RibbonsPage, and its tab carries a dot from a
-- rosette won this session until the tab is opened. It opens itself on Gift once per session by the
-- gift pop rule (A4); a tab change marks section Panel (Hud hides the round marker on Treats). Test
-- hooks on SatchelGui.Satchel: OpenTab, PlantSlot.
-- Drop 4 (architecture-v2-drop4 Script Modifications, handoff 5): a sixth tab, Season, drawn by
-- SeasonPage (and redrawn once a second while it shows); its tab's dot shows while the Prize can be
-- tended and the tab is not open. Index rows show from their crop's release on, so FoundLabel
-- counts released crops only; plant mode lists released crops (Garden_Plant's rule). A tab change
-- still marks section Panel, which is how the event chip and the marker's caption learn that Treats
-- shows (nothing season-related beside a Robux price, Clarity fix 3).

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local PatchView = require(script.Parent.PatchView)
local RibbonsPage = require(script.Parent.RibbonsPage)
local SeasonPage = require(script.Parent.SeasonPage)
local Sfx = require(script.Parent.Sfx)
local Trail = require(script.Parent.Trail)

type Crop = Content.Crop
type Treat = { key: string, card: Frame, passId: number?, productId: number? }

local Remotes = ClientState.Remotes
local Attr = Content.Attributes
local Section = ClientState.Section
local COLUMNS = Balance.Index.Columns
local FESTIVAL = Balance.Index.FestivalColumn
local ALL_COLUMNS = table.clone(COLUMNS) -- the four Index columns and the festival column
table.insert(ALL_COLUMNS, FESTIVAL)

local PANEL = "Satchel"
local SKIP_HOVER_ATTRIBUTE = "UiSkipHover" -- ButtonFeel: press and UiTap, no hover colour
local TABS = { "Seeds", "Index", "Season", "Treats", "Gift", "Ribbons" } -- LayoutOrder sets the row
local RIBBONS_TAB = "Ribbons"
local SEASON_TAB = "Season"
local FACE_ON, FACE_OFF = Color3.fromHex("#f3e3c3"), Color3.fromHex("#6e4527") -- handoff colours
local TEXT_ON, TEXT_OFF = Color3.fromHex("#4a2e1a"), Color3.fromHex("#fff3dc")
local TILE_TODAY, TILE_OTHER = Color3.fromHex("#fff6d8"), Color3.fromHex("#fbf3df")
local TILE_TODAY_HEIGHT, TILE_HEIGHT = 1, 0.94 -- tile Size Y scale
local STROKE_TODAY, STROKE_OTHER = 0, 0.45
local CLAIMED_PORTRAIT = 0.35 -- a claimed tile's portrait transparency
local MISSING_CARD = 0.62 -- a card not found yet shows its real art faded
local OPEN_FROM_SCALE = 0.94 -- panels open from this PopScale ...
local OPEN_DROP = 0.04 -- ... and this much lower (settle)
local POP_PEAK = 1.12
local HIGHLIGHT_SECONDS = 2
local SMALL_COINS, MEDIUM_COINS = 1000, 5000 -- handoff: coin tiles show the S, M or L bag
local GIFT_COIN_SPRITES = 5
local WIGGLE_DEGREES = 10 -- handoff: a wiggle is Rotation 0, -10, 8, 0
local CANVAS_PAD = 8
local SEED_PREFIX, ROW_PREFIX, TREAT_PREFIX, CARD_PREFIX = "Seed_", "Row_", "Treat_", "Card_"
local OFFER_HOLDERS = { "Bubble", "TagHello", "HelloFloat" } -- Drop 5.1 (#73): ActionGui's offers

local localPlayer = Players.LocalPlayer

local Satchel = {}

local _satchel: Frame = nil :: any
local _pages: Frame = nil :: any
local _tabs: Frame = nil :: any
local _popScale: UIScale? = nil
local _home = UDim2.new()
local _tab = ""
local _plantSlot = 0
local _seedCards: { [string]: Frame } = {}
local _rows: { [string]: Frame } = {}
local _treats: { Treat } = {}
local _held: { [string]: number } = {}
local _popped = false
local _popAfter: number? = nil
local _closing = 0
local _closePending = false -- a close is under way until its hide runs (#77)
local _pendingHighlight: string? = nil
local _rosetteDot = false -- a rosette came this session and the Ribbons tab has not been opened since
local _released = -1 -- how many crops were released at the last check (-1 before the first)

local function need(parent: Instance, name: string, className: string): any
	return ClientState.need(parent, name, className)
end
local function setText(parent: Instance, name: string, text: string)
	local label = ClientState.find(parent, name, "TextLabel")
	if label then
		label.Text = text
	end
end
local function giftText(gift: Content.GiftTile): string
	if gift.coins then
		return ClientState.copy("GiftCoins", { coins = gift.coins })
	end
	local crop = ClientState.cropName(gift.cropId or "")
	if gift.seeds == 1 then
		return ClientState.copy("GiftSeed", { crop = crop })
	end
	return ClientState.copy("GiftSeeds", { n = gift.seeds or 0, crop = crop })
end
-- Lists size their own canvas (AutomaticCanvasSize is None by design, handoff section 0).
local function fitCanvas(list: ScrollingFrame, sideways: boolean)
	local layout = list:FindFirstChildOfClass("UIListLayout")
	if layout == nil then
		return
	end
	local function fit()
		local content = layout.AbsoluteContentSize
		list.CanvasSize = if sideways
			then UDim2.fromOffset(content.X + CANVAS_PAD, 0)
			else UDim2.fromOffset(0, content.Y + CANVAS_PAD)
	end
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(fit)
	fit()
end

-- Seeds -----------------------------------------------------------------------------------------

-- The nearest empty open own plot (within Garden.ReachStuds when inReach), 0 when none.
local function nearestEmpty(inReach: boolean): number
	local best, bestDistance = 0, math.huge
	for slotIndex, ref in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		local anchor = ref.anchor
		if state and state.unlocked and state.crop == "" and anchor then
			local distance = ClientState.flatDistance(anchor.Position)
			local reachable = not inReach or ClientState.withinReach(slotIndex)
			if reachable and distance < bestDistance then
				best, bestDistance = slotIndex, distance
			end
		end
	end
	return best
end

local function plant(cropIndex: number, button: GuiObject)
	local slot = if _plantSlot > 0 then _plantSlot else nearestEmpty(true)
	if slot == 0 or not ClientState.withinReach(slot) then
		local target = ClientState.slotRef(if slot > 0 then slot else nearestEmpty(false))
		if target then
			Trail.show(target.model, "Plant")
		end
		Satchel.close()
		return
	end
	if not ClientState.canPlant(slot, cropIndex) then
		return
	end
	PatchView.notePlantSource(slot, button)
	Remotes.Garden_Plant:FireServer(slot, cropIndex)
	Satchel.close()
end

local function renderSeeds()
	local page = need(_pages, "SeedsPage", "Frame")
	local planting = _plantSlot > 0
	local target = if planting then ClientState.slot(_plantSlot) else nil
	if planting and (target == nil or target.crop ~= "") and _satchel.Visible then
		Satchel.close() -- the plot this plant mode was for is planted now
		return
	end
	local shown = 0
	for _, crop in Content.Crops do
		local card = _seedCards[crop.id]
		local held = ClientState.held(crop)
		local visible = held > 0 and (not planting or ClientState.isCropReleased(crop))
		card.Visible = visible
		if visible then
			shown += 1
			local badge = ClientState.find(card, "CountBadge", "GuiObject")
			setText(badge or card, "CountLabel", ClientState.copy("SeedCount", { n = held }))
			if held > (_held[crop.id] or held) then
				Fx.bump(ClientState.find(card, "PopScale", "UIScale"), POP_PEAK)
			end
		end
		_held[crop.id] = held
	end
	need(page, "EmptyCard", "GuiObject").Visible = shown == 0
end

-- Index -----------------------------------------------------------------------------------------

-- A crop's row shows from its release on (Drop 4, D15), so the found count and its total are the
-- released crops'.
local function renderIndex()
	local page = need(_pages, "IndexPage", "Frame")
	local festivalOver = ClientState.serverNow() >= Balance.Mutation.FestivalEndsAt
	local foundTotal = 0
	local releasedRows = 0
	for _, crop in Content.Crops do
		local row = _rows[crop.id]
		local released = ClientState.isCropReleased(crop)
		row.Visible = released
		if released then
			releasedRows += 1
		end
		local found = 0
		for _, column in ALL_COLUMNS do
			local card = ClientState.find(row, CARD_PREFIX .. column, "GuiObject")
			local lbs = ClientState.idx(crop.id, column)
			if lbs > 0 and column ~= FESTIVAL then
				found += 1
			end
			if card then
				local portrait = ClientState.find(card, "Portrait", "ImageLabel")
				if portrait then
					portrait.ImageTransparency = if lbs > 0 then 0 else MISSING_CARD
				end
				local lbsLabel = ClientState.find(card, "LbsLabel", "TextLabel")
				if lbsLabel then
					lbsLabel.Visible = lbs > 0
					lbsLabel.Text =
						string.format(Content.Text.WeightLbs, ClientState.formatWhole(lbs))
				end
				local notYet = ClientState.find(card, "NotYet", "TextLabel")
				if notYet then
					notYet.Visible = lbs <= 0
					local over = column == FESTIVAL and festivalOver
					notYet.Text =
						ClientState.copy(if over then "IndexFestivalOver" else "IndexNotYet")
				end
			end
		end
		if released then
			foundTotal += found
		end
		local bonus = crop.seedPrice * Balance.Index.RowRewardMultiplier
		setText(
			row,
			"BonusLabel",
			if found >= #COLUMNS
				then ClientState.copy("IndexComplete")
				else ClientState.copy("IndexBonus", { coins = bonus })
		)
	end
	local total = releasedRows * #COLUMNS
	setText(
		page,
		"FoundLabel",
		ClientState.copy("IndexFound", { found = foundTotal, total = total })
	)
end

-- Treats ----------------------------------------------------------------------------------------

local function renderTreats()
	for _, treat in _treats do
		local price =
			ClientState.finite(ReplicatedStorage:GetAttribute(Attr.PricePrefix .. treat.key))
		local owned = treat.passId ~= nil and ClientState.passOwned(treat.key) == true
		local buy = need(treat.card, "BuyButton", "GuiButton")
		buy.Visible = price ~= nil and not owned
		if price then
			setText(buy, "PriceLabel", ClientState.copy("TreatPrice", { robux = price }))
		end
		local badge = ClientState.find(treat.card, "OwnedBadge", "GuiObject")
		if badge then
			badge.Visible = owned
		end
	end
end

-- Only the purchase prompt: the grant is the server's (ProcessReceipt, the pass signal).
local function buy(treat: Treat)
	local passId, productId = treat.passId, treat.productId
	if passId and ClientState.passOwned(treat.key) == false then
		pcall(MarketplaceService.PromptGamePassPurchase, MarketplaceService, localPlayer, passId)
	elseif productId and ClientState.isReady() then
		pcall(MarketplaceService.PromptProductPurchase, MarketplaceService, localPlayer, productId)
	end
end

-- Gift ------------------------------------------------------------------------------------------

local function renderGift()
	local page = need(_pages, "GiftPage", "Frame")
	local tiles = need(page, "Tiles", "Frame")
	local ready = ClientState.giftReady()
	local nextTile = ClientState.giftTile() % #Content.GiftTiles + 1
	for number in Content.GiftTiles do
		local tile = ClientState.find(tiles, "Tile" .. number, "Frame")
		if tile then
			local today = ready and number == nextTile
			need(tile, "Check", "GuiObject").Visible = number < nextTile
			local portrait = need(tile, "Portrait", "ImageLabel")
			portrait.ImageTransparency = if number < nextTile then CLAIMED_PORTRAIT else 0
			need(tile, "TodayGlow", "GuiObject").Visible = today
			tile.BackgroundColor3 = if today then TILE_TODAY else TILE_OTHER
			tile.Size = UDim2.new(
				tile.Size.X,
				UDim.new(if today then TILE_TODAY_HEIGHT else TILE_HEIGHT, 0)
			)
			local stroke = tile:FindFirstChildOfClass("UIStroke")
			if stroke then
				stroke.Transparency = if today then STROKE_TODAY else STROKE_OTHER
			end
		end
	end
	need(page, "ClaimButton", "GuiButton").Visible = ready and ClientState.isReady()
	local todayGift = Content.GiftTiles[nextTile]
	setText(
		page,
		"TodayLabel",
		if ready then giftText(todayGift) else ClientState.copy("GiftTomorrow")
	)
	local dot = ClientState.find(need(_tabs, "GiftTab", "GuiButton"), "Dot", "GuiObject")
	if dot then
		dot.Visible = ready
	end
end

-- Ribbons ---------------------------------------------------------------------------------------

-- The Ribbons tab's dot: on from a rosette won this session until the tab is opened (never saved).
local function renderRosetteDot()
	local dot = ClientState.find(need(_tabs, RIBBONS_TAB .. "Tab", "GuiButton"), "Dot", "GuiObject")
	if dot then
		dot.Visible = _rosetteDot
	end
end

-- Season --------------------------------------------------------------------------------------

-- The Season tab's dot (handoff 5.1): on while the Prize can be planted or tended (PrizeReady) and
-- the Season tab is not the one showing, like the Gift tab's.
local function renderSeasonDot()
	local tab = need(_tabs, SEASON_TAB .. "Tab", "GuiButton")
	local dot = ClientState.find(tab, "Dot", "GuiObject")
	if dot then
		dot.Visible = ClientState.prize().ready and Satchel.currentTab() ~= SEASON_TAB
	end
end

-- Tabs, open and close ---------------------------------------------------------------------------

local function selectTab(tab: string)
	local changed = tab ~= _tab
	_tab = tab
	ClientState.setHook(_satchel, Attr.OpenTab, tab)
	for _, name in TABS do
		local selected = name == tab
		local page = ClientState.find(_pages, name .. "Page", "GuiObject")
		if page then
			page.Visible = selected
		end
		local button = need(_tabs, name .. "Tab", "GuiButton")
		local face = ClientState.find(button, "Face", "GuiObject")
		for _, piece in { face, ClientState.find(face, "BottomCover", "GuiObject") } do
			piece.BackgroundColor3 = if selected then FACE_ON else FACE_OFF
		end
		local label = ClientState.find(button, "Label", "TextLabel")
		if label then
			label.TextColor3 = if selected then TEXT_ON else TEXT_OFF
			local outline = label:FindFirstChildOfClass("UIStroke")
			if outline then
				outline.Enabled = not selected
			end
		end
	end
	local pending = _pendingHighlight
	if tab == "Index" and pending and _satchel.Visible then
		_pendingHighlight = nil
		task.defer(Satchel.highlightRow, pending)
	end
	if tab == RIBBONS_TAB then
		_rosetteDot = false
		renderRosetteDot()
		RibbonsPage.render()
	elseif tab == SEASON_TAB then
		SeasonPage.render()
	end
	renderSeasonDot()
	if changed then
		-- The round marker (Hud) and the event chip (FairEvents) hide while Treats shows.
		ClientState.markDirty(Section.Panel)
	end
end

function Satchel.isOpen(): boolean
	return _satchel.Visible
end

-- The tab the open satchel shows, or "" while it is closed.
function Satchel.currentTab(): string
	return if ClientState.openPanelName() == PANEL then _tab else ""
end

-- Opens on a tab; plantSlot > 0 is plant mode for that plot (the bubble with several seed kinds).
function Satchel.open(tab: string, plantSlot: number?)
	_closing += 1
	_closePending = false
	_plantSlot = plantSlot or 0
	ClientState.setHook(_satchel, Attr.PlantSlot, _plantSlot)
	ClientState.openPanel(PANEL)
	if not _satchel.Visible then
		_satchel.Visible = true
		Fx.popIn(_popScale, OPEN_FROM_SCALE)
		_satchel.Position = _home + UDim2.fromScale(0, OPEN_DROP)
		Fx.tween(_satchel, "settle", { Position = _home })
		Sfx.play("UiOpen")
	elseif _popScale then
		Fx.tween(_popScale, "settle", { Scale = 1 }) -- reopened while it was closing
	end
	selectTab(tab)
	renderSeeds()
	renderIndex()
	renderTreats()
	renderGift()
end

-- One close at a time (#77): while its hide is pending (Motion.LeaveSeconds) a repeat (a second
-- CloseButton press, another panel opening, a weigh-in starting) changes nothing; Satchel.open
-- cancels a pending close.
function Satchel.close()
	if not _satchel.Visible or _closePending then
		return
	end
	_closePending = true
	_closing += 1
	local token = _closing
	ClientState.closePanel(PANEL)
	Sfx.play("UiClose")
	_plantSlot = 0
	ClientState.setHook(_satchel, Attr.PlantSlot, 0)
	ClientState.setHook(_satchel, Attr.OpenTab, "")
	local scale = _popScale
	if scale then
		Fx.tween(scale, "leave", { Scale = OPEN_FROM_SCALE })
	end
	-- hidden on a timer, not on the tween's end, so it closes even where tweens stall
	task.delay(Balance.Motion.LeaveSeconds, function()
		if _closing == token then
			_closePending = false
			_satchel.Visible = false
			if scale then
				scale.Scale = 1
			end
		end
	end)
end

-- The Index row of a crop lights up for HIGHLIGHT_SECONDS and scrolls into view.
function Satchel.highlightRow(cropId: string)
	local row = _rows[cropId]
	local highlight = ClientState.find(row, "Highlight", "GuiObject")
	local list = need(need(_pages, "IndexPage", "Frame"), "Rows", "ScrollingFrame")
	if row == nil or highlight == nil then
		return
	end
	local offset = row.AbsolutePosition.Y - list.AbsolutePosition.Y + list.CanvasPosition.Y
	list.CanvasPosition = Vector2.new(0, math.max(0, offset - CANVAS_PAD))
	highlight.Visible = true
	local pulse =
		Fx.tween(highlight, "float", { BackgroundTransparency = 1 }, HIGHLIGHT_SECONDS / 2)
	task.delay(HIGHLIGHT_SECONDS, function()
		pulse:Cancel()
		highlight.Visible = false
	end)
end

-- The Treats card of a key pops (the bubble's TreatButton opened the tab for it).
function Satchel.popTreat(key: string)
	for _, treat in _treats do
		if treat.key == key then
			Fx.popIn(ClientState.find(treat.card, "PopScale", "UIScale"), 1 / POP_PEAK)
		end
	end
end

-- IndexNew (B3): the new card's row lights up the next time the Index page shows.
function Satchel.noteIndexNew(cropId: string)
	if _rows[cropId] then
		_pendingHighlight = cropId
	end
end

-- ContestResult with a place (Notify): the Ribbons tab's dot, unless that tab is showing already.
function Satchel.noteRosette()
	if Satchel.currentTab() == RIBBONS_TAB then
		RibbonsPage.render()
		return
	end
	_rosetteDot = true
	renderRosetteDot()
end

-- GiftClaimed (a = tile): the portrait wiggles, coins fly to the purse or a packet to the bag.
function Satchel.onGiftClaimed(tileIndex: number)
	local gift = Content.GiftTiles[tileIndex]
	local tile = ClientState.find(
		need(need(_pages, "GiftPage", "Frame"), "Tiles", "Frame"),
		"Tile" .. tileIndex,
		"Frame"
	)
	if gift == nil or tile == nil then
		return
	end
	Sfx.play("Claim")
	local portrait = ClientState.find(tile, "Portrait", "GuiObject")
	local check = ClientState.find(tile, "Check", "GuiObject")
	Fx.popIn(ClientState.find(check, "PopScale", "UIScale"), 0)
	if portrait == nil then
		return
	end
	Fx.wiggle(portrait, WIGGLE_DEGREES)
	local hud = ClientState.guis().HudGui
	local from = Fx.guiPoint(portrait)
	if gift.coins then
		local purse =
			ClientState.find(ClientState.find(hud, "Purse", "Frame"), "CoinIcon", "GuiObject")
		if purse then
			Fx.fly(from, purse, nil, GIFT_COIN_SPRITES, Balance.WeighIn.CoinFlySeconds)
		end
	else
		local bag = ClientState.find(hud, "BagButton", "GuiObject")
		if bag then
			local image = ClientState.cropImage(gift.cropId or "")
			Fx.fly(from, bag, image, 1, Balance.WeighIn.CoinFlySeconds)
		end
	end
end

-- Drop 5.1 (#73): whether ActionGui shows something to do: the action bubble or Say hello.
local function offerUp(): boolean
	local actionGui = ClientState.guis().ActionGui
	for _, name in OFFER_HOLDERS do
		local holder: GuiObject? = ClientState.find(actionGui, name, "GuiObject")
		if holder and holder.Visible then
			return true
		end
	end
	return false
end

-- Drop 5.1 (report 247 #2): whether the character sits (Humanoid.Sit), on a bench's seat or on
-- the trailer ride: PropLife offers nothing meanwhile, so offerUp alone reads the rider as idle.
local function seated(): boolean
	local humanoid = ClientState.humanoid()
	return humanoid ~= nil and humanoid.Sit
end

-- The gift pop may come PopAfterJoinSeconds after the welcome-back floats end (Notify).
function Satchel.afterWelcomeBack(endsAt: number)
	_popAfter = endsAt + Balance.Gift.PopAfterJoinSeconds
end

-- Once per server second: the gift pop rule (A4), once per session. While onboarding runs
-- (TutorialStep below Balance.Tutorial.DoneStep: the plant, weigh, stall buy and replant) the pop
-- waits, so it never competes with the trail to the stall and back; the Gift tab's dot still shows
-- the gift. TutorialStep is saved, so a return visit that has not replanted yet waits the same way;
-- once onboarding is done the A4 rule runs unchanged. It also waits while the weigh-off's result
-- card is on screen (MomentGui.ContestCard by its Visible; Satchel cannot require ContestCard,
-- which requires Hud, which requires Satchel), so this automatic panel never sends that card off
-- early; decision 20 is for a panel the player opens.
-- Drop 4: first, a crop released since the last second (a Friday's variety, on the season clock)
-- shows its Index row and its seeds in plant mode, and the Season page counts down while it shows.
-- Drop 5.1 (buglist #73; reports 130 #4, 171 #7, 218 #6 and 238): the pop also waits while the
-- action bubble or Say hello is on screen (ActionGui's Bubble, TagHello or HelloFloat by their
-- Visible, as the result card is read: ActionBubble requires Satchel), so it never covers the
-- plot just planted and watered, a game's offer or a person being greeted; it comes at the next
-- idle moment with nothing offered. Drop 5.1 (report 247 #2): it also waits while the character
-- sits (seated), so it never opens over the trailer ride or a bench's seat.
function Satchel.onSecond()
	local released = 0
	for _, crop in Content.Crops do
		if ClientState.isCropReleased(crop) then
			released += 1
		end
	end
	if released ~= _released then
		_released = released
		renderIndex()
		renderSeeds()
	end
	if Satchel.currentTab() == SEASON_TAB then
		SeasonPage.render()
	end
	if _popped or not ClientState.giftReady() or not ClientState.canAct() then
		return
	end
	if ClientState.step() < Balance.Tutorial.DoneStep then
		_popAfter = nil -- a welcome back during onboarding does not pop later; the idle rule does
		return
	end
	local card = ClientState.find(ClientState.guis().MomentGui, "ContestCard", "GuiObject")
	local cardUp = card ~= nil and card.Visible
	if
		ClientState.busy()
		or ClientState.openPanelName() ~= nil
		or cardUp
		or offerUp()
		or seated()
	then
		return
	end
	local Gift = Balance.Gift
	local afterWelcome = _popAfter ~= nil and os.clock() >= _popAfter
	local settled = ClientState.sessionSeconds() >= Gift.PopMinSessionSeconds
		and ClientState.sold() >= 1
		and ClientState.idleSeconds() >= Gift.PopIdleSeconds
	if afterWelcome or settled then
		_popped = true
		Satchel.open("Gift", 0)
	end
end

-- Build -----------------------------------------------------------------------------------------

local function clone(template: Frame, name: string, order: number, parent: Instance): Frame
	local card = template:Clone()
	card.Name = name
	card.LayoutOrder = order
	card.Visible = true
	card.Parent = parent
	return card
end

local function buildSeeds()
	local page = need(_pages, "SeedsPage", "Frame")
	local list = need(page, "List", "ScrollingFrame")
	local template = need(list, "RowTemplate", "Frame")
	for cropIndex, crop in Content.Crops do
		local card = clone(template, SEED_PREFIX .. crop.id, cropIndex, list)
		card.Visible = false
		need(card, "Portrait", "ImageLabel").Image = ClientState.cropImage(crop.id)
		setText(card, "NameLabel", crop.displayName)
		need(card, "MoonBadge", "GuiObject").Visible = crop.moon
		local button = need(card, "PlantButton", "GuiButton")
		setText(button, "Label", ClientState.copy("ButtonPlant"))
		button.Activated:Connect(function()
			plant(cropIndex, button)
		end)
		_seedCards[crop.id] = card
	end
	fitCanvas(list, true)
	local empty = need(page, "EmptyCard", "GuiObject")
	setText(empty, "EmptyLabel", ClientState.copy("SeedsEmpty"))
	local picture = ClientState.find(empty, "Picture", "ImageLabel")
	if picture then
		picture.Image = ClientState.itemImage("SeedBag")
	end
	local find = need(empty, "FindSeedsButton", "GuiButton")
	setText(find, "Label", ClientState.copy("ButtonFindSeeds"))
	find.Activated:Connect(function()
		local mark = ClientState.customerMark()
		if mark then
			Trail.show(mark, "FindSeeds")
		end
		Satchel.close()
	end)
end

local function buildIndex()
	local page = need(_pages, "IndexPage", "Frame")
	local header = ClientState.find(page, "Header", "Frame")
	for _, column in COLUMNS do
		setText(header or page, "Col_" .. column, ClientState.lookName(column))
	end
	setText(header or page, "Col_" .. FESTIVAL, ClientState.copy("IndexFestival"))
	setText(page, "LooksNote", ClientState.copy("IndexLooksNote")) -- #19: what the looks are
	local list = need(page, "Rows", "ScrollingFrame")
	local template = need(list, "RowTemplate", "Frame")
	for cropIndex, crop in Content.Crops do
		local row = clone(template, ROW_PREFIX .. crop.id, cropIndex, list)
		setText(row, "NameLabel", crop.displayName)
		local bar = ClientState.find(row, "RarityBar", "GuiObject")
		if bar then
			bar.BackgroundColor3 = Color3.fromHex(Content.RarityColors[crop.rarity] or "#c9a46a")
		end
		for _, column in ALL_COLUMNS do
			local card = ClientState.find(row, CARD_PREFIX .. column, "GuiObject")
			local portrait = ClientState.find(card, "Portrait", "ImageLabel")
			if portrait then
				portrait.Image = ClientState.cropImage(crop.id, column)
			end
		end
		need(row, "Highlight", "GuiObject").Visible = false
		_rows[crop.id] = row
	end
	fitCanvas(list, false)
end

local function buildTreats()
	local list = need(need(_pages, "TreatsPage", "Frame"), "List", "ScrollingFrame")
	local template = need(list, "RowTemplate", "Frame")
	for order, key in Content.TreatsOrder do
		local pass = Products.PassByKey[key]
		local product: Products.DevProduct? = nil
		for _, row in Products.DevProducts do
			if row.key == key and Products.isRealId(row.productId) then
				product = row
			end
		end
		local displayName = if pass
			then pass.displayName
			elseif product then product.displayName
			else nil
		if displayName then
			local card = clone(template, TREAT_PREFIX .. key, order, list)
			local item = if pass then "Pass_" .. key else "Product_" .. key
			need(card, "Portrait", "ImageLabel").Image = ClientState.itemImage(item)
			setText(card, "NameLabel", displayName)
			setText(
				card,
				"BlurbLabel",
				if pass then pass.blurb elseif product then product.blurb else ""
			)
			local badge = ClientState.find(card, "OwnedBadge", "GuiObject")
			setText(badge or card, "OwnedLabel", ClientState.copy("TreatOwned"))
			local treat: Treat = {
				key = key,
				card = card,
				passId = if pass then pass.gamePassId else nil,
				productId = if product then product.productId else nil,
			}
			need(card, "BuyButton", "GuiButton").Activated:Connect(function()
				buy(treat)
			end)
			table.insert(_treats, treat)
		end
	end
	fitCanvas(list, true)
end

local function buildGift()
	local page = need(_pages, "GiftPage", "Frame")
	local tiles = need(page, "Tiles", "Frame")
	for number, gift in Content.GiftTiles do
		local tile = ClientState.find(tiles, "Tile" .. number, "Frame")
		if tile then
			setText(tile, "DayLabel", ClientState.copy("GiftDay", { n = number }))
			local coins = gift.coins
			local amount = if coins
				then ClientState.formatWhole(coins)
				else ClientState.copy("SeedCount", { n = gift.seeds or 0 })
			setText(tile, "AmountLabel", amount)
			local item = if coins == nil
				then nil
				elseif coins < SMALL_COINS then "Product_CoinsS"
				elseif coins < MEDIUM_COINS then "Product_CoinsM"
				else "Product_CoinsL"
			local portrait = need(tile, "Portrait", "ImageLabel")
			portrait.Image = if item
				then ClientState.itemImage(item)
				else ClientState.cropImage(gift.cropId or "")
		end
	end
	local claim = need(page, "ClaimButton", "GuiButton")
	setText(claim, "Label", ClientState.copy("GiftCollect"))
	local icon = ClientState.find(claim, "Icon", "ImageLabel")
	if icon then
		icon.Image = ClientState.itemImage("GiftBox")
	end
	claim.Activated:Connect(function()
		if ClientState.isReady() and ClientState.giftReady() then
			Remotes.Gift_Claim:FireServer()
		end
	end)
	setText(page, "WaitsLabel", ClientState.copy("GiftWaits"))
end

function Satchel.init(gui: ScreenGui)
	_satchel = need(gui, "Satchel", "Frame")
	_pages = need(_satchel, "Pages", "Frame")
	_tabs = need(_satchel, "Tabs", "Frame")
	_popScale = ClientState.find(_satchel, "PopScale", "UIScale")
	_home = _satchel.Position
	_satchel.Visible = false
	ClientState.setHook(_satchel, Attr.OpenTab, "")
	ClientState.setHook(_satchel, Attr.PlantSlot, 0)
	for _, name in TABS do
		local button = need(_tabs, name .. "Tab", "GuiButton")
		-- Satchel owns the tab faces' colours (selected / unselected); ButtonFeel's hover would put a
		-- stale colour back on MouseLeave, so it skips the hover here; press and UiTap stay.
		button:SetAttribute(SKIP_HOVER_ATTRIBUTE, true)
		setText(button, "Label", ClientState.copy("Tab" .. name))
		button.Activated:Connect(function()
			selectTab(name)
		end)
	end
	need(_satchel, "CloseButton", "GuiButton").Activated:Connect(Satchel.close)
	local seasonTab = need(_tabs, SEASON_TAB .. "Tab", "GuiButton")
	ClientState.setPicture(
		ClientState.find(seasonTab, "Icon", "ImageLabel"),
		ClientState.itemKey("Prize")
	)
	buildSeeds()
	buildIndex()
	buildTreats()
	buildGift()
	renderRosetteDot()
	renderSeasonDot()
	ClientState.on(Section.Seeds, renderSeeds)
	ClientState.on(Section.Index, renderIndex)
	ClientState.on(Section.Prize, renderSeasonDot)
	for _, section in { Section.Pass, Section.Price, Section.Data } do
		ClientState.on(section, renderTreats)
	end
	for _, section in { Section.Gift, Section.Data } do
		ClientState.on(section, renderGift)
	end
	ClientState.on(Section.Panel, function()
		local open = ClientState.openPanelName()
		if open ~= nil and open ~= PANEL then
			Satchel.close()
		end
	end)
end

return Satchel
