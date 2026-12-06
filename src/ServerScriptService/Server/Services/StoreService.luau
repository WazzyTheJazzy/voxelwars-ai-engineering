--!strict
--[[
	StoreService
	============
	The hub Shop stall (not the in-match ShopService):
	  Store_Buy(offerId)          the one featured offer of this UTC week
	                              (Config.Meta.Store.Rotation), paid in Gold or Gems
	  Store_PromptProduct(key)    prompts a pack purchase. It never grants:
	                              ReceiptService.Process is the only grant path.
	A row that is not on sale (Products.IsOnSale) answers "disabled". Owning a pack's
	OwnedFlag cosmetic answers "owned", and an unloaded profile "notloaded", because
	ownership is unknown until it loads. A pack that needs a class the player does
	not own answers "classfirst". A Class Kit is Gems only (ClassKitService), so this
	Robux path answers "disabled" for every Kit row, whatever the row says.
	StoreService.OnSale(player, pack) is the prompt's on-sale test: Products.IsOnSale, or in Studio only
	(K3a; since K3b the Bundle row is on sale by itself) the player attribute
	Meta.ClassKits.DevBundleSaleAttribute (KitHarness writes it) for the Bundle row
	with a real ProductId. A live server never reads that attribute, so there OnSale is IsOnSale for every
	row. The Kit guard and the ownership refusals come first, whatever the switch says.
	Slice 12, the Workshop (Meta.Workshop; Theme.KitArt, on for live servers since K3b): Store_Buy also sells a
	chest item at a fixed price (StoreService.WorkshopOffer: Shared.LootRules.WorkshopOffer) to a player whose
	policy answer is known and says no paid random items, when every open chest holding the item is closed to him.
	The featured offer is tried first, so it keeps its Store price. In Gold or Gems, never Robux. Anything else
	answers "rotation".
	Studio only: _TestBuy(player, offerId) runs the real buy past the remote guard and returns its answer
	(nothing reaches the client); _SetBreak("WorkshopForAll", on?) skips the policy test (C135's control).
]]

local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared:WaitForChild("Config"))
local LootRules = require(Shared:WaitForChild("LootRules"))
local Net = require(Shared:WaitForChild("Net"))
local Progression = require(Shared:WaitForChild("Progression"))

local Services = script.Parent
local StatsService = require(Services:WaitForChild("StatsService"))
local PolicyGate = require(Services:WaitForChild("PolicyGate"))
local RateLimiter = require(Services.Parent:WaitForChild("RateLimiter"))

type ResultFn = (Player, string, { [string]: any }?) -> ()

local STORE = Config.Meta.Store
local PRODUCTS = Config.Meta.Products
local KITS = Config.Meta.ClassKits
local KIT_KIND = KITS.Kind
local COS = Config.Meta.Cosmetics
local BREAKS: { [string]: boolean } = { WorkshopForAll = true }

local StoreService = {}

local breaks: { [string]: boolean } = {} -- _SetBreak (Studio): a check's control

local promptProduct = function(player: Player, productId: number)
	MarketplaceService:PromptProductPurchase(player, productId)
end

function StoreService.CurrentWeek(): number
	return Progression.WeekAt(os.time())
end

function StoreService.CurrentFeatured(): { OfferId: string, Currency: string, Price: number }
	local week = StoreService.CurrentWeek()
	return STORE.Rotation[week % #STORE.Rotation + 1]
end

function StoreService.FeaturedEndsAt(): number
	return STORE.EpochMonday + (StoreService.CurrentWeek() + 1) * STORE.WeekSeconds
end

-- The Workshop's price of a cosmetic for this player now, or nil: Meta.Workshop, a known "no" from PolicyService,
-- and LootRules.WorkshopOffer (every open chest holding it is closed to him).
function StoreService.WorkshopOffer(player: Player, id: string): LootRules.Offer?
	if not Config.Meta.Workshop or not PolicyGate.IsKnown(player) then
		return nil
	end
	if PolicyGate.CanBuyRandomItem(player) and not breaks.WorkshopForAll then
		return nil
	end
	local row = COS.Rows[id]
	if not row then
		return nil
	end
	return LootRules.WorkshopOffer(row, false, os.time())
end

-- A Workshop sale: refused when owned or short, else paid in the offer's currency.
local function workshopBuy(
	player: Player,
	id: string,
	ws: LootRules.Offer,
	profile: any,
	result: ResultFn
)
	if profile.Owned.Cosmetics[id] then
		result(player, "Error", { code = "owned", offerId = id })
		return
	end
	local balance = profile[ws.Currency]
	if type(balance) ~= "number" or balance < ws.Price then
		local short = ws.Price - (if type(balance) == "number" then balance else 0)
		result(
			player,
			"Error",
			{ code = "funds", offerId = id, short = short, currency = ws.Currency }
		)
		return
	end
	local ok = StatsService.Apply(player, {
		{ Op = "Add", Path = ws.Currency, Amount = -ws.Price },
		{ Op = "Own", Set = "Cosmetics", Id = id },
	}, "Workshop_Buy")
	if ok then
		result(
			player,
			"Bought",
			{ offerId = id, workshop = true, currency = ws.Currency, spend = ws.Price }
		)
	end
end

-- The buy after the guard; `result` is where the answer goes (StatsService.Result live).
local function buyWith(player: Player, id: string, result: ResultFn)
	local offer = StoreService.CurrentFeatured()
	local profile = StatsService.Read(player)
	if not profile then
		return
	end
	if offer.OfferId ~= id then
		local ws = StoreService.WorkshopOffer(player, id)
		if ws then
			workshopBuy(player, id, ws, profile, result)
		else
			result(player, "Error", { code = "rotation", offerId = id })
		end
		return
	end
	if profile.Owned.Cosmetics[id] then
		result(player, "Error", { code = "owned", offerId = id })
		return
	end
	if profile[offer.Currency] < offer.Price then
		result(player, "Error", { code = "funds", offerId = id })
		return
	end
	local ok = StatsService.Apply(player, {
		{ Op = "Add", Path = offer.Currency, Amount = -offer.Price },
		{ Op = "Own", Set = "Cosmetics", Id = id },
	}, "Store_Buy")
	if ok then
		result(player, "Bought", { offerId = id })
	end
end

local function buy(player: Player, offerId: unknown)
	if not RateLimiter.Guard(player, "Store_Buy", true, true) then
		return
	end
	if not RateLimiter.IsId(offerId) then
		return
	end
	buyWith(player, offerId :: string, StatsService.Result)
end

-- What the player already owns that stops a pack: its OwnedFlag ("owned") or a class it
-- needs first ("classfirst"); nil when nothing does. Pure; ClassKitService reuses it.
function StoreService.OwnershipRefusal(pack: any, profile: any): string?
	local flag = pack.OwnedFlag
	if flag and profile.Owned.Cosmetics[flag] then
		return "owned"
	end
	local needs = pack.NeedsClass
	if needs and not profile.Owned.Classes[needs] then
		return "classfirst"
	end
	return nil
end

-- On sale to this player: the row, or in Studio only the bundle switch for the Bundle row with a real id.
function StoreService.OnSale(player: Player, pack: any): boolean
	if PRODUCTS.IsOnSale(pack) then
		return true
	end
	return Config.IsStudio
		and pack.Kind == KITS.BundleKind
		and type(pack.ProductId) == "number"
		and pack.ProductId > 0
		and player:GetAttribute(KITS.DevBundleSaleAttribute) == true
end

-- Why a pack cannot be prompted, or nil when it can. Pure, so the harness can read it (C46, C47). onSale is
-- StoreService.OnSale's answer for the player; nil means the row's own (Products.IsOnSale).
function StoreService.PackRefusal(
	pack: any,
	profile: any,
	loaded: boolean,
	onSale: boolean?
): string?
	if not loaded or not profile then
		return "notloaded"
	end
	if pack.Kind == KIT_KIND then
		return "disabled"
	end
	local owned = StoreService.OwnershipRefusal(pack, profile)
	if owned then
		return owned
	end
	local selling = if onSale == nil then PRODUCTS.IsOnSale(pack) else onSale
	if not selling then
		return "disabled"
	end
	return nil
end

local function promptFrom(player: Player, packKey: unknown, rows: { [string]: any })
	if not RateLimiter.Guard(player, "Store_PromptProduct", true, false) then
		return
	end
	if not RateLimiter.IsId(packKey) then
		return
	end
	local pack = rows[packKey :: string]
	if not pack then
		return
	end
	local code = StoreService.PackRefusal(
		pack,
		StatsService.Read(player),
		StatsService.IsLoaded(player),
		StoreService.OnSale(player, pack)
	)
	if code then
		StatsService.Result(player, "Error", { code = code, packKey = pack.Key })
		return
	end
	promptProduct(player, pack.ProductId)
end

-- Studio only (MetaHarness C46, C47): the real handler with a stand-in for the Roblox prompt and,
-- when given, stand-in rows.
function StoreService._TestPrompt(
	player: Player,
	packKey: unknown,
	stand: (Player, number) -> (),
	rows: { [string]: any }?
)
	assert(Config.IsStudio, "StoreService test hook runs in Studio only")
	local real = promptProduct
	promptProduct = stand
	local ok, err = pcall(promptFrom, player, packKey, rows or PRODUCTS.Packs)
	promptProduct = real
	assert(ok, err)
end

-- Studio only (LootHarness C135): the real Store_Buy past the remote guard. Returns the answer it would send (kind
-- and data; nil when it sent none); nothing reaches the client.
function StoreService._TestBuy(player: Player, offerId: string): (string?, { [string]: any }?)
	assert(Config.IsStudio, "StoreService test hook runs in Studio only")
	local kind: string? = nil
	local data: { [string]: any }? = nil
	buyWith(player, offerId, function(_who: Player, k: string, d: { [string]: any }?)
		kind, data = k, d
	end)
	return kind, data
end

function StoreService._SetBreak(name: string, on: boolean?)
	assert(Config.IsStudio, "StoreService test hook runs in Studio only")
	assert(BREAKS[name], "StoreService._SetBreak takes WorkshopForAll")
	breaks[name] = if on then true else nil
end

function StoreService.Init()
	Net.Get("Store_Buy").OnServerEvent:Connect(buy)
	Net.Get("Store_PromptProduct").OnServerEvent:Connect(function(player: Player, packKey: unknown)
		promptFrom(player, packKey, PRODUCTS.Packs)
	end)
	StatsService.AddViewField("Store", function()
		return {
			Week = StoreService.CurrentWeek(),
			EndsAt = StoreService.FeaturedEndsAt(),
			FeaturedOfferId = StoreService.CurrentFeatured().OfferId,
		}
	end)
end

return StoreService
