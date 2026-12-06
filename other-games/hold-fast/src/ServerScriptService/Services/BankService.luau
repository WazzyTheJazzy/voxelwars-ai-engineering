--!strict
-- BankService [M4]: the HoldHatch BankPrompt, the lid pop, and the only module that writes
-- doubloons (credit and spend). It also writes stats.voyagesBanked, stats.chestsBanked and
-- stats.valueBanked (credit), dailyClaims.Streak, loginDay and loginStreak (grantGift, the daily
-- gift chest, claimed at grant time), and dailyClaims.Chart (grantChart, cycle 12: the daily chart
-- chest, claimed at dig time). Every write is one in-memory PlayerData.update that never yields;
-- save-soon writes the store about Data.EconomySaveDelaySeconds later.
-- A bank is one synchronous block: credit, then (only when it returned true) the items leave the
-- rack in the same frame, then the lids pop. The pop confirms a value already shown and never
-- reveals one. An unsaved session cannot bank (NotSavingBank) and its cargo stays on the rack.
-- Doubloons are earned only: nothing here is sold for Robux, random for money, or tradeable.
-- Requires CargoService, BoardingService, ShipRegistry, PlayerData, RateLimiter, Balance and
-- Content. Exports spend, grantGift, [cycle 12] grantChart, and the Studio-only devState and
-- devPopLid; credit is module-local (only the BankPrompt handler calls it).
-- [cycle 17, M5c1] credit splits own and stolen chests (StealRules.bankSplit); an open-sea bank
-- with an own chest ends one protected voyage; salvage pays a victim after the items left the
-- rack; endProtection (the grab) and isBusy. Also requires StealRules.
-- [cycle 19, M5d1] The BankPrompt asks CrewService.canCommand Bank (the owner; on an open-sea server the crew's
-- captain; a member hears CaptainBanks). A crew of two or more banks through bankCrew: CrewRules.bankShares, the
-- captain's write first, then the rack, then each writable member's share, a failed member write moved to the
-- captain in the same frame. Studio only: devCrewBank (a synthetic captain) and devCrewBankLast. Also requires
-- CrewRules and CrewService.

local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Balance = require(ReplicatedStorage.Shared.Config.Balance)
local Content = require(ReplicatedStorage.Shared.Config.Content)
local BoardingService = require(script.Parent.BoardingService)
local CargoService = require(script.Parent.CargoService)
local CrewRules = require(script.Parent.CrewRules) -- [cycle 19]
local CrewService = require(script.Parent.CrewService) -- [cycle 19]
local PlayerData = require(script.Parent.PlayerData)
local RateLimiter = require(script.Parent.RateLimiter)
local ShipRegistry = require(script.Parent.ShipRegistry)
local StealRules = require(script.Parent.StealRules) -- [cycle 17]

local BANK_KEY = "BankPrompt"
local HOLD_HATCH_NAME = "HoldHatch"
local BANK_PROMPT_NAME = "BankPrompt"
local BASE_NAME = "Base"
local LID_MOTOR_NAME = "LidMotor"
local LANDING_HARBOR = "Harbor"
local STREAK_TYPE_ID = "Streak"
local STREAK_CLAIM_ID = "Streak" -- the dailyClaims key of the gift chest
local CHART_CLAIM_ID = "Chart" -- [cycle 12] the dailyClaims key of the chart chest
-- [cycle 12] grantChart's results; ChartService compares the same five literal strings.
local CHART_GRANTED = "granted"
local CHART_RACK_FULL = "rackFull"
local CHART_DONE = "done"
local CHART_NOT_SAVING = "notSaving"
local CHART_REFUSED = "refused"
local OPEN_SEA_MODE = "OpenSea" -- [cycle 17] the protected-voyage decrement runs in this mode only

local function remoteEvent(name: string): RemoteEvent
	local folder = ReplicatedStorage:FindFirstChild("Remotes")
	local remote = folder and folder:FindFirstChild(name)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	error("BankService: ReplicatedStorage.Remotes." .. name .. " is missing")
end

local Remotes = {
	Ui_Notify = remoteEvent("Ui_Notify"),
}

local BankService = {}

local _bankBusy: { [Model]: boolean } = {} -- a lid pop is running on this ship
local _lastPops: { [number]: number } = {} -- UserId -> lid pops the last bank wrote (DevHooks)
local _lastCrewBank: string? = nil -- [cycle 19] Studio only: the last crew bank's ledger line (DevHooks CrewBankLast)
local _bankConnections: { [Model]: RBXScriptConnection } = {}
local _initialized = false

local function findPart(parent: Instance, name: string): BasePart?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("BasePart") then
		return child
	end
	return nil
end

local function findPrompt(parent: Instance, name: string): ProximityPrompt?
	local child = parent:FindFirstChild(name)
	if child and child:IsA("ProximityPrompt") then
		return child
	end
	return nil
end

local function notify(player: Player, messageId: string, arg: number?)
	local messageIndex = Content.MessageIndex[messageId]
	if messageIndex and player.Parent == Players then
		Remotes.Ui_Notify:FireClient(player, messageIndex, arg)
	end
end

local function notifyLater(player: Player, messageId: string, arg: number?)
	task.delay(Balance.Streak.GiftToastDelaySeconds, notify, player, messageId, arg)
end

local function isSinking(ship: Model): boolean
	return ship:GetAttribute("Sinking") == true
end

-- A finite whole number above 0 and at most limit.
local function isWholeAmount(amount: unknown, limit: number): boolean
	return type(amount) == "number"
		and amount == amount
		and math.abs(amount) ~= math.huge
		and amount % 1 == 0
		and amount > 0
		and amount <= limit
end

-- The day-n gift value: 100 on day 1, +DayBonusFactor per consecutive day, capped at MaxDays.
local function giftValue(streakDay: number): number
	return math.floor(
		Content.TreasureTypes[STREAK_TYPE_ID].Value
			* (1 + (streakDay - 1) * Balance.Streak.DayBonusFactor)
	)
end

-- The one credit write (the BankPrompt handler only). It refuses a bad payout itself, then one
-- in-memory update. Own chests (M4): doubloons and stats.valueBanked += ownPayout, stats.chestsBanked
-- += ownCount, stats.voyagesBanked += 1, and [cycle 17] in OpenSea mode one protected voyage ends.
-- Stolen chests: doubloons += stolenPayout and stats.robberies += robberies, nothing else. A Harbor
-- rack holds no stolen chest, so it writes exactly the M4 four fields. Returns (committed, the last
-- protected voyage ended).
local function credit(
	player: Player,
	split: StealRules.BankSplit,
	openSea: boolean
): (boolean, boolean)
	local payout = split.ownPayout + split.stolenPayout
	if
		not (
			type(payout) == "number"
			and payout == payout
			and math.abs(payout) ~= math.huge
			and payout % 1 == 0
			and payout > 0
			and payout <= Balance.Bank.MaxPayout
		)
	then
		warn("BankService: credit refused: bad payout")
		return false, false
	end
	local protectionEnded = false
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		protectionEnded = false
		draft.doubloons += payout
		if split.ownCount > 0 then
			draft.stats.valueBanked += split.ownPayout
			draft.stats.chestsBanked += split.ownCount
			draft.stats.voyagesBanked += 1
			if openSea and draft.stats.protectedVoyagesLeft > 0 then
				draft.stats.protectedVoyagesLeft -= 1
				protectionEnded = draft.stats.protectedVoyagesLeft == 0
			end
		end
		if split.robberies > 0 then
			draft.stats.robberies += split.robberies
		end
	end)
	return ok, ok and protectionEnded
end

-- [cycle 19, M5d1] One crew payee's write (one in-memory update, no yield): doubloons += amount and
-- stats.valueBanked += ownValue; chestsBanked += chests (the captain's only); when the rack held an own chest
-- (voyage), voyagesBanked += 1 and, on an open-sea server, one protected voyage ends; robberies += robberies
-- (the captain's only). It refuses a bad amount itself. ownValue is only a stat (valueBanked), so it is never
-- compared with amount. Returns (committed, the last protected voyage ended).
local function creditPart(
	player: Player,
	amount: number,
	ownValue: number,
	chests: number,
	voyage: boolean,
	robberies: number,
	openSea: boolean
): (boolean, boolean)
	if not isWholeAmount(amount, Balance.Bank.MaxPayout) or ownValue < 0 or ownValue % 1 ~= 0 then
		warn("BankService: crew credit refused: bad amount")
		return false, false
	end
	local ended = false
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		ended = false
		draft.doubloons += amount
		draft.stats.valueBanked += ownValue
		draft.stats.chestsBanked += chests
		if voyage then
			draft.stats.voyagesBanked += 1
			if openSea and draft.stats.protectedVoyagesLeft > 0 then
				draft.stats.protectedVoyagesLeft -= 1
				ended = draft.stats.protectedVoyagesLeft == 0
			end
		end
		draft.stats.robberies += robberies
	end)
	return ok, ok and ended
end

-- Spend earned doubloons (Shipwright_Buy). It refuses a bad price itself; then one update whose
-- mutator re-checks the balance and runs the caller's grant, and only then takes the price. The
-- check sits inside the mutator, so no race can overdraw, and a second buy sees the first one's
-- ownership. True only when the update committed AND the mutator applied.
function BankService.spend(player: Player, price: number, grant: (draft: any) -> boolean): boolean
	if
		not (
			type(price) == "number"
			and price == price
			and math.abs(price) ~= math.huge
			and price % 1 == 0
			and price > 0
		)
	then
		warn("BankService: spend refused: bad price")
		return false
	end
	local applied = false
	local updated = PlayerData.update(player, function(draft: PlayerData.Profile)
		applied = false
		if draft.doubloons < price then
			return
		end
		if not grant(draft) then
			return
		end
		draft.doubloons -= price
		applied = true
	end)
	return updated and applied
end

-- [cycle 17, M5c1] A lid pop is running on this ship (StealService: no grab mid-bank).
function BankService.isBusy(ship: Model): boolean
	return _bankBusy[ship] == true
end

-- [cycle 17, M5c1] A victim's salvage, after the thief's bank removed the chest (onBankPrompt), or the
-- Studio RivalBank. One update: doubloons += amount, stats.timesRobbed += 1, then the toast. Never
-- retried, so never paid twice.
function BankService.salvage(player: Player, amount: number): boolean
	if not isWholeAmount(amount, Balance.Bank.MaxPayout) or player.Parent ~= Players then
		return false
	end
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		draft.doubloons += amount
		draft.stats.timesRobbed += 1
	end)
	if ok then
		notify(player, "Salvage", amount)
	end
	return ok
end

-- [cycle 17, M5c1] The grab ends the thief's protection early (StealService, after CargoService.canGrab
-- and before the chest moves).
function BankService.endProtection(player: Player): boolean
	return PlayerData.update(player, function(draft: PlayerData.Profile)
		if draft.stats.protectedVoyagesLeft > 0 then
			draft.stats.protectedVoyagesLeft = 0
		end
	end)
end

-- The lid pop: chest k opens (one LidMotor.C0 write, which replicates as a pop; no tween) after
-- (k - 1) x Bank.LidStaggerSeconds while its model still has a Parent, then every model left goes
-- Bank.LidBeatSeconds after the last pop, and the ship may bank again.
local function popLid(model: Model): boolean
	local base = model:FindFirstChild(BASE_NAME)
	local motor = if base then base:FindFirstChild(LID_MOTOR_NAME) else nil
	if motor and motor:IsA("Motor6D") then
		motor.C0 = motor.C0 * CFrame.Angles(0, 0, math.rad(Balance.Bank.LidOpenDeg))
		return true
	end
	return false
end

local function lidBeat(player: Player, ship: Model, models: { Model })
	local bank = Balance.Bank
	for index, model in models do
		if index > 1 then
			task.wait(bank.LidStaggerSeconds)
		end
		if model.Parent ~= nil and popLid(model) then
			_lastPops[player.UserId] = (_lastPops[player.UserId] or 0) + 1
		end
	end
	task.wait(bank.LidBeatSeconds)
	for _, model in models do
		if model.Parent ~= nil then
			model:Destroy() -- its RootWeld goes with it
		end
	end
	_bankBusy[ship] = nil
end

-- [cycle 19, M5d1] A crew bank's writes, in the bank's frame with no yield, after every bank check. The eligible
-- payees are the plan's writable members; the rest are skipped (CrewShareMissed, nothing paid, and their part
-- stays with the crew). CrewRules.bankShares gives each eligible member total // n and the captain the rest
-- (n = eligible + 1), and splits the own value the same way. Order: 1) the captain's write (refused: nothing
-- moved, nil); 2) the items leave the rack (takeForBank); 3) each eligible member's write; a write that fails in
-- this frame moves its part to the captain in a second write (never retried, never paid twice); 4) the toasts and
-- the salvage. chestsBanked and robberies go to the captain only. captain is nil only for a Studio synthetic
-- captain (DevHooks CrewBank), whose parts go to CrewService's Studio ledger. Returns the models (nil when refused)
-- and the ledger line.
local function bankCrew(
	captain: Player?,
	ship: Model,
	items: { CargoService.CargoItem },
	split: StealRules.BankSplit,
	plan: CrewService.BankPlan,
	openSea: boolean
): ({ Model }?, string)
	local total = split.ownPayout + split.stolenPayout
	local eligible: { CrewService.Payee } = {}
	local skipped: { string } = {}
	local missed: { Player } = {}
	for _, payee in plan.members do
		if payee.writable then
			table.insert(eligible, payee)
		else
			table.insert(skipped, tostring(payee.key))
			local member = payee.player
			if member ~= nil then
				table.insert(missed, member)
			end
		end
	end
	local share, captainPart = CrewRules.bankShares(total, #eligible)
	local ownShare, captainOwn = CrewRules.bankShares(split.ownPayout, #eligible)
	local voyage = split.ownCount > 0
	local captainEnded = false
	if captain ~= nil then
		local committed, ended = creditPart(
			captain,
			captainPart,
			captainOwn,
			split.ownCount,
			voyage,
			split.robberies,
			openSea
		)
		if not committed then
			return nil, "refused captain"
		end
		captainEnded = ended
	elseif not CrewService.devPay(plan.captainKey, captainPart) then
		return nil, "refused captain"
	end
	local models = CargoService.takeForBank(ship, items)
	local parts: { string } = {}
	local paidSum, moveBack, moveBackOwn = 0, 0, 0
	for _, payee in eligible do
		local member = payee.player
		local paid = true -- a zero share writes nothing
		if share > 0 then
			if member ~= nil then
				local committed, ended = creditPart(member, share, ownShare, 0, voyage, 0, openSea)
				paid = committed
				if committed then
					notify(member, "CrewShare", share)
					if ended then
						task.delay(
							Balance.Steal.ProtectionToastDelaySeconds,
							notify,
							member,
							"ProtectionOver"
						)
					end
				else
					table.insert(missed, member)
				end
			else
				paid = CrewService.devPay(payee.key, share)
			end
		end
		if paid then
			paidSum += share
			table.insert(parts, tostring(payee.key) .. ":" .. tostring(share))
		else
			moveBack += share
			moveBackOwn += ownShare
			table.insert(parts, tostring(payee.key) .. ":0")
		end
	end
	if moveBack > 0 then
		local moved = if captain ~= nil
			then (creditPart(captain, moveBack, moveBackOwn, 0, false, 0, false))
			else CrewService.devPay(plan.captainKey, moveBack)
		if moved then
			captainPart += moveBack
		else
			warn(
				"BankService: a crew share could not move to the captain; "
					.. tostring(moveBack)
					.. " lost"
			)
		end
	end
	if captain ~= nil then
		notify(captain, "Banked", captainPart)
		if captainEnded then
			task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, captain, "ProtectionOver")
		end
	end
	for _, member in missed do
		notify(member, "CrewShareMissed")
	end
	-- [cycle 17] Salvage, once per stolen chest, after the items left _items in this frame.
	for _, owed in split.salvage do
		local victim = Players:GetPlayerByUserId(owed.userId)
		if victim then
			BankService.salvage(victim, owed.amount)
		end
	end
	local line = string.format(
		"bank total=%d n=%d share=%d captain=%d:%d members=%s skipped=%s sum=%d",
		total,
		#eligible + 1,
		share,
		plan.captainKey,
		captainPart,
		if #parts > 0 then table.concat(parts, ",") else "none",
		if #skipped > 0 then table.concat(skipped, ",") else "none",
		captainPart + paidSum
	)
	if RunService:IsStudio() then
		_lastCrewBank = line
	end
	return models, line
end

-- BankPrompt (Data Flow, silent unless noted): 1) rate limit, 2) the character guard (alive, not seated),
-- 3) [cycle 19] CrewService.canCommand(player, ship, Bank): the owner (every Harbor server), or the crew's captain
-- on an open-sea server; a member of the crew it carries hears CaptainBanks, 4) not Sinking, 5) no pop running,
-- 6) not carrying (stow first), 7) aboard, 8) the hatch reach, 9) moored in the harbor (anchored inside a
-- BankZone, fresh), 10) a rack to bank, 11) a savable session (else NotSavingBank; the cargo stays), 12) every
-- value whole and above 0 and the payout at most Bank.MaxPayout (else warn: a config bug never reaches a
-- profile). Then one synchronous block with no yield: [cycle 19] a crew of two or more banks through bankCrew;
-- otherwise the block below, unchanged.
local function onBankPrompt(player: Player, ship: Model, hatch: BasePart, prompt: ProximityPrompt)
	if not RateLimiter.allow(player, BANK_KEY) then
		return
	end
	local parts = BoardingService.getCharacter(player)
	if not parts or parts.humanoid.SeatPart ~= nil then
		return
	end
	if not CrewService.canCommand(player, ship, CrewService.Verb.Bank) or isSinking(ship) then
		-- [cycle 19] a member of the crew this ship carries: only the captain banks. Never on a Harbor server,
		-- where Stow and Bank are both the owner test.
		if not isSinking(ship) and CrewService.canCommand(player, ship, CrewService.Verb.Stow) then
			notify(player, "CaptainBanks")
		end
		return
	end
	if _bankBusy[ship] then
		return
	end
	if player:GetAttribute("Carrying") == true then
		return
	end
	if not BoardingService.isAboard(player, ship) then
		return
	end
	if not BoardingService.inReach(parts.root, hatch, prompt.MaxActivationDistance) then
		return
	end
	if BoardingService.landingOf(ship) ~= LANDING_HARBOR then
		return
	end
	local items = CargoService.rackItems(ship)
	if #items == 0 then
		return
	end
	if not PlayerData.canWrite(player) then
		notify(player, "NotSavingBank")
		return
	end
	-- [cycle 17, M5c1] The split (StealRules.bankSplit). On a Harbor rack it is the M4 sum.
	local entries: { StealRules.BankItem } = {}
	for _, item in items do
		if not isWholeAmount(item.value, Balance.Bank.MaxPayout) then
			warn("BankService: a " .. item.typeId .. " chest has a bad value; bank refused")
			return
		end
		table.insert(entries, {
			value = item.value,
			stolenFromUserId = item.stolenFromUserId,
			payoutPercent = item.payoutPercent,
		})
	end
	local split = StealRules.bankSplit(entries, player.UserId, Balance.Steal.SalvagePercent)
	local payout = split.ownPayout + split.stolenPayout
	if payout > Balance.Bank.MaxPayout then
		warn("BankService: payout " .. payout .. " is above Bank.MaxPayout; bank refused")
		return
	end
	-- [cycle 19, M5d1] A crew of two or more: the split, in this frame (bankCrew). The plan is nil on every Harbor
	-- server and for a ship that carries no crew, so the block below runs exactly as before.
	local plan = CrewService.bankPlan(ship)
	if plan ~= nil then
		local crewModels =
			bankCrew(player, ship, items, split, plan, ShipRegistry.serverMode() == OPEN_SEA_MODE)
		if crewModels == nil then
			notify(player, "NotSavingBank")
			return
		end
		_bankBusy[ship] = true
		_lastPops[player.UserId] = 0
		task.spawn(lidBeat, player, ship, crewModels)
		return
	end
	-- One synchronous block: the profile changes, then the items leave the rack in the same frame,
	-- so a leave, a despawn or a second prompt during the pop finds nothing to float, hold or bank.
	local committed, protectionEnded =
		credit(player, split, ShipRegistry.serverMode() == OPEN_SEA_MODE)
	if not committed then
		notify(player, "NotSavingBank")
		return
	end
	local models = CargoService.takeForBank(ship, items)
	_bankBusy[ship] = true
	_lastPops[player.UserId] = 0
	notify(player, "Banked", payout)
	-- [cycle 17] Salvage, once per stolen chest, after the items left _items in this frame.
	for _, owed in split.salvage do
		local victim = Players:GetPlayerByUserId(owed.userId)
		if victim then
			BankService.salvage(victim, owed.amount)
		end
	end
	if protectionEnded then
		task.delay(Balance.Steal.ProtectionToastDelaySeconds, notify, player, "ProtectionOver")
	end
	task.spawn(lidBeat, player, ship, models)
end

-- [round 2; brief 2b] The daily gift chest, from Main's joinData after markReady. Synchronous; it
-- never yields. After the first bank, the first join on a UTC day later than dailyClaims.Streak
-- puts a Streak chest on the rack. The claim, the streak day and the chest land in one frame: the
-- claim is in the same update that decides the gift, and the chest is stowed only when that update
-- applied. A stow that fails with no Streak item placed undoes the claim in the same frame, so the
-- gift comes again at the next join and a broken stow can never mint a chest on every rejoin.
function BankService.grantGift(player: Player)
	if not PlayerData.canWrite(player) then
		return
	end
	local profile = PlayerData.get(player)
	if profile == nil or not profile.fightComplete or profile.stats.chestsBanked < 1 then
		return
	end
	if player.Parent ~= Players then
		return
	end
	local ship = ShipRegistry.getShip(player)
	if ship == nil or isSinking(ship) then
		return
	end
	if CargoService.hasStreakItem(player) then
		return
	end
	local today = PlayerData.today()
	if CargoService.freeSlot(ship) == nil then
		-- Nothing is granted and no claim is written; a due gift says so.
		if (profile.dailyClaims[STREAK_CLAIM_ID] or 0) < today then
			notifyLater(player, "RackFull")
		end
		return
	end
	local applied, streak, value = false, 0, 0
	local prevStreak: number?, prevDay: number, prevStreakDays: number = nil, 0, 0
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		applied = false
		local claims = draft.dailyClaims
		local last = claims[STREAK_CLAIM_ID] or 0
		if last >= today then
			return
		end
		streak = if last == today - 1
			then math.min(draft.loginStreak + 1, Balance.Streak.MaxDays)
			else 1
		value = giftValue(streak)
		prevStreak, prevDay, prevStreakDays =
			claims[STREAK_CLAIM_ID], draft.loginDay, draft.loginStreak
		claims[STREAK_CLAIM_ID] = today
		draft.loginDay = today
		draft.loginStreak = streak
		applied = true
	end)
	if not (ok and applied) then
		return
	end
	local placed, stowed = pcall(CargoService.stowGift, player, value)
	if not (placed and stowed == true) then
		if CargoService.hasStreakItem(player) then
			warn("BankService: gift stow errored after placing the chest; claim kept")
		else
			warn("BankService: gift chest not placed; claim undone")
			PlayerData.update(player, function(undo: PlayerData.Profile)
				(undo.dailyClaims :: any)[STREAK_CLAIM_ID] = prevStreak -- nil when there was none
				undo.loginDay = prevDay
				undo.loginStreak = prevStreakDays
			end)
		end
		return
	end
	notifyLater(player, "GiftChest", streak)
end

-- [cycle 12] The daily chart chest, from ChartService's DigPrompt handler (the map, the spot, the reach,
-- and the mooring are checked there; a carry never blocks it). Synchronous; it never yields. The claim
-- dailyClaims.Chart = today is written in the same update that decides the grant, and the chest is
-- stowed in the same frame only when that update applied. A stow that placed no new chest undoes the
-- claim in the same frame, judged by count (two chart chests can share a rack across midnight).
function BankService.grantChart(player: Player, typeId: string): string
	if not PlayerData.canWrite(player) then
		return CHART_NOT_SAVING
	end
	local profile = PlayerData.get(player)
	if profile == nil or not profile.fightComplete or profile.stats.chestsBanked < 1 then
		return CHART_REFUSED
	end
	if player.Parent ~= Players then
		return CHART_REFUSED
	end
	local row = Content.TreasureTypes[typeId]
	if row == nil or row.Weight ~= 0 or typeId == STREAK_TYPE_ID then
		warn("BankService: " .. tostring(typeId) .. " is not a chart bonus row; chart refused")
		return CHART_REFUSED
	end
	local ship = ShipRegistry.getShip(player)
	if ship == nil or isSinking(ship) then
		return CHART_REFUSED
	end
	if CargoService.freeSlot(ship) == nil then
		return CHART_RACK_FULL -- nothing granted, no claim written; the map stays held
	end
	local today = PlayerData.today()
	local applied = false
	local prevClaim: number? = nil
	local ok = PlayerData.update(player, function(draft: PlayerData.Profile)
		applied = false
		local claims = draft.dailyClaims
		if (claims[CHART_CLAIM_ID] or 0) >= today then
			return
		end
		prevClaim = claims[CHART_CLAIM_ID]
		claims[CHART_CLAIM_ID] = today
		applied = true
	end)
	if not ok then
		return CHART_NOT_SAVING
	end
	if not applied then
		return CHART_DONE
	end
	local before = CargoService.countRackItems(player, typeId)
	local placed, stowed = pcall(CargoService.stowChart, player, typeId)
	if placed and stowed == true then
		return CHART_GRANTED
	end
	if CargoService.countRackItems(player, typeId) > before then
		warn("BankService: chart stow errored after placing the chest; claim kept")
		return CHART_GRANTED
	end
	warn("BankService: chart chest not placed; claim undone")
	PlayerData.update(player, function(undo: PlayerData.Profile)
		(undo.dailyClaims :: any)[CHART_CLAIM_ID] = prevClaim -- nil when there was none
	end)
	return CHART_REFUSED
end

-- The spawn listener: binds HoldHatch.BankPrompt on player ships.
local function bindShip(ship: Model)
	if ship:GetAttribute("OwnerUserId") == 0 or _bankConnections[ship] then
		return
	end
	local hatch = findPart(ship, HOLD_HATCH_NAME)
	local prompt = if hatch then findPrompt(hatch, BANK_PROMPT_NAME) else nil
	if hatch and prompt then
		local hatchPart: BasePart = hatch
		local bankPrompt: ProximityPrompt = prompt
		bankPrompt.HoldDuration = Balance.Bank.HoldSeconds
		bankPrompt.MaxActivationDistance = Balance.Bank.PromptMaxDistance
		bankPrompt.RequiresLineOfSight = false
		_bankConnections[ship] = bankPrompt.Triggered:Connect(function(player: Player)
			onBankPrompt(player, ship, hatchPart, bankPrompt)
		end)
	else
		warn("BankService: " .. ship.Name .. " has no HoldHatch.BankPrompt")
	end
end

local function onShipDespawning(ship: Model)
	local connection = _bankConnections[ship]
	if connection then
		connection:Disconnect()
		_bankConnections[ship] = nil
	end
	_bankBusy[ship] = nil
end

-- Studio DevHooks "Bank" only: { lastBankPops = n }, the lid pops the player's last bank wrote.
function BankService.devState(player: Player): string
	if not RunService:IsStudio() then
		error("BankService.devState is Studio only")
	end
	return HttpService:JSONEncode({ lastBankPops = _lastPops[player.UserId] or 0 })
end

-- Studio DevHooks "PopLid" only: the same one C0 write on the player's rack chest at that slot,
-- without banking (a capture for the ui-designer).
function BankService.devPopLid(player: Player, slot: unknown): string
	if not RunService:IsStudio() then
		error("BankService.devPopLid is Studio only")
	end
	local ship = ShipRegistry.getShip(player)
	if ship == nil or type(slot) ~= "number" then
		return "refused"
	end
	for _, item in CargoService.rackItems(ship) do
		local model = item.model
		if item.slot == slot and model and model.Parent ~= nil and popLid(model) then
			return "popped"
		end
	end
	return "refused"
end

-- [cycle 19, M5d1] Studio DevHooks "CrewBank" only: the synthetic captain of the player's crew (a DevHooks rival)
-- banks its rack through bankCrew, under the BankPrompt's ship checks (not Sinking, no pop running, moored in
-- the harbor, a rack, whole values, the payout cap). A real captain banks with the BankPrompt. Returns the ledger
-- line, or "refused <reason>".
function BankService.devCrewBank(player: Player): string
	if not RunService:IsStudio() then
		error("BankService.devCrewBank is Studio only")
	end
	local ship = CrewService.shipFor(player)
	local plan = if ship then CrewService.bankPlan(ship) else nil
	if ship == nil or plan == nil or plan.captain ~= nil then
		return "refused nocrew"
	end
	if isSinking(ship) or _bankBusy[ship] then
		return "refused busy"
	end
	if BoardingService.landingOf(ship) ~= LANDING_HARBOR then
		return "refused moor"
	end
	local items = CargoService.rackItems(ship)
	if #items == 0 then
		return "refused empty"
	end
	local entries: { StealRules.BankItem } = {}
	for _, item in items do
		if not isWholeAmount(item.value, Balance.Bank.MaxPayout) then
			return "refused value"
		end
		table.insert(entries, {
			value = item.value,
			stolenFromUserId = item.stolenFromUserId,
			payoutPercent = item.payoutPercent,
		})
	end
	local split = StealRules.bankSplit(entries, plan.captainKey, Balance.Steal.SalvagePercent)
	if split.ownPayout + split.stolenPayout > Balance.Bank.MaxPayout then
		return "refused payout"
	end
	local models, line =
		bankCrew(nil, ship, items, split, plan, ShipRegistry.serverMode() == OPEN_SEA_MODE)
	if models == nil then
		return line
	end
	_bankBusy[ship] = true
	_lastPops[player.UserId] = 0
	task.spawn(lidBeat, player, ship, models)
	return line
end

-- [cycle 19] Studio DevHooks "CrewBankLast" only: the last crew bank's ledger line, or "none".
function BankService.devCrewBankLast(): string
	if not RunService:IsStudio() then
		error("BankService.devCrewBankLast is Studio only")
	end
	return _lastCrewBank or "none"
end

-- The init asserts (a bad row stops the boot; Content requires no Balance, so they live here),
-- then the BankPrompt binds.
function BankService.init()
	if _initialized then
		return
	end
	_initialized = true
	-- [cycle 12] Every row, weight 0 included: a chart bonus row above the best spawn chest stops the
	-- boot instead of making a full rack unbankable.
	local maxValue = 0
	for _, row in Content.TreasureTypes do
		maxValue = math.max(maxValue, row.Value)
	end
	local maxGift = Content.TreasureTypes[STREAK_TYPE_ID].Value
		* (1 + (Balance.Streak.MaxDays - 1) * Balance.Streak.DayBonusFactor)
	assert(
		Balance.Bank.MaxPayout >= Balance.Cargo.MaxSlots * math.max(maxValue, maxGift),
		"BankService: Bank.MaxPayout does not cover a full rack of the best chests"
	)
	for slotId, options in Content.LoadoutOptions do
		for _, row in options do
			assert(
				row.PriceDoubloons <= Balance.Bank.MaxPayout,
				"BankService: " .. slotId .. "." .. row.Id .. " costs more than Bank.MaxPayout"
			)
		end
	end
	-- A spawn listener that throws would abort the spawn: the bind runs in pcall.
	ShipRegistry.onShipSpawned(function(ship: Model)
		local ok, err = pcall(bindShip, ship)
		if not ok then
			warn("BankService: binding " .. ship.Name .. " failed: " .. tostring(err))
		end
	end)
	ShipRegistry.onShipDespawning(onShipDespawning)
	-- Per-player state ends with the player (a DevHooks Rejoin keeps the Player, so its drill read
	-- of the last pop still holds).
	Players.PlayerRemoving:Connect(function(player: Player)
		_lastPops[player.UserId] = nil
	end)
end

return table.freeze(BankService)
