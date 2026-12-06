--!strict
--[[
	ClassKitService
	===============
	Class Kits (reports/v1/roblox-architect-class-kits.md, amendments A1-A4). A Kit is a
	Products.Packs row of Kind Meta.ClassKits.Kind: a class outfit and a class title in its Owns,
	a rowless OwnedFlag (its Key) in Owned.Cosmetics, and the class itself when OwnsClasses names
	it. Kits are Gems only (A4): never IsOnSale and never in ByProductId, so Store_PromptProduct
	refuses them ("disabled") and the one way to buy a Kit is
	  ClassKit_Buy(kitKey)   the META GUARD (gap Remote.Gaps.ClassKit_Buy, profile loaded, in the
	                         hub), a string id and a Kit row (anything else is ignored), then
	                         GemRefusal: owned | classfirst | disabled | funds (with short). Then one
	                         StatsService.Apply: Add Gems -GemPrice, Own the Owns ids and the flag,
	                         Own each OwnsClasses class the player lacks. Meta_Result Bought
	                         { classKit, spend, currency, owns, classes } (classes: only new ones).
	Spending Gems is not a Robux grant: ReceiptService's ProcessReceipt stays the only paid grant.
	Reconcile, at every profile load: for each Kit or bundle flag the player owns, the row's current
	Owns ids they lack are added. Cosmetics only, never Gems or classes, and only ids whose row is
	product-only, in no chest, not Free and sold by that row (Source), so a config typo cannot hand
	out a chest item. View field Offers = { Purchased } (any receipt in the ledger) for the Shop.
	Studio only: the player attribute Meta.ClassKits.DevSaleAttribute turns the Gem path on for that
	player even where a row is off (C150's switch; every Kit row is on sale since K3b); a live
	server never reads it.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local Net = require(Shared:WaitForChild("Net"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local StoreService = require(Services:WaitForChild("StoreService"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

local META = Config.Meta
local PRODUCTS = META.Products
local KITS = META.ClassKits
local COSMETIC_ROWS = META.Cosmetics.Rows
local GEMS = META.Currencies.Premium.Id

local ClassKitService = {}

-- Every row Reconcile reads: the Kits in card order, then the bundle.
local reconcileRows: { any } = {}
for _, key in PRODUCTS.ClassKitOrder do
	local row = PRODUCTS.Packs[key]
	if row then
		table.insert(reconcileRows, row)
	end
end
local bundleRow = PRODUCTS.Packs[PRODUCTS.BundleKey]
if bundleRow then
	table.insert(reconcileRows, bundleRow)
end

-- The Kit rows in card order (Products.ClassKitOrder).
function ClassKitService.Rows(): { any }
	local rows = {}
	for _, key in PRODUCTS.ClassKitOrder do
		local row = PRODUCTS.Packs[key]
		if row and row.Kind == KITS.Kind then
			table.insert(rows, row)
		end
	end
	return rows
end

-- The Gem path is on sale to this player: the row's GemEnabled, or in Studio only the dev switch.
function ClassKitService.GemOnSale(player: Player, row: any): boolean
	if PRODUCTS.IsGemOnSale(row) then
		return true
	end
	return Config.IsStudio
		and player:GetAttribute(KITS.DevSaleAttribute) == true
		and type(row.GemPrice) == "number"
		and row.GemPrice > 0
end

-- The classes a Kit would add: its OwnsClasses the player does not own yet.
local function newClasses(row: any, profile: any): { string }
	local list: { string } = {}
	for _, classId in row.OwnsClasses or {} do
		if not profile.Owned.Classes[classId] then
			table.insert(list, classId)
		end
	end
	return list
end

-- Why a Kit cannot be bought with Gems, or nil when it can. Pure, so KitHarness reads it.
function ClassKitService.GemRefusal(
	row: any,
	profile: any,
	loaded: boolean,
	gemOnSale: boolean
): string?
	if not loaded or not profile then
		return "notloaded"
	end
	local owned = StoreService.OwnershipRefusal(row, profile)
	if owned then
		return owned
	end
	local price = row.GemPrice
	if not gemOnSale or type(price) ~= "number" or price <= 0 then
		return "disabled"
	end
	if profile[GEMS] < price then
		return "funds"
	end
	return nil
end

-- The ops a Gem buy applies. Pure: the price, the Owns ids, the flag, and only the new classes.
function ClassKitService.GemOps(row: any, profile: any): { StatsService.Op }
	local ops: { StatsService.Op } = {
		{ Op = "Add", Path = GEMS, Amount = -(row.GemPrice :: number) },
	}
	local owns: { string } = row.Owns or {}
	for _, id in owns do
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
	end
	local flag = row.OwnedFlag
	if flag and not table.find(owns, flag) then
		table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = flag })
	end
	for _, classId in newClasses(row, profile) do
		table.insert(ops, { Op = "Own", Set = "Classes", Id = classId })
	end
	return ops
end

-- The Own ops for a row's Owns ids this profile lacks, guarded: the id's row must be product-only,
-- in no chest, not Free and sold by this row. Pure; cosmeticRows defaults to Config's.
function ClassKitService.MissingOps(
	row: any,
	profile: any,
	cosmeticRows: { [string]: any }?
): { StatsService.Op }
	local rows = cosmeticRows or COSMETIC_ROWS
	local ops: { StatsService.Op } = {}
	for _, id in row.Owns or {} do
		local cosmetic = rows[id]
		if
			not profile.Owned.Cosmetics[id]
			and cosmetic
			and cosmetic.ProductOnly == true
			and #cosmetic.Crates == 0
			and cosmetic.Free ~= true
			and cosmetic.Source == row.Key
		then
			table.insert(ops, { Op = "Own", Set = "Cosmetics", Id = id })
		end
	end
	return ops
end

-- Reconcile's ops for one profile: MissingOps of every Reconcile row whose flag it owns. Pure.
function ClassKitService.ReconcileOps(
	rows: { any },
	profile: any,
	cosmeticRows: { [string]: any }?
): { StatsService.Op }
	local ops: { StatsService.Op } = {}
	for _, row in rows do
		local flag = row.OwnedFlag
		if row.Reconcile == true and flag and profile.Owned.Cosmetics[flag] == true then
			for _, op in ClassKitService.MissingOps(row, profile, cosmeticRows) do
				table.insert(ops, op)
			end
		end
	end
	return ops
end

-- Adds what a Kit or bundle owner lacks of their rows' Owns; returns how many ids it added.
function ClassKitService.Reconcile(
	player: Player,
	rows: { any }?,
	cosmeticRows: { [string]: any }?
): number
	local profile = StatsService.Read(player)
	if not profile or not StatsService.IsLoaded(player) then
		return 0
	end
	local ops = ClassKitService.ReconcileOps(rows or reconcileRows, profile, cosmeticRows)
	if #ops == 0 or not StatsService.Apply(player, ops, "ClassKit_Reconcile") then
		return 0
	end
	return #ops
end

local function buy(player: Player, kitKey: unknown, rows: { [string]: any })
	if not RateLimiter.Guard(player, "ClassKit_Buy", true, true) then
		return
	end
	if not RateLimiter.IsId(kitKey) then
		return
	end
	local row = rows[kitKey :: string]
	if type(row) ~= "table" or row.Kind ~= KITS.Kind then
		return
	end
	local profile = StatsService.Read(player)
	local code = ClassKitService.GemRefusal(
		row,
		profile,
		StatsService.IsLoaded(player),
		ClassKitService.GemOnSale(player, row)
	)
	if code then
		local data: { [string]: any } = { code = code, classKit = row.Key }
		if code == "funds" and profile then
			data.short = row.GemPrice - profile[GEMS]
			data.currency = GEMS
		end
		StatsService.Result(player, "Error", data)
		return
	end
	local classes = newClasses(row, profile)
	if StatsService.Apply(player, ClassKitService.GemOps(row, profile), "ClassKit_Buy") then
		StatsService.Result(player, "Bought", {
			classKit = row.Key,
			spend = row.GemPrice,
			currency = GEMS,
			owns = row.Owns,
			classes = if #classes > 0 then classes else nil,
		})
	end
end

-- Studio only (KitHarness C150): the real ClassKit_Buy handler, with stand-in rows when given.
function ClassKitService._TestBuy(player: Player, kitKey: unknown, rows: { [string]: any }?)
	assert(Config.IsStudio, "ClassKitService test hook runs in Studio only")
	buy(player, kitKey, rows or PRODUCTS.Packs)
end

-- Studio only (KitHarness C150): Reconcile with stand-in rows and cosmetic rows.
function ClassKitService._TestReconcile(
	player: Player,
	rows: { any },
	cosmeticRows: { [string]: any }?
): number
	assert(Config.IsStudio, "ClassKitService test hook runs in Studio only")
	return ClassKitService.Reconcile(player, rows, cosmeticRows)
end

function ClassKitService.Init()
	for _, row in reconcileRows do
		for _, id in row.Owns or {} do
			if not COSMETIC_ROWS[id] then
				warn("[ClassKit] " .. row.Key .. " sells " .. id .. ", which has no Cosmetics row")
			end
		end
	end
	Net.Get("ClassKit_Buy").OnServerEvent:Connect(function(player: Player, kitKey: unknown)
		buy(player, kitKey, PRODUCTS.Packs)
	end)
	StatsService.OnChanged(function(player: Player, reason: string)
		if reason == "load" then
			ClassKitService.Reconcile(player)
		end
	end)
	StatsService.AddViewField("Offers", function(player: Player)
		local profile = StatsService.Read(player)
		return { Purchased = profile ~= nil and next(profile.Receipts) ~= nil }
	end)
end

return ClassKitService
