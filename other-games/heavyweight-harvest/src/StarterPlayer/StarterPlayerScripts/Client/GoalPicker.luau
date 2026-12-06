--!strict
-- GoalPicker: the goal chip's brain (architecture-v2 A5, B9). It builds the candidates from the
-- attributes the server already publishes (FirstRibbon, Ribbon, Plot, Index; ComeBack from the
-- come-back beat), picks the highest standing (ties Ribbon, Plot, Index) and holds a shown goal
-- Goals.HoldSeconds, shows a done line for Goals.DoneShowSeconds and re-picks, runs the come-back
-- beat once per session, answers a chip tap, and keeps the onboarding trail (steps 0, 3 and 4).
-- Two rules keep the chip steady (A5, Game Master decision 2026-10-12): an Index row is a goal
-- only from Goals.IndexMinFound cards found, so a new player's lone Plain card never asks for a
-- look rolled at the weigh-in; and after the hold a shown, unfinished goal gives way only to a
-- challenger that reaches 100% or leads it by Goals.SwitchMargin. A Ribbon goal competes with the
-- best reached toward its rung (its standing), so a replant's sprout never drops it from the chip;
-- the same best so far is its ghost (architecture-v2-drop2 A9), which Hud draws as a pale fill and a
-- small flag, so a replant reads as a new pumpkin, not lost progress.
-- The first goal keeps its promise (A5, fix round 6): FirstRibbon ("Weigh your first pumpkin")
-- takes the ripeness of the own pumpkin closest to ripe as its progress and is done at the first
-- weigh-in, with the tier of Heaviest as its done line ("White ribbon earned!"); and a Plot goal
-- at 100% draws the chip tap's trail to its plot by itself, once per plot per session, when no
-- moment, panel or other trail is up.
-- The Prize Pumpkin Season (architecture-v2-drop4 A1, Script Modifications): the Prize goal is a
-- candidate while the season is open, onboarding is done, Season.IntroMinPumpkinsSold pumpkins were
-- weighed and the Prize can be planted or tended now (PrizeReady) at the own bed: "Plant your Prize
-- Pumpkin" or "Tend your Prize Pumpkin" at 100%, so it takes the chip at once (ties Ribbon, Prize,
-- Plot, Index). It is done when PrizeTendDays or PrizeTendsToday rises (DonePrizePlant, or
-- DonePrizeTend with the lbs the tend added); a tap draws the trail to the bed's TendAnchor, and
-- once a session that trail draws itself after Season.IntroIdleSeconds idle. The come-back beat
-- names the Prize Pumpkin (GoalBackPrize) once it was tended today.
-- It writes the chip's test hooks GoalKind, GoalProgress, GoalTarget; Hud draws the chip.
-- Drop 5 (architecture-v2-drop5 A12; rebase 185 A12 and Script Modifications; report 231a): the
-- FairCard goal comes from a card source the card module registers (setCardSource), so GoalPicker
-- never requires it (rebase 185 #4: Hud requires GoalPicker). It is a candidate while the source
-- shows it (the fair open, not paused, the card introduced and not full, or full by a punch whose
-- done line has not shown yet): "Fair Card · n of 3", a deep red bar of holes / FairCard.Holes, a
-- standing of FairCard.GoalBase + GoalPerHole x holes (1 during the introduction's spotlight and
-- once full); ties Ribbon, Prize, Plot, FairCard, Index. A tap opens the card panel. Its holes are
-- the source's (a punch's new hole shows at its pop), and a rise draws as reason "punch" (the
-- chip's count, a beat that keeps the row full). noteFairCardFull(prizeText) shows its done line
-- ("Full card! +3 Lumina seeds") for Goals.DoneShowSeconds once no moment runs, keeping the shown
-- goal until then (it waits through a round's result rather than dropping), then re-picks;
-- refresh() re-picks at once (the card's punch and introduction).
-- Drop 5.1 (buglist #31, #118; report 238; report 239 4.3): a tap opens what the chip names, and
-- always answers. The Fair Card opens its panel, the Index its satchel page, the come-back beat the
-- gift; the goals reached somewhere (the first weigh-in, a ribbon, the Prize Pumpkin, a plot) show
-- the way with Trail.press, which answers like a Find seeds press (the camera turns along the
-- way, else its dots pulse; already there, PlotSparkle bursts), where Trail.show drew a trail that
-- often showed nothing new. A Prize goal with no own bed found draws the way to the Prize Field's
-- arch (Map.FestivalField.Entrance.FieldArch), and a goal with no target bumps the chip (its
-- press already plays UiTap: ButtonFeel). A full Fair Card leaves the chip by A12's rule (the
-- candidate exists only while today's card is not full): its done line plays once, then the next
-- goal shows, and the card panel keeps the full card and tomorrow's prize. #91: from
-- LATE_PLANT_DAYS before the finale, the Prize plant goal reads GoalPrizePlantLate with the
-- finale's date, once Content.Copy has that row (until then, GoalPrizePlant as before).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local RibbonLadder = require(ReplicatedStorage.Shared.RibbonLadder)
local SeasonCalendar = require(ReplicatedStorage.Shared.SeasonCalendar)
local ClientState = require(script.Parent.ClientState)
local FairLife = require(script.Parent.FairLife)
local Fx = require(script.Parent.Fx)
local Satchel = require(script.Parent.Satchel)
local Trail = require(script.Parent.Trail)

type Crop = Content.Crop

export type Goal = {
	kind: string, -- "FirstRibbon" | "Ribbon" | "Prize" | "Plot" | "FairCard" | "Index" | "ComeBack"
	key: string, -- the goal's identity (kind and target)
	text: string,
	image: string,
	progress: number?, -- 0..1; nil draws no bar
	standing: number?, -- 0..1, what pick compares if set (Ribbon: best reached toward the rung)
	ghost: number?, -- 0..1, Ribbon: the best so far toward the rung (Hud's pale fill and flag)
	barColor: Color3?,
	pips: { boolean }?, -- Index: the row's four cards
	target: string | number, -- the GoalTarget test hook
	done: boolean,
	rungLbs: number?,
	ribbonName: string?,
	slot: number?,
	cropId: string?,
	column: string?,
	prizeDays: number?, -- Prize: PrizeTendDays, PrizeTendsToday and PrizeLbs when it was built
	prizeToday: number?,
	prizeLbs: number?,
	holes: number?, -- Drop 5, FairCard: the holes it shows
}

-- Drop 5 (rebase 185 A12): what the card module tells GoalPicker (setCardSource).
export type CardSource = {
	introduced: () -> boolean, -- CardIntroDay > 0, or the introduction played this session
	spotlightUntil: () -> number, -- os.clock() until which the card holds the chip (0: none)
	openPanel: () -> (), -- a chip tap: the card panel
	holes: () -> number, -- the holes the card shows now
	showing: () -> boolean, -- a FairCard goal may show now
}

local Attr = Content.Attributes
local Goals = Balance.Goals
local Steps = Content.TutorialSteps
local COLUMNS = Balance.Index.Columns

local TIE_ORDER: { [string]: number } = { Ribbon = 1, Prize = 2, Plot = 3, FairCard = 4, Index = 5 }
-- The Plot goal's bar, a deep gold (A5, fix round 6): 3.4:1 against the chip's track as drawn
-- (Progress #4a2e1a at 0.78 transparency over the cream Face #f3e3c3); #e2c25a was 1.1:1 there.
local PLOT_BAR = Color3.fromHex("#7a5a10")
-- FirstRibbon's bar, a burnt pumpkin orange: keep it at least 3:1 against the drawn track #cebb9e.
local RIPENESS_BAR = Color3.fromHex("#a8480c")
-- Drop 5 (A12): the FairCard goal's bar, fair red: 3.6:1 against the drawn track #cebb9e.
local FAIR_BAR = Color3.fromHex("#a3322a")
local FAIR_ITEM = "FairCard" -- Config.Portraits.Items.FairCard
local FAIR_KIND = "FairCard"
local MAX_STANDING = 1
local PATCH_RADIUS_STUDS = 40 -- A5: the come-back beat waits for the player in their own patch
local PERCENT = 100
local TRAIL_ONBOARDING = "Onboarding"
local TRAIL_GOAL = "Goal"
local TRAIL_PRIZE = "Prize" -- Drop 4: the trail to the own bed's TendAnchor
local PRIZE_ITEM = "Prize" -- Config.Portraits.Items.Prize
local SECONDS_PER_DAY = 86400 -- a calendar fact (DayMath's), not a tunable
-- Drop 5.1 (#31, #118, #91; report 239 4.3): the Prize Field's arch, a tap's way there without an
-- own bed; the chip's bump for a goal with no target (Hud's done pop); the late plant goal's
-- week, its Copy row and its date (#61's short form)
local FIELD_ARCH_PATH = { "FestivalField", "Entrance", "FieldArch" }
local TAP_BUMP_PEAK = 1.12
local LATE_PLANT_DAYS = 7
local COPY_LATE_PLANT = "GoalPrizePlantLate"
local LATE_DATE_FORMAT = "D MMM"

local GoalPicker = {}

local _chip: GuiObject? = nil
local _shown: Goal? = nil
local _shownAt = 0
local _doneUntil = 0
local _comeBack: Goal? = nil
local _comeBackUsed = false
local _rowCoins: { [string]: number } = {}
local _crops: { [number]: string } = {}
local _autoTarget: Instance? = nil
local _plotTrails: { [number]: boolean } = {} -- plots whose trail was drawn by itself (A5)
local _prizeTrailDrawn = false -- the Prize goal's trail drew itself this session (Drop 4 A1)
local _handlers: { (Goal, string) -> () } = {}
local _cardSource: CardSource? = nil -- Drop 5: the card module's (setCardSource)
local _cardFullText: string? = nil -- the full card's prize words while its done line waits

-- Candidates ------------------------------------------------------------------------------------

-- The first goal (A5, fix round 6): weigh the first pumpkin. Its progress is the ripeness of the
-- own planted pumpkin closest to ripe (the slot's RipePct; 0 with nothing planted, 1 when ripe),
-- so a full bar and a lit Weigh button say the same thing.
local function firstRibbon(): Goal
	local white = Content.Ribbons[1]
	local ripest = 0
	for slotIndex, ref in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		if state and state.crop ~= "" then
			ripest = math.max(ripest, ClientState.num(ref.model, Attr.RipePct))
		end
	end
	return {
		kind = "FirstRibbon",
		key = "FirstRibbon",
		text = ClientState.copy("GoalFirstRibbon"),
		image = ClientState.ribbonImage(white.id),
		progress = math.clamp(ripest / PERCENT, 0, 1),
		barColor = RIPENESS_BAR,
		target = "",
		done = false,
	}
end

-- The next rung above Heaviest; progress from the heaviest own growing pumpkin (else Heaviest).
-- Its standing keeps Heaviest while every growing pumpkin is lighter, so the goal competes with
-- the best reached toward its rung, not with a replant's sprout (A5: it stays up while it grows).
local function ribbonGoal(): Goal
	local heaviest = ClientState.pnum(Attr.Heaviest)
	local rung = RibbonLadder.nextAbove(heaviest)
	local growing = 0
	for slotIndex in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		if state and state.crop ~= "" then
			growing = math.max(growing, state.lbs)
		end
	end
	local ribbon = Content.RibbonById[rung.ribbonId]
	local best = math.clamp(math.max(growing, heaviest) / rung.lbs, 0, 1)
	return {
		kind = "Ribbon",
		key = "Ribbon:" .. rung.lbs,
		text = ClientState.copy("GoalRibbon", { lbs = rung.lbs }),
		image = ClientState.ribbonImage(rung.ribbonId),
		progress = math.clamp((if growing > 0 then growing else heaviest) / rung.lbs, 0, 1),
		standing = best,
		ghost = best,
		-- Gold's own #f2c230 is 1.12:1 on the drawn track and reads as empty: the deep Plot gold.
		barColor = if ribbon.id == "gold" then PLOT_BAR else Color3.fromHex(ribbon.colorHex),
		target = rung.lbs,
		done = false,
		rungLbs = rung.lbs,
		ribbonName = ribbon.displayName,
	}
end

-- The first locked bought plot (never the pass plot): Coins / its price.
local function plotGoal(): Goal?
	local slot = ClientState.nextBoughtSlot()
	if slot == 0 then
		return nil
	end
	local price = ClientState.slotPrice(slot)
	return {
		kind = "Plot",
		key = "Plot:" .. slot,
		text = ClientState.copy("GoalPlot", { coins = price }),
		image = ClientState.itemImage("Pass_ExtraSlot"),
		progress = math.clamp(ClientState.coins() / price, 0, 1),
		barColor = PLOT_BAR,
		target = price,
		done = false,
		slot = slot,
	}
end

-- The best Index row with Goals.IndexMinFound to 3 cards found (most found, then rarer, then
-- earlier in Crops); the missing card is the first empty column in Index.Columns order.
local function indexGoal(): Goal?
	local best: Crop? = nil
	local bestFound = 0
	for _, crop in Content.Crops do
		local found = 0
		for _, column in COLUMNS do
			if ClientState.idx(crop.id, column) > 0 then
				found += 1
			end
		end
		local better = best == nil
			or found > bestFound
			or (found == bestFound and crop.rarity > (best :: Crop).rarity)
		if found >= Goals.IndexMinFound and found < #COLUMNS and better then
			best, bestFound = crop, found
		end
	end
	if best == nil then
		return nil
	end
	local pips: { boolean } = {}
	local missing = COLUMNS[1]
	for index = #COLUMNS, 1, -1 do
		local has = ClientState.idx(best.id, COLUMNS[index]) > 0
		pips[index] = has
		if not has then
			missing = COLUMNS[index]
		end
	end
	local plain = missing == COLUMNS[1]
	local values = { crop = best.displayName, look = ClientState.lookName(missing) }
	return {
		kind = "Index",
		key = "Index:" .. best.id .. ":" .. missing,
		text = ClientState.copy(if plain then "GoalIndexPlain" else "GoalIndexLook", values),
		image = ClientState.cropImage(best.id, missing),
		progress = bestFound / #COLUMNS,
		pips = pips,
		target = Attr.IndexPrefix .. best.id .. "_" .. missing,
		done = false,
		cropId = best.id,
		column = missing,
	}
end

-- Drop 5.1 (#91, report 239 4.3): the unplanted Prize goal's words. From LATE_PLANT_DAYS before
-- the Grand Weigh-Off they name its date (GoalPrizePlantLate), once Content.Copy has that row.
local function plantWords(season: ClientState.SeasonInfo): string
	local row = season.row
	local late = row ~= nil
		and Content.Copy[COPY_LATE_PLANT] ~= nil
		and ClientState.seasonNow() >= row.finaleAt - LATE_PLANT_DAYS * SECONDS_PER_DAY
	local date = if late and row then ClientState.localTime(row.finaleAt, LATE_DATE_FORMAT) else ""
	if date ~= "" then
		return ClientState.copy(COPY_LATE_PLANT, { date = date })
	end
	return ClientState.copy("GoalPrizePlant")
end

-- Drop 4 (A1): the Prize goal while the season is open, past onboarding (Tutorial.DoneStep) and
-- Season.IntroMinPumpkinsSold weigh-ins, when the own bed stands and the server would take a tend
-- now (PrizeReady). 100%: it takes the chip at once.
local function prizeGoal(): Goal?
	local season = ClientState.season()
	if season.state ~= SeasonCalendar.States.Open then
		return nil
	end
	local seasoned = ClientState.step() >= Balance.Tutorial.DoneStep
		and ClientState.sold() >= Balance.Season.IntroMinPumpkinsSold
	local prize = ClientState.prize()
	local bed = ClientState.prizeBed()
	if not seasoned or not prize.ready or bed == nil then
		return nil
	end
	local planted = prize.tendDays > 0
	return {
		kind = "Prize",
		key = "Prize:" .. prize.tendDays .. ":" .. prize.tendsToday,
		text = if planted then ClientState.copy("GoalPrizeTend") else plantWords(season),
		image = ClientState.itemImage(PRIZE_ITEM),
		progress = 1,
		target = bed.index,
		done = false,
		prizeDays = prize.tendDays,
		prizeToday = prize.tendsToday,
		prizeLbs = prize.lbs,
	}
end

-- Drop 5 (A12): the Fair Card while its source shows it, holes / FairCard.Holes.
local function cardGoal(): Goal?
	local source = _cardSource
	if source == nil or not source.showing() then
		return nil
	end
	local total = Balance.FairCard.Holes
	local holes = math.clamp(source.holes(), 0, total)
	local standing = Balance.FairCard.GoalBase + Balance.FairCard.GoalPerHole * holes
	if holes >= total or os.clock() < source.spotlightUntil() then
		standing = MAX_STANDING
	end
	return {
		kind = FAIR_KIND,
		key = FAIR_KIND .. ":" .. ClientState.fairShared().day,
		text = ClientState.copy("GoalFairCard", { n = holes, total = total }),
		image = ClientState.itemImage(FAIR_ITEM),
		progress = holes / total,
		standing = math.min(standing, MAX_STANDING),
		barColor = FAIR_BAR,
		target = holes,
		done = false,
		holes = holes,
	}
end

local function candidates(): { Goal }
	if ClientState.sold() == 0 then
		return { firstRibbon() }
	end
	local list = { ribbonGoal() }
	for _, goal in { prizeGoal(), plotGoal(), cardGoal(), indexGoal() } :: { Goal? } do
		if goal then
			table.insert(list, goal)
		end
	end
	return list
end

-- What pick compares: a goal's standing when set (Ribbon: the best reached toward its rung), else
-- its progress.
local function standing(goal: Goal): number
	return goal.standing or goal.progress or 0
end

-- The highest standing wins (ties Ribbon, Plot, Index); the shown goal holds Goals.HoldSeconds
-- unless another candidate reaches 100%. After the hold, a shown goal that is unfinished and still
-- a candidate stays until the winner reaches 100% or leads its standing by Goals.SwitchMargin.
local function pick(list: { Goal }, now: number): Goal
	local shown = _shown
	if shown and not shown.done and now - _shownAt < Goals.HoldSeconds then
		local kept: Goal? = nil
		local otherFull = false
		for _, goal in list do
			if goal.key == shown.key then
				kept = goal
			elseif standing(goal) >= 1 then
				otherFull = true
			end
		end
		if kept and not otherFull then
			return kept
		end
	end
	local best = list[1]
	for _, goal in list do
		local value, bestValue = standing(goal), standing(best)
		local earlier = (TIE_ORDER[goal.kind] or 0) < (TIE_ORDER[best.kind] or 0)
		if value > bestValue or (value == bestValue and earlier) then
			best = goal
		end
	end
	local challenger = standing(best)
	if shown and not shown.done and best.key ~= shown.key and challenger < 1 then
		for _, goal in list do
			if goal.key == shown.key and challenger - standing(goal) < Goals.SwitchMargin then
				return goal -- the shown goal, at its progress now
			end
		end
	end
	return best
end

-- Done lines ------------------------------------------------------------------------------------

local function isDone(goal: Goal): boolean
	if goal.kind == "FirstRibbon" then
		return ClientState.sold() >= 1 -- the first weigh-in (A5, fix round 6)
	elseif goal.kind == "Ribbon" then
		return ClientState.pnum(Attr.Heaviest) >= (goal.rungLbs or math.huge)
	elseif goal.kind == "Plot" then
		local state = ClientState.slot(goal.slot or 0)
		return state ~= nil and state.unlocked
	elseif goal.kind == "Prize" then
		local prize = ClientState.prize()
		return prize.tendDays > (goal.prizeDays or 0) or prize.tendsToday > (goal.prizeToday or 0)
	elseif goal.kind == "Index" then
		local cropId = goal.cropId or ""
		return ClientState.idx(cropId, goal.column or "") > 0 or _rowCoins[cropId] ~= nil
	end
	return false
end

local function doneView(goal: Goal): Goal
	local view = table.clone(goal)
	view.done = true
	view.progress = if goal.progress then 1 else nil
	if goal.kind == "FirstRibbon" then
		-- The tier the first weigh-in reached: White below the first rung, else that rung.
		local heaviest = ClientState.pnum(Attr.Heaviest)
		local tier = Content.RibbonById[RibbonLadder.tierFor(heaviest).ribbonId]
		view.text = ClientState.copy("DoneRibbon", { ribbon = tier.displayName })
	elseif goal.kind == "Ribbon" then
		view.text = ClientState.copy("DoneRibbon", { ribbon = goal.ribbonName or "" })
	elseif goal.kind == "Plot" then
		view.text = ClientState.copy("DonePlot")
	elseif goal.kind == "Prize" then
		-- The shown weight already holds the missed days, so its rise is the tend's own gain.
		local gained = math.max(0, ClientState.prize().lbs - (goal.prizeLbs or 0))
		view.text = if (goal.prizeDays or 0) == 0
			then ClientState.copy("DonePrizePlant")
			else ClientState.copy("DonePrizeTend", { lbs = gained })
	else
		local cropId = goal.cropId or ""
		local crop = ClientState.cropName(cropId)
		local column = goal.column or ""
		local rowCoins = _rowCoins[cropId]
		_rowCoins[cropId] = nil
		view.text = if rowCoins
			then ClientState.copy("DoneRow", { crop = crop, coins = rowCoins })
			elseif column == COLUMNS[1] then ClientState.copy("DoneCardPlain", { crop = crop })
			else ClientState.copy(
				"DoneCard",
				{ look = ClientState.lookName(column), crop = crop }
			)
	end
	return view
end

local function show(goal: Goal, reason: string)
	_shown = goal
	local chip = _chip
	if chip then
		ClientState.setHook(chip, Attr.GoalKind, goal.kind)
		local progress = math.floor((goal.progress or 0) * PERCENT + 0.5)
		ClientState.setHook(chip, Attr.GoalProgress, progress)
		ClientState.setHook(chip, Attr.GoalTarget, goal.target)
	end
	for _, handler in _handlers do
		task.spawn(handler, goal, reason)
	end
end

-- The profile's attributes are in. DataState turns Ready before GardenService.onJoin publishes
-- them (Main.joinData: markReady, then the pass checks, which yield on a live server), and until
-- then PumpkinsSold reads 0 for everyone: a returning player would get FirstRibbon and, once
-- PumpkinsSold arrives, its done line ("Gold ribbon earned!") with the GoalDone chime.
local function published(): boolean
	return Players.LocalPlayer:GetAttribute(Attr.PumpkinsSold) ~= nil
end

-- Drop 5 (A12): the full card's done line.
local function cardDoneView(prizeText: string): Goal
	return {
		kind = FAIR_KIND,
		key = FAIR_KIND .. ":done",
		text = ClientState.copy("DoneFairCard", { prize = prizeText }),
		image = ClientState.itemImage(FAIR_ITEM),
		progress = 1,
		barColor = FAIR_BAR,
		target = Balance.FairCard.Holes,
		done = true,
		holes = Balance.FairCard.Holes,
	}
end

local function evaluate()
	local now = os.clock()
	local shown = _shown
	if now < _doneUntil or not ClientState.isReady() or not published() then
		return
	end
	-- Drop 5: the full card's done line waits for no moment; the shown goal stays until then
	local fullText = _cardFullText
	if fullText then
		if not ClientState.busy() then
			_cardFullText = nil
			_doneUntil = now + Goals.DoneShowSeconds
			show(cardDoneView(fullText), "done")
		end
		return
	end
	if shown and not shown.done and isDone(shown) then
		if not ClientState.busy() then -- a moment holds the chip aside; the done line waits for it
			_doneUntil = now + Goals.DoneShowSeconds
			show(doneView(shown), "done")
		end
		return
	end
	local goal = _comeBack or pick(candidates(), now)
	if shown == nil or shown.done or shown.key ~= goal.key then
		_shownAt = now
		show(goal, "new")
	elseif
		goal.text ~= shown.text
		or goal.progress ~= shown.progress
		or goal.ghost ~= shown.ghost
		or goal.image ~= shown.image
	then
		-- Drop 5 (rebase 185): a FairCard goal whose holes rose is the punch's count, a beat
		local punched = goal.kind == FAIR_KIND and (goal.holes or 0) > (shown.holes or 0)
		show(goal, if punched then "punch" else "update")
	end
end

-- The come-back beat and the trails -----------------------------------------------------------

local function comeBackDue(): boolean
	if _comeBackUsed or not ClientState.canAct() or ClientState.busy() then
		return false
	end
	if ClientState.sessionSeconds() < Goals.ComeBackSessionSeconds then
		return false
	end
	local arrival = ClientState.patch().arrival
	if ClientState.openPanelName() ~= nil or arrival == nil then
		return false
	end
	if ClientState.flatDistance(arrival.Position) > PATCH_RADIUS_STUDS then
		return false
	end
	for slotIndex in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		if state and state.unlocked and (state.crop == "" or state.ripe) then
			return false
		end
	end
	return true
end

-- Drop 4: GoalBackPrize ("Your Prize Pumpkin grows again tomorrow") only while it is true: the
-- season open and the next UTC day starting before the Grand Weigh-Off closes tends. On the
-- finale's own day, and after it, the Prize Pumpkin has no tomorrow.
local function prizeGrowsTomorrow(): boolean
	local season = ClientState.season()
	local row = season.row
	if row == nil or season.state ~= SeasonCalendar.States.Open then
		return false
	end
	local today = math.floor(ClientState.seasonNow() / SECONDS_PER_DAY)
	return (today + 1) * SECONDS_PER_DAY < row.finaleAt
end

-- The host strolls at the gate; the chip names tomorrow: the Prize Pumpkin once it was tended today
-- and it grows again tomorrow (Drop 4), else the rarest moon crop growing, else tomorrow's gift,
-- else the waiting gift. Never a mutation (they are rolled at harvest).
local function startComeBack()
	_comeBackUsed = true
	FairLife.comeBackStroll(ClientState.patch().hostMark)
	local moon: Crop? = nil
	for slotIndex in ClientState.slotRefs() do
		local state = ClientState.slot(slotIndex)
		local crop = if state then Content.CropById[state.crop] else nil
		if crop and crop.moon and (moon == nil or crop.rarity > moon.rarity) then
			moon = crop
		end
	end
	local goal: Goal =
		{ kind = "ComeBack", key = "ComeBack", text = "", image = "", target = "", done = false }
	local prize = ClientState.prize()
	if prize.tendDays > 0 and prize.tendsToday > 0 and prizeGrowsTomorrow() then
		goal.text = ClientState.copy("GoalBackPrize")
		goal.image = ClientState.itemImage(PRIZE_ITEM)
	elseif moon then
		goal.text = ClientState.copy("GoalBackCrop", { crop = moon.displayName })
		goal.image = ClientState.cropImage(moon.id)
	elseif not ClientState.giftReady() then
		local gift = Content.GiftTiles[ClientState.giftTile() % #Content.GiftTiles + 1]
		local crop = ClientState.cropName(gift.cropId or "")
		goal.image = ClientState.itemImage("GiftBox")
		goal.text = if gift.coins
			then ClientState.copy("GoalBackCoins", { coins = gift.coins })
			elseif gift.seeds == 1 then ClientState.copy("GoalBackSeed", { crop = crop })
			else ClientState.copy("GoalBackSeeds", { n = gift.seeds or 0, crop = crop })
	else
		goal.text = ClientState.copy("GoalGiftWaiting")
		goal.image = ClientState.itemImage("GiftBox")
	end
	_comeBack = goal
	evaluate()
end

local function firstSlot(test: (ClientState.SlotState) -> boolean): Instance?
	for slotIndex = 1, Balance.Garden.SlotCount do
		local state = ClientState.slot(slotIndex)
		local ref = ClientState.slotRef(slotIndex)
		if state and ref and state.unlocked and test(state) then
			return ref.model
		end
	end
	return nil
end
local function isEmpty(state: ClientState.SlotState): boolean
	return state.crop == ""
end

-- Where onboarding points now: a plot to plant (the stall when the bag is empty), the ripe or
-- growing pumpkin, or the stall after the first weigh-in.
local function onboardingTarget(): Instance?
	local step = ClientState.step()
	local seeds = ClientState.totalSeeds() > 0
	if step == Steps.Harvested or ((step == Steps.Start or step == Steps.Bought) and not seeds) then
		return ClientState.customerMark()
	elseif step == Steps.Planted or step == Steps.Watered then
		return firstSlot(function(state: ClientState.SlotState): boolean
			return state.ripe
		end) or firstSlot(function(state: ClientState.SlotState): boolean
			return state.crop ~= ""
		end)
	end
	return firstSlot(isEmpty)
end

-- The onboarding trail (steps 0, 3 and 4): shown once per target; it hides on arrival.
local function updateOnboardingTrail()
	local step = ClientState.step()
	local guiding = step == Steps.Start or step == Steps.Harvested or step == Steps.Bought
	local target = if guiding and ClientState.canAct() then onboardingTarget() else nil
	if target == _autoTarget or ClientState.busy() then
		return
	end
	_autoTarget = target
	if target then
		Trail.show(target, TRAIL_ONBOARDING)
	else
		Trail.hide(TRAIL_ONBOARDING)
	end
end

-- The way to a plot (A5 tap table): its PriceSign, else its model.
local function plotTarget(slot: number): Instance?
	local ref = ClientState.slotRef(slot)
	return if ref then ref.sign or ref.model else nil
end

-- An affordable plot shows the way (A5, fix round 6): while the shown goal is Plot at 100%, the
-- chip tap's trail to that plot is drawn by itself, once per plot per session, when no moment or
-- panel is open (the come-back beat's checks). It never replaces a trail that is up (a Find seeds
-- press, onboarding, a chip tap): it waits for that one to end.
local function updatePlotTrail()
	local goal = _shown
	if goal == nil then
		return
	end
	local slot = goal.slot or 0
	if goal.kind ~= "Plot" or goal.done or (goal.progress or 0) < 1 or _plotTrails[slot] then
		return
	end
	if not ClientState.canAct() or ClientState.busy() or ClientState.openPanelName() ~= nil then
		return
	end
	local target = plotTarget(slot)
	if target and Trail.target() == nil then
		_plotTrails[slot] = true
		Trail.show(target, TRAIL_GOAL)
	end
end

-- Drop 4 (A1): while the shown goal is Prize, its trail to the own bed's TendAnchor draws itself
-- once a session, after Season.IntroIdleSeconds idle with no moment or panel open, and never over a
-- trail that is up.
local function updatePrizeTrail()
	local goal = _shown
	if _prizeTrailDrawn or goal == nil or goal.kind ~= "Prize" or goal.done then
		return
	end
	if not ClientState.canAct() or ClientState.busy() or ClientState.openPanelName() ~= nil then
		return
	end
	local bed = ClientState.prizeBed()
	if bed == nil or Trail.target() ~= nil then
		return
	end
	if ClientState.idleSeconds() >= Balance.Season.IntroIdleSeconds then
		_prizeTrailDrawn = true
		Trail.show(bed.anchor, TRAIL_PRIZE)
	end
end

-- Public ----------------------------------------------------------------------------------------

function GoalPicker.current(): Goal?
	return _shown
end

-- handler(goal, reason): reason "new" (a new goal settles in), "update" (text or bar), "punch" (a
-- FairCard goal's holes rose: its count is a beat) or "done".
function GoalPicker.onChanged(handler: (Goal, string) -> ())
	table.insert(_handlers, handler)
end

-- RowComplete (a crop index, b coins): the Index goal's done line names the row and its coins.
function GoalPicker.noteRowComplete(cropIndex: number, coins: number)
	local crop = ClientState.rowAt(Content.Crops, cropIndex)
	if crop then
		_rowCoins[crop.id] = coins
		evaluate()
	end
end

-- Drop 5.1 (#31, #118): the answer to a tap with nothing to show: the chip bumps (Hud's done pop).
local function bumpChip()
	Fx.bump(ClientState.find(_chip, "PressScale", "UIScale"), TAP_BUMP_PEAK)
end

-- A tap on the chip (A5): a trail to where the goal is reached, or the satchel. Drop 5.1 (#31,
-- #118; report 239 4.3): the trail is a press's (Trail.press), so the tap always answers on screen;
-- a Prize goal with no own bed found leads to the Prize Field's arch, and no target bumps the chip.
function GoalPicker.tap()
	local goal = _shown
	if goal == nil then
		return
	end
	if goal.kind == "Index" then
		Satchel.open("Index", 0)
		Satchel.highlightRow(goal.cropId or "")
		return
	elseif goal.kind == "ComeBack" then
		Satchel.open("Gift", 0)
		return
	elseif goal.kind == "Prize" then
		local bed = ClientState.prizeBed()
		local way: Instance? = if bed then bed.anchor else ClientState.mapPart(FIELD_ARCH_PATH)
		if way then
			Trail.press(way, TRAIL_PRIZE)
		else
			bumpChip()
		end
		return
	elseif goal.kind == FAIR_KIND then
		local source = _cardSource
		if source then
			source.openPanel()
		else
			bumpChip()
		end
		return
	end
	local target: Instance? = nil
	if goal.kind == "Plot" then
		target = plotTarget(goal.slot or 0)
	elseif goal.kind == "Ribbon" then
		local closest, gap = nil :: Instance?, math.huge
		for slotIndex, ref in ClientState.slotRefs() do
			local state = ClientState.slot(slotIndex)
			local distance = if state and state.crop ~= ""
				then math.abs((goal.rungLbs or 0) - state.lbs)
				else math.huge
			if distance < gap then
				closest, gap = ref.anchor or ref.model, distance
			end
		end
		local empty = if ClientState.totalSeeds() > 0 then firstSlot(isEmpty) else nil
		target = closest or empty or ClientState.customerMark()
	else
		target = onboardingTarget()
	end
	if target then
		Trail.press(target, TRAIL_GOAL)
	else
		bumpChip()
	end
end

-- Drop 5 (rebase 185 A12): the card module registers the Fair Card (FairCard.init); GoalPicker
-- never requires it.
function GoalPicker.setCardSource(source: CardSource)
	_cardSource = source
	evaluate()
end

-- Drop 5: re-picks now (a punch shows its new hole, the introduction starts its spotlight).
function GoalPicker.refresh()
	evaluate()
end

-- Drop 5 (A12): the full card's done line, "Full card! +{prize}", once no moment runs.
function GoalPicker.noteFairCardFull(prizeText: string)
	_cardFullText = prizeText
	evaluate()
end

-- Once per server second: re-pick, the come-back beat, the onboarding trail, the plot trail and the
-- Prize trail.
function GoalPicker.onSecond()
	if comeBackDue() then
		startComeBack()
	end
	evaluate()
	updateOnboardingTrail()
	updatePlotTrail()
	updatePrizeTrail()
end

function GoalPicker.init(chip: GuiObject)
	_chip = chip
	ClientState.setHook(chip, Attr.GoalKind, "")
	ClientState.setHook(chip, Attr.GoalProgress, 0)
	ClientState.setHook(chip, Attr.GoalTarget, "")
	-- A plant or a harvest ends the come-back chip (its lifetime, A5).
	ClientState.onSlots(function(changed: { [number]: boolean })
		for slotIndex in changed do
			local state = ClientState.slot(slotIndex)
			local crop = if state then state.crop else ""
			if _crops[slotIndex] ~= nil and _crops[slotIndex] ~= crop then
				_comeBack = nil
			end
			_crops[slotIndex] = crop
		end
		evaluate()
	end)
	local Section = ClientState.Section
	for _, section in { Section.Heaviest, Section.Sold, Section.Coins, Section.Index } do
		ClientState.on(section, evaluate)
	end
	for _, section in { Section.Moment, Section.Data, Section.Unlocked } do
		ClientState.on(section, evaluate)
	end
	for _, section in { Section.Season, Section.Prize, Section.Fair, Section.FairShared } do
		ClientState.on(section, evaluate)
	end
	ClientState.on(Section.Tutorial, updateOnboardingTrail)
end

return GoalPicker
