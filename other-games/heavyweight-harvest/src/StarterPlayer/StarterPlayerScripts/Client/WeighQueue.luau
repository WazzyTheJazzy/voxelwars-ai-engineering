--!strict
-- WeighQueue: the harvest group and the queue in front of the weigh-in (architecture-v2 A2, B3, B4;
-- split out of WeighIn by architecture-v2-drop2 B9). It buffers a harvest's facts (rows 18-23,
-- RowComplete and ContestEntry) until Harvest closes the group, decides full or quick, starts a full
-- one through WeighIn.startFull, queues both kinds while a full moment runs (at most
-- WeighIn.QueueMax full ones wait; the rest play quick), and plays the quick moment itself: the
-- stamp over the plot (with the place medal when the harvest took a top-three place, never on a
-- first weigh-in; its width follows the weight text), the quick copy's short flight toward the
-- stage, the coins into the held purse. WeighIn calls afterFull (registered with
-- WeighIn.setAfterFull) when a full moment ends: the quick ones queued behind it stamp 0.2 s apart,
-- then the next full one starts. The server owns every number.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextService = game:GetService("TextService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local PumpkinLook = require(ReplicatedStorage.Shared.PumpkinLook)
local RibbonLadder = require(ReplicatedStorage.Shared.RibbonLadder)
local ClientState = require(script.Parent.ClientState)
local Fx = require(script.Parent.Fx)
local Hud = require(script.Parent.Hud)
local PatchView = require(script.Parent.PatchView)
local Sfx = require(script.Parent.Sfx)
local WeighIn = require(script.Parent.WeighIn)

type Weigh = WeighIn.Weigh
type Fact = { id: string, a: number?, b: number?, c: number?, d: number?, at: number }
type Quick = { model: Model, base: CFrame, start: number, arc: number }

local W = Balance.WeighIn
local Visual = Balance.Visual
local Motion = Balance.Motion

local ARC_SHAPE = 4 -- 4a(1 - a) peaks at 1 when a = 0.5 (GardenService's flight)
local QUICK_FADE_AT = 0.7 -- A2: the quick proxy arcs toward the stage, gone by 0.7 s
local QUICK_REACH = 0.35 -- the share of the way to the stage the quick proxy flies
local QUICK_COIN_SPRITES = 4 -- A2: 3-5 coins fly from the stamp
local STAMP_GAP_SECONDS = 0.2 -- A2: queued quick weigh-ins stamp 0.2 s apart after a full one
-- The stamp's size follows its weight text w (handoff 3; GM decision 14 #4): plain max(150, 60 + w),
-- placed (the medal shows) max(186, 94 + w), 48 tall; it pops from 0.6 of that size.
local STAMP_HEIGHT = 48
local STAMP_MIN_WIDTH, STAMP_TEXT_PAD = 150, 60
local STAMP_PLACED_MIN_WIDTH, STAMP_PLACED_TEXT_PAD = 186, 94
local STAMP_FROM_SHARE = 0.6
local STAMP_TEXT_SIZE = 24
local STAMP_TEXT_FONT = Enum.Font.LuckiestGuy
local STAMP_TEXT_BOX = Vector2.new(400, STAMP_HEIGHT)
local PODIUM_PLACES = 3 -- ranks 1-3 take a place medal
local PURSE_HOLDER = "Quick" -- Hud's named holder for a quick weigh-in's coins

local localPlayer = Players.LocalPlayer

local WeighQueue = {}

local _stamp: BillboardGui? = nil
local _facts: { Fact } = {}
local _queue: { Weigh } = {}
local _quick: { Quick } = {}
local _placeColors: { [number]: Color3 } = {} -- Content.ContestRibbons by place
for _, ribbon in Content.ContestRibbons do
	_placeColors[ribbon.place] = Color3.fromHex(ribbon.colorHex)
end

-- The queue -------------------------------------------------------------------------------------

-- One full moment at a time: a start that finds one running waits at the front of the queue.
local function startFull(weigh: Weigh)
	if not WeighIn.startFull(weigh) then
		table.insert(_queue, 1, weigh)
	end
end

local playQuick: (Weigh) -> ()

-- After a full moment: the quick ones queued behind it stamp 0.2 s apart, then the next full one.
local function afterFull()
	local delay = 0
	while _queue[1] and not _queue[1].full do
		task.delay(delay, playQuick, table.remove(_queue, 1) :: Weigh)
		delay += STAMP_GAP_SECONDS
	end
	local nextFull = table.remove(_queue, 1)
	if nextFull then
		task.delay(delay, startFull, nextFull)
	end
end

-- The quick moment ------------------------------------------------------------------------------

-- The quick stamp's place medal: a top-three place this harvest took, never on a first weigh-in.
-- True when it shows.
local function setStampMedal(stamp: BillboardGui, weigh: Weigh): boolean
	local placed = weigh.rank >= 1 and weigh.rank <= PODIUM_PLACES and not weigh.first
	local medal = ClientState.find(stamp, "Medal", "GuiObject")
	if medal == nil then
		return false
	end
	medal.Visible = placed
	if placed then
		local disc = ClientState.find(medal, "Disc", "GuiObject")
		local color = _placeColors[weigh.rank]
		if disc and color then
			disc.BackgroundColor3 = color
		end
		local label = ClientState.find(medal, "PlaceLabel", "TextLabel")
		if label then
			label.Text = tostring(weigh.rank)
		end
	end
	return placed
end

-- The stamp's full size for its weight text (decision 14 #4); a wider stamp when the medal shows.
local function stampSize(text: string, placed: boolean): Vector2
	local ok, bounds = pcall(
		TextService.GetTextSize,
		TextService,
		text,
		STAMP_TEXT_SIZE,
		STAMP_TEXT_FONT,
		STAMP_TEXT_BOX
	)
	local width = if ok then bounds.X else 0
	if placed then
		return Vector2.new(
			math.max(STAMP_PLACED_MIN_WIDTH, STAMP_PLACED_TEXT_PAD + width),
			STAMP_HEIGHT
		)
	end
	return Vector2.new(math.max(STAMP_MIN_WIDTH, STAMP_TEXT_PAD + width), STAMP_HEIGHT)
end

-- A quick moment releases only its own purse holder: a full moment that started meanwhile holds the
-- purse by its own (Weigh) until its coin flight (2.4 s) or its cleanup.
local function releaseQuick()
	Hud.releasePurse(PURSE_HOLDER)
end

function playQuick(weigh: Weigh)
	WeighIn.noteQuick(#weigh.rungs)
	Sfx.play("Harvest")
	WeighIn.hideOwnShow(QUICK_FADE_AT)
	local copy = weigh.copy
	if copy then
		-- the server flight's arc for this span (PumpkinLook.flightArcStuds, Drop 3)
		local base = copy:GetPivot()
		local offset = WeighIn.landingCFrame().Position - base.Position
		local arc = PumpkinLook.flightArcStuds(Vector3.new(offset.X, 0, offset.Z).Magnitude)
		table.insert(_quick, { model = copy, base = base, start = os.clock(), arc = arc })
	end
	local ref = ClientState.slotRef(weigh.slot)
	local soil = if ref then ref.soil else nil
	local template = _stamp
	if soil == nil then
		releaseQuick()
		return
	end
	local top = soil.Position + Vector3.new(0, soil.Size.Y / 2, 0)
	Fx.burst("DirtPuff", top, nil)
	if template then
		local stamp = template:Clone()
		stamp.Adornee = soil
		local text = ClientState.copy("StampLbs", { lbs = weigh.lbs })
		local weightLabel = ClientState.find(stamp, "WeightLabel", "TextLabel")
		if weightLabel then
			weightLabel.Text = text
		end
		local rosette = ClientState.find(stamp, "TierRosette", "ImageLabel")
		if rosette then
			rosette.Image = ClientState.ribbonImage(RibbonLadder.tierFor(weigh.lbs).ribbonId)
		end
		local size = stampSize(text, setStampMedal(stamp, weigh))
		stamp.Size = UDim2.fromOffset(
			math.round(size.X * STAMP_FROM_SHARE),
			math.round(size.Y * STAMP_FROM_SHARE)
		)
		stamp.Parent = localPlayer:FindFirstChildOfClass("PlayerGui")
		Fx.tween(stamp, "pop", { Size = UDim2.fromOffset(size.X, size.Y) })
		task.delay(W.StampSeconds, function()
			Fx.tween(stamp, "leave", { Size = UDim2.fromOffset(0, 0) })
			task.delay(Motion.LeaveSeconds, stamp.Destroy, stamp)
		end)
	end
	Hud.holdPurse(PURSE_HOLDER)
	local from = Fx.worldPoint(top + Vector3.new(0, Visual.TagGapStuds, 0)) or Vector2.zero
	Fx.fly(from, Hud.purseIcon(), nil, QUICK_COIN_SPRITES, W.CoinFlySeconds, releaseQuick)
end

-- Public ----------------------------------------------------------------------------------------

-- A harvest fact (WeighSlot, RibbonEarned, PersonalBest, FairRecord, IndexNew, FirstWeighIn,
-- RowComplete, ContestEntry), buffered until Harvest closes the group.
function WeighQueue.fact(id: string, a: number?, b: number?, c: number?, d: number?)
	table.insert(_facts, { id = id, a = a, b = b, c = c, d = d, at = os.clock() })
end

-- Harvest (a crop, b lbs, c coins, d mutation) closes the group: full or quick, now or queued.
function WeighQueue.harvest(a: number?, b: number?, _c: number?, d: number?)
	local crop = ClientState.rowAt(Content.Crops, a)
	if crop == nil or b == nil then
		table.clear(_facts)
		return
	end
	local weigh: Weigh = {
		slot = 0,
		crop = crop,
		mutation = ClientState.rowAt(Content.Mutations, d),
		lbs = b,
		rungs = {},
		best = false,
		record = false,
		indexNew = false,
		first = false,
		rowCoins = 0,
		full = false,
		copy = nil,
		rank = 0,
	}
	local now = os.clock()
	for _, fact in _facts do
		if now - fact.at <= W.FactMaxAgeSeconds then
			if fact.id == "WeighSlot" then
				weigh.slot = fact.a or 0
			elseif fact.id == "RibbonEarned" then
				table.insert(
					weigh.rungs,
					{ ordinal = fact.a or 0, lbs = fact.b or 0, bonus = fact.c or 0 }
				)
			elseif fact.id == "PersonalBest" then
				weigh.best = true
			elseif fact.id == "FairRecord" then
				weigh.record = true
			elseif fact.id == "IndexNew" then
				weigh.indexNew = true
			elseif fact.id == "FirstWeighIn" then
				weigh.first = true
			elseif fact.id == "RowComplete" then
				weigh.rowCoins = fact.b or 0
			elseif fact.id == "ContestEntry" then
				weigh.rank = fact.a or 0
			end
		end
	end
	table.clear(_facts)
	weigh.full = #weigh.rungs > 0
		or weigh.best
		or weigh.record
		or weigh.indexNew
		or weigh.first
		or weigh.rowCoins > 0
		or weigh.mutation ~= nil
	weigh.copy = PatchView.claimProxy(weigh.slot)
	if WeighIn.running() then
		local fullQueued = 0
		for _, queued in _queue do
			fullQueued += if queued.full then 1 else 0
		end
		weigh.full = weigh.full and fullQueued < W.QueueMax
		table.insert(_queue, weigh)
	elseif weigh.full then
		startFull(weigh)
	else
		playQuick(weigh)
	end
end

-- Every frame: the quick copies' short flight toward the stage and their fade.
function WeighQueue.onRender()
	local now = os.clock()
	for index = #_quick, 1, -1 do
		local quick = _quick[index]
		local t = now - quick.start
		local alpha = math.clamp(t / QUICK_FADE_AT, 0, 1) * QUICK_REACH
		local lift = ARC_SHAPE * alpha * (1 - alpha) * quick.arc
		quick.model:PivotTo(
			quick.base:Lerp(WeighIn.landingCFrame(), alpha) + Vector3.new(0, lift, 0)
		)
		local fade = math.clamp((t - W.LiftSeconds) / (QUICK_FADE_AT - W.LiftSeconds), 0, 1)
		for _, part in quick.model:GetDescendants() do
			if part:IsA("BasePart") then
				part.LocalTransparencyModifier = fade
			end
		end
		if t >= QUICK_FADE_AT then
			quick.model:Destroy()
			table.remove(_quick, index)
		end
	end
end

-- After WeighIn.init: the stamp template, and the queue step WeighIn runs after each full moment.
function WeighQueue.init()
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local ui = ClientState.find(assets, "Ui", "Folder")
	_stamp = ClientState.find(ui, "WeighStamp", "BillboardGui")
	WeighIn.setAfterFull(afterFull)
end

return WeighQueue
