--!strict
-- SeasonService: the Prize Pumpkin Season on the server (architecture-v2-drop4 A1-A7, Scripts
-- Detail, Data Flow). It owns the season clock and the ReplicatedStorage season attributes, every
-- player's Prize Pumpkin (the tends, the missed days, the medals, the Grand Weigh-Off's record and
-- the rollover to a new season), the Prize models in Workspace.Runtime.Prize and the bed signs, the
-- Season_Tend and Season_Face handlers, the dressing swaps (the field gate, the Halloween set and
-- the costumes) and the weekly race's feed from the weigh-in (onHarvest -> StandingsService).
--
-- The clock: now() is os.time() plus an offset that is 0 on a live server, which never reads a Dev
-- attribute. In Studio only, the ServerStorage attribute DevSeasonClock (a whole Unix time, read at
-- init) or DevHooks Season Clock sets it, and ReplicatedStorage.SeasonClockOffset carries it to the
-- clients. Every season rule is SeasonCalendar's, read against now(); a day is DayMath's UTC day.
--
-- The Prize Pumpkin is the profile's season block (v3); this module is its only writer, through
-- PlayerData.update. The first tend plants it (dayGain(1)). A UTC day's first tend adds dayGain(k)
-- on tend-day k. Up to Season.TendsPerDay tends a day, each extra one Season.ExtraTendGapSeconds
-- after the last, add extraTendGain(k). Each whole UTC day with no tend adds
-- Season.NeglectLbsPerDay, counted lazily (accruedDay) and never past the day before the finale; it
-- never shrinks. Nothing bought reaches it: this module reads no pass, product or boost. At
-- finaleAt tends close, and one update records the result for a present player (the clock pass) or
-- at the next join: finaleLbs and finaleAt, the keepsake "<season key>_<medal id>" and coins = lbs
-- x Season.PrizeCoinsPerLb, then SeasonResult (Ui_Notify row 30); finaleAt makes it idempotent.
-- Once a newer season opens, an older block rolls over: its unrecorded finale first, then a fresh
-- block (the lantern face kept for next year); keepsakes and title persist.
--
-- Handlers keep v1's order and fail silently: RateLimiter, type and range, PatchIndex > 0,
-- canWrite, state, the bed of this PatchIndex and reach (Season.ReachStuds from its TendAnchor),
-- one update, then the model, the bed sign, the attributes, the notify, the standings mirror,
-- analytics.
--
-- Bed k (tag PrizeBed, BedIndex k) belongs to the owner of Patch k: its OwnerUserId and its sign
-- (BedSign.SignGui.OwnerLabel and DaysLabel, written only once the GUI exists) follow the players'
-- PatchIndex. A planted Prize stands in its owner's bed as Prize_<UserId>: the Pumpkin template in
-- the season's prizePalette without its weight tag and stem rosette (5 parts), prizeDiameter studs
-- across, wearing in Halloween week its lantern face (Templates.LanternFaces) or else the
-- Jack-o'-Lantern's Neon face, and the plain face otherwise; attributes OwnerUserId, BedIndex, Lbs,
-- Medal and Face.
-- Drop 5.2 (report 260 F1): a lantern face built on the body's surface (its FaceFit attribute
-- "Surface", the world-builder's) keeps the template frame it was authored in, and the plain face
-- stays under it as FaceFill in the body's colour (6 parts); an older union takes the plain face's
-- place, as before.
--
-- Dressing: every piece under Workspace.Map, or in ServerStorage.SeasonParked, whose ShowWhen is
-- FieldOpen, FieldNotOpen, Halloween or NotHalloween is re-parented between its home and
-- SeasonParked (never moved; ParkedFrom = "Map/<home path>" while parked) when the clock crosses
-- the first season's openAt or the Halloween dressing window: checked every clock pass and redone
-- every Season.DressingCheckSeconds. The arch sign gets Text.FieldTitle.
--
-- No require cycle: this module requires PlayerData, PlayerSchema, Analytics, RateLimiter and
-- StandingsService, never GardenService, ShopService or ContestService. GardenService hands in its
-- publish (setPublisher, for the finale's coins) at its init; GardenService and ShopService call
-- now, clockOffset, lookMultiplier, fairEventIndex, isReleased, isOnSaleAt and onHarvest. Studio
-- only: dev(op) answers DevHooks Season (State, Clock <unix>, Finale, Harvest).

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local DayMath = require(ReplicatedStorage.Shared.DayMath)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local Analytics = require(script.Parent.Analytics)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)
local RateLimiter = require(script.Parent.RateLimiter)
local StandingsService = require(script.Parent.StandingsService)

type Profile = PlayerData.Profile
type SeasonBlock = PlayerSchema.Season
type Crop = Content.Crop
type SeasonRow = Content.Season

-- A Prize Pumpkin Field bed (tag PrizeBed): its soil, its TendAnchor and the player holding it.
type Bed = { index: number, model: Model, soil: BasePart, anchor: BasePart, owner: Player? }

-- A dressing piece: its ShowWhen, its home and the home's path ("Map/...", the ParkedFrom value).
type Piece = { instance: Instance, showWhen: string, home: Instance, homePath: string }

-- A Grand Weigh-Off result an update recorded.
type Result = {
	row: SeasonRow,
	tier: number,
	lbs: number,
	coins: number,
	endingCoins: number,
	tie: number, -- the Prize race tie of the block's planting day
}

-- What a tend's update did. The mutator resets it at its top.
type TendOutcome = {
	applied: boolean,
	planted: boolean,
	added: number, -- the tend's own gain (the missed days counted with it are not in it)
	block: SeasonBlock?, -- the block as committed
	result: Result?, -- an older season's finale, recorded by the rollover
}

-- A joined player's season on this server.
type State = {
	block: SeasonBlock, -- the season block as last loaded or committed
	bed: Bed?, -- the bed the model stands in
	model: Model?,
	modelFace: number,
	modelLbs: number,
	medal: number, -- the medal tier last published; a rise logs PrizeMedal
	patchChanged: RBXScriptConnection,
}

local Tuning = Balance.Season
local Attr = Content.Attributes
local Text = Content.Text
local States = SeasonCalendar.States

local REMOTE_TEND = "Season_Tend"
local REMOTE_FACE = "Season_Face"
local SECONDS_PER_DAY = 86400 -- DayMath's UTC day, a calendar fact
local DEV_CLOCK_ATTRIBUTE = "DevSeasonClock" -- Studio only, set in Edit (a whole Unix time)
local HALLOWEEN = "halloween" -- the Content.Seasons dressing window of Halloween week
local NO_DRESSING = ""
local JACK_LOOK = "jack" -- in Halloween week a Prize with no lantern face wears this look's face
local FACE_PLAIN = 0 -- the face a model wears: plain, the Jack face, or a LanternFaces index
local FACE_JACK = -1
local FACE_FIT_SURFACE = "Surface" -- Drop 5.2 (F1): the FaceFit of a lantern on the surface
local PRIZE_NAME_FORMAT = "Prize_%d"
local FINALE_SKU = "GrandWeighOff_" -- .. the medal id
local MAP_PREFIX = "Map/"
local PATH_SEPARATOR = "/"
local PATH_SEGMENT = "[^/]+"
-- The ShowWhen values (the world-builder's swap contract).
local SHOW = table.freeze({
	FieldOpen = "FieldOpen",
	FieldNotOpen = "FieldNotOpen",
	Halloween = "Halloween",
	NotHalloween = "NotHalloween",
})
-- The instance names this service looks up.
local NAME = table.freeze({
	Runtime = "Runtime",
	Prize = "Prize",
	Templates = "Templates",
	Template = "Pumpkin",
	LanternFaces = "LanternFaces",
	SeasonParked = "SeasonParked",
	Map = "Map",
	Field = "FestivalField",
	Entrance = "Entrance",
	ArchSign = "ArchSign",
	SignGui = "SignGui",
	TitleLabel = "TitleLabel",
	Soil = "Soil",
	TendAnchor = "TendAnchor",
	BedSign = "BedSign",
	OwnerLabel = "OwnerLabel",
	DaysLabel = "DaysLabel",
	Body = "Body",
	Ribs = "Ribs",
	Face = "Face",
	FaceFill = "FaceFill", -- Drop 5.2 (F1): the plain face kept under a surface lantern
	Rosette = "Rosette",
	WeightTag = "WeightTag",
	HumanoidRootPart = "HumanoidRootPart",
})
-- The Content.Messages ids this service sends.
local MESSAGE = table.freeze({
	PrizeTended = "PrizeTended",
	SeasonResult = "SeasonResult",
})
local ECONOMY = table.freeze({
	Source = Enum.AnalyticsEconomyFlowType.Source,
	Gameplay = Enum.AnalyticsEconomyTransactionType.Gameplay,
})
local DEV = table.freeze({
	State = "State",
	Clock = "Clock",
	Finale = "Finale",
	Harvest = "Harvest",
})

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("SeasonService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Season_Tend = remoteEvent(REMOTE_TEND),
	Season_Face = remoteEvent(REMOTE_FACE),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local SeasonService = {}

local _initialized = false
local _offset = 0 -- Studio only: the dev clock's offset from os.time(); always 0 live
local _template: Model? = nil
local _faces: Instance? = nil -- ServerStorage.Templates.LanternFaces
local _prizeFolder: Folder? = nil
local _parked: Folder? = nil
local _jackFace = Color3.new()
local _beds: { [number]: Bed } = {}
local _pieces: { Piece } = {}
local _dressed = "" -- the dressing applied last (dressingKey)
local _states: { [Player]: State } = {}
local _clockAccumulator = 0
local _dressingAccumulator = 0
local _warned: { [string]: boolean } = {}
local _publishProfile: (Player) -> () = function(_player: Player) end

-- Helpers -----------------------------------------------------------------------------------------

local function warnOnce(key: string, message: string)
	if _warned[key] then
		return
	end
	_warned[key] = true
	warn("SeasonService: " .. message)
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

local function formatWhole(value: number): string
	local digits = string.format("%d", math.floor(value))
	local sign = ""
	if string.sub(digits, 1, 1) == "-" then
		sign = "-"
		digits = string.sub(digits, 2)
	end
	local grouped = string.reverse((string.gsub(string.reverse(digits), "(%d%d%d)", "%1,")))
	if string.sub(grouped, 1, 1) == "," then
		grouped = string.sub(grouped, 2)
	end
	return sign .. grouped
end

local function wholeInRange(value: unknown, low: number, high: number): number?
	if typeof(value) ~= "number" then
		return nil
	end
	local number = value :: number
	if number ~= number or number % 1 ~= 0 or number < low or number > high then
		return nil
	end
	return number
end

local function childPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findLabel(parent: Instance?, name: string): TextLabel?
	local child = if parent then parent:FindFirstChild(name, true) else nil
	if child and child:IsA("TextLabel") then
		return child
	end
	return nil
end

local function notify(
	player: Player,
	messageId: string,
	a: number?,
	b: number?,
	c: number?,
	d: number?
)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex == nil or player.Parent ~= Players then
		return
	end
	Remotes.Ui_Notify:FireClient(player, messageIndex, a, b, c, d)
end

local function patchIndexOf(player: Player): number
	local value = player:GetAttribute(Attr.PatchIndex)
	if typeof(value) == "number" and value >= 1 and value % 1 == 0 then
		return value
	end
	return 0
end

-- The clock ------------------------------------------------------------------------------------

-- The season clock: os.time(), plus the Studio-only dev offset.
function SeasonService.now(): number
	return os.time() + _offset
end

-- The dev clock's offset from os.time() (0 live). ShopService keys its stock cache on it.
function SeasonService.clockOffset(): number
	return _offset
end

-- The FairEvents index of the evening running now (0 = none).
function SeasonService.fairEventIndex(): number
	local t = SeasonService.now()
	local row = SeasonCalendar.seasonAt(t)
	local index = SeasonCalendar.fairEvent(row, t)
	return index
end

-- The look's share multiplier at the weigh-in now: the evening's when it favours that look, else 1.
function SeasonService.lookMultiplier(mutationId: string): number
	local t = SeasonService.now()
	local row = SeasonCalendar.seasonAt(t)
	return SeasonCalendar.lookMultiplier(row, mutationId, t)
end

-- A held seed of crop plants from its release on, forever (buglist #1).
function SeasonService.isReleased(crop: Crop): boolean
	return SeasonCalendar.isReleased(crop, SeasonService.now())
end

-- On sale at t, real server time (the shop's window start) on the season clock: live this is
-- SeasonCalendar.isOnSale(crop, t); a Studio dev clock moves the sales, never the cart's windows.
function SeasonService.isOnSaleAt(crop: Crop, t: number): boolean
	return SeasonCalendar.isOnSale(crop, t + _offset)
end

-- Blocks ------------------------------------------------------------------------------------------

-- The season whose window holds t ("Open" or "Closed"), or nil.
local function inProgress(t: number): SeasonRow?
	local row, state = SeasonCalendar.seasonAt(t)
	if state == States.Open or state == States.Closed then
		return row
	end
	return nil
end

local function blockRow(block: SeasonBlock): SeasonRow?
	if block.id == 0 then
		return nil
	end
	return Content.SeasonById[block.id]
end

local function isPlanted(block: SeasonBlock): boolean
	return block.startDay > 0 and blockRow(block) ~= nil
end

-- The whole UTC days with no tend not yet counted at t: after accruedDay, up to the day before
-- today and never past the day before the block's finale; none once the finale is recorded.
local function missedDays(block: SeasonBlock, t: number): number
	local row = blockRow(block)
	if row == nil or block.startDay <= 0 or block.finaleAt > 0 then
		return 0
	end
	local lastDay = math.min(DayMath.utcDay(t), DayMath.utcDay(row.finaleAt)) - 1
	return math.max(0, lastDay - block.accruedDay)
end

-- The weight the Prize shows at t: the recorded finale weight, else its weight with the missed
-- days.
local function shownLbs(block: SeasonBlock, t: number): number
	if not isPlanted(block) then
		return 0
	end
	if block.finaleAt > 0 then
		return block.finaleLbs
	end
	return block.lbs + missedDays(block, t) * Tuning.NeglectLbsPerDay
end

-- The weight the block holds (before the missed days are counted).
local function storedLbs(block: SeasonBlock): number
	if not isPlanted(block) then
		return 0
	end
	return if block.finaleAt > 0 then block.finaleLbs else block.lbs
end

-- Counts the missed days into the block (inside a mutator).
local function accrue(block: SeasonBlock, t: number)
	local missed = missedDays(block, t)
	if missed > 0 then
		block.lbs += missed * Tuning.NeglectLbsPerDay
		block.accruedDay += missed
	end
end

-- Inside a mutator: the draft's Grand Weigh-Off when it is due (a planted, unrecorded block whose
-- finale has passed). The missed days up to the finale, then finaleLbs, finaleAt, the keepsake and
-- the coins.
local function recordFinale(draft: Profile, t: number): Result?
	local block = draft.season
	local row = blockRow(block)
	if row == nil or block.startDay <= 0 or block.finaleAt > 0 or t < row.finaleAt then
		return nil
	end
	accrue(block, t)
	local lbs = block.lbs
	local tier = SeasonCalendar.medalFor(lbs)
	local coins = math.floor(lbs * Tuning.PrizeCoinsPerLb)
	block.finaleAt = row.finaleAt
	block.finaleLbs = lbs
	draft.keepsakes[SeasonCalendar.keepsakeId(row, tier)] = true
	draft.coins += coins
	return {
		row = row,
		tier = tier,
		lbs = lbs,
		coins = coins,
		endingCoins = draft.coins,
		tie = SeasonCalendar.prizeTie(row, block.startDay),
	}
end

-- Inside a mutator: a block of an older season once a newer one has opened. Its finale is recorded
-- first when it was not, then the block starts over, keeping the lantern face.
local function rollover(draft: Profile, t: number): Result?
	local current = inProgress(t)
	local block = draft.season
	if block.id == 0 or current == nil or block.id == current.id then
		return nil
	end
	local result = recordFinale(draft, t)
	local fresh = table.clone(PlayerSchema.DEFAULTS.season)
	fresh.face = draft.season.face
	draft.season = fresh
	return result
end

-- Whether a settle has anything to write: a rollover, a due finale, or (withAccrual) missed days.
local function settleDue(block: SeasonBlock, t: number, withAccrual: boolean): boolean
	local current = inProgress(t)
	if block.id ~= 0 and current ~= nil and block.id ~= current.id then
		return true
	end
	local row = blockRow(block)
	if row and block.startDay > 0 and block.finaleAt == 0 and t >= row.finaleAt then
		return true
	end
	return withAccrual and missedDays(block, t) > 0
end

-- Inside a mutator, after the rollover: the tend rule. The first tend plants the Prize; a day's
-- first tend counts the missed days, then adds dayGain(k); an extra tend, ExtraTendGapSeconds after
-- the last and at most TendsPerDay a day, adds extraTendGain(k). Anything else changes nothing.
local function tendBlock(block: SeasonBlock, row: SeasonRow, t: number, outcome: TendOutcome)
	local today = DayMath.utcDay(t)
	if block.startDay <= 0 then
		local gain = SeasonCalendar.dayGain(1)
		block.id = row.id
		block.startDay = today
		block.lbs = gain
		block.accruedDay = today
		block.tendDays = 1
		block.lastTendDay = today
		block.tendsToday = 1
		block.lastTendAt = t
		outcome.planted = true
		outcome.added = gain
	elseif block.id ~= row.id or block.finaleAt > 0 then
		return
	elseif today > block.lastTendDay then
		accrue(block, t)
		block.tendDays += 1
		local gain = SeasonCalendar.dayGain(block.tendDays)
		block.lbs += gain
		block.accruedDay = today
		block.lastTendDay = today
		block.tendsToday = 1
		block.lastTendAt = t
		outcome.added = gain
	elseif
		today == block.lastTendDay
		and block.tendsToday < Tuning.TendsPerDay
		and t - block.lastTendAt >= Tuning.ExtraTendGapSeconds
	then
		local gain = SeasonCalendar.extraTendGain(block.tendDays)
		block.lbs += gain
		block.tendsToday += 1
		block.lastTendAt = t
		outcome.added = gain
	else
		return
	end
	outcome.applied = true
end

-- The weekly race's tie: the earlier weigh in the week ranks first among equal weights.
local function raceTie(row: SeasonRow, week: number, t: number): number
	local startsAt = SeasonCalendar.weekStartsAt(row, week)
	local endsAt = SeasonCalendar.weekEndsAt(row, week)
	local highest = Tuning.TieBreakScale - 1
	if endsAt <= startsAt then
		return 0
	end
	return math.clamp(math.floor((endsAt - t) * highest / (endsAt - startsAt)), 0, highest)
end

-- Beds and the Prize model -------------------------------------------------------------------

local function withinReach(player: Player, bed: Bed): boolean
	local character = player.Character
	local found = if character then character:FindFirstChild(NAME.HumanoidRootPart) else nil
	local root = if found and found:IsA("BasePart") then found else nil
	if root == nil then
		return false
	end
	return (root.Position - bed.anchor.Position).Magnitude <= Tuning.ReachStuds
end

-- Every bed's holder: the joined player whose PatchIndex is its BedIndex (Bed k is Patch k's).
local function assignBeds()
	for _, bed in _beds do
		bed.owner = nil
	end
	for player in _states do
		local bed = _beds[patchIndexOf(player)]
		if bed and player.Parent == Players then
			bed.owner = player
		end
	end
end

-- The sign's tend-days line: PrizeBedDay for one tend-day (report 105 #3), else PrizeBedDays; once
-- a medal is reached its displayName follows (PrizeBedDayMedal, PrizeBedDaysMedal: A2's "the bed
-- sign shows the medal", Game Master decision 16).
local function daysLine(tendDays: number, medal: number): string
	local medalRow = Content.PrizeMedals[medal]
	if medalRow and tendDays == 1 then
		return string.format(Text.PrizeBedDayMedal, medalRow.displayName)
	elseif medalRow then
		return string.format(Text.PrizeBedDaysMedal, formatWhole(tendDays), medalRow.displayName)
	elseif tendDays == 1 then
		return Text.PrizeBedDay
	end
	return string.format(Text.PrizeBedDays, formatWhole(tendDays))
end

-- The bed's OwnerUserId and its sign: "Prize bed" while free (and "Plant it here" while the season
-- is open and its holder has not planted), the holder's name and tend-days (with the medal of the
-- shown weight once one is reached) once planted, and the final weight once the finale is recorded.
local function writeBed(bed: Bed, t: number)
	local owner = bed.owner
	local state = if owner then _states[owner] else nil
	setAttr(bed.model, Attr.OwnerUserId, if owner then owner.UserId else 0)
	local ownerText = Text.PrizeBedFree
	local daysText = ""
	if owner and state then
		local block = state.block
		if isPlanted(block) then
			ownerText = string.format(Text.PrizeBedOwner, owner.DisplayName)
			daysText = if block.finaleAt > 0
				then string.format(Text.PrizeBedFinal, formatWhole(block.finaleLbs))
				else daysLine(block.tendDays, SeasonCalendar.medalFor(shownLbs(block, t)))
		else
			local _, seasonState = SeasonCalendar.seasonAt(t)
			if seasonState == States.Open then
				daysText = Text.PrizeBedPlant
			end
		end
	end
	local sign = bed.model:FindFirstChild(NAME.BedSign)
	local gui = if sign then sign:FindFirstChild(NAME.SignGui) else nil
	setText(findLabel(gui, NAME.OwnerLabel), ownerText)
	setText(findLabel(gui, NAME.DaysLabel), daysText)
end

local function writeBeds(t: number)
	for _, bed in _beds do
		writeBed(bed, t)
	end
end

local function lanternFace(index: number): BasePart?
	local row = Content.LanternFaces[index]
	local folder = _faces
	local found = if row and folder then folder:FindFirstChild(row.templateName) else nil
	if found and found:IsA("BasePart") then
		return found
	end
	return nil
end

-- The face a Prize wears at t: in its season's Halloween week its lantern face (the Jack face
-- without one, or while its template is not built), else the plain face.
local function faceAt(block: SeasonBlock, t: number): number
	if not SeasonCalendar.dressingOn(blockRow(block), HALLOWEEN, t) then
		return FACE_PLAIN
	end
	if block.face >= 1 and lanternFace(block.face) ~= nil then
		return block.face
	end
	return FACE_JACK
end

local function paint(target: Instance?, color: Color3, material: Enum.Material)
	if target == nil then
		return
	end
	local list = target:GetDescendants()
	table.insert(list, target)
	for _, item in list do
		if item:IsA("BasePart") then
			if item:IsA("UnionOperation") then
				item.UsePartColor = true
			end
			item.Color = color
			item.Material = material
		end
	end
end

local function prizeScale(lbs: number): number
	return SeasonCalendar.prizeDiameter(lbs) / Balance.Visual.TemplateDiameterStuds
end

-- A Prize model in the bed: the template in the season's prizePalette without its weight tag and
-- stem rosette, wearing face, scaled to lbs, standing on the soil's top facing the TendAnchor.
local function buildPrize(
	player: Player,
	block: SeasonBlock,
	bed: Bed,
	face: number,
	lbs: number
): Model?
	local template = _template
	local folder = _prizeFolder
	local row = blockRow(block)
	if template == nil or folder == nil or row == nil then
		return nil
	end
	local model = template:Clone()
	model.Name = string.format(PRIZE_NAME_FORMAT, player.UserId)
	local body = model:FindFirstChild(NAME.Body)
	local tag = if body then body:FindFirstChild(NAME.WeightTag) else nil
	if tag then
		tag:Destroy()
	end
	local rosette = model:FindFirstChild(NAME.Rosette)
	if rosette then
		rosette:Destroy()
	end
	local bodyColor = Color3.fromHex(row.prizePalette.body)
	paint(body, bodyColor, Enum.Material.SmoothPlastic)
	paint(
		model:FindFirstChild(NAME.Ribs),
		Color3.fromHex(row.prizePalette.ribs),
		Enum.Material.SmoothPlastic
	)
	local plainFace = model:FindFirstChild(NAME.Face)
	local lantern = if face >= 1 then lanternFace(face) else nil
	if lantern and plainFace and plainFace:IsA("BasePart") then
		local worn = lantern:Clone()
		-- Drop 5.2 (report 260 F1): a lantern built on the body's surface (FaceFit "Surface") keeps
		-- the frame it was authored in (the template's: this clone is not scaled or pivoted yet, so
		-- its pivot is the template's own) and the plain face stays under it as FaceFill, painted
		-- the body's colour: no cell floats off, none sinks in, no pit opens. An older union takes
		-- the plain face's place, as before.
		if lantern:GetAttribute(Attr.FaceFit) == FACE_FIT_SURFACE then
			worn.CFrame = model:GetPivot() * lantern.CFrame
			plainFace.Name = NAME.FaceFill
			paint(plainFace, bodyColor, Enum.Material.SmoothPlastic)
		else
			worn.CFrame = plainFace.CFrame
			plainFace:Destroy()
		end
		worn.Name = NAME.Face
		worn.Parent = model
	elseif face == FACE_JACK then
		paint(plainFace, _jackFace, Enum.Material.Neon)
	else
		paint(plainFace, bodyColor, Enum.Material.SmoothPlastic)
	end
	model:ScaleTo(prizeScale(lbs))
	model:PivotTo(PumpkinLook.slotPivot(bed.soil, bed.anchor))
	setAttr(model, Attr.OwnerUserId, player.UserId)
	setAttr(model, Attr.BedIndex, bed.index)
	model.Parent = folder
	return model
end

local function removeModel(state: State)
	local model = state.model
	state.model = nil
	state.bed = nil
	if model then
		model:Destroy()
	end
end

-- The player's Prize model: built when planted and holding a bed, rebuilt when its bed or face
-- changes, re-scaled when its weight does, removed otherwise.
local function renderPrize(player: Player, t: number)
	local state = _states[player]
	if state == nil then
		return
	end
	local block = state.block
	local bed = _beds[patchIndexOf(player)]
	if bed == nil or bed.owner ~= player or not isPlanted(block) then
		removeModel(state)
		return
	end
	local lbs = shownLbs(block, t)
	local face = faceAt(block, t)
	local current = state.model
	if current and (current.Parent == nil or state.bed ~= bed or state.modelFace ~= face) then
		removeModel(state)
	end
	local model = state.model
	if model == nil then
		model = buildPrize(player, block, bed, face, lbs)
		state.model = model
		state.bed = bed
		state.modelFace = face
		state.modelLbs = lbs
	elseif state.modelLbs ~= lbs then
		model:ScaleTo(prizeScale(lbs))
		state.modelLbs = lbs
	end
	if model == nil then
		return
	end
	setAttr(model, Attr.Lbs, lbs)
	setAttr(model, Attr.Medal, SeasonCalendar.medalFor(lbs))
	setAttr(model, Attr.Face, if face >= 1 then face else 0)
end

-- Attributes --------------------------------------------------------------------------------------

-- The ReplicatedStorage season attributes (written on change).
local function publishSeason(t: number)
	local row, state = SeasonCalendar.seasonAt(t)
	setAttr(ReplicatedStorage, Attr.SeasonId, if row then row.id else 0)
	setAttr(ReplicatedStorage, Attr.SeasonState, state)
	setAttr(ReplicatedStorage, Attr.SeasonOpenAt, if row then row.openAt else 0)
	setAttr(ReplicatedStorage, Attr.SeasonFinaleAt, if row then row.finaleAt else 0)
	setAttr(ReplicatedStorage, Attr.SeasonEndsAt, if row then row.endsAt else 0)
	setAttr(ReplicatedStorage, Attr.SeasonWeek, SeasonCalendar.weekOf(row, t))
	local event, endsAt = SeasonCalendar.fairEvent(row, t)
	setAttr(ReplicatedStorage, Attr.FairEvent, event)
	setAttr(ReplicatedStorage, Attr.FairEventEndsAt, endsAt)
	local nextEvent, nextAt = SeasonCalendar.nextFairEvent(row, t)
	setAttr(ReplicatedStorage, Attr.FairEventNext, nextEvent)
	setAttr(ReplicatedStorage, Attr.FairEventNextAt, nextAt)
	setAttr(
		ReplicatedStorage,
		Attr.Dressing,
		if SeasonCalendar.dressingOn(row, HALLOWEEN, t) then HALLOWEEN else NO_DRESSING
	)
end

-- Whether a tend would be taken now (reach aside), and when the next one opens (0 when one is open
-- now, or when none is left before the finale).
local function readiness(player: Player, block: SeasonBlock, t: number): (boolean, number)
	local row, state = SeasonCalendar.seasonAt(t)
	if row == nil or state ~= States.Open then
		return false, 0
	end
	if _beds[patchIndexOf(player)] == nil or not PlayerData.canWrite(player) then
		return false, 0
	end
	if block.startDay <= 0 or block.id ~= row.id then
		return true, 0 -- the next tend plants it
	end
	local today = DayMath.utcDay(t)
	if today > block.lastTendDay then
		return true, 0
	end
	local nextAt = (today + 1) * SECONDS_PER_DAY
	if block.tendsToday < Tuning.TendsPerDay then
		nextAt = math.min(nextAt, block.lastTendAt + Tuning.ExtraTendGapSeconds)
	end
	if nextAt <= t then
		return true, 0
	end
	if nextAt >= row.finaleAt then
		return false, 0
	end
	return false, nextAt
end

-- The player's Prize attributes (written on change); a medal rise logs PrizeMedal once.
local function publishPlayer(player: Player, t: number)
	local state = _states[player]
	if state == nil or player.Parent ~= Players then
		return
	end
	local block = state.block
	local planted = isPlanted(block)
	local lbs = shownLbs(block, t)
	local tier = SeasonCalendar.medalFor(lbs)
	if tier > state.medal then
		Analytics.custom(player, Analytics.Custom.PrizeMedal, tier)
	end
	state.medal = tier
	local ready, nextAt = readiness(player, block, t)
	local today = DayMath.utcDay(t)
	local recorded = block.finaleAt > 0
	setAttr(player, Attr.PrizeLbs, lbs)
	setAttr(player, Attr.PrizeTendDays, if planted then block.tendDays else 0)
	setAttr(
		player,
		Attr.PrizeTendsToday,
		if planted and block.lastTendDay == today then block.tendsToday else 0
	)
	setAttr(player, Attr.PrizeNextTendAt, nextAt)
	setAttr(player, Attr.PrizeReady, ready)
	setAttr(player, Attr.PrizeMedal, tier)
	setAttr(player, Attr.PrizeFace, block.face)
	setAttr(player, Attr.PrizeResultLbs, if recorded then block.finaleLbs else 0)
	setAttr(
		player,
		Attr.PrizeResultMedal,
		if recorded then SeasonCalendar.medalFor(block.finaleLbs) else 0
	)
end

-- The bed holders, the player's model, every bed sign and the player's attributes.
local function present(player: Player, t: number)
	assignBeds()
	renderPrize(player, t)
	writeBeds(t)
	publishPlayer(player, t)
end

-- The Prize race mirror: the planted weight into StandingsService (it keeps the maximum).
local function mirrorPrize(player: Player, block: SeasonBlock, t: number)
	local row = blockRow(block)
	if row == nil or block.startDay <= 0 then
		return
	end
	StandingsService.recordPrize(
		player,
		row,
		shownLbs(block, t),
		SeasonCalendar.prizeTie(row, block.startDay)
	)
end

-- After a recorded Grand Weigh-Off: SeasonResult, the coins (GardenService.publish), analytics and
-- the final weight into the Prize race.
local function announceResult(player: Player, result: Result)
	notify(player, MESSAGE.SeasonResult, result.tier, result.lbs, result.coins)
	_publishProfile(player)
	Analytics.coins(
		player,
		ECONOMY.Source,
		result.coins,
		result.endingCoins,
		ECONOMY.Gameplay,
		FINALE_SKU .. SeasonCalendar.medalRow(result.tier).id
	)
	Analytics.custom(player, Analytics.Custom.SeasonResult, result.tier)
	StandingsService.recordPrize(player, result.row, result.lbs, result.tie)
end

-- One update when anything is due: the rollover (with an older season's finale), this season's
-- finale record and, withAccrual, the missed days. Never yields.
local function settle(player: Player, t: number, withAccrual: boolean)
	local state = _states[player]
	if
		state == nil
		or not PlayerData.canWrite(player)
		or not settleDue(state.block, t, withAccrual)
	then
		return
	end
	local results: { Result } = {}
	local committed: SeasonBlock? = nil
	local ok = PlayerData.update(player, function(draft: Profile)
		results = {}
		committed = nil
		local older = rollover(draft, t)
		if older then
			table.insert(results, older)
		end
		local finale = recordFinale(draft, t)
		if finale then
			table.insert(results, finale)
		end
		if withAccrual then
			accrue(draft.season, t)
		end
		committed = table.clone(draft.season)
	end)
	if not ok or committed == nil then
		return
	end
	state.block = committed
	for _, result in results do
		announceResult(player, result)
	end
end

-- Handlers ----------------------------------------------------------------------------------------

local function emptyTend(): TendOutcome
	return { applied = false, planted = false, added = 0, block = nil, result = nil }
end

-- Season_Tend (no payload: tend my Prize Pumpkin).
local function onTend(player: Player)
	if not RateLimiter.allow(player, REMOTE_TEND) then
		return
	end
	local patchIndex = patchIndexOf(player)
	if patchIndex == 0 or not PlayerData.canWrite(player) then
		return
	end
	local t = SeasonService.now()
	local row, seasonState = SeasonCalendar.seasonAt(t)
	if row == nil or seasonState ~= States.Open then
		return
	end
	local season: SeasonRow = row
	local bed = _beds[patchIndex]
	local state = _states[player]
	if bed == nil or state == nil or not withinReach(player, bed) then
		return
	end
	local outcome = emptyTend()
	local ok = PlayerData.update(player, function(draft: Profile)
		outcome = emptyTend()
		outcome.result = rollover(draft, t)
		tendBlock(draft.season, season, t, outcome)
		if outcome.applied or outcome.result then
			outcome.block = table.clone(draft.season)
		end
	end)
	local committed = outcome.block
	if not ok or committed == nil then
		return
	end
	state.block = committed
	present(player, t)
	local result = outcome.result
	if result then
		announceResult(player, result)
	end
	if not outcome.applied then
		return
	end
	notify(
		player,
		MESSAGE.PrizeTended,
		committed.tendDays,
		outcome.added,
		committed.lbs,
		committed.tendsToday
	)
	mirrorPrize(player, committed, t)
	if outcome.planted then
		Analytics.custom(player, Analytics.Custom.PrizePlanted)
	end
	Analytics.custom(player, Analytics.Custom.PrizeTended, committed.tendsToday)
end

-- Season_Face (faceIndex: a whole Content.LanternFaces index), Halloween week only.
local function onFace(player: Player, faceIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_FACE) then
		return
	end
	local face = wholeInRange(faceIndex, 1, #Content.LanternFaces)
	if face == nil then
		return
	end
	local patchIndex = patchIndexOf(player)
	if patchIndex == 0 or not PlayerData.canWrite(player) then
		return
	end
	local t = SeasonService.now()
	local row = SeasonCalendar.seasonAt(t)
	if row == nil or not SeasonCalendar.dressingOn(row, HALLOWEEN, t) then
		return
	end
	local season: SeasonRow = row
	local state = _states[player]
	local bed = _beds[patchIndex]
	if
		state == nil
		or state.block.id ~= season.id
		or state.block.startDay <= 0
		or bed == nil
		or not withinReach(player, bed)
	then
		return
	end
	local committed: SeasonBlock? = nil
	local ok = PlayerData.update(player, function(draft: Profile)
		committed = nil
		local target = draft.season
		if target.id ~= season.id or target.startDay <= 0 or target.face == face then
			return
		end
		target.face = face
		committed = table.clone(target)
	end)
	if not ok or committed == nil then
		return
	end
	state.block = committed
	present(player, t)
	Analytics.custom(player, Analytics.Custom.LanternFace, face)
end

-- The weekly race ----------------------------------------------------------------------------

-- A committed harvest into this week's race when it counts: the season open, this week's race crop
-- (week 5: any crop of the season) and, unless Standings.RaceAllowsInstantGrow, no Instant Grow.
-- Returns what happened (DevHooks Season Harvest shows it).
local function raceEntry(
	player: Player,
	crop: Crop,
	lbs: number,
	instantGrows: number,
	t: number
): string
	local row, state = SeasonCalendar.seasonAt(t)
	if row == nil or state ~= States.Open then
		return "season not open"
	end
	if not SeasonCalendar.countsForRace(row, crop, t) then
		return "not this week's race crop"
	end
	if instantGrows > 0 and not Balance.Standings.RaceAllowsInstantGrow then
		return "boosted"
	end
	local week = SeasonCalendar.weekOf(row, t)
	StandingsService.recordRace(player, row, week, lbs, raceTie(row, week, t))
	return "recorded week " .. tostring(week)
end

-- GardenService, after a harvest's update commits (weighedAt on the season clock): the weekly race
-- entry and, during an evening, FairEventWeigh. Never yields (the race write runs in its own
-- thread).
function SeasonService.onHarvest(
	player: Player,
	crop: Crop,
	lbs: number,
	instantGrows: number,
	weighedAt: number
)
	local row = SeasonCalendar.seasonAt(weighedAt)
	local evening = SeasonCalendar.fairEvent(row, weighedAt)
	if evening > 0 then
		Analytics.custom(player, Analytics.Custom.FairEventWeigh, evening)
	end
	raceEntry(player, crop, lbs, instantGrows, weighedAt)
end

-- Dressing ----------------------------------------------------------------------------------------

local function isShowWhen(value: unknown): boolean
	return value == SHOW.FieldOpen
		or value == SHOW.FieldNotOpen
		or value == SHOW.Halloween
		or value == SHOW.NotHalloween
end

-- "Map/<names below Workspace.Map>" of an instance under the Map, else nil.
local function homePath(home: Instance, map: Instance): string?
	local names: { string } = {}
	local node: Instance? = home
	while node and node ~= map do
		table.insert(names, 1, node.Name)
		node = node.Parent
	end
	if node == nil then
		return nil
	end
	return MAP_PREFIX .. table.concat(names, PATH_SEPARATOR)
end

local function resolveHome(path: string): Instance?
	if string.sub(path, 1, #MAP_PREFIX) ~= MAP_PREFIX then
		return nil
	end
	local node: Instance? = workspace:FindFirstChild(NAME.Map)
	for segment in string.gmatch(string.sub(path, #MAP_PREFIX + 1), PATH_SEGMENT) do
		node = if node then node:FindFirstChild(segment) else nil
	end
	return node
end

-- True when the instance or an ancestor below the Map is itself a swapped piece (it moves with it).
local function insideSwapped(instance: Instance, map: Instance): boolean
	local node: Instance? = instance
	while node and node ~= map do
		if isShowWhen(node:GetAttribute(Attr.ShowWhen)) then
			return true
		end
		node = node.Parent
	end
	return false
end

-- Every swapped piece once: those at home under the Map and those parked with a ParkedFrom.
local function resolveDressing()
	local existing = ServerStorage:FindFirstChild(NAME.SeasonParked)
	local parked: Folder
	if existing and existing:IsA("Folder") then
		parked = existing
	else
		parked = Instance.new("Folder")
		parked.Name = NAME.SeasonParked
		parked.Parent = ServerStorage
	end
	_parked = parked
	local map = workspace:FindFirstChild(NAME.Map)
	if map then
		for _, instance in map:GetDescendants() do
			local showWhen = instance:GetAttribute(Attr.ShowWhen)
			local home = instance.Parent
			if isShowWhen(showWhen) and home and not insideSwapped(home, map) then
				local path = homePath(home, map)
				if path then
					table.insert(
						_pieces,
						{ instance = instance, showWhen = showWhen, home = home, homePath = path }
					)
				end
			end
		end
	end
	for _, instance in parked:GetChildren() do
		local showWhen = instance:GetAttribute(Attr.ShowWhen)
		local from = instance:GetAttribute(Attr.ParkedFrom)
		local home = if type(from) == "string" then resolveHome(from) else nil
		if isShowWhen(showWhen) and home and type(from) == "string" then
			table.insert(
				_pieces,
				{ instance = instance, showWhen = showWhen, home = home, homePath = from }
			)
		elseif isShowWhen(showWhen) then
			warnOnce(
				"parked " .. instance.Name,
				"SeasonParked."
					.. instance.Name
					.. " has no home under the Map (ParkedFrom "
					.. tostring(from)
					.. "); it stays parked"
			)
		end
	end
end

-- The field opens with the first season and stays open, its final Prizes on show.
local function fieldOpen(t: number): boolean
	for _, row in Content.Seasons do
		if t >= row.openAt then
			return true
		end
	end
	return false
end

local function shows(showWhen: string, open: boolean, halloween: boolean): boolean
	if showWhen == SHOW.FieldOpen then
		return open
	elseif showWhen == SHOW.FieldNotOpen then
		return not open
	elseif showWhen == SHOW.Halloween then
		return halloween
	end
	return not halloween
end

local function dressingKey(open: boolean, halloween: boolean): string
	return (if open then SHOW.FieldOpen else SHOW.FieldNotOpen)
		.. (if halloween then SHOW.Halloween else SHOW.NotHalloween)
end

-- Every piece at home or parked by its ShowWhen at t: when the dressing changed, or always (force).
-- Re-parents only (show: home, then ParkedFrom cleared; hide: ParkedFrom set, then SeasonParked).
local function applyDressing(t: number, force: boolean)
	local row = SeasonCalendar.seasonAt(t)
	local open = fieldOpen(t)
	local halloween = SeasonCalendar.dressingOn(row, HALLOWEEN, t)
	local key = dressingKey(open, halloween)
	local parked = _parked
	if parked == nil or (key == _dressed and not force) then
		return
	end
	_dressed = key
	for _, piece in _pieces do
		local instance = piece.instance
		if instance.Parent == nil then
			continue -- destroyed: nothing to swap
		end
		if shows(piece.showWhen, open, halloween) then
			if instance.Parent ~= piece.home then
				instance.Parent = piece.home
			end
			if instance:GetAttribute(Attr.ParkedFrom) ~= nil then
				instance:SetAttribute(Attr.ParkedFrom, nil)
			end
		elseif instance.Parent ~= parked then
			instance:SetAttribute(Attr.ParkedFrom, piece.homePath)
			instance.Parent = parked
		end
	end
end

-- The arch's title by its exact path, quietly skipped until its SignGui is built.
local function writeArchSign()
	local node: Instance? = workspace
	for _, name in { NAME.Map, NAME.Field, NAME.Entrance, NAME.ArchSign, NAME.SignGui } do
		node = if node then node:FindFirstChild(name) else nil
	end
	setText(findLabel(node, NAME.TitleLabel), Text.FieldTitle)
end

-- The clock pass --------------------------------------------------------------------------------

local function passPlayer(player: Player, t: number)
	settle(player, t, false)
	renderPrize(player, t)
	publishPlayer(player, t)
end

-- Every Season.CheckSeconds: the season attributes, the dressing on change, and for each player a
-- due finale or rollover, the model (faces, the missed days) and the attributes; then the bed
-- signs.
local function clockPass()
	local t = SeasonService.now()
	publishSeason(t)
	applyDressing(t, false)
	for player in _states do
		if player.Parent == Players then
			local ok, err = pcall(passPlayer, player, t)
			if not ok then
				warnOnce(
					"pass " .. tostring(player.UserId),
					"the clock pass failed for " .. player.Name .. ": " .. tostring(err)
				)
			end
		end
	end
	writeBeds(t)
end

local function onHeartbeat(dt: number)
	_clockAccumulator += dt
	_dressingAccumulator += dt
	if _clockAccumulator >= Tuning.CheckSeconds then
		_clockAccumulator = 0
		clockPass()
	end
	if _dressingAccumulator >= Tuning.DressingCheckSeconds then
		_dressingAccumulator = 0
		applyDressing(SeasonService.now(), true)
	end
end

-- Join and leave ----------------------------------------------------------------------------------

local function onPatchChanged(player: Player)
	if _states[player] then
		present(player, SeasonService.now())
	end
end

-- Join (Main, after ContestService.onJoin): the rollover, a due finale record and the missed days
-- (one update, writable sessions only), then the bed, the model, the attributes and the standings
-- mirror. A read-only session shows its Prize and never writes.
function SeasonService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return
	end
	local existing = _states[player]
	if existing then
		existing.patchChanged:Disconnect()
		removeModel(existing)
	end
	local t = SeasonService.now()
	local block = table.clone(profile.season)
	_states[player] = {
		block = block,
		bed = nil,
		model = nil,
		modelFace = FACE_PLAIN,
		modelLbs = 0,
		medal = SeasonCalendar.medalFor(storedLbs(block)),
		patchChanged = player:GetAttributeChangedSignal(Attr.PatchIndex):Connect(function()
			onPatchChanged(player)
		end),
	}
	settle(player, t, true)
	present(player, t)
	local state = _states[player]
	if state then
		mirrorPrize(player, state.block, t)
	end
	StandingsService.onJoin(player)
end

-- Leave (Main, after ContestService.clear): the model goes, the bed frees, the standings forget.
function SeasonService.clear(player: Player)
	local state = _states[player]
	_states[player] = nil
	if state then
		state.patchChanged:Disconnect()
		removeModel(state)
	end
	StandingsService.clear(player)
	assignBeds()
	writeBeds(SeasonService.now())
end

-- GardenService.init hands in its publish (the one writer of Coins) for the finale's coins.
function SeasonService.setPublisher(publish: (Player) -> ())
	_publishProfile = publish
end

-- Studio --------------------------------------------------------------------------------------

local function devState(): string
	local t = SeasonService.now()
	local players = {}
	for player, state in _states do
		players[player.Name] = {
			block = state.block,
			bed = if state.bed then state.bed.index else 0,
			model = if state.model then state.model:GetFullName() else "",
			modelFace = state.modelFace,
			shownLbs = shownLbs(state.block, t),
			medal = state.medal,
			ready = player:GetAttribute(Attr.PrizeReady),
			nextTendAt = player:GetAttribute(Attr.PrizeNextTendAt),
		}
	end
	local beds = {}
	for index, bed in _beds do
		local owner = bed.owner
		beds[tostring(index)] = if owner then owner.UserId else 0
	end
	local parked = 0
	for _, piece in _pieces do
		if piece.instance.Parent == _parked then
			parked += 1
		end
	end
	local _, state = SeasonCalendar.seasonAt(t)
	return HttpService:JSONEncode({
		now = t,
		real = os.time(),
		offset = _offset,
		state = state,
		week = ReplicatedStorage:GetAttribute(Attr.SeasonWeek),
		fairEvent = ReplicatedStorage:GetAttribute(Attr.FairEvent),
		dressing = _dressed,
		pieces = #_pieces,
		parked = parked,
		beds = beds,
		players = players,
	})
end

-- Clock <unix>: the dev clock at that time (nil or 0: back to real time), then one clock pass.
local function devClock(value: unknown): string
	if value == nil or value == 0 then
		_offset = 0
	else
		local at = wholeInRange(value, 1, math.huge)
		if at == nil then
			return "bad arguments"
		end
		_offset = at - os.time()
	end
	ReplicatedStorage:SetAttribute(Attr.SeasonClockOffset, if _offset ~= 0 then _offset else nil)
	clockPass()
	return "clock " .. tostring(SeasonService.now()) .. " offset " .. tostring(_offset)
end

-- Finale: the clock pass's finale and rollover step for every joined player now.
local function devFinale(): string
	local t = SeasonService.now()
	local lines: { string } = {}
	for player, state in _states do
		local before = state.block.finaleAt
		settle(player, t, false)
		local after = state.block
		local line = if after.finaleAt > 0 and before == 0
			then "recorded " .. tostring(after.finaleLbs) .. " lbs"
			else "nothing due"
		table.insert(lines, player.Name .. ": " .. line)
		present(player, t)
	end
	return if #lines > 0 then table.concat(lines, "; ") else "no players"
end

-- Harvest { player, crop, lbs, instantGrows }: a weigh into the weekly race as GardenService sends
-- it, with what happened and how long the call took (it must never wait for the store).
local function devHarvest(spec: unknown): string
	if type(spec) ~= "table" then
		return "bad arguments"
	end
	local fields = spec :: { [string]: unknown }
	local found = if type(fields.player) == "string"
		then Players:FindFirstChild(fields.player :: string)
		else nil
	local crop = if type(fields.crop) == "string"
		then Content.CropById[fields.crop :: string]
		else nil
	local lbs = wholeInRange(fields.lbs, 1, math.huge)
	local grows = wholeInRange(fields.instantGrows, 0, math.huge)
	local player = if found and found:IsA("Player") then found else nil
	if player == nil or crop == nil or lbs == nil or grows == nil then
		return "bad arguments"
	end
	local started = os.clock()
	local outcome = raceEntry(player, crop, lbs, grows, SeasonService.now())
	return string.format("%s in %.4f s", outcome, os.clock() - started)
end

-- Studio only; only Main's DevHooks (op Season) reaches it. Returns a short string.
function SeasonService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("SeasonService.dev is Studio only")
	end
	if op == DEV.State then
		return devState()
	elseif op == DEV.Clock then
		return devClock(first)
	elseif op == DEV.Finale then
		return devFinale()
	elseif op == DEV.Harvest then
		return devHarvest(first)
	end
	return "unknown op"
end

-- Init -------------------------------------------------------------------------------------------

local function checkConfig()
	local problems = SeasonCalendar.configProblems()
	assert(
		#problems == 0,
		"SeasonService: the season rows disagree: " .. table.concat(problems, "; ")
	)
	for _, messageId in MESSAGE do
		assert(
			Content.MessageIndex[messageId] ~= nil,
			"SeasonService: Content.Messages has no " .. messageId
		)
	end
	local jack = Content.MutationById[JACK_LOOK]
	local faceHex = if jack then jack.faceHex else nil
	assert(faceHex, "SeasonService: the " .. JACK_LOOK .. " look needs a faceHex")
	_jackFace = Color3.fromHex(faceHex)
	assert(
		Tuning.CheckSeconds > 0
			and Tuning.DressingCheckSeconds > 0
			and Tuning.ReachStuds > 0
			and Tuning.PrizeCoinsPerLb >= 0,
		"SeasonService: Season.CheckSeconds, DressingCheckSeconds and ReachStuds must be above 0"
	)
	assert(
		Balance.Visual.TemplateDiameterStuds > 0,
		"SeasonService: Visual.TemplateDiameterStuds must be above 0"
	)
end

-- Studio only: DevSeasonClock (a whole Unix time) sets the dev clock; any other value is ignored.
-- The offset attribute is cleared first everywhere, so a SeasonClockOffset saved into the place by
-- mistake can never shift the clients' season clock on a live server ("absent live").
local function readDevClock()
	ReplicatedStorage:SetAttribute(Attr.SeasonClockOffset, nil)
	if not RunService:IsStudio() then
		return
	end
	local value = ServerStorage:GetAttribute(DEV_CLOCK_ATTRIBUTE)
	if value == nil then
		return
	end
	local at = wholeInRange(value, 1, math.huge)
	if at == nil then
		warn(
			"SeasonService: "
				.. DEV_CLOCK_ATTRIBUTE
				.. " "
				.. tostring(value)
				.. " is not a whole Unix time; ignored"
		)
		return
	end
	_offset = at - os.time()
	ReplicatedStorage:SetAttribute(Attr.SeasonClockOffset, if _offset ~= 0 then _offset else nil)
end

local function resolveRuntime()
	local templates = ServerStorage:FindFirstChild(NAME.Templates)
	local found = if templates then templates:FindFirstChild(NAME.Template) else nil
	if found == nil or not found:IsA("Model") then
		error("SeasonService: ServerStorage.Templates.Pumpkin is missing")
	end
	_template = found :: Model
	_faces = if templates then templates:FindFirstChild(NAME.LanternFaces) else nil
	local runtime = workspace:FindFirstChild(NAME.Runtime)
	local folder = if runtime then runtime:FindFirstChild(NAME.Prize) else nil
	if folder == nil or not folder:IsA("Folder") then
		error("SeasonService: Workspace.Runtime.Prize is missing (Main makes it before init)")
	end
	_prizeFolder = folder :: Folder
	local missing: { string } = {}
	for index, face in Content.LanternFaces do
		if lanternFace(index) == nil then
			table.insert(missing, face.templateName)
		end
	end
	if #missing > 0 then
		warn(
			"SeasonService: not built yet, the Jack face stands in: Templates.LanternFaces."
				.. table.concat(missing, ", ")
		)
	end
end

-- The beds by tag PrizeBed and BedIndex; a missing bed is skipped quietly, a malformed one warned.
local function resolveBeds()
	for _, instance in CollectionService:GetTagged(Content.Tags.PrizeBed) do
		local index =
			wholeInRange(instance:GetAttribute(Attr.BedIndex), 1, Balance.Garden.PatchCount)
		local soil = if instance:IsA("Model") then childPart(instance, NAME.Soil) else nil
		local anchor = if instance:IsA("Model") then childPart(instance, NAME.TendAnchor) else nil
		if index and soil and anchor and _beds[index] == nil then
			_beds[index] = {
				index = index,
				model = instance :: Model,
				soil = soil,
				anchor = anchor,
				owner = nil,
			}
		else
			warnOnce(
				"bed " .. instance:GetFullName(),
				instance:GetFullName() .. " is not a usable PrizeBed (BedIndex, Soil, TendAnchor)"
			)
		end
	end
end

-- Checks the config, sets the Studio dev clock, finds the template, the faces, the Prize folder,
-- the beds and the dressing pieces, hands StandingsService the clock and the race-entry analytics,
-- publishes the season and the dressing, then binds the remotes and the clock pass. Main runs it
-- after StandingsService.init and before GardenService.init.
function SeasonService.init()
	if _initialized then
		return
	end
	_initialized = true
	checkConfig()
	readDevClock()
	resolveRuntime()
	resolveBeds()
	resolveDressing()
	writeArchSign()
	StandingsService.setClock(SeasonService.now)
	StandingsService.setEntryHook(function(player: Player, week: number)
		Analytics.custom(player, Analytics.Custom.WeekRaceEntered, week)
	end)
	local t = SeasonService.now()
	publishSeason(t)
	applyDressing(t, true)
	writeBeds(t)
	Remotes.Season_Tend.OnServerEvent:Connect(onTend)
	Remotes.Season_Face.OnServerEvent:Connect(onFace)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(SeasonService)
