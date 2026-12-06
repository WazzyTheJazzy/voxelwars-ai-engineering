--!strict
--[[
	ClassKits
	=========
	Amendments A1 and A2's one helper (reports/v1/game-master-class-kits-amendments.md; architecture-wardrobe.md
	section 4): whether a Class Kit or the Champion Bundle is on offer to this player right now, and so whether a
	product-only cosmetic shows. The dressing room uses it in 2a; K2's Shop cards and Classes button reuse it. Pure:
	it reads Config rows and the Profile_Sync view it is given. The server's refusals stay the truth for any purchase.
	  Pack(key)                        Products.Packs[key] when its Kind is ClassKit or Bundle, else nil
	  ChampionEligible(view)           Level >= Offers.ChampionMinLevel, or the Starter Pack owned, or (with
	                                   Offers.ChampionAfterPurchase) any purchase made (view.Offers.Purchased)
	  OfferAvailable(key, view, flags?)  Kit: its Gem path on sale (or, in Studio, flags.DevSale) and not owned; NeedsClass
	                                   never hides it (A4). Bundle: on sale (or, in Studio, flags.DevBundleSale with a real
	                                   ProductId), not owned and ChampionEligible (A2)
	  ShowsInRoom(row, view, flags?)   not product-only, free, owned, or its Source on offer (A1)
	  SourceLine(row)                  "Comes with the <pack Name>" for a row with a Source, else nil
	flags.DevSale is Studio only: the caller reads Meta.ClassKits.DevSaleAttribute under Config.IsStudio. flags.DevBundleSale
	(K3a) is Studio only too: the caller reads Meta.ClassKits.DevBundleSaleAttribute under Config.IsStudio; it never skips
	ChampionEligible or ownership. flags.Rule is a Studio check's control ("Release1": owned only, as the Locker was;
	"SourceAlways": every row with a Source).
]]

local Config = require(script.Parent:WaitForChild("Config"))

local META = Config.Meta
local PRODUCTS = META.Products
local KITS = META.ClassKits
local OFFERS = META.Offers
local RULE_RELEASE1 = "Release1"
local RULE_SOURCE_ALWAYS = "SourceAlways"

export type Flags = { DevSale: boolean?, DevBundleSale: boolean?, Rule: string? }

local ClassKits = {}

local function ownedCosmetics(view: any): { [string]: boolean }
	local owned = if type(view) == "table" then view.Owned else nil
	local cosmetics = if type(owned) == "table" then owned.Cosmetics else nil
	return if type(cosmetics) == "table" then cosmetics else {}
end

function ClassKits.Pack(key: string): any?
	local pack = if type(key) == "string" then PRODUCTS.Packs[key] else nil
	if pack and (pack.Kind == KITS.Kind or pack.Kind == KITS.BundleKind) then
		return pack
	end
	return nil
end

function ClassKits.ChampionEligible(view: any): boolean
	if type(view) ~= "table" then
		return false
	end
	if type(view.Level) == "number" and view.Level >= OFFERS.ChampionMinLevel then
		return true
	end
	local starter = PRODUCTS.Packs.Starter
	if
		starter
		and type(starter.OwnedFlag) == "string"
		and ownedCosmetics(view)[starter.OwnedFlag] == true
	then
		return true
	end
	local offers = view.Offers
	return OFFERS.ChampionAfterPurchase == true
		and type(offers) == "table"
		and offers.Purchased == true
end

function ClassKits.OfferAvailable(key: string, view: any, flags: Flags?): boolean
	local pack = ClassKits.Pack(key)
	if not pack then
		return false
	end
	if type(pack.OwnedFlag) == "string" and ownedCosmetics(view)[pack.OwnedFlag] == true then
		return false
	end
	if pack.Kind == KITS.Kind then
		local devSale = flags ~= nil
			and flags.DevSale == true
			and type(pack.GemPrice) == "number"
			and pack.GemPrice > 0
		return PRODUCTS.IsGemOnSale(pack) or devSale
	end
	local devBundle = flags ~= nil
		and flags.DevBundleSale == true
		and type(pack.ProductId) == "number"
		and pack.ProductId > 0
	return (PRODUCTS.IsOnSale(pack) or devBundle) and ClassKits.ChampionEligible(view)
end

function ClassKits.ShowsInRoom(row: any, view: any, flags: Flags?): boolean
	if type(row) ~= "table" then
		return false
	end
	if not row.ProductOnly or row.Free == true or ownedCosmetics(view)[row.Id] == true then
		return true
	end
	local rule = if flags then flags.Rule else nil
	if rule == RULE_RELEASE1 then
		return false
	elseif rule == RULE_SOURCE_ALWAYS then
		return row.Source ~= nil
	end
	return row.Source ~= nil and ClassKits.OfferAvailable(row.Source, view, flags)
end

function ClassKits.SourceLine(row: any): string?
	local pack = if type(row) == "table" and type(row.Source) == "string"
		then ClassKits.Pack(row.Source)
		else nil
	return if pack then string.format(KITS.Copy.ComesWith, pack.Name) else nil
end

return ClassKits
