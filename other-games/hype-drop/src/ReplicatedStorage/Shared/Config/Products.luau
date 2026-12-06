--!strict
-- Products: HYPE DROP's game passes and developer products (architecture.md revision 2 A:825-828
-- and Monetization A:854-865), with the real field names (gamePassId, productId). Aiden has not
-- created them yet (pricing gate #5), so no row carries an id: the field is left out (nil) until his
-- Creator Hub id arrives, and a missing id is never written as a zero (Foreman content-lint C1).
-- A row without a real id is hidden everywhere: ById, PassById, PassByKey and ProductByKey skip it,
-- so MonetizationService never prompts, checks or grants it, no Price_<Key> attribute exists for it
-- and the Store panel never lists it. Prices are never stored here: MonetizationService reads them
-- with GetProductInfoAsync. What each row grants is fixed by the architecture: DoubleCheers doubles
-- Cheers and never Fans (Balance.Economy.DoubleCheersMult), VipBooth adds the Gold glow and the gold
-- NamePlate trim (looks only), HypeShot adds hypeShots boost tokens and CrowdPush crowdPushes
-- tokens, each grant inside ProcessReceipt with its receipt ledger entry. Nothing random is sold.
-- displayName and blurb feed the Store panel and the PurchaseThanks / PassActive toasts; the
-- Ui_Notify {product} slot carries the row's index in Passes or DevProducts.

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
	gamePassId: number?, -- nil until Aiden's id arrives (pricing gate)
	displayName: string,
	blurb: string,
}

export type DevProduct = {
	key: string,
	productId: number?, -- nil until Aiden's id arrives (pricing gate)
	displayName: string,
	blurb: string,
	hypeShots: number?, -- boosts.hypeShots tokens one purchase grants
	crowdPushes: number?, -- boosts.crowdPushes tokens one purchase grants
}

local Passes: { Pass } = {
	{
		key = "DoubleCheers",
		displayName = "2× Cheers",
		blurb = "Doubles every Cheer you earn. Fans stay the same.",
	},
	{
		key = "VipBooth",
		displayName = "VIP Booth",
		blurb = "A Gold glow and a gold name plate for your booth. Looks only.",
	},
}

local DevProducts: { DevProduct } = {
	{
		key = "HypeShot",
		displayName = "Hype Shot",
		blurb = "Fills your HYPE bar once, so your next drop comes on the next bar.",
		hypeShots = 1,
	},
	{
		key = "CrowdPush",
		displayName = "Crowd Push",
		blurb = "Fills a quarter of the shared Crowd meter, for everyone on stage.",
		crowdPushes = 1,
	},
}

-- A real Creator Hub id: a whole number above zero.
local function isRealId(id: number?): boolean
	return type(id) == "number" and id == id and id > 0 and id % 1 == 0 and id ~= math.huge
end

local ById: { [number]: DevProduct } = {}
local ProductByKey: { [string]: DevProduct } = {}
local ProductIndexByKey: { [string]: number } = {}
for index, row in DevProducts do
	assert(ProductIndexByKey[row.key] == nil, "Products: duplicate product key " .. row.key)
	ProductIndexByKey[row.key] = index
	local productId = row.productId
	if productId ~= nil and isRealId(productId) then
		assert(ById[productId] == nil, "Products: duplicate product id " .. tostring(productId))
		ById[productId] = row
		ProductByKey[row.key] = row
	end
end

local PassById: { [number]: Pass } = {}
local PassByKey: { [string]: Pass } = {}
local PassIndexByKey: { [string]: number } = {}
for index, row in Passes do
	assert(PassIndexByKey[row.key] == nil, "Products: duplicate pass key " .. row.key)
	PassIndexByKey[row.key] = index
	local gamePassId = row.gamePassId
	if gamePassId ~= nil and isRealId(gamePassId) then
		assert(PassById[gamePassId] == nil, "Products: duplicate pass id " .. tostring(gamePassId))
		PassById[gamePassId] = row
		PassByKey[row.key] = row
	end
end

return deepFreeze({
	Passes = Passes,
	DevProducts = DevProducts,
	ById = ById, -- productId -> DevProduct, real ids only (ProcessReceipt's lookup)
	ProductByKey = ProductByKey, -- key -> DevProduct, real ids only (the Store and the boost bar)
	ProductIndexByKey = ProductIndexByKey, -- key -> DevProducts index, every row (Ui_Notify)
	PassById = PassById, -- gamePassId -> Pass, real ids only
	PassByKey = PassByKey, -- key -> Pass, real ids only
	PassIndexByKey = PassIndexByKey, -- key -> Passes index, every row (Ui_Notify)
	isRealId = isRealId,
})
