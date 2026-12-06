--!strict
--[[
	CrateService
	============
	Crates (remote Crate_Open). The client sends a crate id; the server checks
	the row, PolicyService for a paid random crate (the Gem Chest, failing
	closed), the balance, then rolls from Config odds with pity:
	  RollRarity(crate, pity, rng, ignorePity?)  pure; at pity PityAt - 1 the
	      roll is forced to PityMinRarity or better, renormalised
	  PickItem(crate, rarity, rng, fx?)          uniform within the tier pool
	Duplicates refund in the crate's own currency (Wood -> Gold, Gem -> Gems).
	Robux value can reach Gold, and so the Wood Chest, through two passes: 2x Gold
	(RewardService.Compute) and VIP (+10% XP, and level rewards pay Gold). That is
	why the odds show on the card before Open, and why both passes stay hidden with
	their perks off where PolicyService restricts paid random items (PassService),
	so the live Wood row needs no gate of its own.
	A Legendary or better roll is announced to every hub player and flashes the
	CrateStage beam once the roller's reveal has ended (Theme.Reveal.Times.End plus
	Crates.BigRollSlackSeconds), so nothing spoils the reveal.
	Slice 12 (Shared.LootRules, one rule for the roll, the sheet and the Wardrobe): the pools are LootRules.Pool; a
	chest that is not open (LootRules.IsOpen: a seasonal chest outside its season) answers "closed"; a chest that is
	LootRules.Blocked for the player (PaidRandom, or PolicyBlocked: the Wood row with Theme.KitArt on, the approved
	reading) answers "policy", which covers a policy still loading; pity counts in Pity.<LootRules.PityKey>.
	Studio only: _TestOpen(player, crateId, fixture?) runs the real open with a fixture's Crates, List, Now, Rng and
	Result (a fixture Result never reaches a client, and no big roll is announced for it); _SetBreak(name, on?) with
	IgnorePity, NoWindow and IgnorePolicyField (C135's controls).
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Net = require(Shared:WaitForChild("Net"))
local Theme = require(Shared:WaitForChild("Theme"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local PolicyGate = require(Services:WaitForChild("PolicyGate"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

type ResultFn = (Player, string, { [string]: any }?) -> ()

local META = Config.Meta
local CRATES = META.Crates
local RARITIES = META.Rarities
local BIG_ROLL_DELAY = Theme.Reveal.Times.End + CRATES.BigRollSlackSeconds
local BREAKS: { [string]: boolean } =
	{ IgnorePity = true, NoWindow = true, IgnorePolicyField = true }

local CrateService = {}

local breaks: { [string]: boolean } = {} -- _SetBreak (Studio): a check's control

-- Rolls a rarity. `rng` needs NextNumber(min, max); the harness passes stubs.
function CrateService.RollRarity(crate: any, pity: number, rng: any, ignorePity: boolean?): string
	local minRank = 0
	if not ignorePity and pity + 1 >= crate.PityAt then
		minRank = RARITIES[crate.PityMinRarity].Rank
	end
	local list: { { id: string, weight: number } } = {}
	local total = 0
	for _, id in META.RarityOrder do
		local weight = crate.Odds[id]
		if weight and weight > 0 and RARITIES[id].Rank >= minRank then
			table.insert(list, { id = id, weight = weight })
			total += weight
		end
	end
	local pick = rng:NextNumber(0, total)
	for _, entry in list do
		if pick < entry.weight then
			return entry.id
		end
		pick -= entry.weight
	end
	return list[#list].id
end

function CrateService.Pool(crateId: string, rarity: string, fx: LootRules.Fixture?): { string }
	return LootRules.Pool(crateId, rarity, fx)
end

function CrateService.PickItem(
	crate: any,
	rarity: string,
	rng: any,
	fx: LootRules.Fixture?
): string?
	local pool = CrateService.Pool(crate.Id, rarity, fx)
	if #pool == 0 then
		return nil
	end
	return pool[rng:NextInteger(1, #pool)]
end

function CrateService.NewPity(crate: any, pity: number, rarity: string): number
	if RARITIES[rarity].Rank >= RARITIES[crate.PityMinRarity].Rank then
		return 0
	end
	return pity + 1
end

local rng = Random.new()

local function announce(player: Player, itemId: string, rarity: string)
	local data = { name = player.DisplayName, itemId = itemId, rarity = rarity }
	for _, other in Players:GetPlayers() do
		if other:GetAttribute("Mode") == nil then
			StatsService.Result(other, "BigRoll", data)
		end
	end
	local map = workspace:FindFirstChild("Map")
	local stage = map and map:FindFirstChild("CrateStage")
	if stage then
		stage:SetAttribute("LastBigRoll", os.clock())
	end
end

local function scheduleBigRoll(player: Player, itemId: string, rarity: string)
	task.delay(BIG_ROLL_DELAY, announce, player, itemId, rarity)
end

-- The open after the guard: `rows` are the chest rows, `fx` the LootRules fixture (nil: Config), `now` the server
-- time, `result` where the answer goes (StatsService.Result live) and `roller` the rng.
local function openWith(
	player: Player,
	id: string,
	rows: { [string]: any },
	fx: LootRules.Fixture?,
	now: number,
	result: ResultFn,
	roller: any
)
	local crate = rows[id]
	local profile = StatsService.Read(player)
	if not crate or not crate.Enabled or not profile then
		return
	end
	if not breaks.NoWindow and not LootRules.IsOpen(crate, now) then
		result(player, "Error", { code = "closed", crateId = id })
		return
	end
	local policyRow = if breaks.IgnorePolicyField then { PaidRandom = crate.PaidRandom } else crate
	if LootRules.Blocked(policyRow, PolicyGate.CanBuyRandomItem(player)) then
		result(player, "Error", { code = "policy", crateId = id })
		return
	end
	if profile[crate.Currency] < crate.Price then
		result(player, "Error", { code = "funds", crateId = id })
		return
	end
	local pity = LootRules.PityOf(profile, crate)
	local rarity = CrateService.RollRarity(crate, pity, roller, breaks.IgnorePity == true)
	local itemId = CrateService.PickItem(crate, rarity, roller, fx)
	if not itemId then
		warn("[Meta] crate pool empty", id, rarity)
		return
	end
	local duplicate = profile.Owned.Cosmetics[itemId] == true
	local refund = if duplicate then crate.Refund[rarity] or 0 else 0
	local ops: { StatsService.Op } = {
		{ Op = "Add", Path = crate.Currency, Amount = -crate.Price },
		{
			Op = "Set",
			Path = "Pity." .. LootRules.PityKey(crate),
			Value = CrateService.NewPity(crate, pity, rarity),
		},
		{ Op = "Add", Path = "CrateOpens", Amount = 1 },
	}
	if duplicate then
		table.insert(ops, { Op = "Add", Path = crate.Currency, Amount = refund })
	else
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = itemId })
	end
	if not StatsService.Apply(player, ops, "Crate_Open") then
		return
	end
	result(player, "Roll", {
		crateId = id,
		itemId = itemId,
		rarity = rarity,
		duplicate = duplicate,
		refund = refund,
		currency = crate.Currency,
	})
	if
		result == StatsService.Result
		and RARITIES[rarity].Rank >= RARITIES[CRATES.BigRollMinRarity].Rank
	then
		scheduleBigRoll(player, itemId, rarity)
	end
end

local function open(player: Player, crateId: unknown)
	if not RateLimiter.Guard(player, "Crate_Open", true, true) then
		return
	end
	if not RateLimiter.IsId(crateId, META.Remote.CrateIdMaxLength) then
		return
	end
	openWith(player, crateId :: string, CRATES.Rows, nil, os.time(), StatsService.Result, rng)
end

-- Studio only (MetaHarness C48): the path a big roll takes once the roll is paid.
function CrateService._TestBigRoll(player: Player, itemId: string, rarity: string)
	assert(Config.IsStudio, "CrateService test hook runs in Studio only")
	scheduleBigRoll(player, itemId, rarity)
end

-- Studio only (LootHarness C135): the real open, past the remote guard. fixture: Crates (chest rows), List (the
-- cosmetics), Now (server time), Rng (NextNumber, NextInteger) and Result (gets the answer instead of the client).
function CrateService._TestOpen(player: Player, crateId: string, fixture: { [string]: any }?)
	assert(Config.IsStudio, "CrateService test hook runs in Studio only")
	local f = fixture or {}
	local fx: LootRules.Fixture? = if f.Crates or f.List
		then { Crates = f.Crates, List = f.List }
		else nil
	openWith(
		player,
		crateId,
		f.Crates or CRATES.Rows,
		fx,
		if type(f.Now) == "number" then f.Now else os.time(),
		f.Result or StatsService.Result,
		f.Rng or rng
	)
end

function CrateService._SetBreak(name: string, on: boolean?)
	assert(Config.IsStudio, "CrateService test hook runs in Studio only")
	assert(BREAKS[name], "CrateService._SetBreak takes IgnorePity, NoWindow or IgnorePolicyField")
	breaks[name] = if on then true else nil
end

function CrateService.Init()
	Net.Get("Crate_Open").OnServerEvent:Connect(open)
end

return CrateService
