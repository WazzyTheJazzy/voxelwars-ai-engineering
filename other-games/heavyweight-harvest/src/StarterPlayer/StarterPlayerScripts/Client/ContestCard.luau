--!strict
-- ContestCard: the weigh-off's result card and the weigh-in's place tag (architecture-v2-drop2 A3, A6,
-- B4, B9; handoff 2 and 3; Game Master decisions 14 and 15). Notify routes rows 26-28 here, each 27
-- and 28 tied to the latest 26 by its closed round's end.
-- The card: one per ContestResult, in the ribbon banner's slot. It shows ResultAtSeconds after the
-- ContestCeremony row (a result with no ceremony noted in the last CEREMONY_TIE_SECONDS starts its own
-- wait), once the moment lock frees; with the stall or satchel open it waits up to
-- CardPanelWaitSeconds for the panel to close, then is dropped (the coins counted already, the bag
-- still wiggles, the marker still appears). The one exception is the result of a profile's first
-- weigh-off (row 27 came; First, or Placed when it placed): it is never dropped, but waits for the
-- panel to close however long, then shows (Game Master decision 25: it is the contest's only
-- introduction; its coins count in when the purse hold clears itself, and the marker stays hidden
-- until the card leaves). Three forms: Placed (the place rosette; Prize), Thanks
-- and First (the entry ribbon; Thanks). It slides in from X -0.5 with settle, the coins fly to the
-- purse (the Contest purse holder, taken at the row, is released as they land) and the rosette flies
-- into the bag; far from the podium a mini podium of the frozen top three sits beside it, flipped
-- upward on a touch screen where it would meet the thumbstick zone. It holds CardHoldSeconds, then
-- leaves into Hud's round marker, which the first result reveals.
-- A first weigh-off's card (Game Master decision 31) shows the mini podium at any distance and
-- holds two beats of CardFirstBeatSeconds: the rule (First: CardFirst over CardFirstRule; Placed:
-- its own lines), then a turn with a pop and the PlaceTag sound to the player's standing (First:
-- CardThanks over CardFirstGrowers when the fair's growers took all three places, else
-- CardFirstDetail; Placed: its detail turns to the rule). A full weigh-in or a panel that sends it
-- off before its second beat has had half its time queues a resume at the queue's front: the card
-- comes back on its second beat when the lock frees or the panel closes (decision 25's wait), with
-- no flights and no new CardCount. A card's last leave, or a drop, has Hud name the marker for a
-- newcomer (Hud.captionNext).
-- The place tag: a clone of Assets.Ui.PlaceTag under the scale display (the medal with PlaceSoFar,
-- or the entry ribbon with PlaceEntered), dropping in and swinging once; WeighIn destroys it with the
-- moment. A UIScale under a BillboardGui does not scale it (decision 14 #2, measured in play), so the
-- tag grows by its Size. Hooks on MomentGui.ContestCard: CardKind, CardCount, CardBeat. The server
-- owns every place and coin; this module only shows them.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local Podium = require(script.Parent.Podium)
local Sfx = require(script.Parent.Sfx)

-- One routed row: kind "Ceremony", "FirstEntry" or "Result", the ceremony it belongs to (a = its
-- closed round's end; 0 when none was noted), and a Result's numbers.
export type Call = {
	kind: string,
	at: number, -- os.clock() at the row's arrival
	endsAt: number,
	place: number?,
	coins: number?,
	lbs: number?,
	cropIndex: number?,
}
type Result = {
	place: number, -- 1-3, 0 = thanks
	coins: number,
	lbs: number,
	cropIndex: number,
	first: boolean, -- row 27 came: this profile's first weigh-off
	endsAt: number, -- the ceremony it belongs to (0 = none noted)
	showAt: number, -- os.clock() from when it may show
	panelSince: number?, -- os.clock() when it first found a panel open
	resume: boolean, -- a first weigh-off's card sent off early, back for its second beat
}
type Form = {
	face: Color3,
	stroke: Color3,
	title: Color3,
	outline: boolean,
	detail: Color3,
	sound: string,
}
type TagMotion = { token: number, tweens: { Tween } } -- a place tag's drop and swing while they run

local Tuning = Balance.Contest
local W = Balance.WeighIn
local Motion = Balance.Motion
local Attr = Content.Attributes
local Section = ClientState.Section

local CALLS_KEPT = 20 -- the newest calls kept for the drills
local CEREMONY_TIE_SECONDS = 3 -- B4: a result ties to a ContestCeremony row noted this recently
local PURSE_HOLDER = "Contest" -- Hud's named holder for the card's coins
local PODIUM_PLACES = 3 -- places 1-3 are Placed; 0 (or any other) is a thanks
local ENTRY_PLACE = 0 -- Content.ContestRibbons: the entry ribbon's place
local ENTRY_TAG = 4 -- PlaceTag outside the top three: the entry ribbon (WeighIn's LastPlaceTag 4)
local SLIDE_FROM_X = -0.5 -- handoff 2 (#7): the card slides in from X -0.5, like the banners
local POP_FROM = 0.94 -- handoff 2: PopScale 0.94 to 1 as it settles in
local LEAVE_SCALE = 0.2 -- handoff 2: it leaves into the marker at PopScale 0.2
local BEAT_ONE, BEAT_TWO = 1, 2 -- CardBeat: a card's first beat; a first weigh-off card's second
local TURN_PEAK = 1.06 -- handoff 66: the card pops 1 to 1.06 to 1 at its turn to the second beat
local CENTRE = Vector2.new(0.5, 0.5)
local MIN_POP = 0.01 -- a UIScale is read as at least this, so an unscaled size stays recoverable
local OWN_NAME = Color3.fromHex("#c8473a") -- handoff 2: the viewer's own row on the mini podium
local MINI_DESIGN_HEIGHT = 72.9 -- handoff 2: the mini podium's height at 844x390, for desktop text
local MINI_TEXT_PX = 14 -- its names and weights: fixed 14 px with an ellipsis (C4: never shrunk)
local MINI_TEXT_MAX_GROWTH = 1.35 -- handoff 2: on a desktop they may grow to 14 x 1.35 px
local TAG_FROM_SHARE = 0.4 -- handoff 3: the tag drops from SizeOffset (0, -0.2) to (0, -0.5) ...
local TAG_POP_FROM = 0.85 -- ... while it grows from 0.85 of its size (by its Size, decision 14 #2)
local TAG_SWING = 0.03 -- handoff 3: then one float swing, SizeOffset.X 0, 0.03, -0.03, 0 ...
local SWING_STEPS = { TAG_SWING, -TAG_SWING, 0 }
local SWING_SHARES = { 0.25, 0.5, 0.25 } -- ... out, across and back, in shares of Motion.FloatSeconds
-- handoff 2: the three forms (the Thanks colours are the template's).
local FORMS: { [string]: Form } = {
	Placed = {
		face = Color3.fromHex("#c8473a"),
		stroke = Color3.fromHex("#4a2e1a"),
		title = Color3.fromHex("#fff3dc"),
		outline = true,
		detail = Color3.fromHex("#ffe7b5"),
		sound = "Prize",
	},
	Thanks = {
		face = Color3.fromHex("#fbf3df"),
		stroke = Color3.fromHex("#6e4527"),
		title = Color3.fromHex("#c8473a"),
		outline = false,
		detail = Color3.fromHex("#4a2e1a"),
		sound = "Thanks",
	},
}
FORMS.First = FORMS.Thanks

local localPlayer = Players.LocalPlayer

local ContestCard = {}

local _calls: { Call } = {}
local _ceremonyEndsAt = 0
local _ceremonyAt = -math.huge -- os.clock() of the latest ContestCeremony row
local _firstPending = false -- a ContestFirstEntry row waits for its result
local _queue: { Result } = {}
local _showing = false
local _showToken = 0
local _leftToken = 0 -- the last card that began to leave (a moment can send it off early)
local _current: Result? = nil -- the result on screen
local _beat = 0 -- its beat: BEAT_ONE, or BEAT_TWO after a first weigh-off card's turn (0 = none)
local _beatAt = 0 -- os.clock() when that beat began
local _shownCount = 0
local _card: GuiObject? = nil
local _cardPop: UIScale? = nil
local _home = UDim2.new()
local _homeAnchor = Vector2.zero
local _rosette: ImageLabel? = nil
local _mini: GuiObject? = nil
local _miniHome = UDim2.new()
local _miniAnchor = Vector2.zero
local _nameColor = Color3.new()
local _tagTemplate: BillboardGui? = nil
local _tagHome = Vector2.zero -- the template's SizeOffset: the tag's top edge on the display's edge
local _tagSize = UDim2.new()
local _display: BasePart? = nil
local _notice: GuiObject? = nil -- Notify's NoticeCard: it shares this corner of MomentGui
local _tagMotion: { [BillboardGui]: TagMotion } = {}
local _tagToken = 0
local _placeColors: { [number]: Color3 } = {}
local _portraits: { [number]: string } = {} -- Content.ContestRibbons portrait keys by place
for _, ribbon in Content.ContestRibbons do
	_placeColors[ribbon.place] = Color3.fromHex(ribbon.colorHex)
	_portraits[ribbon.place] = ribbon.portrait
end

local function record(call: Call)
	table.insert(_calls, call)
	if #_calls > CALLS_KEPT then
		table.remove(_calls, 1)
	end
end

local function setText(parent: Instance?, name: string, text: string)
	local label = ClientState.find(parent, name, "TextLabel")
	if label then
		label.Text = text
	end
end

local function placed(place: number): boolean
	return place >= 1 and place <= PODIUM_PLACES
end

-- The card's form: Placed for a place 1-3, else First for a first weigh-off, else Thanks.
local function formOf(result: Result): string
	return if placed(result.place) then "Placed" elseif result.first then "First" else "Thanks"
end

-- The medal (handoff section 0): the place colour on the Disc, the digit on the PlaceLabel.
local function setMedal(medal: GuiObject?, place: number)
	local disc = ClientState.find(medal, "Disc", "GuiObject")
	local color = _placeColors[place]
	if disc and color then
		disc.BackgroundColor3 = color
	end
	setText(medal, "PlaceLabel", tostring(place))
end

-- The card's look ----------------------------------------------------------------------------------

-- Whether the weigh-off this result belongs to had the fair's growers in all three places (the
-- podium snapshot kept at its ceremony row), so a first weigh-off card's second beat can say so.
local function allGrowers(result: Result): boolean
	local snapshot = Podium.snapshot()
	if snapshot == nil or snapshot.endsAt ~= result.endsAt or #snapshot.places ~= PODIUM_PLACES then
		return false
	end
	for _, place in snapshot.places do
		if place.grower <= 0 then
			return false
		end
	end
	return true
end

-- The card's words and colours by form and beat. A first weigh-off's card (decision 31) reads the
-- rule on its first beat and the player's standing on its second: First is CardFirst over
-- CardFirstRule, then CardThanks over CardFirstGrowers (the fair's growers took all three places)
-- or CardFirstDetail; Placed keeps its own lines on the first beat, then its detail turns to the
-- rule.
local function dress(card: GuiObject, kind: string, result: Result, beat: number)
	local form = FORMS[kind]
	local face = ClientState.find(card, "Face", "GuiObject")
	if face then
		face.BackgroundColor3 = form.face
		local stroke = face:FindFirstChildOfClass("UIStroke")
		if stroke then
			stroke.Color = form.stroke
		end
	end
	local crop = ClientState.rowAt(Content.Crops, result.cropIndex)
	local cropName = if crop then crop.displayName else ""
	local turned = result.first and beat >= BEAT_TWO
	local title, detail = "", ""
	if kind == "Placed" then
		local placeName = ClientState.copy("Place" .. result.place)
		title = ClientState.copy("CardPlaced", { place = placeName })
		detail = ClientState.copy(
			"CardPlacedDetail",
			{ coins = result.coins, lbs = result.lbs, crop = cropName }
		)
		if turned then
			detail = ClientState.copy("CardFirstRule")
		end
	elseif kind == "First" and turned then
		title = ClientState.copy("CardThanks")
		local key = if allGrowers(result) then "CardFirstGrowers" else "CardFirstDetail"
		detail = ClientState.copy(key, { coins = result.coins })
	elseif kind == "First" then
		title = ClientState.copy("CardFirst")
		detail = ClientState.copy("CardFirstRule")
	else
		title = ClientState.copy("CardThanks")
		detail = ClientState.copy(
			"CardThanksDetail",
			{ coins = result.coins, lbs = result.lbs, crop = cropName }
		)
	end
	local titleLabel = ClientState.find(card, "TitleLabel", "TextLabel")
	if titleLabel then
		titleLabel.Text = title
		titleLabel.TextColor3 = form.title
		local outline = ClientState.find(titleLabel, "Outline", "UIStroke")
		if outline then
			outline.Enabled = form.outline
		end
	end
	local detailLabel = ClientState.find(card, "DetailLabel", "TextLabel")
	if detailLabel then
		detailLabel.Text = detail
		detailLabel.TextColor3 = form.detail
	end
	local rosette = _rosette
	if rosette then
		local key = _portraits[if kind == "Placed" then result.place else ENTRY_PLACE]
		rosette.Image = if key then ClientState.itemImage(key) else ""
	end
end

-- Whether the mini podium, beside the card at its home, would meet the thumbstick zone (ActionBubble's
-- model: the left MoveZoneWidthFraction of the screen below its top MoveZoneHeightFraction).
local function meetsMoveZone(card: GuiObject, mini: GuiObject): boolean
	local layer = card.Parent
	local action = ClientState.guis().ActionGui
	if layer == nil or not layer:IsA("GuiBase2d") then
		return false
	end
	local scale = if _cardPop then math.max(_cardPop.Scale, MIN_POP) else 1
	local size = card.AbsoluteSize / scale
	local area = layer.AbsoluteSize
	local left = layer.AbsolutePosition.X + _home.X.Scale * area.X + _home.X.Offset
	local top = layer.AbsolutePosition.Y + _home.Y.Scale * area.Y + _home.Y.Offset
	local miniLeft = left + _miniHome.X.Scale * size.X + _miniHome.X.Offset
	local miniTop = top + _miniHome.Y.Scale * size.Y + _miniHome.Y.Offset
	local miniBottom = miniTop + mini.Size.Y.Scale * size.Y + mini.Size.Y.Offset
	local bubble = Balance.Bubble
	local zoneTop = action.AbsolutePosition.Y
		+ action.AbsoluteSize.Y * (1 - bubble.MoveZoneHeightFraction)
	local zoneRight = action.AbsolutePosition.X
		+ action.AbsoluteSize.X * bubble.MoveZoneWidthFraction
	return miniBottom > zoneTop and miniLeft < zoneRight
end

-- More than CardMiniPodiumBeyondStuds from the podium the card adds the frozen top three (the world
-- shows them at the stage), and a first weigh-off's card adds them at any distance (a phone
-- cannot read the plates; the top three show what "Top 3" means, decision 31): portrait, medal,
-- name and weight; the viewer's own row in fair red.
local function miniPodium(card: GuiObject, result: Result)
	local mini = _mini
	if mini == nil then
		return
	end
	local mark = Podium.viewMark()
	local far = mark == nil
		or ClientState.flatDistance(mark.Position) > Tuning.CardMiniPodiumBeyondStuds
	local snapshot = Podium.snapshot()
	local shown = (far or result.first) and snapshot ~= nil and snapshot.endsAt == result.endsAt
	mini.Visible = shown
	if snapshot == nil or not shown then
		return
	end
	local textSize = math.floor(
		MINI_TEXT_PX * math.clamp(mini.AbsoluteSize.Y / MINI_DESIGN_HEIGHT, 1, MINI_TEXT_MAX_GROWTH)
	)
	for index = 1, PODIUM_PLACES do
		local row = ClientState.find(mini, "Place" .. index, "GuiObject")
		local entry: Podium.SnapshotPlace? = nil
		for _, place in snapshot.places do
			if place.place == index then
				entry = place
			end
		end
		if row then
			row.Visible = entry ~= nil
		end
		if row and entry then
			local crop = ClientState.rowAt(Content.Crops, entry.cropIndex)
			local mutation = ClientState.rowAt(Content.Mutations, entry.mutationIndex)
			local portrait = ClientState.find(row, "Portrait", "ImageLabel")
			if portrait then
				portrait.Image = if crop
					then ClientState.cropImage(crop.id, if mutation then mutation.id else nil)
					else ""
			end
			setMedal(ClientState.find(row, "Medal", "GuiObject"), index)
			local name = ClientState.find(row, "NameLabel", "TextLabel")
			if name then
				name.Text = entry.name
				local own = entry.userId > 0 and entry.userId == localPlayer.UserId
				name.TextColor3 = if own then OWN_NAME else _nameColor
				name.TextSize = textSize
			end
			local lbs = ClientState.find(row, "LbsLabel", "TextLabel")
			if lbs then
				lbs.Text = ClientState.copy("PlateLbs", { lbs = entry.lbs })
				lbs.TextSize = textSize
			end
		end
	end
	-- Decision 14 #1: on a touch screen where it would meet the thumbstick zone it grows upward.
	mini.AnchorPoint = _miniAnchor
	mini.Position = _miniHome
	if UserInputService.TouchEnabled and meetsMoveZone(card, mini) then
		mini.AnchorPoint = Vector2.new(0, 1)
		mini.Position = UDim2.new(_miniHome.X, UDim.new(1, 0))
	end
end

-- Showing, waiting, dropping ------------------------------------------------------------------------

local tryShow: () -> ()

-- The coins fly from the card into the purse while the Contest holder still holds it (it counts in
-- with the Coins sound as they land); then the rosette flies into the bag, which wiggles.
local function flights(token: number)
	local card = _card
	if card == nil or token ~= _showToken then
		return
	end
	local function rosetteToBag()
		local rosette = _rosette
		if token ~= _showToken or rosette == nil or rosette.Image == "" then
			Hud.bagPop()
			return
		end
		Fx.fly(
			Fx.guiPoint(rosette),
			Hud.bagButton(),
			rosette.Image,
			1,
			W.CoinFlySeconds,
			Hud.bagPop
		)
	end
	if Hud.isHolding(PURSE_HOLDER) then
		Hud.revealPurse()
		Fx.fly(Fx.guiPoint(card), Hud.purseIcon(), nil, W.CoinFlyCount, W.CoinFlySeconds, function()
			Hud.releasePurse(PURSE_HOLDER)
			rosetteToBag()
		end)
	else
		rosetteToBag() -- the hold ran out while the card waited: the coins counted in already
	end
end

-- A first weigh-off's card turns to its second beat (decision 31): the player's standing, with a
-- pop and the PlaceTag sound. Nothing happens once the card has begun to leave or another shows.
local function turn(token: number)
	local card, current = _card, _current
	if card == nil or current == nil or token ~= _showToken or token == _leftToken then
		return
	end
	_beat, _beatAt = BEAT_TWO, os.clock()
	dress(card, formOf(current), current, BEAT_TWO)
	Fx.bump(_cardPop, TURN_PEAK)
	Sfx.play("PlaceTag")
	ClientState.setHook(card, Attr.CardBeat, BEAT_TWO)
end

-- The card leaves into the round marker (leave, its centre toward the marker's, PopScale to 0.2),
-- then hides; the marker appears on the first result, or pops. A full weigh-in that starts while the
-- card holds sends it off at once (the moment's banners take the same slot), and so does a stall or
-- satchel that opens over it (early). A first weigh-off's card sent off early, before its second
-- beat has had half its time, queues a resume at the queue's front (decision 31; first stays true,
-- so decision 25's wait holds it until the lock frees or the panel closes). A leave that queues no
-- resume has Hud name the marker for a newcomer.
local function leave(token: number, early: boolean?)
	local card = _card
	if card == nil or token ~= _showToken or token == _leftToken then
		return
	end
	_leftToken = token
	local current = _current
	local halfBeat = Tuning.CardFirstBeatSeconds / 2
	local resumes = early == true
		and current ~= nil
		and current.first
		and (_beat < BEAT_TWO or os.clock() - _beatAt < halfBeat)
	if current and resumes then
		local again = table.clone(current)
		again.resume = true
		again.showAt = os.clock()
		again.panelSince = nil
		table.insert(_queue, 1, again)
	end
	local layer = card.Parent
	local origin = if layer and layer:IsA("GuiBase2d") then layer.AbsolutePosition else Vector2.zero
	local centre = card.AbsolutePosition + card.AbsoluteSize / 2 - origin
	local target = Hud.markerIcon()
	local goal = if target
		then target.AbsolutePosition + target.AbsoluteSize / 2 - origin
		else centre
	card.AnchorPoint = CENTRE
	card.Position = UDim2.fromOffset(centre.X, centre.Y)
	Fx.tween(card, "leave", { Position = UDim2.fromOffset(goal.X, goal.Y) })
	if _cardPop then
		Fx.tween(_cardPop, "leave", { Scale = LEAVE_SCALE })
	end
	task.delay(Motion.LeaveSeconds, function()
		if token ~= _showToken then
			return
		end
		card.Visible = false
		card.AnchorPoint = _homeAnchor
		card.Position = _home
		if _cardPop then
			_cardPop.Scale = 1
		end
		ClientState.setHook(card, Attr.CardKind, "")
		ClientState.setHook(card, Attr.CardBeat, 0)
		_showing = false
		_current, _beat = nil, 0
		Hud.revealMarker()
		if not resumes then
			Hud.captionNext()
		end
		tryShow()
	end)
end

-- A result card slides in and holds: CardHoldSeconds, or a first weigh-off's two beats with the
-- turn between them (decision 31). A resume comes back on its second beat with the turn's sound,
-- without flights (they flew on the first beat) and without a new CardCount.
local function show(result: Result)
	local card = _card
	if card == nil then
		return
	end
	_showing = true
	_showToken += 1
	local token = _showToken
	local kind = formOf(result)
	local beat = if result.resume then BEAT_TWO else BEAT_ONE
	_current, _beat, _beatAt = result, beat, os.clock()
	dress(card, kind, result, beat)
	miniPodium(card, result)
	card.AnchorPoint = _homeAnchor
	card.Position = UDim2.new(UDim.new(SLIDE_FROM_X, 0), _home.Y)
	card.Visible = true
	Fx.tween(card, "settle", { Position = _home })
	Fx.popIn(_cardPop, POP_FROM)
	ClientState.setHook(card, Attr.CardBeat, beat)
	if result.resume then
		Sfx.play("PlaceTag")
		ClientState.setHook(card, Attr.CardKind, kind)
		task.delay(Motion.SettleSeconds + Tuning.CardFirstBeatSeconds, leave, token)
		return
	end
	Sfx.play(FORMS[kind].sound)
	_shownCount += 1
	ClientState.setHook(card, Attr.CardKind, kind)
	ClientState.setHook(card, Attr.CardCount, _shownCount)
	task.delay(Motion.SettleSeconds, flights, token)
	if result.first then
		local turnAt = Motion.SettleSeconds + Tuning.CardFirstBeatSeconds
		task.delay(turnAt, turn, token)
		task.delay(turnAt + Tuning.CardFirstBeatSeconds, leave, token)
	else
		task.delay(Motion.SettleSeconds + Tuning.CardHoldSeconds, leave, token)
	end
end

-- A card that cannot show: the coins counted in already (or count now), the bag still wiggles, the
-- tab dot is already set for a place (Notify), the marker still appears, and Hud names it for a
-- newcomer.
local function drop()
	Hud.releasePurse(PURSE_HOLDER)
	Hud.bagPop()
	Hud.revealMarker()
	Hud.captionNext()
end

-- The next result shows once its time came, no moment holds the lock, no notice is up and no panel
-- is open; a panel that stays open CardPanelWaitSeconds drops it, except a first weigh-off's result
-- (row 27, and its resume): that one waits for the panel however long (Game Master decision 25),
-- and a later result queues behind it.
function tryShow()
	local result = _queue[1]
	if _showing or result == nil then
		return
	end
	local now = os.clock()
	local notice = _notice
	if now < result.showAt or ClientState.busy() or (notice ~= nil and notice.Visible) then
		return -- its own timer, section Moment or the next second calls again
	end
	if ClientState.openPanelName() ~= nil then
		if result.first then
			return -- the contest's only introduction: section Panel calls again when it closes
		end
		local since = result.panelSince or now
		result.panelSince = since
		if now - since >= Tuning.CardPanelWaitSeconds then
			table.remove(_queue, 1)
			drop()
			tryShow()
		end
		return
	end
	table.remove(_queue, 1)
	show(result)
end

-- Rows 26-28 ----------------------------------------------------------------------------------------

-- ContestCeremony (row 26): the weigh-off whose rows 27 and 28 follow; its results show
-- ResultAtSeconds after this row.
function ContestCard.noteCeremony(endsAt: number)
	_ceremonyEndsAt = endsAt
	_ceremonyAt = os.clock()
	_firstPending = false
	record({ kind = "Ceremony", at = _ceremonyAt, endsAt = endsAt })
end

-- ContestFirstEntry (row 27): this profile's first weigh-off; its result follows.
function ContestCard.firstEntry()
	_firstPending = true
	record({ kind = "FirstEntry", at = os.clock(), endsAt = _ceremonyEndsAt })
end

-- ContestResult (row 28): place 1-3 (0 = thanks), coins, the entry's lbs and crop index. The Contest
-- purse holder is taken now: the grant's Coins change (with a boundary harvest's sale) arrives next.
function ContestCard.result(place: number, coins: number, lbs: number, cropIndex: number)
	local now = os.clock()
	record({
		kind = "Result",
		at = now,
		endsAt = _ceremonyEndsAt,
		place = place,
		coins = coins,
		lbs = lbs,
		cropIndex = cropIndex,
	})
	Hud.holdPurse(PURSE_HOLDER)
	local tied = now - _ceremonyAt <= CEREMONY_TIE_SECONDS
	local showAt = (if tied then _ceremonyAt else now) + Tuning.ResultAtSeconds
	table.insert(_queue, {
		place = place,
		coins = coins,
		lbs = lbs,
		cropIndex = cropIndex,
		first = _firstPending,
		endsAt = if tied then _ceremonyEndsAt else 0,
		showAt = showAt,
		panelSince = nil,
		resume = false,
	})
	_firstPending = false
	task.delay(math.max(0, showAt - now), tryShow)
end

-- The recorded calls, oldest first (a copy).
function ContestCard.calls(): { Call }
	return table.clone(_calls)
end

-- Whether a card is on screen (Notify holds its calm notice until the card has left).
function ContestCard.showing(): boolean
	return _showing
end

-- The place tag -------------------------------------------------------------------------------------

-- Ends a tag's drop and swing at once: full size, on its edge (a skip).
function ContestCard.settleTag(tag: BillboardGui)
	local motion = _tagMotion[tag]
	_tagMotion[tag] = nil
	for _, tween in if motion then motion.tweens else {} do
		tween:Cancel()
	end
	tag.Size = _tagSize
	tag.SizeOffset = _tagHome
end

-- A tween of the tag's motion, kept so a skip can stop it.
local function tagTween(tag: BillboardGui, info: TweenInfo, goals: { [string]: any }): Tween?
	local motion = _tagMotion[tag]
	if motion == nil or tag.Parent == nil then
		return nil
	end
	local tween = TweenService:Create(tag, info, goals)
	table.insert(motion.tweens, tween)
	tween:Play()
	return tween
end

-- The swing after the drop (handoff 3): SizeOffset.X 0, TAG_SWING, -TAG_SWING, 0, Sine InOut once,
-- over Motion.FloatSeconds in all.
local function swing(tag: BillboardGui, token: number)
	local function step(index: number)
		local motion = _tagMotion[tag]
		if motion == nil or motion.token ~= token or index > #SWING_STEPS then
			return
		end
		local goal = Vector2.new(_tagHome.X + SWING_STEPS[index], _tagHome.Y)
		local info = TweenInfo.new(
			Motion.FloatSeconds * SWING_SHARES[index],
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut
		)
		local tween = tagTween(tag, info, { SizeOffset = goal })
		if tween then
			tween.Completed:Once(function(state: Enum.PlaybackState)
				if state == Enum.PlaybackState.Completed then
					step(index + 1)
				end
			end)
		end
	end
	step(1)
end

-- The weigh-in's place tag at PlaceTagAtSeconds (A3): the medal with "{place} so far" for ranks 1-3,
-- else the entry ribbon with PlaceEntered. It drops in (settle) and swings once, with the PlaceTag
-- sound; instant (a skip) shows it at rest. The caller (WeighIn) destroys it with the moment.
function ContestCard.placeTag(rank: number, instant: boolean?): BillboardGui?
	local template = _tagTemplate
	local display = _display
	if template == nil or display == nil or rank < 1 then
		return nil
	end
	local tag = template:Clone()
	tag.Adornee = display
	local onPodium = rank <= PODIUM_PLACES
	local medal = ClientState.find(tag, "Medal", "GuiObject")
	if medal then
		medal.Visible = onPodium
		if onPodium then
			setMedal(medal, rank)
		end
	end
	local entry = ClientState.find(tag, "EntryIcon", "GuiObject")
	if entry then
		entry.Visible = not onPodium
	end
	setText(
		tag,
		"TagLabel",
		if onPodium
			then ClientState.copy("PlaceSoFar", { place = ClientState.copy("Place" .. rank) })
			else ClientState.copy("PlaceEntered")
	)
	tag.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
	if instant then
		ContestCard.settleTag(tag)
		return tag
	end
	_tagToken += 1
	local token = _tagToken
	_tagMotion[tag] = { token = token, tweens = {} }
	tag.Destroying:Once(function()
		_tagMotion[tag] = nil
	end)
	local size = _tagSize
	tag.Size = UDim2.new(
		size.X.Scale * TAG_POP_FROM,
		size.X.Offset * TAG_POP_FROM,
		size.Y.Scale * TAG_POP_FROM,
		size.Y.Offset * TAG_POP_FROM
	)
	tag.SizeOffset = Vector2.new(_tagHome.X, _tagHome.Y * TAG_FROM_SHARE)
	Sfx.play("PlaceTag")
	local settle = Fx.info("settle")
	tagTween(tag, settle, { Size = size })
	local fall = tagTween(tag, settle, { SizeOffset = _tagHome })
	if fall then
		fall.Completed:Once(function(state: Enum.PlaybackState)
			if state == Enum.PlaybackState.Completed then
				swing(tag, token)
			end
		end)
	end
	return tag
end

-- The tag's rank as WeighIn's LastPlaceTag hook counts it: 1-3, or 4 for the entry ribbon.
function ContestCard.tagKind(rank: number): number
	return if rank <= PODIUM_PLACES then rank else ENTRY_TAG
end

-- Loop and init -------------------------------------------------------------------------------------

-- Once per server second: a waiting card shows once the lock frees or a panel closes (or drops).
function ContestCard.onSecond()
	tryShow()
end

function ContestCard.init(momentGui: ScreenGui)
	local card = ClientState.find(momentGui, "ContestCard", "GuiObject")
	_card = card
	if card then
		_cardPop = ClientState.find(card, "PopScale", "UIScale")
		_home = card.Position
		_homeAnchor = card.AnchorPoint
		_rosette = ClientState.find(card, "Rosette", "ImageLabel")
		local mini = ClientState.find(card, "MiniPodium", "GuiObject")
		_mini = mini
		if mini then
			_miniHome = mini.Position
			_miniAnchor = mini.AnchorPoint
			mini.Visible = false
			local name = ClientState.find(
				ClientState.find(mini, "Place1", "GuiObject"),
				"NameLabel",
				"TextLabel"
			)
			if name then
				_nameColor = name.TextColor3
			end
		end
		card.Visible = false
		ClientState.setHook(card, Attr.CardKind, "")
		ClientState.setHook(card, Attr.CardCount, 0)
		ClientState.setHook(card, Attr.CardBeat, 0)
	end
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local tag =
		ClientState.find(ClientState.find(assets, "Ui", "Folder"), "PlaceTag", "BillboardGui")
	_tagTemplate = tag
	if tag then
		_tagHome = tag.SizeOffset
		_tagSize = tag.Size
	end
	_display = ClientState.mapPart({ "Hub", "WeighStage", "ScaleDisplay" })
	_notice = ClientState.find(momentGui, "NoticeCard", "GuiObject")
	ClientState.on(Section.Moment, function()
		if _showing and ClientState.momentRunning() then
			leave(_showToken, true) -- a full weigh-in began: its banners take this slot
		end
		tryShow()
	end)
	ClientState.on(Section.Panel, function()
		if _showing and ClientState.openPanelName() ~= nil then
			-- A panel opened over the card (MomentGui draws above SatchelGui and StallGui): the card
			-- leaves into the marker at once, so nothing contest-related stays beside the Treats tab's
			-- Robux prices (architecture-v2-drop2 Content Label) and no panel is covered.
			leave(_showToken, true)
		end
		tryShow()
	end)
end

return ContestCard
