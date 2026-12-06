--!strict
-- FairCardService: the Fair Card on the server (architecture-v2-drop5 A1, A2, A9, Scripts Detail
-- "FairCardService" and Data Flow; rebase 185 Scripts Detail and Data Flow; the Game Master's scope
-- of 2026-10-24, the core games). It is the one place a game's result becomes a punch, a pennant, a
-- best and a prize, and it owns what the card shows:
-- - the profile's fair.card, pennants and bests, written only by recordResult, in ONE
--   PlayerData.update;
-- - the ReplicatedStorage attributes FairOpen, FairDay, FairFeatured, FairPrize and FairPaused;
-- - the player attributes CardDay, CardHoles, CardPunched, CardPrizeDay, CardIntroDay,
--   Pennant_<gameId> (the highest tier held, 0-3) and Best_<gameId> (absent until a best exists);
-- - each GameSign's SignGui, cloned from ReplicatedStorage.Assets.Ui.SignGui_<gameId>, and today's
--   best on this server (memory only: forgotten at 00:00 UTC on the season clock and at a restart);
-- - the words of the Hub signpost's game boards (Board_Regatta, Board_Kite and, from Drop 5.1,
--   Board_Pull, whose two faces it turns on only while the pull is enabled);
-- - the card's Ui_Notify rows 31-34 (numbers only) and the card and pennant analytics;
-- - from Drop 5.1 (R; report 239 section 4.3), the gate rail's Pennants row: on each patch's
--   Gate.RibbonRail.RailBoard faces, its owner's flag and stars per enabled game, written only
--   while Balance.Fair.Drop51Open (a rail not re-laid yet is skipped).
-- The nest sign's CountLabel is each player's own count, so the client writes it on its local copy
-- (handoff 228b, question 7); this module never does.
--
-- The live switch (rebase 185, Protection, option D). isOpen() is true unless the server counts as
-- live, and a live server is open only once Balance.Fair.LiveEnabled is true. A server counts as
-- live when it is not Studio, or when it is Studio with the ServerStorage attribute DevSimulateLive
-- true (drill D25). While closed, recordResult records nothing, every SignGui is disabled and
-- FairOpen reads false; FairRoundService and the game services refuse their remotes.
--
-- The card (A1). Its day is the UTC day of the season clock (SeasonService.now, offset 0 live).
-- recordResult's one update, in seven steps:
-- 1. the card rolls to today (an older day's holes and mask go; prizeDay and introDay stay);
-- 2. the game's first clear of the day (FairRules.cleared) sets its bit and punches
--    FairRules.punchesFor holes (the featured game's FairCard.FeaturedPunches), capped at
--    FairCard.Holes, so a clear after the card is full ticks its game and adds no hole. A Guess
--    result punches only on its guess's own day (the profile's fair.guess.day), so a guess revealed
--    on a later day still pays its pennants and best, with no punch;
-- 3. a card holding Holes holes pays the day's prize (FairRules.prizeFor: coins, or seeds into
--    seeds) when prizeDay is not today, and sets prizeDay;
-- 4. every pennant tier the mark reaches (FairRules.tiersFor) that is new pays its
--    FairCard.PennantCoins once ever (the set entry "<gameId>_<tier>");
-- 5. the better best is kept (FairRules.betterBest; a best must be a whole number of 0 or more, and
--    any other value is left out with one warning);
-- 6. the game's extra runs (the guess's revealAt, the ducks' masks);
-- 7. the first punch sets introDay.
-- A card is full by FairRules.cardFull (Drop 5.1, report 239 section 3): its prize was paid today,
-- or it holds Holes holes (the two differ only on the release day, for a card filled at 3).
-- After it commits: the publisher (GardenService.publish, the one writer of Coins and Seeds_*,
-- handed in by Main), the Card*, Pennant_* and Best_* attributes, Ui_Notify (FairResult for a
-- Round game, its b the result's shown else its mark; FairPennant per new pennant, then the
-- owner's rail; FairPunch when holes were added, its d 1 only when this result paid the prize;
-- FairPrize when the prize was paid), today's best and its sign, and analytics (FairCleared on the
-- day's first clear,
-- FairPennant per pennant, FairCardFull with the prize; the coins as Gameplay sources with the SKUs
-- FairCard_<prizeId> and Pennant_<gameId>). When nothing can be recorded while the fair is open (a
-- profile that cannot be written), a Round game's FairResult is still sent, so its result card
-- shows the mark. The Card* attributes always describe today's card: a card from an older day
-- reads empty, and the profile rolls it at the next result.
--
-- The 1-s pass (Balance.Fair.PassSeconds) publishes the shared attributes on change; on a new day
-- it forgets today's bests and republishes each joined player's card, and on any change it rewrites
-- the signs: Enabled = FairOpen, ClearLabel (SignClear_<gameId>, or SignPaused during the finale's
-- pause), the featured badge (the featured game's sign, hidden while paused), the pennant marks
-- (SignMarkUnder for the regatta's deciseconds, SignMarkWithin for the guess's bands, and from Drop
-- 5.1 SignMarkLoad or SignMarkLoads for the pull's loads and MarkFeet for the kite's feet), the
-- racers' paces and TodayLabel (TodayBest with a DisplayName and FairRules.markText, or
-- TodayBestNone).
--
-- No require cycle: it requires PlayerData, PlayerSchema (types), Analytics, SeasonService (now
-- only) and FairRules; FairRoundService and the game services require it. Main runs init after
-- ContestService.init, wires setPublisher(GardenService.publish), calls onJoin after
-- SeasonService.onJoin and clear on leave. Studio only: dev(op, ...) answers DevHooks Fair (State;
-- Result <gameId> <mark> [best] for the one player present; Featured [t]). Analytics ignores the
-- custom names until Main's step adds them to Analytics.Custom.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local FairRules = require(ReplicatedStorage.Shared.FairRules)
local Analytics = require(script.Parent.Analytics)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)
local SeasonService = require(script.Parent.SeasonService)

type Profile = PlayerData.Profile
type FairCard = PlayerSchema.FairCard

-- A game's result, from its service: tier is the round's mark in the game's unit
-- (Content.FairGames unit: the regatta's finish in deciseconds, 0 for a DNF; the guess's band; the
-- ducks' days with all five home; Drop 5.1: the pull's heaviest load pulled the whole way, the
-- kite's feet), best the candidate best in the game's bestUnit (nil: none), shown what the result
-- card counts when it is not the tier (the pull's feet; a whole number of 0 or more, nil: the
-- tier), place the regatta's place (1-6), and extra runs inside the same update.
export type Result = {
	tier: number,
	best: number?,
	shown: number?,
	place: number?,
	extra: ((profile: Profile) -> ())?,
}

-- What recordResult did. recorded is false when nothing was written: the fair is closed, the game
-- is unknown or not enabled, the module has not started, the profile cannot be written, or the
-- update was refused (an extra that threw, say). Every other field describes the committed update.
export type Outcome = {
	recorded: boolean,
	gameIndex: number, -- the game's Content.FairGames index (0 for an unknown id)
	day: number, -- the card's day: today on the season clock
	cleared: boolean, -- the mark clears the game (FairRules.cleared)
	punched: boolean, -- this result was the game's first clear on today's card (its bit was set)
	holesAdded: number, -- holes it punched (0 when already punched today, or the card was full)
	holes: number, -- the card's holes after it
	full: boolean, -- the card is full after it (FairRules.cardFull)
	prizePaid: boolean, -- this result paid today's prize
	prizeIndex: number, -- the FairPrizes row paid (0 when none was paid)
	prizeCoins: number,
	prizeCropId: string?,
	prizeSeeds: number,
	tier: number, -- the pennant tier the mark reaches (0-3)
	newPennants: { number }, -- the tiers it newly won, lowest first
	pennantCoins: number, -- the coins they paid
	pennantTier: number, -- the highest pennant tier held in this game after it
	best: number?, -- the kept personal best after it (nil: none)
	newBest: boolean, -- it set a new personal best
	todayBest: boolean, -- it is this server's best of the day in this game (its sign shows it)
}

-- One GameSign board's clone and the labels this module writes (nil: the template has none).
type Sign = {
	index: number,
	gui: LayerCollector,
	clearLabel: TextLabel?,
	todayLabel: TextLabel?,
	racersLabel: TextLabel?,
	featured: GuiObject?,
	featuredLabel: TextLabel?,
	marks: { [number]: TextLabel }, -- Marks.Mark1..3, by pennant tier
}

-- The fair's shared state on the season clock, as last published.
type Shared = { open: boolean, day: number, featured: number, prize: number, paused: boolean }

-- Drop 5.1 (R): one game's pennant on a gate rail face, its flag and Star1..3 (absent ones nil).
type RailPennant = { flag: GuiObject?, stars: { [number]: GuiObject } }

-- One face of a patch's gate rail: its Pennants row and each game's pennant, by game index.
type RailFace = { pennants: GuiObject, games: { [number]: RailPennant } }

-- A Hub signpost board: its words, and the game whose row turns its faces on (nil: always on).
type SignpostBoard = { board: string, text: string, gameId: string? }

-- Today's best mark of one game on this server.
type TodayBest = { name: string, mark: number }

-- One coin source an update paid, in its order, with the balance after it.
type Earning = { amount: number, ending: number, sku: string }

-- What one update applied: built inside the mutator, used only once it commits.
type Applied = {
	card: FairCard,
	cleared: boolean,
	punched: boolean,
	holesAdded: number,
	prizePaid: boolean,
	prizeIndex: number,
	prizeCoins: number,
	prizeCropId: string?,
	prizeSeeds: number,
	tier: number,
	newPennants: { number },
	pennantCoins: number,
	pennantTier: number,
	best: number?,
	newBest: boolean,
	earnings: { Earning },
}

local Card = Balance.FairCard
local Attr = Content.Attributes
local Text = Content.Text
local Kinds = FairRules.Kinds

local IS_STUDIO = RunService:IsStudio()
local PENNANT_TIERS = 3 -- A2: three pennants per game (FairRules.configProblems checks the coins)
local PENNANT_FORMAT = "%s_%d" -- a pennant's set entry: "<gameId>_<tier>"
local DS_PER_SECOND = 10 -- the regatta's marks are whole deciseconds
local PERCENT = 100 -- a GuessBands share shown in percent
local WHOLE_EPSILON = 1e-9 -- a value this close to a whole number prints whole
local UNIT_DS = "ds"
local UNIT_BAND = "band"
local UNIT_LOADS = "loads" -- Drop 5.1: the pull's marks, its loads pulled the whole way
local UNIT_FT = "ft" -- Drop 5.1: the kite's marks, its height
local ONE_LOAD = 1 -- the pull's mark whose words are Text.SignMarkLoad
local LOWER = "lower"
local SIGN_TEMPLATE_PREFIX = "SignGui_" -- .. a FairGames id: the designer's template in Assets.Ui
local SIGN_CLEAR_PREFIX = "SignClear_" -- .. a FairGames id: the Text row of the game's clear
local SKU_PRIZE = "FairCard_" -- .. the FairPrizes id
local SKU_PENNANT = "Pennant_" -- .. the game id
-- The instance names this module looks up (every path is exact; none is a name search).
local NAME = table.freeze({
	Assets = "Assets",
	Ui = "Ui",
	Remotes = "Remotes",
	UiNotify = "Ui_Notify",
	SignGui = "SignGui",
	ClearLabel = "ClearLabel",
	TodayLabel = "TodayLabel",
	RacersLabel = "RacersLabel",
	Featured = "Featured",
	FeaturedLabel = "Label",
	Marks = "Marks",
	MarkPrefix = "Mark",
	Map = "Map",
	Hub = "Hub",
	Signpost = "Signpost",
	FrontGui = "FrontGui",
	BackGui = "BackGui",
	WordLabel = "WordLabel",
	Gate = "Gate",
	RibbonRail = "RibbonRail",
	RailBoard = "RailBoard",
	RailFront = "RailFront",
	RailBack = "RailBack",
	Pennants = "Pennants",
	PennantPrefix = "Pennant_", -- .. a FairGames id
	Flag = "Flag",
	StarPrefix = "Star", -- .. a pennant tier
})
-- The gate rail's faces (RailFront toward the fair path, RailBack into the patch).
local RAIL_FACES = table.freeze({ NAME.RailFront, NAME.RailBack })
-- The Hub signpost's game boards and their words. Board_Pull (Drop 5.1) names its game: its two
-- faces are Enabled only while the pull's row is enabled, and its words are written only then.
local SIGNPOST_BOARDS: { SignpostBoard } = table.freeze({
	table.freeze({ board = "Board_Regatta", text = Text.SignpostRegatta }),
	table.freeze({ board = "Board_Kite", text = Text.SignpostKite }),
	table.freeze({ board = "Board_Pull", text = Text.SignpostPull, gameId = "pull" }),
})
-- The Content.Messages ids this module sends.
local MESSAGE = table.freeze({
	FairPunch = "FairPunch",
	FairPrize = "FairPrize",
	FairPennant = "FairPennant",
	FairResult = "FairResult",
})
-- The Analytics.Custom names this module logs (Main's step adds them to Analytics).
local EVENT = table.freeze({
	FairCleared = "FairCleared",
	FairCardFull = "FairCardFull",
	FairPennant = "FairPennant",
})
local ECONOMY = table.freeze({
	Source = Enum.AnalyticsEconomyFlowType.Source,
	Gameplay = Enum.AnalyticsEconomyTransactionType.Gameplay,
})
local DEV = table.freeze({ State = "State", Result = "Result", Featured = "Featured" })

local FairCardService = {}

local _initialized = false
local _notifyRemote: RemoteEvent? = nil
local _publishProfile: (Player) -> () = function(_player: Player) end
local _shared: Shared? = nil -- as last published; nil before init
local _signs: { Sign } = {}
local _todayDay = -1 -- the day _todayBests is for
local _todayBests: { [number]: TodayBest } = {} -- game index -> today's best on this server
local _cards: { [Player]: FairCard } = {} -- each joined player's card as last loaded or committed
local _rails: { [number]: { RailFace } } = {} -- Drop 5.1 (R): each patch's rail faces, by index
local _patchWatch: { [Player]: RBXScriptConnection } = {} -- a joined player's PatchIndex watch
local _passAccumulator = 0
local _warned: { [string]: boolean } = {}

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("FairCardService: " .. message)
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
	end
end

local function setText(label: TextLabel?, text: string)
	if label and label.Text ~= text then
		label.Text = text
	end
end

local function setVisible(gui: GuiObject?, visible: boolean)
	if gui and gui.Visible ~= visible then
		gui.Visible = visible
	end
end

local function setEnabled(gui: LayerCollector, enabled: boolean)
	if gui.Enabled ~= enabled then
		gui.Enabled = enabled
	end
end

local function childLabel(parent: Instance?, name: string): TextLabel?
	local child = if parent then parent:FindFirstChild(name) else nil
	if child and child:IsA("TextLabel") then
		return child
	end
	return nil
end

local function isWhole(value: number): boolean
	return value == value and value % 1 == 0
end

-- A number in words: whole ("50"), else one decimal ("43.5").
local function numberWords(value: number): string
	local rounded = math.floor(value + 0.5)
	if math.abs(value - rounded) < WHOLE_EPSILON then
		return string.format("%d", rounded)
	end
	return string.format("%.1f", value)
end

-- A Text row by its key, or nil when Content has none (the SignClear_<gameId> rows).
local function textRow(key: string): string?
	local value = (Text :: any)[key]
	return if type(value) == "string" then value else nil
end

local function pennantId(gameId: string, tier: number): string
	return string.format(PENNANT_FORMAT, gameId, tier)
end

-- The highest pennant tier held in gameId (0-3).
local function pennantTierOf(pennants: { [string]: boolean }, gameId: string): number
	local held = 0
	for tier = 1, PENNANT_TIERS do
		if pennants[pennantId(gameId, tier)] then
			held = tier
		end
	end
	return held
end

local function notify(
	player: Player,
	messageId: string,
	a: number?,
	b: number?,
	c: number?,
	d: number?
)
	local remote = _notifyRemote
	local messageIndex = Content.MessageIndex[messageId]
	if remote == nil or messageIndex == nil or player.Parent ~= Players then
		return
	end
	remote:FireClient(player, messageIndex, a, b, c, d)
end

-- The live switch ---------------------------------------------------------------------------------

-- Live: not Studio, or Studio with ServerStorage DevSimulateLive true (drill D25).
local function countsAsLive(): boolean
	return not IS_STUDIO or ServerStorage:GetAttribute(Attr.DevSimulateLive) == true
end

-- Whether the fair's games are open: on any server that does not count as live, and on a live one
-- only once Balance.Fair.LiveEnabled is true.
function FairCardService.isOpen(): boolean
	return Balance.Fair.LiveEnabled == true or not countsAsLive()
end

-- The clock -------------------------------------------------------------------------------------

-- The season clock (os.time() live; Studio's dev clock in the drills).
function FairCardService.now(): number
	return SeasonService.now()
end

-- The card's day: the UTC day of the season clock.
function FairCardService.today(): number
	return FairRules.dayOf(SeasonService.now())
end

-- True during the finale's pause: no round or guess starts (a running round still finishes).
function FairCardService.isPaused(): boolean
	return FairRules.pausedAt(SeasonService.now())
end

-- The featured game (a Content.FairGames index; 0 when no game is enabled).
function FairCardService.featured(): number
	return FairRules.featuredAt(SeasonService.now())
end

-- The player's card -----------------------------------------------------------------------------

-- The Card* attributes for today: a card from an older day reads empty.
local function publishCard(player: Player, card: FairCard, today: number)
	local current = card.day == today
	setAttr(player, Attr.CardDay, today)
	setAttr(player, Attr.CardHoles, if current then card.holes else 0)
	setAttr(player, Attr.CardPunched, if current then card.punched else 0)
	setAttr(player, Attr.CardPrizeDay, card.prizeDay)
	setAttr(player, Attr.CardIntroDay, card.introDay)
end

-- The pennant and best attributes of every enabled game, from a profile.
local function publishMarks(player: Player, profile: Profile)
	for _, fairGame in Content.FairGames do
		if fairGame.enabled then
			setAttr(
				player,
				Attr.PennantPrefix .. fairGame.id,
				pennantTierOf(profile.pennants, fairGame.id)
			)
			setAttr(player, Attr.BestPrefix .. fairGame.id, profile.bests[fairGame.id])
		end
	end
end

-- The signs -----------------------------------------------------------------------------------------

-- A pennant tier's mark in a sign's words: the regatta's "under 50 s" (a finish of the mark's
-- deciseconds or less), the guess's "within 10%" (its band's share), the pull's "1 pumpkin" or
-- "2 pumpkins" and the kite's "200 ft" (Drop 5.1); nil for a unit the signs do not word, whose
-- template text stands.
local function markWords(index: number, tier: number): string?
	local fairGame = Content.FairGames[index]
	local mark = if fairGame then fairGame.marks[tier] else nil
	if fairGame == nil or mark == nil then
		return nil
	end
	if fairGame.unit == UNIT_DS and fairGame.better == LOWER then
		local seconds = (mark + 1) / DS_PER_SECOND
		return string.format(
			Text.SignMarkUnder,
			string.format(Text.MarkSeconds, numberWords(seconds))
		)
	elseif fairGame.unit == UNIT_BAND then
		local band = Content.GuessBands[mark]
		if band == nil then
			return nil
		end
		return string.format(Text.SignMarkWithin, numberWords(band.share * PERCENT))
	elseif fairGame.unit == UNIT_LOADS then
		if mark == ONE_LOAD then
			return Text.SignMarkLoad
		end
		return string.format(Text.SignMarkLoads, numberWords(mark))
	elseif fairGame.unit == UNIT_FT then
		return string.format(Text.MarkFeet, numberWords(mark))
	end
	return nil
end

local function writeToday(sign: Sign)
	local label = sign.todayLabel
	if label == nil then
		return
	end
	local best = _todayBests[sign.index]
	if best then
		setText(
			label,
			string.format(Text.TodayBest, best.name, FairRules.markText(sign.index, best.mark))
		)
	else
		setText(label, Text.TodayBestNone)
	end
end

local function writeSign(sign: Sign, shared: Shared)
	local fairGame = Content.FairGames[sign.index]
	setEnabled(sign.gui, shared.open)
	local clear = if shared.paused
		then Text.SignPaused
		else textRow(SIGN_CLEAR_PREFIX .. fairGame.id)
	if clear then
		setText(sign.clearLabel, clear)
	end
	setVisible(sign.featured, shared.featured == sign.index and not shared.paused)
	setText(sign.featuredLabel, Text.SignFeatured)
	setText(sign.racersLabel, Text.SignRacers)
	for tier, label in sign.marks do
		local words = markWords(sign.index, tier)
		if words then
			setText(label, words)
		end
	end
	writeToday(sign)
end

local function writeTodayOf(index: number)
	for _, sign in _signs do
		if sign.index == index then
			writeToday(sign)
		end
	end
end

-- Today's bests belong to day; a new day forgets them and clears the signs' lines.
local function rollToday(day: number)
	if day == _todayDay then
		return
	end
	_todayDay = day
	table.clear(_todayBests)
	for _, sign in _signs do
		writeToday(sign)
	end
end

-- A round's mark as this server's best of the day in its game, when it beats the one standing (a
-- tie keeps the first). Games whose sign shows no mark (the ducks) keep none.
local function noteTodayBest(player: Player, index: number, mark: number, today: number): boolean
	rollToday(today)
	if FairRules.markText(index, mark) == "" then
		return false
	end
	local standing = _todayBests[index]
	if standing ~= nil and not FairRules.isNewBest(index, standing.mark, mark) then
		return false
	end
	_todayBests[index] = { name = player.DisplayName, mark = mark }
	writeTodayOf(index)
	return true
end

-- One GameSign's record from its clone: the labels the templates name (absent ones stay nil).
local function signOf(index: number, gui: LayerCollector): Sign
	local featured = gui:FindFirstChild(NAME.Featured)
	local featuredGui = if featured and featured:IsA("GuiObject") then featured else nil
	local marksFrame = gui:FindFirstChild(NAME.Marks)
	local marks: { [number]: TextLabel } = {}
	for tier = 1, PENNANT_TIERS do
		local label = childLabel(marksFrame, NAME.MarkPrefix .. tostring(tier))
		if label then
			marks[tier] = label
		end
	end
	return {
		index = index,
		gui = gui,
		clearLabel = childLabel(gui, NAME.ClearLabel),
		todayLabel = childLabel(gui, NAME.TodayLabel),
		racersLabel = childLabel(gui, NAME.RacersLabel),
		featured = featuredGui,
		featuredLabel = childLabel(featuredGui, NAME.FeaturedLabel),
		marks = marks,
	}
end

-- Every GameSign of an enabled game gets its SignGui: the template SignGui_<gameId> cloned as
-- SignGui, written, Enabled = FairOpen, then parented (an existing SignGui is reused). A sign of a
-- cut game stays dark; a sign without a template is skipped with one warning.
local function resolveSigns(shared: Shared)
	local assets = ReplicatedStorage:FindFirstChild(NAME.Assets)
	local ui = if assets then assets:FindFirstChild(NAME.Ui) else nil
	for _, instance in CollectionService:GetTagged(Content.Tags.GameSign) do
		local gameId = instance:GetAttribute(Attr.GameId)
		local index = if type(gameId) == "string" then FairRules.gameIndex(gameId) else 0
		if index == 0 or not instance:IsA("BasePart") or not instance:IsDescendantOf(workspace) then
			warnOnce(
				"sign " .. instance:GetFullName(),
				instance:GetFullName() .. " is not a usable GameSign (a world part with a GameId)"
			)
			continue
		end
		if not FairRules.isEnabled(index) then
			continue
		end
		local templateName = SIGN_TEMPLATE_PREFIX .. Content.FairGames[index].id
		local existing = instance:FindFirstChild(NAME.SignGui)
		if existing and existing:IsA("LayerCollector") then
			local sign = signOf(index, existing)
			table.insert(_signs, sign)
			writeSign(sign, shared)
			continue
		end
		local template = if ui then ui:FindFirstChild(templateName) else nil
		if template == nil then
			warnOnce("template " .. templateName, "Assets.Ui." .. templateName .. " is missing")
			continue
		end
		local clone = template:Clone()
		if not clone:IsA("LayerCollector") then
			clone:Destroy()
			warnOnce("template " .. templateName, "Assets.Ui." .. templateName .. " is not a GUI")
			continue
		end
		clone.Name = NAME.SignGui
		local sign = signOf(index, clone)
		table.insert(_signs, sign)
		writeSign(sign, shared)
		clone.Parent = instance
	end
end

-- The signpost's game boards: each face's WordLabel, quietly skipped while a board is not there. A
-- board that names its game (Board_Pull) has each face Enabled only while that game is enabled, and
-- its words are written only then.
local function writeSignposts()
	local map = workspace:FindFirstChild(NAME.Map)
	local hub = if map then map:FindFirstChild(NAME.Hub) else nil
	local signpost = if hub then hub:FindFirstChild(NAME.Signpost) else nil
	if signpost == nil then
		return
	end
	for _, row in SIGNPOST_BOARDS do
		local board = signpost:FindFirstChild(row.board)
		local gameId = row.gameId
		local enabled = gameId == nil or FairRules.isEnabled(FairRules.gameIndex(gameId))
		for _, face in { NAME.FrontGui, NAME.BackGui } do
			local gui = if board then board:FindFirstChild(face) else nil
			if gameId ~= nil and gui and gui:IsA("LayerCollector") then
				setEnabled(gui, enabled)
			end
			if enabled then
				setText(childLabel(gui, NAME.WordLabel), row.text)
			end
		end
	end
end

-- The gate rail (Drop 5.1, R) -------------------------------------------------------------------

-- A game's pennant on a rail face: Pennant_<gameId> with its Flag and Star1..3.
local function railPennantOf(pennants: Instance, gameId: string): RailPennant?
	local frame = pennants:FindFirstChild(NAME.PennantPrefix .. gameId)
	if frame == nil then
		return nil
	end
	local flag = frame:FindFirstChild(NAME.Flag)
	local stars: { [number]: GuiObject } = {}
	for tier = 1, PENNANT_TIERS do
		local star = frame:FindFirstChild(NAME.StarPrefix .. tostring(tier))
		if star and star:IsA("GuiObject") then
			stars[tier] = star
		end
	end
	return { flag = if flag and flag:IsA("GuiObject") then flag else nil, stars = stars }
end

-- Every patch's re-laid rail faces, by exact path: the Model tagged Patch with its PatchIndex, then
-- Gate.RibbonRail.RailBoard.<RailFront | RailBack>.Pennants. A rail not re-laid yet is left out.
local function resolveRails()
	for _, instance in CollectionService:GetTagged(Content.Tags.Patch) do
		local patchIndex = instance:GetAttribute(Attr.PatchIndex)
		local gate = instance:FindFirstChild(NAME.Gate)
		local rail = if gate then gate:FindFirstChild(NAME.RibbonRail) else nil
		local board = if rail then rail:FindFirstChild(NAME.RailBoard) else nil
		if typeof(patchIndex) == "number" and instance:IsA("Model") and board then
			local faces: { RailFace } = {}
			for _, faceName in RAIL_FACES do
				local gui = board:FindFirstChild(faceName)
				local pennants = if gui then gui:FindFirstChild(NAME.Pennants) else nil
				if gui and gui:IsA("SurfaceGui") and pennants and pennants:IsA("GuiObject") then
					local games: { [number]: RailPennant } = {}
					for index, fairGame in Content.FairGames do
						local pennant = railPennantOf(pennants, fairGame.id)
						if pennant then
							games[index] = pennant
						end
					end
					table.insert(faces, { pennants = pennants, games = games })
				end
			end
			if #faces > 0 then
				_rails[patchIndex] = faces
			end
		end
	end
end

-- The rail of patch patchIndex: the Pennants row shows, and each enabled game's flag shows from
-- its first pennant with a star per tier held in profile; with no profile, every flag and star
-- hides (a free patch). Nothing at all while Drop 5.1 is dark (the row stays hidden, unwritten).
local function writeRail(patchIndex: number, profile: Profile?)
	local faces = _rails[patchIndex]
	if faces == nil or not Balance.Fair.Drop51Open then
		return
	end
	for _, face in faces do
		setVisible(face.pennants, true)
		for index, pennant in face.games do
			local fairGame = Content.FairGames[index]
			local tier = if profile and fairGame.enabled
				then pennantTierOf(profile.pennants, fairGame.id)
				else 0
			setVisible(pennant.flag, tier >= 1)
			for starTier, star in pennant.stars do
				setVisible(star, starTier <= tier)
			end
		end
	end
end

-- The rail of the patch the player holds now (PatchIndex > 0), from its loaded profile.
local function writeOwnRail(player: Player)
	local patchIndex = player:GetAttribute(Attr.PatchIndex)
	if
		not Balance.Fair.Drop51Open -- review 244 #4: dark, no profile read at all
		or typeof(patchIndex) ~= "number"
		or patchIndex < 1
		or _rails[patchIndex] == nil
		or player.Parent ~= Players
	then
		return
	end
	writeRail(patchIndex, PlayerData.get(player))
end

-- The shared state ----------------------------------------------------------------------------------

local function sharedAt(t: number): Shared
	local day = FairRules.dayOf(t)
	return {
		open = FairCardService.isOpen(),
		day = day,
		featured = FairRules.featuredAt(t),
		prize = FairRules.prizeIndexFor(day),
		paused = FairRules.pausedAt(t),
	}
end

-- FairOpen last, so a client that reacts to it reads the rest already.
local function publishShared(shared: Shared)
	setAttr(ReplicatedStorage, Attr.FairDay, shared.day)
	setAttr(ReplicatedStorage, Attr.FairFeatured, shared.featured)
	setAttr(ReplicatedStorage, Attr.FairPrize, shared.prize)
	setAttr(ReplicatedStorage, Attr.FairPaused, shared.paused)
	setAttr(ReplicatedStorage, Attr.FairOpen, shared.open)
end

-- The 1-s pass: the shared attributes; on a new day, today's bests and every joined player's card;
-- on any change, the signs.
local function pass()
	local shared = sharedAt(SeasonService.now())
	local previous = _shared
	_shared = shared
	publishShared(shared)
	local newDay = previous == nil or previous.day ~= shared.day
	if newDay then
		rollToday(shared.day)
		for player, card in _cards do
			if player.Parent == Players then
				publishCard(player, card, shared.day)
			end
		end
	end
	if
		newDay
		or previous == nil
		or previous.open ~= shared.open
		or previous.featured ~= shared.featured
		or previous.paused ~= shared.paused
	then
		for _, sign in _signs do
			writeSign(sign, shared)
		end
	end
end

local function onHeartbeat(dt: number)
	_passAccumulator += dt
	if _passAccumulator < Balance.Fair.PassSeconds then
		return
	end
	_passAccumulator = 0
	pass()
end

-- The result --------------------------------------------------------------------------------------

-- The round's mark, or 0 (clears nothing) for a value that is not a finite number.
local function markOf(gameId: string, value: unknown): number
	if typeof(value) == "number" and value == value and math.abs(value) ~= math.huge then
		return value
	end
	warnOnce("mark " .. gameId, gameId .. ": a result's tier must be a finite number; 0 used")
	return 0
end

-- The candidate best, or nil (left out with one warning) unless it is a whole number of 0 or more.
local function bestOf(gameId: string, value: unknown): number?
	if value == nil then
		return nil
	end
	if typeof(value) == "number" and isWhole(value) and value >= 0 and value ~= math.huge then
		return value
	end
	warnOnce("best " .. gameId, gameId .. ": a best must be a whole number of 0 or more; left out")
	return nil
end

-- What the result card counts (Drop 5.1: the pull's feet), or nil (left out with one warning)
-- unless it is a whole number of 0 or more; nil then means the mark.
local function shownOf(gameId: string, value: unknown): number?
	if value == nil then
		return nil
	end
	if typeof(value) == "number" and isWhole(value) and value >= 0 and value ~= math.huge then
		return value
	end
	warnOnce("shown " .. gameId, gameId .. ": a shown mark must be a whole number of 0 or more")
	return nil
end

-- The place, or 0 unless it is a whole number of 1 or more.
local function placeOf(value: unknown): number
	if typeof(value) == "number" and isWhole(value) and value >= 1 and value ~= math.huge then
		return value
	end
	return 0
end

-- The seven steps, inside the update (never yields, touches no Instance; PlayerData runs it once).
local function applyResult(
	draft: Profile,
	index: number,
	mark: number,
	best: number?,
	extra: ((Profile) -> ())?,
	today: number,
	featured: number
): Applied
	local fairGame = Content.FairGames[index]
	local gameId = fairGame.id
	local earnings: { Earning } = {}

	-- 1. The card is today's.
	local card = draft.fair.card
	if card.day ~= today then
		card.day = today
		card.holes = 0
		card.punched = 0
	end

	-- 2. The day's first clear punches (a Guess only on its guess's own day), capped at Holes.
	local cleared = FairRules.cleared(index, mark)
	local punchable = fairGame.kind ~= Kinds.Guess or draft.fair.guess.day == today
	local punched = false
	local holesAdded = 0
	if cleared and punchable and not FairRules.isPunched(card.punched, index) then
		punched = true
		card.punched = bit32.bor(card.punched, FairRules.gameBit(index))
		holesAdded =
			math.min(FairRules.punchesFor(index, featured), math.max(0, Card.Holes - card.holes))
		card.holes += holesAdded
	end

	-- 3. A full card pays the day's prize once.
	local prizePaid = false
	local prizeIndex = 0
	local prizeCoins = 0
	local prizeCropId: string? = nil
	local prizeSeeds = 0
	if card.holes >= Card.Holes and card.prizeDay ~= today then
		local prize, cropId, seeds, coins = FairRules.prizeFor(today)
		card.prizeDay = today
		prizePaid = true
		prizeIndex = FairRules.prizeIndexFor(today)
		if prize and coins > 0 then
			draft.coins += coins
			prizeCoins = coins
			table.insert(
				earnings,
				{ amount = coins, ending = draft.coins, sku = SKU_PRIZE .. prize.id }
			)
		end
		if cropId and seeds > 0 then
			draft.seeds[cropId] = (draft.seeds[cropId] or 0) + seeds
			prizeCropId = cropId
			prizeSeeds = seeds
		end
	end

	-- 4. Each pennant the mark reaches pays once ever.
	local tier = FairRules.tiersFor(index, mark)
	local newPennants: { number } = {}
	local pennantCoins = 0
	for pennantTier = 1, tier do
		local id = pennantId(gameId, pennantTier)
		if not draft.pennants[id] then
			draft.pennants[id] = true
			local coins = Card.PennantCoins[pennantTier] or 0
			draft.coins += coins
			pennantCoins += coins
			table.insert(newPennants, pennantTier)
			if coins > 0 then
				table.insert(
					earnings,
					{ amount = coins, ending = draft.coins, sku = SKU_PENNANT .. gameId }
				)
			end
		end
	end

	-- 5. The better best is kept. betterBest is nil only when there is neither a kept nor a new
	-- best, so the slot is already empty and no nil is written into the whole-number map.
	local kept = draft.bests[gameId]
	local newBest = FairRules.isNewBest(index, kept, best)
	local better = FairRules.betterBest(index, kept, best)
	if better ~= nil then
		draft.bests[gameId] = better
	end

	-- 6. The game's own fields.
	if extra then
		extra(draft)
	end

	-- 7. The first punch introduces the card.
	local committedCard = draft.fair.card
	if punched and committedCard.introDay == 0 then
		committedCard.introDay = today
	end

	return {
		card = table.clone(committedCard),
		cleared = cleared,
		punched = punched,
		holesAdded = holesAdded,
		prizePaid = prizePaid,
		prizeIndex = prizeIndex,
		prizeCoins = prizeCoins,
		prizeCropId = prizeCropId,
		prizeSeeds = prizeSeeds,
		tier = tier,
		newPennants = newPennants,
		pennantCoins = pennantCoins,
		pennantTier = pennantTierOf(draft.pennants, gameId),
		best = draft.bests[gameId],
		newBest = newBest,
		earnings = earnings,
	}
end

-- After the update committed: the publisher, the attributes, the notices, today's best, analytics.
local function announce(
	player: Player,
	index: number,
	shown: number,
	best: number?,
	place: number,
	done: Applied,
	today: number
): boolean
	local fairGame = Content.FairGames[index]
	if done.prizeCoins > 0 or done.prizeSeeds > 0 or done.pennantCoins > 0 then
		_publishProfile(player)
	end
	publishCard(player, done.card, today)
	setAttr(player, Attr.PennantPrefix .. fairGame.id, done.pennantTier)
	setAttr(player, Attr.BestPrefix .. fairGame.id, done.best)

	if fairGame.kind == Kinds.Round then
		notify(player, MESSAGE.FairResult, index, shown, if done.newBest then 1 else 0, place)
	end
	for _, tier in done.newPennants do
		notify(player, MESSAGE.FairPennant, index, tier, Card.PennantCoins[tier] or 0)
	end
	if #done.newPennants > 0 then
		-- after the pennant rows, so the owner's client hides the new flag before it shows (S5)
		local wrote, err = pcall(writeOwnRail, player)
		if not wrote then
			warnOnce("rail", "the gate rail's pennants failed: " .. tostring(err))
		end
	end
	if done.holesAdded > 0 then
		-- row 31's d: 1 only when this punch filled the card and paid its prize (report 239 3.4)
		local full = if done.prizePaid then 1 else 0
		notify(player, MESSAGE.FairPunch, index, done.card.holes, done.holesAdded, full)
	end
	if done.prizePaid then
		local cropIndex = if done.prizeCropId then Content.CropIndex[done.prizeCropId] or 0 else 0
		notify(
			player,
			MESSAGE.FairPrize,
			done.prizeIndex,
			done.prizeCoins,
			cropIndex,
			done.prizeSeeds
		)
	end

	local todayBest = if best ~= nil then noteTodayBest(player, index, best, today) else false

	if done.punched then
		Analytics.custom(player, EVENT.FairCleared, index)
	end
	for _, tier in done.newPennants do
		Analytics.custom(player, EVENT.FairPennant, tier)
	end
	if done.prizePaid then
		Analytics.custom(player, EVENT.FairCardFull)
	end
	for _, earning in done.earnings do
		Analytics.coins(
			player,
			ECONOMY.Source,
			earning.amount,
			earning.ending,
			ECONOMY.Gameplay,
			earning.sku
		)
	end
	return todayBest
end

local function emptyOutcome(index: number, today: number): Outcome
	return {
		recorded = false,
		gameIndex = index,
		day = today,
		cleared = false,
		punched = false,
		holesAdded = 0,
		holes = 0,
		full = false,
		prizePaid = false,
		prizeIndex = 0,
		prizeCoins = 0,
		prizeCropId = nil,
		prizeSeeds = 0,
		tier = 0,
		newPennants = {},
		pennantCoins = 0,
		pennantTier = 0,
		best = nil,
		newBest = false,
		todayBest = false,
	}
end

-- A game's result (the contract with RegattaService, GuessService and DucklingService): ONE
-- PlayerData.update in the seven steps, then the announcements. Never yields. Nothing is recorded
-- while closed, for an unknown or cut game, or for a profile that cannot be written.
function FairCardService.recordResult(player: Player, gameId: string, result: Result): Outcome
	local t = SeasonService.now()
	local today = FairRules.dayOf(t)
	local index = if type(gameId) == "string" then FairRules.gameIndex(gameId) else 0
	local outcome = emptyOutcome(index, today)
	if
		not _initialized
		or index == 0
		or not FairRules.isEnabled(index)
		or type(result) ~= "table"
		or not FairCardService.isOpen()
	then
		return outcome
	end
	local mark = markOf(gameId, result.tier)
	local best = bestOf(gameId, result.best)
	local shown = shownOf(gameId, result.shown) or mark
	local extra = result.extra
	local featured = FairRules.featuredAt(t)
	local applied: Applied? = nil
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = applyResult(draft, index, mark, best, extra, today, featured)
	end)
	local done = applied
	if not ok or done == nil then
		-- Nothing was recorded (a profile that cannot be written, a refused update): a Round game's
		-- result card still shows the mark (or what it counts), with no best and no punch.
		if Content.FairGames[index].kind == Kinds.Round then
			notify(player, MESSAGE.FairResult, index, shown, 0, placeOf(result.place))
		end
		return outcome
	end
	_cards[player] = done.card
	local todayBest = announce(player, index, shown, best, placeOf(result.place), done, today)
	outcome.recorded = true
	outcome.cleared = done.cleared
	outcome.punched = done.punched
	outcome.holesAdded = done.holesAdded
	outcome.holes = done.card.holes
	outcome.full = FairRules.cardFull(done.card.holes, done.card.prizeDay, today)
	outcome.prizePaid = done.prizePaid
	outcome.prizeIndex = done.prizeIndex
	outcome.prizeCoins = done.prizeCoins
	outcome.prizeCropId = done.prizeCropId
	outcome.prizeSeeds = done.prizeSeeds
	outcome.tier = done.tier
	outcome.newPennants = done.newPennants
	outcome.pennantCoins = done.pennantCoins
	outcome.pennantTier = done.pennantTier
	outcome.best = done.best
	outcome.newBest = done.newBest
	outcome.todayBest = todayBest
	return outcome
end

-- Join and leave ----------------------------------------------------------------------------------

-- Join (Main, after SeasonService.onJoin): the card, pennant and best attributes from the loaded
-- profile; a read-only session shows its saved card and never writes. From Drop 5.1 the player's
-- gate rail is written too, now when PatchIndex names a patch and again whenever it changes (a
-- player waiting for a patch).
function FairCardService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return
	end
	local card = table.clone(profile.fair.card)
	_cards[player] = card
	publishCard(player, card, FairCardService.today())
	publishMarks(player, profile)
	if Balance.Fair.Drop51Open and _patchWatch[player] == nil then
		_patchWatch[player] = player:GetAttributeChangedSignal(Attr.PatchIndex):Connect(function()
			writeOwnRail(player)
		end)
	end
	writeOwnRail(player)
end

-- Leave (leaveFair runs before GardenService.clear, so PatchIndex still names the patch): the
-- player's rail goes blank, the PatchIndex watch ends and the card cache goes. Today's bests keep a
-- leaver's mark (it was this server's best).
function FairCardService.clear(player: Player)
	local watch = _patchWatch[player]
	if watch then
		watch:Disconnect()
		_patchWatch[player] = nil
	end
	local patchIndex = player:GetAttribute(Attr.PatchIndex)
	if typeof(patchIndex) == "number" and patchIndex >= 1 then
		writeRail(patchIndex, nil)
	end
	_cards[player] = nil
end

-- Main hands in GardenService.publish (the one writer of Coins and Seeds_*) after both init.
function FairCardService.setPublisher(publish: (Player) -> ())
	_publishProfile = publish
end

-- Studio ----------------------------------------------------------------------------------------

local function soloPlayer(): Player?
	local players = Players:GetPlayers()
	return if #players == 1 then players[1] else nil
end

local function devState(): string
	local players = {}
	for player, card in _cards do
		local profile = PlayerData.get(player)
		players[player.Name] = {
			card = card,
			pennants = if profile then profile.pennants else {},
			bests = if profile then profile.bests else {},
		}
	end
	local bests = {}
	for index, best in _todayBests do
		bests[Content.FairGames[index].id] = best
	end
	local signs = {}
	for _, sign in _signs do
		table.insert(signs, {
			game = Content.FairGames[sign.index].id,
			path = sign.gui:GetFullName(),
			enabled = sign.gui.Enabled,
		})
	end
	return HttpService:JSONEncode({
		open = FairCardService.isOpen(),
		live = countsAsLive(),
		liveEnabled = Balance.Fair.LiveEnabled,
		now = SeasonService.now(),
		shared = _shared,
		todayDay = _todayDay,
		todayBests = bests,
		signs = signs,
		players = players,
	})
end

-- Result <gameId> <mark> [best] for the one player present: recordResult with tier = mark and best
-- = the given best, else the mark when the game's unit is its best's (the regatta, the ducks).
local function devResult(gameId: unknown, mark: unknown, best: unknown): string
	local player = soloPlayer()
	if player == nil then
		return "needs exactly one player"
	end
	local index = if type(gameId) == "string" then FairRules.gameIndex(gameId) else 0
	if index == 0 or typeof(mark) ~= "number" then
		return "bad arguments"
	end
	local fairGame = Content.FairGames[index]
	local markValue = mark :: number
	local bestValue: number? = nil
	if typeof(best) == "number" then
		bestValue = best :: number
	elseif fairGame.unit == fairGame.bestUnit then
		bestValue = markValue
	end
	local outcome =
		FairCardService.recordResult(player, fairGame.id, { tier = markValue, best = bestValue })
	return HttpService:JSONEncode(outcome)
end

-- Featured [t]: the featured game, the pause, the day's game and the prize at t (default now).
local function devFeatured(at: unknown): string
	local t = if typeof(at) == "number" then at :: number else SeasonService.now()
	local day = FairRules.dayOf(t)
	local featured = FairRules.featuredAt(t)
	local featuredGame = Content.FairGames[featured]
	return HttpService:JSONEncode({
		t = t,
		day = day,
		featured = featured,
		featuredId = if featuredGame then featuredGame.id else "",
		paused = FairRules.pausedAt(t),
		dayGame = FairRules.dayGameAt(t) or 0,
		prize = FairRules.prizeIndexFor(day),
	})
end

-- Studio only; only Main's DevHooks reaches it.
function FairCardService.dev(op: string, first: unknown, second: unknown, third: unknown): string
	if not RunService:IsStudio() then
		error("FairCardService.dev is Studio only")
	end
	if op == DEV.State then
		return devState()
	elseif op == DEV.Result then
		return devResult(first, second, third)
	elseif op == DEV.Featured then
		return devFeatured(first)
	end
	return "unknown op"
end

-- Init ----------------------------------------------------------------------------------------------

local function checkConfig()
	local problems = FairRules.configProblems()
	assert(
		#problems == 0,
		"FairCardService: the fair's rows disagree: " .. table.concat(problems, "; ")
	)
	for _, messageId in MESSAGE do
		assert(
			Content.MessageIndex[messageId] ~= nil,
			"FairCardService: Content.Messages has no " .. messageId
		)
	end
	for _, fairGame in Content.FairGames do
		if fairGame.enabled then
			assert(
				textRow(SIGN_CLEAR_PREFIX .. fairGame.id) ~= nil,
				"FairCardService: Content.Text has no " .. SIGN_CLEAR_PREFIX .. fairGame.id
			)
		end
	end
	if Balance.Fair.Drop51Open then
		-- the pull's and the kite's words, needed only while 5.1 is open (review 244 #2)
		for _, key in { "SignpostPull", "SignMarkLoad", "SignMarkLoads", "MarkFeet" } do
			assert(textRow(key) ~= nil, "FairCardService: Content.Text has no " .. key)
		end
	end
	assert(Balance.Fair.PassSeconds > 0, "FairCardService: Fair.PassSeconds must be above 0")
end

local function resolveNotify(): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild(NAME.Remotes)
	local remote = if folder then folder:FindFirstChild(NAME.UiNotify) else nil
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("FairCardService: ReplicatedStorage.Remotes." .. NAME.UiNotify .. " is missing")
end

-- Checks the config, finds Ui_Notify, publishes the shared attributes, clones and writes the signs,
-- writes the signpost's boards, finds the gate rails (each blank until its owner joins; nothing
-- while Drop 5.1 is dark), then starts the 1-s pass. Main runs it after ContestService.init.
-- _initialized is set last, so an init that throws part-way leaves recordResult refusing.
function FairCardService.init()
	if _initialized then
		return
	end
	checkConfig()
	_notifyRemote = resolveNotify()
	local shared = sharedAt(SeasonService.now())
	_shared = shared
	publishShared(shared)
	rollToday(shared.day)
	resolveSigns(shared)
	writeSignposts()
	if Balance.Fair.Drop51Open then
		resolveRails()
		for patchIndex in _rails do
			writeRail(patchIndex, nil)
		end
	end
	RunService.Heartbeat:Connect(onHeartbeat)
	_initialized = true
end

return table.freeze(FairCardService)
