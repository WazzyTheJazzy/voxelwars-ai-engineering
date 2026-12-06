--!strict
-- FairCard: the Fair Card on the client (architecture-v2-drop5 A1, A12, Scripts Detail
-- "Client.FairCard"; rebase 185 A1, A12 and Script Modifications; experience handoff 228b sections
-- 3, 4 and 8; report 231a). It draws what FairCardService published (the Card*, Pennant_* and
-- Best_* attributes, FairDay, FairFeatured, FairPrize and FairPaused) and decides nothing.
-- - The card panel (CardGui.Panel, ClientState panel "Card", hook CardOpen): the chip's FairCard
--   goal (GoalPicker) and RibbonsPage's Open card open it; UiOpen and a settle in, CloseButton's
--   UiClose and a leave out; another panel opening closes it. It shows today's holes in punch order
--   (CardPunched has no order: at a join or a new day the punched games in Content order, the
--   featured game's second hole beside its first, then each punch appended as row 31 brings it),
--   the day's prize with its picture and tomorrow's (FairRules.prizeFor), "New card in 9 h" (hours,
--   then minutes under an hour), and a tile per enabled game: its tick, the "×2" badge on the
--   featured game, one status line (today's punch, punched with the kept best, a guess waiting for
--   the weigh-off, the ducklings found today, or the finale's pause), its three pennants lit by
--   Pennant_<id>, the duck tile's areas lit while a duckling not yet found today hides there, and
--   Show me, which closes the panel and draws the Trail to the game's GameSign (the ducks' is the
--   nest box: never a trail to a duckling).
-- - The punch (row 31 FairPunch, row 32 FairPrize on a full card): the moment "Punch" (rebase 185
--   A1), waiting like every beat for ClientState.busy() (a punch during a round plays after Done).
--   The card slides in from CardGui.Punch's FromPosition to its HomePosition (settle); at
--   Motion.SettleSeconds the new hole pops (PunchClack, the crumbs), the title says "Punch! 2 of 3"
--   (the first ever "Your Fair Card! 1 of 3") and the chip counts up (GoalPicker's "punch" beat);
--   a featured punch's second hole pops FairCard.SecondHoleSeconds later; it holds
--   FairCard.PunchHoldSeconds from the first pop and leaves. A full card then glows (Sparkle),
--   says "Full card!" and the prize, flies it into the bag (seeds) or the purse (coins; GoalDone,
--   then Claim), holds FairCard.FullHoldSeconds and leaves; then GoalPicker.noteFairCardFull. Hook:
--   PunchKind ("Punch", "Full", "").
-- - The introduction (A1, rebase 185 A1): once a session, while CardIntroDay is 0, past onboarding,
--   with the season open and the Prize tended a day (else FairCard.IntroMinPumpkinsSold weigh-ins),
--   idle FairCard.IntroIdleSeconds with no moment, panel, greeting or line gap (Season.introDue's
--   rule), within FairCard.IntroArrivalStuds of the own ArrivalPoint: the host's HostFairGames at
--   the gate (FairLife.greetAt) and the card's FairCard.IntroSpotlightSeconds on the chip. A player
--   who punches first meets the card through that punch.
-- - HostFeatured: once a visit, on the featured game's first day (the UTC day its weekly turn
--   began), within Npc.WatchRadiusStuds of the podium's PodiumMark, with the same waits; said
--   where the host stands (FairLife.say, never during her greet).
-- - The compact card (SatchelGui...RibbonsPage.FairCard, handoff 4): through
--   RibbonsPage.setCompactCard, while the fair is open and the card introduced; the page's rows
--   take their Card* layout then and their Rest* layout otherwise.
-- - GoalPicker's card source (rebase 185 #4): GoalPicker.setCardSource at init, so GoalPicker never
--   requires this module, and this module never requires Hud (the purse and the bag are found in
--   HudGui, as Satchel's gift finds them).
-- Everything hides while ReplicatedStorage FairOpen is not true (CardGui.Enabled false).
-- Drop 5.1 (report 239 4.3): review 234b #11, a guess's punch waits until its reveal's words have
-- shown (GuessStand registers its reveal clock, setRevealClock: GuessStand requires this module,
-- never the other way) plus FairCard.GuessPunchAfterSeconds, at most GuessPunchWaitSeconds after
-- the punch came (with those rows absent it plays at once, as before); review 234 #4, HostFeatured's
-- "first day" holds every day before the rotation's anchor, so the Regatta's line plays once a
-- visit until then; review 234 #5, a rebuilt card puts the featured game's second hole beside
-- its first.
-- Drop 5.1 wave 3 (report 239 section 3.5; experience handoff 243b section 3): the card has
-- FairCard.Holes holes (4 while 5.1 is open, 3 dark): Hole1..Hole<Holes> show, and init gives every
-- piece that carries Size<Holes> or Position<Holes> those values (at 3 they are the shipped ones,
-- so a dark card never moves). The card is full by FairRules.cardFull: its holes reach
-- FairCard.Holes, or today's prize was paid while no punch waits or plays (so a filling punch plays
-- its done line first); on the release day's card, full at 3 on a 4-hole server, the unpunched
-- holes hide. A punch is full only by the server's flag (row 31's d: the prize paid). Report 243
-- #1: the Games list's canvas is as wide as its tiles on every change (AutomaticCanvasSize misses
-- the height-driven tiles), so the pull's and kite's tiles scroll into view and three do not
-- scroll. Review 245 #2: a guess's punch caps its reveal wait from when it could first have played.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local GoalPicker = require(script.Parent.GoalPicker)
local RibbonsPage = require(script.Parent.RibbonsPage)
local Sfx = require(script.Parent.Sfx)
local Trail = require(script.Parent.Trail)

type FairGame = Content.FairGame
type Card = ClientState.Card
type FairShared = ClientState.FairShared

-- A full card's prize as row 32 carries it (a FairPrizes index, coins, a crop index, seeds).
type Prize = { index: number, coins: number, cropIndex: number, seeds: number }

-- A punch to show (row 31): its game, the holes after it, the holes it added, whether the card is
-- full after it, whether it is the card's first ever, its prize (row 32) once that arrives, and
-- when it came (os.clock(), Drop 5.1: a guess's punch waits for its reveal).
type Punch = {
	gameIndex: number,
	holesAfter: number,
	added: number,
	full: boolean,
	first: boolean,
	prize: Prize?,
	arrivedAt: number,
	heldAt: number?, -- when it could first have played: the reveal wait's cap runs from it (245 #2)
}

local Card = Balance.FairCard
local Motion = Balance.Motion
local Attr = Content.Attributes
local Kinds = FairRules.Kinds

local PANEL = "Card" -- ClientState's panel name (an open panel keeps the HUD row full)
local MOMENT = "Punch" -- the punch's moment lock (rebase 185 A1)
local TRAIL_REASON = "FairCard" -- Show me's trail
local HOST_ROLE = "Host"
local INTRO_LINE, FEATURED_LINE = "HostFairGames", "HostFeatured"
local PODIUM_MARK_PATH = { "Hub", "Podium", "PodiumMark" }
local COIN_ITEM = "Coin"
local PUNCH_KIND = table.freeze({ Punch = "Punch", Full = "Full", None = "" })
local POP_FROM, LEAVE_TO = 0.9, 0.9 -- handoff 3.1: the panel settles in from and leaves to these
local HOLE_PEAK = 1.25 -- handoff 3.2: a new hole pops from this scale
local PENNANT_DIM, AREA_DIM, LIT = 0.7, 0.65, 0 -- handoff 3.1: unearned and empty, else lit
local GLOW_CLEAR = 1 -- the full card's glow fades in from clear
local HOLE_PREFIX, TILE_PREFIX, AREA_PREFIX = "Hole", "Tile_", "Area_"
local PENNANT_PREFIX, BIT_PREFIX = "P", "Bit" -- Pennants.P1..P3; Crumbs.Bit1..Bit6
local PENNANT_TIERS = 3 -- A2: three pennants per game
local CRUMB_BITS = 6
local SECONDS_PER_HOUR, SECONDS_PER_MINUTE = 3600, 60
local HOURS_FORMAT, MINUTES_FORMAT = "%d h", "%d min" -- handoff 3.1: "New card in 9 h"
local NEAREST = 0.5 -- the hours round to the nearest

local FairCard = {}

local _gui: ScreenGui? = nil
local _panel: GuiObject? = nil
local _panelPop: UIScale? = nil
local _panelToken = 0
local _punch: GuiObject? = nil
local _from, _home = UDim2.new(), UDim2.new()
local _glow: GuiObject? = nil
local _glowRest = 0
local _crumbs: GuiObject? = nil
local _bits: { GuiObject } = {}
local _bitHome: { [GuiObject]: UDim2 } = {}
local _bitRest: { [GuiObject]: number } = {}
local _holeGames: { number } = {} -- the game index of each punched hole, in punch order
local _holeDay = -1 -- the FairDay _holeGames describes
local _shownHoles = 0 -- the holes the card shows: a punch's new hole shows at its pop
local _queue: { Punch } = {}
local _playing: Punch? = nil
local _punchToken = 0
local _fullPending = false -- the card filled this session and its done line has not shown yet
local _fullText = ""
local _introPlayed = false
local _spotlightUntil = 0
local _neverPunched: boolean? = nil -- CardIntroDay read 0 at its first publish (nil until then)
local _featuredSaid = false
local _syncToken = 0
local _open = false
local _signs: { [string]: BasePart } = {}
local _areaOf: { [number]: string } = {}
local _calmCards: { GuiObject } = {} -- MomentGui's ContestCard and NoticeCard (FairCard.init)
local _revealClock: (() -> number)? = nil -- Drop 5.1 (234b #11): GuessStand.revealShownAt

-- Words and pictures -----------------------------------------------------------------------------

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(element: GuiObject?, on: boolean)
	if element and element.Visible ~= on then
		element.Visible = on
	end
end

local function hasBit(mask: number, position: number): boolean
	return bit32.band(mask, bit32.lshift(1, position - 1)) ~= 0
end

local function countBits(mask: number): number
	local count = 0
	local rest = mask
	while rest > 0 do
		count += bit32.band(rest, 1)
		rest = bit32.rshift(rest, 1)
	end
	return count
end

-- A prize in words and its picture key: coins ("2,000 coins", Items.Coin) or seeds of a crop ("3
-- Lumina seeds", the crop's plain portrait); "", "" for none.
local function prizeText(coins: number, cropId: string?, seeds: number): (string, string)
	if coins > 0 then
		return ClientState.copy("GiftCoins", { coins = coins }), ClientState.itemKey(COIN_ITEM)
	end
	if cropId == nil or seeds <= 0 then
		return "", ""
	end
	local crop = ClientState.cropName(cropId)
	local words = if seeds == 1
		then ClientState.copy("GiftSeed", { crop = crop })
		else ClientState.copy("GiftSeeds", { n = seeds, crop = crop })
	return words, ClientState.cropKey(cropId)
end

-- The prize day d prints (FairRules.prizeFor: the race row's crop holds all day).
local function prizeOfDay(day: number): (string, string)
	local _, cropId, seeds, coins = FairRules.prizeFor(day)
	return prizeText(coins, cropId, seeds)
end

-- A punch's prize: row 32's when it arrived, else today's printed one.
local function prizeParts(punch: Punch): (number, string?, number)
	local prize = punch.prize
	if prize then
		local crop = Content.Crops[prize.cropIndex]
		return prize.coins, if crop then crop.id else nil, prize.seeds
	end
	local _, cropId, seeds, coins = FairRules.prizeFor(ClientState.fairShared().day)
	return coins, cropId, seeds
end

-- "9 h" until the next card (the next UTC day on the season clock), to the nearest hour, and
-- minutes under an hour.
local function untilNewCard(day: number): string
	local seconds = math.max(0, FairRules.dayStartsAt(day + 1) - ClientState.fairNow())
	if seconds >= SECONDS_PER_HOUR then
		return string.format(HOURS_FORMAT, math.floor(seconds / SECONDS_PER_HOUR + NEAREST))
	end
	return string.format(MINUTES_FORMAT, math.max(1, math.ceil(seconds / SECONDS_PER_MINUTE)))
end

-- The holes -------------------------------------------------------------------------------------

-- The punched games of a mask in Content order.
local function punchedGames(mask: number): { number }
	local list: { number } = {}
	for index in Content.FairGames do
		if FairRules.isPunched(mask, index) then
			table.insert(list, index)
		end
	end
	return list
end

-- _holeGames cut or filled to target from the mask, never with exclude (the punch being added):
-- each punched game once in Content order, then the featured one again (its second hole), else
-- the first again. Drop 5.1 (review 234 #5; handoff 228b 3.1): the second hole goes beside its
-- first, "the featured game twice, side by side", not at the end.
local function fillHoles(target: number, mask: number, featured: number, exclude: number?)
	while #_holeGames > target do
		table.remove(_holeGames)
	end
	local listed: { [number]: boolean } = {}
	for _, index in _holeGames do
		listed[index] = true
	end
	local games = punchedGames(mask)
	for _, index in games do
		if #_holeGames >= target then
			return
		end
		if not listed[index] and index ~= exclude then
			table.insert(_holeGames, index)
			listed[index] = true
		end
	end
	local spare: number = if listed[featured] then featured else games[1] or exclude or featured
	while #_holeGames < target and spare > 0 do
		local at = table.find(_holeGames, spare)
		table.insert(_holeGames, if at then at + 1 else #_holeGames + 1, spare)
	end
end

-- The card as published, when no punch waits: today's holes (in punch order; rebuilt from the
-- mask when the count disagrees, and at a new day), all of them shown.
local function syncHoles()
	local shared, card = ClientState.fairShared(), ClientState.card()
	if shared.day ~= _holeDay then
		_holeDay = shared.day
		table.clear(_holeGames)
	end
	fillHoles(card.holes, card.punched, shared.featured, nil)
	_shownHoles = card.holes
end

-- Drop 5.1 (report 239 section 3.5): the card is full by FairRules.cardFull: its shown holes reach
-- FairCard.Holes, or today's prize was paid while no punch waits or plays (so a punch that fills
-- the card plays its done line first).
local function cardFullNow(): boolean
	local settled = #_queue == 0 and _playing == nil
	local prizeDay = if settled then ClientState.card().prizeDay else 0
	return FairRules.cardFull(_shownHoles, prizeDay, ClientState.fairShared().day)
end

-- A Holes frame (the panel's, the punch's, the compact card's): the first count holes show their
-- game's picture, the rest their empty pumpkin. Drop 5.1: Hole<n> shows only for n up to
-- FairCard.Holes; a full card with fewer holes punched (the release day's) hides its empty ones.
local function renderHoles(holes: Instance?, count: number)
	local hideEmpty = count < Card.Holes and cardFullNow()
	local position = 1
	while true do
		local hole = ClientState.find(holes, HOLE_PREFIX .. position, "GuiObject")
		if hole == nil then
			break
		end
		local gameIndex = _holeGames[position]
		local row = if gameIndex then Content.FairGames[gameIndex] else nil
		local punched = position <= count and row ~= nil
		setVisible(hole, position <= Card.Holes and (punched or not hideEmpty))
		local picture: ImageLabel? = ClientState.find(hole, "Picture", "ImageLabel")
		if picture then
			picture.Visible = punched
			if punched and row then
				ClientState.setPicture(picture, ClientState.itemKey(row.portrait))
			end
		end
		setVisible(ClientState.find(hole, "Empty", "GuiObject"), not punched)
		position += 1
	end
end

-- The panel -------------------------------------------------------------------------------------

-- A DuckSpot's area by its SpotIndex (the world's DuckSpot tags), read once and again for a spot
-- not yet known.
local function areaOf(spot: number): string?
	local known = _areaOf[spot]
	if known == nil then
		for _, tagged in CollectionService:GetTagged(Content.Tags.DuckSpot) do
			local index = ClientState.whole(tagged:GetAttribute(Attr.SpotIndex), 1, math.huge)
			local area = tagged:GetAttribute(Attr.Area)
			if index and typeof(area) == "string" then
				_areaOf[index] = area
			end
		end
		known = _areaOf[spot]
	end
	return known
end

-- The duck tile's areas: lit while a duckling not yet found today hides there.
local function renderAreas(tile: Instance, shared: FairShared)
	local areas = ClientState.find(tile, "Areas", "GuiObject")
	if areas == nil then
		return
	end
	local lit: { [string]: boolean } = {}
	local ducks = ClientState.ducks()
	if ducks.day ~= 0 and ducks.day == shared.day then
		for duckling, spot in ducks.spots do
			local area = if spot > 0 then areaOf(spot) else nil
			if area and not hasBit(ducks.found, duckling) then
				lit[area] = true
			end
		end
	end
	for _, area in Content.DuckAreas do
		local picture: ImageLabel? = ClientState.find(areas, AREA_PREFIX .. area.id, "ImageLabel")
		if picture then
			picture.ImageTransparency = if lit[area.id] then LIT else AREA_DIM
		end
	end
end

-- A tile's one line (handoff 3.1).
local function tileStatus(gameIndex: number, row: FairGame, card: Card, shared: FairShared): string
	if shared.paused then
		return ClientState.copy("LinePaused")
	elseif row.kind == Kinds.Ducks then
		local ducks = ClientState.ducks()
		local found = if ducks.day ~= 0 and ducks.day == shared.day
			then countBits(ducks.found)
			else 0
		return ClientState.copy("FairCardDucks", { n = found, total = Balance.Ducks.Count })
	end
	if row.kind == Kinds.Guess then
		local guess = ClientState.guess()
		if guess.day == shared.day and guess.revealAt > ClientState.serverNow() then
			return ClientState.copy("FairCardTileWaiting")
		end
	end
	if not FairRules.isPunched(card.punched, gameIndex) then
		return ClientState.copy("LineToday")
	end
	local best = ClientState.best(row.id)
	local mark = if best then FairRules.markText(gameIndex, best) else ""
	if mark == "" then
		return ClientState.copy("LinePunchedPlain")
	end
	return ClientState.copy("FairCardTilePunched", { mark = mark })
end

local function renderTile(
	tile: Instance,
	gameIndex: number,
	row: FairGame,
	card: Card,
	shared: FairShared
)
	setVisible(
		ClientState.find(tile, "Tick", "GuiObject"),
		FairRules.isPunched(card.punched, gameIndex)
	)
	local featured = gameIndex == shared.featured and not shared.paused
	setVisible(ClientState.find(tile, "Featured", "GuiObject"), featured)
	setText(
		ClientState.find(tile, "StatusLabel", "TextLabel"),
		tileStatus(gameIndex, row, card, shared)
	)
	local pennants = ClientState.find(tile, "Pennants", "GuiObject")
	local tier = ClientState.pennant(row.id)
	for position = 1, PENNANT_TIERS do
		local flag: ImageLabel? =
			ClientState.find(pennants, PENNANT_PREFIX .. position, "ImageLabel")
		if flag then
			flag.ImageTransparency = if tier >= position then LIT else PENNANT_DIM
		end
	end
	if row.kind == Kinds.Ducks then
		renderAreas(tile, shared)
	end
end

local function renderPanel()
	local panel = _panel
	if panel == nil or not panel.Visible then
		return
	end
	local shared, card = ClientState.fairShared(), ClientState.card()
	local full = cardFullNow() -- Drop 5.1 (239 3.5)
	setText(ClientState.find(panel, "Title", "TextLabel"), ClientState.copy("FairCardTitle"))
	local newCard = ClientState.copy(
		if full then "FairCardFull" else "FairCardNew",
		{ time = untilNewCard(shared.day) }
	)
	setText(ClientState.find(panel, "NewCard", "TextLabel"), newCard)
	renderHoles(ClientState.find(panel, "Holes", "GuiObject"), _shownHoles)
	local prize = ClientState.find(panel, "Prize", "GuiObject")
	local words, key = prizeOfDay(shared.day)
	ClientState.setPicture(ClientState.find(prize, "Portrait", "ImageLabel"), key)
	setText(
		ClientState.find(prize, "Label", "TextLabel"),
		ClientState.copy("FairCardPrize", { prize = words })
	)
	local tomorrow = prizeOfDay(shared.day + 1)
	setText(
		ClientState.find(prize, "Tomorrow", "TextLabel"),
		ClientState.copy("FairCardTomorrow", { prize = tomorrow })
	)
	local games = ClientState.find(panel, "Games", "GuiObject")
	for index, row in Content.FairGames do
		local tile: GuiObject? = ClientState.find(games, TILE_PREFIX .. row.id, "GuiObject")
		if tile then
			tile.Visible = row.enabled
			if row.enabled then
				renderTile(tile, index, row, card, shared)
			end
		end
	end
end

local function closePanel(sound: boolean)
	local panel = _panel
	if panel == nil or not panel.Visible then
		return
	end
	_panelToken += 1
	local token = _panelToken
	ClientState.closePanel(PANEL)
	ClientState.setHook(panel, Attr.CardOpen, false)
	if sound then
		Sfx.play("UiClose")
	end
	local pop = _panelPop
	if pop == nil then
		panel.Visible = false
		return
	end
	Fx.tween(pop, "leave", { Scale = LEAVE_TO })
	task.delay(Motion.LeaveSeconds, function()
		if _panelToken == token then
			panel.Visible = false
			pop.Scale = 1
		end
	end)
end

-- A game's GameSign part (tag GameSign, GameId), for Show me.
local function signOf(gameId: string): BasePart?
	local known = _signs[gameId]
	if known and known.Parent ~= nil then
		return known
	end
	for _, tagged in CollectionService:GetTagged(Content.Tags.GameSign) do
		if tagged:IsA("BasePart") and tagged:GetAttribute(Attr.GameId) == gameId then
			_signs[gameId] = tagged
			return tagged
		end
	end
	return nil
end

local function showMe(row: FairGame)
	closePanel(false)
	local sign = signOf(row.id)
	if sign then
		Trail.show(sign, TRAIL_REASON)
	end
end

-- The compact card ------------------------------------------------------------------------------

-- Handoff 4: the page's rows take their Card* place and size while the card shows and their Rest*
-- ones otherwise; the section titles (CardVisible false) step out while it shows.
local function cardLayout(page: Instance, on: boolean)
	for _, row in page:GetChildren() do
		if row:IsA("GuiObject") then
			if row:GetAttribute("CardPosition") ~= nil then
				local position = row:GetAttribute(if on then "CardPosition" else "RestPosition")
				local size = row:GetAttribute(if on then "CardSize" else "RestSize")
				if typeof(position) == "UDim2" and row.Position ~= position then
					row.Position = position
				end
				if typeof(size) == "UDim2" and row.Size ~= size then
					row.Size = size
				end
			end
			if row:GetAttribute("CardVisible") == false then
				row.Visible = not on
			end
		end
	end
end

-- The punch -------------------------------------------------------------------------------------

local function punchHook(kind: string)
	local punch = _punch
	if punch then
		ClientState.setHook(punch, Attr.PunchKind, kind)
	end
end

-- The crumbs over a hole (handoff 3.2): each bit flies from the centre to its ToPosition (pop) and
-- fades (leave).
local function crumbsAt(hole: GuiObject)
	local crumbs, punch = _crumbs, _punch
	if crumbs == nil or punch == nil then
		return
	end
	local size = punch.AbsoluteSize
	if size.X <= 0 or size.Y <= 0 then
		return
	end
	local centre = hole.AbsolutePosition + hole.AbsoluteSize / 2 - punch.AbsolutePosition
	crumbs.Position = UDim2.fromScale(centre.X / size.X, centre.Y / size.Y)
	crumbs.Visible = true
	for _, bit in _bits do
		bit.Position = _bitHome[bit] or bit.Position
		bit.BackgroundTransparency = _bitRest[bit] or 0
		local to = bit:GetAttribute("ToPosition")
		if typeof(to) == "UDim2" then
			Fx.tween(bit, "pop", { Position = to })
		end
		Fx.tween(bit, "leave", { BackgroundTransparency = 1 })
	end
end

-- The punch card's hole at position pops (PopScale from HOLE_PEAK) and shows its picture.
local function popHole(holes: Instance?, position: number)
	local hole: GuiObject? = ClientState.find(holes, HOLE_PREFIX .. position, "GuiObject")
	renderHoles(holes, position)
	if hole == nil then
		return
	end
	local pop: UIScale? = ClientState.find(hole, "PopScale", "UIScale")
	if pop then
		pop.Scale = HOLE_PEAK
		Fx.tween(pop, "pop", { Scale = 1 })
	end
	Sfx.play("PunchClack")
	crumbsAt(hole)
end

-- The prize flies from the card: coins to the purse, seeds to the bag (Satchel's gift's targets),
-- Claim (and Coins) as it lands.
local function flyPrize(frame: GuiObject, coins: number, cropId: string?)
	local hud = ClientState.guis().HudGui
	local from = Fx.guiPoint(frame)
	local seconds = Balance.WeighIn.CoinFlySeconds
	if coins > 0 then
		local purse = ClientState.find(hud, "Purse", "GuiObject")
		local icon: GuiObject? = ClientState.find(purse, "CoinIcon", "GuiObject") or purse
		if icon then
			Fx.fly(from, icon, nil, Balance.WeighIn.CoinFlyCount, seconds, function()
				Sfx.play("Coins")
				Sfx.play("Claim")
			end)
		end
	elseif cropId then
		local bag: GuiObject? = ClientState.find(hud, "BagButton", "GuiObject")
		if bag then
			Fx.fly(from, bag, ClientState.cropImage(cropId), 1, seconds, function()
				Sfx.play("Claim")
			end)
		end
	end
end

-- The full card (handoff 3.2): the glow (Sparkle), "Full card!" and the prize, its flight, then
-- FairCard.FullHoldSeconds.
local function runFull(punch: Punch, frame: GuiObject, title: TextLabel?, line: TextLabel?)
	local coins, cropId, seeds = prizeParts(punch)
	local words = prizeText(coins, cropId, seeds)
	_fullText = words
	punchHook(PUNCH_KIND.Full)
	local glow = _glow
	if glow then
		glow.BackgroundTransparency = GLOW_CLEAR
		glow.Visible = true
		Fx.tween(glow, "settle", { BackgroundTransparency = _glowRest })
	end
	Sfx.play("Sparkle")
	setText(title, ClientState.copy("PunchFull"))
	setText(line, ClientState.copy("FairCardPrizePlus", { prize = words }))
	Sfx.play("GoalDone")
	flyPrize(frame, coins, cropId)
	task.wait(Card.FullHoldSeconds)
end

-- The punch moment's timeline (handoff 3.2); a newer token (the fair closing) stops it.
local function runPunch(punch: Punch, token: number)
	local frame = _punch
	if frame == nil then
		return
	end
	local row = Content.FairGames[punch.gameIndex]
	local before = punch.holesAfter - punch.added
	local holes = ClientState.find(frame, "Holes", "GuiObject")
	local title: TextLabel? = ClientState.find(frame, "Title", "TextLabel")
	local line: TextLabel? = ClientState.find(frame, "Line", "TextLabel")
	renderHoles(holes, before)
	setText(title, ClientState.copy("FairCardTitle"))
	setText(line, if row then row.displayName else "")
	setVisible(_glow, false)
	setVisible(_crumbs, false)
	punchHook(PUNCH_KIND.Punch)
	frame.Position = _from
	frame.Visible = true
	Fx.tween(frame, "settle", { Position = _home })
	task.wait(Motion.SettleSeconds)
	if token ~= _punchToken then
		return
	end
	popHole(holes, before + 1)
	local key = if punch.first then "FairCardFirst" else "PunchTitle"
	setText(title, ClientState.copy(key, { n = punch.holesAfter, total = Card.Holes }))
	_shownHoles = punch.holesAfter
	_fullPending = punch.full
	GoalPicker.refresh() -- the chip's "punch" beat: its bar counts up now
	local held = 0
	if punch.added >= 2 then
		task.wait(Card.SecondHoleSeconds)
		if token ~= _punchToken then
			return
		end
		popHole(holes, before + 2)
		held = Card.SecondHoleSeconds
	end
	task.wait(math.max(0, Card.PunchHoldSeconds - held))
	if token ~= _punchToken then
		return
	end
	if punch.full then
		runFull(punch, frame, title, line)
		if token ~= _punchToken then
			return
		end
	end
	Fx.tween(frame, "leave", { Position = _from })
	task.wait(Motion.LeaveSeconds)
end

local function resetPunch()
	local frame = _punch
	if frame then
		frame.Visible = false
		frame.Position = _home
	end
	setVisible(_glow, false)
	setVisible(_crumbs, false)
	punchHook(PUNCH_KIND.None)
end

-- Review 234 #2: a calm card on screen (the weigh-off result, a notice: MomentGui draws them over
-- this corner) keeps the punch waiting, as they wait for the moment lock. A moment begun under
-- the weigh-off result sends that card off unseen (ContestCard's Section.Moment rule), so a
-- result that waited through a round would drop for the round's punch (A3).
local function calmCardUp(): boolean
	for _, card in _calmCards do
		if card.Visible then
			return true
		end
	end
	return false
end

local playNext: () -> ()

-- Drop 5.1 (234b #11; report 239 4.3): whether a guess's punch still waits for its reveal's words:
-- until the reveal's notice showed after the punch came (GuessStand's clock), plus
-- FairCard.GuessPunchAfterSeconds, and never past GuessPunchWaitSeconds after it could first
-- have played (review 245 #2: a punch queued behind a round keeps its whole wait). With no
-- clock, either row absent (Balance's 5.1 rows), or a clock that errors (dropped, one warning),
-- nothing waits.
local function waitsForReveal(punch: Punch): boolean
	local clock = _revealClock
	local after = (Card :: any).GuessPunchAfterSeconds
	local most = (Card :: any).GuessPunchWaitSeconds
	local row = Content.FairGames[punch.gameIndex]
	if clock == nil or row == nil or row.kind ~= Kinds.Guess then
		return false
	elseif typeof(after) ~= "number" or typeof(most) ~= "number" then
		return false
	end
	local now = os.clock()
	local heldAt = punch.heldAt or now
	punch.heldAt = heldAt
	if now - heldAt >= most then
		return false
	end
	local ok, shownAt = pcall(clock)
	if not ok or typeof(shownAt) ~= "number" then
		_revealClock = nil
		warn("FairCard: the guess's reveal clock failed and is dropped: " .. tostring(shownAt))
		return false
	end
	return shownAt < punch.arrivedAt or now < shownAt + after
end

local function finishPunch(token: number, punch: Punch)
	if token ~= _punchToken then
		return
	end
	_playing = nil
	resetPunch()
	ClientState.endMoment(MOMENT)
	if punch.full then
		_fullPending = false
		GoalPicker.noteFairCardFull(_fullText)
	end
	if #_queue == 0 then
		syncHoles()
	end
	GoalPicker.refresh()
	RibbonsPage.render()
	renderPanel()
	playNext()
end

function playNext()
	if _playing ~= nil or #_queue == 0 or not _open or ClientState.busy() or calmCardUp() then
		return
	end
	if _punch == nil then
		table.clear(_queue)
		return
	end
	if waitsForReveal(_queue[1]) then
		return -- Drop 5.1 (234b #11): the guess's reveal speaks first
	end
	local punch = table.remove(_queue, 1) :: Punch
	_playing = punch
	_punchToken += 1
	local token = _punchToken
	ClientState.beginMoment(MOMENT)
	task.spawn(function()
		local ok, problem = pcall(runPunch, punch, token)
		if not ok then
			warn("FairCard: the punch stopped early: " .. tostring(problem))
		end
		finishPunch(token, punch)
	end)
end

-- The fair closed: the waiting punches go, a running one ends at once.
local function cancelPunch()
	table.clear(_queue)
	if _playing ~= nil then
		_punchToken += 1
		_playing = nil
		_fullPending = false
		resetPunch()
		ClientState.endMoment(MOMENT)
	end
end

-- The introduction and HostFeatured ---------------------------------------------------------------

local function waitsDone(): boolean
	return not ClientState.busy()
		and not FairLife.greeting()
		and os.clock() - FairLife.lastLineAt() >= Balance.Npc.LineGapSeconds
end

local function introDue(): boolean
	if _introPlayed or not _open or not ClientState.canAct() then
		return false
	end
	local card = ClientState.card()
	if not card.published or card.introDay > 0 or ClientState.fairShared().paused then
		return false
	end
	if ClientState.step() < Balance.Tutorial.DoneStep then
		return false
	end
	local seasoned = if ClientState.season().state == SeasonCalendar.States.Open
		then ClientState.prize().tendDays >= 1
		else ClientState.sold() >= Card.IntroMinPumpkinsSold
	if not seasoned or ClientState.openPanelName() ~= nil or not waitsDone() then
		return false
	end
	if ClientState.idleSeconds() < Card.IntroIdleSeconds then
		return false
	end
	local patch = ClientState.patch()
	local arrival = patch.arrival
	return patch.hostMark ~= nil
		and arrival ~= nil
		and ClientState.flatDistance(arrival.Position) <= Card.IntroArrivalStuds
end

local function checkIntro()
	if not introDue() then
		return
	end
	_introPlayed = true
	_spotlightUntil = os.clock() + Card.IntroSpotlightSeconds
	FairLife.greetAt(ClientState.patch().hostMark, INTRO_LINE)
	GoalPicker.refresh()
	RibbonsPage.render()
end

-- The featured game's first day: the UTC day its weekly turn began (Content.FairFeatured's grid).
-- Drop 5.1 (review 234 #4; report 239 4.3): before the rotation's anchor every day counts, so the
-- Regatta's line plays once a visit until its first turn (release day included).
local function featuredFirstDay(t: number): boolean
	local rotation = Content.FairFeatured
	if t < rotation.anchor then
		return true
	end
	local turns = (t - rotation.anchor) // rotation.everySeconds
	return FairRules.dayOf(rotation.anchor + turns * rotation.everySeconds) == FairRules.dayOf(t)
end

local function checkFeatured()
	if _featuredSaid or not _open or not FairCard.introduced() then
		return
	end
	local shared = ClientState.fairShared()
	local row = Content.FairGames[shared.featured]
	if shared.paused or row == nil or not row.enabled then
		return
	end
	if not featuredFirstDay(ClientState.fairNow()) or not waitsDone() then
		return
	end
	local mark = ClientState.mapPart(PODIUM_MARK_PATH)
	if mark and ClientState.flatDistance(mark.Position) <= Balance.Npc.WatchRadiusStuds then
		_featuredSaid = true
		FairLife.say(HOST_ROLE, FEATURED_LINE, { game = row.displayName })
	end
end

-- Public ----------------------------------------------------------------------------------------

-- Whether the card is introduced: CardIntroDay > 0, or the introduction played this session (A12).
function FairCard.introduced(): boolean
	return _introPlayed or ClientState.card().introDay > 0
end

-- os.clock() until which the card holds the chip (A1: the introduction's spotlight), 0 for none.
function FairCard.spotlightUntil(): number
	return _spotlightUntil
end

-- The holes the card shows now (a punch's new hole shows at its pop).
function FairCard.holes(): number
	return _shownHoles
end

-- Whether the chip may show the FairCard goal: the fair open, not paused, the card published and
-- introduced, and not full, or full by a punch whose done line has not shown yet.
function FairCard.showing(): boolean
	if not _open or _gui == nil then
		return false
	end
	local card = ClientState.card()
	if ClientState.fairShared().paused or not card.published or not FairCard.introduced() then
		return false
	end
	return not cardFullNow() or _fullPending -- Drop 5.1 (239 3.5)
end

-- Opens the card panel (the chip's tap, RibbonsPage's Open card); the satchel closes as it opens.
function FairCard.openPanel()
	local panel = _panel
	if panel == nil or not _open or ClientState.busy() then
		return
	end
	_panelToken += 1
	ClientState.openPanel(PANEL)
	if not panel.Visible then
		panel.Visible = true
		local pop = _panelPop
		if pop then
			pop.Scale = POP_FROM
			Fx.tween(pop, "settle", { Scale = 1 })
		end
		Sfx.play("UiOpen")
	end
	ClientState.setHook(panel, Attr.CardOpen, true)
	renderPanel()
end

function FairCard.closePanel()
	closePanel(true)
end

-- RibbonsPage's compact card (handoff 4), with the page's rows in their Card* or Rest* layout.
function FairCard.renderCompact(page: GuiObject)
	local frame: GuiObject? = ClientState.find(page, "FairCard", "GuiObject")
	local on = frame ~= nil and _open and ClientState.card().published and FairCard.introduced()
	cardLayout(page, on)
	if frame == nil then
		return
	end
	frame.Visible = on
	if not on then
		return
	end
	renderHoles(ClientState.find(frame, "Holes", "GuiObject"), _shownHoles)
	setText(ClientState.find(frame, "TitleLabel", "TextLabel"), ClientState.copy("FairCardTitle"))
	local words = prizeOfDay(ClientState.fairShared().day)
	local prizeLine = if cardFullNow() -- Drop 5.1 (239 3.5)
		then ClientState.copy("PunchFull")
		else ClientState.copy("FairCardPrize", { prize = words })
	setText(ClientState.find(frame, "PrizeLabel", "TextLabel"), prizeLine)
end

-- Drop 5.1 (review 234b #11): GuessStand's clock, os.clock() its last reveal's notice showed (0 for
-- none), registered at its init.
function FairCard.setRevealClock(clock: () -> number)
	_revealClock = clock
end

-- Row 31 FairPunch (a game index, b holes after, c holes added, d 1 when the card is now full).
function FairCard.notePunch(gameIndex: number, holesAfter: number, added: number, full: number)
	if _gui == nil or not FairRules.isEnabled(gameIndex) then
		return
	end
	local after = math.clamp(math.floor(holesAfter), 0, Card.Holes)
	local count = math.clamp(math.floor(added), 0, after)
	if count == 0 then
		return
	end
	local shared = ClientState.fairShared()
	if shared.day ~= _holeDay then
		_holeDay = shared.day
		table.clear(_holeGames)
	end
	fillHoles(after - count, ClientState.card().punched, shared.featured, gameIndex)
	for _ = 1, count do
		table.insert(_holeGames, gameIndex)
	end
	local first = _neverPunched == true
	_neverPunched = false
	table.insert(_queue, {
		gameIndex = gameIndex,
		holesAfter = after,
		added = count,
		full = full == 1, -- Drop 5.1 (239 3.5): the server's flag alone, d = the prize paid
		first = first,
		prize = nil,
		arrivedAt = os.clock(),
	})
	playNext()
end

-- Row 32 FairPrize (a FairPrizes index, b coins, c crop index, d seeds): the full card's prize.
function FairCard.notePrize(prizeIndex: number, coins: number, cropIndex: number, seeds: number)
	if _gui == nil then
		return
	end
	local prize: Prize = {
		index = prizeIndex,
		coins = math.max(0, coins),
		cropIndex = cropIndex,
		seeds = math.max(0, seeds),
	}
	for position = #_queue, 1, -1 do
		local punch = _queue[position]
		if punch.full and punch.prize == nil then
			punch.prize = prize
			return
		end
	end
	local playing = _playing
	if playing and playing.full and playing.prize == nil then
		playing.prize = prize
	end
end

-- Section Fair or FairShared: the card's words now; its holes once no punch can still be on its way
-- (FairCard.PunchSyncSeconds: a punch's row comes right behind its attributes).
local function onCard()
	if _neverPunched == nil then
		local card = ClientState.card()
		if card.published then
			_neverPunched = card.introDay == 0
		end
	end
	_syncToken += 1
	local token = _syncToken
	task.delay(Card.PunchSyncSeconds, function()
		if token ~= _syncToken or _playing ~= nil or #_queue > 0 then
			return
		end
		syncHoles()
		GoalPicker.refresh()
		RibbonsPage.render()
		renderPanel()
	end)
	renderPanel()
end

local function onShared()
	local open = ClientState.fairOpen()
	if open ~= _open then
		_open = open
		local gui = _gui
		if gui then
			gui.Enabled = open
		end
		if not open then
			closePanel(false)
			cancelPunch()
		end
		GoalPicker.refresh()
		RibbonsPage.render()
	end
	onCard()
end

-- Once per server second: the punch that waited for the lock, the introduction, HostFeatured and
-- the panel's countdown.
function FairCard.onSecond()
	playNext()
	checkIntro()
	checkFeatured()
	renderPanel()
end

-- Drop 5.1 (handoff 243b 3.1): every piece under the roots that carries Size<FairCard.Holes> or
-- Position<FairCard.Holes> takes them: the holes' four-hole layout while 5.1 is open; at three the
-- attributes hold the shipped values, so a dark card never moves.
local function applyHoleLayout(roots: { Instance? })
	local sizeKey, positionKey = "Size" .. Card.Holes, "Position" .. Card.Holes
	for _, root in roots do
		local items: { Instance } = if root then root:GetDescendants() else {}
		for _, item in items do
			if item:IsA("GuiObject") then
				local size, position = item:GetAttribute(sizeKey), item:GetAttribute(positionKey)
				if typeof(size) == "UDim2" and item.Size ~= size then
					item.Size = size
				end
				if typeof(position) == "UDim2" and item.Position ~= position then
					item.Position = position
				end
			end
		end
	end
end

-- Report 243 #1: the Games list's canvas is exactly as wide as its tiles (AutomaticCanvasSize
-- leaves out the height-driven tiles), on every change, so the 4th and 5th tiles scroll into view
-- and three tiles fit without a scroll; the canvas keeps its height (the #119 fix).
local function fitCanvas(games: ScrollingFrame, list: UIListLayout)
	local x = list.AbsoluteContentSize.X
	local canvas = games.CanvasSize
	if canvas.X.Offset ~= x or canvas.X.Scale ~= 0 then
		games.CanvasSize = UDim2.new(0, x, canvas.Y.Scale, canvas.Y.Offset)
	end
end

function FairCard.init(gui: ScreenGui)
	_gui = gui
	local panel: GuiObject = ClientState.need(gui, "Panel", "GuiObject")
	_panel = panel
	_panelPop = ClientState.find(panel, "PopScale", "UIScale")
	local punch: GuiObject = ClientState.need(gui, "Punch", "GuiObject")
	_punch = punch
	local from, home = punch:GetAttribute("FromPosition"), punch:GetAttribute("HomePosition")
	_home = if typeof(home) == "UDim2" then home else punch.Position
	_from = if typeof(from) == "UDim2" then from else _home
	local glow: GuiObject? = ClientState.find(punch, "Glow", "GuiObject")
	_glow = glow
	_glowRest = if glow then glow.BackgroundTransparency else 0
	local crumbs: GuiObject? = ClientState.find(punch, "Crumbs", "GuiObject")
	_crumbs = crumbs
	for index = 1, CRUMB_BITS do
		local bit: GuiObject? = ClientState.find(crumbs, BIT_PREFIX .. index, "GuiObject")
		if bit then
			table.insert(_bits, bit)
			_bitHome[bit] = bit.Position
			_bitRest[bit] = bit.BackgroundTransparency
		end
	end
	local momentGui = ClientState.guis().MomentGui
	for _, name in { "ContestCard", "NoticeCard" } do
		local card: GuiObject? = ClientState.find(momentGui, name, "GuiObject")
		if card then
			table.insert(_calmCards, card)
		end
	end
	panel.Visible = false
	resetPunch()
	ClientState.setHook(panel, Attr.CardOpen, false)
	local close = ClientState.find(panel, "CloseButton", "GuiButton")
	if close then
		close.Activated:Connect(function()
			closePanel(true)
		end)
	end
	local games = ClientState.find(panel, "Games", "GuiObject")
	local scroller: ScrollingFrame? = ClientState.find(panel, "Games", "ScrollingFrame")
	local list: UIListLayout? = if scroller
		then scroller:FindFirstChildOfClass("UIListLayout")
		else nil
	if scroller and list then
		list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			fitCanvas(scroller, list)
		end)
		fitCanvas(scroller, list)
	end
	for _, row in Content.FairGames do
		local tile = ClientState.find(games, TILE_PREFIX .. row.id, "GuiObject")
		local showMeButton = ClientState.find(tile, "ShowMe", "GuiButton")
		local showMeLabel: TextLabel? = ClientState.find(showMeButton, "Label", "TextLabel")
		if showMeLabel then
			showMeLabel.Text = ClientState.copy("FairCardShowMe")
		end
		if showMeButton then
			showMeButton.Activated:Connect(function()
				showMe(row)
			end)
		end
	end
	local satchel = ClientState.find(ClientState.guis().SatchelGui, "Satchel", "GuiObject")
	local pages = ClientState.find(satchel, "Pages", "GuiObject")
	local page = ClientState.find(pages, "RibbonsPage", "GuiObject")
	local compact = ClientState.find(page, "FairCard", "GuiObject")
	applyHoleLayout({ gui, compact }) -- Drop 5.1: the holes for FairCard.Holes
	local open = ClientState.find(compact, "OpenButton", "GuiButton")
	local openLabel: TextLabel? = ClientState.find(open, "Label", "TextLabel")
	if openLabel then
		openLabel.Text = ClientState.copy("RibbonsCardOpen")
	end
	if open then
		open.Activated:Connect(FairCard.openPanel)
	end
	local Section = ClientState.Section
	ClientState.on(Section.Fair, onCard)
	ClientState.on(Section.FairShared, onShared)
	ClientState.on(Section.Moment, playNext)
	ClientState.on(Section.Panel, function()
		local name = ClientState.openPanelName()
		if name ~= nil and name ~= PANEL then
			closePanel(false)
		end
	end)
	_open = ClientState.fairOpen()
	gui.Enabled = _open
	syncHoles()
	onCard()
	GoalPicker.setCardSource({
		introduced = FairCard.introduced,
		spotlightUntil = FairCard.spotlightUntil,
		openPanel = FairCard.openPanel,
		holes = FairCard.holes,
		showing = FairCard.showing,
	})
	RibbonsPage.setCompactCard(FairCard.renderCompact)
end

return FairCard
