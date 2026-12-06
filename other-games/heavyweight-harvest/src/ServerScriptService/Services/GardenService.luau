--!strict
-- GardenService: the six patches and everything that grows in them. It assigns patches (a seventh
-- player waits for one), places each owner at the gate, runs the one growth tick, handles the four
-- Garden remotes, rolls the mutation and pays the sale at harvest, keeps the Index, the personal
-- record and its ribbon ladder, spawns, scales and paints the runtime pumpkins (PumpkinLook), hands
-- each weigh to the fair's stage (StageService), and steps the tutorial.
--
-- publish(player) is the one writer of every profile-derived player attribute, the leaderstats, the
-- slot attributes of the owner's patch and its price signs; ShopService and MonetizationService call
-- it after their own updates. The patch attribute OwnerUserId and the player attribute PatchIndex
-- are written here too. Server time only (os.time()); every profile write is one PlayerData.update
-- with whole numbers. Every handler: RateLimiter, type, range, PatchIndex > 0, canWrite, state,
-- reach, one update, publish; it fails silently.
--
-- Drop 1 (architecture-v2 B10): a harvest pays each new ribbon rung inside the same update as the
-- sale and the record, then sends its facts in one group with Harvest last (B3); a join after an
-- absence sends WelcomeBack per grown pumpkin; only the next plot to buy shows its sign (the pass
-- plot's after the first weigh-in); a free patch shows its FreeDecor; Analytics logs every
-- committed transition. World and GUI pieces the other agents build (FreeDecor, PriceSignStakes,
-- the sign Title, the OwnerSign SubLabel, WeightTag v2) are optional here: a missing one is
-- reported in one warning and skipped, so a play session never stops on a decoration.
--
-- Drop 2 (architecture-v2-drop2 B2): the stage lives in StageService, moved with v99's behaviour
-- unchanged (the scale show and its attributes, the display, the Records Board and the server
-- record, the fair shouts, the hub signs). onHarvest calls StageService.startShow, pickShout and
-- recordWeigh in v1's order; clear calls StageService.clear.
--
-- Drop 2, the weigh-off (B10): after a harvest's update commits, the harvest hook (ContestService.enter,
-- registered at its init) enters the weight, and a rank adds ContestEntry to the harvest group before
-- Harvest. publish also writes the kept contest counts, HeaviestCrop and HeaviestMutation and the
-- owner's gate rail (RibbonRail, by exact path; nothing until its GUIs exist); refreshSlots writes
-- each slot's WaterGainLbs.
--
-- No static require cycle: ShopService, MonetizationService and ContestService require this module and
-- hand in their lookups at init (setNeverStuckCheck, setPassLookup, setHarvestHook); StageService
-- requires no service.
--
-- Drop 4 (architecture-v2-drop4, Script Modifications): the look pick multiplies each share by
-- SeasonService.lookMultiplier (a fair evening favours one look; the chance of any look is
-- unchanged) and its festival test reads SeasonService.now(); a held seed plants once its crop is
-- released (SeasonService.isReleased, buglist #1; isCropActive stays exported); after a harvest's
-- update commits, SeasonService.onHarvest takes the weekly race entry and the evening's weigh. This
-- module requires SeasonService (never the reverse) and hands it publish at init (setPublisher),
-- the one writer of the Grand Weigh-Off's coins. Studio only: dev("Roll", n) runs the look pick n
-- times (drill D14).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerStorage = game:GetService("ServerStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local Portraits = require(ReplicatedStorage.Shared.Config.Portraits)
local Products = require(ReplicatedStorage.Shared.Config.Products)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local RibbonLadder = require(ReplicatedStorage.Shared.RibbonLadder)
local Analytics = require(script.Parent.Analytics)
local PlayerData = require(script.Parent.PlayerData)
local PlayerSchema = require(script.Parent.PlayerSchema)
local RateLimiter = require(script.Parent.RateLimiter)
local SeasonService = require(script.Parent.SeasonService)
local StageService = require(script.Parent.StageService)

type Profile = PlayerData.Profile
type Slot = PlayerData.Slot
type Crop = Content.Crop
type Mutation = Content.Mutation
type Rung = RibbonLadder.Rung

-- A part a sign hides and shows, with the values it is shown with.
type Hideable = { part: BasePart, transparency: number, canCollide: boolean, canQuery: boolean }

type SlotRef = {
	index: number,
	model: Model,
	soil: BasePart,
	anchor: BasePart,
	signParts: { Hideable }, -- the PriceSign and its PriceSignStakes
	signGui: SurfaceGui?,
	titleLabel: TextLabel?,
	priceLabel: TextLabel?,
	signShown: boolean?, -- the state last written (nil before the first write)
}

type TagParts = {
	tag: BillboardGui,
	label: TextLabel?,
	bar: GuiObject?,
	fill: GuiObject?,
	ripeBadge: GuiObject?,
	tierRosette: ImageLabel?,
}

type Grown = { model: Model, cropId: string, scale: number, tag: TagParts? }

type DecorRef = { instance: Instance, home: Instance }

-- One item of a gate-rail face (architecture-v2-drop2 C4): the server writes its Visible, Picture and
-- CountLabel; the client owns its PopScale.
type RailItem = { frame: GuiObject, picture: ImageLabel?, countLabel: TextLabel? }

-- A face of the gate rail (RailFront toward the fair path, RailBack into the patch).
type RailFace = { gui: SurfaceGui, items: { [string]: RailItem } }

type PatchRef = {
	index: number,
	model: Model,
	arrival: BasePart,
	ownerLabel: TextLabel?,
	subLabel: TextLabel?,
	decor: { DecorRef }, -- FreeDecor (tag FreePatchDecor), shown while the patch is free
	slots: { [number]: SlotRef },
	owner: Player?,
	grown: { [number]: Grown },
	rail: { RailFace }, -- the gate rail's faces; none until the experience-designer builds them
}

-- What a harvest's update did. The mutator resets it at its top (the transform contract).
type HarvestOutcome = {
	applied: boolean,
	startCoins: number, -- the coins before the sale
	previousHeaviest: number, -- records.heaviestLbs before this harvest
	rungs: { Rung }, -- the ribbon rungs this harvest crossed and paid, ascending
	rowReward: number,
	newCard: boolean, -- the Index cell was empty
	firstWeighIn: boolean,
	firstHarvest: boolean, -- TutorialStep 1 or 2 -> 3
}

local Garden = Balance.Garden
local Visual = Balance.Visual
local Attr = Content.Attributes
local Steps = Content.TutorialSteps
local Text = Content.Text

local REMOTE_PLANT = "Garden_Plant"
local REMOTE_WATER = "Garden_Water"
local REMOTE_HARVEST = "Garden_Harvest"
local REMOTE_BOOST = "Garden_Boost"
local PASS_GROWTH = "Growth2x"
local PASS_EXTRA_SLOT = "ExtraSlot"
local PASS_BRASS_CAN = "BrassCan"
local FREE_SLOT = 1 -- slot 1 is always open; slot i (2..) needs i - 1 bought slots
local FIRST_BOUGHT_SLOT = FREE_SLOT + 1
local TOKENS_PER_BOOST = 1 -- an Instant Grow spends one token
local SLOT_KEY_PREFIX = "s" -- PlayerSchema slot keys s1..s5
local INDEX_KEY_SEPARATOR = ":" -- profile index keys "crop:column"
local INDEX_ATTRIBUTE_SEPARATOR = "_" -- attributes Idx_<crop>_<column>
local PLAIN_COLUMN_INDEX = 1 -- Balance.Index.Columns[1] is the no-mutation column
local MODEL_NAME_FORMAT = "P%d_S%d"
local SHOWCASE_NAME_FORMAT = "Showcase_%d"
local SECONDS_PER_MINUTE = 60
local PERCENT = 100
local NO_INDEX = 0 -- Ui_Notify: no mutation
local FAIR_RECORD_FLAG = 1 -- FairRecord's a
-- The instance names this service looks up (the map, the templates, the world GUIs). Names and
-- the economy constants live in tables: this chunk must stay under Luau's 200 locals per function.
local NAME = table.freeze({
	Runtime = "Runtime",
	Pumpkins = "Pumpkins",
	Showcase = "Showcase",
	Templates = "Templates",
	Template = "Pumpkin",
	FreeDecorStore = "FreePatchDecor", -- ServerStorage: the FreeDecor of claimed patches
	Body = "Body",
	WeightTag = "WeightTag",
	WeightLabel = "WeightLabel",
	GrowBar = "GrowBar",
	Fill = "Fill",
	RipeBadge = "RipeBadge",
	TierRosette = "TierRosette",
	Gate = "Gate",
	ArrivalPoint = "ArrivalPoint",
	OwnerSign = "OwnerSign",
	OwnerLabel = "OwnerLabel",
	SubLabel = "SubLabel",
	Soil = "Soil",
	PromptAnchor = "PromptAnchor",
	PriceSign = "PriceSign",
	PriceSignStakes = "PriceSignStakes",
	SignGui = "SignGui",
	SignTitle = "Title",
	PriceLabel = "PriceLabel",
	HumanoidRootPart = "HumanoidRootPart",
	RibbonRail = "RibbonRail",
	RailBoard = "RailBoard",
	RailFront = "RailFront",
	RailBack = "RailBack",
	RailItems = "Items",
	RailRibbon = "Ribbon",
	RailFirst = "First",
	RailSecond = "Second",
	RailThird = "Third",
	RailPicture = "Picture",
	RailCountLabel = "CountLabel",
})
-- The gate rail's faces, its items, and its rosette items in place order (1st, 2nd, 3rd:
-- contest.firsts, seconds, thirds).
local RAIL = table.freeze({
	Faces = { NAME.RailFront, NAME.RailBack },
	Items = { NAME.RailRibbon, NAME.RailFirst, NAME.RailSecond, NAME.RailThird },
	Places = { NAME.RailFirst, NAME.RailSecond, NAME.RailThird },
})
-- The economy events this service logs (Analytics): SKU prefixes, flows and the transaction type.
local ECONOMY = table.freeze({
	SaleSku = "Sale_",
	RibbonSku = "Ribbon_",
	IndexRowSku = "IndexRow_",
	BoostSku = "Boost",
	Source = Enum.AnalyticsEconomyFlowType.Source,
	Sink = Enum.AnalyticsEconomyFlowType.Sink,
	Gameplay = Enum.AnalyticsEconomyTransactionType.Gameplay,
})
local HIDDEN = 1 -- Transparency of a hidden part

-- The Content.Messages ids this service sends.
local MESSAGE = table.freeze({
	Harvest = "Harvest",
	RowComplete = "RowComplete",
	TutorialDone = "TutorialDone",
	PatchWaiting = "PatchWaiting",
	WeighSlot = "WeighSlot",
	RibbonEarned = "RibbonEarned",
	PersonalBest = "PersonalBest",
	FairRecord = "FairRecord",
	IndexNew = "IndexNew",
	FirstWeighIn = "FirstWeighIn",
	WelcomeBack = "WelcomeBack",
	ContestEntry = "ContestEntry",
})

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("GardenService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Garden_Plant = remoteEvent(REMOTE_PLANT),
	Garden_Water = remoteEvent(REMOTE_WATER),
	Garden_Harvest = remoteEvent(REMOTE_HARVEST),
	Garden_Boost = remoteEvent(REMOTE_BOOST),
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local GardenService = {}

local _initialized = false
local _template: Model? = nil
local _tagSize: UDim2? = nil
local _pumpkinsFolder: Folder? = nil
local _showcaseFolder: Folder? = nil
local _decorStore: Folder? = nil
local _patches: { PatchRef } = {}
local _patchOf: { [Player]: PatchRef } = {}
local _ready: { [Player]: boolean } = {} -- onJoin has run: the tick settles and renders them
local _waiting: { Player } = {} -- no patch free when they joined, in join order
local _tickAccumulator = 0
local _rng = Random.new()
local _indexColumns: { string } = {}
local _missingPieces: { [string]: number } = {} -- world and GUI pieces not built yet, by name
local _ownsPass: (Player, string) -> boolean = function(_player: Player, _key: string): boolean
	return false
end
local _checkNeverStuck: (Player) -> () = function(_player: Player) end
-- ContestService.enter once it inits: (player, lbs, cropIndex, mutationIndex) -> the entry's rank, or
-- nil when the harvest did not set or raise the player's entry. Until then nothing enters.
local _harvestHook: (Player, number, number, number) -> number? = function(
	_player: Player,
	_lbs: number,
	_cropIndex: number,
	_mutationIndex: number
): number?
	return nil
end

-- Helpers ------------------------------------------------------------------------------------------

local function noteMissing(piece: string)
	_missingPieces[piece] = (_missingPieces[piece] or 0) + 1
end

-- One warning at init for every optional piece the place does not have yet (or not of the class the
-- architecture names, such as a TierRosette that is not an ImageLabel).
local function warnMissingPieces()
	local pieces: { string } = {}
	for piece, count in _missingPieces do
		table.insert(pieces, piece .. " x" .. count)
	end
	if #pieces > 0 then
		table.sort(pieces)
		warn("GardenService: not built yet, skipped: " .. table.concat(pieces, ", "))
	end
end

local function setAttr(instance: Instance, name: string, value: any)
	if instance:GetAttribute(name) ~= value then
		instance:SetAttribute(name, value)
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

local function slotKey(index: number): string
	return SLOT_KEY_PREFIX .. tostring(index)
end

local function indexKey(cropId: string, column: string): string
	return cropId .. INDEX_KEY_SEPARATOR .. column
end

local function childPart(parent: Instance?, name: string): BasePart?
	local child = if parent then parent:FindFirstChild(name) else nil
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

local function guiChild(parent: Instance?, name: string): GuiObject?
	local child = if parent then parent:FindFirstChild(name, true) else nil
	if child and child:IsA("GuiObject") then
		return child
	end
	return nil
end

local function imageChild(parent: Instance?, name: string): ImageLabel?
	local child = if parent then parent:FindFirstChild(name, true) else nil
	if child and child:IsA("ImageLabel") then
		return child
	end
	return nil
end

local function childFolder(parent: Instance?, name: string): Folder?
	local child = if parent then parent:FindFirstChild(name) else nil
	if child and child:IsA("Folder") then
		return child
	end
	return nil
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

function GardenService.notify(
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

-- Every BasePart in target: target itself when it is one (a union), else its descendants (a Model
-- left behind by a failed union).
local function forEachPart(target: Instance?, callback: (BasePart) -> ())
	if target == nil then
		return
	end
	if target:IsA("BasePart") then
		callback(target)
	end
	for _, descendant in target:GetDescendants() do
		if descendant:IsA("BasePart") then
			callback(descendant)
		end
	end
end

-- The parts of target with the values they are shown with, so a sign can hide and come back.
local function hideableParts(target: Instance?): { Hideable }
	local list: { Hideable } = {}
	forEachPart(target, function(part: BasePart)
		table.insert(list, {
			part = part,
			transparency = part.Transparency,
			canCollide = part.CanCollide,
			canQuery = part.CanQuery,
		})
	end)
	return list
end

-- A hidden part is invisible and inert (no collision, no raycast hit); a shown one gets its values back.
local function setPartsShown(list: { Hideable }, shown: boolean)
	for _, item in list do
		local part = item.part
		local transparency = if shown then item.transparency else HIDDEN
		if part.Transparency ~= transparency then
			part.Transparency = transparency
		end
		local canCollide = shown and item.canCollide
		if part.CanCollide ~= canCollide then
			part.CanCollide = canCollide
		end
		local canQuery = shown and item.canQuery
		if part.CanQuery ~= canQuery then
			part.CanQuery = canQuery
		end
	end
end

-- The part that carries the WeightTag, the light and the particles.
local function bodyPart(model: Model): BasePart?
	local body = model:FindFirstChild(NAME.Body)
	if body == nil then
		return nil
	end
	if body:IsA("BasePart") then
		return body
	end
	if body:IsA("Model") and body.PrimaryPart then
		return body.PrimaryPart
	end
	local first = body:FindFirstChildWhichIsA("BasePart", true)
	if first and first:IsA("BasePart") then
		return first
	end
	return nil
end

-- The WeightTag v2 pieces the server writes (architecture-v2 B5), found by Name; any may be missing.
local function tagParts(model: Model): TagParts?
	local body = model:FindFirstChild(NAME.Body)
	local tag = if body then body:FindFirstChild(NAME.WeightTag) else nil
	if tag == nil or not tag:IsA("BillboardGui") then
		return nil
	end
	local bar = guiChild(tag, NAME.GrowBar)
	return {
		tag = tag,
		label = findLabel(tag, NAME.WeightLabel),
		bar = bar,
		fill = guiChild(bar, NAME.Fill),
		ripeBadge = guiChild(tag, NAME.RipeBadge),
		tierRosette = imageChild(tag, NAME.TierRosette),
	}
end

-- Growth, weight, ripeness ----------------------------------------------------------------------

local function cropOf(slot: Slot): Crop?
	if slot.crop == "" then
		return nil
	end
	return Content.CropById[slot.crop]
end

function GardenService.isCropActive(crop: Crop, at: number): boolean
	return (crop.availableFrom == 0 or at >= crop.availableFrom)
		and (crop.availableUntil == 0 or at < crop.availableUntil)
end

local function growthRate(player: Player): number
	return if _ownsPass(player, PASS_GROWTH) then Garden.PassGrowthRate else Garden.GrowthRate
end

-- The growth the slot holds once settled at now: the saved growth plus the gap since accruedAt at
-- the player's rate, the gap capped at Garden.OfflineCapSeconds (the cap per absence). Whole.
local function settledGrowth(slot: Slot, rate: number, now: number): number
	local gap = math.clamp(now - slot.accruedAt, 0, Garden.OfflineCapSeconds)
	return slot.growthSec + math.floor(gap * rate)
end

local function settledCopy(slot: Slot, rate: number, now: number): Slot
	local copy = table.clone(slot)
	copy.growthSec = settledGrowth(slot, rate, now)
	copy.accruedAt = now
	return copy
end

-- W = floor(K * sqrt(growth minutes)), whole lbs.
function GardenService.weightOf(slot: Slot, crop: Crop): number
	return math.floor(crop.growthK * math.sqrt(math.max(0, slot.growthSec) / SECONDS_PER_MINUTE))
end

-- Ripe: real age >= MinRipeAgeSeconds and the sale would at least repay the seed.
function GardenService.isRipe(slot: Slot, crop: Crop, now: number): boolean
	return now - slot.plantedAt >= Garden.MinRipeAgeSeconds
		and GardenService.weightOf(slot, crop) * crop.valuePerLb >= crop.seedPrice
end

local function ripePct(slot: Slot, crop: Crop, now: number): number
	if GardenService.isRipe(slot, crop, now) then
		return PERCENT
	end
	local ageFraction = math.clamp((now - slot.plantedAt) / Garden.MinRipeAgeSeconds, 0, 1)
	local valueFraction =
		math.clamp(GardenService.weightOf(slot, crop) * crop.valuePerLb / crop.seedPrice, 0, 1)
	return math.min(PERCENT - 1, math.floor(PERCENT * math.min(ageFraction, valueFraction)))
end

-- D = clamp(cbrt(W), MinDiameterStuds, MaxDiameterStuds) studs (PumpkinLook holds the rule).
function GardenService.diameterOf(lbs: number): number
	return PumpkinLook.diameterOf(lbs)
end

local function isUnlocked(player: Player, profile: Profile, index: number): boolean
	if index == FREE_SLOT then
		return true
	elseif index == Balance.Slots.PassSlot then
		return _ownsPass(player, PASS_EXTRA_SLOT)
	end
	local needed = index - FREE_SLOT
	return needed <= Balance.Slots.MaxBoughtSlots and profile.slotsBought >= needed
end

local function unlockedCount(player: Player, profile: Profile): number
	local count = 0
	for index = 1, Garden.SlotCount do
		if isUnlocked(player, profile, index) then
			count += 1
		end
	end
	return count
end

-- Models, tags, looks ----------------------------------------------------------------------------

-- The tier rosette image of a weight (Portraits, by RibbonLadder.tierFor), or "" when it has none.
local function tierImage(lbs: number): string
	local ribbon = Content.RibbonById[RibbonLadder.tierFor(lbs).ribbonId]
	return Portraits.image(if ribbon then Portraits.Items[ribbon.portrait] else nil)
end

-- The weigh-off rosette image of a place (Content.ContestRibbons, Portraits), or "" when it has none.
local function rosetteImage(place: number): string
	for _, row in Content.ContestRibbons do
		if row.place == place then
			return Portraits.image(Portraits.Items[row.portrait])
		end
	end
	return ""
end

local function setImage(image: ImageLabel?, content: string)
	if image and image.Image ~= content then
		image.Image = content
	end
end

-- The weight tag (architecture-v2 B5): the weight, the grow bar until ripe, then the Ripe badge and the
-- tier rosette; its size, distance and an explicit offset above the model top (ScaleTo scales
-- StudsOffsetWorldSpace, so it is rewritten after every ScaleTo, never assumed). The top is the stem
-- (TemplateDiameterStuds), or the stem rosette's top when it shows and stands higher. Each property is
-- written only when it changes; the client owns Details.Visible, CompactScale and WaterDrop.
local function updateTag(
	model: Model,
	parts: TagParts?,
	scale: number,
	lbs: number,
	pct: number,
	ripe: boolean
)
	if parts == nil then
		return
	end
	local tag = parts.tag
	local body = model:FindFirstChild(NAME.Body)
	if body and not body:IsA("BasePart") and tag.Adornee == nil then
		tag.Adornee = bodyPart(model)
	end
	local size = _tagSize
	if size and tag.Size ~= size then
		tag.Size = size
	end
	if tag.MaxDistance ~= Visual.TagMaxDistance then
		tag.MaxDistance = Visual.TagMaxDistance
	end
	if tag.StudsOffset ~= Vector3.zero then
		tag.StudsOffset = Vector3.zero
	end
	local topStuds = if lbs >= Visual.StemRosetteFromLbs
		then math.max(Visual.TemplateDiameterStuds, Visual.RosetteTopStuds)
		else Visual.TemplateDiameterStuds
	local offset =
		Vector3.new(0, (topStuds - Visual.BodyHeightStuds / 2) * scale + Visual.TagGapStuds, 0)
	if tag.StudsOffsetWorldSpace ~= offset then
		tag.StudsOffsetWorldSpace = offset
	end
	setText(parts.label, string.format(Text.WeightLbs, formatWhole(lbs)))
	setVisible(parts.bar, not ripe)
	local fill = parts.fill
	if fill then
		local fillSize = UDim2.new(pct / PERCENT, 0, fill.Size.Y.Scale, fill.Size.Y.Offset)
		if fill.Size ~= fillSize then
			fill.Size = fillSize
		end
		local color =
			Color3.fromHex(if ripe then Visual.RipeBarRipeHex else Visual.RipeBarGrowingHex)
		if fill.BackgroundColor3 ~= color then
			fill.BackgroundColor3 = color
		end
	end
	setVisible(parts.ripeBadge, ripe)
	local rosette = parts.tierRosette
	if rosette then
		setVisible(rosette, ripe)
		if ripe then
			local image = tierImage(lbs)
			if rosette.Image ~= image then
				rosette.Image = image
			end
		end
	end
end

local function newPumpkin(name: string, crop: Crop, lbs: number): (Model?, number)
	local template = _template
	if template == nil then
		return nil, 0
	end
	local model = template:Clone()
	model.Name = name
	PumpkinLook.apply(model, crop, nil)
	local scale = PumpkinLook.scaleFor(lbs)
	model:ScaleTo(scale)
	return model, scale
end

local function removeGrown(patch: PatchRef, index: number)
	local grown = patch.grown[index]
	if grown then
		patch.grown[index] = nil
		grown.model:Destroy()
	end
end

-- Spawn, re-spawn (crop changed) or step-scale the slot's model, then its tag and rosette.
local function renderGrown(
	patch: PatchRef,
	slotRef: SlotRef,
	crop: Crop,
	lbs: number,
	pct: number,
	ripe: boolean
)
	local grown = patch.grown[slotRef.index]
	if grown and (grown.cropId ~= crop.id or grown.model.Parent == nil) then
		removeGrown(patch, slotRef.index)
		grown = nil
	end
	if grown == nil then
		local folder = _pumpkinsFolder
		local name = string.format(MODEL_NAME_FORMAT, patch.index, slotRef.index)
		local model, scale = newPumpkin(name, crop, lbs)
		if model == nil or folder == nil then
			return
		end
		model:PivotTo(PumpkinLook.slotPivot(slotRef.soil, slotRef.anchor))
		model.Parent = folder
		grown = { model = model, cropId = crop.id, scale = scale, tag = tagParts(model) }
		patch.grown[slotRef.index] = grown
	end
	local current: Grown = grown :: Grown
	local target = PumpkinLook.scaleFor(lbs)
	if math.abs(target - current.scale) >= current.scale * Visual.ScaleStepFraction then
		current.model:ScaleTo(target)
		current.scale = target
	end
	updateTag(current.model, current.tag, current.scale, lbs, pct, ripe)
	PumpkinLook.setRosette(current.model, lbs)
end

-- The PriceSign, its stakes and its SignGui together; written only when the state changes.
local function setSignShown(slotRef: SlotRef, shown: boolean)
	if slotRef.signShown == shown then
		return
	end
	slotRef.signShown = shown
	setPartsShown(slotRef.signParts, shown)
	local gui = slotRef.signGui
	if gui then
		gui.Enabled = shown
	end
end

-- A locked bought slot shows its sign only when it is the next one to buy; the pass slot only once the
-- owner has PassSignAfterHarvests weigh-ins and only while the ExtraSlot pass is for sale (a real id).
local function signShownFor(profile: Profile, index: number, unlocked: boolean): boolean
	if unlocked then
		return false
	elseif index == Balance.Slots.PassSlot then
		return profile.records.harvests >= Balance.Slots.PassSignAfterHarvests
			and Products.PassByKey[PASS_EXTRA_SLOT] ~= nil
	end
	return index == FIRST_BOUGHT_SLOT + profile.slotsBought
end

local function resetSlotAttributes(slotRef: SlotRef)
	local model = slotRef.model
	setAttr(model, Attr.Unlocked, false)
	setAttr(model, Attr.Crop, "")
	setAttr(model, Attr.WeightLbs, 0)
	setAttr(model, Attr.Ripe, false)
	setAttr(model, Attr.RipePct, 0)
	setAttr(model, Attr.WaterReadyAt, 0)
	setAttr(model, Attr.InstantGrows, 0)
	setAttr(model, Attr.WaterGainLbs, 0)
end

-- The owner's slots from the profile: attributes, models, tags and price signs. Growth is shown
-- settled at now, so an Unsaved session still renders correctly. WaterGainLbs (architecture-v2-drop2
-- B5) is the weight one watering would add now (the Brass Can's seconds when owned); 0 when empty.
local function refreshSlots(player: Player, profile: Profile?)
	local patch = _patchOf[player]
	local data = profile or PlayerData.get(player)
	if patch == nil or data == nil then
		return
	end
	local now = os.time()
	local rate = growthRate(player)
	local waterSeconds = if _ownsPass(player, PASS_BRASS_CAN)
		then Garden.PassWaterSeconds
		else Garden.WaterSeconds
	for index, slotRef in patch.slots do
		local unlocked = isUnlocked(player, data, index)
		local slot = data.slots[slotKey(index)]
		local crop = if unlocked and slot then cropOf(slot) else nil
		local model = slotRef.model
		setSignShown(slotRef, signShownFor(data, index, unlocked))
		setAttr(model, Attr.Unlocked, unlocked)
		setAttr(model, Attr.WaterReadyAt, if slot then slot.waterReadyAt else 0)
		if slot and crop then
			local settled = settledCopy(slot, rate, now)
			local lbs = GardenService.weightOf(settled, crop)
			local ripe = GardenService.isRipe(settled, crop, now)
			local pct = ripePct(settled, crop, now)
			local watered = table.clone(settled)
			watered.growthSec += waterSeconds
			setAttr(model, Attr.Crop, crop.id)
			setAttr(model, Attr.WeightLbs, lbs)
			setAttr(model, Attr.Ripe, ripe)
			setAttr(model, Attr.RipePct, pct)
			setAttr(model, Attr.InstantGrows, slot.instantGrows)
			setAttr(model, Attr.WaterGainLbs, GardenService.weightOf(watered, crop) - lbs)
			renderGrown(patch, slotRef, crop, lbs, pct, ripe)
		else
			setAttr(model, Attr.Crop, "")
			setAttr(model, Attr.WeightLbs, 0)
			setAttr(model, Attr.Ripe, false)
			setAttr(model, Attr.RipePct, 0)
			setAttr(model, Attr.InstantGrows, 0)
			setAttr(model, Attr.WaterGainLbs, 0)
			removeGrown(patch, index)
		end
	end
end

local function setStat(stats: Instance, name: string, value: number)
	local stat = stats:FindFirstChild(name)
	if stat and stat:IsA("IntValue") and stat.Value ~= value then
		stat.Value = value
	end
end

local function publishPlayer(player: Player, profile: Profile)
	setAttr(player, Attr.Coins, profile.coins)
	setAttr(player, Attr.Heaviest, profile.records.heaviestLbs)
	setAttr(player, Attr.PumpkinsSold, profile.records.harvests)
	setAttr(player, Attr.GrowTokens, profile.growTokens)
	setAttr(player, Attr.TutorialStep, profile.tutorialStep)
	setAttr(player, Attr.SlotsUnlocked, unlockedCount(player, profile))
	setAttr(player, Attr.ShopWindowSeen, profile.shopWindow)
	setAttr(
		player,
		Attr.GiftReady,
		PlayerData.canWrite(player) and PlayerData.today() > profile.daily.lastDay
	)
	setAttr(player, Attr.GiftTile, profile.daily.tile)
	setAttr(player, Attr.ContestFirsts, profile.contest.firsts)
	setAttr(player, Attr.ContestSeconds, profile.contest.seconds)
	setAttr(player, Attr.ContestThirds, profile.contest.thirds)
	setAttr(player, Attr.ContestEntered, profile.contest.entered)
	setAttr(player, Attr.HeaviestCrop, profile.records.heaviestCrop)
	setAttr(player, Attr.HeaviestMutation, profile.records.heaviestMutation)
	for _, crop in Content.Crops do
		setAttr(player, Attr.SeedsPrefix .. crop.id, profile.seeds[crop.id] or 0)
		setAttr(player, Attr.ShopBoughtPrefix .. crop.id, profile.shopBought[crop.id] or 0)
		for _, column in _indexColumns do
			setAttr(
				player,
				Attr.IndexPrefix .. crop.id .. INDEX_ATTRIBUTE_SEPARATOR .. column,
				profile.index[indexKey(crop.id, column)] or 0
			)
		end
	end
	local stats = player:FindFirstChild(Attr.LeaderstatsFolder)
	if stats then
		setStat(stats, Attr.LeaderCoins, profile.coins)
		setStat(stats, Attr.LeaderHeaviest, profile.records.heaviestLbs)
	end
end

-- The patch's gate rail (architecture-v2-drop2 A10, B10), both faces: the highest ladder ribbon held
-- (from the first weigh-in), then the 1st, 2nd and 3rd rosettes, each shown from a count of 1 with
-- RailCount. The faces are on while an owner has a weigh-in or a rosette, and off for a free patch
-- (profile nil). Written on change only; nothing to write before the GUIs exist.
local function writeRail(patch: PatchRef, profile: Profile?)
	if #patch.rail == 0 then
		return
	end
	local harvests = 0
	local counts: { number } = {}
	if profile then
		harvests = profile.records.harvests
		counts = { profile.contest.firsts, profile.contest.seconds, profile.contest.thirds }
	end
	local anyRosette = false
	for _, count in counts do
		anyRosette = anyRosette or count > 0
	end
	local enabled = patch.owner ~= nil and profile ~= nil and (harvests >= 1 or anyRosette)
	for _, face in patch.rail do
		if face.gui.Enabled ~= enabled then
			face.gui.Enabled = enabled
		end
		if enabled and profile then
			local ribbon = face.items[NAME.RailRibbon]
			if ribbon then
				setVisible(ribbon.frame, harvests >= 1)
				setImage(ribbon.picture, tierImage(profile.records.heaviestLbs))
			end
			for place, itemName in RAIL.Places do
				local item = face.items[itemName]
				local count = counts[place] or 0
				if item then
					setVisible(item.frame, count > 0)
					setImage(item.picture, rosetteImage(place))
					setText(item.countLabel, string.format(Text.RailCount, formatWhole(count)))
				end
			end
		end
	end
end

-- Every profile-derived player attribute, the leaderstats, and the owner's slots, signs and gate rail.
function GardenService.publish(player: Player)
	if player.Parent ~= Players then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil then
		return
	end
	publishPlayer(player, profile)
	refreshSlots(player, profile)
	local patch = _patchOf[player]
	if patch then
		writeRail(patch, profile)
	end
end

-- Settle -------------------------------------------------------------------------------------------

-- Every planted slot's growth brought up to now at the player's current rate (each gap capped at
-- OfflineCapSeconds), accruedAt = now, lastSeen = now. One update; false when the session cannot
-- write. Called by the tick, at join (the offline credit), at leave, and before a 2x Growth pass
-- changes the rate.
function GardenService.settle(player: Player): boolean
	if not PlayerData.canWrite(player) then
		return false
	end
	local now = os.time()
	local rate = growthRate(player)
	return PlayerData.update(player, function(draft: Profile)
		for _, slot in draft.slots do
			if slot.crop ~= "" then
				slot.growthSec = settledGrowth(slot, rate, now)
				slot.accruedAt = now
			end
		end
		draft.lastSeen = now
	end)
end

-- Mutation ---------------------------------------------------------------------------------------

local function shareOf(mutation: Mutation, festival: boolean): number
	return if festival then mutation.shareFestival else mutation.shareAfter
end

-- The weighted pick of a look, in Mutations order: each share (shareFestival before FestivalEndsAt,
-- shareAfter from then on) times SeasonService.lookMultiplier, the running fair evening's for the
-- look it favours, else 1. Nil when every share is 0.
local function pickLook(festival: boolean): Mutation?
	local shares: { number } = {}
	local total = 0
	for index, mutation in Content.Mutations do
		local share = shareOf(mutation, festival) * SeasonService.lookMultiplier(mutation.id)
		shares[index] = share
		total += share
	end
	if total <= 0 then
		return nil
	end
	local pick = _rng:NextNumber() * total
	local last: Mutation? = nil
	for index, mutation in Content.Mutations do
		local share = shares[index]
		if share > 0 then
			last = mutation
			if pick < share then
				return mutation
			end
			pick -= share
		end
	end
	return last
end

-- The mutation of a harvest, decided by real age only (never growth). The account's
-- GuaranteedGoldenHarvest-th harvest is Golden once (second result true). Otherwise chance =
-- MaxChance * (1 - e^(-age / AgeTauSeconds)), then pickLook on the season clock (Drop 4: an evening
-- shifts which look comes up, never the chance).
function GardenService.rollMutation(profile: Profile, ageSeconds: number): (Mutation?, boolean)
	local tuning = Balance.Mutation
	if
		not profile.goldenDone
		and profile.records.harvests + 1 >= tuning.GuaranteedGoldenHarvest
	then
		return Content.MutationById[tuning.GuaranteedMutationId], true
	end
	local chance = tuning.MaxChance
		* (1 - math.exp(-math.max(0, ageSeconds) / tuning.AgeTauSeconds))
	if _rng:NextNumber() >= chance then
		return nil, false
	end
	return pickLook(SeasonService.now() < tuning.FestivalEndsAt), false
end

-- Tutorial ---------------------------------------------------------------------------------------

local function scheduleTutorialDone(player: Player)
	task.delay(Balance.Tutorial.DoneDelaySeconds, function()
		if player.Parent ~= Players or not PlayerData.canWrite(player) then
			return
		end
		local done = false
		local ok = PlayerData.update(player, function(draft: Profile)
			done = false
			if draft.tutorialStep == Steps.Replanted then
				draft.tutorialStep = Balance.Tutorial.DoneStep
				done = true
			end
		end)
		if ok and done then
			GardenService.notify(player, MESSAGE.TutorialDone)
			GardenService.publish(player)
		end
	end)
end

-- Remote handlers --------------------------------------------------------------------------------

local function withinReach(player: Player, slotRef: SlotRef): boolean
	local character = player.Character
	local root = if character then character:FindFirstChild(NAME.HumanoidRootPart) else nil
	if root == nil or not root:IsA("BasePart") then
		return false
	end
	return (root.Position - slotRef.anchor.Position).Magnitude <= Garden.ReachStuds
end

-- True when the player's character is within ReachStuds of their own slot's PromptAnchor.
function GardenService.isWithinReach(player: Player, slotIndex: number): boolean
	local patch = _patchOf[player]
	local slotRef = if patch then patch.slots[slotIndex] else nil
	return slotRef ~= nil and withinReach(player, slotRef)
end

-- The shared head of every Garden handler, after the rate limit: a whole slot index in range, a
-- patch, a writable session and the profile.
local function slotRequest(player: Player, slotIndex: unknown): (PatchRef?, number, Profile?)
	local index = wholeInRange(slotIndex, 1, Garden.SlotCount)
	local patch = _patchOf[player]
	if index == nil or patch == nil or not PlayerData.canWrite(player) then
		return nil, 0, nil
	end
	return patch, index, PlayerData.get(player)
end

local function onPlant(player: Player, slotIndex: unknown, seedIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_PLANT) then
		return
	end
	local cropIndex = wholeInRange(seedIndex, 1, #Content.Crops)
	if cropIndex == nil then
		return
	end
	local patch, index, profile = slotRequest(player, slotIndex)
	if patch == nil or profile == nil or not isUnlocked(player, profile, index) then
		return
	end
	local crop = Content.Crops[cropIndex]
	local now = os.time()
	local key = slotKey(index)
	if
		not SeasonService.isReleased(crop) -- a held seed plants forever once released (buglist #1)
		or profile.slots[key].crop ~= ""
		or (profile.seeds[crop.id] or 0) < 1
		or not withinReach(player, patch.slots[index])
	then
		return
	end
	local firstPlant = false
	local replanted = false
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		firstPlant = false
		replanted = false
		local target = draft.slots[key]
		local held = draft.seeds[crop.id] or 0
		if target.crop ~= "" or held < 1 then
			return
		end
		target.crop = crop.id
		target.plantedAt = now
		target.growthSec = 0
		target.accruedAt = now
		target.instantGrows = 0
		draft.seeds[crop.id] = if held > 1 then held - 1 else nil
		if draft.tutorialStep == Steps.Start then
			draft.tutorialStep = Steps.Planted
			firstPlant = true
		elseif draft.tutorialStep == Steps.Bought then
			draft.tutorialStep = Steps.Replanted
			replanted = true
		end
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	GardenService.publish(player) -- spawns the model at D = MinDiameterStuds
	if firstPlant then
		Analytics.onboarding(player, Analytics.Steps.FirstPlant)
	end
	if replanted then
		Analytics.onboarding(player, Analytics.Steps.Replant)
		scheduleTutorialDone(player)
	end
end

local function onWater(player: Player, slotIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_WATER) then
		return
	end
	local patch, index, profile = slotRequest(player, slotIndex)
	if patch == nil or profile == nil or not isUnlocked(player, profile, index) then
		return
	end
	local key = slotKey(index)
	local slot = profile.slots[key]
	local now = os.time()
	if
		slot.crop == ""
		or now < slot.waterReadyAt
		or not withinReach(player, patch.slots[index])
	then
		return
	end
	local seconds = if _ownsPass(player, PASS_BRASS_CAN)
		then Garden.PassWaterSeconds
		else Garden.WaterSeconds
	local firstWater = false
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		firstWater = false
		local target = draft.slots[key]
		if target.crop ~= slot.crop or now < target.waterReadyAt then
			return
		end
		target.growthSec += seconds
		target.waterReadyAt = now + Garden.WaterCooldownSeconds
		if draft.tutorialStep == Steps.Planted then
			draft.tutorialStep = Steps.Watered
			firstWater = true
		end
		applied = true
	end)
	if ok and applied then
		GardenService.publish(player)
		if firstWater then
			Analytics.onboarding(player, Analytics.Steps.FirstWater)
		end
	end
end

local function onBoost(player: Player, slotIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_BOOST) then
		return
	end
	local patch, index, profile = slotRequest(player, slotIndex)
	if patch == nil or profile == nil or not isUnlocked(player, profile, index) then
		return
	end
	local key = slotKey(index)
	local slot = profile.slots[key]
	if
		slot.crop == ""
		or profile.growTokens < TOKENS_PER_BOOST
		or slot.instantGrows >= Garden.MaxInstantGrowsPerPlanting
		or not withinReach(player, patch.slots[index])
	then
		return
	end
	local endingTokens = 0
	local applied = false
	local ok = PlayerData.update(player, function(draft: Profile)
		applied = false
		endingTokens = 0
		local target = draft.slots[key]
		if
			target.crop ~= slot.crop
			or draft.growTokens < TOKENS_PER_BOOST
			or target.instantGrows >= Garden.MaxInstantGrowsPerPlanting
		then
			return
		end
		target.growthSec += Garden.InstantGrowSeconds
		target.instantGrows += 1
		draft.growTokens -= TOKENS_PER_BOOST
		endingTokens = draft.growTokens
		applied = true
	end)
	if ok and applied then
		GardenService.publish(player)
		Analytics.tokens(
			player,
			ECONOMY.Sink,
			TOKENS_PER_BOOST,
			endingTokens,
			ECONOMY.Gameplay,
			ECONOMY.BoostSku
		)
	end
end

local function rowComplete(index: { [string]: number }, cropId: string): boolean
	for _, column in Balance.Index.Columns do
		if (index[indexKey(cropId, column)] or 0) <= 0 then
			return false
		end
	end
	return true
end

local function emptyHarvestOutcome(): HarvestOutcome
	return {
		applied = false,
		startCoins = 0,
		previousHeaviest = 0,
		rungs = {},
		rowReward = 0,
		newCard = false,
		firstWeighIn = false,
		firstHarvest = false,
	}
end

-- A harvest's coins in the order they were paid (the sale, each rung, the row), each with the running
-- balance, then the FirstHarvest funnel step.
local function logHarvest(player: Player, crop: Crop, coins: number, outcome: HarvestOutcome)
	local balance = outcome.startCoins + coins
	Analytics.coins(
		player,
		ECONOMY.Source,
		coins,
		balance,
		ECONOMY.Gameplay,
		ECONOMY.SaleSku .. crop.id
	)
	for _, rung in outcome.rungs do
		balance += rung.bonus
		Analytics.coins(
			player,
			ECONOMY.Source,
			rung.bonus,
			balance,
			ECONOMY.Gameplay,
			ECONOMY.RibbonSku .. rung.ribbonId
		)
	end
	if outcome.rowReward > 0 then
		balance += outcome.rowReward
		Analytics.coins(
			player,
			ECONOMY.Source,
			outcome.rowReward,
			balance,
			ECONOMY.Gameplay,
			ECONOMY.IndexRowSku .. crop.id
		)
	end
	if outcome.firstHarvest then
		Analytics.onboarding(player, Analytics.Steps.FirstHarvest)
	end
end

-- Harvest: settle, weigh, mutate from real age, sell, records and the ribbon rungs the weight crosses
-- (paid once each, in the same update), Index (and its row reward), clear the slot (waterReadyAt
-- kept), step the tutorial. Then the scale show (StageService.startShow), the weigh-off entry (the
-- harvest hook, ContestService.enter), the harvest group (facts, ContestEntry when the entry was set or
-- raised, then Harvest; one server call, no yield), the board and a shout (StageService.recordWeigh),
-- analytics and the never-stuck check.
local function onHarvest(player: Player, slotIndex: unknown)
	if not RateLimiter.allow(player, REMOTE_HARVEST) then
		return
	end
	local patch, index, profile = slotRequest(player, slotIndex)
	if patch == nil or profile == nil or not isUnlocked(player, profile, index) then
		return
	end
	local key = slotKey(index)
	local slot = profile.slots[key]
	local crop = cropOf(slot)
	if crop == nil or not withinReach(player, patch.slots[index]) then
		return
	end
	local now = os.time()
	local settled = settledCopy(slot, growthRate(player), now)
	if not GardenService.isRipe(settled, crop, now) then
		return
	end
	local lbs = GardenService.weightOf(settled, crop)
	local mutation, guaranteed = GardenService.rollMutation(profile, now - slot.plantedAt)
	local multiplier = if mutation then mutation.multiplier else 1
	local coins = math.floor(lbs * crop.valuePerLb * multiplier)
	local mutationId = if mutation then mutation.id else ""
	local column = if mutation then mutation.id else Balance.Index.Columns[PLAIN_COLUMN_INDEX]
	local cellKey = indexKey(crop.id, column)
	local outcome = emptyHarvestOutcome()
	local ok = PlayerData.update(player, function(draft: Profile)
		outcome = emptyHarvestOutcome()
		local target = draft.slots[key]
		if target.crop ~= crop.id or target.plantedAt ~= slot.plantedAt then
			return
		end
		local records = draft.records
		outcome.startCoins = draft.coins
		outcome.previousHeaviest = records.heaviestLbs
		draft.coins += coins
		records.harvests += 1
		records.coinsEarned += coins -- ribbon and row coins never count as coinsEarned
		if lbs > outcome.previousHeaviest then
			records.heaviestLbs = lbs
			records.heaviestCrop = crop.id
			records.heaviestMutation = mutationId
			local ribbonCoins = 0
			for _, rung in RibbonLadder.crossed(outcome.previousHeaviest, lbs) do
				table.insert(outcome.rungs, rung)
				ribbonCoins += rung.bonus
			end
			draft.coins += ribbonCoins
		end
		outcome.newCard = (draft.index[cellKey] or 0) <= 0
		draft.index[cellKey] = math.max(draft.index[cellKey] or 0, lbs)
		outcome.firstWeighIn = records.harvests == 1
		if guaranteed then
			draft.goldenDone = true
		end
		if not draft.rowsPaid[crop.id] and rowComplete(draft.index, crop.id) then
			draft.rowsPaid[crop.id] = true
			outcome.rowReward = crop.seedPrice * Balance.Index.RowRewardMultiplier
			draft.coins += outcome.rowReward
		end
		target.crop = ""
		target.plantedAt = 0
		target.growthSec = 0
		target.accruedAt = 0
		target.instantGrows = 0
		if draft.tutorialStep == Steps.Planted or draft.tutorialStep == Steps.Watered then
			draft.tutorialStep = Steps.Harvested
			outcome.firstHarvest = true
		end
		outcome.applied = true
	end)
	if not (ok and outcome.applied) then
		return
	end
	local grown = patch.grown[index]
	patch.grown[index] = nil -- the model leaves the slot for the scale
	local scale = if grown then grown.scale else PumpkinLook.scaleFor(lbs)
	StageService.startShow(
		player,
		if grown then grown.model else nil,
		if grown then grown.tag else nil,
		crop,
		mutation,
		lbs,
		scale
	)
	local cropIndex = Content.CropIndex[crop.id]
	local mutationIndex = if mutation then Content.MutationIndex[mutation.id] else NO_INDEX
	-- The weigh-off entry, after the show exists and before the group. The sale, the ribbons and the
	-- Index have committed already, so a failing hook costs only the entry.
	local hooked, hookRank = pcall(_harvestHook, player, lbs, cropIndex, mutationIndex)
	if not hooked then
		warn(
			"GardenService: the harvest hook failed for "
				.. player.Name
				.. ": "
				.. tostring(hookRank)
		)
	end
	local contestRank: number? = if hooked then hookRank else nil
	-- Drop 4: the weekly race entry and the fair evening's weigh, on the season clock, before the
	-- group. SeasonService never yields here (the race write runs in its own thread); a failure
	-- costs only the entry.
	local raced, raceError =
		pcall(SeasonService.onHarvest, player, crop, lbs, slot.instantGrows, SeasonService.now())
	if not raced then
		warn(
			"GardenService: the season's harvest record failed for "
				.. player.Name
				.. ": "
				.. tostring(raceError)
		)
	end
	local shoutId = StageService.pickShout(crop, mutation, guaranteed, lbs)
	-- The harvest group (architecture-v2 B3): the facts in this order, then Harvest last.
	GardenService.notify(player, MESSAGE.WeighSlot, index)
	for _, rung in outcome.rungs do
		GardenService.notify(player, MESSAGE.RibbonEarned, rung.ordinal, rung.lbs, rung.bonus)
	end
	if lbs > outcome.previousHeaviest and outcome.previousHeaviest > 0 then
		GardenService.notify(player, MESSAGE.PersonalBest, nil, lbs)
	end
	if shoutId == StageService.RecordShoutId then
		GardenService.notify(player, MESSAGE.FairRecord, FAIR_RECORD_FLAG, lbs)
	end
	if outcome.newCard then
		GardenService.notify(player, MESSAGE.IndexNew, cropIndex, nil, nil, mutationIndex)
	end
	if outcome.firstWeighIn then
		GardenService.notify(player, MESSAGE.FirstWeighIn, nil, lbs)
	end
	if outcome.rowReward > 0 then
		GardenService.notify(player, MESSAGE.RowComplete, cropIndex, outcome.rowReward)
	end
	if contestRank then
		GardenService.notify(player, MESSAGE.ContestEntry, contestRank, lbs)
	end
	GardenService.notify(player, MESSAGE.Harvest, cropIndex, lbs, coins, mutationIndex)
	StageService.recordWeigh(player, crop, mutation, lbs, shoutId)
	GardenService.publish(player)
	logHarvest(player, crop, coins, outcome)
	_checkNeverStuck(player)
end

-- Patches ----------------------------------------------------------------------------------------

local function writeOwnerSign(patch: PatchRef, text: string, sub: string)
	setText(patch.ownerLabel, text)
	local subLabel = patch.subLabel
	if subLabel then
		setText(subLabel, sub)
		setVisible(subLabel, sub ~= "")
	end
end

-- A patch's FreeDecor stands in it while the patch is free and waits in ServerStorage.FreePatchDecor
-- while someone owns it. Parent checks make every call idempotent.
local function setDecorShown(patch: PatchRef, shown: boolean)
	local store = _decorStore
	for _, item in patch.decor do
		local target = if shown then item.home else store
		if target and item.instance.Parent ~= target then
			item.instance.Parent = target
		end
	end
end

local function takePatch(patch: PatchRef, player: Player)
	patch.owner = player
	_patchOf[player] = patch
	setAttr(patch.model, Attr.OwnerUserId, player.UserId)
	writeOwnerSign(patch, string.format(Text.OwnerSign, player.DisplayName), "")
	setDecorShown(patch, false)
	setAttr(player, Attr.PatchIndex, patch.index)
end

-- Back to the free look: no models, OwnerUserId 0, the free-patch sign, no gate rail, the decor, empty
-- slots and no price signs.
local function releasePatch(patch: PatchRef)
	for index in patch.grown do
		removeGrown(patch, index)
	end
	patch.owner = nil
	setAttr(patch.model, Attr.OwnerUserId, 0)
	writeOwnerSign(patch, Text.OwnerSignEmpty, Text.OwnerSignEmptySub)
	writeRail(patch, nil)
	setDecorShown(patch, true)
	for _, slotRef in patch.slots do
		resetSlotAttributes(slotRef)
		setSignShown(slotRef, false)
	end
end

-- Assign the lowest free patch; with none free the player waits (PatchIndex 0) for the next one.
function GardenService.assignPatch(player: Player)
	if _patchOf[player] ~= nil or player.Parent ~= Players then
		return
	end
	for _, patch in _patches do
		if patch.owner == nil then
			takePatch(patch, player)
			return
		end
	end
	setAttr(player, Attr.PatchIndex, 0)
	if table.find(_waiting, player) == nil then
		table.insert(_waiting, player)
	end
end

-- Pivot the owner's character to their gate's ArrivalPoint (+ ArrivalHeightStuds), facing slot 1.
-- Runs in its own thread: it waits for the HumanoidRootPart and one Heartbeat after the spawn.
function GardenService.placeAtGate(player: Player, character: Model)
	task.spawn(function()
		local root = character:WaitForChild(NAME.HumanoidRootPart, Garden.ArrivalWaitSeconds)
		if root == nil then
			return
		end
		RunService.Heartbeat:Wait()
		local patch = _patchOf[player]
		if patch == nil or character.Parent == nil or player.Character ~= character then
			return
		end
		character:PivotTo(patch.arrival.CFrame + Vector3.new(0, Garden.ArrivalHeightStuds, 0))
	end)
end

local function promoteWaiting(patch: PatchRef)
	while #_waiting > 0 do
		local nextPlayer = table.remove(_waiting, 1)
		if nextPlayer and nextPlayer.Parent == Players then
			takePatch(patch, nextPlayer)
			local character = nextPlayer.Character
			if character then
				GardenService.placeAtGate(nextPlayer, character)
			end
			if _ready[nextPlayer] then
				GardenService.publish(nextPlayer)
			end
			return
		end
	end
end

-- Welcome back (architecture-v2 B10.7): after an absence of WelcomeBack.MinAwaySeconds or more, one
-- WelcomeBack(slot, lbs gained) per open slot whose crop is the one it held before the offline credit,
-- for a gain of WelcomeBack.MinGainLbs or more. before is the profile as loaded (before the settle);
-- after is the settled profile.
local function sendWelcomeBack(player: Player, before: Profile, after: Profile, now: number)
	if
		before.lastSeen <= 0
		or now - before.lastSeen < Balance.WelcomeBack.MinAwaySeconds
		or _patchOf[player] == nil
	then
		return
	end
	for index = 1, Garden.SlotCount do
		local key = slotKey(index)
		local oldSlot = before.slots[key]
		local newSlot = after.slots[key]
		local crop = if oldSlot
				and newSlot
				and oldSlot.crop == newSlot.crop
				and oldSlot.plantedAt == newSlot.plantedAt
			then cropOf(newSlot)
			else nil
		if crop and isUnlocked(player, after, index) then
			local gain = GardenService.weightOf(newSlot, crop)
				- GardenService.weightOf(oldSlot, crop)
			if gain >= Balance.WelcomeBack.MinGainLbs then
				GardenService.notify(player, MESSAGE.WelcomeBack, index, gain)
			end
		end
	end
end

-- After markReady and the pass check: the offline credit (settle, capped per absence), then the
-- models and every attribute, then the welcome-back floats. A player still waiting for a patch hears
-- PatchWaiting.
function GardenService.onJoin(player: Player)
	if player.Parent ~= Players then
		return
	end
	local before = PlayerData.get(player) -- the welcome-back snapshot, taken before the settle
	local settled = GardenService.settle(player)
	_ready[player] = true
	local profile = PlayerData.get(player)
	if profile and profile.tutorialStep == Steps.Replanted then
		scheduleTutorialDone(player)
	end
	if _patchOf[player] == nil then
		GardenService.notify(player, MESSAGE.PatchWaiting)
	end
	GardenService.publish(player)
	if settled and before and profile then
		sendWelcomeBack(player, before, profile, os.time())
	end
end

-- Leave (before PlayerData.release): the final settle, the player's models and scale show, then the
-- patch goes to the first waiting player, if any.
function GardenService.clear(player: Player)
	if _ready[player] then
		GardenService.settle(player)
	end
	_ready[player] = nil
	local waitingAt = table.find(_waiting, player)
	if waitingAt then
		table.remove(_waiting, waitingAt)
	end
	StageService.clear(player)
	local patch = _patchOf[player]
	if patch then
		_patchOf[player] = nil
		releasePatch(patch)
		promoteWaiting(patch)
	end
end

-- Hooks from the services that require this one.
function GardenService.setPassLookup(lookup: (Player, string) -> boolean)
	_ownsPass = lookup
end

function GardenService.setNeverStuckCheck(check: (Player) -> ())
	_checkNeverStuck = check
end

-- ContestService.init registers enter here (architecture-v2-drop2 B3.2).
function GardenService.setHarvestHook(hook: (Player, number, number, number) -> number?)
	_harvestHook = hook
end

-- The tick ---------------------------------------------------------------------------------------

local function onHeartbeat(dt: number)
	_tickAccumulator += dt
	if _tickAccumulator < Garden.TickSeconds then
		return
	end
	_tickAccumulator = 0
	for player in _ready do
		if player.Parent == Players then
			GardenService.settle(player)
			refreshSlots(player, nil)
		end
	end
end

-- Studio --------------------------------------------------------------------------------------

-- Showcase(lbs): Dev.ShowcaseCount static pumpkins of lbs on slot soil (unowned patches first) in
-- Workspace.Runtime.Showcase, for the playtester's performance test; 0 clears them.
local function devShowcase(lbs: unknown): string
	local weight = wholeInRange(lbs, 0, math.huge)
	local folder = _showcaseFolder
	if weight == nil then
		return "bad arguments"
	end
	if folder == nil then
		return "no showcase folder"
	end
	folder:ClearAllChildren()
	if weight == 0 then
		return "cleared"
	end
	local count = 0
	for _, wantOwned in { false, true } do
		for _, patch in _patches do
			if (patch.owner ~= nil) == wantOwned then
				for _, slotRef in patch.slots do
					if count < Balance.Dev.ShowcaseCount then
						count += 1
						local crop = Content.Crops[(count - 1) % #Content.Crops + 1]
						local name = string.format(SHOWCASE_NAME_FORMAT, count)
						local model, scale = newPumpkin(name, crop, weight)
						if model then
							model:PivotTo(PumpkinLook.slotPivot(slotRef.soil, slotRef.anchor))
							updateTag(model, tagParts(model), scale, weight, PERCENT, true)
							PumpkinLook.setRosette(model, weight)
							model.Parent = folder
						end
					end
				end
			end
		end
	end
	return "showcase " .. tostring(count) .. " at " .. tostring(weight) .. " lbs"
end

-- Roll(n): the weigh-in's own look pick (pickLook) n times on the season clock, as each look's
-- share in percent beside its expected share (its share x the evening's multiplier over the total).
local function devRoll(count: unknown): string
	local maxRolls = 1000000 -- the dev loop's bound, not a tunable
	local rolls = wholeInRange(count, 1, maxRolls)
	if rolls == nil then
		return "bad arguments"
	end
	local festival = SeasonService.now() < Balance.Mutation.FestivalEndsAt
	local counts: { [string]: number } = {}
	for _ = 1, rolls do
		local mutation = pickLook(festival)
		if mutation then
			counts[mutation.id] = (counts[mutation.id] or 0) + 1
		end
	end
	local total = 0
	for _, mutation in Content.Mutations do
		total += shareOf(mutation, festival) * SeasonService.lookMultiplier(mutation.id)
	end
	local parts = {
		string.format(
			"roll n=%d evening=%d festival=%s",
			rolls,
			SeasonService.fairEventIndex(),
			tostring(festival)
		),
	}
	for _, mutation in Content.Mutations do
		local weight = shareOf(mutation, festival) * SeasonService.lookMultiplier(mutation.id)
		local expected = if total > 0 then PERCENT * weight / total else 0
		local observed = PERCENT * (counts[mutation.id] or 0) / rolls
		table.insert(parts, string.format("%s=%.2f/%.2f", mutation.id, observed, expected))
	end
	return table.concat(parts, " ")
end

-- Studio only; only Main's DevHooks reaches it. Returns a short string.
function GardenService.dev(op: string, first: unknown): string
	if not RunService:IsStudio() then
		error("GardenService.dev is Studio only")
	end
	if op == "Showcase" then
		return devShowcase(first)
	elseif op == "Roll" then
		return devRoll(first)
	end
	return "unknown op"
end

-- Init -------------------------------------------------------------------------------------------

local function checkConfig()
	assert(
		#Balance.Slots.SlotPrices == Garden.SlotCount,
		"GardenService: Slots.SlotPrices needs one price per slot"
	)
	assert(
		Balance.Slots.PassSlot > FREE_SLOT + Balance.Slots.MaxBoughtSlots
			and Balance.Slots.PassSlot <= Garden.SlotCount,
		"GardenService: Slots.PassSlot must follow the bought slots"
	)
	assert(
		Balance.Slots.PassSignAfterHarvests >= 0,
		"GardenService: Slots.PassSignAfterHarvests must not be negative"
	)
	assert(
		Balance.Tutorial.DoneStep == Steps.Replanted + 1,
		"GardenService: Tutorial.DoneStep must follow TutorialSteps.Replanted"
	)
	for index = 1, Garden.SlotCount do
		assert(
			PlayerSchema.DEFAULTS.slots[slotKey(index)] ~= nil,
			"GardenService: PlayerSchema has no slot " .. index
		)
	end
	local columns: { [string]: boolean } = {}
	for _, column in Balance.Index.Columns do
		columns[column] = true
		table.insert(_indexColumns, column)
	end
	columns[Balance.Index.FestivalColumn] = true
	table.insert(_indexColumns, Balance.Index.FestivalColumn)
	for _, crop in Content.Crops do
		assert(
			crop.seedPrice > 0 and crop.growthK > 0 and crop.valuePerLb > 0,
			"GardenService: bad crop " .. crop.id
		)
		assert(crop.stockMin <= crop.stockMax, "GardenService: bad stock range for " .. crop.id)
	end
	for _, mutation in Content.Mutations do
		assert(
			columns[mutation.id],
			"GardenService: mutation " .. mutation.id .. " has no Index column"
		)
		assert(mutation.multiplier > 0, "GardenService: bad multiplier for " .. mutation.id)
		assert(
			mutation.blend <= 1
				and (if mutation.festival then mutation.blend >= 0 else mutation.blend > 0),
			"GardenService: mutation "
				.. mutation.id
				.. " needs a blend in 0..1 (above 0 unless festival)"
		)
		assert(
			type(mutation.fxKey) == "string"
				and mutation.fxKey ~= ""
				and Balance.Audio[mutation.soundKey] ~= nil,
			"GardenService: mutation "
				.. mutation.id
				.. " needs an fxKey and a Balance.Audio soundKey"
		)
		-- Every colour the scale show and the fallback particles paint, parsed at boot: a bad hex stops
		-- the boot in Studio instead of throwing after a paid harvest has committed.
		local lightHex = mutation.lightHex
		if lightHex then
			local _light = Color3.fromHex(lightHex)
		end
		local style = Content.ParticleStyles[mutation.particles]
		if style then
			local _particles = Color3.fromHex(style.colorHex)
		end
		for _, crop in Content.Crops do
			PumpkinLook.colors(crop, mutation)
		end
	end
	for _, crop in Content.Crops do
		PumpkinLook.colors(crop, nil) -- the plain look every planted pumpkin is painted with
	end
	local previousLbs = -1
	local rungs = 0
	for _, ribbon in Content.Ribbons do
		assert(
			ribbon.lbs % 1 == 0 and ribbon.lbs > previousLbs,
			"GardenService: Content.Ribbons needs whole lbs in ascending order at " .. ribbon.id
		)
		previousLbs = ribbon.lbs
		if ribbon.rung then
			rungs += 1
		end
	end
	assert(rungs > 0, "GardenService: Content.Ribbons has no rung")
	local ribbons = Balance.Ribbons
	assert(
		ribbons.CoinsPerRungLb >= 0
			and ribbons.GoldRepeatLbs % 1 == 0
			and ribbons.GoldRepeatLbs > 0
			and ribbons.MaxRungsPerHarvest % 1 == 0
			and ribbons.MaxRungsPerHarvest >= 1,
		"GardenService: bad Balance.Ribbons"
	)
	for _, messageId in MESSAGE do
		assert(
			Content.MessageIndex[messageId] ~= nil,
			"GardenService: Content.Messages has no " .. messageId
		)
	end
	assert(
		Content.MutationById[Balance.Mutation.GuaranteedMutationId] ~= nil,
		"GardenService: Mutation.GuaranteedMutationId is not a mutation"
	)
	for _, key in { PASS_GROWTH, PASS_EXTRA_SLOT, PASS_BRASS_CAN } do
		local found = false
		for _, row in Products.Passes do
			if row.key == key then
				found = true
			end
		end
		assert(found, "GardenService: Products.Passes has no row " .. key)
	end
end

-- The Ripe badge's words, written once on the template so every clone carries them.
local function writeRipeBadgeText(parts: TagParts)
	local badge = parts.ripeBadge
	if badge == nil then
		return
	end
	if badge:IsA("TextLabel") then
		badge.Text = Text.TagRipe
		return
	end
	local inner = badge:FindFirstChildWhichIsA("TextLabel", true)
	if inner and inner:IsA("TextLabel") then
		inner.Text = Text.TagRipe
	end
end

local function resolveRuntime()
	local templates = ServerStorage:FindFirstChild(NAME.Templates)
	local found = if templates then templates:FindFirstChild(NAME.Template) else nil
	if found == nil or not found:IsA("Model") then
		error("GardenService: ServerStorage.Templates.Pumpkin is missing")
	end
	local template = found :: Model
	_template = template
	local parts = tagParts(template)
	if parts then
		_tagSize = parts.tag.Size
		writeRipeBadgeText(parts)
		local present: { [string]: boolean } = {
			[NAME.WeightLabel] = parts.label ~= nil,
			[NAME.GrowBar] = parts.bar ~= nil,
			[NAME.Fill] = parts.fill ~= nil,
			[NAME.RipeBadge] = parts.ripeBadge ~= nil,
			[NAME.TierRosette] = parts.tierRosette ~= nil,
		}
		for name, isPresent in present do
			if not isPresent then
				noteMissing(NAME.WeightTag .. "." .. name)
			end
		end
	else
		warn("GardenService: the template has no Body.WeightTag; pumpkins show no weight tag")
	end
	local runtime = workspace:FindFirstChild(NAME.Runtime)
	_pumpkinsFolder = childFolder(runtime, NAME.Pumpkins)
	_showcaseFolder = childFolder(runtime, NAME.Showcase)
	assert(
		_pumpkinsFolder and _showcaseFolder,
		"GardenService: Workspace.Runtime folders are missing (Main makes them before init)"
	)
end

local function resolveSlot(instance: Instance, patch: PatchRef, index: number)
	local soil = childPart(instance, NAME.Soil)
	local anchor = childPart(instance, NAME.PromptAnchor)
	assert(
		soil and anchor,
		"GardenService: Patch" .. patch.index .. ".Slot" .. index .. " needs Soil and PromptAnchor"
	)
	assert(
		patch.slots[index] == nil,
		"GardenService: two slots tagged Patch" .. patch.index .. " slot " .. index
	)
	local sign = childPart(instance, NAME.PriceSign)
	local found = if sign then sign:FindFirstChild(NAME.SignGui, true) else nil
	local signGui = if found and found:IsA("SurfaceGui") then found else nil
	local signParts = hideableParts(sign)
	local titleLabel = findLabel(signGui, NAME.SignTitle)
	if sign then
		local stakes = instance:FindFirstChild(NAME.PriceSignStakes)
		if stakes then
			for _, item in hideableParts(stakes) do
				table.insert(signParts, item)
			end
		else
			noteMissing(NAME.PriceSignStakes)
		end
		if signGui and titleLabel == nil then
			noteMissing(NAME.PriceSign .. "." .. NAME.SignGui .. "." .. NAME.SignTitle)
		end
	end
	patch.slots[index] = {
		index = index,
		model = instance :: Model,
		soil = soil,
		anchor = anchor,
		signParts = signParts,
		signGui = signGui,
		titleLabel = titleLabel,
		priceLabel = findLabel(signGui, NAME.PriceLabel),
		signShown = nil,
	}
end

-- The gate rail's faces by their exact path, Gate.RibbonRail.RailBoard.<RailFront | RailBack>.Items.
-- <Ribbon | First | Second | Third> with Picture and CountLabel. A face or an item the
-- experience-designer has not built yet is left out, so writeRail writes nothing for it.
local function resolveRail(gate: Instance?): { RailFace }
	local faces: { RailFace } = {}
	local rail = if gate then gate:FindFirstChild(NAME.RibbonRail) else nil
	local board = if rail then rail:FindFirstChild(NAME.RailBoard) else nil
	if board == nil then
		return faces
	end
	for _, faceName in RAIL.Faces do
		local gui = board:FindFirstChild(faceName)
		local list = if gui then gui:FindFirstChild(NAME.RailItems) else nil
		if gui and gui:IsA("SurfaceGui") and list then
			local items: { [string]: RailItem } = {}
			for _, itemName in RAIL.Items do
				local frame = list:FindFirstChild(itemName)
				if frame and frame:IsA("GuiObject") then
					local picture = frame:FindFirstChild(NAME.RailPicture)
					local countLabel = frame:FindFirstChild(NAME.RailCountLabel)
					items[itemName] = {
						frame = frame,
						picture = if picture and picture:IsA("ImageLabel") then picture else nil,
						countLabel = if countLabel and countLabel:IsA("TextLabel")
							then countLabel
							else nil,
					}
				end
			end
			table.insert(faces, { gui = gui, items = items })
		end
	end
	return faces
end

local function resolvePatches()
	local byIndex: { [number]: PatchRef } = {}
	for _, instance in CollectionService:GetTagged(Content.Tags.Patch) do
		local index = wholeInRange(instance:GetAttribute(Attr.PatchIndex), 1, Garden.PatchCount)
		if index and instance:IsA("Model") then
			assert(
				byIndex[index] == nil,
				"GardenService: two Models tagged Patch with PatchIndex " .. index
			)
			local gate = instance:FindFirstChild(NAME.Gate)
			local arrival = childPart(gate, NAME.ArrivalPoint)
			assert(arrival, "GardenService: Patch" .. index .. ".Gate.ArrivalPoint is missing")
			local sign = if gate then gate:FindFirstChild(NAME.OwnerSign) else nil
			local subLabel = findLabel(sign, NAME.SubLabel)
			if subLabel == nil then
				noteMissing(NAME.OwnerSign .. "." .. NAME.SubLabel)
			end
			byIndex[index] = {
				index = index,
				model = instance,
				arrival = arrival,
				ownerLabel = findLabel(sign, NAME.OwnerLabel),
				subLabel = subLabel,
				decor = {},
				slots = {},
				owner = nil,
				grown = {},
				rail = resolveRail(gate),
			}
		end
	end
	for _, instance in CollectionService:GetTagged(Content.Tags.PatchSlot) do
		local patchIndex =
			wholeInRange(instance:GetAttribute(Attr.PatchIndex), 1, Garden.PatchCount)
		local slotIndex = wholeInRange(instance:GetAttribute(Attr.SlotIndex), 1, Garden.SlotCount)
		local patch = if patchIndex then byIndex[patchIndex] else nil
		if patch and slotIndex and instance:IsA("Model") then
			resolveSlot(instance, patch, slotIndex)
		end
	end
	for index = 1, Garden.PatchCount do
		local patch = byIndex[index]
		assert(patch, "GardenService: no Model tagged Patch with PatchIndex " .. index)
		for slotIndex = 1, Garden.SlotCount do
			assert(
				patch.slots[slotIndex],
				"GardenService: Patch" .. index .. " has no slot " .. slotIndex
			)
		end
		if patch.ownerLabel == nil then
			warn("GardenService: Patch" .. index .. ".Gate.OwnerSign has no OwnerLabel")
		end
		table.insert(_patches, patch)
	end
end

-- The free-patch decor (tag FreePatchDecor, attribute PatchIndex) and ServerStorage.FreePatchDecor,
-- where a claimed patch's decor waits. Each decor goes back to the parent it has now.
local function resolveDecor()
	local existing = ServerStorage:FindFirstChild(NAME.FreeDecorStore)
	local store: Folder
	if existing and existing:IsA("Folder") then
		store = existing
	else
		store = Instance.new("Folder")
		store.Name = NAME.FreeDecorStore
		store.Parent = ServerStorage
	end
	_decorStore = store
	for _, instance in CollectionService:GetTagged(Content.Tags.FreePatchDecor) do
		local index = wholeInRange(instance:GetAttribute(Attr.PatchIndex), 1, Garden.PatchCount)
		local patch = if index then _patches[index] else nil
		local home = instance.Parent
		if patch and home and home ~= store then
			table.insert(patch.decor, { instance = instance, home = home })
		end
	end
	for _, patch in _patches do
		if #patch.decor == 0 then
			noteMissing("FreeDecor")
		end
	end
end

-- The plot signs' words, written once: "New plot" over the coin price, or over the pass name on the
-- pass slot's sign.
local function writeSignTexts()
	local passName = ""
	for _, row in Products.Passes do
		if row.key == PASS_EXTRA_SLOT then
			passName = row.displayName
		end
	end
	for _, patch in _patches do
		for index, slotRef in patch.slots do
			if slotRef.signGui then
				setText(slotRef.titleLabel, Text.PlotSignTitle)
				setText(
					slotRef.priceLabel,
					if index == Balance.Slots.PassSlot
						then string.format(Text.PassSlotSign, passName)
						else string.format(
							Text.PlotSignPrice,
							formatWhole(Balance.Slots.SlotPrices[index])
						)
				)
			end
		end
	end
end

-- Checks the config, finds the template, the Runtime folders, the patches (by tag) and their decor,
-- resets every patch, writes the plot signs, hands SeasonService the publish, and binds the remotes
-- and the tick. Main runs it after StageService.init (the scale, the display, the board, the stall
-- sign) and SeasonService.init, before ShopService.init.
function GardenService.init()
	if _initialized then
		return
	end
	_initialized = true
	checkConfig()
	resolveRuntime()
	resolvePatches()
	resolveDecor()
	warnMissingPieces()
	for _, patch in _patches do
		releasePatch(patch)
	end
	writeSignTexts()
	SeasonService.setPublisher(GardenService.publish) -- the Grand Weigh-Off's coins
	Remotes.Garden_Plant.OnServerEvent:Connect(onPlant)
	Remotes.Garden_Water.OnServerEvent:Connect(onWater)
	Remotes.Garden_Harvest.OnServerEvent:Connect(onHarvest)
	Remotes.Garden_Boost.OnServerEvent:Connect(onBoost)
	RunService.Heartbeat:Connect(onHeartbeat)
end

return table.freeze(GardenService)
