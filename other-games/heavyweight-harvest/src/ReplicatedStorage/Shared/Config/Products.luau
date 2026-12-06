--!strict
-- Products: the game passes and developer products, with real field names (gamePassId, productId).
-- A row whose id is 0 or missing is hidden everywhere: ById, PassById and PassByKey skip it, so
-- MonetizationService never checks or grants it by id, no Price_<Key> attribute exists for it and the
-- Store panel never lists it. The ids are Aiden's Creator Hub items (created 2026-10-11, universe
-- 10770294697). Prices are never stored here: they come from GetProductInfoAsync.
-- displayName and blurb feed the Store panel and the PurchaseThanks / PassActive toasts.

local function deepFreeze<T>(value: T): T
	if type(value) == "table" and not table.isfrozen(value :: any) then
		for _, child in value :: any do
			deepFreeze(child)
		end
		table.freeze(value :: any)
	end
	return value
end

export type Pass = {
	key: string,
	gamePassId: number,
	displayName: string,
	blurb: string,
}

export type DevProduct = {
	key: string,
	productId: number,
	displayName: string,
	blurb: string,
	coins: number?,
	growTokens: number?,
}

local Passes: { Pass } = {
	{
		key = "Growth2x",
		gamePassId = 2025308713,
		displayName = "2x Growth",
		blurb = "Grows twice as fast, even while you're away",
	},
	{
		key = "ExtraSlot",
		gamePassId = 2026244730,
		displayName = "+1 Patch Slot",
		blurb = "One more plot in your patch",
	},
	{
		key = "BrassCan",
		gamePassId = 2025770727,
		displayName = "Brass Watering Can",
		blurb = "Every watering counts double",
	},
}

local DevProducts: { DevProduct } = {
	{
		key = "CoinsS",
		productId = 3717939730,
		coins = 3000,
		displayName = "Coins S",
		blurb = "+3,000 coins",
	},
	{
		key = "CoinsM",
		productId = 3717939825,
		coins = 15000,
		displayName = "Coins M",
		blurb = "+15,000 coins",
	},
	{
		key = "CoinsL",
		productId = 3717939934,
		coins = 60000,
		displayName = "Coins L",
		blurb = "+60,000 coins",
	},
	{
		key = "InstantGrow",
		productId = 3717940063,
		growTokens = 1,
		displayName = "Instant Grow",
		blurb = "An hour of growing for one pumpkin",
	},
}

local function isRealId(id: number?): boolean
	return type(id) == "number" and id > 0 and id % 1 == 0
end

local ById: { [number]: DevProduct } = {}
for _, row in DevProducts do
	if isRealId(row.productId) then
		ById[row.productId] = row
	end
end

local PassById: { [number]: Pass } = {}
local PassByKey: { [string]: Pass } = {}
for _, row in Passes do
	if isRealId(row.gamePassId) then
		PassById[row.gamePassId] = row
		PassByKey[row.key] = row
	end
end

return deepFreeze({
	Passes = Passes,
	DevProducts = DevProducts,
	ById = ById,
	PassById = PassById,
	PassByKey = PassByKey,
	isRealId = isRealId,
})
