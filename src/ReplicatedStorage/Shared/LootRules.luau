--!strict
--[[
	LootRules
	=========
	Slice 12 (roblox-architect-slice12-loot.md, decision 2): every chest, Workshop and Index rule as a pure function
	over Config.Meta, or over a fixture, so the server's roll, the chest card's odds sheet, the dressing room's action
	bar and the Index book get one answer by construction. CrateService, StoreService, IndexService, HubStatusService,
	WardrobeRules and MetaUI call it. It requires Shared.Config and Shared.Progression only, never yields and never
	throws: an unknown id or crate answers nil or {}. Over today's rows (Theme.KitArt off) every answer equals the
	pre-Slice-12 code's (C135 LiveParity).
	  IsOpen(crate, now)            Enabled ~= false, and no Season or Progression.SeasonAt(now) == Season
	  Blocked(crate, allowed)       (PaidRandom or PolicyBlocked) and allowed ~= true: a restricted answer, an error and
	                                a policy still loading all block
	  PityKey(crate)                the Pity.<key> the chest counts in: its PityKey, else its Id
	  PityOf(profile, crate)        that counter as a whole number from 0 (0 when missing)
	  SeasonOf(row, fx?)            the Season of a seasonal chest in row.Crates, else nil
	  Pool(crateId, rarity, fx?)    the ids a chest holds at a rarity, in List order (CrateService.Pool's rule)
	  PerItem(id, crateId, fx?)     percent of one open: Odds[rarity] / sum of Odds x 100 / #Pool; nil if not held
	  Table(crateId, fx?)           { Id, Rarity, Chance } for every pooled row, rarity order then List order
	  WorkshopOffer(row, allowed, now, fx?)  { Currency, Price }, or nil: needs Meta.Workshop (Theme.KitArt on), a row
	                                neither Free nor ProductOnly, at least one open chest holding it and every open
	                                chest holding it Blocked. Currency: the first of Workshop.CurrencyOrder among those
	                                chests' currencies; price: Workshop.Rows[id], else Prices[currency][rarity]
	  IndexEntries(pageId, fx?)     a Season page: its season's chest rows; else the classes (Classes, All) and the
	                                Index rows of no season whose Slot is the page (All: every one but ProductOnly)
	  IndexListed(pageId, now, fx?) the page exists, lists at least one entry and, for a Season page, its season began
	  Validate(fx?)                 problems in the chests and pools ({} when sound)
	  Unsourced(fx?)                non-Free rows nothing gives: no chest, pack Owns, Index reward or Store offer
	A Fixture stands in for Crates.Rows (Crates), Cosmetics.List (List), Index.Pages (Pages) and Index.Order (Order),
	each optional; classes, rarities, packs, the Store and the Workshop always come from Config.
	Studio only: _SetBreak("NoNormalize", on?): PerItem and Table divide by 100, not the sum of Odds (C135's control).
]]

local Shared = script.Parent
local Config = require(Shared:WaitForChild("Config"))
local Progression = require(Shared:WaitForChild("Progression"))

export type Chance = { Id: string, Rarity: string, Chance: number }
export type Offer = { Currency: string, Price: number }
export type Fixture = {
	Crates: { [string]: any }?,
	List: { any }?,
	Pages: { [string]: any }?,
	Order: { string }?,
}

local META = Config.Meta
local CLASSES_PAGE = "Classes"
local ALL_PAGE = "All"
local PERCENT = 100
local BREAKS: { [string]: boolean } = { NoNormalize = true }

local LootRules = {}

local breaks: { [string]: boolean } = {} -- _SetBreak (Studio): a check's control

-- ─── Tables (Config, or the fixture's stand-ins) ───────────────────────────

local function cratesOf(fx: Fixture?): { [string]: any }
	local crates = if fx then fx.Crates else nil
	return if type(crates) == "table" then crates else META.Crates.Rows :: any
end

local function listOf(fx: Fixture?): { any }
	local list = if fx then fx.List else nil
	return if type(list) == "table" then list else META.Cosmetics.List :: any
end

local function pagesOf(fx: Fixture?): { [string]: any }
	local pages = if fx then fx.Pages else nil
	return if type(pages) == "table" then pages else META.Index.Pages :: any
end

local function orderOf(fx: Fixture?): { string }
	local order = if fx then fx.Order else nil
	return if type(order) == "table" then order else META.Index.Order
end

local function rowOf(id: any, fx: Fixture?): any
	if type(id) ~= "string" then
		return nil
	end
	local list = if fx then fx.List else nil
	if type(list) ~= "table" then
		return META.Cosmetics.Rows[id]
	end
	for _, row in list do
		if type(row) == "table" and row.Id == id then
			return row
		end
	end
	return nil
end

local function holds(row: any, crateId: any): boolean
	return type(row) == "table"
		and type(row.Crates) == "table"
		and table.find(row.Crates, crateId) ~= nil
end

-- The weights RollRarity draws from with no pity: every positive weight of a Meta.RarityOrder rarity.
local function oddsTotal(crate: any): number
	local odds = if type(crate) == "table" then crate.Odds else nil
	if type(odds) ~= "table" then
		return 0
	end
	local total = 0
	for _, rarity in META.RarityOrder do
		local weight = odds[rarity]
		if type(weight) == "number" and weight > 0 then
			total += weight
		end
	end
	return total
end

-- A row's share of one open. With weights that sum to 100 (both chests) the scale is exactly 1, so the answer is the
-- pre-Slice-12 odds / #pool bit for bit.
local function chanceOf(odds: number, size: number, total: number): number
	local scale = if breaks.NoNormalize then 1 else PERCENT / total
	return odds / size * scale
end

-- ─── Chests ────────────────────────────────────────────────────────────────

function LootRules.IsOpen(crate: any, now: number): boolean
	if type(crate) ~= "table" or crate.Enabled == false then
		return false
	end
	local season = crate.Season
	if season == nil then
		return true
	end
	return type(now) == "number" and now == now and Progression.SeasonAt(now) == season
end

function LootRules.Blocked(crate: any, paidRandomAllowed: boolean?): boolean
	if type(crate) ~= "table" then
		return false
	end
	return (crate.PaidRandom == true or crate.PolicyBlocked == true) and paidRandomAllowed ~= true
end

function LootRules.PityKey(crate: any): string
	if type(crate) ~= "table" then
		return ""
	end
	local key = crate.PityKey
	if type(key) == "string" and key ~= "" then
		return key
	end
	return tostring(crate.Id)
end

function LootRules.PityOf(profile: any, crate: any): number
	local counters = if type(profile) == "table" then profile.Pity else nil
	local pity = if type(counters) == "table" then counters[LootRules.PityKey(crate)] else nil
	if type(pity) ~= "number" or pity ~= pity then
		return 0
	end
	return math.max(0, math.floor(pity))
end

function LootRules.SeasonOf(row: any, fx: Fixture?): number?
	if type(row) ~= "table" or type(row.Crates) ~= "table" then
		return nil
	end
	local crates = cratesOf(fx)
	for _, crateId in row.Crates do
		local crate = crates[crateId]
		if type(crate) == "table" and type(crate.Season) == "number" then
			return crate.Season
		end
	end
	return nil
end

function LootRules.Pool(crateId: string, rarity: string, fx: Fixture?): { string }
	local pool: { string } = {}
	for _, r in listOf(fx) do
		if type(r) == "table" and r.Rarity == rarity and holds(r, crateId) then
			table.insert(pool, r.Id)
		end
	end
	return pool
end

function LootRules.PerItem(id: string, crateId: string, fx: Fixture?): number?
	local row = rowOf(id, fx)
	local crate = cratesOf(fx)[crateId]
	if type(row) ~= "table" or type(crate) ~= "table" or not holds(row, crateId) then
		return nil
	end
	local odds = if type(crate.Odds) == "table" then crate.Odds[row.Rarity] else nil
	local pool = LootRules.Pool(crateId, row.Rarity, fx)
	local total = oddsTotal(crate)
	if type(odds) ~= "number" or #pool == 0 or total <= 0 then
		return nil
	end
	return chanceOf(odds, #pool, total)
end

function LootRules.Table(crateId: string, fx: Fixture?): { Chance }
	local out: { Chance } = {}
	local crate = cratesOf(fx)[crateId]
	local total = oddsTotal(crate)
	if type(crate) ~= "table" or total <= 0 then
		return out
	end
	for _, rarity in META.RarityOrder do
		local odds = crate.Odds[rarity]
		local pool = LootRules.Pool(crateId, rarity, fx)
		if type(odds) == "number" and #pool > 0 then
			local each = chanceOf(odds, #pool, total)
			for _, id in pool do
				table.insert(out, { Id = id, Rarity = rarity, Chance = each })
			end
		end
	end
	return out
end

-- ─── The Workshop ──────────────────────────────────────────────────────────

function LootRules.WorkshopOffer(
	row: any,
	paidRandomAllowed: boolean?,
	now: number,
	fx: Fixture?
): Offer?
	local workshop = META.Workshop
	if
		not workshop
		or type(row) ~= "table"
		or type(row.Crates) ~= "table"
		or row.Free == true
		or row.ProductOnly == true
	then
		return nil
	end
	local crates = cratesOf(fx)
	local currencies: { [string]: boolean } = {}
	local held = false
	for _, crateId in row.Crates do
		local crate = crates[crateId]
		if type(crate) == "table" and LootRules.IsOpen(crate, now) then
			if not LootRules.Blocked(crate, paidRandomAllowed) then
				return nil -- an open chest sells it to this player
			end
			held = true
			if type(crate.Currency) == "string" then
				currencies[crate.Currency] = true
			end
		end
	end
	if not held then
		return nil
	end
	local override = workshop.Rows[row.Id]
	if override then
		if
			type(override.Currency) == "string"
			and type(override.Price) == "number"
			and override.Price > 0
		then
			return { Currency = override.Currency, Price = override.Price }
		end
		return nil
	end
	for _, currency in workshop.CurrencyOrder do
		if currencies[currency] then
			local prices = workshop.Prices[currency]
			local price = if prices then prices[row.Rarity] else nil
			if type(price) == "number" and price > 0 then
				return { Currency = currency, Price = price }
			end
			return nil
		end
	end
	return nil
end

-- ─── The Index ─────────────────────────────────────────────────────────────

function LootRules.IndexEntries(pageId: string, fx: Fixture?): { string }
	local list: { string } = {}
	local page = pagesOf(fx)[pageId]
	local season = if type(page) == "table" and type(page.Season) == "number"
		then page.Season
		else nil
	if season == nil and (pageId == CLASSES_PAGE or pageId == ALL_PAGE) then
		for _, id in META.Classes.Order do
			table.insert(list, id)
		end
	end
	for _, r in listOf(fx) do
		if type(r) == "table" and r.InIndex ~= false then
			local rowSeason = LootRules.SeasonOf(r, fx)
			if season ~= nil then
				if rowSeason == season then
					table.insert(list, r.Id)
				end
			elseif
				rowSeason == nil
				and ((pageId == ALL_PAGE and r.ProductOnly ~= true) or r.Slot == pageId)
			then
				table.insert(list, r.Id)
			end
		end
	end
	return list
end

function LootRules.IndexListed(pageId: string, now: number, fx: Fixture?): boolean
	local page = pagesOf(fx)[pageId]
	if type(page) ~= "table" or #LootRules.IndexEntries(pageId, fx) == 0 then
		return false
	end
	local season = page.Season
	if season == nil then
		return true
	end
	return type(season) == "number"
		and type(now) == "number"
		and now == now
		and Progression.SeasonAt(now) >= season
end

-- ─── Audits ────────────────────────────────────────────────────────────────

function LootRules.Validate(fx: Fixture?): { string }
	local problems: { string } = {}
	local crates = cratesOf(fx)
	local pages = pagesOf(fx)
	local pooled: { [string]: { [string]: boolean } } = {} -- crate id -> the rarities it holds a row at
	for index, r in listOf(fx) do
		if type(r) ~= "table" or type(r.Crates) ~= "table" then
			table.insert(problems, "List row " .. index .. " has no Crates list")
			continue
		end
		local id = tostring(r.Id)
		local permanent, seasonal = false, false
		for _, crateId in r.Crates do
			local crate = crates[crateId]
			local name = tostring(crateId)
			if type(crate) ~= "table" then
				table.insert(problems, id .. " is in " .. name .. ", which is not a chest")
				continue
			end
			if r.Free == true or r.ProductOnly == true then
				table.insert(
					problems,
					id .. " is Free or ProductOnly but in the " .. name .. " chest"
				)
			end
			local weight = if type(crate.Odds) == "table" then crate.Odds[r.Rarity] else nil
			if META.Rarities[r.Rarity] == nil or type(weight) ~= "number" or weight <= 0 then
				table.insert(
					problems,
					id
						.. " is "
						.. tostring(r.Rarity)
						.. " in "
						.. name
						.. ", which has no weight there"
				)
			end
			if type(crate.Season) == "number" then
				seasonal = true
			else
				permanent = true
			end
			local rarities = pooled[name] or {}
			pooled[name] = rarities
			rarities[tostring(r.Rarity)] = true
		end
		if seasonal and permanent then
			table.insert(problems, id .. " is in a seasonal chest and a permanent one")
		end
		if #r.Crates > 0 and r.InIndex == false then
			table.insert(problems, id .. " is in a chest but not in the Index")
		end
	end
	for crateId, crate in crates do
		local odds = if type(crate) == "table" then crate.Odds else nil
		for rarity, weight in if type(odds) == "table" then odds else {} do
			local held = pooled[tostring(crateId)]
			if
				type(weight) == "number"
				and weight > 0
				and not (held and held[tostring(rarity)])
			then
				table.insert(
					problems,
					tostring(crateId) .. " weighs " .. tostring(rarity) .. " but holds no row there"
				)
			end
		end
	end
	for _, pageId in orderOf(fx) do
		if type(pages[pageId]) ~= "table" then
			table.insert(
				problems,
				"Index.Order names " .. tostring(pageId) .. ", which has no page"
			)
		end
	end
	table.sort(problems)
	return problems
end

function LootRules.Unsourced(fx: Fixture?): { string }
	local given: { [string]: boolean } = {}
	for _, pack in META.Products.Packs do
		for _, id in pack.Owns or {} do
			given[id] = true
		end
	end
	for _, page in pagesOf(fx) do
		local rewards = if type(page) == "table" then page.Rewards else nil
		for _, reward in if type(rewards) == "table" then rewards else {} do
			if type(reward) == "table" and type(reward.Own) == "string" then
				given[reward.Own] = true
			end
		end
	end
	for _, offer in META.Store.Rotation do
		given[offer.OfferId] = true
	end
	local crates = cratesOf(fx)
	local out: { string } = {}
	for _, r in listOf(fx) do
		if type(r) == "table" and r.Free ~= true then
			local inChest = false
			for _, crateId in if type(r.Crates) == "table" then r.Crates else {} do
				if type(crates[crateId]) == "table" then
					inChest = true
					break
				end
			end
			if not inChest and not given[r.Id] then
				table.insert(out, tostring(r.Id))
			end
		end
	end
	return out
end

-- ─── Studio only ───────────────────────────────────────────────────────────

function LootRules._SetBreak(name: string, on: boolean?)
	assert(Config.IsStudio, "LootRules._SetBreak runs in Studio only")
	assert(BREAKS[name], "LootRules._SetBreak takes NoNormalize")
	breaks[name] = if on then true else nil
end

return LootRules
